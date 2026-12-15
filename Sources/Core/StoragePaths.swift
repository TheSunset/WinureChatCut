import Foundation

enum StoragePaths {
    enum AgentProvider: String {
        case codex
        case antigravity
        case claude
    }

    static func support() throws -> URL {
        try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                    appropriateFor: nil, create: true)
    }

    static func root() throws -> URL {
        try support().appendingPathComponent("WinureChatCut", isDirectory: true)
    }

    static func mcpSocket(under root: URL? = nil) throws -> URL {
        let directory = try root ?? Self.root()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        return directory.appendingPathComponent("mcp.sock")
    }

    static func userSkills(under root: URL? = nil) throws -> URL {
        let directory = try (root ?? Self.root()).appendingPathComponent("Skills", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    static func agentHome(for provider: AgentProvider, under root: URL) throws -> URL {
        let files = FileManager.default
        let directory = root.appendingPathComponent("Agents", isDirectory: true)
            .appendingPathComponent("Providers", isDirectory: true)
            .appendingPathComponent(provider.rawValue, isDirectory: true)
        let home = directory.appendingPathComponent("home", isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true,
                                  attributes: [.posixPermissions: 0o700])
        if provider == .codex, !files.fileExists(atPath: home.path) {
            let legacy = root.appendingPathComponent("Codex", isDirectory: true)
            if files.fileExists(atPath: legacy.path) {
                let info = try legacy.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
                if info.isDirectory == true, info.isSymbolicLink != true {
                    do { try files.moveItem(at: legacy, to: home) }
                    catch {
                        guard files.fileExists(atPath: home.path) else { throw error }
                    }
                }
            }
        }
        try files.createDirectory(at: home, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        return home
    }
}
