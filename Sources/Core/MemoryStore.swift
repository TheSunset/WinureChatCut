import Foundation

struct MemoryEntry: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var description: String
    var content: String
    var version: Int
    var updatedAt: Date
}

struct MemorySummary: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var description: String
    var version: Int
    var updatedAt: Date
}

enum GlobalMemoryStore {
    private static let legacyDefaultsKey = "winure.aiMemoryEntries.v1"
    private static let lock = NSLock()

    static func storageURL(under root: URL? = nil) throws -> URL {
        let dir = try (root ?? StoragePaths.root()).appendingPathComponent("Memory", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        return dir.appendingPathComponent("memories.json")
    }

    private static func sanitizeName(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_/"))
        let cleaned = trimmed.unicodeScalars.filter { allowed.contains($0) }
        return String(String.UnicodeScalarView(cleaned)).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    private static func loadAllUnlocked(under root: URL? = nil) -> [MemoryEntry] {
        guard let url = try? storageURL(under: root) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: url),
           let entries = try? decoder.decode([MemoryEntry].self, from: data) {
            return entries.sorted { $0.updatedAt > $1.updatedAt }
        }
        // Migrate legacy UserDefaults entries on first load
        let legacy = UserDefaults.standard.stringArray(forKey: legacyDefaultsKey) ?? []
        if !legacy.isEmpty {
            let now = Date()
            let migrated: [MemoryEntry] = legacy.enumerated().compactMap { idx, text in
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return nil }
                return MemoryEntry(
                    name: "preference-\(idx + 1)",
                    description: String(trimmed.prefix(80)),
                    content: trimmed,
                    version: 1,
                    updatedAt: now
                )
            }
            saveAllUnlocked(migrated, under: root)
            return migrated
        }
        return []
    }

    private static func saveAllUnlocked(_ entries: [MemoryEntry], under root: URL? = nil) {
        guard let url = try? storageURL(under: root) else { return }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(entries) {
            try? data.write(to: url, options: .atomic)
        }
        // Keep legacy UserDefaults in sync for any older readers
        UserDefaults.standard.set(entries.map(\.content), forKey: legacyDefaultsKey)
    }

    static func allEntries(under root: URL? = nil) -> [MemoryEntry] {
        lock.lock()
        defer { lock.unlock() }
        return loadAllUnlocked(under: root)
    }

    static func list(under root: URL? = nil) -> [MemorySummary] {
        allEntries(under: root).map {
            MemorySummary(name: $0.name, description: $0.description, version: $0.version, updatedAt: $0.updatedAt)
        }
    }

    static func read(names: [String], under root: URL? = nil) -> [MemoryEntry] {
        let wanted = Set(names.prefix(10).map { sanitizeName($0) })
        let all = allEntries(under: root)
        if wanted.isEmpty { return Array(all.prefix(10)) }
        return all.filter { wanted.contains($0.name.lowercased()) || names.contains($0.name) }
    }

    @discardableResult
    static func write(name: String, description: String, content: String,
                      expectedVersion: Int? = nil, under root: URL? = nil) throws -> MemoryEntry {
        let cleanName = sanitizeName(name)
        let cleanContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            throw ProposalError.invalid("记忆名称不能为空（建议使用字母、数字与连字符，如 subtitle-style）。")
        }
        guard !cleanContent.isEmpty else {
            throw ProposalError.invalid("记忆内容不能为空。")
        }
        let cleanDesc = description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? String(cleanContent.prefix(80))
            : description.trimmingCharacters(in: .whitespacesAndNewlines)

        lock.lock()
        defer { lock.unlock() }
        var entries = loadAllUnlocked(under: root)
        let now = Date()
        if let idx = entries.firstIndex(where: { $0.name.lowercased() == cleanName }) {
            let current = entries[idx]
            if let expectedVersion, expectedVersion != current.version {
                throw ProposalError.invalid("记忆「\(cleanName)」版本冲突：当前版本为 \(current.version)，期望版本为 \(expectedVersion)。请先读取最新版本。")
            }
            let updated = MemoryEntry(
                name: current.name,
                description: cleanDesc,
                content: cleanContent,
                version: current.version + 1,
                updatedAt: now
            )
            entries[idx] = updated
            saveAllUnlocked(entries, under: root)
            return updated
        } else {
            let created = MemoryEntry(
                name: cleanName,
                description: cleanDesc,
                content: cleanContent,
                version: 1,
                updatedAt: now
            )
            entries.insert(created, at: 0)
            saveAllUnlocked(entries, under: root)
            return created
        }
    }

    @discardableResult
    static func delete(name: String, under root: URL? = nil) -> Bool {
        let cleanName = sanitizeName(name)
        lock.lock()
        defer { lock.unlock() }
        var entries = loadAllUnlocked(under: root)
        let before = entries.count
        entries.removeAll { $0.name.lowercased() == cleanName || $0.name == name }
        guard entries.count != before else { return false }
        saveAllUnlocked(entries, under: root)
        return true
    }

    static func addQuick(_ text: String, under root: URL? = nil) -> MemoryEntry? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let stamp = Int(Date().timeIntervalSince1970)
        return try? write(
            name: "pref-\(stamp)",
            description: String(trimmed.prefix(80)),
            content: trimmed,
            under: root
        )
    }

    static func promptIndex(under root: URL? = nil) -> String {
        let entries = allEntries(under: root)
        guard !entries.isEmpty else { return "" }
        let lines = entries.prefix(20).map { entry in
            "- `\(entry.name)` (v\(entry.version)): \(entry.content)"
        }
        return "User persistent editing preferences & global memory (manageable via `manage_memory`):\n" + lines.joined(separator: "\n")
    }
}

