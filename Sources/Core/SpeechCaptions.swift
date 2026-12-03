import AVFoundation
import CryptoKit
import Foundation
import Speech

struct WhisperModelInfo: Identifiable, Hashable {
    var id: String { filename }
    var filename: String
    var url: URL
    var sizeBytes: Int64
    var bundled: Bool

    var displayName: String {
        let lower = filename.lowercased()
        let tag: String
        if lower.contains("large-v3-turbo") { tag = "Large v3 Turbo · 商用高精" }
        else if lower.contains("large-v3") { tag = "Large v3 · 旗舰高精" }
        else if lower.contains("medium") { tag = "Medium · 均衡高精" }
        else if lower.contains("small") { tag = "Small · 轻快均衡" }
        else if lower.contains("base") { tag = "Base · 极速轻量" }
        else if lower.contains("tiny") { tag = "Tiny · 超轻极速" }
        else { tag = filename.replacingOccurrences(of: ".bin", with: "") }
        let mb = Double(sizeBytes) / (1024 * 1024)
        let sizeText = mb >= 1024 ? String(format: "%.2f GB", mb / 1024) : String(format: "%.0f MB", mb)
        return "\(tag)（\(sizeText)\(bundled ? " · 内置" : "")）"
    }
}

private final class ModelDownloadDelegate: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    private let onProgress: @Sendable (Int64, Int64) -> Void
    private let lock = NSLock()
    private var continuation: CheckedContinuation<(URL, URLResponse), Error>?
    private var downloadedFile: URL?
    private var lastResponse: URLResponse?

    init(onProgress: @escaping @Sendable (Int64, Int64) -> Void) {
        self.onProgress = onProgress
    }

    func setContinuation(_ continuation: CheckedContinuation<(URL, URLResponse), Error>) {
        lock.lock()
        self.continuation = continuation
        lock.unlock()
    }

    private func finish(_ result: Result<(URL, URLResponse), Error>) {
        lock.lock()
        let cont = continuation
        continuation = nil
        lock.unlock()
        cont?.resume(with: result)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64, totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        onProgress(totalBytesWritten, totalBytesExpectedToWrite)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        let tempCopy = FileManager.default.temporaryDirectory
            .appendingPathComponent("winure-whisper-dl-\(UUID().uuidString).bin")
        do {
            try FileManager.default.moveItem(at: location, to: tempCopy)
            lock.lock()
            downloadedFile = tempCopy
            lastResponse = downloadTask.response
            lock.unlock()
        } catch {
            finish(.failure(error))
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        lock.lock()
        let file = downloadedFile
        let response = lastResponse ?? task.response
        downloadedFile = nil
        lock.unlock()
        if let error {
            if let file { try? FileManager.default.removeItem(at: file) }
            finish(.failure(error))
        } else if let file, let response {
            finish(.success((file, response)))
        } else {
            finish(.failure(ProposalError.invalid("模型下载失败，请检查网络后重试。")))
        }
    }
}

@MainActor
final class WhisperManager: ObservableObject {
    static let shared = WhisperManager()

    nonisolated static let defaultModelFilename = "ggml-large-v3-turbo-q5_0.bin"
    nonisolated static let defaultModelSHA256 = "394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2"
    nonisolated static let defaultModelURL = URL(
        string: "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin"
    )!
    private nonisolated static let ggmlMagic = Data([0x6c, 0x6d, 0x67, 0x67]) // "ggml"

    @Published private(set) var executableURL: URL?
    @Published private(set) var models: [WhisperModelInfo] = []
    @Published private(set) var isBusy = false
    @Published private(set) var progress: Double?
    @Published private(set) var statusMessage: String?
    @Published private(set) var lastError: String?

    private var activeTask: Task<WhisperModelInfo, Error>?

    var isReady: Bool { executableURL != nil && !models.isEmpty }

    private init() {
        refresh()
    }

