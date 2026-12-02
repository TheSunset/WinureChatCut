import AppKit
import AVFoundation
import AVKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        LiveMCPServer.shared.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        CodexConnection.shared.shutdown()
        LiveMCPServer.shared.shutdown()
    }
}

@main
struct WinureChatCutApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("WinureChatCut · 我的工程", id: "project-home") {
            ProjectHome()
        }
        .defaultLaunchBehavior(.presented)
        .defaultSize(width: 1200, height: 780)

        DocumentGroup(newDocument: ProjectDocument()) { file in
            Editor(document: file.$document, fileURL: file.fileURL)
        }
        .defaultLaunchBehavior(.suppressed)
        .defaultSize(width: 1380, height: 820)
    }
}

struct TimelinePlayerView: NSViewRepresentable {
    let player: AVPlayer
    var controlsStyle: AVPlayerViewControlsStyle = .inline

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = controlsStyle
        view.videoGravity = .resizeAspect
        view.player = player
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {
        if view.player !== player { view.player = player }
        if view.controlsStyle != controlsStyle { view.controlsStyle = controlsStyle }
    }
}

@MainActor
final class VoiceoverRecorder: ObservableObject {
    @Published private(set) var isRecording = false
    private var recorder: AVAudioRecorder?
    private(set) var startTimeOnTimeline: Double = 0
    private(set) var outputURL: URL?

