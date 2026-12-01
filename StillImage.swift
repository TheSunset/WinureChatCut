import AVFoundation
import CoreVideo
import ImageIO

enum StillImage {
    static func makeClip(from source: URL, seconds: Int = 5, mediaRoot: URL? = nil) async throws -> Clip {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1920
        ]
        guard let decoder = CGImageSourceCreateWithURL(source as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(decoder, 0, options as CFDictionary),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw EditError.invalidClip(source.lastPathComponent)
        }
        let width = image.width + image.width % 2
        let height = image.height + image.height % 2
        let files = FileManager.default
        let support = try mediaRoot ?? StoragePaths.root()
        let directory = support.appendingPathComponent("Still Media", isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent("\(UUID()).mov")
        let writer = try AVAssetWriter(outputURL: destination, fileType: .mov)
        let video = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: width, AVVideoHeightKey: height
        ])
        let adapter = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: video, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: width, kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])
        var finished = false
        defer {
            if !finished {
                if writer.status == .writing { writer.cancelWriting() }
                try? files.removeItem(at: destination)
            }
        }
        guard writer.canAdd(video) else { throw EditError.cannotExport }
        writer.add(video)
        guard writer.startWriting() else { throw writer.error ?? EditError.cannotExport }
        writer.startSession(atSourceTime: .zero)
        guard let pool = adapter.pixelBufferPool else { throw EditError.cannotExport }
        var frame: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &frame) == kCVReturnSuccess, let frame else {
            throw EditError.cannotExport
        }
        CVPixelBufferLockBaseAddress(frame, [])
        let context = CGContext(data: CVPixelBufferGetBaseAddress(frame), width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(frame),
                                space: space, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        context?.setFillColor(CGColor(gray: 0, alpha: 1))
        context?.fill(bounds)
        context?.draw(image, in: bounds)
        CVPixelBufferUnlockBaseAddress(frame, [])
        guard context != nil else { throw EditError.cannotExport }
        let count = max(1, min(30, seconds)) * 30
        for index in 0..<count {
            while !video.isReadyForMoreMediaData {
                guard writer.status == .writing else { throw writer.error ?? EditError.cannotExport }
                try await Task.sleep(for: .milliseconds(5))
            }
            try Task.checkCancellation()
            guard adapter.append(frame, withPresentationTime: CMTime(value: Int64(index), timescale: 30)) else {
                throw writer.error ?? EditError.cannotExport
            }
        }
        writer.endSession(atSourceTime: CMTime(value: Int64(count), timescale: 30))
        video.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? EditError.cannotExport }
        var clip = try await Timeline.inspect(destination)
        clip.title = source.lastPathComponent
        clip.originalURL = source
        finished = true
        return clip
    }
}
