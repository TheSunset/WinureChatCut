import AppKit
import AVKit
import SwiftUI
import UniformTypeIdentifiers

struct MediaDrag: Codable, Transferable {
    static let utType = UTType(exportedAs: "dev.winurechatcut.media-drag")
    let project: UUID
    let source: Clip.ID

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: utType)
    }
}

@MainActor
final class MediaDragSession {
    static let shared = MediaDragSession()
    var activeProject: UUID?
    var activeClip: Clip?
}

@MainActor
private final class MediaMarqueeBoxModel: ObservableObject {
    @Published var rect: CGRect?
}

private struct MediaMarqueeSelectionBox: View {
    @ObservedObject var model: MediaMarqueeBoxModel

    var body: some View {
        if let rect = model.rect {
            RoundedRectangle(cornerRadius: 4)
                .fill(StudioPalette.accent.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(StudioPalette.accent.opacity(0.9), lineWidth: 1.2)
                )
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY)
                .allowsHitTesting(false)
        }
    }
}

private struct MediaItemFramesKey: PreferenceKey {
    static var defaultValue: [Clip.ID: CGRect] { [:] }
    static func reduce(value: inout [Clip.ID: CGRect], nextValue: () -> [Clip.ID: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct MediaLibraryPane: View {
    private enum Sort: String, CaseIterable {
        case recent = "最近导入", name = "名称", duration = "时长"
    }

    private struct NameEdit: Identifiable {
        var id = UUID()
        var title: String
        var save: (String) -> Void
    }

    var media: [Clip]
    var bins: [MediaBin]
    var usage: [URL: Int]
    var project: UUID
    @Binding var activeBin: MediaBin.ID?
    @Binding var selection: Set<Clip.ID>
    var importFiles: () -> Void
    var importDropped: ([URL]) -> Void
    var preview: (Clip) -> Void
    var append: (Clip) -> Void
    var mentionInAgent: (Clip) -> Void = { _ in }
    var rename: (Clip.ID, String) -> Void
    var relink: (Clip) -> Void
    var remove: (Clip.ID) -> Void
    var requestRemove: ([Clip.ID]) -> Void = { _ in }
    var saveBin: (MediaBin) -> Void
    var removeBin: (MediaBin.ID) -> Void
    var moveToBin: (Clip.ID, MediaBin.ID?) -> Void
    @State private var query = ""
    @State private var grid = true
    @State private var onlyUnused = false
    @State private var mediaTypeFilter = "all" // "all", "video", "audio"
    @State private var sort: Sort = .recent
    @State private var anchorSelection: Clip.ID?
    @State private var itemFrames: [Clip.ID: CGRect] = [:]
    @StateObject private var marqueeBox = MediaMarqueeBoxModel()
    @State private var marqueeStart: CGPoint?
    @State private var marqueePreview: Set<Clip.ID>?
    @State private var marqueeInitial: Set<Clip.ID> = []
    @State private var nameEdit: NameEdit?
    @State private var name = ""
    @State private var filesOver = false

    private let mediaSpace = "media-library-content"
    private var activeSelection: Set<Clip.ID> { marqueePreview ?? selection }

    private var visibleMedia: [Clip] {
        let filter = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let ids = bins.first { $0.id == activeBin }?.items
        let results = media.filter { source in
            let typeOK: Bool = switch mediaTypeFilter {
            case "video": source.audioOnly != true
            case "audio": source.audioOnly == true
            default: true
            }
            return (ids?.contains(source.id) ?? true)
                && typeOK
                && (!onlyUnused || usage[source.url.standardizedFileURL, default: 0] == 0)
                && (filter.isEmpty || source.name.localizedStandardContains(filter)
                    || source.url.lastPathComponent.localizedStandardContains(filter))
        }
        switch sort {
        case .recent: return results.reversed()
        case .name: return results.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .duration: return results.sorted { $0.length > $1.length }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Single clean top toolbar matching ChatCut Media Pool screenshot
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("搜索", text: $query)
                        .textFieldStyle(.plain)
                        .font(.callout)
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(StudioPalette.panel, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border, lineWidth: 1))

                HStack(spacing: 10) {
                    Button(action: importFiles) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 13.5, weight: .regular))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.primary.opacity(0.82))
                    .help("导入本地视频、音频或图片")

                    Button {
                        editName("新建素材箱", initial: "") { saveBin(MediaBin(name: $0)) }
                    } label: {
                        Image(systemName: "folder.badge.plus")
                            .font(.system(size: 13.5, weight: .regular))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.primary.opacity(0.82))
                    .help("新建素材文件夹")

                    Button {
                        grid.toggle()
                    } label: {
                        Image(systemName: grid ? "list.bullet" : "square.grid.2x2")
                            .font(.system(size: 13.5, weight: .regular))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.primary.opacity(0.82))
                    .help(grid ? "切换为列表视图" : "切换为网格视图")

                    Menu {
                        Picker("排序方式", selection: $sort) {
                            ForEach(Sort.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(.primary.opacity(0.82))
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .help("排序方式")

                    Menu {
                        Picker("素材类型", selection: $mediaTypeFilter) {
                            Text("全部类型").tag("all")
                            Text("仅视频 / 图片").tag("video")
                            Text("仅音频").tag("audio")
                        }
                        Divider()
                        Toggle("仅显示未上轨素材", isOn: $onlyUnused)
                    } label: {
                        Image(systemName: (onlyUnused || mediaTypeFilter != "all") ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease")
                            .font(.system(size: 13.5, weight: .regular))
                            .foregroundStyle((onlyUnused || mediaTypeFilter != "all") ? StudioPalette.accent : .primary.opacity(0.82))
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .help("筛选素材")
                }
            }
            .padding(.horizontal, 12).padding(.top, 10).padding(.bottom, 8)

            // Section header: 全部素材 (or breadcrumb when inside a folder)
            HStack(spacing: 6) {
                if let currentBin = bins.first(where: { $0.id == activeBin }) {
                    Button {
                        activeBin = nil
                        selection = []
                    } label: {
                        Text("全部素材")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(currentBin.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                } else {
                    Text("全部素材")
                        .font(.subheadline.weight(.semibold))
                }
                Spacer()
                if !selection.isEmpty {
                    HStack(spacing: 5) {
                        Text("已选 \(selection.count)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(StudioPalette.accent)
                        Button {
                            requestRemove(Array(selection))
                        } label: {
                            Image(systemName: "trash").font(.system(size: 11))
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.red.opacity(0.85))
                        .help("删除选中素材（⌫）")
                    }
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 6)

            if visibleMedia.isEmpty && (activeBin != nil || bins.isEmpty || !query.isEmpty) {
                VStack(spacing: 10) {
                    Image(systemName: "film.stack")
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(.secondary)
                    Text(query.isEmpty && !onlyUnused ? "导入或拖入视频、音频、图片" : "没有匹配的素材")
                        .font(.callout.weight(.medium))
                        .foregroundStyle(.secondary)
                    if query.isEmpty && !onlyUnused {
                        Button("选择本机文件…", action: importFiles)
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else if grid {
                ScrollView {
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture { selection = [] }
                            .gesture(mediaMarqueeGesture)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 12)], spacing: 14) {
                            if activeBin == nil && query.isEmpty && !onlyUnused && mediaTypeFilter == "all" {
                                ForEach(bins) { bin in
                                    folderCollageCard(bin)
                                }
                            }
                            ForEach(visibleMedia) { source in
                                gridCard(source)
                            }
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        mediaMarqueeOverlay
                    }
                    .frame(maxWidth: .infinity, minHeight: 240, alignment: .topLeading)
                    .coordinateSpace(name: mediaSpace)
                    .onPreferenceChange(MediaItemFramesKey.self) { itemFrames = $0 }
                }
            } else {
                ScrollView {
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture { selection = [] }
                            .gesture(mediaMarqueeGesture)
                        LazyVStack(spacing: 3) {
                            ForEach(visibleMedia) { source in
                                mediaItem(source) {
                                    HStack(spacing: 8) {
                                        Image(systemName: source.audioOnly == true ? "waveform" : "film")
                                            .foregroundStyle(source.audioOnly == true ? StudioPalette.audioTrack : StudioPalette.videoTrack)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(source.name).font(.callout).lineLimit(1)
                                            Text(durationLabel(source.length)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 0)
                                        Button("@ 引用到 AI", systemImage: "at") { mentionInAgent(source) }
                                            .labelStyle(.iconOnly).buttonStyle(.borderless)
                                        Button("追加到时间线", systemImage: "plus.circle.fill") { append(source) }
                                            .labelStyle(.iconOnly).buttonStyle(.borderless)
                                            .foregroundStyle(StudioPalette.accent)
                                    }
                                }
                            }
                        }
                        .padding(6)
                        mediaMarqueeOverlay
                    }
                    .frame(maxWidth: .infinity, minHeight: 240, alignment: .topLeading)
                    .coordinateSpace(name: mediaSpace)
                    .onPreferenceChange(MediaItemFramesKey.self) { itemFrames = $0 }
                }
            }
        }
        .background(StudioPalette.panel)
        .overlay {
            if filesOver {
                RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.accent, lineWidth: 2).allowsHitTesting(false)
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            let local = urls.filter(\.isFileURL)
            guard !local.isEmpty else { return false }
            importDropped(local)
            return true
        } isTargeted: { filesOver = $0 }
        .sheet(item: $nameEdit) { edit in
            VStack(alignment: .leading, spacing: 12) {
                Text(edit.title).font(.headline)
                TextField("名称", text: $name)
                HStack {
                    Spacer()
                    Button("取消") { nameEdit = nil }.keyboardShortcut(.cancelAction)
                    Button("保存") {
                        edit.save(name.trimmingCharacters(in: .whitespacesAndNewlines))
                        nameEdit = nil
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }.padding(18).frame(width: 340).preferredColorScheme(.dark)
        }
    }

    @ViewBuilder
    private func folderPreviewTile(_ clip: Clip) -> some View {
        if clip.audioOnly == true {
            MediaAudioWaveformThumbnail(clip: clip)
        } else {
            MediaCardThumbnail(url: clip.url, time: clip.start)
        }
    }

    private func folderCollageCard(_ bin: MediaBin) -> some View {
        let items = media.filter { bin.items.contains($0.id) }
        let previews = Array(items.prefix(3))
        return Button {
            activeBin = bin.id
            selection = []
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(StudioPalette.panel)
                        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(StudioPalette.border, lineWidth: 1))
                        .frame(width: 44, height: 8)
                        .offset(x: 0, y: 3)
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(StudioPalette.panel)
                        if previews.isEmpty {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(.secondary.opacity(0.55))
                        } else {
                            HStack(spacing: 4) {
                                folderPreviewTile(previews[0])
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 5))
                                VStack(spacing: 4) {
                                    if previews.count > 1 {
                                        folderPreviewTile(previews[1])
                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                            .clipShape(RoundedRectangle(cornerRadius: 4))
                                    } else {
                                        RoundedRectangle(cornerRadius: 4).fill(StudioPalette.elevated)
                                    }
                                    if previews.count > 2 {
                                        folderPreviewTile(previews[2])
                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                            .clipShape(RoundedRectangle(cornerRadius: 4))
                                    } else {
                                        RoundedRectangle(cornerRadius: 4).fill(StudioPalette.elevated)
                                    }
                                }
                                .frame(width: 42)
                            }
                            .padding(5)
                        }
                    }
                    .frame(height: 76)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(StudioPalette.border, lineWidth: 1))
                }

                Text(bin.name)
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("打开素材箱") { activeBin = bin.id }
            Button("重命名素材箱…") {
                editName("重命名素材箱", initial: bin.name) { newName in
                    var updated = bin
                    updated.name = newName
                    saveBin(updated)
                }
            }
            Divider()
            Button("移除素材箱", role: .destructive) { removeBin(bin.id) }
        }
    }

    private func gridCard(_ source: Clip) -> some View {
        let selected = activeSelection.contains(source.id)
        return mediaItem(source, frameless: true) {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(StudioPalette.panel)
                    if source.audioOnly == true {
                        MediaAudioWaveformThumbnail(clip: source)
                    } else {
                        MediaCardThumbnail(url: source.url, time: source.start)
                    }
                }
                .frame(height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(selected ? StudioPalette.accent : StudioPalette.border, lineWidth: selected ? 2 : 1)
                )
                .overlay(alignment: .bottomTrailing) {
                    Text(durationClock(source.length))
                        .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(StudioPalette.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 4))
                        .foregroundStyle(.primary)
                        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
                        .padding(5)
                }

                Text(source.name)
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
        }
    }