    func start(at timelineSeconds: Double) async throws {
        let granted = await AVCaptureDevice.requestAccess(for: .audio)
        guard granted else {
            throw ProposalError.invalid("请在系统设置中允许 WinureChatCut 使用麦克风录制旁白。")
        }
        let folder = try StoragePaths.root().appendingPathComponent("Recordings", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.dateFormat = "MMdd-HHmmss"
        let target = folder.appendingPathComponent("旁白-\(formatter.string(from: Date())).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        let audioRecorder = try AVAudioRecorder(url: target, settings: settings)
        guard audioRecorder.record() else {
            throw ProposalError.invalid("无法启动麦克风录音。")
        }
        recorder = audioRecorder
        outputURL = target
        startTimeOnTimeline = max(0, timelineSeconds.isFinite ? timelineSeconds : 0)
        isRecording = true
    }

    func stop() -> (url: URL, startTime: Double)? {
        guard let recorder, let outputURL else { return nil }
        recorder.stop()
        self.recorder = nil
        isRecording = false
        return (outputURL, startTimeOnTimeline)
    }
}

struct Editor: View {
    private struct PreviewInput: Hashable {
        var clips: [Clip]
        var trackStates: [Int: TimelineTrackState]
        var canvas: CanvasSettings
        var captions: [Caption]
        var captionStyle: CaptionStyle
        var autoDuckBGM: Bool
    }

    @Environment(\.undoManager) private var undoManager
    @Environment(\.openWindow) private var openWindow
    @AppStorage("editorShowsAgent") private var showAgent = true
    @AppStorage("editorShowsInspector") private var showInspector = false
    @AppStorage("linkedSelection") private var linkedSelection = true
    @AppStorage("autoSplitVideoAudio") private var autoSplitVideoAudio = true
    @Binding var document: ProjectDocument
    var fileURL: URL? = nil

    @State private var player = AVPlayer()
    @State private var playbackRate = 1.0
    @State private var rippleAllTracks = false
    @State private var showSafeArea = false
    @State private var selectedClips: Set<Clip.ID> = []
    @State private var selectedCaptionID: Caption.ID?
    @State private var showPreviewCaptions = true
    @State private var timeline: Timeline?
    @State private var readyPreview: PreviewInput?
    @State private var busy = false
    @State private var busyMessage = ""
    @State private var error: String?
    @State private var captionEditor = false
    @State private var exportSheet = false
    @State private var renamingSequence = false
    @State private var sequenceNameDraft = ""
    @StateObject private var codex = CodexChat()
    @StateObject private var antigravity = AntigravityChat()
    @StateObject private var voiceover = VoiceoverRecorder()
    @State private var agentReferences: [AgentReferenceItem] = []
    @State private var liveSessionID = UUID().uuidString
    @State private var liveExternalProposal: EditProposal?
    @State private var liveExternalNote: String?
    @State private var notices: String?
    @State private var undoRelay = ProjectUndo()
    @State private var workspaceTab = "media"
    @State private var activeBin: MediaBin.ID?
    @State private var sourcePreview: Clip?
    @State private var sourceEditPoint = 0.0
    @State private var dragProject = UUID()
    @State private var playheadBeforeRefresh = 0.0

    private var selection: Clip.ID? {
        get { document.clips.first { selectedClips.contains($0.id) }?.id }
        nonmutating set { selectedClips = newValue.map { [$0] } ?? []; selectedCaptionID = nil }
    }
    private var selectedIndex: Int? { document.clips.firstIndex { $0.id == selection } }
    private var selectedCaption: Caption? { document.captions?.first { $0.id == selectedCaptionID } }
    private var positionedSelection: Clip? { Timeline.positioned(document.clips).first { $0.id == selection } }
    private var primarySpeechClip: Clip? {
        if let positionedSelection { return positionedSelection }
        let placed = Timeline.positioned(document.clips)
        return placed.first { $0.track == 1 } ?? placed.first
    }
    private var playheadTime: Double {
        let time = player.currentTime().seconds
        return player.currentItem != nil && time.isFinite ? time : playheadBeforeRefresh
    }
    private var sources: [Clip] { document.media ?? document.clips }
    private var lanes: Set<Int> {
        Set([1, -1]).union(document.clips.map(\.track)).union(document.timelineLanes ?? [])
            .union(trackStates.keys).union((document.trackNames ?? [:]).keys)
    }
    private var trackStates: [Int: TimelineTrackState] { document.trackStates ?? [:] }
    private var lockedLanes: Set<Int> { Set(trackStates.filter { $0.value.locked }.map(\.key)) }

    private var previewInput: PreviewInput {
        let renderStates = trackStates.compactMapValues { state -> TimelineTrackState? in
            guard state.muted || state.hidden else { return nil }
            return TimelineTrackState(muted: state.muted, hidden: state.hidden)
        }
        return PreviewInput(
            clips: document.clips,
            trackStates: renderStates,
            canvas: document.effectiveCanvas,
            captions: showPreviewCaptions ? (document.captions ?? []) : [],
            captionStyle: document.effectiveCaptionStyle,
            autoDuckBGM: document.autoDuckBGM == true
        )
    }

    private var selectedTrackIsLocked: Bool {
        guard let selectedIndex else { return false }
        return trackStates[document.clips[selectedIndex].track]?.locked == true
    }

    var body: some View {
        HSplitView {
            if showAgent { agentPanel }
            VSplitView {
                HSplitView {
                    libraryPane
                    previewPanel
                    if showInspector { inspectorPane }
                }
                .frame(minHeight: 240, maxHeight: .infinity)
                timelinePane
                    .frame(minHeight: 165, idealHeight: 280, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minHeight: 520)
        .background(StudioPalette.canvas)
        .preferredColorScheme(.dark)
        .toolbar { controls }
        .disabled(busy)
        .overlay(alignment: .bottomTrailing) {
            if busy {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text(busyMessage.isEmpty ? "正在处理媒体…" : busyMessage).font(.caption)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(StudioPalette.elevated, in: Capsule())
                .padding()
            }
        }
        .onAppear { registerLiveMCPSession() }
        .onDisappear {
            LiveMCPServer.shared.unregister(liveSessionID)
            antigravity.shutdown()
            _ = voiceover.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            LiveMCPServer.shared.activate(liveSessionID)
        }
        .task(id: previewInput) { [input = previewInput] in await refreshPreview(input) }
        .onChange(of: document.clips.map(\.id)) { _, ids in selectedClips.formIntersection(ids) }
        .onChange(of: selectedClips) { _, ids in
            if !ids.isEmpty {
                selectedCaptionID = nil
                if ids.count == 1 { showInspector = true }
            }
        }
        .onChange(of: document.captions?.map(\.id)) { _, ids in
            if let selectedCaptionID, ids?.contains(selectedCaptionID) != true { self.selectedCaptionID = nil }
        }
        .onChange(of: document.mediaBins?.map(\.id)) { _, ids in
            if let activeBin, ids?.contains(activeBin) != true { self.activeBin = nil }
        }
        .sheet(item: $sourcePreview) { source in
            let targets = lanes.filter { ($0 > 0) == (source.track > 0) && trackStates[$0]?.locked != true }.sorted(by: >)
            SourcePreview(source: source, tracks: targets, preferredTrack: selectedIndex.map { document.clips[$0].track },
                          editPoint: sourceEditPoint,
                          place: { placeSource($0, operation: $1, lane: $2, at: sourceEditPoint) },
                          saveSubclip: saveSubclip)
        }
        .sheet(isPresented: $captionEditor) {
            CaptionEditor(cues: document.captions ?? [], at: playheadTime) { cues in
                change { $0.captions = cues }
                captionEditor = false
            }
        }
        .sheet(isPresented: $exportSheet) {
            StudioExportSheet(
                sequenceName: document.currentSequenceName,
                canvas: document.effectiveCanvas,
                clipCount: document.clips.count,
                captionCount: document.captions?.count ?? 0,
                duration: timeline?.composition.duration.seconds ?? 0,
                canExportVideo: timeline?.picture.instructions.isEmpty == false && readyPreview == previewInput,
                canExportAudio: timeline?.sound.inputParameters.isEmpty == false && readyPreview == previewInput,
                exportVideo: { burnCaptions in
                    exportSheet = false
                    chooseExport(audioOnly: false, burnCaptions: burnCaptions)
                },
                exportAudio: {
                    exportSheet = false
                    chooseExport(audioOnly: true, burnCaptions: false)
                },
                exportSRT: {
                    exportSheet = false
                    exportSRT()
                },
                exportFCPXML: {
                    exportSheet = false
                    exportFinalCut()
                }
            )
        }
        .alert("重命名当前时间线", isPresented: $renamingSequence) {
            TextField("时间线名称", text: $sequenceNameDraft)
            Button("保存") { change { $0.renameActiveSequence(to: sequenceNameDraft) } }
            Button("取消", role: .cancel) {}
        }
        .alert("工程提示", isPresented: Binding(
            get: { notices != nil }, set: { if !$0 { notices = nil } }
        )) {
            Button("好", role: .cancel) { notices = nil }
        } message: {
            Text(notices ?? "")
        }
        .alert("操作失败", isPresented: Binding(
            get: { error != nil }, set: { if !$0 { error = nil } }
        )) {
            Button("好", role: .cancel) { error = nil }
        } message: {
            Text(error ?? "")
        }
    }

    private var inspectorPane: some View {
        EditorInspector(
            clip: positionedSelection,
            caption: selectedCaption,
            captionStyle: document.effectiveCaptionStyle,
            selectionCount: selectedClips.count,
            lanes: lanes.sorted(by: >),
            locked: selectedTrackIsLocked,
            saveClip: commitTimelineEdit,
            saveCaption: updateCaption,
            saveCaptionStyle: { style in
                change { $0.captionStyle = style == .standard ? nil : style }
            },
            removeCaption: deleteCaption,
            close: { showInspector = false }
        )
        .frame(minWidth: 220, idealWidth: 256, maxWidth: 310, maxHeight: .infinity)
    }

    private var timelinePane: some View {
        TrackStrip(
            clips: Timeline.positioned(document.clips),
            selection: selectedClips,
            captions: document.captions ?? [],
            selectedCaption: selectedCaptionID,
            captionsVisible: $showPreviewCaptions,
            fps: document.effectiveCanvas.fps,
            markers: document.markers ?? [],
            addMarker: addMarkerAtPlayhead,
            deleteMarker: { id in change { $0.markers?.removeAll { $0.id == id } } },
            rippleAllTracks: $rippleAllTracks,
            linkedSelection: $linkedSelection,
            autoSplitVideoAudio: $autoSplitVideoAudio,
            playbackRate: playbackRate,
            setPlaybackRate: { rate in
                playbackRate = rate
                if player.rate > 0 { player.rate = Float(rate) }
            },
            isRecordingVoiceover: voiceover.isRecording,
            toggleVoiceover: toggleVoiceoverRecording,
            selectCaption: selectCaption,
            saveCaption: updateCaption,
            deleteCaption: deleteCaption,
            addCaption: addCaption,
            select: selectClip,
            commit: commitTimelineEdit,
            currentTime: { playheadTime },
            isPlaying: { player.rate > 0 },
            seek: seek,
            togglePlayback: {
                if player.rate > 0 {
                    player.pause()
                } else if player.currentItem != nil {
                    if let timeline, playheadTime >= timeline.composition.duration.seconds - 1.0 / 60 { seek(0) }
                    player.playImmediately(atRate: Float(playbackRate))
                }
            },
            split: { split() },
            splitAt: { id, time in split(id: id, at: time) },
            transcribeClip: { clip in recognize(clip, language: "auto", createCaptions: true) },
            detachAudio: detachAudio,
            unlinkClip: unlinkClip,
            command: runTimelineCommand,
            dropMedia: dropMedia,
            dropFiles: dropFilesOnTrack,
            extraLanes: document.timelineLanes ?? [],
            addTrack: { lane in
                change { $0.timelineLanes = ($0.timelineLanes ?? []).union([lane]) }
            },
            trackStates: trackStates,
            setTrackState: setTrackState,
            trackNames: document.trackNames ?? [:],
            setTrackName: setTrackName,
            removeTrack: removeTrack
        )
    }

    private var agentPanel: some View {
        AgentPanel(
            codex: codex,
            antigravity: antigravity,
            liveSessionID: liveSessionID,
            liveExternalProposal: $liveExternalProposal,
            liveExternalNote: $liveExternalNote,
            references: $agentReferences,
            document: { document },
            selectedClip: { document.clips.first { $0.id == selection } },
            prepareTranscript: { clip, language in recognize(clip, language: language, createCaptions: false) },
            persistChat: { messages in
                if document.chatHistory != messages { document.chatHistory = messages }
            },
            persistTranscript: { transcript in
                change { project in
                    project.transcripts = (project.transcripts ?? []).filter { $0.source != transcript.source } + [transcript]
                }
            },
            onCollapse: { showAgent = false }
        ) { proposal in
            try applyProposal(proposal)
        }
        .frame(minWidth: 300, idealWidth: 345, maxWidth: 460, maxHeight: .infinity)
    }

    private var libraryPane: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                workspaceTabButton("媒体", id: "media", icon: "photo.on.rectangle.angled")
                workspaceTabButton("文稿", id: "transcript", icon: "text.word.spacing")
                workspaceTabButton("调色", id: "effects", icon: "camera.filters")
                workspaceTabButton("字幕", id: "captions", icon: "captions.bubble")
            }
            .padding(.horizontal, 8).padding(.vertical, 7)
            .background(StudioPalette.panel)

            Divider().overlay(StudioPalette.border)

            switch workspaceTab {
            case "transcript":
                TranscriptScriptPane(
                    clip: primarySpeechClip,
                    transcripts: document.transcripts ?? [],
                    seek: seek,
                    startTranscribe: { clip, lang in recognize(clip, language: lang, createCaptions: false) },
                    generateCaptions: { _, sentences in
                        let cues = sentences.map { Caption(start: $0.start, end: $0.end, text: $0.text) }.filter(\.isValid)
                        guard !cues.isEmpty else { return }
                        change { $0.captions = cues.sorted { $0.start < $1.start } }
                        notices = "已根据智能断句生成 \(cues.count) 条时间轴字幕。"
                    },
                    cutSelectedSentences: { clip, ranges in
                        applySentenceCuts(clip: clip, ranges: ranges)
                    }
                )
            case "effects":
                StudioEffectsLibraryPane(
                    selectedClip: positionedSelection,
                    captionStyle: document.effectiveCaptionStyle,
                    autoDuckBGM: document.autoDuckBGM == true,
                    applyFilter: applyColorPreset,
                    applyVerticalBlurAll: { enabled in
                        change { proj in
                            for idx in proj.clips.indices where proj.clips[idx].track > 0 {
                                proj.clips[idx].verticalBlurFill = enabled ? true : nil
                            }
                        }
                    },
                    applyDissolveAll: applyBatchDissolves,
                    setAutoDuck: { enabled in
                        change { $0.autoDuckBGM = enabled ? true : nil }
                    },
                    setCaptionStyle: { style in
                        change { $0.captionStyle = style == .standard ? nil : style }
                    }
                )
            case "captions":
                captionAndMarkersLibrary
            default:
                mediaLibrary
            }
        }
        .frame(minWidth: 235, idealWidth: 295, maxHeight: .infinity)
        .background(StudioPalette.panel)
    }

    private func workspaceTabButton(_ title: String, id: String, icon: String) -> some View {
        let active = workspaceTab == id
        return Button {
            workspaceTab = id
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 11))
                Text(title).font(.caption.weight(active ? .semibold : .regular)).lineLimit(1)
            }
            .padding(.horizontal, 7).padding(.vertical, 5)
            .foregroundStyle(active ? .white : .secondary)
            .background(active ? StudioPalette.elevated : .clear, in: RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    private var mediaLibrary: some View {
        MediaLibraryPane(
            media: sources,
            bins: document.mediaBins ?? [],
            usage: Dictionary(grouping: document.clips, by: { $0.url.standardizedFileURL }).mapValues(\.count),
            project: dragProject,
            activeBin: $activeBin,
            importFiles: { chooseMedia(addToTimeline: false) },
            importDropped: { importMedia($0, addToTimeline: false) },
            preview: showSource,
            append: addToTimeline,
            mentionInAgent: { asset in
                showAgent = true
                let ref = AgentReferenceItem(id: asset.id, kind: .mediaAsset, name: asset.name)
                if !agentReferences.contains(where: { $0.id == ref.id }) {
                    agentReferences.append(ref)
                }
            },
            rename: renameSource,
            relink: relinkSource,
            remove: removeSource,
            saveBin: saveBin,
            removeBin: removeBin,
            moveToBin: moveSource
        )
    }

    private var captionAndMarkersLibrary: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Menu {
                    Button("自动识别语言（中英混杂推荐）") { transcribe("auto") }
                    Button("普通话（简体中文）") { transcribe("zh-CN") }
                    Button("英语") { transcribe("en-US") }
                    Button("日语") { transcribe("ja-JP") }
                } label: {
                    Label("识别字幕", systemImage: "waveform.badge.mic")
                }
                .menuStyle(.borderedButton)
                .tint(StudioPalette.accent)
                .disabled(primarySpeechClip == nil || busy)
                .help("使用内置 Whisper C++ 离线识别当前片段语音并生成时间轴字幕")

                Button("编辑") { captionEditor = true }
                Button("导入 SRT") { importSRT() }
                Spacer()
                Button("打标记", systemImage: "flag") { addMarkerAtPlayhead() }
                    .labelStyle(.iconOnly)
                    .help("在播放头添加标记（M）")
            }
            .controlSize(.small)
            .padding(8)
            Divider().overlay(StudioPalette.border)

