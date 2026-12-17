import AppKit
import AVFoundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
private final class MarqueeBoxModel: ObservableObject {
    @Published var rect: CGRect?
}

private struct MarqueeSelectionBox: View {
    @ObservedObject var model: MarqueeBoxModel

    var body: some View {
        if let rect = model.rect {
            RoundedRectangle(cornerRadius: 3)
                .fill(StudioPalette.accent.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(StudioPalette.accent.opacity(0.9), lineWidth: 1.2)
                )
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY)
                .allowsHitTesting(false)
        }
    }
}

private struct CaptionChipLabel: View, Equatable {
    let text: String
    let width: CGFloat
    let height: CGFloat
    let selected: Bool

    var body: some View {
        Text(text).font(.caption2.weight(.medium)).lineLimit(1)
            .padding(.horizontal, 6)
            .frame(width: width, height: height, alignment: .leading)
            .background(StudioPalette.captionTrack.opacity(selected ? 0.34 : 0.22), in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(
                selected ? StudioPalette.captionTrack : StudioPalette.captionTrack.opacity(0.42), lineWidth: selected ? 2 : 1))
    }
}

@MainActor
private final class TimelineEventBridge: ObservableObject {
    var onKeyDown: ((NSEvent) -> Bool)?
    var onScrollWheel: ((NSEvent) -> Bool)?
    private var keyMonitor: Any?
    private var scrollMonitor: Any?

    func install() {
        if keyMonitor == nil {
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, self.onKeyDown?(event) == true else { return event }
                return nil
            }
        }
        if scrollMonitor == nil {
            scrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                guard let self, self.onScrollWheel?(event) == true else { return event }
                return nil
            }
        }
    }

    func uninstall() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
        if let scrollMonitor {
            NSEvent.removeMonitor(scrollMonitor)
            self.scrollMonitor = nil
        }
    }
}

struct TrackStrip: View {
    var clips: [Clip]
    var selection: Set<Clip.ID>
    var captions: [Caption]
    var selectedCaptions: Set<Caption.ID>
    @Binding var captionsVisible: Bool
    var fps: Int = 30
    var markers: [TimelineMarker] = []
    var addMarker: () -> Void = {}
    var deleteMarker: (TimelineMarker.ID) -> Void = { _ in }
    @Binding var rippleAllTracks: Bool
    @Binding var mainTrackMagnet: Bool
    @Binding var linkedSelection: Bool
    @Binding var autoSplitVideoAudio: Bool
    var playbackRate: Double = 1.0
    var setPlaybackRate: (Double) -> Void = { _ in }
    var isRecordingVoiceover: Bool = false
    var toggleVoiceover: () -> Void = {}
    var selectCaption: (Caption.ID, Bool) -> Void
    var saveCaption: (Caption) -> Void
    var deleteCaption: (Caption.ID) -> Void
    var addCaption: () -> Void
    var select: (Clip.ID, Bool) -> Void
    var setSelection: (Set<Clip.ID>, Set<Caption.ID>) -> Void = { _, _ in }
    var handlePriorityDelete: () -> Bool = { false }
    var zone: CutRange? = nil
    var commit: (Clip) -> Void
    var currentTime: () -> Double
    var isPlaying: () -> Bool
    var seek: (Double) -> Void
    var togglePlayback: () -> Void
    var split: () -> Void
    var splitAt: (Clip.ID, Double) -> Void
    var transcribeClip: (Clip) -> Void = { _ in }
    var detachAudio: (Clip) -> Void = { _ in }
    var unlinkClip: (Clip) -> Void = { _ in }
    var command: (TimelineCommand) -> Void
    var dropMedia: (MediaDrag, Int, Double) -> Bool
    var dropFiles: ([URL], Int, Double) -> Bool = { _, _, _ in false }
    var extraLanes: Set<Int>
    var addTrack: (Int) -> Void
    var trackStates: [Int: TimelineTrackState]
    var setTrackState: (Int, TimelineTrackState) -> Void
    var trackNames: [Int: String]
    var setTrackName: (Int, String) -> Void
    var removeTrack: (Int) -> Void
    @Binding var selectedTransitionClipID: Clip.ID?
    var updateClip: (Clip) -> Void = { _ in }

    @State private var pointsPerSecond: Double = 48
    @State private var viewportWidth: CGFloat = 720
    @State private var rowHeight: CGFloat = 54
    @State private var snap = true
    @State private var showThumbnails = true
    @State private var showWaveforms = true
    @State private var followPlayback = true
    @State private var captionDrag: Caption?
    @State private var renamingTrack: Int?
    @State private var trackName = ""
    private enum TrimToolMode: String {
        case select, blade, slip, roll
    }
    @State private var blade = false
    @State private var trimMode: TrimToolMode = .select
    @State private var dropLane: Int?
    @State private var dropGhosts: [Clip] = []
    @FocusState private var timelineFocused: Bool
    @State private var preview: Clip?
    @State private var horizontalPosition = ScrollPosition(x: 0)
    @State private var horizontalOffset: CGFloat = 0
    @StateObject private var eventBridge = TimelineEventBridge()
    @State private var isHoveringTimeline = false
    @State private var pinchBaseScale: Double?
    @State private var showShortcuts = false
    @StateObject private var marqueeBox = MarqueeBoxModel()
    @State private var marqueePreviewClips: Set<Clip.ID>?
    @State private var marqueePreviewCaptions: Set<Caption.ID>?
    @State private var marqueeSessionStart: CGPoint?
    @State private var marqueeInitialSelection: Set<Clip.ID> = []
    @State private var marqueeInitialCaptions: Set<Caption.ID> = []
    @State private var selectedGap: TimelineGap? = nil
    @State private var expandedKeyframeClips: Set<Clip.ID> = []
    @State private var draggingKeyframe: (clipID: Clip.ID, kfID: ClipKeyframe.ID, time: Double)? = nil

    private var activeClipSelection: Set<Clip.ID> { marqueePreviewClips ?? selection }
    private var activeCaptionSelection: Set<Caption.ID> { marqueePreviewCaptions ?? selectedCaptions }

    private let headerWidth: CGFloat = 154
    private let rulerHeight: CGFloat = 30
    private let captionHeight: CGFloat = 34
    private let dragSpace = "timeline-content"

    private var safeFPS: Int { max(1, fps) }
    private var frameStep: Double { 1.0 / Double(safeFPS) }

    private var lanes: [Int] {
        Set([1, -1]).union(clips.map(\.track)).union(extraLanes).union(trackStates.keys).union(trackNames.keys).sorted(by: >)
    }

    private var duration: Double {
        max(
            clips.map { ($0.position ?? 0) + $0.length }.max() ?? 0,
            captions.map(\.end).max() ?? 0,
            markers.map(\.time).max() ?? 0
        )
    }

    private var trackViewportWidth: CGFloat {
        max(160, viewportWidth - headerWidth)
    }

    private var totalScrollDuration: Double {
        max(duration + 12, Double(trackViewportWidth) / max(0.02, pointsPerSecond))
    }

    private var editPoints: [Double] {
        Set([0] + clips.flatMap { clip in
            let start = clip.position ?? 0
            return [start, start + clip.length]
        } + captions.flatMap { [$0.start, $0.end] } + markers.map(\.time)).sorted()
    }

    private var contentWidth: Double {
        let previewEnd = max(preview.map { ($0.position ?? 0) + $0.length } ?? 0, captionDrag?.end ?? 0)
        return max(Double(trackViewportWidth), max(duration + 12, previewEnd + 6) * pointsPerSecond)
    }

    var body: some View {
        let _ = syncEventBridge()
        VStack(spacing: 0) {
            toolbar
            Divider().overlay(StudioPalette.border)
            timelineRuler
            Divider().overlay(StudioPalette.border)
            timelineRows
            Divider().overlay(StudioPalette.border)
            zoomScrollbar
        }
        .background(StudioPalette.canvas)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { viewportWidth = $0 }
        .onHover { isHoveringTimeline = $0 }
        .focusable()
        .focusEffectDisabled()
        .focused($timelineFocused)
        .onKeyPress(phases: [.down, .repeat]) { _ in .ignored }
        .onAppear { installMonitors() }
        .onDisappear { removeMonitors() }
        .alert("重命名轨道", isPresented: Binding(get: { renamingTrack != nil }, set: { if !$0 { renamingTrack = nil } })) {
            TextField("轨道名称", text: $trackName)
            Button("保存") { if let lane = renamingTrack { setTrackName(lane, trackName) }; renamingTrack = nil }
                .disabled(trackName.count > 48)
            Button("取消", role: .cancel) {}
        }
    }

    // MARK: - Clean Single-Row Toolbar

