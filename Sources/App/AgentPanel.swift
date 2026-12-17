import AppKit
import SwiftUI
import UniformTypeIdentifiers

enum StudioPalette {
    private static func dynamic(dark: NSColor, light: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
        })
    }

    static let accent = Color(red: 0.95, green: 0.48, blue: 0.24)
    static let canvas = dynamic(
        dark: NSColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1),
        light: NSColor(red: 0.94, green: 0.95, blue: 0.96, alpha: 1)
    )
    static let panel = dynamic(
        dark: NSColor(red: 0.10, green: 0.11, blue: 0.14, alpha: 1),
        light: NSColor(red: 0.985, green: 0.988, blue: 0.992, alpha: 1)
    )
    static let elevated = dynamic(
        dark: NSColor(red: 0.14, green: 0.15, blue: 0.19, alpha: 1),
        light: NSColor(red: 0.935, green: 0.942, blue: 0.955, alpha: 1)
    )
    static let border = dynamic(
        dark: NSColor.white.withAlphaComponent(0.08),
        light: NSColor.black.withAlphaComponent(0.10)
    )
    static let videoTrack = Color(red: 0.23, green: 0.51, blue: 0.96)
    static let audioTrack = Color(red: 0.18, green: 0.78, blue: 0.56)
    static let captionTrack = Color(red: 0.96, green: 0.62, blue: 0.14)
}

enum AIMemoryStore {
    static func loadEntries() -> [MemoryEntry] {
        GlobalMemoryStore.allEntries()
    }

    static func load() -> [String] {
        GlobalMemoryStore.allEntries().map(\.content)
    }

    static func add(_ text: String) {
        _ = GlobalMemoryStore.addQuick(text)
    }

    static func remove(name: String) {
        _ = GlobalMemoryStore.delete(name: name)
    }
}

struct AgentReferenceItem: Identifiable, Hashable {
    enum Kind: String, Hashable {
        case timelineClip, mediaAsset, writingDoc
    }
    var id: UUID
    var kind: Kind
    var name: String
    var excerpt: String? = nil

