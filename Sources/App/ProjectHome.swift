import AppKit
import AVFoundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Project Home

struct ProjectHome: View {
    @Environment(\.openDocument) private var openDocument
    @AppStorage("agentEndpoint") private var endpoint = ""
    @AppStorage("agentModel") private var model = ""
    @AppStorage("agentBackend") private var backend = "antigravity"
    @AppStorage("antigravityCLIPath") private var antigravityCLIPath = ""
    @AppStorage("homeProjectSort") private var sortRaw = HomeSort.modified.rawValue
    @ObservedObject private var antigravityAccount = AntigravityAccount.shared
    @ObservedObject private var codexAccount = CodexAccount.shared
    @State private var projects: [ProjectLibrary.Entry] = []
    @State private var query = ""
    @State private var busy = false
    @State private var busyText = ""
    @State private var settings = false
    @State private var dropTargeted = false
    @State private var renameTarget: ProjectLibrary.Entry?
    @State private var trashTarget: ProjectLibrary.Entry?
    @State private var name = ""
    @State private var message: String?
    @State private var messageTitle = ""

    private var sort: HomeSort { HomeSort(rawValue: sortRaw) ?? .modified }

    private var filtered: [ProjectLibrary.Entry] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matched = text.isEmpty ? projects : projects.filter { $0.name.localizedStandardContains(text) }
        switch sort {
        case .modified: return matched.sorted { $0.modified > $1.modified }
        case .created: return matched.sorted { ($0.created ?? .distantPast) > ($1.created ?? .distantPast) }
        case .name: return matched.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
    }