    func refresh() {
        executableURL = Self.findExecutable()
        models = Self.discoverModels()
    }

    func selectedModel(preferred: String = "") -> WhisperModelInfo? {
        if models.isEmpty { refresh() }
        if !preferred.isEmpty, let exact = models.first(where: { $0.filename == preferred }) {
            return exact
        }
        return models.first { $0.filename.lowercased().contains("large-v3-turbo") } ?? models.first
    }

    func cancelOperation() {
        guard isBusy else { return }
        statusMessage = "正在取消…"
        activeTask?.cancel()
    }

    @discardableResult
    func downloadDefaultModel() async throws -> WhisperModelInfo {
        guard !isBusy else {
            throw ProposalError.invalid("已有模型下载或导入任务正在进行中。")
        }
        isBusy = true
        progress = nil
        statusMessage = "正在连接模型下载源…"
        lastError = nil

        let task = Task<WhisperModelInfo, Error> {
            let (tempFile, response) = try await Self.downloadFile(from: Self.defaultModelURL) { written, expected in
                Task { @MainActor in
                    guard self.isBusy, self.statusMessage != "正在取消…" else { return }
                    let writtenMB = Double(written) / (1024 * 1024)
                    if expected > 0 {
                        let expectedMB = Double(expected) / (1024 * 1024)
                        let pct = min(1.0, max(0.0, Double(written) / Double(expected)))
                        self.progress = pct
                        self.statusMessage = String(format: "正在下载默认模型 · %.0f%%（%.0f / %.0f MB）", pct * 100, writtenMB, expectedMB)
                    } else {
                        self.progress = nil
                        self.statusMessage = String(format: "正在下载默认模型（已下载 %.0f MB）…", writtenMB)
                    }
                }
            }
            defer { try? FileManager.default.removeItem(at: tempFile) }
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw ProposalError.invalid("模型下载失败，请检查网络后重试。")
            }
            try Task.checkCancellation()
            self.progress = nil
            self.statusMessage = "正在校验模型完整性（SHA-256）…"
            let destination = try await Self.installModelFile(
                from: tempFile,
                destinationFilename: Self.defaultModelFilename,
                expectedSHA256: Self.defaultModelSHA256
            )
            self.refresh()
            guard let installed = self.models.first(where: { $0.filename == destination.lastPathComponent }) else {
                throw ProposalError.invalid("模型安装后未能加载，请重试。")
            }
            return installed
        }

