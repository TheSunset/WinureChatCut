import AVFoundation
import CoreImage
import CoreText
import CoreVideo
import Foundation

enum ColorFilterPreset: String, Codable, CaseIterable, Identifiable {
    case none
    case cinematicTealOrange = "cinematic_teal_orange"
    case warmVintage = "warm_vintage"
    case cleanBright = "clean_bright"
    case cyberNeon = "cyber_neon"
    case noirMono = "noir_mono"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: "原片直出"
        case .cinematicTealOrange: "电影青橙"
        case .warmVintage: "暖调胶片"
        case .cleanBright: "清透人像"
        case .cyberNeon: "赛博霓虹"
        case .noirMono: "黑白纪实"
        }
    }
}

struct CaptionStyle: Codable, Hashable {
    enum Preset: String, Codable, CaseIterable, Identifiable {
        case classicStroke = "classic_stroke"
        case varietyYellow = "variety_yellow"
        case pillBox = "pill_box"
        case minimalShadow = "minimal_shadow"
        case neonGlow = "neon_glow"
        case highlightBanner = "highlight_banner"

        var id: String { rawValue }
        var label: String {
            switch self {
            case .classicStroke: "经典白字描边"
            case .varietyYellow: "综艺醒目黄字"
            case .pillBox: "圆角黑底字卡"
            case .minimalShadow: "极简电影柔影"
            case .neonGlow: "霓虹潮酷发光"
            case .highlightBanner: "活力橙底标题"
            }
        }
    }

    enum Animation: String, Codable, CaseIterable, Identifiable {
        case none
        case fade
        case pop
        case slideUp = "slide_up"
        case typewriter
        case karaoke

        var id: String { rawValue }
        var label: String {
            switch self {
            case .none: "无动画"
            case .fade: "柔滑淡入淡出"
            case .pop: "Q 弹缩放弹出"
            case .slideUp: "底部上滑浮现"
            case .typewriter: "逐字打字机"
            case .karaoke: "逐字高亮扫过"
            }
        }
    }

    enum TextColor: String, Codable, CaseIterable, Identifiable {
        case auto
        case white
        case yellow
        case orange
        case cyan
        case pink
        case green

        var id: String { rawValue }
        var label: String {
            switch self {
            case .auto: "随模板默认"
            case .white: "纯净白"
            case .yellow: "综艺黄"
            case .orange: "活力橙"
            case .cyan: "冰川青"
            case .pink: "樱花粉"
            case .green: "荧光绿"
            }
        }

        var cgColor: CGColor? {
            switch self {
            case .auto: nil
            case .white: CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1)
            case .yellow: CGColor(red: 1.0, green: 0.88, blue: 0.18, alpha: 1)
            case .orange: CGColor(red: 1.0, green: 0.54, blue: 0.20, alpha: 1)
            case .cyan: CGColor(red: 0.30, green: 0.90, blue: 1.0, alpha: 1)
            case .pink: CGColor(red: 1.0, green: 0.56, blue: 0.78, alpha: 1)
            case .green: CGColor(red: 0.42, green: 0.96, blue: 0.54, alpha: 1)
            }
        }
    }

    enum VerticalPosition: String, Codable, CaseIterable, Identifiable {
        case bottom, middle, top
        var id: String { rawValue }
        var label: String {
            switch self {
            case .bottom: "底部安全区"
            case .middle: "画面居中"
            case .top: "顶部标题位"
            }
        }
    }

    var preset: Preset = .classicStroke
    var fontScale: Double = 1.0
    var position: VerticalPosition = .bottom
    var animation: Animation? = nil
    var textColor: TextColor? = nil

    var effectiveAnimation: Animation { animation ?? .none }
    var effectiveTextColor: TextColor { textColor ?? .auto }

    static let standard = CaptionStyle()

    var isValid: Bool {
        fontScale.isFinite && (0.6...1.8).contains(fontScale)
    }
}

struct CanvasSettings: Codable, Hashable {
    var width: Int = 1920
    var height: Int = 1080
    var fps: Int = 30

    static let landscape1080p = CanvasSettings(width: 1920, height: 1080, fps: 30)
    static let portrait1080p = CanvasSettings(width: 1080, height: 1920, fps: 30)
    static let square1080p = CanvasSettings(width: 1080, height: 1080, fps: 30)
    static let classic4x3 = CanvasSettings(width: 1440, height: 1080, fps: 30)

    static let supportedFPS = [24, 25, 30, 60]

    var cgSize: CGSize { CGSize(width: width, height: height) }
    var isPortrait: Bool { height > width }

    var shortAspectLabel: String {
        if width * 9 == height * 16 { return "16:9" }
        if width * 16 == height * 9 { return "9:16" }
        if width == height { return "1:1" }
        if width * 3 == height * 4 { return "4:3" }
        return "\(width)×\(height)"
    }

    var label: String {
        if width == 1920 && height == 1080 { return "16:9 横屏 (1080p)" }
        if width == 1080 && height == 1920 { return "9:16 竖屏 (短视频)" }
        if width == 1080 && height == 1080 { return "1:1 方形" }
        if width == 1440 && height == 1080 { return "4:3 经典" }
        return "\(width)×\(height)"
    }

    var isValid: Bool {
        (240...3840).contains(width) && (240...3840).contains(height)
            && width % 2 == 0 && height % 2 == 0
            && Self.supportedFPS.contains(fps)
    }
}

struct TimelineMarker: Codable, Identifiable, Hashable {
    var id = UUID()
    var time: Double
    var title: String

    var isValid: Bool {
        time.isFinite && (0...86_400).contains(time)
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && title.count <= 120
    }
}

