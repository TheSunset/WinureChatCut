import AppKit
import AVFoundation
import AVKit
import ScreenCaptureKit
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
        var overlays: [MotionGraphicOverlay]
        var autoDuckBGM: Bool
    }

    @Environment(\.undoManager) private var undoManager
    @Environment(\.openWindow) private var openWindow
    @AppStorage("editorShowsAgent") private var showAgent = true
    @AppStorage("editorShowsInspector") private var showInspector = false
    @AppStorage("linkedSelection") private var linkedSelection = true
    @AppStorage("autoSplitVideoAudio") private var autoSplitVideoAudio = true
    @AppStorage("mainTrackMagnet") private var mainTrackMagnet = false
    @Binding var document: ProjectDocument
    var fileURL: URL? = nil

    @State private var player = AVPlayer()
    @State private var playbackRate = 1.0
    @State private var rippleAllTracks = false
    @State private var showSafeArea = false
    @State private var showScopes = false
    @State private var scopeData: VideoScopeData?
    @State private var scopeTask: Task<Void, Never>?
    @State private var multicamReport: MediaAnalysis.MulticamSyncReport?
    @State private var multicamMuteNonRef = true
    @State private var selectedClips: Set<Clip.ID> = []
    @State private var selectedMedia: Set<Clip.ID> = []
    @State private var pendingDeleteMedia: [Clip] = []
    @State private var timelineZone: CutRange? = nil
    @State private var selectedCaptions: Set<Caption.ID> = []
    @State private var showPreviewCaptions = true
    @State private var timeline: Timeline?
    @State private var readyPreview: PreviewInput?
    @State private var busy = false
    @State private var busyMessage = ""
    @State private var exportTask: Task<Void, Never>?
    @State private var linkImportTask: Task<Void, Never>?
    @State private var showLinkImport = false
    @State private var showDesignStyles = false
    @State private var showMotionGraphics = false
    @State private var showHTMLStudio = false
    @State private var showBYOKStudio = false
    @State private var showASRSettings = false
    @State private var showSnapshotAlert = false
    @State private var newSnapshotName = ""
    @State private var selectedTransitionClipID: Clip.ID? = nil
    @AppStorage("studioThemeMode") private var themeMode = "dark"
    @State private var showFullscreenPreview = false
    @StateObject private var screenRecorder = ScreenRecorderController()
    @State private var error: String?
    @State private var captionEditor = false
    @State private var exportSheet = false
    @State private var exportCompletedURL: URL? = nil
    @State private var renamingSequence = false
    @State private var sequenceNameDraft = ""
    @StateObject private var codex = CodexChat()
    @StateObject private var antigravity = AntigravityChat()
    @StateObject private var claude = ClaudeChat()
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
        nonmutating set { selectedClips = newValue.map { [$0] } ?? []; selectedCaptions = [] }
    }
    private var selectedIndex: Int? { document.clips.firstIndex { $0.id == selection } }
    private var selectedCaption: Caption? { document.captions?.first { selectedCaptions.contains($0.id) } }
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
            captions: [],
            captionStyle: .standard,
            overlays: document.overlays ?? [],
            autoDuckBGM: document.autoDuckBGM == true
        )
    }

    private var selectedTrackIsLocked: Bool {
        guard let selectedIndex else { return false }
        return trackStates[document.clips[selectedIndex].track]?.locked == true
    }

    var body: some View {
        editorWithPrimarySheets
            .sheet(isPresented: $showMotionGraphics) { motionGraphicsSheetView }
            .sheet(isPresented: $showHTMLStudio) { htmlStudioSheetView }
            .sheet(isPresented: $showBYOKStudio) {
                BYOKGenerationSheet { generatedURL, isImage, appendToTimeline in
                    showBYOKStudio = false
                    importGeneratedMedia(generatedURL, isImage: isImage, appendToTimeline: appendToTimeline)
                }
            }
            .sheet(isPresented: $showASRSettings) {
                ASRSettingsSheet()
            }
            .alert("保存工程版本快照", isPresented: $showSnapshotAlert) {
                TextField("快照名称（如：精剪版 v2）", text: $newSnapshotName)
                Button("保存") {
                    let label = newSnapshotName.trimmingCharacters(in: .whitespacesAndNewlines)
                    change { doc in _ = doc.saveSnapshot(name: label) }
                    notices = "已保存工程快照「\(label.isEmpty ? "快照" : label)」。"
                    newSnapshotName = ""
                }
                Button("取消", role: .cancel) { newSnapshotName = "" }
            } message: {
                Text("将当前时间线片段、字幕、画布和标记保存为一个可随时回滚的快照版本。")
            }
            .sheet(isPresented: Binding(
                get: { multicamReport != nil },
                set: { if !$0 { multicamReport = nil } }
            )) { multicamSheetView }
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
            .alert(
                pendingDeleteMedia.count > 1 ? "移除 \(pendingDeleteMedia.count) 项素材？" : "移除素材「\(pendingDeleteMedia.first?.name ?? "")」？",
                isPresented: Binding(
                    get: { !pendingDeleteMedia.isEmpty },
                    set: { if !$0 { pendingDeleteMedia = [] } }
                )
            ) {
                let refCount = timelineReferenceCount(for: pendingDeleteMedia)
                if refCount > 0 {
                    Button("同时移除时间线上的 \(refCount) 个片段并删除", role: .destructive) {
                        confirmDeleteMedia(alsoRemoveFromTimeline: true)
                    }
                    Button("仅从素材库移除") {
                        confirmDeleteMedia(alsoRemoveFromTimeline: false)
                    }
                } else {
                    Button("移除", role: .destructive) {
                        confirmDeleteMedia(alsoRemoveFromTimeline: false)
                    }
                }
                Button("取消", role: .cancel) { pendingDeleteMedia = [] }
            } message: {
                let refCount = timelineReferenceCount(for: pendingDeleteMedia)
                if refCount > 0 {
                    Text("所选素材当前在时间线上被引用了 \(refCount) 次，你可以选择连同时间线片段一并移除，或仅从素材库中移除（本地原文件不会被删除）。")
                } else {
                    Text("将从当前工程的素材库中移除所选素材，本机原始文件不会被删除。")
                }
            }
    }

    private var editorWorkspace: some View {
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
        .preferredColorScheme(themeMode == "light" ? .light : .dark)
        .sheet(isPresented: $showFullscreenPreview) {
            fullscreenPreviewSheet
        }
        .toolbar { controls }
        .disabled(busy)
        .overlay(alignment: .bottomTrailing) { busyOverlay }
    }

    @ViewBuilder
    private var busyOverlay: some View {
        if busy {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text(busyMessage.isEmpty ? "正在处理媒体…" : busyMessage).font(.caption)
                if let exportTask {
                    Button("取消导出") { exportTask.cancel() }
                        .controlSize(.small)
                }
                if let linkImportTask {
                    Button("取消下载") { linkImportTask.cancel() }
                        .controlSize(.small)
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(StudioPalette.elevated, in: Capsule())
            .padding()
        }
    }

    private var editorWithLifecycle: some View {
        editorWorkspace
            .onAppear { registerLiveMCPSession() }
            .onDisappear {
                exportTask?.cancel()
                linkImportTask?.cancel()
                LiveMCPServer.shared.unregister(liveSessionID)
                antigravity.shutdown()
                claude.shutdown()
                _ = voiceover.stop()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
                LiveMCPServer.shared.activate(liveSessionID)
            }
            .task(id: previewInput) { [input = previewInput] in await refreshPreview(input) }
            .onChange(of: document.clips.map(\.id)) { _, ids in selectedClips.formIntersection(ids) }
            .onChange(of: sources.map(\.id)) { _, ids in selectedMedia.formIntersection(ids) }
            .onChange(of: selectedClips) { _, ids in
                if !ids.isEmpty {
                    selectedMedia = []
                    if ids.count == 1 && selectedCaptions.isEmpty { showInspector = true }
                }
            }
            .onChange(of: selectedMedia) { _, ids in
                if !ids.isEmpty {
                    selectedClips = []
                    selectedCaptions = []
                }
            }
            .onChange(of: document.captions?.map(\.id)) { _, ids in
                if let ids { selectedCaptions.formIntersection(ids) }
                else { selectedCaptions = [] }
            }
            .onChange(of: document.mediaBins?.map(\.id)) { _, ids in
                if let activeBin, ids?.contains(activeBin) != true { self.activeBin = nil }
            }
            .onChange(of: showScopes) { _, enabled in
                if enabled { refreshVideoScopes() } else { scopeTask?.cancel(); scopeData = nil }
            }
            .onChange(of: readyPreview) { _, _ in
                if showScopes { refreshVideoScopes() }
            }
            .onChange(of: playheadTime) { _, _ in
                if showScopes { refreshVideoScopes() }
            }
    }

    private var editorWithPrimarySheets: some View {
        editorWithLifecycle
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
            .sheet(isPresented: $exportSheet) { exportSheetView }
            .sheet(item: Binding(
                get: { exportCompletedURL.map { ExportCompletionItem(url: $0) } },
                set: { if $0 == nil { exportCompletedURL = nil } }
            )) { item in
                exportCompletedSheet(for: item.url)
            }
            .sheet(isPresented: $showLinkImport) {
                LinkedMediaImportSheet { url, append in answerLinkedImport(url, append: append) }
            }
            .sheet(isPresented: $showDesignStyles) { designStylesSheetView }
    }

    private var exportSheetView: some View {
        StudioExportSheet(
            sequenceName: document.currentSequenceName,
            canvas: document.effectiveCanvas,
            clipCount: document.clips.count,
            captionCount: document.captions?.count ?? 0,
            overlayCount: document.overlays?.count ?? 0,
            timelineDuration: timeline?.composition.duration ?? .zero,
            selectedRange: timelineZone.map { $0.start..<$0.end } ?? positionedSelection.flatMap { clip in
                guard let start = clip.position, clip.length > 0 else { return nil }
                return start..<(start + clip.length)
            },
            canExportVideo: timeline?.picture.instructions.isEmpty == false && readyPreview == previewInput,
            canExportAudio: timeline?.sound.inputParameters.isEmpty == false && readyPreview == previewInput,
            exportVideo: { format, exportUHD, burnCaptions, range in
                exportSheet = false
                chooseExport(audioOnly: false, burnCaptions: burnCaptions, range: range,
                             format: format, exportUHD: exportUHD)
            },
            exportAudio: { range in
                exportSheet = false
                chooseExport(audioOnly: true, burnCaptions: false, range: range)
            },
            exportMGAlpha: { range in
                exportSheet = false
                chooseExport(audioOnly: false, burnCaptions: true, range: range,
                             format: .captionOverlay, exportUHD: false)
            },
            exportMGJSON: {
                exportSheet = false
                exportOverlaysJSON()
            },
            exportSRT: {
                exportSheet = false
                exportSRT()
            },
            exportASS: {
                exportSheet = false
                exportASS()
            },
            exportTXT: {
                exportSheet = false
                exportTXTCaptions()
            },
            exportFCPXML: {
                exportSheet = false
                exportFinalCut()
            },
            exportEDL: {
                exportSheet = false
                exportEDL()
            },
            exportJianying: {
                exportSheet = false
                exportJianyingDraft()
            }
        )
    }

    private struct ExportCompletionItem: Identifiable {
        let url: URL
        var id: String { url.path }
    }

    private func exportCompletedSheet(for url: URL) -> some View {
        let sizeText: String = {
            if let vals = try? url.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey]) {
                if vals.isDirectory == true { return "工程草稿文件夹" }
                if let bytes = vals.fileSize {
                    return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
                }
            }
            return ""
        }()
        return VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(.green)
            VStack(spacing: 4) {
                Text("导出完成").font(.title3.bold())
                Text(url.lastPathComponent)
                    .font(.callout.weight(.medium))
                    .lineLimit(1)
                if !sizeText.isEmpty {
                    Text(sizeText).font(.caption).foregroundStyle(.secondary)
                }
                Text(url.deletingLastPathComponent().path)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            HStack(spacing: 10) {
                Button("在访达中显示") {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                }
                .buttonStyle(.bordered)
                Button("打开文件") {
                    NSWorkspace.shared.open(url)
                }
                .buttonStyle(.bordered)
                Button("完成") {
                    exportCompletedURL = nil
                }
                .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
            }
        }
        .padding(24)
        .frame(width: 400)
        .background(StudioPalette.panel)
    }

    private var designStylesSheetView: some View {
        DesignStylesSheet(
            activeStyle: document.designStyle,
            currentCaptionStyle: document.effectiveCaptionStyle,
            currentFilter: document.clips.first(where: { $0.track > 0 })?.colorFilter ?? .none,
            applyStyle: { style in
                change { doc in
                    doc.designStyle = style
                    doc.captionStyle = style.captionStyle
                    if style.defaultFilter != .none {
                        for i in doc.clips.indices where doc.clips[i].track > 0 {
                            doc.clips[i].colorFilter = style.defaultFilter
                        }
                    }
                }
                showDesignStyles = false
            }
        )
    }

    private var motionGraphicsSheetView: some View {
        MotionGraphicsSheet(
            overlays: document.overlays ?? [],
            playhead: playheadTime,
            defaultAccentHex: document.designStyle?.accentHex ?? "#F59E0B",
            save: { updated in
                change { $0.overlays = updated.isEmpty ? nil : updated }
                showMotionGraphics = false
            }
        )
    }

    private var htmlStudioSheetView: some View {
        HTMLMotionSheet(
            canvas: document.effectiveCanvas,
            playhead: playheadTime
        ) { bakedClip, targetLane, startPosition in
            showHTMLStudio = false
            var placed = bakedClip
            placed.lane = targetLane
            placed.position = max(0, startPosition)
            change { doc in
                var pool = doc.media ?? []
                pool.append(bakedClip)
                doc.media = pool
                doc.clips.append(placed)
                var lanesSet = doc.timelineLanes ?? []
                lanesSet.insert(targetLane)
                doc.timelineLanes = lanesSet
            }
            selection = placed.id
            workspaceTab = "media"
            notices = "HTML 动效「\(placed.name)」已烘焙为透明 ProRes 4444 片段并上轨至 V\(targetLane)。"
        }
    }

    @ViewBuilder
    private var multicamSheetView: some View {
        if let report = multicamReport {
            MulticamSyncSheet(
                report: report,
                muteNonReferenceVideoAudio: $multicamMuteNonRef,
                apply: {
                    let applied = MediaAnalysis.applyMulticamSync(
                        to: document.clips, report: report, muteNonReferenceVideoAudio: multicamMuteNonRef
                    )
                    change { doc in
                        doc.clips = applied
                        var lanesSet = doc.timelineLanes ?? []
                        for a in report.alignments { lanesSet.insert(a.suggestedLane) }
                        doc.timelineLanes = lanesSet
                    }
                    multicamReport = nil
                },
                cancel: { multicamReport = nil }
            )
        }
    }

    private var inspectorPane: some View {
        let activeTrClip: Clip? = selectedTransitionClipID.flatMap { trID in
            Timeline.positioned(document.clips).first(where: { $0.id == trID })
        }
        return EditorInspector(
            clip: positionedSelection,
            transitionClip: activeTrClip,
            caption: selectedCaption,
            allCaptions: document.captions ?? [],
            captionStyle: document.effectiveCaptionStyle,
            scopeData: scopeData,
            showScopes: showScopes,
            toggleScopes: { showScopes.toggle() },
            selectionCount: selectedClips.count,
            lanes: lanes.sorted(by: >),
            locked: selectedTrackIsLocked,
            saveClip: commitTimelineEdit,
            applyTransitionToTrack: { preset, dur in
                guard let trClip = activeTrClip else { return }
                let lane = trClip.track
                change { proj in
                    let laneIndices = proj.clips.indices.filter { proj.clips[$0].track == lane }
                    for idx in laneIndices.dropFirst() {
                        proj.clips[idx].transitionIn = preset == .none ? nil : preset
                        proj.clips[idx].transitionDuration = preset == .none ? nil : dur
                    }
                }
            },
            clearTransitionSelection: { selectedTransitionClipID = nil },
            saveCaption: updateCaption,
            saveAllCaptions: { cues in
                change { $0.captions = cues.sorted { $0.start < $1.start } }
            },
            selectCaption: { id in selectCaption(id, extending: false) },
            addCaption: addCaption,
            saveCaptionStyle: { style in
                change { $0.captionStyle = style == .standard ? nil : style }
            },
            removeCaption: deleteCaption,
            close: { showInspector = false }
        )
        .frame(minWidth: 250, idealWidth: 290, maxWidth: 360, maxHeight: .infinity)
    }

    private var timelinePane: some View {
        TrackStrip(
            clips: Timeline.positioned(document.clips),
            selection: selectedClips,
            captions: document.captions ?? [],
            selectedCaptions: selectedCaptions,
            captionsVisible: $showPreviewCaptions,
            fps: document.effectiveCanvas.fps,
            markers: document.markers ?? [],
            addMarker: addMarkerAtPlayhead,
            deleteMarker: { id in change { $0.markers?.removeAll { $0.id == id } } },
            rippleAllTracks: $rippleAllTracks,
            mainTrackMagnet: $mainTrackMagnet,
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
            setSelection: setClipSelection,
            handlePriorityDelete: handleMediaDeleteKey,
            zone: timelineZone,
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
            removeTrack: removeTrack,
            selectedTransitionClipID: $selectedTransitionClipID,
            updateClip: commitTimelineEdit
        )
    }

    private var agentPanel: some View {
        AgentPanel(
            codex: codex,
            antigravity: antigravity,
            claude: claude,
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
            persistSessions: { sessions in
                if document.chatSessions != sessions { document.chatSessions = sessions }
            },
            persistTranscript: { transcript in
                change { project in
                    project.transcripts = (project.transcripts ?? []).filter { $0.source != transcript.source } + [transcript]
                }
            },
            applyDesignStyle: { style in
                change { doc in
                    doc.designStyle = style
                    if let style {
                        doc.captionStyle = style.captionStyle == .standard ? nil : style.captionStyle
                        if style.defaultFilter != .none {
                            for idx in doc.clips.indices where doc.clips[idx].track > 0 {
                                doc.clips[idx].colorFilter = style.defaultFilter
                            }
                        }
                    }
                }
                if let style {
                    notices = "已绑定并应用设计风格「\(style.name)」。"
                } else {
                    notices = "已清除当前设计风格绑定。"
                }
            },
            openDesignStyles: { showDesignStyles = true },
            onCollapse: { showAgent = false }
        ) { proposal in
            try applyProposal(proposal)
        }
        .frame(minWidth: 300, idealWidth: 345, maxWidth: 460, maxHeight: .infinity)
    }

    private var libraryPane: some View {
        VStack(spacing: 0) {
            HStack(spacing: 3) {
                workspaceTabButton("媒体池", id: "media", icon: "photo.on.rectangle.angled")
                workspaceTabButton("素材库", id: "effects", icon: "square.grid.2x2")
                workspaceTabButton("文字稿", id: "transcript", icon: "text.word.spacing")
                workspaceTabButton("剧本", id: "screenplay", icon: "doc.richtext")
                workspaceTabButton("字幕", id: "captions", icon: "captions.bubble")
            }
            .padding(.horizontal, 6).padding(.vertical, 7)
            .background(StudioPalette.panel)

            Divider().overlay(StudioPalette.border)

            switch workspaceTab {
            case "screenplay":
                ScreenplayLibraryPane(
                    docs: document.writingDocs ?? [],
                    saveDoc: { doc in
                        change { proj in
                            var list = proj.writingDocs ?? []
                            if let idx = list.firstIndex(where: { $0.id == doc.id }) {
                                list[idx] = doc
                            } else {
                                list.append(doc)
                            }
                            proj.writingDocs = list
                        }
                    },
                    deleteDoc: { id in
                        change { proj in
                            proj.writingDocs?.removeAll { $0.id == id }
                            if proj.writingDocs?.isEmpty == true { proj.writingDocs = nil }
                        }
                    },
                    mentionInAgent: { doc in
                        showAgent = true
                        let ref = AgentReferenceItem(id: doc.id, kind: .writingDoc, name: doc.title, excerpt: doc.content)
                        if let idx = agentReferences.firstIndex(where: { $0.id == ref.id }) {
                            agentReferences[idx] = ref
                        } else {
                            agentReferences.append(ref)
                        }
                    }
                )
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
                    },
                    openASRSettings: { showASRSettings = true }
                )
            case "effects":
                StudioEffectsLibraryPane(
                    selectedClip: positionedSelection,
                    captionStyle: document.effectiveCaptionStyle,
                    autoDuckBGM: document.autoDuckBGM == true,
                    applyFilter: applyColorPreset,
                    applyTransition: { preset in
                        change { proj in
                            let targets: [Int]
                            if !selectedClips.isEmpty {
                                targets = proj.clips.indices.filter { selectedClips.contains(proj.clips[$0].id) && proj.clips[$0].track > 0 }
                            } else {
                                targets = proj.clips.indices.filter { proj.clips[$0].track > 0 }
                            }
                            for idx in targets {
                                proj.clips[idx].transitionIn = preset == .none ? nil : preset
                                if preset != .none, proj.clips[idx].transitionDuration == nil {
                                    proj.clips[idx].transitionDuration = 0.4
                                }
                            }
                        }
                    },
                    applyClipTransform: { transform in
                        guard !selectedClips.isEmpty else { return }
                        change { proj in
                            for idx in proj.clips.indices where selectedClips.contains(proj.clips[idx].id) {
                                transform(&proj.clips[idx])
                            }
                        }
                    },
                    importSoundToTimeline: { url in
                        Task {
                            do {
                                var clip = try await Timeline.inspect(url)
                                clip.audioOnly = true
                                clip.lane = -1
                                clip.position = max(0, playheadTime)
                                change { proj in
                                    var pool = proj.media ?? []
                                    if !pool.contains(where: { $0.url == url }) { pool.append(clip) }
                                    proj.media = pool
                                    proj.clips.append(clip)
                                    var laneSet = proj.timelineLanes ?? []
                                    laneSet.insert(-1)
                                    proj.timelineLanes = laneSet
                                }
                                selection = clip.id
                                notices = "已将「\(clip.name)」添加到 A1 音频轨。"
                            } catch {
                                self.error = error.localizedDescription
                            }
                        }
                    },
                    addMotionGraphic: { kind in
                        let start = max(0, playheadTime)
                        let defaultPos: CaptionStyle.VerticalPosition = switch kind {
                        case .titleCard, .keywordCard, .statMetric, .quoteCard: .middle
                        case .calloutBadge, .calloutPointer, .chapterBanner: .top
                        case .lowerThird, .progressBar, .socialFollow: .bottom
                        }
                        let overlay = MotionGraphicOverlay(
                            kind: kind,
                            start: start,
                            end: start + 3.0,
                            title: kind.defaultTitle,
                            subtitle: kind.defaultSubtitle,
                            accentHex: kind.defaultAccentHex,
                            position: defaultPos
                        )
                        change { proj in
                            var list = proj.overlays ?? []
                            list.append(overlay)
                            proj.overlays = list
                        }
                        notices = "已在播放头插入 3 秒「\(kind.label)」动效叠层。"
                    },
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
            selection: $selectedMedia,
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
            requestRemove: requestDeleteMedia,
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
                    Divider()
                    Button("语音转写引擎与阿里百炼配置…", systemImage: "gearshape") { showASRSettings = true }
                } label: {
                    Label("识别字幕", systemImage: "waveform.badge.mic")
                }
                .menuStyle(.borderedButton)
                .tint(StudioPalette.accent)
                .disabled(primarySpeechClip == nil || busy)
                .help("识别当前片段语音并生成时间轴字幕（支持阿里百炼云端 ASR / macOS 系统听写）")

                Button {
                    showASRSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(.bordered)
                .help("配置语音转写引擎（阿里百炼 API Key / Workspace ID）")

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
                    Text("支持阿里百炼云端 ASR（词级时间戳与说话人分离）及 macOS 系统听写。")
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

                Button {
                    showFullscreenPreview = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 7).padding(.vertical, 4)
                        .background(StudioPalette.elevated, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(timeline == nil)
                .help("大屏沉浸审片预览（Esc 退出）")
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
                        if showPreviewCaptions, let cues = document.captions, !cues.isEmpty {
                            LiveCaptionOverlay(
                                captions: cues,
                                style: document.effectiveCaptionStyle,
                                currentTime: { playheadTime }
                            )
                        }
                        if selectedClips.count == 1,
                           let activeClip = positionedSelection,
                           activeClip.track > 0,
                           activeClip.audioOnly != true {
                            CanvasTransformOverlay(
                                clip: activeClip,
                                locked: selectedTrackIsLocked,
                                commit: commitTimelineEdit
                            )
                        }
                        if showSafeArea {
                            SafeAreaOverlay(isPortrait: canvas.isPortrait)
                        }
                    }
                    .aspectRatio(aspect, contentMode: .fit)
                    .overlay(Rectangle().strokeBorder(.white.opacity(0.12), lineWidth: 1))
                    .overlay(alignment: .bottom) {
                        previewFloatingQuickBar
                    }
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

    private var fullscreenPreviewSheet: some View {
        let canvas = document.effectiveCanvas
        let aspect = CGFloat(canvas.width) / CGFloat(max(1, canvas.height))
        return VStack(spacing: 0) {
            HStack {
                Label("\(document.currentSequenceName) · 全屏审片预览", systemImage: "play.rectangle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Text("\(canvas.width)×\(canvas.height) · \(canvas.fps)fps")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.7))
                Button("退出审片（Esc）") { showFullscreenPreview = false }
                    .buttonStyle(.bordered)
                    .keyboardShortcut(.escape, modifiers: [])
            }
            .padding(14)
            .background(Color.black.opacity(0.92))

            ZStack {
                Color.black
                if timeline != nil {
                    ZStack {
                        TimelinePlayerView(player: player, controlsStyle: .inline)
                            .background(Color.black)
                        if showPreviewCaptions, let cues = document.captions, !cues.isEmpty {
                            LiveCaptionOverlay(
                                captions: cues,
                                style: document.effectiveCaptionStyle,
                                currentTime: { playheadTime }
                            )
                        }
                    }
                    .aspectRatio(aspect, contentMode: .fit)
                    .padding(16)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 960, minHeight: 620)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var previewFloatingQuickBar: some View {
        if selectedCaption != nil {
            let style = document.effectiveCaptionStyle
            HStack(spacing: 8) {
                Button {
                    showAgent = true
                } label: {
                    Label("AI 编辑", systemImage: "sparkles")
                        .font(.caption2.weight(.semibold))
                }
                .buttonStyle(.plain)

                Divider().frame(height: 12)

                Button {
                    showInspector = true
                } label: {
                    Label("批量编辑", systemImage: "pencil")
                        .font(.caption2.weight(.medium))
                }
                .buttonStyle(.plain)

                Divider().frame(height: 12)

                HStack(spacing: 4) {
                    ForEach([
                        (CaptionStyle.TextColor.white, Color.white),
                        (CaptionStyle.TextColor.yellow, Color.yellow),
                        (CaptionStyle.TextColor.orange, Color.orange),
                        (CaptionStyle.TextColor.cyan, Color.cyan)
                    ], id: \.0) { item in
                        Circle()
                            .fill(item.1)
                            .frame(width: 12, height: 12)
                            .overlay(
                                Circle().strokeBorder(style.effectiveTextColor == item.0 ? StudioPalette.accent : Color.black.opacity(0.35), lineWidth: style.effectiveTextColor == item.0 ? 2 : 0.8)
                            )
                            .onTapGesture {
                                var next = style
                                next.textColor = item.0
                                change { $0.captionStyle = next == .standard ? nil : next }
                            }
                    }
                }

                Divider().frame(height: 12)

                Button("A-") {
                    var next = style
                    next.fontScale = max(0.6, next.fontScale - 0.1)
                    change { $0.captionStyle = next == .standard ? nil : next }
                }
                .buttonStyle(.plain).font(.caption2.weight(.semibold))

                Button("A+") {
                    var next = style
                    next.fontScale = min(2.2, next.fontScale + 0.1)
                    change { $0.captionStyle = next == .standard ? nil : next }
                }
                .buttonStyle(.plain).font(.caption2.weight(.semibold))

                Button {
                    var next = style
                    let order: [CaptionStyle.VerticalPosition] = [.bottom, .middle, .top]
                    let idx = order.firstIndex(of: next.position) ?? 0
                    next.position = order[(idx + 1) % order.count]
                    change { $0.captionStyle = next == .standard ? nil : next }
                } label: {
                    Image(systemName: "arrow.up.and.down.text.horizontal").font(.caption2)
                }
                .buttonStyle(.plain)
                .help("切换字幕位置（底部 / 居中 / 顶部）")
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.4), radius: 8, y: 3)
            .padding(.bottom, 10)
        } else if let sel = positionedSelection, selectedClips.count == 1, sel.track > 0 {
            HStack(spacing: 10) {
                Button {
                    showAgent = true
                } label: {
                    Label("AI 编辑", systemImage: "sparkles")
                        .font(.caption2.weight(.semibold))
                }
                .buttonStyle(.plain)

                Divider().frame(height: 12)

                Button {
                    insertFreezeFrame()
                } label: {
                    Label("定格帧", systemImage: "camera.metering.center.weighted")
                        .font(.caption2.weight(.medium))
                }
                .buttonStyle(.plain)
                .disabled(busy)

                Button {
                    var edited = sel
                    edited.flipHorizontal = !(edited.flipHorizontal == true)
                    commitTimelineEdit(edited)
                } label: {
                    Image(systemName: "arrow.left.and.right.righttriangle.left.righttriangle.right")
                        .font(.caption2)
                }
                .buttonStyle(.plain)
                .disabled(selectedTrackIsLocked)
                .help("水平翻转画面")

                Button {
                    var edited = sel
                    edited.zoom = nil
                    edited.zoomEnd = nil
                    edited.offsetX = nil
                    edited.offsetY = nil
                    edited.rotation = nil
                    commitTimelineEdit(edited)
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.caption2)
                }
                .buttonStyle(.plain)
                .disabled(selectedTrackIsLocked)
                .help("重置缩放/位移/旋转")

                Divider().frame(height: 12)

                Button {
                    showInspector = true
                } label: {
                    Image(systemName: "slider.horizontal.3").font(.caption2)
                }
                .buttonStyle(.plain)
                .help("打开属性检查器")
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.4), radius: 8, y: 3)
            .padding(.bottom, 10)
        }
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
                Button("从媒体链接导入…") { showLinkImport = true }
                Divider()
                Button(screenRecorder.isRecording ? "停止屏幕录制" : "录制屏幕演示（ScreenCaptureKit）") {
                    toggleScreenRecording()
                }
                Button("AI 媒体与离线配音生成（BYOK / 本机）…") { showBYOKStudio = true }
                Divider()
                Button("导入 SRT 字幕…") { importSRT() }
                Button("导入 ChatCut / OpenChatCut 工程…") { importLegacy() }
            }

            if screenRecorder.isRecording {
                Button {
                    toggleScreenRecording()
                } label: {
                    Label(String(format: "停止录屏 %02d:%02d", Int(screenRecorder.elapsed) / 60, Int(screenRecorder.elapsed) % 60),
                          systemImage: "stop.circle.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }

            Menu {
                Button("自动识别语言（中英混杂推荐）") { transcribe("auto") }
                Button("普通话（简体中文）") { transcribe("zh-CN") }
                Button("英语") { transcribe("en-US") }
                Button("日语") { transcribe("ja-JP") }
                Divider()
                Button("语音转写引擎与阿里百炼配置…", systemImage: "gearshape") { showASRSettings = true }
            } label: {
                Label("识别字幕", systemImage: "waveform.badge.mic")
            }
            .disabled(primarySpeechClip == nil || busy)
            .help("使用阿里百炼云端 ASR 或系统听写转写当前片段并生成字幕")

            Menu("AI 辅助分析", systemImage: "wand.and.stars") {
                Button("智能剪除选中片段静音停顿") { removeSilences() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked)
                Button("口播智能去口癖（嗯/啊/那个…）") { cleanFillerWords() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked || busy)
                Button("AI 人脸追踪自动构图（竖屏居中）") { runFaceTrackingReframe() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked || busy)
                Button("音频响度标准化（-14 LUFS）") { runLoudnessNormalization() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked || busy)
                Divider()
                Button("检测选中视频硬切点并打标记") { detectCutsAndMark() }
                    .disabled(selectedIndex == nil)
                Button("检测音乐节拍并自动打点") { detectBeatsAndMark() }
                    .disabled(selectedIndex == nil || busy)
                Button("一键人声隔离 / 降噪去混响") { toggleVoiceIsolation() }
                    .disabled(selectedIndex == nil || selectedTrackIsLocked || busy)
                Button("多机位音频自动同步…") { runMulticamSync() }
                    .disabled(multicamCandidates.count < 2 || busy)
                Divider()
                Button("在播放头插入定格帧（2 秒）") { insertFreezeFrame() }
                    .disabled(timeline == nil || busy)
                Button("导出当前画面为高清 PNG…") { exportCurrentFramePNG() }
                    .disabled(timeline == nil || busy)
                Divider()
                Button("品牌设计风格预设（Design Styles）…") { showDesignStyles = true }
                Button("动效字卡与花字叠层（Motion Graphics）…") { showMotionGraphics = true }
                Button("HTML / Canvas 透明动效视频轨…") { showHTMLStudio = true }
                Divider()
                Button("工程体检与缺失素材诊断") { runProjectValidation() }
                Button("保存当前工程配置为本地模板…") { saveProjectAsTemplate() }
                Divider()
                Button("平滑全轨音频切口（消除咔哒声）") {
                    change { $0.clips = TimelineEditing.smoothAudio($0.clips) }
                }.disabled(document.clips.isEmpty)
            }

            Menu {
                Button("快速保存：粗剪版") {
                    change { _ = $0.saveSnapshot(name: "粗剪版") }
                    notices = "已保存工程快照「粗剪版」。"
                }
                Button("快速保存：精剪版") {
                    change { _ = $0.saveSnapshot(name: "精剪版") }
                    notices = "已保存工程快照「精剪版」。"
                }
                Button("快速保存：交付版") {
                    change { _ = $0.saveSnapshot(name: "交付版") }
                    notices = "已保存工程快照「交付版」。"
                }
                Button("自定义名称保存快照…") {
                    newSnapshotName = "版本 \((document.snapshots?.count ?? 0) + 1)"
                    showSnapshotAlert = true
                }
                if let snaps = document.snapshots, !snaps.isEmpty {
                    Divider()
                    ForEach(snaps) { snap in
                        Menu("\(snap.name)（\(snap.clips.count) 段 · \(snap.createdAt.formatted(date: .omitted, time: .shortened))）") {
                            Button("恢复到此版本（可撤销）") {
                                change { _ = $0.restoreSnapshot(id: snap.id) }
                                notices = "已恢复工程快照「\(snap.name)」（可按 ⌘Z 撤销）。"
                            }
                            Button("删除此快照", role: .destructive) {
                                change { $0.deleteSnapshot(id: snap.id) }
                            }
                        }
                    }
                } else {
                    Divider()
                    Text("暂无历史快照").foregroundStyle(.secondary)
                }
            } label: {
                Label("快照", systemImage: "clock.arrow.circlepath")
            }
            .help("保存或回滚工程版本快照")

            Button {
                themeMode = themeMode == "light" ? "dark" : "light"
            } label: {
                Image(systemName: themeMode == "light" ? "moon.stars" : "sun.max")
            }
            .help(themeMode == "light" ? "切换至深色剪辑主题" : "切换至浅色明亮主题（ChatCut 风格）")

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
                overlays: input.overlays,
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
        selectedCaptions = []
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
        selectedMedia.remove(id)
    }

    private func timelineReferenceCount(for assets: [Clip]) -> Int {
        let urls = Set(assets.map { $0.url.standardizedFileURL })
        return document.clips.filter { urls.contains($0.url.standardizedFileURL) }.count
    }

    private func handleMediaDeleteKey() -> Bool {
        guard workspaceTab == "media", !selectedMedia.isEmpty else { return false }
        requestDeleteMedia(Array(selectedMedia))
        return true
    }

    private func requestDeleteMedia(_ ids: [Clip.ID]) {
        let idSet = Set(ids)
        let targets = sources.filter { idSet.contains($0.id) }
        guard !targets.isEmpty else { return }
        let urls = Set(targets.map { $0.url.standardizedFileURL })
        if let lockedClip = document.clips.first(where: { urls.contains($0.url.standardizedFileURL) && trackStates[$0.track]?.locked == true }) {
            let trackLabel = lockedClip.track > 0 ? "V\(lockedClip.track)" : "A\(-lockedClip.track)"
            error = "无法移除：所选素材正被已锁定轨道 \(trackLabel) 引用，请先解锁对应轨道。"
            return
        }
        pendingDeleteMedia = targets
    }

    private func confirmDeleteMedia(alsoRemoveFromTimeline: Bool) {
        let targets = pendingDeleteMedia
        pendingDeleteMedia = []
        guard !targets.isEmpty else { return }
        let idSet = Set(targets.map(\.id))
        let urls = Set(targets.map { $0.url.standardizedFileURL })
        let remainingMedia = sources.filter { !idSet.contains($0.id) }
        change { project in
            project.media = remainingMedia
            for index in (project.mediaBins ?? []).indices {
                project.mediaBins?[index].items.subtract(idSet)
            }
            if alsoRemoveFromTimeline {
                project.clips = Timeline.positioned(project.clips).filter { !urls.contains($0.url.standardizedFileURL) }
            }
        }
        selectedMedia.subtract(idSet)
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

    @discardableResult
    private func addSources(_ clips: [Clip], toTimeline: Bool = false) -> Bool {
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
        let committed = change { project in
            project.media = items
            if let activeBin, let index = project.mediaBins?.firstIndex(where: { $0.id == activeBin }) {
                project.mediaBins?[index].items.formUnion(clips.map(\.id))
            }
            project.clips.append(contentsOf: inserted)
        }
        if committed && canAppend {
            selectedClips = Set(inserted.map(\.id))
        }
        if committed && toTimeline && !canAppend { error = "素材已导入。目标轨道已锁定，请解锁后添加到时间线。" }
        return committed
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
        selectedCaptions = []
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

    private func setClipSelection(_ ids: Set<Clip.ID>, _ captionIDs: Set<Caption.ID> = []) {
        selectedCaptions = captionIDs
        if !ids.isEmpty || !captionIDs.isEmpty {
            selectedMedia = []
        }
        if ids.isEmpty {
            selectedClips = []
            return
        }
        let bypassLink = NSEvent.modifierFlags.contains(.option)
        if linkedSelection, !bypassLink {
            let groups = Set(document.clips.filter { ids.contains($0.id) }.compactMap(\.linkGroupID))
            if !groups.isEmpty {
                let expanded = Set(document.clips.filter { ids.contains($0.id) || ($0.linkGroupID.map { groups.contains($0) } == true) }.map(\.id))
                selectedClips = expanded
                return
            }
        }
        selectedClips = ids
    }

    private func selectCaption(_ id: Caption.ID, extending: Bool = false) {
        guard let caption = document.captions?.first(where: { $0.id == id }) else { return }
        selectedClips = []
        selectedMedia = []
        if extending {
            if selectedCaptions.contains(id) { selectedCaptions.remove(id) }
            else { selectedCaptions.insert(id) }
        } else {
            selectedCaptions = [id]
            showInspector = true
            seek(caption.start)
        }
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
        selectedCaptions = [caption.id]
        change { project in
            project.captions?[index] = caption
            project.captions?.sort { $0.start < $1.start }
        }
    }

    private func deleteCaption(_ id: Caption.ID) {
        guard document.captions?.contains(where: { $0.id == id }) == true else { return }
        change { $0.captions?.removeAll { $0.id == id } }
        selectedCaptions.remove(id)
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
        case .paste, .pasteInsert, .duplicate:
            let copied: [Clip]
            let target: Double
            let isInsert: Bool
            if case .paste = command {
                guard let data = clipboard.data(forType: type), data.count <= 5_000_000,
                      let items = try? JSONDecoder().decode([Clip].self, from: data),
                      items.allSatisfy({ $0.isValid && $0.position != nil }) else { return }
                copied = items
                target = playheadTime
                isInsert = false
            } else if case .pasteInsert = command {
                guard let data = clipboard.data(forType: type), data.count <= 5_000_000,
                      let items = try? JSONDecoder().decode([Clip].self, from: data),
                      items.allSatisfy({ $0.isValid && $0.position != nil }) else { return }
                copied = items
                target = playheadTime
                isInsert = true
            } else {
                copied = selected
                let targetLanes = Set(copied.map(\.track))
                target = placed.filter { targetLanes.contains($0.track) }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
                isInsert = false
            }
            guard let start = copied.compactMap(\.position).min() else { return }
            let incoming = copied.map { original -> Clip in
                var clip = original
                clip.id = UUID()
                clip.position = target + ((original.position ?? 0) - start)
                return clip
            }
            let mode: TimelinePlacement
            if case .duplicate = command { mode = .append }
            else { mode = isInsert ? .insert : .overwrite }
            guard let next = TimelineEditing.place(incoming, on: placed, operation: mode) else {
                error = "片段超出了时间线可用的范围。"
                return
            }
            if change({ $0.clips = next }) { selectedClips = Set(incoming.map(\.id)) }
        case .pasteEffects:
            guard !selected.isEmpty,
                  let data = clipboard.data(forType: type), data.count <= 5_000_000,
                  let items = try? JSONDecoder().decode([Clip].self, from: data),
                  let source = items.first else { return }
            let next = placed.map { clip -> Clip in
                guard selectedClips.contains(clip.id), trackStates[clip.track]?.locked != true else { return clip }
                return clip.applyingAttributes(from: source)
            }
            if next != placed { change { $0.clips = next } }
        case .delete:
            if !selectedCaptions.isEmpty || !selectedClips.isEmpty {
                let clipIDs = selectedClips
                let captionIDs = selectedCaptions
                var keptClips = Timeline.positioned(document.clips).filter { !clipIDs.contains($0.id) }
                if mainTrackMagnet && !clipIDs.isEmpty {
                    keptClips = TimelineEditing.compactTrack(1, in: keptClips, lockedTracks: lockedLanes)
                }
                if change({ project in
                    if !clipIDs.isEmpty { project.clips = keptClips }
                    if !captionIDs.isEmpty { project.captions?.removeAll { captionIDs.contains($0.id) } }
                }) {
                    selectedClips = []
                    selectedCaptions = []
                }
            } else if let zone = timelineZone {
                let next = TimelineEditing.cutZone(zone, from: placed, ripple: mainTrackMagnet, lockedTracks: lockedLanes)
                if change({ $0.clips = next }) { timelineZone = nil }
            }
        case .deleteGap(let gap):
            let next = TimelineEditing.closeGap(gap, in: placed, allTracks: rippleAllTracks, lockedTracks: lockedLanes)
            if next != placed {
                let gapRange = CutRange(start: gap.start, end: gap.end)
                change { proj in
                    proj.clips = next
                    if rippleAllTracks, let cues = proj.captions {
                        proj.captions = TimelineEditing.rippleCaptions(cues, cutting: [gapRange])
                    }
                }
            }
        case .removeTransition(let clipID):
            change { proj in
                if let idx = proj.clips.firstIndex(where: { $0.id == clipID }) {
                    proj.clips[idx].transitionIn = nil
                    proj.clips[idx].transitionDuration = nil
                }
            }
            if selectedTransitionClipID == clipID { selectedTransitionClipID = nil }
        case .rippleDelete:
            if !selectedClips.isEmpty {
                rippleDelete()
            } else if let zone = timelineZone {
                let next = TimelineEditing.cutZone(zone, from: placed, ripple: true, lockedTracks: lockedLanes)
                let nextCaptions = TimelineEditing.rippleCaptions(document.captions ?? [], cutting: [zone])
                if change({
                    $0.clips = next
                    if $0.captions != nil { $0.captions = nextCaptions }
                }) {
                    timelineZone = nil
                    seek(zone.start)
                }
            }
        case .rippleTrimStart:
            rippleTrimAtPlayhead(trimHead: true)
        case .rippleTrimEnd:
            rippleTrimAtPlayhead(trimHead: false)
        case .toggleEnabled:
            guard !selected.isEmpty else { return }
            let unlockedSelected = selected.filter { trackStates[$0.track]?.locked != true }
            guard !unlockedSelected.isEmpty else {
                error = EditError.lockedTrack.localizedDescription
                return
            }
            let shouldEnable = unlockedSelected.allSatisfy(\.isDisabled)
            let targetIDs = Set(unlockedSelected.map(\.id))
            let next = placed.map { clip -> Clip in
                guard targetIDs.contains(clip.id) else { return clip }
                var copy = clip
                copy.disabled = shouldEnable ? nil : true
                return copy
            }
            change { $0.clips = next }
        case .splitAll:
            guard let result = TimelineEditing.splitAll(
                placed,
                at: playheadTime,
                fps: document.effectiveCanvas.fps,
                lockedTracks: lockedLanes
            ) else { return }
            if change({ $0.clips = result.clips }) {
                selectedClips = Set(result.rightIDs)
            }
        case .toggleLink:
            guard !selected.isEmpty else { return }
            let hasLink = selected.contains { $0.linkGroupID != nil }
            if hasLink {
                let groups = Set(selected.compactMap(\.linkGroupID))
                let next = placed.map { clip -> Clip in
                    guard selectedClips.contains(clip.id) || (clip.linkGroupID.map { groups.contains($0) } == true) else { return clip }
                    var copy = clip
                    copy.linkGroupID = nil
                    return copy
                }
                change { $0.clips = next }
            } else if selected.count >= 2 {
                let newGroup = UUID()
                let next = placed.map { clip -> Clip in
                    guard selectedClips.contains(clip.id) else { return clip }
                    var copy = clip
                    copy.linkGroupID = newGroup
                    return copy
                }
                change { $0.clips = next }
            }
        case .toggleInspector:
            showInspector.toggle()
        case .moveTrack(let direction):
            guard !selected.isEmpty else { return }
            var addedLanes = Set<Int>()
            let next = placed.map { clip -> Clip in
                guard selectedClips.contains(clip.id), trackStates[clip.track]?.locked != true else { return clip }
                let candidate = clip.track > 0 ? clip.track + direction : clip.track - direction
                guard (clip.track > 0) == (candidate > 0), (-32...32).contains(candidate),
                      trackStates[candidate]?.locked != true else { return clip }
                var moved = clip
                moved.lane = candidate
                addedLanes.insert(candidate)
                return moved
            }
            if next != placed {
                change { project in
                    project.clips = next
                    if !addedLanes.isEmpty {
                        project.timelineLanes = (project.timelineLanes ?? []).union(addedLanes)
                    }
                }
            }
        case .selectAfter(let trackOnly):
            let activeTrack = trackOnly ? selected.first?.track : nil
            let t = playheadTime - 0.001
            let ids = Set(placed.filter { clip in
                if let activeTrack, clip.track != activeTrack { return false }
                return (clip.position ?? 0) + clip.length > t
            }.map(\.id))
            setClipSelection(ids)
        case .selectBefore(let trackOnly):
            let activeTrack = trackOnly ? selected.first?.track : nil
            let t = playheadTime + 0.001
            let ids = Set(placed.filter { clip in
                if let activeTrack, clip.track != activeTrack { return false }
                return (clip.position ?? 0) < t
            }.map(\.id))
            setClipSelection(ids)
        case .setZoneIn:
            let t = max(0, playheadTime)
            let end = max(t + frameDur, timelineZone?.end ?? (timeline?.composition.duration.seconds ?? (t + 5)))
            timelineZone = CutRange(start: t, end: end)
        case .setZoneOut:
            let t = max(frameDur, playheadTime)
            let start = min(t - frameDur, timelineZone?.start ?? 0)
            timelineZone = CutRange(start: max(0, start), end: t)
        case .clearZone:
            timelineZone = nil
        case .setZoneFromSelection:
            guard let minStart = selected.compactMap(\.position).min(),
                  let maxEnd = selected.map({ ($0.position ?? 0) + $0.length }).max(),
                  maxEnd > minStart else { return }
            timelineZone = CutRange(start: minStart, end: maxEnd)
        case .jumpMarker(let forward):
            let sorted = (document.markers ?? []).sorted { $0.time < $1.time }
            let target = forward
                ? sorted.first { $0.time > playheadTime + 0.01 }
                : sorted.last { $0.time < playheadTime - 0.01 }
            if let target { seek(target.time) }
        case .deleteMarkerAtPlayhead:
            if let hit = (document.markers ?? []).min(by: { abs($0.time - playheadTime) < abs($1.time - playheadTime) }),
               abs(hit.time - playheadTime) <= 0.25 {
                change { $0.markers?.removeAll { $0.id == hit.id } }
            }
        case .selectAll:
            selectedCaptions = Set((document.captions ?? []).map(\.id))
            selectedMedia = []
            selectedClips = Set(document.clips.map(\.id))
        case .deselect:
            selection = nil
            selectedMedia = []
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
        var updatedEdit = edit
        let audioEffectsChanged = updatedEdit.audioEffects != before.audioEffects
        if audioEffectsChanged && updatedEdit.audioEffects?.isActive != true {
            updatedEdit.processedAudioURL = nil
        }
        placed[index] = updatedEdit
        change { $0.clips = placed }

        if audioEffectsChanged, let fx = updatedEdit.audioEffects, fx.isActive {
            renderAndAttachAudioFX(for: updatedEdit, settings: fx)
        }
    }

    private func renderAndAttachAudioFX(for target: Clip, settings: AudioEffectSettings) {
        busy = true
        busyMessage = settings.voiceIsolation ? "正在离线执行 AI 人声隔离与音频效果渲染…" : "正在离线渲染 EQ / 压缩 / 混响音频效果…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let processedURL = try await Task.detached {
                    try await MediaAnalysis.renderAudioEffects(for: target, settings: settings)
                }.value
                change { doc in
                    if let idx = doc.clips.firstIndex(where: { $0.id == target.id }) {
                        doc.clips[idx].audioEffects = settings
                        doc.clips[idx].processedAudioURL = processedURL
                    }
                }
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func toggleVoiceIsolation() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        guard target.hasAudio != false else {
            error = "选中片段不包含音频轨道。"
            return
        }
        var fx = target.audioEffects ?? AudioEffectSettings()
        fx.voiceIsolation.toggle()
        if !fx.isActive {
            change { doc in
                if let idx = doc.clips.firstIndex(where: { $0.id == target.id }) {
                    doc.clips[idx].audioEffects = nil
                    doc.clips[idx].processedAudioURL = nil
                }
            }
            notices = "已关闭「\(target.name)」的人声隔离降噪，恢复原始音频。"
        } else {
            renderAndAttachAudioFX(for: target, settings: fx)
        }
    }

    private func detectBeatsAndMark() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        busy = true
        busyMessage = "正在分析音频节拍与 BPM…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let result = try await Task.detached {
                    try await MediaAnalysis.detectBeats(in: target)
                }.value
                guard !result.beats.isEmpty else {
                    notices = "未在该片段中检测到明显的节拍脉冲。"
                    return
                }
                let created = result.beats.enumerated().map { idx, beat in
                    TimelineMarker(time: beat.timelineTime, title: "节拍 \(idx + 1)")
                }.filter(\.isValid)
                change {
                    $0.markers = (($0.markers ?? []) + created).sorted { $0.time < $1.time }
                }
                notices = String(format: "估算节奏 %.1f BPM，已在时间尺标出 %d 个节拍卡点。", result.bpm, created.count)
            } catch {
                self.error = error.localizedDescription
            }
        }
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
            },
            liveCallbacks: ExpandedMCPTools.LiveCallbacks(
                playbackState: {
                    let dur = timeline?.composition.duration.seconds ?? 0
                    return [
                        "isPlaying": player.rate > 0,
                        "currentTime": (playheadTime * 1000).rounded() / 1000,
                        "rate": playbackRate,
                        "duration": dur.isFinite ? (dur * 1000).rounded() / 1000 : 0
                    ]
                },
                controlPlayback: { action, time, rate in
                    switch action {
                    case "play":
                        if player.currentItem != nil {
                            if let timeline, playheadTime >= timeline.composition.duration.seconds - 1.0 / 60 { seek(0) }
                            player.playImmediately(atRate: Float(playbackRate))
                        }
                    case "pause":
                        player.pause()
                    case "toggle":
                        if player.rate > 0 {
                            player.pause()
                        } else if player.currentItem != nil {
                            if let timeline, playheadTime >= timeline.composition.duration.seconds - 1.0 / 60 { seek(0) }
                            player.playImmediately(atRate: Float(playbackRate))
                        }
                    case "seek":
                        if let time { seek(max(0, time)) }
                    case "set_rate":
                        if let rate, (0.25...4.0).contains(rate) {
                            playbackRate = rate
                            if player.rate > 0 { player.rate = Float(rate) }
                        }
                    default:
                        break
                    }
                    let dur = timeline?.composition.duration.seconds ?? 0
                    return [
                        "action": action,
                        "isPlaying": player.rate > 0,
                        "currentTime": (playheadTime * 1000).rounded() / 1000,
                        "rate": playbackRate,
                        "duration": dur.isFinite ? (dur * 1000).rounded() / 1000 : 0
                    ]
                },
                undoRedo: { action, steps in
                    var performed = 0
                    for _ in 0..<steps {
                        if action == "undo", undoManager?.canUndo == true {
                            undoManager?.undo()
                            performed += 1
                        } else if action == "redo", undoManager?.canRedo == true {
                            undoManager?.redo()
                            performed += 1
                        } else {
                            break
                        }
                    }
                    return [
                        "action": action,
                        "performedSteps": performed,
                        "canUndo": undoManager?.canUndo == true,
                        "canRedo": undoManager?.canRedo == true
                    ]
                },
                recordScreen: { action in
                    switch action {
                    case "start":
                        if !screenRecorder.isRecording {
                            try await screenRecorder.start()
                        }
                        return ["isRecording": screenRecorder.isRecording, "elapsed": screenRecorder.elapsed]
                    case "stop":
                        if screenRecorder.isRecording, let url = try await screenRecorder.stop() {
                            let clip = try await Timeline.inspect(url)
                            _ = addSources([clip], toTimeline: true)
                            return ["isRecording": false, "savedPath": url.path, "clipID": clip.id.uuidString]
                        }
                        return ["isRecording": false]
                    default:
                        return ["isRecording": screenRecorder.isRecording, "elapsed": screenRecorder.elapsed]
                    }
                }
            )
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
                var updated = document
                try updated.relinkMedia(from: original.url, to: replacement)
                // A media relink preserves the editing decisions even on locked tracks.
                if updated != document { undoRelay.apply(updated, to: $document, manager: undoManager) }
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
            selectedCaptions = []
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

    private func answerLinkedImport(_ url: URL, append: Bool) {
        guard !busy else { return }
        let sequence = document.currentSequenceID
        busy = true
        busyMessage = "正在下载链接素材…"
        linkImportTask = Task {
            defer { busy = false; busyMessage = ""; linkImportTask = nil }
            do {
                let directory = try StoragePaths.root().appendingPathComponent("Linked Media", isDirectory: true)
                let file = try await LinkedMediaDownload.download(from: url, into: directory)
                var convertedVideo: URL?
                var committed = false
                defer {
                    if !committed {
                        try? FileManager.default.removeItem(at: file.url.deletingLastPathComponent())
                        if let convertedVideo { try? FileManager.default.removeItem(at: convertedVideo) }
                    }
                }
                busyMessage = "正在检查媒体并导入…"
                let clip: Clip
                if file.type.conforms(to: .image) {
                    clip = try await StillImage.makeClip(from: file.url)
                    convertedVideo = clip.url
                } else {
                    clip = try await Timeline.inspect(file.url)
                }
                try Task.checkCancellation()
                let place = append && sequence == document.currentSequenceID
                committed = addSources([clip], toTimeline: place)
                guard committed else { return }
                workspaceTab = "media"
                if append && !place { notices = "时间线已切换，素材已保存到媒体库。" }
            } catch {
                if !Task.isCancelled { self.error = error.localizedDescription }
            }
        }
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

    private func chooseExport(audioOnly: Bool, burnCaptions: Bool, range: Range<Double>?,
                              format: VideoDeliveryFormat = .mp4, exportUHD: Bool = false) {
        guard !busy, let timeline, let readyPreview, readyPreview == previewInput else { return }
        let panel = NSSavePanel()
        let allowedType: UTType = if audioOnly {
            .mpeg4Audio
        } else {
            switch format {
            case .mp4, .hevc: .mpeg4Movie
            case .proRes4444, .captionOverlay: .quickTimeMovie
            case .gif: .gif
            }
        }
        panel.allowedContentTypes = [allowedType]
        panel.nameFieldStringValue = "\(document.currentSequenceName)\(!audioOnly && exportUHD && format != .gif ? "-4K" : "").\(audioOnly ? "m4a" : format.fileExtension)"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard canWriteExport(to: url) else { return }
        let exportCues = burnCaptions || format == .captionOverlay ? (document.captions ?? []) : []
        let exportOverlays = document.overlays ?? []
        busy = true
        busyMessage = audioOnly ? "正在导出音频…" : (format == .gif ? "正在渲染 GIF 动图…" : (exportUHD ? "正在导出 4K 视频…" : "正在导出视频…"))
        exportTask = Task {
            defer { busy = false; busyMessage = ""; exportTask = nil }
            do {
                try await timeline.export(to: url, captions: exportCues, overlays: exportOverlays,
                                          audioOnly: audioOnly, range: range,
                                          format: format, exportUHD: exportUHD)
                exportCompletedURL = url
            } catch {
                if !Task.isCancelled { self.error = error.localizedDescription }
            }
        }
    }

    private func canWriteExport(to url: URL) -> Bool {
        let destination = url.resolvingSymlinksInPath().standardizedFileURL
        let projectMedia = document.clips + (document.media ?? []) + (document.otherSequences ?? []).flatMap(\.clips)
        let protectedURLs = projectMedia.flatMap { [$0.url, $0.originalURL].compactMap { $0 } }
        let projectPath = fileURL?.resolvingSymlinksInPath().standardizedFileURL.path
        guard !protectedURLs.contains(where: { $0.resolvingSymlinksInPath().standardizedFileURL == destination }),
              projectPath.map({ destination.path != $0 && !destination.path.hasPrefix($0 + "/") }) ?? true else {
            error = "请选择工程包之外且与源素材不同的导出路径。"
            return false
        }
        return true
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

    private func exportTXTCaptions() {
        guard let cues = document.captions, !cues.isEmpty else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "\(document.currentSequenceName)-字幕文稿.txt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let text = cues.sorted { $0.start < $1.start }.map(\.text).joined(separator: "\n")
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            exportCompletedURL = url
        } catch { self.error = error.localizedDescription }
    }

    private func exportOverlaysJSON() {
        let list = document.overlays ?? []
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(document.currentSequenceName)-MG动画.json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(list)
            try data.write(to: url, options: .atomic)
            exportCompletedURL = url
        } catch { self.error = error.localizedDescription }
    }

    private func exportJianyingDraft() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "导出剪映草稿到此处"
        panel.message = "选择保存剪映专业版草稿文件夹的位置（推荐 ~/Movies/JianyingPro Drafts）"
        guard panel.runModal() == .OK, let parent = panel.url else { return }
        let draftName = "\(document.currentSequenceName)-\(Int(Date().timeIntervalSince1970))"
        let draftDir = parent.appendingPathComponent(draftName, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: draftDir, withIntermediateDirectories: true)
            let placed = Timeline.positioned(document.clips)
            let canvas = document.effectiveCanvas
            let totalMicros = Int64(max(1.0, placed.map { ($0.position ?? 0) + $0.length }.max() ?? 1.0) * 1_000_000)

            var videos: [[String: Any]] = []
            var audios: [[String: Any]] = []
            var texts: [[String: Any]] = []
            var videoSegments: [[String: Any]] = []
            var audioSegments: [[String: Any]] = []
            var textSegments: [[String: Any]] = []

            for clip in placed {
                let matID = clip.id.uuidString
                let startUs = Int64((clip.position ?? 0) * 1_000_000)
                let durUs = Int64(clip.length * 1_000_000)
                let srcStartUs = Int64(clip.start * 1_000_000)
                let srcDurUs = Int64((clip.end - clip.start) * 1_000_000)
                let seg: [String: Any] = [
                    "id": UUID().uuidString,
                    "material_id": matID,
                    "source_timerange": ["start": srcStartUs, "duration": srcDurUs],
                    "target_timerange": ["start": startUs, "duration": durUs],
                    "speed": clip.effectiveSpeed,
                    "volume": clip.volume ?? 1.0
                ]
                if clip.track > 0 && clip.audioOnly != true {
                    videos.append([
                        "id": matID,
                        "path": clip.url.path,
                        "material_name": clip.name,
                        "type": "video",
                        "duration": Int64(clip.duration * 1_000_000),
                        "width": canvas.width,
                        "height": canvas.height
                    ])
                    videoSegments.append(seg)
                } else {
                    audios.append([
                        "id": matID,
                        "path": clip.url.path,
                        "name": clip.name,
                        "type": "extract_music",
                        "duration": Int64(clip.duration * 1_000_000)
                    ])
                    audioSegments.append(seg)
                }
            }

            for cue in (document.captions ?? []).sorted(by: { $0.start < $1.start }) {
                let matID = cue.id.uuidString
                texts.append([
                    "id": matID,
                    "type": "subtitle",
                    "content": cue.text
                ])
                textSegments.append([
                    "id": UUID().uuidString,
                    "material_id": matID,
                    "target_timerange": [
                        "start": Int64(cue.start * 1_000_000),
                        "duration": Int64(max(0.1, cue.end - cue.start) * 1_000_000)
                    ]
                ])
            }

            var tracks: [[String: Any]] = []
            if !videoSegments.isEmpty {
                tracks.append(["id": UUID().uuidString, "type": "video", "segments": videoSegments])
            }
            if !audioSegments.isEmpty {
                tracks.append(["id": UUID().uuidString, "type": "audio", "segments": audioSegments])
            }
            if !textSegments.isEmpty {
                tracks.append(["id": UUID().uuidString, "type": "text", "segments": textSegments])
            }

            let draftContent: [String: Any] = [
                "id": UUID().uuidString,
                "version": 360000,
                "fps": Double(canvas.fps),
                "duration": totalMicros,
                "canvas_config": ["width": canvas.width, "height": canvas.height, "ratio": "original"],
                "materials": ["videos": videos, "audios": audios, "texts": texts],
                "tracks": tracks
            ]
            let draftMeta: [String: Any] = [
                "draft_id": UUID().uuidString,
                "draft_name": draftName,
                "tm_draft_create": Int64(Date().timeIntervalSince1970 * 1_000_000),
                "tm_draft_modified": Int64(Date().timeIntervalSince1970 * 1_000_000),
                "tm_duration": totalMicros
            ]

            let contentData = try JSONSerialization.data(withJSONObject: draftContent, options: [.prettyPrinted, .sortedKeys])
            let metaData = try JSONSerialization.data(withJSONObject: draftMeta, options: [.prettyPrinted, .sortedKeys])
            try contentData.write(to: draftDir.appendingPathComponent("draft_content.json"), options: .atomic)
            try metaData.write(to: draftDir.appendingPathComponent("draft_meta_info.json"), options: .atomic)
            exportCompletedURL = draftDir
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func exportSRT() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "srt") ?? .text]
        panel.nameFieldStringValue = "\(document.currentSequenceName).srt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard canWriteExport(to: url) else { return }
        do {
            try Caption.srt(document.captions ?? []).write(to: url, atomically: true, encoding: .utf8)
        } catch { self.error = error.localizedDescription }
    }

    private func exportASS() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "ass") ?? .text]
        panel.nameFieldStringValue = "\(document.currentSequenceName).ass"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard canWriteExport(to: url) else { return }
        do {
            let content = Caption.ass(document.captions ?? [], style: document.effectiveCaptionStyle, canvas: document.effectiveCanvas)
            try content.write(to: url, atomically: true, encoding: .utf8)
        } catch { self.error = error.localizedDescription }
    }

    private func toggleScreenRecording() {
        Task {
            if screenRecorder.isRecording {
                busy = true
                busyMessage = "正在封装录屏文件并导入时间线…"
                defer { busy = false; busyMessage = "" }
                do {
                    if let url = try await screenRecorder.stop() {
                        let clip = try await Timeline.inspect(url)
                        _ = addSources([clip], toTimeline: true)
                        workspaceTab = "media"
                        notices = "录屏已完成并自动添加到媒体库与当前时间线。"
                    }
                } catch {
                    self.error = error.localizedDescription
                }
            } else {
                do {
                    try await screenRecorder.start()
                } catch {
                    self.error = "无法开始屏幕录制：\(error.localizedDescription)（请在系统设置 → 隐私与安全性 → 录屏与系统录音中允许 WinureChatCut）"
                }
            }
        }
    }

    private func importGeneratedMedia(_ url: URL, isImage: Bool, appendToTimeline: Bool) {
        busy = true
        busyMessage = "正在导入生成素材…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let clip = isImage ? try await StillImage.makeClip(from: url) : try await Timeline.inspect(url)
                _ = addSources([clip], toTimeline: appendToTimeline)
                workspaceTab = "media"
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func exportFinalCut() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "fcpxml") ?? .xml]
        panel.nameFieldStringValue = "\(document.currentSequenceName).fcpxml"
        panel.message = "导出轨道、剪切点、画幅帧率和标记点。"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard canWriteExport(to: url) else { return }
        let snapshot = document.clips
        let exportCanvas = document.effectiveCanvas
        let exportMarkers = document.markers ?? []
        busy = true
        Task {
            defer { busy = false }
            do {
                let xml = try await FinalCutExport.render(snapshot, canvas: exportCanvas, markers: exportMarkers)
                try xml.write(to: url, atomically: true, encoding: .utf8)
            } catch { self.error = error.localizedDescription }
        }
    }

    private func exportEDL() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "edl") ?? .text]
        panel.nameFieldStringValue = "\(document.currentSequenceName).edl"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard canWriteExport(to: url) else { return }
        do {
            let edl = FinalCutExport.renderEDL(document.clips, title: document.currentSequenceName, fps: document.effectiveCanvas.fps)
            try edl.write(to: url, atomically: true, encoding: .utf8)
        } catch { self.error = error.localizedDescription }
    }

    private func cleanFillerWords() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        let fillers = MediaAnalysis.detectFillerWords(in: target, transcripts: document.transcripts ?? [])
        guard !fillers.isEmpty else {
            notices = "未在「\(target.name)」的转写文本中检测到口癖词（请先点击工具栏「识别字幕」生成时间戳文稿）。"
            return
        }
        let cuts = fillers.map { CutRange(start: $0.timelineStart, end: $0.timelineEnd) }
        var updatedClips = Timeline.positioned(document.clips)
        // Ripple remove filler spans from the selected clip and sync captions
        let sortedCuts = cuts.sorted { $0.start > $1.start }
        var totalRemoved = 0.0
        for cut in sortedCuts {
            let span = cut.end - cut.start
            guard span > 0.03 else { continue }
            var nextClips: [Clip] = []
            for clip in updatedClips {
                let s = clip.position ?? 0
                let e = s + clip.length
                if clip.track == target.track && cut.start > s + 0.02 && cut.end < e - 0.02 {
                    var left = clip
                    left.end = clip.start + (cut.start - s) * clip.effectiveSpeed
                    var right = clip
                    right.id = UUID()
                    right.start = clip.start + (cut.end - s) * clip.effectiveSpeed
                    right.position = cut.start
                    if left.isValid { nextClips.append(left) }
                    if right.isValid { nextClips.append(right) }
                } else if clip.track == target.track && s >= cut.end - 0.01 {
                    var shifted = clip
                    shifted.position = max(0, s - span)
                    nextClips.append(shifted)
                } else {
                    nextClips.append(clip)
                }
            }
            updatedClips = nextClips
            totalRemoved += span
        }
        let syncedCaptions = document.captions.map { TimelineEditing.rippleCaptions($0, cutting: cuts) }
        change { doc in
            doc.clips = updatedClips
            doc.captions = syncedCaptions
        }
        notices = String(format: "已自动剪除 %d 处口癖词（共精简 %.2f 秒）并同步调整字幕时间轴。", fillers.count, totalRemoved)
    }

    private func runFaceTrackingReframe() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        busy = true
        busyMessage = "正在通过 Apple Vision 追踪人脸并生成平滑居中关键帧…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let kfs = try await Task.detached {
                    try await MediaAnalysis.generateFaceTrackingKeyframes(for: target)
                }.value
                change { doc in
                    if let idx = doc.clips.firstIndex(where: { $0.id == target.id }) {
                        doc.clips[idx].keyframes = kfs
                    }
                }
                notices = "已为「\(target.name)」生成 \(kfs.count) 个 AI 人脸追踪居中关键帧，可在属性检视器查看或微调。"
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func runLoudnessNormalization() {
        guard let index = selectedIndex else { return }
        let target = Timeline.positioned(document.clips)[index]
        busy = true
        busyMessage = "正在测量音频综合响度并标准化至 -14 LUFS…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let report = try await Task.detached {
                    try await MediaAnalysis.normalizeLoudness(for: target, targetDB: -14.0)
                }.value
                change { doc in
                    if let idx = doc.clips.firstIndex(where: { $0.id == target.id }) {
                        doc.clips[idx].processedAudioURL = report.outputURL
                    }
                }
                notices = String(format: "响度标准化完成：原响度 %.1f dB → 目标 -14.0 dB（已增益 %+.1f dB，含防削波软限幅）。",
                                 report.integratedDB, report.gainAppliedDB)
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func insertFreezeFrame() {
        guard let built = timeline else { return }
        let t = CMTime(seconds: max(0, playheadTime), preferredTimescale: 600)
        let composition = built.composition
        let videoComp = built.picture
        busy = true
        busyMessage = "正在提取播放头定格帧…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let generator = AVAssetImageGenerator(asset: composition)
                generator.videoComposition = videoComp
                generator.appliesPreferredTrackTransform = true
                let cgImage = try await generator.image(at: t).image
                let pngURL = FileManager.default.temporaryDirectory.appendingPathComponent("freeze-\(UUID().uuidString.prefix(8)).png")
                guard let dest = CGImageDestinationCreateWithURL(pngURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
                    throw EditError.cannotExport
                }
                CGImageDestinationAddImage(dest, cgImage, nil)
                guard CGImageDestinationFinalize(dest) else { throw EditError.cannotExport }
                var stillClip = try await StillImage.makeClip(from: pngURL, seconds: 2)
                stillClip.title = String(format: "定格帧 %.2fs", playheadTime)
                stillClip.lane = 2
                stillClip.position = max(0, playheadTime)
                change { doc in
                    var pool = doc.media ?? []
                    pool.append(stillClip)
                    doc.media = pool
                    doc.clips.append(stillClip)
                    var lanesSet = doc.timelineLanes ?? []
                    lanesSet.insert(2)
                    doc.timelineLanes = lanesSet
                }
                selection = stillClip.id
                notices = "已在播放头位置（V2 轨）插入 2 秒定格帧片段。"
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func exportCurrentFramePNG() {
        guard let built = timeline else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = String(format: "%@-%.2fs.png", document.currentSequenceName, max(0, playheadTime))
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let t = CMTime(seconds: max(0, playheadTime), preferredTimescale: 600)
        let composition = built.composition
        let videoComp = built.picture
        busy = true
        busyMessage = "正在导出当前高清静帧 PNG…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let generator = AVAssetImageGenerator(asset: composition)
                generator.videoComposition = videoComp
                generator.appliesPreferredTrackTransform = true
                let cgImage = try await generator.image(at: t).image
                guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
                    throw EditError.cannotExport
                }
                CGImageDestinationAddImage(dest, cgImage, nil)
                guard CGImageDestinationFinalize(dest) else { throw EditError.cannotExport }
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func runProjectValidation() {
        let issues = MediaAnalysis.validateProject(document)
        if issues.isEmpty {
            notices = "工程体检通过！所有素材、LUT、离线音效缓存与轨道均完整健康。"
        } else {
            let lines = issues.prefix(12).map { item -> String in
                let tag = item.severity == "error" ? "❌" : "⚠️"
                return "\(tag) \(item.message)"
            }
            notices = "工程体检发现 \(issues.count) 项需要注意：\n" + lines.joined(separator: "\n")
        }
    }

    private func saveProjectAsTemplate() {
        do {
            let dir = try StoragePaths.root().appendingPathComponent("Templates", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let safeName = document.currentSequenceName.replacingOccurrences(of: "/", with: "-")
            let dest = dir.appendingPathComponent("\(safeName)-模板.winurecut")
            var tpl = ProjectDocument()
            tpl.canvas = document.canvas
            tpl.captionStyle = document.captionStyle
            tpl.designStyle = document.designStyle
            tpl.overlays = document.overlays
            tpl.trackNames = document.trackNames
            tpl.autoDuckBGM = document.autoDuckBGM
            try tpl.package().write(to: dest, options: .atomic, originalContentsURL: nil)
            notices = "已将当前画幅、Design Style、字幕样式与动效字卡保存为本地工程模板：\n\(dest.lastPathComponent)\n可在首页「导入工程…」随时复用。"
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func importLegacy() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.treatsFilePackagesAsDirectories = false
        let chatcutType = UTType(filenameExtension: "chatcutproject") ?? .folder
        panel.allowedContentTypes = [chatcutType, .json, UTType(filenameExtension: "ccproj") ?? .data]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let confirm = NSAlert()
        confirm.messageText = "将原版 ChatCut 工程的活动时间线添加到当前工程？"
        confirm.informativeText = "支持 ChatCut 0.11 (.chatcutproject) 及旧版 OpenChatCut (.ccproj/.json)，完成后可查看导入报告。"
        confirm.addButton(withTitle: "导入")
        confirm.addButton(withTitle: "取消")
        guard confirm.runModal() == .alertFirstButtonReturn else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                let end = Timeline.positioned(document.clips).map { ($0.position ?? 0) + $0.length }.max() ?? 0
                if ChatCutProjectImport.canLoad(url) {
                    let parsed = try await Task.detached { try ChatCutProjectImport.load(url) }.value
                    let converted = await convertChatCutProject(parsed, shift: end)
                    change { doc in
                        doc.clips.append(contentsOf: converted.document.clips)
                        if let importedMedia = converted.document.media, !importedMedia.isEmpty {
                            var pool = doc.media ?? []
                            for item in importedMedia where !pool.contains(where: { $0.url == item.url }) {
                                pool.append(item)
                            }
                            doc.media = pool
                        }
                        if let caps = converted.document.captions, !caps.isEmpty {
                            doc.captions = ((doc.captions ?? []) + caps).sorted { $0.start < $1.start }
                        }
                        if let mk = converted.document.markers, !mk.isEmpty {
                            doc.markers = ((doc.markers ?? []) + mk).sorted { $0.time < $1.time }
                        }
                    }
                    notices = converted.notices.joined(separator: "\n")
                } else {
                    let legacy = try await Task.detached { try LegacyEdit.load(url) }.value
                    let imported = await convertLegacyProject(legacy, shift: end)
                    if !imported.clips.isEmpty { change { $0.clips.append(contentsOf: imported.clips) } }
                    notices = imported.notices.joined(separator: "\n")
                }
            } catch { self.error = error.localizedDescription }
        }
    }

    private var multicamCandidates: [Clip] {
        let pool = selectedClips.count >= 2
            ? Timeline.positioned(document.clips).filter { selectedClips.contains($0.id) }
            : Timeline.positioned(document.clips)
        return pool.filter { $0.hasAudio != false }
    }

    private func runMulticamSync() {
        let candidates = multicamCandidates
        guard candidates.count >= 2 else {
            error = "多机位同步需要至少 2 个包含音频的片段（可多选或直接对当前时间线执行）。"
            return
        }
        busy = true
        busyMessage = "正在分析 \(candidates.count) 路音频互相关并计算多机位偏移…"
        Task {
            defer { busy = false; busyMessage = "" }
            do {
                let report = try await Task.detached {
                    try await MediaAnalysis.analyzeMulticamSync(clips: candidates)
                }.value
                multicamReport = report
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func refreshVideoScopes() {
        guard showScopes, let built = timeline else { return }
        let targetTime = CMTime(seconds: max(0, playheadTime), preferredTimescale: 600)
        let composition = built.composition
        let videoComp = built.picture
        scopeTask?.cancel()
        scopeTask = Task {
            try? await Task.sleep(nanoseconds: 120_000_000)
            guard !Task.isCancelled else { return }
            let result: VideoScopeData? = await Task.detached(priority: .utility) {
                let generator = AVAssetImageGenerator(asset: composition)
                generator.videoComposition = videoComp
                generator.appliesPreferredTrackTransform = true
                generator.maximumSize = CGSize(width: 320, height: 180)
                generator.requestedTimeToleranceBefore = CMTime(seconds: 0.1, preferredTimescale: 600)
                generator.requestedTimeToleranceAfter = CMTime(seconds: 0.1, preferredTimescale: 600)
                guard let image = try? await generator.image(at: targetTime).image else { return nil }
                return VideoScopeData.analyze(image)
            }.value
            guard !Task.isCancelled else { return }
            scopeData = result
        }
    }
}

private struct MulticamSyncSheet: View {
    let report: MediaAnalysis.MulticamSyncReport
    @Binding var muteNonReferenceVideoAudio: Bool
    let apply: () -> Void
    let cancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("多机位音频自动同步", systemImage: "camera.metering.multispot")
                    .font(.headline)
                Spacer()
                Text("参考主轨：\(report.referenceClipName)")
                    .font(.caption)
                    .foregroundStyle(StudioPalette.accent)
            }
            Text("已基于双阶段 FFT 音频互相关算出各机位精确时间偏移（含长录制时钟漂移检测）。确认后将自动叠轨对齐并建立联动组，支持 ⌘Z 撤销。")
                .font(.caption)
                .foregroundStyle(.secondary)

            List(report.alignments) { item in
                HStack(spacing: 10) {
                    Text(item.suggestedLane > 0 ? "V\(item.suggestedLane)" : "A\(-item.suggestedLane)")
                        .font(.caption.monospaced().weight(.semibold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(
                            (item.suggestedLane > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack).opacity(0.22),
                            in: RoundedRectangle(cornerRadius: 4)
                        )
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(item.clipName).font(.callout.weight(.medium)).lineLimit(1)
                            if item.isReference {
                                Text("主参考").font(.caption2).padding(.horizontal, 5).padding(.vertical, 1)
                                    .background(StudioPalette.accent.opacity(0.25), in: Capsule())
                            }
                        }
                        HStack(spacing: 10) {
                            Text(String(format: "位置 %.3fs", item.timelinePosition))
                            if !item.isReference {
                                Text(String(format: "偏移 %+.3fs", item.offsetSeconds))
                                Text(String(format: "置信 %.0f%%", item.confidence * 100))
                            }
                            if let ppm = item.driftPPM {
                                Text(String(format: "漂移 %+.1f ppm", ppm))
                                    .foregroundStyle(abs(ppm) >= 50 ? .orange : .secondary)
                            }
                        }
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
            .frame(height: 200)

            Toggle("静音非参考视频机位的原声（保留主参考音轨）", isOn: $muteNonReferenceVideoAudio)
                .font(.caption)

            HStack {
                Spacer()
                Button("取消", role: .cancel, action: cancel).keyboardShortcut(.cancelAction)
                Button("应用多机位同步对齐", action: apply)
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 560)
        .preferredColorScheme(.dark)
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

private struct LinkedMediaImportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var link = ""
    @State private var append = true
    var importMedia: (URL, Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("从媒体链接导入", systemImage: "link").font(.title3.bold())
            Text("粘贴视频、音频或图片的 HTTPS 下载链接。下载后，素材可在本机剪辑。")
                .font(.callout).foregroundStyle(.secondary)
            TextField("HTTPS 下载链接", text: $link)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel("HTTPS 下载链接")
            Toggle("导入后追加到当前时间线", isOn: $append)
            HStack {
                Spacer()
                Button("取消") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("下载并导入") {
                    guard let url = LinkedMediaDownload.url(from: link) else { return }
                    dismiss()
                    importMedia(url, append)
                }
                .keyboardShortcut(.defaultAction)
                .tint(StudioPalette.accent)
                .disabled(LinkedMediaDownload.url(from: link) == nil)
            }
        }
        .padding(22)
        .frame(width: 480)
        .background(StudioPalette.panel)
    }
}

private struct StudioExportSheet: View {
    private enum ExportTab: String, CaseIterable {
        case video = "视频"
        case audio = "音频"
        case mg = "MG动画"
        case subtitles = "字幕"
        case project = "项目"
        case jianying = "剪映"
    }

    @Environment(\.dismiss) private var dismiss
    let sequenceName: String
    let canvas: CanvasSettings
    let clipCount: Int
    let captionCount: Int
    let overlayCount: Int
    let timelineDuration: CMTime
    let selectedRange: Range<Double>?
    let canExportVideo: Bool
    let canExportAudio: Bool
    var exportVideo: (VideoDeliveryFormat, Bool, Bool, Range<Double>?) -> Void
    var exportAudio: (Range<Double>?) -> Void
    var exportMGAlpha: (Range<Double>?) -> Void
    var exportMGJSON: () -> Void
    var exportSRT: () -> Void
    var exportASS: () -> Void
    var exportTXT: () -> Void
    var exportFCPXML: () -> Void
    var exportEDL: () -> Void
    var exportJianying: () -> Void

    @State private var tab: ExportTab = .video
    @State private var resolutionChoice = "1080p"
    @State private var fpsChoice = "match"
    @State private var bitrateChoice = "recommended"
    @State private var dynamicRange = "SDR"
    @State private var audioChannels = "自动"
    @State private var audioSampleRate = "48 kHz"
    @State private var subtitleFormat = "srt"
    @State private var projectFormat = "fcpxml"
    @State private var mgExportMode = "alpha"
    @State private var burnCaptions = true
    @State private var exportSection = false
    @State private var rangeStart = ""
    @State private var rangeEnd = ""

    private var duration: Double { timelineDuration.seconds }

    private var resolvedFormat: VideoDeliveryFormat {
        switch bitrateChoice {
        case "hevc": return .hevc
        case "prores4444": return .proRes4444
        case "gif": return .gif
        default: return .mp4
        }
    }

    private var section: Range<Double>? {
        guard exportSection, let start = Double(rangeStart.isEmpty ? "0" : rangeStart),
              let end = rangeEnd.isEmpty ? duration : Double(rangeEnd),
              (try? Timeline.exportTimeRange(
                  from: start, to: end, duration: timelineDuration, fps: canvas.fps
              )) != nil else { return nil }
        return start..<end
    }

    private var canRunPrimaryAction: Bool {
        switch tab {
        case .video: return canExportVideo && (!exportSection || section != nil)
        case .audio: return canExportAudio && (!exportSection || section != nil)
        case .mg: return mgExportMode == "json" ? overlayCount > 0 : (canExportVideo && (captionCount > 0 || overlayCount > 0))
        case .subtitles: return captionCount > 0
        case .project, .jianying: return clipCount > 0
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header: 导出设置 + ×
            HStack {
                Text("导出设置").font(.title3.bold())
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
            }

            // 6-tab bar matching ChatCut Export Modal
            HStack(spacing: 3) {
                ForEach(ExportTab.allCases, id: \.self) { t in
                    let active = tab == t
                    Button(t.rawValue) { tab = t }
                        .buttonStyle(.plain)
                        .font(.callout.weight(active ? .semibold : .regular))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                        .shadow(color: active ? .black.opacity(0.08) : .clear, radius: 2, y: 1)
                        .foregroundStyle(active ? .primary : .secondary)
                }
            }
            .padding(3)
            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))

            // Active Tab Content
            Group {
                switch tab {
                case .video: videoTabBody
                case .audio: audioTabBody
                case .mg: mgTabBody
                case .subtitles: subtitlesTabBody
                case .project: projectTabBody
                case .jianying: jianyingTabBody
                }
            }
            .frame(minHeight: 220, alignment: .top)

            // Full-width orange primary export button
            Button {
                performExport()
            } label: {
                Text(tab == .jianying ? "导出剪映草稿" : "导出")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(canRunPrimaryAction ? StudioPalette.accent : Color.gray.opacity(0.4), in: RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(.plain)
            .disabled(!canRunPrimaryAction)
        }
        .padding(22)
        .frame(width: 540)
        .background(StudioPalette.panel)
    }

    private var videoTabBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            formRow("分辨率") {
                HStack(spacing: 3) {
                    ForEach(["480p", "720p", "1080p", "4K"], id: \.self) { res in
                        let active = resolutionChoice == res
                        Button {
                            resolutionChoice = res
                        } label: {
                            HStack(spacing: 4) {
                                Text(res).font(.callout.weight(active ? .semibold : .regular))
                                if res == "4K" {
                                    Text("UHD")
                                        .font(.system(size: 9, weight: .bold))
                                        .padding(.horizontal, 5).padding(.vertical, 1.5)
                                        .background(StudioPalette.accent, in: RoundedRectangle(cornerRadius: 4))
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
            }

            formRow("帧率") {
                Picker("帧率", selection: $fpsChoice) {
                    Text("匹配时间线（\(canvas.fps) fps）").tag("match")
                    Text("24 fps（电影感）").tag("24")
                    Text("30 fps（标准）").tag("30")
                    Text("60 fps（高帧率）").tag("60")
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }

            formRow("视频码率") {
                Picker("视频码率", selection: $bitrateChoice) {
                    Text("推荐（H.264 MP4）").tag("recommended")
                    Text("高画质（HEVC H.265）").tag("hevc")
                    Text("无损透明（ProRes 4444）").tag("prores4444")
                    Text("社交动图（GIF）").tag("gif")
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }

            formRow("动态范围") {
                HStack(spacing: 3) {
                    ForEach(["SDR", "HDR"], id: \.self) { dr in
                        let active = dynamicRange == dr
                        Button(dr) { dynamicRange = dr }
                            .buttonStyle(.plain)
                            .font(.callout.weight(active ? .semibold : .regular))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                    }
                }
                .padding(3)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
            }

            formRow("音频声道") {
                Picker("音频声道", selection: $audioChannels) {
                    Text("自动").tag("自动")
                    Text("立体声（Stereo）").tag("立体声")
                    Text("单声道（Mono）").tag("单声道")
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 16) {
                if captionCount > 0 {
                    Toggle("烧录 \(captionCount) 条花字字幕", isOn: $burnCaptions)
                        .font(.caption)
                        .tint(StudioPalette.accent)
                }
                if duration > 0 && duration.isFinite {
                    Toggle("仅导出入出点区间", isOn: $exportSection)
                        .font(.caption)
                        .tint(StudioPalette.accent)
                }
                Spacer()
            }
            if exportSection {
                rangeSectionControls
            }
        }
    }

    private var audioTabBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            formRow("音频格式") {
                Text("M4A（AAC 高品质混音）")
                    .font(.callout)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10).padding(.vertical, 7)
                    .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
            }
            formRow("采样率") {
                Picker("采样率", selection: $audioSampleRate) {
                    Text("48 kHz（视频标准）").tag("48 kHz")
                    Text("44.1 kHz（音乐标准）").tag("44.1 kHz")
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }
            formRow("音频声道") {
                Picker("音频声道", selection: $audioChannels) {
                    Text("自动").tag("自动")
                    Text("立体声（Stereo）").tag("立体声")
                    Text("单声道（Mono）").tag("单声道")
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }
            if duration > 0 && duration.isFinite {
                Toggle("仅导出入出点区间", isOn: $exportSection)
                    .font(.caption)
                    .tint(StudioPalette.accent)
                if exportSection { rangeSectionControls }
            }
        }
    }

    private var mgTabBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            formRow("导出方式") {
                HStack(spacing: 3) {
                    ForEach([("alpha", "透明视频 (ProRes 4444)"), ("json", "MG 工程数据 (JSON)")], id: \.0) { val, label in
                        let active = mgExportMode == val
                        Button(label) { mgExportMode = val }
                            .buttonStyle(.plain)
                            .font(.caption.weight(active ? .semibold : .regular))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                    }
                }
                .padding(3)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
            }
            Text("当前时间线包含 \(overlayCount) 个 MG 动效叠层、\(captionCount) 条字幕。透明视频模式会导出带 Alpha 通道的 ProRes 4444 独立叠层，方便拖入任意非编软件二次合成。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(10)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var subtitlesTabBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            formRow("字幕格式") {
                HStack(spacing: 3) {
                    ForEach([("srt", "SRT 标准字幕"), ("ass", "ASS 样式字幕"), ("txt", "TXT 纯文稿")], id: \.0) { val, label in
                        let active = subtitleFormat == val
                        Button(label) { subtitleFormat = val }
                            .buttonStyle(.plain)
                            .font(.caption.weight(active ? .semibold : .regular))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                    }
                }
                .padding(3)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
            }
            Text(captionCount > 0
                 ? "共检测到 \(captionCount) 条时间轴字幕。ASS 格式会完整保留字体、颜色与位置样式，SRT 适用于各平台通用外挂字幕。"
                 : "当前时间线暂无字幕，请先点击「识别字幕」或手动添加字幕。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(10)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var projectTabBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            formRow("工程格式") {
                HStack(spacing: 3) {
                    ForEach([("fcpxml", "Final Cut Pro (.fcpxml)"), ("edl", "达芬奇 / Premiere (.edl)")], id: \.0) { val, label in
                        let active = projectFormat == val
                        Button(label) { projectFormat = val }
                            .buttonStyle(.plain)
                            .font(.caption.weight(active ? .semibold : .regular))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(active ? StudioPalette.panel : .clear, in: RoundedRectangle(cornerRadius: 7))
                    }
                }
                .padding(3)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))
            }
            Text("当前时间线共 \(clipCount) 个片段（\(canvas.width)×\(canvas.height) · \(canvas.fps)fps），将无损导出轨道剪切点、入出点与标记。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(10)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var jianyingTabBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "scissors.badge.ellipsis")
                    .font(.title2).foregroundStyle(StudioPalette.accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text("导出为剪映专业版草稿工程").font(.callout.weight(.semibold))
                    Text("自动生成标准 draft_content.json 与 draft_meta_info.json")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 9))

            Text("包含内容：\(clipCount) 个音视频片段（含入出点与倍速）、\(captionCount) 条文字字幕、\(canvas.width)×\(canvas.height) @ \(canvas.fps)fps 画布设置。导出到 ~/Movies/JianyingPro Drafts 后重启剪映即可直接打开继续剪辑。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var rangeSectionControls: some View {
        HStack(spacing: 8) {
            TextField("起点(s)", text: $rangeStart).textFieldStyle(.roundedBorder).frame(width: 90)
            Text("→").foregroundStyle(.secondary)
            TextField("终点(s)", text: $rangeEnd).textFieldStyle(.roundedBorder).frame(width: 90)
            if let selectedRange, selectedRange.upperBound <= duration {
                Button("使用选中区间") {
                    rangeStart = String(format: "%.2f", selectedRange.lowerBound)
                    rangeEnd = String(format: "%.2f", selectedRange.upperBound)
                }
                .buttonStyle(.bordered).controlSize(.mini)
            }
            Spacer()
        }
    }

    private func formRow<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(title)
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(width: 82, alignment: .leading)
            content()
        }
    }

    private func performExport() {
        switch tab {
        case .video:
            exportVideo(resolvedFormat, resolutionChoice == "4K", burnCaptions, section)
        case .audio:
            exportAudio(section)
        case .mg:
            if mgExportMode == "json" { exportMGJSON() } else { exportMGAlpha(section) }
        case .subtitles:
            switch subtitleFormat {
            case "ass": exportASS()
            case "txt": exportTXT()
            default: exportSRT()
            }
        case .project:
            if projectFormat == "edl" { exportEDL() } else { exportFCPXML() }
        case .jianying:
            exportJianying()
        }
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
func convertChatCutProject(_ parsed: ChatCutProjectImport, shift: Double = 0) async -> (document: ProjectDocument, notices: [String]) {
    var inspectedAssets: [String: Clip] = [:]
    var mediaPool: [Clip] = []
    var failedAssets = 0

    for (assetID, asset) in parsed.assets {
        do {
            var base: Clip
            if asset.type == "image" {
                base = try await StillImage.makeClip(from: asset.url)
            } else {
                base = try await Timeline.inspect(asset.url)
            }
            base.title = asset.name
            inspectedAssets[assetID] = base
            mediaPool.append(base)
        } catch {
            failedAssets += 1
        }
    }

    func nearestFPS(_ raw: Double) -> Int {
        CanvasSettings.supportedFPS.min(by: { abs(Double($0) - raw) < abs(Double($1) - raw) }) ?? 30
    }

    func convertTimeline(_ tl: ChatCutProjectImport.ImportedTimeline, offset: Double) -> (
        clips: [Clip], captions: [Caption], markers: [TimelineMarker], canvas: CanvasSettings, rejected: Int
    ) {
        var clips: [Clip] = []
        var rejected = 0
        for item in tl.items {
            guard var clip = inspectedAssets[item.assetID] else {
                rejected += 1
                continue
            }
            clip.id = UUID()
            if let name = item.name, !name.isEmpty { clip.title = name }
            clip.lane = item.lane
            clip.audioOnly = (item.type == "audio" || item.lane < 0) ? true : nil
            clip.position = offset + item.positionSeconds
            let rate = min(4.0, max(0.25, item.speed))
            clip.speed = abs(rate - 1.0) < 0.001 ? nil : rate
            let sourceStart = max(0, min(clip.duration - 0.05, item.sourceInSeconds))
            let sourceSpan = item.durationSeconds * rate
            clip.start = sourceStart
            clip.end = min(clip.duration, sourceStart + max(0.05, sourceSpan))
            clip.volume = item.volume
            clip.opacity = item.opacity
            clip.fadeIn = item.fadeInSeconds > 0.001 ? item.fadeInSeconds : nil
            clip.fadeOut = item.fadeOutSeconds > 0.001 ? item.fadeOutSeconds : nil
            if clip.isValid {
                clips.append(clip)
            } else {
                rejected += 1
            }
        }
        let captions = tl.captions.map { Caption(start: $0.start + offset, end: $0.end + offset, text: $0.text) }
        let markers = tl.markers.map { TimelineMarker(time: $0.time + offset, title: $0.title) }
        let canvas = CanvasSettings(width: tl.width, height: tl.height, fps: nearestFPS(tl.fps))
        return (clips, captions, markers, canvas.isValid ? canvas : .landscape1080p, rejected)
    }

    var doc = ProjectDocument()
    doc.media = mediaPool.isEmpty ? nil : mediaPool

    var totalClips = 0
    var totalRejected = 0
    var otherSequences: [TimelineSequence] = []

    let activeTL = parsed.timelines.first(where: \.isActive) ?? parsed.timelines.first
    if let active = activeTL {
        let res = convertTimeline(active, offset: shift)
        doc.activeSequenceID = UUID()
        doc.activeSequenceName = String(active.name.prefix(48))
        doc.clips = res.clips
        doc.captions = res.captions.isEmpty ? nil : res.captions
        doc.markers = res.markers.isEmpty ? nil : res.markers
        doc.canvas = res.canvas == .landscape1080p ? nil : res.canvas
        doc.trackNames = active.trackNames.isEmpty ? nil : active.trackNames
        doc.trackStates = active.trackStates.isEmpty ? nil : active.trackStates
        totalClips += res.clips.count
        totalRejected += res.rejected
    }

    for tl in parsed.timelines where tl.id != activeTL?.id {
        let res = convertTimeline(tl, offset: 0)
        let seq = TimelineSequence(
            id: UUID(),
            name: String(tl.name.prefix(48)),
            clips: res.clips,
            captions: res.captions.isEmpty ? nil : res.captions,
            timelineLanes: nil,
            trackStates: tl.trackStates.isEmpty ? nil : tl.trackStates,
            trackNames: tl.trackNames.isEmpty ? nil : tl.trackNames,
            canvas: res.canvas == .landscape1080p ? nil : res.canvas,
            markers: res.markers.isEmpty ? nil : res.markers
        )
        if seq.isValid {
            otherSequences.append(seq)
            totalClips += res.clips.count
            totalRejected += res.rejected
        }
    }
    if !otherSequences.isEmpty {
        doc.otherSequences = otherSequences
    }

    var notices = parsed.notices
    notices.append("成功导入 \(totalClips) 个时间线片段，\(mediaPool.count) 个媒体池素材" + (totalRejected > 0 ? "（跳过 \(totalRejected) 个无法对齐的片段）" : "") + "。")
    if failedAssets > 0 {
        notices.append("有 \(failedAssets) 个媒体文件无法被 AVFoundation 读取。")
    }
    return (doc, notices)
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

// MARK: - Native ScreenCaptureKit Screen Recorder

@MainActor
final class ScreenRecorderController: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var elapsed: TimeInterval = 0

    private var stream: SCStream?
    private var outputHandler: CaptureWriter?
    private var timer: Timer?
    private var startDate: Date?

    func start() async throws {
        guard !isRecording else { return }
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let display = content.displays.first else {
            throw ProposalError.invalid("未检测到可用的显示器。")
        }
        let filter = SCContentFilter(display: display, excludingWindows: [])
        let config = SCStreamConfiguration()
        config.width = min(1920, display.width * 2)
        config.height = min(1080, display.height * 2)
        config.minimumFrameInterval = CMTime(value: 1, timescale: 30)
        config.showsCursor = true
        config.capturesAudio = true
        config.sampleRate = 48_000
        config.channelCount = 2

        let dir = try StoragePaths.root().appendingPathComponent("Screen Recordings", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let outURL = dir.appendingPathComponent("screen-\(Int(Date().timeIntervalSince1970)).mp4")

        let writer = try CaptureWriter(url: outURL, width: config.width, height: config.height)
        let captureStream = SCStream(filter: filter, configuration: config, delegate: nil)
        let videoQueue = DispatchQueue(label: "dev.winurechatcut.screen.video")
        let audioQueue = DispatchQueue(label: "dev.winurechatcut.screen.audio")
        try captureStream.addStreamOutput(writer, type: .screen, sampleHandlerQueue: videoQueue)
        try captureStream.addStreamOutput(writer, type: .audio, sampleHandlerQueue: audioQueue)
        try await captureStream.startCapture()

        self.stream = captureStream
        self.outputHandler = writer
        self.startDate = Date()
        self.elapsed = 0
        self.isRecording = true
        self.timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let start = self.startDate else { return }
                self.elapsed = Date().timeIntervalSince(start)
            }
        }
    }

    func stop() async throws -> URL? {
        guard isRecording else { return nil }
        timer?.invalidate()
        timer = nil
        isRecording = false
        let currentStream = stream
        let currentWriter = outputHandler
        stream = nil
        outputHandler = nil
        try? await currentStream?.stopCapture()
        return await currentWriter?.finish()
    }

    private final class CaptureWriter: NSObject, SCStreamOutput, @unchecked Sendable {
        private let url: URL
        private let writer: AVAssetWriter
        private let videoInput: AVAssetWriterInput
        private let audioInput: AVAssetWriterInput
        private let lock = NSLock()
        private var started = false
        private var finished = false

        init(url: URL, width: Int, height: Int) throws {
            self.url = url
            self.writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
            let evenW = max(2, width - (width % 2))
            let evenH = max(2, height - (height % 2))
            self.videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: evenW,
                AVVideoHeightKey: evenH,
                AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 8_000_000]
            ])
            self.videoInput.expectsMediaDataInRealTime = true
            self.audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 48_000,
                AVNumberOfChannelsKey: 2,
                AVEncoderBitRateKey: 192_000
            ])
            self.audioInput.expectsMediaDataInRealTime = true
            if writer.canAdd(videoInput) { writer.add(videoInput) }
            if writer.canAdd(audioInput) { writer.add(audioInput) }
            super.init()
        }

        func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
            guard CMSampleBufferDataIsReady(sampleBuffer) else { return }
            lock.lock()
            defer { lock.unlock() }
            guard !finished else { return }
            if !started {
                guard type == .screen else { return }
                let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
                guard writer.startWriting() else { return }
                writer.startSession(atSourceTime: pts)
                started = true
            }
            if type == .screen, videoInput.isReadyForMoreMediaData {
                videoInput.append(sampleBuffer)
            } else if type == .audio, audioInput.isReadyForMoreMediaData {
                audioInput.append(sampleBuffer)
            }
        }

        func finish() async -> URL? {
            let wasStarted = lock.withLock {
                let s = started
                finished = true
                return s
            }
            guard wasStarted else { return nil }
            videoInput.markAsFinished()
            audioInput.markAsFinished()
            await writer.finishWriting()
            return writer.status == .completed ? url : nil
        }
    }
}

