import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EditorInspector: View {
    var clip: Clip?
    var caption: Caption?
    var captionStyle: CaptionStyle = .standard
    var selectionCount: Int
    var lanes: [Int]
    var locked: Bool
    var saveClip: (Clip) -> Void
    var saveCaption: (Caption) -> Void
    var saveCaptionStyle: (CaptionStyle) -> Void = { _ in }
    var removeCaption: (Caption.ID) -> Void
    var close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("属性检视器", systemImage: "slider.horizontal.3").font(.subheadline.weight(.semibold))
                Spacer()
                Button("收起", systemImage: "sidebar.right", action: close)
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
            }.padding(10)
            Divider().overlay(StudioPalette.border)
            if let caption {
                CaptionInspector(
                    value: caption, style: captionStyle,
                    commit: saveCaption, commitStyle: saveCaptionStyle,
                    remove: { removeCaption(caption.id) }
                ).id(caption.id)
            } else if let clip, selectionCount == 1 {
                ClipInspector(value: clip, lanes: lanes, locked: locked, commit: saveClip).id(clip.id)
            } else {
                ContentUnavailableView(selectionCount > 1 ? "已多选 \(selectionCount) 个片段" : "选中片段或字幕调整属性",
                                       systemImage: selectionCount > 1 ? "square.stack" : "slider.horizontal.3")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(StudioPalette.panel)
    }
}

private struct ClipInspector: View {
    let value: Clip
    let lanes: [Int]
    let locked: Bool
    let commit: (Clip) -> Void
    @State private var edit: Clip

    init(value: Clip, lanes: [Int], locked: Bool, commit: @escaping (Clip) -> Void) {
        self.value = value
        self.lanes = lanes
        self.locked = locked
        self.commit = commit
        _edit = State(initialValue: value)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 6) {
                    Image(systemName: value.track > 0 ? "film" : "waveform")
                        .foregroundStyle(value.track > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack)
                    Text(value.name).font(.subheadline.weight(.semibold)).lineLimit(2)
                }
                if locked {
                    Label("所属轨道已锁定", systemImage: "lock.fill")
                        .font(.caption).foregroundStyle(.orange)
                }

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
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(abs(edit.effectiveSpeed - preset) < 0.01 ? StudioPalette.accent : .secondary)
                                }
                            }.controlSize(.mini)
                        }
                    }.padding(4)
                }.disabled(locked)

                if value.track > 0 {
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

                GroupBox("音频与淡入淡出") {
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
                    }.padding(4)
                }.disabled(locked)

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
            }.padding(12)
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
}

private struct CaptionInspector: View {
    let value: Caption
    let style: CaptionStyle
    let commit: (Caption) -> Void
    let commitStyle: (CaptionStyle) -> Void
    let remove: () -> Void
    @State private var edit: Caption
    @State private var editStyle: CaptionStyle