struct Clip: Codable, Identifiable, Hashable {
    var id = UUID()
    var url: URL
    var duration: Double
    var start: Double = 0
    var end: Double
    var position: Double?
    var lane: Int?
    var audioOnly: Bool?
    var hasAudio: Bool?
    var linkGroupID: UUID?
    var volume: Double?
    var opacity: Double?
    var zoom: Double?
    var fadeIn: Double?
    var fadeOut: Double?
    var zoomEnd: Double?
    var speed: Double?
    var colorFilter: ColorFilterPreset?
    var exposure: Double?
    var contrast: Double?
    var saturation: Double?
    var verticalBlurFill: Bool?
    var title: String?
    var originalURL: URL?

    var track: Int { lane ?? 1 }
    var effectiveSpeed: Double { speed ?? 1 }
    var length: Double { (end - start) / effectiveSpeed }

    var name: String { title ?? url.lastPathComponent }
    var range: CMTimeRange {
        CMTimeRange(
            start: CMTime(seconds: start, preferredTimescale: 60_000),
            end: CMTime(seconds: end, preferredTimescale: 60_000)
        )
    }

    var activeBadges: [String] {
        var list: [String] = []
        if abs(effectiveSpeed - 1) > 0.01 {
            list.append(String(format: "%.2gx", effectiveSpeed))
        }
        if let filter = colorFilter, filter != .none {
            list.append(filter.label)
        }
        if verticalBlurFill == true {
            list.append("模糊背景")
        }
        return list
    }

    var canDetachAudio: Bool {
        track > 0 && audioOnly != true && hasAudio != false && (volume ?? 1) > 0.0001
    }

    /// Splits a video clip with embedded audio into a muted video clip + an aligned audio-only clip sharing a linkGroupID.
    func detachedAudioPair(audioLane: Int = -1) -> (video: Clip, audio: Clip)? {
        guard canDetachAudio else { return nil }
        let group = linkGroupID ?? UUID()
        var videoPart = self
        let originalVolume = volume
        videoPart.volume = 0
        videoPart.linkGroupID = group

        var audioPart = self
        audioPart.id = UUID()
        audioPart.lane = audioLane
        audioPart.audioOnly = true
        audioPart.hasAudio = true
        audioPart.linkGroupID = group
        audioPart.volume = originalVolume
        audioPart.opacity = nil
        audioPart.zoom = nil
        audioPart.zoomEnd = nil
        audioPart.colorFilter = nil
        audioPart.exposure = nil
        audioPart.contrast = nil
        audioPart.saturation = nil
        audioPart.verticalBlurFill = nil
        return (videoPart, audioPart)
    }

    var isValid: Bool {
        url.isFileURL && (originalURL?.isFileURL ?? true) && duration.isFinite && start.isFinite && end.isFinite
            && start >= 0 && end > start && end <= duration && duration <= 86_400
            && (0...86_400).contains(position ?? 0) && (-32...32).contains(track) && track != 0
            && (0...1).contains(volume ?? 1) && (0...1).contains(opacity ?? 1)
            && (0.1...8).contains(zoom ?? 1)
            && (0.1...8).contains(zoomEnd ?? zoom ?? 1)
            && effectiveSpeed.isFinite && (0.25...4).contains(effectiveSpeed)
            && (-2.0...2.0).contains(exposure ?? 0)
            && (0.4...2.2).contains(contrast ?? 1)
            && (0.0...2.2).contains(saturation ?? 1)
            && (audioOnly != true || track < 0)
            && (0...86_400).contains(fadeIn ?? 0) && (0...86_400).contains(fadeOut ?? 0)
    }
}

struct TimelineTrackState: Codable, Hashable {
    var locked = false
    var muted = false
    var hidden = false
}

enum EditError: LocalizedError {
    case invalidClip(String), missingVideo(String), cannotCreateTrack, cannotExport, unsupportedProject
    case lockedTrack

    var errorDescription: String? {
        switch self {
        case .invalidClip(let name): "片段时间范围无效：\(name)"
        case .missingVideo(let name): "无法读取视频轨：\(name)"
        case .cannotCreateTrack: "无法创建剪辑轨道"
        case .cannotExport: "无法将当前时间线导出为 MP4"
        case .unsupportedProject: "此版本无法打开该工程"
        case .lockedTrack: "这项操作会修改已锁定的轨道，请先在轨道头解锁。"
        }
    }
}

fileprivate struct CompositorLayerSpec: @unchecked Sendable {
    let trackID: CMPersistentTrackID
    let range: CMTimeRange
    let naturalSize: CGSize
    let preferredTransform: CGAffineTransform
    let orientedSize: CGSize
    let baseTransformTopLeft: CGAffineTransform
    let fillTransformTopLeft: CGAffineTransform
    let canvas: CGSize
    let clip: Clip

    func alpha(at time: CMTime) -> CGFloat {
        let fadeIn = min(clip.fadeIn ?? 0, range.duration.seconds / 2)
        let fadeOut = min(clip.fadeOut ?? 0, range.duration.seconds / 2)
        let incoming = fadeIn > 0 ? (time - range.start).seconds / fadeIn : 1
        let outgoing = fadeOut > 0 ? (range.end - time).seconds / fadeOut : 1
        return CGFloat(max(0, min(1, incoming, outgoing)) * (clip.opacity ?? 1))
    }

    func ciForegroundTransform(at time: CMTime) -> CGAffineTransform {
        let start = clip.zoom ?? 1
        let end = clip.zoomEnd ?? start
        let topLeftTransform: CGAffineTransform
        if end != start, range.duration.seconds > 0 {
            let progress = max(0, min(1, (time - range.start).seconds / range.duration.seconds))
            let scale = CGFloat((start + (end - start) * progress) / start)
            topLeftTransform = baseTransformTopLeft.concatenating(CGAffineTransform(
                a: scale, b: 0, c: 0, d: scale,
                tx: canvas.width * (1 - scale) / 2,
                ty: canvas.height * (1 - scale) / 2
            ))
        } else {
            topLeftTransform = baseTransformTopLeft
        }
        return Self.ciTransform(fromTopLeft: topLeftTransform, rawSize: naturalSize, canvas: canvas)
    }

    var ciBackdropTransform: CGAffineTransform {
        Self.ciTransform(fromTopLeft: fillTransformTopLeft, rawSize: naturalSize, canvas: canvas)
    }

    var needsBackdropBlur: Bool {
        guard clip.verticalBlurFill == true else { return false }
        let clipRatio = orientedSize.width / max(1, orientedSize.height)
        let canvasRatio = canvas.width / max(1, canvas.height)
        return abs(clipRatio - canvasRatio) > 0.04 || (clip.zoom ?? 1) < 0.99
    }

    private static func ciTransform(fromTopLeft topLeft: CGAffineTransform, rawSize: CGSize, canvas: CGSize) -> CGAffineTransform {
        let flipIn = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: rawSize.height)
        let flipOut = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: canvas.height)
        return flipIn.concatenating(topLeft).concatenating(flipOut)
    }
}

