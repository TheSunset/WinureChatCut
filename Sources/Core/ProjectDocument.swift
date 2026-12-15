import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct ProjectWritingDoc: Codable, Identifiable, Hashable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case screenplay
        case storyboard
        case note

        var id: String { rawValue }
        var label: String {
            switch self {
            case .screenplay: "剧本"
            case .storyboard: "分镜脚本"
            case .note: "拉片 / 笔记"
            }
        }
        var icon: String {
            switch self {
            case .screenplay: "doc.richtext"
            case .storyboard: "rectangle.split.3x3"
            case .note: "note.text"
            }
        }
        var defaultTemplate: String {
            switch self {
            case .screenplay:
                """
                # 剧本标题

                **类型**：剧情 / 口播 / 短剧
                **核心主题**：一句话概括故事核心或传播目标

                ---

                ## 人物设定
                - **主角**：性格与目标

                ## 场次 1 · 内景 · 日
                【画面】开场 3 秒强钩子镜头描述
                **旁白 / 对白**：
                > 在这里撰写第一句抓住观众注意力的台词。
                """
            case .storyboard:
                """
                # 分镜脚本

                | 镜号 | 时长 | 景别/运镜 | 画面描述 | 台词 / 旁白 | 音效 / 配乐 |
                | --- | --- | --- | --- | --- | --- |
                | 01 | 3s | 特写推进 | 开场吸睛画面 | 抛出核心悬念 | 重低音转场 |
                | 02 | 5s | 中景固定 | 主角口播切入 | 展开主题背景 | 轻节奏铺底 |
                """
            case .note:
                """
                # 视频拉片分析与剪辑方案

                ## 1. 结构与节奏诊断
                - 开头 3 秒钩子：
                - 中段信息密度与留白：
                - 结尾引导：

                ## 2. 画面与音画建议
                - 调色基调：
                - 字幕花字与动态：
                - 人声与配乐层次：
                """
            }
        }
    }

    var id = UUID()
    var title: String
    var kind: Kind = .screenplay
    var content: String
    var updatedAt: Date = Date()

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.count <= 120
            && content.utf8.count <= 300_000
    }
}

struct MediaBin: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var items: Set<Clip.ID> = []
}

struct SavedChatMessage: Codable, Identifiable, Hashable {
    var id = UUID()
    var user: Bool
    var provider: String?
    var text: String

    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && text.utf8.count <= 100_000
            && (provider?.count ?? 0) <= 64
    }
}

struct SavedChatSession: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var updatedAt: Date = Date()
    var messages: [SavedChatMessage]

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.count <= 80
            && messages.count <= 400 && messages.allSatisfy(\.isValid)
    }
}

struct ProjectSnapshot: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var createdAt: Date = Date()
    var clips: [Clip]
    var captions: [Caption]?
    var timelineLanes: Set<Int>?
    var trackStates: [Int: TimelineTrackState]?
    var trackNames: [Int: String]?
    var canvas: CanvasSettings?
    var markers: [TimelineMarker]?
    var captionStyle: CaptionStyle?
    var overlays: [MotionGraphicOverlay]?
    var autoDuckBGM: Bool?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && name.count <= 64
            && clips.allSatisfy(\.isValid) && Set(clips.map(\.id)).count == clips.count
            && (captions ?? []).allSatisfy(\.isValid)
            && (overlays ?? []).allSatisfy(\.isValid)
            && (canvas?.isValid ?? true)
            && (captionStyle?.isValid ?? true)
            && (markers ?? []).allSatisfy(\.isValid)
    }
}

struct TimelineSequence: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var clips: [Clip] = []
    var captions: [Caption]?
    var timelineLanes: Set<Int>?
    var trackStates: [Int: TimelineTrackState]?
    var trackNames: [Int: String]?
    var canvas: CanvasSettings?
    var markers: [TimelineMarker]?
    var captionStyle: CaptionStyle?
    var overlays: [MotionGraphicOverlay]?
    var designStyle: DesignStyle?
    var autoDuckBGM: Bool?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && name.count <= 64
            && clips.allSatisfy(\.isValid) && Set(clips.map(\.id)).count == clips.count
            && (captions ?? []).allSatisfy(\.isValid)
            && (overlays ?? []).allSatisfy(\.isValid)
            && (designStyle?.isValid ?? true)
            && (canvas?.isValid ?? true)
            && (captionStyle?.isValid ?? true)
            && (markers ?? []).allSatisfy(\.isValid)
            && Set((markers ?? []).map(\.id)).count == (markers ?? []).count
            && (trackNames ?? [:]).values.allSatisfy({ !$0.isEmpty && $0.count <= 48 })
            && (timelineLanes ?? []).union((trackStates ?? [:]).keys).union((trackNames ?? [:]).keys)
                .allSatisfy({ (-32...32).contains($0) && $0 != 0 })
    }
}

