import AppKit
import SwiftUI
import UniformTypeIdentifiers

enum StudioPalette {
    static let accent = Color(red: 0.95, green: 0.48, blue: 0.24)
    static let canvas = Color(red: 0.06, green: 0.07, blue: 0.09)
    static let panel = Color(red: 0.10, green: 0.11, blue: 0.14)
    static let elevated = Color(red: 0.14, green: 0.15, blue: 0.19)
    static let border = Color.white.opacity(0.08)
    static let videoTrack = Color(red: 0.23, green: 0.51, blue: 0.96)
    static let audioTrack = Color(red: 0.18, green: 0.78, blue: 0.56)
    static let captionTrack = Color(red: 0.96, green: 0.62, blue: 0.14)
}

struct AgentReferenceItem: Identifiable, Hashable {
    enum Kind: String, Hashable {
        case timelineClip, mediaAsset
    }
    var id: UUID
    var kind: Kind
    var name: String

    var promptLine: String {
        switch kind {
        case .timelineClip: "Referenced timeline clip ID: \(id.uuidString) (\(name))"
        case .mediaAsset: "Referenced mediaPool asset ID: \(id.uuidString) (\(name))"
        }
    }
}

@MainActor
final class ModelCredentials: ObservableObject {
    static let shared = ModelCredentials()
    @Published var key = ""
}