// MARK: - Design Styles Sheet (Unlocks ChatCut's `design_styles` Locally & Free)

private struct DesignStylesSheet: View {
    @Environment(\.dismiss) private var dismiss
    let activeStyle: DesignStyle?
    let currentCaptionStyle: CaptionStyle
    let currentFilter: ColorFilterPreset
    let applyStyle: (DesignStyle) -> Void

    @State private var styles: [DesignStyle] = DesignStyleStore.allStyles()
    @State private var newName = ""
    @State private var newAccent = "#F59E0B"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("品牌设计风格预设（Design Styles）", systemImage: "paintpalette.fill")
                    .font(.headline)
                Spacer()
                if let activeStyle {
                    Text("当前：\(activeStyle.name)")
                        .font(.caption)
                        .foregroundStyle(StudioPalette.accent)
                }
            }
            Text("一键统一整条时间线的花字字幕样式、调色预设与动效字卡主题色，支持保存自己的品牌风格（无会员限制）。")
                .font(.caption).foregroundStyle(.secondary)

            List(styles) { style in
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(hex: style.accentHex))
                        .frame(width: 16, height: 16)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(style.name).font(.callout.weight(.semibold))
                        Text("字幕：\(style.captionStyle.preset.label) · 调色：\(style.defaultFilter.label) · 字卡：\(style.titleKind.label)")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("应用") { applyStyle(style) }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .controlSize(.small)
                }
            }
            .frame(height: 220)

            HStack(spacing: 8) {
                TextField("将当前工程风格保存为新预设…", text: $newName)
                    .textFieldStyle(.roundedBorder)
                TextField("#F59E0B", text: $newAccent)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 84)
                Button("保存预设") {
                    let style = DesignStyle(
                        name: newName.trimmingCharacters(in: .whitespacesAndNewlines),
                        accentHex: newAccent,
                        captionStyle: currentCaptionStyle,
                        defaultFilter: currentFilter,
                        titleKind: .lowerThird
                    )
                    if style.isValid, (try? DesignStyleStore.saveCustomStyle(style)) != nil {
                        styles = DesignStyleStore.allStyles()
                        newName = ""
                    }
                }
                .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            HStack {
                Spacer()
                Button("关闭") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }
        .padding(18)
        .frame(width: 560)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Motion Graphics Overlay Editor Sheet