enum UserSkillStore {
    struct UserSkillRecord: Codable, Identifiable {
        var id: String
        var title: String
        var summary: String
        var path: String
    }

    private static func sanitizeID(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        return String(String.UnicodeScalarView(trimmed.unicodeScalars.filter { allowed.contains($0) }))
    }

    static func list(under root: URL? = nil) -> [UserSkillRecord] {
        guard let dir = try? StoragePaths.userSkills(under: root),
              let folders = try? FileManager.default.contentsOfDirectory(
                at: dir, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles
              ) else {
            return []
        }
        var results: [UserSkillRecord] = []
        for folder in folders.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let skillFile = folder.appendingPathComponent("SKILL.md")
            guard let text = try? String(contentsOf: skillFile, encoding: .utf8) else { continue }
            let id = folder.lastPathComponent
            let (title, summary) = parseFrontmatter(text, fallbackID: id)
            results.append(UserSkillRecord(id: id, title: title, summary: summary, path: skillFile.path))
        }
        return results
    }

    static func read(id: String, under root: URL? = nil) -> String? {
        let clean = sanitizeID(id)
        guard !clean.isEmpty, let dir = try? StoragePaths.userSkills(under: root) else { return nil }
        let skillFile = dir.appendingPathComponent(clean, isDirectory: true).appendingPathComponent("SKILL.md")
        return try? String(contentsOf: skillFile, encoding: .utf8)
    }

    static func write(id: String, title: String?, summary: String?, content: String, under root: URL? = nil) throws -> UserSkillRecord {
        let clean = sanitizeID(id)
        guard !clean.isEmpty else {
            throw ProposalError.invalid("Skill ID 不能为空（建议使用小写字母与连字符，如 my-caption-style）。")
        }
        let body = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !body.isEmpty else {
            throw ProposalError.invalid("Skill 内容不能为空。")
        }
        let dir = try StoragePaths.userSkills(under: root)
            .appendingPathComponent(clean, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let skillFile = dir.appendingPathComponent("SKILL.md")

        let finalText: String
        if body.hasPrefix("---") {
            finalText = body + "\n"
        } else {
            let resolvedTitle = (title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? title! : clean
            let resolvedSummary = (summary?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? summary! : resolvedTitle
            finalText = """
            ---
            name: \(clean)
            description: \(resolvedSummary)
            ---

            # \(resolvedTitle)

            \(body)
            """
        }
        try finalText.write(to: skillFile, atomically: true, encoding: .utf8)
        let parsed = parseFrontmatter(finalText, fallbackID: clean)
        return UserSkillRecord(id: clean, title: parsed.0, summary: parsed.1, path: skillFile.path)
    }

    @discardableResult
    static func delete(id: String, under root: URL? = nil) -> Bool {
        let clean = sanitizeID(id)
        guard !clean.isEmpty, let dir = try? StoragePaths.userSkills(under: root) else { return false }
        let folder = dir.appendingPathComponent(clean, isDirectory: true)
        guard FileManager.default.fileExists(atPath: folder.path) else { return false }
        return (try? FileManager.default.removeItem(at: folder)) != nil
    }

    private static func parseFrontmatter(_ text: String, fallbackID: String) -> (String, String) {
        var title = fallbackID
        var summary = ""
        let lines = text.components(separatedBy: .newlines)
        if lines.first?.trimmingCharacters(in: .whitespaces) == "---" {
            for line in lines.dropFirst() {
                let t = line.trimmingCharacters(in: .whitespaces)
                if t == "---" { break }
                if t.hasPrefix("name:") {
                    let v = String(t.dropFirst(5)).trimmingCharacters(in: CharacterSet(charactersIn: " \"'"))
                    if !v.isEmpty { title = v }
                } else if t.hasPrefix("description:") {
                    let v = String(t.dropFirst(12)).trimmingCharacters(in: CharacterSet(charactersIn: " \"'"))
                    if !v.isEmpty { summary = v }
                }
            }
        }
        if summary.isEmpty {
            summary = lines.first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty && !$0.hasPrefix("---") }) ?? title
        }
        return (title, String(summary.prefix(160)))
    }
}