            if !(document.captions ?? []).isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Picker("花字", selection: Binding(
                            get: { document.effectiveCaptionStyle.preset },
                            set: { preset in
                                change {
                                    var next = $0.effectiveCaptionStyle
                                    next.preset = preset
                                    $0.captionStyle = next == .standard ? nil : next
                                }
                            }
                        )) {
                            ForEach(CaptionStyle.Preset.allCases) { Text($0.label).tag($0) }
                        }
                        .labelsHidden()
                        .help("全局字幕花字样式")

                        Picker("动画", selection: Binding(
                            get: { document.effectiveCaptionStyle.effectiveAnimation },
                            set: { anim in
                                change {
                                    var next = $0.effectiveCaptionStyle
                                    next.animation = anim == .none ? nil : anim
                                    $0.captionStyle = next == .standard ? nil : next
                                }
                            }
                        )) {
                            ForEach(CaptionStyle.Animation.allCases) { Text($0.label).tag($0) }
                        }
                        .labelsHidden()
                        .help("全局字幕入场与动态动画")
                    }
                }
                .controlSize(.mini)
                .padding(.horizontal, 8).padding(.vertical, 6)
                .background(StudioPalette.elevated.opacity(0.6))
                Divider().overlay(StudioPalette.border)
            }

            if (document.captions ?? []).isEmpty && (document.markers ?? []).isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "captions.bubble")
                        .font(.system(size: 30, weight: .light)).foregroundStyle(.secondary)
                    Text("一键离线识别语音字幕").font(.callout.weight(.semibold))
                    Text("内置 Whisper C++ 引擎（Metal GPU 加速），无需开启系统听写、不受时长限制。")
                        .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    HStack(spacing: 8) {
                        Button("一键识别字幕") { transcribe("auto") }
                            .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                            .disabled(primarySpeechClip == nil || busy)
                        Button("导入 SRT") { importSRT() }
                            .buttonStyle(.bordered)
                    }
                    .controlSize(.small)
                }
                .padding(18)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    Section("字幕卡片（\(document.captions?.count ?? 0)）") {
                        ForEach((document.captions ?? []).sorted { $0.start < $1.start }) { cue in
                            Button { selectCaption(cue.id) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cue.text).lineLimit(2)
                                    Text(String(format: "%.2f – %.2f 秒", cue.start, cue.end))
                                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                                }
                            }.buttonStyle(.plain)
                        }
                    }
                    if let markers = document.markers, !markers.isEmpty {
                        Section("时间线标记（\(markers.count)）") {
                            ForEach(markers) { marker in
                                markerRow(marker)
                            }
                        }
                    }
                }
            }
        }
    }

    private func markerRow(_ marker: TimelineMarker) -> some View {
        HStack {
            Button {
                seek(marker.time)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "flag.fill").font(.caption2).foregroundStyle(.orange)
                    Text(marker.title).lineLimit(1)
                    Spacer()
                    Text(String(format: "%.2fs", marker.time))
                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
            }.buttonStyle(.plain)
            Button("删除", systemImage: "xmark.circle") {
                change { $0.markers?.removeAll { $0.id == marker.id } }
            }.labelStyle(.iconOnly).buttonStyle(.borderless)
        }
    }

    private var previewPanel: some View {
        let canvas = document.effectiveCanvas
        let aspect = CGFloat(canvas.width) / CGFloat(max(1, canvas.height))
        return VStack(spacing: 0) {
            // Monitor Header: Multi-Timeline Switcher + Aspect Ratio + Safe Area
            HStack(spacing: 10) {
                Menu {
                    Section("切换时间线序列") {
                        ForEach(document.sequenceSummaries) { seq in
                            Button {
                                change { $0.switchSequence(to: seq.id) }
                            } label: {
                                Label("\(seq.name)（\(seq.canvas.shortAspectLabel) · \(seq.clipCount)段）",
                                      systemImage: seq.isActive ? "checkmark.circle.fill" : "film")
                            }
                        }
                    }
                    Divider()
                    Button("新建空白时间线") {
                        createSequence(named: "时间线 \(document.sequenceSummaries.count + 1)", canvas: canvas, copyCurrent: false)
                    }
                    Button("复制当前为 9:16 竖屏短视频切片") {
                        let vertical = CanvasSettings(width: 1080, height: 1920, fps: canvas.fps)
                        createSequence(named: "\(document.currentSequenceName) · 竖屏切片", canvas: vertical, copyCurrent: true)
                    }
                    Button("复制当前时间线副本") {
                        createSequence(named: "\(document.currentSequenceName) 副本", canvas: canvas, copyCurrent: true)
                    }
                    Button("重命名当前时间线…") {
                        sequenceNameDraft = document.currentSequenceName
                        renamingSequence = true
                    }
                    if document.sequenceSummaries.count > 1 {
                        Divider()
                        Button("删除当前时间线", role: .destructive) {
                            change { $0.deleteActiveSequence() }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "rectangle.stack").foregroundStyle(StudioPalette.accent)
                        Text(document.currentSequenceName).font(.subheadline.weight(.semibold))
                    }
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Menu {
                    Button("16:9 横屏 (1920×1080)") { setCanvas(width: 1920, height: 1080) }
                    Button("9:16 竖屏 (1080×1920)") { setCanvas(width: 1080, height: 1920) }
                    Button("1:1 方形 (1080×1080)") { setCanvas(width: 1080, height: 1080) }
                    Button("4:3 经典 (1440×1080)") { setCanvas(width: 1440, height: 1080) }
                    Divider()
                    ForEach(CanvasSettings.supportedFPS, id: \.self) { fps in
                        Button("帧率 \(fps) fps") { setCanvas(fps: fps) }
                    }
                } label: {
                    Text("\(canvas.shortAspectLabel) · \(canvas.fps)fps")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(StudioPalette.elevated, in: Capsule())
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Spacer()

                Button {
                    showSafeArea.toggle()
                } label: {
                    Text("安全区")
                        .font(.caption2.weight(.medium))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .foregroundStyle(showSafeArea ? StudioPalette.accent : .secondary)
                        .background(showSafeArea ? StudioPalette.accent.opacity(0.18) : StudioPalette.elevated, in: Capsule())
                }
                .buttonStyle(.plain)
                .help("显示短视频平台标题与按钮防遮挡安全框")
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(StudioPalette.panel)

            Divider().overlay(StudioPalette.border)

            // Cinema Black Viewport with True Aspect Ratio Frame
            ZStack {
                Color.black
                if document.clips.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles.tv")
                            .font(.system(size: 36, weight: .thin))
                            .foregroundStyle(.secondary)
                        Text("导入素材或让左侧 AI 从素材池自动组片")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        Button("导入视频 / 音频 / 图片…") { chooseMedia() }
                            .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                            .controlSize(.small)
                    }
                } else if readyPreview == previewInput, timeline != nil {
                    ZStack {
                        TimelinePlayerView(player: player, controlsStyle: .none)
                            .background(Color.black)
                        if showSafeArea {
                            SafeAreaOverlay(isPortrait: canvas.isPortrait)
                        }
                    }
                    .aspectRatio(aspect, contentMode: .fit)
                    .overlay(Rectangle().strokeBorder(.white.opacity(0.12), lineWidth: 1))
                    .padding(14)
                } else {
                    ProgressView("正在合成画面…").controlSize(.small)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let sel = positionedSelection {
                HStack(spacing: 8) {
                    Image(systemName: sel.track > 0 ? "film" : "waveform")
                        .font(.caption2).foregroundStyle(.secondary)
                    Text("\(sel.name) · \(canvas.width)×\(canvas.height) · \(String(format: "%.2fs", sel.length))")
                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary).lineLimit(1)
                    Spacer()
                    Button(showInspector ? "收起属性" : "展开属性") { showInspector.toggle() }
                        .buttonStyle(.link).font(.caption2)
                }
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(StudioPalette.panel)
            }
        }
        .frame(minWidth: 320, maxWidth: .infinity, maxHeight: .infinity)
    }

    @ToolbarContentBuilder
    private var controls: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button("工程库", systemImage: "house") { openWindow(id: "project-home") }
                .help("返回我的工程主页")
            Button("AI 工作台", systemImage: "sidebar.left") { showAgent.toggle() }
                .help("展开或收起左侧 AI 剪辑工作台")
        }
        ToolbarItemGroup {
            Menu("导入", systemImage: "square.and.arrow.down") {
                Button("导入视频、音频或图片…") { chooseMedia(addToTimeline: false) }
                Button("导入并直接上轨…") { chooseMedia(addToTimeline: true) }
                Divider()
                Button("导入 SRT 字幕…") { importSRT() }
                Button("导入原版 OpenChatCut 工程…") { importLegacy() }
            }

            Menu {
                Button("自动识别语言（中英混杂推荐）") { transcribe("auto") }
                Button("普通话（简体中文）") { transcribe("zh-CN") }
                Button("英语") { transcribe("en-US") }
                Button("日语") { transcribe("ja-JP") }
            } label: {
                Label("识别字幕", systemImage: "waveform.badge.mic")
            }
            .disabled(primarySpeechClip == nil || busy)
            .help("使用内置 Whisper C++ 离线转写当前片段并生成字幕")

            Menu("AI 辅助分析", systemImage: "wand.and.stars") {
                Button("智能剪除选中片段静音停顿") { removeSilences() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked)
                Button("检测选中视频硬切点并打标记") { detectCutsAndMark() }
                    .disabled(selectedIndex == nil)
                Divider()
                Button("平滑全轨音频切口（消除咔哒声）") {
                    change { $0.clips = TimelineEditing.smoothAudio($0.clips) }
                }.disabled(document.clips.isEmpty)
            }

            Button("属性", systemImage: "slider.horizontal.3") { showInspector.toggle() }
                .help("展开或收起右侧属性检视器")

            Button {
                exportSheet = true
            } label: {
                Text("导出")
                    .font(.callout.weight(.semibold))
                    .padding(.horizontal, 10).padding(.vertical, 3)
            }
            .buttonStyle(.borderedProminent)
            .tint(StudioPalette.accent)
            .disabled(document.clips.isEmpty && (document.captions?.isEmpty != false))
        }
    }

    private func refreshPreview(_ input: PreviewInput) async {
        guard !Task.isCancelled else { return }
        let current = player.currentTime().seconds
        if current.isFinite { playheadBeforeRefresh = current }
        player.pause()
        player.replaceCurrentItem(with: nil)
        timeline = nil
        readyPreview = nil
        guard !input.clips.isEmpty else { playheadBeforeRefresh = 0; return }
        do {
            let result = try await Timeline.build(
                input.clips,
                trackStates: input.trackStates,
                canvas: input.canvas,
                captions: input.captions,
                captionStyle: input.captionStyle,
                autoDuckBGM: input.autoDuckBGM
            )
            try Task.checkCancellation()
            timeline = result
            readyPreview = input
            player.replaceCurrentItem(with: result.playerItem())
            seek(min(playheadBeforeRefresh, result.composition.duration.seconds))
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }

    private func seek(_ seconds: Double) {
        guard seconds.isFinite, seconds >= 0 else { return }
        playheadBeforeRefresh = seconds
        guard player.currentItem != nil else { return }
        player.seek(to: CMTime(seconds: seconds, preferredTimescale: 60_000),
                    toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func toggleVoiceoverRecording() {
        if voiceover.isRecording {
            player.pause()
            guard let recorded = voiceover.stop() else { return }
            busy = true
            Task {
                defer { busy = false }
                do {
                    var clip = try await Timeline.inspect(recorded.url)
                    let audioLane = lanes.filter { $0 < 0 && trackStates[$0]?.locked != true }.max() ?? -1
                    clip.lane = audioLane
                    clip.audioOnly = true
                    clip.position = recorded.startTime
                    let placed = Timeline.positioned(document.clips)
                    let next = TimelineEditing.place([clip], on: placed, operation: .overwrite) ?? (placed + [clip])
                    change { proj in
                        proj.media = (proj.media ?? proj.clips) + [clip]
                        proj.clips = next
                    }
                    selection = clip.id
                } catch { self.error = error.localizedDescription }
            }
        } else {
            let startAt = playheadTime
            Task {
                do {
                    try await voiceover.start(at: startAt)
                    if player.currentItem != nil {
                        player.isMuted = true
                        player.playImmediately(atRate: 1.0)
                    }
                } catch { self.error = error.localizedDescription }
            }
        }
    }

    private func applyColorPreset(_ preset: ColorFilterPreset) {
        if let selID = selection {
            var placed = Timeline.positioned(document.clips)
            guard let idx = placed.firstIndex(where: { $0.id == selID }), placed[idx].track > 0 else { return }
            placed[idx].colorFilter = preset == .none ? nil : preset
            change { $0.clips = placed }
        } else {
            change { proj in
                for idx in proj.clips.indices where proj.clips[idx].track > 0 {
                    proj.clips[idx].colorFilter = preset == .none ? nil : preset
                }
            }
        }
    }

    private func applyBatchDissolves() {
        var placed = Timeline.positioned(document.clips)
        var appliedCount = 0
        for lane in Set(placed.map(\.track)).filter({ $0 > 0 && trackStates[$0]?.locked != true }) {
            let indices = placed.indices.filter { placed[$0].track == lane }
                .sorted { (placed[$0].position ?? 0) < (placed[$1].position ?? 0) }
            guard indices.count >= 2 else { continue }
            var cumulativeShift = 0.0
            for pos in 1..<indices.count {
                let prevIdx = indices[pos - 1]
                let curIdx = indices[pos]
                placed[curIdx].position = max(0, (placed[curIdx].position ?? 0) - cumulativeShift)
                let prevEnd = (placed[prevIdx].position ?? 0) + placed[prevIdx].length
                let curStart = placed[curIdx].position ?? 0
                if abs(prevEnd - curStart) < 0.08 {
                    let overlap = min(0.4, placed[prevIdx].length / 3, placed[curIdx].length / 3)
                    if overlap >= 0.1 {
                        placed[curIdx].position = max(0, curStart - overlap)
                        placed[curIdx].fadeIn = overlap
                        cumulativeShift += overlap
                        appliedCount += 1
                    }
                }
            }
        }
        guard appliedCount > 0 else {
            notices = "没有找到首尾紧邻的视频片段可添加叠化。"
            return
        }
        change { $0.clips = placed }
        notices = "已为 \(appliedCount) 处相邻切点添加平滑叠化转场。"
    }

    private func applySentenceCuts(clip: Clip, ranges: [CutRange]) {
        guard !ranges.isEmpty else { return }
        let placed = Timeline.positioned(document.clips)
        guard let target = placed.first(where: { $0.id == clip.id }),
              let cut = TimelineEditing.cut(
                ranges, from: target, in: placed,
                ripple: true, rippleAllTracks: rippleAllTracks, lockedTracks: lockedLanes
              ) else {
            error = "所选文稿区间重叠或目标轨道受限，无法执行删词剪辑。"
            return
        }
        let smoothed = TimelineEditing.smoothAudio(cut)
        let syncedCaptions = document.captions.map { TimelineEditing.rippleCaptions($0, cutting: ranges) }
        change {
            $0.clips = smoothed
            $0.captions = syncedCaptions
        }
    }

    private func addToTimeline(_ source: Clip) {
        _ = placeSource(source, operation: .append)
    }

    private func showSource(_ source: Clip) {
        player.pause()
        sourceEditPoint = playheadTime
        sourcePreview = source
    }

    private func placeSource(_ source: Clip, operation: TimelinePlacement, lane: Int? = nil, at time: Double? = nil) -> Bool {
        let placed = Timeline.positioned(document.clips)
        let compatibleLane = selectedIndex.map { document.clips[$0].track }.flatMap { ($0 > 0) == (source.track > 0) ? $0 : nil }
        let target = lane ?? (operation == .append ? source.track : compatibleLane ?? source.track)
        guard (target > 0) == (source.track > 0) else {
            error = "请选择同类型的音频或视频轨道。"
            return false
        }
        let cursor = time ?? player.currentTime().seconds
        let end = placed.filter { $0.track == target }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
        var clip = source
        clip.id = UUID()
        clip.lane = target
        clip.position = operation == .append ? end : max(0, cursor.isFinite ? cursor : 0)
        if document.effectiveCanvas.isPortrait, target > 0, clip.verticalBlurFill == nil {
            clip.verticalBlurFill = true
        }
        let incoming: [Clip]
        if autoSplitVideoAudio, target > 0, trackStates[-1]?.locked != true,
           let pair = clip.detachedAudioPair(audioLane: -1) {
            incoming = [pair.video, pair.audio]
        } else {
            incoming = [clip]
        }
        guard let next = TimelineEditing.place(incoming, on: placed, operation: operation) else {
            error = "无法在该时间放置片段。"
            return false
        }
        guard change({ $0.clips = next }) else { return false }
        selectedClips = linkedSelection ? Set(incoming.map(\.id)) : [incoming[0].id]
        selectedCaptionID = nil
        return true
    }

    private func dropMedia(_ drag: MediaDrag, lane: Int, at time: Double) -> Bool {
        guard drag.project == dragProject, let source = sources.first(where: { $0.id == drag.source }) else { return false }
        let targetLane = (lane > 0) == (source.track > 0) ? lane : source.track
        guard trackStates[targetLane]?.locked != true else {
            error = EditError.lockedTrack.localizedDescription
            return false
        }
        return placeSource(source, operation: .overwrite, lane: targetLane, at: time)
    }

    private func dropFilesOnTrack(_ urls: [URL], lane: Int, at time: Double) -> Bool {
        let valid = urls.filter(\.isFileURL)
        guard !valid.isEmpty, !busy else { return false }
        busy = true
        busyMessage = "正在导入素材到轨道…"
        Task {
            defer { busy = false; busyMessage = "" }
            var cursor = time
            for url in valid {
                do {
                    let type = try url.resourceValues(forKeys: [.contentTypeKey]).contentType
                    let source: Clip
                    if type?.conforms(to: .image) == true {
                        source = try await StillImage.makeClip(from: url)
                    } else {
                        source = try await Timeline.inspect(url)
                    }
                    let targetLane = (lane > 0) == (source.track > 0) ? lane : source.track
                    guard trackStates[targetLane]?.locked != true else { continue }
                    addSources([source], toTimeline: false)
                    if placeSource(source, operation: .overwrite, lane: targetLane, at: cursor) {
                        cursor += source.length
                    }
                } catch {
                    self.error = error.localizedDescription
                }
            }
        }
        return true
    }

    private func renameSource(_ id: Clip.ID, _ name: String) {
        var items = sources
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].title = name
        change { $0.media = items }
    }

    private func removeSource(_ id: Clip.ID) {
        let remaining = sources.filter { $0.id != id }
        change { project in
            project.media = remaining
            for index in (project.mediaBins ?? []).indices { project.mediaBins?[index].items.remove(id) }
        }
    }

    private func saveBin(_ bin: MediaBin) {
        var bins = document.mediaBins ?? []
        if let index = bins.firstIndex(where: { $0.id == bin.id }) { bins[index] = bin }
        else { bins.append(bin) }
        if change({ $0.mediaBins = bins }) { activeBin = bin.id }
    }

    private func removeBin(_ id: MediaBin.ID) {
        change { $0.mediaBins?.removeAll { $0.id == id } }
        if activeBin == id { activeBin = nil }
    }

    private func moveSource(_ id: Clip.ID, _ bin: MediaBin.ID?) {
        change { project in
            guard var bins = project.mediaBins else { return }
            for index in bins.indices {
                bins[index].items.remove(id)
                if bins[index].id == bin { bins[index].items.insert(id) }
            }
            project.mediaBins = bins
        }
    }

    private func saveSubclip(_ source: Clip) {
        var clip = source
        clip.id = UUID()
        clip.title = source.name + " · 子片段"
        addSources([clip])
    }

    private func addSources(_ clips: [Clip], toTimeline: Bool = false) {
        let items = sources + clips
        let canAppend = toTimeline && clips.allSatisfy { trackStates[$0.track]?.locked != true }
        let isPortrait = document.effectiveCanvas.isPortrait
        let placedExisting = Timeline.positioned(document.clips)
        var videoEnd = placedExisting.filter { $0.track == 1 }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
        var audioEnd = placedExisting.filter { $0.track == -1 }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
        var inserted: [Clip] = []
        if canAppend {
            for source in clips {
                var clip = source
                clip.id = UUID()
                if clip.track > 0 {
                    clip.position = videoEnd
                    if isPortrait, clip.verticalBlurFill == nil { clip.verticalBlurFill = true }
                    if autoSplitVideoAudio, trackStates[-1]?.locked != true,
                       let pair = clip.detachedAudioPair(audioLane: -1) {
                        inserted.append(pair.video)
                        inserted.append(pair.audio)
                        audioEnd = max(audioEnd, videoEnd + pair.audio.length)
                    } else {
                        inserted.append(clip)
                    }
                    videoEnd += clip.length
                } else {
                    clip.position = audioEnd
                    inserted.append(clip)
                    audioEnd += clip.length
                }
            }
        }
        if change({ project in
            project.media = items
            if let activeBin, let index = project.mediaBins?.firstIndex(where: { $0.id == activeBin }) {
                project.mediaBins?[index].items.formUnion(clips.map(\.id))
            }
            project.clips.append(contentsOf: inserted)
        }), canAppend {
            selectedClips = Set(inserted.map(\.id))
        }
        if toTimeline && !canAppend { error = "素材已导入。目标轨道已锁定，请解锁后添加到时间线。" }
    }

    private func detachAudio(_ clip: Clip) {
        let placed = Timeline.positioned(document.clips)
        guard let index = placed.firstIndex(where: { $0.id == clip.id }),
              trackStates[placed[index].track]?.locked != true,
              trackStates[-1]?.locked != true,
              let pair = placed[index].detachedAudioPair(audioLane: -1) else {
            error = "该片段没有可分离的音轨，或目标轨道已锁定。"
            return
        }
        var next = placed
        next[index] = pair.video
        next.append(pair.audio)
        if change({ $0.clips = next }) {
            selectedClips = linkedSelection ? [pair.video.id, pair.audio.id] : [pair.audio.id]
        }
    }

    private func unlinkClip(_ clip: Clip) {
        guard let group = clip.linkGroupID else { return }
        change { project in
            for idx in project.clips.indices where project.clips[idx].linkGroupID == group {
                project.clips[idx].linkGroupID = nil
            }
        }
        selectedClips = [clip.id]
    }

    private func selectClip(_ id: Clip.ID, extending: Bool) {
        selectedCaptionID = nil
        let bypassLink = NSEvent.modifierFlags.contains(.option)
        let targetIDs: Set<Clip.ID>
        if linkedSelection, !bypassLink,
           let clicked = document.clips.first(where: { $0.id == id }),
           let group = clicked.linkGroupID {
            targetIDs = Set(document.clips.filter { $0.linkGroupID == group }.map(\.id))
        } else {
            targetIDs = [id]
        }
        if extending {
            if selectedClips.contains(id) { selectedClips.subtract(targetIDs) }
            else { selectedClips.formUnion(targetIDs) }
        } else {
            selectedClips = targetIDs
        }
    }

    private func selectCaption(_ id: Caption.ID) {
        guard let caption = document.captions?.first(where: { $0.id == id }) else { return }
        selectedClips = []
        selectedCaptionID = id
        showInspector = true
        seek(caption.start)
    }

    private func addCaption() {
        let f = Double(document.effectiveCanvas.fps)
        let start = (playheadTime * f).rounded() / f
        let caption = Caption(start: start, end: start + 2, text: "输入字幕文字")
        guard caption.isValid else { return }
        change { $0.captions = (($0.captions ?? []) + [caption]).sorted { $0.start < $1.start } }
        selectCaption(caption.id)
    }

    private func updateCaption(_ caption: Caption) {
        guard caption.isValid, let index = document.captions?.firstIndex(where: { $0.id == caption.id }),
              document.captions?[index] != caption else { return }
        selectedClips = []
        selectedCaptionID = caption.id
        change { project in
            project.captions?[index] = caption
            project.captions?.sort { $0.start < $1.start }
        }
    }

    private func deleteCaption(_ id: Caption.ID) {
        guard document.captions?.contains(where: { $0.id == id }) == true else { return }
        change { $0.captions?.removeAll { $0.id == id } }
        if selectedCaptionID == id { selectedCaptionID = nil }
    }

    private func deleteSelection() {
        guard !selectedClips.isEmpty else { return }
        let kept = Timeline.positioned(document.clips).filter { !selectedClips.contains($0.id) }
        if change({ $0.clips = kept }) { selection = nil }
    }

    private func runTimelineCommand(_ command: TimelineCommand) {
        let placed = Timeline.positioned(document.clips)
        let selected = placed.filter { selectedClips.contains($0.id) }
        let clipboard = NSPasteboard.general
        let type = NSPasteboard.PasteboardType("dev.winurechatcut.timeline-clips")
        let frameDur = TimelineEditing.frameDuration(fps: document.effectiveCanvas.fps)
        switch command {
        case .copy, .cut:
            guard !selected.isEmpty, let data = try? JSONEncoder().encode(selected) else { return }
            if case .cut = command, selected.contains(where: { trackStates[$0.track]?.locked == true }) {
                error = EditError.lockedTrack.localizedDescription
                return
            }
            clipboard.clearContents()
            if clipboard.setData(data, forType: type), case .cut = command { deleteSelection() }
        case .paste, .duplicate:
            let copied: [Clip]
            let target: Double
            if case .paste = command {
                guard let data = clipboard.data(forType: type), data.count <= 5_000_000,
                      let items = try? JSONDecoder().decode([Clip].self, from: data),
                      items.allSatisfy({ $0.isValid && $0.position != nil }) else { return }
                copied = items
                target = playheadTime
            } else {
                copied = selected
                let targetLanes = Set(copied.map(\.track))
                target = placed.filter { targetLanes.contains($0.track) }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
            }
            guard let start = copied.compactMap(\.position).min() else { return }
            let incoming = copied.map { original -> Clip in
                var clip = original
                clip.id = UUID()
                clip.position = target + ((original.position ?? 0) - start)
                return clip
            }
            let mode: TimelinePlacement = if case .paste = command { .overwrite } else { .append }
            guard let next = TimelineEditing.place(incoming, on: placed, operation: mode) else {
                error = "片段超出了时间线可用的范围。"
                return
            }
            if change({ $0.clips = next }) { selectedClips = Set(incoming.map(\.id)) }
        case .delete:
            if let selectedCaptionID { deleteCaption(selectedCaptionID) }
            else { deleteSelection() }
        case .rippleDelete:
            rippleDelete()
        case .rippleTrimStart:
            rippleTrimAtPlayhead(trimHead: true)
        case .rippleTrimEnd:
            rippleTrimAtPlayhead(trimHead: false)
        case .selectAll:
            selectedCaptionID = nil
            selectedClips = Set(document.clips.map(\.id))
        case .deselect:
            selection = nil
        case .properties:
            showInspector = true
        case .step(let count):
            let current = player.currentTime().seconds
            if current.isFinite, let timeline {
                player.pause()
                seek(min(max(0, current + Double(count) * frameDur), timeline.composition.duration.seconds))
            }
        case .nudge(let count):
            guard let first = selected.compactMap(\.position).min() else { return }
            let delta = max(-first, Double(count) * frameDur)
            let next = placed.map { clip -> Clip in
                guard selectedClips.contains(clip.id) else { return clip }
                var adjusted = clip
                adjusted.position = (clip.position ?? 0) + delta
                return adjusted
            }
            if next != placed, next.allSatisfy(\.isValid) { change { $0.clips = next } }
        }
    }

    private func setTrackState(_ lane: Int, _ state: TimelineTrackState) {
        change { project in
            var states = project.trackStates ?? [:]
            states[lane] = state == TimelineTrackState() ? nil : state
            project.trackStates = states.isEmpty ? nil : states
        }
    }

    private func setTrackName(_ lane: Int, _ name: String) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.count <= 48 else { return }
        change { project in
            var names = project.trackNames ?? [:]
            names[lane] = cleaned.isEmpty ? nil : cleaned
            project.trackNames = names.isEmpty ? nil : names
            if !cleaned.isEmpty { project.timelineLanes = (project.timelineLanes ?? []).union([lane]) }
        }
    }

    private func removeTrack(_ lane: Int) {
        guard trackStates[lane]?.locked != true else {
            error = EditError.lockedTrack.localizedDescription
            return
        }
        change { project in
            project.clips = Timeline.positioned(project.clips).filter { $0.track != lane }
            if abs(lane) > 1 {
                project.timelineLanes?.remove(lane)
                project.trackNames?.removeValue(forKey: lane)
                project.trackStates?.removeValue(forKey: lane)
            }
        }
        selectedClips.formIntersection(document.clips.map(\.id))
    }

    private func createSequence(named name: String, canvas: CanvasSettings, copyCurrent: Bool) {
        do {
            var next = document
            try next.createSequence(named: name, canvas: canvas, copyCurrent: copyCurrent)
            change { $0 = next }
        } catch {
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    private func change(_ edit: (inout ProjectDocument) -> Void, showLockError: Bool = true) -> Bool {
        var next = document
        edit(&next)
        if next.currentSequenceID == document.currentSequenceID,
           next.clips != document.clips, trackStates.values.contains(where: \.locked) {
            let before = Timeline.positioned(document.clips).filter { trackStates[$0.track]?.locked == true }
            let after = Timeline.positioned(next.clips).filter { trackStates[$0.track]?.locked == true }
            guard before == after else {
                if showLockError { error = EditError.lockedTrack.localizedDescription }
                return false
            }
        }
        undoRelay.apply(next, to: $document, manager: undoManager)
        return true
    }

    private func commitTimelineEdit(_ edit: Clip) {
        var placed = Timeline.positioned(document.clips)
        guard edit.isValid, let index = placed.firstIndex(where: { $0.id == edit.id }) else { return }
        if !selectedClips.contains(edit.id) { selection = edit.id }
        guard placed[index] != edit else { return }
        let before = placed[index]
        let deltaPos = (edit.position ?? 0) - (before.position ?? 0)
        let deltaStart = edit.start - before.start
        let deltaEnd = edit.end - before.end
        if selectedClips.count > 1, before.start == edit.start, before.end == edit.end {
            let laneShift = edit.track - before.track
            for i in placed.indices where selectedClips.contains(placed[i].id) && i != index {
                let originalTrack = placed[i].track
                placed[i].position = max(0, (placed[i].position ?? 0) + deltaPos)
                if laneShift != 0, (originalTrack > 0) == (before.track > 0) {
                    let track = originalTrack + laneShift
                    if (originalTrack > 0) == (track > 0), lanes.contains(track), trackStates[track]?.locked != true {
                        placed[i].lane = track
                    }
                }
                guard placed[i].isValid else { return }
            }
        } else if linkedSelection, let group = before.linkGroupID, (abs(deltaStart) > 0.0001 || abs(deltaEnd) > 0.0001 || abs(deltaPos) > 0.0001) {
            for i in placed.indices where i != index && placed[i].linkGroupID == group && trackStates[placed[i].track]?.locked != true {
                placed[i].position = max(0, (placed[i].position ?? 0) + deltaPos)
                placed[i].start = max(0, min(placed[i].duration - 0.03, placed[i].start + deltaStart))
                placed[i].end = min(placed[i].duration, max(placed[i].start + 0.03, placed[i].end + deltaEnd))
                guard placed[i].isValid else { return }
            }
        }
        placed[index] = edit
        change { $0.clips = placed }
    }

    private func rippleDelete() {
        guard selectedClips.count == 1, let index = selectedIndex else { return }
        var clips = Timeline.positioned(document.clips)
        let removed = clips.remove(at: index)
        let removedStart = removed.position ?? 0
        let end = removedStart + removed.length
        for i in clips.indices {
            let sameTrack = clips[i].track == removed.track
            let crossTrack = rippleAllTracks && !lockedLanes.contains(clips[i].track)
            if (sameTrack || crossTrack) && (clips[i].position ?? 0) >= end - 0.0001 {
                clips[i].position = max(0, (clips[i].position ?? 0) - removed.length)
            }
        }
        let syncedCaptions = document.captions.map {
            TimelineEditing.rippleCaptions($0, cutting: [CutRange(start: removedStart, end: end)])
        }
        if change({
            $0.clips = clips
            $0.captions = syncedCaptions
        }) { selection = nil }
    }

    private func registerLiveMCPSession() {
        let id = liveSessionID
        LiveMCPServer.shared.register(.init(
            id: id,
            title: { fileURL?.deletingPathExtension().lastPathComponent ?? document.currentSequenceName },
            fileURL: { fileURL },
            document: { document },
            updateDocument: { mutate in
                var draft = document
                try mutate(&draft)
                guard change({ $0 = draft }, showLockError: false) else { throw EditError.lockedTrack }
            },
            queueProposal: { proposal, summary in
                showAgent = true
                liveExternalProposal = proposal
                liveExternalNote = summary ?? "收到来自外部 Agent 的 \(proposal.operations.count) 项剪辑提案。"
            },
            applyProposal: { proposal, summary in
                let result = try applyProposal(proposal)
                if let summary, !summary.isEmpty {
                    liveExternalNote = "\(summary)\n\(result)"
                }
                return result
            }
        ))
    }

    private func applyProposal(_ proposal: EditProposal) throws -> String {
        let updated = try proposal.apply(to: document)
        guard change({
            $0.clips = updated.clips
            $0.captions = updated.captions
            $0.canvas = updated.canvas
            $0.markers = updated.markers
            $0.captionStyle = updated.captionStyle
            $0.autoDuckBGM = updated.autoDuckBGM
        }, showLockError: false) else { throw EditError.lockedTrack }
        return "已应用更改（\(document.effectiveCanvas.shortAspectLabel) · \(document.clips.count) 个片段 · \(document.captions?.count ?? 0) 条字幕）。"
    }

    private func setCanvas(width: Int? = nil, height: Int? = nil, fps: Int? = nil) {
        let current = document.effectiveCanvas
        let next = CanvasSettings(
            width: width ?? current.width,
            height: height ?? current.height,
            fps: fps ?? current.fps
        )
        guard next.isValid else { return }
        change { proj in
            proj.canvas = next == .landscape1080p ? nil : next
            if next.isPortrait {
                for idx in proj.clips.indices where proj.clips[idx].track > 0 && proj.clips[idx].verticalBlurFill == nil {
                    proj.clips[idx].verticalBlurFill = true
                }
            }
        }
    }

    private func addMarkerAtPlayhead() {
        let f = Double(document.effectiveCanvas.fps)
        let time = max(0, (playheadTime * f).rounded() / f)
        let count = (document.markers?.count ?? 0) + 1
        let marker = TimelineMarker(time: time, title: "标记 \(count)")
        guard marker.isValid else { return }
        change {
            $0.markers = (($0.markers ?? []) + [marker]).sorted { $0.time < $1.time }
        }
    }

    private func removeSilences() {
        guard let index = selectedIndex else { return }
        let placed = Timeline.positioned(document.clips)
        let target = placed[index]
        busy = true
        Task {
            defer { busy = false }
            do {
                let silences = try await MediaAnalysis.detectSilences(in: target)
                guard !silences.isEmpty else {
                    notices = "未在该片段内检测到明显的静音停顿。"
                    return
                }
                let ranges = silences.map { CutRange(start: $0.timelineStart, end: $0.timelineEnd) }
                guard let cut = TimelineEditing.cut(
                    ranges, from: target, in: placed,
                    ripple: true, rippleAllTracks: rippleAllTracks, lockedTracks: lockedLanes
                ) else {
                    throw ProposalError.invalid("目标轨道存在重叠片段，无法执行自动波纹去停顿。")
                }
                let smoothed = TimelineEditing.smoothAudio(cut)
                let synced = document.captions.map { TimelineEditing.rippleCaptions($0, cutting: ranges) }
                if change({
                    $0.clips = smoothed
                    $0.captions = synced
                }) {
                    let saved = silences.reduce(0.0) { $0 + ($1.timelineEnd - $1.timelineStart) }
                    notices = String(format: "已自动剪除 %d 处静音停顿（缩短 %.2f 秒），并完成微淡化平滑。", silences.count, saved)
                }
            } catch { self.error = error.localizedDescription }
        }
    }

    private func detectCutsAndMark() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        busy = true
        Task {
            defer { busy = false }
            do {
                let cuts = try await MediaAnalysis.detectSceneCuts(in: target)
                guard !cuts.isEmpty else {
                    notices = "未在该片段中检测到明显的硬切镜头边界。"
                    return
                }
                let created = cuts.enumerated().map { idx, cut in
                    TimelineMarker(time: cut.timelineTime, title: "镜头 \(idx + 1)")
                }.filter(\.isValid)
                change {
                    $0.markers = (($0.markers ?? []) + created).sorted { $0.time < $1.time }
                }
                notices = "已在时间尺上标出 \(created.count) 处镜头切换点。"
            } catch { self.error = error.localizedDescription }
        }
    }

    private func relinkSource(_ original: Clip) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = original.originalURL == nil ? [.audio, .movie] : [.image]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                let replacement = if original.originalURL == nil { try await Timeline.inspect(url) }
                                  else { try await StillImage.makeClip(from: url) }
                let affected = (document.clips + sources).filter { $0.url == original.url }
                guard affected.allSatisfy({ $0.start >= replacement.start && $0.end <= replacement.end
                    && ($0.track < 0 || replacement.audioOnly != true) }) else {
                    throw ProposalError.invalid("替换素材需要覆盖现有片段的源时间范围，并包含对应的媒体类型。")
                }
                change { project in
                    for index in project.clips.indices where project.clips[index].url == original.url {
                        project.clips[index].url = replacement.url
                        project.clips[index].originalURL = replacement.originalURL
                        project.clips[index].duration = replacement.duration
                    }
                    if var media = project.media {
                        for index in media.indices where media[index].url == original.url {
                            media[index].url = replacement.url
                            media[index].originalURL = replacement.originalURL
                            media[index].duration = replacement.duration
                        }
                        project.media = media
                    }
                }
            } catch { self.error = error.localizedDescription }
        }
    }

    private func split(id: Clip.ID? = nil, at time: Double? = nil) {
        let placed = Timeline.positioned(document.clips)
        let cursor = time ?? playheadTime
        let targetID: Clip.ID? = id ?? selection ?? placed
            .filter { clip in
                let start = clip.position ?? 0
                return trackStates[clip.track]?.locked != true && cursor > start + 0.01 && cursor < start + clip.length - 0.01
            }
            .max(by: { $0.track < $1.track })?.id
        guard let targetID else { return }
        guard let result = TimelineEditing.splitLinked(
            placed, id: targetID, at: cursor, fps: document.effectiveCanvas.fps,
            linked: linkedSelection, lockedTracks: lockedLanes
        ) else {
            error = "请先把播放头移动到片段内部。"
            return
        }
        if change({ $0.clips = result.clips }) {
            selectedClips = Set(result.rightIDs)
            selectedCaptionID = nil
        }
    }

    private func rippleTrimAtPlayhead(trimHead: Bool) {
        let placed = Timeline.positioned(document.clips)
        let cursor = playheadTime
        let candidate = positionedSelection ?? placed
            .filter { clip in
                let start = clip.position ?? 0
                return trackStates[clip.track]?.locked != true && cursor > start + 0.02 && cursor < start + clip.length - 0.02
            }
            .max(by: { $0.track < $1.track })
        guard let target = candidate, trackStates[target.track]?.locked != true else { return }
        let start = target.position ?? 0
        let end = start + target.length
        guard cursor > start + 0.02 && cursor < end - 0.02 else { return }
        let cut = trimHead ? CutRange(start: start, end: cursor) : CutRange(start: cursor, end: end)
        guard let nextClips = TimelineEditing.cut(
            [cut], from: target, in: placed, ripple: true,
            rippleAllTracks: rippleAllTracks, lockedTracks: lockedLanes
        ) else { return }
        let nextCaptions = document.captions.map { TimelineEditing.rippleCaptions($0, cutting: [cut]) }
        if change({ project in
            project.clips = nextClips
            project.captions = nextCaptions
        }) {
            if trimHead { seek(start) }
        }
    }

    private func chooseMedia(addToTimeline: Bool = true) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie, .audio, .image]
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        importMedia(panel.urls, addToTimeline: addToTimeline)
    }

    private func importMedia(_ urls: [URL], addToTimeline: Bool) {
        guard !busy, !urls.isEmpty else { return }
        busy = true
        Task {
            defer { busy = false }
            var imported: [Clip] = []
            var problems: [String] = []
            for url in urls {
                do {
                    let type = try url.resourceValues(forKeys: [.contentTypeKey]).contentType
                    if type?.conforms(to: .image) == true {
                        imported.append(try await StillImage.makeClip(from: url))
                    } else {
                        imported.append(try await Timeline.inspect(url))
                    }
                } catch {
                    problems.append("\(url.lastPathComponent) — \(error.localizedDescription)")
                }
            }
            if !imported.isEmpty { addSources(imported, toTimeline: addToTimeline) }
            if !problems.isEmpty { error = problems.joined(separator: "\n") }
        }
    }

    private func chooseExport(audioOnly: Bool = false, burnCaptions: Bool = true) {
        guard let timeline, let readyPreview, readyPreview == previewInput else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [audioOnly ? .mpeg4Audio : .mpeg4Movie]
        panel.nameFieldStringValue = "\(document.currentSequenceName).\(audioOnly ? "m4a" : "mp4")"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard !readyPreview.clips.contains(where: { $0.url.resolvingSymlinksInPath() == url.resolvingSymlinksInPath() }) else {
            error = "请选择与源素材不同的导出路径。"
            return
        }
        let exportCues = burnCaptions ? (document.captions ?? []) : []
        let exportStyle = document.effectiveCaptionStyle
        busy = true
        Task {
            defer { busy = false }
            do {
                if !audioOnly && !burnCaptions && !readyPreview.captions.isEmpty {
                    let cleanTimeline = try await Timeline.build(
                        readyPreview.clips, trackStates: readyPreview.trackStates,
                        canvas: readyPreview.canvas, captions: [],
                        captionStyle: exportStyle, autoDuckBGM: readyPreview.autoDuckBGM
                    )
                    try await cleanTimeline.export(to: url, captions: [], captionStyle: exportStyle, audioOnly: false)
                } else {
                    try await timeline.export(to: url, captions: exportCues, captionStyle: exportStyle, audioOnly: audioOnly)
                }
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func importSRT() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "srt") ?? .text]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let cues = try Caption.readSRT(String(contentsOf: url, encoding: .utf8))
            change { $0.captions = (($0.captions ?? []) + cues).sorted { $0.start < $1.start } }
        } catch { self.error = error.localizedDescription }
    }

    private func transcribe(_ identifier: String) {
        guard let target = primarySpeechClip else { return }
        recognize(target, language: identifier, createCaptions: true)
    }

    private func recognize(_ clip: Clip, language: String, createCaptions: Bool) {
        guard !busy else { return }
        busy = true
        busyMessage = "正在准备离线语音识别…"
        Task {
            defer {
                busy = false
                busyMessage = ""
            }
            do {
                let transcript = try await SpeechCaptions().prepare(
                    clip.url,
                    locale: Locale(identifier: language)
                ) { status in
                    busyMessage = status
                }
                let sentences = transcript.groupedTimelineSentences(
                    for: clip, maxCharacters: document.effectiveCanvas.isPortrait ? 13 : 18
                )
                guard transcript.isValid, !sentences.isEmpty else {
                    throw ProposalError.invalid("片段范围内未识别到可用的语音内容。")
                }
                change { project in
                    project.transcripts = (project.transcripts ?? []).filter { $0.source != transcript.source } + [transcript]
                    if createCaptions {
                        let cues = sentences.map { Caption(start: $0.start, end: $0.end, text: $0.text) }.filter(\.isValid)
                        project.captions = ((project.captions ?? []) + cues).sorted { $0.start < $1.start }
                    }
                }
                workspaceTab = createCaptions ? "captions" : "transcript"
            } catch { self.error = error.localizedDescription }
        }
    }

    private func exportSRT() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "srt") ?? .text]
        panel.nameFieldStringValue = "\(document.currentSequenceName).srt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            guard !document.clips.contains(where: { $0.url.resolvingSymlinksInPath() == url.resolvingSymlinksInPath() }) else {
                throw CocoaError(.fileWriteFileExists)
            }
            try Caption.srt(document.captions ?? []).write(to: url, atomically: true, encoding: .utf8)
        } catch { self.error = error.localizedDescription }
    }

    private func exportFinalCut() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "fcpxml") ?? .xml]
        panel.nameFieldStringValue = "\(document.currentSequenceName).fcpxml"
        panel.message = "导出轨道、剪切点、画幅帧率和标记点。"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let snapshot = document.clips
        let exportCanvas = document.effectiveCanvas
        let exportMarkers = document.markers ?? []
        busy = true
        Task {
            defer { busy = false }
            do {
                guard !snapshot.contains(where: { $0.url.resolvingSymlinksInPath() == url.resolvingSymlinksInPath() }) else {
                    throw CocoaError(.fileWriteFileExists)
                }
                let xml = try await FinalCutExport.render(snapshot, canvas: exportCanvas, markers: exportMarkers)
                try xml.write(to: url, atomically: true, encoding: .utf8)
            } catch { self.error = error.localizedDescription }
        }
    }

    private func importLegacy() {
        let panel = NSOpenPanel()
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let confirm = NSAlert()
        confirm.messageText = "将原版工程的活动时间线添加到当前工程？"
        confirm.informativeText = "将导入工程包内可读的音视频。完成后可查看跳过的内容。"
        confirm.addButton(withTitle: "导入")
        confirm.addButton(withTitle: "取消")
        guard confirm.runModal() == .alertFirstButtonReturn else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                let legacy = try await Task.detached { try LegacyEdit.load(url) }.value
                let end = Timeline.positioned(document.clips).map { ($0.position ?? 0) + $0.length }.max() ?? 0
                let imported = await convertLegacyProject(legacy, shift: end)
                if !imported.clips.isEmpty { change { $0.clips.append(contentsOf: imported.clips) } }
                notices = imported.notices.joined(separator: "\n")
            } catch { self.error = error.localizedDescription }
        }
    }
}

