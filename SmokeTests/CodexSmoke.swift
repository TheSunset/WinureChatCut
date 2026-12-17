import AVFoundation
import Foundation

@main
enum CodexSmoke {
    @MainActor
    static func main() async throws {
        if CommandLine.arguments.contains("app-server") {
            fakeServer()
            return
        }
        if CommandLine.arguments.contains("acp") {
            fakeAntigravityACPServer()
            return
        }
        try await verifyEditingLoop()
        let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let supervisor = URL(fileURLWithPath: CommandLine.arguments[2]).standardizedFileURL
        if CommandLine.arguments.contains("--real") {
            let executable = try CodexProcess.findExecutable()
            let home = try StoragePaths.agentHome(for: .codex, under: root)
            let connection = CodexConnection {
                try await CodexProcess.start(executable: executable, home: home, supervisor: supervisor)
            }
            async let first = connection.connect()
            async let second = connection.connect()
            let (process, chatProcess) = try await (first, second)
            precondition(process === chatProcess)
            defer { connection.shutdown() }
            let account = try await process.request("account/read", ["refreshToken": false])
            guard account["requiresOpenaiAuth"] != nil else { throw CocoaError(.fileReadCorruptFile) }
            let thread = try await process.request("thread/start", ["approvalPolicy": "never", "sandbox": "read-only", "ephemeral": true])
            guard (thread["thread"] as? CodexProcess.Object)?["id"] is String else {
                throw CocoaError(.fileReadCorruptFile)
            }
            print("Official embedded Codex: concurrent connections shared a single process and account/read succeeded.")
            return
        }

        try verifyProjectWriteBoundaries()
        try await verifyOfflineMediaImport(root: root)
        let executable = URL(fileURLWithPath: CommandLine.arguments[0]).standardizedFileURL
        try verifyProviderLayout(root: root)
        try await verifyLoginReuse(executable: executable, root: root, supervisor: supervisor)
        var launches = 0
        let connection = CodexConnection {
            launches += 1
            return try await CodexProcess.start(executable: executable, home: root, supervisor: supervisor)
        }
        let process = try await connection.connect()
        defer { process.stop() }
        _ = try await process.request("account/read")
        let chat = CodexChat(connection: connection)
        let other = CodexChat(connection: connection)
        defer { chat.stop() }
        chat.send("加一条字幕", model: "selected-model", clips: [], captions: [])
        other.send("另一个工程", model: "selected-model", clips: [], captions: [])
        try await wait(chat)
        try await wait(other)
        let first = chat.messages.map(\.text)
        guard first == ["加一条字幕", "提案已准备好"], let proposal = chat.proposal,
              proposal.operations.first?.action == .caption else {
            throw ProposalError.invalid("Unexpected chat output: \(first)")
        }
        let (_, captions) = try proposal.apply(to: [], captions: [])
        precondition(other.messages.map(\.text) == ["另一个工程", "另一个工程的提案"])
        precondition(other.proposal?.operations.first?.text == "另一个工程字幕")
        chat.applied()
        chat.send("刚才加了什么？", model: "selected-model", clips: [], captions: captions)
        try await wait(chat)
        guard chat.messages.last?.text == "这是同一段对话。" else {
            throw ProposalError.invalid("The second message did not reuse the first thread.")
        }
        other.send("等待中", model: "selected-model", clips: [], captions: [])
        for _ in 0..<100 where other.messages.last?.text != "等待回复" {
            try await Task.sleep(for: .milliseconds(10))
        }
        precondition(other.messages.last?.text == "等待回复" && other.pending)
        other.stop(with: "已停止")
        chat.send("还能继续吗？", model: "selected-model", clips: [], captions: captions)
        try await wait(chat)
        let stats = try await process.request("probe/stats")
        precondition(launches == 1 && stats["interrupts"] as? Int == 1)
        precondition(chat.messages.last?.text == "这是同一段对话。")
        let silent = CodexChat(connection: connection, responseTimeout: .milliseconds(100))
        silent.send("无响应", model: "selected-model", clips: [], captions: [])
        for _ in 0..<100 where silent.pending {
            try await Task.sleep(for: .milliseconds(10))
        }
        precondition(!silent.pending && silent.failure?.contains("没有返回进度") == true)
        let sameProcess = try await connection.connect()
        precondition(sameProcess === process && launches == 1)
        connection.shutdown()
        do {
            _ = try await connection.connect()
            preconditionFailure("A connection must stay closed during app termination.")
        } catch is CancellationError {}
        print("Codex provider: one process for account and two projects, independent replies/proposals, and scoped interruption passed.")
        try await verifySkill(executable: executable, root: root, supervisor: supervisor)
        try await verifyAntigravityAndLiveMCP(executable: executable, root: root, supervisor: supervisor)
    }