private struct MotionGraphicsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var overlays: [MotionGraphicOverlay]
    let playhead: Double
    let defaultAccentHex: String
    let save: ([MotionGraphicOverlay]) -> Void

    @State private var draftKind: MotionGraphicOverlay.Kind = .lowerThird
    @State private var draftTitle = ""
    @State private var draftSubtitle = ""
    @State private var draftDuration = 3.5

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("动效字卡与花字叠层（Motion Graphics）", systemImage: "sparkles.rectangle.stack")
                    .font(.headline)
                Spacer()
                Text("共 \(overlays.count) 项").font(.caption).foregroundStyle(.secondary)
            }

            GroupBox("在播放头（\(String(format: "%.2fs", max(0, playhead)))）添加新动效字卡") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Picker("类型", selection: $draftKind) {
                            ForEach(MotionGraphicOverlay.Kind.allCases) { kind in
                                Text(kind.label).tag(kind)
                            }
                        }.frame(width: 220)
                        Spacer()
                        Text("时长(s)").font(.caption).foregroundStyle(.secondary)
                        TextField("3.5", value: $draftDuration, format: .number.precision(.fractionLength(0...1)))
                            .textFieldStyle(.roundedBorder).frame(width: 58)
                    }
                    TextField("主标题文案（例如：陈明 · 产品负责人 / 第一章）", text: $draftTitle)
                        .textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("副标题（可选）", text: $draftSubtitle)
                            .textFieldStyle(.roundedBorder)
                        Button("添加字卡") {
                            let start = max(0, playhead)
                            let item = MotionGraphicOverlay(
                                kind: draftKind,
                                start: start,
                                end: start + max(0.5, draftDuration),
                                title: draftTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                                subtitle: draftSubtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : draftSubtitle,
                                accentHex: defaultAccentHex
                            )
                            if item.isValid {
                                overlays.append(item)
                                overlays.sort { $0.start < $1.start }
                                draftTitle = ""
                                draftSubtitle = ""
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(StudioPalette.accent)
                        .disabled(draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }.padding(6)
            }

            List {
                ForEach(overlays) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(item.kind.label)
                                    .font(.caption2)
                                    .padding(.horizontal, 5).padding(.vertical, 1)
                                    .background(StudioPalette.accent.opacity(0.22), in: Capsule())
                                Text(item.title).font(.callout.weight(.medium))
                            }
                            Text(String(format: "%.2fs – %.2fs%@", item.start, item.end, item.subtitle.map { " · \($0)" } ?? ""))
                                .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("删除", systemImage: "trash") {
                            overlays.removeAll { $0.id == item.id }
                        }.labelStyle(.iconOnly).buttonStyle(.borderless)
                    }
                }
            }
            .frame(height: 170)

            HStack {
                Spacer()
                Button("取消", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("保存到时间线") { save(overlays) }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 600)
        .preferredColorScheme(.dark)
    }
}

