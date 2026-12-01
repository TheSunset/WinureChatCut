import Darwin
import Foundation

@MainActor
final class CodexProcess {
    typealias Object = [String: Any]

    private struct Request {
        let response: CheckedContinuation<Object, Error>
        let timeout: Task<Void, Never>
    }

    private let process: Process
    private let profileDirectory: URL
    private let input: FileHandle
    private let output: FileHandle
    private let lifetime: FileHandle
    private var reader: Task<Void, Never>?
    private var requests: [Int: Request] = [:]
    private var sequence = 0
    private var buffer = Data()
    private var closed = false

    var events: ((String, Object) -> Void)?
    var toolCall: ((String, Object) -> Object)?
    var asyncToolCall: ((String, Object) async -> Object)?
    var disconnected: ((Error) -> Void)?

    private static let restrictedFeatures = [
        "apps", "auth_elicitation", "browser_use", "browser_use_external", "browser_use_full_cdp_access",
        "code_mode", "computer_use", "enable_mcp_apps", "hooks", "image_generation", "in_app_browser",
        "memories", "multi_agent", "plugin_sharing", "plugins", "remote_plugin", "shell_snapshot",
        "shell_tool", "skill_mcp_dependency_install", "tool_call_mcp_elicitation", "tool_suggest",
        "unified_exec", "workspace_dependencies"
    ]
    private static let sharedLoginMarker = ".shared-codex-login"
    private static let loginDisabledMarker = ".local-login-reuse-disabled"

    static func findExecutable() throws -> URL {
        let files = FileManager.default
        let home = files.homeDirectoryForCurrentUser.path
        let path = [
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex",
            "/Applications/Codex.app/Contents/Resources/codex",
            "\(home)/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex",
            "\(home)/Applications/Codex.app/Contents/Resources/codex",
            "/opt/homebrew/bin/codex", "/usr/local/bin/codex", "\(home)/.local/bin/codex",
            "\(home)/.npm-global/bin/codex", "\(home)/.volta/bin/codex"
        ] + (ProcessInfo.processInfo.environment["PATH"] ?? "").split(separator: ":")
            .map { String($0) + "/codex" }
        guard let executable = path.first(where: { $0.hasPrefix("/") && files.isExecutableFile(atPath: $0) }) else {
            throw ProposalError.invalid("未找到 Codex。请安装带 Codex 的 ChatGPT 桌面版或官方 Codex CLI。")
        }
        return URL(fileURLWithPath: executable)
    }

    static func start() async throws -> CodexProcess {
        let files = FileManager.default
        let home = try StoragePaths.agentHome(for: .codex, under: StoragePaths.root())
        let executable = try findExecutable()
        let configured = ProcessInfo.processInfo.environment["CODEX_HOME"]
        let localProfile = configured.flatMap { $0.hasPrefix("/") ? URL(fileURLWithPath: $0, isDirectory: true) : nil }
            ?? files.homeDirectoryForCurrentUser.appendingPathComponent(".codex", isDirectory: true)
        return try await start(executable: executable, home: home, reusingLoginFrom: localProfile)
    }

    static func start(executable: URL, home: URL, reusingLoginFrom localProfile: URL? = nil,
                      supervisor: URL? = nil) async throws -> CodexProcess {
        try Task.checkCancellation()
        if let localProfile {
            // Inaccessible caches should leave the regular Codex sign-in available.
            try? seedLogin(from: localProfile, to: home)
        }
        let helper = supervisor ?? Bundle.main.bundleURL
            .appendingPathComponent("Contents/Helpers/winurechatcut-codex-supervisor")
        let client = try CodexProcess(executable: executable, home: home, supervisor: helper)
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1"
        do {
            try await withTaskCancellationHandler {
                _ = try await client.request("initialize", [
                    "clientInfo": ["name": "winurechatcut", "title": "WinureChatCut", "version": version],
                    "capabilities": ["experimentalApi": true]
                ])
            } onCancel: {
                Task { @MainActor in client.stop() }
            }
            try Task.checkCancellation()
            try client.write(["method": "initialized"])
            return client
        } catch {
            client.stop()
            try Task.checkCancellation()
            throw ProposalError.invalid("无法启动 Codex App Server。请确认桌面版或 Codex CLI 已更新。")
        }
    }

