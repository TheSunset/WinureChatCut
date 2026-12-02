import AVFoundation
import Foundation

@main
enum Smoke {
    @MainActor
    static func main() async throws {
        guard CommandLine.arguments.count == 5 else { throw CocoaError(.fileNoSuchFile) }
        let redURL = URL(fileURLWithPath: CommandLine.arguments[1]).absoluteURL
        let blueURL = URL(fileURLWithPath: CommandLine.arguments[2]).absoluteURL
        let root = URL(fileURLWithPath: CommandLine.arguments[3], isDirectory: true).absoluteURL
        let image = URL(fileURLWithPath: CommandLine.arguments[4]).absoluteURL
        let files = FileManager.default
        try files.createDirectory(at: root, withIntermediateDirectories: true)

        var red = try await Timeline.inspect(redURL)
        red.start = 0.25
        red.end = 1.75
        red.fadeOut = 0.2
        var blue = try await Timeline.inspect(blueURL)
        blue.id = UUID()
        blue.end = 0.5
        blue.position = 0.5
        blue.lane = 2
        blue.zoom = 4
        blue.zoomEnd = 4.5
        var sound = red
        sound.id = UUID()
        sound.position = 0.25
        sound.end = 0.75
        sound.audioOnly = true
        sound.lane = -1
        sound.volume = 0.25
        let clips = [red, blue, sound]
        let caption = Caption(start: 0.5, end: 1.0, text: "Caption integration test")
        let captions = [caption]
        let still = try await StillImage.makeClip(from: image, seconds: 1, mediaRoot: root)
        precondition(still.length >= 0.96 && still.title == image.lastPathComponent)
        let timeline = try await Timeline.build(clips)
        precondition(timeline.sound.inputParameters.count == 2)
        precondition(timeline.picture.instructions.count >= 4)

        let video = root.appendingPathComponent("mixed.mp4")
        let audio = root.appendingPathComponent("mixed.m4a")
        try await timeline.export(to: video, captions: captions)
        try await timeline.export(to: video, captions: captions)
        try await timeline.export(to: audio, audioOnly: true)
        let result = AVURLAsset(url: video)
        let seconds = try await result.load(.duration).seconds
        let videoTracks = try await result.loadTracks(withMediaType: .video)
        let audioTracks = try await result.loadTracks(withMediaType: .audio)
        precondition(abs(seconds - 1.5) < 0.05 && videoTracks.count == 1 && audioTracks.count == 1)
        let onlyAudio = try await AVURLAsset(url: audio).loadTracks(withMediaType: .audio)
        precondition(onlyAudio.count == 1)
        var delayed = still
        delayed.position = 0.25
        let gaps = try await Timeline.build([delayed])
        try await gaps.export(to: root.appendingPathComponent("gap.mp4"))
        let restored = try Caption.readSRT(Caption.srt(captions))
        precondition(restored.count == 1 && restored[0].text == caption.text)
        let xml = try await FinalCutExport.render(clips)
        let fcp = try XMLDocument(xmlString: xml)
        let ranges = try fcp.nodes(forXPath: "//gap/asset-clip")
        precondition(ranges.count == 3)
        try xml.write(to: root.appendingPathComponent("mixed.fcpxml"), atomically: true, encoding: .utf8)

        var document = ProjectDocument()
        document.clips = clips
        document.captions = captions
        document.canvas = .portrait1080p
        document.captionStyle = CaptionStyle(preset: .varietyYellow, fontScale: 1.1, position: .bottom)
        document.autoDuckBGM = true
        document.markers = [TimelineMarker(time: 0.5, title: "高光切点")]
        document.chatHistory = [SavedChatMessage(user: true, provider: "antigravity", text: "测试对话持久化")]
        let mainSeqID = document.currentSequenceID
        try document.createSequence(named: "9:16 短视频粗剪", canvas: .portrait1080p, copyCurrent: true)
        document.clips.removeLast()
        precondition(document.sequenceSummaries.count == 2 && document.currentSequenceID != mainSeqID)
        document.switchSequence(to: mainSeqID)
        precondition(document.currentSequenceID == mainSeqID && document.clips == clips)
        let project = root.appendingPathComponent("demo.winurecut", isDirectory: true)
        try document.package().write(to: project, options: .atomic, originalContentsURL: nil)
        let reopened = try ProjectDocument.load(project)
        precondition(reopened.clips == clips && reopened.captions == captions)
        precondition(reopened.effectiveCanvas == .portrait1080p && reopened.markers?.count == 1 && reopened.chatHistory?.count == 1)
        precondition(reopened.effectiveCaptionStyle.preset == .varietyYellow && reopened.autoDuckBGM == true)
        precondition(reopened.sequenceSummaries.count == 2)

        // Verify 9:16 portrait StudioVideoCompositor (CoreImage filter + vertical blur fill + WYSIWYG styled captions + BGM auto-duck)
        var fastRed = red
        fastRed.speed = 2.0
        fastRed.colorFilter = .cinematicTealOrange
        fastRed.verticalBlurFill = true
        var duckedBed = sound
        duckedBed.id = UUID()
        duckedBed.position = 0
        duckedBed.start = 0
        duckedBed.end = 0.75
        let styledCue = Caption(start: 0.1, end: 0.6, text: "竖屏花字与高斯模糊背景测试")
        let styledCaptionStyle = CaptionStyle(
            preset: .varietyYellow, fontScale: 1.1, position: .bottom, animation: .pop, textColor: .yellow
        )
        let portraitTimeline = try await Timeline.build(
            [fastRed, duckedBed],
            canvas: .portrait1080p,
            captions: [styledCue],
            captionStyle: styledCaptionStyle,
            autoDuckBGM: true
        )
        let portraitOut = root.appendingPathComponent("portrait.mp4")
        try await portraitTimeline.export(to: portraitOut, captions: [styledCue], captionStyle: styledCaptionStyle)
        let portraitTracks = try await AVURLAsset(url: portraitOut).loadTracks(withMediaType: .video)
        let portraitSize = try await portraitTracks[0].load(.naturalSize)
        precondition(Int(portraitSize.width) == 1080 && Int(portraitSize.height) == 1920)

        // Verify smart sentence grouping + cross-track ripple cut + place_media / filter / caption_style / auto_duck proposal actions
        let sampleTranscript = TimedTranscript(source: redURL, segments: [
            .init(start: 0.0, end: 0.2, text: "大家"),
            .init(start: 0.22, end: 0.45, text: "好，"),
            .init(start: 0.5, end: 0.9, text: "欢迎来到新版本")
        ])
        let grouped = sampleTranscript.groupedTimelineSentences(for: Clip(url: redURL, duration: 2, start: 0, end: 2, position: 0, lane: 1))
        precondition(grouped.count == 2 && grouped[0].text == "大家好" && grouped[1].text == "欢迎来到新版本")
        precondition(abs(grouped[0].end - 0.45) < 0.001 && abs(grouped[1].start - 0.5) < 0.001)

        let rippleClip = Clip(url: redURL, duration: 2, start: 0, end: 2, position: 0, lane: 1)
        let bRoll = Clip(url: blueURL, duration: 2, start: 0, end: 0.6, position: 1.2, lane: 2)
        let initialCues = [Caption(start: 0.1, end: 0.4, text: "开头"), Caption(start: 1.2, end: 1.8, text: "结尾")]
        let rippleSig = try EditProposal.signature([rippleClip, bRoll], initialCues)
        let rippleProposal = EditProposal(fingerprint: rippleSig, operations: [
            .init(action: .cutRanges, clipID: rippleClip.id, ranges: [CutRange(start: 0.5, end: 1.0)], ripple: true, rippleAllTracks: true)
        ])
        let (rippledClips, rippledCues) = try rippleProposal.apply(to: [rippleClip, bRoll], captions: initialCues)
        let shiftedBRoll = rippledClips.first { $0.id == bRoll.id }
        precondition(rippledClips.count == 3 && abs((shiftedBRoll?.position ?? 0) - 0.7) < 0.001)
        precondition(rippledCues.count == 2 && abs(rippledCues[1].start - 0.7) < 0.001)

        var poolDoc = ProjectDocument()
        var poolSource = blue
        poolSource.id = UUID()
        poolSource.title = "产品特写镜头"
        poolDoc.media = [poolSource]
        poolDoc.clips = [rippleClip]
        let poolSig = try EditProposal.signature(poolDoc.clips, [])
        let studioProposal = EditProposal(fingerprint: poolSig, operations: [
            .init(action: .placeMedia, mediaName: "产品特写镜头", placement: "overwrite", start: 0, end: 0.5, position: 0.5, lane: 2),
            .init(action: .filter, clipID: rippleClip.id, colorFilter: ColorFilterPreset.warmVintage.rawValue, verticalBlurFill: true),
            .init(action: .captionStyle, stylePreset: CaptionStyle.Preset.neonGlow.rawValue, fontScale: 1.2, verticalPosition: CaptionStyle.VerticalPosition.middle.rawValue, animation: CaptionStyle.Animation.karaoke.rawValue, textColor: CaptionStyle.TextColor.cyan.rawValue),
            .init(action: .autoDuck, enabled: true)
        ])
        let updatedPoolDoc = try studioProposal.apply(to: poolDoc)
        precondition(updatedPoolDoc.clips.count == 2 && updatedPoolDoc.clips.contains(where: { $0.track == 2 }))
        precondition(updatedPoolDoc.clips.first(where: { $0.id == rippleClip.id })?.colorFilter == .warmVintage)
        precondition(updatedPoolDoc.effectiveCaptionStyle.preset == CaptionStyle.Preset.neonGlow
                     && updatedPoolDoc.effectiveCaptionStyle.effectiveAnimation == .karaoke
                     && updatedPoolDoc.effectiveCaptionStyle.effectiveTextColor == .cyan
                     && updatedPoolDoc.autoDuckBGM == true)

        let sheet = try await MediaAnalysis.inspectFrames(in: rippleClip, count: 3, outputDirectory: root)
        precondition(!sheet.pngData.isEmpty && sheet.frames.count == 3)
        _ = try await MediaAnalysis.detectSilences(in: rippleClip)
        _ = try await MediaAnalysis.detectSceneCuts(in: rippleClip)

        let signature = try EditProposal.signature(clips, captions)
        let proposal = EditProposal(fingerprint: signature, operations: [
            .init(action: .move, clipID: blue.id, position: 0.25, lane: 3)
        ])
        let (edited, _) = try proposal.apply(to: clips, captions: captions)
        precondition(edited[1].track == 3)
        precondition((try? proposal.apply(to: edited, captions: captions)) == nil)

        let bytes = try Data(contentsOf: redURL)
        let src = "/media/uploads/a.mp4"
        let timelineData: [String: Any] = [
            "id": "t1", "fps": 30, "trackOrder": ["V1"], "items": [
                ["kind": "video", "track": "V1", "src": src, "startFrame": 0, "durationInFrames": 30]
            ]
        ]
        let doc: [String: Any] = ["activeTimelineId": "t1", "timelines": [timelineData]]
        let legacy = root.appendingPathComponent("legacy.ccproj.json")
        try JSONSerialization.data(withJSONObject: [
            "format": "openchatcut-project@1", "doc": doc, "media": [
                ["src": src, "name": "red.mp4", "dataBase64": bytes.base64EncodedString(), "bytes": bytes.count]
            ]
        ]).write(to: legacy)
        let stream = root.appendingPathComponent("stream.ccproj")
        let records: [[String: Any]] = [
            ["format": "openchatcut-project@2", "type": "manifest", "doc": doc],
            ["type": "media-start", "src": src, "name": "../a.mp4", "bytes": bytes.count],
            ["type": "media-chunk", "data": bytes.base64EncodedString()],
            ["type": "media-end", "src": src]
        ]
        var data = Data()
        for entry in records { data.append(try JSONSerialization.data(withJSONObject: entry)); data.append(10) }
        try data.write(to: stream)
        for fixture in [legacy, stream] {
            let imported = try LegacyEdit.load(fixture, mediaRoot: root)
            guard let media = imported.media[src] else { throw CocoaError(.fileReadCorruptFile) }
            let decoded = try Data(contentsOf: media)
            precondition(decoded == bytes && imported.items.count == 1 && imported.fps == 30)
        }
        print("Verified mixed visual/audio tracks, captioned MP4, M4A, SRT, FCPXML structure, proposals, and both project readers")
    }
}