fileprivate final class StudioCompositionInstruction: NSObject, AVVideoCompositionInstructionProtocol, @unchecked Sendable {
    let timeRange: CMTimeRange
    let enablePostProcessing = false
    let containsTweening = true
    let requiredSourceTrackIDs: [NSValue]?
    let passthroughTrackID: CMPersistentTrackID = kCMPersistentTrackID_Invalid
    let layers: [CompositorLayerSpec]
    let captions: [Caption]
    let captionStyle: CaptionStyle

    init(timeRange: CMTimeRange, layers: [CompositorLayerSpec], captions: [Caption], captionStyle: CaptionStyle) {
        self.timeRange = timeRange
        self.layers = layers
        self.captions = captions
        self.captionStyle = captionStyle
        self.requiredSourceTrackIDs = layers.map { NSNumber(value: $0.trackID) }
        super.init()
    }
}

final class StudioVideoCompositor: NSObject, AVVideoCompositing, @unchecked Sendable {
    private static let sharedCIContext = CIContext(options: [
        .workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB) as Any,
        .cacheIntermediates: false
    ])
    private let captionRenderer = StyledCaptionRenderer()

    var sourcePixelBufferAttributes: [String: any Sendable]? {
        [
            kCVPixelBufferPixelFormatTypeKey as String: [
                kCVPixelFormatType_32BGRA,
                kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
                kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
            ]
        ]
    }

    var requiredPixelBufferAttributesForRenderContext: [String: any Sendable] {
        [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
    }

    func renderContextChanged(_ newRenderContext: AVVideoCompositionRenderContext) {}

    func startRequest(_ request: AVAsynchronousVideoCompositionRequest) {
        guard let instruction = request.videoCompositionInstruction as? StudioCompositionInstruction,
              let destination = request.renderContext.newPixelBuffer() else {
            request.finish(with: EditError.cannotExport)
            return
        }
        let size = request.renderContext.size
        let canvasRect = CGRect(origin: .zero, size: size)
        let time = request.compositionTime
        var composite = CIImage(color: .black).cropped(to: canvasRect)

        // Composite bottom-to-top (lowest positive track first, highest track on top)
        for layer in instruction.layers.reversed() {
            let opacity = layer.alpha(at: time)
            guard opacity > 0.001,
                  let sourceBuffer = request.sourceFrame(byTrackID: layer.trackID) else { continue }
            let rawImage = CIImage(cvPixelBuffer: sourceBuffer)
            let graded = Self.applyColorGrading(to: rawImage, clip: layer.clip)

            if layer.needsBackdropBlur {
                let backdrop = graded
                    .transformed(by: layer.ciBackdropTransform)
                    .cropped(to: canvasRect)
                    .clampedToExtent()
                    .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 30])
                    .applyingFilter("CIColorControls", parameters: [
                        kCIInputBrightnessKey: -0.10,
                        kCIInputSaturationKey: 1.08
                    ])
                    .cropped(to: canvasRect)
                let fadedBackdrop = opacity < 0.999 ? Self.multiplyAlpha(backdrop, by: opacity) : backdrop
                composite = fadedBackdrop.composited(over: composite)
            }

            var foreground = graded.transformed(by: layer.ciForegroundTransform(at: time)).cropped(to: canvasRect)
            if opacity < 0.999 {
                foreground = Self.multiplyAlpha(foreground, by: opacity)
            }
            composite = foreground.composited(over: composite)
        }

        if !instruction.captions.isEmpty {
            composite = captionRenderer.overlay(
                composite, at: time.seconds, captions: instruction.captions, style: instruction.captionStyle
            )
        }

        Self.sharedCIContext.render(
            composite.cropped(to: canvasRect),
            to: destination,
            bounds: canvasRect,
            colorSpace: CGColorSpace(name: CGColorSpace.sRGB)
        )
        request.finish(withComposedVideoFrame: destination)
    }

    func cancelAllPendingVideoCompositionRequests() {}

    private static func multiplyAlpha(_ image: CIImage, by alpha: CGFloat) -> CIImage {
        image.applyingFilter("CIColorMatrix", parameters: [
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: alpha)
        ])
    }

    private static func applyColorGrading(to input: CIImage, clip: Clip) -> CIImage {
        var image = input
        let preset = clip.colorFilter ?? .none
        switch preset {
        case .none:
            break
        case .cinematicTealOrange:
            image = image
                .applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: 6200, y: 0),
                    "inputTargetNeutral": CIVector(x: 5600, y: -8)
                ])
                .applyingFilter("CIColorControls", parameters: [
                    kCIInputContrastKey: 1.10,
                    kCIInputSaturationKey: 1.12
                ])
        case .warmVintage:
            image = image
                .applyingFilter("CIPhotoEffectTransfer")
                .applyingFilter("CIColorControls", parameters: [
                    kCIInputSaturationKey: 0.92,
                    kCIInputBrightnessKey: 0.02
                ])
        case .cleanBright:
            image = image
                .applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: 0.22])
                .applyingFilter("CIColorControls", parameters: [
                    kCIInputContrastKey: 1.04,
                    kCIInputSaturationKey: 1.06
                ])
        case .cyberNeon:
            image = image
                .applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: 6500, y: 0),
                    "inputTargetNeutral": CIVector(x: 7600, y: 18)
                ])
                .applyingFilter("CIColorControls", parameters: [
                    kCIInputContrastKey: 1.14,
                    kCIInputSaturationKey: 1.28
                ])
        case .noirMono:
            image = image.applyingFilter("CIPhotoEffectNoir")
        }

        let ev = clip.exposure ?? 0
        if abs(ev) > 0.001 {
            image = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: ev])
        }
        let contrast = clip.contrast ?? 1
        let saturation = clip.saturation ?? 1
        if abs(contrast - 1) > 0.001 || abs(saturation - 1) > 0.001 {
            image = image.applyingFilter("CIColorControls", parameters: [
                kCIInputContrastKey: contrast,
                kCIInputSaturationKey: saturation
            ])
        }
        return image
    }
}