    init(value: Caption, style: CaptionStyle, commit: @escaping (Caption) -> Void,
         commitStyle: @escaping (CaptionStyle) -> Void, remove: @escaping () -> Void) {
        self.value = value
        self.style = style
        self.commit = commit
        self.commitStyle = commitStyle
        self.remove = remove
        _edit = State(initialValue: value)
        _editStyle = State(initialValue: style)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("选中字幕卡片", systemImage: "captions.bubble.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(StudioPalette.captionTrack)
                TextEditor(text: $edit.text)
                    .font(.body)
                    .frame(minHeight: 74)
                    .padding(4)
                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

                HStack {
                    Text("起").font(.caption).foregroundStyle(.secondary)
                    TextField("起点", value: $edit.start, format: .number.precision(.fractionLength(0...2)))
                        .textFieldStyle(.roundedBorder)
                    Text("止").font(.caption).foregroundStyle(.secondary)
                    TextField("终点", value: $edit.end, format: .number.precision(.fractionLength(0...2)))
                        .textFieldStyle(.roundedBorder)
                }

                GroupBox("全局花字与动态动画（所见即所得）") {
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("花字预设", selection: $editStyle.preset) {
                            ForEach(CaptionStyle.Preset.allCases) { preset in
                                Text(preset.label).tag(preset)
                            }
                        }
                        Picker("入场动画", selection: Binding(
                            get: { editStyle.effectiveAnimation },
                            set: { editStyle.animation = $0 == .none ? nil : $0 }
                        )) {
                            ForEach(CaptionStyle.Animation.allCases) { anim in
                                Text(anim.label).tag(anim)
                            }
                        }
                        Picker("文字颜色", selection: Binding(
                            get: { editStyle.effectiveTextColor },
                            set: { editStyle.textColor = $0 == .auto ? nil : $0 }
                        )) {
                            ForEach(CaptionStyle.TextColor.allCases) { color in
                                Text(color.label).tag(color)
                            }
                        }
                        Picker("画面位置", selection: $editStyle.position) {
                            ForEach(CaptionStyle.VerticalPosition.allCases) { pos in
                                Text(pos.label).tag(pos)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text("字号缩放").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Text(String(format: "%.0f%%", editStyle.fontScale * 100)).font(.caption2.monospacedDigit())
                            }
                            Slider(value: $editStyle.fontScale, in: 0.7...1.6)
                        }
                    }.padding(4)
                }
                .onChange(of: editStyle) { _, next in
                    if next != style && next.isValid { commitStyle(next) }
                }

                HStack {
                    Button("删除", systemImage: "trash", role: .destructive, action: remove)
                    Spacer()
                    Button("保存字幕") { commit(edit) }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .disabled(edit == value || !edit.isValid)
                }
            }.padding(12)
        }
        .controlSize(.small)
        .onChange(of: value) { _, next in edit = next }
        .onChange(of: style) { _, next in editStyle = next }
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

    @ObservedObject private var whisperManager = WhisperManager.shared
    @AppStorage("asrEngine") private var savedASREngine = ASREngineChoice.whisper.rawValue
    @AppStorage("whisperSelectedModel") private var savedWhisperModel = ""

    @State private var search = ""
    @State private var markedForCut: Set<Int> = []

    private var sentences: [TimedTranscript.Segment] {
        guard let clip, let transcript = transcripts.first(where: { $0.source == clip.url }) else { return [] }
        return transcript.groupedTimelineSentences(for: clip)
    }

    private var totalMarkedDuration: Double {
        markedForCut.compactMap { sentences.indices.contains($0) ? sentences[$0] : nil }
            .reduce(0.0) { $0 + ($1.end - $1.start) }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let clip {
                HStack(spacing: 6) {
                    Image(systemName: "waveform.badge.mic").foregroundStyle(StudioPalette.accent)
                    Text(clip.name).font(.caption.weight(.semibold)).lineLimit(1)
                    Spacer()
                    Menu("识别语言") {
                        Button("自动识别（中英推荐）") { startTranscribe(clip, "auto") }
                        Button("普通话（简体）") { startTranscribe(clip, "zh-CN") }
                        Button("英语") { startTranscribe(clip, "en-US") }
                        Button("日语") { startTranscribe(clip, "ja-JP") }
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
                        if savedASREngine == ASREngineChoice.whisper.rawValue && !whisperManager.isReady {
                            Text("首次使用本地 Whisper 转写需先安装 GGML 语音模型（保存在本机应用数据目录，不占用安装包体积）。")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            if whisperManager.isBusy {
                                VStack(spacing: 6) {
                                    Text(whisperManager.statusMessage ?? "正在准备模型…")
                                        .font(.caption).foregroundStyle(.secondary)
                                    if let progress = whisperManager.progress {
                                        ProgressView(value: progress).frame(maxWidth: 240)
                                    } else {
                                        ProgressView().progressViewStyle(.linear).frame(maxWidth: 240)
                                    }
                                    Button("取消") { whisperManager.cancelOperation() }
                                        .buttonStyle(.bordered).controlSize(.mini)
                                        .disabled(whisperManager.statusMessage == "正在取消…")
                                }
                            } else {
                                HStack {
                                    Button("下载默认模型（574 MB）") {
                                        Task { @MainActor in
                                            if let installed = try? await whisperManager.downloadDefaultModel() {
                                                savedWhisperModel = installed.filename
                                            }
                                        }
                                    }
                                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                                    Button("导入 GGML 模型…") { chooseWhisperModel() }
                                        .buttonStyle(.bordered)
                                }.controlSize(.small)
                                if let err = whisperManager.lastError {
                                    Text(err).font(.caption2).foregroundStyle(.orange).multilineTextAlignment(.center)
                                }
                            }
                        } else {
                            Text("内置 Whisper C++ 离线识别语音，支持任意时长。转写后可直接划掉废话句子一键波纹剪除，或生成精排字幕。")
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
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                        TextField("查找台词关键词…", text: $search).textFieldStyle(.plain).font(.caption)
                        if !sentences.isEmpty {
                            Button("一键生成字幕") {
                                generateCaptions(clip, sentences)
                            }
                            .buttonStyle(.bordered).controlSize(.mini)
                        }
                    }
                    .padding(7)
                    Divider().overlay(StudioPalette.border)

                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(Array(sentences.enumerated()), id: \.offset) { idx, line in
                                if search.isEmpty || line.text.localizedCaseInsensitiveContains(search) {
                                    sentenceRow(index: idx, line: line)
                                }
                            }
                        }.padding(7)
                    }

                    if !markedForCut.isEmpty {
                        Divider().overlay(StudioPalette.border)
                        HStack {
                            Text(String(format: "已划除 %d 句（缩短 %.1fs）", markedForCut.count, totalMarkedDuration))
                                .font(.caption2.weight(.medium)).foregroundStyle(.red)
                            Spacer()
                            Button("清空") { markedForCut.removeAll() }
                                .buttonStyle(.borderless).font(.caption2)
                            Button("应用删词剪辑") {
                                let ranges = markedForCut.sorted().compactMap { idx -> CutRange? in
                                    guard sentences.indices.contains(idx) else { return nil }
                                    return CutRange(start: sentences[idx].start, end: sentences[idx].end)
                                }
                                markedForCut.removeAll()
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
        .onChange(of: clip?.id) { markedForCut.removeAll() }
    }

    private func chooseWhisperModel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "bin") ?? .data]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "选择 whisper.cpp 支持的 GGML 模型文件（.bin 格式）"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        Task { @MainActor in
            if let imported = try? await whisperManager.importModel(from: url) {
                savedWhisperModel = imported.filename
            }
        }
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

/// Visual Effects, Color Looks, Transitions & Caption Style Library Pane.
struct StudioEffectsLibraryPane: View {
    var selectedClip: Clip?
    var captionStyle: CaptionStyle
    var autoDuckBGM: Bool
    var applyFilter: (ColorFilterPreset) -> Void
    var applyVerticalBlurAll: (Bool) -> Void
    var applyDissolveAll: () -> Void
    var setAutoDuck: (Bool) -> Void
    var setCaptionStyle: (CaptionStyle) -> Void

    private let swatches: [(ColorFilterPreset, Color, Color)] = [
        (.none, .gray, .white),
        (.cinematicTealOrange, .teal, .orange),
        (.warmVintage, .brown, .yellow),
        (.cleanBright, .cyan, .mint),
        (.cyberNeon, .purple, .pink),
        (.noirMono, .black, .gray)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("电影调色风格（\(selectedClip != nil ? "作用于选中片段" : "作用于全片视频")）")
                        .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 98), spacing: 8)], spacing: 8) {
                        ForEach(swatches, id: \.0.id) { item in
                            let active = (selectedClip?.colorFilter ?? .none) == item.0
                            Button {
                                applyFilter(item.0)
                            } label: {
                                VStack(spacing: 6) {
                                    LinearGradient(colors: [item.1.opacity(0.85), item.2.opacity(0.75)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                                        .frame(height: 40)
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                    Text(item.0.label).font(.caption2.weight(.medium)).lineLimit(1)
                                }
                                .padding(6)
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

                Divider().overlay(StudioPalette.border)

                VStack(alignment: .leading, spacing: 8) {
                    Text("一键成片包装").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Button {
                        applyVerticalBlurAll(true)
                    } label: {
                        Label("全片开启竖屏高斯模糊背景", systemImage: "rectangle.portrait.on.rectangle.portrait.angled")
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.bordered)

                    Button {
                        applyDissolveAll()
                    } label: {
                        Label("为相邻视频片段批量添加平滑叠化转场", systemImage: "square.on.square")
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.bordered)

                    Toggle(isOn: Binding(get: { autoDuckBGM }, set: { setAutoDuck($0) })) {
                        Label("人声出现时自动压低背景音乐（Auto-Ducking）", systemImage: "waveform.badge.minus")
                            .font(.caption)
                    }
                }
                .controlSize(.small)

                Divider().overlay(StudioPalette.border)

                VStack(alignment: .leading, spacing: 8) {
                    Text("全局花字样式").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 6)], spacing: 6) {
                        ForEach(CaptionStyle.Preset.allCases) { preset in
                            let active = captionStyle.preset == preset
                            Button {
                                var next = captionStyle
                                next.preset = preset
                                setCaptionStyle(next)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(preset.label).font(.caption.weight(.medium)).lineLimit(1)
                                    Spacer(minLength: 0)
                                    if active {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption2).foregroundStyle(StudioPalette.accent)
                                    }
                                }
                                .padding(.horizontal, 8).padding(.vertical, 7)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .strokeBorder(active ? StudioPalette.accent : StudioPalette.border)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("字幕入场与动态动画").font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.top, 4)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 6)], spacing: 6) {
                        ForEach(CaptionStyle.Animation.allCases) { anim in
                            let active = captionStyle.effectiveAnimation == anim
                            Button {
                                var next = captionStyle
                                next.animation = anim == .none ? nil : anim
                                setCaptionStyle(next)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(anim.label).font(.caption.weight(.medium)).lineLimit(1)
                                    Spacer(minLength: 0)
                                    if active {
                                        Image(systemName: "sparkles")
                                            .font(.caption2).foregroundStyle(StudioPalette.accent)
                                    }
                                }
                                .padding(.horizontal, 8).padding(.vertical, 7)
                                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .strokeBorder(active ? StudioPalette.accent : StudioPalette.border)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        Text("文字颜色").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Picker("", selection: Binding(
                            get: { captionStyle.effectiveTextColor },
                            set: {
                                var next = captionStyle
                                next.textColor = $0 == .auto ? nil : $0
                                setCaptionStyle(next)
                            }
                        )) {
                            ForEach(CaptionStyle.TextColor.allCases) { color in
                                Text(color.label).tag(color)
                            }
                        }
                        .labelsHidden()
                        .controlSize(.small)
                        .frame(width: 118)
                    }
                    .padding(.top, 2)
                }
            }
            .padding(10)
        }
        .background(StudioPalette.panel)
    }
}