    @MainActor
    private static func verifyEditingLoop() async throws {
        var doc = ProjectDocument()
        var video = Clip(url: URL(fileURLWithPath: "/tmp/test.mp4"), duration: 4, end: 4, position: 0)
        video.linkGroupID = UUID()
        var audio = video
        audio.id = UUID()
        audio.audioOnly = true
        audio.lane = -1
        doc.clips = [video, audio]
        let original = doc
        var writes = 0
        func call(_ name: String, _ args: [String: Any]) async throws -> [String: Any] {
            let result = try await ExpandedMCPTools.execute(name: name, arguments: args, loadDocument: { doc },
                saveDocument: { mutate in try mutate(&doc); writes += 1 }, live: nil)
            return try JSONSerialization.jsonObject(with: Data(result[0].text!.utf8)) as! [String: Any]
        }
        let snapshot = try await call("inspect_item", [:])
        let operations: [[String: Any]] = [
            ["action": "effect", "clipID": video.id.uuidString, "text": "暗角", "amount": 0.5],
            ["action": "cut_ranges", "clipID": video.id.uuidString, "ranges": [["start": 1, "end": 2]], "ripple": true]
        ]
        var args: [String: Any] = ["revision": snapshot["revision"]!, "operations": operations]
        let trial = try await call("edit_item", args)
        precondition(trial["durationSeconds"] as? Double == 3 && writes == 0 && doc == original)
        args["commit"] = true
        args["operations"] = operations + [["action": "remove", "clipID": UUID().uuidString]]
        do { _ = try await call("edit_item", args); preconditionFailure() } catch is ProposalError {}
        precondition(doc == original && writes == 0)
        args["operations"] = operations
        _ = try await call("edit_item", args)
        precondition(doc.clips.count == 4 && doc.clips.first?.vignette == 0.5)
        let pairs = Dictionary(grouping: doc.clips, by: { $0.linkGroupID! })
        precondition(pairs.count == 2 && pairs.values.allSatisfy {
            $0.count == 2 && $0[0].position == $0[1].position && $0[0].length == $0[1].length
        })
        do { _ = try await call("edit_item", args); preconditionFailure() } catch is ProposalError {}
        precondition(writes == 1)
        doc = original
        doc.transcripts = [TimedTranscript(source: video.url, segments: [.init(start: 1, end: 2, text: "口癖")])]
        doc.trackStates = [-1: TimelineTrackState(locked: true)]
        func deletion() async throws -> [String: Any] {
            let script = try await call("read_script", ["clipID": video.id.uuidString])
            return ["clipID": video.id.uuidString, "scriptRevision": script["scriptRevision"]!,
                    "deleteSentenceIndices": [0], "smoothAudio": false]
        }
        let locked = try await deletion()
        do { _ = try await call("apply_script", locked); preconditionFailure() } catch is ProposalError {}
        doc.trackStates = nil
        do { _ = try await call("apply_script", locked); preconditionFailure() } catch is ProposalError {}
        let fresh = try await deletion()
        _ = try await call("apply_script", fresh)
        precondition(writes == 2 && doc.clips.count == 4)
        print("Agent inspection, simulation, atomic commit, linked cuts, locks and stale revision checks passed.")
    }

    @MainActor
    private static func verifyProjectWriteBoundaries() throws {
        var document = ProjectDocument()
        for index in 1..<ProjectDocument.maxSequenceCount {
            try document.createSequence(named: "Sequence \(index)", canvas: .landscape1080p, copyCurrent: false)
        }
        let reopened = try ProjectDocument.read(document.package())
        precondition(reopened.sequenceSummaries.count == ProjectDocument.maxSequenceCount)
        do {
            try document.createSequence(named: "Overflow", canvas: .landscape1080p, copyCurrent: false)
            preconditionFailure("Creating a sequence past the limit should fail.")
        } catch is ProposalError {}
        precondition(document == reopened)
        document.otherSequences?.append(TimelineSequence(name: "Previously saved overflow"))
        let legacy = try ProjectDocument.read(document.package())
        precondition(legacy.sequenceSummaries.count == ProjectDocument.maxSequenceCount + 1)

        let original = ProjectDocument()
        var result = original
        result.captions = [Caption(start: 0, end: 1, text: "ASR")]
        var current = original
        current.chatHistory = [SavedChatMessage(user: true, text: "Keep this message")]
        try MCPToolCatalog.commitMediaResult(result, basedOn: original, into: &current)
        precondition(current.captions == result.captions && current.chatHistory?.count == 1)
        do {
            try MCPToolCatalog.commitMediaResult(result, basedOn: original, into: &current)
            preconditionFailure("An older result must not replace a newer result.")
        } catch is ProposalError {}
        var switched = original
        try switched.createSequence(named: "Other", canvas: .landscape1080p, copyCurrent: false)
        do {
            try MCPToolCatalog.commitMediaResult(result, basedOn: original, into: &switched)
            preconditionFailure("A result must not land on a different active timeline.")
        } catch is ProposalError {}
        precondition(switched.currentSequenceName == "Other" && switched.captions == nil)
        print("Project sequence limits, legacy recovery, and stale media result checks passed.")
    }