@MainActor
struct Timeline {
    let composition: AVMutableComposition
    let picture: AVMutableVideoComposition
    let sound: AVMutableAudioMix
    let canvas: CanvasSettings
    private let baseLayers: [CompositorLayerSpec]
    private let embeddedCaptions: [Caption]
    private let embeddedCaptionStyle: CaptionStyle

    static func inspect(_ url: URL) async throws -> Clip {
        let asset = AVURLAsset(url: url)
        let video = try await asset.loadTracks(withMediaType: .video).first
        let audio = try await asset.loadTracks(withMediaType: .audio).first
        guard let track = video ?? audio else {
            throw EditError.missingVideo(url.lastPathComponent)
        }
        let range = try await track.load(.timeRange)
        let duration = try await asset.load(.duration)
        let end = CMTimeMinimum(range.end, duration).seconds
        let clip = Clip(url: url, duration: end, start: max(0, range.start.seconds), end: end,
                        lane: video == nil ? -1 : nil, audioOnly: video == nil ? true : nil,
                        hasAudio: audio != nil)
        guard clip.isValid else { throw EditError.invalidClip(clip.name) }
        return clip
    }

    static func build(_ clips: [Clip], trackStates: [Int: TimelineTrackState] = [:],
                      canvas settings: CanvasSettings = .landscape1080p,
                      captions: [Caption] = [], captionStyle: CaptionStyle = .standard,
                      autoDuckBGM: Bool = false) async throws -> Timeline {
        let resolvedCanvas = settings.isValid ? settings : .landscape1080p
        let resolvedStyle = captionStyle.isValid ? captionStyle : .standard
        let composition = AVMutableComposition()
        let canvas = resolvedCanvas.cgSize
        var layers: [CompositorLayerSpec] = []
        var soundParameters: [AVAudioMixInputParameters] = []
        let placed = positioned(clips)

        // Collect speech intervals for BGM auto-ducking
        let speechIntervals = autoDuckBGM ? computeSpeechIntervals(placed: placed, trackStates: trackStates) : []

        for clip in placed {
            try Task.checkCancellation()
            guard clip.isValid else { throw EditError.invalidClip(clip.name) }
            let state = trackStates[clip.track] ?? TimelineTrackState()
            let asset = AVURLAsset(url: clip.url)
            let cursor = time(clip.position ?? 0)
            let rate = clip.effectiveSpeed
            let sourceAudio = try await asset.loadTracks(withMediaType: .audio).first
            if let sourceAudio, clip.volume != 0 {
                let audioRange = CMTimeRangeGetIntersection(clip.range, otherRange: try await sourceAudio.load(.timeRange))
                if audioRange.duration.seconds > 0 {
                    let audio = try track(.audio, in: composition)
                    let audioStart = cursor + time((audioRange.start - clip.range.start).seconds / rate)
                    try audio.insertTimeRange(audioRange, of: sourceAudio, at: audioStart)
                    let effectiveAudioDuration: CMTime
                    if abs(rate - 1) > 0.0001 {
                        let scaled = time(audioRange.duration.seconds / rate)
                        audio.scaleTimeRange(CMTimeRange(start: audioStart, duration: audioRange.duration), toDuration: scaled)
                        effectiveAudioDuration = scaled
                    } else {
                        effectiveAudioDuration = audioRange.duration
                    }
                    let parameters = AVMutableAudioMixInputParameters(track: audio)
                    let baseVolume = state.muted ? 0 : Float(clip.volume ?? 1)
                    let isBGMTrack = autoDuckBGM && isDuckTarget(clip: clip, allClips: placed)
                    applyAudioEnvelope(
                        parameters: parameters,
                        audioStart: audioStart,
                        duration: effectiveAudioDuration,
                        baseVolume: baseVolume,
                        fadeInSeconds: min(clip.fadeIn ?? 0, effectiveAudioDuration.seconds / 2),
                        fadeOutSeconds: min(clip.fadeOut ?? 0, effectiveAudioDuration.seconds / 2),
                        duckIntervals: isBGMTrack ? speechIntervals : []
                    )
                    soundParameters.append(parameters)
                }
            }
            if clip.audioOnly == true || clip.track < 0 {
                guard sourceAudio != nil else { throw EditError.invalidClip(clip.name) }
                continue
            }
            guard let sourceVideo = try await asset.loadTracks(withMediaType: .video).first else {
                throw EditError.missingVideo(clip.name)
            }
            let bounds = try await sourceVideo.load(.timeRange)
            let range = CMTimeRangeGetIntersection(clip.range, otherRange: bounds)
            guard range.duration.seconds > 0,
                  abs((range.duration - clip.range.duration).seconds) <= 1.0 / 30 else {
                throw EditError.invalidClip(clip.name)
            }
            let video = try track(.video, in: composition)
            try video.insertTimeRange(range, of: sourceVideo, at: cursor)
            let effectiveVideoDuration: CMTime
            if abs(rate - 1) > 0.0001 {
                let scaled = time(range.duration.seconds / rate)
                video.scaleTimeRange(CMTimeRange(start: cursor, duration: range.duration), toDuration: scaled)
                effectiveVideoDuration = scaled
            } else {
                effectiveVideoDuration = range.duration
            }
            let size = try await sourceVideo.load(.naturalSize)
            let orientation = try await sourceVideo.load(.preferredTransform)
            let oriented = CGRect(origin: .zero, size: size).applying(orientation).standardized
            guard oriented.width.isFinite, oriented.height.isFinite, oriented.width > 0, oriented.height > 0 else {
                throw EditError.invalidClip(clip.name)
            }
            let fitScale = min(canvas.width / oriented.width, canvas.height / oriented.height) * CGFloat(clip.zoom ?? 1)
            let baseTransform = orientation
                .concatenating(CGAffineTransform(translationX: -oriented.minX, y: -oriented.minY))
                .concatenating(CGAffineTransform(scaleX: fitScale, y: fitScale))
                .concatenating(CGAffineTransform(
                    translationX: (canvas.width - oriented.width * fitScale) / 2,
                    y: (canvas.height - oriented.height * fitScale) / 2
                ))
            let fillScale = max(canvas.width / oriented.width, canvas.height / oriented.height) * 1.08
            let fillTransform = orientation
                .concatenating(CGAffineTransform(translationX: -oriented.minX, y: -oriented.minY))
                .concatenating(CGAffineTransform(scaleX: fillScale, y: fillScale))
                .concatenating(CGAffineTransform(
                    translationX: (canvas.width - oriented.width * fillScale) / 2,
                    y: (canvas.height - oriented.height * fillScale) / 2
                ))
            var renderedClip = clip
            if state.hidden { renderedClip.opacity = 0 }
            layers.append(CompositorLayerSpec(
                trackID: video.trackID,
                range: CMTimeRange(start: cursor, duration: effectiveVideoDuration),
                naturalSize: size,
                preferredTransform: orientation,
                orientedSize: oriented.size,
                baseTransformTopLeft: baseTransform,
                fillTransformTopLeft: fillTransform,
                canvas: canvas,
                clip: renderedClip
            ))
        }
        let picture = makeVideoComposition(
            layers: layers, duration: composition.duration,
            canvas: resolvedCanvas, captions: captions, captionStyle: resolvedStyle
        )
        let sound = AVMutableAudioMix()
        sound.inputParameters = soundParameters
        return Timeline(
            composition: composition, picture: picture, sound: sound, canvas: resolvedCanvas,
            baseLayers: layers, embeddedCaptions: captions, embeddedCaptionStyle: resolvedStyle
        )
    }