struct ProjectDocument: FileDocument, Equatable {
    static let type = UTType(exportedAs: "dev.winurechatcut.project-package", conformingTo: .package)
    static let readableContentTypes = [type]
    static let packageExtension = "winurecut"
    static let maxSequenceCount = 33

    private struct Manifest: Codable {
        let format: String
        let version: Int
    }

    private struct TimelineContent: Codable {
        var clips: [Clip]
        var captions: [Caption]?
        var lanes: Set<Int>?
        var tracks: [Int: TimelineTrackState]?
        var transcripts: [TimedTranscript]?
        var trackNames: [Int: String]?
        var canvas: CanvasSettings?
        var markers: [TimelineMarker]?
        var captionStyle: CaptionStyle?
        var overlays: [MotionGraphicOverlay]?
        var designStyle: DesignStyle?
        var autoDuckBGM: Bool?
        var activeSequenceID: UUID?
        var activeSequenceName: String?
        var otherSequences: [TimelineSequence]?
        var writingDocs: [ProjectWritingDoc]?
        var snapshots: [ProjectSnapshot]?
    }

    private struct MediaCatalog: Codable {
        var items: [Clip]?
        var bins: [MediaBin]?
    }

    private struct ChatLog: Codable {
        var messages: [SavedChatMessage]
        var sessions: [SavedChatSession]?
    }

    private static let manifest = Manifest(format: "winurechatcut-project", version: 1)
    private static let maxComponentSize = 16_000_000

    var clips: [Clip] = []
    var captions: [Caption]?
    var media: [Clip]?
    var mediaBins: [MediaBin]?
    var timelineLanes: Set<Int>?
    var trackStates: [Int: TimelineTrackState]?
    var transcripts: [TimedTranscript]?
    var trackNames: [Int: String]?
    var canvas: CanvasSettings?
    var markers: [TimelineMarker]?
    var captionStyle: CaptionStyle?
    var overlays: [MotionGraphicOverlay]?
    var designStyle: DesignStyle?
    var autoDuckBGM: Bool?
    var activeSequenceID: UUID?
    var activeSequenceName: String?
    var otherSequences: [TimelineSequence]?
    var writingDocs: [ProjectWritingDoc]?
    var snapshots: [ProjectSnapshot]?
    var chatHistory: [SavedChatMessage]?
    var chatSessions: [SavedChatSession]?

    var effectiveCanvas: CanvasSettings { canvas ?? .landscape1080p }
    var effectiveCaptionStyle: CaptionStyle { captionStyle ?? .standard }
    var currentSequenceID: UUID { activeSequenceID ?? UUID(uuidString: "00000000-0000-0000-0000-000000000001")! }
    var currentSequenceName: String { activeSequenceName ?? "主时间线" }

    struct SequenceSummary: Identifiable, Hashable {
        var id: UUID
        var name: String
        var canvas: CanvasSettings
        var clipCount: Int
        var isActive: Bool
    }

