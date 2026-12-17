import AVFoundation
import CoreImage
import CoreText
import CoreVideo
import Foundation
import ImageIO
import os
import UniformTypeIdentifiers
import Vision

enum ColorFilterPreset: String, Codable, CaseIterable, Identifiable {
    case none
    case cinematicTealOrange = "cinematic_teal_orange"
    case warmVintage = "warm_vintage"
    case cleanBright = "clean_bright"
    case cyberNeon = "cyber_neon"
    case noirMono = "noir_mono"
    case logToRec709 = "log_to_rec709"
    case film70s = "film_70s"
    case moodyCinema = "moody_cinema"
    case warmNostalgia = "warm_nostalgia"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: "原片直出"
        case .cinematicTealOrange: "电影青橙"
        case .warmVintage: "暖调胶片"
        case .cleanBright: "清透人像"
        case .cyberNeon: "赛博霓虹"
        case .noirMono: "黑白纪实"
        case .logToRec709: "Log 还原 Rec.709"
        case .film70s: "70年代复古胶片"
        case .moodyCinema: "深邃情绪电影"
        case .warmNostalgia: "温暖怀旧人像"
        }
    }
}

struct KeyingSettings: Codable, Hashable {
    enum Mode: String, Codable, CaseIterable, Identifiable {
        case none
        case portraitCutout = "portrait_cutout"
        case greenScreen = "green_screen"
        case blueScreen = "blue_screen"

        var id: String { rawValue }
        var label: String {
            switch self {
            case .none: "关闭抠像"
            case .portraitCutout: "AI 人像去背景"
            case .greenScreen: "绿幕色度键"
            case .blueScreen: "蓝幕色度键"
            }
        }
    }

    var mode: Mode = .none
    var sensitivity: Double = 0.42
    var smoothness: Double = 0.12
    var spillSuppression: Double = 0.65

    var isActive: Bool { mode != .none }

    var isValid: Bool {
        sensitivity.isFinite && (0.05...0.95).contains(sensitivity)
            && smoothness.isFinite && (0.0...0.5).contains(smoothness)
            && spillSuppression.isFinite && (0.0...1.0).contains(spillSuppression)
    }
}

struct AudioEffectSettings: Codable, Hashable {
    var voiceIsolation: Bool = false
    var voiceIsolationStrength: Double = 0.8
    var eqLowDB: Double = 0
    var eqMidDB: Double = 0
    var eqHighDB: Double = 0
    var compressorAmount: Double = 0
    var reverbWet: Double = 0
    var delayWet: Double? = nil
    var highPassHz: Double? = nil
    var pan: Double? = nil

    var effectiveDelayWet: Double { delayWet ?? 0 }
    var effectiveHighPassHz: Double { highPassHz ?? 0 }
    var effectivePan: Double { pan ?? 0 }

    var isActive: Bool {
        voiceIsolation
            || abs(eqLowDB) > 0.1
            || abs(eqMidDB) > 0.1
            || abs(eqHighDB) > 0.1
            || compressorAmount > 0.01
            || reverbWet > 0.01
            || effectiveDelayWet > 0.01
            || effectiveHighPassHz >= 20
            || abs(effectivePan) > 0.01
    }

    var isValid: Bool {
        voiceIsolationStrength.isFinite && (0.0...1.0).contains(voiceIsolationStrength)
            && eqLowDB.isFinite && (-18.0...18.0).contains(eqLowDB)
            && eqMidDB.isFinite && (-18.0...18.0).contains(eqMidDB)
            && eqHighDB.isFinite && (-18.0...18.0).contains(eqHighDB)
            && compressorAmount.isFinite && (0.0...1.0).contains(compressorAmount)
            && reverbWet.isFinite && (0.0...1.0).contains(reverbWet)
            && effectiveDelayWet.isFinite && (0.0...1.0).contains(effectiveDelayWet)
            && effectiveHighPassHz.isFinite && (0.0...500.0).contains(effectiveHighPassHz)
            && effectivePan.isFinite && (-1.0...1.0).contains(effectivePan)
    }

    enum Preset: String, CaseIterable, Identifiable {
        case dialogueClarity = "dialogue_clarity"
        case dialogueLevel = "dialogue_level"
        case podcastWarm = "podcast_warm"
        case bassBoost = "bass_boost"
        case highPass80 = "high_pass_80"
        case lowPassMuffled = "low_pass_muffled"
        case hallReverb = "hall_reverb"
        case smallRoom = "small_room"
        case telephone = "telephone"
        case vintagePhone = "vintage_phone"
        case megaphone = "megaphone"
        case warmVinyl = "warm_vinyl"
        case lofi = "lofi"
        case subtleEcho = "subtle_echo"
        case delayEcho = "delay_echo"
        case underwater = "underwater"

        var id: String { rawValue }
        var label: String {
            switch self {
            case .dialogueClarity: "对白清晰"
            case .dialogueLevel: "对白响度均衡"
            case .podcastWarm: "广播人声"
            case .bassBoost: "低音增强"
            case .highPass80: "高通去底噪"
            case .lowPassMuffled: "低通闷声"
            case .hallReverb: "大厅混响"
            case .smallRoom: "小房间混响"
            case .telephone: "电话音"
            case .vintagePhone: "复古电话"
            case .megaphone: "扩音器"
            case .warmVinyl: "黑胶暖声"
            case .lofi: "复古 Lo-Fi"
            case .subtleEcho: "轻柔回声"
            case .delayEcho: "空间延迟"
            case .underwater: "水下闷音"
            }
        }

        var settings: AudioEffectSettings {
            switch self {
            case .dialogueClarity:
                AudioEffectSettings(voiceIsolation: true, voiceIsolationStrength: 0.75, eqLowDB: -2, eqMidDB: 3.5, eqHighDB: 2.5, compressorAmount: 0.45, reverbWet: 0, delayWet: nil, highPassHz: 80, pan: nil)
            case .dialogueLevel:
                AudioEffectSettings(voiceIsolation: true, voiceIsolationStrength: 0.5, eqLowDB: -1, eqMidDB: 2.0, eqHighDB: 1.5, compressorAmount: 0.75, reverbWet: 0, delayWet: nil, highPassHz: 75, pan: nil)
            case .podcastWarm:
                AudioEffectSettings(voiceIsolation: true, voiceIsolationStrength: 0.65, eqLowDB: 2.5, eqMidDB: 1.5, eqHighDB: 1.0, compressorAmount: 0.55, reverbWet: 0.05, delayWet: nil, highPassHz: 60, pan: nil)
            case .bassBoost:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 7.5, eqMidDB: 0, eqHighDB: 1, compressorAmount: 0.3, reverbWet: 0, delayWet: nil, highPassHz: nil, pan: nil)
            case .highPass80:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: -4, eqMidDB: 0, eqHighDB: 0, compressorAmount: 0.1, reverbWet: 0, delayWet: nil, highPassHz: 100, pan: nil)
            case .lowPassMuffled:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 3, eqMidDB: -4, eqHighDB: -12, compressorAmount: 0.2, reverbWet: 0.08, delayWet: nil, highPassHz: nil, pan: nil)
            case .hallReverb:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 0, eqMidDB: 0, eqHighDB: 1, compressorAmount: 0.2, reverbWet: 0.55, delayWet: 0.15, highPassHz: nil, pan: nil)
            case .smallRoom:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 0, eqMidDB: 1, eqHighDB: -1, compressorAmount: 0.15, reverbWet: 0.24, delayWet: nil, highPassHz: nil, pan: nil)
            case .telephone:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: -12, eqMidDB: 8, eqHighDB: -10, compressorAmount: 0.6, reverbWet: 0, delayWet: nil, highPassHz: 300, pan: nil)
            case .vintagePhone:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: -12, eqMidDB: 9.5, eqHighDB: -12, compressorAmount: 0.75, reverbWet: 0.08, delayWet: nil, highPassHz: 300, pan: nil)
            case .megaphone:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: -10, eqMidDB: 10, eqHighDB: 4, compressorAmount: 0.85, reverbWet: 0.12, delayWet: 0.08, highPassHz: 280, pan: nil)
            case .warmVinyl:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 3, eqMidDB: 1, eqHighDB: -4.5, compressorAmount: 0.35, reverbWet: 0.12, delayWet: nil, highPassHz: 80, pan: nil)
            case .lofi:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 2, eqMidDB: -2, eqHighDB: -8, compressorAmount: 0.45, reverbWet: 0.18, delayWet: nil, highPassHz: 140, pan: nil)
            case .subtleEcho:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 0, eqMidDB: 0, eqHighDB: 0, compressorAmount: 0.15, reverbWet: 0.15, delayWet: 0.22, highPassHz: nil, pan: nil)
            case .delayEcho:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 0, eqMidDB: 0, eqHighDB: 0, compressorAmount: 0.2, reverbWet: 0.25, delayWet: 0.48, highPassHz: nil, pan: nil)
            case .underwater:
                AudioEffectSettings(voiceIsolation: false, voiceIsolationStrength: 0.5, eqLowDB: 5, eqMidDB: -8, eqHighDB: -12, compressorAmount: 0.3, reverbWet: 0.45, delayWet: 0.12, highPassHz: nil, pan: nil)
            }
        }
    }
}

enum VideoTransitionPreset: String, Codable, CaseIterable, Identifiable {
    case none
    case crossDissolve = "cross_dissolve"
    case dipToBlack = "dip_to_black"
    case flashWhite = "flash_white"
    case slideLeft = "slide_left"
    case slideRight = "slide_right"
    case slideUp = "slide_up"
    case zoomIn = "zoom_in"
    case wipeLeft = "wipe_left"
    case circleWipe = "circle_wipe"
    case rackFocusBlur = "rack_focus_blur"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .none: "无转场"
        case .crossDissolve: "叠化溶解"
        case .dipToBlack: "黑场过渡"
        case .flashWhite: "闪白冲击"
        case .slideLeft: "向左推入"
        case .slideRight: "向右推入"
        case .slideUp: "向上滑入"
        case .zoomIn: "冲击缩放"
        case .wipeLeft: "直线擦除"
        case .circleWipe: "圆形光圈"
        case .rackFocusBlur: "虚焦模糊"
        }
    }
}

enum MaskShape: String, Codable, CaseIterable, Identifiable {
    case none
    case circle
    case roundedRect = "rounded_rect"
    case splitLeft = "split_left"
    case splitRight = "split_right"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .none: "无蒙版"
        case .circle: "圆形画中画"
        case .roundedRect: "圆角矩形框"
        case .splitLeft: "左半屏分屏"
        case .splitRight: "右半屏分屏"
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
        case cinemaLetterbox = "cinema_letterbox"
        case newsTicker = "news_ticker"
        case handwrittenWarm = "handwritten_warm"
        case boldComic = "bold_comic"