    private var toolbar: some View {
        HStack(spacing: 8) {
            Menu {
                Button("新增视频轨", systemImage: "film") { addLane(video: true) }
                Button("新增音频轨", systemImage: "waveform") { addLane(video: false) }
                Divider()
                Button("在播放头添加字幕（T）", systemImage: "captions.bubble", action: addCaption)
                Button("在播放头添加标记（M）", systemImage: "flag", action: addMarker)
            } label: {
                Image(systemName: "plus")
            }
            .fixedSize()
            .help("新增轨道、字幕或标记")

            Divider().frame(height: 15)

            HStack(spacing: 3) {
                toolToggle(active: !blade && trimMode == .select, icon: "cursorarrow", help: "选择工具（V）") {
                    blade = false
                    trimMode = .select
                    timelineFocused = true
                }
                toolToggle(active: blade, icon: "scissors", help: "刀片切分工具（C）") {
                    blade = true
                    trimMode = .blade
                    timelineFocused = true
                }
                toolToggle(active: !blade && trimMode == .slip, icon: "arrow.left.and.right.square",
                           help: "滑移修剪 Slip（Y）：拖动片段只滑移源素材入出点，不改变时间轴位置") {
                    blade = false
                    trimMode = .slip
                    timelineFocused = true
                }
                toolToggle(active: !blade && trimMode == .roll, icon: "arrow.left.and.right.line.vertical.and.arrow.left.and.right",
                           help: "卷动修剪 Roll（N）：拖动切点接缝同时修剪相邻两段") {
                    blade = false
                    trimMode = .roll
                    timelineFocused = true
                }
            }

            Button("在播放头切分（⌘B / ⌘K）", systemImage: "timeline.selection") { split() }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .disabled(clips.isEmpty)
                .help("在播放头切分片段（⌘B 或 ⌘K）")

            toolToggle(active: linkedSelection, icon: "link",
                       help: linkedSelection ? "音视频联动已开启（同步选中/移动/切分/删除）" : "音视频联动已关闭（可独立编辑）") {
                linkedSelection.toggle()
            }

            toolToggle(active: autoSplitVideoAudio, icon: "rectangle.split.1x2",
                       help: autoSplitVideoAudio ? "视频上轨自动分离音视频（点击关闭）" : "视频上轨单轨合流（点击开启自动分离）") {
                autoSplitVideoAudio.toggle()
            }

            toolToggle(active: rippleAllTracks, icon: "arrow.left.to.line.compact",
                       help: rippleAllTracks ? "全轨联动波纹已开启" : "单轨波纹模式") {
                rippleAllTracks.toggle()
            }

            toolToggle(active: mainTrackMagnet, icon: "magnet",
                       help: mainTrackMagnet ? "主轨磁吸已开启（删除/移动主轨片段自动闭合空隙）" : "主轨磁吸已关闭（自由定位模式）") {
                mainTrackMagnet.toggle()
            }

            toolToggle(active: snap, icon: "scope", help: snap ? "磁吸对齐已开启（S）" : "磁吸对齐已关闭（S）") {
                snap.toggle()
            }

            Button(action: addMarker) {
                Image(systemName: "flag.fill").foregroundStyle(.orange)
            }
            .buttonStyle(.borderless)
            .help("在播放头打标记点（M）")

            Button(action: toggleVoiceover) {
                HStack(spacing: 3) {
                    Image(systemName: isRecordingVoiceover ? "stop.circle.fill" : "mic.fill")
                        .foregroundStyle(isRecordingVoiceover ? .red : .primary)
                    if isRecordingVoiceover {
                        Text("停止配音").font(.caption2.weight(.semibold)).foregroundStyle(.red)
                    }
                }
            }
            .buttonStyle(.borderless)
            .help(isRecordingVoiceover ? "停止录制并自动落入音频轨" : "在播放头位置边看边录旁白配音")

            Spacer()

            // Center Transport + Timecode + Playback Speed
            TimelineView(.periodic(from: .now, by: 1.0 / 15)) { _ in
                HStack(spacing: 9) {
                    Button("上一剪辑点", systemImage: "backward.end.fill") { jumpToEdit(forward: false) }
                        .buttonStyle(.plain)
                    Button(action: togglePlayback) {
                        Image(systemName: isPlaying() ? "pause.fill" : "play.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(width: 24, height: 22)
                    }
                    .buttonStyle(.plain)
                    .disabled(clips.isEmpty)
                    Button("下一剪辑点", systemImage: "forward.end.fill") { jumpToEdit(forward: true) }
                        .buttonStyle(.plain)

                    Text("\(timecode(currentTime())) / \(timecode(duration))")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(.primary.opacity(0.9))

                    Menu(String(format: "%gx", playbackRate)) {
                        ForEach([0.5, 1.0, 1.25, 1.5, 2.0], id: \.self) { rate in
                            Button(String(format: "%gx 播放预览", rate)) { setPlaybackRate(rate) }
                        }
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .font(.caption.monospacedDigit())
                    .help("设置预览播放倍速")
                }
                .disabled(clips.isEmpty && captions.isEmpty)
            }

            Spacer()

            Menu("编辑命令", systemImage: "ellipsis.circle") {
                Button("复制（⌘C）") { command(.copy) }.disabled(selection.isEmpty)
                Button("剪切（⌘X）") { command(.cut) }.disabled(selection.isEmpty)
                Button("粘贴覆盖（⌘V）") { command(.paste) }
                Button("插入粘贴（⌘⇧V）") { command(.pasteInsert) }
                Button("粘贴属性与效果（⌘⌥V）") { command(.pasteEffects) }.disabled(selection.isEmpty)
                Button("复制到末尾（⌘D）") { command(.duplicate) }.disabled(selection.isEmpty)
                Divider()
                Button("全部轨道切分（⌘⇧B）") { command(.splitAll) }.disabled(clips.isEmpty)
                Button("启用 / 禁用选中片段（D）") { command(.toggleEnabled) }.disabled(selection.isEmpty)
                Button("链接 / 取消链接片段（⌘⌥L）") { command(.toggleLink) }.disabled(selection.isEmpty)
                Divider()
                Button("选择播放头后所有片段（A）") { command(.selectAfter(trackOnly: false)) }.disabled(clips.isEmpty)
                Button("选择播放头前所有片段（⇧A）") { command(.selectBefore(trackOnly: false)) }.disabled(clips.isEmpty)
                Menu("入出点区间（I / O）") {
                    Button("在播放头设入点（I）") { command(.setZoneIn) }
                    Button("在播放头设出点（O）") { command(.setZoneOut) }
                    Button("选中片段设为区间（X）") { command(.setZoneFromSelection) }.disabled(selection.isEmpty)
                    Button("清除入出点区间（⌥X）") { command(.clearZone) }.disabled(zone == nil)
                }
                Divider()
                Button("删除并留空（⌫）", role: .destructive) { command(.delete) }
                    .disabled(selection.isEmpty && selectedCaptions.isEmpty && zone == nil)
                Button(rippleAllTracks ? "全轨波纹删除（⇧⌫）" : "本轨波纹删除（⇧⌫）") { command(.rippleDelete) }
                    .disabled(selection.isEmpty && zone == nil)
            }
            .labelStyle(.iconOnly).menuStyle(.borderlessButton).fixedSize()

            Button(captionsVisible ? "隐藏预览字幕" : "显示预览字幕",
                   systemImage: captionsVisible ? "captions.bubble.fill" : "captions.bubble") {
                captionsVisible.toggle()
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .foregroundStyle(captionsVisible ? StudioPalette.captionTrack : .secondary)
            .help(captionsVisible ? "隐藏画面字幕层" : "显示画面字幕层")

            Button("适合窗口", systemImage: "arrow.left.and.right") { fitToWindow() }
                .disabled(duration == 0)
                .labelStyle(.iconOnly).buttonStyle(.borderless)
                .help("缩放时间线以适应窗口（⌘0 或 ⇧Z）")

            Menu("轨道外观", systemImage: "eye.circle") {
                Toggle("显示视频缩略帧", isOn: $showThumbnails)
                Toggle("显示音频波形", isOn: $showWaveforms)
                Toggle("播放自动滚屏跟随", isOn: $followPlayback)
                Divider()
                Button("紧凑轨道高度") { rowHeight = 36 }
                Button("标准轨道高度") { rowHeight = 54 }
                Button("舒展轨道高度") { rowHeight = 72 }
            }
            .labelStyle(.iconOnly).menuStyle(.borderlessButton).fixedSize()

            Button("快捷键", systemImage: "keyboard") { showShortcuts.toggle() }
                .labelStyle(.iconOnly).buttonStyle(.borderless)
                .help("查看剪辑快捷键速查")
                .popover(isPresented: $showShortcuts, arrowEdge: .top) {
                    shortcutsSheet
                }
        }
        .controlSize(.small)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(StudioPalette.panel)
    }

    private func toolToggle(active: Bool, icon: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(active ? StudioPalette.accent : .secondary)
                .frame(width: 24, height: 22)
                .background(active ? StudioPalette.accent.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 5))
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: - Timeline Rows

    private var timelineRows: some View {
        GeometryReader { geo in
            ScrollView(.vertical) {
                HStack(alignment: .center, spacing: 0) {
                    trackHeaders
                        .overlay(alignment: .trailing) { Divider().overlay(StudioPalette.border).allowsHitTesting(false) }
                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(spacing: 4) {
                            captionLane
                            ForEach(lanes, id: \.self) { lane in
                                track(lane)
                            }
                        }
                        .frame(width: contentWidth)
                        .coordinateSpace(name: dragSpace)
                        .overlay(alignment: .topLeading) { zoneOverlay }
                        .overlay(alignment: .topLeading) { marqueeOverlay }
                        .overlay(alignment: .topLeading) { playhead }
                    }
                    .background { timeGrid }
                    .scrollIndicators(.never, axes: .horizontal)
                    .scrollPosition($horizontalPosition)
                    .onScrollGeometryChange(for: CGFloat.self, of: { $0.contentOffset.x }) { _, offset in
                        if abs(offset - horizontalOffset) >= 0.5 {
                            horizontalOffset = offset
                        }
                    }
                    .gesture(
                        MagnifyGesture()
                            .onChanged { value in
                                if pinchBaseScale == nil { pinchBaseScale = pointsPerSecond }
                                let base = pinchBaseScale ?? pointsPerSecond
                                zoom(to: min(260, max(0.02, base * value.magnification)))
                            }
                            .onEnded { _ in pinchBaseScale = nil }
                    )
                }
                .frame(minHeight: geo.size.height, alignment: .center)
            }
        }
        .frame(maxHeight: .infinity)
        .accessibilityLabel("多轨时间线")
    }

    private var trackHeaders: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                trackBadge("CC", color: StudioPalette.captionTrack)
                Text("字幕轨").font(.caption.weight(.medium)).foregroundStyle(.secondary)
                Spacer()
                Button("添加字幕", systemImage: "plus", action: addCaption)
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
            }
            .padding(.horizontal, 8).frame(height: captionHeight)
            .background(StudioPalette.panel)

            ForEach(lanes, id: \.self) { lane in
                trackHeader(lane)
            }
        }
        .frame(width: headerWidth)
        .background(StudioPalette.panel)
    }

    private func trackBadge(_ text: String, color: Color) -> some View {
        Text(text).font(.caption2.weight(.bold).monospacedDigit())
            .padding(.horizontal, 6).padding(.vertical, 2)
            .foregroundStyle(color)
            .background(color.opacity(0.18), in: RoundedRectangle(cornerRadius: 4))
    }

    private func trackHeader(_ lane: Int) -> some View {
        let number = lane > 0 ? "V\(lane)" : "A\(-lane)"
        let color: Color = lane > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack
        let name = trackNames[lane] ?? (lane > 0 ? "视频 \(lane)" : "音频 \(-lane)")
        let state = trackStates[lane] ?? TimelineTrackState()
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 3) {
                trackBadge(number, color: color)
                if rowHeight < 42 { Text(name).font(.caption2).lineLimit(1) }
                Spacer(minLength: 0)
                if lane > 0 {
                    trackButton(lane, state: state, key: \.hidden, name: number,
                                labels: ("隐藏画面", "显示画面"), icons: ("eye", "eye.slash.fill"))
                }
                trackButton(lane, state: state, key: \.muted, name: number,
                            labels: ("静音", "取消静音"), icons: ("speaker.wave.2", "speaker.slash.fill"))
                trackButton(lane, state: state, key: \.locked, name: number,
                            labels: ("锁定", "解锁"), icons: ("lock.open", "lock.fill"))
            }
            if rowHeight >= 42 {
                Text(name).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(.horizontal, 8).frame(height: rowHeight)
        .background(StudioPalette.panel)
        .contextMenu {
            Button("重命名轨道…") {
                trackName = trackNames[lane] ?? ""
                renamingTrack = lane
            }
            Divider()
            if abs(lane) > 1 {
                let hasClips = clips.contains { $0.track == lane }
                Button(hasClips ? "清空片段并删除轨道" : "删除轨道", role: .destructive) { removeTrack(lane) }
                    .disabled(state.locked)
            } else {
                Button("清空本轨所有片段", role: .destructive) { removeTrack(lane) }
                    .disabled(state.locked || !clips.contains { $0.track == lane })
            }
        }
    }

    private func trackButton(_ lane: Int, state: TimelineTrackState, key: WritableKeyPath<TimelineTrackState, Bool>,
                             name: String, labels: (String, String), icons: (String, String)) -> some View {
        let active = state[keyPath: key]
        let label = "\(active ? labels.1 : labels.0) \(name)"
        return Button {
            var updated = state
            updated[keyPath: key].toggle()
            setTrackState(lane, updated)
        } label: {
            Image(systemName: active ? icons.1 : icons.0)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(active ? StudioPalette.accent : Color.secondary)
                .frame(width: 20, height: 22)
                .background(active ? StudioPalette.accent.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 4))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(label)
    }

    // MARK: - Bottom Dual-Handle Zoom Scrollbar

    private var zoomScrollbar: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                Button {
                    zoom(to: max(0.02, pointsPerSecond / 1.35))
                } label: {
                    Image(systemName: "minus.magnifyingglass").font(.system(size: 10.5))
                }
                .buttonStyle(.plain).foregroundStyle(.secondary)
                .help("缩小时间轴（⌘-）")

                Spacer()
                Text("拖圆点 / ⌘滚轮缩放")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary.opacity(0.75))
                    .lineLimit(1)
                Spacer()

                Button {
                    zoom(to: min(260, pointsPerSecond * 1.35))
                } label: {
                    Image(systemName: "plus.magnifyingglass").font(.system(size: 10.5))
                }
                .buttonStyle(.plain).foregroundStyle(.secondary)
                .help("放大时间轴（⌘=）")
            }
            .padding(.horizontal, 8)
            .frame(width: headerWidth, height: 20)
            .background(StudioPalette.panel)
            .overlay(alignment: .trailing) { Divider().overlay(StudioPalette.border) }

            TimelineZoomBar(
                totalDuration: totalScrollDuration,
                visibleWidth: Double(trackViewportWidth),
                pointsPerSecond: pointsPerSecond,
                horizontalOffset: Double(horizontalOffset),
                onScroll: { newOffset in
                    let clamped = max(0, newOffset)
                    horizontalOffset = clamped
                    horizontalPosition.scrollTo(x: clamped)
                },
                onZoomAndScroll: { newScale, newOffset in
                    let clampedScale = min(260, max(0.02, newScale))
                    let clampedOffset = max(0, newOffset)
                    pointsPerSecond = clampedScale
                    horizontalOffset = clampedOffset
                    horizontalPosition.scrollTo(x: clampedOffset)
                },
                onDoubleClick: fitToWindow
            )
            .frame(height: 20)
            .background(Color.black.opacity(0.24))
        }
        .frame(height: 20)
    }

    // MARK: - Navigation, Zoom & Event Monitors

    private func jumpToEdit(forward: Bool) {
        let current = currentTime()
        guard current.isFinite else { return }
        let point = forward ? editPoints.first { $0 > current + 0.001 }
                            : editPoints.last { $0 < current - 0.001 }
        guard let point else { return }
        seek(point)
        reveal(point)
    }

    private func reveal(_ point: Double) {
        let x = point * pointsPerSecond
        let visibleWidth = max(1, trackViewportWidth)
        if x < horizontalOffset || x > horizontalOffset + visibleWidth - 12 {
            horizontalPosition.scrollTo(x: max(0, x - visibleWidth * 0.25))
        }
    }

    private func zoom(to scale: Double) {
        let clamped = min(260, max(0.02, scale))
        let visibleWidth = max(1, Double(trackViewportWidth))
        let anchor = currentTime() * pointsPerSecond - Double(horizontalOffset)
        let visibleAnchor = anchor.isFinite && (0...visibleWidth).contains(anchor)
        let coordinate = visibleAnchor ? currentTime() : (Double(horizontalOffset) + visibleWidth / 2) / pointsPerSecond
        let nextOffset = max(0, coordinate * clamped - (visibleAnchor ? anchor : visibleWidth / 2))
        pointsPerSecond = clamped
        horizontalOffset = nextOffset
        horizontalPosition.scrollTo(x: nextOffset)
    }

    private func fitToWindow() {
        guard duration > 0 else { return }
        let available = Double(trackViewportWidth) - 24
        pointsPerSecond = min(260, max(0.02, available / max(0.2, duration)))
        horizontalOffset = 0
        horizontalPosition.scrollTo(x: 0)
    }

    private func syncEventBridge() {
        eventBridge.onKeyDown = { event in
            guard NSApp.modalWindow == nil,
                  let window = NSApp.keyWindow,
                  window.attachedSheet == nil else { return false }
            if let responder = window.firstResponder {
                if responder is NSTextView || responder is NSTextField { return false }
                let cls = String(describing: type(of: responder))
                if cls.contains("TextField") || cls.contains("TextEditor") || cls.contains("TextView") { return false }
            }
            return handleNSEvent(event)
        }
        eventBridge.onScrollWheel = { event in
            guard isHoveringTimeline else { return false }
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            if flags == .command || flags == .option {
                let delta = event.scrollingDeltaY
                if abs(delta) > 0.05 {
                    let factor = event.hasPreciseScrollingDeltas ? exp(Double(delta) * 0.015) : (delta > 0 ? 1.18 : 1.0 / 1.18)
                    zoom(to: pointsPerSecond * factor)
                }
                return true
            }
            return false
        }
    }

    private func installMonitors() {
        syncEventBridge()
        eventBridge.install()
    }

    private func removeMonitors() {
        eventBridge.uninstall()
    }

    private func handleNSEvent(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection([.command, .shift, .option, .control])
        let chars = (event.charactersIgnoringModifiers ?? "").lowercased()
        let code = event.keyCode

        if flags == [.control, .shift] && chars == "s" {
            if let clip = clips.first(where: { selection.contains($0.id) && $0.canDetachAudio }) {
                detachAudio(clip)
                return true
            }
        }

        if flags == [.command, .shift] {
            switch chars {
            case "b", "k": command(.splitAll); return true
            case "v": command(.pasteInsert); return true
            default: break
            }
        }

        if flags == [.command, .option] {
            switch chars {
            case "v":
                guard !selection.isEmpty else { return false }
                command(.pasteEffects); return true
            case "l":
                guard !selection.isEmpty else { return false }
                command(.toggleLink); return true
            default: break
            }
        }

        if flags.contains(.command) {
            guard flags == .command else { return false }
            switch chars {
            case "b", "k": split(); return true
            case "c":
                guard !selection.isEmpty else { return false }
                command(.copy); return true
            case "x":
                guard !selection.isEmpty else { return false }
                command(.cut); return true
            case "v":
                command(.paste); return true
            case "d":
                guard !selection.isEmpty else { return false }
                command(.duplicate); return true
            case "a":
                guard !clips.isEmpty else { return false }
                command(.selectAll); return true
            case "i":
                command(.toggleInspector); return true
            case "=", "+":
                zoom(to: pointsPerSecond * 1.35); return true
            case "-":
                zoom(to: pointsPerSecond / 1.35); return true
            case "0":
                fitToWindow(); return true
            default: return false
            }
        }

        if code == 51 || code == 117 {
            if let trID = selectedTransitionClipID {
                selectedTransitionClipID = nil
                command(.removeTransition(trID))
                return true
            }
            if flags.isEmpty, handlePriorityDelete() { return true }
            if let gap = selectedGap {
                selectedGap = nil
                command(.deleteGap(gap))
                return true
            }
            guard !selection.isEmpty || !selectedCaptions.isEmpty || zone != nil else { return false }
            command(flags == .shift && selectedCaptions.isEmpty ? .rippleDelete : .delete)
            return true
        }

        if code == 123 || code == 124 {
            guard !flags.contains(.control) else { return false }
            let dir = code == 123 ? -1 : 1
            let step = dir * (flags.contains(.shift) ? 5 : 1)
            command(flags.contains(.option) ? .nudge(step) : .step(step))
            return true
        }
        if code == 126 {
            if flags == .option {
                guard !selection.isEmpty else { return false }
                command(.moveTrack(1))
                return true
            }
            if flags.isEmpty { jumpToEdit(forward: false); return true }
        }
        if code == 125 {
            if flags == .option {
                guard !selection.isEmpty else { return false }
                command(.moveTrack(-1))
                return true
            }
            if flags.isEmpty { jumpToEdit(forward: true); return true }
        }

        if code == 115 && flags.isEmpty { seek(0); reveal(0); return true }
        if code == 119 && flags.isEmpty { seek(duration); reveal(duration); return true }

        if flags == .option {
            switch chars {
            case "x": command(.clearZone); return true
            case "m": command(.jumpMarker(forward: false)); return true
            default: return false
            }
        }
        if flags == .control && chars == "m" {
            command(.deleteMarkerAtPlayhead)
            return true
        }
        if flags == .shift {
            switch chars {
            case "z": fitToWindow(); return true
            case "v":
                guard !selection.isEmpty else { return false }
                command(.toggleEnabled); return true
            case "a":
                guard !clips.isEmpty else { return false }
                command(.selectBefore(trackOnly: false)); return true
            case "m":
                command(.jumpMarker(forward: true)); return true
            default: return false
            }
        }

        guard flags.isEmpty else { return false }
        if code == 49 {
            guard !clips.isEmpty || !captions.isEmpty else { return false }
            togglePlayback()
            return true
        }
        if code == 53 {
            blade = false
            selectedGap = nil
            command(.deselect)
            return true
        }
        switch chars {
        case "v": blade = false; trimMode = .select; return true
        case "c", "b": blade = true; trimMode = .blade; return true
        case "y": blade = false; trimMode = .slip; return true
        case "n": blade = false; trimMode = .roll; return true
        case "d":
            guard !selection.isEmpty else { return false }
            command(.toggleEnabled); return true
        case "a":
            guard !clips.isEmpty else { return false }
            command(.selectAfter(trackOnly: false)); return true
        case "i": command(.setZoneIn); return true
        case "o": command(.setZoneOut); return true
        case "x":
            guard !selection.isEmpty else { return false }
            command(.setZoneFromSelection); return true
        case "s": snap.toggle(); return true
        case "t": addCaption(); return true
        case "m": addMarker(); return true
        case "q": command(.rippleTrimStart); return true
        case "w": command(.rippleTrimEnd); return true
        case "j": command(.step(-10)); return true
        case "k":
            if isPlaying() { togglePlayback() }
            return true
        case "l":
            if !isPlaying() {
                setPlaybackRate(1.0)
                togglePlayback()
            } else {
                let nextRate = playbackRate < 1.4 ? 1.5 : (playbackRate < 1.9 ? 2.0 : 1.0)
                setPlaybackRate(nextRate)
            }
            return true
        default: return false
        }
    }

    private var shortcutsSheet: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "keyboard").foregroundStyle(StudioPalette.accent)
                Text("剪辑快捷键与缩放操作").font(.headline)
            }
            Divider().overlay(StudioPalette.border)
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                shortcutRow("时间轴空白处拖拽", "框选多轨片段（按住 ⇧/⌘ 叠加）")
                shortcutRow("⌘/⌥ + 滚轮 / 双指捏合", "平滑缩放时间轴")
                shortcutRow("Space / K · J / L", "播放暂停 / 回退与 1x–2x 倍速")
                shortcutRow("⌫ / ⇧⌫", "删除素材·区间·片段 / 波纹删除")
                shortcutRow("⌘B / ⌘⇧B", "播放头切分 / 全部轨道同时切分")
                shortcutRow("⌘V / ⌘⇧V / ⌘⌥V", "覆盖粘贴 / 插入粘贴 / 粘贴属性效果")
                shortcutRow("D / ⇧V · ⌘⌥L", "启用禁用片段 / 链接或取消链接")
                shortcutRow("A / ⇧A · I / O / ⌥X", "选播放头前后片段 / 入出点区间与清除")
                shortcutRow("Q / W · ⌃⇧S · ⌘I", "波纹裁切头尾 / 分离音频 / 检视器")
                shortcutRow("V / C / T / M", "选择 / 刀片 / 加字幕 / 打标记（⇧M/⌥M跳转）")
                shortcutRow("← → / ↑ ↓ / ⌥↑ ⌥↓", "步进微移 / 跳剪辑点 / 片段上下移轨")
                shortcutRow("⌘= / ⌘- / ⌘0 / ⇧Z", "放大 / 缩小 / 缩放适合窗口")
            }
        }
        .padding(14)
        .frame(width: 430)
        .background(StudioPalette.panel)
        .preferredColorScheme(.dark)
    }

    private func shortcutRow(_ keys: String, _ desc: String) -> some View {
        GridRow {
            Text(keys)
                .font(.caption.monospaced().weight(.semibold))
                .foregroundStyle(StudioPalette.accent)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 4))
            Text(desc).font(.caption).foregroundStyle(.primary)
        }
    }

    // MARK: - Captions & Tracks

    private var visibleCaptions: [Caption] {
        let scale = max(0.02, pointsPerSecond)
        let visStart = max(0, Double(horizontalOffset) / scale - 4.0)
        let visEnd = (Double(horizontalOffset) + Double(trackViewportWidth)) / scale + 4.0
        return captions.filter { cap in
            (cap.end >= visStart && cap.start <= visEnd)
                || activeCaptionSelection.contains(cap.id)
                || captionDrag?.id == cap.id
        }
    }

    private var captionLane: some View {
        ZStack(alignment: .leading) {
            StudioPalette.captionTrack.opacity(0.04).contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    timelineFocused = true
                    command(.deselect)
                    seek(min(duration, max(0, tap.location.x / pointsPerSecond)))
                })
                .simultaneousGesture(marqueeDragGesture)
            ForEach(visibleCaptions) { caption in captionCell(caption) }
        }
        .frame(width: contentWidth, height: captionHeight)
    }

    private func captionCell(_ caption: Caption) -> some View {
        let placed = captionDrag?.id == caption.id ? captionDrag ?? caption : caption
        let selected = activeCaptionSelection.contains(caption.id)
        let width = max(14, (placed.end - placed.start) * pointsPerSecond)
        return Button {
            timelineFocused = true
            selectCaption(caption.id, NSEvent.modifierFlags.contains(.command))
        } label: {
            CaptionChipLabel(text: caption.text, width: width, height: captionHeight - 6, selected: selected)
                .equatable()
        }
        .buttonStyle(.plain)
        .offset(x: placed.start * pointsPerSecond)
        .help("\(timecode(caption.start))–\(timecode(caption.end)) · \(caption.text)")
        .contextMenu {
            Button("编辑字幕与样式") { selectCaption(caption.id, false) }
            if selected && activeCaptionSelection.count > 1 {
                Button("删除选中的 \(activeCaptionSelection.count) 条字幕（⌫）", role: .destructive) { command(.delete) }
            } else {
                Button("删除字幕（⌫）", role: .destructive) { deleteCaption(caption.id) }
            }
        }
        .simultaneousGesture(DragGesture(minimumDistance: 4, coordinateSpace: .named(dragSpace))
            .onChanged { event in
                timelineFocused = true
                captionDrag = movedCaption(caption, translation: event.translation.width)
            }
            .onEnded { event in
                captionDrag = nil
                saveCaption(movedCaption(caption, translation: event.translation.width))
            })
    }

    private func movedCaption(_ caption: Caption, translation: CGFloat) -> Caption {
        let clipEdges = clips.flatMap { clip -> [Double] in
            let start = clip.position ?? 0
            return [start, start + clip.length]
        }
        let otherEdges = captions.filter { $0.id != caption.id }.flatMap { [$0.start, $0.end] }
        let snapTargets = snap ? [0, currentTime()] + clipEdges + otherEdges + markers.map(\.time) : []
        return TimelineEditing.moveCaption(caption, delta: translation / pointsPerSecond,
                                           snapPoints: snapTargets,
                                           snapDistance: min(0.35, 8 / pointsPerSecond),
                                           fps: safeFPS)
    }

    private func track(_ lane: Int) -> some View {
        let baseColor = lane > 0 ? StudioPalette.videoTrack : StudioPalette.audioTrack
        let laneGaps = TimelineEditing.gaps(in: clips.filter { $0.track == lane })
        return ZStack(alignment: .leading) {
            Rectangle().fill(baseColor.opacity(0.055))
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    timelineFocused = true
                    let tappedTime = max(0, Double(tap.location.x) / max(0.02, pointsPerSecond))
                    if let hitGap = laneGaps.first(where: { tappedTime >= $0.start && tappedTime <= $0.end }),
                       trackStates[lane]?.locked != true {
                        command(.deselect)
                        selectedTransitionClipID = nil
                        selectedGap = hitGap
                    } else {
                        selectedGap = nil
                        selectedTransitionClipID = nil
                        command(.deselect)
                        seek(min(duration, tappedTime))
                    }
                })
                .simultaneousGesture(marqueeDragGesture)
            if let gap = selectedGap, gap.track == lane {
                let gx = gap.start * pointsPerSecond
                let gw = max(8, gap.duration * pointsPerSecond)
                RoundedRectangle(cornerRadius: 4)
                    .fill(StudioPalette.accent.opacity(0.22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .strokeBorder(StudioPalette.accent, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                    )
                    .overlay {
                        if gw >= 44 {
                            Text("空隙 · ⌫删除")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                                .lineLimit(1)
                        }
                    }
                    .frame(width: gw, height: rowHeight - 6)
                    .offset(x: gx)
                    .contextMenu {
                        Button("删除此空隙并前移后续片段（⌫）", role: .destructive) {
                            selectedGap = nil
                            command(.deleteGap(gap))
                        }
                    }
            }
            ForEach(clips.filter { $0.track == lane }) { clip in
                clipCell(clip)
            }
            if lane > 0 {
                ForEach(clips.filter { $0.track == lane && $0.transitionIn != nil && $0.transitionIn != VideoTransitionPreset.none }) { clip in
                    transitionSeamBlock(for: clip)
                }
            }
            if let preview, preview.track == lane {
                let width = max(12, preview.length * pointsPerSecond)
                RoundedRectangle(cornerRadius: 5)
                    .fill(StudioPalette.accent.opacity(0.35))
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(StudioPalette.accent, lineWidth: 2))
                    .overlay(alignment: .topLeading) {
                        Text(timecode(preview.position ?? 0) + " · " + timecode(preview.length))
                            .font(.caption2.monospacedDigit()).lineLimit(1).padding(4)
                    }
                    .frame(width: width, height: rowHeight - 4)
                    .offset(x: (preview.position ?? 0) * pointsPerSecond)
                    .allowsHitTesting(false)
            }
            ForEach(dropGhosts.filter { $0.track == lane }) { ghost in
                let width = max(24, ghost.length * pointsPerSecond)
                let isVideo = ghost.track > 0
                let tint = isVideo ? StudioPalette.videoTrack : StudioPalette.audioTrack
                RoundedRectangle(cornerRadius: 5)
                    .fill(tint.opacity(0.32))
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .strokeBorder(tint, style: StrokeStyle(lineWidth: 1.8, dash: [5, 3]))
                    )
                    .overlay(alignment: .topLeading) {
                        HStack(spacing: 4) {
                            Image(systemName: isVideo ? "film" : "waveform").font(.system(size: 9))
                            Text(isVideo ? "\(ghost.name) · \(timecode(ghost.position ?? 0))" : "\(ghost.name)（音频）")
                                .font(.caption2.weight(.medium).monospacedDigit())
                                .lineLimit(1)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 3)
                    }
                    .frame(width: width, height: rowHeight - 4)
                    .offset(x: (ghost.position ?? 0) * pointsPerSecond)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: contentWidth, height: rowHeight)
        .onDrop(of: [MediaDrag.utType, .fileURL], delegate: TrackDropDelegate(
            lane: lane,
            isLocked: trackStates[lane]?.locked == true,
            onHover: { location in
                updateDropPreview(lane: lane, x: location.x)
            },
            onExit: {
                if dropLane == lane {
                    dropLane = nil
                    dropGhosts = []
                }
            },
            onDropMedia: { drag, location in
                let time = snappedDropTime(location.x)
                dropLane = nil
                dropGhosts = []
                MediaDragSession.shared.activeClip = nil
                MediaDragSession.shared.activeProject = nil
                timelineFocused = true
                return dropMedia(drag, lane, time)
            },
            onDropFiles: { urls, location in
                let time = snappedDropTime(location.x)
                dropLane = nil
                dropGhosts = []
                timelineFocused = true
                return dropFiles(urls, lane, time)
            }
        ))
        .overlay {
            if trackStates[lane]?.locked == true {
                Rectangle().fill(Color.black.opacity(0.35)).allowsHitTesting(false)
            } else if dropLane == lane && dropGhosts.isEmpty {
                Rectangle().strokeBorder(StudioPalette.accent, lineWidth: 2).allowsHitTesting(false)
            }
        }
    }

    private func updateDropPreview(lane: Int, x: CGFloat) {
        guard trackStates[lane]?.locked != true else {
            dropLane = nil
            dropGhosts = []
            return
        }
        dropLane = lane
        let time = snappedDropTime(x)
        if let active = MediaDragSession.shared.activeClip {
            let targetLane = (lane > 0) == (active.track > 0) ? lane : active.track
            guard trackStates[targetLane]?.locked != true else {
                dropGhosts = []
                return
            }
            var ghost = active
            ghost.id = UUID()
            ghost.lane = targetLane
            ghost.position = time
            dropGhosts = TimelineEditing.sourceParts(ghost, on: clips, locked: Set(trackStates.filter { $0.value.locked }.keys),
                                                     split: autoSplitVideoAudio)
        } else {
            let placeholderURL = URL(fileURLWithPath: "/tmp/incoming.mov")
            var videoGhost = Clip(url: placeholderURL, duration: 5, start: 0, end: 5, position: time, lane: lane, hasAudio: lane > 0)
            videoGhost.title = "拖入素材"
            dropGhosts = TimelineEditing.sourceParts(videoGhost, on: clips, locked: Set(trackStates.filter { $0.value.locked }.keys),
                                                     split: autoSplitVideoAudio)
        }
    }

    private func snappedDropTime(_ x: CGFloat) -> Double {
        let rawTime = max(0, Double(x) / pointsPerSecond)
        let edge = editPoints.min { abs($0 - rawTime) < abs($1 - rawTime) }
        let snapped = snap && edge.map { abs($0 - rawTime) <= min(0.35, 8 / pointsPerSecond) } == true
        let fpsD = Double(safeFPS)
        return snapped ? (edge ?? rawTime) : (rawTime * fpsD).rounded() / fpsD
    }

    private func clipCell(_ clip: Clip) -> some View {
        let width = max(12, clip.length * pointsPerSecond)
        let isSelected = activeClipSelection.contains(clip.id)
        let start = clip.position ?? 0
        let fpsD = Double(safeFPS)
        let showClipWave = showWaveforms && width >= 30 && (clip.track < 0 || (clip.volume ?? 1) > 0.001)
        return ZStack(alignment: .leading) {
            if blade {
                TimelineClipLabel(clip: clip, thumbnails: showThumbnails && width >= 54 && rowHeight >= 40,
                                  waveforms: showClipWave)
                    .equatable()
                    .frame(width: width, height: rowHeight - 4)
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture().onEnded { tap in
                        timelineFocused = true
                        guard trackStates[clip.track]?.locked != true else { return }
                        let time = ((start + tap.location.x / pointsPerSecond) * fpsD).rounded() / fpsD
                        splitAt(clip.id, time)
                    })
            } else {
                Button {
                    timelineFocused = true
                    selectedTransitionClipID = nil
                    select(clip.id, NSEvent.modifierFlags.contains(.command))
                } label: {
                    TimelineClipLabel(clip: clip, thumbnails: showThumbnails && width >= 54 && rowHeight >= 40,
                                      waveforms: showClipWave)
                        .equatable()
                        .frame(width: width, height: rowHeight - 4)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(drag(clip, kind: .move))
            }
            if !blade && isSelected && width >= 26 && trackStates[clip.track]?.locked != true {
                HStack(spacing: 0) {
                    trimHandle(clip, kind: .head)
                    Spacer(minLength: 0)
                    trimHandle(clip, kind: .tail)
                }.frame(width: width)
            }
        }
        .contextMenu {
            effectRemovalMenu(for: clip)
            Button("在播放头切分（⌘B / ⌘K）") { splitAt(clip.id, currentTime()) }
                .disabled(trackStates[clip.track]?.locked == true)
            Button("语音转写并生成字幕", systemImage: "waveform.badge.mic") { transcribeClip(clip) }
            if clip.canDetachAudio {
                Button("分离音频到音频轨（⌃⇧S）", systemImage: "rectangle.split.1x2") { detachAudio(clip) }
            }
            if clip.linkGroupID != nil {
                Button("取消音视频链接（⌘⌥L）", systemImage: "link.badge.plus") { unlinkClip(clip) }
            } else if selection.count > 1 && selection.contains(clip.id) {
                Button("链接选中片段（⌘⌥L）", systemImage: "link") { command(.toggleLink) }
            }
            Button(clip.isDisabled ? "启用片段（D）" : "禁用片段（D）",
                   systemImage: clip.isDisabled ? "eye" : "eye.slash") { run(.toggleEnabled, on: clip) }
            Divider()
            Button("打开属性检视器（⌘I）") { run(.properties, on: clip) }
            if clip.track > 0 {
                Button(expandedKeyframeClips.contains(clip.id) ? "收起关键帧托盘" : "展开关键帧托盘",
                       systemImage: "diamond") {
                    if expandedKeyframeClips.contains(clip.id) {
                        expandedKeyframeClips.remove(clip.id)
                    } else {
                        expandedKeyframeClips.insert(clip.id)
                    }
                }
                Button("在播放头添加关键帧", systemImage: "plus.diamond") {
                    addKeyframeAtPlayhead(for: clip)
                }
                .disabled(trackStates[clip.track]?.locked == true)
            }
            Button("复制（⌘C）") { run(.copy, on: clip) }
            Button("剪切（⌘X）") { run(.cut, on: clip) }
            Button("粘贴属性与效果（⌘⌥V）") { run(.pasteEffects, on: clip) }
            Button("复制到轨道末尾（⌘D）") { run(.duplicate, on: clip) }
            Button("设为入出点区间（X）") { run(.setZoneFromSelection, on: clip) }
            Divider()
            Button("删除并留空（⌫）", role: .destructive) { run(.delete, on: clip) }
            Button(rippleAllTracks ? "全轨联动波纹删除（⇧⌫）" : "本轨波纹删除（⇧⌫）") {
                if !selection.contains(clip.id) { select(clip.id, false) }
                command(.rippleDelete)
            }.disabled(trackStates[clip.track]?.locked == true)
        }
        .overlay {
            if clip.isDisabled {
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color.black.opacity(0.42))
                    .overlay(alignment: .topTrailing) {
                        Label("已禁用", systemImage: "eye.slash.fill")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Color.black.opacity(0.65), in: Capsule())
                            .padding(3)
                    }
                    .allowsHitTesting(false)
            }
        }
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 5).strokeBorder(.white, lineWidth: 2).allowsHitTesting(false)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if clip.track > 0,
               ((clip.keyframes?.isEmpty == false) || expandedKeyframeClips.contains(clip.id)) {
                keyframeTrayOverlay(for: clip, width: width)
            }
        }
        .opacity(preview?.id == clip.id ? 0.4 : (clip.isDisabled ? 0.6 : 1))
        .offset(x: start * pointsPerSecond)
        .help("\(clip.name) · 起点 \(timecode(start)) · 时长 \(timecode(clip.length))")
    }

    @ViewBuilder
    private func effectRemovalMenu(for clip: Clip) -> some View {
        let active = Clip.visualEffects.filter { (clip[keyPath: $0.key] ?? 0) > 0 }
        if clip.track > 0 && !active.isEmpty {
            Menu("移除视频特效") {
                ForEach(active, id: \.name) { effect in
                    Button(effect.name) {
                        var updated = clip
                        updated[keyPath: effect.key] = nil
                        commit(updated)
                    }
                }
                Divider()
                Button("移除全部视频特效") {
                    var updated = clip
                    updated.clearVisualEffects()
                    commit(updated)
                }
            }.disabled(trackStates[clip.track]?.locked == true)
        }
        if clip.audioEffects != nil || clip.processedAudioURL != nil {
            Button("移除音频效果") {
                var updated = clip
                updated.audioEffects = nil
                updated.processedAudioURL = nil
                commit(updated)
            }.disabled(trackStates[clip.track]?.locked == true)
        }
    }

    private func transitionSeamBlock(for clip: Clip) -> some View {
        let tr = clip.transitionIn ?? .crossDissolve
        let trDur = clip.transitionDuration ?? 0.5
        let w = max(24, min(64, trDur * pointsPerSecond))
        let startX = (clip.position ?? 0) * pointsPerSecond
        let isSelected = selectedTransitionClipID == clip.id
        return HStack(spacing: 3) {
            Image(systemName: "rectangle.on.rectangle.angled")
                .font(.system(size: 9, weight: .bold))
            if w >= 46 {
                Text(tr.label)
                    .font(.system(size: 8.5, weight: .semibold))
                    .lineLimit(1)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 4)
        .frame(width: w, height: min(24, rowHeight - 18))
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isSelected ? StudioPalette.accent : Color.purple.opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .strokeBorder(isSelected ? Color.white : Color.white.opacity(0.45), lineWidth: isSelected ? 1.5 : 0.8)
        )
        .shadow(color: .black.opacity(0.4), radius: 3, y: 1)
        .offset(x: max(0, startX - w / 2))
        .onTapGesture {
            timelineFocused = true
            selectedGap = nil
            selectedTransitionClipID = clip.id
            select(clip.id, false)
            command(.properties)
        }
        .contextMenu {
            Button("编辑转场属性", systemImage: "slider.horizontal.3") {
                selectedTransitionClipID = clip.id
                select(clip.id, false)
                command(.properties)
            }
            Button("移除转场（⌫）", role: .destructive) {
                if selectedTransitionClipID == clip.id { selectedTransitionClipID = nil }
                command(.removeTransition(clip.id))
            }
        }
        .help("转场：\(tr.label)（\(String(format: "%.2fs", trDur))）· 点击编辑，按 ⌫ 移除")
    }

    private func addKeyframeAtPlayhead(for clip: Clip) {
        let start = clip.position ?? 0
        let rel = max(0, min(clip.length, currentTime() - start))
        var edited = clip
        var kfs = edited.keyframes ?? []
        let kf = ClipKeyframe(
            time: (rel * Double(safeFPS)).rounded() / Double(safeFPS),
            opacity: clip.opacity ?? 1,
            zoom: clip.zoom ?? 1,
            offsetX: clip.offsetX ?? 0,
            offsetY: clip.offsetY ?? 0,
            rotation: clip.rotation ?? 0,
            easing: .easeInOut
        )
        kfs.removeAll { abs($0.time - kf.time) < 0.04 }
        kfs.append(kf)
        kfs.sort { $0.time < $1.time }
        edited.keyframes = kfs
        expandedKeyframeClips.insert(clip.id)
        updateClip(edited)
    }

    private func keyframeTrayOverlay(for clip: Clip, width: CGFloat) -> some View {
        let kfs = (clip.keyframes ?? []).sorted { $0.time < $1.time }
        let start = clip.position ?? 0
        return ZStack(alignment: .leading) {
            Rectangle()
                .fill(Color.black.opacity(0.52))
                .frame(width: width, height: 14)
            Rectangle()
                .fill(Color.orange.opacity(0.35))
                .frame(width: width, height: 1)
            ForEach(kfs) { kf in
                let displayTime = (draggingKeyframe?.clipID == clip.id && draggingKeyframe?.kfID == kf.id)
                    ? (draggingKeyframe?.time ?? kf.time) : kf.time
                let x = max(4, min(width - 4, displayTime * pointsPerSecond))
                Rectangle()
                    .fill(Color.orange)
                    .overlay(Rectangle().strokeBorder(Color.white, lineWidth: 0.8))
                    .frame(width: 7, height: 7)
                    .rotationEffect(.degrees(45))
                    .offset(x: x - 3.5)
                    .onTapGesture {
                        seek(start + kf.time)
                    }
                    .gesture(
                        DragGesture(minimumDistance: 2)
                            .onChanged { value in
                                guard trackStates[clip.track]?.locked != true else { return }
                                let nextT = max(0, min(clip.length, kf.time + value.translation.width / max(1, pointsPerSecond)))
                                draggingKeyframe = (clip.id, kf.id, nextT)
                            }
                            .onEnded { value in
                                defer { draggingKeyframe = nil }
                                guard trackStates[clip.track]?.locked != true else { return }
                                let nextT = max(0, min(clip.length, kf.time + value.translation.width / max(1, pointsPerSecond)))
                                var edited = clip
                                var list = edited.keyframes ?? []
                                if let idx = list.firstIndex(where: { $0.id == kf.id }) {
                                    list[idx].time = (nextT * Double(safeFPS)).rounded() / Double(safeFPS)
                                    list.sort { $0.time < $1.time }
                                    edited.keyframes = list
                                    updateClip(edited)
                                }
                            }
                    )
                    .contextMenu {
                        Menu("缓动曲线（当前：\((kf.easing ?? .easeInOut).label)）") {
                            ForEach(KeyframeEasing.allCases) { ease in
                                Button(ease.label) {
                                    var edited = clip
                                    var list = edited.keyframes ?? []
                                    if let idx = list.firstIndex(where: { $0.id == kf.id }) {
                                        list[idx].easing = ease
                                        edited.keyframes = list
                                        updateClip(edited)
                                    }
                                }
                            }
                        }
                        Button("跳转到此关键帧") { seek(start + kf.time) }
                        Divider()
                        Button("删除此关键帧", role: .destructive) {
                            var edited = clip
                            var list = edited.keyframes ?? []
                            list.removeAll { $0.id == kf.id }
                            edited.keyframes = list.isEmpty ? nil : list
                            updateClip(edited)
                        }
                    }
                    .help("关键帧 \(String(format: "%.2fs", kf.time)) · \((kf.easing ?? .easeInOut).label) · 拖动调整时间，右键切换缓动")
            }
        }
        .frame(width: width, height: 14, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 3))
    }

    private func trimHandle(_ clip: Clip, kind: TimelineDragKind) -> some View {
        Color.white.opacity(0.92)
            .overlay { Capsule().fill(.black.opacity(0.75)).frame(width: 2, height: 14) }
            .frame(width: 8, height: rowHeight - 6)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .contentShape(Rectangle())
            .highPriorityGesture(drag(clip, kind: kind))
    }

    private func run(_ action: TimelineCommand, on clip: Clip) {
        if !selection.contains(clip.id) { select(clip.id, false) }
        command(action)
    }

    private func drag(_ clip: Clip, kind: TimelineDragKind) -> some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .named(dragSpace))
            .onChanged { value in
                guard trackStates[clip.track]?.locked != true else { return }
                timelineFocused = true
                if !selection.contains(clip.id) { select(clip.id, false) }
                let effectiveKind: TimelineDragKind = (kind == .move && trimMode == .slip) ? .slip : kind
                preview = edited(clip, kind: effectiveKind, translation: value.translation)
            }
            .onEnded { value in
                guard trackStates[clip.track]?.locked != true else { return }
                let effectiveKind: TimelineDragKind = (kind == .move && trimMode == .slip) ? .slip : kind
                let updated = edited(clip, kind: effectiveKind, translation: value.translation)
                preview = nil
                guard updated != clip else { return }
                if trimMode == .roll && (kind == .head || kind == .tail) {
                    let seamDelta: Double
                    if kind == .head {
                        seamDelta = (updated.position ?? 0) - (clip.position ?? 0)
                        if let prev = clips.first(where: {
                            $0.track == clip.track && $0.id != clip.id &&
                            abs((($0.position ?? 0) + $0.length) - (clip.position ?? 0)) < 0.08
                        }) {
                            let rolledPrev = TimelineDrag.edit(prev, kind: .tail, delta: seamDelta, lane: prev.track, snapPoints: [], snapDistance: 0, fps: safeFPS)
                            if rolledPrev != prev { commit(rolledPrev) }
                        }
                    } else {
                        let oldEnd = (clip.position ?? 0) + clip.length
                        let newEnd = (updated.position ?? 0) + updated.length
                        seamDelta = newEnd - oldEnd
                        if let nextClip = clips.first(where: {
                            $0.track == clip.track && $0.id != clip.id &&
                            abs(($0.position ?? 0) - oldEnd) < 0.08
                        }) {
                            let rolledNext = TimelineDrag.edit(nextClip, kind: .head, delta: seamDelta, lane: nextClip.track, snapPoints: [], snapDistance: 0, fps: safeFPS)
                            if rolledNext != nextClip { commit(rolledNext) }
                        }
                    }
                }
                commit(updated)
            }
    }

    private func edited(_ clip: Clip, kind: TimelineDragKind, translation: CGSize) -> Clip {
        let sameKind = lanes.filter { ($0 > 0) == (clip.track > 0) }
        let current = sameKind.firstIndex(of: clip.track) ?? 0
        let shifted = min(sameKind.count - 1, max(0, current + Int((translation.height / (rowHeight + 4)).rounded())))
        let candidate = kind == .move ? sameKind[shifted] : clip.track
        let lane = trackStates[candidate]?.locked == true ? clip.track : candidate
        let otherEdges = clips.filter { $0.id != clip.id }.flatMap { item -> [Double] in
            let start = item.position ?? 0
            return [start, start + item.length]
        }
        let captionEdges = captions.flatMap { [$0.start, $0.end] }
        let snapTargets = snap ? [0, currentTime()] + otherEdges + captionEdges + markers.map(\.time) : []
        return TimelineDrag.edit(clip, kind: kind, delta: translation.width / pointsPerSecond, lane: lane,
                                 snapPoints: snapTargets, snapDistance: min(0.35, 8 / pointsPerSecond),
                                 fps: safeFPS)
    }

    // MARK: - Marquee Selection & Zone Overlay

    private var marqueeDragGesture: some Gesture {
        DragGesture(minimumDistance: 5, coordinateSpace: .named(dragSpace))
            .onChanged { value in
                guard !blade else { return }
                if marqueeSessionStart == nil {
                    timelineFocused = true
                    marqueeSessionStart = value.startLocation
                    let additive = NSEvent.modifierFlags.contains(.shift) || NSEvent.modifierFlags.contains(.command)
                    marqueeInitialSelection = additive ? selection : []
                    marqueeInitialCaptions = additive ? selectedCaptions : []
                }
                let start = marqueeSessionStart ?? value.startLocation
                let current = value.location
                let rect = CGRect(
                    x: min(start.x, current.x),
                    y: min(start.y, current.y),
                    width: abs(current.x - start.x),
                    height: abs(current.y - start.y)
                )
                let visibleRect = (rect.width >= 2 || rect.height >= 2) ? rect : nil
                marqueeBox.rect = visibleRect
                let result = computeMarqueeHits(in: visibleRect)
                if marqueePreviewClips != result.clips {
                    marqueePreviewClips = result.clips
                }
                if marqueePreviewCaptions != result.captions {
                    marqueePreviewCaptions = result.captions
                }
            }
            .onEnded { _ in
                let finalClips = marqueePreviewClips
                let finalCaptions = marqueePreviewCaptions
                marqueeBox.rect = nil
                marqueeSessionStart = nil
                marqueePreviewClips = nil
                marqueePreviewCaptions = nil
                marqueeInitialSelection = []
                marqueeInitialCaptions = []
                if let finalClips, let finalCaptions {
                    setSelection(finalClips, finalCaptions)
                }
            }
    }

    private func computeMarqueeHits(in rect: CGRect?) -> (clips: Set<Clip.ID>, captions: Set<Caption.ID>) {
        guard let rect else {
            return (marqueeInitialSelection, marqueeInitialCaptions)
        }
        let scale = max(0.0001, pointsPerSecond)
        let minTime = Double(rect.minX) / scale
        let maxTime = Double(rect.maxX) / scale

        var hitCaptions = marqueeInitialCaptions
        if rect.minY < captionHeight && rect.maxY > 0 {
            for caption in captions {
                if caption.end < minTime { continue }
                if caption.start > maxTime { break }
                let start = caption.start * scale
                let width = max(14, (caption.end - caption.start) * scale)
                let captionRect = CGRect(x: start, y: 3, width: width, height: captionHeight - 6)
                if rect.intersects(captionRect) {
                    hitCaptions.insert(caption.id)
                }
            }
        }

        var hitClips = marqueeInitialSelection
        for (idx, lane) in lanes.enumerated() {
            let laneTop = captionHeight + 4 + CGFloat(idx) * (rowHeight + 4)
            let laneBottom = laneTop + rowHeight
            if rect.maxY <= laneTop || rect.minY >= laneBottom { continue }
            for clip in clips where clip.track == lane {
                let startSec = clip.position ?? 0
                if startSec + clip.length < minTime || startSec > maxTime { continue }
                let start = startSec * scale
                let width = max(12, clip.length * scale)
                let clipRect = CGRect(x: start, y: laneTop + 2, width: width, height: rowHeight - 4)
                if rect.intersects(clipRect) {
                    hitClips.insert(clip.id)
                }
            }
        }
        return (hitClips, hitCaptions)
    }

    private var marqueeOverlay: some View {
        MarqueeSelectionBox(model: marqueeBox)
    }

    @ViewBuilder
    private var zoneOverlay: some View {
        if let zone, zone.end > zone.start {
            let x = zone.start * pointsPerSecond
            let w = max(2, (zone.end - zone.start) * pointsPerSecond)
            Rectangle()
                .fill(StudioPalette.accent.opacity(0.11))
                .overlay(alignment: .leading) { Rectangle().fill(StudioPalette.accent.opacity(0.7)).frame(width: 1.5) }
                .overlay(alignment: .trailing) { Rectangle().fill(StudioPalette.accent.opacity(0.7)).frame(width: 1.5) }
                .frame(width: w)
                .offset(x: x)
                .allowsHitTesting(false)
        }
    }

    // MARK: - Playhead, Grid & Ruler

    private var playhead: some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 24)) { _ in
            let time = currentTime()
            let x = time * pointsPerSecond
            if x.isFinite {
                Rectangle()
                    .fill(StudioPalette.accent)
                    .frame(width: 2)
                    .offset(x: x)
                    .onChange(of: time) { _, next in
                        if followPlayback && isPlaying() { reveal(next) }
                    }
            }
        }.allowsHitTesting(false).accessibilityHidden(true)
    }

    private var tickStep: Double {
        let steps: [Double] = [0.5, 1, 2, 5, 10, 30, 60, 120, 300, 900, 3600, 14_400, 43_200]
        return steps.first { $0 * pointsPerSecond >= 82 } ?? 43_200
    }

    private func ticks(width: Double, step: Double) -> StrideThrough<Double> {
        let start = floor(max(0, Double(horizontalOffset)) / pointsPerSecond / step) * step
        let end = (max(0, Double(horizontalOffset)) + max(1, width)) / pointsPerSecond + step
        return stride(from: start, through: end, by: step)
    }

    private var timelineRuler: some View {
        HStack(spacing: 0) {
            TimelineView(.periodic(from: .now, by: 1.0 / 20)) { _ in
                Text(timecode(currentTime()))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 10)
                    .frame(width: headerWidth, height: rulerHeight, alignment: .leading)
            }
            ruler
        }.background(StudioPalette.panel)
    }

    private var timeGrid: some View {
        Canvas { context, size in
            let lines = Path { path in
                for time in ticks(width: size.width, step: tickStep) {
                    let x = time * pointsPerSecond - Double(horizontalOffset)
                    guard x >= -1, x <= size.width + 1 else { continue }
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
            }
            context.stroke(lines, with: .color(.white.opacity(0.05)))
        }.allowsHitTesting(false).accessibilityHidden(true)
    }

    private var ruler: some View {
        Canvas { context, size in
            let step = tickStep
            let subdivisions = Path { path in
                for time in ticks(width: size.width, step: step / 5) {
                    let x = time * pointsPerSecond - Double(horizontalOffset)
                    path.move(to: CGPoint(x: x, y: size.height - 5))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
            }
            context.stroke(subdivisions, with: .color(.secondary.opacity(0.26)))
            for time in ticks(width: size.width, step: step) {
                let x = time * pointsPerSecond - Double(horizontalOffset)
                let tick = Path { path in
                    path.move(to: CGPoint(x: x, y: 18))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                context.stroke(tick, with: .color(.secondary.opacity(0.6)))
                let label = Text(timecode(time, frames: step < 1)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                context.draw(label, at: CGPoint(x: x + 4, y: 9), anchor: .leading)
            }
            if let zone, zone.end > zone.start {
                let zx0 = zone.start * pointsPerSecond - Double(horizontalOffset)
                let zx1 = zone.end * pointsPerSecond - Double(horizontalOffset)
                let clamped0 = max(0, zx0)
                let clamped1 = min(size.width, zx1)
                if clamped1 > clamped0 {
                    context.fill(
                        Path(CGRect(x: clamped0, y: 0, width: clamped1 - clamped0, height: size.height)),
                        with: .color(StudioPalette.accent.opacity(0.22))
                    )
                    context.fill(
                        Path(CGRect(x: clamped0, y: size.height - 3, width: clamped1 - clamped0, height: 3)),
                        with: .color(StudioPalette.accent)
                    )
                }
            }
            for item in markers {
                let x = item.time * pointsPerSecond - Double(horizontalOffset)
                guard x >= -20, x <= size.width + 20 else { continue }
                let pin = Path { path in
                    path.move(to: CGPoint(x: x, y: 4))
                    path.addLine(to: CGPoint(x: x + 8, y: 8))
                    path.addLine(to: CGPoint(x: x, y: 12))
                    path.closeSubpath()
                    path.move(to: CGPoint(x: x, y: 4))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                context.fill(pin, with: .color(.orange))
                context.stroke(pin, with: .color(.orange), lineWidth: 1.2)
            }
        }
        .overlay(alignment: .topLeading) {
            ForEach(markers) { item in
                let x = item.time * pointsPerSecond - Double(horizontalOffset)
                if x >= -10 && x <= Double(trackViewportWidth) {
                    Button { seek(item.time) } label: {
                        Color.clear.frame(width: 14, height: rulerHeight)
                    }
                    .buttonStyle(.plain)
                    .offset(x: x - 5)
                    .help("标记：\(item.title)（\(timecode(item.time))）")
                    .contextMenu {
                        Button("跳到此标记") { seek(item.time) }
                        Button("删除标记", role: .destructive) { deleteMarker(item.id) }
                    }
                }
            }
        }
        .overlay(alignment: .bottomLeading) {
            TimelineView(.periodic(from: .now, by: 1.0 / 24)) { _ in
                let x = currentTime() * pointsPerSecond - Double(horizontalOffset)
                if x.isFinite {
                    VStack(spacing: 0) {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(StudioPalette.accent)
                    }
                    .offset(x: x - 4, y: -1)
                }
            }.allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(height: rulerHeight).clipped()
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0).onChanged { event in
            timelineFocused = true
            seek(min(max(0, (Double(event.location.x) + Double(horizontalOffset)) / pointsPerSecond), max(duration, 0)))
        })
    }

    private func addLane(video: Bool) {
        let next = video ? (lanes.filter { $0 > 0 }.max() ?? 0) + 1
                         : (lanes.filter { $0 < 0 }.min() ?? 0) - 1
        if (-32...32).contains(next) { addTrack(next) }
    }

    private func timecode(_ time: Double, frames: Bool = true) -> String {
        let f = safeFPS
        let count = time.isFinite && time > 0 ? Int((min(time, 172_800) * Double(f)).rounded(.down)) : 0
        let seconds = count / f
        let clock = String(format: "%02d:%02d", seconds / 60, seconds % 60)
        return frames ? clock + String(format: ".%02d", count % f) : clock
    }
}

// MARK: - Dual-Handle Zoom Scrollbar

private struct TimelineZoomBar: View {
    let totalDuration: Double
    let visibleWidth: Double
    let pointsPerSecond: Double
    let horizontalOffset: Double
    let onScroll: (Double) -> Void
    let onZoomAndScroll: (Double, Double) -> Void
    let onDoubleClick: () -> Void

    @State private var dragStartRatio: (start: Double, end: Double)?
    @State private var activeRatio: (start: Double, end: Double)?

    private var safeTotal: Double { max(1.0, totalDuration) }
    private var visibleDuration: Double { max(0.2, visibleWidth / max(0.02, pointsPerSecond)) }
    private var computedStart: Double {
        let raw = (horizontalOffset / max(0.02, pointsPerSecond)) / safeTotal
        return min(0.95, max(0, raw))
    }
    private var computedEnd: Double {
        let raw = ((horizontalOffset / max(0.02, pointsPerSecond)) + visibleDuration) / safeTotal
        return min(1.0, max(computedStart + 0.04, raw))
    }
    private var startRatio: Double { activeRatio?.start ?? computedStart }
    private var endRatio: Double { activeRatio?.end ?? computedEnd }

    var body: some View {
        GeometryReader { geo in
            let w = max(60, Double(geo.size.width) - 16)
            let x0 = 8 + startRatio * w
            let x1 = 8 + endRatio * w
            let barW = max(24, x1 - x0)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.06))
                    .frame(height: 8)
                    .padding(.horizontal, 8)

                Capsule()
                    .fill(Color.white.opacity(0.26))
                    .frame(width: barW, height: 8)
                    .offset(x: x0)
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { value in
                                let base = dragStartRatio ?? (computedStart, computedEnd)
                                if dragStartRatio == nil { dragStartRatio = base }
                                let span = base.end - base.start
                                let deltaRatio = Double(value.translation.width) / w
                                let nextStart = min(max(0, base.start + deltaRatio), max(0, 1.0 - span))
                                activeRatio = (nextStart, nextStart + span)
                                onScroll(nextStart * safeTotal * pointsPerSecond)
                            }
                            .onEnded { _ in
                                dragStartRatio = nil
                                activeRatio = nil
                            }
                    )

                zoomHandle
                    .offset(x: x0 - 6)
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { value in
                                let base = dragStartRatio ?? (computedStart, computedEnd)
                                if dragStartRatio == nil { dragStartRatio = base }
                                let deltaRatio = Double(value.translation.width) / w
                                let newStart = min(base.end - 0.02, max(0, base.start + deltaRatio))
                                activeRatio = (newStart, base.end)
                                let newVisibleDur = max(0.2, (base.end - newStart) * safeTotal)
                                let newScale = min(260, max(0.02, visibleWidth / newVisibleDur))
                                onZoomAndScroll(newScale, newStart * safeTotal * newScale)
                            }
                            .onEnded { _ in
                                dragStartRatio = nil
                                activeRatio = nil
                            }
                    )

                zoomHandle
                    .offset(x: x0 + barW - 6)
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { value in
                                let base = dragStartRatio ?? (computedStart, computedEnd)
                                if dragStartRatio == nil { dragStartRatio = base }
                                let deltaRatio = Double(value.translation.width) / w
                                let newEnd = max(base.start + 0.02, min(1.0, base.end + deltaRatio))
                                activeRatio = (base.start, newEnd)
                                let newVisibleDur = max(0.2, (newEnd - base.start) * safeTotal)
                                let newScale = min(260, max(0.02, visibleWidth / newVisibleDur))
                                onZoomAndScroll(newScale, base.start * safeTotal * newScale)
                            }
                            .onEnded { _ in
                                dragStartRatio = nil
                                activeRatio = nil
                            }
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { onDoubleClick() }
        }
    }

    private var zoomHandle: some View {
        Circle()
            .fill(StudioPalette.panel)
            .overlay(Circle().strokeBorder(Color.white.opacity(0.75), lineWidth: 1.5))
            .frame(width: 12, height: 12)
            .contentShape(Circle().inset(by: -4))
    }
}