    private var aiStatus: (title: String, detail: String, state: HomeAIState) {
        switch backend {
        case "codex":
            return ("OpenAI · Codex", codexAccount.loggedIn ? "已登录" : "点击检查连接",
                    codexAccount.loggedIn ? .ready : .unknown)
        case "antigravity":
            return ("Google · Antigravity",
                    antigravityAccount.canChatInApp ? "本机 agy 已就绪"
                        : antigravityAccount.hasAnySurface ? "已检测到桌面端" : "未检测到",
                    antigravityAccount.hasAnySurface ? .ready : .missing)
        default:
            let ready = !endpoint.isEmpty && !model.isEmpty
            return ("兼容 API", ready ? model : "尚未配置", ready ? .ready : .missing)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    createSection
                    if aiStatus.state == .missing { modelNotice }
                    projectsSection
                }
                .padding(.horizontal, 44)
                .padding(.top, 34)
                .padding(.bottom, 48)
                .frame(maxWidth: 1320)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.automatic)
        }
        .frame(minWidth: 860, minHeight: 560)
        .background(StudioPalette.canvas)
        .preferredColorScheme(.dark)
        .disabled(busy)
        .dropDestination(for: URL.self) { urls, _ in
            let media = urls.filter(Self.isMediaFile)
            guard !media.isEmpty else { return false }
            createFromMedia(media)
            return true
        } isTargeted: { dropTargeted = $0 }
        .overlay { if dropTargeted { dropOverlay } }
        .overlay { if busy { busyOverlay } }
        .onAppear {
            antigravityAccount.refresh(customCLIPath: antigravityCLIPath)
            refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in refresh() }
        .sheet(isPresented: $settings) { ModelSettings() }
        .alert("重命名工程", isPresented: presented($renameTarget), presenting: renameTarget) { project in
            TextField("工程名称", text: $name)
            Button("保存") { perform { try requireClosed(project); try $0.rename(project, to: name) } }
            Button("取消", role: .cancel) {}
        }
        .alert("移到废纸篓？", isPresented: presented($trashTarget), presenting: trashTarget) { project in
            Button("移到废纸篓", role: .destructive) { perform { try requireClosed(project); try $0.trash(project) } }
            Button("取消", role: .cancel) {}
        } message: { project in
            Text("「\(project.name)」将移到废纸篓。工程包以外的源素材会保留。")
        }
        .alert(messageTitle, isPresented: presented($message)) {
            Button("好", role: .cancel) {}
        } message: {
            Text(message ?? "")
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 26, height: 26)
                .accessibilityHidden(true)
            Text("WinureChatCut").font(.system(size: 15, weight: .semibold))
            Text("v\(Self.version)")
                .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(.white.opacity(0.07), in: Capsule())
            Spacer()
            Button { settings = true } label: {
                HStack(spacing: 7) {
                    Circle().fill(aiStatus.state.color).frame(width: 7, height: 7)
                    Text(aiStatus.title).font(.callout.weight(.medium))
                    Text(aiStatus.detail).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                .padding(.horizontal, 11).padding(.vertical, 6)
                .background(StudioPalette.elevated, in: Capsule())
                .overlay(Capsule().strokeBorder(StudioPalette.border))
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("AI 剪辑助手连接状态 · 点击切换模型或重新连接")
            Button { settings = true } label: {
                Image(systemName: "gearshape").font(.system(size: 14))
                    .frame(width: 30, height: 30)
                    .background(StudioPalette.elevated, in: Circle())
                    .overlay(Circle().strokeBorder(StudioPalette.border))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("模型设置")
        }
        .padding(.horizontal, 20)
        .frame(height: 52)
        .background(StudioPalette.panel)
        .overlay(alignment: .bottom) { Rectangle().fill(StudioPalette.border).frame(height: 1) }
    }

    // MARK: Create section

    private var createSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("开始新的创作").font(.system(size: 26, weight: .bold))
                    Text("选择成片画幅新建工程，或直接把视频、音频、图片拖进窗口——AI 会帮你完成粗剪、字幕和包装。")
                        .font(.callout).foregroundStyle(.secondary)
                }
                Spacer(minLength: 20)
                HStack(spacing: 8) {
                    Button("打开工程…", systemImage: "folder") { chooseProject(importing: false) }
                    Button("导入旧工程…", systemImage: "square.and.arrow.down") { chooseProject(importing: true) }
                        .help("导入 .winurecut 或 OpenChatCut（.ccproj / .json）工程")
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 178, maximum: 260), spacing: 14)], spacing: 14) {
                mediaStartCard
                ForEach(HomeFormat.all) { format in
                    FormatCard(format: format) {
                        createProject(canvas: format.canvas, title: format.defaultTitle)
                    }
                }
            }
        }
    }

    private var mediaStartCard: some View {
        HomeHoverCard(highlighted: true) {
            chooseMedia()
        } content: { hovering in
            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(StudioPalette.accent.opacity(hovering ? 0.22 : 0.14))
                        .frame(width: 46, height: 46)
                    Image(systemName: "sparkles.rectangle.stack")
                        .font(.system(size: 21, weight: .medium))
                        .foregroundStyle(StudioPalette.accent)
                }
                Spacer(minLength: 12)
                Text("从素材开始").font(.headline)
                Text("选择或拖入素材，自动识别画幅")
                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .help("选择视频、音频或图片，自动新建工程并放到时间线上")
    }

    private var modelNotice: some View {
        HStack(spacing: 14) {
            Image(systemName: "wand.and.stars")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(StudioPalette.accent)
                .frame(width: 36, height: 36)
                .background(StudioPalette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text("连接 AI 模型，解锁对话式剪辑").font(.callout.weight(.semibold))
                Text("支持本机 Google Antigravity、OpenAI Codex 或任意兼容 Chat Completions 的 API。手动剪辑功能无需连接也可使用。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("去连接") { settings = true }
                .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(StudioPalette.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(StudioPalette.accent.opacity(0.35)))
    }

    // MARK: Projects section

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Text("我的工程").font(.system(size: 20, weight: .bold))
                Text("\(projects.count)")
                    .font(.caption.monospacedDigit().weight(.semibold)).foregroundStyle(.secondary)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(.white.opacity(0.08), in: Capsule())
                Spacer()
                if !projects.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                        TextField("搜索工程名称", text: $query).textFieldStyle(.plain)
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .frame(width: 230)
                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border))

                    Menu {
                        Picker("排序", selection: $sortRaw) {
                            ForEach(HomeSort.allCases) { item in Text(item.label).tag(item.rawValue) }
                        }
                        .pickerStyle(.inline)
                    } label: {
                        Label(sort.label, systemImage: "arrow.up.arrow.down")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("排序方式")
                }
            }

            if projects.isEmpty {
                emptyState(icon: "film.stack",
                           title: "还没有工程",
                           detail: "在上方选择画幅新建，或把一段视频拖进窗口，马上开始第一次 AI 剪辑。")
            } else if filtered.isEmpty {
                emptyState(icon: "magnifyingglass",
                           title: "没有找到「\(query)」",
                           detail: "换个关键词试试，或清空搜索查看全部工程。")
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 236, maximum: 330), spacing: 20)],
                          alignment: .leading, spacing: 22) {
                    ForEach(filtered) { project in
                        ProjectCard(project: project) { open(project.url) } actions: {
                            Button("打开", systemImage: "arrow.up.forward.app") { open(project.url) }
                            Button("重命名…", systemImage: "pencil") { name = project.name; renameTarget = project }
                            Button("创建副本", systemImage: "plus.square.on.square") { perform { try $0.duplicate(project) } }
                            Button("导出工程副本…", systemImage: "square.and.arrow.up") { export(project) }
                            Button("在访达中显示", systemImage: "folder") { NSWorkspace.shared.activateFileViewerSelecting([project.url]) }
                            Divider()
                            Button("移到废纸篓…", systemImage: "trash", role: .destructive) { trashTarget = project }
                        }
                    }
                }
            }
        }
    }

    private func emptyState(icon: String, title: String, detail: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 30, weight: .light)).foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(detail).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 54)
        .background(StudioPalette.panel.opacity(0.6), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .strokeBorder(StudioPalette.border, style: StrokeStyle(lineWidth: 1, dash: [6, 5])))
    }

    // MARK: Overlays

    private var dropOverlay: some View {
        ZStack {
            StudioPalette.canvas.opacity(0.82)
            VStack(spacing: 12) {
                Image(systemName: "arrow.down.doc.fill").font(.system(size: 40)).foregroundStyle(StudioPalette.accent)
                Text("松开即可用这些素材新建工程").font(.title3.bold())
                Text("自动识别横竖屏，并把素材依次放到时间线上").font(.callout).foregroundStyle(.secondary)
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 16)
            .strokeBorder(StudioPalette.accent, style: StrokeStyle(lineWidth: 2, dash: [10, 6]))
            .padding(14))
        .allowsHitTesting(false)
    }

    private var busyOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text(busyText.isEmpty ? "处理中…" : busyText).font(.callout)
            }
            .padding(.horizontal, 18).padding(.vertical, 12)
            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(StudioPalette.border))
        }
    }

    // MARK: Actions

    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private static func isMediaFile(_ url: URL) -> Bool {
        guard url.isFileURL, let type = UTType(filenameExtension: url.pathExtension) else { return false }
        return type.conforms(to: .audiovisualContent) || type.conforms(to: .image)
    }

    private func presented<T>(_ value: Binding<T?>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue != nil }, set: { if !$0 { value.wrappedValue = nil } })
    }

    private func report(_ title: String, _ text: String) {
        messageTitle = title
        message = text
    }

    private func refresh() {
        do { projects = try ProjectLibrary.local().list() }
        catch {
            if message == nil { report("无法读取工程库", error.localizedDescription) }
        }
    }

    private func perform(_ operation: (ProjectLibrary) throws -> Void) {
        do { try operation(ProjectLibrary.local()); refresh() }
        catch { report("操作失败", error.localizedDescription) }
    }

    private func createProject(canvas: CanvasSettings = .landscape1080p, title: String = "未命名工程") {
        perform { library in
            var doc = ProjectDocument()
            doc.canvas = canvas == .landscape1080p ? nil : canvas
            let url = try library.create(doc, named: title)
            query = ""
            open(url)
        }
    }

    private func chooseMedia() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.audiovisualContent, .image]
        panel.message = "选择要剪辑的视频、音频或图片，将自动新建工程"
        panel.prompt = "新建工程"
        guard panel.runModal() == .OK, !panel.urls.isEmpty else { return }
        createFromMedia(panel.urls)
    }

    private func createFromMedia(_ urls: [URL]) {
        busyText = "正在分析 \(urls.count) 个素材…"
        busy = true
        Task {
            defer { busy = false; busyText = "" }
            var sources: [Clip] = []
            var skipped: [String] = []
            for url in urls {
                do {
                    let type = UTType(filenameExtension: url.pathExtension)
                    if type?.conforms(to: .image) == true {
                        var still = try await StillImage.makeClip(from: url)
                        still.title = url.lastPathComponent
                        sources.append(still)
                    } else {
                        sources.append(try await Timeline.inspect(url))
                    }
                } catch {
                    skipped.append(url.lastPathComponent)
                }
            }
            guard !sources.isEmpty else {
                report("无法新建工程", "没有可识别的视频、音频或图片素材。")
                return
            }
            let canvas = await Self.detectCanvas(for: sources)
            let autoSplit = UserDefaults.standard.object(forKey: "autoSplitVideoAudio") as? Bool ?? true
            var doc = ProjectDocument()
            doc.canvas = canvas == .landscape1080p ? nil : canvas
            doc.media = sources
            var videoCursor = 0.0
            var audioCursor = 0.0
            var timelineClips: [Clip] = []
            for source in sources {
                var clip = source
                clip.id = UUID()
                if clip.track > 0 {
                    clip.position = videoCursor
                    if autoSplit, let pair = clip.detachedAudioPair(audioLane: -1) {
                        timelineClips.append(pair.video)
                        timelineClips.append(pair.audio)
                        audioCursor = max(audioCursor, videoCursor + pair.audio.length)
                    } else {
                        timelineClips.append(clip)
                    }
                    videoCursor += clip.length
                } else {
                    clip.position = audioCursor
                    timelineClips.append(clip)
                    audioCursor += clip.length
                }
            }
            doc.clips = timelineClips
            let title = urls.first.map { $0.deletingPathExtension().lastPathComponent } ?? "未命名工程"
            perform { library in
                let url = try library.create(doc, named: title)
                query = ""
                open(url)
            }
            if !skipped.isEmpty {
                report("部分素材未导入", "以下文件无法识别，已跳过：\n" + skipped.joined(separator: "\n"))
            }
        }
    }

    /// Picks the canvas from the first visual clip's displayed orientation.
    private static func detectCanvas(for clips: [Clip]) async -> CanvasSettings {
        guard let visual = clips.first(where: { $0.track > 0 }),
              let track = try? await AVURLAsset(url: visual.url).loadTracks(withMediaType: .video).first,
              let (size, transform) = try? await track.load(.naturalSize, .preferredTransform) else {
            return .landscape1080p
        }
        let shown = size.applying(transform)
        let width = abs(shown.width), height = abs(shown.height)
        guard width > 0, height > 0 else { return .landscape1080p }
        if abs(width - height) / max(width, height) < 0.05 { return .square1080p }
        return height > width ? .portrait1080p : .landscape1080p
    }

    private func open(_ url: URL) {
        Task {
            do { try await openDocument(at: url) }
            catch { report("无法打开工程", error.localizedDescription) }
        }
    }

    private func chooseProject(importing: Bool) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = importing
        panel.treatsFilePackagesAsDirectories = false
        panel.allowsMultipleSelection = false
        if importing {
            let chatcutType = UTType(filenameExtension: "chatcutproject") ?? .folder
            panel.allowedContentTypes = ProjectDocument.readableContentTypes + [chatcutType, .json, UTType(filenameExtension: "ccproj") ?? .data]
            panel.message = "支持导入 .winurecut、ChatCut 0.11 (.chatcutproject) 及旧版 OpenChatCut (.ccproj/.json) 工程"
        } else {
            panel.allowedContentTypes = ProjectDocument.readableContentTypes
        }
        guard panel.runModal() == .OK, let url = panel.url else { return }
        if importing { importProject(url) } else { open(url) }
    }

    private func importProject(_ source: URL) {
        busyText = "正在导入工程…"
        busy = true
        Task {
            defer { busy = false; busyText = "" }
            do {
                let library = try ProjectLibrary.local()
                let name = source.deletingPathExtension().lastPathComponent
                let extensionName = source.pathExtension.lowercased()
                if extensionName == ProjectDocument.packageExtension {
                    _ = try library.create(ProjectDocument.load(source), named: name, preserving: source)
                } else if ChatCutProjectImport.canLoad(source) {
                    let parsed = try await Task.detached { try ChatCutProjectImport.load(source) }.value
                    let converted = await convertChatCutProject(parsed)
                    let finalName = parsed.projectName.isEmpty ? name : parsed.projectName
                    _ = try library.create(converted.document, named: finalName)
                    report("ChatCut 工程导入报告", converted.notices.joined(separator: "\n"))
                } else {
                    guard extensionName == "ccproj" || extensionName == "json" else { throw EditError.unsupportedProject }
                    let legacy = try await Task.detached { try LegacyEdit.load(source) }.value
                    let converted = await convertLegacyProject(legacy)
                    guard !converted.clips.isEmpty else {
                        report("未导入工程", converted.notices.joined(separator: "\n"))
                        return
                    }
                    var project = ProjectDocument()
                    project.clips = converted.clips
                    _ = try library.create(project, named: name)
                    report("工程导入报告", converted.notices.joined(separator: "\n"))
                }
                query = ""
                refresh()
            } catch { report("导入失败", error.localizedDescription) }
        }
    }

    private func requireClosed(_ project: ProjectLibrary.Entry) throws {
        if NSDocumentController.shared.document(for: project.url) != nil {
            throw ProposalError.invalid("请先关闭该工程的编辑窗口。")
        }
    }

    private func export(_ entry: ProjectLibrary.Entry) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [ProjectDocument.type]
        panel.nameFieldStringValue = entry.name
        panel.message = "工程副本引用原有的媒体文件。"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        perform { try $0.copy(entry, to: url) }
    }
}