struct ModelSettings: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("agentEndpoint") private var savedEndpoint = ""
    @AppStorage("agentModel") private var savedModel = ""
    @AppStorage("agentBackend") private var savedBackend = "antigravity"
    @AppStorage("codexModel") private var savedCodexModel = ""
    @AppStorage("antigravityModel") private var savedAntigravityModel = ""
    @AppStorage("antigravityCLIPath") private var savedAntigravityCLIPath = ""
    @AppStorage("asrEngine") private var savedASREngine = ASREngineChoice.whisper.rawValue
    @AppStorage("whisperSelectedModel") private var savedWhisperModel = ""
    @ObservedObject private var codexAccount = CodexAccount.shared
    @ObservedObject private var antigravityAccount = AntigravityAccount.shared
    @ObservedObject private var whisperManager = WhisperManager.shared
    @ObservedObject private var credentials = ModelCredentials.shared
    @State private var endpoint = ""
    @State private var model = ""
    @State private var key = ""
    @State private var backend = "antigravity"
    @State private var codexModel = ""
    @State private var antigravityModel = ""
    @State private var antigravityCLIPath = ""
    @State private var asrEngine = ASREngineChoice.whisper.rawValue
    @State private var whisperModel = ""
    @State private var setupError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles").foregroundStyle(StudioPalette.accent)
                Text("AI 模型与 Agent 连接").font(.title3.bold())
            }
            Picker("使用", selection: $backend) {
                Text("Google · Antigravity").tag("antigravity")
                Text("OpenAI · Codex").tag("codex")
                Text("兼容 API").tag("api")
            }.pickerStyle(.segmented)

            if backend == "antigravity" {
                Text("自动复用本机 ~/.gemini 下的 Antigravity 登录态与 ~/.gemini/bin/agy 命令行；同时支持一键注册实时 MCP 到 Antigravity 桌面版 / IDE。")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                AntigravityAccountControls(cliPath: $antigravityCLIPath, setupError: $setupError)
                Picker("对话模型", selection: $antigravityModel) {
                    Text("默认推荐模型").tag("")
                    ForEach(antigravityAccount.modelOptions) { option in
                        Text(option.name).tag(option.id)
                    }
                }
                HStack {
                    TextField("自定义 agy CLI 路径（留空自动查找 ~/.gemini/bin/agy）", text: $antigravityCLIPath)
                        .textFieldStyle(.roundedBorder)
                    Button("浏览…") { chooseCLI() }
                }
                if let setupError {
                    Text(setupError).font(.caption).foregroundStyle(.red)
                }
            } else if backend == "codex" {
                Text("连接本机 ChatGPT 桌面版内置 Codex 或官方 Codex CLI，自动软链复用 ~/.codex/auth.json 登录信息。")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                CodexAccountControls()
                Picker("Codex 模型", selection: $codexModel) {
                    Text("Codex 默认模型").tag("")
                    let models = codexAccount.models
                    if !codexModel.isEmpty, !models.contains(codexModel) { Text(codexModel).tag(codexModel) }
                    ForEach(models, id: \.self) { Text($0).tag($0) }
                }
            } else {
                Form {
                    TextField("Chat Completions API 地址", text: $endpoint)
                    TextField("模型名称", text: $model)
                    SecureField("API 密钥（仅本次运行驻留内存）", text: $key)
                }
            }
            Divider().overlay(StudioPalette.border)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "waveform.badge.mic").foregroundStyle(StudioPalette.accent)
                    Text("语音转字幕引擎").font(.headline)
                    Spacer()
                    Circle()
                        .fill(whisperManager.isReady ? Color.green : Color.orange)
                        .frame(width: 7, height: 7)
                    Text(whisperManager.isReady ? "Whisper 模型已就绪" : "需要安装 Whisper 模型")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Picker("转写引擎", selection: $asrEngine) {
                    ForEach(ASREngineChoice.allCases) { item in
                        Text(item.label).tag(item.rawValue)
                    }
                }
                if asrEngine == ASREngineChoice.whisper.rawValue {
                    HStack {
                        Picker("离线模型", selection: $whisperModel) {
                            Text("自动选择最佳模型").tag("")
                            ForEach(whisperManager.models) { item in
                                Text(item.displayName).tag(item.filename)
                            }
                        }
                        .disabled(whisperManager.isBusy)
                    }
                    HStack(spacing: 8) {
                        Button("下载默认模型（约 574 MB）") { downloadWhisperModel() }
                            .buttonStyle(.borderedProminent)
                            .tint(StudioPalette.accent)
                            .disabled(whisperManager.isBusy)
                        Button("导入 GGML 模型…") { importWhisperModel() }
                            .buttonStyle(.bordered)
                            .disabled(whisperManager.isBusy)
                        Spacer()
                    }
                    .controlSize(.small)
                    if whisperManager.isBusy {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(whisperManager.statusMessage ?? "正在处理模型…")
                                    .font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Button("取消") { whisperManager.cancelOperation() }
                                    .buttonStyle(.borderless)
                                    .font(.caption)
                                    .disabled(whisperManager.statusMessage == "正在取消…")
                            }
                            if let progress = whisperManager.progress {
                                ProgressView(value: progress)
                            } else {
                                ProgressView().progressViewStyle(.linear)
                            }
                        }
                    } else if let modelError = whisperManager.lastError {
                        Text(modelError).font(.caption).foregroundStyle(.orange).textSelection(.enabled)
                    }
                }
            }

            HStack {
                Spacer()
                Button("取消", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("保存") {
                    savedBackend = backend
                    savedCodexModel = codexModel
                    savedAntigravityModel = antigravityModel
                    savedAntigravityCLIPath = antigravityCLIPath.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedEndpoint = endpoint.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedModel = model.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedASREngine = asrEngine
                    savedWhisperModel = whisperModel
                    credentials.key = key
                    antigravityAccount.refresh(customCLIPath: savedAntigravityCLIPath)
                    whisperManager.refresh()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(StudioPalette.accent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(22)
        .frame(width: 600)
        .preferredColorScheme(.dark)
        .onAppear {
            backend = savedBackend
            codexModel = savedCodexModel
            antigravityModel = savedAntigravityModel
            antigravityCLIPath = savedAntigravityCLIPath
            endpoint = savedEndpoint
            model = savedModel
            asrEngine = savedASREngine
            whisperModel = savedWhisperModel
            key = credentials.key
            antigravityAccount.refresh(customCLIPath: savedAntigravityCLIPath)
            whisperManager.refresh()
        }
    }

    private func downloadWhisperModel() {
        setupError = nil
        Task { @MainActor in
            do {
                let installed = try await whisperManager.downloadDefaultModel()
                whisperModel = installed.filename
                savedWhisperModel = installed.filename
            } catch {
                if !Task.isCancelled && !(error is CancellationError) {
                    setupError = error.localizedDescription
                }
            }
        }
    }

    private func importWhisperModel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "bin") ?? .data]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "选择 whisper.cpp 支持的 GGML 模型文件（例如 ggml-large-v3-turbo-q5_0.bin 或 ggml-small-q5_1.bin）"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        setupError = nil
        Task { @MainActor in
            do {
                let imported = try await whisperManager.importModel(from: url)
                whisperModel = imported.filename
                savedWhisperModel = imported.filename
            } catch {
                if !Task.isCancelled && !(error is CancellationError) {
                    setupError = error.localizedDescription
                }
            }
        }
    }

    private func chooseCLI() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            antigravityCLIPath = url.path
            antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
        }
    }
}