    private func durationClock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private func durationLabel(_ seconds: Double) -> String {
        let count = usage[URL(fileURLWithPath: "/"), default: 0]
        _ = count
        return String(format: "%.1f 秒", seconds)
    }

    private func mediaItem<Label: View>(_ source: Clip, frameless: Bool = false, @ViewBuilder label: () -> Label) -> some View {
        let selected = activeSelection.contains(source.id)
        let batchTargets = selected && activeSelection.count > 1 ? Array(activeSelection) : [source.id]
        return label()
            .padding(frameless ? 0 : 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                frameless ? Color.clear : (selected ? StudioPalette.accent.opacity(0.16) : StudioPalette.elevated),
                in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(frameless ? Color.clear : (selected ? StudioPalette.accent : StudioPalette.border), lineWidth: selected ? 1.5 : 1)
            )
            .background(
                GeometryReader { geo in
                    Color.clear.preference(key: MediaItemFramesKey.self, value: [source.id: geo.frame(in: .named(mediaSpace))])
                }
            )
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                selection = [source.id]
                anchorSelection = source.id
                preview(source)
            }
            .onTapGesture { handleItemClick(source.id) }
            .onDrag {
                MediaDragSession.shared.activeProject = project
                MediaDragSession.shared.activeClip = source
                return Self.makeDragProvider(for: MediaDrag(project: project, source: source.id))
            }
            .accessibilityAction(named: Text("预览素材")) { preview(source) }
            .help("\(source.name)（单击选中，⌘/⇧ 多选，⌫ 删除，双击预览，拖入时间线上轨）")
            .contextMenu {
                Button("源预览与截取入出点…", systemImage: "play.rectangle") { preview(source) }
                Button("追加到时间线", systemImage: "plus.circle") { append(source) }
                Button("@ 引用到 AI 助手", systemImage: "at") { mentionInAgent(source) }
                Divider()
                Button("重命名…") { editName("重命名素材", initial: source.name) { rename(source.id, $0) } }
                Menu("移动到素材箱") {
                    Button("移出素材箱") {
                        for id in batchTargets { moveToBin(id, nil) }
                    }
                    ForEach(bins) { bin in
                        Button(bin.name) {
                            for id in batchTargets { moveToBin(id, bin.id) }
                        }
                    }
                }
                Button("重新链接媒体…") { relink(source) }
                Button("在 Finder 中显示") { NSWorkspace.shared.activateFileViewerSelecting([source.originalURL ?? source.url]) }
                Divider()
                Button(batchTargets.count > 1 ? "从素材库移除（\(batchTargets.count) 项）（⌫）" : "从素材库移除（⌫）",
                       role: .destructive) {
                    requestRemove(batchTargets)
                }
            }
    }

    private func handleItemClick(_ id: Clip.ID) {
        let flags = NSEvent.modifierFlags
        if flags.contains(.shift), let anchor = anchorSelection,
           let startIdx = visibleMedia.firstIndex(where: { $0.id == anchor }),
           let endIdx = visibleMedia.firstIndex(where: { $0.id == id }) {
            let range = min(startIdx, endIdx)...max(startIdx, endIdx)
            let rangeIDs = Set(visibleMedia[range].map(\.id))
            if flags.contains(.command) {
                selection.formUnion(rangeIDs)
            } else {
                selection = rangeIDs
            }
        } else if flags.contains(.command) {
            if selection.contains(id) { selection.remove(id) }
            else { selection.insert(id) }
            anchorSelection = id
        } else {
            selection = [id]
            anchorSelection = id
        }
    }

    private var mediaMarqueeGesture: some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named(mediaSpace))
            .onChanged { value in
                if marqueeStart == nil {
                    marqueeStart = value.startLocation
                    let additive = NSEvent.modifierFlags.contains(.shift) || NSEvent.modifierFlags.contains(.command)
                    marqueeInitial = additive ? selection : []
                }
                let start = marqueeStart ?? value.startLocation
                let current = value.location
                let rect = CGRect(
                    x: min(start.x, current.x),
                    y: min(start.y, current.y),
                    width: abs(current.x - start.x),
                    height: abs(current.y - start.y)
                )
                let visibleRect = (rect.width >= 3 || rect.height >= 3) ? rect : nil
                marqueeBox.rect = visibleRect
                var hit = marqueeInitial
                if let visibleRect {
                    for (id, frame) in itemFrames where visibleRect.intersects(frame) {
                        hit.insert(id)
                    }
                }
                if marqueePreview != hit {
                    marqueePreview = hit
                }
            }
            .onEnded { _ in
                let finalSelection = marqueePreview
                marqueeBox.rect = nil
                marqueeStart = nil
                marqueePreview = nil
                marqueeInitial = []
                if let finalSelection {
                    selection = finalSelection
                }
            }
    }

    private var mediaMarqueeOverlay: some View {
        MediaMarqueeSelectionBox(model: marqueeBox)
    }

    private nonisolated static func makeDragProvider(for drag: MediaDrag) -> NSItemProvider {
        guard let data = try? JSONEncoder().encode(drag) else { return NSItemProvider() }
        return NSItemProvider(item: data as NSData, typeIdentifier: MediaDrag.utType.identifier)
    }

    private func editName(_ title: String, initial: String, save: @escaping (String) -> Void) {
        name = initial
        nameEdit = NameEdit(title: title, save: save)
    }
}