// MARK: - BYOK AI Media & Offline TTS Generator Sheet

private struct BYOKGenerationSheet: View {
    enum Tab: String, CaseIterable, Identifiable {
        case localTTS = "本机离线配音"
        case byokImage = "BYOK 云端生图"
        case byokSpeech = "BYOK 云端配音"
        var id: String { rawValue }
    }

    @Environment(\.dismiss) private var dismiss
    let completed: (URL, Bool, Bool) -> Void

    @State private var tab: Tab = .localTTS
    @State private var prompt = ""
    @State private var voiceName = ""
    @State private var rateWPM = 185
    @State private var appendToTimeline = true
    @State private var running = false
    @State private var errorMessage: String?

    @AppStorage("byokImageEndpoint") private var imageEndpoint = "https://api.openai.com/v1/images/generations"
    @AppStorage("byokImageModel") private var imageModel = "gpt-image-1"
    @AppStorage("byokSpeechEndpoint") private var speechEndpoint = "https://api.openai.com/v1/audio/speech"
    @AppStorage("byokSpeechModel") private var speechModel = "tts-1-hd"
    @AppStorage("byokSpeechVoice") private var speechVoice = "alloy"
    @State private var apiKey = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("AI 媒体与配音生成（零会员门槛）", systemImage: "wand.and.stars.inverse")
                .font(.headline)
            Picker("", selection: $tab) {
                ForEach(Tab.allCases) { t in Text(t.rawValue).tag(t) }
            }
            .pickerStyle(.segmented)