struct AntigravityAccountControls: View {
    @Binding var cliPath: String
    @Binding var setupError: String?
    @ObservedObject private var account = AntigravityAccount.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle()
                    .fill(account.hasAnySurface ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                Text(account.status)
                    .font(.callout)
                Spacer()
                if account.canChatInApp {
                    Button("重新登录") { account.signInInteractive(customCLIPath: cliPath) }
                        .disabled(account.busy)
                }
                Button("刷新") {
                    setupError = nil
                    account.refresh(customCLIPath: cliPath)
                }
            }
            Divider()
            HStack(spacing: 8) {
                if account.mcpInstalled {
                    Label("桌面端实时 MCP 已接入", systemImage: "checkmark.seal.fill")
                        .font(.caption).foregroundStyle(.green)
                    Spacer()
                    Button("同步路径") {
                        do {
                            try account.installMCP(customCLIPath: cliPath)
                            setupError = nil
                        } catch { setupError = error.localizedDescription }
                    }
                    Button("移除") {
                        do {
                            try account.uninstallMCP(customCLIPath: cliPath)
                            setupError = nil
                        } catch { setupError = error.localizedDescription }
                    }
                } else {
                    Text("外部 Antigravity 桌面版 / IDE 实时剪辑桥接")
                        .font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button("一键接入 Antigravity MCP") {
                        do {
                            try account.installMCP(customCLIPath: cliPath)
                            setupError = nil
                        } catch { setupError = error.localizedDescription }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                }
                if account.desktopAppURL != nil {
                    Button("打开 Antigravity") { account.openDesktopApp() }
                }
            }
            .controlSize(.small)
        }
        .padding(12)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border))
    }
}

struct AgentPanel: View {
    @AppStorage("agentEndpoint") private var endpoint = ""
    @AppStorage("agentModel") private var model = ""
    @AppStorage("agentBackend") private var backend = "antigravity"
    @AppStorage("codexModel") private var codexModel = ""
    @AppStorage("antigravityModel") private var antigravityModel = ""
    @AppStorage("antigravityCLIPath") private var antigravityCLIPath = ""
    @ObservedObject private var credentials = ModelCredentials.shared
    @ObservedObject private var codexAccount = CodexAccount.shared
    @ObservedObject private var antigravityAccount = AntigravityAccount.shared
    @ObservedObject var codex: CodexChat
    @ObservedObject var antigravity: AntigravityChat
    var liveSessionID: String
    @Binding var liveExternalProposal: EditProposal?
    @Binding var liveExternalNote: String?
    @Binding var references: [AgentReferenceItem]
    var document: () -> ProjectDocument
    var selectedClip: () -> Clip?
    var prepareTranscript: (Clip, String) -> Void
    var persistChat: ([SavedChatMessage]) -> Void
    var persistTranscript: (TimedTranscript) -> Void
    var onCollapse: () -> Void
    var onApply: (EditProposal) throws -> String

    @State private var instruction = ""
    @State private var apiMessages: [CodexChat.Message] = []
    @State private var proposal: EditProposal?
    @State private var deselectedOps: Set<Int> = []
    @State private var failure: String?
    @State private var apiRequest: Task<Void, Never>?
    @State private var settings = false
    @State private var showingExternalProposal = false
    @State private var pastedPlan = ""
    @State private var autoApply = false
    @State private var autoThisTurn = false
    @State private var loadedExternalPlan = false
    @State private var focusRequest = 0
    @State private var skillID = ""
    @State private var apiWorkflow: String?
    @State private var showingSkill = false