    var promptLine: String {
        switch kind {
        case .timelineClip: "Referenced timeline clip ID: \(id.uuidString) (\(name))"
        case .mediaAsset: "Referenced mediaPool asset ID: \(id.uuidString) (\(name))"
        case .writingDoc:
            if let excerpt, !excerpt.isEmpty {
                "Referenced screenplay/note document「\(name)」:\n\(excerpt.prefix(4000))"
            } else {
                "Referenced screenplay/note document ID: \(id.uuidString) (\(name))"
            }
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
    @AppStorage("claudeModel") private var savedClaudeModel = ""
    @AppStorage("claudeCLIPath") private var savedClaudeCLIPath = ""
    @AppStorage("asrEngine") private var savedASREngine = ASREngineChoice.bailian.rawValue
    @AppStorage(BailianASRConfig.apiKeyKey) private var savedBailianKey = ""
    @AppStorage(BailianASRConfig.workspaceIDKey) private var savedBailianWorkspace = ""
    @AppStorage(BailianASRConfig.modelKey) private var savedBailianModel = BailianASRConfig.defaultModel
    @ObservedObject private var codexAccount = CodexAccount.shared
    @ObservedObject private var antigravityAccount = AntigravityAccount.shared
    @ObservedObject private var claudeAccount = ClaudeAccount.shared
    @ObservedObject private var credentials = ModelCredentials.shared
    @State private var endpoint = ""
    @State private var model = ""
    @State private var key = ""
    @State private var backend = "antigravity"
    @State private var codexModel = ""
    @State private var antigravityModel = ""
    @State private var antigravityCLIPath = ""
    @State private var claudeModel = ""
    @State private var claudeCLIPath = ""
    @State private var asrEngine = ASREngineChoice.bailian.rawValue
    @State private var bailianKey = ""
    @State private var bailianWorkspace = ""
    @State private var bailianModel = BailianASRConfig.defaultModel
    @State private var setupError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles").foregroundStyle(StudioPalette.accent)
                Text("AI 模型与 Agent 连接").font(.title3.bold())
            }
            Picker("使用", selection: $backend) {
                Text("Antigravity").tag("antigravity")
                Text("Codex").tag("codex")
                Text("Claude").tag("claude")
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
                    Button("浏览…") { chooseCLI(forClaude: false) }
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
            } else if backend == "claude" {
                Text("连接本机 Claude Code CLI，自动注入 WinureChatCut 私有 MCP 工具集，并支持一键注册全局 ~/.claude.json MCP。")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                ClaudeAccountControls(cliPath: $claudeCLIPath, setupError: $setupError)
                Picker("Claude 模型", selection: $claudeModel) {
                    Text("Claude 默认模型").tag("")
                    ForEach(claudeAccount.modelOptions) { option in
                        Text(option.name).tag(option.id)
                    }
                }
                HStack {
                    TextField("自定义 claude CLI 路径（留空自动查找）", text: $claudeCLIPath)
                        .textFieldStyle(.roundedBorder)
                    Button("浏览…") { chooseCLI(forClaude: true) }
                }
                if let setupError {
                    Text(setupError).font(.caption).foregroundStyle(.red)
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
                let bailianReady = !bailianKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !BailianASRConfig.envAPIKey.isEmpty
                HStack(spacing: 6) {
                    Image(systemName: "waveform.badge.mic").foregroundStyle(StudioPalette.accent)
                    Text("语音转字幕引擎").font(.headline)
                    Spacer()
                    Circle()
                        .fill((asrEngine == ASREngineChoice.apple.rawValue || bailianReady) ? Color.green : Color.orange)
                        .frame(width: 7, height: 7)
                    Text(asrEngine == ASREngineChoice.apple.rawValue ? "macOS 系统听写" : (bailianReady ? "阿里百炼已就绪" : "需要配置百炼 API Key"))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Picker("转写引擎", selection: $asrEngine) {
                    ForEach(ASREngineChoice.allCases) { item in
                        Text(item.label).tag(item.rawValue)
                    }
                }
                if asrEngine == ASREngineChoice.bailian.rawValue {
                    Form {
                        SecureField("百炼 API Key（留空自动读 DASHSCOPE_API_KEY）", text: $bailianKey)
                        TextField("Workspace ID（可选，X-DashScope-WorkSpace）", text: $bailianWorkspace)
                        TextField("语音模型（推荐 paraformer-v2）", text: $bailianModel)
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
                    savedClaudeModel = claudeModel
                    savedClaudeCLIPath = claudeCLIPath.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedEndpoint = endpoint.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedModel = model.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedASREngine = asrEngine
                    savedBailianKey = bailianKey.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedBailianWorkspace = bailianWorkspace.trimmingCharacters(in: .whitespacesAndNewlines)
                    savedBailianModel = bailianModel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ? BailianASRConfig.defaultModel
                        : bailianModel.trimmingCharacters(in: .whitespacesAndNewlines)
                    credentials.key = key
                    antigravityAccount.refresh(customCLIPath: savedAntigravityCLIPath)
                    claudeAccount.refresh(customCLIPath: savedClaudeCLIPath)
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
            claudeModel = savedClaudeModel
            claudeCLIPath = savedClaudeCLIPath
            endpoint = savedEndpoint
            model = savedModel
            asrEngine = ASREngineChoice(rawValue: savedASREngine)?.rawValue ?? ASREngineChoice.bailian.rawValue
            bailianKey = savedBailianKey
            bailianWorkspace = savedBailianWorkspace
            bailianModel = savedBailianModel.isEmpty ? BailianASRConfig.defaultModel : savedBailianModel
            key = credentials.key
            antigravityAccount.refresh(customCLIPath: savedAntigravityCLIPath)
            claudeAccount.refresh(customCLIPath: savedClaudeCLIPath)
        }
    }

    private func chooseCLI(forClaude: Bool) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            if forClaude {
                claudeCLIPath = url.path
                claudeAccount.refresh(customCLIPath: claudeCLIPath)
            } else {
                antigravityCLIPath = url.path
                antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
            }
        }
    }
}

struct ClaudeAccountControls: View {
    @Binding var cliPath: String
    @Binding var setupError: String?
    @ObservedObject private var account = ClaudeAccount.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle()
                    .fill(account.canChatInApp ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                Text(account.status)
                    .font(.callout)
                Spacer()
                Button("刷新") {
                    setupError = nil
                    account.refresh(customCLIPath: cliPath)
                }
            }
            Divider()
            HStack(spacing: 8) {
                if account.mcpInstalled {
                    Label("全局 ~/.claude.json MCP 已接入", systemImage: "checkmark.seal.fill")
                        .font(.caption).foregroundStyle(.green)
                    Spacer()
                    Button("同步路径") {
                        do { try account.installMCP(customCLIPath: cliPath); setupError = nil }
                        catch { setupError = error.localizedDescription }
                    }
                    Button("移除") {
                        do { try account.uninstallMCP(customCLIPath: cliPath); setupError = nil }
                        catch { setupError = error.localizedDescription }
                    }
                } else {
                    Text("将 WinureChatCut MCP 注册到本机 Claude Code 全局配置")
                        .font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button("一键接入 Claude MCP") {
                        do { try account.installMCP(customCLIPath: cliPath); setupError = nil }
                        catch { setupError = error.localizedDescription }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                }
            }
            .controlSize(.small)
        }
        .padding(12)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border))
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
    @AppStorage("claudeModel") private var claudeModel = ""
    @AppStorage("agentReasoningEffort") private var reasoningEffort = "Medium"
    @AppStorage("antigravityCLIPath") private var antigravityCLIPath = ""
    @AppStorage("claudeCLIPath") private var claudeCLIPath = ""
    @ObservedObject private var credentials = ModelCredentials.shared
    @ObservedObject private var codexAccount = CodexAccount.shared
    @ObservedObject private var antigravityAccount = AntigravityAccount.shared
    @ObservedObject private var claudeAccount = ClaudeAccount.shared
    @ObservedObject var codex: CodexChat
    @ObservedObject var antigravity: AntigravityChat
    @ObservedObject var claude: ClaudeChat
    var liveSessionID: String
    @Binding var liveExternalProposal: EditProposal?
    @Binding var liveExternalNote: String?
    @Binding var references: [AgentReferenceItem]
    var document: () -> ProjectDocument
    var selectedClip: () -> Clip?
    var prepareTranscript: (Clip, String) -> Void
    var persistChat: ([SavedChatMessage]) -> Void
    var persistSessions: ([SavedChatSession]) -> Void = { _ in }
    var persistTranscript: (TimedTranscript) -> Void
    var applyDesignStyle: (DesignStyle?) -> Void = { _ in }
    var openDesignStyles: () -> Void = {}
    var onCollapse: () -> Void
    var onApply: (EditProposal) throws -> String

    @State private var instruction = ""
    @State private var apiMessages: [CodexChat.Message] = []
    @State private var proposal: EditProposal?
    @State private var deselectedOps: Set<Int> = []
    @State private var failure: String?
    @State private var apiRequest: Task<Void, Never>?
    @State private var settings = false
    @State private var showMemorySheet = false
    @State private var memoryEntries: [MemoryEntry] = AIMemoryStore.loadEntries()
    @State private var newMemoryDraft = ""
    @State private var scrollToBottomTrigger = 0
    @State private var showingExternalProposal = false
    @State private var pastedPlan = ""
    @State private var autoApply = false
    @State private var autoThisTurn = false
    @State private var loadedExternalPlan = false
    @State private var focusRequest = 0
    @State private var skillID = ""
    @State private var apiWorkflow: String?
    @State private var showingSkill = false
    @State private var turnStartedAt: Date?
    @State private var lastElapsedSeconds: Int?
    @State private var showStepDetails = false
    @State private var copiedMessageID: UUID?
    @State private var activeSessionID = UUID()

