import AVFoundation
import Foundation
import Speech

enum ASREngineChoice: String, CaseIterable, Identifiable {
    case bailian
    case apple

    var id: String { rawValue }
    var label: String {
        switch self {
        case .bailian: "阿里百炼云端 ASR（DashScope · 推荐）"
        case .apple: "macOS 系统听写（需开启系统听写）"
        }
    }
}

struct BailianASRConfig: Equatable {
    static let apiKeyKey = "bailianAPIKey"
    static let workspaceIDKey = "bailianWorkspaceID"
    static let baseURLKey = "bailianBaseURL"
    static let modelKey = "bailianASRModel"
    static let diarizationKey = "bailianDiarization"
    static let waveformAlignKey = "bailianWaveformAlign"

    static let defaultBaseURL = "https://dashscope.aliyuncs.com"
    static let intlBaseURL = "https://dashscope-intl.aliyuncs.com"
    static let defaultModel = "paraformer-v2"

    var apiKey: String
    var workspaceID: String
    var baseURL: String
    var model: String
    var diarizationEnabled: Bool
    var waveformAlignmentEnabled: Bool

    static var envAPIKey: String {
        (ProcessInfo.processInfo.environment["DASHSCOPE_API_KEY"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static var envWorkspaceID: String {
        (ProcessInfo.processInfo.environment["DASHSCOPE_WORKSPACE_ID"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func load() -> BailianASRConfig {
        let defaults = UserDefaults.standard
        let storedKey = (defaults.string(forKey: apiKeyKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let storedWS = (defaults.string(forKey: workspaceIDKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let storedBase = (defaults.string(forKey: baseURLKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let storedModel = (defaults.string(forKey: modelKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let diarization = defaults.object(forKey: diarizationKey) == nil ? true : defaults.bool(forKey: diarizationKey)
        let align = defaults.object(forKey: waveformAlignKey) == nil ? true : defaults.bool(forKey: waveformAlignKey)
        return BailianASRConfig(
            apiKey: storedKey.isEmpty ? envAPIKey : storedKey,
            workspaceID: storedWS.isEmpty ? envWorkspaceID : storedWS,
            baseURL: storedBase.isEmpty ? defaultBaseURL : storedBase,
            model: storedModel.isEmpty ? defaultModel : storedModel,
            diarizationEnabled: diarization,
            waveformAlignmentEnabled: align
        )
    }

    var normalizedBaseURL: String {
        var trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { trimmed = Self.defaultBaseURL }
        while trimmed.hasSuffix("/") { trimmed.removeLast() }
        return trimmed
    }

    var isConfigured: Bool { !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func applyAuthHeaders(to request: inout URLRequest) {
        request.setValue("Bearer \(apiKey.trimmingCharacters(in: .whitespacesAndNewlines))", forHTTPHeaderField: "Authorization")
        let ws = workspaceID.trimmingCharacters(in: .whitespacesAndNewlines)
        if !ws.isEmpty {
            request.setValue(ws, forHTTPHeaderField: "X-DashScope-WorkSpace")
        }
    }

    static func testConnection(config: BailianASRConfig) async throws -> String {
        guard config.isConfigured else {
            throw ProposalError.invalid("请先填写阿里百炼 API Key（或在系统环境中配置 DASHSCOPE_API_KEY）。")
        }
        let model = config.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? defaultModel : config.model.trimmingCharacters(in: .whitespacesAndNewlines)
        var components = URLComponents(string: "\(config.normalizedBaseURL)/api/v1/uploads")
        components?.queryItems = [
            URLQueryItem(name: "action", value: "getPolicy"),
            URLQueryItem(name: "model", value: model)
        ]
        guard let url = components?.url else {
            throw ProposalError.invalid("阿里百炼 Base URL 格式无效：\(config.normalizedBaseURL)")
        }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 15
        config.applyAuthHeaders(to: &req)
        let (data, response) = try await URLSession.shared.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw ProposalError.invalid("连接失败（HTTP \(status)）：\(body.prefix(240))")
        }
        return "连接成功！已通过百炼鉴权（模型：\(model)\(config.workspaceID.isEmpty ? "" : " · Workspace: \(config.workspaceID)")）。"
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
        _ = preferredModel
        let resolvedEngine: ASREngineChoice = engine
            ?? ASREngineChoice(rawValue: UserDefaults.standard.string(forKey: "asrEngine") ?? "")
            ?? .bailian

        if resolvedEngine == .bailian {
            let config = BailianASRConfig.load()
            guard config.isConfigured else {
                throw ProposalError.invalid("当前已选择「阿里百炼云端 ASR」，请先点击「语音转写设置」填写 API Key（或配置环境变量 DASHSCOPE_API_KEY）。")
            }
            return try await prepareWithBailian(source: source, locale: locale, config: config, onProgress: onProgress)
        }

        return try await prepareWithAppleSpeech(source: source, locale: locale, onProgress: onProgress)
    }

    // MARK: - Alibaba Bailian (DashScope) Cloud ASR Engine

    private struct BailianPolicyResponse: Decodable {
        struct PolicyData: Decodable {
            let upload_host: String
            let upload_dir: String
            let oss_access_key_id: String
            let policy: String
            let signature: String
            let x_oss_object_acl: String?
            let x_oss_forbid_overwrite: String?
        }
        let data: PolicyData
    }

    private struct BailianTaskSubmitResponse: Decodable {
        struct Output: Decodable {
            let task_id: String
            let task_status: String?
        }
        let output: Output
    }

    private struct BailianTaskStatusResponse: Decodable {
        struct ResultItem: Decodable {
            let file_url: String?
            let transcription_url: String?
            let subtask_status: String?
            let message: String?
        }
        struct Output: Decodable {
            let task_id: String?
            let task_status: String
            let message: String?
            let code: String?
            let results: [ResultItem]?
        }
        let output: Output
    }

    private struct BailianTranscriptPayload: Decodable {
        struct Word: Decodable {
            let begin_time: Double
            let end_time: Double
            let text: String
            let punctuation: String?
        }
        struct Sentence: Decodable {
            let begin_time: Double
            let end_time: Double
            let text: String
            let speaker_id: Int?
            let words: [Word]?
        }
        struct TranscriptTrack: Decodable {
            let channel_id: Int?
            let text: String?
            let sentences: [Sentence]?
        }
        let transcripts: [TranscriptTrack]?
    }

    private func prepareWithBailian(
        source: URL,
        locale: Locale,
        config: BailianASRConfig,
        onProgress: (@MainActor (String) -> Void)?
    ) async throws -> TimedTranscript {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("winure-bailian-\(UUID().uuidString.prefix(8))", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        onProgress?("正在抽取压缩音频…")
        let audioFile = try await Self.extractCompressedAudio(from: source, in: tempDir)
        try Task.checkCancellation()

        let model = config.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? BailianASRConfig.defaultModel
            : config.model.trimmingCharacters(in: .whitespacesAndNewlines)

        onProgress?("正在向阿里百炼申请临时上传凭证…")
        let policy = try await Self.fetchBailianUploadPolicy(config: config, model: model)
        try Task.checkCancellation()

        onProgress?("正在上传音频至百炼临时存储…")
        let ossURI = try await Self.uploadAudioToBailianOSS(fileURL: audioFile, policy: policy)
        try Task.checkCancellation()

        onProgress?("正在提交阿里百炼转写任务（\(model)）…")
        let taskID = try await Self.submitBailianTranscription(
            ossURI: ossURI,
            model: model,
            locale: locale,
            config: config
        )

        onProgress?("阿里百炼云端识别中…")
        let transcriptionURL = try await Self.pollBailianTask(
            taskID: taskID,
            config: config,
            onProgress: onProgress
        )
        try Task.checkCancellation()

        onProgress?("正在下载并解析词级时间戳…")
        let (resultData, resultResp) = try await URLSession.shared.data(from: transcriptionURL)
        let resultStatus = (resultResp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(resultStatus) else {
            throw ProposalError.invalid("下载百炼转写结果失败（HTTP \(resultStatus)）。")
        }

        var segments = try Self.parseBailianTranscript(resultData)
        guard !segments.isEmpty else {
            throw ProposalError.invalid("阿里百炼未在音频中检测到清晰语音。")
        }

        if config.waveformAlignmentEnabled {
            onProgress?("正在按音频能量谷值精修词级切口…")
            if let aligned = try? await Self.alignSegmentsToEnergyValleys(segments, source: source) {
                segments = aligned
            }
        }

        return TimedTranscript(source: source, segments: segments)
    }

    private nonisolated static func extractCompressedAudio(from source: URL, in tempDir: URL) async throws -> URL {
        let m4aURL = tempDir.appendingPathComponent("audio-\(UUID().uuidString.prefix(6)).m4a")
        let asset = AVURLAsset(url: source)
        if let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) {
            if (try? await exporter.export(to: m4aURL, as: .m4a)) != nil,
               let attrs = try? FileManager.default.attributesOfItem(atPath: m4aURL.path),
               let size = attrs[.size] as? Int, size > 100 {
                return m4aURL
            }
        }
        let wavURL = tempDir.appendingPathComponent("audio-\(UUID().uuidString.prefix(6)).wav")
        try await extractPCM16kMonoWAV(from: source, to: wavURL, startTime: nil, duration: nil)
        return wavURL
    }

    private nonisolated static func fetchBailianUploadPolicy(
        config: BailianASRConfig,
        model: String
    ) async throws -> BailianPolicyResponse.PolicyData {
        var components = URLComponents(string: "\(config.normalizedBaseURL)/api/v1/uploads")
        components?.queryItems = [
            URLQueryItem(name: "action", value: "getPolicy"),
            URLQueryItem(name: "model", value: model)
        ]
        guard let url = components?.url else {
            throw ProposalError.invalid("阿里百炼上传地址无效：\(config.normalizedBaseURL)")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        config.applyAuthHeaders(to: &request)
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw ProposalError.invalid("获取百炼上传凭证失败（HTTP \(status)）：\(body.prefix(240))")
        }
        return try JSONDecoder().decode(BailianPolicyResponse.self, from: data).data
    }

    private nonisolated static func uploadAudioToBailianOSS(
        fileURL: URL,
        policy: BailianPolicyResponse.PolicyData
    ) async throws -> String {
        guard let uploadURL = URL(string: policy.upload_host) else {
            throw ProposalError.invalid("百炼返回的 OSS 上传地址无效：\(policy.upload_host)")
        }
        let fileName = fileURL.lastPathComponent
        let cleanDir = policy.upload_dir.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let objectKey = cleanDir.isEmpty ? fileName : "\(cleanDir)/\(fileName)"
        let fileData = try Data(contentsOf: fileURL)
        let mimeType = fileURL.pathExtension.lowercased() == "m4a" ? "audio/mp4" : "audio/wav"

        let boundary = "WinureChatCutBoundary-\(UUID().uuidString)"
        var body = Data()
        func appendField(_ name: String, _ value: String) {
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
            body.append(Data("\(value)\r\n".utf8))
        }
        appendField("OSSAccessKeyId", policy.oss_access_key_id)
        appendField("policy", policy.policy)
        appendField("Signature", policy.signature)
        appendField("key", objectKey)
        if let acl = policy.x_oss_object_acl, !acl.isEmpty {
            appendField("x-oss-object-acl", acl)
        }
        if let forbid = policy.x_oss_forbid_overwrite, !forbid.isEmpty {
            appendField("x-oss-forbid-overwrite", forbid)
        }
        appendField("success_action_status", "200")
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".utf8))
        body.append(Data("Content-Type: \(mimeType)\r\n\r\n".utf8))
        body.append(fileData)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))

        var request = URLRequest(url: uploadURL)
        request.httpMethod = "POST"
        request.timeoutInterval = 180
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        let (respData, response) = try await URLSession.shared.upload(for: request, from: body)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let msg = String(data: respData, encoding: .utf8) ?? ""
            throw ProposalError.invalid("上传音频至百炼 OSS 失败（HTTP \(status)）：\(msg.prefix(240))")
        }
        return "oss://\(objectKey)"
    }

    private nonisolated static func bailianLanguageHints(for locale: Locale) -> [String] {
        let id = locale.identifier.lowercased()
        if id == "auto" || id.isEmpty { return ["zh", "en"] }
        if id.hasPrefix("zh") { return ["zh", "en"] }
        if id.hasPrefix("en") { return ["en"] }
        if id.hasPrefix("ja") { return ["ja"] }
        if id.hasPrefix("ko") { return ["ko"] }
        if id.hasPrefix("fr") { return ["fr"] }
        if id.hasPrefix("de") { return ["de"] }
        if id.hasPrefix("es") { return ["es"] }
        return ["zh", "en"]
    }

    private nonisolated static func submitBailianTranscription(
        ossURI: String,
        model: String,
        locale: Locale,
        config: BailianASRConfig
    ) async throws -> String {
        guard let url = URL(string: "\(config.normalizedBaseURL)/api/v1/services/audio/asr/transcription") else {
            throw ProposalError.invalid("阿里百炼转写接口地址无效。")
        }
        var parameters: [String: Any] = [
            "language_hints": bailianLanguageHints(for: locale)
        ]
        if config.diarizationEnabled {
            parameters["diarization_enabled"] = true
        }
        let payload: [String: Any] = [
            "model": model,
            "input": ["file_urls": [ossURI]],
            "parameters": parameters
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("enable", forHTTPHeaderField: "X-DashScope-Async")
        request.setValue("enable", forHTTPHeaderField: "X-DashScope-OssResourceResolve")
        config.applyAuthHeaders(to: &request)
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let msg = String(data: data, encoding: .utf8) ?? ""
            throw ProposalError.invalid("提交阿里百炼转写任务失败（HTTP \(status)）：\(msg.prefix(260))")
        }
        let decoded = try JSONDecoder().decode(BailianTaskSubmitResponse.self, from: data)
        return decoded.output.task_id
    }

    private nonisolated static func pollBailianTask(
        taskID: String,
        config: BailianASRConfig,
        onProgress: (@MainActor (String) -> Void)?
    ) async throws -> URL {
        guard let url = URL(string: "\(config.normalizedBaseURL)/api/v1/tasks/\(taskID)") else {
            throw ProposalError.invalid("无效的任务查询地址。")
        }
        let start = Date()
        var attempt = 0
        while true {
            try Task.checkCancellation()
            attempt += 1
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.timeoutInterval = 20
            config.applyAuthHeaders(to: &request)

            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            guard (200..<300).contains(status) else {
                let msg = String(data: data, encoding: .utf8) ?? ""
                throw ProposalError.invalid("查询百炼任务失败（HTTP \(status)）：\(msg.prefix(240))")
            }

            let decoded = try JSONDecoder().decode(BailianTaskStatusResponse.self, from: data)
            let state = decoded.output.task_status.uppercased()
            if state == "SUCCEEDED" {
                if let urlStr = decoded.output.results?.first?.transcription_url,
                   let resultURL = URL(string: urlStr) {
                    return resultURL
                }
                let detail = decoded.output.results?.first?.message ?? decoded.output.message ?? "未返回结果地址"
                throw ProposalError.invalid("阿里百炼转写完成但无有效结果：\(detail)")
            }
            if state == "FAILED" || state == "CANCELED" || state == "UNKNOWN" {
                let detail = decoded.output.message ?? decoded.output.results?.first?.message ?? state
                throw ProposalError.invalid("阿里百炼转写失败：\(detail)")
            }
            let elapsed = Int(Date().timeIntervalSince(start))
            await MainActor.run {
                onProgress?("阿里百炼云端识别中（已耗时 \(elapsed)s）…")
            }
            if elapsed > 1800 {
                throw ProposalError.invalid("阿里百炼转写超时（超过 30 分钟）。")
            }
            try await Task.sleep(nanoseconds: attempt < 5 ? 1_200_000_000 : 2_000_000_000)
        }
    }

    private nonisolated static func parseBailianTranscript(_ data: Data) throws -> [TimedTranscript.Segment] {
        let payload = try JSONDecoder().decode(BailianTranscriptPayload.self, from: data)
        var segments: [TimedTranscript.Segment] = []
        for track in payload.transcripts ?? [] {
            for sentence in track.sentences ?? [] {
                let speakerLabel = sentence.speaker_id.map { "说话人 \($0 + 1)" }
                if let words = sentence.words, !words.isEmpty {
                    for word in words {
                        let text = (word.text + (word.punctuation ?? "")).trimmingCharacters(in: .whitespacesAndNewlines)
                        let s = max(0, word.begin_time / 1000.0)
                        let e = max(s + 0.04, word.end_time / 1000.0)
                        let seg = TimedTranscript.Segment(start: s, end: e, text: text, speaker: speakerLabel)
                        if seg.isValid { segments.append(seg) }
                    }
                } else {
                    let text = sentence.text.trimmingCharacters(in: .whitespacesAndNewlines)
                    let s = max(0, sentence.begin_time / 1000.0)
                    let e = max(s + 0.08, sentence.end_time / 1000.0)
                    let seg = TimedTranscript.Segment(start: s, end: e, text: text, speaker: speakerLabel)
                    if seg.isValid { segments.append(seg) }
                }
            }
        }
        return segments
    }

    /// Refines word/segment cut edges within ±60ms toward local audio energy valleys so transcript cuts don't clip syllables.
    private nonisolated static func alignSegmentsToEnergyValleys(
        _ segments: [TimedTranscript.Segment],
        source: URL
    ) async throws -> [TimedTranscript.Segment] {
        let asset = AVURLAsset(url: source)
        let tracks = try await asset.loadTracks(withMediaType: .audio)
        guard !tracks.isEmpty else { return segments }
        let reader = try AVAssetReader(asset: asset)
        let sampleRate = 8_000
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let output = AVAssetReaderAudioMixOutput(audioTracks: tracks, audioSettings: settings)
        guard reader.canAdd(output) else { return segments }
        reader.add(output)
        guard reader.startReading() else { return segments }

        let binSamples = 80 // 10ms per bin at 8kHz
        var energies: [Float] = []
        var accum: Float = 0
        var count = 0

        while let sb = output.copyNextSampleBuffer() {
            guard let block = CMSampleBufferGetDataBuffer(sb) else { continue }
            var length = 0
            var ptr: UnsafeMutablePointer<Int8>?
            guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &ptr) == kCMBlockBufferNoErr,
                  let ptr, length >= 2 else { continue }
            let sampleCount = length / 2
            ptr.withMemoryRebound(to: Int16.self, capacity: sampleCount) { samples in
                for i in 0..<sampleCount {
                    let v = Float(samples[i]) / 32768.0
                    accum += v * v
                    count += 1
                    if count >= binSamples {
                        energies.append(accum / Float(count))
                        accum = 0
                        count = 0
                    }
                }
            }
        }
        guard !energies.isEmpty else { return segments }

        func snapToValley(_ time: Double, lowerBound: Double, upperBound: Double) -> Double {
            let bin = Int((time * 100.0).rounded())
            let minBin = max(0, max(Int((lowerBound * 100.0).rounded()), bin - 5))
            let maxBin = min(energies.count - 1, min(Int((upperBound * 100.0).rounded()), bin + 5))
            guard minBin <= maxBin else { return time }
            var bestBin = bin
            var bestVal = Float.greatestFiniteMagnitude
            for b in minBin...maxBin {
                if energies[b] < bestVal {
                    bestVal = energies[b]
                    bestBin = b
                }
            }
            return Double(bestBin) / 100.0
        }

        var refined = segments
        for i in refined.indices {
            let prevEnd = i > 0 ? refined[i - 1].end : 0
            let nextStart = i + 1 < refined.count ? refined[i + 1].start : refined[i].end + 0.06
            let seg = refined[i]
            let newStart = snapToValley(seg.start, lowerBound: prevEnd, upperBound: seg.end - 0.03)
            let newEnd = snapToValley(seg.end, lowerBound: newStart + 0.03, upperBound: nextStart)
            if newEnd > newStart + 0.02 {
                refined[i].start = newStart
                refined[i].end = newEnd
            }
        }
        return refined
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
            throw ProposalError.invalid("当前系统语言未启用本机听写模型。建议在「语音转写设置」切换到「阿里百炼云端 ASR」，或在系统设置 → 键盘 → 听写中开启听写。")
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
                                self.finishApple(.failure(ProposalError.invalid("macOS 系统听写未开启（系统设置 → 键盘 → 听写）。建议在「语音转写设置」切换到阿里百炼云端 ASR。")))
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
