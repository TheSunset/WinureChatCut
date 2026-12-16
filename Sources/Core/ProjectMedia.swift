import Foundation
import os
import UniformTypeIdentifiers

enum LinkedMediaDownload {
    static let maximumBytes: Int64 = 2 * 1024 * 1024 * 1024

    struct File {
        let url: URL
        let type: UTType
    }

    enum Failure: LocalizedError {
        case invalidURL, notMedia, tooLarge, http(Int)

        var errorDescription: String? {
            switch self {
            case .invalidURL: "请输入可下载媒体的 HTTPS 直链。"
            case .notMedia: "该链接没有返回可导入的视频、音频或图片。"
            case .tooLarge: "单个链接素材最大支持 2 GB。"
            case .http(let status): "下载失败（HTTP \(status)）。请确认链接可用、未过期。"
            }
        }
    }

    static func url(from input: String) -> URL? {
        guard let url = URL(string: input.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil else { return nil }
        return url
    }

    static func download(from source: URL, into directory: URL) async throws -> File {
        guard url(from: source.absoluteString) != nil else { throw Failure.invalidURL }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForRequest = 45
        configuration.timeoutIntervalForResource = 1_800
        let delegate = DownloadPolicy()
        let session = URLSession(configuration: configuration)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: source)
        request.setValue("video/*, audio/*, image/*, application/octet-stream;q=0.8", forHTTPHeaderField: "Accept")
        let temporary: URL
        let rawResponse: URLResponse
        do {
            (temporary, rawResponse) = try await session.download(for: request, delegate: delegate)
        } catch {
            if delegate.exceededLimit { throw Failure.tooLarge }
            throw error
        }
        defer { try? FileManager.default.removeItem(at: temporary) }
        try Task.checkCancellation()
        let metadata = try temporary.resourceValues(forKeys: [.fileSizeKey])
        let description: (name: String, type: UTType)
        do {
            description = try mediaDescription(for: rawResponse, bytes: Int64(metadata.fileSize ?? 0))
        } catch Failure.notMedia {
            if let ytdlp = findYTDLP() {
                return try await downloadViaYTDLP(executable: ytdlp, source: source, into: directory)
            }
            throw Failure.notMedia
        }
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try files.createDirectory(at: destination, withIntermediateDirectories: false)
        let media = destination.appendingPathComponent(description.name)
        do {
            try files.moveItem(at: temporary, to: media)
        } catch {
            try? files.removeItem(at: destination)
            throw error
        }
        return File(url: media, type: description.type)
    }

    static func mediaDescription(for response: URLResponse, bytes: Int64) throws -> (name: String, type: UTType) {
        guard let response = response as? HTTPURLResponse else { throw Failure.notMedia }
        guard response.statusCode == 200 else { throw Failure.http(response.statusCode) }
        guard bytes > 0 else { throw Failure.notMedia }
        guard bytes <= maximumBytes else { throw Failure.tooLarge }
        let mime = response.mimeType?.lowercased()
        let rawName = response.suggestedFilename ?? "链接素材"
        let suggestedName = rawName.replacingOccurrences(of: "\\", with: "/").split(separator: "/").last.map(String.init) ?? ""
        let urlExtension = response.url?.pathExtension ?? ""
        let nameExtension = (suggestedName as NSString).pathExtension
        let type: UTType?
        if let mime, mime != "application/octet-stream", mime != "binary/octet-stream" {
            type = supportedType(mimeType: mime)
        } else {
            type = [nameExtension, urlExtension].lazy.compactMap(supportedType(filenameExtension:)).first
        }
        guard let type, isSupported(type) else {
            throw Failure.notMedia
        }
        let fallbackExtension = [nameExtension, urlExtension, mime?.split(separator: "/").last.map(String.init) ?? ""]
            .first { supportedType(filenameExtension: $0) != nil }
        guard let fileExtension = type.preferredFilenameExtension ?? fallbackExtension?.lowercased() else {
            throw Failure.notMedia
        }
        let stem = (suggestedName as NSString).deletingPathExtension.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeStem = stem.isEmpty || stem == "." || stem == ".." ? "链接素材" : String(stem.prefix(55))
        return ("\(safeStem).\(fileExtension)", type)
    }

    private static func isSupported(_ type: UTType) -> Bool {
        type.conforms(to: .movie) || type.conforms(to: .audio) || type.conforms(to: .image)
    }

    private static func supportedType(mimeType: String) -> UTType? {
        if let type = UTType(mimeType: mimeType), isSupported(type) { return type }
        let parent: UTType
        if mimeType.hasPrefix("video/") {
            parent = .movie
        } else if mimeType.hasPrefix("audio/") {
            parent = .audio
        } else if mimeType.hasPrefix("image/") {
            parent = .image
        } else {
            return nil
        }
        return UTType(mimeType: mimeType, conformingTo: parent)
    }

