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
}