    @MainActor
    private static func verifyOfflineMediaImport(root: URL) async throws {
        let fixture = root.appendingPathComponent("offline-import-\(UUID())", isDirectory: true)
        try FileManager.default.createDirectory(at: fixture, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: fixture) }
        let format = AVAudioFormat(standardFormatWithSampleRate: 16_000, channels: 1)!
        let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 16_000)!
        pcm.frameLength = pcm.frameCapacity
        pcm.floatChannelData![0].update(repeating: 0, count: Int(pcm.frameLength))
        let audio = fixture.appendingPathComponent("source.wav")
        do {
            let file = try AVAudioFile(forWriting: audio, settings: format.settings)
            try file.write(from: pcm)
        }
        let library = ProjectLibrary(directory: fixture)
        let project = try library.create(ProjectDocument(), named: "Import")
        _ = try await MCPToolCatalog.executeOffline(
            name: "import_media", arguments: ["paths": [audio.path], "appendToTimeline": true], defaultProject: project
        )
        let loaded = try ProjectDocument.load(project)
        precondition(loaded.clips.count == 1 && loaded.media?.count == 1)
        if CommandLine.arguments.count > 3 {
            let video = CommandLine.arguments[3]
            _ = try await MCPToolCatalog.executeOffline(
                name: "import_media", arguments: ["paths": [video], "appendToTimeline": true], defaultProject: project
            )
            let imported = try ProjectDocument.load(project)
            precondition(imported.clips.map(\.track) == [-1, 1, -2])
            precondition(imported.clips[1].volume == 0 && imported.clips[2].audioOnly == true)
            precondition(imported.clips[1].linkGroupID != nil && imported.clips[1].linkGroupID == imported.clips[2].linkGroupID)
            let proposal = EditProposal(fingerprint: try EditProposal.signature(imported.clips, []), operations: [
                .init(action: .placeMedia, mediaID: imported.media!.last!.id, placement: "append")
            ])
            let result = try proposal.apply(to: imported)
            precondition(result.clips.suffix(2).map(\.track) == [1, -1])
            precondition(result.clips[3].position == result.clips[4].position)
        }
        print("Offline media import coordinated write and reopen passed.")
    }

    private static let speechClipID = UUID(uuidString: "9C553FF1-291B-46F5-8FD4-303521ADB64F")!

    @MainActor
    private static func verifySkill(executable: URL, root: URL, supervisor: URL) async throws {
        let skills = AgentSkills(directory: URL(fileURLWithPath: "Resources/Skills", isDirectory: true))
        precondition(skills.entries.count == 28 && skills.select("", for: "去掉口癖")?.id == "talking-head")
        precondition(skills.select("", for: "改成9:16竖屏")?.id == "vertical-reframe")
        precondition(skills.select("", for: "用 HTML 做一个透明动效")?.id == "create-motion-graphics")
        precondition(skills.select("", for: "多机位同步对齐")?.id == "multicam-sync")
        precondition((try? skills.read("talking-head", reference: "../manifest.json")) == nil)
        let home = root.appendingPathComponent("skill-smoke")
        let connection = CodexConnection {
            try await CodexProcess.start(executable: executable, home: home, supervisor: supervisor)
        }
        defer { connection.shutdown() }
        let chat = CodexChat(connection: connection, skills: skills)
        let clip = Clip(id: speechClipID, url: root.appendingPathComponent("speech.mp4"), duration: 4,
                        end: 4, position: 5)
        let transcript = TimedTranscript(source: clip.url, segments: [.init(start: 1, end: 2, text: "口癖")])
        chat.send("验证工作流", model: "selected-model", clips: [clip], captions: [], reference: clip.id,
                  skill: skills.select("talking-head", for: ""), transcripts: [transcript])
        try await wait(chat)
        guard let draft = chat.proposal, chat.workflow == "口播精剪" else {
            throw ProposalError.invalid("Skill invocation did not produce a validated edit.")
        }
        let (edited, _) = try draft.apply(to: [clip], captions: [])
        precondition(edited.count == 2 && edited[0].end == 1 && edited[1].start == 2 && edited[1].position == 6)
        print("Skill turn: selected manifest entry, loaded SKILL.md, read timed speech, and applied a native ripple cut.")
    }

    @MainActor
    private static func verifyAntigravityAndLiveMCP(executable: URL, root: URL, supervisor: URL) async throws {
        // 1. Verify Antigravity ~/.gemini/config/mcp_config.json non-destructive installer & login-state symlinks
        let fakeHome = root.appendingPathComponent("agy-home-\(UUID().uuidString.prefix(8))", isDirectory: true)
        let fakeUserGemini = fakeHome.appendingPathComponent(".gemini", isDirectory: true)
        let configDir = fakeUserGemini.appendingPathComponent("config", isDirectory: true)
        let fakeAgyState = fakeUserGemini.appendingPathComponent("antigravity", isDirectory: true)
        try FileManager.default.createDirectory(at: configDir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: fakeAgyState, withIntermediateDirectories: true)
        try Data("{\"theme\":\"dark\"}".utf8).write(to: fakeUserGemini.appendingPathComponent("settings.json"))
        defer { try? FileManager.default.removeItem(at: fakeHome) }

        let isolatedGemini = fakeHome.appendingPathComponent("isolated-gemini", isDirectory: true)
        try FileManager.default.createDirectory(at: isolatedGemini, withIntermediateDirectories: true)
        AntigravityACPProcess.seedLoginState(from: fakeUserGemini, to: isolatedGemini)
        precondition(FileManager.default.fileExists(atPath: isolatedGemini.appendingPathComponent("antigravity").path))
        precondition(FileManager.default.fileExists(atPath: isolatedGemini.appendingPathComponent("settings.json").path))
        precondition(!FileManager.default.fileExists(atPath: isolatedGemini.appendingPathComponent("config").path))

        let existingConfig = configDir.appendingPathComponent("mcp_config.json")
        try Data("{\"mcpServers\":{\"other\":{\"command\":\"/bin/echo\"}}}".utf8).write(to: existingConfig)
        _ = try AntigravityMCPInstaller.install(homeDirectory: fakeHome, helperURL: executable)
        precondition(AntigravityMCPInstaller.isInstalled(homeDirectory: fakeHome, helperURL: executable))
        let merged = try JSONSerialization.jsonObject(with: Data(contentsOf: existingConfig)) as? [String: Any]
        let servers = merged?["mcpServers"] as? [String: Any]
        precondition(servers?["other"] != nil && servers?["winurechatcut"] != nil)
        try AntigravityMCPInstaller.uninstall(homeDirectory: fakeHome)
        precondition(!AntigravityMCPInstaller.isInstalled(homeDirectory: fakeHome, helperURL: executable))
        let afterRemove = (try JSONSerialization.jsonObject(with: Data(contentsOf: existingConfig)) as? [String: Any])?["mcpServers"] as? [String: Any]
        precondition(afterRemove?["other"] != nil && afterRemove?["winurechatcut"] == nil)

        // 2. Verify LiveMCPServer Unix Domain Socket session round-trip + manage_timelines
        let sockURL = URL(fileURLWithPath: "/tmp/wcc-\(UUID().uuidString.prefix(8)).sock")
        var liveDoc = ProjectDocument()
        var queuedProposal: EditProposal?
        LiveMCPServer.shared.start(socketURL: sockURL)
        defer { LiveMCPServer.shared.shutdown() }
        LiveMCPServer.shared.register(.init(
            id: "test-session",
            title: { "实时测试工程" },
            fileURL: { nil },
            document: { liveDoc },
            updateDocument: { try $0(&liveDoc) },
            queueProposal: { draft, _ in queuedProposal = draft },
            applyProposal: { draft, _ in liveDoc = try draft.apply(to: liveDoc); return "ok" }
        ))
        let activeBlocks = try await LiveMCPSocketClient.callAsync(
            socketURL: sockURL, tool: "get_active_project", arguments: [:], projectPath: nil
        )
        precondition(activeBlocks?.first?.text?.contains("实时测试工程") == true)
        let createdSeqBlocks = try await LiveMCPSocketClient.callAsync(
            socketURL: sockURL, tool: "manage_timelines",
            arguments: ["action": "create", "name": "竖屏高光版", "duplicateCurrent": true],
            projectPath: nil
        )
        precondition(createdSeqBlocks?.first?.text?.contains("竖屏高光版") == true && liveDoc.sequenceSummaries.count == 2)
        _ = try await LiveMCPSocketClient.callAsync(
            socketURL: sockURL, tool: "propose_edit",
            arguments: ["operations": [["action": "canvas", "width": 1080, "height": 1920]]],
            projectPath: nil
        )
        precondition(queuedProposal?.operations.first?.action == .canvas)
        LiveMCPServer.shared.unregister("test-session")

        // 3. Verify Antigravity ACP JSON-RPC client (initialize -> session/new models -> session/prompt -> request_permission -> streaming)
        let agyHome = root.appendingPathComponent("agy-provider-\(UUID().uuidString.prefix(8))", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: agyHome) }
        let agyChat = AntigravityChat { binary, instructions in
            try await AntigravityACPProcess.start(
                executable: binary, root: agyHome, mcpHelper: executable, supervisor: supervisor,
                instructions: instructions, shareLocalLogin: false
            )
        }
        defer { agyChat.shutdown() }
        agyChat.send("切为竖屏并加字幕", cliPath: executable.path, model: "gemini-4-neon-high",
                     sessionID: "test-session", document: ProjectDocument())
        for _ in 0..<100 where agyChat.pending {
            try await Task.sleep(for: .milliseconds(30))
        }
        guard agyChat.failure == nil,
              AntigravityAccount.shared.modelOptions.contains(where: { $0.id == "gemini-3-flash" }),
              agyChat.messages.last?.text.contains("Antigravity 已生成竖屏提案") == true,
              agyChat.proposal?.operations.first?.action == .canvas else {
            throw ProposalError.invalid("Antigravity ACP smoke failed: \(agyChat.failure ?? "unexpected output")")
        }
        agyChat.send("等待手动停止", cliPath: executable.path, model: "gemini-4-neon-high",
                     sessionID: "test-session", document: ProjectDocument())
        for _ in 0..<100 where agyChat.messages.last?.text != "处理中" {
            try await Task.sleep(for: .milliseconds(30))
        }
        precondition(agyChat.pending && agyChat.messages.last?.text == "处理中")
        agyChat.stop()
        precondition(!agyChat.pending)
        agyChat.send("继续", cliPath: executable.path, model: "gemini-4-neon-high",
                     sessionID: "test-session", document: ProjectDocument())
        for _ in 0..<100 where agyChat.pending {
            try await Task.sleep(for: .milliseconds(30))
        }
        precondition(!agyChat.pending && agyChat.failure == nil && agyChat.proposal != nil)
        agyChat.send("模拟断线", cliPath: executable.path, model: "gemini-4-neon-high",
                     sessionID: "test-session", document: ProjectDocument())
        for _ in 0..<200 where agyChat.pending {
            try await Task.sleep(for: .milliseconds(30))
        }
        precondition(agyChat.failure?.contains("已恢复会话") == true)
        precondition(agyChat.messages.last?.text == "模拟断线")
        agyChat.send("恢复后继续", cliPath: executable.path, model: "gemini-4-neon-high",
                     sessionID: "test-session", document: ProjectDocument())
        for _ in 0..<200 where agyChat.pending {
            try await Task.sleep(for: .milliseconds(30))
        }
        precondition(!agyChat.pending && agyChat.failure == nil && agyChat.messages.last?.text == "已继续")
        print("Antigravity ACP streaming, cancellation, follow-up, and Live Socket MCP bridge passed.")
    }

    private static func verifyProviderLayout(root: URL) throws {
        let files = FileManager.default
        let fixture = root.appendingPathComponent("provider-test-\(UUID())", isDirectory: true)
        defer { try? files.removeItem(at: fixture) }
        let legacy = fixture.appendingPathComponent("Codex", isDirectory: true)
        try files.createDirectory(at: legacy, withIntermediateDirectories: true)
        let systemAuth = fixture.appendingPathComponent("system-auth.json")
        try Data().write(to: systemAuth)
        try files.createSymbolicLink(at: legacy.appendingPathComponent("auth.json"), withDestinationURL: systemAuth)
        try Data().write(to: legacy.appendingPathComponent(".local-login-reuse-disabled"))

        let migrated = try StoragePaths.agentHome(for: .codex, under: fixture)
        precondition(migrated.path == fixture.appendingPathComponent("Agents/Providers/codex/home").path)
        precondition(!files.fileExists(atPath: legacy.path))
        let target = try files.destinationOfSymbolicLink(atPath: migrated.appendingPathComponent("auth.json").path)
        precondition(URL(fileURLWithPath: target).resolvingSymlinksInPath() == systemAuth.resolvingSymlinksInPath())
        precondition(files.fileExists(atPath: migrated.appendingPathComponent(".local-login-reuse-disabled").path))
        try files.createDirectory(at: legacy, withIntermediateDirectories: false)
        let reopened = try StoragePaths.agentHome(for: .codex, under: fixture)
        precondition(reopened == migrated && files.fileExists(atPath: legacy.path))
        print("Provider layout: migrated Codex and preserved the same link and opt-out state.")
    }

    @MainActor
    private static func verifyLoginReuse(executable: URL, root: URL, supervisor: URL) async throws {
        let files = FileManager.default
        let fixture = root.appendingPathComponent("auth-test-\(UUID())", isDirectory: true)
        let local = fixture.appendingPathComponent("local", isDirectory: true)
        let imported = fixture.appendingPathComponent("imported", isDirectory: true)
        let existing = fixture.appendingPathComponent("existing", isDirectory: true)
        try files.createDirectory(at: local, withIntermediateDirectories: true)
        try files.createDirectory(at: existing, withIntermediateDirectories: true)
        defer { try? files.removeItem(at: fixture) }

        let dummy = Data("{\"fixture\":\"local\"}".utf8)
        let own = Data("{\"fixture\":\"existing\"}".utf8)
        let localFile = local.appendingPathComponent("auth.json")
        let importedFile = imported.appendingPathComponent("auth.json")
        let existingFile = existing.appendingPathComponent("auth.json")
        try dummy.write(to: localFile)
        try own.write(to: existingFile)

        let connection = CodexConnection {
            try await CodexProcess.start(executable: executable, home: imported, reusingLoginFrom: local,
                                         supervisor: supervisor)
        }
        let first = try await connection.connect()
        let target = try files.destinationOfSymbolicLink(atPath: importedFile.path)
        precondition(URL(fileURLWithPath: target).resolvingSymlinksInPath() == localFile.resolvingSymlinksInPath())
        let updated = Data("{\"fixture\":\"updated\"}".utf8)
        try updated.write(to: localFile, options: .atomic)
        let importedBytes = try Data(contentsOf: importedFile)
        precondition(importedBytes == updated)
        let (second, detached) = try await connection.isolateLogin(first)
        precondition(detached && first !== second && !files.fileExists(atPath: importedFile.path))
        connection.shutdown()

        // An interrupted sign-out leaves a marker and a link. Startup finishes removing the link.
        let interrupted = fixture.appendingPathComponent("interrupted", isDirectory: true)
        try CodexProcess.seedLogin(from: local, to: interrupted)
        try Data().write(to: interrupted.appendingPathComponent(".local-login-reuse-disabled"))
        try CodexProcess.seedLogin(from: local, to: interrupted)
        precondition(!files.fileExists(atPath: interrupted.appendingPathComponent("auth.json").path))

        let retained = try await CodexProcess.start(executable: executable, home: existing, reusingLoginFrom: local,
                                                    supervisor: supervisor)
        let existingBytes = try Data(contentsOf: existingFile)
        precondition(existingBytes == own)
        let retainedWasShared = try retained.disableLoginReuse()
        precondition(!retainedWasShared)
        retained.stop()
        try files.removeItem(at: existingFile)
        let signedOut = try await CodexProcess.start(executable: executable, home: existing, reusingLoginFrom: local,
                                                     supervisor: supervisor)
        signedOut.stop()
        let localBytes = try Data(contentsOf: localFile)
        precondition(!files.fileExists(atPath: existingFile.path) && localBytes == updated)
        print("Codex login reuse: linked the current local login, preserved a private login, and detached safely.")
    }

    @MainActor
    private static func wait(_ chat: CodexChat) async throws {
        for _ in 0..<100 {
            if !chat.pending {
                if let error = chat.failure { throw ProposalError.invalid(error) }
                return
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ProposalError.invalid("The test turn timed out.")
    }

    private static func fakeServer() {
        typealias Object = [String: Any]
        func send(_ message: Object) {
            guard var data = try? JSONSerialization.data(withJSONObject: message) else { return }
            data.append(10)
            FileHandle.standardOutput.write(data)
        }
        var threadStarts = 0
        var turns: [String: Int] = [:]
        var interrupts = 0
        var toolTurns: [String: (String, String)] = [:]
        func event(_ method: String, _ info: Object, thread: String, turn: String) {
            var params = info
            params["threadId"] = thread
            params["turnId"] = turn
            send(["method": method, "params": params])
        }
        func tool(_ name: String, arguments: Object, id: String, thread: String, turn: String) {
            toolTurns[id] = (thread, turn)
            send(["method": "item/tool/call", "id": id, "params": [
                "threadId": thread, "turnId": turn, "callId": id, "tool": name, "arguments": arguments
            ]])
        }
        while let line = readLine() {
            guard let message = (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? Object else { return }
            let params = message["params"] as? Object ?? [:]
            if let method = message["method"] as? String, let id = message["id"] {
                switch method {
                case "initialize":
                    send(["id": id, "result": [:] as Object])
                case "account/read":
                    send(["id": id, "result": ["requiresOpenaiAuth": false]])
                case "probe/stats":
                    send(["id": id, "result": ["interrupts": interrupts]])
                case "thread/start":
                    threadStarts += 1
                    guard params["sandbox"] as? String == "read-only", params["model"] as? String == "selected-model",
                          (params["dynamicTools"] as? [Object])?.count == 14 else { return }
                    send(["id": id, "result": ["thread": ["id": "sandbox-thread-\(threadStarts)"]]])
                case "turn/start":
                    guard let thread = params["threadId"] as? String else { return }
                    turns[thread, default: 0] += 1
                    let turn = "\(thread)-turn-\(turns[thread, default: 0])"
                    send(["id": id, "result": ["turn": ["id": turn]]])
                    let input = (params["input"] as? [Object])?.first?["text"] as? String
                    if input?.contains("selected workflow: talking-head") == true {
                        tool("load_skill", arguments: ["name": "talking-head"], id: "skill-\(turn)", thread: thread, turn: turn)
                    } else if input == "等待中" {
                        event("item/agentMessage/delta", ["delta": "等待回复"], thread: thread, turn: turn)
                    } else if input == "无响应" {
                        continue
                    } else if turns[thread] == 1 {
                        let readID = "read-\(turn)"
                        toolTurns[readID] = (thread, turn)
                        var tool: Object = ["threadId": thread, "turnId": turn,
                                            "callId": readID, "tool": "read_timeline"]
                        tool["arguments"] = [:] as Object
                        send(["method": "item/tool/call", "id": readID, "params": tool])
                    } else {
                        event("item/agentMessage/delta", ["delta": "这是同一段对话。"], thread: thread, turn: turn)
                        event("turn/completed", ["turn": ["id": turn, "status": "completed"]], thread: thread, turn: turn)
                    }
                case "turn/interrupt":
                    interrupts += 1
                    send(["id": id, "result": [:] as Object])
                default: return
                }
            } else if let id = message["id"] as? String, let (thread, turn) = toolTurns.removeValue(forKey: id) {
                guard let result = message["result"] as? Object, result["success"] as? Bool == true else { return }
                let primary = thread == "sandbox-thread-1"
                if id.hasPrefix("skill-") {
                    let text = (result["contentItems"] as? [Object])?.first?["text"] as? String
                    guard text?.contains("cut_ranges") == true else { return }
                    tool("read_transcript", arguments: ["clipID": speechClipID.uuidString], id: "speech-\(turn)",
                         thread: thread, turn: turn)
                } else if id.hasPrefix("speech-") {
                    guard let content = (result["contentItems"] as? [Object])?.first?["text"] as? String,
                          let payload = (try? JSONSerialization.jsonObject(with: Data(content.utf8))) as? Object,
                          let segment = (payload["segments"] as? [Object])?.first,
                          segment["start"] as? Double == 6, segment["end"] as? Double == 7 else { return }
                    tool("propose_edit", arguments: ["operations": [[
                        "action": "cut_ranges", "clipID": speechClipID.uuidString,
                        "ranges": [["start": 6, "end": 7]], "ripple": true
                    ]]], id: "edit-\(turn)", thread: thread, turn: turn)
                } else if id.hasPrefix("read-") {
                    let editID = "edit-\(turn)"
                    toolTurns[editID] = (thread, turn)
                    let args: Object = ["operations": [["action": "caption", "start": 0, "end": 1,
                                                       "text": primary ? "字幕" : "另一个工程字幕"]]]
                    send(["method": "item/tool/call", "id": editID, "params": [
                        "threadId": thread, "turnId": turn, "callId": editID,
                        "tool": "propose_edit", "arguments": args
                    ]])
                } else {
                    let parts = primary ? ["提案已", "准备好"] : ["另一个工程", "的提案"]
                    for part in parts { event("item/agentMessage/delta", ["delta": part], thread: thread, turn: turn) }
                    event("turn/completed", ["turn": ["id": turn, "status": "completed"]], thread: thread, turn: turn)
                }
            }
        }
    }

    private static func fakeAntigravityACPServer() {
        typealias Object = [String: Any]
        func send(_ message: Object) {
            var body = message
            body["jsonrpc"] = "2.0"
            guard var data = try? JSONSerialization.data(withJSONObject: body) else { return }
            data.append(10)
            FileHandle.standardOutput.write(data)
        }
        var pendingPromptID: Any?
        var promptCount = 0
        while let line = readLine() {
            guard let message = (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? Object else { return }
            if message["method"] as? String == "session/cancel",
               (message["params"] as? Object)?["sessionId"] as? String == "agy-session-1" {
                pendingPromptID = nil // Deliberately never reply to the cancelled request.
                continue
            }
            if let method = message["method"] as? String, let id = message["id"] {
                let params = message["params"] as? Object ?? [:]
                switch method {
                case "initialize":
                    send(["id": id, "result": [
                        "protocolVersion": 1,
                        "agentInfo": ["name": "agy", "version": "2.0.0"],
                        "agentCapabilities": ["loadSession": true],
                        "_meta": ["antigravity": ["systemPrompt": ["append": true]]]
                    ]])
                case "session/new":
                    guard (params["cwd"] as? String)?.isEmpty == false else { return }
                    send(["id": id, "result": [
                        "sessionId": "agy-session-1",
                        "models": [
                            "currentModelId": "gemini-4-neon-high",
                            "availableModels": [
                                ["modelId": "gemini-4-neon-high", "name": "Gemini 4 Neon (High)"],
                                ["modelId": "gemini-3-flash", "name": "Gemini 3 Flash"]
                            ]
                        ],
                        "configOptions": [["id": "model", "type": "select"]]
                    ]])
                case "session/load":
                    guard params["sessionId"] as? String == "agy-session-1" else { return }
                    promptCount = 4
                    send(["id": id, "result": [:] as Object])
                case "session/set_model", "session/set_config_option":
                    send(["id": id, "result": [:] as Object])
                case "session/prompt":
                    guard pendingPromptID == nil else { return }
                    pendingPromptID = id
                    promptCount += 1
                    if promptCount == 4 { return }
                    if promptCount == 5 {
                        let padding = String(repeating: "x", count: 32768)
                        for _ in 0..<128 {
                            send(["method": "session/update", "params": [
                                "sessionId": "agy-session-1",
                                "update": ["sessionUpdate": "agent_thought_chunk", "content": ["type": "text", "text": padding]]
                            ]])
                        }
                        send(["method": "session/update", "params": [
                            "sessionId": "agy-session-1",
                            "update": ["sessionUpdate": "agent_message_chunk", "content": ["type": "text", "text": "已继续"]]
                        ]])
                        send(["id": id, "result": ["stopReason": "end_turn"]])
                        continue
                    }
                    if promptCount == 2 {
                        send(["method": "session/update", "params": [
                            "sessionId": "agy-session-1",
                            "update": ["sessionUpdate": "agent_message_chunk", "content": ["type": "text", "text": "处理中"]]
                        ]])
                        continue
                    }
                    send(["id": 99, "method": "session/request_permission", "params": [
                        "sessionId": "agy-session-1",
                        "options": [["optionId": "allow-1", "kind": "allow_once"]]
                    ]])
                default:
                    send(["id": id, "result": [:] as Object])
                }
            } else if message["id"] as? Int == 99,
                      let result = message["result"] as? Object,
                      let outcome = result["outcome"] as? Object,
                      outcome["optionId"] as? String == "allow-1",
                      let promptID = pendingPromptID {
                pendingPromptID = nil
                let text = "Antigravity 已生成竖屏提案：{\"operations\":[{\"action\":\"canvas\",\"width\":1080,\"height\":1920}]}"
                send(["method": "session/update", "params": [
                    "sessionId": "agy-session-1",
                    "update": ["sessionUpdate": "agent_message_chunk", "content": ["type": "text", "text": text]]
                ]])
                send(["id": promptID, "result": ["stopReason": "end_turn"]])
            }
        }
    }
}