    private static func supportedType(filenameExtension rawExtension: String) -> UTType? {
        let ext = rawExtension.lowercased()
        guard !ext.isEmpty else { return nil }
        if let type = UTType(filenameExtension: ext), isSupported(type) { return type }

        let video = Set(["mp4", "m4v", "mov", "avi", "mkv", "webm", "mpg", "mpeg", "ts", "m2ts", "3gp", "3g2", "hevc"])
        let audio = Set(["m4a", "mp3", "wav", "aif", "aiff", "aac", "flac", "ogg", "opus", "caf"])
        let image = Set(["jpg", "jpeg", "png", "gif", "heic", "heif", "tif", "tiff", "bmp", "webp"])
        let parent: UTType
        if video.contains(ext) {
            parent = .movie
        } else if audio.contains(ext) {
            parent = .audio
        } else if image.contains(ext) {
            parent = .image
        } else {
            return nil
        }
        return UTType(filenameExtension: ext, conformingTo: parent)
    }

    private static func findYTDLP() -> URL? {
        let candidates = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/usr/bin/yt-dlp"
        ]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return URL(fileURLWithPath: path)
        }
        return nil
    }

    /// Fallback for video webpage URLs (YouTube / Bilibili / X / TikTok) when `yt-dlp` is installed locally.
    private static func downloadViaYTDLP(executable: URL, source: URL, into directory: URL) async throws -> File {
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try files.createDirectory(at: destination, withIntermediateDirectories: false)
        let template = destination.appendingPathComponent("%(title).45s.%(ext)s").path

        return try await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = executable
            process.arguments = [
                "--no-playlist",
                "-f", "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b",
                "--merge-output-format", "mp4",
                "-o", template,
                source.absoluteString
            ]
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0,
                  let items = try? files.contentsOfDirectory(at: destination, includingPropertiesForKeys: [.isRegularFileKey]),
                  let downloaded = items.first(where: { !$0.lastPathComponent.hasPrefix(".") }) else {
                try? files.removeItem(at: destination)
                throw Failure.notMedia
            }
            let type = UTType(filenameExtension: downloaded.pathExtension) ?? .mpeg4Movie
            return File(url: downloaded, type: type)
        }.value
    }

    private final class DownloadPolicy: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
        private let limitFlag = OSAllocatedUnfairLock(initialState: false)
        var exceededLimit: Bool { limitFlag.withLock { $0 } }

        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
                        completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
            completionHandler(request.url.flatMap { LinkedMediaDownload.url(from: $0.absoluteString) } == nil ? nil : request)
        }

        func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                        didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
            if max(totalBytesWritten, totalBytesExpectedToWrite) > LinkedMediaDownload.maximumBytes {
                limitFlag.withLock { $0 = true }
                downloadTask.cancel()
            }
        }

        func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {}
    }
}

struct TimedTranscript: Codable, Hashable {
    struct Segment: Codable, Hashable {
        var start: Double
        var end: Double
        var text: String
        var speaker: String? = nil

        var isValid: Bool {
            start.isFinite && end.isFinite && start >= 0 && end > start
                && !text.isEmpty && text.utf8.count <= 2_000
        }
    }

    var source: URL
    var segments: [Segment]

    var isValid: Bool {
        source.isFileURL && segments.count <= 30_000 && segments.allSatisfy(\.isValid)
    }

    func timelineSegments(for clip: Clip) -> [Segment] {
        let offset = clip.position ?? 0
        let rate = clip.effectiveSpeed
        return segments.compactMap { segment in
            let start = max(clip.start, segment.start)
            let end = min(clip.end, segment.end)
            guard end > start else { return nil }
            return Segment(start: (start - clip.start) / rate + offset,
                           end: (end - clip.start) / rate + offset,
                           text: segment.text,
                           speaker: segment.speaker)
        }
    }

    /// Groups raw word/phrase ASR segments into readable sentence-sized lines for Script Editing & Captions.
    func groupedTimelineSentences(for clip: Clip, maxCharacters: Int = 18, pauseThreshold: Double = 0.38) -> [Segment] {
        let raw = timelineSegments(for: clip)
        guard !raw.isEmpty else { return [] }
        let punctuation = CharacterSet(charactersIn: "，。！？；：,.!?;:\n")
        var grouped: [Segment] = []
        var current: Segment?

        func flush() {
            guard var pending = current else { return }
            pending.text = pending.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if pending.isValid { grouped.append(pending) }
            current = nil
        }

        for token in raw {
            let trimmed = token.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            if let existing = current {
                let gap = token.start - existing.end
                let speakerChanged = existing.speaker != token.speaker
                let needsSpace = existing.text.last.map(\.isASCII) == true && trimmed.first.map(\.isASCII) == true
                let joined = existing.text + (needsSpace ? " " : "") + trimmed
                if speakerChanged || gap >= pauseThreshold || joined.count > maxCharacters {
                    flush()
                    current = Segment(start: token.start, end: token.end, text: trimmed, speaker: token.speaker)
                } else {
                    current = Segment(start: existing.start, end: max(existing.end, token.end), text: joined, speaker: existing.speaker)
                }
            } else {
                current = Segment(start: token.start, end: token.end, text: trimmed, speaker: token.speaker)
            }
            if let lastScalar = trimmed.unicodeScalars.last, punctuation.contains(lastScalar) {
                // Strip trailing comma/period for cleaner subtitle cards while keeping ! and ?
                if "，。,.；;".contains(Character(lastScalar)), var active = current, active.text.count > 1 {
                    active.text.removeLast()
                    current = active
                }
                flush()
            }
        }
        flush()
        return grouped
    }
}