        activeTask = task
        defer {
            activeTask = nil
            isBusy = false
            progress = nil
            statusMessage = nil
        }
        do {
            let result = try await task.value
            lastError = nil
            return result
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                lastError = error.localizedDescription
            }
            throw error
        }
    }

    @discardableResult
    func importModel(from source: URL) async throws -> WhisperModelInfo {
        guard !isBusy else {
            throw ProposalError.invalid("已有模型下载或导入任务正在进行中。")
        }
        guard source.pathExtension.lowercased() == "bin" else {
            throw ProposalError.invalid("请选择 whisper.cpp 支持的 GGML .bin 模型。")
        }
        isBusy = true
        progress = nil
        statusMessage = "正在校验并导入模型…"
        lastError = nil

        let filename = source.lastPathComponent
        let task = Task<WhisperModelInfo, Error> {
            let destination = try await Self.installModelFile(
                from: source,
                destinationFilename: filename,
                expectedSHA256: nil
            )
            self.refresh()
            guard let imported = self.models.first(where: { $0.filename == destination.lastPathComponent }) else {
                throw ProposalError.invalid("模型导入后未能加载，请重试。")
            }
            return imported
        }

        activeTask = task
        defer {
            activeTask = nil
            isBusy = false
            progress = nil
            statusMessage = nil
        }
        do {
            let result = try await task.value
            lastError = nil
            return result
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                lastError = error.localizedDescription
            }
            throw error
        }
    }

    private nonisolated static func downloadFile(
        from url: URL,
        onProgress: @escaping @Sendable (Int64, Int64) -> Void
    ) async throws -> (URL, URLResponse) {
        let delegate = ModelDownloadDelegate(onProgress: onProgress)
        let session = URLSession(configuration: .default, delegate: delegate, delegateQueue: nil)
        let downloadTask = session.downloadTask(with: url)
        return try await withTaskCancellationHandler {
            defer { session.finishTasksAndInvalidate() }
            return try await withCheckedThrowingContinuation { continuation in
                delegate.setContinuation(continuation)
                downloadTask.resume()
            }
        } onCancel: {
            downloadTask.cancel()
            session.invalidateAndCancel()
        }
    }

    private nonisolated static func installModelFile(
        from source: URL,
        destinationFilename: String,
        expectedSHA256: String?
    ) async throws -> URL {
        let worker = Task.detached(priority: .utility) {
            let files = FileManager.default
            let modelsDir = try StoragePaths.root().appendingPathComponent("Models", isDirectory: true)
            try files.createDirectory(at: modelsDir, withIntermediateDirectories: true)

            let staged = modelsDir.appendingPathComponent(".model-\(UUID().uuidString)")
            defer { try? files.removeItem(at: staged) }

            try Task.checkCancellation()
            try files.copyItem(at: source, to: staged)

            let reader = try FileHandle(forReadingFrom: staged)
            defer { try? reader.close() }

            guard let header = try reader.read(upToCount: 4),
                  header == Self.ggmlMagic,
                  let size = try staged.resourceValues(forKeys: [.fileSizeKey]).fileSize,
                  size > 1_000_000 else {
                throw ProposalError.invalid("请选择 whisper.cpp 支持的 GGML .bin 模型。")
            }

            if let expectedSHA256 {
                var hash = SHA256()
                hash.update(data: header)
                while let chunk = try reader.read(upToCount: 1_048_576), !chunk.isEmpty {
                    try Task.checkCancellation()
                    hash.update(data: chunk)
                }
                let digest = hash.finalize().map { String(format: "%02x", $0) }.joined()
                guard digest == expectedSHA256 else {
                    throw ProposalError.invalid("模型校验未通过（SHA-256 不匹配），请重新下载。")
                }
            }

            try Task.checkCancellation()
            let destination = modelsDir.appendingPathComponent(destinationFilename)
            if files.fileExists(atPath: destination.path) {
                _ = try files.replaceItemAt(destination, withItemAt: staged)
            } else {
                try files.moveItem(at: staged, to: destination)
            }
            return destination
        }
        return try await withTaskCancellationHandler(
            operation: { try await worker.value },
            onCancel: { worker.cancel() }
        )
    }

    nonisolated static func findExecutable() -> URL? {
        let files = FileManager.default
        let cwd = URL(fileURLWithPath: files.currentDirectoryPath, isDirectory: true)
        let candidates = [
            Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/whisper-cli"),
            cwd.appendingPathComponent("Vendor/whisper/whisper-cli"),
            URL(fileURLWithPath: "/opt/homebrew/bin/whisper-cli"),
            URL(fileURLWithPath: "/usr/local/bin/whisper-cli")
        ]
        return candidates.first { files.isExecutableFile(atPath: $0.path) }?.standardizedFileURL
    }

    nonisolated static func discoverModels() -> [WhisperModelInfo] {
        let files = FileManager.default
        var dirs: [(URL, Bool)] = []
        if let userRoot = try? StoragePaths.root() {
            dirs.append((userRoot.appendingPathComponent("Models", isDirectory: true), false))
        }
        if let res = Bundle.main.resourceURL?.appendingPathComponent("Models", isDirectory: true) {
            dirs.append((res, true))
        }

        var seen: Set<String> = []
        var found: [WhisperModelInfo] = []
        for (dir, bundled) in dirs {
            guard let items = try? files.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.fileSizeKey], options: .skipsHiddenFiles) else {
                continue
            }
            for item in items where item.pathExtension.lowercased() == "bin" {
                let name = item.lastPathComponent
                guard !seen.contains(name) else { continue }
                let size = (try? item.resourceValues(forKeys: [.fileSizeKey]).fileSize).map(Int64.init) ?? 0
                guard size > 1_000_000 else { continue }
                seen.insert(name)
                found.append(WhisperModelInfo(filename: name, url: item.standardizedFileURL, sizeBytes: size, bundled: bundled))
            }
        }
        return found.sorted { $0.sizeBytes > $1.sizeBytes }
    }
}

