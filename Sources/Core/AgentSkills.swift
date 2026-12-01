import Foundation

struct AgentSkill: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let example: String
    let keywords: [String]
    let usesTranscript: Bool
    let references: [String]
}

struct AgentSkills {
    private struct Manifest: Decodable {
        let version: Int
        let skills: [AgentSkill]
    }

    static var builtIn: AgentSkills { shared }

    static var shared: AgentSkills {
        let bundled = Bundle.main.resourceURL?.appendingPathComponent("Skills", isDirectory: true)
            ?? helperBundledSkillsDirectory()
        let userDir = try? StoragePaths.userSkills()
        return AgentSkills(directory: bundled, extraDirectories: [userDir].compactMap { $0 })
    }

    let entries: [AgentSkill]
    private let directories: [String: URL]

    init(directory: URL?, extraDirectories: [URL] = []) {
        var loaded: [AgentSkill] = []
        var locations: [String: URL] = [:]
        if let directory {
            let items = Self.loadManifestSkills(in: directory)
            for item in items {
                loaded.append(item)
                locations[item.id] = directory.appendingPathComponent(item.id, isDirectory: true)
            }
        }
        for extra in extraDirectories {
            for custom in Self.discoverCustomSkills(in: extra) where locations[custom.skill.id] == nil {
                loaded.append(custom.skill)
                locations[custom.skill.id] = custom.folder
            }
        }
        entries = loaded
        directories = locations
    }

    var index: String {
        entries.map { "\($0.id): \($0.summary)" }.joined(separator: "\n")
    }

    func select(_ id: String, for request: String) -> AgentSkill? {
        if !id.isEmpty { return entries.first { $0.id == id } }
        return entries.reversed().max {
            score($0, for: request) < score($1, for: request)
        }.flatMap { score($0, for: request) > 0 ? $0 : nil }
    }

    private func score(_ skill: AgentSkill, for request: String) -> Int {
        skill.keywords.filter { request.localizedCaseInsensitiveContains($0) }.count
    }

    func read(_ id: String, reference: String?) throws -> String {
        guard let skill = entries.first(where: { $0.id == id }),
              let folder = directories[id],
              reference.map(skill.references.contains) ?? true else {
            throw ProposalError.invalid("未知的 Skill 或参考文件。")
        }
        let target = folder.appendingPathComponent(reference ?? "SKILL.md").standardizedFileURL
        guard target.path.hasPrefix(folder.standardizedFileURL.path + "/") else {
            throw ProposalError.invalid("未知的 Skill 或参考文件。")
        }
        let body = try String(contentsOf: target, encoding: .utf8)
        if reference == nil, !skill.references.isEmpty {
            return body + "\nReferences: " + skill.references.joined(separator: ", ")
        }
        return body
    }

    private static func loadManifestSkills(in directory: URL) -> [AgentSkill] {
        guard let data = try? Data(contentsOf: directory.appendingPathComponent("manifest.json")),
              let manifest = try? JSONDecoder().decode(Manifest.self, from: data),
              manifest.version == 1 else {
            return []
        }
        return manifest.skills
    }

    private static func discoverCustomSkills(in root: URL) -> [(skill: AgentSkill, folder: URL)] {
        let files = FileManager.default
        guard let items = try? files.contentsOfDirectory(
            at: root, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey], options: .skipsHiddenFiles
        ) else { return [] }
        return items.compactMap { folder in
            guard (try? folder.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else { return nil }
            let md = folder.appendingPathComponent("SKILL.md")
            guard let text = try? String(contentsOf: md, encoding: .utf8), text.utf8.count <= 64_000 else { return nil }
            let id = folder.lastPathComponent
            let parsed = parseFrontmatter(text, fallbackID: id)
            return (parsed, folder)
        }
    }

    private static func parseFrontmatter(_ markdown: String, fallbackID: String) -> AgentSkill {
        var title = fallbackID
        var summary = "用户自定义剪辑工作流"
        let lines = markdown.components(separatedBy: .newlines)
        if lines.first == "---", let end = lines.dropFirst().firstIndex(of: "---") {
            for line in lines[1..<end] {
                let parts = line.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
                guard parts.count == 2 else { continue }
                if parts[0] == "name", !parts[1].isEmpty { title = parts[1] }
                if parts[0] == "description", !parts[1].isEmpty { summary = parts[1] }
            }
        } else if let heading = lines.first(where: { $0.hasPrefix("# ") }) {
            title = String(heading.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        }
        let usesTranscript = markdown.localizedCaseInsensitiveContains("transcript") || markdown.contains("转录")
        return AgentSkill(
            id: fallbackID,
            title: title,
            summary: summary,
            example: "使用「\(title)」处理当前工程",
            keywords: [title, fallbackID],
            usesTranscript: usesTranscript,
            references: []
        )
    }

    private static func helperBundledSkillsDirectory() -> URL? {
        let executable = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
        let candidate = executable.deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Resources/Skills", isDirectory: true)
        return FileManager.default.fileExists(atPath: candidate.path) ? candidate : nil
    }
}