// MARK: - Supporting types

private enum HomeAIState {
    case ready, unknown, missing
    var color: Color {
        switch self {
        case .ready: Color(red: 0.30, green: 0.84, blue: 0.48)
        case .unknown: Color.gray
        case .missing: StudioPalette.accent
        }
    }
}

private enum HomeSort: String, CaseIterable, Identifiable {
    case modified, created, name
    var id: String { rawValue }
    var label: String {
        switch self {
        case .modified: "最近编辑"
        case .created: "创建时间"
        case .name: "名称"
        }
    }
}

private struct HomeFormat: Identifiable {
    let id: String
    let title: String
    let ratio: String
    let usage: String
    let canvas: CanvasSettings
    let defaultTitle: String

    static let all: [HomeFormat] = [
        .init(id: "landscape", title: "横屏", ratio: "16:9", usage: "B 站 · YouTube · 课程",
              canvas: .landscape1080p, defaultTitle: "未命名横屏工程"),
        .init(id: "portrait", title: "竖屏", ratio: "9:16", usage: "抖音 · 小红书 · 视频号",
              canvas: .portrait1080p, defaultTitle: "未命名竖屏工程"),
        .init(id: "square", title: "方形", ratio: "1:1", usage: "朋友圈 · Instagram",
              canvas: .square1080p, defaultTitle: "未命名方形工程"),
        .init(id: "classic", title: "经典", ratio: "4:3", usage: "访谈 · 复古风格",
              canvas: .classic4x3, defaultTitle: "未命名 4:3 工程")
    ]
}