enum ASREngineChoice: String, CaseIterable, Identifiable {
    case whisper
    case apple

    var id: String { rawValue }
    var label: String {
        switch self {
        case .whisper: "内置 Whisper C++（离线高精 · 推荐）"
        case .apple: "macOS 系统听写（需开启系统听写）"
        }
    }
}

@MainActor
final class SpeechCaptions {
    private var appleTask: SFSpeechRecognitionTask?
    private var appleContinuation: CheckedContinuation<[TimedTranscript.Segment], Error>?

    func prepare(
        _ source: URL,
        locale: Locale,
        engine: ASREngineChoice? = nil,
        preferredModel: String? = nil,
        onProgress: (@MainActor (String) -> Void)? = nil
    ) async throws -> TimedTranscript {
        let resolvedEngine: ASREngineChoice = engine
            ?? ASREngineChoice(rawValue: UserDefaults.standard.string(forKey: "asrEngine") ?? "")
            ?? .whisper
        let savedModel = preferredModel ?? UserDefaults.standard.string(forKey: "whisperSelectedModel") ?? ""

        if resolvedEngine == .whisper,
           let binary = WhisperManager.shared.executableURL ?? WhisperManager.findExecutable(),
           let model = WhisperManager.shared.selectedModel(preferred: savedModel) {
            return try await prepareWithWhisper(
                source: source,
                locale: locale,
                executable: binary,
                modelURL: model.url,
                onProgress: onProgress
            )
        }

        if resolvedEngine == .whisper {
            // Fall back to Apple speech if Whisper binary or model is absent
            onProgress?("未找到 Whisper 模型，回退至系统语音识别…")
        }
        return try await prepareWithAppleSpeech(source: source, locale: locale, onProgress: onProgress)
    }

    // MARK: - Whisper C++ Native Offline Engine