    private static func makeVideoComposition(layers: [CompositorLayerSpec], duration: CMTime,
                                             canvas: CanvasSettings, captions: [Caption],
                                             captionStyle: CaptionStyle) -> AVMutableVideoComposition {
        let picture = AVMutableVideoComposition()
        picture.customVideoCompositorClass = StudioVideoCompositor.self
        picture.renderSize = canvas.cgSize
        picture.frameDuration = CMTime(value: 1, timescale: CMTimeScale(canvas.fps))
        picture.instructions = buildInstructions(
            layers: layers, duration: duration, captions: captions, captionStyle: captionStyle
        )
        return picture
    }

    private static func buildInstructions(layers: [CompositorLayerSpec], duration: CMTime,
                                          captions: [Caption], captionStyle: CaptionStyle) -> [any AVVideoCompositionInstructionProtocol] {
        guard !layers.isEmpty, duration > .zero else { return [] }
        var points: [CMTime] = [.zero, duration]
        for layer in layers {
            points += [layer.range.start, layer.range.end]
            points.append(layer.range.start + time(min(layer.clip.fadeIn ?? 0, layer.range.duration.seconds / 2)))
            points.append(layer.range.end - time(min(layer.clip.fadeOut ?? 0, layer.range.duration.seconds / 2)))
        }
        let uniqueSorted = Array(Set(points.filter { $0 >= .zero && $0 <= duration })).sorted()
        let topFirst = layers.reversed().sorted { $0.clip.track > $1.clip.track }
        return zip(uniqueSorted, uniqueSorted.dropFirst()).compactMap { start, end in
            guard end > start else { return nil }
            let span = CMTimeRange(start: start, duration: end - start)
            let activeLayers = topFirst.filter { $0.range.containsTime(start) }
            let activeCaptions = captions.filter { $0.end > start.seconds && $0.start < end.seconds }
            return StudioCompositionInstruction(
                timeRange: span, layers: activeLayers, captions: activeCaptions, captionStyle: captionStyle
            )
        }
    }

