import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EditorInspector: View {
    var clip: Clip?
    var transitionClip: Clip? = nil
    var caption: Caption?
    var allCaptions: [Caption] = []
    var captionStyle: CaptionStyle = .standard
    var scopeData: VideoScopeData? = nil
    var showScopes: Bool = false
    var toggleScopes: (() -> Void)? = nil
    var selectionCount: Int
    var lanes: [Int]
    var locked: Bool
    var saveClip: (Clip) -> Void
    var applyTransitionToTrack: ((VideoTransitionPreset, Double) -> Void)? = nil
    var clearTransitionSelection: (() -> Void)? = nil
    var saveCaption: (Caption) -> Void
    var saveAllCaptions: ([Caption]) -> Void = { _ in }
    var selectCaption: (Caption.ID) -> Void = { _ in }
    var addCaption: () -> Void = {}
    var saveCaptionStyle: (CaptionStyle) -> Void = { _ in }
    var removeCaption: (Caption.ID) -> Void
    var close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("检查器", systemImage: "slider.horizontal.3").font(.subheadline.weight(.semibold))
                Spacer()
                if let toggleScopes {
                    Button {
                        toggleScopes()
                    } label: {
                        Image(systemName: "chart.bar.xaxis")
                            .foregroundStyle(showScopes ? StudioPalette.accent : .secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(showScopes ? "隐藏色彩示波器" : "显示实时色彩示波器（直方图 / RGB / 矢量）")
                }
                Button("收起", systemImage: "sidebar.right", action: close)
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
            }.padding(10)
            Divider().overlay(StudioPalette.border)
            if showScopes {
                VideoScopesView(data: scopeData)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                Divider().overlay(StudioPalette.border)
            }
            if let trClip = transitionClip, trClip.transitionIn != nil, trClip.transitionIn != VideoTransitionPreset.none {
                TransitionInspector(
                    value: trClip,
                    locked: locked,
                    commit: saveClip,
                    applyAllOnTrack: applyTransitionToTrack,
                    backToClip: clearTransitionSelection
                ).id(trClip.id)
            } else if let caption {
                CaptionInspector(
                    value: caption,
                    allCaptions: allCaptions,
                    style: captionStyle,
                    selectCaption: selectCaption,
                    addCaption: addCaption,
                    commit: saveCaption,
                    commitAll: saveAllCaptions,
                    commitStyle: saveCaptionStyle,
                    remove: removeCaption
                )
            } else if let clip, selectionCount == 1 {
                ClipInspector(value: clip, lanes: lanes, locked: locked, commit: saveClip).id(clip.id)
            } else if !allCaptions.isEmpty && selectionCount == 0 {
                CaptionInspector(
                    value: allCaptions.first,
                    allCaptions: allCaptions,
                    style: captionStyle,
                    selectCaption: selectCaption,
                    addCaption: addCaption,
                    commit: saveCaption,
                    commitAll: saveAllCaptions,
                    commitStyle: saveCaptionStyle,
                    remove: removeCaption
                )
            } else {
                ContentUnavailableView(selectionCount > 1 ? "已多选 \(selectionCount) 个片段" : "选中片段或字幕调整属性",
                                       systemImage: selectionCount > 1 ? "square.stack" : "slider.horizontal.3")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(StudioPalette.panel)
    }
}

// MARK: - ChatCut-Style Screenplay, Storyboard & Analysis Workspace Pane

struct ScreenplayLibraryPane: View {
    var docs: [ProjectWritingDoc]
    var saveDoc: (ProjectWritingDoc) -> Void
    var deleteDoc: (ProjectWritingDoc.ID) -> Void
    var mentionInAgent: (ProjectWritingDoc) -> Void

    @State private var selectedID: ProjectWritingDoc.ID?
    @State private var search = ""
    @State private var previewMode = false
    @State private var draftTitle = ""
    @State private var draftKind: ProjectWritingDoc.Kind = .screenplay
    @State private var draftContent = ""

    private var filteredDocs: [ProjectWritingDoc] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let sorted = docs.sorted { $0.updatedAt > $1.updatedAt }
        guard !q.isEmpty else { return sorted }
        return sorted.filter { $0.title.localizedStandardContains(q) || $0.content.localizedStandardContains(q) }
    }

    private var activeDoc: ProjectWritingDoc? {
        if let selectedID, let found = docs.first(where: { $0.id == selectedID }) { return found }
        return filteredDocs.first
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "magnifyingglass").font(.caption2).foregroundStyle(.secondary)
                    TextField("搜索剧本或分析…", text: $search).textFieldStyle(.plain).font(.caption)
                }
                .padding(.horizontal, 7).padding(.vertical, 4)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))

                Menu {
                    ForEach(ProjectWritingDoc.Kind.allCases) { kind in
                        Button("新建\(kind.label)", systemImage: kind.icon) {
                            createDoc(kind: kind)
                        }
                    }
                } label: {
                    Label("新建", systemImage: "plus")
                }
                .menuStyle(.borderedButton)
                .tint(StudioPalette.accent)
                .controlSize(.small)
                .fixedSize()
            }
            .padding(8)

            Divider().overlay(StudioPalette.border)

            if docs.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "doc.richtext")
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(.secondary)
                    Text("剧本、分镜与拉片分析工作区")
                        .font(.callout.weight(.semibold))
                    Text("在这里管理你的剧本、分镜表与视频诊断笔记；也可以直接在左侧 AI 对话中让助手为你撰写并自动保存到这里。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 6) {
                        Button("新建剧本") { createDoc(kind: .screenplay) }
                            .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                        Button("新建分镜") { createDoc(kind: .storyboard) }
                            .buttonStyle(.bordered)
                        Button("拉片笔记") { createDoc(kind: .note) }
                            .buttonStyle(.bordered)
                    }
                    .controlSize(.small)
                }
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // Horizontal document selector strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(filteredDocs) { doc in
                            let selected = activeDoc?.id == doc.id
                            Button {
                                loadDraft(from: doc)
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: doc.kind.icon).font(.system(size: 10))
                                    Text(doc.title).font(.caption2.weight(selected ? .semibold : .regular)).lineLimit(1)
                                }
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(selected ? StudioPalette.accent.opacity(0.18) : StudioPalette.elevated,
                                            in: RoundedRectangle(cornerRadius: 6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .strokeBorder(selected ? StudioPalette.accent : StudioPalette.border, lineWidth: selected ? 1.2 : 1)
                                )
                                .foregroundStyle(selected ? .primary : .secondary)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button("@ 引用到 AI 助手", systemImage: "at") { mentionInAgent(doc) }
                                Button("导出 Markdown…", systemImage: "square.and.arrow.up") { exportMarkdown(doc) }
                                Button("导出 PDF…", systemImage: "doc.fill") { exportPDF(doc) }
                                Divider()
                                Button("删除文档", role: .destructive) {
                                    deleteDoc(doc.id)
                                    if selectedID == doc.id { selectedID = nil }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 8).padding(.vertical, 6)
                }

                Divider().overlay(StudioPalette.border)

                if let current = activeDoc {
                    VStack(spacing: 0) {
                        HStack(spacing: 6) {
                            TextField("文档标题", text: $draftTitle)
                                .textFieldStyle(.plain)
                                .font(.callout.weight(.semibold))
                                .onChange(of: draftTitle) { _, _ in commitDraft(for: current) }

                            Picker("", selection: $draftKind) {
                                ForEach(ProjectWritingDoc.Kind.allCases) { k in Text(k.label).tag(k) }
                            }
                            .labelsHidden()
                            .controlSize(.mini)
                            .fixedSize()
                            .onChange(of: draftKind) { _, _ in commitDraft(for: current) }
                        }
                        .padding(.horizontal, 8).padding(.vertical, 6)

                        HStack(spacing: 6) {
                            Picker("", selection: $previewMode) {
                                Text("编辑").tag(false)
                                Text("预览").tag(true)
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .controlSize(.mini)
                            .frame(width: 96)

                            Spacer()

                            Button {
                                mentionInAgent(current)
                            } label: {
                                Label("引用到 AI", systemImage: "at").font(.caption2)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)

                            Menu {
                                Button("导出 Markdown (.md)…", systemImage: "doc.plaintext") { exportMarkdown(current) }
                                Button("导出 PDF (.pdf)…", systemImage: "doc.richtext") { exportPDF(current) }
                                Divider()
                                Button("删除当前文档", role: .destructive) {
                                    deleteDoc(current.id)
                                    selectedID = nil
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                            }
                            .menuStyle(.borderlessButton)
                            .fixedSize()
                        }
                        .padding(.horizontal, 8).padding(.bottom, 6)

                        Divider().overlay(StudioPalette.border)

                        if previewMode {
                            ScrollView {
                                Text(LocalizedStringKey(draftContent))
                                    .font(.callout)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                            }
                        } else {
                            TextEditor(text: $draftContent)
                                .font(.system(size: 12.5, design: .monospaced))
                                .scrollContentBackground(.hidden)
                                .padding(6)
                                .background(StudioPalette.canvas.opacity(0.6))
                                .onChange(of: draftContent) { _, _ in commitDraft(for: current) }
                        }
                    }
                    .onAppear { loadDraft(from: current) }
                    .onChange(of: current.id) { _, _ in loadDraft(from: current) }
                    .onChange(of: current.content) { _, next in
                        if draftContent != next { draftContent = next }
                    }
                }
            }
        }
        .background(StudioPalette.panel)
    }

    private func createDoc(kind: ProjectWritingDoc.Kind) {
        let count = docs.filter { $0.kind == kind }.count + 1
        let doc = ProjectWritingDoc(
            title: "\(kind.label) \(count)",
            kind: kind,
            content: kind.defaultTemplate,
            updatedAt: Date()
        )
        saveDoc(doc)
        loadDraft(from: doc)
    }

    private func loadDraft(from doc: ProjectWritingDoc) {
        selectedID = doc.id
        draftTitle = doc.title
        draftKind = doc.kind
        draftContent = doc.content
    }

    private func commitDraft(for doc: ProjectWritingDoc) {
        let cleanTitle = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        if cleanTitle == doc.title && draftKind == doc.kind && draftContent == doc.content { return }
        var updated = doc
        updated.title = String(cleanTitle.prefix(120))
        updated.kind = draftKind
        updated.content = draftContent
        updated.updatedAt = Date()
        saveDoc(updated)
    }

    private func exportMarkdown(_ doc: ProjectWritingDoc) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.nameFieldStringValue = "\(doc.title).md"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? doc.content.write(to: url, atomically: true, encoding: .utf8)
    }

    private func exportPDF(_ doc: ProjectWritingDoc) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.nameFieldStringValue = "\(doc.title).pdf"
        guard panel.runModal() == .OK, let url = panel.url else { return }

        let pageWidth: CGFloat = 540
        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: pageWidth, height: 760))
        textView.backgroundColor = .white
        textView.textContainerInset = NSSize(width: 28, height: 28)
        let titleAttr: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 18, weight: .bold),
            .foregroundColor: NSColor.black
        ]
        let bodyAttr: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12),
            .foregroundColor: NSColor.darkGray
        ]
        let combined = NSMutableAttributedString(string: "\(doc.title)\n\n", attributes: titleAttr)
        combined.append(NSAttributedString(string: doc.content, attributes: bodyAttr))
        textView.textStorage?.setAttributedString(combined)
        textView.layoutManager?.ensureLayout(for: textView.textContainer!)
        let used = textView.layoutManager?.usedRect(for: textView.textContainer!) ?? NSRect(x: 0, y: 0, width: pageWidth, height: 760)
        textView.frame = NSRect(x: 0, y: 0, width: pageWidth, height: max(760, used.height + 64))
        let pdfData = textView.dataWithPDF(inside: textView.bounds)
        try? pdfData.write(to: url, options: .atomic)
    }
}

private struct TransitionInspector: View {
    let value: Clip
    let locked: Bool
    let commit: (Clip) -> Void
    var applyAllOnTrack: ((VideoTransitionPreset, Double) -> Void)?
    var backToClip: (() -> Void)?

    @State private var preset: VideoTransitionPreset
    @State private var duration: Double

    init(value: Clip, locked: Bool, commit: @escaping (Clip) -> Void,
         applyAllOnTrack: ((VideoTransitionPreset, Double) -> Void)? = nil,
         backToClip: (() -> Void)? = nil) {
        self.value = value
        self.locked = locked
        self.commit = commit
        self.applyAllOnTrack = applyAllOnTrack
        self.backToClip = backToClip
        _preset = State(initialValue: value.transitionIn ?? .crossDissolve)
        _duration = State(initialValue: value.transitionDuration ?? 0.5)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "rectangle.on.rectangle.angled")
                        .foregroundStyle(StudioPalette.accent)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("转场检查器").font(.caption.weight(.semibold))
                        Text(value.name).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer()
                    if let backToClip {
                        Button("返回片段") { backToClip() }
                            .buttonStyle(.bordered).controlSize(.mini)
                    }
                }
                Divider().overlay(StudioPalette.border)

                GroupBox("转场时长") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("时长").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Text(String(format: "%.2f 秒", duration))
                                .font(.caption.monospacedDigit()).foregroundStyle(StudioPalette.accent)
                        }
                        Slider(value: $duration, in: 0.1...2.5, step: 0.05) { editing in
                            if !editing { save() }
                        }
                        HStack(spacing: 6) {
                            ForEach([0.3, 0.5, 0.8, 1.2], id: \.self) { sec in
                                Button(String(format: "%.1fs", sec)) {
                                    duration = sec
                                    save()
                                }
                                .buttonStyle(.bordered).controlSize(.mini)
                                .tint(abs(duration - sec) < 0.02 ? StudioPalette.accent : .secondary)
                            }
                        }
                    }.padding(4)
                }.disabled(locked)

                GroupBox("转场类型") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                        ForEach(VideoTransitionPreset.allCases.filter { $0 != .none }) { item in
                            let selected = preset == item
                            Button {
                                preset = item
                                save()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "wand.and.rays").font(.caption2)
                                    Text(item.label).font(.caption2.weight(selected ? .semibold : .regular)).lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 8).padding(.vertical, 6)
                                .background(selected ? StudioPalette.accent.opacity(0.2) : StudioPalette.elevated,
                                            in: RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6)
                                    .strokeBorder(selected ? StudioPalette.accent : StudioPalette.border, lineWidth: selected ? 1.4 : 0.7))
                            }
                            .buttonStyle(.plain)
                        }
                    }.padding(4)
                }.disabled(locked)

                if let applyAllOnTrack {
                    Button {
                        applyAllOnTrack(preset, duration)
                    } label: {
                        Label("应用到当前轨道所有切点", systemImage: "square.stack.3d.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered).controlSize(.small)
                    .disabled(locked)
                }

                Button(role: .destructive) {
                    var updated = value
                    updated.transitionIn = nil
                    updated.transitionDuration = nil
                    commit(updated)
                    backToClip?()
                } label: {
                    Label("移除此转场（⌫）", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).controlSize(.small)
                .disabled(locked)
            }
            .padding(10)
        }
    }

    private func save() {
        var updated = value
        updated.transitionIn = preset == .none ? nil : preset
        updated.transitionDuration = preset == .none ? nil : duration
        commit(updated)
    }
}

private struct ClipInspector: View {
    private enum InspectorTab: String, CaseIterable {
        case video = "视频"
        case audio = "音频"
        case color = "颜色"
        case beauty = "美颜"
        case effects = "效果"
        case file = "文件"
    }

    let value: Clip
    let lanes: [Int]
    let locked: Bool
    let commit: (Clip) -> Void
    @State private var edit: Clip
    @State private var activeTab: InspectorTab

    init(value: Clip, lanes: [Int], locked: Bool, commit: @escaping (Clip) -> Void) {
        self.value = value
        self.lanes = lanes
        self.locked = locked
        self.commit = commit
        _edit = State(initialValue: value)
        _activeTab = State(initialValue: value.track > 0 ? .video : .audio)
    }

    private var availableTabs: [InspectorTab] {
        value.track > 0 ? [.video, .audio, .color, .beauty, .effects, .file] : [.audio, .file]
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(StudioPalette.elevated)
                        .frame(width: 34, height: 26)
                        .overlay {
                            Image(systemName: value.track > 0 ? "film" : "waveform")
                                .font(.caption)
                                .foregroundStyle(value.track > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack)
                        }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(value.name).font(.caption.weight(.semibold)).lineLimit(1)
                        Text(String(format: "%@ · %.1fs", value.track > 0 ? "视频 V\(value.track)" : "音频 A\(-value.track)", value.length))
                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                if locked {
                    Label("所属轨道已锁定", systemImage: "lock.fill")
                        .font(.caption2).foregroundStyle(.orange)
                }
                HStack(spacing: 4) {
                    ForEach(availableTabs, id: \.self) { t in
                        let selected = activeTab == t
                        Button(t.rawValue) { activeTab = t }
                            .buttonStyle(.plain)
                            .font(.caption.weight(selected ? .semibold : .regular))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(selected ? StudioPalette.elevated : .clear, in: RoundedRectangle(cornerRadius: 5))
                            .foregroundStyle(selected ? .primary : .secondary)
                    }
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 8)

            Divider().overlay(StudioPalette.border)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if activeTab == .video || (value.track < 0 && activeTab == .audio) {
                        GroupBox("时间、轨道与倍速") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("源入点").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("入点", value: $edit.start, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("源出点").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("出点", value: $edit.end, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("轨道位置").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            TextField("位置", value: $edit.position, format: .number.precision(.fractionLength(0...2)))
                                .frame(width: 78).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Text("所属轨道").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Picker("轨道", selection: Binding(get: { edit.track }, set: { edit.lane = $0 })) {
                                ForEach(lanes.filter { ($0 > 0) == (value.track > 0) }, id: \.self) { lane in
                                    Text(lane > 0 ? "V\(lane)" : "A\(-lane)").tag(lane)
                                }
                            }.labelsHidden().frame(width: 86)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("播放速度").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.2gx", edit.effectiveSpeed))
                                    .font(.caption.monospacedDigit()).foregroundStyle(StudioPalette.accent)
                            }
                                HStack(spacing: 4) {
                                ForEach([0.5, 1.0, 1.25, 1.5, 2.0], id: \.self) { preset in
                                    Button(String(format: "%gx", preset)) {
                                        edit.speed = abs(preset - 1) < 0.001 ? nil : preset
                                        edit.speedCurve = nil
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(abs(edit.effectiveSpeed - preset) < 0.01 ? StudioPalette.accent : .secondary)
                                }
                            }.controlSize(.mini)
                            Divider().overlay(StudioPalette.border)
                            HStack {
                                Text("变速曲线").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Picker("变速曲线", selection: Binding(
                                    get: { edit.speedCurve ?? .none },
                                    set: { curve in
                                        edit.speedCurve = curve == .none ? nil : curve
                                        edit.speed = curve == .none ? nil : curve.effectiveSpeedMultiplier
                                    }
                                )) {
                                    ForEach(SpeedCurvePreset.allCases) { curve in
                                        Text(curve.label).tag(curve)
                                    }
                                }.labelsHidden().frame(width: 110)
                            }
                        }
                    }.padding(4)
                }.disabled(locked)
                }