/// Shared hover-reactive tile used by the creation row.
private struct HomeHoverCard<Content: View>: View {
    var highlighted = false
    var action: () -> Void
    @ViewBuilder var content: (Bool) -> Content
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            content(hovering)
                .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 14).fill(
                        highlighted
                            ? AnyShapeStyle(LinearGradient(
                                colors: [StudioPalette.accent.opacity(hovering ? 0.20 : 0.13), StudioPalette.panel],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            : AnyShapeStyle(hovering ? StudioPalette.elevated : StudioPalette.panel)
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14).strokeBorder(
                        hovering ? StudioPalette.accent.opacity(0.7)
                            : highlighted ? StudioPalette.accent.opacity(0.3) : StudioPalette.border
                    )
                )
                .offset(y: hovering ? -2 : 0)
                .shadow(color: .black.opacity(hovering ? 0.35 : 0), radius: 10, y: 6)
                .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .onHover { value in withAnimation(.easeOut(duration: 0.15)) { hovering = value } }
    }
}

private struct FormatCard: View {
    let format: HomeFormat
    var action: () -> Void

    var body: some View {
        HomeHoverCard(action: action) { hovering in
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    ratioGlyph(hovering: hovering)
                    Spacer()
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(hovering ? StudioPalette.accent : .secondary)
                        .opacity(hovering ? 1 : 0.5)
                }
                Spacer(minLength: 12)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(format.title).font(.headline)
                    Text(format.ratio).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                }
                Text(format.usage).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .help("新建 \(format.ratio) \(format.title)工程（\(format.canvas.width)×\(format.canvas.height)）")
    }

    private func ratioGlyph(hovering: Bool) -> some View {
        let box: CGFloat = 46
        let aspect = CGFloat(format.canvas.width) / CGFloat(format.canvas.height)
        let width = aspect >= 1 ? box : box * aspect
        let height = aspect >= 1 ? box / aspect : box
        return ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(hovering ? StudioPalette.accent.opacity(0.18) : Color.white.opacity(0.05))
            RoundedRectangle(cornerRadius: 4)
                .strokeBorder(hovering ? StudioPalette.accent : Color.white.opacity(0.45), lineWidth: 1.5)
        }
        .frame(width: width, height: height)
        .frame(width: box, height: box)
    }
}

