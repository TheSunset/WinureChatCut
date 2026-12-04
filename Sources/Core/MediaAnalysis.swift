import Accelerate
import AVFoundation
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision

enum MediaAnalysis {
    struct SilenceSpan: Codable, Hashable {
        var timelineStart: Double
        var timelineEnd: Double
        var sourceStart: Double
        var sourceEnd: Double
        var averageDB: Double
    }

    struct SceneCut: Codable, Hashable {
        var timelineTime: Double
        var sourceTime: Double
        var distance: Double
    }

    struct FaceBox: Codable, Hashable {
        var x: Double
        var y: Double
        var width: Double
        var height: Double
    }

    struct FrameSummary: Codable, Hashable {
        var index: Int
        var timelineTime: Double
        var sourceTime: Double
        var faces: [FaceBox]
    }

    struct ContactSheet {
        var pngData: Data
        var fileURL: URL
        var width: Int
        var height: Int
        var sourceSize: CGSize
        var frames: [FrameSummary]
    }

    struct TranscriptHit: Codable, Hashable {
        var clipID: String
        var clipName: String
        var start: Double
        var end: Double
        var text: String
    }

    static func findTranscript(query: String, clips: [Clip], transcripts: [TimedTranscript]) -> [TranscriptHit] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return [] }
        var hits: [TranscriptHit] = []
        for clip in Timeline.positioned(clips) {
            guard let transcript = transcripts.first(where: { $0.source == clip.url }) else { continue }
            for segment in transcript.timelineSegments(for: clip) where segment.text.localizedCaseInsensitiveContains(needle) {
                hits.append(TranscriptHit(
                    clipID: clip.id.uuidString,
                    clipName: clip.name,
                    start: (segment.start * 100).rounded() / 100,
                    end: (segment.end * 100).rounded() / 100,
                    text: segment.text
                ))
                if hits.count >= 100 { return hits }
            }
        }
        return hits
    }

    static func detectSilences(in clip: Clip, thresholdDB: Double = -38,
                               minDuration: Double = 0.4, padding: Double = 0.08) async throws -> [SilenceSpan] {
        let asset = AVURLAsset(url: clip.url)
        guard let audioTrack = try await asset.loadTracks(withMediaType: .audio).first else {
            throw ProposalError.invalid("该片段不包含可分析的音频轨道。")
        }
        let sampleRate = 16_000.0
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let reader = try AVAssetReader(asset: asset)
        reader.timeRange = clip.range
        let output = AVAssetReaderTrackOutput(track: audioTrack, outputSettings: settings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else {
            throw ProposalError.invalid("无法读取音频波形数据。")
        }
        reader.add(output)
        guard reader.startReading() else {
            throw ProposalError.invalid("读取音频波形失败。")
        }

        let windowSamples = 320 // 20ms @ 16kHz
        var pendingSamples: [Int16] = []
        pendingSamples.reserveCapacity(windowSamples * 2)
        var windowDBs: [Double] = []

        while reader.status == .reading, let sampleBuffer = output.copyNextSampleBuffer() {
            try Task.checkCancellation()
            guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
            let byteCount = CMBlockBufferGetDataLength(blockBuffer)
            guard byteCount >= 2 else { continue }
            var raw = Data(count: byteCount)
            let copied = raw.withUnsafeMutableBytes { pointer -> OSStatus in
                guard let base = pointer.baseAddress else { return -1 }
                return CMBlockBufferCopyDataBytes(blockBuffer, atOffset: 0, dataLength: byteCount, destination: base)
            }
            guard copied == kCMBlockBufferNoErr else { continue }
            raw.withUnsafeBytes { bytes in
                let samples = bytes.bindMemory(to: Int16.self)
                pendingSamples.append(contentsOf: samples)
            }
            while pendingSamples.count >= windowSamples {
                let slice = pendingSamples.prefix(windowSamples)
                var sumSquares = 0.0
                for sample in slice {
                    let normalized = Double(sample) / 32768.0
                    sumSquares += normalized * normalized
                }
                let rms = sqrt(sumSquares / Double(windowSamples))
                let db = 20.0 * log10(max(rms, 1e-5))
                windowDBs.append(db)
                pendingSamples.removeFirst(windowSamples)
            }
        }

        let windowDuration = Double(windowSamples) / sampleRate
        let rate = clip.effectiveSpeed
        let timelineOffset = clip.position ?? 0
        let clipEnd = timelineOffset + clip.length
        let clampedThreshold = min(-10, max(-80, thresholdDB))
        let clampedMin = max(0.15, minDuration)
        let clampedPad = max(0, min(0.25, padding))

        var spans: [SilenceSpan] = []
        var runStart: Int?
        var dbSum = 0.0
        for (index, db) in windowDBs.enumerated() {
            if db <= clampedThreshold {
                if runStart == nil { runStart = index; dbSum = 0 }
                dbSum += db
            } else if let startIdx = runStart {
                appendSpan(startIdx: startIdx, endIdx: index, sumDB: dbSum)
                runStart = nil
            }
        }
        if let startIdx = runStart {
            appendSpan(startIdx: startIdx, endIdx: windowDBs.count, sumDB: dbSum)
        }

        func appendSpan(startIdx: Int, endIdx: Int, sumDB: Double) {
            let count = endIdx - startIdx
            guard count > 0 else { return }
            let rawSourceStart = clip.start + Double(startIdx) * windowDuration + clampedPad
            let rawSourceEnd = min(clip.end, clip.start + Double(endIdx) * windowDuration) - clampedPad
            let sourceDuration = rawSourceEnd - rawSourceStart
            let timelineDuration = sourceDuration / rate
            guard timelineDuration >= clampedMin else { return }
            let tStart = max(timelineOffset, (rawSourceStart - clip.start) / rate + timelineOffset)
            let tEnd = min(clipEnd, (rawSourceEnd - clip.start) / rate + timelineOffset)
            guard tEnd - tStart >= clampedMin else { return }
            spans.append(SilenceSpan(
                timelineStart: (tStart * 1000).rounded() / 1000,
                timelineEnd: (tEnd * 1000).rounded() / 1000,
                sourceStart: (rawSourceStart * 1000).rounded() / 1000,
                sourceEnd: (rawSourceEnd * 1000).rounded() / 1000,
                averageDB: ((sumDB / Double(count)) * 10).rounded() / 10
            ))
        }

        // Guarantee at least 2 frames of speech survive on the clip if all audio is silent.
        let totalCut = spans.reduce(0.0) { $0 + ($1.timelineEnd - $1.timelineStart) }
        if clip.length - totalCut < TimelineEditing.frame * 2, !spans.isEmpty {
            spans.removeLast()
        }
        return Array(spans.prefix(100))
    }

    static func detectSceneCuts(in clip: Clip, threshold: Double = 0.35,
                                sampleInterval: Double = 0.25) async throws -> [SceneCut] {
        guard clip.track > 0, clip.audioOnly != true else {
            throw ProposalError.invalid("请选择视频片段进行镜头切点检测。")
        }
        let asset = AVURLAsset(url: clip.url)
        guard try await !asset.loadTracks(withMediaType: .video).isEmpty else {
            throw EditError.missingVideo(clip.name)
        }
        let sourceSpan = clip.end - clip.start
        let step = max(0.1, sampleInterval, sourceSpan / 180.0)
        var times: [Double] = []
        var cursor = clip.start
        while cursor <= clip.end {
            times.append(cursor)
            cursor += step
        }
        guard times.count >= 2 else { return [] }

        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 320, height: 320)
        generator.requestedTimeToleranceBefore = CMTime(seconds: step / 2, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: step / 2, preferredTimescale: 600)

        let clampedThreshold = Float(min(0.95, max(0.08, threshold)))
        let rate = clip.effectiveSpeed
        let offset = clip.position ?? 0
        var previousPrint: VNFeaturePrintObservation?
        var cuts: [SceneCut] = []

        for sourceTime in times {
            try Task.checkCancellation()
            let cmTime = CMTime(seconds: sourceTime, preferredTimescale: 600)
            guard let cgImage = (try? await generator.image(at: cmTime))?.image else { continue }
            let request = VNGenerateImageFeaturePrintRequest()
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
            guard let observation = request.results?.first as? VNFeaturePrintObservation else { continue }
            if let previousPrint {
                var distance: Float = 0
                try? observation.computeDistance(&distance, to: previousPrint)
                let timelineTime = (sourceTime - clip.start) / rate + offset
                if distance >= clampedThreshold,
                   timelineTime - offset >= TimelineEditing.frame,
                   (offset + clip.length) - timelineTime >= TimelineEditing.frame {
                    if let last = cuts.last, timelineTime - last.timelineTime < 0.2 {
                        if Double(distance) > last.distance {
                            cuts[cuts.count - 1] = SceneCut(
                                timelineTime: (timelineTime * 1000).rounded() / 1000,
                                sourceTime: (sourceTime * 1000).rounded() / 1000,
                                distance: (Double(distance) * 1000).rounded() / 1000
                            )
                        }
                    } else {
                        cuts.append(SceneCut(
                            timelineTime: (timelineTime * 1000).rounded() / 1000,
                            sourceTime: (sourceTime * 1000).rounded() / 1000,
                            distance: (Double(distance) * 1000).rounded() / 1000
                        ))
                    }
                }
            }
            previousPrint = observation
        }
        return cuts
    }

    static func inspectFrames(in clip: Clip, count: Int = 6, outputDirectory: URL? = nil) async throws -> ContactSheet {
        guard clip.track > 0, clip.audioOnly != true else {
            throw ProposalError.invalid("请选择视频或图片片段查看画面帧。")
        }
        let asset = AVURLAsset(url: clip.url)
        guard let videoTrack = try await asset.loadTracks(withMediaType: .video).first else {
            throw EditError.missingVideo(clip.name)
        }
        let naturalSize = try await videoTrack.load(.naturalSize)
        let preferredTransform = try await videoTrack.load(.preferredTransform)
        let orientedSize = CGRect(origin: .zero, size: naturalSize).applying(preferredTransform).standardized.size

        let clampedCount = min(9, max(1, count))
        let span = max(0.001, clip.end - clip.start)
        let sampleTimes: [Double] = (0..<clampedCount).map { index in
            if clampedCount == 1 { return clip.start + span * 0.5 }
            let fraction = (Double(index) + 0.5) / Double(clampedCount)
            return min(clip.end, max(clip.start, clip.start + span * fraction))
        }

        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 480, height: 480)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.05, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.05, preferredTimescale: 600)

        let rate = clip.effectiveSpeed
        let offset = clip.position ?? 0
        var tiles: [(image: CGImage, summary: FrameSummary)] = []
        for (idx, sourceTime) in sampleTimes.enumerated() {
            try Task.checkCancellation()
            let cmTime = CMTime(seconds: sourceTime, preferredTimescale: 600)
            guard let frame = try? await generator.image(at: cmTime) else { continue }
            let faces = detectFaces(in: frame.image)
            let timelineTime = (sourceTime - clip.start) / rate + offset
            tiles.append((
                image: frame.image,
                summary: FrameSummary(
                    index: idx + 1,
                    timelineTime: (timelineTime * 100).rounded() / 100,
                    sourceTime: (sourceTime * 100).rounded() / 100,
                    faces: faces
                )
            ))
        }
        guard !tiles.isEmpty else {
            throw ProposalError.invalid("无法从该片段解码视频帧。")
        }

        let columns = min(3, tiles.count)
        let rows = Int(ceil(Double(tiles.count) / Double(columns)))
        let tileWidth = 384
        let isPortrait = orientedSize.height > orientedSize.width
        let tileHeight = isPortrait ? 560 : 236
        let sheetWidth = columns * tileWidth
        let sheetHeight = rows * tileHeight

        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: sheetWidth, height: sheetHeight,
                                      bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            throw ProposalError.invalid("无法创建画面预览画布。")
        }
        context.setFillColor(CGColor(red: 0.09, green: 0.09, blue: 0.10, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: sheetWidth, height: sheetHeight))

        let font = CTFontCreateWithName("Menlo" as CFString, 14, nil)
        for (position, tile) in tiles.enumerated() {
            let col = position % columns
            let row = position / columns
            let cellX = CGFloat(col * tileWidth)
            let cellY = CGFloat((rows - 1 - row) * tileHeight)
            let padding: CGFloat = 6
            let labelHeight: CGFloat = 24
            let imageBox = CGRect(x: cellX + padding, y: cellY + padding + labelHeight,
                                  width: CGFloat(tileWidth) - padding * 2,
                                  height: CGFloat(tileHeight) - padding * 2 - labelHeight)
            let imgW = CGFloat(tile.image.width)
            let imgH = CGFloat(tile.image.height)
            let scale = min(imageBox.width / max(1, imgW), imageBox.height / max(1, imgH))
            let drawRect = CGRect(
                x: imageBox.midX - imgW * scale / 2,
                y: imageBox.midY - imgH * scale / 2,
                width: imgW * scale,
                height: imgH * scale
            )
            context.draw(tile.image, in: drawRect)

            let badge = String(format: "#%d  T:%.2fs  Src:%.2fs%@",
                               tile.summary.index, tile.summary.timelineTime, tile.summary.sourceTime,
                               tile.summary.faces.isEmpty ? "" : "  [人脸×\(tile.summary.faces.count)]")
            let attr = NSAttributedString(string: badge, attributes: [
                NSAttributedString.Key(kCTFontAttributeName as String): font,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.94, alpha: 1)
            ])
            let line = CTLineCreateWithAttributedString(attr)
            context.textPosition = CGPoint(x: cellX + 8, y: cellY + 8)
            CTLineDraw(line, context)
        }

        guard let sheetImage = context.makeImage() else {
            throw ProposalError.invalid("无法生成画面预览图。")
        }
        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            mutableData, UTType.png.identifier as CFString, 1, nil
        ) else {
            throw ProposalError.invalid("无法编码 PNG 图像。")
        }
        CGImageDestinationAddImage(destination, sheetImage, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw ProposalError.invalid("编码 PNG 图像失败。")
        }

        let dir = outputDirectory ?? FileManager.default.temporaryDirectory
            .appendingPathComponent("WinureChatCutFrames", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("frames-\(clip.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(6)).png")
        let pngData = mutableData as Data
        try pngData.write(to: url, options: .atomic)

        return ContactSheet(
            pngData: pngData,
            fileURL: url,
            width: sheetWidth,
            height: sheetHeight,
            sourceSize: orientedSize,
            frames: tiles.map(\.summary)
        )
    }

    private static func detectFaces(in image: CGImage) -> [FaceBox] {
        let request = VNDetectFaceRectanglesRequest()
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        try? handler.perform([request])
        return (request.results ?? []).prefix(8).map { face in
            let box = face.boundingBox
            // Vision uses bottom-left origin; convert y to top-left [0,1] for intuitive layout math.
            return FaceBox(
                x: (Double(box.origin.x) * 1000).rounded() / 1000,
                y: (Double(1 - box.origin.y - box.height) * 1000).rounded() / 1000,
                width: (Double(box.width) * 1000).rounded() / 1000,
                height: (Double(box.height) * 1000).rounded() / 1000
            )
        }
    }

    // MARK: - Multicam Audio Sync (FFT Cross-Correlation + Drift Estimation)

    struct MulticamAlignment: Codable, Hashable, Identifiable {
        var id: UUID { clipID }
        var clipID: UUID
        var clipName: String
        var isReference: Bool
        var offsetSeconds: Double
        var timelinePosition: Double
        var confidence: Double
        var driftPPM: Double?
        var suggestedLane: Int
    }

    struct MulticamSyncReport: Codable, Hashable {
        var referenceClipID: UUID
        var referenceClipName: String
        var alignments: [MulticamAlignment]
        var summary: String
    }

    /// Analyzes audio tracks across multiple clips via two-stage FFT cross-correlation (200 Hz onset envelope + 8 kHz PCM refinement)
    /// and estimates clock drift for long recordings (>= 60s overlap).
    static func analyzeMulticamSync(clips: [Clip], referenceClipID: UUID? = nil) async throws -> MulticamSyncReport {
        guard clips.count >= 2 else {
            throw ProposalError.invalid("多机位同步至少需要选择 2 个带音频的片段。")
        }
        let sampleRate = 8_000.0
        let envelopeStep = 40 // 5 ms @ 8 kHz -> 200 Hz envelope
        let envelopeRate = sampleRate / Double(envelopeStep)

        // Choose reference: explicit ID, otherwise prefer longest audio-only recorder, otherwise longest clip
        let reference: Clip
        if let refID = referenceClipID, let explicit = clips.first(where: { $0.id == refID }) {
            reference = explicit
        } else if let bestAudio = clips.filter({ $0.audioOnly == true || $0.track < 0 }).max(by: { $0.length < $1.length }) {
            reference = bestAudio
        } else {
            reference = clips.max(by: { $0.length < $1.length }) ?? clips[0]
        }

        // Extract 8 kHz mono Float32 PCM for each clip
        var pcmByID: [UUID: [Float]] = [:]
        var envByID: [UUID: [Float]] = [:]
        for clip in clips {
            try Task.checkCancellation()
            let pcm = try await extractMonoPCM(for: clip, sampleRate: sampleRate, maxSeconds: 1800)
            guard pcm.count >= envelopeStep * 10 else {
                throw ProposalError.invalid("片段「\(clip.name)」缺少足够的可分析音频。")
            }
            pcmByID[clip.id] = pcm
            envByID[clip.id] = onsetEnvelope(from: pcm, window: envelopeStep)
        }

        guard let refPCM = pcmByID[reference.id], let refEnv = envByID[reference.id] else {
            throw ProposalError.invalid("参考片段音频提取失败。")
        }

        var rawOffsets: [(clip: Clip, offset: Double, confidence: Double, driftPPM: Double?)] = []
        for clip in clips {
            try Task.checkCancellation()
            if clip.id == reference.id {
                rawOffsets.append((clip, 0, 1.0, nil))
                continue
            }
            guard let targetPCM = pcmByID[clip.id], let targetEnv = envByID[clip.id] else { continue }
            // Stage 1: Coarse FFT cross-correlation on onset envelope
            // Positive lag means target starts AFTER reference on the timeline (i.e. target timeline pos = ref pos + lag)
            let coarse = fftCrossCorrelationLag(reference: refEnv, target: targetEnv, sampleRate: envelopeRate)
            // Stage 2: Fine PCM correlation refinement within ±50 ms of coarse lag
            let fineLag = refineLagPCM(
                reference: refPCM, target: targetPCM,
                coarseLagSeconds: coarse.lagSeconds, sampleRate: sampleRate, searchRadiusSeconds: 0.05
            )
            // Stage 3: Long-recording drift estimation (if overlap >= 60s)
            let driftPPM = estimateDriftPPM(
                reference: refPCM, target: targetPCM,
                baseLagSeconds: fineLag, sampleRate: sampleRate
            )
            rawOffsets.append((clip, fineLag, coarse.confidence, driftPPM))
        }

        // Normalize positions so the earliest clip starts at the minimum existing position (or 0)
        let anchorStart = max(0, clips.compactMap(\.position).min() ?? 0)
        let minOffset = rawOffsets.map(\.offset).min() ?? 0
        let baseTimelineOrigin = anchorStart - minOffset

        // Assign non-overlapping stacked lanes: V1, V2, V3... for video clips, A1, A2... for audio-only clips
        var nextVideoLane = 1
        var nextAudioLane = -1
        var alignments: [MulticamAlignment] = []
        for entry in rawOffsets {
            let isAudioOnly = entry.clip.audioOnly == true || entry.clip.track < 0
            let lane: Int
            if isAudioOnly {
                lane = nextAudioLane
                nextAudioLane = max(-32, nextAudioLane - 1)
            } else {
                lane = nextVideoLane
                nextVideoLane = min(32, nextVideoLane + 1)
            }
            let pos = max(0, ((baseTimelineOrigin + entry.offset) * 1000).rounded() / 1000)
            let roundedOffset = (entry.offset * 1000).rounded() / 1000
            alignments.append(MulticamAlignment(
                clipID: entry.clip.id,
                clipName: entry.clip.name,
                isReference: entry.clip.id == reference.id,
                offsetSeconds: roundedOffset,
                timelinePosition: pos,
                confidence: (entry.confidence * 100).rounded() / 100,
                driftPPM: entry.driftPPM.map { ($0 * 10).rounded() / 10 },
                suggestedLane: lane
            ))
        }

        let summaryLines = alignments.map { item -> String in
            let role = item.isReference ? "参考主轨" : String(format: "偏移 %+.3fs (置信 %.0f%%)", item.offsetSeconds, item.confidence * 100)
            let driftText = item.driftPPM.map { String(format: "，时钟漂移 %+.1f ppm", $0) } ?? ""
            let laneText = item.suggestedLane > 0 ? "V\(item.suggestedLane)" : "A\(-item.suggestedLane)"
            return "• \(item.clipName) → \(laneText) @ \(String(format: "%.3fs", item.timelinePosition))（\(role)\(driftText)）"
        }

        return MulticamSyncReport(
            referenceClipID: reference.id,
            referenceClipName: reference.name,
            alignments: alignments,
            summary: "已基于音频互相关完成 \(alignments.count) 路多机位同步（参考：\(reference.name)）：\n" + summaryLines.joined(separator: "\n")
        )
    }

    /// Applies a `MulticamSyncReport` to a timeline clip array, stacking synced angles on separate tracks.
    static func applyMulticamSync(to clips: [Clip], report: MulticamSyncReport, muteNonReferenceVideoAudio: Bool = false) -> [Clip] {
        let map = Dictionary(uniqueKeysWithValues: report.alignments.map { ($0.clipID, $0) })
        let groupID = UUID()
        return clips.map { clip in
            guard let aligned = map[clip.id] else { return clip }
            var updated = clip
            updated.position = aligned.timelinePosition
            updated.lane = aligned.suggestedLane
            updated.linkGroupID = groupID
            if muteNonReferenceVideoAudio && !aligned.isReference && aligned.suggestedLane > 0 {
                updated.volume = 0
            }
            if let ppm = aligned.driftPPM, abs(ppm) >= 50, abs(ppm) <= 5_000 {
                let adjustedSpeed = (updated.speed ?? 1.0) * (1.0 + ppm / 1_000_000.0)
                if (0.25...4.0).contains(adjustedSpeed) {
                    updated.speed = adjustedSpeed
                }
            }
            return updated
        }
    }

    private static func extractMonoPCM(for clip: Clip, sampleRate: Double, maxSeconds: Double) async throws -> [Float] {
        let asset = AVURLAsset(url: clip.url)
        guard let audioTrack = try await asset.loadTracks(withMediaType: .audio).first else {
            throw ProposalError.invalid("片段「\(clip.name)」不包含音频轨道。")
        }
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let reader = try AVAssetReader(asset: asset)
        let cappedDuration = min(clip.range.duration.seconds, maxSeconds)
        reader.timeRange = CMTimeRange(
            start: clip.range.start,
            duration: CMTime(seconds: cappedDuration, preferredTimescale: 60_000)
        )
        let output = AVAssetReaderTrackOutput(track: audioTrack, outputSettings: settings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else {
            throw ProposalError.invalid("无法读取「\(clip.name)」音频流。")
        }
        reader.add(output)
        guard reader.startReading() else {
            throw ProposalError.invalid("读取「\(clip.name)」音频流失败。")
        }

        var samples: [Float] = []
        samples.reserveCapacity(Int(cappedDuration * sampleRate))
        while reader.status == .reading, let sampleBuffer = output.copyNextSampleBuffer() {
            try Task.checkCancellation()
            guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
            let byteCount = CMBlockBufferGetDataLength(block)
            let floatCount = byteCount / MemoryLayout<Float>.size
            guard floatCount > 0 else { continue }
            var chunk = [Float](repeating: 0, count: floatCount)
            let status = chunk.withUnsafeMutableBytes { ptr -> OSStatus in
                guard let base = ptr.baseAddress else { return -1 }
                return CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: floatCount * MemoryLayout<Float>.size, destination: base)
            }
            if status == kCMBlockBufferNoErr {
                samples.append(contentsOf: chunk)
            }
        }
        return samples
    }

    private static func onsetEnvelope(from pcm: [Float], window: Int) -> [Float] {
        let count = pcm.count / window
        guard count > 2 else { return [] }
        var rms = [Float](repeating: 0, count: count)
        pcm.withUnsafeBufferPointer { buf in
            guard let base = buf.baseAddress else { return }
            for i in 0..<count {
                var val: Float = 0
                vDSP_rmsqv(base.advanced(by: i * window), 1, &val, vDSP_Length(window))
                rms[i] = log1p(val * 20.0)
            }
        }
        var onset = [Float](repeating: 0, count: count)
        for i in 1..<count {
            onset[i] = max(0, rms[i] - rms[i - 1])
        }
        // Zero-mean normalize
        var mean: Float = 0
        vDSP_meanv(onset, 1, &mean, vDSP_Length(count))
        var negMean = -mean
        vDSP_vsadd(onset, 1, &negMean, &onset, 1, vDSP_Length(count))
        return onset
    }

    /// Computes linear cross-correlation peak via radix-2 real FFT (`vDSP_fft_zrip`).
    /// Returns lag `L` (seconds) maximizing `sum_t ref[t + L] * target[t]`,
    /// meaning target's start aligns with reference time `L` (so `targetPos = refPos + L`).
    private static func fftCrossCorrelationLag(reference: [Float], target: [Float], sampleRate: Double) -> (lagSeconds: Double, confidence: Double) {
        let lenA = reference.count
        let lenB = target.count
        let total = lenA + lenB
        var n = 1
        var log2n: vDSP_Length = 0
        while n < total {
            n <<= 1
            log2n += 1
        }
        guard log2n >= 3, let setup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return (0, 0)
        }
        defer { vDSP_destroy_fftsetup(setup) }

        let half = n / 2
        var aReal = [Float](repeating: 0, count: half)
        var aImag = [Float](repeating: 0, count: half)
        var bReal = [Float](repeating: 0, count: half)
        var bImag = [Float](repeating: 0, count: half)

        var padA = [Float](repeating: 0, count: n)
        var padB = [Float](repeating: 0, count: n)
        padA.replaceSubrange(0..<lenA, with: reference)
        padB.replaceSubrange(0..<lenB, with: target)

        var corr = [Float](repeating: 0, count: n)

        aReal.withUnsafeMutableBufferPointer { aR in
            aImag.withUnsafeMutableBufferPointer { aI in
                bReal.withUnsafeMutableBufferPointer { bR in
                    bImag.withUnsafeMutableBufferPointer { bI in
                        var splitA = DSPSplitComplex(realp: aR.baseAddress!, imagp: aI.baseAddress!)
                        var splitB = DSPSplitComplex(realp: bR.baseAddress!, imagp: bI.baseAddress!)

                        padA.withUnsafeBytes { bytes in
                            vDSP_ctoz(bytes.bindMemory(to: DSPComplex.self).baseAddress!, 2, &splitA, 1, vDSP_Length(half))
                        }
                        padB.withUnsafeBytes { bytes in
                            vDSP_ctoz(bytes.bindMemory(to: DSPComplex.self).baseAddress!, 2, &splitB, 1, vDSP_Length(half))
                        }

                        vDSP_fft_zrip(setup, &splitA, 1, log2n, FFTDirection(FFT_FORWARD))
                        vDSP_fft_zrip(setup, &splitB, 1, log2n, FFTDirection(FFT_FORWARD))

                        // Multiply FFT(A) * conj(FFT(B))
                        // Note: for vDSP packed real FFT, index 0 holds DC (real) and Nyquist (imag)
                        let dc = splitA.realp[0] * splitB.realp[0]
                        let nyq = splitA.imagp[0] * splitB.imagp[0]
                        var outReal = [Float](repeating: 0, count: half)
                        var outImag = [Float](repeating: 0, count: half)
                        outReal.withUnsafeMutableBufferPointer { oR in
                            outImag.withUnsafeMutableBufferPointer { oI in
                                var splitOut = DSPSplitComplex(realp: oR.baseAddress!, imagp: oI.baseAddress!)
                                // vDSP_zvmul with conjugate flag = -1 computes A * conj(B)
                                vDSP_zvmul(&splitB, 1, &splitA, 1, &splitOut, 1, vDSP_Length(half), -1)
                                splitOut.realp[0] = dc
                                splitOut.imagp[0] = nyq
                                vDSP_fft_zrip(setup, &splitOut, 1, log2n, FFTDirection(FFT_INVERSE))
                                corr.withUnsafeMutableBytes { outBytes in
                                    vDSP_ztoc(&splitOut, 1, outBytes.bindMemory(to: DSPComplex.self).baseAddress!, 2, vDSP_Length(half))
                                }
                            }
                        }
                    }
                }
            }
        }

        // Find peak across valid lags: [0 ..< lenA] (positive lag) and [n - lenB + 1 ..< n] (negative lag)
        var bestIdx = 0
        var bestVal: Float = -Float.greatestFiniteMagnitude
        var sumSq: Double = 0
        var validCount = 0

        for i in 0..<lenA {
            let v = corr[i]
            sumSq += Double(v) * Double(v)
            validCount += 1
            if v > bestVal { bestVal = v; bestIdx = i }
        }
        let negStart = max(lenA, n - lenB + 1)
        for i in negStart..<n {
            let v = corr[i]
            sumSq += Double(v) * Double(v)
            validCount += 1
            if v > bestVal { bestVal = v; bestIdx = i }
        }

        let signedLagSamples = bestIdx < lenA ? bestIdx : (bestIdx - n)
        let rms = sqrt(sumSq / Double(max(1, validCount)))
        let snr = rms > 1e-9 ? Double(bestVal) / rms : 0
        let confidence = min(1.0, max(0.0, (snr - 2.0) / 10.0))
        return (Double(signedLagSamples) / sampleRate, confidence)
    }

    private static func refineLagPCM(reference: [Float], target: [Float],
                                     coarseLagSeconds: Double, sampleRate: Double,
                                     searchRadiusSeconds: Double) -> Double {
        let coarseSamples = Int((coarseLagSeconds * sampleRate).rounded())
        let radius = Int((searchRadiusSeconds * sampleRate).rounded())
        // Pick up to 10 seconds of overlapping region around midpoint of overlap
        let overlapStartRef = max(0, coarseSamples)
        let overlapEndRef = min(reference.count, target.count + coarseSamples)
        let overlapLen = overlapEndRef - overlapStartRef
        guard overlapLen > Int(sampleRate * 0.5) else { return coarseLagSeconds }

        let windowLen = min(overlapLen - 2 * radius, Int(sampleRate * 10.0))
        guard windowLen > Int(sampleRate * 0.25) else { return coarseLagSeconds }

        let refCenterStart = overlapStartRef + (overlapLen - windowLen) / 2
        let baseTargetStart = refCenterStart - coarseSamples
        guard baseTargetStart - radius >= 0, baseTargetStart + windowLen + radius <= target.count else {
            return coarseLagSeconds
        }

        var bestDelta = 0
        var bestScore: Float = -Float.greatestFiniteMagnitude
        reference.withUnsafeBufferPointer { refBuf in
            target.withUnsafeBufferPointer { tgtBuf in
                guard let rBase = refBuf.baseAddress, let tBase = tgtBuf.baseAddress else { return }
                let rPtr = rBase.advanced(by: refCenterStart)
                for delta in -radius...radius {
                    // lag = coarseSamples + delta => ref[t + lag] * target[t] => ref[refCenterStart] * target[baseTargetStart - delta]
                    let tPtr = tBase.advanced(by: baseTargetStart - delta)
                    var dot: Float = 0
                    vDSP_dotpr(rPtr, 1, tPtr, 1, &dot, vDSP_Length(windowLen))
                    if dot > bestScore {
                        bestScore = dot
                        bestDelta = delta
                    }
                }
            }
        }
        return Double(coarseSamples + bestDelta) / sampleRate
    }

    private static func estimateDriftPPM(reference: [Float], target: [Float],
                                         baseLagSeconds: Double, sampleRate: Double) -> Double? {
        let baseSamples = Int((baseLagSeconds * sampleRate).rounded())
        let overlapStart = max(0, baseSamples)
        let overlapEnd = min(reference.count, target.count + baseSamples)
        let overlapSeconds = Double(overlapEnd - overlapStart) / sampleRate
        guard overlapSeconds >= 60.0 else { return nil }

        let segmentSamples = Int(sampleRate * 12.0)
        let earlyRefStart = overlapStart + Int(sampleRate * 4.0)
        let lateRefStart = overlapEnd - segmentSamples - Int(sampleRate * 4.0)
        guard lateRefStart > earlyRefStart + Int(sampleRate * 30.0) else { return nil }

        let earlyTgtStart = earlyRefStart - baseSamples
        let lateTgtStart = lateRefStart - baseSamples
        guard earlyTgtStart >= 0, earlyTgtStart + segmentSamples <= target.count,
              lateTgtStart >= 0, lateTgtStart + segmentSamples <= target.count else { return nil }

        let earlySliceRef = Array(reference[earlyRefStart..<(earlyRefStart + segmentSamples)])
        let earlySliceTgt = Array(target[earlyTgtStart..<(earlyTgtStart + segmentSamples)])
        let lateSliceRef = Array(reference[lateRefStart..<(lateRefStart + segmentSamples)])
        let lateSliceTgt = Array(target[lateTgtStart..<(lateTgtStart + segmentSamples)])

        let earlyLag = refineLagPCM(reference: earlySliceRef, target: earlySliceTgt, coarseLagSeconds: 0, sampleRate: sampleRate, searchRadiusSeconds: 0.04)
        let lateLag = refineLagPCM(reference: lateSliceRef, target: lateSliceTgt, coarseLagSeconds: 0, sampleRate: sampleRate, searchRadiusSeconds: 0.04)
        let spanSeconds = Double(lateRefStart - earlyRefStart) / sampleRate
        let ppm = ((lateLag - earlyLag) / spanSeconds) * 1_000_000.0
        return abs(ppm) <= 5_000 ? ppm : nil
    }

    // MARK: - Music Beat Detection (Spectral/Energy Onset + BPM Autocorrelation)

    struct BeatPoint: Codable, Hashable {
        var timelineTime: Double
        var sourceTime: Double
        var strength: Double
    }

    struct BeatDetectionResult: Codable, Hashable {
        var clipID: UUID
        var clipName: String
        var bpm: Double
        var beats: [BeatPoint]
    }

    static func detectBeats(in clip: Clip, sensitivity: Double = 0.5) async throws -> BeatDetectionResult {
        let sampleRate = 16_000.0
        let pcm = try await extractMonoPCM(for: clip, sampleRate: sampleRate, maxSeconds: 900)
        let hop = 320 // 20 ms -> 50 Hz onset curve
        let hopRate = sampleRate / Double(hop)
        let frameCount = pcm.count / hop
        guard frameCount >= 16 else {
            throw ProposalError.invalid("片段音频过短，无法检测节拍。")
        }

        // Compute log-RMS energy envelope and positive onset flux
        var energy = [Float](repeating: 0, count: frameCount)
        pcm.withUnsafeBufferPointer { buf in
            guard let base = buf.baseAddress else { return }
            for i in 0..<frameCount {
                var rms: Float = 0
                vDSP_rmsqv(base.advanced(by: i * hop), 1, &rms, vDSP_Length(hop))
                energy[i] = log1p(rms * 32.0)
            }
        }
        var onset = [Float](repeating: 0, count: frameCount)
        for i in 1..<frameCount {
            onset[i] = max(0, energy[i] - energy[i - 1])
        }

        // Estimate dominant BPM in [60, 180] via onset autocorrelation
        let minLag = max(1, Int((60.0 / 180.0 * hopRate).rounded())) // ~17 frames
        let maxLag = min(frameCount / 2, Int((60.0 / 60.0 * hopRate).rounded())) // ~50 frames
        var bestLag = Int((60.0 / 120.0 * hopRate).rounded())
        var bestAutoCorr: Double = -1
        if maxLag > minLag {
            for lag in minLag...maxLag {
                var sum: Double = 0
                let n = frameCount - lag
                for i in 0..<n {
                    sum += Double(onset[i]) * Double(onset[i + lag])
                }
                let score = sum / Double(max(1, n))
                if score > bestAutoCorr {
                    bestAutoCorr = score
                    bestLag = lag
                }
            }
        }
        let bpm = ((60.0 * hopRate / Double(max(1, bestLag))) * 10).rounded() / 10
        let beatPeriod = 60.0 / max(40, bpm)
        let minSpacingFrames = max(8, Int((beatPeriod * 0.55 * hopRate).rounded()))

        // Adaptive local-window peak picking
        let clampedSens = min(1.0, max(0.0, sensitivity))
        let sigmaMultiplier = Float(1.65 - clampedSens * 1.15) // sensitivity 0.5 -> ~1.075 std above local mean
        let maxOnset = max(1e-5, onset.max() ?? 1)
        let windowRadius = 25 // ±0.5s local window
        var pickedFrames: [(frame: Int, strength: Double)] = []
        var lastPicked = -minSpacingFrames

        for i in 2..<(frameCount - 2) {
            let v = onset[i]
            guard v > 0.015 * maxOnset else { continue }
            guard v >= onset[i - 1], v >= onset[i + 1], v >= onset[i - 2], v >= onset[i + 2] else { continue }
            guard i - lastPicked >= minSpacingFrames else { continue }

            let lo = max(0, i - windowRadius)
            let hi = min(frameCount, i + windowRadius + 1)
            var sum: Float = 0
            for j in lo..<hi { sum += onset[j] }
            let mean = sum / Float(hi - lo)
            var varSum: Float = 0
            for j in lo..<hi { let d = onset[j] - mean; varSum += d * d }
            let std = sqrt(varSum / Float(hi - lo))
            if v >= mean + sigmaMultiplier * std {
                pickedFrames.append((i, Double(min(1.0, v / maxOnset))))
                lastPicked = i
                if pickedFrames.count >= 500 { break }
            }
        }

        let rate = clip.effectiveSpeed
        let timelineOffset = clip.position ?? 0
        let beats = pickedFrames.map { entry -> BeatPoint in
            let localSec = Double(entry.frame) / hopRate
            let srcTime = ((clip.start + localSec) * 1000).rounded() / 1000
            let tlTime = ((timelineOffset + localSec / rate) * 1000).rounded() / 1000
            return BeatPoint(timelineTime: tlTime, sourceTime: srcTime, strength: (entry.strength * 100).rounded() / 100)
        }

        return BeatDetectionResult(clipID: clip.id, clipName: clip.name, bpm: bpm, beats: beats)
    }

    // MARK: - Offline Voice Isolation & Audio FX Processor (AVAudioEngine + Adaptive Expander)

    /// Renders non-destructive Voice Isolation (rumble/hiss removal + adaptive noise gate/dereverb)
    /// and 3-band EQ / Dynamics Compressor / Reverb for the full source clip into a zero-latency `.caf` file.
    static func renderAudioEffects(for clip: Clip, settings: AudioEffectSettings, outputDirectory: URL? = nil) async throws -> URL {
        guard settings.isValid else {
            throw ProposalError.invalid("音频效果参数超出有效范围。")
        }
        let asset = AVURLAsset(url: clip.url)
        guard let audioTrack = try await asset.loadTracks(withMediaType: .audio).first else {
            throw ProposalError.invalid("片段「\(clip.name)」不包含可处理的音频轨道。")
        }

        // 1. Decode full source audio to 48 kHz stereo Float32 PCM
        let sampleRate = 48_000.0
        let channels = 2
        let readerSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: channels,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let reader = try AVAssetReader(asset: asset)
        let output = AVAssetReaderTrackOutput(track: audioTrack, outputSettings: readerSettings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else { throw ProposalError.invalid("无法读取源音频。") }
        reader.add(output)
        guard reader.startReading() else { throw ProposalError.invalid("读取源音频失败。") }

        var interleaved: [Float] = []
        while reader.status == .reading, let sampleBuffer = output.copyNextSampleBuffer() {
            try Task.checkCancellation()
            guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
            let byteCount = CMBlockBufferGetDataLength(block)
            let count = byteCount / MemoryLayout<Float>.size
            guard count > 0 else { continue }
            var chunk = [Float](repeating: 0, count: count)
            let status = chunk.withUnsafeMutableBytes { ptr -> OSStatus in
                guard let base = ptr.baseAddress else { return -1 }
                return CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: count * MemoryLayout<Float>.size, destination: base)
            }
            if status == kCMBlockBufferNoErr {
                interleaved.append(contentsOf: chunk)
            }
        }
        let totalFrames = interleaved.count / channels
        guard totalFrames > 0 else { throw ProposalError.invalid("源音频为空。") }

        // 2. Build non-interleaved AVAudioPCMBuffer for AVAudioEngine offline processing
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: AVAudioChannelCount(channels)),
              let inputBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalFrames)),
              let channelData = inputBuffer.floatChannelData else {
            throw ProposalError.invalid("无法创建音频处理缓冲区。")
        }
        inputBuffer.frameLength = AVAudioFrameCount(totalFrames)
        let leftDst = channelData[0]
        let rightDst = channelData[1]
        for i in 0..<totalFrames {
            leftDst[i] = interleaved[i * 2]
            rightDst[i] = interleaved[i * 2 + 1]
        }

        // 3. Configure AVAudioEngine offline chain: Player -> EQ (5-band) -> Delay -> Reverb -> MainMixer
        let engine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()
        let eq = AVAudioUnitEQ(numberOfBands: 5)
        let delay = AVAudioUnitDelay()
        delay.delayTime = 0.24
        delay.feedback = 28
        delay.lowPassCutoff = 4800
        delay.wetDryMix = Float(settings.effectiveDelayWet * 50.0)
        let reverb = AVAudioUnitReverb()
        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = Float(settings.reverbWet * 55.0)

        let isoStrength = settings.voiceIsolation ? Float(settings.voiceIsolationStrength) : 0
        // Band 0: High-pass rumble / AC hum filter
        eq.bands[0].filterType = .highPass
        eq.bands[0].frequency = settings.voiceIsolation ? 95.0 : 20.0
        eq.bands[0].bypass = !settings.voiceIsolation

        // Band 1: Low shelf (120 Hz)
        eq.bands[1].filterType = .lowShelf
        eq.bands[1].frequency = 120.0
        eq.bands[1].gain = Float(settings.eqLowDB) - (settings.voiceIsolation ? 2.5 * isoStrength : 0)
        eq.bands[1].bypass = abs(eq.bands[1].gain) < 0.05

        // Band 2: Mid parametric (1.2 kHz)
        eq.bands[2].filterType = .parametric
        eq.bands[2].frequency = 1200.0
        eq.bands[2].bandwidth = 1.2
        eq.bands[2].gain = Float(settings.eqMidDB)
        eq.bands[2].bypass = abs(eq.bands[2].gain) < 0.05

        // Band 3: Vocal presence clarity (3.2 kHz)
        eq.bands[3].filterType = .parametric
        eq.bands[3].frequency = 3200.0
        eq.bands[3].bandwidth = 1.0
        eq.bands[3].gain = settings.voiceIsolation ? (3.2 * isoStrength) : 0
        eq.bands[3].bypass = !settings.voiceIsolation

        // Band 4: High shelf (8 kHz) or hiss attenuation
        eq.bands[4].filterType = settings.voiceIsolation && abs(settings.eqHighDB) < 0.1 ? .lowPass : .highShelf
        eq.bands[4].frequency = settings.voiceIsolation && abs(settings.eqHighDB) < 0.1 ? 9800.0 : 8000.0
        eq.bands[4].gain = Float(settings.eqHighDB)
        eq.bands[4].bypass = !settings.voiceIsolation && abs(settings.eqHighDB) < 0.05

        engine.attach(playerNode)
        engine.attach(eq)
        engine.attach(delay)
        engine.attach(reverb)
        engine.connect(playerNode, to: eq, format: format)
        engine.connect(eq, to: delay, format: format)
        engine.connect(delay, to: reverb, format: format)
        engine.connect(reverb, to: engine.mainMixerNode, format: format)

        let maxBlockFrames: AVAudioFrameCount = 4096
        try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: maxBlockFrames)
        try engine.start()
        scheduleOfflineBuffer(inputBuffer, on: playerNode)
        playerNode.play()

        var renderedLeft = [Float]()
        var renderedRight = [Float]()
        renderedLeft.reserveCapacity(totalFrames)
        renderedRight.reserveCapacity(totalFrames)

        guard let renderBuffer = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: maxBlockFrames) else {
            throw ProposalError.invalid("无法分配离线音频渲染缓冲区。")
        }

        var remaining = totalFrames
        while remaining > 0 {
            try Task.checkCancellation()
            let toRender = AVAudioFrameCount(min(Int(maxBlockFrames), remaining))
            let status = try engine.renderOffline(toRender, to: renderBuffer)
            if status == .error { throw ProposalError.invalid("离线音频效果渲染失败。") }
            let produced = Int(renderBuffer.frameLength)
            if let data = renderBuffer.floatChannelData, produced > 0 {
                renderedLeft.append(contentsOf: UnsafeBufferPointer(start: data[0], count: produced))
                renderedRight.append(contentsOf: UnsafeBufferPointer(start: data[1], count: produced))
            }
            remaining -= max(1, produced)
        }
        playerNode.stop()
        engine.stop()

        // 4. Adaptive Voice Isolation (noise floor estimation + smooth downward expander / dereverb)
        if settings.voiceIsolation && isoStrength > 0.01 {
            applyVoiceIsolationExpander(left: &renderedLeft, right: &renderedRight, sampleRate: sampleRate, strength: isoStrength)
        }

        // 5. Soft-knee Dynamics Compressor + Makeup Gain (if enabled)
        if settings.compressorAmount > 0.01 {
            applySoftCompressor(left: &renderedLeft, right: &renderedRight, sampleRate: sampleRate, amount: Float(settings.compressorAmount))
        }

        // 6. Write zero-priming-delay 16-bit LinearPCM `.caf` file so timeline sync stays sample-accurate
        let targetDir: URL
        if let outputDirectory {
            targetDir = outputDirectory
        } else {
            targetDir = try StoragePaths.root().appendingPathComponent("Processed Audio", isDirectory: true)
        }
        try FileManager.default.createDirectory(at: targetDir, withIntermediateDirectories: true)
        let outURL = targetDir.appendingPathComponent("afx-\(clip.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(6)).caf")

        let writeSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: channels,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]
        let outFile = try AVAudioFile(forWriting: outURL, settings: writeSettings, commonFormat: .pcmFormatFloat32, interleaved: false)
        let finalCount = min(renderedLeft.count, renderedRight.count)
        let chunkFrames = 8192
        var offset = 0
        while offset < finalCount {
            let n = min(chunkFrames, finalCount - offset)
            guard let chunkBuf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(n)),
                  let dst = chunkBuf.floatChannelData else { break }
            chunkBuf.frameLength = AVAudioFrameCount(n)
            for i in 0..<n {
                dst[0][i] = max(-0.99, min(0.99, renderedLeft[offset + i]))
                dst[1][i] = max(-0.99, min(0.99, renderedRight[offset + i]))
            }
            try outFile.write(from: chunkBuf)
            offset += n
        }
        return outURL
    }

    private static func scheduleOfflineBuffer(_ buffer: AVAudioPCMBuffer, on player: AVAudioPlayerNode) {
        player.scheduleBuffer(buffer)
    }

    private static func applyVoiceIsolationExpander(left: inout [Float], right: inout [Float], sampleRate: Double, strength: Float) {
        let count = min(left.count, right.count)
        let hop = Int(sampleRate * 0.02) // 20 ms windows for noise floor estimation
        let windows = count / max(1, hop)
        guard windows >= 4 else { return }

        var rmsValues = [Float](repeating: 0, count: windows)
        for w in 0..<windows {
            let start = w * hop
            var sumSq: Float = 0
            for i in start..<(start + hop) {
                let m = 0.5 * (left[i] + right[i])
                sumSq += m * m
            }
            rmsValues[w] = sqrt(sumSq / Float(hop))
        }
        let sorted = rmsValues.sorted()
        // Estimate ambient noise floor from 15th percentile and speech level from 85th percentile
        let noiseFloor = sorted[Int(Double(sorted.count - 1) * 0.15)]
        let speechLevel = sorted[Int(Double(sorted.count - 1) * 0.85)]
        guard speechLevel > noiseFloor * 1.4 else { return }

        let threshold = noiseFloor * 2.2 + (speechLevel - noiseFloor) * 0.08
        let minGain = pow(10.0, (-22.0 * strength) / 20.0) // up to -22 dB background suppression
        let attackCoeff = Float(exp(-1.0 / (0.006 * sampleRate)))
        let releaseCoeff = Float(exp(-1.0 / (0.090 * sampleRate)))
        let envCoeff = Float(exp(-1.0 / (0.015 * sampleRate)))

        var env: Float = 0
        var gain: Float = 1.0
        for i in 0..<count {
            let level = max(abs(left[i]), abs(right[i]))
            env = envCoeff * env + (1.0 - envCoeff) * level
            let targetGain: Float
            if env >= threshold {
                targetGain = 1.0
            } else {
                let ratio = max(0, env / max(1e-6, threshold))
                let shaped = pow(ratio, 1.8)
                targetGain = minGain + (1.0 - minGain) * shaped
            }
            let coeff = targetGain > gain ? attackCoeff : releaseCoeff
            gain = coeff * gain + (1.0 - coeff) * targetGain
            left[i] *= gain
            right[i] *= gain
        }
    }

    private static func applySoftCompressor(left: inout [Float], right: inout [Float], sampleRate: Double, amount: Float) {
        let count = min(left.count, right.count)
        let thresholdDB: Float = -10.0 - amount * 16.0 // -10 dB down to -26 dB
        let ratio: Float = 1.0 + amount * 5.0          // 1:1 up to 6:1
        let makeupGain = pow(10.0, (amount * 4.5) / 20.0)
        let attackCoeff = Float(exp(-1.0 / (0.008 * sampleRate)))
        let releaseCoeff = Float(exp(-1.0 / (0.120 * sampleRate)))

        var env: Float = 0
        for i in 0..<count {
            let level = max(abs(left[i]), abs(right[i]))
            let coeff = level > env ? attackCoeff : releaseCoeff
            env = coeff * env + (1.0 - coeff) * level
            let db = 20.0 * log10(max(env, 1e-5))
            var gainDB: Float = 0
            if db > thresholdDB {
                gainDB = (thresholdDB - db) * (1.0 - 1.0 / ratio)
            }
            let linear = pow(10.0, gainDB / 20.0) * makeupGain
            // Soft tanh limiter to prevent digital clipping
            left[i] = tanh(left[i] * linear)
            right[i] = tanh(right[i] * linear)
        }
    }

    // MARK: - Smart Filler Word Cleanup (clean_script)

    struct FillerSpan: Codable, Hashable {
        var timelineStart: Double
        var timelineEnd: Double
        var word: String
    }

    static let defaultFillerWords: Set<String> = [
        "嗯", "啊", "呃", "额", "哦", "唉", "哎", "那个", "这个", "就是", "就是说", "然后呢", "对吧", "其实吧",
        "um", "uh", "erm", "ah", "er", "like", "you know", "basically", "actually"
    ]

    /// Detects spoken filler words in a clip's timed transcript for one-click ripple removal.
    static func detectFillerWords(in clip: Clip, transcripts: [TimedTranscript],
                                  extraFillers: [String] = []) -> [FillerSpan] {
        guard let transcript = transcripts.first(where: { $0.source == clip.url }) else { return [] }
        let fillers = defaultFillerWords.union(extraFillers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        let punct = CharacterSet.punctuationCharacters.union(.whitespacesAndNewlines)
        var hits: [FillerSpan] = []
        for seg in transcript.timelineSegments(for: clip) {
            let clean = seg.text.trimmingCharacters(in: punct).lowercased()
            guard !clean.isEmpty, fillers.contains(clean), seg.end - seg.start >= 0.06, seg.end - seg.start <= 1.8 else { continue }
            hits.append(FillerSpan(
                timelineStart: (seg.start * 1000).rounded() / 1000,
                timelineEnd: (seg.end * 1000).rounded() / 1000,
                word: seg.text
            ))
        }
        return hits
    }

    // MARK: - AI Face-Tracking Auto-Reframe (Vision -> Smooth ClipKeyframes)

    /// Samples faces across a video clip via Apple Vision and generates smooth `ClipKeyframe` pan/zoom tracks
    /// so the main speaker stays centered (especially useful for 9:16 portrait or 1:1 square reframing).
    static func generateFaceTrackingKeyframes(for clip: Clip, sampleInterval: Double = 0.75,
                                              targetZoom: Double = 1.15) async throws -> [ClipKeyframe] {
        let asset = AVURLAsset(url: clip.url)
        guard try await asset.loadTracks(withMediaType: .video).first != nil else {
            throw ProposalError.invalid("该片段不包含视频轨，无法执行人脸追踪。")
        }
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 480, height: 480)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.15, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.15, preferredTimescale: 600)

        let rate = clip.effectiveSpeed
        let clipLen = clip.length
        let step = max(0.35, min(3.0, sampleInterval))
        let count = max(2, min(40, Int(ceil(clipLen / step)) + 1))

        var rawPoints: [(time: Double, cx: Double, cy: Double)] = []
        for i in 0..<count {
            try Task.checkCancellation()
            let elapsed = min(clipLen, Double(i) * step)
            let srcSec = min(clip.end - 0.02, clip.start + elapsed * rate)
            let cmTime = CMTime(seconds: max(0, srcSec), preferredTimescale: 600)
            guard let cgImage = try? await generator.image(at: cmTime).image else { continue }
            let faces = detectFaces(in: cgImage)
            if let primary = faces.max(by: { ($0.width * $0.height) < ($1.width * $1.height) }) {
                rawPoints.append((elapsed, primary.x + primary.width / 2, primary.y + primary.height / 2))
            }
        }
        guard !rawPoints.isEmpty else {
            throw ProposalError.invalid("未在视频画面中检测到清晰人脸。")
        }

        // Exponentially smooth face centers to prevent jitter and map to [-0.35, 0.35] offset
        let zoom = min(2.0, max(1.0, targetZoom))
        var smoothX = rawPoints[0].cx
        var smoothY = rawPoints[0].cy
        var keyframes: [ClipKeyframe] = []
        for pt in rawPoints {
            smoothX = smoothX * 0.55 + pt.cx * 0.45
            smoothY = smoothY * 0.55 + pt.cy * 0.45
            let offX = max(-0.35, min(0.35, (0.5 - smoothX) * 0.85))
            let offY = max(-0.35, min(0.35, (0.5 - smoothY) * 0.65))
            keyframes.append(ClipKeyframe(
                time: (pt.time * 100).rounded() / 100,
                opacity: nil,
                zoom: zoom,
                offsetX: (offX * 1000).rounded() / 1000,
                offsetY: (offY * 1000).rounded() / 1000,
                rotation: nil
            ))
        }
        return keyframes
    }

    // MARK: - Audio Loudness Measurement & Normalization (-14 LUFS / -16 LUFS)

    struct LoudnessReport: Codable, Hashable {
        var integratedDB: Double
        var peakDB: Double
        var gainAppliedDB: Double
        var outputURL: URL
    }

    /// Measures integrated RMS loudness and normalizes a clip's audio offline to `targetDB` (e.g. -14 dB)
    /// with a transparent soft limiter, returning a zero-latency `.caf` file.
    static func normalizeLoudness(for clip: Clip, targetDB: Double = -14.0, outputDirectory: URL? = nil) async throws -> LoudnessReport {
        let pcm = try await extractMonoPCM(for: clip, sampleRate: 16_000, maxSeconds: 1800)
        guard !pcm.isEmpty else { throw ProposalError.invalid("片段音频为空，无法测量响度。") }
        var rms: Float = 0
        var peak: Float = 0
        vDSP_rmsqv(pcm, 1, &rms, vDSP_Length(pcm.count))
        vDSP_maxmgv(pcm, 1, &peak, vDSP_Length(pcm.count))
        let integratedDB = 20.0 * log10(max(Double(rms), 1e-5))
        let peakDB = 20.0 * log10(max(Double(peak), 1e-5))
        let clampedTarget = min(-6.0, max(-24.0, targetDB))
        let neededGainDB = min(18.0, max(-18.0, clampedTarget - integratedDB))

        // Render full 48 kHz stereo normalized audio with soft limiting
        let asset = AVURLAsset(url: clip.processedAudioURL ?? clip.url)
        guard let audioTrack = try await asset.loadTracks(withMediaType: .audio).first else {
            throw ProposalError.invalid("片段不包含可处理的音频轨道。")
        }
        let sampleRate = 48_000.0
        let reader = try AVAssetReader(asset: asset)
        let output = AVAssetReaderTrackOutput(track: audioTrack, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ])
        guard reader.canAdd(output) else { throw ProposalError.invalid("无法读取音频流。") }
        reader.add(output)
        guard reader.startReading() else { throw ProposalError.invalid("读取音频流失败。") }

        let linearGain = Float(pow(10.0, neededGainDB / 20.0))
        var left: [Float] = []
        var right: [Float] = []
        while reader.status == .reading, let sb = output.copyNextSampleBuffer() {
            try Task.checkCancellation()
            guard let block = CMSampleBufferGetDataBuffer(sb) else { continue }
            let count = CMBlockBufferGetDataLength(block) / MemoryLayout<Float>.size
            guard count >= 2 else { continue }
            var buf = [Float](repeating: 0, count: count)
            let st = buf.withUnsafeMutableBytes { ptr -> OSStatus in
                guard let base = ptr.baseAddress else { return -1 }
                return CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: count * MemoryLayout<Float>.size, destination: base)
            }
            if st == kCMBlockBufferNoErr {
                for i in stride(from: 0, to: count - 1, by: 2) {
                    left.append(tanh(buf[i] * linearGain))
                    right.append(tanh(buf[i + 1] * linearGain))
                }
            }
        }
        let dir = try outputDirectory ?? StoragePaths.root().appendingPathComponent("Processed Audio", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let outURL = dir.appendingPathComponent("norm-\(clip.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(6)).caf")
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else {
            throw ProposalError.invalid("无法创建标准化音频格式。")
        }
        let outFile = try AVAudioFile(forWriting: outURL, settings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ], commonFormat: .pcmFormatFloat32, interleaved: false)
        var offset = 0
        while offset < left.count {
            let n = min(8192, left.count - offset)
            guard let pcmBuf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(n)),
                  let dst = pcmBuf.floatChannelData else { break }
            pcmBuf.frameLength = AVAudioFrameCount(n)
            for i in 0..<n {
                dst[0][i] = max(-0.99, min(0.99, left[offset + i]))
                dst[1][i] = max(-0.99, min(0.99, right[offset + i]))
            }
            try outFile.write(from: pcmBuf)
            offset += n
        }
        return LoudnessReport(
            integratedDB: (integratedDB * 10).rounded() / 10,
            peakDB: (peakDB * 10).rounded() / 10,
            gainAppliedDB: (neededGainDB * 10).rounded() / 10,
            outputURL: outURL
        )
    }

    // MARK: - Project Health Validator (validate_project) & System Fonts (search_fonts)

    struct ValidationIssue: Codable, Hashable, Identifiable {
        var id = UUID()
        var severity: String // "error" | "warning"
        var category: String
        var message: String
    }

    static func validateProject(_ doc: ProjectDocument) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        let fm = FileManager.default
        let allClips = doc.clips + (doc.otherSequences ?? []).flatMap(\.clips)
        var checkedURLs = Set<URL>()

        for clip in allClips {
            if !checkedURLs.contains(clip.url) {
                checkedURLs.insert(clip.url)
                if !fm.fileExists(atPath: clip.url.path) {
                    issues.append(ValidationIssue(severity: "error", category: "missing_media",
                                                  message: "素材文件缺失或已移动：\(clip.name)（可在媒体库右键「重新链接媒体…」修复）"))
                }
            }
            if let lut = clip.lutURL, !fm.fileExists(atPath: lut.path) {
                issues.append(ValidationIssue(severity: "warning", category: "missing_lut",
                                              message: "片段「\(clip.name)」引用的 .cube LUT 文件缺失：\(lut.lastPathComponent)"))
            }
            if let proc = clip.processedAudioURL, !fm.fileExists(atPath: proc.path) {
                issues.append(ValidationIssue(severity: "warning", category: "missing_processed_audio",
                                              message: "片段「\(clip.name)」的离线音效缓存缺失，将自动回退到原始音频。"))
            }
            if !clip.isValid {
                issues.append(ValidationIssue(severity: "error", category: "invalid_clip",
                                              message: "片段「\(clip.name)」时间范围或属性无效。"))
            }
        }

        // Check overlapping clips on the same track in active sequence
        let byTrack = Dictionary(grouping: Timeline.positioned(doc.clips), by: \.track)
        for (lane, list) in byTrack {
            let sorted = list.sorted { ($0.position ?? 0) < ($1.position ?? 0) }
            for i in 0..<max(0, sorted.count - 1) {
                let a = sorted[i], b = sorted[i + 1]
                let aEnd = (a.position ?? 0) + a.length
                let bStart = b.position ?? 0
                if aEnd > bStart + 0.02 {
                    let laneName = lane > 0 ? "V\(lane)" : "A\(-lane)"
                    issues.append(ValidationIssue(
                        severity: "warning", category: "track_overlap",
                        message: "轨道 \(laneName) 存在片段重叠：「\(a.name)」与「\(b.name)」在 \(String(format: "%.2fs", bStart)) 处重叠。"
                    ))
                }
            }
        }
        return issues
    }

    static func searchSystemFonts(query: String = "") -> [String] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let families = (CTFontManagerCopyAvailableFontFamilyNames() as? [String] ?? []).sorted()
        guard !q.isEmpty else { return Array(families.prefix(60)) }
        return Array(families.filter { $0.localizedCaseInsensitiveContains(q) }.prefix(60))
    }
}
