import Foundation

@main
enum MCPServer {
    @MainActor
    static func main() async {
        let args = Array(CommandLine.arguments.dropFirst())
        if args.contains("--help") || args.contains("-h") {
            let help = "Usage: winurechatcut-mcp [optional /path/to/project.winurecut]\n"
            FileHandle.standardError.write(Data(help.utf8))
            return
        }
        let configuredProject: URL?
        if let first = args.first, !first.hasPrefix("-") {
            configuredProject = URL(fileURLWithPath: first).standardizedFileURL
        } else if let envPath = ProcessInfo.processInfo.environment["WINURECHATCUT_PROJECT"], !envPath.isEmpty {
            configuredProject = URL(fileURLWithPath: envPath).standardizedFileURL
        } else {
            configuredProject = nil
        }
        let socketURL = try? StoragePaths.mcpSocket()

        while let text = readLine() {
            guard text.utf8.count <= 2_000_000,
                  let message = try? JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any] else {
                send(["id": NSNull(), "error": ["code": -32700, "message": "Invalid JSON"]])
                continue
            }
            guard let id = message["id"] else { continue }
            guard message["jsonrpc"] as? String == "2.0", let method = message["method"] as? String else {
                send(["id": id, "error": ["code": -32600, "message": "Invalid request"]])
                continue
            }
            let params = message["params"] as? [String: Any] ?? [:]
            switch method {
            case "initialize":
                let requested = params["protocolVersion"] as? String
                let supported = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"]
                send(["id": id, "result": [
                    "protocolVersion": supported.first { $0 == requested } ?? supported[0],
                    "capabilities": ["tools": [String: Any]()],
                    "serverInfo": ["name": "winurechatcut", "version": "0.6.0"]
                ]])
            case "ping":
                send(["id": id, "result": [String: Any]()])
            case "tools/list":
                send(["id": id, "result": ["tools": MCPToolCatalog.tools]])
            case "tools/call":
                do {
                    let blocks = try await callTool(params, configuredProject: configuredProject, socketURL: socketURL)
                    send(["id": id, "result": [
                        "content": blocks.map(\.dictionary),
                        "isError": false
                    ]])
                } catch {
                    send(["id": id, "result": [
                        "content": [["type": "text", "text": error.localizedDescription]],
                        "isError": true
                    ]])
                }
            default:
                send(["id": id, "error": ["code": -32601, "message": "Unknown method"]])
            }
        }
    }

    @MainActor
    private static func callTool(_ params: [String: Any], configuredProject: URL?, socketURL: URL?) async throws -> [MCPContentBlock] {
        guard let name = params["name"] as? String else {
            throw ProposalError.invalid("Missing tool name.")
        }
        let arguments = params["arguments"] as? [String: Any] ?? [:]
        if let socketURL,
           let liveBlocks = try LiveMCPSocketClient.call(
               socketURL: socketURL, tool: name, arguments: arguments, projectPath: configuredProject?.path
           ) {
            return liveBlocks
        }
        return try await MCPToolCatalog.executeOffline(name: name, arguments: arguments, defaultProject: configuredProject)
    }

    private static func send(_ body: [String: Any]) {
        var message = body
        message["jsonrpc"] = "2.0"
        guard var data = try? JSONSerialization.data(withJSONObject: message) else { return }
        data.append(10)
        FileHandle.standardOutput.write(data)
    }
}