private struct MediaAudioWaveformThumbnail: View {
    let clip: Clip
    @State private var peaks: [Float] = []

    var body: some View {
        ZStack {
            StudioPalette.elevated.opacity(0.45)
            if peaks.isEmpty {
                Image(systemName: "waveform")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Color(red: 0.38, green: 0.63, blue: 0.43).opacity(0.75))
            } else {
                Canvas { ctx, size in
                    let count = min(peaks.count, max(24, Int(size.width / 2.0)))
                    guard count > 0 else { return }
                    let step = max(1, peaks.count / count)
                    let colW = size.width / CGFloat(count)
                    let barWidth = max(1.2, colW - 0.5)
                    let maxH = size.height - 10
                    for i in 0..<count {
                        let sampleIdx = min(peaks.count - 1, i * step)
                        let amp = max(0.05, min(1.0, CGFloat(peaks[sampleIdx])))
                        let h = max(2, amp * maxH)
                        let x = CGFloat(i) * colW
                        let y = size.height - h
                        let rect = CGRect(x: x, y: y, width: barWidth, height: h)
                        ctx.fill(Path(rect), with: .color(Color(red: 0.39, green: 0.64, blue: 0.44)))
                    }
                }
            }
        }
        .task(id: AudioWaveform.Key(url: clip.url, start: clip.start, end: clip.end)) {
            let key = AudioWaveform.Key(url: clip.url, start: clip.start, end: clip.end)
            let result = await AudioWaveform.shared.peaks(for: key)
            if !Task.isCancelled { peaks = result }
        }
    }
}

