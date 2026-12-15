import AVFoundation
import CoreGraphics
import CoreImage
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision

extension MediaAnalysis {
    struct DetectedPerson: Codable, Hashable {
        var personID: Int
        var label: String
        var appearanceCount: Int
        var firstSeenTimeline: Double
        var lastSeenTimeline: Double
        var sampleTimestamps: [Double]
        var representativeBox: FaceBox
    }

    struct PeopleDetectionResult {
        var clipID: UUID
        var clipName: String
        var sampledFrames: Int
        var people: [DetectedPerson]
        var contactSheetPNG: Data?
        var contactSheetURL: URL?
    }

    struct MatteSelectionResult {
        var clipID: UUID
        var clipName: String
        var timelineTime: Double
        var sourceTime: Double
        var foregroundCoverage: Double
        var boundingBox: FaceBox
        var previewPNG: Data
        var previewURL: URL
        var recommendedKeyingMode: String
    }

    /// Detects and clusters distinct people across a video clip using Apple Vision face detection + feature print similarity.
    static func detectPeople(in clip: Clip, sampleInterval: Double = 1.0, maxFrames: Int = 24) async throws -> PeopleDetectionResult {
        guard clip.track > 0, clip.audioOnly != true else {
            throw ProposalError.invalid("请选择视频片段进行人物识别。")
        }
        let asset = AVURLAsset(url: clip.url)
        guard try await !asset.loadTracks(withMediaType: .video).isEmpty else {
            throw EditError.missingVideo(clip.name)
        }

        let span = max(0.05, clip.end - clip.start)
        let cappedMax = max(2, min(48, maxFrames))
        let step = max(0.25, sampleInterval, span / Double(cappedMax))
        var sampleTimes: [Double] = []
        var cursor = clip.start + min(0.15, span * 0.1)
        while cursor < clip.end && sampleTimes.count < cappedMax {
            sampleTimes.append(cursor)
            cursor += step
        }
        if sampleTimes.isEmpty { sampleTimes = [clip.start + span * 0.5] }

        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 640, height: 640)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.12, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.12, preferredTimescale: 600)

        struct Cluster {
            var featurePrint: VNFeaturePrintObservation
            var thumbnail: CGImage
            var bestArea: Double
            var representativeBox: FaceBox
            var timestamps: [Double]
        }

        let rate = clip.effectiveSpeed
        let offset = clip.position ?? 0
        var clusters: [Cluster] = []
        var sampledCount = 0

        for srcTime in sampleTimes {
            try Task.checkCancellation()
            let cm = CMTime(seconds: srcTime, preferredTimescale: 600)
            guard let cgImage = (try? await generator.image(at: cm))?.image else { continue }
            sampledCount += 1
            let timelineTime = (((srcTime - clip.start) / rate + offset) * 100).rounded() / 100

            let faceReq = VNDetectFaceRectanglesRequest()
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([faceReq])
            let observations = (faceReq.results ?? []).prefix(6)

            for obs in observations {
                let b = obs.boundingBox
                let imgW = CGFloat(cgImage.width)
                let imgH = CGFloat(cgImage.height)
                let padX = b.width * 0.18
                let padY = b.height * 0.22
                let rectX = max(0, (b.origin.x - padX) * imgW)
                let rectY = max(0, (1.0 - b.origin.y - b.height - padY) * imgH)
                let rectW = min(imgW - rectX, (b.width + padX * 2) * imgW)
                let rectH = min(imgH - rectY, (b.height + padY * 2) * imgH)
                guard rectW >= 24, rectH >= 24,
                      let crop = cgImage.cropping(to: CGRect(x: rectX, y: rectY, width: rectW, height: rectH)) else {
                    continue
                }

                let fpReq = VNGenerateImageFeaturePrintRequest()
                try? VNImageRequestHandler(cgImage: crop, options: [:]).perform([fpReq])
                guard let fp = fpReq.results?.first as? VNFeaturePrintObservation else { continue }

                let faceBox = FaceBox(
                    x: (Double(b.origin.x) * 1000).rounded() / 1000,
                    y: (Double(1.0 - b.origin.y - b.height) * 1000).rounded() / 1000,
                    width: (Double(b.width) * 1000).rounded() / 1000,
                    height: (Double(b.height) * 1000).rounded() / 1000
                )
                let area = Double(b.width * b.height)

                var matchedIdx: Int?
                var bestDist: Float = 0.62
                for idx in clusters.indices {
                    var dist: Float = 999
                    try? fp.computeDistance(&dist, to: clusters[idx].featurePrint)
                    if dist < bestDist {
                        bestDist = dist
                        matchedIdx = idx
                    }
                }

                if let idx = matchedIdx {
                    clusters[idx].timestamps.append(timelineTime)
                    if area > clusters[idx].bestArea {
                        clusters[idx].bestArea = area
                        clusters[idx].thumbnail = crop
                        clusters[idx].representativeBox = faceBox
                    }
                } else if clusters.count < 12 {
                    clusters.append(Cluster(
                        featurePrint: fp,
                        thumbnail: crop,
                        bestArea: area,
                        representativeBox: faceBox,
                        timestamps: [timelineTime]
                    ))
                }
            }
        }

        // Sort clusters by appearance count descending
        clusters.sort { $0.timestamps.count > $1.timestamps.count }

        let people: [DetectedPerson] = clusters.enumerated().map { idx, cluster in
            let sortedTimes = cluster.timestamps.sorted()
            return DetectedPerson(
                personID: idx + 1,
                label: "Person \(idx + 1)",
                appearanceCount: sortedTimes.count,
                firstSeenTimeline: sortedTimes.first ?? offset,
                lastSeenTimeline: sortedTimes.last ?? offset,
                sampleTimestamps: Array(sortedTimes.prefix(20)),
                representativeBox: cluster.representativeBox
            )
        }

        // Render face contact sheet PNG if at least one person was found
        var sheetPNG: Data?
        var sheetURL: URL?
        if !clusters.isEmpty {
            let cols = min(4, clusters.count)
            let rows = Int(ceil(Double(clusters.count) / Double(cols)))
            let tileW = 220
            let tileH = 256
            let w = cols * tileW
            let h = rows * tileH
            if let space = CGColorSpace(name: CGColorSpace.sRGB),
               let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                   space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
                ctx.setFillColor(CGColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1))
                ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
                let font = CTFontCreateWithName("Menlo" as CFString, 13, nil)
                for (i, cluster) in clusters.enumerated() {
                    let col = i % cols
                    let row = i / cols
                    let cellX = CGFloat(col * tileW)
                    let cellY = CGFloat((rows - 1 - row) * tileH)
                    let imgBox = CGRect(x: cellX + 10, y: cellY + 34, width: CGFloat(tileW - 20), height: CGFloat(tileH - 44))
                    let iw = CGFloat(cluster.thumbnail.width)
                    let ih = CGFloat(cluster.thumbnail.height)
                    let scale = min(imgBox.width / max(1, iw), imgBox.height / max(1, ih))
                    let drawRect = CGRect(
                        x: imgBox.midX - iw * scale / 2,
                        y: imgBox.midY - ih * scale / 2,
                        width: iw * scale,
                        height: ih * scale
                    )
                    ctx.draw(cluster.thumbnail, in: drawRect)
                    let badge = "Person \(i + 1)  (\(cluster.timestamps.count)x)"
                    let attr = NSAttributedString(string: badge, attributes: [
                        NSAttributedString.Key(kCTFontAttributeName as String): font,
                        NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.95, alpha: 1)
                    ])
                    ctx.textPosition = CGPoint(x: cellX + 12, y: cellY + 10)
                    CTLineDraw(CTLineCreateWithAttributedString(attr), ctx)
                }
                if let outImg = ctx.makeImage(), let png = encodePNG(outImg) {
                    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("WinureChatCutPeople", isDirectory: true)
                    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                    let url = dir.appendingPathComponent("people-\(clip.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(6)).png")
                    try? png.write(to: url, options: .atomic)
                    sheetPNG = png
                    sheetURL = url
                }
            }
        }

        return PeopleDetectionResult(
            clipID: clip.id,
            clipName: clip.name,
            sampledFrames: sampledCount,
            people: people,
            contactSheetPNG: sheetPNG,
            contactSheetURL: sheetURL
        )
    }

    /// Runs on-device Apple Vision person segmentation at a target timeline time, computes foreground coverage and bounding box,
    /// and renders a matte overlay preview PNG.
    static func selectMatteObject(in clip: Clip, at timelineTime: Double? = nil) async throws -> MatteSelectionResult {
        guard clip.track > 0, clip.audioOnly != true else {
            throw ProposalError.invalid("请选择视频或图片片段进行抠像主体分析。")
        }
        let asset = AVURLAsset(url: clip.url)
        guard try await !asset.loadTracks(withMediaType: .video).isEmpty else {
            throw EditError.missingVideo(clip.name)
        }
        let clipStart = clip.position ?? 0
        let targetTimeline = timelineTime ?? (clipStart + clip.length * 0.5)
        let localElapsed = max(0, min(clip.length, targetTimeline - clipStart))
        let srcSec = max(clip.start, min(clip.end - 0.02, clip.start + localElapsed * clip.effectiveSpeed))

        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 720, height: 720)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.05, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.05, preferredTimescale: 600)

        let cgImage = try await generator.image(at: CMTime(seconds: srcSec, preferredTimescale: 600)).image

        let segRequest = VNGeneratePersonSegmentationRequest()
        segRequest.qualityLevel = .balanced
        segRequest.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try handler.perform([segRequest])
        guard let maskBuffer = segRequest.results?.first?.pixelBuffer else {
            throw ProposalError.invalid("未能在该画面中生成主体抠像蒙版。")
        }

        CVPixelBufferLockBaseAddress(maskBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(maskBuffer, .readOnly) }
        let mw = CVPixelBufferGetWidth(maskBuffer)
        let mh = CVPixelBufferGetHeight(maskBuffer)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(maskBuffer)
        var fgCount = 0
        var minX = mw, maxX = 0, minY = mh, maxY = 0
        if let base = CVPixelBufferGetBaseAddress(maskBuffer)?.assumingMemoryBound(to: UInt8.self) {
            for y in 0..<mh {
                let row = base.advanced(by: y * bytesPerRow)
                for x in 0..<mw {
                    if row[x] >= 128 {
                        fgCount += 1
                        if x < minX { minX = x }
                        if x > maxX { maxX = x }
                        if y < minY { minY = y }
                        if y > maxY { maxY = y }
                    }
                }
            }
        }
        let totalPixels = max(1, mw * mh)
        let coverage = (Double(fgCount) / Double(totalPixels) * 1000).rounded() / 1000
        let bbox: FaceBox
        if fgCount > 0 && maxX >= minX && maxY >= minY {
            bbox = FaceBox(
                x: (Double(minX) / Double(mw) * 1000).rounded() / 1000,
                y: (Double(minY) / Double(mh) * 1000).rounded() / 1000,
                width: (Double(maxX - minX + 1) / Double(mw) * 1000).rounded() / 1000,
                height: (Double(maxY - minY + 1) / Double(mh) * 1000).rounded() / 1000
            )
        } else {
            bbox = FaceBox(x: 0, y: 0, width: 0, height: 0)
        }

        // Compose matte preview PNG: original subject over subtle green checkerboard/dark backdrop
        let ciSrc = CIImage(cgImage: cgImage)
        let rawMask = CIImage(cvPixelBuffer: maskBuffer)
        let scaleX = ciSrc.extent.width / max(1, rawMask.extent.width)
        let scaleY = ciSrc.extent.height / max(1, rawMask.extent.height)
        let scaledMask = rawMask.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        let bgColor = CIImage(color: CIColor(red: 0.06, green: 0.14, blue: 0.12, alpha: 1.0)).cropped(to: ciSrc.extent)
        let blended = ciSrc.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: bgColor,
            kCIInputMaskImageKey: scaledMask
        ])
        let ciCtx = CIContext()
        guard let rendered = ciCtx.createCGImage(blended, from: ciSrc.extent),
              let pngData = encodePNG(rendered) else {
            throw ProposalError.invalid("无法生成抠像预览图。")
        }

        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("WinureChatCutMatte", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("matte-\(clip.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(6)).png")
        try pngData.write(to: url, options: .atomic)

        return MatteSelectionResult(
            clipID: clip.id,
            clipName: clip.name,
            timelineTime: (targetTimeline * 100).rounded() / 100,
            sourceTime: (srcSec * 100).rounded() / 100,
            foregroundCoverage: coverage,
            boundingBox: bbox,
            previewPNG: pngData,
            previewURL: url,
            recommendedKeyingMode: KeyingSettings.Mode.portraitCutout.rawValue
        )
    }

    private static func encodePNG(_ image: CGImage) -> Data? {
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(dest, image, nil)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }
}