struct Caption: Codable, Identifiable, Hashable {
    var id = UUID()
    var start: Double
    var end: Double
    var text: String

    var isValid: Bool {
        start >= 0 && end > start && end <= 86_400 && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func readSRT(_ input: String) throws -> [Caption] {
        let normalized = input.replacingOccurrences(of: "\u{feff}", with: "")
            .replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        return try normalized.components(separatedBy: "\n\n").compactMap { block in
            let lines = block.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: "\n")
            if lines == [""] { return nil }
            guard let index = lines.firstIndex(where: { $0.contains("-->") }) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            let times = lines[index].components(separatedBy: "-->")
            guard times.count == 2,
                  let start = seconds(times[0]), let end = seconds(times[1]) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            let cue = Caption(start: start, end: end, text: lines.dropFirst(index + 1).joined(separator: "\n"))
            guard cue.isValid else { throw CocoaError(.fileReadCorruptFile) }
            return cue
        }.sorted { $0.start < $1.start }
    }

    private static func seconds(_ value: String) -> Double? {
        let parts = value.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
            .split(separator: ":")
        guard parts.count == 3, let hours = Int(parts[0]), let minutes = Int(parts[1]),
              let seconds = Double(parts[2]), (0...24).contains(hours),
              (0..<60).contains(minutes), (0..<60).contains(seconds) else { return nil }
        return Double(hours * 3600 + minutes * 60) + seconds
    }

    static func srt(_ cues: [Caption]) -> String {
        cues.filter(\.isValid).sorted { $0.start < $1.start }.enumerated().map { index, cue in
            "\(index + 1)\n\(timestamp(cue.start)) --> \(timestamp(cue.end))\n\(cue.text)\n"
        }.joined(separator: "\n")
    }

    private static func timestamp(_ seconds: Double) -> String {
        let ms = Int((seconds * 1000).rounded())
        return String(format: "%02d:%02d:%02d,%03d", ms / 3_600_000, ms / 60_000 % 60, ms / 1000 % 60, ms % 1000)
    }

    /// Exports styled SubStation Alpha (`.ass`) subtitle file reflecting Winure's CaptionStyle & CanvasSettings.
    static func ass(_ cues: [Caption], style: CaptionStyle = .standard, canvas: CanvasSettings = .landscape1080p) -> String {
        let fontSize = Int((Double(min(canvas.width, canvas.height)) * 0.052 * style.fontScale).rounded())
        let primaryColor: String = switch style.effectiveTextColor {
        case .auto: style.preset == .varietyYellow ? "&H002EE0FF" : "&H00FFFFFF"
        case .white: "&H00FFFFFF"
        case .yellow: "&H002EE0FF"
        case .orange: "&H00338AFF"
        case .cyan: "&H00FFE64D"
        case .pink: "&H00C78FFF"
        case .green: "&H008AF56B"
        }
        let alignment: Int = switch style.position {
        case .bottom: 2
        case .middle: 5
        case .top: 8
        }
        let borderStyle = (style.preset == .pillBox || style.preset == .highlightBanner) ? 3 : 1
        let backColor = style.preset == .highlightBanner ? "&H102970F0" : "&H50000000"
        let header = """
        [Script Info]
        ScriptType: v4.00+
        PlayResX: \(canvas.width)
        PlayResY: \(canvas.height)
        ScaledBorderAndShadow: yes

        [V4+ Styles]
        Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
        Style: Default,\(style.effectiveFontName),\(fontSize),\(primaryColor),&H0000FFFF,&H00000000,\(backColor),-1,0,0,0,100,100,0,0,\(borderStyle),3,2,\(alignment),48,48,54,1

        [Events]
        Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
        """
        func assTime(_ sec: Double) -> String {
            let cs = Int((max(0, sec) * 100).rounded())
            return String(format: "%d:%02d:%02d.%02d", cs / 360_000, cs / 6_000 % 60, cs / 100 % 60, cs % 100)
        }
        let events = cues.filter(\.isValid).sorted { $0.start < $1.start }.map { cue in
            let escaped = cue.text.replacingOccurrences(of: "\n", with: "\\N")
            return "Dialogue: 0,\(assTime(cue.start)),\(assTime(cue.end)),Default,,0,0,0,,\(escaped)"
        }.joined(separator: "\n")
        return header + "\n" + events + "\n"
    }
}

struct LegacyEdit {
    let media: [String: URL]
    let items: [[String: Any]]
    let fps: Double
    let trackOrder: [String]
    let notices: [String]