    var sequenceSummaries: [SequenceSummary] {
        let active = SequenceSummary(
            id: currentSequenceID,
            name: currentSequenceName,
            canvas: effectiveCanvas,
            clipCount: clips.count,
            isActive: true
        )
        let others = (otherSequences ?? []).map { seq in
            SequenceSummary(
                id: seq.id,
                name: seq.name,
                canvas: seq.canvas ?? .landscape1080p,
                clipCount: seq.clips.count,
                isActive: false
            )
        }
        return ([active] + others).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    init() {}

    init(configuration: ReadConfiguration) throws {
        self = try Self.read(configuration.file)
    }

    mutating func relinkMedia(from source: URL, to replacement: Clip) throws {
        let references = (clips + (media ?? []) + (otherSequences ?? []).flatMap(\.clips))
            .filter { $0.url == source }
        guard !references.isEmpty else { return }
        guard references.allSatisfy({ clip in
            let needsAudio = clip.track < 0 || clip.audioOnly == true || clip.hasAudio == true
            let needsVideo = clip.track > 0 && clip.audioOnly != true
            return clip.start >= replacement.start && clip.end <= replacement.end
                && (!needsAudio || replacement.hasAudio == true)
                && (!needsVideo || replacement.audioOnly != true)
        }) else {
            throw EditError.incompatibleReplacement
        }

        func updated(_ clips: [Clip]) -> [Clip] {
            clips.map { clip in
                guard clip.url == source else { return clip }
                var result = clip
                result.url = replacement.url
                result.originalURL = replacement.originalURL
                result.duration = replacement.duration
                result.hasAudio = replacement.hasAudio
                return result
            }
        }

        clips = updated(clips)
        media = media.map(updated)
        otherSequences = otherSequences?.map { sequence in
            var result = sequence
            result.clips = updated(sequence.clips)
            return result
        }
        transcripts = transcripts?.filter { $0.source != source && $0.source != replacement.url }
    }

    mutating func createSequence(named requestedName: String, canvas newCanvas: CanvasSettings, copyCurrent: Bool) throws {
        guard (otherSequences?.count ?? 0) + 1 < Self.maxSequenceCount else {
            throw ProposalError.invalid("每个工程最多可创建 \(Self.maxSequenceCount) 条时间线。")
        }
        let snapshot = snapshotActiveSequence()
        var list = (otherSequences ?? []).filter { $0.id != snapshot.id }
        list.append(snapshot)
        otherSequences = list

        let cleanName = requestedName.trimmingCharacters(in: .whitespacesAndNewlines)
        activeSequenceID = UUID()
        activeSequenceName = cleanName.isEmpty ? "新建时间线 \(list.count + 1)" : String(cleanName.prefix(48))
        canvas = newCanvas == .landscape1080p ? nil : newCanvas

        if copyCurrent {
            clips = clips.map { item in
                var copy = item
                copy.id = UUID()
                if newCanvas.isPortrait, !snapshot.canvasSafe.isPortrait, copy.track > 0, copy.verticalBlurFill == nil {
                    copy.verticalBlurFill = true
                }
                return copy
            }
            captions = captions?.map { cue in
                var copy = cue
                copy.id = UUID()
                return copy
            }
            markers = markers?.map { marker in
                var copy = marker
                copy.id = UUID()
                return copy
            }
        } else {
            clips = []
            captions = nil
            timelineLanes = nil
            trackStates = nil
            trackNames = nil
            markers = nil
        }
    }

    mutating func switchSequence(to id: UUID) {
        guard id != currentSequenceID,
              var list = otherSequences,
              let index = list.firstIndex(where: { $0.id == id }) else { return }
        let target = list.remove(at: index)
        list.append(snapshotActiveSequence())
        otherSequences = list.isEmpty ? nil : list
        restoreActiveSequence(from: target)
    }

    mutating func renameActiveSequence(to newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 48 else { return }
        if activeSequenceID == nil { activeSequenceID = currentSequenceID }
        activeSequenceName = trimmed
    }

    mutating func deleteActiveSequence() {
        guard var list = otherSequences, !list.isEmpty else { return }
        let next = list.removeFirst()
        otherSequences = list.isEmpty ? nil : list
        restoreActiveSequence(from: next)
    }

    @discardableResult
    mutating func saveSnapshot(name: String) -> ProjectSnapshot {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = trimmed.isEmpty ? "快照 \((snapshots?.count ?? 0) + 1)" : String(trimmed.prefix(48))
        let snap = ProjectSnapshot(
            name: label,
            createdAt: Date(),
            clips: clips,
            captions: captions,
            timelineLanes: timelineLanes,
            trackStates: trackStates,
            trackNames: trackNames,
            canvas: canvas,
            markers: markers,
            captionStyle: captionStyle,
            overlays: overlays,
            autoDuckBGM: autoDuckBGM
        )
        var list = snapshots ?? []
        list.insert(snap, at: 0)
        if list.count > 30 { list = Array(list.prefix(30)) }
        snapshots = list
        return snap
    }

    @discardableResult
    mutating func restoreSnapshot(id: UUID) -> Bool {
        guard let snap = snapshots?.first(where: { $0.id == id }) else { return false }
        clips = snap.clips
        captions = snap.captions
        timelineLanes = snap.timelineLanes
        trackStates = snap.trackStates
        trackNames = snap.trackNames
        canvas = snap.canvas
        markers = snap.markers
        captionStyle = snap.captionStyle
        overlays = snap.overlays
        autoDuckBGM = snap.autoDuckBGM
        return true
    }

    mutating func deleteSnapshot(id: UUID) {
        snapshots?.removeAll { $0.id == id }
        if snapshots?.isEmpty == true { snapshots = nil }
    }

    private func snapshotActiveSequence() -> TimelineSequence {
        TimelineSequence(
            id: currentSequenceID,
            name: currentSequenceName,
            clips: clips,
            captions: captions,
            timelineLanes: timelineLanes,
            trackStates: trackStates,
            trackNames: trackNames,
            canvas: canvas,
            markers: markers,
            captionStyle: captionStyle,
            overlays: overlays,
            designStyle: designStyle,
            autoDuckBGM: autoDuckBGM
        )
    }

    private mutating func restoreActiveSequence(from sequence: TimelineSequence) {
        activeSequenceID = sequence.id
        activeSequenceName = sequence.name
        clips = sequence.clips
        captions = sequence.captions
        timelineLanes = sequence.timelineLanes
        trackStates = sequence.trackStates
        trackNames = sequence.trackNames
        canvas = sequence.canvas
        markers = sequence.markers
        captionStyle = sequence.captionStyle
        overlays = sequence.overlays
        designStyle = sequence.designStyle
        autoDuckBGM = sequence.autoDuckBGM
    }

    private static func validate(_ project: Self) throws -> Self {
        guard project.clips.allSatisfy(\.isValid), Set(project.clips.map(\.id)).count == project.clips.count,
              (project.captions ?? []).allSatisfy(\.isValid), (project.media ?? []).allSatisfy(\.isValid),
              (project.transcripts ?? []).allSatisfy(\.isValid),
              (project.canvas?.isValid ?? true),
              (project.captionStyle?.isValid ?? true),
              (project.overlays ?? []).allSatisfy(\.isValid),
              (project.designStyle?.isValid ?? true),
              (project.markers ?? []).allSatisfy(\.isValid),
              Set((project.markers ?? []).map(\.id)).count == (project.markers ?? []).count,
              (project.otherSequences ?? []).allSatisfy(\.isValid),
              (project.writingDocs ?? []).count <= 120,
              (project.writingDocs ?? []).allSatisfy(\.isValid),
              (project.snapshots ?? []).count <= 30,
              (project.snapshots ?? []).allSatisfy(\.isValid),
              (project.chatHistory ?? []).count <= 400, (project.chatHistory ?? []).allSatisfy(\.isValid),
              (project.chatSessions ?? []).count <= 40, (project.chatSessions ?? []).allSatisfy(\.isValid),
              (project.trackNames ?? [:]).values.allSatisfy({ !$0.isEmpty && $0.count <= 48 }),
              Set((project.mediaBins ?? []).map(\.id)).count == (project.mediaBins ?? []).count,
              (project.timelineLanes ?? []).union((project.trackStates ?? [:]).keys).union((project.trackNames ?? [:]).keys)
                .allSatisfy({ (-32...32).contains($0) && $0 != 0 }) else {
            throw EditError.unsupportedProject
        }
        return project
    }

    static func load(_ url: URL) throws -> Self {
        let metadata = try url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
        guard url.pathExtension.lowercased() == packageExtension,
              metadata.isDirectory == true, metadata.isSymbolicLink != true else { throw EditError.unsupportedProject }
        let timeline = url.appendingPathComponent("Timeline", isDirectory: true)
        let media = url.appendingPathComponent("Media", isDirectory: true)
        for directory in [timeline, media] {
            let info = try directory.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
            guard info.isDirectory == true, info.isSymbolicLink != true else { throw EditError.unsupportedProject }
        }
        let chatURL = url.appendingPathComponent("Chats", isDirectory: true).appendingPathComponent("conversation.json")
        let chatData = FileManager.default.fileExists(atPath: chatURL.path) ? (try? readComponent(chatURL)) : nil
        return try decodePackage(manifest: readComponent(url.appendingPathComponent("project.json")),
                                 timeline: readComponent(timeline.appendingPathComponent("timeline.json")),
                                 media: readComponent(media.appendingPathComponent("catalog.json")),
                                 chats: chatData)
    }

    static func read(_ wrapper: FileWrapper) throws -> Self {
        guard wrapper.isDirectory else { throw EditError.unsupportedProject }
        let children = wrapper.fileWrappers
        guard let timeline = children?["Timeline"], timeline.isDirectory,
              let media = children?["Media"], media.isDirectory else { throw EditError.unsupportedProject }
        let chatData: Data? = if let chats = children?["Chats"], chats.isDirectory,
                                 let file = chats.fileWrappers?["conversation.json"] {
            try? readComponent(file)
        } else {
            nil
        }
        return try decodePackage(manifest: readComponent(children?["project.json"]),
                                 timeline: readComponent(timeline.fileWrappers?["timeline.json"]),
                                 media: readComponent(media.fileWrappers?["catalog.json"]),
                                 chats: chatData)
    }

    private static func readComponent(_ url: URL) throws -> Data {
        let info = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true,
              let size = info.fileSize, size <= maxComponentSize else { throw EditError.unsupportedProject }
        return try Data(contentsOf: url)
    }

    private static func readComponent(_ wrapper: FileWrapper?) throws -> Data {
        guard let wrapper, wrapper.isRegularFile, let data = wrapper.regularFileContents,
              data.count <= maxComponentSize else { throw EditError.unsupportedProject }
        return data
    }

    private static func decodePackage(manifest: Data, timeline: Data, media: Data, chats: Data? = nil) throws -> Self {
        let decoder = JSONDecoder()
        let header = try decoder.decode(Manifest.self, from: manifest)
        guard header.format == Self.manifest.format, header.version == Self.manifest.version else {
            throw EditError.unsupportedProject
        }
        let content = try decoder.decode(TimelineContent.self, from: timeline)
        let catalog = try decoder.decode(MediaCatalog.self, from: media)
        var document = Self()
        document.clips = content.clips
        document.captions = content.captions
        document.timelineLanes = content.lanes
        document.trackStates = content.tracks
        document.transcripts = content.transcripts
        document.trackNames = content.trackNames
        document.canvas = content.canvas
        document.markers = content.markers
        document.captionStyle = content.captionStyle
        document.overlays = content.overlays
        document.designStyle = content.designStyle
        document.autoDuckBGM = content.autoDuckBGM
        document.activeSequenceID = content.activeSequenceID
        document.activeSequenceName = content.activeSequenceName
        document.otherSequences = content.otherSequences
        document.writingDocs = content.writingDocs
        document.snapshots = content.snapshots
        document.media = catalog.items
        document.mediaBins = catalog.bins
        if let chats, let decodedChats = try? decoder.decode(ChatLog.self, from: chats) {
            document.chatHistory = decodedChats.messages
            document.chatSessions = decodedChats.sessions
        }
        return try validate(document)
    }

    func package(preserving existing: FileWrapper? = nil) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        func component<T: Encodable>(_ value: T) throws -> FileWrapper {
            let data = try encoder.encode(value)
            guard data.count <= Self.maxComponentSize else { throw EditError.unsupportedProject }
            return FileWrapper(regularFileWithContents: data)
        }
        func children(_ wrapper: FileWrapper?) -> [String: FileWrapper] {
            guard let wrapper, wrapper.isDirectory else { return [:] }
            return wrapper.fileWrappers ?? [:]
        }
        var root = children(existing)
        var timeline = children(root["Timeline"])
        var mediaEntries = children(root["Media"])
        root["project.json"] = try component(Self.manifest)
        timeline["timeline.json"] = try component(TimelineContent(
            clips: clips, captions: captions, lanes: timelineLanes,
            tracks: trackStates, transcripts: transcripts, trackNames: trackNames,
            canvas: canvas == .landscape1080p ? nil : canvas,
            markers: (markers?.isEmpty == false) ? markers : nil,
            captionStyle: captionStyle == .standard ? nil : captionStyle,
            overlays: (overlays?.isEmpty == false) ? overlays : nil,
            designStyle: designStyle,
            autoDuckBGM: autoDuckBGM == true ? true : nil,
            activeSequenceID: (otherSequences?.isEmpty == false || activeSequenceName != nil) ? currentSequenceID : nil,
            activeSequenceName: activeSequenceName,
            otherSequences: (otherSequences?.isEmpty == false) ? otherSequences : nil,
            writingDocs: (writingDocs?.isEmpty == false) ? writingDocs : nil,
            snapshots: (snapshots?.isEmpty == false) ? snapshots : nil
        ))
        mediaEntries["catalog.json"] = try component(MediaCatalog(items: media, bins: mediaBins))
        root["Timeline"] = FileWrapper(directoryWithFileWrappers: timeline)
        root["Media"] = FileWrapper(directoryWithFileWrappers: mediaEntries)
        if (chatHistory?.isEmpty == false) || (chatSessions?.isEmpty == false) {
            var chats = children(root["Chats"])
            chats["conversation.json"] = try component(ChatLog(
                messages: Array((chatHistory ?? []).suffix(400)),
                sessions: (chatSessions?.isEmpty == false) ? Array((chatSessions ?? []).suffix(40)) : nil
            ))
            root["Chats"] = FileWrapper(directoryWithFileWrappers: chats)
        } else {
            root.removeValue(forKey: "Chats")
        }
        return FileWrapper(directoryWithFileWrappers: root)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        try package(preserving: configuration.existingFile)
    }
}

private extension TimelineSequence {
    var canvasSafe: CanvasSettings { canvas ?? .landscape1080p }
}