    private var usingCodex: Bool { backend == "codex" }
    private var usingAntigravity: Bool { backend == "antigravity" }
    private var usingClaude: Bool { backend == "claude" }
    private var pending: Bool { codex.pending || antigravity.pending || claude.pending || apiRequest != nil }
    private var ready: Bool {
        if usingAntigravity { return antigravityAccount.canChatInApp }
        if usingCodex { return codexAccount.loggedIn }
        if usingClaude { return claudeAccount.canChatInApp }
        return !endpoint.isEmpty && !model.isEmpty
    }
    private var messages: [CodexChat.Message] {
        if usingAntigravity { return antigravity.messages }
        if usingCodex { return codex.messages }
        if usingClaude { return claude.messages }
        return apiMessages
    }
    private var activeTraces: [String] {
        if usingAntigravity { return antigravity.toolTraces }
        if usingCodex { return codex.toolTraces }
        if usingClaude { return claude.toolTraces }
        return []
    }
    private var assistantLabel: String {
        if usingAntigravity { return "Antigravity" }
        if usingCodex { return "Codex" }
        if usingClaude { return "Claude" }
        return "剪辑助手"
    }
    private var activeProgressText: String {
        if usingAntigravity { return antigravity.progress }
        if usingCodex { return codex.progress }
        if usingClaude { return claude.progress }
        return "正在思考并生成提案…"
    }
    private var activeFailure: String? {
        if let failure { return failure }
        if usingAntigravity { return antigravity.failure }
        if usingCodex { return codex.failure }
        if usingClaude { return claude.failure }
        return nil
    }
    private var currentProposal: EditProposal? {
        if let liveExternalProposal { return liveExternalProposal }
        if loadedExternalPlan { return proposal }
        if usingAntigravity { return antigravity.proposal }
        if usingCodex { return codex.proposal }
        if usingClaude { return claude.proposal }
        return proposal
    }
    private var skillCatalog: AgentSkills { AgentSkills.shared }
    private var draftSkill: AgentSkill? { skillCatalog.select(skillID, for: instruction) }
    private var workflow: String? {
        if usingAntigravity { return antigravity.workflow }
        if usingCodex { return codex.workflow }
        if usingClaude { return claude.workflow }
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
            ZStack(alignment: .bottom) {
                conversation
                // Soft fade veil behind the floating composer card
                LinearGradient(
                    colors: [StudioPalette.panel.opacity(0), StudioPalette.panel.opacity(0.85), StudioPalette.panel],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 128)
                .allowsHitTesting(false)

                VStack(alignment: .trailing, spacing: 8) {
                    if !messages.isEmpty {
                        Button {
                            scrollToBottomTrigger += 1
                        } label: {
                            Image(systemName: "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .frame(width: 28, height: 28)
                                .background(StudioPalette.panel, in: Circle())
                                .overlay(Circle().strokeBorder(StudioPalette.border, lineWidth: 1))
                                .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                        }
                        .buttonStyle(.plain)
                        .help("滚动到最新回复")
                    }
                    if let mentionQuery = inlineMentionQuery {
                        inlineMentionBar(query: mentionQuery)
                    }
                    composer
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 10)
            }
        }
        .background(StudioPalette.panel)
        .onAppear {
            antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
            if usingAntigravity { antigravityAccount.discoverModelsIfNeeded(customCLIPath: antigravityCLIPath) }
            claudeAccount.refresh(customCLIPath: claudeCLIPath)
            let saved = document().chatHistory ?? []
            if !saved.isEmpty {
                codex.restoreHistory(saved)
                antigravity.restoreHistory(saved)
                claude.restoreHistory(saved)
                if apiMessages.isEmpty {
                    apiMessages = saved.map { .init(user: $0.user, text: $0.text) }
                }
            }
        }
        .onChange(of: backend, initial: true) {
            failure = nil
            if usingCodex { codexAccount.check() }
            if usingAntigravity {
                antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
                antigravityAccount.discoverModelsIfNeeded(customCLIPath: antigravityCLIPath)
            }
            if usingClaude { claudeAccount.refresh(customCLIPath: claudeCLIPath) }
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
        .onChange(of: claude.pending) {
            if !claude.pending {
                syncHistory(from: claude.messages, provider: "claude")
                if autoThisTurn, let draft = claude.proposal { apply(draft) }
                else if autoThisTurn, let draft = liveExternalProposal { apply(draft) }
            }
        }
        .onChange(of: liveExternalNote) { _, note in
            guard let note, !note.isEmpty else { return }
            if usingAntigravity {
                antigravity.receiveLiveProposal(liveExternalProposal ?? EditProposal(operations: []), note: note)
                syncHistory(from: antigravity.messages, provider: "antigravity")
            } else if usingClaude {
                claude.receiveLiveProposal(liveExternalProposal ?? EditProposal(operations: []), note: note)
                syncHistory(from: claude.messages, provider: "claude")
            }
            liveExternalNote = nil
        }
        .sheet(isPresented: $settings) { ModelSettings() }
        .sheet(isPresented: $showMemorySheet) { memoryEditorSheet }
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
            Button("新建对话", systemImage: "square.and.pencil") {
                startNewChatSession()
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .help("归档当前对话并开启新会话")
            .disabled(pending || messages.isEmpty)

            Button {
                memoryEntries = AIMemoryStore.loadEntries()
                showMemorySheet = true
            } label: {
                Image(systemName: "brain.head.profile")
                    .foregroundStyle(memoryEntries.isEmpty ? Color.secondary : StudioPalette.accent)
            }
            .buttonStyle(.borderless)
            .help("用户偏好与长期记忆（\(memoryEntries.count) 条）")

            let savedSessions = document().chatSessions ?? []
            if !savedSessions.isEmpty {
                Menu {
                    Section("历史对话（\(savedSessions.count)）") {
                        ForEach(savedSessions.sorted { $0.updatedAt > $1.updatedAt }) { session in
                            Button {
                                switchToChatSession(session)
                            } label: {
                                Label("\(session.title)（\(session.messages.count)条）",
                                      systemImage: session.id == activeSessionID ? "checkmark.circle.fill" : "bubble.left")
                            }
                        }
                    }
                    Divider()
                    Button("新建空白对话", systemImage: "plus") { startNewChatSession() }
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                .help("切换历史 AI 对话会话")
                .disabled(pending)
            }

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
                    if !activeTraces.isEmpty || pending || lastElapsedSeconds != nil {
                        executionSummaryRow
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
                    Color.clear.frame(height: 132).id("latest")
                }
                .padding(12)
            }
            .onChange(of: messages.last?.text) { proxy.scrollTo("latest", anchor: .bottom) }
            .onChange(of: currentProposal?.operations.count) { proxy.scrollTo("latest", anchor: .bottom) }
            .onChange(of: scrollToBottomTrigger) {
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo("latest", anchor: .bottom)
                }
            }
            .onChange(of: pending) { _, isRunning in
                if isRunning {
                    turnStartedAt = Date()
                    lastElapsedSeconds = nil
                    showStepDetails = false
                } else if let started = turnStartedAt {
                    lastElapsedSeconds = max(1, Int(Date().timeIntervalSince(started)))
                    turnStartedAt = nil
                }
            }
        }
    }

