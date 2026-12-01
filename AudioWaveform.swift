import AVFoundation

actor AudioWaveform {
    struct Key: Hashable, Sendable {
        let url: URL
        let start: Double
        let end: Double
    }

    static let shared = AudioWaveform()
    private var cache: [Key: [Float]] = [:]
    private var order: [Key] = []
    private var pending: [Key: Task<[Float], Never>] = [:]

    func peaks(for key: Key) async -> [Float] {
        if let values = cache[key] { return values }
        if let task = pending[key] { return await task.value }
        let task = Task.detached(priority: .utility) {
            (try? await Self.sample(key)) ?? []
        }
        pending[key] = task
        let values = await task.value
        pending[key] = nil
        cache[key] = values
        order.append(key)
        if order.count > 96 { cache.removeValue(forKey: order.removeFirst()) }
        return values
    }

    private static func sample(_ key: Key) async throws -> [Float] {
        let length = key.end - key.start
        guard key.start.isFinite, length.isFinite, length > 0 else { return [] }
        let asset = AVURLAsset(url: key.url)
        guard let track = try await asset.loadTracks(withMediaType: .audio).first else { return [] }
        let reader = try AVAssetReader(asset: asset)
        reader.timeRange = CMTimeRange(start: CMTime(seconds: key.start, preferredTimescale: 60_000),
                                       duration: CMTime(seconds: length, preferredTimescale: 60_000))
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ])
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else { return [] }
        reader.add(output)
        guard reader.startReading() else { return [] }
        defer { if reader.status == .reading { reader.cancelReading() } }

        var peaks = [Float](repeating: 0, count: 320)
        var storage: [Int16] = []
        while let buffer = output.copyNextSampleBuffer() {
            let start = CMSampleBufferGetPresentationTimeStamp(buffer).seconds
            guard start.isFinite, let data = CMSampleBufferGetDataBuffer(buffer),
                  let description = CMSampleBufferGetFormatDescription(buffer),
                  let format = CMAudioFormatDescriptionGetStreamBasicDescription(description)?.pointee,
                  format.mChannelsPerFrame > 0, format.mSampleRate.isFinite, format.mSampleRate > 0 else { continue }
            let bytes = CMBlockBufferGetDataLength(data)
            let size = bytes / MemoryLayout<Int16>.stride
            guard bytes > 0, bytes % MemoryLayout<Int16>.stride == 0 else { continue }
            if storage.count < size { storage = [Int16](repeating: 0, count: size) }
            let result = storage.withUnsafeMutableBytes { raw in
                CMBlockBufferCopyDataBytes(data, atOffset: 0, dataLength: bytes, destination: raw.baseAddress!)
            }
            guard result == kCMBlockBufferNoErr else { continue }
            let channels = Int(format.mChannelsPerFrame)
            let frames = min(size / channels, CMSampleBufferGetNumSamples(buffer))
            for frame in stride(from: 0, to: frames, by: max(1, frames / 256)) {
                let time = start - key.start + Double(frame) / format.mSampleRate
                guard time >= 0, time < length else { continue }
                let index = min(peaks.count - 1, Int(time / length * Double(peaks.count)))
                let offset = frame * channels
                for channel in 0..<channels {
                    peaks[index] = max(peaks[index], Float(abs(Int(storage[offset + channel]))) / 32_768)
                }
            }
        }
        guard reader.status == .completed else { return [] }
        return peaks.map { sqrt($0) }
    }
}
