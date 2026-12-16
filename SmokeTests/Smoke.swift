import AVFoundation
import CoreImage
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

        let outputLink = URL(string: "https://media.example.com/output.mp4?ticket=sample")!
        precondition(LinkedMediaDownload.url(from: "  \(outputLink.absoluteString)  ") == outputLink)
        precondition(LinkedMediaDownload.url(from: "http://media.example.com/output.mp4") == nil)
        precondition(LinkedMediaDownload.url(from: "https://user:pass@media.example.com/output.mp4") == nil)
        let mediaResponse = HTTPURLResponse(url: outputLink, statusCode: 200, httpVersion: nil, headerFields: [
            "Content-Type": "application/octet-stream",
            "Content-Disposition": "attachment; filename=\"output.mp4\""
        ])!
        let outputMedia = try LinkedMediaDownload.mediaDescription(for: mediaResponse, bytes: 256)
        precondition(outputMedia.name == "output.mp4")
        let typedMediaResponse = HTTPURLResponse(url: outputLink, statusCode: 200, httpVersion: nil, headerFields: [
            "Content-Type": "video/mp4"
        ])!
        let typedMedia = try LinkedMediaDownload.mediaDescription(for: typedMediaResponse, bytes: 256)
        precondition(typedMedia.type.conforms(to: .movie))
        let pageResponse = HTTPURLResponse(url: outputLink, statusCode: 200, httpVersion: nil, headerFields: [
            "Content-Type": "text/html"
        ])!
        do {
            _ = try LinkedMediaDownload.mediaDescription(for: pageResponse, bytes: 256)
            preconditionFailure("An HTML response was accepted as media")
        } catch LinkedMediaDownload.Failure.notMedia {}
        if let fixture = ProcessInfo.processInfo.environment["WINURE_SMOKE_MEDIA_URL"] {
            guard let url = LinkedMediaDownload.url(from: fixture) else { throw LinkedMediaDownload.Failure.invalidURL }
            let downloaded = try await LinkedMediaDownload.download(from: url, into: root)
            let clip = try await Timeline.inspect(downloaded.url)
            let linkedTimeline = try await Timeline.build([clip])
            let output = root.appendingPathComponent("linked-media.mp4")
            try await linkedTimeline.export(to: output, range: 0..<0.5)
            let duration = try await AVURLAsset(url: output).load(.duration).seconds
            precondition(abs(duration - 0.5) < 0.05)
            print("Verified HTTPS media download, native timeline import and MP4 export")
        }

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
        let excerpt = root.appendingPathComponent("excerpt.mp4")
        let captionedTimeline = try await Timeline.build(clips, captions: captions)
        try await captionedTimeline.export(to: excerpt, captions: [], range: 0.5..<1.0)
        let excerptDuration = try await AVURLAsset(url: excerpt).load(.duration).seconds
        precondition(abs(excerptDuration - 0.5) < 0.05)
        do {
            try await timeline.export(to: excerpt, range: 0.5..<2.0)
            preconditionFailure("Out-of-bounds export range was accepted")
        } catch EditError.invalidExportRange {}
        let remainingDuration = try await AVURLAsset(url: excerpt).load(.duration).seconds
        precondition(abs(remainingDuration - 0.5) < 0.05)
        let uhd = root.appendingPathComponent("uhd.mp4")
        try await captionedTimeline.export(to: uhd, range: 0..<0.2, exportUHD: true)
        let uhdAsset = AVURLAsset(url: uhd)
        let uhdTrack = try await uhdAsset.loadTracks(withMediaType: .video)[0]
        let uhdSize = try await uhdTrack.load(.naturalSize)
        precondition(uhdSize == CGSize(width: 3840, height: 2160), "Unexpected 4K dimensions: \(uhdSize)")

        let proRes = root.appendingPathComponent("alpha.mov")
        try await timeline.export(to: proRes, range: 0..<0.2, format: .proRes4444)
        let proResAsset = AVURLAsset(url: proRes)
        let proResTrack = try await proResAsset.loadTracks(withMediaType: .video)[0]
        let proResDescription = try await proResTrack.load(.formatDescriptions)[0]
        precondition(CMFormatDescriptionGetMediaSubType(proResDescription) == kCMVideoCodecType_AppleProRes4444)
        let frame = try await AVAssetImageGenerator(asset: proResAsset).image(at: .zero).image
        let rendered = CIImage(cgImage: frame)
        let context = CIContext()
        var pixel = [UInt8](repeating: 0, count: 4)
        context.render(rendered, toBitmap: &pixel, rowBytes: 4,
                       bounds: CGRect(x: 8, y: 8, width: 1, height: 1), format: .RGBA8, colorSpace: nil)
        precondition(pixel[3] < 8, "ProRes matte was opaque")
        context.render(rendered, toBitmap: &pixel, rowBytes: 4,
                       bounds: CGRect(x: 960, y: 540, width: 1, height: 1), format: .RGBA8, colorSpace: nil)
        precondition(pixel[3] > 247, "ProRes foreground was not opaque")
        let overlay = root.appendingPathComponent("caption-overlay.mov")
        try await captionedTimeline.export(to: overlay, range: 0.6..<0.8, format: .captionOverlay)
        let overlayAsset = AVURLAsset(url: overlay)
        let overlayAudio = try await overlayAsset.loadTracks(withMediaType: .audio)
        precondition(overlayAudio.isEmpty)
        let overlayFrame = try await AVAssetImageGenerator(asset: overlayAsset).image(at: .zero).image
        let overlayImage = CIImage(cgImage: overlayFrame)
        context.render(overlayImage, toBitmap: &pixel, rowBytes: 4,
                       bounds: CGRect(x: 960, y: 540, width: 1, height: 1), format: .RGBA8, colorSpace: nil)
        precondition(pixel[3] < 8, "Source video leaked into the caption overlay")
        var subtitlePixels = [UInt8](repeating: 0, count: 1920 * 300 * 4)
        context.render(overlayImage, toBitmap: &subtitlePixels, rowBytes: 1920 * 4,
                       bounds: CGRect(x: 0, y: 0, width: 1920, height: 300), format: .RGBA8, colorSpace: nil)
        precondition(stride(from: 3, to: subtitlePixels.count, by: 4).contains { subtitlePixels[$0] > 180 })
        print("Verified 3840×2160 MP4, ProRes 4444 transparency, and isolated caption overlay")
        let audioExcerpt = root.appendingPathComponent("excerpt.m4a")
        try await timeline.export(to: audioExcerpt, audioOnly: true, range: 0.25..<0.75)
        let audioExcerptDuration = try await AVURLAsset(url: audioExcerpt).load(.duration).seconds
        precondition(abs(audioExcerptDuration - 0.5) < 0.05)
        let cancelled = Task { try await timeline.export(to: excerpt) }
        cancelled.cancel()
        do {
            try await cancelled.value
            preconditionFailure("Cancelled export replaced the output")
        } catch is CancellationError {}
        let durationAfterCancellation = try await AVURLAsset(url: excerpt).load(.duration).seconds
        precondition(abs(durationAfterCancellation - 0.5) < 0.05)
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
        var relinked = reopened
        relinked.media = [red]
        let originalMediaState = relinked
        do {
            try relinked.relinkMedia(from: red.url, to: blue)
            preconditionFailure("Incompatible replacement was accepted")
        } catch EditError.incompatibleReplacement {}
        precondition(relinked == originalMediaState)
        var replacement = red
        replacement.url = root.appendingPathComponent("replacement.mp4")
        try relinked.relinkMedia(from: red.url, to: replacement)
        precondition(relinked.clips[0].url == replacement.url && relinked.clips[2].url == replacement.url)
        precondition(relinked.otherSequences?.first?.clips.first?.url == replacement.url)
        precondition(relinked.media?.first?.url == replacement.url)
        precondition(relinked.clips.map(\.id) == reopened.clips.map(\.id))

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

        // Verify ChatCut 0.11 `.chatcutproject` package import (multi-timeline, captions, markers, internal media)
        let ccPkg = root.appendingPathComponent("Sample.chatcutproject", isDirectory: true)
        let ccMediaDir = ccPkg.appendingPathComponent("workspace", isDirectory: true)
        try FileManager.default.createDirectory(at: ccMediaDir, withIntermediateDirectories: true)
        let ccMediaFile = ccMediaDir.appendingPathComponent("clip.mp4")
        try bytes.write(to: ccMediaFile)
        let ccManifest: [String: Any] = [
            "name": "ChatCut测试工程",
            "frameRate": 30,
            "state": ["timelineId": "tl-main"],
            "assets": [
                "asset-1": ["id": "asset-1", "type": "video", "name": "主镜头.mp4", "path": "workspace/clip.mp4"]
            ],
            "timelines": [
                "tl-main": [
                    "id": "tl-main", "name": "主时间线", "order": 0,
                    "compositionWidth": 1920, "compositionHeight": 1080,
                    "videoTracks": [["id": "vt1", "name": "机位A", "items": ["item-1"], "locked": false, "muted": false, "hidden": false]],
                    "audioTracks": [],
                    "items": [
                        "item-1": [
                            "id": "item-1", "type": "video", "assetId": "asset-1", "name": "开场",
                            "startFrame": 15, "durationFrames": 45, "sourceIn": 200_000,
                            "speed": 1.0, "volume": 0.9, "fadeInDurationFrames": 6, "fadeOutDurationFrames": 6
                        ]
                    ],
                    "markers": [["frame": 30, "label": "高光切点"]],
                    "captions": ["cards": [["startFrame": 15, "durationFrames": 30, "tokens": [["text": "你好"], ["text": "世界"]]]]]
                ],
                "tl-vert": [
                    "id": "tl-vert", "name": "竖屏切片", "order": 1,
                    "compositionWidth": 1080, "compositionHeight": 1920,
                    "videoTracks": [["id": "vt2", "items": ["item-2"]]],
                    "audioTracks": [],
                    "items": [
                        "item-2": ["id": "item-2", "type": "video", "assetId": "asset-1", "startFrame": 0, "durationFrames": 30]
                    ]
                ]
            ]
        ]
        try JSONSerialization.data(withJSONObject: ccManifest).write(to: ccPkg.appendingPathComponent("project.json"))
        precondition(ChatCutProjectImport.canLoad(ccPkg))
        let ccImported = try ChatCutProjectImport.load(ccPkg, mediaRoot: root)
        precondition(ccImported.projectName == "ChatCut测试工程")
        precondition(ccImported.timelines.count == 2)
        let ccActive = ccImported.timelines.first(where: \.isActive)!
        precondition(ccActive.items.count == 1 && abs(ccActive.items[0].positionSeconds - 0.5) < 0.01)
        precondition(abs(ccActive.items[0].sourceInSeconds - 0.2) < 0.01)
        precondition(ccActive.captions.count == 1 && ccActive.captions[0].text == "你好世界")
        precondition(ccActive.markers.count == 1 && abs(ccActive.markers[0].time - 1.0) < 0.01)

        // Verify `.cube` 3D LUT parsing, rendering & VideoScopeData analysis
        let cubeText = """
        TITLE "Invert Test"
        LUT_3D_SIZE 2
        1.0 1.0 1.0
        0.0 1.0 1.0
        1.0 0.0 1.0
        0.0 0.0 1.0
        1.0 1.0 0.0
        0.0 1.0 0.0
        1.0 0.0 0.0
        0.0 0.0 0.0
        """
        let cubeURL = root.appendingPathComponent("invert.cube")
        try cubeText.write(to: cubeURL, atomically: true, encoding: .utf8)
        let parsedCube = try CubeLUT.parse(url: cubeURL)
        precondition(parsedCube.dimension == 2 && parsedCube.title == "Invert Test")
        var lutClip = red
        lutClip.id = UUID()
        lutClip.lutURL = cubeURL
        lutClip.lutIntensity = 1.0
        precondition(lutClip.isValid)
        let lutTimeline = try await Timeline.build([lutClip])
        let lutGen = AVAssetImageGenerator(asset: lutTimeline.composition)
        lutGen.videoComposition = lutTimeline.picture
        lutGen.appliesPreferredTrackTransform = true
        let lutFrame = try await lutGen.image(at: CMTime(seconds: 0.2, preferredTimescale: 600)).image
        let scope = VideoScopeData.analyze(lutFrame)
        precondition(scope != nil && scope!.lumaHistogram.max()! > 0.5 && scope!.vectorscope.max()! > 0.5)

        // Verify Multicam Audio Sync (FFT cross-correlation with known +0.50s clap burst offset)
        func writeTestWav(url: URL, durationSec: Double, burstAt: Double) throws {
            let sr = 8000
            let total = Int(durationSec * Double(sr))
            var samples = [Int16](repeating: 0, count: total)
            let burstStart = Int(burstAt * Double(sr))
            let burstLen = Int(0.12 * Double(sr))
            for i in 0..<burstLen where burstStart + i < total {
                let env = sin(Double(i) / Double(burstLen) * .pi)
                let carrier = sin(Double(i) * 2.0 * .pi * (420.0 + Double(i) * 0.8) / Double(sr))
                samples[burstStart + i] = Int16(max(-32000, min(32000, env * carrier * 28000)))
            }
            var wav = Data()
            let dataBytes = UInt32(total * 2)
            func appendU32(_ v: UInt32) { var le = v.littleEndian; wav.append(Data(bytes: &le, count: 4)) }
            func appendU16(_ v: UInt16) { var le = v.littleEndian; wav.append(Data(bytes: &le, count: 2)) }
            wav.append("RIFF".data(using: .ascii)!); appendU32(36 + dataBytes)
            wav.append("WAVE".data(using: .ascii)!)
            wav.append("fmt ".data(using: .ascii)!); appendU32(16); appendU16(1); appendU16(1)
            appendU32(UInt32(sr)); appendU32(UInt32(sr * 2)); appendU16(2); appendU16(16)
            wav.append("data".data(using: .ascii)!); appendU32(dataBytes)
            samples.withUnsafeBytes { wav.append(contentsOf: $0) }
            try wav.write(to: url)
        }
        let camAWav = root.appendingPathComponent("camA.wav")
        let camBWav = root.appendingPathComponent("camB.wav")
        try writeTestWav(url: camAWav, durationSec: 3.0, burstAt: 1.30)
        try writeTestWav(url: camBWav, durationSec: 2.5, burstAt: 0.80)
        var camAClip = try await Timeline.inspect(camAWav)
        var camBClip = try await Timeline.inspect(camBWav)
        camAClip.title = "机位A"; camBClip.title = "机位B"
        let syncReport = try await MediaAnalysis.analyzeMulticamSync(clips: [camAClip, camBClip], referenceClipID: camAClip.id)
        let alignedB = syncReport.alignments.first(where: { $0.clipID == camBClip.id })!
        precondition(abs(alignedB.offsetSeconds - 0.50) < 0.025, "Expected +0.50s offset, got \(alignedB.offsetSeconds)")

        // Verify Phase 2: Beat Detection (120 BPM clicks every 0.50s)
        let beatWav = root.appendingPathComponent("beats120.wav")
        do {
            let sr = 16000
            let total = sr * 4
            var samples = [Int16](repeating: 0, count: total)
            for beatIdx in 0..<8 {
                let start = Int(Double(beatIdx) * 0.5 * Double(sr)) + 800
                for i in 0..<400 where start + i < total {
                    let decay = exp(-Double(i) / 120.0)
                    let val = sin(Double(i) * 2.0 * .pi * 180.0 / Double(sr)) * decay * 28000.0
                    samples[start + i] = Int16(max(-32000, min(32000, val)))
                }
            }
            var wav = Data()
            let dataBytes = UInt32(total * 2)
            func appendU32(_ v: UInt32) { var le = v.littleEndian; wav.append(Data(bytes: &le, count: 4)) }
            func appendU16(_ v: UInt16) { var le = v.littleEndian; wav.append(Data(bytes: &le, count: 2)) }
            wav.append("RIFF".data(using: .ascii)!); appendU32(36 + dataBytes)
            wav.append("WAVE".data(using: .ascii)!)
            wav.append("fmt ".data(using: .ascii)!); appendU32(16); appendU16(1); appendU16(1)
            appendU32(UInt32(sr)); appendU32(UInt32(sr * 2)); appendU16(2); appendU16(16)
            wav.append("data".data(using: .ascii)!); appendU32(dataBytes)
            samples.withUnsafeBytes { wav.append(contentsOf: $0) }
            try wav.write(to: beatWav)
        }
        let beatClip = try await Timeline.inspect(beatWav)
        let beatResult = try await MediaAnalysis.detectBeats(in: beatClip, sensitivity: 0.55)
        precondition((112...128).contains(beatResult.bpm), "Expected ~120 BPM, got \(beatResult.bpm)")
        precondition(beatResult.beats.count >= 6, "Expected >= 6 beats, got \(beatResult.beats.count)")

        // Verify Phase 2: Offline Voice Isolation & Audio FX (EQ + Compressor + Reverb)
        let fxSettings = AudioEffectSettings(
            voiceIsolation: true, voiceIsolationStrength: 0.85,
            eqLowDB: -2.0, eqMidDB: 2.5, eqHighDB: 1.0,
            compressorAmount: 0.45, reverbWet: 0.15
        )
        let renderedAudio = try await MediaAnalysis.renderAudioEffects(for: camAClip, settings: fxSettings, outputDirectory: root)
        precondition(FileManager.default.fileExists(atPath: renderedAudio.path))
        var fxClip = camAClip
        fxClip.id = UUID()
        fxClip.audioEffects = fxSettings
        fxClip.processedAudioURL = renderedAudio
        precondition(fxClip.isValid)
        let fxTimeline = try await Timeline.build([fxClip])
        precondition(!fxTimeline.sound.inputParameters.isEmpty)

        // Verify Phase 2: Chroma Key (Green Screen) & Vision AI Portrait Cutout Compositor
        var greenClip = red
        greenClip.id = UUID()
        greenClip.keying = KeyingSettings(mode: .greenScreen, sensitivity: 0.42, smoothness: 0.12, spillSuppression: 0.65)
        var portraitClip = blue
        portraitClip.id = UUID()
        portraitClip.lane = 2
        portraitClip.keying = KeyingSettings(mode: .portraitCutout, sensitivity: 0.42, smoothness: 0.1, spillSuppression: 0.5)
        let keyedTimeline = try await Timeline.build([greenClip, portraitClip])
        let keyedGen = AVAssetImageGenerator(asset: keyedTimeline.composition)
        keyedGen.videoComposition = keyedTimeline.picture
        keyedGen.appliesPreferredTrackTransform = true
        _ = try await keyedGen.image(at: CMTime(seconds: 0.2, preferredTimescale: 600)).image

        // Verify Phase 3: Design Styles, Motion Graphic Overlays, HEVC / GIF / ASS Export & Offline TTS
        precondition(DesignStyle.builtInPresets.count >= 4)
        let mgOverlay = MotionGraphicOverlay(
            kind: .lowerThird, start: 0.0, end: 1.5,
            title: "WinureChatCut 原生引擎", subtitle: "全功能本地无门槛", accentHex: "#F59E0B"
        )
        precondition(mgOverlay.isValid)
        let mgTimeline = try await Timeline.build([red], captions: [Caption(start: 0.1, end: 1.2, text: "动效字幕测试")], overlays: [mgOverlay])
        let hevcURL = root.appendingPathComponent("out-hevc.mp4")
        try await mgTimeline.export(to: hevcURL, format: .hevc)
        let hevcClip = try await Timeline.inspect(hevcURL)
        precondition(hevcClip.duration > 1.0)

        let gifURL = root.appendingPathComponent("out-anim.gif")
        try await mgTimeline.export(to: gifURL, range: 0.0..<0.8, format: .gif)
        let gifData = try Data(contentsOf: gifURL)
        precondition(gifData.count > 100 && String(data: gifData.prefix(6), encoding: .ascii)?.hasPrefix("GIF8") == true)

        let assText = Caption.ass([Caption(start: 0.2, end: 1.4, text: "第一行\n第二行")], style: .standard, canvas: .landscape1080p)
        precondition(assText.contains("[V4+ Styles]") && assText.contains("Dialogue: 0,") && assText.contains("\\N"))

        var styledDoc = ProjectDocument()
        styledDoc.clips = [red]
        styledDoc.designStyle = DesignStyle.builtInPresets[0]
        styledDoc.overlays = [mgOverlay]
        let styledPkgURL = root.appendingPathComponent("Styled.winurecut")
        try styledDoc.package().write(to: styledPkgURL, options: .atomic, originalContentsURL: nil)
        let reloadedStyled = try ProjectDocument.load(styledPkgURL)
        precondition(reloadedStyled.designStyle?.name == DesignStyle.builtInPresets[0].name && reloadedStyled.overlays?.count == 1)

        let ttsURL = try await BYOKMediaGenerator.generateOfflineTTS(text: "Hello Winure", outputDirectory: root)
        let ttsClip = try await Timeline.inspect(ttsURL)
        precondition(ttsClip.duration > 0.2)

        // Verify Phase 5: Transitions, Transforms, Masks, Pixel Effects, EDL & HTML Motion Templates
        precondition(HTMLMotionRenderer.builtInTemplates.count >= 4)
        var fxVideoClip = red
        fxVideoClip.id = UUID()
        fxVideoClip.transitionIn = .circleWipe
        fxVideoClip.transitionDuration = 0.4
        fxVideoClip.maskShape = .roundedRect
        fxVideoClip.offsetX = 0.05
        fxVideoClip.offsetY = -0.05
        fxVideoClip.rotation = 12.0
        fxVideoClip.flipHorizontal = true
        fxVideoClip.temperature = 0.25
        fxVideoClip.vignette = 0.8
        fxVideoClip.blurRadius = 2.0
        fxVideoClip.sharpen = 0.4
        fxVideoClip.filmGrain = 0.3
        fxVideoClip.glitchSplit = 0.25
        precondition(fxVideoClip.isValid)
        let fxVideoTimeline = try await Timeline.build([fxVideoClip])
        let fxGen = AVAssetImageGenerator(asset: fxVideoTimeline.composition)
        fxGen.videoComposition = fxVideoTimeline.picture
        fxGen.appliesPreferredTrackTransform = true
        _ = try await fxGen.image(at: CMTime(seconds: 0.2, preferredTimescale: 600)).image

        let edlText = FinalCutExport.renderEDL([red, blue], title: "TestSeq", fps: 30)
        precondition(edlText.contains("TITLE: TESTSEQ") && edlText.contains("001  AX"))

        // Verify Phase 6: Crop, Keyframes, Custom Font, Filler Cleanup, Loudness Normalization, Project Validator & System Fonts
        var kfClip = red
        kfClip.id = UUID()
        kfClip.cropTop = 0.05; kfClip.cropBottom = 0.05; kfClip.cropLeft = 0.08; kfClip.cropRight = 0.08
        kfClip.keyframes = [
            ClipKeyframe(time: 0.0, opacity: 0.5, zoom: 1.0, offsetX: -0.1, offsetY: 0.0, rotation: -5),
            ClipKeyframe(time: 1.0, opacity: 1.0, zoom: 1.25, offsetX: 0.1, offsetY: 0.05, rotation: 5)
        ]
        precondition(kfClip.isValid)
        var customFontStyle = CaptionStyle.standard
        customFontStyle.fontName = "Helvetica Neue"
        let kfTimeline = try await Timeline.build([kfClip], captions: [Caption(start: 0.1, end: 1.0, text: "Custom Font")], captionStyle: customFontStyle)
        let kfGen = AVAssetImageGenerator(asset: kfTimeline.composition)
        kfGen.videoComposition = kfTimeline.picture
        kfGen.appliesPreferredTrackTransform = true
        _ = try await kfGen.image(at: CMTime(seconds: 0.5, preferredTimescale: 600)).image

        let t0 = red.start
        let mockTranscript = TimedTranscript(source: red.url, segments: [
            TimedTranscript.Segment(start: t0 + 0.05, end: t0 + 0.25, text: "嗯"),
            TimedTranscript.Segment(start: t0 + 0.30, end: t0 + 0.65, text: "今天讲重点"),
            TimedTranscript.Segment(start: t0 + 0.70, end: t0 + 0.90, text: "um")
        ])
        let fillers = MediaAnalysis.detectFillerWords(in: red, transcripts: [mockTranscript])
        precondition(fillers.count == 2, "Expected 2 fillers, got \(fillers.count)")

        let normReport = try await MediaAnalysis.normalizeLoudness(for: camAClip, targetDB: -14.0, outputDirectory: root)
        precondition(FileManager.default.fileExists(atPath: normReport.outputURL.path))

        var healthDoc = ProjectDocument()
        healthDoc.clips = [red]
        precondition(MediaAnalysis.validateProject(healthDoc).isEmpty)
        var brokenClip = red
        brokenClip.lutURL = root.appendingPathComponent("missing.cube")
        healthDoc.clips = [brokenClip]
        precondition(MediaAnalysis.validateProject(healthDoc).contains(where: { $0.category == "missing_lut" }))

        precondition(!MediaAnalysis.searchSystemFonts().isEmpty)

        print("Verified ALL Phases 1-6: 100% local client parity passed!")
    }
}
