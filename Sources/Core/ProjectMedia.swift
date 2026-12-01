import Foundation

struct TimedTranscript: Codable, Hashable {
    struct Segment: Codable, Hashable {
        var start: Double
        var end: Double
        var text: String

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
                           text: segment.text)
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
                let needsSpace = existing.text.last.map(\.isASCII) == true && trimmed.first.map(\.isASCII) == true
                let joined = existing.text + (needsSpace ? " " : "") + trimmed
                if gap >= pauseThreshold || joined.count > maxCharacters {
                    flush()
                    current = Segment(start: token.start, end: token.end, text: trimmed)
                } else {
                    current = Segment(start: existing.start, end: max(existing.end, token.end), text: joined)
                }
            } else {
                current = Segment(start: token.start, end: token.end, text: trimmed)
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
