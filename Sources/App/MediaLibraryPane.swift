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
    var importFiles: () -> Void
    var importDropped: ([URL]) -> Void
    var preview: (Clip) -> Void
    var append: (Clip) -> Void
    var mentionInAgent: (Clip) -> Void = { _ in }
    var rename: (Clip.ID, String) -> Void
    var relink: (Clip) -> Void
    var remove: (Clip.ID) -> Void
    var saveBin: (MediaBin) -> Void
    var removeBin: (MediaBin.ID) -> Void
    var moveToBin: (Clip.ID, MediaBin.ID?) -> Void
    @State private var query = ""
    @State private var grid = true
    @State private var onlyUnused = false
    @State private var sort: Sort = .recent
    @State private var selection: Clip.ID?
    @State private var nameEdit: NameEdit?
    @State private var name = ""
    @State private var filesOver = false

    private var visibleMedia: [Clip] {
        let filter = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let ids = bins.first { $0.id == activeBin }?.items
        let results = media.filter { source in
            (ids?.contains(source.id) ?? true)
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
            HStack(spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                    TextField("搜索素材…", text: $query).textFieldStyle(.plain).font(.callout)
                }
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(StudioPalette.elevated, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(StudioPalette.border))

                Button(action: importFiles) {
                    Label("导入", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .tint(StudioPalette.accent)
                .controlSize(.small)
                .help("导入本地视频、音频或图片")

                Menu("素材选项", systemImage: "ellipsis.circle") {
                    Button("新建素材箱", systemImage: "folder.badge.plus") {
                        editName("新建素材箱", initial: "") { saveBin(MediaBin(name: $0)) }
                    }
                    if let bin = bins.first(where: { $0.id == activeBin }) {
                        Button("重命名素材箱") {
                            editName("重命名素材箱", initial: bin.name) { newName in
                                var updated = bin
                                updated.name = newName
                                saveBin(updated)
                            }
                        }
                        Button("移除素材箱") { removeBin(bin.id) }
                    }
                    Divider()
                    Picker("排序", selection: $sort) {
                        ForEach(Sort.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("仅显示未上轨素材", isOn: $onlyUnused)
                }.labelStyle(.iconOnly).fixedSize().menuIndicator(.hidden)
            }.padding(8)

            HStack(spacing: 8) {
                Picker("素材箱", selection: $activeBin) {
                    Text("全部素材 (\(media.count))").tag(nil as MediaBin.ID?)
                    ForEach(bins) { Label($0.name, systemImage: "folder").tag(Optional($0.id)) }
                }
                .labelsHidden()
                .controlSize(.small)
                Spacer()
                Button(grid ? "切换列表" : "切换网格", systemImage: grid ? "list.bullet" : "square.grid.2x2") {
                    grid.toggle()
                }
                .labelStyle(.iconOnly).buttonStyle(.borderless)
                .help(grid ? "切换为紧凑列表" : "切换为缩略图卡片")
            }.padding(.horizontal, 8).padding(.bottom, 7)

            Divider().overlay(StudioPalette.border)

            if visibleMedia.isEmpty {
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
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 124), spacing: 9)], spacing: 9) {
                        ForEach(visibleMedia) { source in
                            gridCard(source)
                        }
                    }.padding(9)
                }
            } else {
                ScrollView {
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
                    }.padding(6)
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

    private func gridCard(_ source: Clip) -> some View {
        let usedCount = usage[source.url.standardizedFileURL, default: 0]
        return mediaItem(source) {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.black.opacity(0.45))
                    if source.audioOnly == true {
                        Image(systemName: "music.note")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(StudioPalette.audioTrack)
                    } else {
                        MediaCardThumbnail(url: source.url, time: source.start)
                    }
                }
                .frame(height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(alignment: .topLeading) {
                    if usedCount > 0 {
                        Text("已用×\(usedCount)")
                            .font(.system(size: 9, weight: .semibold))
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(StudioPalette.accent.opacity(0.88), in: Capsule())
                            .foregroundStyle(.black)
                            .padding(4)
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    Text(durationClock(source.length))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 4))
                        .foregroundStyle(.white)
                        .padding(4)
                }

                HStack(spacing: 4) {
                    Text(source.name)
                        .font(.caption.weight(.medium))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Button {
                        mentionInAgent(source)
                    } label: {
                        Image(systemName: "at").font(.system(size: 10, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("引用到 AI 对话")

                    Button {
                        append(source)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(StudioPalette.accent)
                    }
                    .buttonStyle(.plain)
                    .help("追加到时间线")
                }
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

    private func mediaItem<Label: View>(_ source: Clip, @ViewBuilder label: () -> Label) -> some View {
        let selected = selection == source.id
        return label()
            .padding(6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                selected ? StudioPalette.accent.opacity(0.16) : StudioPalette.elevated,
                in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(selected ? StudioPalette.accent : StudioPalette.border, lineWidth: selected ? 1.5 : 1)
            )
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { selection = source.id; preview(source) }
            .onTapGesture { selection = source.id }
            .onDrag {
                MediaDragSession.shared.activeProject = project
                MediaDragSession.shared.activeClip = source
                let drag = MediaDrag(project: project, source: source.id)
                let provider = NSItemProvider()
                if let data = try? JSONEncoder().encode(drag) {
                    provider.registerDataRepresentation(forTypeIdentifier: MediaDrag.utType.identifier, visibility: .ownProcess) { completion in
                        completion(data, nil)
                        return nil
                    }
                }
                return provider
            }
            .accessibilityAction(named: Text("预览素材")) { preview(source) }
            .help("\(source.name)（双击打入出点预览，拖入时间线上轨）")
            .contextMenu {
                Button("源预览与截取入出点…", systemImage: "play.rectangle") { preview(source) }
                Button("追加到时间线", systemImage: "plus.circle") { append(source) }
                Button("@ 引用到 AI 助手", systemImage: "at") { mentionInAgent(source) }
                Divider()
                Button("重命名…") { editName("重命名素材", initial: source.name) { rename(source.id, $0) } }
                Menu("移动到素材箱") {
                    Button("移出素材箱") { moveToBin(source.id, nil) }
                    ForEach(bins) { bin in Button(bin.name) { moveToBin(source.id, bin.id) } }
                }
                Button("重新链接媒体…") { relink(source) }
                Button("在 Finder 中显示") { NSWorkspace.shared.activateFileViewerSelecting([source.originalURL ?? source.url]) }
                Divider()
                Button("从素材库移除", role: .destructive) { remove(source.id) }
            }
    }

    private func editName(_ title: String, initial: String, save: @escaping (String) -> Void) {
        name = initial
        nameEdit = NameEdit(title: title, save: save)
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