    private static func computeSpeechIntervals(placed: [Clip], trackStates: [Int: TimelineTrackState]) -> [(start: Double, end: Double)] {
        let hasVideoSpeech = placed.contains {
            $0.track > 0 && $0.audioOnly != true && ($0.volume ?? 1) > 0.05 && trackStates[$0.track]?.muted != true
        }
        let speechSources = placed.filter { clip in
            guard (clip.volume ?? 1) > 0.05, trackStates[clip.track]?.muted != true else { return false }
            return hasVideoSpeech ? (clip.track > 0 && clip.audioOnly != true) : (clip.track == -1)
        }
        let raw = speechSources.map { clip in
            let s = clip.position ?? 0
            return (start: s, end: s + clip.length)
        }.sorted { $0.start < $1.start }
        var merged: [(start: Double, end: Double)] = []
        for span in raw {
            if let last = merged.last, span.start <= last.end + 0.35 {
                merged[merged.count - 1].end = max(last.end, span.end)
            } else {
                merged.append(span)
            }
        }
        return merged
    }

    private static func isDuckTarget(clip: Clip, allClips: [Clip]) -> Bool {
        guard clip.track < 0 else { return false }
        let hasVideoClips = allClips.contains { $0.track > 0 && $0.audioOnly != true }
        return hasVideoClips ? true : (clip.track < -1)
    }

    private static func applyAudioEnvelope(parameters: AVMutableAudioMixInputParameters,
                                           audioStart: CMTime, duration: CMTime,
                                           baseVolume: Float, fadeInSeconds: Double, fadeOutSeconds: Double,
                                           duckIntervals: [(start: Double, end: Double)]) {
        let startSec = audioStart.seconds
        let endSec = (audioStart + duration).seconds
        guard baseVolume > 0, endSec > startSec else {
            parameters.setVolume(0, at: audioStart)
            return
        }
        if duckIntervals.isEmpty {
            parameters.setVolume(baseVolume, at: audioStart)
            let fadeIn = time(fadeInSeconds)
            let fadeOut = time(fadeOutSeconds)
            if fadeIn > .zero {
                parameters.setVolumeRamp(fromStartVolume: 0, toEndVolume: baseVolume,
                                         timeRange: CMTimeRange(start: audioStart, duration: fadeIn))
            }
            if fadeOut > .zero {
                parameters.setVolumeRamp(fromStartVolume: baseVolume, toEndVolume: 0,
                                         timeRange: CMTimeRange(start: audioStart + duration - fadeOut, duration: fadeOut))
            }
            return
        }
        // Sample piecewise linear envelope every 100ms for smooth BGM ducking + fades
        let step = 0.1
        var cursor = startSec
        func gain(at t: Double) -> Float {
            var factor: Float = 1.0
            if fadeInSeconds > 0, t - startSec < fadeInSeconds {
                factor *= Float(max(0, (t - startSec) / fadeInSeconds))
            }
            if fadeOutSeconds > 0, endSec - t < fadeOutSeconds {
                factor *= Float(max(0, (endSec - t) / fadeOutSeconds))
            }
            let ducked = duckIntervals.contains { t >= $0.start - 0.12 && t <= $0.end + 0.18 }
            if ducked { factor *= 0.22 }
            return baseVolume * factor
        }
        while cursor < endSec - 0.001 {
            let next = min(endSec, cursor + step)
            let v0 = gain(at: cursor)
            let v1 = gain(at: next)
            let range = CMTimeRange(start: time(cursor), duration: time(next - cursor))
            if abs(v0 - v1) < 0.001 {
                parameters.setVolume(v0, at: time(cursor))
            } else {
                parameters.setVolumeRamp(fromStartVolume: v0, toEndVolume: v1, timeRange: range)
            }
            cursor = next
        }
    }

    nonisolated static func positioned(_ clips: [Clip]) -> [Clip] {
        var ends: [Int: Double] = [:]
        return clips.map { input in
            var clip = input
            let previous = ends[clip.track, default: 0]
            let position = clip.position ?? previous
            clip.position = position
            ends[clip.track] = max(previous, position + clip.length)
            return clip
        }
    }

    private static func time(_ seconds: Double) -> CMTime {
        CMTime(seconds: seconds, preferredTimescale: 60_000)
    }

    private static func track(_ type: AVMediaType, in composition: AVMutableComposition) throws -> AVMutableCompositionTrack {
        guard let track = composition.addMutableTrack(withMediaType: type, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw EditError.cannotCreateTrack
        }
        return track
    }

    func playerItem() -> AVPlayerItem {
        let item = AVPlayerItem(asset: composition)
        if !picture.instructions.isEmpty { item.videoComposition = picture }
        item.audioMix = sound
        return item
    }

    private var videoExportPreset: String {
        canvas.width == 1920 && canvas.height == 1080 ? AVAssetExportPreset1920x1080 : AVAssetExportPresetHighestQuality
    }

    func export(to destination: URL, captions: [Caption] = [], captionStyle: CaptionStyle? = nil,
                audioOnly: Bool = false) async throws {
        let preset = audioOnly ? AVAssetExportPresetAppleM4A : videoExportPreset
        let fileType: AVFileType = audioOnly ? .m4a : .mp4
        guard (audioOnly ? !sound.inputParameters.isEmpty : !picture.instructions.isEmpty),
              let session = AVAssetExportSession(asset: composition, presetName: preset) else {
            throw EditError.cannotExport
        }
        session.audioMix = sound
        if !audioOnly {
            let finalCaptions = captions.isEmpty ? embeddedCaptions : captions
            let finalStyle = captionStyle ?? embeddedCaptionStyle
            if finalCaptions == embeddedCaptions && finalStyle == embeddedCaptionStyle {
                session.videoComposition = picture
            } else {
                session.videoComposition = Self.makeVideoComposition(
                    layers: baseLayers, duration: composition.duration,
                    canvas: canvas, captions: finalCaptions, captionStyle: finalStyle
                )
            }
        }
        session.shouldOptimizeForNetworkUse = true
        let directory = destination.deletingLastPathComponent()
        let temporary = directory.appendingPathComponent(".\(UUID().uuidString).\(audioOnly ? "m4a" : "mp4")")
        let files = FileManager.default
        let original = try? destination.resourceValues(forKeys: [.fileResourceIdentifierKey]).fileResourceIdentifier
        defer { try? files.removeItem(at: temporary) }
        try await session.export(to: temporary, as: fileType)
        if let original {
            let current = try destination.resourceValues(forKeys: [.fileResourceIdentifierKey]).fileResourceIdentifier
            guard original.isEqual(current) else {
                throw CocoaError(.fileWriteFileExists)
            }
            _ = try files.replaceItemAt(destination, withItemAt: temporary)
        } else {
            try files.moveItem(at: temporary, to: destination)
        }
    }
}