    static func load(_ url: URL, mediaRoot: URL? = nil) throws -> LegacyEdit {
        let files = FileManager.default
        let home = try mediaRoot ?? StoragePaths.root()
        let cache = home.appendingPathComponent("Imported Media/\(UUID())", isDirectory: true)
        try files.createDirectory(at: cache, withIntermediateDirectories: true)
        var keep = false
        defer { if !keep { try? files.removeItem(at: cache) } }
        let reader = try FileHandle(forReadingFrom: url)
        defer { try? reader.close() }
        var media: [String: URL] = [:]
        let manifest: [String: Any]
        let lines = Records(reader)
        if let first = try? lines.next(), let record = try? dictionary(first),
           record["format"] as? String == "openchatcut-project@2" {
            guard record["type"] as? String == "manifest" else { throw EditError.unsupportedProject }
            manifest = record
            var active: (source: String, url: URL, length: Int, written: Int, stream: FileHandle)?
            defer { try? active?.stream.close() }
            while let line = try lines.next() {
                if line.isEmpty { continue }
                let record = try dictionary(line)
                switch record["type"] as? String {
                case "media-start":
                    guard active == nil, let source = record["src"] as? String, media[source] == nil,
                          let length = record["bytes"] as? Int, (1...536_870_912).contains(length) else {
                        throw EditError.unsupportedProject
                    }
                    let target = cache.appendingPathComponent(safeName(record["name"]))
                    try Data().write(to: target)
                    active = (source, target, length, 0, try FileHandle(forWritingTo: target))
                case "media-chunk":
                    guard var entry = active, let value = record["data"] as? String, let data = Data(base64Encoded: value),
                          entry.written + data.count <= entry.length else { throw EditError.unsupportedProject }
                    try entry.stream.write(contentsOf: data)
                    entry.written += data.count
                    active = entry
                case "media-end":
                    guard let entry = active, record["src"] as? String == entry.source,
                          entry.written == entry.length else { throw EditError.unsupportedProject }
                    try entry.stream.close()
                    media[entry.source] = entry.url
                    active = nil
                default:
                    if active != nil { throw EditError.unsupportedProject }
                }
            }
            guard active == nil else { throw EditError.unsupportedProject }
        } else {
            guard let bytes = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
                  bytes <= 128 * 1024 * 1024 else { throw EditError.unsupportedProject }
            manifest = try dictionary(Data(contentsOf: url, options: .mappedIfSafe))
            guard manifest["format"] as? String == "openchatcut-project@1" else { throw EditError.unsupportedProject }
            for entry in manifest["media"] as? [[String: Any]] ?? [] {
                guard let source = entry["src"] as? String, let value = entry["dataBase64"] as? String,
                      let data = Data(base64Encoded: value), data.count == entry["bytes"] as? Int else {
                    throw EditError.unsupportedProject
                }
                let target = cache.appendingPathComponent(safeName(entry["name"]))
                try data.write(to: target, options: .atomic)
                media[source] = target
            }
        }
        guard let project = manifest["doc"] as? [String: Any],
              let timelines = project["timelines"] as? [[String: Any]],
              let timeline = timelines.first(where: { $0["id"] as? String == project["activeTimelineId"] as? String }) ?? timelines.first,
              let items = timeline["items"] as? [[String: Any]],
              let fps = timeline["fps"] as? Double, (1...240).contains(fps) else {
            throw EditError.unsupportedProject
        }
        var notices = ["导入活动时间线的音视频。原工程保留，请另存为原生工程。"]
        if timelines.count > 1 { notices.append("其他 \(timelines.count - 1) 个时间线未导入。") }
        if timeline["captions"] != nil || timeline["transitions"] != nil || timeline["tracks"] != nil {
            notices.append("旧工程的轨道开关、字幕、转场和高级效果需在原生项目中检查。")
        }
        keep = true
        return LegacyEdit(media: media, items: items, fps: fps,
                          trackOrder: timeline["trackOrder"] as? [String] ?? [], notices: notices)
    }

    private static func dictionary(_ data: Data) throws -> [String: Any] {
        guard let value = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw EditError.unsupportedProject
        }
        return value
    }

    private static func safeName(_ name: Any?) -> String {
        let ext = URL(fileURLWithPath: name as? String ?? "").pathExtension.lowercased()
        let suffix = !ext.isEmpty && ext.count <= 8 && ext.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
            ? ".\(ext)" : ""
        return UUID().uuidString + suffix
    }

    private final class Records {
        let handle: FileHandle
        var pending = Data()
        let limit = 16 * 1024 * 1024

        init(_ handle: FileHandle) { self.handle = handle }

        func next() throws -> Data? {
            while true {
                if let end = pending.firstIndex(of: 10) {
                    guard pending.distance(from: pending.startIndex, to: end) <= limit else {
                        throw EditError.unsupportedProject
                    }
                    let line = Data(pending[..<end])
                    pending = pending[pending.index(after: end)...]
                    return line
                }
                guard pending.count <= limit else { throw EditError.unsupportedProject }
                guard let chunk = try handle.read(upToCount: 65_536), !chunk.isEmpty else {
                    defer { pending = Data() }
                    return pending.isEmpty ? nil : pending
                }
                pending.append(chunk)
            }
        }
    }
}