        var id: String { rawValue }
        var label: String {
            switch self {
            case .classicStroke: "经典白字描边"
            case .varietyYellow: "综艺醒目黄字"
            case .pillBox: "圆角黑底字卡"
            case .minimalShadow: "极简电影柔影"
            case .neonGlow: "霓虹潮酷发光"
            case .highlightBanner: "活力橙底标题"
            case .cinemaLetterbox: "电影宽银幕条"
            case .newsTicker: "新闻资讯底条"
            case .handwrittenWarm: "暖色手写质感"
            case .boldComic: "综艺爆款红框"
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
    var fontName: String? = nil
    var fontWeightName: String? = nil
    var customHexColor: String? = nil
    var highlightHexColor: String? = nil
    var strokeWidth: Double? = nil
    var strokeColorHex: String? = nil
    var strokeOpacity: Double? = nil
    var backgroundColorHex: String? = nil
    var backgroundOpacity: Double? = nil
    var backgroundRadius: Double? = nil
    var shadowRadius: Double? = nil
    var shadowOpacity: Double? = nil
    var letterSpacing: Double? = nil
    var lineHeight: Double? = nil
    var verticalOffset: Double? = nil
    var horizontalAlign: String? = nil   // "leading", "center", "trailing"
    var horizontalAnchor: String? = nil  // "leading", "center", "trailing" (for 3x3 grid)
    var rotation: Double? = nil
    var opacity: Double? = nil
    var highlightEnabled: Bool? = nil
    var highlightUnit: String? = nil     // "word", "line"
    var highlightMode: String? = nil     // "text", "block"
    var blendModeName: String? = nil     // "normal", "multiply", "screen", "overlay", "softLight"
    var presetBadgeID: String? = nil

    var effectiveAnimation: Animation { animation ?? .none }
    var effectiveTextColor: TextColor { textColor ?? .auto }
    var effectiveFontName: String {
        let trimmed = fontName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "PingFangSC-Semibold" : trimmed
    }

    static let standard = CaptionStyle()

    var isValid: Bool {
        fontScale.isFinite && (0.5...2.4).contains(fontScale)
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

    var uhdExportCanvas: Self {
        let scale = 3840.0 / Double(max(width, height))
        let evenWidth = Int((Double(width) * scale / 2).rounded()) * 2
        let evenHeight = Int((Double(height) * scale / 2).rounded()) * 2
        return Self(width: evenWidth, height: evenHeight, fps: fps)
    }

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

enum VideoDeliveryFormat: String, CaseIterable, Identifiable {
    case mp4, hevc, proRes4444, captionOverlay, gif

    var id: String { rawValue }
    var label: String {
        switch self {
        case .mp4: "MP4（H.264 通用）"
        case .hevc: "MP4（HEVC / H.265 高压缩）"
        case .proRes4444: "MOV（ProRes 4444 + Alpha）"
        case .captionOverlay: "MOV（透明字幕与动效层）"
        case .gif: "GIF（动图）"
        }
    }
    var fileExtension: String {
        switch self {
        case .mp4, .hevc: "mp4"
        case .proRes4444, .captionOverlay: "mov"
        case .gif: "gif"
        }
    }
    var supportsAlpha: Bool { self == .proRes4444 || self == .captionOverlay }
}

/// Reusable brand/visual Design Style preset (replaces ChatCut's paid `design_styles` gate, 100% local & free).
struct DesignStyle: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var accentHex: String = "#F59E0B"
    var captionStyle: CaptionStyle = .standard
    var defaultFilter: ColorFilterPreset = .none
    var titleKind: MotionGraphicOverlay.Kind = .lowerThird

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && name.count <= 64 && captionStyle.isValid
    }

    static let builtInPresets: [DesignStyle] = [
        DesignStyle(
            id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!,
            name: "影院纪录片",
            accentHex: "#F59E0B",
            captionStyle: CaptionStyle(preset: .minimalShadow, fontScale: 0.95, position: .bottom, animation: .fade, textColor: .white),
            defaultFilter: .cinematicTealOrange,
            titleKind: .lowerThird
        ),
        DesignStyle(
            id: UUID(uuidString: "10000000-0000-0000-0000-000000000002")!,
            name: "爆款口播干货",
            accentHex: "#FF6B00",
            captionStyle: CaptionStyle(preset: .varietyYellow, fontScale: 1.15, position: .bottom, animation: .pop, textColor: .yellow),
            defaultFilter: .cleanBright,
            titleKind: .calloutBadge
        ),
        DesignStyle(
            id: UUID(uuidString: "10000000-0000-0000-0000-000000000003")!,
            name: "科技产品发布",
            accentHex: "#38BDF8",
            captionStyle: CaptionStyle(preset: .pillBox, fontScale: 1.0, position: .bottom, animation: .slideUp, textColor: .white),
            defaultFilter: .cyberNeon,
            titleKind: .titleCard
        ),
        DesignStyle(
            id: UUID(uuidString: "10000000-0000-0000-0000-000000000004")!,
            name: "温暖胶片 Vlog",
            accentHex: "#FB923C",
            captionStyle: CaptionStyle(preset: .classicStroke, fontScale: 0.92, position: .bottom, animation: .fade, textColor: .white),
            defaultFilter: .warmVintage,
            titleKind: .chapterBanner
        )
    ]
}

enum DesignStyleStore {
    private static func fileURL() throws -> URL {
        let dir = try StoragePaths.root().appendingPathComponent("DesignStyles", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("styles.json")
    }

    static func loadCustomStyles() -> [DesignStyle] {
        guard let url = try? fileURL(), let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([DesignStyle].self, from: data) else { return [] }
        return list.filter(\.isValid)
    }

    static func allStyles() -> [DesignStyle] {
        DesignStyle.builtInPresets + loadCustomStyles()
    }

    static func saveCustomStyle(_ style: DesignStyle) throws {
        guard style.isValid else { throw EditError.unsupportedProject }
        var list = loadCustomStyles()
        if let idx = list.firstIndex(where: { $0.id == style.id || $0.name == style.name }) {
            list[idx] = style
        } else {
            list.append(style)
        }
        let data = try JSONEncoder().encode(list)
        try data.write(to: try fileURL(), options: .atomic)
    }

    static func deleteCustomStyle(id: UUID) throws {
        var list = loadCustomStyles()
        list.removeAll { $0.id == id }
        let data = try JSONEncoder().encode(list)
        try data.write(to: try fileURL(), options: .atomic)
    }
}

/// Reusable animated Motion Graphic / Title Card / Lower-Third overlay rendered natively in `StudioVideoCompositor`.
struct MotionGraphicOverlay: Codable, Identifiable, Hashable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case titleCard = "title_card"
        case lowerThird = "lower_third"
        case calloutBadge = "callout_badge"
        case chapterBanner = "chapter_banner"
        case keywordCard = "keyword_card"
        case calloutPointer = "callout_pointer"
        case progressBar = "progress_bar"
        case statMetric = "stat_metric"
        case quoteCard = "quote_card"
        case socialFollow = "social_follow"

        var id: String { rawValue }
        var label: String {
            switch self {
            case .titleCard: "大标题字卡"
            case .lowerThird: "人名条 / Lower-Third"
            case .calloutBadge: "重点强调标签"
            case .chapterBanner: "章节横幅"
            case .keywordCard: "高亮关键词卡片"
            case .calloutPointer: "标注指引框"
            case .progressBar: "动态进度条"
            case .statMetric: "数据指标卡"
            case .quoteCard: "金句引述卡"
            case .socialFollow: "关注点赞条"
            }
        }

        var icon: String {
            switch self {
            case .titleCard: "textformat.size.larger"
            case .lowerThird: "person.text.rectangle"
            case .calloutBadge: "tag.fill"
            case .chapterBanner: "bookmark.fill"
            case .keywordCard: "highlighter"
            case .calloutPointer: "arrow.up.left.and.arrow.down.right.circle.fill"
            case .progressBar: "chart.bar.fill"
            case .statMetric: "number.square.fill"
            case .quoteCard: "quote.opening"
            case .socialFollow: "bell.badge.fill"
            }
        }

        var defaultAccentHex: String {
            switch self {
            case .titleCard: "#F59E0B"
            case .lowerThird: "#3B82F6"
            case .calloutBadge: "#EF4444"
            case .chapterBanner: "#8B5CF6"
            case .keywordCard: "#F97316"
            case .calloutPointer: "#06B6D4"
            case .progressBar: "#10B981"
            case .statMetric: "#6366F1"
            case .quoteCard: "#EC4899"
            case .socialFollow: "#F43F5E"
            }
        }

        var defaultTitle: String {
            switch self {
            case .titleCard: "核心主题标题"
            case .lowerThird: "主讲人姓名"
            case .calloutBadge: "划重点"
            case .chapterBanner: "01 / 第一章"
            case .keywordCard: "关键洞察"
            case .calloutPointer: "注意这里"
            case .progressBar: "章节进度"
            case .statMetric: "98.5%"
            case .quoteCard: "把复杂的事讲清楚，就是最好的剪辑。"
            case .socialFollow: "点赞 · 关注不迷路"
            }
        }

        var defaultSubtitle: String {
            switch self {
            case .titleCard: "副标题或核心观点说明"
            case .lowerThird: "头衔 / 身份说明"
            case .calloutBadge: "核心要点提醒"
            case .chapterBanner: "本节要点概览"
            case .keywordCard: "一句话补充解释关键词"
            case .calloutPointer: "细节标注说明"
            case .progressBar: "正在进行中"
            case .statMetric: "核心增长指标同比提升"
            case .quoteCard: "— 出处 / 作者"
            case .socialFollow: "@你的账号名"
            }
        }
    }

    var id = UUID()
    var kind: Kind = .lowerThird
    var start: Double
    var end: Double
    var title: String
    var subtitle: String?
    var accentHex: String?
    var position: CaptionStyle.VerticalPosition = .bottom

    var isValid: Bool {
        start.isFinite && end.isFinite && start >= 0 && end > start && end <= 86_400
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.count <= 120
            && (subtitle?.count ?? 0) <= 160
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

enum KeyframeEasing: String, Codable, CaseIterable, Identifiable {
    case linear
    case easeIn
    case easeOut
    case easeInOut

    var id: String { rawValue }
    var label: String {
        switch self {
        case .linear: "线性"
        case .easeIn: "缓入"
        case .easeOut: "缓出"
        case .easeInOut: "缓入缓出"
        }
    }

    func apply(_ u: Double) -> Double {
        let t = max(0, min(1, u))
        switch self {
        case .linear: return t
        case .easeIn: return t * t
        case .easeOut: return 1 - (1 - t) * (1 - t)
        case .easeInOut: return t * t * (3.0 - 2.0 * t)
        }
    }
}

enum SpeedCurvePreset: String, Codable, CaseIterable, Identifiable {
    case none
    case montage
    case heroMoment
    case bullet
    case jumpCut
    case flashIn
    case flashOut

    var id: String { rawValue }
    var label: String {
        switch self {
        case .none: "恒速"
        case .montage: "蒙太奇"
        case .heroMoment: "英雄时刻"
        case .bullet: "子弹时间"
        case .jumpCut: "跳切加速"
        case .flashIn: "先快后慢"
        case .flashOut: "先慢后快"
        }
    }

    /// Suggested effective playback multiplier when applied as a quick curve preset.
    var effectiveSpeedMultiplier: Double {
        switch self {
        case .none: 1.0
        case .montage: 1.35
        case .heroMoment: 0.65
        case .bullet: 0.5
        case .jumpCut: 1.8
        case .flashIn: 1.25
        case .flashOut: 1.25
        }
    }
}

struct ClipKeyframe: Codable, Identifiable, Hashable {
    var id = UUID()
    /// Time in seconds relative to the clip's timeline start (0 = clip start).
    var time: Double
    var opacity: Double?
    var zoom: Double?
    var offsetX: Double?
    var offsetY: Double?
    var rotation: Double?
    var easing: KeyframeEasing?

    var isValid: Bool {
        time.isFinite && (0...86_400).contains(time)
            && (0...1).contains(opacity ?? 1)
            && (0.1...8).contains(zoom ?? 1)
            && (-1...1).contains(offsetX ?? 0)
            && (-1...1).contains(offsetY ?? 0)
            && (-180...180).contains(rotation ?? 0)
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
    var speedCurve: SpeedCurvePreset?
    var colorFilter: ColorFilterPreset?
    var lutURL: URL?
    var lutIntensity: Double?
    var keying: KeyingSettings?
    var audioEffects: AudioEffectSettings?
    var processedAudioURL: URL?
    var exposure: Double?
    var contrast: Double?
    var saturation: Double?
    var temperature: Double?
    var shadowLift: Double?
    var midtoneGamma: Double?
    var highlightGain: Double?
    var vignette: Double?
    var blurRadius: Double?
    var sharpen: Double?
    var filmGrain: Double?
    var glitchSplit: Double?
    var cameraShake: Double?
    var localMosaic: Double?
    var stageSpotlight: Double?
    var retroCRT: Double?
    var tiltShift: Double?
    var magnify: Double?
    var beautySmooth: Double?
    var beautyBrighten: Double?
    var beautyRosy: Double?
    var offsetX: Double?
    var offsetY: Double?
    var rotation: Double?
    var flipHorizontal: Bool?
    var flipVertical: Bool?
    var maskShape: MaskShape?
    var cropTop: Double?
    var cropBottom: Double?
    var cropLeft: Double?
    var cropRight: Double?
    var keyframes: [ClipKeyframe]?
    var transitionIn: VideoTransitionPreset?
    var transitionDuration: Double?
    var verticalBlurFill: Bool?
    var disabled: Bool?
    var title: String?
    var originalURL: URL?

    var track: Int { lane ?? 1 }
    var effectiveSpeed: Double { speed ?? 1 }
    var length: Double { (end - start) / effectiveSpeed }
    var isDisabled: Bool { disabled == true }

    func applyingAttributes(from source: Clip) -> Clip {
        var copy = self
        copy.volume = source.volume
        copy.opacity = source.opacity
        copy.zoom = source.zoom
        copy.fadeIn = source.fadeIn
        copy.fadeOut = source.fadeOut
        copy.zoomEnd = source.zoomEnd
        copy.colorFilter = source.colorFilter
        copy.lutURL = source.lutURL
        copy.lutIntensity = source.lutIntensity
        copy.keying = source.keying
        copy.audioEffects = source.audioEffects
        copy.exposure = source.exposure
        copy.contrast = source.contrast
        copy.saturation = source.saturation
        copy.temperature = source.temperature
        copy.shadowLift = source.shadowLift
        copy.midtoneGamma = source.midtoneGamma
        copy.highlightGain = source.highlightGain
        copy.vignette = source.vignette
        copy.blurRadius = source.blurRadius
        copy.sharpen = source.sharpen
        copy.filmGrain = source.filmGrain
        copy.glitchSplit = source.glitchSplit
        copy.cameraShake = source.cameraShake
        copy.localMosaic = source.localMosaic
        copy.stageSpotlight = source.stageSpotlight
        copy.retroCRT = source.retroCRT
        copy.tiltShift = source.tiltShift
        copy.magnify = source.magnify
        copy.beautySmooth = source.beautySmooth
        copy.beautyBrighten = source.beautyBrighten
        copy.beautyRosy = source.beautyRosy
        copy.speedCurve = source.speedCurve
        copy.offsetX = source.offsetX
        copy.offsetY = source.offsetY
        copy.rotation = source.rotation
        copy.flipHorizontal = source.flipHorizontal
        copy.flipVertical = source.flipVertical
        copy.maskShape = source.maskShape
        copy.cropTop = source.cropTop
        copy.cropBottom = source.cropBottom
        copy.cropLeft = source.cropLeft
        copy.cropRight = source.cropRight
        copy.keyframes = source.keyframes
        copy.transitionIn = source.transitionIn
        copy.transitionDuration = source.transitionDuration
        copy.verticalBlurFill = source.verticalBlurFill
        return copy
    }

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
        if let lut = lutURL {
            list.append("LUT:\(lut.deletingPathExtension().lastPathComponent)")
        }
        if let key = keying, key.isActive {
            list.append(key.mode == .portraitCutout ? "AI抠像" : (key.mode == .greenScreen ? "绿幕" : "蓝幕"))
        }
        if let afx = audioEffects, afx.isActive {
            list.append(afx.voiceIsolation ? "人声降噪" : "音效")
        }
        if let tr = transitionIn, tr != .none {
            list.append("转场:\(tr.label)")
        }
        if let mask = maskShape, mask != .none {
            list.append(mask.label)
        }
        if let kfs = keyframes, !kfs.isEmpty {
            list.append("关键帧×\(kfs.count)")
        }
        if verticalBlurFill == true {
            list.append("模糊背景")
        }
        return list
    }

    static var visualEffects: [(name: String, key: WritableKeyPath<Clip, Double?>)] {
        [("相机抖动", \.cameraShake), ("局部马赛克", \.localMosaic), ("舞台聚光灯", \.stageSpotlight),
         ("复古 CRT", \.retroCRT), ("移轴景深", \.tiltShift), ("中心放大镜", \.magnify),
         ("色差故障", \.glitchSplit), ("胶片颗粒", \.filmGrain), ("暗角", \.vignette),
         ("高斯模糊", \.blurRadius), ("清晰锐化", \.sharpen)]
    }

    mutating func clearVisualEffects() {
        for effect in Self.visualEffects { self[keyPath: effect.key] = nil }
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
        audioPart.lutURL = nil
        audioPart.lutIntensity = nil
        audioPart.keying = nil
        audioPart.exposure = nil
        audioPart.contrast = nil
        audioPart.saturation = nil
        audioPart.temperature = nil
        audioPart.clearVisualEffects()
        audioPart.beautySmooth = nil
        audioPart.offsetX = nil
        audioPart.offsetY = nil
        audioPart.rotation = nil
        audioPart.flipHorizontal = nil
        audioPart.flipVertical = nil
        audioPart.maskShape = nil
        audioPart.cropTop = nil
        audioPart.cropBottom = nil
        audioPart.cropLeft = nil
        audioPart.cropRight = nil
        audioPart.keyframes = nil
        audioPart.transitionIn = nil
        audioPart.transitionDuration = nil
        audioPart.verticalBlurFill = nil
        return (videoPart, audioPart)
    }

    var isValid: Bool {
        url.isFileURL && (originalURL?.isFileURL ?? true) && (lutURL?.isFileURL ?? true)
            && (processedAudioURL?.isFileURL ?? true)
            && (keying?.isValid ?? true)
            && (audioEffects?.isValid ?? true)
            && (0...1).contains(lutIntensity ?? 1)
            && duration.isFinite && start.isFinite && end.isFinite
            && start >= 0 && end > start && end <= duration && duration <= 86_400
            && (0...86_400).contains(position ?? 0) && (-32...32).contains(track) && track != 0
            && (0...1).contains(volume ?? 1) && (0...1).contains(opacity ?? 1)
            && (0.1...8).contains(zoom ?? 1)
            && (0.1...8).contains(zoomEnd ?? zoom ?? 1)
            && effectiveSpeed.isFinite && (0.25...4).contains(effectiveSpeed)
            && (-2.0...2.0).contains(exposure ?? 0)
            && (0.4...2.2).contains(contrast ?? 1)
            && (0.0...2.2).contains(saturation ?? 1)
            && (-1.0...1.0).contains(temperature ?? 0)
            && (0.0...2.0).contains(vignette ?? 0)
            && (0.0...30.0).contains(blurRadius ?? 0)
            && (0.0...2.0).contains(sharpen ?? 0)
            && (0.0...1.0).contains(filmGrain ?? 0)
            && (0.0...1.0).contains(glitchSplit ?? 0)
            && (0.0...1.0).contains(beautySmooth ?? 0)
            && (-1.0...1.0).contains(offsetX ?? 0)
            && (-1.0...1.0).contains(offsetY ?? 0)
            && (-180.0...180.0).contains(rotation ?? 0)
            && (0.0...0.45).contains(cropTop ?? 0)
            && (0.0...0.45).contains(cropBottom ?? 0)
            && (0.0...0.45).contains(cropLeft ?? 0)
            && (0.0...0.45).contains(cropRight ?? 0)
            && (keyframes ?? []).allSatisfy(\.isValid)
            && (0.05...5.0).contains(transitionDuration ?? 0.5)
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
    case lockedTrack, incompatibleReplacement, invalidExportRange

    var errorDescription: String? {
        switch self {
        case .invalidClip(let name): "片段时间范围无效：\(name)"
        case .missingVideo(let name): "无法读取视频轨：\(name)"
        case .cannotCreateTrack: "无法创建剪辑轨道"
        case .cannotExport: "无法将当前时间线导出为 MP4"
        case .unsupportedProject: "此版本无法打开该工程"
        case .lockedTrack: "这项操作会修改已锁定的轨道，请先在轨道头解锁。"
        case .incompatibleReplacement: "替换素材需要覆盖所有序列中引用的源时间范围，并包含对应的音视频轨。"
        case .invalidExportRange: "导出区间需要位于当前时间线内，且至少包含一帧。"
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

    func scaled(to target: CGSize) -> Self {
        let scale = CGAffineTransform(scaleX: target.width / canvas.width, y: target.height / canvas.height)
        return Self(
            trackID: trackID, range: range, naturalSize: naturalSize, preferredTransform: preferredTransform,
            orientedSize: orientedSize, baseTransformTopLeft: baseTransformTopLeft.concatenating(scale),
            fillTransformTopLeft: fillTransformTopLeft.concatenating(scale), canvas: target, clip: clip
        )
    }

    func alpha(at time: CMTime) -> CGFloat {
        let fadeIn = min(clip.fadeIn ?? 0, range.duration.seconds / 2)
        let fadeOut = min(clip.fadeOut ?? 0, range.duration.seconds / 2)
        let elapsed = (time - range.start).seconds
        let incoming = fadeIn > 0 ? elapsed / fadeIn : 1
        let outgoing = fadeOut > 0 ? (range.end - time).seconds / fadeOut : 1
        let kfOpacity = interpolatedKeyframe(at: elapsed)?.opacity ?? (clip.opacity ?? 1)
        return CGFloat(max(0, min(1, incoming, outgoing)) * kfOpacity)
    }

    private func interpolatedKeyframe(at elapsed: Double) -> (opacity: Double?, zoom: Double?, offsetX: Double?, offsetY: Double?, rotation: Double?)? {
        guard let kfs = clip.keyframes, !kfs.isEmpty else { return nil }
        let sorted = kfs.sorted { $0.time < $1.time }
        func lerp(_ a: Double?, _ b: Double?, _ t: Double) -> Double? {
            switch (a, b) {
            case let (x?, y?): x + (y - x) * t
            case let (x?, nil): x
            case let (nil, y?): y
            case (nil, nil): nil
            }
        }
        if elapsed <= sorted[0].time {
            let k = sorted[0]
            return (k.opacity, k.zoom, k.offsetX, k.offsetY, k.rotation)
        }
        if elapsed >= sorted[sorted.count - 1].time {
            let k = sorted[sorted.count - 1]
            return (k.opacity, k.zoom, k.offsetX, k.offsetY, k.rotation)
        }
        for i in 0..<(sorted.count - 1) {
            let a = sorted[i], b = sorted[i + 1]
            if elapsed >= a.time && elapsed <= b.time {
                let span = max(1e-5, b.time - a.time)
                let u = (elapsed - a.time) / span
                let eased = (a.easing ?? .easeInOut).apply(u)
                return (
                    lerp(a.opacity, b.opacity, eased),
                    lerp(a.zoom, b.zoom, eased),
                    lerp(a.offsetX, b.offsetX, eased),
                    lerp(a.offsetY, b.offsetY, eased),
                    lerp(a.rotation, b.rotation, eased)
                )
            }
        }
        return nil
    }

    func ciForegroundTransform(at time: CMTime) -> CGAffineTransform {
        let elapsed = (time - range.start).seconds
        let kf = interpolatedKeyframe(at: elapsed)
        let start = clip.zoom ?? 1
        let end = clip.zoomEnd ?? start
        var topLeftTransform: CGAffineTransform
        if let kfZoom = kf?.zoom {
            let scale = CGFloat(kfZoom / max(0.01, start))
            topLeftTransform = baseTransformTopLeft.concatenating(CGAffineTransform(
                a: scale, b: 0, c: 0, d: scale,
                tx: canvas.width * (1 - scale) / 2,
                ty: canvas.height * (1 - scale) / 2
            ))
        } else if end != start, range.duration.seconds > 0 {
            let progress = max(0, min(1, elapsed / range.duration.seconds))
            let scale = CGFloat((start + (end - start) * progress) / start)
            topLeftTransform = baseTransformTopLeft.concatenating(CGAffineTransform(
                a: scale, b: 0, c: 0, d: scale,
                tx: canvas.width * (1 - scale) / 2,
                ty: canvas.height * (1 - scale) / 2
            ))
        } else {
            topLeftTransform = baseTransformTopLeft
        }

        // Flip, rotation, and position offset around canvas center
        let cx = canvas.width / 2
        let cy = canvas.height / 2
        let fx: CGFloat = clip.flipHorizontal == true ? -1 : 1
        let fy: CGFloat = clip.flipVertical == true ? -1 : 1
        let rotRad = CGFloat((kf?.rotation ?? clip.rotation ?? 0) * .pi / 180.0)
        var tx = CGFloat(kf?.offsetX ?? clip.offsetX ?? 0) * canvas.width
        var ty = CGFloat(kf?.offsetY ?? clip.offsetY ?? 0) * canvas.height
        var trScale: CGFloat = 1.0

        // Entrance transition motion (slide / zoom)
        if let tr = clip.transitionIn, tr != .none {
            let trDur = min(clip.transitionDuration ?? 0.5, range.duration.seconds / 2)
            let elapsed = (time - range.start).seconds
            if trDur > 0.01 && elapsed >= 0 && elapsed < trDur {
                let p = max(0, min(1, elapsed / trDur))
                let eased = 1.0 - pow(1.0 - p, 3.0)
                let rem = CGFloat(1.0 - eased)
                switch tr {
                case .slideLeft: tx += canvas.width * rem
                case .slideRight: tx -= canvas.width * rem
                case .slideUp: ty += canvas.height * rem
                case .zoomIn: trScale = CGFloat(0.65 + 0.35 * eased)
                default: break
                }
            }
        }

        if fx != 1 || fy != 1 || abs(rotRad) > 0.0001 || abs(tx) > 0.1 || abs(ty) > 0.1 || abs(trScale - 1) > 0.001 {
            var extra = CGAffineTransform(translationX: -cx, y: -cy)
            if fx != 1 || fy != 1 || trScale != 1 {
                extra = extra.concatenating(CGAffineTransform(scaleX: fx * trScale, y: fy * trScale))
            }
            if abs(rotRad) > 0.0001 {
                extra = extra.concatenating(CGAffineTransform(rotationAngle: rotRad))
            }
            extra = extra.concatenating(CGAffineTransform(translationX: cx + tx, y: cy + ty))
            topLeftTransform = topLeftTransform.concatenating(extra)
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
    let overlays: [MotionGraphicOverlay]
    let transparentBackground: Bool

    init(timeRange: CMTimeRange, layers: [CompositorLayerSpec], captions: [Caption], captionStyle: CaptionStyle,
         overlays: [MotionGraphicOverlay] = [], transparentBackground: Bool) {
        self.timeRange = timeRange
        self.layers = layers
        self.captions = captions
        self.captionStyle = captionStyle
        self.overlays = overlays
        self.transparentBackground = transparentBackground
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
        var composite = CIImage(color: instruction.transparentBackground ? .clear : .black).cropped(to: canvasRect)

        // Composite bottom-to-top (lowest positive track first, highest track on top)
        for layer in instruction.layers.reversed() {
            let opacity = layer.alpha(at: time)
            guard opacity > 0.001,
                  let sourceBuffer = request.sourceFrame(byTrackID: layer.trackID) else { continue }
            let rawImage = CIImage(cvPixelBuffer: sourceBuffer)
            let graded = Self.applyColorGrading(to: rawImage, clip: layer.clip)
            var keyed = Self.applyKeying(to: graded, sourceBuffer: sourceBuffer, clip: layer.clip)
            let cL = layer.clip.cropLeft ?? 0, cR = layer.clip.cropRight ?? 0
            let cT = layer.clip.cropTop ?? 0, cB = layer.clip.cropBottom ?? 0
            if cL > 0.001 || cR > 0.001 || cT > 0.001 || cB > 0.001 {
                let ext = keyed.extent
                let cropRect = CGRect(
                    x: ext.minX + ext.width * cL,
                    y: ext.minY + ext.height * cB,
                    width: max(2, ext.width * (1 - cL - cR)),
                    height: max(2, ext.height * (1 - cT - cB))
                )
                keyed = keyed.cropped(to: cropRect)
            }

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

            var foreground = keyed.transformed(by: layer.ciForegroundTransform(at: time)).cropped(to: canvasRect)
            foreground = Self.applyPixelEffects(to: foreground, clip: layer.clip, canvasRect: canvasRect, at: time)
            foreground = Self.applyMask(to: foreground, shape: layer.clip.maskShape, canvasRect: canvasRect)

            var effectiveOpacity = opacity
            if let tr = layer.clip.transitionIn, tr != .none {
                let trDur = min(layer.clip.transitionDuration ?? 0.5, layer.range.duration.seconds / 2)
                let elapsed = (time - layer.range.start).seconds
                if trDur > 0.01 && elapsed >= 0 && elapsed < trDur {
                    let p = max(0, min(1, elapsed / trDur))
                    switch tr {
                    case .crossDissolve:
                        effectiveOpacity *= CGFloat(p)
                    case .dipToBlack:
                        let fade = p < 0.5 ? 0.0 : (p - 0.5) * 2.0
                        effectiveOpacity *= CGFloat(fade)
                        let blackOverlay = CIImage(color: .black).cropped(to: canvasRect)
                        let blackAlpha = CGFloat(p < 0.5 ? p * 2.0 : (1.0 - p) * 2.0)
                        composite = Self.multiplyAlpha(blackOverlay, by: blackAlpha).composited(over: composite)
                    case .flashWhite:
                        let flashAlpha = CGFloat(sin(p * .pi) * 0.92)
                        let white = CIImage(color: .white).cropped(to: canvasRect)
                        foreground = Self.multiplyAlpha(white, by: flashAlpha).composited(over: foreground)
                    case .rackFocusBlur:
                        let radius = CGFloat((1.0 - p) * 28.0)
                        foreground = foreground.clampedToExtent()
                            .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: radius])
                            .cropped(to: canvasRect)
                        effectiveOpacity *= CGFloat(min(1, p * 1.4))
                    case .wipeLeft:
                        let revealW = canvasRect.width * CGFloat(p)
                        foreground = foreground.cropped(to: CGRect(x: 0, y: 0, width: revealW, height: canvasRect.height))
                    case .circleWipe:
                        let maxR = hypot(canvasRect.width, canvasRect.height) * 0.55
                        let r = maxR * CGFloat(p)
                        let mask = CIFilter(name: "CIRadialGradient", parameters: [
                            "inputCenter": CIVector(x: canvasRect.midX, y: canvasRect.midY),
                            "inputRadius0": max(0, r - 6),
                            "inputRadius1": r + 6,
                            "inputColor0": CIColor.white,
                            "inputColor1": CIColor.clear
                        ])?.outputImage?.cropped(to: canvasRect)
                        if let mask {
                            foreground = foreground.applyingFilter("CIBlendWithMask", parameters: [
                                kCIInputBackgroundImageKey: CIImage.empty(),
                                kCIInputMaskImageKey: mask
                            ])
                        }
                    default:
                        break
                    }
                }
            }

            if effectiveOpacity < 0.999 {
                foreground = Self.multiplyAlpha(foreground, by: effectiveOpacity)
            }
            composite = foreground.composited(over: composite)
        }

        if !instruction.overlays.isEmpty {
            composite = MotionGraphicRenderer.overlay(
                composite, at: time.seconds, overlays: instruction.overlays
            )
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
        case .logToRec709:
            image = image
                .applyingFilter("CIColorControls", parameters: [
                    kCIInputContrastKey: 1.24,
                    kCIInputSaturationKey: 1.28,
                    kCIInputBrightnessKey: -0.02
                ])
                .applyingFilter("CIGammaAdjust", parameters: ["inputPower": 1.08])
        case .film70s:
            image = image
                .applyingFilter("CIPhotoEffectFade")
                .applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: 6500, y: 0),
                    "inputTargetNeutral": CIVector(x: 5400, y: -10)
                ])
                .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 1.06, kCIInputSaturationKey: 0.94])
        case .moodyCinema:
            image = image
                .applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: -0.18])
                .applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: 6500, y: 0),
                    "inputTargetNeutral": CIVector(x: 7200, y: -6)
                ])
                .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 1.18, kCIInputSaturationKey: 0.86])
        case .warmNostalgia:
            image = image
                .applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: 6500, y: 0),
                    "inputTargetNeutral": CIVector(x: 5200, y: 6)
                ])
                .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 1.04, kCIInputSaturationKey: 1.08, kCIInputBrightnessKey: 0.03])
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
        if let lutURL = clip.lutURL {
            let intensity = clip.lutIntensity ?? 1.0
            if intensity > 0.001 {
                image = CubeLUT.apply(url: lutURL, intensity: intensity, to: image)
            }
        }
        let temp = clip.temperature ?? 0
        if abs(temp) > 0.01 {
            image = image.applyingFilter("CITemperatureAndTint", parameters: [
                "inputNeutral": CIVector(x: 6500, y: 0),
                "inputTargetNeutral": CIVector(x: 6500 - temp * 2400, y: temp * 18)
            ])
        }
        let lift = clip.shadowLift ?? 0
        let gamma = clip.midtoneGamma ?? 1
        let gain = clip.highlightGain ?? 1
        if abs(lift) > 0.005 || abs(gain - 1) > 0.005 {
            image = image.applyingFilter("CIHighlightShadowAdjust", parameters: [
                "inputShadowAmount": max(-1, min(1, lift)),
                "inputHighlightAmount": max(0.2, min(1.8, gain))
            ])
        }
        if abs(gamma - 1) > 0.005 {
            image = image.applyingFilter("CIGammaAdjust", parameters: [
                "inputPower": max(0.35, min(2.5, 1.0 / max(0.35, gamma)))
            ])
        }
        return image
    }

    private static func applyPixelEffects(to input: CIImage, clip: Clip, canvasRect: CGRect, at time: CMTime) -> CIImage {
        var image = input
        if let blur = clip.blurRadius, blur > 0.1 {
            image = image.clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: blur])
                .cropped(to: canvasRect)
        }
        if let sharp = clip.sharpen, sharp > 0.02 {
            image = image.applyingFilter("CISharpenLuminance", parameters: [kCIInputSharpnessKey: sharp])
        }
        if let beauty = clip.beautySmooth, beauty > 0.02 {
            let smoothed = image
                .applyingFilter("CINoiseReduction", parameters: [
                    "inputNoiseLevel": 0.015 + beauty * 0.045,
                    "inputSharpness": 0.35
                ])
                .applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: beauty * 0.14])
                .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 1.0 + beauty * 0.04])
            let alpha = CGFloat(min(0.82, beauty * 0.78))
            image = Self.multiplyAlpha(smoothed, by: alpha).composited(over: image).cropped(to: canvasRect)
        }
        if let brighten = clip.beautyBrighten, brighten > 0.02 {
            image = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: brighten * 0.45])
        }
        if let rosy = clip.beautyRosy, rosy > 0.02 {
            image = image.applyingFilter("CITemperatureAndTint", parameters: [
                "inputNeutral": CIVector(x: 6500, y: 0),
                "inputTargetNeutral": CIVector(x: 6500 - rosy * 550, y: rosy * 22)
            ])
        }
        if let shake = clip.cameraShake, shake > 0.02 {
            let t = time.seconds
            let dx = CGFloat(sin(t * 29.0) * 14.0 * shake + cos(t * 17.0) * 6.0 * shake)
            let dy = CGFloat(cos(t * 23.0) * 12.0 * shake + sin(t * 31.0) * 5.0 * shake)
            let zoomPad = CGFloat(1.0 + shake * 0.08)
            let cx = canvasRect.midX, cy = canvasRect.midY
            let xform = CGAffineTransform(translationX: cx + dx, y: cy + dy)
                .scaledBy(x: zoomPad, y: zoomPad)
                .translatedBy(x: -cx, y: -cy)
            image = image.transformed(by: xform).cropped(to: canvasRect)
        }
        if let mosaic = clip.localMosaic, mosaic > 0.02 {
            let scale = max(4.0, mosaic * 42.0)
            image = image.applyingFilter("CIPixellate", parameters: [
                kCIInputScaleKey: scale,
                kCIInputCenterKey: CIVector(x: canvasRect.midX, y: canvasRect.midY)
            ]).cropped(to: canvasRect)
        }
        if let spot = clip.stageSpotlight, spot > 0.02 {
            let minDim = min(canvasRect.width, canvasRect.height)
            let r0 = minDim * CGFloat(0.24 - spot * 0.08)
            let r1 = minDim * CGFloat(0.58 - spot * 0.14)
            if let mask = CIFilter(name: "CIRadialGradient", parameters: [
                "inputCenter": CIVector(x: canvasRect.midX, y: canvasRect.midY),
                "inputRadius0": max(20, r0),
                "inputRadius1": max(40, r1),
                "inputColor0": CIColor.white,
                "inputColor1": CIColor.black
            ])?.outputImage?.cropped(to: canvasRect) {
                let darkened = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: -1.8 * spot])
                image = image.applyingFilter("CIBlendWithMask", parameters: [
                    kCIInputBackgroundImageKey: darkened,
                    kCIInputMaskImageKey: mask
                ]).cropped(to: canvasRect)
            }
        }
        if let crt = clip.retroCRT, crt > 0.02 {
            let vintage = image.applyingFilter("CIColorControls", parameters: [
                kCIInputContrastKey: 1.0 + crt * 0.25,
                kCIInputSaturationKey: 1.0 - crt * 0.25
            ])
            if let stripes = CIFilter(name: "CIStripesGenerator", parameters: [
                "inputColor0": CIColor(red: 0, green: 0, blue: 0, alpha: CGFloat(crt * 0.32)),
                "inputColor1": CIColor.clear,
                "inputWidth": 3.0
            ])?.outputImage?.transformed(by: CGAffineTransform(rotationAngle: .pi / 2)).cropped(to: canvasRect) {
                image = stripes.composited(over: vintage).cropped(to: canvasRect)
            } else {
                image = vintage
            }
        }
        if let tilt = clip.tiltShift, tilt > 0.02 {
            let blurred = image.clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: tilt * 14.0])
                .cropped(to: canvasRect)
            let bandH = canvasRect.height * 0.34
            let sharpRect = CGRect(x: 0, y: canvasRect.midY - bandH / 2, width: canvasRect.width, height: bandH)
            let mask = CIImage(color: .white).cropped(to: sharpRect)
                .composited(over: CIImage(color: .black).cropped(to: canvasRect))
                .clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: canvasRect.height * 0.08])
                .cropped(to: canvasRect)
            image = image.applyingFilter("CIBlendWithMask", parameters: [
                kCIInputBackgroundImageKey: blurred,
                kCIInputMaskImageKey: mask
            ]).cropped(to: canvasRect)
        }
        if let mag = clip.magnify, mag > 0.02 {
            let radius = min(canvasRect.width, canvasRect.height) * 0.26
            image = image.applyingFilter("CIBumpDistortion", parameters: [
                kCIInputCenterKey: CIVector(x: canvasRect.midX, y: canvasRect.midY),
                kCIInputRadiusKey: radius,
                kCIInputScaleKey: mag * 0.65
            ]).cropped(to: canvasRect)
        }
        if let vig = clip.vignette, vig > 0.02 {
            image = image.applyingFilter("CIVignette", parameters: [
                kCIInputIntensityKey: vig,
                kCIInputRadiusKey: max(1.0, min(canvasRect.width, canvasRect.height) / 360.0)
            ])
        }
        if let glitch = clip.glitchSplit, glitch > 0.02 {
            let shift = CGFloat(glitch * 18.0)
            let redOnly = image.applyingFilter("CIColorMatrix", parameters: [
                "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
                "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0)
            ]).transformed(by: CGAffineTransform(translationX: shift, y: 0))
            let cyanOnly = image.applyingFilter("CIColorMatrix", parameters: [
                "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
                "inputBVector": CIVector(x: 0, y: 0, z: 1, w: 0)
            ]).transformed(by: CGAffineTransform(translationX: -shift, y: 0))
            image = redOnly.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: cyanOnly])
                .cropped(to: canvasRect)
        }
        if let grain = clip.filmGrain, grain > 0.02 {
            if let noise = CIFilter(name: "CIRandomGenerator")?.outputImage {
                let jitter = CGAffineTransform(translationX: CGFloat((time.seconds * 137).truncatingRemainder(dividingBy: 97)),
                                               y: CGFloat((time.seconds * 251).truncatingRemainder(dividingBy: 89)))
                let monoNoise = noise.transformed(by: jitter)
                    .cropped(to: canvasRect)
                    .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0, kCIInputContrastKey: 1.4])
                    .applyingFilter("CIColorMatrix", parameters: ["inputAVector": CIVector(x: 0, y: 0, z: 0, w: CGFloat(grain * 0.22))])
                image = monoNoise.composited(over: image).cropped(to: canvasRect)
            }
        }
        return image
    }

    private static func applyMask(to input: CIImage, shape: MaskShape?, canvasRect: CGRect) -> CIImage {
        guard let shape, shape != .none else { return input }
        switch shape {
        case .none:
            return input
        case .splitLeft:
            return input.cropped(to: CGRect(x: 0, y: 0, width: canvasRect.width / 2, height: canvasRect.height))
        case .splitRight:
            return input.cropped(to: CGRect(x: canvasRect.width / 2, y: 0, width: canvasRect.width / 2, height: canvasRect.height))
        case .circle, .roundedRect:
            let w = Int(canvasRect.width)
            let h = Int(canvasRect.height)
            guard w > 8, h > 8,
                  let cs = CGColorSpace(name: CGColorSpace.sRGB),
                  let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return input }
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            if shape == .circle {
                let side = min(canvasRect.width, canvasRect.height) * 0.86
                let rect = CGRect(x: (canvasRect.width - side) / 2, y: (canvasRect.height - side) / 2, width: side, height: side)
                ctx.fillEllipse(in: rect)
            } else {
                let inset = min(canvasRect.width, canvasRect.height) * 0.06
                let rect = canvasRect.insetBy(dx: inset, dy: inset)
                let r = min(rect.width, rect.height) * 0.08
                ctx.addPath(CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil))
                ctx.fillPath()
            }
            guard let maskCG = ctx.makeImage() else { return input }
            return input.applyingFilter("CIBlendWithMask", parameters: [
                kCIInputBackgroundImageKey: CIImage.empty(),
                kCIInputMaskImageKey: CIImage(cgImage: maskCG)
            ])
        }
    }

    private static let chromaCubeCache = OSAllocatedUnfairLock<[KeyingSettings: Data]>(initialState: [:])

    private static func applyKeying(to input: CIImage, sourceBuffer: CVPixelBuffer, clip: Clip) -> CIImage {
        guard let keying = clip.keying, keying.isActive else { return input }
        switch keying.mode {
        case .none:
            return input
        case .portraitCutout:
            let request = VNGeneratePersonSegmentationRequest()
            request.qualityLevel = .balanced
            request.outputPixelFormat = kCVPixelFormatType_OneComponent8
            let handler = VNImageRequestHandler(cvPixelBuffer: sourceBuffer, options: [:])
            try? handler.perform([request])
            guard let maskBuffer = request.results?.first?.pixelBuffer else { return input }
            var maskImage = CIImage(cvPixelBuffer: maskBuffer)
            let scaleX = input.extent.width / max(1, maskImage.extent.width)
            let scaleY = input.extent.height / max(1, maskImage.extent.height)
            maskImage = maskImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
            if keying.smoothness > 0.005 {
                let radius = keying.smoothness * 10.0
                maskImage = maskImage
                    .clampedToExtent()
                    .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: radius])
                    .cropped(to: input.extent)
            }
            return input.applyingFilter("CIBlendWithMask", parameters: [
                kCIInputBackgroundImageKey: CIImage.empty(),
                kCIInputMaskImageKey: maskImage
            ])
        case .greenScreen, .blueScreen:
            let cubeData = chromaKeyCube(for: keying)
            return input.applyingFilter("CIColorCube", parameters: [
                "inputCubeDimension": 32,
                "inputCubeData": cubeData
            ])
        }
    }

    private static func chromaKeyCube(for settings: KeyingSettings) -> Data {
        if let hit = chromaCubeCache.withLock({ $0[settings] }) { return hit }
        let dim = 32
        var floats = [Float]()
        floats.reserveCapacity(dim * dim * dim * 4)
        let isGreen = settings.mode == .greenScreen
        let targetHue: Float = isGreen ? (120.0 / 360.0) : (240.0 / 360.0)
        let tol = Float(settings.sensitivity) * 0.28 // hue half-width
        let feather = max(0.015, Float(settings.smoothness) * 0.25)
        let spill = Float(settings.spillSuppression)

        for bIdx in 0..<dim {
            let b = Float(bIdx) / Float(dim - 1)
            for gIdx in 0..<dim {
                let g = Float(gIdx) / Float(dim - 1)
                for rIdx in 0..<dim {
                    let r = Float(rIdx) / Float(dim - 1)
                    let maxC = max(r, max(g, b))
                    let minC = min(r, min(g, b))
                    let delta = maxC - minC
                    let sat = maxC > 1e-5 ? delta / maxC : 0
                    var hue: Float = 0
                    if delta > 1e-5 {
                        if maxC == r {
                            hue = ((g - b) / delta).truncatingRemainder(dividingBy: 6.0) / 6.0
                        } else if maxC == g {
                            hue = (((b - r) / delta) + 2.0) / 6.0
                        } else {
                            hue = (((r - g) / delta) + 4.0) / 6.0
                        }
                        if hue < 0 { hue += 1.0 }
                    }
                    var hueDist = abs(hue - targetHue)
                    if hueDist > 0.5 { hueDist = 1.0 - hueDist }

                    // Require minimum saturation & luminance so dark shadows/whites aren't keyed out
                    let minSat: Float = max(0.12, 0.35 - Float(settings.sensitivity) * 0.25)
                    let minVal: Float = 0.12
                    var alpha: Float = 1.0
                    if sat > minSat && maxC > minVal {
                        let satFactor = min(1.0, (sat - minSat) / 0.15)
                        let keyMask: Float
                        if hueDist <= tol {
                            keyMask = 1.0 * satFactor
                        } else if hueDist < tol + feather {
                            keyMask = (1.0 - (hueDist - tol) / feather) * satFactor
                        } else {
                            keyMask = 0.0
                        }
                        alpha = max(0.0, min(1.0, 1.0 - keyMask))
                    }

                    // Spill suppression on edge pixels
                    var outR = r, outG = g, outB = b
                    if spill > 0.001 && hueDist < tol + feather * 2.0 {
                        if isGreen {
                            let limit = max(r, b)
                            if outG > limit {
                                outG = outG - (outG - limit) * spill * (1.0 - alpha * 0.5)
                            }
                        } else {
                            let limit = max(r, g)
                            if outB > limit {
                                outB = outB - (outB - limit) * spill * (1.0 - alpha * 0.5)
                            }
                        }
                    }

                    // CoreImage CIColorCube expects premultiplied RGBA
                    floats.append(outR * alpha)
                    floats.append(outG * alpha)
                    floats.append(outB * alpha)
                    floats.append(alpha)
                }
            }
        }
        let data = floats.withUnsafeBufferPointer { Data(buffer: $0) }
        chromaCubeCache.withLock { store in
            if store.count > 16 { store.removeAll() }
            store[settings] = data
        }
        return data
    }
}