    private func prepareWithWhisper(
        source: URL,
        locale: Locale,
        executable: URL,
        modelURL: URL,
        onProgress: (@MainActor (String) -> Void)?
    ) async throws -> TimedTranscript {
        onProgress?("正在提取 16kHz 音频轨…")
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("winure-whisper-\(UUID().uuidString.prefix(8))", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let wavURL = tempDir.appendingPathComponent("input.wav")
        try await Self.extractPCM16kMonoWAV(from: source, to: wavURL, startTime: nil, duration: nil)
        try Task.checkCancellation()

        let outputPrefix = tempDir.appendingPathComponent("result")
        let langCode = Self.whisperLanguageCode(for: locale)
        let threads = max(4, min(8, ProcessInfo.processInfo.activeProcessorCount))

        var args = [
            "-m", modelURL.path,
            "-f", wavURL.path,
            "-l", langCode,
            "-oj",
            "-of", outputPrefix.path,
            "-t", "\(threads)",
            "-sns",
            "-pp"
        ]
        if langCode == "zh" {
            args += ["--prompt", "以下是普通话的句子，使用简体中文。"]
        }

        onProgress?("Whisper 正在离线转写（Metal GPU 加速）…")
        let stderrText = try await Self.runWhisperProcess(executable: executable, arguments: args) { percent in
            Task { @MainActor in onProgress?("Whisper 离线转写中 \(percent)%…") }
        }

        let jsonURL = URL(fileURLWithPath: outputPrefix.path + ".json")
        guard FileManager.default.fileExists(atPath: jsonURL.path) else {
            let detail = stderrText.split(separator: "\n").suffix(4).joined(separator: " ")
            throw ProposalError.invalid("Whisper 未生成识别结果：\(detail.isEmpty ? "请检查音频轨是否有效" : detail)")
        }

        let data = try Data(contentsOf: jsonURL)
        let segments = try Self.parseWhisperJSON(data)
        guard !segments.isEmpty else {
            throw ProposalError.invalid("Whisper 未在音频中检测到清晰语音。")
        }
        return TimedTranscript(source: source, segments: segments)
    }

    private nonisolated static func whisperLanguageCode(for locale: Locale) -> String {
        let id = locale.identifier.lowercased()
        if id == "auto" || id.isEmpty { return "auto" }
        if id.hasPrefix("zh") { return "zh" }
        if id.hasPrefix("en") { return "en" }
        if id.hasPrefix("ja") { return "ja" }
        if id.hasPrefix("ko") { return "ko" }
        if id.hasPrefix("fr") { return "fr" }
        if id.hasPrefix("de") { return "de" }
        if id.hasPrefix("es") { return "es" }
        return "auto"
    }

    private nonisolated static func runWhisperProcess(
        executable: URL,
        arguments: [String],
        onPercent: @escaping @Sendable (Int) -> Void
    ) async throws -> String {
        let process = Process()
        process.executableURL = executable
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        let outPipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = errPipe

        return try await withTaskCancellationHandler {
            try await Task.detached(priority: .userInitiated) {
                try process.run()
                var stderrAccum = Data()
                let errHandle = errPipe.fileHandleForReading
                let outHandle = outPipe.fileHandleForReading

                // Drain stdout in background to prevent pipe backpressure
                let outDrain = DispatchQueue.global(qos: .utility)
                outDrain.async { _ = try? outHandle.readToEnd() }

                while true {
                    let chunk = errHandle.availableData
                    if chunk.isEmpty { break }
                    stderrAccum.append(chunk)
                    if let text = String(data: chunk, encoding: .utf8) {
                        for line in text.components(separatedBy: CharacterSet.newlines) where line.contains("progress =") {
                            if let range = line.range(of: "progress =") {
                                let tail = line[range.upperBound...].trimmingCharacters(in: .whitespaces)
                                let digits = tail.prefix { $0.isNumber }
                                if let pct = Int(digits) { onPercent(min(100, max(0, pct))) }
                            }
                        }
                    }
                }
                process.waitUntilExit()
                let stderrStr = String(decoding: stderrAccum, as: UTF8.self)
                if process.terminationStatus != 0 {
                    let snippet = stderrStr.split(separator: "\n").suffix(4).joined(separator: " ")
                    throw ProposalError.invalid("Whisper 进程退出异常（\(process.terminationStatus)）：\(snippet)")
                }
                return stderrStr
            }.value
        } onCancel: {
            if process.isRunning { process.terminate() }
        }
    }

    private struct WhisperJSONOutput: Decodable {
        struct Item: Decodable {
            struct Offsets: Decodable {
                let from: Int
                let to: Int
            }
            let offsets: Offsets
            let text: String
        }
        let transcription: [Item]
    }

    nonisolated static func parseWhisperJSON(_ data: Data) throws -> [TimedTranscript.Segment] {
        let decoded = try JSONDecoder().decode(WhisperJSONOutput.self, from: data)
        var segments: [TimedTranscript.Segment] = []
        for item in decoded.transcription {
            let cleaned = cleanWhisperText(item.text)
            guard !cleaned.isEmpty else { continue }
            let start = max(0, Double(item.offsets.from) / 1000.0)
            let rawEnd = Double(item.offsets.to) / 1000.0
            let end = rawEnd > start ? rawEnd : start + 0.15
            let seg = TimedTranscript.Segment(start: start, end: end, text: cleaned)
            if seg.isValid { segments.append(seg) }
        }
        return segments
    }

    private nonisolated static func cleanWhisperText(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let ignored = ["[BLANK_AUDIO]", "(BLANK_AUDIO)", "[音乐]", "[掌声]", "(音乐)", "(笑声)", "[Silence]", "[Music]"]
        for marker in ignored {
            text = text.replacingOccurrences(of: marker, with: "", options: .caseInsensitive)
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Native AVFoundation 16kHz Mono PCM WAV Extractor

    nonisolated static func extractPCM16kMonoWAV(
        from source: URL,
        to destination: URL,
        startTime: Double?,
        duration: Double?
    ) async throws {
        let asset = AVURLAsset(url: source)
        let audioTracks = try await asset.loadTracks(withMediaType: .audio)
        guard !audioTracks.isEmpty else {
            throw ProposalError.invalid("该素材没有可用的音频轨道，无法进行语音转写。")
        }
        let reader = try AVAssetReader(asset: asset)
        if let startTime, let duration, duration > 0 {
            reader.timeRange = CMTimeRange(
                start: CMTime(seconds: startTime, preferredTimescale: 600),
                duration: CMTime(seconds: duration, preferredTimescale: 600)
            )
        }
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let output = AVAssetReaderAudioMixOutput(audioTracks: audioTracks, audioSettings: settings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else {
            throw ProposalError.invalid("无法读取该素材的音频数据。")
        }
        reader.add(output)
        guard reader.startReading() else {
            throw reader.error ?? ProposalError.invalid("音频解码启动失败。")
        }

        var pcmData = Data()
        while let sampleBuffer = output.copyNextSampleBuffer() {
            if let block = CMSampleBufferGetDataBuffer(sampleBuffer) {
                var length = 0
                var pointer: UnsafeMutablePointer<Int8>?
                if CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &pointer) == kCMBlockBufferNoErr,
                   let pointer, length > 0 {
                    pcmData.append(UnsafeBufferPointer(start: pointer, count: length))
                }
            }
        }
        guard reader.status == .completed || !pcmData.isEmpty else {
            throw reader.error ?? ProposalError.invalid("音频提取未完成。")
        }
        guard !pcmData.isEmpty else {
            throw ProposalError.invalid("音频轨道为空，未提取到声音数据。")
        }

        var wav = Data()
        let dataSize = UInt32(min(pcmData.count, Int(UInt32.max - 44)))
        let riffSize = dataSize + 36
        func appendLE<T: FixedWidthInteger>(_ value: T) {
            var le = value.littleEndian
            withUnsafeBytes(of: &le) { wav.append(contentsOf: $0) }
        }
        wav.append(contentsOf: "RIFF".utf8)
        appendLE(riffSize)
        wav.append(contentsOf: "WAVE".utf8)
        wav.append(contentsOf: "fmt ".utf8)
        appendLE(UInt32(16))        // PCM chunk size
        appendLE(UInt16(1))         // Linear PCM
        appendLE(UInt16(1))         // Mono
        appendLE(UInt32(16_000))    // Sample rate
        appendLE(UInt32(32_000))    // Byte rate (16000 * 1 * 2)
        appendLE(UInt16(2))         // Block align
        appendLE(UInt16(16))        // Bits per sample
        wav.append(contentsOf: "data".utf8)
        appendLE(dataSize)
        wav.append(pcmData.prefix(Int(dataSize)))
        try wav.write(to: destination, options: .atomic)
    }

    // MARK: - Apple On-Device Speech Fallback (Chunked to avoid 1-minute reset bug)

    private func prepareWithAppleSpeech(
        source: URL,
        locale: Locale,
        onProgress: (@MainActor (String) -> Void)?
    ) async throws -> TimedTranscript {
        let authorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        guard authorized == .authorized else {
            throw ProposalError.invalid("请在「系统设置 → 隐私与安全性 → 语音识别」中允许 WinureChatCut。")
        }
        let resolvedLocale = locale.identifier == "auto" ? Locale(identifier: "zh-CN") : locale
        guard let recognizer = SFSpeechRecognizer(locale: resolvedLocale), recognizer.isAvailable,
              recognizer.supportsOnDeviceRecognition else {
            throw ProposalError.invalid("当前系统语言未启用本机听写模型。建议切换到「内置 Whisper C++」离线引擎，或在系统设置 → 键盘 → 听写中开启听写。")
        }

        let totalDuration = try await AVURLAsset(url: source).load(.duration).seconds
        guard totalDuration.isFinite && totalDuration > 0 else {
            throw ProposalError.invalid("无法读取素材时长。")
        }

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("winure-apple-asr-\(UUID().uuidString.prefix(8))", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let chunkLength = 30.0
        var offset = 0.0
        var allSegments: [TimedTranscript.Segment] = []
        var chunkIndex = 0
        let totalChunks = max(1, Int(ceil(totalDuration / chunkLength)))

        while offset < totalDuration {
            try Task.checkCancellation()
            chunkIndex += 1
            onProgress?("系统语音识别中（\(chunkIndex)/\(totalChunks)）…")
            let length = min(chunkLength, totalDuration - offset)
            let chunkURL = tempDir.appendingPathComponent("chunk-\(chunkIndex).wav")
            try await Self.extractPCM16kMonoWAV(from: source, to: chunkURL, startTime: offset, duration: length)
            let chunkSegments = try await recognizeAppleChunk(chunkURL, recognizer: recognizer, offset: offset)
            allSegments.append(contentsOf: chunkSegments)
            offset += length
        }
        guard !allSegments.isEmpty else {
            throw ProposalError.invalid("片段范围内未识别到可用的语音内容。")
        }
        return TimedTranscript(source: source, segments: allSegments)
    }

    private func recognizeAppleChunk(_ chunkURL: URL, recognizer: SFSpeechRecognizer, offset: Double) async throws -> [TimedTranscript.Segment] {
        let request = SFSpeechURLRecognitionRequest(url: chunkURL)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        request.addsPunctuation = true
        return try await withTaskCancellationHandler {
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                self.appleContinuation = continuation
                self.appleTask = recognizer.recognitionTask(with: request) { result, error in
                    Task { @MainActor in
                        if let result, result.isFinal {
                            let raw = result.bestTranscription.segments
                            var parsed: [TimedTranscript.Segment] = []
                            for idx in raw.indices {
                                let item = raw[idx]
                                let start = offset + item.timestamp
                                let fallbackEnd = idx + 1 < raw.count ? offset + raw[idx + 1].timestamp : start + 0.15
                                let end = item.duration > 0 ? start + item.duration : max(start + 0.08, fallbackEnd)
                                let seg = TimedTranscript.Segment(start: start, end: end, text: item.substring)
                                if seg.isValid { parsed.append(seg) }
                            }
                            self.finishApple(.success(parsed))
                        } else if let error {
                            let desc = error.localizedDescription
                            if desc.localizedCaseInsensitiveContains("Siri and Dictation") {
                                self.finishApple(.failure(ProposalError.invalid("macOS 系统听写未开启（系统设置 → 键盘 → 听写）。建议在「模型设置」切换到内置 Whisper C++ 离线引擎。")))
                            } else {
                                self.finishApple(.failure(error))
                            }
                        }
                    }
                }
            }
        } onCancel: {
            Task { @MainActor in self.finishApple(.failure(CancellationError())) }
        }
    }

    private func finishApple(_ result: Result<[TimedTranscript.Segment], Error>) {
        let waiting = appleContinuation
        appleContinuation = nil
        appleTask?.cancel()
        appleTask = nil
        waiting?.resume(with: result)
    }
}