/// Importer for modern ChatCut Desktop `.chatcutproject` directory packages (`project.json` + local/workspace media).
struct ChatCutProjectImport: Sendable {
    struct ImportedAsset: Sendable {
        let id: String
        let type: String
        let name: String
        let url: URL
    }

    struct ImportedItem: Sendable {
        let assetID: String
        let type: String
        let name: String?
        let lane: Int
        let positionSeconds: Double
        let durationSeconds: Double
        let sourceInSeconds: Double
        let speed: Double
        let volume: Double?
        let opacity: Double?
        let fadeInSeconds: Double
        let fadeOutSeconds: Double
    }

    struct ImportedTimeline: Sendable {
        let id: String
        let name: String
        let isActive: Bool
        let width: Int
        let height: Int
        let fps: Double
        let trackNames: [Int: String]
        let trackStates: [Int: TimelineTrackState]
        let items: [ImportedItem]
        let captions: [Caption]
        let markers: [TimelineMarker]
    }

    let projectName: String
    let assets: [String: ImportedAsset]
    let timelines: [ImportedTimeline]
    let notices: [String]

    static func canLoad(_ url: URL) -> Bool {
        let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
        guard isDir else { return false }
        let ext = url.pathExtension.lowercased()
        let manifest = url.appendingPathComponent("project.json")
        guard FileManager.default.fileExists(atPath: manifest.path) else { return false }
        if ext == "chatcutproject" { return true }
        guard let data = try? Data(contentsOf: manifest),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
        return json["timelines"] != nil && json["assets"] != nil
    }