private struct SafeAreaOverlay: View {
    let isPortrait: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Action & Title safe 90% frame
                Rectangle()
                    .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                    .foregroundStyle(.white.opacity(0.35))
                    .frame(width: w * 0.90, height: h * 0.90)

                if isPortrait {
                    // Short-video platform right-side icons & bottom caption UI mask zones
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.orange.opacity(0.14))
                                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(.orange.opacity(0.45), lineWidth: 1))
                                .frame(width: w * 0.16, height: h * 0.36)
                                .overlay {
                                    Text("互动栏\n遮挡区").font(.system(size: 9)).multilineTextAlignment(.center)
                                        .foregroundStyle(.orange)
                                }
                                .padding(.trailing, w * 0.03)
                                .padding(.bottom, h * 0.17)
                        }
                    }
                    VStack {
                        Spacer()
                        Rectangle()
                            .fill(Color.orange.opacity(0.12))
                            .overlay(alignment: .top) { Divider().overlay(.orange.opacity(0.45)) }
                            .frame(height: h * 0.14)
                            .overlay {
                                Text("短视频平台底部文案 / 进度条遮挡区")
                                    .font(.system(size: 10)).foregroundStyle(.orange)
                            }
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct StudioExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    let sequenceName: String
    let canvas: CanvasSettings
    let clipCount: Int
    let captionCount: Int
    let duration: Double
    let canExportVideo: Bool
    let canExportAudio: Bool
    var exportVideo: (Bool) -> Void
    var exportAudio: () -> Void
    var exportSRT: () -> Void
    var exportFCPXML: () -> Void

    @State private var burnCaptions = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "square.and.arrow.up.circle.fill")
                    .font(.title2).foregroundStyle(StudioPalette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("导出成片与交付文件").font(.title3.bold())
                    Text("\(sequenceName) · \(canvas.width)×\(canvas.height) · \(canvas.fps)fps · 共 \(String(format: "%.1f", duration)) 秒")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Divider().overlay(StudioPalette.border)

            if captionCount > 0 {
                Toggle("将 \(captionCount) 条花字字幕直接烧录进 MP4 画面", isOn: $burnCaptions)
                    .font(.callout)
            }

            VStack(spacing: 9) {
                exportRow(
                    title: "MP4 高清视频（H.264 + AAC）",
                    subtitle: "包含调色滤镜、竖屏模糊背景、自动闪避混音" + (burnCaptions && captionCount > 0 ? "及所见即所得字幕" : ""),
                    icon: "film.fill",
                    primary: true,
                    enabled: canExportVideo
                ) { exportVideo(burnCaptions) }

                exportRow(
                    title: "M4A 纯享混音音频",
                    subtitle: "适用于播客发布或提取伴奏与配音轨",
                    icon: "waveform",
                    primary: false,
                    enabled: canExportAudio,
                    action: exportAudio
                )

                exportRow(
                    title: "SRT 独立外挂字幕",
                    subtitle: "导出 \(captionCount) 条标准时间轴字幕文件",
                    icon: "captions.bubble",
                    primary: false,
                    enabled: captionCount > 0,
                    action: exportSRT
                )

                exportRow(
                    title: "Final Cut Pro 工程（FCPXML 1.10）",
                    subtitle: "无损移交多轨道剪切点、画幅帧率与标记点继续精修",
                    icon: "timeline.selection",
                    primary: false,
                    enabled: clipCount > 0,
                    action: exportFCPXML
                )
            }

            HStack {
                Spacer()
                Button("关闭") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }
        .padding(22)
        .frame(width: 500)
        .background(StudioPalette.panel)
        .preferredColorScheme(.dark)
    }

    private func exportRow(title: String, subtitle: String, icon: String,
                           primary: Bool, enabled: Bool, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(primary ? StudioPalette.accent : .secondary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.callout.weight(.semibold))
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            if primary {
                Button("导出 MP4", action: action)
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .disabled(!enabled)
            } else {
                Button("导出", action: action)
                    .buttonStyle(.bordered)
                    .disabled(!enabled)
            }
        }
        .padding(11)
        .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StudioPalette.border))
    }
}