private struct MediaCardThumbnail: View {
    let url: URL
    let time: Double
    @State private var image: CGImage?

    var body: some View {
        GeometryReader { geo in
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            } else {
                Color.white.opacity(0.04)
                    .overlay { Image(systemName: "film").foregroundStyle(.secondary) }
            }
        }
        .task(id: url.path) {
            let gen = AVAssetImageGenerator(asset: AVURLAsset(url: url))
            gen.appliesPreferredTrackTransform = true
            gen.maximumSize = CGSize(width: 280, height: 180)
            let sample = CMTime(seconds: max(0, time + 0.1), preferredTimescale: 600)
            if let result = try? await gen.image(at: sample), !Task.isCancelled {
                image = result.image
            }
        }
    }
}

struct SourcePreview: View {
    @Environment(\.dismiss) private var dismiss
    let source: Clip
    let tracks: [Int]
    let editPoint: Double
    var place: (Clip, TimelinePlacement, Int) -> Bool
    var saveSubclip: (Clip) -> Void
    @State private var player = AVPlayer()
    @State private var markIn: Double
    @State private var markOut: Double
    @State private var target: Int
    @State private var metadata = ""

    init(source: Clip, tracks: [Int], preferredTrack: Int?, editPoint: Double,
         place: @escaping (Clip, TimelinePlacement, Int) -> Bool, saveSubclip: @escaping (Clip) -> Void) {
        self.source = source
        self.tracks = tracks
        self.editPoint = editPoint
        self.place = place
        self.saveSubclip = saveSubclip
        _markIn = State(initialValue: source.start)
        _markOut = State(initialValue: source.end)
        let preferred = preferredTrack ?? source.track
        _target = State(initialValue: tracks.contains(preferred) ? preferred : tracks.first ?? source.track)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(source.name).font(.headline).lineLimit(1)
            TimelinePlayerView(player: player).frame(width: 560, height: 315)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            if !metadata.isEmpty { Text(metadata).font(.caption).foregroundStyle(.secondary) }
            HStack {
                Button("标记入点（I）") { mark(inPoint: true) }.keyboardShortcut("i", modifiers: [])
                Text(clock(markIn)).monospacedDigit()
                Button("标记出点（O）") { mark(inPoint: false) }.keyboardShortcut("o", modifiers: [])
                Text(clock(markOut)).monospacedDigit()
                Spacer()
                Button("重置") { markIn = source.start; markOut = source.end }
            }
            HStack {
                if tracks.isEmpty {
                    Text("当前没有同类型的未锁定轨道").font(.caption).foregroundStyle(.secondary)
                } else {
                    Picker("目标轨道", selection: $target) {
                        ForEach(tracks, id: \.self) { lane in
                            Text(lane > 0 ? "V\(lane)" : "A\(-lane)").tag(lane)
                        }
                    }.fixedSize()
                    Text("时间线播放头 \(clock(editPoint))").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
                Spacer()
            }
            HStack {
                Button("保存为子片段") { saveSubclip(trimmed); dismiss() }
                Spacer()
                Button("关闭") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("追加") { submit(.append) }.disabled(tracks.isEmpty)
                Button("插入") { submit(.insert) }
                    .disabled(tracks.isEmpty)
                Button("覆盖") { submit(.overwrite) }
                    .buttonStyle(.borderedProminent).tint(StudioPalette.accent)
                    .disabled(tracks.isEmpty)
            }
        }
        .padding(18)
        .preferredColorScheme(.dark)
        .task {
            let asset = AVURLAsset(url: source.url)
            let item = AVPlayerItem(asset: asset)
            item.forwardPlaybackEndTime = CMTime(seconds: source.end, preferredTimescale: 60_000)
            player.replaceCurrentItem(with: item)
            _ = await player.seek(to: CMTime(seconds: source.start, preferredTimescale: 60_000),
                                  toleranceBefore: .zero, toleranceAfter: .zero)
            guard !Task.isCancelled else { return }
            metadata = source.audioOnly == true ? "音频 · \(clock(source.length))" : "视频 · \(clock(source.length))"
            if let tracks = try? await asset.loadTracks(withMediaType: .video), let track = tracks.first,
               let size = try? await track.load(.naturalSize), let transform = try? await track.load(.preferredTransform),
               let fps = try? await track.load(.nominalFrameRate), size.width.isFinite, size.height.isFinite {
                let oriented = CGRect(origin: .zero, size: size).applying(transform).standardized
                let width = Double(oriented.width).formatted(.number.precision(.fractionLength(0)))
                let height = Double(oriented.height).formatted(.number.precision(.fractionLength(0)))
                let frameRate = Double(fps).formatted(.number.precision(.fractionLength(0...2)))
                metadata += " · \(width) × \(height) · \(frameRate) fps"
            }
        }
        .onDisappear { player.pause() }
    }

    private var trimmed: Clip {
        var clip = source
        clip.start = markIn
        clip.end = markOut
        return clip
    }

    private func submit(_ operation: TimelinePlacement) {
        if place(trimmed, operation, target) { dismiss() }
    }

    private func mark(inPoint: Bool) {
        let time = player.currentTime().seconds
        guard time.isFinite else { return }
        let minimum = min(TimelineEditing.frame, source.length)
        if inPoint { markIn = max(source.start, min(time, markOut - minimum)) }
        else { markOut = min(source.end, max(time, markIn + minimum)) }
    }

    private func clock(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(2))) + " 秒"
    }
}