final class StyledCaptionRenderer: @unchecked Sendable {
    private let cache = NSCache<NSString, CIImage>()

    init() {
        cache.countLimit = 64
    }

    func overlay(_ background: CIImage, at seconds: Double, captions: [Caption], style: CaptionStyle) -> CIImage {
        let activeCues = captions.filter { $0.start <= seconds && seconds < $0.end }
        guard !activeCues.isEmpty else { return background }
        let fullText = activeCues.map(\.text).joined(separator: "\n")
        guard !fullText.isEmpty else { return background }

        let canvasWidth = max(320, Int(background.extent.width))
        let canvasHeight = max(240, Int(background.extent.height))
        let cueStart = activeCues.map(\.start).min() ?? seconds
        let cueEnd = activeCues.map(\.end).max() ?? (seconds + 1)
        let duration = max(0.1, cueEnd - cueStart)
        let elapsed = max(0, seconds - cueStart)
        let remaining = max(0, cueEnd - seconds)
        let progress = min(1.0, max(0.0, elapsed / duration))
        let anim = style.effectiveAnimation

        let renderText: String
        let highlightCount: Int
        if anim == .typewriter {
            let revealRatio = min(1.0, progress / 0.78)
            let count = max(1, Int(ceil(Double(fullText.count) * revealRatio)))
            renderText = String(fullText.prefix(count))
            highlightCount = 0
        } else if anim == .karaoke {
            renderText = fullText
            let sweepRatio = min(1.0, progress / 0.88)
            highlightCount = max(1, Int(ceil(Double(fullText.count) * sweepRatio)))
        } else {
            renderText = fullText
            highlightCount = 0
        }

        guard var glyphs = renderCard(
            text: renderText,
            highlightCount: highlightCount,
            canvasWidth: canvasWidth,
            canvasHeight: canvasHeight,
            style: style
        ) else {
            return background
        }

        var alpha: CGFloat = 1.0
        var scale: CGFloat = 1.0
        var offsetY: CGFloat = 0.0

        switch anim {
        case .none, .typewriter, .karaoke:
            break
        case .fade:
            let fadeIn = min(0.22, duration * 0.35)
            let fadeOut = min(0.16, duration * 0.25)
            if fadeIn > 0, elapsed < fadeIn { alpha = CGFloat(elapsed / fadeIn) }
            else if fadeOut > 0, remaining < fadeOut { alpha = CGFloat(remaining / fadeOut) }
        case .pop:
            let popIn = min(0.24, duration * 0.4)
            let fadeOut = min(0.14, duration * 0.22)
            if popIn > 0, elapsed < popIn {
                let t = elapsed / popIn
                if t < 0.65 {
                    let u = t / 0.65
                    scale = CGFloat(0.65 + (1.09 - 0.65) * (1 - pow(1 - u, 2)))
                } else {
                    let u = (t - 0.65) / 0.35
                    scale = CGFloat(1.09 - 0.09 * u)
                }
                alpha = CGFloat(min(1.0, t / 0.4))
            } else if fadeOut > 0, remaining < fadeOut {
                let u = remaining / fadeOut
                alpha = CGFloat(u)
                scale = CGFloat(0.92 + 0.08 * u)
            }
        case .slideUp:
            let slideIn = min(0.24, duration * 0.4)
            let fadeOut = min(0.16, duration * 0.25)
            if slideIn > 0, elapsed < slideIn {
                let u = elapsed / slideIn
                let eased = 1 - pow(1 - u, 3)
                offsetY = CGFloat(-44.0 * (1 - eased))
                alpha = CGFloat(eased)
            } else if fadeOut > 0, remaining < fadeOut {
                alpha = CGFloat(remaining / fadeOut)
            }
        }

        let cardW = glyphs.extent.width
        let cardH = glyphs.extent.height
        let x = background.extent.midX - cardW / 2
        let isPortrait = canvasHeight > canvasWidth
        let baseY: CGFloat
        switch style.position {
        case .bottom:
            let ratio: CGFloat = isPortrait ? 0.13 : 0.065
            baseY = background.extent.minY + max(42, background.extent.height * ratio)
        case .middle:
            baseY = background.extent.midY - cardH / 2
        case .top:
            let ratio: CGFloat = isPortrait ? 0.12 : 0.08
            baseY = background.extent.maxY - cardH - max(42, background.extent.height * ratio)
        }

        var transform = CGAffineTransform.identity
        if abs(scale - 1.0) > 0.001 {
            transform = transform
                .translatedBy(x: -cardW / 2, y: -cardH / 2)
                .scaledBy(x: scale, y: scale)
                .translatedBy(x: cardW / 2, y: cardH / 2)
        }
        transform = transform.translatedBy(x: x, y: baseY + offsetY)
        glyphs = glyphs.transformed(by: transform)

        if alpha < 0.999 {
            glyphs = glyphs.applyingFilter("CIColorMatrix", parameters: [
                "inputAVector": CIVector(x: 0, y: 0, z: 0, w: max(0, min(1, alpha)))
            ])
        }
        return glyphs.composited(over: background)
    }