@MainActor
func convertLegacyProject(_ legacy: LegacyEdit, shift: Double = 0) async -> (clips: [Clip], notices: [String]) {
    var clips: [Clip] = []
    var rejected = 0
    var simplified = 0
    var metadata: [URL: Clip] = [:]
    let order = legacy.trackOrder.isEmpty ? ["V2", "V1", "A1", "A2"] : legacy.trackOrder
    for item in legacy.items {
        let kind = item["kind"] as? String
        guard kind == "video" || kind == "audio", let source = item["src"] as? String,
              let url = legacy.media[source], let position = item["startFrame"] as? Double,
              let length = item["durationInFrames"] as? Double else {
            rejected += 1
            continue
        }
        do {
            if metadata[url] == nil { metadata[url] = try await Timeline.inspect(url) }
            guard var clip = metadata[url] else { continue }
            let track = item["track"] as? String ?? (kind == "audio" ? "A1" : "V1")
            let rank = order.firstIndex(of: track) ?? 0
            clip.id = UUID()
            clip.title = item["name"] as? String
            clip.lane = kind == "audio" ? -min(32, rank + 1) : min(32, max(1, order.count - rank))
            clip.audioOnly = kind == "audio"
            clip.position = shift + position / legacy.fps
            clip.start = max(clip.start, (item["srcInFrame"] as? Double ?? 0) / legacy.fps)
            clip.end = min(clip.duration, clip.start + length / legacy.fps)
            clip.volume = item["volume"] as? Double
            clip.fadeIn = (item["fadeInFrames"] as? Double ?? 0) / legacy.fps
            clip.fadeOut = (item["fadeOutFrames"] as? Double ?? 0) / legacy.fps
            if let rate = item["playbackRate"] as? Double, (0.25...4).contains(rate) {
                clip.speed = abs(rate - 1) < 0.0001 ? nil : rate
            }
            if let transform = item["transform"] as? [String: Any] {
                clip.opacity = transform["opacity"] as? Double
                clip.zoom = transform["scale"] as? Double
            }
            guard clip.isValid else { rejected += 1; continue }
            if ["effects", "filters", "keyframes", "transform"].contains(where: { item[$0] != nil }) {
                simplified += 1
            }
            clips.append(clip)
        } catch { rejected += 1 }
    }
    return (clips, legacy.notices + ["导入 \(clips.count) 个片段，跳过 \(rejected) 个，简化高级属性 \(simplified) 个。"])
}