/// Parses and caches `.cube` 3D LUT files for real-time Metal/CoreImage color grading.
enum CubeLUT {
    struct ParsedCube: Sendable {
        let title: String
        let dimension: Int
        let cubeData: Data
    }

    private struct CacheKey: Hashable {
        let path: String
        let modified: Date?
    }

    private static let cache = OSAllocatedUnfairLock<[CacheKey: ParsedCube]>(initialState: [:])

    static func parse(url: URL) throws -> ParsedCube {
        let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
        if let size = attrs[.size] as? Int, size > 32 * 1024 * 1024 {
            throw CocoaError(.fileReadTooLarge)
        }
        let text = try String(contentsOf: url, encoding: .utf8)
        return try parse(text: text, fallbackTitle: url.deletingPathExtension().lastPathComponent)
    }

    static func parse(text: String, fallbackTitle: String = "LUT") throws -> ParsedCube {
        var title = fallbackTitle
        var dimension = 0
        var domainMin: (Float, Float, Float) = (0, 0, 0)
        var domainMax: (Float, Float, Float) = (1, 1, 1)
        var floats: [Float] = []

        for rawLine in text.split(whereSeparator: \.isNewline) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("TITLE") {
                let rest = line.dropFirst(5).trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                if !rest.isEmpty { title = rest }
                continue
            }
            if line.hasPrefix("LUT_3D_SIZE") {
                let parts = line.split(whereSeparator: \.isWhitespace)
                if parts.count >= 2, let dim = Int(parts[1]), (2...65).contains(dim) {
                    dimension = dim
                    floats.reserveCapacity(dim * dim * dim * 4)
                }
                continue
            }
            if line.hasPrefix("DOMAIN_MIN") {
                let p = line.split(whereSeparator: \.isWhitespace)
                if p.count >= 4, let r = Float(p[1]), let g = Float(p[2]), let b = Float(p[3]) {
                    domainMin = (r, g, b)
                }
                continue
            }
            if line.hasPrefix("DOMAIN_MAX") {
                let p = line.split(whereSeparator: \.isWhitespace)
                if p.count >= 4, let r = Float(p[1]), let g = Float(p[2]), let b = Float(p[3]) {
                    domainMax = (r, g, b)
                }
                continue
            }
            if line.hasPrefix("LUT_1D") || line.hasPrefix("LUT_3D_INPUT_RANGE") { continue }
            let parts = line.split(whereSeparator: \.isWhitespace)
            if parts.count >= 3, let r = Float(parts[0]), let g = Float(parts[1]), let b = Float(parts[2]) {
                let dr = max(1e-6, domainMax.0 - domainMin.0)
                let dg = max(1e-6, domainMax.1 - domainMin.1)
                let db = max(1e-6, domainMax.2 - domainMin.2)
                floats.append(min(1, max(0, (r - domainMin.0) / dr)))
                floats.append(min(1, max(0, (g - domainMin.1) / dg)))
                floats.append(min(1, max(0, (b - domainMin.2) / db)))
                floats.append(1.0)
            }
        }