// MARK: - Clean Clip Block

struct TimelineClipLabel: View, Equatable {
    var clip: Clip
    var thumbnails: Bool
    var waveforms = false
    @State private var thumbnail: CGImage?
    @State private var peaks: [Float] = []

    static func == (lhs: TimelineClipLabel, rhs: TimelineClipLabel) -> Bool {
        lhs.clip == rhs.clip && lhs.thumbnails == rhs.thumbnails && lhs.waveforms == rhs.waveforms
    }

    private var thumbnailKey: String? {
        thumbnails && clip.track > 0 ? clip.url.path + "|" + String(clip.start) : nil
    }

    private var waveformKey: AudioWaveform.Key? {
        waveforms ? AudioWaveform.Key(url: clip.url, start: clip.start, end: clip.end) : nil
    }

    var body: some View {
        GeometryReader { geometry in
            let video = clip.track > 0
            let accent = video ? StudioPalette.videoTrack : StudioPalette.audioTrack
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 5)
                    .fill(video ? accent.opacity(0.30) : accent.opacity(0.24))
                if video, let thumbnail, thumbnailKey != nil {
                    let thumbW = min(geometry.size.width * 0.45, max(28, geometry.size.height * 1.25))
                    Image(decorative: thumbnail, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .frame(width: thumbW, height: geometry.size.height)
                        .clipped()
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(Color.black.opacity(0.35)).frame(width: 1)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
                if !peaks.isEmpty && waveformKey != nil {
                    Canvas { context, size in
                        let width = size.width / Double(peaks.count)
                        let baseHeight = video ? size.height * 0.36 : size.height * 0.72
                        let mid = video ? size.height - baseHeight / 2 - 2 : size.height / 2 - 4
                        let waveform = Path { path in
                            for (index, peak) in peaks.enumerated() {
                                let x = Double(index) * width + width / 2
                                let amplitude = Double(peak) * (baseHeight / 2)
                                path.move(to: CGPoint(x: x, y: mid - amplitude))
                                path.addLine(to: CGPoint(x: x, y: mid + amplitude))
                            }
                        }
                        context.stroke(
                            waveform,
                            with: .color(video ? .white.opacity(0.55) : StudioPalette.audioTrack),
                            lineWidth: max(0.6, min(2, width * 0.8))
                        )
                    }
                    .padding(.horizontal, 3)
                    .allowsHitTesting(false)
                }
                if geometry.size.width >= 90 && !clip.activeBadges.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(clip.activeBadges.prefix(2), id: \.self) { badge in
                            Text(badge)
                                .font(.system(size: 9, weight: .semibold))
                                .padding(.horizontal, 5).padding(.vertical, 1.5)
                                .background(Color.purple.opacity(0.85), in: RoundedRectangle(cornerRadius: 3))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }

                HStack(spacing: 4) {
                    Image(systemName: video ? "film" : "waveform").font(.system(size: 9))
                    if clip.linkGroupID != nil {
                        Image(systemName: "link").font(.system(size: 8)).foregroundStyle(.white.opacity(0.75))
                    }
                    Text(clip.name).lineLimit(1)
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 6).padding(.vertical, 2.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.black.opacity(0.52))
            }
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(accent.opacity(0.45), lineWidth: 1))
        }
        .task(id: thumbnailKey) {
            thumbnail = nil
            guard thumbnailKey != nil else { return }
            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: clip.url))
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = CGSize(width: 220, height: 140)
            let time = CMTime(seconds: min(clip.end - clip.length / 4, clip.start + 0.15), preferredTimescale: 600)
            if let result = try? await generator.image(at: time), !Task.isCancelled { thumbnail = result.image }
        }
        .task(id: waveformKey) {
            peaks = []
            guard let waveformKey else { return }
            let sampled = await AudioWaveform.shared.peaks(for: waveformKey)
            if !Task.isCancelled { peaks = sampled }
        }
    }
}

