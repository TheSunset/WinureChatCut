import AVFoundation
import SwiftUI

struct TrackStrip: View {
    var clips: [Clip]
    var selection: Set<Clip.ID>
    var captions: [Caption]
    var selectedCaption: Caption.ID?
    @Binding var captionsVisible: Bool
    var fps: Int = 30
    var markers: [TimelineMarker] = []
    var addMarker: () -> Void = {}
    var deleteMarker: (TimelineMarker.ID) -> Void = { _ in }
    @Binding var rippleAllTracks: Bool
    var playbackRate: Double = 1.0
    var setPlaybackRate: (Double) -> Void = { _ in }
    var isRecordingVoiceover: Bool = false
    var toggleVoiceover: () -> Void = {}
    var selectCaption: (Caption.ID) -> Void
    var saveCaption: (Caption) -> Void
    var deleteCaption: (Caption.ID) -> Void
    var addCaption: () -> Void
    var select: (Clip.ID, Bool) -> Void
    var commit: (Clip) -> Void
    var currentTime: () -> Double
    var isPlaying: () -> Bool
    var seek: (Double) -> Void
    var togglePlayback: () -> Void
    var split: () -> Void
    var splitAt: (Clip.ID, Double) -> Void
    var transcribeClip: (Clip) -> Void = { _ in }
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
    @State private var blade = false
    @State private var dropLane: Int?
    @FocusState private var timelineFocused: Bool
    @State private var preview: Clip?
    @State private var horizontalPosition = ScrollPosition(x: 0)
    @State private var horizontalOffset: CGFloat = 0
    @State private var keyMonitor: Any?
    @State private var showShortcuts = false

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
    private var editPoints: [Double] {
        Set([0] + clips.flatMap { clip in
            let start = clip.position ?? 0
            return [start, start + clip.length]
        } + captions.flatMap { [$0.start, $0.end] } + markers.map(\.time)).sorted()
    }
    private var contentWidth: Double {
        let previewEnd = max(preview.map { ($0.position ?? 0) + $0.length } ?? 0, captionDrag?.end ?? 0)
        return max(viewportWidth - headerWidth, max(duration, previewEnd) * pointsPerSecond + 48)
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider().overlay(StudioPalette.border)
            timelineRuler
            Divider().overlay(StudioPalette.border)
            timelineRows
        }
        .background(StudioPalette.canvas)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { viewportWidth = $0 }
        .focusable()
        .focusEffectDisabled()
        .focused($timelineFocused)
        .onKeyPress(phases: [.down, .repeat]) { handleKey($0) }
        .onAppear { installKeyMonitor() }
        .onDisappear { removeKeyMonitor() }
        .alert("重命名轨道", isPresented: Binding(get: { renamingTrack != nil }, set: { if !$0 { renamingTrack = nil } })) {
            TextField("轨道名称", text: $trackName)
            Button("保存") { if let lane = renamingTrack { setTrackName(lane, trackName) }; renamingTrack = nil }
                .disabled(trackName.count > 48)
            Button("取消", role: .cancel) {}
        }
    }

    private var toolbar: some View {
        HStack(spacing: 8) {
            Menu {
                Button("新增视频轨", systemImage: "film") { addLane(video: true) }
                Button("新增音频轨", systemImage: "waveform") { addLane(video: false) }
                Divider()
                Button("在播放头添加字幕", systemImage: "captions.bubble", action: addCaption)
                Button("在播放头添加标记（M）", systemImage: "flag", action: addMarker)
            } label: {
                Image(systemName: "plus")
            }
            .fixedSize()
            .help("新增轨道、字幕或标记")

            Divider().frame(height: 15)

            HStack(spacing: 3) {
                toolToggle(active: !blade, icon: "cursorarrow", help: "选择工具（V）") {
                    blade = false
                    timelineFocused = true
                }
                toolToggle(active: blade, icon: "scissors", help: "刀片切分工具（C）") {
                    blade = true
                    timelineFocused = true
                }
            }

            Button("在播放头切分（⌘B / ⌘K）", systemImage: "timeline.selection") { split() }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .disabled(clips.isEmpty)
                .help("在播放头切分片段（⌘B 或 ⌘K，未选中时自动切分播放头下方片段）")

            toolToggle(active: rippleAllTracks, icon: "arrow.left.to.line.compact",
                       help: rippleAllTracks ? "全轨联动波纹已开启（剪辑时同步前移其他轨道）" : "单轨波纹模式（点击切换为全轨联动波纹）") {
                rippleAllTracks.toggle()
            }

            toolToggle(active: snap, icon: "magnet", help: snap ? "磁吸对齐已开启（S）" : "磁吸对齐已关闭（S）") {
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
                Button("复制到末尾（⌘D）") { command(.duplicate) }.disabled(selection.isEmpty)
                Divider()
                Button("删除并留空（⌫）", role: .destructive) { command(.delete) }
                    .disabled(selection.isEmpty && selectedCaption == nil)
                Button(rippleAllTracks ? "全轨波纹删除（⇧⌫）" : "本轨波纹删除（⇧⌫）") { command(.rippleDelete) }
                    .disabled(selection.count != 1)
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
            .help("缩放时间线以适应窗口（⇧Z）")

            Slider(value: Binding(get: { log(pointsPerSecond) }, set: { zoom(to: exp($0)) }),
                   in: log(0.02)...log(260.0)) { Text("缩放") }
                .frame(width: 84)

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

    private var timelineRows: some View {
        ScrollView(.vertical) {
            HStack(alignment: .top, spacing: 0) {
                trackHeaders
                    .overlay(alignment: .trailing) { Divider().overlay(StudioPalette.border).allowsHitTesting(false) }
                ScrollView(.horizontal) {
                    VStack(spacing: 4) {
                        captionLane
                        ForEach(lanes, id: \.self) { lane in
                            track(lane)
                        }
                    }
                    .frame(width: contentWidth)
                    .background { timeGrid }
                    .coordinateSpace(name: dragSpace)
                    .overlay(alignment: .topLeading) { playhead }
                }
                .scrollPosition($horizontalPosition)
                .onScrollGeometryChange(for: CGFloat.self, of: { $0.contentOffset.x }) { _, offset in
                    horizontalOffset = offset
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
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
        let visibleWidth = max(1, viewportWidth - headerWidth)
        if x < horizontalOffset || x > horizontalOffset + visibleWidth - 12 {
            horizontalPosition.scrollTo(x: max(0, x - visibleWidth * 0.25))
        }
    }

    private func zoom(to scale: Double) {
        let anchor = currentTime() * pointsPerSecond - horizontalOffset
        let visibleWidth = max(1, viewportWidth - headerWidth)
        let visibleAnchor = anchor.isFinite && (0...visibleWidth).contains(anchor)
        let coordinate = visibleAnchor ? currentTime() : (horizontalOffset + visibleWidth / 2) / pointsPerSecond
        pointsPerSecond = scale
        horizontalPosition.scrollTo(x: max(0, coordinate * scale - (visibleAnchor ? anchor : visibleWidth / 2)))
    }

    private func fitToWindow() {
        guard duration > 0 else { return }
        let available = Double(viewportWidth - headerWidth) - 36
        pointsPerSecond = min(260, max(0.02, available / max(0.2, duration)))
        horizontalPosition.scrollTo(x: 0)
    }

    private func installKeyMonitor() {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard NSApp.modalWindow == nil,
                  let window = NSApp.keyWindow,
                  window.attachedSheet == nil else { return event }
            if let responder = window.firstResponder {
                if responder is NSTextView || responder is NSTextField { return event }
                let cls = String(describing: type(of: responder))
                if cls.contains("TextField") || cls.contains("TextEditor") || cls.contains("TextView") { return event }
            }
            if handleNSEvent(event) { return nil }
            return event
        }
    }

    private func removeKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }

    private func handleNSEvent(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection([.command, .shift, .option, .control])
        let chars = (event.charactersIgnoringModifiers ?? "").lowercased()
        let code = event.keyCode

        // Command shortcuts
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
            case "=", "+":
                zoom(to: min(260, pointsPerSecond * 1.35)); return true
            case "-":
                zoom(to: max(0.02, pointsPerSecond / 1.35)); return true
            default: return false
            }
        }

        // Delete / Backspace (51) or Forward Delete (117)
        if code == 51 || code == 117 {
            guard !selection.isEmpty || selectedCaption != nil else { return false }
            command(flags == .shift && selectedCaption == nil ? .rippleDelete : .delete)
            return true
        }

        // Arrow keys: Left (123), Right (124), Down (125), Up (126)
        if code == 123 || code == 124 {
            guard !flags.contains(.control) else { return false }
            let dir = code == 123 ? -1 : 1
            let step = dir * (flags.contains(.shift) ? 5 : 1)
            command(flags.contains(.option) ? .nudge(step) : .step(step))
            return true
        }
        if code == 126 && flags.isEmpty { jumpToEdit(forward: false); return true }
        if code == 125 && flags.isEmpty { jumpToEdit(forward: true); return true }

        // Home (115) / End (119)
        if code == 115 && flags.isEmpty { seek(0); reveal(0); return true }
        if code == 119 && flags.isEmpty { seek(duration); reveal(duration); return true }

        // Shift+Z: Fit timeline to window
        if flags == .shift && chars == "z" {
            fitToWindow()
            return true
        }

        guard flags.isEmpty else { return false }
        // Space (49)
        if code == 49 {
            guard !clips.isEmpty || !captions.isEmpty else { return false }
            togglePlayback()
            return true
        }
        // Escape (53)
        if code == 53 {
            blade = false
            command(.deselect)
            return true
        }
        switch chars {
        case "v": blade = false; return true
        case "c", "b": blade = true; return true
        case "s", "n": snap.toggle(); return true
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
                Text("剪辑快捷键速查").font(.headline)
            }
            Divider().overlay(StudioPalette.border)
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                shortcutRow("Space / K", "播放 / 暂停")
                shortcutRow("J / L", "回退 / 正常及倍速播放（1x–2x）")
                shortcutRow("⌫ / ⇧⌫", "删除选中片段或字幕 / 波纹删除")
                shortcutRow("⌘B / ⌘K", "在播放头切分片段")
                shortcutRow("Q / W", "波纹裁切播放头前 / 播放头后")
                shortcutRow("V / C", "选择工具 / 刀片切分工具")
                shortcutRow("S / M", "磁吸开关 / 添加时间线标记")
                shortcutRow("← / →", "逐帧步进（⇧ 5帧 · ⌥ 微移片段）")
                shortcutRow("↑ / ↓", "跳至上一 / 下一剪辑点")
                shortcutRow("⌘= / ⌘- / ⇧Z", "放大 / 缩小 / 缩放适合窗口")
                shortcutRow("⌘C / ⌘V / ⌘D / ⌘A", "复制 / 粘贴 / 复制副本 / 全选")
            }
        }
        .padding(14)
        .frame(width: 340)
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

    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        // Handled globally by NSEvent local monitor when not typing in text fields
        _ = press
        return .ignored
    }

    private var captionLane: some View {
        ZStack(alignment: .leading) {
            StudioPalette.captionTrack.opacity(0.04).contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    timelineFocused = true
                    command(.deselect)
                    seek(min(duration, max(0, tap.location.x / pointsPerSecond)))
                })
            ForEach(captions) { caption in captionCell(caption) }
        }
        .frame(width: contentWidth, height: captionHeight)
    }

    private func captionCell(_ caption: Caption) -> some View {
        let placed = captionDrag?.id == caption.id ? captionDrag ?? caption : caption
        let selected = selectedCaption == caption.id
        return Button {
            timelineFocused = true
            selectCaption(caption.id)
        } label: {
            Text(caption.text)
                .font(.caption.weight(.medium)).lineLimit(1)
                .padding(.horizontal, 6)
                .frame(width: max(14, (placed.end - placed.start) * pointsPerSecond),
                       height: captionHeight - 6, alignment: .leading)
                .background(StudioPalette.captionTrack.opacity(selected ? 0.34 : 0.22), in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(
                    selected ? StudioPalette.captionTrack : StudioPalette.captionTrack.opacity(0.42), lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(.plain)
        .offset(x: placed.start * pointsPerSecond)
        .help("\(timecode(caption.start))–\(timecode(caption.end)) · \(caption.text)")
        .contextMenu {
            Button("编辑字幕与样式") { selectCaption(caption.id) }
            Button("删除字幕", role: .destructive) { deleteCaption(caption.id) }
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
        return ZStack(alignment: .leading) {
            Rectangle().fill(baseColor.opacity(0.055))
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    timelineFocused = true
                    command(.deselect)
                    seek(min(duration, max(0, tap.location.x / pointsPerSecond)))
                })
            ForEach(clips.filter { $0.track == lane }) { clip in
                clipCell(clip)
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
        }
        .frame(width: contentWidth, height: rowHeight)
        .dropDestination(for: MediaDrag.self) { items, location in
            guard let first = items.first, trackStates[lane]?.locked != true else { return false }
            let time = snappedDropTime(location.x)
            timelineFocused = true
            return dropMedia(first, lane, time)
        } isTargeted: { targeted in
            if targeted { dropLane = lane }
            else if dropLane == lane { dropLane = nil }
        }
        .dropDestination(for: URL.self) { urls, location in
            guard !urls.isEmpty, trackStates[lane]?.locked != true else { return false }
            let time = snappedDropTime(location.x)
            timelineFocused = true
            return dropFiles(urls, lane, time)
        } isTargeted: { targeted in
            if targeted { dropLane = lane }
            else if dropLane == lane { dropLane = nil }
        }
        .overlay {
            if trackStates[lane]?.locked == true {
                Rectangle().fill(Color.black.opacity(0.35)).allowsHitTesting(false)
            } else if dropLane == lane {
                Rectangle().strokeBorder(StudioPalette.accent, lineWidth: 2).allowsHitTesting(false)
            }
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
        let isSelected = selection.contains(clip.id)
        let start = clip.position ?? 0
        let fpsD = Double(safeFPS)
        return ZStack(alignment: .leading) {
            if blade {
                TimelineClipLabel(clip: clip, thumbnails: showThumbnails && width >= 54 && rowHeight >= 40,
                                  waveforms: showWaveforms && width >= 34)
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
                    select(clip.id, NSEvent.modifierFlags.contains(.command))
                } label: {
                    TimelineClipLabel(clip: clip, thumbnails: showThumbnails && width >= 54 && rowHeight >= 40,
                                      waveforms: showWaveforms && width >= 34)
                        .frame(width: width, height: rowHeight - 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clip.name)
                .simultaneousGesture(drag(clip, kind: .move))
            }
            if !blade && isSelected && width >= 22 && trackStates[clip.track]?.locked != true {
                HStack {
                    trimHandle(clip, kind: .head)
                    Spacer(minLength: 0)
                    trimHandle(clip, kind: .tail)
                }.frame(width: width)
            }
        }
        .contextMenu {
            Button("在播放头切分（⌘K）") { splitAt(clip.id, currentTime()) }
                .disabled(trackStates[clip.track]?.locked == true)
            Button("语音转写并生成字幕", systemImage: "waveform.badge.mic") { transcribeClip(clip) }
            Button("打开属性检视器") { run(.properties, on: clip) }
            Button("复制") { run(.copy, on: clip) }
            Button("剪切") { run(.cut, on: clip) }
            Button("复制到轨道末尾") { run(.duplicate, on: clip) }
            Divider()
            Button("删除并留空", role: .destructive) { run(.delete, on: clip) }
            Button(rippleAllTracks ? "全轨联动波纹删除" : "本轨波纹删除") {
                select(clip.id, false)
                command(.rippleDelete)
            }.disabled(trackStates[clip.track]?.locked == true)
        }
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 5).strokeBorder(.white, lineWidth: 2).allowsHitTesting(false)
            }
        }
        .opacity(preview?.id == clip.id ? 0.4 : 1)
        .offset(x: start * pointsPerSecond)
        .help("\(clip.name) · 起点 \(timecode(start)) · 时长 \(timecode(clip.length))")
    }

    private func trimHandle(_ clip: Clip, kind: TimelineDragKind) -> some View {
        Color.white.opacity(0.92)
            .overlay { Capsule().fill(.black.opacity(0.75)).frame(width: 2, height: 14) }
            .frame(width: 8, height: rowHeight - 6)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .contentShape(Rectangle())
            .highPriorityGesture(drag(clip, kind: kind))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: commit(draft(clip, kind: kind, delta: frameStep, rows: 0, snapping: false))
                case .decrement: commit(draft(clip, kind: kind, delta: -frameStep, rows: 0, snapping: false))
                @unknown default: break
                }
            }
    }

    private func drag(_ clip: Clip, kind: TimelineDragKind) -> some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .named(dragSpace))
            .onChanged { value in
                guard trackStates[clip.track]?.locked != true else { return }
                timelineFocused = true
                preview = draft(clip, kind: kind, delta: value.translation.width / pointsPerSecond,
                                rows: Int((value.translation.height / (rowHeight + 4)).rounded()), snapping: snap)
            }
            .onEnded { value in
                defer { preview = nil }
                guard trackStates[clip.track]?.locked != true else { return }
                let edit = draft(clip, kind: kind, delta: value.translation.width / pointsPerSecond,
                                 rows: Int((value.translation.height / (rowHeight + 4)).rounded()), snapping: snap)
                commit(edit)
            }
    }

    private func run(_ edit: TimelineCommand, on clip: Clip) {
        timelineFocused = true
        if !selection.contains(clip.id) { select(clip.id, false) }
        command(edit)
    }

    private func draft(_ clip: Clip, kind: TimelineDragKind, delta: Double, rows: Int, snapping: Bool) -> Clip {
        let index = lanes.firstIndex(of: clip.track) ?? 0
        let target = lanes[min(lanes.count - 1, max(0, index + rows))]
        if kind == .move, (target > 0) == (clip.track > 0), trackStates[target]?.locked == true {
            return clip
        }
        let playhead = currentTime()
        let edges = clips.filter { $0.id != clip.id }.flatMap { item -> [Double] in
            let start = item.position ?? 0
            return [start, start + item.length]
        }
        let points = [0.0, playhead.isFinite ? playhead : 0] + edges + markers.map(\.time)
        return TimelineDrag.edit(clip, kind: kind, delta: delta, lane: target,
                                 snapPoints: points,
                                 snapDistance: snapping ? min(0.35, 8 / pointsPerSecond) : 0,
                                 fps: safeFPS)
    }

    private var playhead: some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 24)) { _ in
            let seconds = currentTime()
            if seconds.isFinite, seconds >= 0, seconds <= max(duration, 0.1) {
                GeometryReader { geometry in
                    let x = seconds * pointsPerSecond
                    Path { path in
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: geometry.size.height))
                    }.stroke(Color.white, lineWidth: 1.5)
                }
                .onChange(of: seconds) { _, next in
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
        let start = floor(max(0, horizontalOffset) / pointsPerSecond / step) * step
        let end = (max(0, horizontalOffset) + max(1, width)) / pointsPerSecond + step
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
            let width = max(1, viewportWidth - headerWidth)
            let lines = Path { path in
                for time in ticks(width: width, step: tickStep) {
                    let x = time * pointsPerSecond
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
                    let x = time * pointsPerSecond - horizontalOffset
                    path.move(to: CGPoint(x: x, y: size.height - 5))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
            }
            context.stroke(subdivisions, with: .color(.secondary.opacity(0.26)))
            for time in ticks(width: size.width, step: step) {
                let x = time * pointsPerSecond - horizontalOffset
                let tick = Path { path in
                    path.move(to: CGPoint(x: x, y: 18))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                context.stroke(tick, with: .color(.secondary.opacity(0.6)))
                let label = Text(timecode(time, frames: step < 1)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                context.draw(label, at: CGPoint(x: x + 4, y: 9), anchor: .leading)
            }
            // Draw visual timeline markers
            for item in markers {
                let x = item.time * pointsPerSecond - horizontalOffset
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
                let x = item.time * pointsPerSecond - horizontalOffset
                if x >= -10 && x <= max(1, viewportWidth - headerWidth) {
                    Button {
                        seek(item.time)
                    } label: {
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
                let x = currentTime() * pointsPerSecond - horizontalOffset
                if x.isFinite {
                    VStack(spacing: 0) {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.white)
                    }.offset(x: x - 5, y: 1)
                }
            }.allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(height: rulerHeight).clipped()
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0).onChanged { event in
            timelineFocused = true
            seek(min(max(0, (event.location.x + horizontalOffset) / pointsPerSecond), max(duration, 0)))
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

struct TimelineClipLabel: View {
    var clip: Clip
    var thumbnails: Bool
    var waveforms = false
    @State private var thumbnail: CGImage?
    @State private var peaks: [Float] = []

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
                    .fill(video ? accent.opacity(0.32) : accent.opacity(0.26))
                if let thumbnail, thumbnailKey != nil {
                    Image(decorative: thumbnail, scale: 1)
                        .resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped().opacity(0.62)
                }
                if !peaks.isEmpty && waveformKey != nil {
                    Canvas { context, size in
                        let width = size.width / Double(peaks.count)
                        let baseHeight = video ? size.height * 0.36 : size.height * 0.68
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
                // Top-right effect / speed badges (like ChatCut V1 badges)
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