    static func load(_ packageURL: URL, mediaRoot: URL? = nil) throws -> ChatCutProjectImport {
        let files = FileManager.default
        let packageStd = packageURL.standardizedFileURL
        let manifestURL = packageStd.appendingPathComponent("project.json")
        let manifestMeta = try manifestURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard manifestMeta.isRegularFile == true, let bytes = manifestMeta.fileSize, bytes <= 32 * 1024 * 1024 else {
            throw EditError.unsupportedProject
        }
        guard let root = try JSONSerialization.jsonObject(with: Data(contentsOf: manifestURL)) as? [String: Any],
              let rawAssets = root["assets"] as? [String: Any] else {
            throw EditError.unsupportedProject
        }

        let projectName = (root["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedProjectName = (projectName?.isEmpty == false ? projectName! : packageStd.deletingPathExtension().lastPathComponent)
        let projectFPS = clampFPS(number(root["frameRate"]) ?? 30)
        let activeTimelineID = (root["state"] as? [String: Any])?["timelineId"] as? String

        let home = try mediaRoot ?? StoragePaths.root()
        let cacheDir = home.appendingPathComponent("Imported Media/\(UUID().uuidString)", isDirectory: true)
        var createdCache = false
        var keepCache = false
        defer { if createdCache && !keepCache { try? files.removeItem(at: cacheDir) } }

        var importedAssets: [String: ImportedAsset] = [:]
        var skippedAssets = 0

        for (assetID, value) in rawAssets {
            guard let dict = value as? [String: Any] else { continue }
            let type = (dict["type"] as? String ?? "").lowercased()
            guard type == "video" || type == "audio" || type == "image" else {
                skippedAssets += 1
                continue
            }
            guard let rawPath = dict["path"] as? String, !rawPath.isEmpty else {
                skippedAssets += 1
                continue
            }
            let resolvedURL: URL
            if rawPath.hasPrefix("/") {
                resolvedURL = URL(fileURLWithPath: rawPath).standardizedFileURL
            } else {
                resolvedURL = packageStd.appendingPathComponent(rawPath).standardizedFileURL
            }
            guard files.fileExists(atPath: resolvedURL.path) else {
                skippedAssets += 1
                continue
            }
            let assetName = (dict["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let finalName = (assetName?.isEmpty == false ? assetName! : resolvedURL.lastPathComponent)

            // Copy files that live inside the `.chatcutproject` bundle into Winure's Imported Media directory
            // so the imported project remains intact even if the original package is moved or removed.
            let storedURL: URL
            if resolvedURL.path.hasPrefix(packageStd.path + "/") {
                if !createdCache {
                    try files.createDirectory(at: cacheDir, withIntermediateDirectories: true)
                    createdCache = true
                }
                let ext = resolvedURL.pathExtension.lowercased()
                let safeExt = !ext.isEmpty && ext.count <= 8 && ext.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) ? ".\(ext)" : ""
                let dest = cacheDir.appendingPathComponent(UUID().uuidString + safeExt)
                try files.copyItem(at: resolvedURL, to: dest)
                storedURL = dest
            } else {
                storedURL = resolvedURL
            }

            importedAssets[assetID] = ImportedAsset(id: assetID, type: type, name: finalName, url: storedURL)
        }

        // Parse timelines (dictionary keyed by timelineId in ChatCut 0.11.x, or array fallback)
        var rawTimelineDicts: [(String, [String: Any])] = []
        if let dict = root["timelines"] as? [String: Any] {
            for (tid, val) in dict {
                if let t = val as? [String: Any] { rawTimelineDicts.append((tid, t)) }
            }
            rawTimelineDicts.sort { (number($0.1["order"]) ?? 0) < (number($1.1["order"]) ?? 0) }
        } else if let arr = root["timelines"] as? [[String: Any]] {
            for (idx, t) in arr.enumerated() {
                rawTimelineDicts.append(((t["id"] as? String) ?? "timeline-\(idx)", t))
            }
        }
        guard !rawTimelineDicts.isEmpty else { throw EditError.unsupportedProject }

        var parsedTimelines: [ImportedTimeline] = []
        var skippedEffects = 0

        for (index, (tid, tdict)) in rawTimelineDicts.enumerated() {
            let fps = clampFPS(number(tdict["frameRate"]) ?? projectFPS)
            let width = evenClamped(Int((number(tdict["compositionWidth"]) ?? 1920).rounded()), min: 240, max: 3840)
            let height = evenClamped(Int((number(tdict["compositionHeight"]) ?? 1080).rounded()), min: 240, max: 3840)
            let rawName = (tdict["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let tlName = (rawName?.isEmpty == false ? rawName! : "时间线 \(index + 1)")
            let isActive = activeTimelineID != nil ? (tid == activeTimelineID) : (index == 0)

            var trackNames: [Int: String] = [:]
            var trackStates: [Int: TimelineTrackState] = [:]
            var itemToLane: [String: Int] = [:]

            if let videoTracks = tdict["videoTracks"] as? [[String: Any]] {
                for (i, tr) in videoTracks.enumerated() {
                    let lane = min(32, i + 1)
                    if let name = tr["name"] as? String, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        trackNames[lane] = String(name.prefix(48))
                    }
                    let state = TimelineTrackState(
                        locked: tr["locked"] as? Bool ?? false,
                        muted: tr["muted"] as? Bool ?? false,
                        hidden: tr["hidden"] as? Bool ?? false
                    )
                    if state.locked || state.muted || state.hidden { trackStates[lane] = state }
                    for itemID in tr["items"] as? [String] ?? [] {
                        itemToLane[itemID] = lane
                    }
                }
            }

            if let audioTracks = tdict["audioTracks"] as? [[String: Any]] {
                for (i, tr) in audioTracks.enumerated() {
                    let lane = -min(32, i + 1)
                    if let name = tr["name"] as? String, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        trackNames[lane] = String(name.prefix(48))
                    }
                    let state = TimelineTrackState(
                        locked: tr["locked"] as? Bool ?? false,
                        muted: tr["muted"] as? Bool ?? false,
                        hidden: tr["hidden"] as? Bool ?? false
                    )
                    if state.locked || state.muted || state.hidden { trackStates[lane] = state }
                    for itemID in tr["items"] as? [String] ?? [] {
                        itemToLane[itemID] = lane
                    }
                }
            }

            if let px = tdict["pixelEffects"] as? [Any], !px.isEmpty { skippedEffects += px.count }
            if let ax = tdict["audioEffects"] as? [Any], !ax.isEmpty { skippedEffects += ax.count }

            var items: [ImportedItem] = []
            if let rawItems = tdict["items"] as? [String: Any] {
                for (itemID, val) in rawItems {
                    guard let item = val as? [String: Any] else { continue }
                    let type = (item["type"] as? String ?? "").lowercased()
                    guard type == "video" || type == "audio" || type == "image" else { continue }
                    guard let assetID = (item["assetId"] as? String) ?? (item["videoAssetId"] as? String),
                          importedAssets[assetID] != nil else { continue }
                    guard let startFrame = number(item["startFrame"]) ?? number(item["from"]),
                          let durationFrames = number(item["durationFrames"]) ?? number(item["durationInFrames"]),
                          durationFrames > 0 else { continue }

                    let defaultLane = type == "audio" ? -1 : 1
                    let lane = itemToLane[itemID] ?? defaultLane
                    let sourceInSec: Double
                    if let sourceInUs = number(item["sourceIn"]) {
                        sourceInSec = max(0, sourceInUs / 1_000_000.0)
                    } else if let sec = number(item["videoStartFromInSeconds"]) ?? number(item["audioStartFromInSeconds"]) {
                        sourceInSec = max(0, sec)
                    } else {
                        sourceInSec = 0
                    }

                    let rawSpeed = number(item["speed"]) ?? number(item["playbackRate"]) ?? 1.0
                    let speed = min(4.0, max(0.25, rawSpeed))

                    let volume: Double?
                    if let linear = number(item["volume"]) {
                        volume = min(1.0, max(0.0, linear))
                    } else if let dB = number(item["decibelAdjustment"]) {
                        volume = dB <= -60 ? 0.0 : min(1.0, max(0.0, pow(10.0, dB / 20.0)))
                    } else {
                        volume = nil
                    }

                    let opacity: Double?
                    if let op = number(item["opacity"]) {
                        opacity = min(1.0, max(0.0, op))
                    } else if let comp = item["composite"] as? [String: Any], let op = number(comp["opacity"]) {
                        opacity = min(1.0, max(0.0, op))
                    } else {
                        opacity = nil
                    }

                    let fadeInSec = max(0, (number(item["fadeInDurationFrames"]) ?? 0) / fps)
                    let fadeOutSec = max(0, (number(item["fadeOutDurationFrames"]) ?? 0) / fps)

                    items.append(ImportedItem(
                        assetID: assetID,
                        type: type,
                        name: item["name"] as? String,
                        lane: lane,
                        positionSeconds: max(0, startFrame / fps),
                        durationSeconds: durationFrames / fps,
                        sourceInSeconds: sourceInSec,
                        speed: speed,
                        volume: volume,
                        opacity: opacity,
                        fadeInSeconds: fadeInSec,
                        fadeOutSeconds: fadeOutSec
                    ))
                }
            }

            // Parse markers
            var markers: [TimelineMarker] = []
            if let rawMarkers = tdict["markers"] as? [[String: Any]] {
                for m in rawMarkers {
                    guard let frame = number(m["frame"]) ?? number(m["startFrame"]) else { continue }
                    let label = ((m["label"] as? String) ?? (m["title"] as? String) ?? "标记")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    let marker = TimelineMarker(time: max(0, frame / fps), title: label.isEmpty ? "标记" : String(label.prefix(120)))
                    if marker.isValid { markers.append(marker) }
                }
            }

            // Parse captions (cards with tokens or plain text)
            var captions: [Caption] = []
            if let capObj = tdict["captions"] as? [String: Any], let cards = capObj["cards"] as? [[String: Any]] {
                for card in cards {
                    guard let startF = number(card["startFrame"]) ?? number(card["from"]) else { continue }
                    let endF: Double
                    if let durF = number(card["durationFrames"]) ?? number(card["durationInFrames"]), durF > 0 {
                        endF = startF + durF
                    } else if let toF = number(card["endFrame"]) ?? number(card["to"]), toF > startF {
                        endF = toF
                    } else {
                        continue
                    }
                    let text: String
                    if let t = card["text"] as? String, !t.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        text = t.trimmingCharacters(in: .whitespacesAndNewlines)
                    } else if let tokens = card["tokens"] as? [[String: Any]] {
                        text = tokens.compactMap { $0["text"] as? String }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
                    } else {
                        continue
                    }
                    let cue = Caption(start: max(0, startF / fps), end: endF / fps, text: text)
                    if cue.isValid { captions.append(cue) }
                }
            }

            parsedTimelines.append(ImportedTimeline(
                id: tid,
                name: tlName,
                isActive: isActive,
                width: width,
                height: height,
                fps: fps,
                trackNames: trackNames,
                trackStates: trackStates,
                items: items,
                captions: captions.sorted { $0.start < $1.start },
                markers: markers.sorted { $0.time < $1.time }
            ))
        }

        // Ensure at least one timeline is marked active
        if !parsedTimelines.contains(where: \.isActive), let first = parsedTimelines.first {
            parsedTimelines[0] = ImportedTimeline(
                id: first.id, name: first.name, isActive: true, width: first.width, height: first.height,
                fps: first.fps, trackNames: first.trackNames, trackStates: first.trackStates,
                items: first.items, captions: first.captions, markers: first.markers
            )
        }

        var notices: [String] = [
            "已读取 ChatCut 工程「\(resolvedProjectName)」，共 \(parsedTimelines.count) 条时间线、\(importedAssets.count) 个可用媒体。"
        ]
        if skippedAssets > 0 {
            notices.append("跳过 \(skippedAssets) 个非音视频/图片或缺失路径的素材（如动效源码、外部未就绪资源）。")
        }
        if skippedEffects > 0 {
            notices.append("有 \(skippedEffects) 项原版自定义像素/音频处理器未直接迁移，可在 Winure 属性检视器中重新配置。")
        }

        keepCache = true
        return ChatCutProjectImport(
            projectName: resolvedProjectName,
            assets: importedAssets,
            timelines: parsedTimelines,
            notices: notices
        )
    }

    private static func number(_ value: Any?) -> Double? {
        if let d = value as? Double, d.isFinite { return d }
        if let i = value as? Int { return Double(i) }
        if let n = value as? NSNumber { return n.doubleValue }
        return nil
    }

    private static func clampFPS(_ raw: Double) -> Double {
        (1...240).contains(raw) ? raw : 30
    }

    private static func evenClamped(_ value: Int, min lo: Int, max hi: Int) -> Int {
        let clamped = Swift.min(hi, Swift.max(lo, value))
        return clamped - (clamped % 2)
    }
}

/// Self-hosted / BYOK Media & Voice Generator:
/// - Offline macOS native TTS (zero API key required, runs locally via `/usr/bin/say`)
/// - Optional BYOK OpenAI-compatible Image Generation (`/v1/images/generations`) & TTS (`/v1/audio/speech`)
enum BYOKMediaGenerator {
    enum Failure: LocalizedError {
        case emptyPrompt, missingAPIKey, invalidEndpoint, http(Int, String), invalidResponse, ttsFailed

        var errorDescription: String? {
            switch self {
            case .emptyPrompt: "请输入描述词或旁白文案。"
            case .missingAPIKey: "云端生成需要填入你自己的 API Key（Winure 不收取会员费）。"
            case .invalidEndpoint: "API 接口地址无效，请输入有效的 HTTPS 端点。"
            case .http(let code, let msg): "生成接口返回错误（HTTP \(code)）：\(msg)"
            case .invalidResponse: "无法解析生成接口返回的数据。"
            case .ttsFailed: "本机语音合成失败，请确认文案有效。"
            }
        }
    }

    static func generatedDirectory() throws -> URL {
        let dir = try StoragePaths.root().appendingPathComponent("Generated Media", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Generates an offline voiceover audio file locally on macOS (zero API key, zero network).
    static func generateOfflineTTS(text: String, voice: String? = nil, rateWPM: Int = 185,
                                   outputDirectory: URL? = nil) async throws -> URL {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.emptyPrompt }
        let dir = try outputDirectory ?? generatedDirectory()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let outURL = dir.appendingPathComponent("tts-local-\(UUID().uuidString.prefix(8)).m4a")
        let clampedRate = min(320, max(90, rateWPM))

        return try await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/say")
            var args = ["-r", "\(clampedRate)", "-o", outURL.path, "--data-format=aac"]
            if let voice, !voice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                args += ["-v", voice]
            }
            args.append(trimmed)
            process.arguments = args
            let errPipe = Pipe()
            process.standardError = errPipe
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0, FileManager.default.fileExists(atPath: outURL.path) else {
                // Fallback to uncompressed AIFF if AAC codec is unavailable in restricted environments
                let fallbackURL = dir.appendingPathComponent("tts-local-\(UUID().uuidString.prefix(8)).aiff")
                let fallback = Process()
                fallback.executableURL = URL(fileURLWithPath: "/usr/bin/say")
                var fbArgs = ["-r", "\(clampedRate)", "-o", fallbackURL.path]
                if let voice, !voice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    fbArgs += ["-v", voice]
                }
                fbArgs.append(trimmed)
                fallback.arguments = fbArgs
                try fallback.run()
                fallback.waitUntilExit()
                guard fallback.terminationStatus == 0, FileManager.default.fileExists(atPath: fallbackURL.path) else {
                    throw Failure.ttsFailed
                }
                return fallbackURL
            }
            return outURL
        }.value
    }