private struct TrackDropDelegate: DropDelegate {
    let lane: Int
    let isLocked: Bool
    let onHover: (CGPoint) -> Void
    let onExit: () -> Void
    let onDropMedia: (MediaDrag, CGPoint) -> Bool
    let onDropFiles: ([URL], CGPoint) -> Bool

    func validateDrop(info: DropInfo) -> Bool {
        !isLocked && (info.hasItemsConforming(to: [MediaDrag.utType]) || info.hasItemsConforming(to: [.fileURL]))
    }

    func dropEntered(info: DropInfo) {
        if !isLocked { onHover(info.location) }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        guard !isLocked else { return DropProposal(operation: .forbidden) }
        onHover(info.location)
        return DropProposal(operation: .copy)
    }

    func dropExited(info: DropInfo) {
        onExit()
    }

    func performDrop(info: DropInfo) -> Bool {
        guard !isLocked else { return false }
        let location = info.location
        if let mediaProvider = info.itemProviders(for: [MediaDrag.utType]).first {
            // Fast synchronous path if MediaDragSession has the exact drag payload
            if let project = MediaDragSession.shared.activeProject,
               let active = MediaDragSession.shared.activeClip {
                return onDropMedia(MediaDrag(project: project, source: active.id), location)
            }
            mediaProvider.loadDataRepresentation(forTypeIdentifier: MediaDrag.utType.identifier) { data, _ in
                guard let data, let drag = try? JSONDecoder().decode(MediaDrag.self, from: data) else { return }
                Task { @MainActor in _ = onDropMedia(drag, location) }
            }
            return true
        }
        let fileProviders = info.itemProviders(for: [.fileURL])
        guard !fileProviders.isEmpty else { return false }
        let group = DispatchGroup()
        final class URLBox: @unchecked Sendable {
            let lock = NSLock()
            var urls: [URL] = []
        }
        let box = URLBox()
        for provider in fileProviders {
            group.enter()
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                defer { group.leave() }
                if let data = item as? Data, let url = URL(dataRepresentation: data, relativeTo: nil) {
                    box.lock.lock(); box.urls.append(url); box.lock.unlock()
                } else if let url = item as? URL {
                    box.lock.lock(); box.urls.append(url); box.lock.unlock()
                }
            }
        }
        group.notify(queue: .main) {
            if !box.urls.isEmpty { _ = onDropFiles(box.urls, location) }
        }
        return true
    }
}