            if tab == .localTTS {
                Text("直接调用 macOS 本机语音引擎生成配音文件，无需联网、无需 API Key，生成后自动入素材池并可上轨。")
                    .font(.caption).foregroundStyle(.secondary)
                HStack {
                    TextField("音色名（留空用系统默认，如 Tingting / Samantha）", text: $voiceName)
                        .textFieldStyle(.roundedBorder)
                    Text("语速").font(.caption).foregroundStyle(.secondary)
                    TextField("185", value: $rateWPM, format: .number)
                        .textFieldStyle(.roundedBorder).frame(width: 58)
                }
            } else {
                Text("填入你自己的 OpenAI 兼容端点与 API Key（密钥仅存本次会话内存，不上传也不收费）。")
                    .font(.caption).foregroundStyle(.secondary)
                if tab == .byokImage {
                    TextField("生图端点 (HTTPS)", text: $imageEndpoint).textFieldStyle(.roundedBorder)
                    TextField("模型名 (如 gpt-image-1)", text: $imageModel).textFieldStyle(.roundedBorder)
                } else {
                    TextField("TTS 端点 (HTTPS)", text: $speechEndpoint).textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("模型 (如 tts-1-hd)", text: $speechModel).textFieldStyle(.roundedBorder)
                        TextField("音色 (如 alloy)", text: $speechVoice).textFieldStyle(.roundedBorder)
                    }
                }
                SecureField("API Key (sk-...)", text: $apiKey).textFieldStyle(.roundedBorder)
            }

            TextEditor(text: $prompt)
                .font(.body)
                .frame(height: 92)
                .padding(4)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

            Toggle("生成后立即追加到当前时间线", isOn: $appendToTimeline)
                .font(.caption)

            if let errorMessage {
                Text(errorMessage).font(.caption).foregroundStyle(.red)
            }

            HStack {
                if running { ProgressView().controlSize(.small) }
                Spacer()
                Button("取消", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("开始生成") { runGeneration() }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                    .disabled(running || prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(18)
        .frame(width: 540)
        .preferredColorScheme(.dark)
    }

    private func runGeneration() {
        running = true
        errorMessage = nil
        let text = prompt
        let currentTab = tab
        let append = appendToTimeline
        Task {
            defer { running = false }
            do {
                switch currentTab {
                case .localTTS:
                    let url = try await BYOKMediaGenerator.generateOfflineTTS(
                        text: text, voice: voiceName.isEmpty ? nil : voiceName, rateWPM: rateWPM
                    )
                    completed(url, false, append)
                case .byokImage:
                    let url = try await BYOKMediaGenerator.generateImageBYOK(
                        prompt: text, endpoint: imageEndpoint, apiKey: apiKey, model: imageModel
                    )
                    completed(url, true, append)
                case .byokSpeech:
                    let url = try await BYOKMediaGenerator.generateSpeechBYOK(
                        text: text, endpoint: speechEndpoint, apiKey: apiKey, model: speechModel, voice: speechVoice
                    )
                    completed(url, false, append)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let val = UInt32(cleaned, radix: 16) else {
            self = StudioPalette.accent
            return
        }
        self.init(
            red: Double((val >> 16) & 0xFF) / 255.0,
            green: Double((val >> 8) & 0xFF) / 255.0,
            blue: Double(val & 0xFF) / 255.0
        )
    }
}

// MARK: - Native WebKit HTML Motion Graphic Studio Sheet

private struct HTMLMotionSheet: View {
    @Environment(\.dismiss) private var dismiss
    let canvas: CanvasSettings
    let playhead: Double
    let onBaked: (Clip, Int, Double) -> Void

    @State private var selectedTemplateID: String = HTMLMotionRenderer.builtInTemplates[0].id
    @State private var title: String = HTMLMotionRenderer.builtInTemplates[0].name
    @State private var htmlCode: String = HTMLMotionRenderer.builtInTemplates[0].html
    @State private var duration: Double = HTMLMotionRenderer.builtInTemplates[0].defaultDuration
    @State private var targetLane: Int = 2
    @State private var baseURL: URL? = nil
    @State private var baking = false
    @State private var progress: Double = 0
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("HTML / Canvas 透明动效视频轨（WebKit 逐帧渲染）", systemImage: "chevron.left.forwardslash.chevron.right")
                    .font(.headline)
                Spacer()
                Button("导入本地 .html 文件…") { importHTMLFile() }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(baking)
            }
            Text("对标原版 Flux HTML 动效轨道：使用透明背景 HTML/CSS/JS/Canvas，实现 `window.renderFrame(frame, time, duration, progress, w, h)` 即可按帧烘焙为带 Alpha 透明通道的 ProRes 4444 视频片段并放置到任意视频轨。")
                .font(.caption).foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(HTMLMotionRenderer.builtInTemplates) { tpl in
                    Button(tpl.name) {
                        selectedTemplateID = tpl.id
                        title = tpl.name
                        htmlCode = tpl.html
                        duration = tpl.defaultDuration
                        baseURL = nil
                    }
                    .buttonStyle(.bordered)
                    .tint(selectedTemplateID == tpl.id ? StudioPalette.accent : .secondary)
                    .controlSize(.small)
                }
            }

            HStack(spacing: 12) {
                TextField("动效片段名称", text: $title).textFieldStyle(.roundedBorder)
                Text("时长(s)").font(.caption).foregroundStyle(.secondary)
                TextField("3.0", value: $duration, format: .number.precision(.fractionLength(0...1)))
                    .textFieldStyle(.roundedBorder).frame(width: 56)
                Picker("目标轨", selection: $targetLane) {
                    Text("V1").tag(1)
                    Text("V2（叠加层）").tag(2)
                    Text("V3（顶层）").tag(3)
                }.frame(width: 128)
            }

            TextEditor(text: $htmlCode)
                .font(.system(.caption, design: .monospaced))
                .frame(height: 260)
                .padding(6)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

            if baking {
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: progress)
                    Text(String(format: "正在逐帧透明渲染 ProRes 4444 动效（%.0f%%）…", progress * 100))
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            if let errorMessage {
                Text(errorMessage).font(.caption).foregroundStyle(.red)
            }

            HStack {
                Text("插入位置：播放头 \(String(format: "%.2fs", max(0, playhead))) · 画幅 \(canvas.width)×\(canvas.height) @ \(canvas.fps)fps")
                    .font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button("取消", role: .cancel) { dismiss() }.disabled(baking)
                Button("逐帧渲染并放到视频轨") { startBake() }
                    .buttonStyle(.borderedProminent)
                    .tint(StudioPalette.accent)
                    .disabled(baking || htmlCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(18)
        .frame(width: 720)
        .preferredColorScheme(.dark)
    }

    private func importHTMLFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.html]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        if let text = try? String(contentsOf: url, encoding: .utf8) {
            htmlCode = text
            title = url.deletingPathExtension().lastPathComponent
            baseURL = url.deletingLastPathComponent()
            selectedTemplateID = ""
        }
    }

    private func startBake() {
        baking = true
        progress = 0
        errorMessage = nil
        let code = htmlCode
        let clipTitle = title
        let dur = duration
        let lane = targetLane
        let startPos = max(0, playhead)
        let base = baseURL
        let w = min(1920, canvas.width)
        let h = min(1920, canvas.height)
        let fps = canvas.fps
        Task {
            defer { baking = false }
            do {
                let clip = try await HTMLMotionRenderer.renderToClip(
                    html: code, title: clipTitle, duration: dur,
                    width: w, height: h, fps: fps, baseURL: base
                ) { p in
                    progress = p
                }
                onBaked(clip, lane, startPos)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