        let expected = dimension * dimension * dimension * 4
        guard dimension >= 2, floats.count == expected else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let data = floats.withUnsafeBufferPointer { Data(buffer: $0) }
        return ParsedCube(title: title, dimension: dimension, cubeData: data)
    }

    static func cached(url: URL) -> ParsedCube? {
        let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
        let key = CacheKey(path: url.path, modified: modified)
        if let hit = cache.withLock({ $0[key] }) { return hit }
        guard let parsed = try? parse(url: url) else { return nil }
        cache.withLock { store in
            if store.count > 24 { store.removeAll() }
            store[key] = parsed
        }
        return parsed
    }

    static func apply(url: URL, intensity: Double, to input: CIImage) -> CIImage {
        guard let lut = cached(url: url),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return input }
        let transformed = input.applyingFilter("CIColorCubeWithColorSpace", parameters: [
            "inputCubeDimension": lut.dimension,
            "inputCubeData": lut.cubeData,
            "inputColorSpace": colorSpace
        ])
        let alpha = CGFloat(min(1.0, max(0.0, intensity)))
        if alpha >= 0.999 { return transformed }
        let blended = transformed.applyingFilter("CIColorMatrix", parameters: [
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: alpha)
        ])
        return blended.composited(over: input)
    }
}

/// Real-time Video Scope data (Histogram, RGB Parade, Vectorscope) computed from preview frames.
struct VideoScopeData: Sendable, Equatable {
    static let histogramBins = 64
    static let paradeCols = 64
    static let paradeRows = 32
    static let vectorSize = 64