// MARK: - Project card

private struct ProjectSummary: Sendable {
    var canvas: CanvasSettings
    var duration: Double
    var clipCount: Int
    var sequenceCount: Int
    var thumbnailURL: URL?
    var thumbnailTime: Double
}

private struct ProjectCard<Actions: View>: View {
    var project: ProjectLibrary.Entry
    var open: () -> Void
    @ViewBuilder var actions: () -> Actions
    @State private var thumbnail: CGImage?
    @State private var summary: ProjectSummary?
    @State private var hovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: open) { preview }
                .buttonStyle(.plain)
                .accessibilityLabel("打开 \(project.name)")

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.name).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    Text(metaLine).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        .help(fullDates)
                }
                Spacer(minLength: 4)
                Menu(content: actions) {
                    Image(systemName: "ellipsis").font(.system(size: 13, weight: .semibold))
                        .frame(width: 26, height: 22)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .opacity(hovering ? 1 : 0.55)
                .help("工程操作")
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
        }
        .background(hovering ? StudioPalette.elevated : StudioPalette.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .strokeBorder(hovering ? StudioPalette.accent.opacity(0.65) : StudioPalette.border)
            .allowsHitTesting(false))
        .offset(y: hovering ? -2 : 0)
        .shadow(color: .black.opacity(hovering ? 0.4 : 0.15), radius: hovering ? 12 : 4, y: hovering ? 8 : 2)
        .onHover { value in withAnimation(.easeOut(duration: 0.15)) { hovering = value } }
        .contextMenu(menuItems: actions)
        .task(id: project.modified) { await load() }
    }

    private var preview: some View {
        Color.clear
            .aspectRatio(16.0 / 9, contentMode: .fit)
            .background(
                LinearGradient(colors: [Color(white: 0.13), Color(white: 0.07)], startPoint: .top, endPoint: .bottom)
            )
            .overlay {
                if let thumbnail {
                    Image(decorative: thumbnail, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .blur(radius: 18)
                        .opacity(0.55)
                }
            }
            .overlay {
                if let thumbnail {
                    Image(decorative: thumbnail, scale: 1)
                        .resizable()
                        .scaledToFit()
                } else {
                    VStack(spacing: 6) {
                        Image(systemName: summary?.clipCount == 0 ? "film.stack" : "film")
                            .font(.system(size: 24, weight: .light))
                        if summary?.clipCount == 0 { Text("空工程").font(.caption2) }
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .overlay {
                if hovering {
                    ZStack {
                        Color.black.opacity(0.32)
                        Image(systemName: "play.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 40, height: 40)
                            .background(StudioPalette.accent, in: Circle())
                            .shadow(radius: 6)
                    }
                    .transition(.opacity)
                }
            }
            .overlay(alignment: .topLeading) {
                if let summary {
                    badge(summary.canvas.shortAspectLabel, icon: summary.canvas.isPortrait ? "rectangle.portrait" : "rectangle")
                        .padding(8)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if let summary, summary.duration > 0 {
                    badge(Self.timecode(summary.duration), icon: nil).padding(8)
                }
            }
            .clipped()
            .contentShape(Rectangle())
    }

    private func badge(_ text: String, icon: String?) -> some View {
        HStack(spacing: 3) {
            if let icon { Image(systemName: icon).font(.system(size: 8, weight: .bold)) }
            Text(text).font(.system(size: 10, weight: .semibold).monospacedDigit())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 6).padding(.vertical, 3)
        .background(.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 5))
    }

    private var metaLine: String {
        var parts = [Self.relative(project.modified == .distantPast ? project.created : project.modified)]
        if let summary {
            parts.append(summary.clipCount == 0 ? "暂无片段" : "\(summary.clipCount) 个片段")
            if summary.sequenceCount > 1 { parts.append("\(summary.sequenceCount) 条时间线") }
        }
        return parts.joined(separator: " · ")
    }

    private var fullDates: String {
        let style = Date.FormatStyle.dateTime.year().month(.twoDigits).day(.twoDigits).hour().minute()
        let created = project.created?.formatted(style) ?? "—"
        let modified = project.modified == .distantPast ? "—" : project.modified.formatted(style)
        return "创建于 \(created)\n最近编辑 \(modified)"
    }

    private static func relative(_ date: Date?) -> String {
        guard let date else { return "—" }
        let elapsed = Date().timeIntervalSince(date)
        if elapsed < 60 { return "刚刚编辑" }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    private static func timecode(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        let hours = total / 3600, minutes = (total % 3600) / 60, secs = total % 60
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, secs) : String(format: "%02d:%02d", minutes, secs)
    }

    private func load() async {
        thumbnail = nil
        let url = project.url
        let loaded: ProjectSummary? = await Task.detached(priority: .utility) {
            guard let document = try? ProjectDocument.load(url) else { return nil }
            let placed = Timeline.positioned(document.clips)
            let duration = placed.map { ($0.position ?? 0) + $0.length }.max() ?? 0
            let cover = placed.filter { $0.track > 0 }.min { ($0.position ?? 0) < ($1.position ?? 0) }
                ?? document.media?.first(where: { $0.track > 0 })
            return ProjectSummary(
                canvas: document.effectiveCanvas,
                duration: duration,
                clipCount: document.clips.count,
                sequenceCount: document.sequenceSummaries.count,
                thumbnailURL: cover?.url,
                thumbnailTime: cover?.start ?? 0
            )
        }.value
        guard !Task.isCancelled else { return }
        summary = loaded
        guard let source = loaded?.thumbnailURL, FileManager.default.isReadableFile(atPath: source.path) else { return }
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: source))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 640, height: 640)
        let time = CMTime(seconds: (loaded?.thumbnailTime ?? 0) + 0.1, preferredTimescale: 600)
        if let frame = try? await generator.image(at: time), !Task.isCancelled { thumbnail = frame.image }
    }
}