    static func seedLogin(from localProfile: URL, to profile: URL) throws {
        let files = FileManager.default
        let source = localProfile.appendingPathComponent("auth.json").standardizedFileURL
        let destination = profile.appendingPathComponent("auth.json")
        let shared = profile.appendingPathComponent(sharedLoginMarker)
        let disabled = profile.appendingPathComponent(loginDisabledMarker)
        let target = try? files.destinationOfSymbolicLink(atPath: destination.path)
        let wasManaged = files.fileExists(atPath: shared.path)
        if files.fileExists(atPath: disabled.path) {
            if wasManaged || target != nil { try removeSharedLogin(in: profile) }
            return
        }
        guard source.resolvingSymlinksInPath() != profile.resolvingSymlinksInPath().appendingPathComponent("auth.json"),
              let metadata = try? source.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey]),
              metadata.isRegularFile == true, metadata.isSymbolicLink != true,
              let size = metadata.fileSize, (1...1_048_576).contains(size) else { return }
        if target == source.path {
            try mark(shared)
            return
        }
        guard wasManaged || (target == nil && !files.fileExists(atPath: destination.path)) else { return }

        try files.createDirectory(at: profile, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        if wasManaged {
            let staging = profile.appendingPathComponent(".login-link-\(UUID())")
            defer { try? files.removeItem(at: staging) }
            try files.createSymbolicLink(at: staging, withDestinationURL: source)
            guard rename(staging.path, destination.path) == 0 else {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
        } else {
            try files.createSymbolicLink(at: destination, withDestinationURL: source)
        }
        try mark(shared)
    }

    private static func mark(_ url: URL) throws {
        do {
            try Data().write(to: url, options: .withoutOverwriting)
        } catch let error as CocoaError where error.code == .fileWriteFileExists {
            return
        }
    }

    func disableLoginReuse() throws -> Bool {
        let files = FileManager.default
        let auth = profileDirectory.appendingPathComponent("auth.json")
        let hasSharedLogin = files.fileExists(atPath: profileDirectory.appendingPathComponent(Self.sharedLoginMarker).path)
            || (try? files.destinationOfSymbolicLink(atPath: auth.path)) != nil
        try Self.mark(profileDirectory.appendingPathComponent(Self.loginDisabledMarker))
        return hasSharedLogin
    }

    func detachSharedLogin() async throws {
        stop()
        for _ in 0..<40 where process.isRunning { try await Task.sleep(for: .milliseconds(50)) }
        guard !process.isRunning else { throw ProposalError.invalid("Codex 后台服务尚未退出，请稍后重试。") }
        try Self.removeSharedLogin(in: profileDirectory)
    }

    private static func removeSharedLogin(in profile: URL) throws {
        for name in ["auth.json", Self.sharedLoginMarker] {
            do { try FileManager.default.removeItem(at: profile.appendingPathComponent(name)) }
            catch let error as CocoaError where error.code == .fileNoSuchFile { continue }
        }
    }

    private init(executable: URL, home: URL, supervisor: URL) throws {
        profileDirectory = home
        let workspace = home.appendingPathComponent("Workspace", isDirectory: true)
        try FileManager.default.createDirectory(at: workspace, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        let inputPipe = Pipe()
        let outputPipe = Pipe()
        let lifetimePipe = Pipe()
        input = inputPipe.fileHandleForWriting
        output = outputPipe.fileHandleForReading
        lifetime = lifetimePipe.fileHandleForWriting
        guard fcntl(lifetime.fileDescriptor, F_SETFD, FD_CLOEXEC) != -1 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        process = Process()
        process.executableURL = supervisor
        process.arguments = [executable.path] + Self.restrictedFeatures.flatMap { ["-c", "features.\($0)=false"] }
            + ["-c", "tools.view_image=false", "-c", "web_search=disabled", "app-server", "--listen", "stdio://"]
        process.currentDirectoryURL = workspace
        let copied = ["PATH", "HOME", "USER", "LOGNAME", "TMPDIR", "LANG", "LC_ALL", "LC_CTYPE", "TZ",
                      "HTTPS_PROXY", "HTTP_PROXY", "NO_PROXY", "https_proxy", "http_proxy", "no_proxy", "SSL_CERT_FILE"]
        let environment = ProcessInfo.processInfo.environment.filter { copied.contains($0.key) }
        process.environment = environment.merging(["CODEX_HOME": home.path]) { _, new in new }
        process.standardInput = inputPipe
        process.standardOutput = outputPipe
        // The supervisor uses descriptor 2 for the lifetime pipe. It redirects
        // the actual App Server's stderr to /dev/null before launching it.
        process.standardError = lifetimePipe.fileHandleForReading

        defer { try? lifetimePipe.fileHandleForReading.close() }
        try process.run()
        let (chunks, feed) = AsyncStream.makeStream(of: Data.self, bufferingPolicy: .bufferingOldest(64))
        output.readabilityHandler = { handle in
            let chunk = handle.availableData
            if chunk.isEmpty { feed.finish() }
            else if case .dropped = feed.yield(chunk) { feed.finish() }
        }
        process.terminationHandler = { _ in feed.finish() }
        reader = Task { [weak self] in
            for await chunk in chunks {
                self?.ingest(chunk)
            }
            self?.close(ProposalError.invalid("Codex 连接已结束。可重新发送以启动新会话。"))
        }
    }

    deinit {
        reader?.cancel()
        output.readabilityHandler = nil
        try? lifetime.close()
    }

    func request(_ method: String, _ params: Object = [:]) async throws -> Object {
        guard !closed else { throw ProposalError.invalid("Codex 连接已关闭。") }
        sequence += 1
        let id = sequence
        return try await withCheckedThrowingContinuation { response in
            let timeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(20))
                guard !Task.isCancelled else { return }
                let request = self?.requests.removeValue(forKey: id)
                request?.response.resume(throwing: ProposalError.invalid("Codex 请求超时（\(method)）。"))
            }
            requests[id] = Request(response: response, timeout: timeout)
            do { try write(["method": method, "id": id, "params": params]) }
            catch { close(ProposalError.invalid("无法向 Codex 发送请求。")) }
        }
    }

    func stop() { close(CancellationError()) }

    private func write(_ message: Object) throws {
        var line = try JSONSerialization.data(withJSONObject: message)
        line.append(10)
        try input.write(contentsOf: line)
    }

    private func ingest(_ chunk: Data) {
        guard !closed else { return }
        buffer.append(chunk)
        while let newline = buffer.firstIndex(of: 10) {
            guard buffer.distance(from: buffer.startIndex, to: newline) <= 2_000_000 else {
                close(ProposalError.invalid("Codex 返回的消息过长。"))
                return
            }
            let line = buffer[..<newline]
            buffer = Data(buffer[buffer.index(after: newline)...])
            guard !line.isEmpty else { continue }
            guard let message = (try? JSONSerialization.jsonObject(with: line)) as? Object else {
                close(ProposalError.invalid("Codex 返回了无法识别的消息。"))
                return
            }
            handle(message)
        }
        if buffer.count > 2_000_000 { close(ProposalError.invalid("Codex 返回的消息过长。")) }
    }

    private func handle(_ message: Object) {
        if let method = message["method"] as? String {
            let params = message["params"] as? Object ?? [:]
            if let id = message["id"] {
                if method == "item/tool/call", let asyncToolCall {
                    Task { @MainActor [weak self] in
                        let result = await asyncToolCall(method, params)
                        try? self?.write(["id": id, "result": result])
                    }
                    return
                }
                do {
                    if method == "item/tool/call", let result = toolCall?(method, params) {
                        try write(["id": id, "result": result])
                    } else {
                        try write(["id": id, "error": ["code": -32601, "message": "This action is unavailable in WinureChatCut."]])
                    }
                } catch { close(error) }
            } else {
                events?(method, params)
            }
            return
        }
        guard let id = message["id"] as? Int, let request = requests.removeValue(forKey: id) else { return }
        request.timeout.cancel()
        if let error = message["error"] as? Object {
            let detail = (error["message"] as? String ?? "未知错误").prefix(300)
            request.response.resume(throwing: ProposalError.invalid("Codex 请求失败：\(detail)"))
        } else {
            request.response.resume(returning: message["result"] as? Object ?? [:])
        }
    }

    private func close(_ error: Error) {
        guard !closed else { return }
        closed = true
        output.readabilityHandler = nil
        reader?.cancel()
        reader = nil
        try? input.close()
        try? lifetime.close()
        let pending = requests.values
        requests.removeAll()
        for request in pending {
            request.timeout.cancel()
            request.response.resume(throwing: error)
        }
        disconnected?(error)
    }
}