    var lumaHistogram: [Float]
    var redHistogram: [Float]
    var greenHistogram: [Float]
    var blueHistogram: [Float]
    var redParade: [Float]   // paradeCols * paradeRows
    var greenParade: [Float] // paradeCols * paradeRows
    var blueParade: [Float]  // paradeCols * paradeRows
    var vectorscope: [Float] // vectorSize * vectorSize

    static func analyze(_ image: CGImage) -> VideoScopeData? {
        let w = 160
        let h = 90
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: &pixels, width: w, height: h, bitsPerComponent: 8,
                bytesPerRow: w * 4, space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else { return nil }
        ctx.interpolationQuality = .low
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

        var lumaH = [Float](repeating: 0, count: histogramBins)
        var rH = [Float](repeating: 0, count: histogramBins)
        var gH = [Float](repeating: 0, count: histogramBins)
        var bH = [Float](repeating: 0, count: histogramBins)
        var rP = [Float](repeating: 0, count: paradeCols * paradeRows)
        var gP = [Float](repeating: 0, count: paradeCols * paradeRows)
        var bP = [Float](repeating: 0, count: paradeCols * paradeRows)
        var vec = [Float](repeating: 0, count: vectorSize * vectorSize)

        for y in 0..<h {
            for x in 0..<w {
                let offset = (y * w + x) * 4
                let r = Float(pixels[offset]) / 255.0
                let g = Float(pixels[offset + 1]) / 255.0
                let b = Float(pixels[offset + 2]) / 255.0
                let luma = 0.2126 * r + 0.7152 * g + 0.0722 * b

                lumaH[min(histogramBins - 1, Int(luma * Float(histogramBins - 1)))] += 1
                rH[min(histogramBins - 1, Int(r * Float(histogramBins - 1)))] += 1
                gH[min(histogramBins - 1, Int(g * Float(histogramBins - 1)))] += 1
                bH[min(histogramBins - 1, Int(b * Float(histogramBins - 1)))] += 1

                let col = min(paradeCols - 1, (x * paradeCols) / w)
                rP[min(paradeRows - 1, Int(r * Float(paradeRows - 1))) * paradeCols + col] += 1
                gP[min(paradeRows - 1, Int(g * Float(paradeRows - 1))) * paradeCols + col] += 1
                bP[min(paradeRows - 1, Int(b * Float(paradeRows - 1))) * paradeCols + col] += 1

                // Rec.709 Cb / Cr in [-0.5, 0.5]
                let cb = -0.1146 * r - 0.3854 * g + 0.5000 * b
                let cr = 0.5000 * r - 0.4542 * g - 0.0458 * b
                let vx = min(vectorSize - 1, max(0, Int((cb + 0.5) * Float(vectorSize - 1))))
                let vy = min(vectorSize - 1, max(0, Int((0.5 - cr) * Float(vectorSize - 1))))
                vec[vy * vectorSize + vx] += 1
            }
        }

        func normalize(_ arr: [Float], gamma: Float = 1.0) -> [Float] {
            let maxVal = max(1e-5, arr.max() ?? 1)
            return arr.map { pow(min(1, $0 / maxVal), gamma) }
        }

        return VideoScopeData(
            lumaHistogram: normalize(lumaH),
            redHistogram: normalize(rH),
            greenHistogram: normalize(gH),
            blueHistogram: normalize(bH),
            redParade: normalize(rP, gamma: 0.55),
            greenParade: normalize(gP, gamma: 0.55),
            blueParade: normalize(bP, gamma: 0.55),
            vectorscope: normalize(vec, gamma: 0.45)
        )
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
    private let embeddedOverlays: [MotionGraphicOverlay]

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
                      overlays: [MotionGraphicOverlay] = [],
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
            if clip.isDisabled { continue }
            let state = trackStates[clip.track] ?? TimelineTrackState()
            let asset = AVURLAsset(url: clip.url)
            let audioAsset: AVURLAsset
            if let processedURL = clip.processedAudioURL,
               FileManager.default.fileExists(atPath: processedURL.path) {
                audioAsset = AVURLAsset(url: processedURL)
            } else {
                audioAsset = asset
            }
            let cursor = time(clip.position ?? 0)
            let rate = clip.effectiveSpeed
            let sourceAudio = try await audioAsset.loadTracks(withMediaType: .audio).first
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
            canvas: resolvedCanvas, captions: captions, captionStyle: resolvedStyle, overlays: overlays
        )
        let sound = AVMutableAudioMix()
        sound.inputParameters = soundParameters
        return Timeline(
            composition: composition, picture: picture, sound: sound, canvas: resolvedCanvas,
            baseLayers: layers, embeddedCaptions: captions, embeddedCaptionStyle: resolvedStyle,
            embeddedOverlays: overlays
        )
    }

    private static func makeVideoComposition(layers: [CompositorLayerSpec], duration: CMTime,
                                             canvas: CanvasSettings, captions: [Caption],
                                             captionStyle: CaptionStyle,
                                             overlays: [MotionGraphicOverlay] = [],
                                             deliveryFormat: VideoDeliveryFormat = .mp4) -> AVMutableVideoComposition {
        let picture = AVMutableVideoComposition()
        picture.customVideoCompositorClass = StudioVideoCompositor.self
        picture.renderSize = canvas.cgSize
        picture.frameDuration = CMTime(value: 1, timescale: CMTimeScale(canvas.fps))
        picture.instructions = buildInstructions(
            layers: layers, duration: duration, captions: captions, captionStyle: captionStyle,
            overlays: overlays, deliveryFormat: deliveryFormat
        )
        return picture
    }

    private static func buildInstructions(layers: [CompositorLayerSpec], duration: CMTime,
                                          captions: [Caption], captionStyle: CaptionStyle,
                                          overlays: [MotionGraphicOverlay] = [],
                                          deliveryFormat: VideoDeliveryFormat) -> [any AVVideoCompositionInstructionProtocol] {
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
            let activeLayers = deliveryFormat == .captionOverlay ? [] : topFirst.filter { $0.range.containsTime(start) }
            let activeCaptions = captions.filter { $0.end > start.seconds && $0.start < end.seconds }
            let activeOverlays = overlays.filter { $0.end > start.seconds && $0.start < end.seconds }
            return StudioCompositionInstruction(
                timeRange: span, layers: activeLayers, captions: activeCaptions, captionStyle: captionStyle,
                overlays: activeOverlays, transparentBackground: deliveryFormat.supportsAlpha
            )
        }
    }

    private static func computeSpeechIntervals(placed: [Clip], trackStates: [Int: TimelineTrackState]) -> [(start: Double, end: Double)] {
        let hasVideoSpeech = placed.contains {
            !$0.isDisabled && $0.track > 0 && $0.audioOnly != true && ($0.volume ?? 1) > 0.05 && trackStates[$0.track]?.muted != true
        }
        let speechSources = placed.filter { clip in
            guard !clip.isDisabled, (clip.volume ?? 1) > 0.05, trackStates[clip.track]?.muted != true else { return false }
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

    func export(to destination: URL, captions: [Caption]? = nil, captionStyle: CaptionStyle? = nil,
                overlays: [MotionGraphicOverlay]? = nil,
                audioOnly: Bool = false, range: Range<Double>? = nil,
                format: VideoDeliveryFormat = .mp4, exportUHD: Bool = false) async throws {
        try Task.checkCancellation()
        if !audioOnly && format == .gif {
            try await exportGIF(to: destination, captions: captions ?? embeddedCaptions,
                                captionStyle: captionStyle ?? embeddedCaptionStyle,
                                overlays: overlays ?? embeddedOverlays, range: range)
            return
        }
        let targetCanvas = !audioOnly && exportUHD ? canvas.uhdExportCanvas : canvas
        let preset: String
        let fileType: AVFileType
        if audioOnly {
            (preset, fileType) = (AVAssetExportPresetAppleM4A, .m4a)
        } else if format == .proRes4444 || format == .captionOverlay {
            (preset, fileType) = (AVAssetExportPresetAppleProRes4444LPCM, .mov)
        } else if format == .hevc {
            (preset, fileType) = (AVAssetExportPresetHEVCHighestQuality, .mp4)
        } else {
            let fullHD = targetCanvas.width == 1920 && targetCanvas.height == 1080
            (preset, fileType) = (fullHD ? AVAssetExportPreset1920x1080 : AVAssetExportPresetHighestQuality, .mp4)
        }
        let overlayOnly = !audioOnly && format == .captionOverlay
        let exportAsset: AVComposition
        if overlayOnly, let isolated = composition.mutableCopy() as? AVMutableComposition {
            for track in isolated.tracks(withMediaType: .audio) { isolated.removeTrack(track) }
            exportAsset = isolated
        } else if overlayOnly {
            throw EditError.cannotExport
        } else {
            exportAsset = composition
        }
        guard (audioOnly ? !sound.inputParameters.isEmpty : !picture.instructions.isEmpty),
              let session = AVAssetExportSession(asset: exportAsset, presetName: preset) else {
            throw EditError.cannotExport
        }
        if !overlayOnly { session.audioMix = sound }
        if let range {
            session.timeRange = try Self.exportTimeRange(
                from: range.lowerBound, to: range.upperBound, duration: composition.duration, fps: canvas.fps
            )
        }
        if !audioOnly {
            let finalCaptions = captions ?? embeddedCaptions
            let finalStyle = captionStyle ?? embeddedCaptionStyle
            let finalOverlays = overlays ?? embeddedOverlays
            if overlayOnly && finalCaptions.isEmpty && finalOverlays.isEmpty { throw EditError.cannotExport }
            if targetCanvas == canvas && format == .mp4 && finalCaptions == embeddedCaptions
                && finalStyle == embeddedCaptionStyle && finalOverlays == embeddedOverlays {
                session.videoComposition = picture
            } else {
                session.videoComposition = Self.makeVideoComposition(
                    layers: targetCanvas == canvas ? baseLayers : baseLayers.map { $0.scaled(to: targetCanvas.cgSize) },
                    duration: composition.duration, canvas: targetCanvas, captions: finalCaptions, captionStyle: finalStyle,
                    overlays: finalOverlays, deliveryFormat: format
                )
            }
        }
        session.shouldOptimizeForNetworkUse = true
        let directory = destination.deletingLastPathComponent()
        let temporary = directory.appendingPathComponent(".\(UUID().uuidString).\(audioOnly ? "m4a" : format.fileExtension)")
        let files = FileManager.default
        let original = try? destination.resourceValues(forKeys: [.fileResourceIdentifierKey]).fileResourceIdentifier
        defer { try? files.removeItem(at: temporary) }
        try await session.export(to: temporary, as: fileType)
        try Task.checkCancellation()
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

    private func exportGIF(to destination: URL, captions: [Caption], captionStyle: CaptionStyle,
                           overlays: [MotionGraphicOverlay], range: Range<Double>?) async throws {
        guard !picture.instructions.isEmpty else { throw EditError.cannotExport }
        let timeRange: CMTimeRange
        if let range {
            timeRange = try Self.exportTimeRange(from: range.lowerBound, to: range.upperBound, duration: composition.duration, fps: canvas.fps)
        } else {
            timeRange = CMTimeRange(start: .zero, duration: composition.duration)
        }
        let gifFPS = 12.0
        let frameDelay = 1.0 / gifFPS
        let startSec = timeRange.start.seconds
        let spanSec = min(30.0, timeRange.duration.seconds) // cap GIF at 30s to keep file size reasonable
        let frameCount = max(1, Int((spanSec * gifFPS).rounded()))

        let videoComp = Self.makeVideoComposition(
            layers: baseLayers, duration: composition.duration, canvas: canvas,
            captions: captions, captionStyle: captionStyle, overlays: overlays, deliveryFormat: .mp4
        )
        let generator = AVAssetImageGenerator(asset: composition)
        generator.videoComposition = videoComp
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 640, height: 640)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 0.04, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 0.04, preferredTimescale: 600)

        let directory = destination.deletingLastPathComponent()
        let temporary = directory.appendingPathComponent(".\(UUID().uuidString).gif")
        let files = FileManager.default
        defer { try? files.removeItem(at: temporary) }

        guard let dest = CGImageDestinationCreateWithURL(temporary as CFURL, UTType.gif.identifier as CFString, frameCount, nil) else {
            throw EditError.cannotExport
        }
        let gifProperties: [CFString: Any] = [
            kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]
        ]
        CGImageDestinationSetProperties(dest, gifProperties as CFDictionary)
        let frameProperties: [CFString: Any] = [
            kCGImagePropertyGIFDictionary: [
                kCGImagePropertyGIFDelayTime: frameDelay,
                kCGImagePropertyGIFUnclampedDelayTime: frameDelay
            ]
        ]
        for i in 0..<frameCount {
            try Task.checkCancellation()
            let t = CMTime(seconds: startSec + Double(i) * frameDelay, preferredTimescale: 600)
            let cgImage = try await generator.image(at: t).image
            CGImageDestinationAddImage(dest, cgImage, frameProperties as CFDictionary)
        }
        guard CGImageDestinationFinalize(dest) else { throw EditError.cannotExport }
        if files.fileExists(atPath: destination.path) {
            _ = try files.replaceItemAt(destination, withItemAt: temporary)
        } else {
            try files.moveItem(at: temporary, to: destination)
        }
    }

    static func exportTimeRange(from start: Double, to end: Double, duration: CMTime, fps: Int) throws -> CMTimeRange {
        guard start.isFinite, end.isFinite, duration.seconds.isFinite, fps > 0,
              start >= 0, start < end, end <= duration.seconds else {
            throw EditError.invalidExportRange
        }
        let scale = CMTimeScale(fps)
        let first = CMTimeConvertScale(time(start), timescale: scale, method: .roundHalfAwayFromZero)
        let last = CMTimeMinimum(duration, CMTimeConvertScale(time(end), timescale: scale, method: .roundHalfAwayFromZero))
        guard last - first >= CMTime(value: 1, timescale: scale) else { throw EditError.invalidExportRange }
        return CMTimeRange(start: first, end: last)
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
        let font = CTFontCreateWithName(style.effectiveFontName as CFString, baseFontSize, nil)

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
        let hasBox = style.preset == .pillBox || style.preset == .highlightBanner || style.preset == .cinemaLetterbox || style.preset == .newsTicker || style.preset == .handwrittenWarm || style.preset == .boldComic
        let padX: CGFloat = hasBox ? 28 : 20
        let padY: CGFloat = hasBox ? 16 : 14
        let cardWidth = min(maxBoxWidth, max(120, Int(ceil(measured.width + padX * 2))))
        let cardHeight = min(canvasHeight / 2, max(64, Int(ceil(measured.height + padY * 2))))

        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: cardWidth, height: cardHeight, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }

        let pillRect = CGRect(x: 4, y: 4, width: CGFloat(cardWidth - 8), height: CGFloat(cardHeight - 8))
        switch style.preset {
        case .pillBox:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 14, cornerHeight: 14, transform: nil)
            context.setFillColor(CGColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 0.82))
            context.addPath(path)
            context.fillPath()
        case .highlightBanner:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 12, cornerHeight: 12, transform: nil)
            context.setFillColor(CGColor(red: 0.94, green: 0.44, blue: 0.16, alpha: 0.94))
            context.addPath(path)
            context.fillPath()
        case .cinemaLetterbox:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 6, cornerHeight: 6, transform: nil)
            context.setFillColor(CGColor(red: 0.03, green: 0.04, blue: 0.06, alpha: 0.88))
            context.addPath(path)
            context.fillPath()
            context.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.18))
            context.setLineWidth(1.2)
            context.addPath(path)
            context.strokePath()
        case .newsTicker:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 8, cornerHeight: 8, transform: nil)
            context.setFillColor(CGColor(red: 0.08, green: 0.16, blue: 0.34, alpha: 0.92))
            context.addPath(path)
            context.fillPath()
            let bar = CGRect(x: 4, y: 4, width: 7, height: CGFloat(cardHeight - 8))
            context.setFillColor(CGColor(red: 0.93, green: 0.22, blue: 0.26, alpha: 1))
            context.fill(bar)
        case .handwrittenWarm:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 18, cornerHeight: 18, transform: nil)
            context.setFillColor(CGColor(red: 0.28, green: 0.19, blue: 0.12, alpha: 0.82))
            context.addPath(path)
            context.fillPath()
        case .boldComic:
            let path = CGPath(roundedRect: pillRect, cornerWidth: 12, cornerHeight: 12, transform: nil)
            context.setShadow(offset: CGSize(width: 4, height: -4), blur: 0, color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.9))
            context.setFillColor(CGColor(red: 0.86, green: 0.12, blue: 0.28, alpha: 0.96))
            context.addPath(path)
            context.fillPath()
            context.setShadow(offset: .zero, blur: 0, color: nil)
            context.setStrokeColor(CGColor(red: 1, green: 0.95, blue: 0.45, alpha: 0.95))
            context.setLineWidth(2.2)
            context.addPath(path)
            context.strokePath()
        case .neonGlow:
            context.setShadow(offset: .zero, blur: 14, color: CGColor(red: 0.56, green: 0.24, blue: 1.0, alpha: 0.95))
        default:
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