                if value.track > 0 && activeTab == .color {
                    GroupBox("画面调色与构图") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("滤镜风格", selection: Binding(
                                get: { edit.colorFilter ?? ColorFilterPreset.none },
                                set: { edit.colorFilter = $0 == ColorFilterPreset.none ? nil : $0 }
                            )) {
                                ForEach(ColorFilterPreset.allCases) { preset in
                                    Text(preset.label).tag(preset)
                                }
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("3D LUT (.cube)").font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    if edit.lutURL != nil {
                                        Button("清除") {
                                            edit.lutURL = nil
                                            edit.lutIntensity = nil
                                        }
                                        .buttonStyle(.borderless)
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                    }
                                    Button(edit.lutURL == nil ? "载入 .cube…" : "更换…") {
                                        pickCubeLUT()
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }
                                if let lutURL = edit.lutURL {
                                    Text(lutURL.lastPathComponent)
                                        .font(.caption2)
                                        .foregroundStyle(StudioPalette.accent)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    sliderRow("LUT 强度", value: Binding(
                                        get: { edit.lutIntensity ?? 1.0 },
                                        set: { edit.lutIntensity = abs($0 - 1.0) < 0.01 ? nil : $0 }
                                    ), range: 0.0...1.0)
                                }
                            }
                            Toggle("竖屏同源高斯模糊背景", isOn: Binding(
                                get: { edit.verticalBlurFill == true },
                                set: { edit.verticalBlurFill = $0 ? true : nil }
                            )).font(.caption)

                            sliderRow("曝光 EV", value: Binding(
                                get: { edit.exposure ?? 0 },
                                set: { edit.exposure = abs($0) < 0.01 ? nil : $0 }
                            ), range: -1.5...1.5)
                            sliderRow("对比度", value: Binding(
                                get: { edit.contrast ?? 1 },
                                set: { edit.contrast = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.5...1.8)
                            sliderRow("饱和度", value: Binding(
                                get: { edit.saturation ?? 1 },
                                set: { edit.saturation = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.0...1.8)
                            sliderRow("色温（冷/暖）", value: Binding(
                                get: { edit.temperature ?? 0 },
                                set: { edit.temperature = abs($0) < 0.02 ? nil : $0 }
                            ), range: -1.0...1.0)
                            Divider().overlay(StudioPalette.border)
                            Text("三色轮（阴影 / 中间调 / 高光）").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            sliderRow("阴影 Lift", value: Binding(
                                get: { edit.shadowLift ?? 0 },
                                set: { edit.shadowLift = abs($0) < 0.01 ? nil : $0 }
                            ), range: -0.6...0.6)
                            sliderRow("中间调 Gamma", value: Binding(
                                get: { edit.midtoneGamma ?? 1 },
                                set: { edit.midtoneGamma = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.5...1.6)
                            sliderRow("高光 Gain", value: Binding(
                                get: { edit.highlightGain ?? 1 },
                                set: { edit.highlightGain = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.4...1.6)
                            Divider().overlay(StudioPalette.border)
                            sliderRow("不透明度", value: Binding(
                                get: { edit.opacity ?? 1 },
                                set: { edit.opacity = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("起始缩放", value: Binding(
                                get: { edit.zoom ?? 1 },
                                set: { edit.zoom = abs($0 - 1) < 0.01 ? nil : $0 }
                            ), range: 0.3...3.5)
                            sliderRow("结束缩放", value: Binding(
                                get: { edit.zoomEnd ?? edit.zoom ?? 1 },
                                set: { edit.zoomEnd = abs($0 - (edit.zoom ?? 1)) < 0.01 ? nil : $0 }
                            ), range: 0.3...3.5)
                        }.padding(4)
                    }.disabled(locked)
                }

                if value.track > 0 && activeTab == .video {
                    GroupBox("转场、画面变换与蒙版") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("入场转场", selection: Binding(
                                get: { edit.transitionIn ?? VideoTransitionPreset.none },
                                set: { edit.transitionIn = $0 == VideoTransitionPreset.none ? nil : $0 }
                            )) {
                                ForEach(VideoTransitionPreset.allCases) { tr in
                                    Text(tr.label).tag(tr)
                                }
                            }
                            if let tr = edit.transitionIn, tr != VideoTransitionPreset.none {
                                sliderRow("转场时长(s)", value: Binding(
                                    get: { edit.transitionDuration ?? 0.5 },
                                    set: { edit.transitionDuration = abs($0 - 0.5) < 0.02 ? nil : $0 }
                                ), range: 0.1...2.5)
                            }
                            Picker("几何蒙版", selection: Binding(
                                get: { edit.maskShape ?? MaskShape.none },
                                set: { edit.maskShape = $0 == MaskShape.none ? nil : $0 }
                            )) {
                                ForEach(MaskShape.allCases) { shape in
                                    Text(shape.label).tag(shape)
                                }
                            }
                            sliderRow("水平偏移 X", value: Binding(
                                get: { edit.offsetX ?? 0 },
                                set: { edit.offsetX = abs($0) < 0.01 ? nil : $0 }
                            ), range: -0.8...0.8)
                            sliderRow("垂直偏移 Y", value: Binding(
                                get: { edit.offsetY ?? 0 },
                                set: { edit.offsetY = abs($0) < 0.01 ? nil : $0 }
                            ), range: -0.8...0.8)
                            sliderRow("画面旋转 (°)", value: Binding(
                                get: { edit.rotation ?? 0 },
                                set: { edit.rotation = abs($0) < 0.5 ? nil : $0 }
                            ), range: -180.0...180.0)
                            HStack(spacing: 12) {
                                Toggle("水平镜像", isOn: Binding(
                                    get: { edit.flipHorizontal == true },
                                    set: { edit.flipHorizontal = $0 ? true : nil }
                                )).font(.caption)
                                Toggle("垂直翻转", isOn: Binding(
                                    get: { edit.flipVertical == true },
                                    set: { edit.flipVertical = $0 ? true : nil }
                                )).font(.caption)
                            }
                            Divider()
                            Text("画面四边裁剪 (Crop)").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            sliderRow("上边裁剪", value: Binding(
                                get: { edit.cropTop ?? 0 },
                                set: { edit.cropTop = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("下边裁剪", value: Binding(
                                get: { edit.cropBottom ?? 0 },
                                set: { edit.cropBottom = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("左边裁剪", value: Binding(
                                get: { edit.cropLeft ?? 0 },
                                set: { edit.cropLeft = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                            sliderRow("右边裁剪", value: Binding(
                                get: { edit.cropRight ?? 0 },
                                set: { edit.cropRight = $0 < 0.005 ? nil : $0 }
                            ), range: 0.0...0.45)
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("关键帧动画（平滑插值）") {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Button("记录起点帧") {
                                    addKeyframe(at: 0)
                                }
                                Button("记录中点帧") {
                                    addKeyframe(at: max(0.05, edit.length / 2))
                                }
                                Button("记录终点帧") {
                                    addKeyframe(at: max(0.1, edit.length))
                                }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            if let kfs = edit.keyframes, !kfs.isEmpty {
                                ForEach(kfs.sorted { $0.time < $1.time }) { kf in
                                    HStack {
                                        Text(String(format: "%.2fs · 缩放%.2fx · 偏(%.2f,%.2f)",
                                                    kf.time, kf.zoom ?? 1, kf.offsetX ?? 0, kf.offsetY ?? 0))
                                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                                        Spacer()
                                        Button {
                                            var list = edit.keyframes ?? []
                                            list.removeAll { $0.id == kf.id }
                                            edit.keyframes = list.isEmpty ? nil : list
                                        } label: {
                                            Image(systemName: "xmark.circle").font(.caption2)
                                        }.buttonStyle(.borderless)
                                    }
                                }
                                Button("清空所有关键帧") { edit.keyframes = nil }
                                    .buttonStyle(.borderless).font(.caption2).foregroundStyle(.orange)
                            } else {
                                Text("调整上方缩放/偏移/旋转/透明度后点击记录关键帧，自动三次平滑插值。")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }.padding(4)
                    }.disabled(locked)
                }

                if value.track > 0 && activeTab == .beauty {
                    GroupBox("人像美颜与肤质优化") {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                Button("自然清透") {
                                    edit.beautySmooth = 0.35
                                    edit.beautyBrighten = 0.18
                                    edit.beautyRosy = 0.12
                                    edit.sharpen = 0.18
                                }
                                Button("精致口播") {
                                    edit.beautySmooth = 0.55
                                    edit.beautyBrighten = 0.28
                                    edit.beautyRosy = 0.22
                                    edit.sharpen = 0.25
                                }
                                Button("还原") {
                                    edit.beautySmooth = nil
                                    edit.beautyBrighten = nil
                                    edit.beautyRosy = nil
                                }
                            }
                            .buttonStyle(.bordered).controlSize(.mini)

                            sliderRow("磨皮柔肤", value: Binding(
                                get: { edit.beautySmooth ?? 0 },
                                set: { edit.beautySmooth = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("提亮美白", value: Binding(
                                get: { edit.beautyBrighten ?? 0 },
                                set: { edit.beautyBrighten = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("气色红润", value: Binding(
                                get: { edit.beautyRosy ?? 0 },
                                set: { edit.beautyRosy = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("五官清晰锐化", value: Binding(
                                get: { edit.sharpen ?? 0 },
                                set: { edit.sharpen = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.5)
                        }.padding(4)
                    }.disabled(locked)
                }

                if value.track > 0 && activeTab == .effects {
                    GroupBox("像素视觉特效") {
                        VStack(alignment: .leading, spacing: 8) {
                            Button("移除全部视频特效", systemImage: "trash") {
                                var updated = value
                                updated.clearVisualEffects()
                                edit = updated
                                commit(updated)
                            }
                            sliderRow("暗角 Vignette", value: Binding(
                                get: { edit.vignette ?? 0 },
                                set: { edit.vignette = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...2.0)
                            sliderRow("高斯模糊", value: Binding(
                                get: { edit.blurRadius ?? 0 },
                                set: { edit.blurRadius = $0 < 0.2 ? nil : $0 }
                            ), range: 0.0...24.0)
                            sliderRow("清晰锐化", value: Binding(
                                get: { edit.sharpen ?? 0 },
                                set: { edit.sharpen = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.8)
                            sliderRow("胶片颗粒", value: Binding(
                                get: { edit.filmGrain ?? 0 },
                                set: { edit.filmGrain = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("色差故障 Glitch", value: Binding(
                                get: { edit.glitchSplit ?? 0 },
                                set: { edit.glitchSplit = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            Divider().overlay(StudioPalette.border)
                            sliderRow("相机抖动 Shake", value: Binding(
                                get: { edit.cameraShake ?? 0 },
                                set: { edit.cameraShake = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("像素马赛克 Mosaic", value: Binding(
                                get: { edit.localMosaic ?? 0 },
                                set: { edit.localMosaic = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("舞台聚光灯 Spotlight", value: Binding(
                                get: { edit.stageSpotlight ?? 0 },
                                set: { edit.stageSpotlight = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("复古电视 CRT", value: Binding(
                                get: { edit.retroCRT ?? 0 },
                                set: { edit.retroCRT = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("移轴景深 Tilt-Shift", value: Binding(
                                get: { edit.tiltShift ?? 0 },
                                set: { edit.tiltShift = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                            sliderRow("中心放大镜 Magnify", value: Binding(
                                get: { edit.magnify ?? 0 },
                                set: { edit.magnify = $0 < 0.02 ? nil : $0 }
                            ), range: 0.0...1.0)
                        }.padding(4)
                    }.disabled(locked)

                    GroupBox("智能抠像与去背景") {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("抠像模式", selection: Binding(
                                get: { edit.keying?.mode ?? .none },
                                set: { mode in
                                    if mode == .none {
                                        edit.keying = nil
                                    } else {
                                        var next = edit.keying ?? KeyingSettings()
                                        next.mode = mode
                                        edit.keying = next
                                    }
                                }
                            )) {
                                ForEach(KeyingSettings.Mode.allCases) { mode in
                                    Text(mode.label).tag(mode)
                                }
                            }
                            if let key = edit.keying, key.isActive {
                                if key.mode == .greenScreen || key.mode == .blueScreen {
                                    sliderRow("色度容差", value: Binding(
                                        get: { edit.keying?.sensitivity ?? 0.42 },
                                        set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.sensitivity = $0; edit.keying = k }
                                    ), range: 0.10...0.85)
                                    sliderRow("溢色抑制", value: Binding(
                                        get: { edit.keying?.spillSuppression ?? 0.65 },
                                        set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.spillSuppression = $0; edit.keying = k }
                                    ), range: 0.0...1.0)
                                }
                                sliderRow("边缘羽化", value: Binding(
                                    get: { edit.keying?.smoothness ?? 0.12 },
                                    set: { var k = edit.keying ?? KeyingSettings(mode: key.mode); k.smoothness = $0; edit.keying = k }
                                ), range: 0.0...0.5)
                                Text("提示：将本片段置于 V2 及以上轨道、背景素材置于 V1 即可实时合成替换背景，ProRes 4444 支持带 Alpha 透明导出。")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }.padding(4)
                    }.disabled(locked)
                }

                if activeTab == .audio {
                    GroupBox("音频、人声降噪与专业音效") {
                    VStack(alignment: .leading, spacing: 8) {
                        sliderRow("音量", value: Binding(
                            get: { edit.volume ?? 1 },
                            set: { edit.volume = $0 }
                        ), range: 0...1)
                        HStack {
                            Text("淡入(s)").font(.caption).foregroundStyle(.secondary)
                            TextField("0", value: $edit.fadeIn, format: .number.precision(.fractionLength(0...2)))
                                .textFieldStyle(.roundedBorder)
                            Text("淡出(s)").font(.caption).foregroundStyle(.secondary)
                            TextField("0", value: $edit.fadeOut, format: .number.precision(.fractionLength(0...2)))
                                .textFieldStyle(.roundedBorder)
                        }
                        if value.hasAudio != false {
                            Divider()
                            Toggle("AI 人声隔离 / 降噪去混响", isOn: Binding(
                                get: { edit.audioEffects?.voiceIsolation == true },
                                set: { enabled in
                                    var fx = edit.audioEffects ?? AudioEffectSettings()
                                    fx.voiceIsolation = enabled
                                    edit.audioEffects = fx.isActive ? fx : nil
                                }
                            )).font(.caption)
                            if edit.audioEffects?.voiceIsolation == true {
                                sliderRow("降噪强度", value: Binding(
                                    get: { edit.audioEffects?.voiceIsolationStrength ?? 0.8 },
                                    set: { var fx = edit.audioEffects ?? AudioEffectSettings(voiceIsolation: true); fx.voiceIsolationStrength = $0; edit.audioEffects = fx }
                                ), range: 0.1...1.0)
                            }
                            sliderRow("低频 EQ (120Hz dB)", value: Binding(
                                get: { edit.audioEffects?.eqLowDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqLowDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("中频 EQ (1.2kHz dB)", value: Binding(
                                get: { edit.audioEffects?.eqMidDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqMidDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("高频 EQ (8kHz dB)", value: Binding(
                                get: { edit.audioEffects?.eqHighDB ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.eqHighDB = abs($0) < 0.2 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: -12.0...12.0)
                            sliderRow("动态压缩 (Compressor)", value: Binding(
                                get: { edit.audioEffects?.compressorAmount ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.compressorAmount = $0 < 0.02 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            sliderRow("空间混响 (Reverb)", value: Binding(
                                get: { edit.audioEffects?.reverbWet ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.reverbWet = $0 < 0.02 ? 0 : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            sliderRow("回声延迟 (Delay)", value: Binding(
                                get: { edit.audioEffects?.effectiveDelayWet ?? 0 },
                                set: { var fx = edit.audioEffects ?? AudioEffectSettings(); fx.delayWet = $0 < 0.02 ? nil : $0; edit.audioEffects = fx.isActive ? fx : nil }
                            ), range: 0.0...1.0)
                            Divider().overlay(StudioPalette.border)
                            sliderRow("声像平衡（左/右）", value: Binding(
                                get: { edit.audioEffects?.effectivePan ?? 0 },
                                set: { v in
                                    var fx = edit.audioEffects ?? AudioEffectSettings()
                                    fx.pan = abs(v) < 0.02 ? nil : v
                                    edit.audioEffects = fx.isActive ? fx : nil
                                }
                            ), range: -1.0...1.0)
                            HStack {
                                Toggle("高通滤波去底噪", isOn: Binding(
                                    get: { (edit.audioEffects?.effectiveHighPassHz ?? 0) >= 20 },
                                    set: { on in
                                        var fx = edit.audioEffects ?? AudioEffectSettings()
                                        fx.highPassHz = on ? 80 : nil
                                        edit.audioEffects = fx.isActive ? fx : nil
                                    }
                                )).font(.caption)
                                Spacer()
                                if (edit.audioEffects?.effectiveHighPassHz ?? 0) >= 20 {
                                    Text("\(Int(edit.audioEffects?.effectiveHighPassHz ?? 80)) Hz")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(StudioPalette.accent)
                                }
                            }
                            if (edit.audioEffects?.effectiveHighPassHz ?? 0) >= 20 {
                                Slider(value: Binding(
                                    get: { edit.audioEffects?.effectiveHighPassHz ?? 80 },
                                    set: { v in
                                        var fx = edit.audioEffects ?? AudioEffectSettings()
                                        fx.highPassHz = v
                                        edit.audioEffects = fx
                                    }
                                ), in: 40...320, step: 10)
                            }
                            Text("快捷音色预设").font(.caption2).foregroundStyle(.secondary)
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 4), GridItem(.flexible(), spacing: 4), GridItem(.flexible(), spacing: 4)], spacing: 4) {
                                ForEach(AudioEffectSettings.Preset.allCases) { preset in
                                    Button(preset.label) {
                                        edit.audioEffects = preset.settings
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            if edit.audioEffects?.isActive == true {
                                Button("重置所有音频效果") {
                                    edit.audioEffects = nil
                                    edit.processedAudioURL = nil
                                }
                                .buttonStyle(.borderless)
                                .font(.caption2)
                                .foregroundStyle(.orange)
                            }
                        }
                    }.padding(4)
                }.disabled(locked)
                }

                if activeTab == .file {
                    GroupBox("媒体文件信息") {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("文件名").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(value.url.lastPathComponent).font(.caption).lineLimit(1).truncationMode(.middle)
                            }
                            HStack {
                                Text("源时长").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.2f 秒", value.duration)).font(.caption.monospacedDigit())
                            }
                            HStack {
                                Text("当前片段时长").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.2f 秒", value.length)).font(.caption.monospacedDigit())
                            }
                            Divider().overlay(StudioPalette.border)
                            Text(value.url.path)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                                .lineLimit(3)
                            Button("在 Finder 中显示", systemImage: "folder") {
                                NSWorkspace.shared.activateFileViewerSelecting([value.originalURL ?? value.url])
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                        }.padding(4)
                    }
                }

                if !edit.isValid {
                    Text("参数超出有效范围，请检查入出点与属性值。").font(.caption).foregroundStyle(.red)
                }
                HStack {
                    Button("还原") { edit = value }.disabled(edit == value)
                    Spacer()
                    Button("应用修改") { commit(edit) }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .disabled(locked || edit == value || !edit.isValid)
                }
                .controlSize(.small)
            }.padding(10)
        }
        }
        .controlSize(.small)
        .onChange(of: value) { _, next in edit = next }
    }

    private func sliderRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }

    private func addKeyframe(at elapsed: Double) {
        let kf = ClipKeyframe(
            time: (elapsed * 100).rounded() / 100,
            opacity: edit.opacity,
            zoom: edit.zoom ?? 1.0,
            offsetX: edit.offsetX ?? 0.0,
            offsetY: edit.offsetY ?? 0.0,
            rotation: edit.rotation ?? 0.0
        )
        var list = edit.keyframes ?? []
        list.removeAll { abs($0.time - kf.time) < 0.05 }
        list.append(kf)
        list.sort { $0.time < $1.time }
        edit.keyframes = list
    }

    private func pickCubeLUT() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [UTType(filenameExtension: "cube") ?? .data]
        panel.message = "选择标准 Adobe / DaVinci .cube 3D LUT 文件"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard (try? CubeLUT.parse(url: url)) != nil else {
            let alert = NSAlert()
            alert.messageText = "无法解析该 .cube LUT 文件"
            alert.informativeText = "请确认文件为标准的 3D LUT (.cube) 格式（包含 LUT_3D_SIZE）。"
            alert.runModal()
            return
        }
        edit.lutURL = url
        if edit.lutIntensity == nil { edit.lutIntensity = 1.0 }
    }
}

struct VideoScopesView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case histogram = "直方图"
        case parade = "RGB 分量"
        case vectorscope = "矢量示波器"
        var id: String { rawValue }
    }

    let data: VideoScopeData?
    @State private var mode: Mode = .histogram

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("色彩示波器", systemImage: "chart.bar.xaxis")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.mini)
                .frame(width: 175)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.82))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

                if let data {
                    switch mode {
                    case .histogram:
                        histogramCanvas(data)
                    case .parade:
                        paradeCanvas(data)
                    case .vectorscope:
                        vectorscopeCanvas(data)
                    }
                } else {
                    Text("移动播放头或导入视频以分析画面色彩")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 118)
        }
    }

    private func histogramCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let bins = data.lumaHistogram.count
            guard bins > 1 else { return }
            // Grid lines
            for frac in [0.25, 0.5, 0.75] {
                var p = Path()
                p.move(to: CGPoint(x: size.width * frac, y: 0))
                p.addLine(to: CGPoint(x: size.width * frac, y: size.height))
                ctx.stroke(p, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
            }
            func drawCurve(_ values: [Float], color: Color, fill: Bool) {
                var path = Path()
                let stepX = size.width / CGFloat(bins - 1)
                path.move(to: CGPoint(x: 0, y: size.height))
                for i in 0..<bins {
                    let x = CGFloat(i) * stepX
                    let y = size.height * (1.0 - CGFloat(min(1, max(0, values[i]))))
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.closeSubpath()
                if fill {
                    ctx.fill(path, with: .color(color.opacity(0.22)))
                }
                ctx.stroke(path, with: .color(color.opacity(0.85)), lineWidth: 1.0)
            }
            drawCurve(data.redHistogram, color: .red, fill: true)
            drawCurve(data.greenHistogram, color: .green, fill: true)
            drawCurve(data.blueHistogram, color: .blue, fill: true)
            drawCurve(data.lumaHistogram, color: .white, fill: false)
        }
        .padding(4)
    }

    private func paradeCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let cols = VideoScopeData.paradeCols
            let rows = VideoScopeData.paradeRows
            let sectionW = size.width / 3.0
            let channels: [([Float], Color, CGFloat)] = [
                (data.redParade, .red, 0),
                (data.greenParade, .green, sectionW),
                (data.blueParade, .blue, sectionW * 2)
            ]
            // IRE guide lines
            for frac in [0.25, 0.5, 0.75] {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: size.height * frac))
                p.addLine(to: CGPoint(x: size.width, y: size.height * frac))
                ctx.stroke(p, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
            }
            let cellW = sectionW / CGFloat(cols)
            let cellH = size.height / CGFloat(rows)
            for (grid, color, xOffset) in channels {
                for r in 0..<rows {
                    let y = size.height - CGFloat(r + 1) * cellH
                    for c in 0..<cols {
                        let v = grid[r * cols + c]
                        if v < 0.04 { continue }
                        let rect = CGRect(x: xOffset + CGFloat(c) * cellW, y: y, width: max(1, cellW), height: max(1, cellH))
                        ctx.fill(Path(rect), with: .color(color.opacity(Double(min(1, v * 1.15)))))
                    }
                }
            }
        }
        .padding(4)
    }

    private func vectorscopeCanvas(_ data: VideoScopeData) -> some View {
        Canvas { ctx, size in
            let side = min(size.width, size.height) - 8
            let originX = (size.width - side) / 2
            let originY = (size.height - side) / 2
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = side / 2

            // Graticule circles & crosshairs
            ctx.stroke(Path(ellipseIn: CGRect(x: originX, y: originY, width: side, height: side)),
                       with: .color(.white.opacity(0.18)), lineWidth: 0.75)
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - radius * 0.5, y: center.y - radius * 0.5, width: radius, height: radius)),
                       with: .color(.white.opacity(0.10)), lineWidth: 0.5)
            var cross = Path()
            cross.move(to: CGPoint(x: originX, y: center.y)); cross.addLine(to: CGPoint(x: originX + side, y: center.y))
            cross.move(to: CGPoint(x: center.x, y: originY)); cross.addLine(to: CGPoint(x: center.x, y: originY + side))
            ctx.stroke(cross, with: .color(.white.opacity(0.12)), lineWidth: 0.5)

            // Skin tone line (~123° in Cb/Cr space)
            var skin = Path()
            skin.move(to: center)
            skin.addLine(to: CGPoint(x: center.x - radius * 0.54, y: center.y - radius * 0.84))
            ctx.stroke(skin, with: .color(.orange.opacity(0.32)), style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))

            let n = VideoScopeData.vectorSize
            let cell = side / CGFloat(n)
            for vy in 0..<n {
                for vx in 0..<n {
                    let v = data.vectorscope[vy * n + vx]
                    if v < 0.04 { continue }
                    let rect = CGRect(x: originX + CGFloat(vx) * cell, y: originY + CGFloat(vy) * cell,
                                      width: max(1.2, cell), height: max(1.2, cell))
                    ctx.fill(Path(rect), with: .color(Color.cyan.opacity(Double(min(1, v * 1.25)))))
                }
            }
        }
        .padding(4)
    }
}

// MARK: - Interactive Preview Canvas Transform & Center Guides Overlay

struct CanvasTransformOverlay: View {
    let clip: Clip
    let locked: Bool
    let commit: (Clip) -> Void

    @State private var dragOffsetX: Double?
    @State private var dragOffsetY: Double?
    @State private var dragZoom: Double?
    @State private var dragRotation: Double?
    @State private var snapCenterX = false
    @State private var snapCenterY = false

    private var activeOffsetX: Double { dragOffsetX ?? (clip.offsetX ?? 0) }
    private var activeOffsetY: Double { dragOffsetY ?? (clip.offsetY ?? 0) }
    private var activeZoom: Double { dragZoom ?? (clip.zoom ?? 1.0) }
    private var activeRotation: Double { dragRotation ?? (clip.rotation ?? 0) }
    private var isDragging: Bool { dragOffsetX != nil || dragZoom != nil || dragRotation != nil }

    var body: some View {
        GeometryReader { geo in
            let baseW = geo.size.width * CGFloat(activeZoom)
            let baseH = geo.size.height * CGFloat(activeZoom)
            let centerX = geo.size.width * (0.5 + CGFloat(activeOffsetX))
            let centerY = geo.size.height * (0.5 - CGFloat(activeOffsetY))

            ZStack {
                if snapCenterX {
                    Rectangle()
                        .fill(Color.cyan.opacity(0.85))
                        .frame(width: 1, height: geo.size.height)
                        .position(x: geo.size.width * 0.5, y: geo.size.height * 0.5)
                        .allowsHitTesting(false)
                }
                if snapCenterY {
                    Rectangle()
                        .fill(Color.cyan.opacity(0.85))
                        .frame(width: geo.size.width, height: 1)
                        .position(x: geo.size.width * 0.5, y: geo.size.height * 0.5)
                        .allowsHitTesting(false)
                }

                ZStack {
                    Rectangle()
                        .fill(Color.clear)
                        .contentShape(Rectangle())
                        .overlay(
                            Rectangle()
                                .strokeBorder(StudioPalette.accent.opacity(isDragging ? 0.95 : 0.65), lineWidth: isDragging ? 1.6 : 1.1)
                        )
                        .onTapGesture(count: 2) {
                            guard !locked else { return }
                            var reset = clip
                            reset.offsetX = nil
                            reset.offsetY = nil
                            reset.zoom = nil
                            reset.zoomEnd = nil
                            reset.rotation = nil
                            commit(reset)
                        }
                        .gesture(
                            DragGesture(minimumDistance: 3)
                                .onChanged { value in
                                    guard !locked, geo.size.width > 1, geo.size.height > 1 else { return }
                                    var nx = (clip.offsetX ?? 0) + Double(value.translation.width / geo.size.width)
                                    var ny = (clip.offsetY ?? 0) - Double(value.translation.height / geo.size.height)
                                    if abs(nx) < 0.025 { nx = 0; snapCenterX = true } else { snapCenterX = false }
                                    if abs(ny) < 0.025 { ny = 0; snapCenterY = true } else { snapCenterY = false }
                                    dragOffsetX = min(1.5, max(-1.5, nx))
                                    dragOffsetY = min(1.5, max(-1.5, ny))
                                }
                                .onEnded { _ in
                                    guard !locked else { return }
                                    var updated = clip
                                    if let dx = dragOffsetX { updated.offsetX = abs(dx) < 0.002 ? nil : dx }
                                    if let dy = dragOffsetY { updated.offsetY = abs(dy) < 0.002 ? nil : dy }
                                    dragOffsetX = nil; dragOffsetY = nil
                                    snapCenterX = false; snapCenterY = false
                                    if updated != clip { commit(updated) }
                                }
                        )

                    if !locked {
                        // Four corner scale handles
                        ForEach(0..<4, id: \.self) { corner in
                            let xSign: CGFloat = (corner == 0 || corner == 2) ? -1 : 1
                            let ySign: CGFloat = (corner == 0 || corner == 1) ? -1 : 1
                            Circle()
                                .fill(Color.white)
                                .overlay(Circle().strokeBorder(StudioPalette.accent, lineWidth: 1.5))
                                .frame(width: 9, height: 9)
                                .position(x: baseW * 0.5 + xSign * baseW * 0.5, y: baseH * 0.5 + ySign * baseH * 0.5)
                                .gesture(
                                    DragGesture(minimumDistance: 1)
                                        .onChanged { value in
                                            let radial = (value.translation.width * xSign + value.translation.height * ySign) / max(80, min(geo.size.width, geo.size.height))
                                            let nextZoom = min(3.5, max(0.3, (clip.zoom ?? 1.0) + Double(radial)))
                                            dragZoom = abs(nextZoom - 1.0) < 0.03 ? 1.0 : nextZoom
                                        }
                                        .onEnded { _ in
                                            if let dz = dragZoom {
                                                var updated = clip
                                                updated.zoom = abs(dz - 1.0) < 0.01 ? nil : dz
                                                commit(updated)
                                            }
                                            dragZoom = nil
                                        }
                                )
                        }

                        // Top rotation handle
                        VStack(spacing: 0) {
                            Circle()
                                .fill(StudioPalette.accent)
                                .overlay(Image(systemName: "arrow.trianglehead.2.clockwise").font(.system(size: 7, weight: .bold)).foregroundStyle(.black))
                                .frame(width: 14, height: 14)
                            Rectangle().fill(StudioPalette.accent.opacity(0.8)).frame(width: 1.2, height: 10)
                        }
                        .position(x: baseW * 0.5, y: -12)
                        .gesture(
                            DragGesture(minimumDistance: 1)
                                .onChanged { value in
                                    var deg = (clip.rotation ?? 0) + Double(value.translation.width) * 0.5
                                    for snapDeg in [-180.0, -90.0, 0.0, 90.0, 180.0] {
                                        if abs(deg - snapDeg) < 4 { deg = snapDeg; break }
                                    }
                                    dragRotation = min(180, max(-180, deg))
                                }
                                .onEnded { _ in
                                    if let dr = dragRotation {
                                        var updated = clip
                                        updated.rotation = abs(dr) < 0.2 ? nil : dr
                                        commit(updated)
                                    }
                                    dragRotation = nil
                                }
                        )
                    }
                }
                .frame(width: max(24, baseW), height: max(24, baseH))
                .rotationEffect(.degrees(activeRotation))
                .position(x: centerX, y: centerY)

                if isDragging {
                    Text(String(format: "缩放 %.0f%% · 旋转 %.0f° · 偏移 (%.0f%%, %.0f%%)",
                                activeZoom * 100, activeRotation, activeOffsetX * 100, activeOffsetY * 100))
                        .font(.caption2.monospacedDigit().weight(.semibold))
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.black.opacity(0.78), in: Capsule())
                        .foregroundStyle(.white)
                        .position(x: geo.size.width * 0.5, y: 18)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

// MARK: - Live Zero-Rebuild Caption Preview Overlay

struct LiveCaptionOverlay: View {
    let captions: [Caption]
    let style: CaptionStyle
    let currentTime: () -> Double

    var body: some View {
        GeometryReader { geo in
            TimelineView(.periodic(from: .now, by: 1.0 / 30)) { _ in
                let now = currentTime()
                if let cue = activeCaption(at: now) {
                    let progress = max(0, min(1, (now - cue.start) / max(0.05, cue.end - cue.start)))
                    let elapsed = max(0, now - cue.start)
                    let baseFont = max(13, min(42, geo.size.height * 0.048 * style.fontScale))
                    captionLayer(cue: cue, fontSize: baseFont, elapsed: elapsed, progress: progress)
                        .frame(maxWidth: geo.size.width * 0.88)
                        .position(x: geo.size.width * horizontalFraction, y: geo.size.height * verticalFraction)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var horizontalFraction: CGFloat {
        switch style.horizontalAnchor {
        case "leading": 0.24
        case "trailing": 0.76
        default: 0.50
        }
    }

    private var verticalFraction: CGFloat {
        let base: CGFloat = switch style.position {
        case .bottom: 0.86
        case .middle: 0.50
        case .top: 0.14
        }
        return max(0.06, min(0.94, base + CGFloat(style.verticalOffset ?? 0)))
    }

    private var swiftUIBlendMode: BlendMode {
        switch style.blendModeName {
        case "multiply": .multiply
        case "screen": .screen
        case "overlay": .overlay
        case "softLight": .softLight
        case "lighten": .lighten
        default: .normal
        }
    }

    private func activeCaption(at time: Double) -> Caption? {
        guard time.isFinite, !captions.isEmpty else { return nil }
        return captions.first { $0.start <= time && time < $0.end }
    }

    @ViewBuilder
    private func captionLayer(cue: Caption, fontSize: CGFloat, elapsed: Double, progress: Double) -> some View {
        let anim = style.effectiveAnimation
        let text = anim == .typewriter
            ? String(cue.text.prefix(max(1, Int(Double(cue.text.count) * min(1, progress * 1.25)))))
            : cue.text
        let animOpacity: Double = anim == .fade ? min(1, elapsed / 0.18) : 1.0
        let totalOpacity = animOpacity * (style.opacity ?? 1.0)
        let scale: CGFloat = anim == .pop ? (elapsed < 0.18 ? 0.82 + 0.18 * CGFloat(elapsed / 0.18) : 1.0) : 1.0
        let yOffset: CGFloat = anim == .slideUp ? (elapsed < 0.2 ? CGFloat(1 - elapsed / 0.2) * 14 : 0) : 0
        let useKaraoke = anim == .karaoke || style.highlightEnabled == true

        styledCaptionText(text: text, style: style, fontSize: fontSize, karaokeProgress: useKaraoke ? progress : nil)
            .rotationEffect(.degrees(style.rotation ?? 0))
            .opacity(totalOpacity)
            .scaleEffect(scale)
            .offset(y: yOffset)
            .blendMode(swiftUIBlendMode)
    }
}

func hexFromColor(_ color: Color) -> String {
    guard let srgb = NSColor(color).usingColorSpace(.sRGB) else { return "#FFFFFF" }
    let r = Int((max(0, min(1, srgb.redComponent)) * 255).rounded())
    let g = Int((max(0, min(1, srgb.greenComponent)) * 255).rounded())
    let b = Int((max(0, min(1, srgb.blueComponent)) * 255).rounded())
    return String(format: "#%02X%02X%02X", r, g, b)
}

func colorFromHex(_ hex: String?) -> Color? {
    guard let raw = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return nil }
    let clean = raw.hasPrefix("#") ? String(raw.dropFirst()) : raw
    guard clean.count == 6, let val = UInt64(clean, radix: 16) else { return nil }
    let r = Double((val >> 16) & 0xFF) / 255.0
    let g = Double((val >> 8) & 0xFF) / 255.0
    let b = Double(val & 0xFF) / 255.0
    return Color(red: r, green: g, blue: b)
}

func captionFontWeight(for name: String?) -> Font.Weight {
    switch name {
    case "light": return .light
    case "regular": return .regular
    case "medium": return .medium
    case "semibold": return .semibold
    case "bold": return .bold
    case "black": return .black
    default: return .heavy
    }
}

func captionForegroundColor(for style: CaptionStyle) -> Color {
    if let hexColor = colorFromHex(style.customHexColor) {
        return hexColor
    }
    switch style.effectiveTextColor {
    case .auto:
        switch style.preset {
        case .varietyYellow: return Color(red: 1.0, green: 0.86, blue: 0.20)
        case .neonGlow: return Color(red: 0.45, green: 0.96, blue: 1.0)
        default: return .white
        }
    case .white: return .white
    case .yellow: return Color(red: 1.0, green: 0.86, blue: 0.20)
    case .orange: return Color(red: 1.0, green: 0.58, blue: 0.22)
    case .cyan: return Color(red: 0.35, green: 0.94, blue: 1.0)
    case .pink: return Color(red: 1.0, green: 0.48, blue: 0.78)
    case .green: return Color(red: 0.42, green: 0.96, blue: 0.58)
    }
}

@ViewBuilder
func styledCaptionText(text: String, style: CaptionStyle, fontSize: CGFloat, karaokeProgress: Double? = nil) -> some View {
    let fg = captionForegroundColor(for: style)
    let hi = colorFromHex(style.highlightHexColor) ?? Color(red: 1.0, green: 0.85, blue: 0.24)
    let weight = captionFontWeight(for: style.fontWeightName)
    let tracking = CGFloat(style.letterSpacing ?? 0)
    let font: Font = {
        if let name = style.fontName, !name.isEmpty {
            return .custom(name, size: fontSize).weight(weight)
        }
        return .system(size: fontSize, weight: weight)
    }()

    let labelView: some View = Group {
        if let kp = karaokeProgress, text.count > 1 {
            let splitIdx = max(1, min(text.count, Int((Double(text.count) * kp).rounded(.up))))
            let head = String(text.prefix(splitIdx))
            let tail = String(text.dropFirst(splitIdx))
            (Text(head).foregroundStyle(hi) + Text(tail).foregroundStyle(fg))
                .font(font)
                .tracking(tracking)
        } else if style.presetBadgeID == "story-yellow", text.count >= 2 {
            let tailCount = min(2, text.count)
            let head = String(text.dropLast(tailCount))
            let tail = String(text.suffix(tailCount))
            (Text(head).foregroundStyle(fg) + Text(tail).foregroundStyle(hi))
                .font(font)
                .tracking(tracking)
        } else {
            Text(text)
                .font(font)
                .tracking(tracking)
                .foregroundStyle(fg)
        }
    }
    .multilineTextAlignment(.center)
    .lineLimit(3)

    let hasCustomStroke = (style.strokeWidth ?? 0) > 0.05
    let hasCustomBg = (style.backgroundOpacity ?? 0) > 0.02

    if hasCustomStroke || hasCustomBg || style.shadowRadius != nil || style.presetBadgeID == "soft-focus" {
        let strokeW = CGFloat(style.strokeWidth ?? 0)
        let strokeCol = colorFromHex(style.strokeColorHex) ?? Color.black.opacity(0.92)
        let bgCol = colorFromHex(style.backgroundColorHex) ?? Color.black
        let bgAlpha = style.backgroundOpacity ?? 0
        let bgRad = CGFloat(style.backgroundRadius ?? (fontSize * 0.34))
        let shRad = CGFloat(style.shadowRadius ?? 3.5)

        let base = labelView
            .padding(.horizontal, bgAlpha > 0.02 ? fontSize * 0.52 : 0)
            .padding(.vertical, bgAlpha > 0.02 ? fontSize * 0.22 : 0)
            .background(
                Group {
                    if bgAlpha > 0.02 {
                        RoundedRectangle(cornerRadius: bgRad).fill(bgCol.opacity(bgAlpha))
                    }
                }
            )

        if style.presetBadgeID == "soft-focus" {
            base
                .shadow(color: fg.opacity(0.75), radius: max(4, shRad), x: 0, y: 0)
                .shadow(color: .black.opacity(0.55), radius: max(6, shRad * 1.4), x: 0, y: 2)
        } else if strokeW > 0.05 {
            let d = min(2.4, max(0.7, strokeW * 0.45))
            base
                .shadow(color: strokeCol, radius: 0, x: d, y: d)
                .shadow(color: strokeCol, radius: 0, x: -d, y: -d)
                .shadow(color: strokeCol, radius: 0, x: d, y: -d)
                .shadow(color: strokeCol, radius: 0, x: -d, y: d)
                .shadow(color: .black.opacity(shRad > 0.1 ? 0.72 : 0), radius: shRad, x: 0, y: shRad > 0.1 ? 2 : 0)
        } else {
            base
                .shadow(color: .black.opacity(shRad > 0.1 ? 0.72 : 0), radius: shRad, x: 0, y: shRad > 0.1 ? 2 : 0)
        }
    } else {
        switch style.preset {
        case .classicStroke:
            labelView
                .shadow(color: .black.opacity(0.95), radius: 0, x: 1.2, y: 1.2)
                .shadow(color: .black.opacity(0.95), radius: 0, x: -1.2, y: -1.2)
                .shadow(color: .black.opacity(0.95), radius: 0, x: 1.2, y: -1.2)
                .shadow(color: .black.opacity(0.95), radius: 0, x: -1.2, y: 1.2)
                .shadow(color: .black.opacity(0.75), radius: 3, x: 0, y: 2)
        case .varietyYellow:
            labelView
                .shadow(color: Color(red: 0.14, green: 0.09, blue: 0.0), radius: 0, x: 1.3, y: 1.3)
                .shadow(color: Color(red: 0.14, green: 0.09, blue: 0.0), radius: 0, x: -1.3, y: -1.3)
                .shadow(color: .black.opacity(0.85), radius: 4, x: 0, y: 2.5)
        case .pillBox:
            labelView
                .padding(.horizontal, fontSize * 0.55)
                .padding(.vertical, fontSize * 0.22)
                .background(Color.black.opacity(0.72), in: RoundedRectangle(cornerRadius: fontSize * 0.36))
        case .minimalShadow:
            labelView
                .shadow(color: .black.opacity(0.75), radius: 4, x: 0, y: 2)
        case .neonGlow:
            labelView
                .shadow(color: fg.opacity(0.85), radius: 6, x: 0, y: 0)
                .shadow(color: fg.opacity(0.55), radius: 12, x: 0, y: 0)
        case .highlightBanner:
            labelView
                .padding(.horizontal, fontSize * 0.52)
                .padding(.vertical, fontSize * 0.20)
                .background(StudioPalette.accent.opacity(0.92), in: RoundedRectangle(cornerRadius: fontSize * 0.28))
                .shadow(color: .black.opacity(0.45), radius: 4, x: 0, y: 2)
        case .cinemaLetterbox:
            labelView
                .padding(.horizontal, fontSize * 0.65)
                .padding(.vertical, fontSize * 0.20)
                .background(Color(red: 0.03, green: 0.04, blue: 0.06).opacity(0.88), in: RoundedRectangle(cornerRadius: fontSize * 0.16))
                .overlay(RoundedRectangle(cornerRadius: fontSize * 0.16).strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
        case .newsTicker:
            labelView
                .padding(.leading, fontSize * 0.55)
                .padding(.trailing, fontSize * 0.48)
                .padding(.vertical, fontSize * 0.20)
                .background(Color(red: 0.08, green: 0.16, blue: 0.34).opacity(0.92), in: RoundedRectangle(cornerRadius: fontSize * 0.20))
                .overlay(alignment: .leading) {
                    Rectangle().fill(Color(red: 0.93, green: 0.22, blue: 0.26)).frame(width: max(3, fontSize * 0.18))
                }
                .clipShape(RoundedRectangle(cornerRadius: fontSize * 0.20))
        case .handwrittenWarm:
            labelView
                .padding(.horizontal, fontSize * 0.56)
                .padding(.vertical, fontSize * 0.22)
                .background(Color(red: 0.28, green: 0.19, blue: 0.12).opacity(0.84), in: RoundedRectangle(cornerRadius: fontSize * 0.42))
        case .boldComic:
            labelView
                .padding(.horizontal, fontSize * 0.52)
                .padding(.vertical, fontSize * 0.20)
                .background(Color(red: 0.86, green: 0.12, blue: 0.28).opacity(0.96), in: RoundedRectangle(cornerRadius: fontSize * 0.26))
                .overlay(RoundedRectangle(cornerRadius: fontSize * 0.26).strokeBorder(Color(red: 1, green: 0.95, blue: 0.45), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.9), radius: 0, x: 2.5, y: 2.5)
        }
    }
}

// MARK: - ChatCut-Style Caption Inspector (预设 / 样式 / 内容)

private struct CaptionPresetCardItem: Identifiable {
    let id: String
    let title: String
    let category: String // "featured", "regular", "dynamic"
    let style: CaptionStyle
}

private struct CheckerboardBackdrop: View {
    var body: some View {
        Canvas { ctx, size in
            let cell: CGFloat = 9
            let cols = Int(ceil(size.width / cell))
            let rows = Int(ceil(size.height / cell))
            for r in 0..<rows {
                for c in 0..<cols {
                    let isLight = (r + c).isMultiple(of: 2)
                    let rect = CGRect(x: CGFloat(c) * cell, y: CGFloat(r) * cell, width: cell, height: cell)
                    ctx.fill(Path(rect), with: .color(Color(white: isLight ? 0.54 : 0.46)))
                }
            }
        }
    }
}

struct SavedCaptionPreset: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var style: CaptionStyle
}

enum CustomCaptionPresetStore {
    private static let key = "winure.customCaptionPresets.v1"

    static func load() -> [SavedCaptionPreset] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SavedCaptionPreset].self, from: data) else { return [] }
        return decoded
    }

    static func save(_ presets: [SavedCaptionPreset]) {
        if let data = try? JSONEncoder().encode(presets) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

private struct CaptionInspector: View {
    private enum Tab: String, CaseIterable {
        case presets = "预设"
        case style = "样式"
        case content = "内容"
    }

    private enum PresetFilter: String, CaseIterable {
        case mine = "我的预设"
        case featured = "精选"
        case regular = "常规"
        case dynamic = "动态"
    }

    let value: Caption?
    let allCaptions: [Caption]
    let style: CaptionStyle
    let selectCaption: (Caption.ID) -> Void
    let addCaption: () -> Void
    let commit: (Caption) -> Void
    let commitAll: ([Caption]) -> Void
    let commitStyle: (CaptionStyle) -> Void
    let remove: (Caption.ID) -> Void

    @State private var tab: Tab = .presets
    @State private var presetFilter: PresetFilter = .featured
    @State private var applyToAll = true
    @State private var editStyle: CaptionStyle
    @State private var searchQuery = ""
    @State private var replaceQuery = ""
    @State private var showFindReplace = false
    @State private var isTraditional = false
    @State private var customPresets: [SavedCaptionPreset] = CustomCaptionPresetStore.load()
    @State private var savingPresetAlert = false
    @State private var newPresetName = ""

    init(
        value: Caption?,
        allCaptions: [Caption],
        style: CaptionStyle,
        selectCaption: @escaping (Caption.ID) -> Void,
        addCaption: @escaping () -> Void,
        commit: @escaping (Caption) -> Void,
        commitAll: @escaping ([Caption]) -> Void,
        commitStyle: @escaping (CaptionStyle) -> Void,
        remove: @escaping (Caption.ID) -> Void
    ) {
        self.value = value
        self.allCaptions = allCaptions
        self.style = style
        self.selectCaption = selectCaption
        self.addCaption = addCaption
        self.commit = commit
        self.commitAll = commitAll
        self.commitStyle = commitStyle
        self.remove = remove
        _editStyle = State(initialValue: style)
    }

    private var presetCatalog: [CaptionPresetCardItem] {
        let basePos = editStyle.position
        let baseScale = editStyle.fontScale
        return [
            // 精选（对齐原版 ChatCut 截图 1 顺序与配色）
            CaptionPresetCardItem(
                id: "white-outline", title: "White Outline", category: "featured",
                style: CaptionStyle(preset: .classicStroke, fontScale: baseScale, position: basePos, animation: nil, textColor: .white, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#FFFFFF", strokeWidth: 3.8, strokeColorHex: "#070707", shadowRadius: 3, presetBadgeID: "white-outline")
            ),
            CaptionPresetCardItem(
                id: "heavy-sans", title: "Heavy Sans", category: "featured",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: nil, textColor: .white, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#F7F7F7", strokeWidth: 0, shadowRadius: 4, presetBadgeID: "heavy-sans")
            ),
            CaptionPresetCardItem(
                id: "story-yellow", title: "Story Yellow", category: "featured",
                style: CaptionStyle(preset: .varietyYellow, fontScale: baseScale, position: basePos, animation: .karaoke, textColor: .white, fontName: "PingFang SC", fontWeightName: "heavy", customHexColor: "#FFFFFF", highlightHexColor: "#FFD84A", strokeWidth: 1.8, strokeColorHex: "#1E1600", shadowRadius: 4, presetBadgeID: "story-yellow")
            ),
            CaptionPresetCardItem(
                id: "deyi-card", title: "Deyi Card", category: "featured",
                style: CaptionStyle(preset: .pillBox, fontScale: baseScale, position: basePos, animation: nil, textColor: .white, fontName: "Hiragino Sans GB", fontWeightName: "semibold", customHexColor: "#FFFFFF", backgroundColorHex: "#1C1C1E", backgroundOpacity: 0.84, backgroundRadius: 7, shadowRadius: 2, presetBadgeID: "deyi-card")
            ),
            CaptionPresetCardItem(
                id: "chalk", title: "Chalk", category: "featured",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: .fade, textColor: .white, fontName: "Kaiti SC", fontWeightName: "bold", customHexColor: "#FFF9EE", highlightHexColor: "#FFE20A", strokeWidth: 0.8, strokeColorHex: "#262626", shadowRadius: 3, letterSpacing: 1.2, presetBadgeID: "chalk")
            ),
            CaptionPresetCardItem(
                id: "soft-focus", title: "Soft Focus", category: "featured",
                style: CaptionStyle(preset: .neonGlow, fontScale: baseScale, position: basePos, animation: .fade, textColor: .auto, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#DC3B2D", shadowRadius: 8, presetBadgeID: "soft-focus")
            ),
            CaptionPresetCardItem(
                id: "yellow-outline", title: "Yellow Outline", category: "featured",
                style: CaptionStyle(preset: .varietyYellow, fontScale: baseScale, position: basePos, animation: nil, textColor: .yellow, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#FFE20A", strokeWidth: 4.5, strokeColorHex: "#050505", shadowRadius: 4, presetBadgeID: "yellow-outline")
            ),
            CaptionPresetCardItem(
                id: "orange-shadow", title: "Orange Shadow", category: "featured",
                style: CaptionStyle(preset: .varietyYellow, fontScale: baseScale, position: basePos, animation: nil, textColor: .orange, fontName: "Songti SC", fontWeightName: "black", customHexColor: "#FFB313", strokeWidth: 2.0, strokeColorHex: "#3A1800", shadowRadius: 6, presetBadgeID: "orange-shadow")
            ),

            // 常规（静帧电影/纪录片/卡片）
            CaptionPresetCardItem(
                id: "serif-band", title: "Serif Band", category: "regular",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: nil, textColor: .white, fontName: "Songti SC", fontWeightName: "medium", customHexColor: "#FFFFFF", shadowRadius: 4, letterSpacing: 1.0, presetBadgeID: "serif-band")
            ),
            CaptionPresetCardItem(
                id: "golden-band", title: "Golden Band", category: "regular",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: nil, textColor: .yellow, fontName: "Songti SC", fontWeightName: "semibold", customHexColor: "#E7C982", shadowRadius: 5, letterSpacing: 1.5, presetBadgeID: "golden-band")
            ),
            CaptionPresetCardItem(
                id: "atelier-cut", title: "Atelier Cut", category: "regular",
                style: CaptionStyle(preset: .pillBox, fontScale: baseScale, position: basePos, animation: nil, textColor: .auto, fontName: "Songti SC", fontWeightName: "bold", customHexColor: "#24120A", highlightHexColor: "#B64A3B", backgroundColorHex: "#F9E2BC", backgroundOpacity: 0.90, backgroundRadius: 6, shadowRadius: 0, letterSpacing: 1.0, presetBadgeID: "atelier-cut")
            ),
            CaptionPresetCardItem(
                id: "white-card", title: "White Card", category: "regular",
                style: CaptionStyle(preset: .pillBox, fontScale: baseScale, position: basePos, animation: nil, textColor: .auto, fontName: "PingFang SC", fontWeightName: "bold", customHexColor: "#141414", backgroundColorHex: "#FFFFFF", backgroundOpacity: 0.92, backgroundRadius: 6, shadowRadius: 0, presetBadgeID: "white-card")
            ),
            CaptionPresetCardItem(
                id: "gold-serif", title: "Gold Serif", category: "regular",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: nil, textColor: .yellow, fontName: "Songti SC", fontWeightName: "heavy", customHexColor: "#F8E8C6", strokeWidth: 1.2, strokeColorHex: "#241A08", shadowRadius: 4, presetBadgeID: "gold-serif")
            ),
            CaptionPresetCardItem(
                id: "netflix", title: "Netflix", category: "regular",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: nil, textColor: .white, fontName: "Helvetica Neue", fontWeightName: "medium", customHexColor: "#FFFFFF", shadowRadius: 5, presetBadgeID: "netflix")
            ),

            // 动态（带入场动效或卡拉OK逐字高亮）
            CaptionPresetCardItem(
                id: "bili-clean", title: "Bili Clean", category: "dynamic",
                style: CaptionStyle(preset: .pillBox, fontScale: baseScale, position: basePos, animation: .karaoke, textColor: .white, fontName: "PingFang SC", fontWeightName: "heavy", customHexColor: "#F8FAFC", highlightHexColor: "#6EE7F9", backgroundColorHex: "#07121F", backgroundOpacity: 0.72, backgroundRadius: 6, shadowRadius: 2, presetBadgeID: "bili-clean")
            ),
            CaptionPresetCardItem(
                id: "pop-bounce", title: "Pop Bounce", category: "dynamic",
                style: CaptionStyle(preset: .classicStroke, fontScale: baseScale, position: basePos, animation: .pop, textColor: .white, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#FFFFFF", strokeWidth: 3.5, strokeColorHex: "#070707", shadowRadius: 4, presetBadgeID: "pop-bounce")
            ),
            CaptionPresetCardItem(
                id: "karaoke-gold", title: "Karaoke Gold", category: "dynamic",
                style: CaptionStyle(preset: .varietyYellow, fontScale: baseScale, position: basePos, animation: .karaoke, textColor: .white, fontName: "PingFang SC", fontWeightName: "black", customHexColor: "#FFFFFF", highlightHexColor: "#FFE20A", strokeWidth: 3.0, strokeColorHex: "#1A1200", shadowRadius: 4, presetBadgeID: "karaoke-gold")
            ),
            CaptionPresetCardItem(
                id: "typewriter-box", title: "Typewriter", category: "dynamic",
                style: CaptionStyle(preset: .pillBox, fontScale: baseScale, position: basePos, animation: .typewriter, textColor: .white, fontName: "PingFang SC", fontWeightName: "semibold", customHexColor: "#FFFFFF", backgroundColorHex: "#18181B", backgroundOpacity: 0.80, backgroundRadius: 6, shadowRadius: 2, presetBadgeID: "typewriter-box")
            ),
            CaptionPresetCardItem(
                id: "slide-soft", title: "Slide Up", category: "dynamic",
                style: CaptionStyle(preset: .minimalShadow, fontScale: baseScale, position: basePos, animation: .slideUp, textColor: .white, fontName: "PingFang SC", fontWeightName: "bold", customHexColor: "#FFFFFF", shadowRadius: 5, presetBadgeID: "slide-soft")
            ),
            CaptionPresetCardItem(
                id: "neon-glow", title: "Neon Glow", category: "dynamic",
                style: CaptionStyle(preset: .neonGlow, fontScale: baseScale, position: basePos, animation: .fade, textColor: .cyan, fontName: "PingFang SC", fontWeightName: "heavy", customHexColor: "#5CEBFF", shadowRadius: 8, presetBadgeID: "neon-glow")
            ),
            CaptionPresetCardItem(
                id: "highlight-banner", title: "Highlight Banner", category: "dynamic",
                style: CaptionStyle(preset: .highlightBanner, fontScale: baseScale, position: basePos, animation: .pop, textColor: .white, fontName: "PingFang SC", fontWeightName: "heavy", customHexColor: "#FFFFFF", backgroundColorHex: "#F27A3D", backgroundOpacity: 0.94, backgroundRadius: 7, shadowRadius: 3, presetBadgeID: "highlight-banner")
            )
        ]
    }

    private var filteredPresets: [CaptionPresetCardItem] {
        switch presetFilter {
        case .mine:
            return customPresets.map {
                CaptionPresetCardItem(id: $0.id.uuidString, title: $0.name, category: "mine", style: $0.style)
            }
        case .featured: return presetCatalog.filter { $0.category == "featured" }
        case .regular: return presetCatalog.filter { $0.category == "regular" || $0.style.effectiveAnimation == .none }
        case .dynamic: return presetCatalog.filter { $0.category == "dynamic" || $0.style.effectiveAnimation != .none }
        }
    }

    private var previewSampleText: String {
        let raw = value?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if raw.isEmpty { return "你读懂曹操了吗？" }
        return String(raw.prefix(12))
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("字幕检查器标签", selection: $tab) {
                ForEach(Tab.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 10)
            .padding(.vertical, 8)

            Divider().overlay(StudioPalette.border)

            switch tab {
            case .presets: presetsTab
            case .style: styleTab
            case .content: contentTab
            }
        }
        .controlSize(.small)
        .onChange(of: style) { _, next in
            if editStyle != next { editStyle = next }
        }
        .alert("保存为我的字幕预设", isPresented: $savingPresetAlert) {
            TextField("预设名称（如：历史口播暖白）", text: $newPresetName)
            Button("保存") {
                let name = newPresetName.trimmingCharacters(in: .whitespacesAndNewlines)
                let saved = SavedCaptionPreset(name: name.isEmpty ? "我的预设" : String(name.prefix(32)), style: editStyle)
                customPresets.insert(saved, at: 0)
                CustomCaptionPresetStore.save(customPresets)
                newPresetName = ""
            }
            Button("取消", role: .cancel) { newPresetName = "" }
        } message: {
            Text("将当前字幕字体、颜色、位置与动效保存到「我的预设」，跨工程随时调用。")
        }
    }

    private var presetsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("应用到全部", isOn: $applyToAll)
                        .font(.caption.weight(.semibold))
                        .tint(StudioPalette.accent)
                    Text("样式和位置更改会应用到此轨道上的所有字幕。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Divider().overlay(StudioPalette.border)

                HStack(spacing: 4) {
                    ForEach(PresetFilter.allCases, id: \.self) { filter in
                        let active = presetFilter == filter
                        Button(filter.rawValue) { presetFilter = filter }
                            .buttonStyle(.plain)
                            .font(.caption.weight(active ? .semibold : .regular))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(active ? StudioPalette.elevated : .clear, in: Capsule())
                            .foregroundStyle(active ? .primary : .secondary)
                    }
                    Spacer()
                }

                if presetFilter == .mine {
                    HStack {
                        Button {
                            newPresetName = "我的字幕预设 \(customPresets.count + 1)"
                            savingPresetAlert = true
                        } label: {
                            Label("保存当前样式为我的预设", systemImage: "plus.circle")
                                .font(.caption2.weight(.semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    if customPresets.isEmpty {
                        Text("暂无个人预设。在「样式」中调好字体、颜色与位置后，点上方按钮即可保存跨工程复用。")
                            .font(.caption2).foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(filteredPresets) { item in
                        let active = (presetFilter == .mine && editStyle == item.style)
                            || (presetFilter != .mine && editStyle.presetBadgeID == item.id)
                        Button {
                            editStyle = item.style
                            commitStyle(item.style)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                ZStack {
                                    CheckerboardBackdrop()
                                    styledCaptionText(text: previewSampleText, style: item.style, fontSize: 13)
                                        .padding(.horizontal, 6)
                                }
                                .frame(height: 58)
                                .clipShape(RoundedRectangle(cornerRadius: 6))

                                HStack(spacing: 4) {
                                    Text(item.title)
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Spacer(minLength: 0)
                                    if item.style.effectiveAnimation != .none {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 9))
                                            .foregroundStyle(StudioPalette.accent)
                                    }
                                }
                            }
                            .padding(6)
                            .contextMenu {
                                if presetFilter == .mine, let uid = UUID(uuidString: item.id) {
                                    Button("删除此个人预设", role: .destructive) {
                                        customPresets.removeAll { $0.id == uid }
                                        CustomCaptionPresetStore.save(customPresets)
                                    }
                                }
                            }
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.8 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(10)
        }
    }

    private var styleTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // 1. 应用到全部
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("应用到全部", isOn: $applyToAll)
                        .font(.caption.weight(.semibold))
                        .tint(StudioPalette.accent)
                    Text("样式和位置更改会应用到此轨道上的所有字幕。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                // 2. 对齐 / 位置（3×3 九宫格） / 旋转 / 方向
                VStack(spacing: 10) {
                    HStack {
                        Text("对齐").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        HStack(spacing: 2) {
                            ForEach([("leading", "text.alignleft"), ("center", "text.aligncenter"), ("trailing", "text.alignright")], id: \.0) { val, icon in
                                let active = (editStyle.horizontalAlign ?? "center") == val
                                Button {
                                    editStyle.horizontalAlign = val
                                    commitStyle(editStyle)
                                } label: {
                                    Image(systemName: icon)
                                        .font(.caption)
                                        .frame(width: 30, height: 24)
                                        .background(active ? Color.primary.opacity(0.14) : StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 5))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    HStack(alignment: .center) {
                        Text("位置").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        positionNineGrid
                    }

                    HStack {
                        Text("旋转").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        HStack(spacing: 6) {
                            TextField("0.0", value: Binding(
                                get: { editStyle.rotation ?? 0 },
                                set: { editStyle.rotation = abs($0) < 0.05 ? nil : max(-180, min(180, $0)); commitStyle(editStyle) }
                            ), format: .number.precision(.fractionLength(1)))
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.center)
                            .font(.caption.monospacedDigit())
                            .frame(width: 58, height: 24)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                            .overlay(alignment: .trailing) {
                                Text("°").font(.caption2).foregroundStyle(.secondary).padding(.trailing, 5)
                            }
                            Button {
                                editStyle.rotation = nil
                                commitStyle(editStyle)
                            } label: {
                                Image(systemName: "arrow.counterclockwise").font(.caption2).foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                            .help("重置旋转角度")
                        }
                    }

                    HStack {
                        Text("方向").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        HStack(spacing: 2) {
                            ForEach([("ltr", "text.line.first.and.arrowtriangle.forward"), ("rtl", "text.line.last.and.arrowtriangle.forward")], id: \.0) { dir, icon in
                                Button {
                                    editStyle.horizontalAlign = dir == "rtl" ? "trailing" : "center"
                                    commitStyle(editStyle)
                                } label: {
                                    Image(systemName: icon)
                                        .font(.caption)
                                        .frame(width: 32, height: 24)
                                        .background((dir == "ltr" && editStyle.horizontalAlign != "trailing") || (dir == "rtl" && editStyle.horizontalAlign == "trailing") ? Color.primary.opacity(0.14) : StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 5))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Divider().overlay(StudioPalette.border)

                // 3. 字体家族 + 字号 + 字重
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("字体家族").font(.caption).foregroundStyle(.secondary)
                            Picker("字体家族", selection: Binding(
                                get: { editStyle.fontName ?? "PingFang SC" },
                                set: { editStyle.fontName = $0; commitStyle(editStyle) }
                            )) {
                                ForEach(["PingFang SC", "Noto Serif SC", "Songti SC", "Hiragino Sans GB", "Kaiti SC", "Heiti SC", "Helvetica Neue", "Avenir Next", "Impact", "Georgia"], id: \.self) { font in
                                    Text(font).tag(font)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("字号").font(.caption).foregroundStyle(.secondary)
                            HStack(spacing: 5) {
                                Image(systemName: "textformat.size").font(.caption2).foregroundStyle(.secondary)
                                TextField("52", value: Binding(
                                    get: { Int((editStyle.fontScale * 52.0).rounded()) },
                                    set: { px in
                                        let clamped = max(24, min(110, px))
                                        editStyle.fontScale = Double(clamped) / 52.0
                                        commitStyle(editStyle)
                                    }
                                ), format: .number)
                                .textFieldStyle(.plain)
                                .multilineTextAlignment(.center)
                                .font(.caption.monospacedDigit())
                                .frame(width: 64, height: 24)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }

                    Picker("字重", selection: Binding(
                        get: { editStyle.fontWeightName ?? "bold" },
                        set: { editStyle.fontWeightName = $0; commitStyle(editStyle) }
                    )) {
                        Text("细体").tag("light")
                        Text("常规").tag("regular")
                        Text("中等").tag("medium")
                        Text("半粗").tag("semibold")
                        Text("粗体").tag("bold")
                        Text("特粗").tag("heavy")
                        Text("超粗").tag("black")
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                }

                // 4. 颜色 + 不透明度
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("颜色").font(.caption).foregroundStyle(.secondary)
                        ColorPicker("", selection: Binding(
                            get: { captionForegroundColor(for: editStyle) },
                            set: { newColor in
                                editStyle.customHexColor = hexFromColor(newColor)
                                editStyle.textColor = nil
                                commitStyle(editStyle)
                            }
                        ), supportsOpacity: false)
                        .labelsHidden()
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text("不透明度").font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 8) {
                            Slider(value: Binding(
                                get: { editStyle.opacity ?? 1.0 },
                                set: { editStyle.opacity = $0 >= 0.995 ? nil : $0; commitStyle(editStyle) }
                            ), in: 0.05...1.0)
                            .tint(StudioPalette.accent)
                            Text("\(Int(((editStyle.opacity ?? 1.0) * 100).rounded())) %")
                                .font(.caption2.monospacedDigit())
                                .frame(width: 46, height: 22)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 5))
                        }
                    }
                }

                Divider().overlay(StudioPalette.border)

                // 5. 描边（可勾选展开）
                styleStrokeSection

                Divider().overlay(StudioPalette.border)

                // 6. 背景（可勾选展开）
                styleBackgroundSection

                Divider().overlay(StudioPalette.border)

                // 7. 阴影（可勾选展开）
                styleShadowSection

                Divider().overlay(StudioPalette.border)

                // 8. 高亮（可勾选展开：单位 字/整行 · 类型 文本/色块 · 颜色）
                styleHighlightSection

                Divider().overlay(StudioPalette.border)

                // 9. 行高 + 字间距（并排）
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("行高").font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.up.and.down").font(.caption2).foregroundStyle(.secondary)
                            TextField("1.4", value: Binding(
                                get: { editStyle.lineHeight ?? 1.4 },
                                set: { editStyle.lineHeight = max(0.8, min(3.0, $0)); commitStyle(editStyle) }
                            ), format: .number.precision(.fractionLength(1)))
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.center)
                            .font(.caption.monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 24)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                        }
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("字间距").font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.left.and.right").font(.caption2).foregroundStyle(.secondary)
                            TextField("0.0", value: Binding(
                                get: { editStyle.letterSpacing ?? 0 },
                                set: { editStyle.letterSpacing = abs($0) < 0.05 ? nil : max(-2, min(12, $0)); commitStyle(editStyle) }
                            ), format: .number.precision(.fractionLength(1)))
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.center)
                            .font(.caption.monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 24)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }

                Divider().overlay(StudioPalette.border)

                // 10. 混合模式 + 入场动画
                VStack(alignment: .leading, spacing: 8) {
                    Text("混合模式").font(.caption).foregroundStyle(.secondary)
                    Picker("混合模式", selection: Binding(
                        get: { editStyle.blendModeName ?? "normal" },
                        set: { editStyle.blendModeName = $0 == "normal" ? nil : $0; commitStyle(editStyle) }
                    )) {
                        Text("普通").tag("normal")
                        Text("正片叠底").tag("multiply")
                        Text("滤色").tag("screen")
                        Text("叠加").tag("overlay")
                        Text("柔光").tag("softLight")
                        Text("变亮").tag("lighten")
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity)

                    HStack {
                        Text("入场动画").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Picker("入场动画", selection: Binding(
                            get: { editStyle.effectiveAnimation },
                            set: { editStyle.animation = $0 == .none ? nil : $0; commitStyle(editStyle) }
                        )) {
                            ForEach(CaptionStyle.Animation.allCases) { anim in
                                Text(anim.label).tag(anim)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 130)
                    }
                }

                Divider().overlay(StudioPalette.border)

                // 11. 底部：保存为我的预设 / 恢复默认
                HStack(spacing: 8) {
                    Button {
                        newPresetName = "我的字幕预设 \(customPresets.count + 1)"
                        savingPresetAlert = true
                    } label: {
                        Label("存为我的预设", systemImage: "bookmark")
                            .font(.caption2.weight(.medium))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered).controlSize(.small)

                    Button("恢复默认") {
                        editStyle = .standard
                        commitStyle(.standard)
                    }
                    .buttonStyle(.bordered).controlSize(.small)
                }
            }
            .padding(12)
        }
    }

    private var positionNineGrid: some View {
        let rows: [CaptionStyle.VerticalPosition] = [.top, .middle, .bottom]
        let cols: [String] = ["leading", "center", "trailing"]
        return VStack(spacing: 3) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 3) {
                    ForEach(cols, id: \.self) { col in
                        let selected = editStyle.position == row && (editStyle.horizontalAnchor ?? "center") == col
                        Button {
                            editStyle.position = row
                            editStyle.horizontalAnchor = col == "center" ? nil : col
                            editStyle.verticalOffset = nil
                            commitStyle(editStyle)
                        } label: {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(selected ? Color.primary : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3)
                                        .strokeBorder(Color.secondary.opacity(0.45), lineWidth: 1)
                                )
                                .frame(width: 11, height: 11)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var styleStrokeSection: some View {
        let enabled = (editStyle.strokeWidth ?? 0) > 0.05
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Toggle("描边", isOn: Binding(
                    get: { enabled },
                    set: { on in
                        editStyle.strokeWidth = on ? max(2.0, editStyle.strokeWidth ?? 4.0) : 0
                        if on && editStyle.strokeColorHex == nil { editStyle.strokeColorHex = "#070707" }
                        commitStyle(editStyle)
                    }
                ))
                .font(.caption.weight(.semibold))
                .tint(StudioPalette.accent)
                Spacer()
                if enabled {
                    Text("\(Int((editStyle.strokeWidth ?? 0).rounded())) px")
                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            if enabled {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("颜色").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        ColorPicker("", selection: Binding(
                            get: { colorFromHex(editStyle.strokeColorHex) ?? .black },
                            set: { editStyle.strokeColorHex = hexFromColor($0); commitStyle(editStyle) }
                        ), supportsOpacity: false)
                        .labelsHidden()
                        Spacer()
                    }
                    HStack(spacing: 8) {
                        Text("宽度").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        Slider(value: Binding(
                            get: { editStyle.strokeWidth ?? 4 },
                            set: { editStyle.strokeWidth = $0; commitStyle(editStyle) }
                        ), in: 0.5...12.0)
                        .tint(StudioPalette.accent)
                        Text("\(Int((editStyle.strokeWidth ?? 4).rounded())) px")
                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 34, alignment: .trailing)
                    }
                    HStack(spacing: 8) {
                        Text("不透明度").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        Slider(value: Binding(
                            get: { editStyle.strokeOpacity ?? 1.0 },
                            set: { editStyle.strokeOpacity = $0; commitStyle(editStyle) }
                        ), in: 0.1...1.0)
                        .tint(StudioPalette.accent)
                        Text("\(Int(((editStyle.strokeOpacity ?? 1.0) * 100).rounded()))%")
                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 34, alignment: .trailing)
                    }
                }
                .padding(.leading, 14)
            }
        }
    }

    private var styleBackgroundSection: some View {
        let enabled = (editStyle.backgroundOpacity ?? 0) > 0.02
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Toggle("背景", isOn: Binding(
                    get: { enabled },
                    set: { on in
                        editStyle.backgroundOpacity = on ? 0.78 : 0
                        if on && editStyle.backgroundColorHex == nil { editStyle.backgroundColorHex = "#1C1C1E" }
                        commitStyle(editStyle)
                    }
                ))
                .font(.caption.weight(.semibold))
                .tint(StudioPalette.accent)
                Spacer()
                if enabled {
                    Text("\(Int(((editStyle.backgroundOpacity ?? 0.78) * 100).rounded()))%")
                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            if enabled {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("颜色").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        ColorPicker("", selection: Binding(
                            get: { colorFromHex(editStyle.backgroundColorHex) ?? .black },
                            set: { editStyle.backgroundColorHex = hexFromColor($0); commitStyle(editStyle) }
                        ), supportsOpacity: false)
                        .labelsHidden()
                        Spacer()
                    }
                    HStack(spacing: 8) {
                        Text("不透明度").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        Slider(value: Binding(
                            get: { editStyle.backgroundOpacity ?? 0.78 },
                            set: { editStyle.backgroundOpacity = $0; commitStyle(editStyle) }
                        ), in: 0.1...1.0)
                        .tint(StudioPalette.accent)
                        Text("\(Int(((editStyle.backgroundOpacity ?? 0.78) * 100).rounded()))%")
                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 34, alignment: .trailing)
                    }
                    HStack(spacing: 8) {
                        Text("圆角").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        Slider(value: Binding(
                            get: { editStyle.backgroundRadius ?? 7 },
                            set: { editStyle.backgroundRadius = $0; commitStyle(editStyle) }
                        ), in: 0...20.0)
                        .tint(StudioPalette.accent)
                        Text("\(Int((editStyle.backgroundRadius ?? 7).rounded())) px")
                            .font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 34, alignment: .trailing)
                    }
                }
                .padding(.leading, 14)
            }
        }
    }

    private var styleShadowSection: some View {
        let enabled = (editStyle.shadowRadius ?? 3) > 0.1
        let pct = Int(((editStyle.shadowOpacity ?? 0.79) * 100).rounded())
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Toggle("阴影", isOn: Binding(
                    get: { enabled },
                    set: { on in
                        editStyle.shadowRadius = on ? 4.0 : 0
                        if on && editStyle.shadowOpacity == nil { editStyle.shadowOpacity = 0.79 }
                        commitStyle(editStyle)
                    }
                ))
                .font(.caption.weight(.semibold))
                .tint(StudioPalette.accent)
                Spacer()
                if enabled {
                    Text("\(pct)%").font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            if enabled {
                HStack(spacing: 8) {
                    Slider(value: Binding(
                        get: { editStyle.shadowOpacity ?? 0.79 },
                        set: { editStyle.shadowOpacity = $0; editStyle.shadowRadius = max(2, $0 * 8); commitStyle(editStyle) }
                    ), in: 0.05...1.0)
                    .tint(StudioPalette.accent)
                    Text("\(pct)%").font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 36, alignment: .trailing)
                }
                .padding(.leading, 14)
            }
        }
    }

    private var styleHighlightSection: some View {
        let enabled = editStyle.highlightEnabled == true || editStyle.effectiveAnimation == .karaoke
        return VStack(alignment: .leading, spacing: 8) {
            Toggle("高亮", isOn: Binding(
                get: { enabled },
                set: { on in
                    editStyle.highlightEnabled = on ? true : nil
                    if on { editStyle.animation = .karaoke }
                    else if editStyle.animation == .karaoke { editStyle.animation = nil }
                    commitStyle(editStyle)
                }
            ))
            .font(.caption.weight(.semibold))
            .tint(StudioPalette.accent)

            if enabled {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("单位").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        HStack(spacing: 6) {
                            ForEach([("word", "字"), ("line", "整行")], id: \.0) { val, label in
                                let active = (editStyle.highlightUnit ?? "word") == val
                                Button(label) {
                                    editStyle.highlightUnit = val
                                    commitStyle(editStyle)
                                }
                                .buttonStyle(.plain)
                                .font(.caption2.weight(active ? .semibold : .regular))
                                .frame(maxWidth: .infinity, minHeight: 24)
                                .background(active ? StudioPalette.elevated : .clear, in: RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                    HStack {
                        Text("类型").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        HStack(spacing: 6) {
                            ForEach([("text", "文本"), ("block", "色块")], id: \.0) { val, label in
                                let active = (editStyle.highlightMode ?? "text") == val
                                Button(label) {
                                    editStyle.highlightMode = val
                                    commitStyle(editStyle)
                                }
                                .buttonStyle(.plain)
                                .font(.caption2.weight(active ? .semibold : .regular))
                                .frame(maxWidth: .infinity, minHeight: 24)
                                .background(active ? StudioPalette.elevated : .clear, in: RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                    HStack {
                        Text("颜色").font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
                        ColorPicker("", selection: Binding(
                            get: { colorFromHex(editStyle.highlightHexColor) ?? Color(red: 0.56, green: 0.27, blue: 0.05) },
                            set: { editStyle.highlightHexColor = hexFromColor($0); commitStyle(editStyle) }
                        ), supportsOpacity: false)
                        .labelsHidden()
                        Spacer()
                    }
                }
                .padding(.leading, 14)
            }
        }
    }

    private var contentTab: some View {
        let filtered = allCaptions.enumerated().filter { _, cap in
            searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || cap.text.localizedStandardContains(searchQuery)
        }
        return VStack(spacing: 0) {
            HStack(spacing: 5) {
                Button {
                    splitSelectedCaption()
                } label: {
                    Image(systemName: "text.insert").font(.caption)
                }
                .buttonStyle(.borderless)
                .disabled(value == nil)
                .help("拆分当前选中的字幕为两条")

                Button {
                    mergeSelectedWithNext()
                } label: {
                    Image(systemName: "paragraphsign").font(.caption)
                }
                .buttonStyle(.borderless)
                .disabled(!canMergeSelectedWithNext)
                .help("将当前选中字幕与下一条合并")

                Button {
                    toggleChineseScript()
                } label: {
                    Text(isTraditional ? "转简体" : "简繁")
                        .font(.caption2.weight(.medium))
                        .padding(.horizontal, 5).padding(.vertical, 3)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
                .help("一键将整轨字幕在简体中文与繁体中文之间互转")

                HStack(spacing: 4) {
                    Image(systemName: "magnifyingglass").font(.caption2).foregroundStyle(.secondary)
                    TextField("搜索", text: $searchQuery).textFieldStyle(.plain).font(.caption)
                    if !searchQuery.isEmpty {
                        Button { searchQuery = "" } label: {
                            Image(systemName: "xmark.circle.fill").font(.caption2).foregroundStyle(.secondary)
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 6).padding(.vertical, 4)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border, lineWidth: 0.7))

                Button {
                    showFindReplace.toggle()
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.caption)
                        .foregroundStyle(showFindReplace ? StudioPalette.accent : .secondary)
                }
                .buttonStyle(.borderless)
                .help("批量查找并替换字幕内容")

                Button { addCaption() } label: {
                    Image(systemName: "plus").font(.caption)
                }
                .buttonStyle(.borderless)
                .help("在播放头添加字幕")
            }
            .padding(.horizontal, 8).padding(.vertical, 7)

            if showFindReplace {
                HStack(spacing: 6) {
                    TextField("替换为…", text: $replaceQuery)
                        .textFieldStyle(.roundedBorder)
                        .font(.caption)
                    Button("全部替换") {
                        batchReplaceCaptions()
                    }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .controlSize(.mini)
                    .disabled(searchQuery.isEmpty)
                }
                .padding(.horizontal, 8).padding(.bottom, 7)
            }

            Divider().overlay(StudioPalette.border)

            if filtered.isEmpty {
                ContentUnavailableView("暂无字幕", systemImage: "captions.bubble")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 3) {
                        ForEach(filtered, id: \.element.id) { idx, cap in
                            CaptionContentRow(
                                number: idx + 1,
                                caption: cap,
                                isSelected: value?.id == cap.id,
                                onSelect: { selectCaption(cap.id) },
                                onCommit: commit,
                                onRemove: { remove(cap.id) }
                            )
                        }
                    }
                    .padding(.horizontal, 6).padding(.vertical, 8)
                }
            }
        }
    }

    private var canMergeSelectedWithNext: Bool {
        guard let cur = value,
              let idx = allCaptions.firstIndex(where: { $0.id == cur.id }) else { return false }
        return idx + 1 < allCaptions.count
    }

    private func splitSelectedCaption() {
        guard let cur = value,
              let idx = allCaptions.firstIndex(where: { $0.id == cur.id }) else { return }
        let dur = cur.end - cur.start
        guard dur >= 0.2 else { return }
        let mid = cur.start + dur / 2
        let text = cur.text
        let splitIdx = text.index(text.startIndex, offsetBy: max(1, text.count / 2))
        let leftText = String(text[..<splitIdx]).trimmingCharacters(in: .whitespaces)
        let rightText = String(text[splitIdx...]).trimmingCharacters(in: .whitespaces)
        var left = cur
        left.end = mid
        left.text = leftText.isEmpty ? text : leftText
        let right = Caption(start: mid, end: cur.end, text: rightText.isEmpty ? text : rightText)
        var next = allCaptions
        next.replaceSubrange(idx...idx, with: [left, right])
        commitAll(next)
        selectCaption(left.id)
    }

    private func mergeSelectedWithNext() {
        guard let cur = value,
              let idx = allCaptions.firstIndex(where: { $0.id == cur.id }),
              idx + 1 < allCaptions.count else { return }
        let nextCap = allCaptions[idx + 1]
        var merged = cur
        merged.end = max(cur.end, nextCap.end)
        let sep = cur.text.last?.isASCII == true && nextCap.text.first?.isASCII == true ? " " : ""
        merged.text = cur.text + sep + nextCap.text
        var list = allCaptions
        list.replaceSubrange(idx...(idx + 1), with: [merged])
        commitAll(list)
        selectCaption(merged.id)
    }

    private func batchReplaceCaptions() {
        guard !searchQuery.isEmpty else { return }
        let updated = allCaptions.map { cap -> Caption in
            var copy = cap
            copy.text = cap.text.replacingOccurrences(of: searchQuery, with: replaceQuery)
            return copy
        }
        commitAll(updated)
    }

    private func toggleChineseScript() {
        let transform = StringTransform(rawValue: isTraditional ? "Hant-Hans" : "Hans-Hant")
        let converted = allCaptions.map { cap -> Caption in
            var copy = cap
            copy.text = cap.text.applyingTransform(transform, reverse: false) ?? cap.text
            return copy
        }
        isTraditional.toggle()
        commitAll(converted)
    }

    private func swatchColor(for opt: CaptionStyle.TextColor) -> Color {
        switch opt {
        case .auto: return Color.white.opacity(0.45)
        case .white: return .white
        case .yellow: return Color(red: 1.0, green: 0.86, blue: 0.20)
        case .orange: return Color(red: 1.0, green: 0.58, blue: 0.22)
        case .cyan: return Color(red: 0.35, green: 0.94, blue: 1.0)
        case .pink: return Color(red: 1.0, green: 0.48, blue: 0.78)
        case .green: return Color(red: 0.42, green: 0.96, blue: 0.58)
        }
    }
}

private struct CaptionContentRow: View {
    let number: Int
    let caption: Caption
    let isSelected: Bool
    let onSelect: () -> Void
    let onCommit: (Caption) -> Void
    let onRemove: () -> Void

    @State private var draft: String
    @State private var hovering = false
    @FocusState private var fieldFocused: Bool

    init(number: Int, caption: Caption, isSelected: Bool,
         onSelect: @escaping () -> Void, onCommit: @escaping (Caption) -> Void, onRemove: @escaping () -> Void) {
        self.number = number
        self.caption = caption
        self.isSelected = isSelected
        self.onSelect = onSelect
        self.onCommit = onCommit
        self.onRemove = onRemove
        _draft = State(initialValue: caption.text)
    }

    private var activeEditing: Bool { fieldFocused || isSelected }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("\(number)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(activeEditing ? .primary : .secondary)
                .frame(width: 28, alignment: .trailing)

            TextField("字幕内容", text: $draft)
                .textFieldStyle(.plain)
                .font(.callout)
                .focused($fieldFocused)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(activeEditing ? StudioPalette.panel : Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(activeEditing ? Color.primary.opacity(0.45) : Color.clear, lineWidth: 1)
                )
                .onSubmit {
                    saveIfChanged()
                    fieldFocused = false
                }
                .onChange(of: fieldFocused) { _, focused in
                    if focused {
                        onSelect()
                    } else {
                        saveIfChanged()
                    }
                }
                .onChange(of: draft) { _, newValue in
                    let nonEmpty = !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    if nonEmpty && newValue != caption.text {
                        var updated = caption
                        updated.text = newValue
                        onCommit(updated)
                    }
                }

            Button(role: .destructive, action: onRemove) {
                Image(systemName: "trash")
                    .font(.caption)
                    .foregroundStyle(activeEditing ? Color.primary.opacity(0.75) : Color.secondary.opacity(0.55))
            }
            .buttonStyle(.borderless)
            .opacity(activeEditing || hovering ? 1 : 0)
            .allowsHitTesting(activeEditing || hovering)
            .help("删除此条字幕")
        }
        .padding(.horizontal, 4).padding(.vertical, 2)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onTapGesture {
            onSelect()
            fieldFocused = true
        }
        .onChange(of: caption.text) { _, next in
            if !fieldFocused && draft != next { draft = next }
        }
    }

    private func saveIfChanged() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            draft = caption.text
            return
        }
        guard trimmed != caption.text else { return }
        var updated = caption
        updated.text = trimmed
        onCommit(updated)
    }
}

/// Interactive Script-Based Editing ("删字即删片") pane aligned with ChatCut's Transcript tab.
struct TranscriptScriptPane: View {
    var clip: Clip?
    var transcripts: [TimedTranscript]
    var seek: (Double) -> Void
    var startTranscribe: (Clip, String) -> Void
    var generateCaptions: (Clip, [TimedTranscript.Segment]) -> Void
    var cutSelectedSentences: (Clip, [CutRange]) -> Void
    var openASRSettings: () -> Void = {}

    @AppStorage("asrEngine") private var savedASREngine = ASREngineChoice.bailian.rawValue
    @AppStorage(BailianASRConfig.modelKey) private var savedBailianModel = BailianASRConfig.defaultModel

    private enum DisplayMode: String, CaseIterable {
        case paragraph = "段落视图"
        case sentence = "逐句视图"
        case word = "逐词删剪"
    }

    @State private var search = ""
    @State private var markedForCut: Set<Int> = []
    @State private var displayMode: DisplayMode = .paragraph
    @State private var showPauses = true
    @State private var markedWordsForCut: Set<Int> = []

    private var wordMode: Bool { displayMode == .word }

    private var paragraphs: [[TimedTranscript.Segment]] {
        guard !sentences.isEmpty else { return [] }
        var groups: [[TimedTranscript.Segment]] = []
        var current: [TimedTranscript.Segment] = []
        var charCount = 0
        for seg in sentences {
            let gap = current.last.map { seg.start - $0.end } ?? 0
            if !current.isEmpty && (gap > 1.2 || charCount >= 110) {
                groups.append(current)
                current = []
                charCount = 0
            }
            current.append(seg)
            charCount += seg.text.count
        }
        if !current.isEmpty { groups.append(current) }
        return groups
    }

    private static let fillerWordSet: Set<String> = [
        "嗯", "啊", "呃", "哦", "那个", "就是", "然后", "其实", "就是说", "对吧",
        "um", "uh", "er", "ah", "like"
    ]

    private var sentences: [TimedTranscript.Segment] {
        guard let clip, let transcript = transcripts.first(where: { $0.source == clip.url }) else { return [] }
        return transcript.groupedTimelineSentences(for: clip)
    }

    private var wordSegments: [TimedTranscript.Segment] {
        guard let clip, let transcript = transcripts.first(where: { $0.source == clip.url }) else { return [] }
        return transcript.timelineSegments(for: clip)
    }

    private var totalMarkedDuration: Double {
        if wordMode {
            return markedWordsForCut.compactMap { wordSegments.indices.contains($0) ? wordSegments[$0] : nil }
                .reduce(0.0) { $0 + ($1.end - $1.start) }
        }
        return markedForCut.compactMap { sentences.indices.contains($0) ? sentences[$0] : nil }
            .reduce(0.0) { $0 + ($1.end - $1.start) }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let clip {
                HStack(spacing: 6) {
                    Image(systemName: "waveform.badge.mic").foregroundStyle(StudioPalette.accent)
                    Text(clip.name).font(.caption.weight(.semibold)).lineLimit(1)
                    Spacer()
                    Button {
                        openASRSettings()
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "gearshape").font(.system(size: 10))
                            Text(savedASREngine == ASREngineChoice.apple.rawValue ? "系统" : "百炼")
                                .font(.caption2.weight(.medium))
                        }
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(StudioPalette.elevated, in: Capsule())
                        .foregroundStyle(savedASREngine == ASREngineChoice.apple.rawValue ? .secondary : StudioPalette.accent)
                    }
                    .buttonStyle(.plain)
                    .help("配置语音转写引擎（阿里百炼 API Key / Workspace ID）")
                    Menu("识别语言") {
                        Button("自动识别（中英推荐）") { startTranscribe(clip, "auto") }
                        Button("普通话（简体）") { startTranscribe(clip, "zh-CN") }
                        Button("英语") { startTranscribe(clip, "en-US") }
                        Button("日语") { startTranscribe(clip, "ja-JP") }
                        Divider()
                        Button("语音转写引擎与阿里百炼配置…", systemImage: "gearshape") { openASRSettings() }
                    }
                    .controlSize(.mini)
                    .fixedSize()
                }
                .padding(8)
                Divider().overlay(StudioPalette.border)

                if sentences.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "text.word.spacing")
                            .font(.system(size: 28, weight: .light)).foregroundStyle(.secondary)
                        Text("开启「删字即删片」文字稿剪辑")
                            .font(.callout.weight(.semibold))
                        if savedASREngine != ASREngineChoice.apple.rawValue && !BailianASRConfig.load().isConfigured {
                            Text("已选择阿里百炼云端 ASR，请先配置 API Key（及可选 Workspace ID）以开启词级时间戳与说话人分离。")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            Button("配置阿里百炼 API Key…", systemImage: "key.fill") { openASRSettings() }
                                .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                                .controlSize(.small)
                        } else {
                            Text(savedASREngine == ASREngineChoice.apple.rawValue
                                 ? "当前引擎：macOS 系统听写。转写后可直接划掉废话句子一键波纹剪除，或生成精排字幕。"
                                 : "当前引擎：阿里百炼云端 ASR（\(savedBailianModel.isEmpty ? BailianASRConfig.defaultModel : savedBailianModel)），支持词级时间戳与说话人分离。")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            HStack {
                                Button("自动识别") { startTranscribe(clip, "auto") }
                                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                                Button("普通话") { startTranscribe(clip, "zh-CN") }
                                    .buttonStyle(.bordered)
                                Button("英语") { startTranscribe(clip, "en-US") }
                                    .buttonStyle(.bordered)
                            }.controlSize(.small)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    HStack(spacing: 8) {
                        Button {
                            showPauses.toggle()
                        } label: {
                            Label("停顿", systemImage: "stopwatch")
                                .font(.caption2.weight(.medium))
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(showPauses ? StudioPalette.accent.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 5))
                                .foregroundStyle(showPauses ? StudioPalette.accent : .secondary)
                        }
                        .buttonStyle(.plain)
                        .help("显示或隐藏段落间的停顿时长标记")

                        Menu {
                            ForEach(DisplayMode.allCases, id: \.self) { mode in
                                Button {
                                    displayMode = mode
                                } label: {
                                    Label(mode.rawValue, systemImage: displayMode == mode ? "checkmark" : "text.alignleft")
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Text(displayMode.rawValue).font(.caption2.weight(.medium))
                                Image(systemName: "chevron.down").font(.system(size: 8.5))
                            }
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()

                        Spacer()

                        if !sentences.isEmpty {
                            Button("生成字幕") {
                                generateCaptions(clip, sentences)
                            }
                            .buttonStyle(.bordered).controlSize(.mini)
                        }
                    }
                    .padding(.horizontal, 8).padding(.vertical, 6)

                    if displayMode != .paragraph {
                        HStack(spacing: 6) {
                            Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                            TextField("查找台词关键词…", text: $search).textFieldStyle(.plain).font(.caption)
                        }
                        .padding(.horizontal, 8).padding(.bottom, 6)
                    }
                    if wordMode {
                        HStack(spacing: 6) {
                            Text("点击单个词划除，⌥+点击跳转播放")
                                .font(.caption2).foregroundStyle(.secondary)
                            Spacer()
                            Button("一键标出口癖词") {
                                for (idx, seg) in wordSegments.enumerated() {
                                    let norm = seg.text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                                    if Self.fillerWordSet.contains(norm) {
                                        markedWordsForCut.insert(idx)
                                    }
                                }
                            }
                            .buttonStyle(.bordered).controlSize(.mini)
                        }
                        .padding(.horizontal, 8).padding(.bottom, 5)
                    }
                    Divider().overlay(StudioPalette.border)

                    ScrollView {
                        switch displayMode {
                        case .paragraph:
                            paragraphProseView
                        case .word:
                            wordGridView
                        case .sentence:
                            LazyVStack(spacing: 4) {
                                ForEach(Array(sentences.enumerated()), id: \.offset) { idx, line in
                                    if search.isEmpty || line.text.localizedCaseInsensitiveContains(search) {
                                        sentenceRow(index: idx, line: line)
                                    }
                                }
                            }.padding(7)
                        }
                    }

                    let activeCount = wordMode ? markedWordsForCut.count : markedForCut.count
                    if activeCount > 0 {
                        Divider().overlay(StudioPalette.border)
                        HStack {
                            Text(String(format: "已划除 %d %@（缩短 %.2fs）", activeCount, wordMode ? "词" : "句", totalMarkedDuration))
                                .font(.caption2.weight(.medium)).foregroundStyle(.red)
                            Spacer()
                            Button("清空") {
                                markedForCut.removeAll()
                                markedWordsForCut.removeAll()
                            }
                            .buttonStyle(.borderless).font(.caption2)
                            Button("应用删词剪辑") {
                                let ranges: [CutRange]
                                if wordMode {
                                    ranges = markedWordsForCut.sorted().compactMap { idx -> CutRange? in
                                        guard wordSegments.indices.contains(idx) else { return nil }
                                        return CutRange(start: wordSegments[idx].start, end: wordSegments[idx].end)
                                    }
                                    markedWordsForCut.removeAll()
                                } else {
                                    ranges = markedForCut.sorted().compactMap { idx -> CutRange? in
                                        guard sentences.indices.contains(idx) else { return nil }
                                        return CutRange(start: sentences[idx].start, end: sentences[idx].end)
                                    }
                                    markedForCut.removeAll()
                                }
                                cutSelectedSentences(clip, ranges)
                            }
                            .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                            .controlSize(.mini)
                        }
                        .padding(8)
                        .background(StudioPalette.elevated)
                    }
                }
            } else {
                ContentUnavailableView("请先在时间线选中一段音视频", systemImage: "text.alignleft",
                                       description: Text("选中口播或访谈片段后，可在此按文字划句剪辑"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(StudioPalette.panel)
        .onChange(of: clip?.id) {
            markedForCut.removeAll()
            markedWordsForCut.removeAll()
        }
    }

    private var paragraphProseView: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { pIdx, group in
                let text = group.map(\.text).joined(separator: "")
                let firstStart = group.first?.start ?? 0
                VStack(alignment: .leading, spacing: 5) {
                    if showPauses && pIdx > 0, let prevEnd = paragraphs[pIdx - 1].last?.end {
                        let pause = max(0, firstStart - prevEnd)
                        if pause >= 0.4 {
                            HStack(spacing: 4) {
                                Image(systemName: "stopwatch").font(.system(size: 9))
                                Text(String(format: "停顿 %.1fs", pause)).font(.system(size: 10, weight: .medium).monospacedDigit())
                            }
                            .foregroundStyle(StudioPalette.accent.opacity(0.85))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(StudioPalette.accent.opacity(0.10), in: Capsule())
                        }
                    }
                    Text(text)
                        .font(.system(size: 14, weight: .regular))
                        .lineSpacing(7)
                        .foregroundStyle(.primary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture { seek(firstStart) }
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
    }

    private var wordGridView: some View {
        let items = Array(wordSegments.enumerated())
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 48), spacing: 4)], alignment: .leading, spacing: 5) {
            ForEach(items, id: \.offset) { idx, seg in
                wordChip(index: idx, seg: seg)
            }
        }
        .padding(8)
    }

    private func wordChip(index idx: Int, seg: TimedTranscript.Segment) -> some View {
        let isMarked = markedWordsForCut.contains(idx)
        let norm = seg.text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let isFiller = Self.fillerWordSet.contains(norm)
        let isMatch = !search.isEmpty && seg.text.localizedCaseInsensitiveContains(search)
        let fill: Color = isMarked ? Color.red.opacity(0.22) : (isMatch ? StudioPalette.accent.opacity(0.28) : (isFiller ? Color.orange.opacity(0.18) : StudioPalette.elevated))
        let stroke: Color = isMarked ? Color.red.opacity(0.7) : (isMatch ? StudioPalette.accent : Color.clear)
        return Button {
            if NSEvent.modifierFlags.contains(.option) {
                seek(seg.start)
            } else if isMarked {
                markedWordsForCut.remove(idx)
            } else {
                markedWordsForCut.insert(idx)
            }
        } label: {
            Text(seg.text)
                .font(.caption2.weight(isMatch ? .bold : .regular))
                .strikethrough(isMarked, color: .red)
                .lineLimit(1)
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(fill, in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(stroke, lineWidth: 1))
                .foregroundStyle(isMarked ? .red : .primary)
        }
        .buttonStyle(.plain)
        .help("\(String(format: "%.2fs - %.2fs", seg.start, seg.end))\(isFiller ? " · 口癖词" : "")")
    }

    private func sentenceRow(index: Int, line: TimedTranscript.Segment) -> some View {
        let isCut = markedForCut.contains(index)
        return HStack(alignment: .firstTextBaseline, spacing: 7) {
            Button {
                if isCut { markedForCut.remove(index) }
                else { markedForCut.insert(index) }
            } label: {
                Image(systemName: isCut ? "scissors.circle.fill" : "circle")
                    .foregroundStyle(isCut ? .red : .secondary)
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .help(isCut ? "取消划除此句" : "标记剪除此句对应画面")

            Button {
                seek(line.start)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(String(format: "%02d:%04.1f", Int(line.start) / 60, line.start.truncatingRemainder(dividingBy: 60)))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    if let speaker = line.speaker, !speaker.isEmpty {
                        Text(speaker)
                            .font(.system(size: 9.5, weight: .semibold))
                            .padding(.horizontal, 5).padding(.vertical, 1)
                            .background(StudioPalette.accent.opacity(0.18), in: Capsule())
                            .foregroundStyle(StudioPalette.accent)
                    }
                    Text(line.text)
                        .font(.callout)
                        .strikethrough(isCut, color: .red)
                        .foregroundStyle(isCut ? .secondary : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(isCut ? Color.red.opacity(0.10) : StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - ASR Engine & Alibaba Bailian (DashScope) Settings Sheet

struct ASRSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("asrEngine") private var savedEngine = ASREngineChoice.bailian.rawValue
    @AppStorage(BailianASRConfig.apiKeyKey) private var apiKey = ""
    @AppStorage(BailianASRConfig.workspaceIDKey) private var workspaceID = ""
    @AppStorage(BailianASRConfig.baseURLKey) private var baseURL = BailianASRConfig.defaultBaseURL
    @AppStorage(BailianASRConfig.modelKey) private var model = BailianASRConfig.defaultModel
    @AppStorage(BailianASRConfig.diarizationKey) private var diarizationEnabled = true
    @AppStorage(BailianASRConfig.waveformAlignKey) private var waveformAlignEnabled = true

    @State private var revealKey = false
    @State private var testing = false
    @State private var testStatus: (ok: Bool, message: String)?

    private var engineChoice: Binding<ASREngineChoice> {
        Binding(
            get: { ASREngineChoice(rawValue: savedEngine) ?? .bailian },
            set: { savedEngine = $0.rawValue }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "waveform.badge.mic")
                    .font(.title3)
                    .foregroundStyle(StudioPalette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("语音转写引擎与阿里百炼配置").font(.headline)
                    Text("配置阿里百炼（DashScope）API Key 与 Workspace ID，对齐原版词级时间戳与说话人分离体验。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }

            Divider().overlay(StudioPalette.border)

            Picker("当前语音识别引擎", selection: engineChoice) {
                ForEach(ASREngineChoice.allCases) { item in
                    Text(item.label).tag(item)
                }
            }
            .pickerStyle(.radioGroup)

            if engineChoice.wrappedValue == .bailian {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("API Key（DASHSCOPE_API_KEY）").font(.caption.weight(.semibold))
                            Spacer()
                            if !BailianASRConfig.envAPIKey.isEmpty && apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Text("已检测到系统环境变量").font(.caption2).foregroundStyle(.green)
                            }
                        }
                        HStack(spacing: 6) {
                            Group {
                                if revealKey {
                                    TextField("sk-...", text: $apiKey)
                                } else {
                                    SecureField("sk-...（留空将自动读取环境变量 DASHSCOPE_API_KEY）", text: $apiKey)
                                }
                            }
                            .textFieldStyle(.roundedBorder)
                            Button {
                                revealKey.toggle()
                            } label: {
                                Image(systemName: revealKey ? "eye.slash" : "eye")
                            }
                            .buttonStyle(.borderless)
                            .help(revealKey ? "隐藏 API Key" : "显示 API Key")
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Workspace ID（X-DashScope-WorkSpace，可选）").font(.caption.weight(.semibold))
                            Spacer()
                            if !BailianASRConfig.envWorkspaceID.isEmpty && workspaceID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Text("已检测到系统环境变量").font(.caption2).foregroundStyle(.green)
                            }
                        }
                        TextField("ws-xxxx（若使用子业务空间请填写，默认空间可留空）", text: $workspaceID)
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("地域与接口地址（Base URL）").font(.caption.weight(.semibold))
                            Spacer()
                            Button("北京（中国内地）") { baseURL = BailianASRConfig.defaultBaseURL }
                                .buttonStyle(.link).font(.caption2)
                            Button("新加坡（国际）") { baseURL = BailianASRConfig.intlBaseURL }
                                .buttonStyle(.link).font(.caption2)
                        }
                        TextField("https://dashscope.aliyuncs.com", text: $baseURL)
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("语音识别模型").font(.caption.weight(.semibold))
                            Spacer()
                            ForEach(["paraformer-v2", "paraformer-mtl-v1", "fun-asr"], id: \.self) { preset in
                                Button(preset) { model = preset }
                                    .buttonStyle(.link).font(.caption2)
                            }
                        }
                        TextField("paraformer-v2", text: $model)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack(spacing: 16) {
                        Toggle("启用说话人分离（访谈/多人）", isOn: $diarizationEnabled)
                        Toggle("波形能量谷值精修切口", isOn: $waveformAlignEnabled)
                    }
                    .font(.caption)

                    HStack(spacing: 8) {
                        Button {
                            runConnectionTest()
                        } label: {
                            HStack(spacing: 5) {
                                if testing { ProgressView().controlSize(.mini) }
                                Text(testing ? "正在测试…" : "测试连通性")
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(testing)

                        if let testStatus {
                            Text(testStatus.message)
                                .font(.caption2)
                                .foregroundStyle(testStatus.ok ? .green : .orange)
                                .lineLimit(2)
                        }
                    }
                }
                .padding(12)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border))
            }

            HStack {
                Text("配置仅保存在本机 UserDefaults，不会上传至第三方。")
                    .font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button("完成") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 520)
        .background(StudioPalette.panel)
        .preferredColorScheme(.dark)
    }

    private func runConnectionTest() {
        testing = true
        testStatus = nil
        let cfg = BailianASRConfig(
            apiKey: apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? BailianASRConfig.envAPIKey : apiKey,
            workspaceID: workspaceID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? BailianASRConfig.envWorkspaceID : workspaceID,
            baseURL: baseURL,
            model: model,
            diarizationEnabled: diarizationEnabled,
            waveformAlignmentEnabled: waveformAlignEnabled
        )
        Task {
            do {
                let message = try await BailianASRConfig.testConnection(config: cfg)
                await MainActor.run {
                    testStatus = (true, message)
                    testing = false
                }
            } catch {
                await MainActor.run {
                    testStatus = (false, error.localizedDescription)
                    testing = false
                }
            }
        }
    }
}

struct GlobalSoundAsset: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var url: URL
    var kind: String // "sfx" or "music"
}

enum GlobalSoundLibraryStore {
    private static let key = "winure.globalSoundLibrary.v1"

    static func load() -> [GlobalSoundAsset] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([GlobalSoundAsset].self, from: data) else { return [] }
        return decoded.filter { FileManager.default.fileExists(atPath: $0.url.path) }
    }

    static func save(_ items: [GlobalSoundAsset]) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

/// Pure-Swift offline PCM WAV synthesizer providing 24 broadcast & editing SFX out-of-the-box.
enum BuiltinSFXSynthesizer {
    struct Item: Identifiable {
        let id: String
        let title: String
        let category: String
        let tags: String
        let duration: Double
        let icon: String
        let color: Color
    }

    static let categories = ["全部", "转场", "提示与气泡", "氛围与冲击", "拟音与综艺"]

    static let catalog: [Item] = [
        // 转场 (6)
        Item(id: "whoosh-sweep", title: "Whoosh 扫音", category: "转场", tags: "转场 · 运镜 · 流畅", duration: 0.9, icon: "wind", color: .cyan),
        Item(id: "fast-swish", title: "Swish 疾风掠过", category: "转场", tags: "快速切换 · 挥手 · 轻盈", duration: 0.45, icon: "tornado", color: .teal),
        Item(id: "page-turn", title: "翻页纸张声", category: "转场", tags: "翻页 · 章节 · 文档", duration: 0.55, icon: "book.pages", color: .brown),
        Item(id: "tape-rewind", title: "磁带倒带声", category: "转场", tags: "倒放 · 回忆 · 复古", duration: 0.95, icon: "backward.fill", color: .indigo),
        Item(id: "glitch-zap", title: "Glitch 电流故障", category: "转场", tags: "科技 · 故障 · 冲击", duration: 0.65, icon: "bolt.fill", color: .pink),
        Item(id: "digital-slide", title: "数字滑屏转场", category: "转场", tags: "UI · 卡片切换 · 现代", duration: 0.42, icon: "rectangle.righthalf.inset.filled.arrow.right", color: .blue),

        // 提示与气泡 (7)
        Item(id: "ui-pop", title: "Pop 弹出提示", category: "提示与气泡", tags: "字卡 · 气泡 · 轻快", duration: 0.35, icon: "bubble.middle.bottom.fill", color: .mint),
        Item(id: "double-pop", title: "双连气泡弹出", category: "提示与气泡", tags: "弹幕 · 对话 · 俏皮", duration: 0.55, icon: "bubble.left.and.bubble.right.fill", color: .green),
        Item(id: "bright-ding", title: "Ding 清脆叮声", category: "提示与气泡", tags: "重点 · 提示 · 干货", duration: 1.35, icon: "bell.fill", color: .yellow),
        Item(id: "soft-chime", title: "柔和提示和弦", category: "提示与气泡", tags: "总结 · 金句 · 温暖", duration: 1.6, icon: "sparkles", color: .orange),
        Item(id: "message-ping", title: "消息叮咚提醒", category: "提示与气泡", tags: "通知 · 微信感 · 互动", duration: 0.65, icon: "app.badge.fill", color: .cyan),
        Item(id: "level-up", title: "升级三连音", category: "提示与气泡", tags: "成就 · 加分 · 进阶", duration: 0.85, icon: "arrow.up.circle.fill", color: .mint),
        Item(id: "error-buzz", title: "错误避坑蜂鸣", category: "提示与气泡", tags: "反例 · 警告 · 吐槽", duration: 0.55, icon: "xmark.octagon.fill", color: .red),

        // 氛围与冲击 (6)
        Item(id: "taiko-hit", title: "Taiko 重鼓击", category: "氛围与冲击", tags: "重击 · 鼓点 · 开场", duration: 1.8, icon: "drum.fill", color: .orange),
        Item(id: "sub-boom", title: "Boom 电影重低音", category: "氛围与冲击", tags: "片头 · 震撼 · 纪录片", duration: 2.3, icon: "waveform.path.ecg", color: .red),
        Item(id: "cinematic-riser", title: "Riser 氛围上扬", category: "氛围与冲击", tags: "悬念 · 铺垫 · 电影感", duration: 2.5, icon: "chart.line.uptrend.xyaxis", color: .purple),
        Item(id: "reverse-swell", title: "反向吸气铺垫", category: "氛围与冲击", tags: "衔接 · 转折 · 呼吸感", duration: 1.4, icon: "waveform.badge.plus", color: .indigo),
        Item(id: "bass-drop", title: "低频下潜重击", category: "氛围与冲击", tags: "卡点 · 反转 · 冲击", duration: 1.5, icon: "arrow.down.to.line.compact", color: .pink),
        Item(id: "heartbeat-thump", title: "心跳紧张节奏", category: "氛围与冲击", tags: "悬疑 · 紧张 · 故事感", duration: 1.9, icon: "heart.fill", color: .red),

        // 拟音与综艺 (5)
        Item(id: "camera-click", title: "Click 机械快门", category: "拟音与综艺", tags: "定格 · 截图 · 清脆", duration: 0.35, icon: "camera.shutter.button.fill", color: .blue),
        Item(id: "keyboard-type", title: "机械键盘打字", category: "拟音与综艺", tags: "字幕 · 科技 · 办公", duration: 1.2, icon: "keyboard.fill", color: .gray),
        Item(id: "cash-register", title: "收银机叮铃", category: "拟音与综艺", tags: "省钱 · 赚钱 · 财经", duration: 0.95, icon: "dollarsign.circle.fill", color: .yellow),
        Item(id: "comic-boing", title: "综艺弹簧音效", category: "拟音与综艺", tags: "搞笑 · Q弹 · 综艺", duration: 0.75, icon: "face.smiling.inverse", color: .orange),
        Item(id: "clock-tick", title: "时钟滴答倒计时", category: "拟音与综艺", tags: "倒计时 · 思考 · 节奏", duration: 1.6, icon: "timer", color: .teal)
    ]

    private static var activePreviewSound: NSSound?

    static func audition(_ item: Item) {
        guard let url = try? materialize(item) else { return }
        activePreviewSound?.stop()
        let snd = NSSound(contentsOf: url, byReference: true)
        activePreviewSound = snd
        snd?.play()
    }

    static func materialize(_ item: Item) throws -> URL {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("WinureChatCut/BuiltinSFX_v2", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("\(item.id).wav")
        if FileManager.default.fileExists(atPath: url.path) { return url }

        let sr = 44_100
        let count = Int(Double(sr) * item.duration)
        var samples = [Int16](repeating: 0, count: count)
        var seed: UInt64 = 0x9E3779B97F4A7C15 ^ UInt64(item.id.hashValue & 0x7FFF_FFFF)
        func nextNoise() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return (Double(Int64(bitPattern: seed) >> 33) / Double(Int32.max))
        }
        var lp = 0.0
        var lp2 = 0.0
        var phase = 0.0
        for i in 0..<count {
            let t = Double(i) / Double(sr)
            let p = t / max(0.01, item.duration)
            var v = 0.0
            switch item.id {
            case "taiko-hit":
                let freq = 115.0 * exp(-t * 5.5) + 42.0
                let env = exp(-t * 3.2) * min(1.0, t * 220.0)
                v = (sin(2 * .pi * freq * t) * 0.85 + nextNoise() * 0.35 * exp(-t * 28.0)) * env
            case "whoosh-sweep":
                let env = sin(p * .pi)
                let cutoff = 0.03 + 0.25 * sin(p * .pi)
                lp += cutoff * (nextNoise() - lp)
                v = lp * env * 1.45
            case "fast-swish":
                let env = pow(sin(p * .pi), 1.3)
                let cutoff = 0.08 + 0.42 * sin(p * .pi)
                let n = nextNoise()
                lp += cutoff * (n - lp)
                lp2 += 0.04 * (lp - lp2)
                v = (lp - lp2) * env * 2.1
            case "page-turn":
                let env = sin(p * .pi) * (0.65 + 0.35 * sin(p * 14.0))
                let n = nextNoise()
                lp += 0.35 * (n - lp)
                lp2 += 0.08 * (lp - lp2)
                v = (lp - lp2) * env * 1.7
            case "tape-rewind":
                let freq = 220.0 + 1650.0 * pow(p, 1.4) + 180.0 * sin(2 * .pi * 24.0 * t)
                phase += 2 * .pi * freq / Double(sr)
                let env = sin(p * .pi) * 0.85
                v = (sin(phase) * 0.55 + (sin(phase * 2.0) * 0.25) + nextNoise() * 0.15) * env
            case "digital-slide":
                let freq = 320.0 + 980.0 * (1.0 - exp(-t * 14.0))
                phase += 2 * .pi * freq / Double(sr)
                let env = sin(p * .pi) * exp(-t * 3.5)
                v = (sin(phase) * 0.7 + sin(phase * 1.5) * 0.22) * env
            case "ui-pop":
                let freq = 260.0 + 480.0 * exp(-t * 24.0)
                let env = exp(-t * 14.0) * min(1.0, t * 400.0)
                v = sin(2 * .pi * freq * t) * env * 0.85
            case "double-pop":
                let b1 = t < 0.22 ? sin(2 * .pi * (280.0 + 420.0 * exp(-t * 26.0)) * t) * exp(-t * 18.0) : 0
                let t2 = t - 0.18
                let b2 = t2 >= 0 ? sin(2 * .pi * (380.0 + 540.0 * exp(-t2 * 24.0)) * t2) * exp(-t2 * 15.0) : 0
                v = (b1 * 0.75 + b2 * 0.85) * min(1.0, t * 400.0)
            case "bright-ding":
                let env = exp(-t * 2.8) * min(1.0, t * 300.0)
                v = (sin(2 * .pi * 1046.5 * t) * 0.6 + sin(2 * .pi * 2093.0 * t) * 0.28 + sin(2 * .pi * 3136.0 * t) * 0.12) * env
            case "soft-chime":
                let env = exp(-t * 2.1) * min(1.0, t * 120.0)
                let n1 = sin(2 * .pi * 523.25 * t) * 0.35
                let n2 = sin(2 * .pi * 659.25 * t) * 0.28
                let n3 = sin(2 * .pi * 783.99 * t) * 0.24
                let n4 = sin(2 * .pi * 1046.5 * t) * 0.16 * exp(-t * 1.2)
                v = (n1 + n2 + n3 + n4) * env
            case "message-ping":
                let e1 = exp(-t * 11.0) * min(1.0, t * 350.0)
                let t2 = max(0, t - 0.13)
                let e2 = t >= 0.13 ? exp(-t2 * 7.5) * min(1.0, t2 * 350.0) : 0
                v = sin(2 * .pi * 880.0 * t) * e1 * 0.65 + sin(2 * .pi * 1318.5 * t2) * e2 * 0.75
            case "level-up":
                let step = Int(t / 0.16)
                let freqs = [523.25, 659.25, 783.99, 1046.5]
                let f = freqs[min(step, freqs.count - 1)]
                let lt = t - Double(min(step, freqs.count - 1)) * 0.16
                let env = exp(-lt * (step >= 3 ? 4.5 : 9.0)) * min(1.0, lt * 350.0)
                v = (sin(2 * .pi * f * lt) * 0.7 + sin(2 * .pi * f * 2.0 * lt) * 0.22) * env
            case "error-buzz":
                let env = (t < 0.2 ? 1.0 : (t > 0.26 && t < 0.48 ? 0.9 : 0.0)) * min(1.0, t * 250.0)
                let s1 = sin(2 * .pi * 165.0 * t) >= 0 ? 0.45 : -0.45
                let s2 = sin(2 * .pi * 155.0 * t) * 0.4
                v = (s1 + s2) * env * 0.65
            case "cinematic-riser":
                let freq = 75.0 + 520.0 * p * p
                let env = pow(p, 1.8) * (p > 0.96 ? max(0, (1 - p) / 0.04) : 1.0)
                lp += 0.08 * (nextNoise() - lp)
                v = (sin(2 * .pi * freq * t) * 0.55 + lp * 0.45) * env
            case "reverse-swell":
                let env = pow(p, 2.6) * (p > 0.95 ? max(0, (1 - p) / 0.05) : 1.0)
                lp += (0.04 + 0.30 * p) * (nextNoise() - lp)
                v = (lp * 0.9 + sin(2 * .pi * (180.0 + 320.0 * p) * t) * 0.3) * env * 1.1
            case "bass-drop":
                let freq = 150.0 * exp(-t * 3.4) + 28.0
                phase += 2 * .pi * freq / Double(sr)
                let env = exp(-t * 2.1) * min(1.0, t * 260.0)
                v = (sin(phase) * 0.92 + nextNoise() * 0.25 * exp(-t * 35.0)) * env
            case "heartbeat-thump":
                let cycle = t.truncatingRemainder(dividingBy: 0.85)
                let b1 = exp(-cycle * 14.0) * sin(2 * .pi * (58.0 * exp(-cycle * 5.0) + 34.0) * cycle)
                let c2 = cycle - 0.20
                let b2 = c2 > 0 ? 0.72 * exp(-c2 * 16.0) * sin(2 * .pi * (52.0 * exp(-c2 * 5.0) + 32.0) * c2) : 0
                v = (b1 + b2) * (1.0 - 0.15 * p) * 0.92
            case "camera-click":
                let env = exp(-t * 55.0) + (t > 0.06 ? 0.55 * exp(-(t - 0.06) * 65.0) : 0)
                v = (nextNoise() * 0.7 + sin(2 * .pi * 1800.0 * t) * 0.3) * env
            case "keyboard-type":
                let slot = t.truncatingRemainder(dividingBy: 0.11)
                let env = exp(-slot * 95.0)
                let clickFreq = 1600.0 + Double(Int(t / 0.11) % 5) * 260.0
                v = (nextNoise() * 0.65 + sin(2 * .pi * clickFreq * slot) * 0.35) * env * (1.0 - 0.2 * p)
            case "cash-register":
                let mech = t < 0.14 ? (nextNoise() * 0.65 * exp(-t * 28.0)) : 0
                let tBell = max(0, t - 0.14)
                let bell = t >= 0.14 ? (sin(2 * .pi * 2349.3 * tBell) * 0.55 + sin(2 * .pi * 3520.0 * tBell) * 0.32) * exp(-tBell * 4.2) : 0
                v = mech + bell
            case "comic-boing":
                let freq = 140.0 + 360.0 * (1.0 - exp(-t * 6.5)) + 95.0 * sin(2 * .pi * 18.0 * t) * exp(-t * 3.5)
                phase += 2 * .pi * freq / Double(sr)
                let env = exp(-t * 3.2) * min(1.0, t * 250.0)
                v = sin(phase) * env * 0.88
            case "clock-tick":
                let beat = t.truncatingRemainder(dividingBy: 0.5)
                let isTock = Int(t / 0.5) % 2 == 1
                let f = isTock ? 1450.0 : 1950.0
                let env = exp(-beat * 90.0)
                v = (sin(2 * .pi * f * beat) * 0.55 + nextNoise() * 0.45) * env
            case "glitch-zap":
                let gate = ((i / 1400) % 2 == 0) ? 1.0 : 0.15
                let freq = 220.0 + Double((i / 900) % 7) * 190.0
                v = (sin(2 * .pi * freq * t) * 0.45 + nextNoise() * 0.4) * gate * (1.0 - p)
            default: // sub-boom
                let freq = 82.0 * exp(-t * 1.9) + 32.0
                let env = exp(-t * 1.6) * min(1.0, t * 140.0)
                v = sin(2 * .pi * freq * t) * env * 0.92
            }
            samples[i] = Int16(max(-32767, min(32767, Int(v * 28000.0))))
        }

        var data = Data()
        let dataSize = UInt32(count * 2)
        func appendLE<T: FixedWidthInteger>(_ val: T) {
            var le = val.littleEndian
            data.append(Data(bytes: &le, count: MemoryLayout<T>.size))
        }
        data.append(contentsOf: "RIFF".utf8); appendLE(UInt32(36) + dataSize)
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8); appendLE(UInt32(16)); appendLE(UInt16(1)); appendLE(UInt16(1))
        appendLE(UInt32(sr)); appendLE(UInt32(sr * 2)); appendLE(UInt16(2)); appendLE(UInt16(16))
        data.append(contentsOf: "data".utf8); appendLE(dataSize)
        samples.withUnsafeBufferPointer { buf in
            data.append(UnsafeBufferPointer(start: UnsafeRawPointer(buf.baseAddress!).assumingMemoryBound(to: UInt8.self), count: Int(dataSize)))
        }
        try data.write(to: url, options: .atomic)
        return url
    }
}

/// Visual Effects, Color Looks, Transitions & Caption Style Library Pane.
struct StudioEffectsLibraryPane: View {
    private enum Category: String, CaseIterable {
        case music = "音乐"
        case sfx = "音效"
        case captions = "文字"
        case effects = "特效"
        case mg = "MG 动画"
        case transitions = "转场"
        case zoom = "缩放"
        case audio = "音频效果"
        case color = "调色 LUT"
    }

    var selectedClip: Clip?
    var captionStyle: CaptionStyle
    var autoDuckBGM: Bool
    var applyFilter: (ColorFilterPreset) -> Void
    var applyTransition: (VideoTransitionPreset) -> Void = { _ in }
    var applyClipTransform: ((inout Clip) -> Void) -> Void = { _ in }
    var applyAudioTransform: ((inout Clip) -> Void) -> Void = { _ in }
    var importSoundToTimeline: (URL) -> Void = { _ in }
    var addMotionGraphic: (MotionGraphicOverlay.Kind) -> Void = { _ in }
    var overlays: [MotionGraphicOverlay] = []
    var removeMotionGraphic: (MotionGraphicOverlay.ID) -> Void = { _ in }
    var applyVerticalBlurAll: (Bool) -> Void
    var applyDissolveAll: () -> Void
    var setAutoDuck: (Bool) -> Void
    var setCaptionStyle: (CaptionStyle) -> Void

    @State private var category: Category = .music
    @State private var musicMood = "热门"
    @State private var sfxCategory = "全部"
    @State private var search = ""
    @State private var globalSounds: [GlobalSoundAsset] = GlobalSoundLibraryStore.load()
    @State private var installedFontFamilies: Set<String> = Set(NSFontManager.shared.availableFontFamilies.map { $0.lowercased() })

    private let musicMoods = ["热门", "口播", "Vlog", "产品介绍", "广告营销", "电影感"]

    private let colorSwatches: [(ColorFilterPreset, Color, Color)] = [
        (.none, .gray, .white),
        (.cinematicTealOrange, .teal, .orange),
        (.warmVintage, .brown, .yellow),
        (.cleanBright, .cyan, .mint),
        (.cyberNeon, .purple, .pink),
        (.noirMono, .black, .gray),
        (.logToRec709, .indigo, .blue),
        (.film70s, .orange, .brown),
        (.moodyCinema, .blue, .black),
        (.warmNostalgia, .yellow, .orange)
    ]

    private let transitionSwatches: [(VideoTransitionPreset, Color, Color, String)] = [
        (.crossDissolve, .orange, .indigo, "square.on.square"),
        (.dipToBlack, .black, .gray, "moon.fill"),
        (.flashWhite, .white, .yellow, "bolt.fill"),
        (.slideLeft, .blue, .cyan, "arrow.left.square"),
        (.slideRight, .teal, .blue, "arrow.right.square"),
        (.slideUp, .purple, .orange, "arrow.up.square"),
        (.zoomIn, .orange, .red, "plus.magnifyingglass"),
        (.wipeLeft, .indigo, .teal, "rectangle.lefthalf.filled"),
        (.circleWipe, .pink, .purple, "circle.inset.filled"),
        (.rackFocusBlur, .cyan, .indigo, "camera.aperture"),
        (.none, .gray, .black, "nosign")
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Top category pills (aligned with ChatCut 资源库)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(Category.allCases, id: \.self) { cat in
                        let active = category == cat
                        Button(cat.rawValue) { category = cat }
                            .buttonStyle(.plain)
                            .font(.caption.weight(active ? .semibold : .regular))
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(active ? StudioPalette.elevated : .clear, in: RoundedRectangle(cornerRadius: 6))
                            .foregroundStyle(active ? .primary : .secondary)
                    }
                }
                .padding(.horizontal, 8).padding(.vertical, 6)
            }

            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass").font(.caption2).foregroundStyle(.secondary)
                TextField("搜索\(category.rawValue)…", text: $search).textFieldStyle(.plain).font(.caption)
            }
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
            .padding(.horizontal, 8).padding(.bottom, 7)

            Divider().overlay(StudioPalette.border)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    switch category {
                    case .music: musicLibrarySection
                    case .sfx: sfxLibrarySection
                    case .captions: captionPresetsGrid
                    case .effects: pixelEffectsGrid
                    case .mg: motionGraphicsGrid
                    case .transitions: transitionsGrid
                    case .zoom: zoomPresetsGrid
                    case .audio: audioEffectsSection
                    case .color: colorGrid
                    }
                }
                .padding(9)
            }
        }
        .background(StudioPalette.panel)
    }

    private var musicLibrarySection: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let userMusic = globalSounds.filter { $0.kind == "music" && (q.isEmpty || $0.name.localizedStandardContains(q)) }
        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(musicMoods, id: \.self) { mood in
                        let active = musicMood == mood
                        Button(mood) { musicMood = mood }
                            .buttonStyle(.plain)
                            .font(.caption2.weight(active ? .semibold : .regular))
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(active ? StudioPalette.elevated : .clear, in: Capsule())
                            .foregroundStyle(active ? .primary : .secondary)
                    }
                }
            }

            HStack {
                Text("我的全局配乐（\(userMusic.count)）").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button {
                    importLocalSounds(kind: "music")
                } label: {
                    Label("导入本地配乐", systemImage: "plus.circle").font(.caption2.weight(.medium))
                }
                .buttonStyle(.bordered).controlSize(.mini)
            }

            if userMusic.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "music.note.list").font(.title3).foregroundStyle(.secondary)
                    Text("导入本地免版权配乐到全局库").font(.caption.weight(.semibold))
                    Text("原版内置音乐为云端流媒体曲库；将常用 BGM 导入此处后，即可像原版一样带波形展示并跨工程一键添加到 A1 音轨。")
                        .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else {
                LazyVStack(spacing: 6) {
                    ForEach(userMusic) { asset in
                        soundListRow(title: asset.name, subtitle: "\(musicMood) · 本地配乐", durationText: "音频", icon: "music.note", tint: .mint) {
                            importSoundToTimeline(asset.url)
                        }
                        .contextMenu {
                            Button("添加到当前时间线音频轨") { importSoundToTimeline(asset.url) }
                            Button("从全局库移除", role: .destructive) {
                                globalSounds.removeAll { $0.id == asset.id }
                                GlobalSoundLibraryStore.save(globalSounds)
                            }
                        }
                    }
                }
            }
        }
    }

    private var sfxLibrarySection: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let builtIns = BuiltinSFXSynthesizer.catalog.filter { item in
            let catOK = sfxCategory == "全部" || item.category == sfxCategory
            let qOK = q.isEmpty || item.title.localizedStandardContains(q) || item.tags.localizedStandardContains(q) || item.category.localizedStandardContains(q)
            return catOK && qOK
        }
        let customSFX = globalSounds.filter { $0.kind == "sfx" && (q.isEmpty || $0.name.localizedStandardContains(q)) }
        return VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(BuiltinSFXSynthesizer.categories, id: \.self) { cat in
                        let active = sfxCategory == cat
                        Button(cat) { sfxCategory = cat }
                            .buttonStyle(.plain)
                            .font(.caption2.weight(active ? .semibold : .regular))
                            .padding(.horizontal, 9).padding(.vertical, 3.5)
                            .background(active ? StudioPalette.elevated : .clear, in: Capsule())
                            .foregroundStyle(active ? .primary : .secondary)
                    }
                }
            }

            HStack {
                Text("内置离线音效（\(builtIns.count) / \(BuiltinSFXSynthesizer.catalog.count)）").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button {
                    importLocalSounds(kind: "sfx")
                } label: {
                    Label("导入本地音效", systemImage: "plus.circle").font(.caption2.weight(.medium))
                }
                .buttonStyle(.bordered).controlSize(.mini)
            }

            LazyVStack(spacing: 6) {
                ForEach(builtIns) { item in
                    soundListRow(
                        title: item.title,
                        subtitle: item.tags,
                        durationText: String(format: "%.1fs", item.duration),
                        icon: item.icon,
                        tint: item.color,
                        onPreview: { BuiltinSFXSynthesizer.audition(item) }
                    ) {
                        if let url = try? BuiltinSFXSynthesizer.materialize(item) {
                            importSoundToTimeline(url)
                        }
                    }
                }
                ForEach(customSFX) { asset in
                    soundListRow(title: asset.name, subtitle: "自定义本地音效", durationText: "SFX", icon: "waveform", tint: StudioPalette.audioTrack) {
                        importSoundToTimeline(asset.url)
                    }
                    .contextMenu {
                        Button("添加到当前时间线音频轨") { importSoundToTimeline(asset.url) }
                        Button("从全局库移除", role: .destructive) {
                            globalSounds.removeAll { $0.id == asset.id }
                            GlobalSoundLibraryStore.save(globalSounds)
                        }
                    }
                }
            }
        }
    }

    private func soundListRow(title: String, subtitle: String, durationText: String, icon: String, tint: Color, onPreview: (() -> Void)? = nil, onAdd: @escaping () -> Void) -> some View {
        let seed = title.count * 3
        let barHeights: [CGFloat] = (0..<14).map { i in CGFloat(5 + ((i * 7 + seed) % 13)) }
        return HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 6)
                .fill(tint.opacity(0.22))
                .frame(width: 28, height: 28)
                .overlay { Image(systemName: icon).font(.caption).foregroundStyle(tint) }

            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.caption.weight(.semibold)).lineLimit(1)
                Text(subtitle).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
            }
            .frame(minWidth: 78, alignment: .leading)

            HStack(spacing: 1.5) {
                ForEach(Array(barHeights.enumerated()), id: \.offset) { _, h in
                    Capsule()
                        .fill(Color.secondary.opacity(0.42))
                        .frame(width: 1.8, height: h)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)

            Text(durationText)
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)

            if let onPreview {
                Button(action: onPreview) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.caption2)
                        .foregroundStyle(tint)
                }
                .buttonStyle(.plain)
                .help("试听音效")
            }

            Button(action: onAdd) {
                Image(systemName: "text.badge.plus")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("添加到当前播放头音频轨")
        }
        .padding(.horizontal, 8).padding(.vertical, 6)
        .background(StudioPalette.elevated.opacity(0.65), in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture(perform: onAdd)
    }

    private static func swatchColor(_ hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else { return StudioPalette.accent }
        return Color(red: Double((value >> 16) & 0xFF) / 255.0,
                     green: Double((value >> 8) & 0xFF) / 255.0,
                     blue: Double(value & 0xFF) / 255.0)
    }

    private var motionGraphicsGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let items = MotionGraphicOverlay.Kind.allCases.filter {
            q.isEmpty || $0.label.localizedStandardContains(q) || $0.defaultTitle.localizedStandardContains(q)
        }
        return VStack(alignment: .leading, spacing: 8) {
            if !overlays.isEmpty {
                Text("时间线中的动效").font(.caption.weight(.medium))
                ForEach(overlays) { overlay in
                    HStack {
                        Text("\(overlay.start, specifier: "%.2f")s · \(overlay.title)").lineLimit(1)
                        Spacer()
                        Button("移除动效", systemImage: "trash") { removeMotionGraphic(overlay.id) }
                            .labelStyle(.iconOnly).help("移除这条动效")
                    }.font(.caption)
                }
                Divider()
            }
            Text("点击在播放头插入动态图形字卡（原生 MG 动画 · \(items.count) 套）").font(.caption2).foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(items) { kind in
                    let accent = Self.swatchColor(kind.defaultAccentHex)
                    Button {
                        addMotionGraphic(kind)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(LinearGradient(colors: [accent.opacity(0.32), Color.black.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(height: 52)
                                .overlay {
                                    VStack(spacing: 3) {
                                        Image(systemName: kind.icon).font(.callout).foregroundStyle(accent)
                                        Text(kind.defaultTitle).font(.system(size: 9.5, weight: .semibold)).foregroundStyle(.white).lineLimit(1)
                                    }
                                    .padding(.horizontal, 5)
                                }
                            Text(kind.label).font(.caption2.weight(.medium)).lineLimit(1)
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(StudioPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func importLocalSounds(kind: String) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio, .mp3, .wav, .aiff, .mpeg4Audio]
        panel.message = kind == "music" ? "选择要收藏到全局配乐库的本地音频文件" : "选择要收藏到全局音效库的本地音效文件"
        guard panel.runModal() == .OK else { return }
        var list = globalSounds
        for url in panel.urls {
            if !list.contains(where: { $0.url == url }) {
                list.insert(GlobalSoundAsset(name: url.deletingPathExtension().lastPathComponent, url: url, kind: kind), at: 0)
            }
        }
        globalSounds = list
        GlobalSoundLibraryStore.save(list)
    }

    private var transitionsGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let items = transitionSwatches.filter { q.isEmpty || $0.0.label.localizedStandardContains(q) }
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(selectedClip != nil ? "点击应用到选中片段" : "点击批量应用到视频轨")
                    .font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button("一键全片叠化", action: applyDissolveAll)
                    .buttonStyle(.link).font(.caption2)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(items, id: \.0.id) { item in
                    let active = (selectedClip?.transitionIn ?? .none) == item.0
                    Button {
                        applyTransition(item.0)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            ZStack {
                                LinearGradient(colors: [item.1.opacity(0.75), item.2.opacity(0.65)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                                Image(systemName: item.3)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.92))
                            }
                            .frame(height: 46)
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                            Text(item.0.label).font(.caption2.weight(.medium)).lineLimit(1)
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var bundledLUTURLs: [URL] {
        (Bundle.main.urls(forResourcesWithExtension: "cube", subdirectory: "LUTs") ?? [])
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    private var colorGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let filmPresets = LocalResourceCatalog.filmColorPresets().filter {
            q.isEmpty || $0.name.localizedStandardContains(q) || $0.subtitle.localizedStandardContains(q)
        }
        let items = colorSwatches.filter { q.isEmpty || $0.0.label.localizedStandardContains(q) }
        let luts = bundledLUTURLs.filter { q.isEmpty || $0.deletingPathExtension().lastPathComponent.localizedStandardContains(q) }
        return VStack(alignment: .leading, spacing: 10) {
            if !filmPresets.isEmpty {
                Text("原版胶片调色预设（ColorPresets · \(filmPresets.count) 套）")
                    .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(filmPresets) { preset in
                        Button {
                            applyClipTransform { clip in
                                clip.colorFilter = preset.colorFilter == .none ? nil : preset.colorFilter
                                clip.exposure = abs(preset.exposure) > 0.005 ? preset.exposure : nil
                                clip.contrast = abs(preset.contrast - 1.0) > 0.01 ? preset.contrast : nil
                                clip.saturation = abs(preset.saturation - 1.0) > 0.01 ? preset.saturation : nil
                                clip.temperature = abs(preset.temperature) > 0.005 ? preset.temperature : nil
                                clip.filmGrain = preset.filmGrain > 0.01 ? preset.filmGrain : nil
                                clip.vignette = preset.vignette > 0.01 ? preset.vignette : nil
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                LinearGradient(
                                    colors: [Self.swatchColor(preset.swatchStartHex), Self.swatchColor(preset.swatchEndHex)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                                .frame(height: 40)
                                .overlay {
                                    VStack(spacing: 1) {
                                        Text(preset.name).font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                                        Text("FILM").font(.system(size: 8, weight: .semibold)).foregroundStyle(.white.opacity(0.75))
                                    }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                                Text(preset.subtitle).font(.system(size: 9.5)).foregroundStyle(.secondary).lineLimit(1)
                            }
                            .padding(5)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(StudioPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .disabled(selectedClip == nil)
                    }
                }
                Divider().overlay(StudioPalette.border)
            }
            if !luts.isEmpty {
                Text("内置专业 3D LUT（原版电影调色包 · \(luts.count) 套）")
                    .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(luts, id: \.self) { lutURL in
                        let name = lutURL.deletingPathExtension().lastPathComponent
                        let active = selectedClip?.lutURL == lutURL
                        Button {
                            applyClipTransform { clip in
                                clip.lutURL = active ? nil : lutURL
                                clip.lutIntensity = active ? nil : 0.85
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                LinearGradient(colors: [Color.orange.opacity(0.75), Color.teal.opacity(0.75)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                                    .frame(height: 38)
                                    .overlay {
                                        Text("LUT").font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.9))
                                    }
                                    .clipShape(RoundedRectangle(cornerRadius: 5))
                                Text(name).font(.caption2.weight(.medium)).lineLimit(1)
                            }
                            .padding(5)
                            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                            .overlay(
                                RoundedRectangle(cornerRadius: 7)
                                    .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.5 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(selectedClip == nil)
                    }
                }
                Divider().overlay(StudioPalette.border)
            }
            Text("电影调色风格（\(selectedClip != nil ? "作用于选中片段" : "作用于全片视频")）")
                .font(.caption2).foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(items, id: \.0.id) { item in
                    let active = (selectedClip?.colorFilter ?? .none) == item.0
                    Button {
                        applyFilter(item.0)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            LinearGradient(colors: [item.1.opacity(0.85), item.2.opacity(0.75)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                            Text(item.0.label).font(.caption2.weight(.medium)).lineLimit(1)
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            Divider().overlay(StudioPalette.border)
            Button {
                applyVerticalBlurAll(true)
            } label: {
                Label("全片开启竖屏高斯模糊背景", systemImage: "rectangle.portrait.on.rectangle.portrait")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private var captionPresetsGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let presets = CaptionStyle.Preset.allCases.filter { q.isEmpty || $0.label.localizedStandardContains(q) }
        let googleFonts = LocalResourceCatalog.bundledGoogleFonts().filter {
            q.isEmpty || $0.family.localizedStandardContains(q)
        }
        let systemCommon = ["PingFang SC", "Songti SC", "Kaiti SC", "Heiti SC", "Avenir Next", "Helvetica Neue"].filter {
            q.isEmpty || $0.localizedStandardContains(q)
        }
        return VStack(alignment: .leading, spacing: 10) {
            Text("字幕与标题模板（\(presets.count) 套 · 点击立即预览）").font(.caption2).foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(presets) { preset in
                    let active = captionStyle.preset == preset
                    let previewStyle = CaptionStyle(preset: preset, fontScale: captionStyle.fontScale, position: captionStyle.position, animation: captionStyle.animation, textColor: captionStyle.textColor, fontName: captionStyle.fontName)
                    Button {
                        setCaptionStyle(previewStyle)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            ZStack {
                                CheckerboardBackdrop()
                                styledCaptionText(text: "字幕效果", style: previewStyle, fontSize: 12.5)
                            }
                            .frame(height: 46)
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                            Text(preset.label).font(.caption2.weight(.medium)).lineLimit(1)
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(active ? StudioPalette.accent : StudioPalette.border, lineWidth: active ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider().overlay(StudioPalette.border)

            HStack {
                Text("字体目录（Google Fonts \(googleFonts.count) 套 + 系统常用）")
                    .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                Spacer()
                if captionStyle.fontName != nil {
                    Button("恢复默认") {
                        var next = captionStyle
                        next.fontName = nil
                        setCaptionStyle(next)
                    }
                    .buttonStyle(.link).font(.caption2)
                }
            }

            LazyVStack(spacing: 4) {
                ForEach(systemCommon, id: \.self) { family in
                    fontCatalogRow(family: family, badge: "系统内置")
                }
                ForEach(googleFonts, id: \.family) { entry in
                    let isInstalled = installedFontFamilies.contains(entry.family.lowercased())
                    fontCatalogRow(family: entry.family, badge: isInstalled ? "Google · 已安装" : "Google 目录")
                }
            }
        }
    }

    private func fontCatalogRow(family: String, badge: String) -> some View {
        let active = captionStyle.fontName == family
        return Button {
            var next = captionStyle
            next.fontName = active ? nil : family
            setCaptionStyle(next)
        } label: {
            HStack(spacing: 8) {
                Text(family)
                    .font(.custom(family, size: 12.5))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(badge)
                    .font(.system(size: 9.5))
                    .foregroundStyle(active ? StudioPalette.accent : .secondary)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(StudioPalette.elevated, in: Capsule())
            }
            .padding(.horizontal, 8).padding(.vertical, 6)
            .background(active ? StudioPalette.accent.opacity(0.14) : StudioPalette.elevated.opacity(0.55), in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(active ? StudioPalette.accent : StudioPalette.border.opacity(0.6), lineWidth: active ? 1.2 : 0.7))
        }
        .buttonStyle(.plain)
    }

    private var pixelEffectsGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let cards: [(String, String, Color, Color, WritableKeyPath<Clip, Double?>, Double)] = [
            ("相机抖动", "waveform.path.ecg", .orange, .red, \.cameraShake, 0.45),
            ("局部马赛克", "square.grid.3x3.fill", .indigo, .blue, \.localMosaic, 0.5),
            ("舞台聚光灯", "light.max", .yellow, .black, \.stageSpotlight, 0.6),
            ("复古 CRT", "tv", .teal, .purple, \.retroCRT, 0.65),
            ("移轴景深", "camera.aperture", .cyan, .indigo, \.tiltShift, 0.6),
            ("中心放大镜", "plus.magnifyingglass", .mint, .blue, \.magnify, 0.55),
            ("色差故障", "sparkles.tv", .pink, .cyan, \.glitchSplit, 0.45),
            ("胶片颗粒", "film", .brown, .black, \.filmGrain, 0.45)
        ]
        let filtered = cards.filter { q.isEmpty || $0.0.localizedStandardContains(q) }
        return VStack(alignment: .leading, spacing: 8) {
            Text((selectedClip?.track ?? 0) > 0 ? "再次点击已勾选的特效即可移除" : "请先选中视频片段")
                .font(.caption2).foregroundStyle(.secondary)
            if (selectedClip?.track ?? 0) > 0 {
                Button("移除所选视频的全部特效", systemImage: "trash") {
                    applyClipTransform { $0.clearVisualEffects() }
                }
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(filtered, id: \.0) { item in
                    Button {
                        let active = (selectedClip?[keyPath: item.4] ?? 0) > 0
                        applyClipTransform { $0[keyPath: item.4] = active ? nil : item.5 }
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            LinearGradient(colors: [item.2.opacity(0.85), item.3.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(height: 44)
                                .overlay { Image(systemName: item.1).font(.callout.weight(.semibold)).foregroundStyle(.white) }
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                            HStack(spacing: 3) {
                                if (selectedClip?[keyPath: item.4] ?? 0) > 0 {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(StudioPalette.accent)
                                }
                                Text(item.0).font(.caption2.weight(.medium)).lineLimit(1)
                            }
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(StudioPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled((selectedClip?.track ?? 0) <= 0)
                }
            }
        }
    }

    private var zoomPresetsGrid: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let cards: [(String, String, (inout Clip) -> Void)] = [
            ("缓慢推进 (1.0→1.18x)", "arrow.up.left.and.arrow.down.right", { $0.zoom = 1.0; $0.zoomEnd = 1.18 }),
            ("缓慢拉远 (1.18→1.0x)", "arrow.down.right.and.arrow.up.left", { $0.zoom = 1.18; $0.zoomEnd = 1.0 }),
            ("呼吸微推 (1.0→1.08x)", "scope", { $0.zoom = 1.0; $0.zoomEnd = 1.08 }),
            ("重点特写 (1.28x)", "plus.magnifyingglass", { $0.zoom = 1.28; $0.zoomEnd = 1.28 }),
            ("还原默认 (1.0x)", "arrow.counterclockwise", { $0.zoom = nil; $0.zoomEnd = nil })
        ]
        let filtered = cards.filter { q.isEmpty || $0.0.localizedStandardContains(q) }
        return VStack(alignment: .leading, spacing: 8) {
            Text(selectedClip != nil ? "点击为选中片段应用镜头推拉缩放" : "请先选中视频片段")
                .font(.caption2).foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(filtered, id: \.0) { item in
                    Button {
                        applyClipTransform(item.2)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(StudioPalette.accent.opacity(0.16))
                                .frame(height: 40)
                                .overlay { Image(systemName: item.1).font(.callout).foregroundStyle(StudioPalette.accent) }
                            Text(item.0).font(.caption2.weight(.medium)).lineLimit(1)
                        }
                        .padding(5)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(StudioPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedClip == nil)
                }
            }
        }
    }

    private var audioEffectsSection: some View {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let presets = AudioEffectSettings.Preset.allCases.filter { q.isEmpty || $0.label.localizedStandardContains(q) }
        return VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: Binding(get: { autoDuckBGM }, set: { setAutoDuck($0) })) {
                Label("人声出现时自动压低背景音乐（Auto-Ducking）", systemImage: "waveform.badge.minus")
                    .font(.caption)
            }
            Divider().overlay(StudioPalette.border)
            Text(selectedClip != nil ? "点击为选中片段应用音频效果预设" : "请先选中音视频片段")
                .font(.caption2).foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(presets) { preset in
                    Button {
                        applyAudioTransform { clip in
                            clip.audioEffects = preset.settings
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "waveform.circle.fill").foregroundStyle(StudioPalette.audioTrack)
                            Text(preset.label).font(.caption2.weight(.medium)).lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 8).padding(.vertical, 8)
                        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(StudioPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedClip == nil)
                }
            }
        }
    }
}