    private var usingCodex: Bool { backend == "codex" }
    private var usingAntigravity: Bool { backend == "antigravity" }
    private var pending: Bool { codex.pending || antigravity.pending || apiRequest != nil }
    private var ready: Bool {
        if usingAntigravity { return antigravityAccount.canChatInApp }
        if usingCodex { return codexAccount.loggedIn }
        return !endpoint.isEmpty && !model.isEmpty
    }
    private var messages: [CodexChat.Message] {
        if usingAntigravity { return antigravity.messages }
        if usingCodex { return codex.messages }
        return apiMessages
    }
    private var activeTraces: [String] {
        if usingAntigravity { return antigravity.toolTraces }
        if usingCodex { return codex.toolTraces }
        return []
    }
    private var assistantLabel: String {
        if usingAntigravity { return "Antigravity" }
        if usingCodex { return "Codex" }
        return "剪辑助手"
    }
    private var activeProgressText: String {
        if usingAntigravity { return antigravity.progress }
        if usingCodex { return codex.progress }
        return "正在思考并生成提案…"
    }
    private var activeFailure: String? {
        if let failure { return failure }
        if usingAntigravity { return antigravity.failure }
        if usingCodex { return codex.failure }
        return nil
    }
    private var currentProposal: EditProposal? {
        if let liveExternalProposal { return liveExternalProposal }
        if loadedExternalPlan { return proposal }
        if usingAntigravity { return antigravity.proposal }
        if usingCodex { return codex.proposal }
        return proposal
    }
    private var skillCatalog: AgentSkills { AgentSkills.shared }
    private var draftSkill: AgentSkill? { skillCatalog.select(skillID, for: instruction) }
    private var workflow: String? {
        if usingAntigravity { return antigravity.workflow }
        if usingCodex { return codex.workflow }
        return apiWorkflow
    }
    private var targetClip: Clip? {
        let clips = document().clips
        if let firstClipRef = references.first(where: { $0.kind == .timelineClip }),
           let found = clips.first(where: { $0.id == firstClipRef.id }) {
            return found
        }
        return selectedClip() ?? (clips.count == 1 ? clips.first : nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(StudioPalette.border)
            conversation
            Divider().overlay(StudioPalette.border)
            composer
        }
        .background(StudioPalette.panel)
        .onAppear {
            antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
            let saved = document().chatHistory ?? []
            if !saved.isEmpty {
                codex.restoreHistory(saved)
                antigravity.restoreHistory(saved)
                if apiMessages.isEmpty {
                    apiMessages = saved.map { .init(user: $0.user, text: $0.text) }
                }
            }
        }
        .onChange(of: backend, initial: true) {
            failure = nil
            if usingCodex { codexAccount.check() }
            if usingAntigravity { antigravityAccount.refresh(customCLIPath: antigravityCLIPath) }
        }
        .onChange(of: currentProposal?.fingerprint) {
            deselectedOps = []
        }
        .onChange(of: codex.pending) {
            if !codex.pending {
                syncHistory(from: codex.messages, provider: "codex")
                if autoThisTurn, let draft = codex.proposal { apply(draft) }
            }
        }
        .onChange(of: antigravity.pending) {
            if !antigravity.pending {
                syncHistory(from: antigravity.messages, provider: "antigravity")
                if autoThisTurn, let draft = antigravity.proposal { apply(draft) }
                else if autoThisTurn, let draft = liveExternalProposal { apply(draft) }
            }
        }
        .onChange(of: liveExternalNote) { _, note in
            guard let note, !note.isEmpty else { return }
            if usingAntigravity {
                antigravity.receiveLiveProposal(liveExternalProposal ?? EditProposal(operations: []), note: note)
                syncHistory(from: antigravity.messages, provider: "antigravity")
            }
            liveExternalNote = nil
        }
        .sheet(isPresented: $settings) { ModelSettings() }
        .sheet(isPresented: $showingExternalProposal) { externalProposal }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(ready ? Color.green : Color.orange)
                .frame(width: 7, height: 7)
            Text("AI 剪辑工作台").font(.subheadline.weight(.semibold))
            Text(assistantLabel)
                .font(.caption2.weight(.medium))
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(StudioPalette.elevated, in: Capsule())
                .foregroundStyle(.secondary)
            Spacer()
            if !messages.isEmpty {
                Button("清空对话", systemImage: "trash") { clearChat() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help("清空当前对话上下文")
                    .disabled(pending)
            }
            Button("模型设置", systemImage: "slider.horizontal.3") { settings = true }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("模型与连接设置")
                .disabled(pending)
            Menu("更多选项", systemImage: "ellipsis") {
                Button("粘贴外部提案 JSON…") { showingExternalProposal = true }
                if antigravityAccount.desktopAppURL != nil {
                    Button("打开 Antigravity 桌面版") { antigravityAccount.openDesktopApp() }
                }
                if !antigravityAccount.mcpInstalled {
                    Button("一键接入 Antigravity MCP") {
                        do { try antigravityAccount.installMCP(customCLIPath: antigravityCLIPath) }
                        catch { failure = error.localizedDescription }
                    }
                }
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().labelStyle(.iconOnly)
            .disabled(pending)
            Button("收起面板", systemImage: "chevron.left", action: onCollapse)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("收起 AI 面板")
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 11) {
                    if usingAntigravity, !antigravityAccount.canChatInApp {
                        antigravityBridgeCard
                    }
                    if messages.isEmpty { quickStartCards }
                    ForEach(messages) { message in
                        messageBubble(message)
                    }
                    if !activeTraces.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(activeTraces, id: \.self) { tool in
                                HStack(spacing: 6) {
                                    Circle().fill(Color.green).frame(width: 6, height: 6)
                                    Text(tool).font(.system(.caption, design: .monospaced)).foregroundStyle(.secondary)
                                }
                            }
                        }.padding(.horizontal, 4)
                    }
                    if pending {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text(activeProgressText).foregroundStyle(.secondary)
                        }.font(.caption).padding(.horizontal, 4)
                    }
                    if let workflow {
                        Label("工作流：\(workflow)", systemImage: "sparkles.rectangle.stack")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    if let error = activeFailure {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.10), in: RoundedRectangle(cornerRadius: 7))
                            .textSelection(.enabled)
                    }
                    if let draft = currentProposal, !draft.operations.isEmpty {
                        proposalCard(draft)
                    }
                    Color.clear.frame(height: 1).id("latest")
                }
                .padding(12)
            }
            .onChange(of: messages.last?.text) { proxy.scrollTo("latest", anchor: .bottom) }
            .onChange(of: currentProposal?.operations.count) { proxy.scrollTo("latest", anchor: .bottom) }
        }
    }

    private func messageBubble(_ message: CodexChat.Message) -> some View {
        HStack {
            if message.user { Spacer(minLength: 28) }
            VStack(alignment: .leading, spacing: 4) {
                if !message.user {
                    Text(assistantLabel)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(StudioPalette.accent)
                }
                Text(message.text)
                    .font(.callout)
                    .textSelection(.enabled)
            }
            .padding(.horizontal, 11).padding(.vertical, 8)
            .background(
                message.user ? StudioPalette.elevated : Color.white.opacity(0.035),
                in: RoundedRectangle(cornerRadius: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(message.user ? StudioPalette.accent.opacity(0.32) : StudioPalette.border)
            )
            if !message.user { Spacer(minLength: 12) }
        }
    }

    private func proposalCard(_ draft: EditProposal) -> some View {
        let activeCount = draft.operations.indices.filter { !deselectedOps.contains($0) }.count
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(liveExternalProposal != nil ? "实时外部 Agent 提案" : "待审阅剪辑提案",
                      systemImage: "wand.and.stars")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(StudioPalette.accent)
                Spacer()
                Text("\(activeCount)/\(draft.operations.count) 项")
                    .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
            }
            Divider().overlay(StudioPalette.border)
            ForEach(Array(draft.operations.enumerated()), id: \.offset) { idx, operation in
                let isIncluded = !deselectedOps.contains(idx)
                Button {
                    if isIncluded { deselectedOps.insert(idx) }
                    else { deselectedOps.remove(idx) }
                } label: {
                    HStack(alignment: .top, spacing: 7) {
                        Image(systemName: isIncluded ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isIncluded ? StudioPalette.accent : .secondary)
                        Image(systemName: operation.iconName)
                            .foregroundStyle(.secondary)
                            .frame(width: 14)
                        Text(operation.description)
                            .font(.caption)
                            .foregroundStyle(isIncluded ? .primary : .secondary)
                            .strikethrough(!isIncluded)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
            }
            HStack(spacing: 8) {
                Button("应用更改（\(activeCount)）") {
                    var filtered = draft
                    filtered.operations = draft.operations.enumerated()
                        .filter { !deselectedOps.contains($0.offset) }
                        .map(\.element)
                    apply(filtered)
                }
                .buttonStyle(.borderedProminent)
                .tint(StudioPalette.accent)
                .disabled(pending || activeCount == 0)

                Button("忽略") { dismissProposal() }
                    .buttonStyle(.bordered)
                    .disabled(pending)
            }
            .controlSize(.small)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(StudioPalette.accent.opacity(0.45)))
    }

    private var antigravityBridgeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(antigravityAccount.mcpInstalled ? "Antigravity 实时桥接已就绪" : "连接 Google Antigravity",
                  systemImage: "bolt.horizontal.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(StudioPalette.accent)
            Text(antigravityAccount.mcpInstalled
                 ? "可在 Antigravity 桌面版中直接对话操控当前工程，提案将实时显示在此面板。"
                 : "一键注册 MCP 后可在 Antigravity 桌面版中实时剪辑，或在设置中指定 agy CLI 路径开启面板内对话。")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                if !antigravityAccount.mcpInstalled {
                    Button("一键接入 MCP") {
                        do {
                            try antigravityAccount.installMCP(customCLIPath: antigravityCLIPath)
                            failure = nil
                        } catch { failure = error.localizedDescription }
                    }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                }
                if antigravityAccount.desktopAppURL != nil {
                    Button("打开 Antigravity") { antigravityAccount.openDesktopApp() }
                }
                Button("设置…") { settings = true }
            }
            .controlSize(.small)
        }
        .padding(10)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border))
    }

    private var quickStartCards: some View {
        let presets: [(icon: String, title: String, skill: String, prompt: String)] = [
            ("waveform.and.mic", "口播智能精剪", "talking-head", "自动检测并剪除口播片段中的静音长停顿与重复废话，波纹闭合空隙并平滑切口声音"),
            ("rectangle.portrait.arrowtriangle.2.outward", "一键改 9:16 竖屏短视频", "vertical-reframe", "把当前工程切换为 9:16 竖屏短视频画幅，开启高斯模糊背景填充并抽帧检查人物构图"),
            ("captions.bubble.fill", "生成综艺感描边字幕", "captions", "根据语音转录生成通顺短句字幕，并将全局字幕样式设为经典白字黑描边"),
            ("camera.filters", "电影感调色与配乐闪避", "timeline-editing", "给主视频轨套用电影青橙调色，平滑音频切点，并开启背景音乐人声自动闪避"),
            ("film.stack", "从素材池自动组片粗剪", "scene-montage", "读取素材池中的全部视频和音乐素材，按顺序编排到视频轨与音频轨，并检测镜头切点")
        ]
        return VStack(alignment: .leading, spacing: 8) {
            Text("你想怎么剪这条视频？")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 2)
            ForEach(presets, id: \.title) { card in
                Button {
                    skillID = card.skill
                    instruction = card.prompt
                    focusRequest += 1
                } label: {
                    HStack(spacing: 9) {
                        Image(systemName: card.icon)
                            .foregroundStyle(StudioPalette.accent)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(card.title).font(.callout.weight(.medium)).foregroundStyle(.primary)
                            Text(card.prompt).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.left").font(.caption2).foregroundStyle(.tertiary)
                    }
                    .padding(9)
                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 7) {
            if !references.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(references) { ref in
                            HStack(spacing: 4) {
                                Image(systemName: ref.kind == .mediaAsset ? "photo.on.rectangle" : "film")
                                    .font(.caption2)
                                Text("@" + ref.name).font(.caption2.weight(.medium)).lineLimit(1)
                                Button {
                                    references.removeAll { $0.id == ref.id }
                                } label: {
                                    Image(systemName: "xmark").font(.system(size: 8, weight: .bold))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(StudioPalette.accent.opacity(0.18), in: Capsule())
                            .foregroundStyle(StudioPalette.accent)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .topLeading) {
                    ComposerTextInput(text: $instruction, focusRequest: focusRequest, submit: send)
                    if instruction.isEmpty {
                        Text("描述你想修改的内容 — 点 @ 引用素材池或片段…")
                            .font(.callout)
                            .foregroundStyle(.tertiary)
                            .padding(.leading, 8).padding(.top, 7)
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                .frame(height: 78)

                HStack(spacing: 6) {
                    Picker("Agent", selection: $backend) {
                        Text("✦ Antigravity").tag("antigravity")
                        Text("✦ Codex").tag("codex")
                        Text(model.isEmpty ? "✦ API" : model).tag("api")
                    }
                    .labelsHidden()
                    .frame(maxWidth: 122)
                    .disabled(pending)

                    Menu {
                        Button("自动匹配技能") { skillID = "" }
                        Divider()
                        ForEach(skillCatalog.entries) { entry in
                            Button(entry.title) { skillID = entry.id }
                        }
                    } label: {
                        Image(systemName: skillID.isEmpty ? "wand.and.rays" : "wand.and.rays.inverse")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help(draftSkill.map { "当前工作流：\($0.title)" } ?? "选择剪辑工作流 Skill")
                    .disabled(pending)

                    mentionMenu

                    if targetClip != nil {
                        Menu {
                            Button("准备普通话转录") { if let clip = targetClip { prepareTranscript(clip, "zh-CN") } }
                            Button("准备英语转录") { if let clip = targetClip { prepareTranscript(clip, "en-US") } }
                        } label: {
                            Image(systemName: "waveform.badge.mic")
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help("为当前片段准备本机语音转录")
                        .disabled(pending)
                    }

                    Toggle("自动应用", isOn: $autoApply)
                        .toggleStyle(.checkbox)
                        .font(.caption2)
                        .help("生成有效提案后直接应用到时间线（支持 ⌘Z 撤销）")
                        .disabled(pending)

                    Spacer(minLength: 0)

                    if pending {
                        Button(action: stop) {
                            Image(systemName: "stop.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 26, height: 26)
                                .background(Color.red.opacity(0.85), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .help("停止生成")
                    } else {
                        Button(action: send) {
                            Image(systemName: "arrow.up")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.black)
                                .frame(width: 26, height: 26)
                                .background(
                                    canSendNow ? StudioPalette.accent : Color.secondary.opacity(0.35),
                                    in: Circle()
                                )
                        }
                        .buttonStyle(.plain)
                        .keyboardShortcut(.return, modifiers: .command)
                        .disabled(!canSendNow)
                        .help("发送（回车发送 · ⇧回车换行）")
                    }
                }
                .padding(.horizontal, 8).padding(.bottom, 7)
            }
            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(StudioPalette.border))

            if !ready {
                Button(usingAntigravity ? "未找到 agy CLI · 点击配置或使用 Antigravity 桌面端 MCP" : "请先配置并登录模型") {
                    settings = true
                }
                .buttonStyle(.link)
                .font(.caption2)
            }
        }
        .controlSize(.small)
        .padding(10)
    }

    private var canSendNow: Bool {
        ready && !pending
            && !instruction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && instruction.utf8.count <= 32_000
    }

    private var mentionMenu: some View {
        let doc = document()
        let pool = doc.media ?? doc.clips
        let placed = Timeline.positioned(doc.clips)
        return Menu {
            if let sel = selectedClip() {
                Button("引用当前选中片段：\(sel.name)") {
                    addReference(.init(id: sel.id, kind: .timelineClip, name: sel.name))
                }
                Divider()
            }
            if !pool.isEmpty {
                Section("素材池（Media Pool）") {
                    ForEach(pool.prefix(20)) { asset in
                        Button(asset.name) {
                            addReference(.init(id: asset.id, kind: .mediaAsset, name: asset.name))
                        }
                    }
                }
            }
            if !placed.isEmpty {
                Section("时间线片段") {
                    ForEach(placed.prefix(20)) { clip in
                        Button("\(clip.track > 0 ? "V\(clip.track)" : "A\(-clip.track)") · \(clip.name)") {
                            addReference(.init(id: clip.id, kind: .timelineClip, name: clip.name))
                        }
                    }
                }
            }
            if pool.isEmpty && placed.isEmpty {
                Text("导入素材后可在此 @ 引用")
            }
        } label: {
            Image(systemName: "at")
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .help("引用素材池资产或时间线片段")
        .disabled(pending)
    }

    private func addReference(_ item: AgentReferenceItem) {
        if !references.contains(where: { $0.id == item.id }) {
            references.append(item)
        }
        focusRequest += 1
    }

    private var externalProposal: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("粘贴外部 Agent 的提案 JSON").font(.headline)
            TextEditor(text: $pastedPlan).font(.system(.body, design: .monospaced)).frame(minHeight: 100)
            HStack {
                Spacer()
                Button("取消", role: .cancel) { showingExternalProposal = false }
                Button("载入提案") {
                    showingExternalProposal = false
                    do {
                        let draft = try JSONDecoder().decode(EditProposal.self, from: Data(pastedPlan.utf8))
                        _ = try draft.apply(to: document())
                        proposal = draft
                        loadedExternalPlan = true
                        failure = nil
                        pastedPlan = ""
                    } catch { failure = error.localizedDescription }
                }
                .disabled(pastedPlan.isEmpty)
            }
        }
        .padding(16)
        .frame(width: 460)
        .preferredColorScheme(.dark)
    }

    private func clearChat() {
        codex.clearHistory()
        antigravity.clearHistory()
        apiMessages = []
        proposal = nil
        liveExternalProposal = nil
        failure = nil
        persistChat([])
    }

    private func dismissProposal() {
        proposal = nil
        liveExternalProposal = nil
        loadedExternalPlan = false
        deselectedOps = []
    }

    private func stop() {
        autoThisTurn = false
        codex.stop(with: "已停止本轮对话。")
        antigravity.stop(with: "已停止本轮对话。")
        apiRequest?.cancel()
        apiRequest = nil
    }

    private func syncHistory(from items: [CodexChat.Message], provider: String) {
        let converted = items.suffix(200).compactMap { msg -> SavedChatMessage? in
            let saved = SavedChatMessage(user: msg.user, provider: provider, text: msg.text)
            return saved.isValid ? saved : nil
        }
        persistChat(converted)
    }

    private func apply(_ draft: EditProposal) {
        do {
            let result = try onApply(draft)
            failure = nil
            proposal = nil
            liveExternalProposal = nil
            loadedExternalPlan = false
            deselectedOps = []
            if usingAntigravity {
                antigravity.applied(result)
                syncHistory(from: antigravity.messages, provider: "antigravity")
            } else if usingCodex {
                codex.applied(result)
                syncHistory(from: codex.messages, provider: "codex")
            } else {
                apiMessages.append(.init(user: false, text: result))
                syncHistory(from: apiMessages, provider: "api")
            }
        } catch { failure = error.localizedDescription }
    }

    private func send() {
        let text = instruction.trimmingCharacters(in: .whitespacesAndNewlines)
        guard canSendNow else { return }
        let doc = document()
        let clips = doc.clips
        let captions = doc.captions ?? []
        let skill = skillCatalog.select(skillID, for: text)
        let primaryClipRef = references.first(where: { $0.kind == .timelineClip })?.id
            ?? (skill?.usesTranscript == true ? targetClip?.id : nil)
        let refLines = references.map(\.promptLine)
        let prepared = doc.transcripts ?? []

        failure = nil
        proposal = nil
        liveExternalProposal = nil
        loadedExternalPlan = false
        deselectedOps = []
        instruction = ""
        references = []
        autoThisTurn = autoApply

        if usingAntigravity {
            var allRefs = refLines
            if let primaryClipRef, !allRefs.contains(where: { $0.contains(primaryClipRef.uuidString) }) {
                allRefs.append("Referenced timeline clip ID: \(primaryClipRef.uuidString)")
            }
            antigravity.send(
                text, cliPath: antigravityCLIPath, model: antigravityModel,
                sessionID: liveSessionID, document: doc, references: allRefs, skill: skill
            )
            return
        }
        if usingCodex {
            codex.send(
                text, model: codexModel, clips: clips, captions: captions,
                mediaPool: doc.media ?? clips,
                canvas: doc.effectiveCanvas, markers: doc.markers ?? [],
                captionStyle: doc.effectiveCaptionStyle, autoDuckBGM: doc.autoDuckBGM == true,
                reference: primaryClipRef, extraReferences: refLines,
                skill: skill, transcripts: prepared
            ) { transcript in
                guard document().currentSequenceID == doc.currentSequenceID else {
                    throw ProposalError.invalid("转写期间已切换时间线，请在目标准备转录。")
                }
                persistTranscript(transcript)
            }
            return
        }

        let history = Array(apiMessages.suffix(12))
        let applyAutomatically = autoThisTurn
        apiWorkflow = skill?.title
        let segments = Timeline.positioned(clips).first(where: { $0.id == primaryClipRef }).flatMap { clip in
            prepared.first(where: { $0.source == clip.url })?.timelineSegments(for: clip)
        } ?? []
        apiMessages.append(.init(user: true, text: text))
        apiRequest = Task {
            defer { if !Task.isCancelled { apiRequest = nil } }
            do {
                let result = try await ModelClient.turn(
                    endpoint: endpoint, model: model, key: credentials.key,
                    instruction: EditProposal.instruction(text, references: refLines, legacyReference: primaryClipRef),
                    history: history.map { ["role": $0.user ? "user" : "assistant", "content": String($0.text.prefix(4000))] },
                    document: doc, skill: skill, transcript: segments
                )
                try Task.checkCancellation()
                if !result.reply.isEmpty { apiMessages.append(.init(user: false, text: result.reply)) }
                syncHistory(from: apiMessages, provider: "api")
                if let draft = result.proposal {
                    proposal = draft
                    if applyAutomatically { apply(draft) }
                }
            } catch {
                if !Task.isCancelled { failure = error.localizedDescription }
            }
        }
    }
}

private struct ComposerTextInput: NSViewRepresentable {
    @Binding var text: String
    let focusRequest: Int
    var submit: () -> Void

    final class InputView: NSTextView {
        var submit: (() -> Void)?

        override func keyDown(with event: NSEvent) {
            let isReturn = event.keyCode == 36 || event.keyCode == 76
            let wantsNewline = !event.modifierFlags.intersection([.shift, .option, .control]).isEmpty
            if isReturn, !wantsNewline, !hasMarkedText(), let submit {
                submit()
            } else {
                super.keyDown(with: event)
            }
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: ComposerTextInput
        var lastFocusRequest = 0

        init(_ parent: ComposerTextInput) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let editor = notification.object as? NSTextView else { return }
            parent.text = editor.string
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        let editor = InputView(frame: scroll.contentView.bounds)
        editor.autoresizingMask = [.width]
        editor.isVerticallyResizable = true
        editor.isHorizontallyResizable = false
        editor.textContainer?.widthTracksTextView = true
        editor.textContainerInset = NSSize(width: 5, height: 7)
        editor.font = .systemFont(ofSize: NSFont.systemFontSize)
        editor.textColor = .labelColor
        editor.isRichText = false
        editor.drawsBackground = false
        editor.setAccessibilityLabel("自然语言剪辑指令")
        editor.delegate = context.coordinator
        scroll.documentView = editor
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let editor = scroll.documentView as? InputView else { return }
        context.coordinator.parent = self
        editor.submit = submit
        if editor.string != text, !editor.hasMarkedText() {
            editor.string = text
            editor.setSelectedRange(NSRange(location: text.utf16.count, length: 0))
        }
        if context.coordinator.lastFocusRequest != focusRequest {
            context.coordinator.lastFocusRequest = focusRequest
            Task { @MainActor in editor.window?.makeFirstResponder(editor) }
        }
    }
}

struct CodexAccountControls: View {
    @ObservedObject private var account = CodexAccount.shared

    var body: some View {
        HStack {
            Circle()
                .fill(account.loggedIn ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            Text(account.status)
                .font(.callout)
            Spacer()
            if account.loginPending {
                Button("取消登录") { account.cancelLogin() }
            } else {
                Button("检查连接") { account.check() }.disabled(account.busy)
                if !account.loggedIn {
                    Button("用 ChatGPT 登录") { account.signIn() }
                        .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                        .disabled(account.busy)
                } else {
                    Button("退出登录") { account.signOut() }.disabled(account.busy)
                }
            }
        }
        .controlSize(.small)
        .padding(12)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border))
        .onAppear { account.check() }
    }
}