enum MotionGraphicRenderer {
    static func overlay(_ base: CIImage, at time: Double, overlays: [MotionGraphicOverlay]) -> CIImage {
        let canvas = base.extent.size
        guard canvas.width > 10, canvas.height > 10 else { return base }
        var result = base
        for item in overlays where time >= item.start && time < item.end {
            let duration = max(0.05, item.end - item.start)
            let elapsed = time - item.start
            let remaining = item.end - time
            let progress = min(1.0, max(0.0, elapsed / duration))
            let animDur = min(0.35, duration / 3.0)
            let enterT = min(1.0, max(0.0, elapsed / max(0.01, animDur)))
            let exitT = min(1.0, max(0.0, remaining / max(0.01, animDur)))
            let easedEnter = 1.0 - pow(1.0 - enterT, 3.0)
            let alpha = CGFloat(min(easedEnter, exitT))
            guard alpha > 0.01, let card = renderCard(item, canvas: canvas, progress: progress) else { continue }

            let slideOffset = CGFloat((1.0 - easedEnter) * 32.0)
            var originX: CGFloat
            var originY: CGFloat
            switch item.kind {
            case .titleCard, .keywordCard, .statMetric, .quoteCard:
                originX = (canvas.width - card.extent.width) / 2
                originY = (canvas.height - card.extent.height) / 2 - slideOffset
            case .lowerThird:
                originX = canvas.width * 0.06 - slideOffset
                originY = canvas.height * 0.14
            case .calloutBadge, .calloutPointer:
                originX = canvas.width - card.extent.width - canvas.width * 0.06 + slideOffset
                originY = canvas.height * 0.74
            case .chapterBanner:
                originX = (canvas.width - card.extent.width) / 2
                originY = canvas.height * 0.80 + slideOffset
            case .progressBar, .socialFollow:
                originX = (canvas.width - card.extent.width) / 2
                originY = canvas.height * 0.10 - slideOffset
            }

            if item.position == .top && item.kind != .calloutBadge && item.kind != .chapterBanner && item.kind != .calloutPointer {
                originY = canvas.height * 0.78
            } else if item.position == .middle && item.kind != .titleCard && item.kind != .keywordCard && item.kind != .statMetric && item.kind != .quoteCard {
                originY = (canvas.height - card.extent.height) / 2
            } else if item.position == .bottom && (item.kind == .keywordCard || item.kind == .statMetric || item.kind == .quoteCard) {
                originY = canvas.height * 0.14
            }

            var placed = card.transformed(by: CGAffineTransform(translationX: originX, y: originY))
            if alpha < 0.999 {
                placed = placed.applyingFilter("CIColorMatrix", parameters: [
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: alpha)
                ])
            }
            result = placed.composited(over: result)
        }
        return result
    }

    private static func renderCard(_ item: MotionGraphicOverlay, canvas: CGSize, progress: Double) -> CIImage? {
        let scale = max(0.5, min(canvas.width, canvas.height) / 1080.0)
        let titleSize: CGFloat = switch item.kind {
        case .titleCard: 54.0 * scale
        case .statMetric: 66.0 * scale
        case .keywordCard: 48.0 * scale
        case .calloutBadge, .calloutPointer, .socialFollow: 30.0 * scale
        case .progressBar: 26.0 * scale
        case .quoteCard: 36.0 * scale
        default: 38.0 * scale
        }
        let subSize = (item.kind == .titleCard || item.kind == .statMetric ? 26.0 : 21.0) * scale
        let padX = (item.kind == .socialFollow ? 32.0 : 28.0) * scale
        let padY = (item.kind == .progressBar ? 16.0 : 18.0) * scale
        let barW: CGFloat = (item.kind == .lowerThird || item.kind == .quoteCard) ? 8.0 * scale : 0.0
        let pointerExtraW: CGFloat = item.kind == .calloutPointer ? 48.0 * scale : 0.0
        let progressTrackH: CGFloat = item.kind == .progressBar ? 14.0 * scale : 0.0

        let titleFont = CTFontCreateWithName("PingFangSC-Semibold" as CFString, titleSize, nil)
        let subFont = CTFontCreateWithName("PingFangSC-Regular" as CFString, subSize, nil)

        let accent = cgColor(fromHex: item.accentHex ?? item.kind.defaultAccentHex)
        let titleColor: CGColor = item.kind == .statMetric ? accent : CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        let displayTitle = item.kind == .quoteCard ? "“\(item.title)”" : item.title
        let titleAttr: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): titleFont,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): titleColor
        ]
        let titleStr = NSAttributedString(string: displayTitle, attributes: titleAttr)
        let titleFS = CTFramesetterCreateWithAttributedString(titleStr)
        let maxTextW = canvas.width * (item.kind == .titleCard || item.kind == .quoteCard ? 0.78 : 0.62)
        let titleMeasured = CTFramesetterSuggestFrameSizeWithConstraints(
            titleFS, CFRange(), nil, CGSize(width: maxTextW, height: canvas.height * 0.4), nil
        )

        let subText: String?
        if item.kind == .progressBar {
            let pct = Int((progress * 100.0).rounded())
            let base = item.subtitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            subText = base.isEmpty ? "\(pct)%" : "\(base) · \(pct)%"
        } else {
            let raw = item.subtitle?.trimmingCharacters(in: .whitespacesAndNewlines)
            subText = (raw?.isEmpty == false) ? raw : nil
        }

        var subFS: CTFramesetter?
        var subMeasured = CGSize.zero
        if let sub = subText {
            let subAttr: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(kCTFontAttributeName as String): subFont,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(red: 0.86, green: 0.89, blue: 0.94, alpha: 0.95)
            ]
            let fs = CTFramesetterCreateWithAttributedString(NSAttributedString(string: sub, attributes: subAttr))
            subFS = fs
            subMeasured = CTFramesetterSuggestFrameSizeWithConstraints(
                fs, CFRange(), nil, CGSize(width: maxTextW, height: canvas.height * 0.25), nil
            )
        }

        let gap = subFS != nil ? 8.0 * scale : 0
        let minCardContentW: CGFloat = item.kind == .progressBar ? min(canvas.width * 0.62, 520 * scale) : 0
        let contentW = max(minCardContentW, max(titleMeasured.width, subMeasured.width))
        let contentH = titleMeasured.height + gap + subMeasured.height + (progressTrackH > 0 ? progressTrackH + 14 * scale : 0)
        let cardW = max(64, Int(ceil(contentW + padX * 2 + barW + pointerExtraW + 16 * scale)))
        let cardH = max(44, Int(ceil(contentH + padY * 2 + 12 * scale)))

        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: nil, width: cardW, height: cardH, bitsPerComponent: 8,
                bytesPerRow: 0, space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else { return nil }

        let boxX: CGFloat = 4 + pointerExtraW
        let bgRect = CGRect(x: boxX, y: 4, width: CGFloat(cardW) - boxX - 4, height: CGFloat(cardH - 8))
        let isPill = item.kind == .calloutBadge || item.kind == .socialFollow
        let corner = isPill ? CGFloat(cardH) / 2.2 : 14.0 * scale
        let bgPath = CGPath(roundedRect: bgRect, cornerWidth: corner, cornerHeight: corner, transform: nil)
        let bgColor: CGColor = (item.kind == .calloutBadge || item.kind == .socialFollow)
            ? accent
            : CGColor(red: 0.07, green: 0.08, blue: 0.11, alpha: 0.86)
        ctx.setFillColor(bgColor)
        ctx.addPath(bgPath)
        ctx.fillPath()

        // Border styling per template
        if item.kind == .keywordCard || item.kind == .calloutPointer {
            ctx.setStrokeColor(accent)
            ctx.setLineWidth(max(2, 2.5 * scale))
            ctx.addPath(bgPath)
            ctx.strokePath()
        } else if !isPill {
            ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.16))
            ctx.setLineWidth(max(1, 1.5 * scale))
            ctx.addPath(bgPath)
            ctx.strokePath()
        }

        // Top accent bar for statMetric
        if item.kind == .statMetric {
            let topBar = CGRect(x: bgRect.minX + 18 * scale, y: bgRect.maxY - 6 * scale, width: bgRect.width - 36 * scale, height: 4 * scale)
            ctx.setFillColor(accent)
            ctx.addPath(CGPath(roundedRect: topBar, cornerWidth: 2 * scale, cornerHeight: 2 * scale, transform: nil))
            ctx.fillPath()
        }

        // Pointer dot + leader line for calloutPointer
        if item.kind == .calloutPointer {
            let midY = CGFloat(cardH) * 0.5
            let dotR = 7.0 * scale
            ctx.setFillColor(accent)
            ctx.fillEllipse(in: CGRect(x: 6 * scale, y: midY - dotR, width: dotR * 2, height: dotR * 2))
            ctx.setStrokeColor(accent)
            ctx.setLineWidth(max(2, 2.5 * scale))
            ctx.move(to: CGPoint(x: 6 * scale + dotR * 2, y: midY))
            ctx.addLine(to: CGPoint(x: boxX, y: midY))
            ctx.strokePath()
        }

        if barW > 0 {
            let barRect = CGRect(x: boxX + 10 * scale, y: 12 * scale, width: barW, height: CGFloat(cardH) - 24 * scale)
            let barPath = CGPath(roundedRect: barRect, cornerWidth: barW / 2, cornerHeight: barW / 2, transform: nil)
            ctx.setFillColor(accent)
            ctx.addPath(barPath)
            ctx.fillPath()
        }

        let textX = boxX + padX + barW + (barW > 0 ? 10 * scale : 0)
        let bottomExtra = progressTrackH > 0 ? (progressTrackH + 12 * scale) : 0
        let titleY = padY + bottomExtra + subMeasured.height + gap + 4 * scale
        let titleRect = CGRect(x: textX, y: titleY, width: CGFloat(cardW) - textX - padX, height: titleMeasured.height + 6)
        CTFrameDraw(CTFramesetterCreateFrame(titleFS, CFRange(), CGPath(rect: titleRect, transform: nil), nil), ctx)

        if let subFS {
            let subRect = CGRect(x: textX, y: padY + bottomExtra + 2 * scale, width: CGFloat(cardW) - textX - padX, height: subMeasured.height + 6)
            CTFrameDraw(CTFramesetterCreateFrame(subFS, CFRange(), CGPath(rect: subRect, transform: nil), nil), ctx)
        }

        // Animated fill bar for progressBar
        if progressTrackH > 0 {
            let trackW = max(40, CGFloat(cardW) - textX - padX)
            let trackRect = CGRect(x: textX, y: padY, width: trackW, height: progressTrackH)
            let trackPath = CGPath(roundedRect: trackRect, cornerWidth: progressTrackH / 2, cornerHeight: progressTrackH / 2, transform: nil)
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.16))
            ctx.addPath(trackPath)
            ctx.fillPath()
            let fillW = max(progressTrackH, trackW * CGFloat(progress))
            let fillRect = CGRect(x: textX, y: padY, width: fillW, height: progressTrackH)
            let fillPath = CGPath(roundedRect: fillRect, cornerWidth: progressTrackH / 2, cornerHeight: progressTrackH / 2, transform: nil)
            ctx.setFillColor(accent)
            ctx.addPath(fillPath)
            ctx.fillPath()
        }

        guard let cg = ctx.makeImage() else { return nil }
        return CIImage(cgImage: cg)
    }

    private static func cgColor(fromHex hex: String) -> CGColor {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else {
            return CGColor(red: 0.96, green: 0.62, blue: 0.04, alpha: 1)
        }
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        return CGColor(red: r, green: g, blue: b, alpha: 1)
    }
}