    /// Calls an OpenAI-compatible `/v1/images/generations` endpoint with the user's own API Key and saves a local PNG.
    static func generateImageBYOK(prompt: String, endpoint: String, apiKey: String,
                                  model: String = "gpt-image-1", size: String = "1536x1024",
                                  outputDirectory: URL? = nil) async throws -> URL {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.emptyPrompt }
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw Failure.missingAPIKey }
        guard let url = URL(string: endpoint.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.lowercased() == "https" else { throw Failure.invalidEndpoint }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "model": model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "gpt-image-1" : model,
            "prompt": trimmed,
            "size": size,
            "n": 1
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let msg = String(data: data.prefix(300), encoding: .utf8) ?? ""
            throw Failure.http(http.statusCode, msg)
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let list = json["data"] as? [[String: Any]], let first = list.first else {
            throw Failure.invalidResponse
        }

        let dir = try outputDirectory ?? generatedDirectory()
        let outURL = dir.appendingPathComponent("img-\(UUID().uuidString.prefix(8)).png")
        if let b64 = first["b64_json"] as? String, let imgData = Data(base64Encoded: b64) {
            try imgData.write(to: outURL, options: .atomic)
            return outURL
        }
        if let urlStr = first["url"] as? String, let remoteURL = LinkedMediaDownload.url(from: urlStr) {
            let downloaded = try await LinkedMediaDownload.download(from: remoteURL, into: dir)
            return downloaded.url
        }
        throw Failure.invalidResponse
    }

    /// Calls an OpenAI-compatible `/v1/audio/speech` endpoint with the user's own API Key and saves a local MP3.
    static func generateSpeechBYOK(text: String, endpoint: String, apiKey: String,
                                   model: String = "tts-1-hd", voice: String = "alloy",
                                   outputDirectory: URL? = nil) async throws -> URL {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.emptyPrompt }
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw Failure.missingAPIKey }
        guard let url = URL(string: endpoint.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.lowercased() == "https" else { throw Failure.invalidEndpoint }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "model": model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "tts-1-hd" : model,
            "voice": voice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "alloy" : voice,
            "input": trimmed,
            "response_format": "mp3"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let msg = String(data: data.prefix(300), encoding: .utf8) ?? ""
            throw Failure.http(http.statusCode, msg)
        }
        guard data.count > 256 else { throw Failure.invalidResponse }
        let dir = try outputDirectory ?? generatedDirectory()
        let outURL = dir.appendingPathComponent("tts-\(UUID().uuidString.prefix(8)).mp3")
        try data.write(to: outURL, options: .atomic)
        return outURL
    }
}