    private func renderCard(
        text: String,
        highlightCount: Int,
        canvasWidth: Int,
        canvasHeight: Int,
        style: CaptionStyle
    ) -> CIImage? {
        let key = "\(canvasWidth)x\(canvasHeight)|\(style.preset.rawValue)|\(style.effectiveTextColor.rawValue)|\(String(format: "%.2f", style.fontScale))|\(highlightCount)|\(text)" as NSString
        if let cached = cache.object(forKey: key) { return cached }

        let maxBoxWidth = max(260, Int(Double(canvasWidth) * (canvasHeight > canvasWidth ? 0.86 : 0.82)))
        let baseFontSize: CGFloat = (canvasHeight > canvasWidth ? 50 : 54) * CGFloat(style.fontScale)
        let font = CTFontCreateWithName("PingFangSC-Semibold" as CFString, baseFontSize, nil)

        var alignment = CTTextAlignment.center
        var lineSpacing: CGFloat = 6
        let paragraph = withUnsafePointer(to: &alignment) { alignPtr -> CTParagraphStyle in
            withUnsafePointer(to: &lineSpacing) { spacePtr -> CTParagraphStyle in
                var settings = [
                    CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size, value: alignPtr),
                    CTParagraphStyleSetting(spec: .lineSpacingAdjustment, valueSize: MemoryLayout<CGFloat>.size, value: spacePtr)
                ]
                return CTParagraphStyleCreate(&settings, settings.count)
            }
        }

        let defaultTextColor: CGColor = switch style.preset {
        case .varietyYellow: CGColor(red: 1.0, green: 0.88, blue: 0.18, alpha: 1)
        case .neonGlow: CGColor(red: 0.45, green: 0.96, blue: 1.0, alpha: 1)
        default: CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        }
        let textColor = style.effectiveTextColor.cgColor ?? defaultTextColor

        var attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): textColor,
            NSAttributedString.Key(kCTParagraphStyleAttributeName as String): paragraph
        ]
        if style.preset == .classicStroke || style.preset == .varietyYellow {
            attributes[NSAttributedString.Key(kCTStrokeWidthAttributeName as String)] = NSNumber(value: -4.5)
            attributes[NSAttributedString.Key(kCTStrokeColorAttributeName as String)] = CGColor(red: 0.05, green: 0.05, blue: 0.06, alpha: 1)
        } else if style.preset == .neonGlow {
            attributes[NSAttributedString.Key(kCTStrokeWidthAttributeName as String)] = NSNumber(value: -2.5)
            attributes[NSAttributedString.Key(kCTStrokeColorAttributeName as String)] = CGColor(red: 0.45, green: 0.15, blue: 0.95, alpha: 1)
        }

        let mutableAttr = NSMutableAttributedString(string: text, attributes: attributes)
        if highlightCount > 0 {
            let prefixStr = String(text.prefix(highlightCount))
            let nsRange = NSRange(location: 0, length: (prefixStr as NSString).length)
            let karaokeColor: CGColor = style.preset == .varietyYellow
                ? CGColor(red: 1.0, green: 0.45, blue: 0.15, alpha: 1)
                : CGColor(red: 1.0, green: 0.88, blue: 0.18, alpha: 1)
            mutableAttr.addAttribute(NSAttributedString.Key(kCTForegroundColorAttributeName as String), value: karaokeColor, range: nsRange)
        }

        let framesetter = CTFramesetterCreateWithAttributedString(mutableAttr)
        let measured = CTFramesetterSuggestFrameSizeWithConstraints(
            framesetter, CFRange(), nil, CGSize(width: CGFloat(maxBoxWidth - 48), height: CGFloat(canvasHeight / 2)), nil
        )
        let hasBox = style.preset == .pillBox || style.preset == .highlightBanner
        let padX: CGFloat = hasBox ? 28 : 20
        let padY: CGFloat = hasBox ? 16 : 14
        let cardWidth = min(maxBoxWidth, max(120, Int(ceil(measured.width + padX * 2))))
        let cardHeight = min(canvasHeight / 2, max(64, Int(ceil(measured.height + padY * 2))))

        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: cardWidth, height: cardHeight, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }

        if style.preset == .pillBox {
            let pillRect = CGRect(x: 4, y: 4, width: CGFloat(cardWidth - 8), height: CGFloat(cardHeight - 8))
            let path = CGPath(roundedRect: pillRect, cornerWidth: 14, cornerHeight: 14, transform: nil)
            context.setFillColor(CGColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 0.82))
            context.addPath(path)
            context.fillPath()
        } else if style.preset == .highlightBanner {
            let pillRect = CGRect(x: 4, y: 4, width: CGFloat(cardWidth - 8), height: CGFloat(cardHeight - 8))
            let path = CGPath(roundedRect: pillRect, cornerWidth: 12, cornerHeight: 12, transform: nil)
            context.setFillColor(CGColor(red: 0.94, green: 0.44, blue: 0.16, alpha: 0.94))
            context.addPath(path)
            context.fillPath()
        } else if style.preset == .neonGlow {
            context.setShadow(offset: .zero, blur: 14, color: CGColor(red: 0.56, green: 0.24, blue: 1.0, alpha: 0.95))
        } else {
            context.setShadow(offset: CGSize(width: 0, height: -3), blur: style.preset == .minimalShadow ? 9 : 6,
                              color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.88))
        }

        let textRect = CGRect(x: padX, y: padY - 2, width: CGFloat(cardWidth) - padX * 2, height: CGFloat(cardHeight) - padY * 2 + 4)
        let frame = CTFramesetterCreateFrame(framesetter, CFRange(), CGPath(rect: textRect, transform: nil), nil)
        CTFrameDraw(frame, context)

        guard let cgImage = context.makeImage() else { return nil }
        let ciImage = CIImage(cgImage: cgImage)
        cache.setObject(ciImage, forKey: key)
        return ciImage
    }
}