@MainActor
final class ProjectUndo {
    func apply(_ next: ProjectDocument, to document: Binding<ProjectDocument>, manager: UndoManager?) {
        let previous = document.wrappedValue
        manager?.registerUndo(withTarget: self) { [weak manager] relay in
            MainActor.assumeIsolated { relay.apply(previous, to: document, manager: manager) }
        }
        document.wrappedValue = next
    }
}

struct CaptionEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var cues: [Caption]
    var at: Double
    var apply: ([Caption]) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("批量编辑时间轴字幕").font(.headline)
                Spacer()
                Button("在播放头添加", systemImage: "plus") {
                    cues.append(Caption(start: at.isFinite ? at : 0, end: (at.isFinite ? at : 0) + 2, text: "字幕"))
                }
            }
            List {
                ForEach($cues) { $cue in
                    HStack {
                        TextField("起点", value: $cue.start, format: .number).frame(width: 65)
                        TextField("终点", value: $cue.end, format: .number).frame(width: 65)
                        TextField("字幕文字", text: $cue.text)
                        Button("删除", systemImage: "trash") {
                            let id = cue.id
                            cues.removeAll { $0.id == id }
                        }.labelStyle(.iconOnly).buttonStyle(.borderless)
                    }
                }
            }
            HStack {
                Spacer()
                Button("取消", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("保存") { apply(cues.sorted { $0.start < $1.start }) }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .keyboardShortcut(.defaultAction).disabled(!cues.allSatisfy(\.isValid))
            }
        }
        .padding(16)
        .frame(width: 620, height: 400)
        .preferredColorScheme(.dark)
    }
}