    private var executionSummaryRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                if !activeTraces.isEmpty {
                    withAnimation(.easeInOut(duration: 0.16)) { showStepDetails.toggle() }
                }
            } label: {
                HStack(spacing: 6) {
                    if pending {
                        ProgressView().controlSize(.mini)
                        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
                            let elapsed = turnStartedAt.map { max(0, Int(Date().timeIntervalSince($0))) } ?? 0
                            let latestStep = activeTraces.last.map(humanizedTrace) ?? activeProgressText
                            Text(elapsed > 0 ? "\(latestStep)（已用 \(formatElapsed(elapsed))）" : latestStep)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    } else {
                        let durationText = lastElapsedSeconds.map { "用时 \(formatElapsed($0))" } ?? "已完成分析与规划"
                        let stepSuffix = activeTraces.isEmpty ? "" : " · \(activeTraces.count) 步"
                        Text(durationText + stepSuffix)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if !activeTraces.isEmpty {
                        Image(systemName: showStepDetails ? "chevron.up" : "chevron.down")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.secondary.opacity(0.8))
                    }
                    Spacer(minLength: 0)
                    if let workflow {
                        Text(workflow)
                            .font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(StudioPalette.elevated, in: Capsule())
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 3)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showStepDetails && !activeTraces.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(activeTraces.enumerated()), id: \.offset) { idx, trace in
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: (pending && idx == activeTraces.count - 1) ? "circle.dotted" : "checkmark.circle.fill")
                                .font(.system(size: 10))
                                .foregroundStyle((pending && idx == activeTraces.count - 1) ? StudioPalette.accent : Color.green.opacity(0.85))
                            Text(humanizedTrace(trace))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 8).padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(StudioPalette.elevated.opacity(0.65), in: RoundedRectangle(cornerRadius: 7))
            }
        }
        .padding(.horizontal, 2)
    }

    private func formatElapsed(_ seconds: Int) -> String {
        if seconds < 60 { return "\(seconds) 秒" }
        return "\(seconds / 60) 分 \(seconds % 60) 秒"
    }

    private func humanizedTrace(_ raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("read_timeline") { return "读取当前时间线、轨道与素材池信息" }
        if lower.contains("transcribe_clip") { return "执行语音转写并提取词级时间戳" }
        if lower.contains("detect_silences") { return "分析音频波形，定位静音与停顿区间" }
        if lower.contains("detect_scene_cuts") { return "扫描视频画面，检测镜头硬切点" }
        if lower.contains("detect_beats") { return "分析配乐节拍与鼓点位置" }
        if lower.contains("analyze_multicam") { return "计算多机位音频波形同步偏移" }
        if lower.contains("inspect_frames") { return "抽取关键帧检查画面构图与安全区" }
        if lower.contains("clean_script") { return "分析口播文字稿，筛查口癖与重复句" }
        if lower.contains("find_transcript") || lower.contains("read_transcript") { return "检索并阅读工程语音文字稿" }
        if lower.contains("validate_project") { return "执行工程健康体检与轨道冲突校验" }
        if lower.contains("search_fonts") { return "检索本机可用字幕字体" }
        if lower.contains("save_writing_doc") { return "将剧本或拉片分析写入工程文档" }
        if lower.contains("queue_edit") { return "生成可执行剪辑方案供你审阅" }
        return raw
    }

    private func messageBubble(_ message: CodexChat.Message) -> some View {
        Group {
            if message.user {
                HStack {
                    Spacer(minLength: 20)
                    Text(message.text)
                        .font(.callout)
                        .lineSpacing(3)
                        .textSelection(.enabled)
                        .padding(.horizontal, 12).padding(.vertical, 9)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(StudioPalette.border))
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    MarkdownMessageView(text: message.text)
                    let quickChoices = Self.extractQuickChoices(from: message.text)
                    if !quickChoices.isEmpty && message.id == messages.last?.id && !pending {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("快捷选择并继续").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            ForEach(quickChoices, id: \.self) { choice in
                                Button {
                                    instruction = choice
                                    send()
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "arrow.turn.down.right")
                                            .font(.caption2).foregroundStyle(StudioPalette.accent)
                                        Text(choice)
                                            .font(.caption)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                    }
                                    .padding(.horizontal, 9).padding(.vertical, 6)
                                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border, lineWidth: 0.8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 2)
                    }
                    HStack(spacing: 8) {
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(message.text, forType: .string)
                            copiedMessageID = message.id
                        } label: {
                            Image(systemName: copiedMessageID == message.id ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 10.5))
                                .foregroundStyle(copiedMessageID == message.id ? .green : .secondary)
                        }
                        .buttonStyle(.plain)
                        .help("复制此条回复")
                        Spacer()
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, 2).padding(.vertical, 4)
            }
        }
    }

    private static func extractQuickChoices(from text: String) -> [String] {
        let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
        var choices: [String] = []
        let hasQuestion = text.contains("？") || text.contains("?") || text.contains("选择") || text.contains("偏好") || text.contains("方案")
        guard hasQuestion else { return [] }
        for line in lines {
            let cleaned = line.replacingOccurrences(of: "**", with: "")
            if cleaned.hasPrefix("[选项:") || cleaned.hasPrefix("[选项：") {
                let val = cleaned.dropFirst(4).trimmingCharacters(in: CharacterSet(charactersIn: "] "))
                if !val.isEmpty { choices.append(val) }
            } else if cleaned.hasPrefix("方案") && (cleaned.contains("：") || cleaned.contains(":")) {
                choices.append(String(cleaned.prefix(64)))
            } else if cleaned.count >= 4 && cleaned.count <= 56,
                      let first = cleaned.first, ["A", "B", "C", "D"].contains(String(first)),
                      cleaned.dropFirst().first == "." || cleaned.dropFirst().first == "、" || cleaned.dropFirst().first == "：" {
                choices.append(String(cleaned.prefix(56)))
            }
            if choices.count >= 4 { break }
        }
        return choices.count >= 2 ? choices : []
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
            ("doc.richtext", "剧本共创与分镜设计", "screenplay-partner", "结合当前工程素材，为我设计一份结构清晰的短视频剧本与分镜表，并保存到剧本面板"),
            ("eye.trianglebadge.exclamationmark", "视频拉片诊断与优化建议", "visual-analysis", "帮我拉片分析当前时间线视频的节奏、构图、字幕与人声配乐层次，输出诊断报告并保存到剧本面板"),
            ("captions.bubble.fill", "生成综艺感描边字幕", "captions", "根据语音转录生成通顺短句字幕，并将全局字幕样式设为经典白字黑描边"),
            ("camera.filters", "电影感调色与配乐闪避", "timeline-editing", "给主视频轨套用电影青橙调色，平滑音频切点，并开启背景音乐人声自动闪避")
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

    private var activeModelDisplayName: String {
        if usingAntigravity {
            if antigravityModel.isEmpty {
                return antigravityAccount.modelOptions.first?.name ?? "Antigravity 默认"
            }
            return antigravityAccount.modelOptions.first(where: { $0.id == antigravityModel })?.name ?? antigravityModel
        } else if usingCodex {
            return codexModel.isEmpty ? (codexAccount.models.first ?? "Codex 默认") : codexModel
        } else if usingClaude {
            if claudeModel.isEmpty {
                return claudeAccount.modelOptions.first?.name ?? "Claude 默认"
            }
            return claudeAccount.modelOptions.first(where: { $0.id == claudeModel })?.name ?? claudeModel
        } else {
            return model.isEmpty ? "兼容 API" : model
        }
    }

    private static let reasoningEfforts: [String] = ["Minimal", "Low", "Medium", "High", "Max"]

    private var selectedSkillEntry: AgentSkill? {
        guard !skillID.isEmpty else { return nil }
        return skillCatalog.entries.first(where: { $0.id == skillID })
    }

    private var activeDesignStyle: DesignStyle? {
        document().designStyle
    }

    private var hasTopComposerChips: Bool {
        !references.isEmpty || selectedSkillEntry != nil || activeDesignStyle != nil
    }

    private var inlineMentionQuery: String? {
        guard let atIdx = instruction.lastIndex(of: "@") else { return nil }
        let after = instruction[instruction.index(after: atIdx)...]
        guard !after.contains(" ") && !after.contains("\n") && after.count <= 24 else { return nil }
        if atIdx > instruction.startIndex {
            let before = instruction[instruction.index(before: atIdx)]
            if before.isASCII && (before.isLetter || before.isNumber) { return nil }
        }
        return String(after)
    }

    private func inlineMentionCandidates(query: String) -> [AgentReferenceItem] {
        let doc = document()
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var items: [AgentReferenceItem] = []
        for clip in doc.clips {
            items.append(AgentReferenceItem(id: clip.id, kind: .timelineClip, name: clip.name))
        }
        for asset in (doc.media ?? []) where !doc.clips.contains(where: { $0.id == asset.id }) {
            items.append(AgentReferenceItem(id: asset.id, kind: .mediaAsset, name: asset.name))
        }
        for writing in (doc.writingDocs ?? []) {
            items.append(AgentReferenceItem(id: writing.id, kind: .writingDoc, name: writing.title, excerpt: writing.content))
        }
        let filtered = q.isEmpty ? items : items.filter { $0.name.localizedStandardContains(q) }
        return Array(filtered.prefix(6))
    }

    @ViewBuilder
    private func inlineMentionBar(query: String) -> some View {
        let candidates = inlineMentionCandidates(query: query)
        if !candidates.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text("选择要引用的片段、素材或剧本")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8).padding(.top, 5)
                ForEach(candidates) { item in
                    Button {
                        if let atIdx = instruction.lastIndex(of: "@") {
                            instruction = String(instruction[..<atIdx])
                        }
                        if !references.contains(where: { $0.id == item.id && $0.kind == item.kind }) {
                            references.append(item)
                        }
                        focusRequest += 1
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: item.kind == .writingDoc ? "doc.richtext" : (item.kind == .mediaAsset ? "photo.on.rectangle" : "film"))
                                .font(.caption2)
                                .foregroundStyle(StudioPalette.accent)
                                .frame(width: 14)
                            Text(item.name).font(.caption).lineLimit(1)
                            Spacer(minLength: 0)
                            Text(item.kind == .writingDoc ? "剧本" : (item.kind == .mediaAsset ? "媒体池" : "时间线"))
                                .font(.system(size: 9.5))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(StudioPalette.panel, in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(StudioPalette.border, lineWidth: 1))
            .shadow(color: .black.opacity(0.16), radius: 10, y: 3)
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 6) {
            if hasTopComposerChips {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        if let skill = selectedSkillEntry {
                            HStack(spacing: 4) {
                                Image(systemName: "book.fill").font(.caption2)
                                Text("技能：\(skill.title)").font(.caption2.weight(.semibold)).lineLimit(1)
                                Button {
                                    skillID = ""
                                } label: {
                                    Image(systemName: "xmark").font(.system(size: 8, weight: .bold))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color.purple.opacity(0.16), in: Capsule())
                            .foregroundStyle(.purple)
                        }
                        if let style = activeDesignStyle {
                            HStack(spacing: 4) {
                                Image(systemName: "paintpalette.fill").font(.caption2)
                                Text("风格：\(style.name)").font(.caption2.weight(.semibold)).lineLimit(1)
                                Button {
                                    applyDesignStyle(nil)
                                } label: {
                                    Image(systemName: "xmark").font(.system(size: 8, weight: .bold))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color.teal.opacity(0.16), in: Capsule())
                            .foregroundStyle(.teal)
                        }
                        ForEach(references) { ref in
                            HStack(spacing: 4) {
                                Image(systemName: ref.kind == .writingDoc ? "doc.richtext" : (ref.kind == .mediaAsset ? "photo.on.rectangle" : "film"))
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
                .padding(.horizontal, 8).padding(.top, 6)
            }

            ZStack(alignment: .topLeading) {
                ComposerTextInput(text: $instruction, focusRequest: focusRequest, submit: send)
                if instruction.isEmpty {
                    Text("告诉 AI 要做哪些修改 - @ 引用素材或历史项目")
                        .font(.callout)
                        .foregroundStyle(.tertiary)
                        .padding(.leading, 9).padding(.top, 7)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
            }
            .frame(height: 64)
            .padding(.horizontal, 4)
            .padding(.top, hasTopComposerChips ? 0 : 4)

            HStack(spacing: 6) {
                // Pill 1: Agent & Model selector (clean base model only)
                Menu {
                    Section("Agent 选择") {
                        Button {
                            backend = "antigravity"
                        } label: {
                            Label("Antigravity", systemImage: backend == "antigravity" ? "checkmark.circle.fill" : "sparkles")
                        }
                        Button {
                            backend = "codex"
                        } label: {
                            Label("Codex CLI", systemImage: backend == "codex" ? "checkmark.circle.fill" : "terminal")
                        }
                        Button {
                            backend = "claude"
                        } label: {
                            Label("Claude Code", systemImage: backend == "claude" ? "checkmark.circle.fill" : "bolt.fill")
                        }
                        Button {
                            backend = "api"
                        } label: {
                            Label("兼容 API", systemImage: backend == "api" ? "checkmark.circle.fill" : "network")
                        }
                    }
                    Divider()
                    Section("选择模型") {
                        if usingAntigravity {
                            Button {
                                antigravityModel = ""
                            } label: {
                                Label("默认推荐模型", systemImage: antigravityModel.isEmpty ? "checkmark" : "")
                            }
                            ForEach(antigravityAccount.modelOptions) { option in
                                Button {
                                    antigravityModel = option.id
                                } label: {
                                    Label(option.name, systemImage: antigravityModel == option.id ? "checkmark" : "")
                                }
                            }
                            Divider()
                            Button {
                                antigravityAccount.discoverModelsIfNeeded(customCLIPath: antigravityCLIPath, force: true)
                            } label: {
                                Label(antigravityAccount.modelsLoadedLive ? "重新拉取 agy 模型列表" : "从本机 agy 拉取真实模型…", systemImage: "arrow.clockwise")
                            }
                        } else if usingCodex {
                            let codexList = codexAccount.models.isEmpty ? ["o3", "o4-mini", "gpt-5", "gpt-4.1"] : codexAccount.models
                            Button {
                                codexModel = ""
                            } label: {
                                Label("Codex 默认模型", systemImage: codexModel.isEmpty ? "checkmark" : "")
                            }
                            ForEach(codexList, id: \.self) { m in
                                Button {
                                    codexModel = m
                                } label: {
                                    Label(m, systemImage: codexModel == m ? "checkmark" : "")
                                }
                            }
                        } else if usingClaude {
                            Button {
                                claudeModel = ""
                            } label: {
                                Label("Claude 默认模型", systemImage: claudeModel.isEmpty ? "checkmark" : "")
                            }
                            ForEach(claudeAccount.modelOptions) { option in
                                Button {
                                    claudeModel = option.id
                                } label: {
                                    Label(option.name, systemImage: claudeModel == option.id ? "checkmark" : "")
                                }
                            }
                        }
                    }
                    Divider()
                    Toggle("自动应用剪辑提案", isOn: $autoApply)
                    Button("更多连接与 API 设置…") { settings = true }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: usingAntigravity ? "sparkles" : (usingCodex ? "terminal" : (usingClaude ? "bolt.fill" : "cpu")))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(StudioPalette.accent)
                        Text(activeModelDisplayName)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 7).padding(.vertical, 4)
                    .background(StudioPalette.elevated.opacity(0.75), in: RoundedRectangle(cornerRadius: 7))
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .disabled(pending)
                .help("切换 Agent 与模型")

                // Pill 2: Independent Reasoning Effort selector
                let effortChoices = usingAntigravity ? antigravityAccount.reasoningOptions : Self.reasoningEfforts
                Menu {
                    Section("推理强度") {
                        ForEach(effortChoices, id: \.self) { level in
                            Button {
                                reasoningEffort = level
                            } label: {
                                Label(level, systemImage: reasoningEffort.caseInsensitiveCompare(level) == .orderedSame ? "checkmark" : "")
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(reasoningEffort)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 7.5, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 7).padding(.vertical, 4)
                    .background(StudioPalette.elevated.opacity(0.6), in: RoundedRectangle(cornerRadius: 7))
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .disabled(pending)
                .help("切换模型推理强度（Minimal / Low / Medium / High / Max）")

                Spacer(minLength: 0)

                // + (@引用)
                mentionMenu

                // 🎨 设计风格快捷菜单（直接绑定工程 DesignStyle，并随请求结构化传给 AI）
                Menu {
                    Section("设计风格（选中即绑定为当前工程风格）") {
                        ForEach(DesignStyleStore.allStyles()) { style in
                            Button {
                                applyDesignStyle(style)
                            } label: {
                                Label(
                                    "\(style.name)（\(style.defaultFilter.label) · \(style.captionStyle.preset.label)）",
                                    systemImage: activeDesignStyle?.id == style.id ? "checkmark" : "paintpalette"
                                )
                            }
                        }
                    }
                    if activeDesignStyle != nil {
                        Divider()
                        Button("清除当前设计风格", role: .destructive) {
                            applyDesignStyle(nil)
                        }
                    }
                    Divider()
                    Button("管理 / 新建设计风格…", systemImage: "slider.horizontal.3") {
                        openDesignStyles()
                    }
                } label: {
                    Image(systemName: activeDesignStyle == nil ? "paintpalette" : "paintpalette.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(activeDesignStyle == nil ? Color.secondary : Color.teal)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help(activeDesignStyle.map { "当前设计风格：\($0.name)" } ?? "选择或管理视觉设计风格（Design Style）")
                .disabled(pending)

                // 📖 技能选择
                Menu {
                    Button {
                        skillID = ""
                    } label: {
                        Label("自动匹配技能", systemImage: skillID.isEmpty ? "checkmark" : "")
                    }
                    Divider()
                    ForEach(skillCatalog.entries) { entry in
                        Button {
                            skillID = entry.id
                        } label: {
                            Label(entry.title, systemImage: skillID == entry.id ? "checkmark" : "")
                        }
                    }
                } label: {
                    Image(systemName: skillID.isEmpty ? "book" : "book.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(skillID.isEmpty ? Color.secondary : StudioPalette.accent)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help(draftSkill.map { "当前技能：\($0.title)" } ?? "选择专业剪辑技能（Skills）")
                .disabled(pending)

                // Send / Stop circular button
                if pending {
                    Button(action: stop) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(Color.red.opacity(0.88), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .help("停止生成")
                } else {
                    Button(action: send) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(
                                canSendNow ? StudioPalette.accent : StudioPalette.accent.opacity(0.38),
                                in: Circle()
                            )
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.return, modifiers: .command)
                    .disabled(!canSendNow)
                    .help("发送（回车发送 · ⇧回车换行）")
                }
            }
            .padding(.horizontal, 10).padding(.bottom, 9)

            if !ready {
                Button(usingAntigravity ? "未找到 agy CLI · 点击配置或使用 Antigravity 桌面端 MCP" : "请先配置并登录模型") {
                    settings = true
                }
                .buttonStyle(.link)
                .font(.caption2)
                .padding(.horizontal, 10).padding(.bottom, 6)
            }
        }
        .background(StudioPalette.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StudioPalette.border, lineWidth: 1))
        .shadow(color: .black.opacity(0.14), radius: 14, y: 4)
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
            let writingDocs = doc.writingDocs ?? []
            if !writingDocs.isEmpty {
                Section("剧本与拉片文档") {
                    ForEach(writingDocs.prefix(20)) { item in
                        Button("\(item.kind.label) · \(item.title)") {
                            addReference(.init(id: item.id, kind: .writingDoc, name: item.title, excerpt: item.content))
                        }
                    }
                }
            }
            if pool.isEmpty && placed.isEmpty && writingDocs.isEmpty {
                Text("导入素材或创建剧本后可在此 @ 引用")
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

    private func startNewChatSession() {
        let currentSaved = messages.map {
            SavedChatMessage(id: $0.id, user: $0.user, provider: backend, text: $0.text)
        }
        if !currentSaved.isEmpty {
            let firstUser = currentSaved.first(where: \.user)?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? "历史对话"
            let title = String(firstUser.prefix(22))
            var sessions = document().chatSessions ?? []
            let archived = SavedChatSession(id: activeSessionID, title: title, updatedAt: Date(), messages: currentSaved)
            if let idx = sessions.firstIndex(where: { $0.id == archived.id }) {
                sessions[idx] = archived
            } else {
                sessions.append(archived)
            }
            persistSessions(sessions)
        }
        activeSessionID = UUID()
        clearChat()
    }

    private func switchToChatSession(_ session: SavedChatSession) {
        let currentSaved = messages.map {
            SavedChatMessage(id: $0.id, user: $0.user, provider: backend, text: $0.text)
        }
        var sessions = document().chatSessions ?? []
        if !currentSaved.isEmpty && session.id != activeSessionID {
            let firstUser = currentSaved.first(where: \.user)?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? "历史对话"
            let archived = SavedChatSession(id: activeSessionID, title: String(firstUser.prefix(22)), updatedAt: Date(), messages: currentSaved)
            if let idx = sessions.firstIndex(where: { $0.id == archived.id }) {
                sessions[idx] = archived
            } else {
                sessions.append(archived)
            }
            persistSessions(sessions)
        }
        activeSessionID = session.id
        codex.clearHistory()
        codex.restoreHistory(session.messages)
        antigravity.clearHistory()
        antigravity.restoreHistory(session.messages)
        claude.clearHistory()
        claude.restoreHistory(session.messages)
        apiMessages = session.messages.map { CodexChat.Message(user: $0.user, text: $0.text) }
        persistChat(session.messages)
    }

    private var memoryEditorSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("AI 长期记忆与剪辑偏好（全局共享）", systemImage: "brain.head.profile")
                    .font(.headline)
                Spacer()
                Button("完成") { showMemorySheet = false }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .controlSize(.small)
            }
            Text("跨工程与多 Agent 共享的持久化记忆库（支持 MCP 工具 manage_memory 读写），每次对话自动注入上下文。")
                .font(.caption).foregroundStyle(.secondary)

            HStack(spacing: 6) {
                TextField("例如：浅色竖屏口播偏好深色字配暖白描边，配乐自动闪避 -20dB…", text: $newMemoryDraft)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addMemoryEntry() }
                Button("添加") { addMemoryEntry() }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .disabled(newMemoryDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if memoryEntries.isEmpty {
                ContentUnavailableView("暂无偏好记忆", systemImage: "brain",
                                       description: Text("添加 1~5 条常用剪辑要求，或让 AI 通过 manage_memory 自动记录你的审美。"))
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(memoryEntries) { entry in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "sparkles").font(.caption2).foregroundStyle(StudioPalette.accent).padding(.top, 2)
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(entry.name).font(.caption2.monospaced().weight(.semibold)).foregroundStyle(.secondary)
                                        Text("v\(entry.version)").font(.caption2).foregroundStyle(.tertiary)
                                    }
                                    Text(entry.content).font(.callout)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Button(role: .destructive) {
                                    AIMemoryStore.remove(name: entry.name)
                                    memoryEntries = AIMemoryStore.loadEntries()
                                } label: {
                                    Image(systemName: "trash").font(.caption2)
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(8)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        }
                    }
                }
                .frame(minHeight: 160, maxHeight: 260)
            }
        }
        .padding(16)
        .frame(width: 500)
    }

    private func addMemoryEntry() {
        let trimmed = newMemoryDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        AIMemoryStore.add(trimmed)
        memoryEntries = AIMemoryStore.loadEntries()
        newMemoryDraft = ""
    }

    private func clearChat() {
        codex.clearHistory()
        antigravity.clearHistory()
        claude.clearHistory()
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
        claude.stop(with: "已停止本轮对话。")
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
            } else if usingClaude {
                claude.applied(result)
                syncHistory(from: claude.messages, provider: "claude")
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
        let memoryBlock = GlobalMemoryStore.promptIndex()
        var refLines = references.map(\.promptLine)
        if !memoryBlock.isEmpty {
            refLines.append(memoryBlock)
        }
        if let style = doc.designStyle {
            refLines.append("Active project Design Style: \(style.name) (accent: \(style.accentHex), filter: \(style.defaultFilter.rawValue), captionPreset: \(style.captionStyle.preset.rawValue), titleKind: \(style.titleKind.rawValue))")
        }
        refLines.append("Reasoning effort preference: \(reasoningEffort)")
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
            let resolvedModel = antigravityAccount.resolveModelID(baseID: antigravityModel, reasoningEffort: reasoningEffort)
            antigravity.send(
                text, cliPath: antigravityCLIPath, model: resolvedModel,
                reasoningEffort: reasoningEffort,
                sessionID: liveSessionID, document: doc, references: allRefs, skill: skill
            )
            return
        }
        if usingClaude {
            var allRefs = refLines
            if let primaryClipRef, !allRefs.contains(where: { $0.contains(primaryClipRef.uuidString) }) {
                allRefs.append("Referenced timeline clip ID: \(primaryClipRef.uuidString)")
            }
            claude.send(
                text, cliPath: claudeCLIPath, model: claudeModel,
                sessionID: liveSessionID, document: doc, references: allRefs, skill: skill
            )
            return
        }
        if usingCodex {
            codex.send(
                text, model: codexModel, reasoningEffort: reasoningEffort,
                clips: clips, captions: captions,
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

private struct MarkdownMessageView: View {
    private enum Block: Identifiable {
        case line(Int, String)
        case table(Int, [String], [[String]])

        var id: Int {
            switch self {
            case .line(let i, _): i
            case .table(let i, _, _): i
            }
        }
    }

    let text: String

    private var blocks: [Block] {
        let rawLines = text.components(separatedBy: .newlines)
        var result: [Block] = []
        var i = 0
        while i < rawLines.count {
            let trimmed = rawLines[i].trimmingCharacters(in: .whitespaces)
            if trimmed.contains("|"), i + 1 < rawLines.count {
                let nextTrim = rawLines[i + 1].trimmingCharacters(in: .whitespaces)
                if nextTrim.contains("|") && nextTrim.contains("-") {
                    let headers = Self.splitTableRow(trimmed)
                    var rows: [[String]] = []
                    let startIdx = i
                    i += 2
                    while i < rawLines.count {
                        let r = rawLines[i].trimmingCharacters(in: .whitespaces)
                        if r.contains("|") && !r.isEmpty {
                            rows.append(Self.splitTableRow(r))
                            i += 1
                        } else {
                            break
                        }
                    }
                    result.append(.table(startIdx, headers, rows))
                    continue
                }
            }
            result.append(.line(i, rawLines[i]))
            i += 1
        }
        return result
    }

    private static func splitTableRow(_ line: String) -> [String] {
        var s = line
        if s.hasPrefix("|") { s.removeFirst() }
        if s.hasSuffix("|") { s.removeLast() }
        return s.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(blocks) { block in
                switch block {
                case .table(_, let headers, let rows):
                    markdownTableView(headers: headers, rows: rows)
                case .line(_, let rawLine):
                    let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
                    if trimmed.isEmpty {
                        Spacer().frame(height: 2)
                    } else if trimmed.hasPrefix("### ") {
                        markdownText(String(trimmed.dropFirst(4)))
                            .font(.callout.weight(.semibold))
                            .padding(.top, 2)
                    } else if trimmed.hasPrefix("## ") {
                        markdownText(String(trimmed.dropFirst(3)))
                            .font(.subheadline.weight(.bold))
                            .padding(.top, 4)
                    } else if trimmed.hasPrefix("# ") {
                        markdownText(String(trimmed.dropFirst(2)))
                            .font(.headline.weight(.bold))
                            .padding(.top, 4)
                    } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("• ") {
                        let bodyText = String(trimmed.dropFirst(2))
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("•")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(.secondary)
                            markdownText(bodyText)
                                .font(.callout)
                                .lineSpacing(3)
                        }
                        .padding(.leading, 2)
                    } else if trimmed == "---" || trimmed == "***" {
                        Divider().overlay(StudioPalette.border).padding(.vertical, 2)
                    } else {
                        markdownText(trimmed)
                            .font(.callout)
                            .lineSpacing(3)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
    }

    private func markdownTableView(headers: [String], rows: [[String]]) -> some View {
        ScrollView(.horizontal, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(headers.enumerated()), id: \.offset) { idx, h in
                        markdownText(h)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10).padding(.vertical, 7)
                            .frame(width: idx == headers.count - 1 ? 210 : 100, alignment: .leading)
                    }
                }
                .background(StudioPalette.elevated)

                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    Divider().overlay(StudioPalette.border)
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(Array(headers.indices), id: \.self) { col in
                            let cell = col < row.count ? row[col] : ""
                            markdownText(cell)
                                .font(.caption)
                                .lineSpacing(2)
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .frame(width: col == headers.count - 1 ? 210 : 100, alignment: .leading)
                        }
                    }
                }
            }
            .background(StudioPalette.panel)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border, lineWidth: 1))
        }
        .padding(.vertical, 4)
    }

    private func markdownText(_ content: String) -> Text {
        if let attributed = try? AttributedString(markdown: content, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return Text(attributed)
        }
        return Text(content)
    }
}
