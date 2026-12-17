import Darwin
import Foundation

struct MCPContentBlock: Codable {
    var type: String
    var text: String?
    var data: String?
    var mimeType: String?

    static func text(_ value: String) -> MCPContentBlock {
        MCPContentBlock(type: "text", text: value)
    }

    static func imagePNG(_ png: Data) -> MCPContentBlock {
        MCPContentBlock(type: "image", data: png.base64EncodedString(), mimeType: "image/png")
    }

    var dictionary: [String: Any] {
        var result: [String: Any] = ["type": type]
        if let text { result["text"] = text }
        if let data { result["data"] = data }
        if let mimeType { result["mimeType"] = mimeType }
        return result
    }
}

enum MCPToolCatalog {
    static var tools: [[String: Any]] { baseTools + ExpandedMCPTools.toolSchemas }

    private static let baseTools: [[String: Any]] = [
        [
            "name": "list_projects",
            "description": "List saved WinureChatCut projects and currently open live editor windows.",
            "inputSchema": ["type": "object", "properties": [String: Any](), "additionalProperties": false]
        ],
        [
            "name": "get_active_project",
            "description": "Read the currently active open WinureChatCut project session or most recent saved project.",
            "inputSchema": ["type": "object", "properties": [String: Any](), "additionalProperties": false]
        ],
        [
            "name": "create_project",
            "description": "Create a new .winurecut project in the local library with optional canvas size (e.g. 1080x1920 for 9:16).",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "name": ["type": "string"],
                    "width": ["type": "integer"],
                    "height": ["type": "integer"],
                    "fps": ["type": "integer"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "read_timeline",
            "description": "Read clips, mediaPool, tracks, canvas settings, captions, captionStyle, markers, sequences, and transcript readiness.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_timelines",
            "description": "List, create, duplicate (e.g. to 9:16 vertical), switch, rename, or delete timeline sequences inside a project.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "create", "duplicate_vertical", "switch", "rename", "delete"]],
                    "name": ["type": "string"],
                    "sequenceID": ["type": "string"],
                    "width": ["type": "integer"],
                    "height": ["type": "integer"],
                    "fps": ["type": "integer"],
                    "copyCurrent": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "load_skill",
            "description": "List available editing workflow skills (when name is omitted) or read a skill's SKILL.md / reference file.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "name": ["type": "string"],
                    "file": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "read_transcript",
            "description": "Read timed speech segments for a clip in timeline seconds. Paginate with offset.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "offset": ["type": "integer", "minimum": 0],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "find_transcript",
            "description": "Search spoken phrases across transcripts of clips placed on the timeline.",
            "inputSchema": [
                "type": "object",
                "required": ["query"],
                "properties": [
                    "query": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "detect_silences",
            "description": "Analyze audio waveform PCM of a clip to find silent pauses and return ready-to-use cut_ranges in timeline seconds.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "thresholdDB": ["type": "number", "description": "Default -38 dBFS."],
                    "minDuration": ["type": "number", "description": "Minimum pause length in seconds, default 0.4."],
                    "padding": ["type": "number", "description": "Natural breath padding kept on each side in seconds, default 0.08."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "detect_scene_cuts",
            "description": "Detect hard visual scene cuts inside a video clip using Apple Vision feature prints.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "threshold": ["type": "number", "description": "0.08–0.95, default 0.35; lower detects more cuts."],
                    "sampleInterval": ["type": "number", "description": "Sampling step in seconds, default 0.25."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "clean_script",
            "description": "Detect spoken filler words (嗯/啊/呃/那个/um/uh/like...) in a clip's transcript so they can be cleanly cut.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "extraFillers": ["type": "array", "items": ["type": "string"]],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "validate_project",
            "description": "Run a full health check on the project: missing/offline media, missing LUTs, invalid trims, and same-track overlaps.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "search_fonts",
            "description": "Search available macOS system and custom fonts installed on this Mac for captions and motion graphics.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "query": ["type": "string", "description": "Optional font name filter."]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "auto_reframe",
            "description": "Run Apple Vision face-tracking on a video clip and attach smooth pan/zoom keyframes to keep the speaker centered.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "zoom": ["type": "number", "description": "1.0–2.0, default 1.15."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "render_html_effect",
            "description": "Render custom HTML/CSS/JS/Canvas motion graphics (with transparent background and per-frame `window.renderFrame(frame, time, duration, progress, width, height)`) via native WebKit into a ProRes 4444 + Alpha MOV clip and place it on a video track.",
            "inputSchema": [
                "type": "object",
                "required": ["html"],
                "properties": [
                    "html": ["type": "string", "description": "Full HTML document string with transparent background."],
                    "title": ["type": "string", "description": "Clip display title."],
                    "duration": ["type": "number", "description": "Duration in seconds (0.3–20, default 3.0)."],
                    "lane": ["type": "integer", "description": "Target positive video track (default 2)."],
                    "position": ["type": "number", "description": "Timeline start position in seconds (default 0 or end)."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_design_style",
            "description": "List, apply, or save reusable brand Design Styles (caption style, accent color, color filter preset) without any subscription gate.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "apply", "save"]],
                    "name": ["type": "string", "description": "Style name to apply or save."],
                    "accentHex": ["type": "string", "description": "Hex accent color like #F59E0B when saving."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_motion_graphics",
            "description": "Add, list, or clear animated Motion Graphic overlays (title_card, lower_third, callout_badge, chapter_banner, keyword_card, callout_pointer, progress_bar, stat_metric, quote_card, social_follow) on the active timeline.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "add", "remove", "clear"]],
                    "overlayID": ["type": "string"],
                    "kind": ["type": "string", "enum": ["title_card", "lower_third", "callout_badge", "chapter_banner", "keyword_card", "callout_pointer", "progress_bar", "stat_metric", "quote_card", "social_follow"]],
                    "start": ["type": "number"],
                    "end": ["type": "number"],
                    "title": ["type": "string"],
                    "subtitle": ["type": "string"],
                    "accentHex": ["type": "string"],
                    "position": ["type": "string", "enum": ["bottom", "middle", "top"]],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "detect_beats",
            "description": "Detect music beats and estimate BPM for a timeline audio/video clip to aid beat-synced cutting.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "sensitivity": ["type": "number", "description": "0.0–1.0, default 0.5; higher detects more beats."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "isolate_voice",
            "description": "Apply or disable native offline Voice Isolation (noise/hum/reverb reduction) and optional EQ/compressor/reverb on a clip.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "enabled": ["type": "boolean", "description": "Set true to enable Voice Isolation (default true), false to revert to original audio."],
                    "strength": ["type": "number", "description": "0.1–1.0, default 0.8."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "analyze_multicam_sync",
            "description": "Synchronize multiple camera or external recorder clips on the timeline using two-stage FFT audio cross-correlation and clock drift estimation.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "clipIDs": ["type": "array", "items": ["type": "string"], "description": "Optional subset of clip IDs to sync; defaults to all timeline clips with audio."],
                    "referenceClipID": ["type": "string", "description": "Optional master reference clip ID."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "inspect_frames",
            "description": "Render a labeled multi-frame contact sheet PNG for a video clip and detect face safe-zones.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "count": ["type": "integer", "minimum": 1, "maximum": 9],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "transcribe_clip",
            "description": "Run speech recognition (Alibaba Bailian DashScope cloud ASR or macOS speech) on a timeline clip (defaults to primary track clip if clipID is omitted), save the timed transcript to the project, and optionally generate timeline captions and apply caption style/animation automatically. Always call this tool directly when the user asks to add/generate subtitles or edit speech and no transcript exists yet.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "clipID": ["type": "string", "description": "Optional clip ID; defaults to the first speech clip on the timeline."],
                    "language": ["type": "string", "enum": ["auto", "zh", "en", "ja", "ko"], "description": "Speech language; default 'auto'."],
                    "generateCaptions": ["type": "boolean", "description": "Automatically group sentences and add timeline captions; default true."],
                    "replaceExistingCaptions": ["type": "boolean", "description": "Replace existing captions instead of appending; default false."],
                    "stylePreset": ["type": "string", "enum": CaptionStyle.Preset.allCases.map(\.rawValue)],
                    "animation": ["type": "string", "enum": CaptionStyle.Animation.allCases.map(\.rawValue)],
                    "textColor": ["type": "string", "enum": CaptionStyle.TextColor.allCases.map(\.rawValue)],
                    "fontScale": ["type": "number"],
                    "verticalPosition": ["type": "string", "enum": CaptionStyle.VerticalPosition.allCases.map(\.rawValue)],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "import_media",
            "description": "Import local video, audio, or image files into the project's Media Library and optionally append them to the timeline.",
            "inputSchema": [
                "type": "object",
                "required": ["paths"],
                "properties": [
                    "paths": ["type": "array", "minItems": 1, "maxItems": 50, "items": ["type": "string"]],
                    "appendToTimeline": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "propose_edit",
            "description": "Validate and deliver an edit proposal to WinureChatCut. Queues a live review card in the open editor window by default, or applies immediately when autoApply is true.",
            "inputSchema": {
                var schema = EditProposal.inputSchema
                if var props = schema["properties"] as? [String: Any] {
                    props["revision"] = ["type": "string", "description": "Original revision from inspect_item. Reject stale edits."]
                    props["autoApply"] = ["type": "boolean", "description": "Apply immediately (undoable) instead of waiting for user click."]
                    props["summary"] = ["type": "string", "description": "Brief summary shown in the editor chat."]
                    props["sessionId"] = ["type": "string"]
                    props["projectPath"] = ["type": "string"]
                    schema["properties"] = props
                }
                return schema
            }()
        ]
    ]

    @MainActor
    static func executeOffline(name: String, arguments: [String: Any], defaultProject: URL?) async throws -> [MCPContentBlock] {
        func resolveProjectURL() throws -> URL {
            if let explicit = (arguments["projectPath"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
               !explicit.isEmpty {
                return URL(fileURLWithPath: explicit).standardizedFileURL
            }
            if let defaultProject {
                return defaultProject.standardizedFileURL
            }
            if let latest = try? ProjectLibrary.local().list().first {
                return latest.url
            }
            throw ProposalError.invalid("未指定工程，且本地工程库为空。请先创建或打开一个 .winurecut 工程。")
        }

        switch name {
        case "list_projects":
            let entries = (try? ProjectLibrary.local().list()) ?? []
            let payload: [String: Any] = [
                "liveAppConnected": false,
                "projects": entries.map { entry in
                    [
                        "name": entry.name,
                        "path": entry.url.path,
                        "modified": ISO8601DateFormatter().string(from: entry.modified),
                        "isOpen": false
                    ]
                }
            ]
            return [.text(try encodeJSON(payload))]

        case "get_active_project":
            let url = try resolveProjectURL()
            let doc = try ProjectDocument.load(url)
            let context = try EditProposal.context(
                doc.clips, doc.captions ?? [],
                canvas: doc.effectiveCanvas, markers: doc.markers ?? [], transcripts: doc.transcripts ?? []
            )
            return [.text(try encodeJSON([
                "liveWindow": false,
                "name": url.deletingPathExtension().lastPathComponent,
                "projectPath": url.path,
                "clipCount": doc.clips.count,
                "captionCount": doc.captions?.count ?? 0,
                "canvas": context["canvas"] ?? [:],
                "fingerprint": context["fingerprint"] ?? ""
            ]))]

        case "create_project":
            let library = try ProjectLibrary.local()
            var doc = ProjectDocument()
            if arguments["width"] != nil || arguments["height"] != nil || arguments["fps"] != nil {
                let canvas = CanvasSettings(
                    width: arguments["width"] as? Int ?? 1920,
                    height: arguments["height"] as? Int ?? 1080,
                    fps: arguments["fps"] as? Int ?? 30
                )
                guard canvas.isValid else {
                    throw ProposalError.invalid("画幅宽高需为 240–3840 的偶数，帧率支持 24/25/30/60。")
                }
                doc.canvas = canvas == .landscape1080p ? nil : canvas
            }
            let requested = (arguments["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let url = try library.create(doc, named: (requested?.isEmpty == false) ? requested! : "未命名工程")
            return [.text(try encodeJSON([
                "name": url.deletingPathExtension().lastPathComponent,
                "projectPath": url.path,
                "canvas": [
                    "width": doc.effectiveCanvas.width,
                    "height": doc.effectiveCanvas.height,
                    "fps": doc.effectiveCanvas.fps
                ]
            ]))]

        case "load_skill":
            let skills = AgentSkills.shared
            guard let id = arguments["name"] as? String, !id.isEmpty else {
                return [.text(skills.index)]
            }
            return [.text(try skills.read(id, reference: arguments["file"] as? String))]

        case "read_timeline":
            let url = try resolveProjectURL()
            let doc = try ProjectDocument.load(url)
            var context = try EditProposal.context(
                doc.clips, doc.captions ?? [],
                mediaPool: doc.media ?? doc.clips,
                canvas: doc.effectiveCanvas, markers: doc.markers ?? [],
                captionStyle: doc.effectiveCaptionStyle, autoDuckBGM: doc.autoDuckBGM == true,
                sequences: doc.sequenceSummaries, transcripts: doc.transcripts ?? []
            )
            context["projectPath"] = url.path
            context["projectName"] = url.deletingPathExtension().lastPathComponent
            return [.text(try encodeJSON(context))]

        case "manage_timelines":
            let url = try resolveProjectURL()
            var doc = try ProjectDocument.load(url)
            let result = try mutateTimelines(arguments: arguments, document: &doc)
            if arguments["action"] as? String != "list" {
                let existing = try FileWrapper(url: url, options: [])
                try doc.package(preserving: existing).write(to: url, options: .atomic, originalContentsURL: nil)
            }
            return [.text(try encodeJSON(result))]

        case "read_transcript", "find_transcript", "detect_silences", "detect_scene_cuts", "detect_beats", "analyze_multicam_sync", "clean_script", "validate_project", "search_fonts", "inspect_frames":
            let url = try resolveProjectURL()
            let doc = try ProjectDocument.load(url)
            return try await executeReadAnalysis(name: name, arguments: arguments, document: doc, includeImageBlock: true)

        case "transcribe_clip":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try await transcribeAndApply(arguments: arguments, document: &doc)
            try saveMediaResult(doc, basedOn: original, to: url)
            return [.text(try encodeJSON(result))]

        case "isolate_voice":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try await isolateVoiceAndApply(arguments: arguments, document: &doc)
            try saveMediaResult(doc, basedOn: original, to: url)
            return [.text(try encodeJSON(result))]

        case "manage_design_style":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try mutateDesignStyle(arguments: arguments, document: &doc)
            if arguments["action"] as? String == "apply" {
                try saveMediaResult(doc, basedOn: original, to: url)
            }
            return [.text(try encodeJSON(result))]

        case "manage_motion_graphics":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try mutateMotionGraphics(arguments: arguments, document: &doc)
            if arguments["action"] as? String != "list" {
                try saveMediaResult(doc, basedOn: original, to: url)
            }
            return [.text(try encodeJSON(result))]

        case "render_html_effect":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try await renderHTMLEffectAndPlace(arguments: arguments, document: &doc)
            try saveMediaResult(doc, basedOn: original, to: url)
            return [.text(try encodeJSON(result))]

        case "auto_reframe":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let result = try await autoReframeAndApply(arguments: arguments, document: &doc)
            try saveMediaResult(doc, basedOn: original, to: url)
            return [.text(try encodeJSON(result))]

        case "import_media":
            let url = try resolveProjectURL()
            let original = try ProjectDocument.load(url)
            var doc = original
            let imported = try await importFiles(arguments: arguments, into: &doc)
            try saveMediaResult(doc, basedOn: original, to: url)
            return [.text(try encodeJSON(imported))]

        case "propose_edit":
            let url = try resolveProjectURL()
            let doc = try ProjectDocument.load(url)
            if let supplied = arguments["revision"], (supplied as? String) != (try ExpandedMCPTools.revision(doc)) {
                throw ProposalError.invalid("工程已变化，请重新 inspect_item 后再提交提案。")
            }
            var cleanArgs = arguments
            cleanArgs.removeValue(forKey: "autoApply")
            cleanArgs.removeValue(forKey: "summary")
            cleanArgs.removeValue(forKey: "sessionId")
            cleanArgs.removeValue(forKey: "projectPath")
            let data = try JSONSerialization.data(withJSONObject: cleanArgs)
            var proposal = try JSONDecoder().decode(EditProposal.self, from: data)
            proposal.fingerprint = try EditProposal.signature(
                doc.clips, doc.captions ?? [], canvas: doc.effectiveCanvas, markers: doc.markers ?? []
            )
            let updated = try proposal.apply(to: doc)
            if arguments["autoApply"] as? Bool == true {
                let existing = try FileWrapper(url: url, options: [])
                try updated.package(preserving: existing).write(to: url, options: .atomic, originalContentsURL: nil)
            }
            let encoded = try JSONEncoder().encode(proposal)
            return [.text(String(decoding: encoded, as: UTF8.self))]

        default:
            if ExpandedMCPTools.toolNames.contains(name) {
                return try await ExpandedMCPTools.execute(
                    name: name,
                    arguments: arguments,
                    loadDocument: {
                        let url = try resolveProjectURL()
                        return try ProjectDocument.load(url)
                    },
                    saveDocument: { mutate in
                        let url = try resolveProjectURL()
                        let original = try ProjectDocument.load(url)
                        var doc = original
                        try mutate(&doc)
                        try saveMediaResult(doc, basedOn: original, to: url)
                    },
                    live: nil
                )
            }
            throw ProposalError.invalid("Unknown tool: \(name)")
        }
    }

    @MainActor
    static func executeReadAnalysis(name: String, arguments: [String: Any],
                                    document: ProjectDocument, includeImageBlock: Bool) async throws -> [MCPContentBlock] {
        let positioned = Timeline.positioned(document.clips)
        func targetClip() throws -> Clip {
            guard let raw = arguments["clipID"] as? String else {
                throw ProposalError.invalid("缺少 clipID。")
            }
            if let uuid = UUID(uuidString: raw), let exact = positioned.first(where: { $0.id == uuid }) {
                return exact
            }
            let matches = positioned.filter { $0.id.uuidString.lowercased().hasPrefix(raw.lowercased()) }
            if matches.count == 1, let match = matches.first { return match }
            throw ProposalError.invalid("找不到指定的片段 clipID：\(raw)")
        }

        switch name {
        case "read_transcript":
            let clip = try targetClip()
            guard let transcript = (document.transcripts ?? []).first(where: { $0.source == clip.url }) else {
                throw ProposalError.invalid("该片段尚未转写。请直接调用 transcribe_clip 工具自动运行语音转写。")
            }
            let segments = transcript.timelineSegments(for: clip)
            let offset = arguments["offset"] as? Int ?? 0
            guard offset >= 0, offset <= segments.count else {
                throw ProposalError.invalid("转录分页 offset 超出范围。")
            }
            let page = Array(segments.dropFirst(offset).prefix(400))
            let next = offset + page.count
            return [.text(try encodeJSON([
                "clipID": clip.id.uuidString,
                "segments": page.map { ["start": $0.start, "end": $0.end, "text": $0.text] },
                "nextOffset": next < segments.count ? next as Any : NSNull()
            ]))]

        case "find_transcript":
            let query = arguments["query"] as? String ?? ""
            let hits = MediaAnalysis.findTranscript(query: query, clips: document.clips, transcripts: document.transcripts ?? [])
            let encoded = try JSONEncoder().encode(hits)
            let array = (try JSONSerialization.jsonObject(with: encoded)) as? [[String: Any]] ?? []
            return [.text(try encodeJSON(["query": query, "matches": array]))]

        case "detect_silences":
            let clip = try targetClip()
            let threshold = arguments["thresholdDB"] as? Double ?? -38
            let minDuration = arguments["minDuration"] as? Double ?? 0.4
            let padding = arguments["padding"] as? Double ?? 0.08
            let silences = try await MediaAnalysis.detectSilences(
                in: clip, thresholdDB: threshold, minDuration: minDuration, padding: padding
            )
            return [.text(try encodeJSON([
                "clipID": clip.id.uuidString,
                "count": silences.count,
                "suggestedCutRanges": silences.map { ["start": $0.timelineStart, "end": $0.timelineEnd] },
                "silences": silences.map {
                    [
                        "start": $0.timelineStart, "end": $0.timelineEnd,
                        "sourceStart": $0.sourceStart, "sourceEnd": $0.sourceEnd,
                        "averageDB": $0.averageDB
                    ]
                }
            ]))]

        case "detect_scene_cuts":
            let clip = try targetClip()
            let threshold = arguments["threshold"] as? Double ?? 0.35
            let interval = arguments["sampleInterval"] as? Double ?? 0.25
            let cuts = try await MediaAnalysis.detectSceneCuts(in: clip, threshold: threshold, sampleInterval: interval)
            return [.text(try encodeJSON([
                "clipID": clip.id.uuidString,
                "count": cuts.count,
                "cuts": cuts.map { ["timelineTime": $0.timelineTime, "sourceTime": $0.sourceTime, "distance": $0.distance] }
            ]))]

        case "detect_beats":
            let clip = try targetClip()
            let sensitivity = arguments["sensitivity"] as? Double ?? 0.5
            let result = try await MediaAnalysis.detectBeats(in: clip, sensitivity: sensitivity)
            return [.text(try encodeJSON([
                "clipID": result.clipID.uuidString,
                "clipName": result.clipName,
                "bpm": result.bpm,
                "count": result.beats.count,
                "beats": result.beats.map { [
                    "timelineTime": $0.timelineTime,
                    "sourceTime": $0.sourceTime,
                    "strength": $0.strength
                ] }
            ]))]

        case "analyze_multicam_sync":
            let allClips = Timeline.positioned(document.clips)
            let requestedIDs = Set((arguments["clipIDs"] as? [String] ?? []).compactMap(UUID.init(uuidString:)))
            let targetClips = requestedIDs.isEmpty
                ? allClips.filter { $0.hasAudio != false }
                : allClips.filter { requestedIDs.contains($0.id) }
            let refID = (arguments["referenceClipID"] as? String).flatMap(UUID.init(uuidString:))
            let report = try await MediaAnalysis.analyzeMulticamSync(clips: targetClips, referenceClipID: refID)
            return [.text(try encodeJSON([
                "referenceClipID": report.referenceClipID.uuidString,
                "referenceClipName": report.referenceClipName,
                "summary": report.summary,
                "alignments": report.alignments.map { item -> [String: Any] in
                    var entry: [String: Any] = [
                        "clipID": item.clipID.uuidString,
                        "clipName": item.clipName,
                        "isReference": item.isReference,
                        "offsetSeconds": item.offsetSeconds,
                        "timelinePosition": item.timelinePosition,
                        "confidence": item.confidence,
                        "suggestedLane": item.suggestedLane
                    ]
                    if let ppm = item.driftPPM { entry["driftPPM"] = ppm }
                    return entry
                }
            ]))]

        case "clean_script":
            let clip = try targetClip()
            let extra = arguments["extraFillers"] as? [String] ?? []
            let fillers = MediaAnalysis.detectFillerWords(in: clip, transcripts: document.transcripts ?? [], extraFillers: extra)
            return [.text(try encodeJSON([
                "clipID": clip.id.uuidString,
                "count": fillers.count,
                "fillers": fillers.map { ["timelineStart": $0.timelineStart, "timelineEnd": $0.timelineEnd, "word": $0.word] }
            ]))]

        case "validate_project":
            let issues = MediaAnalysis.validateProject(document)
            return [.text(try encodeJSON([
                "healthy": issues.isEmpty,
                "issueCount": issues.count,
                "issues": issues.map { ["severity": $0.severity, "category": $0.category, "message": $0.message] }
            ]))]

        case "search_fonts":
            let query = arguments["query"] as? String ?? ""
            let result = LocalResourceCatalog.searchFonts(query: query)
            return [.text(try encodeJSON([
                "count": result.system.count + result.catalog.count,
                "fonts": result.system,
                "catalogFonts": result.catalog.map { ["family": $0.family, "source": $0.source, "subsets": $0.subsets] }
            ]))]

        case "inspect_frames":
            let clip = try targetClip()
            let count = arguments["count"] as? Int ?? 6
            let sheet = try await MediaAnalysis.inspectFrames(in: clip, count: count)
            let summary = try encodeJSON([
                "clipID": clip.id.uuidString,
                "clipName": clip.name,
                "contactSheetPath": sheet.fileURL.path,
                "sourceWidth": Int(sheet.sourceSize.width),
                "sourceHeight": Int(sheet.sourceSize.height),
                "frames": sheet.frames.map { frame in
                    [
                        "index": frame.index,
                        "timelineTime": frame.timelineTime,
                        "sourceTime": frame.sourceTime,
                        "faces": frame.faces.map { ["x": $0.x, "y": $0.y, "width": $0.width, "height": $0.height] }
                    ]
                }
            ])
            return includeImageBlock ? [.imagePNG(sheet.pngData), .text(summary)] : [.text(summary)]

        default:
            throw ProposalError.invalid("Unsupported analysis tool: \(name)")
        }
    }

    static func commitMediaResult(_ result: ProjectDocument, basedOn original: ProjectDocument,
                                  into current: inout ProjectDocument) throws {
        var comparable = current
        comparable.chatHistory = original.chatHistory
        guard comparable == original else {
            throw ProposalError.invalid("媒体处理期间工程已变化，请在目标时间线上重试。")
        }
        var merged = result
        merged.chatHistory = current.chatHistory
        current = merged
    }

    private static func saveMediaResult(_ result: ProjectDocument, basedOn original: ProjectDocument,
                                        to url: URL) throws {
        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordinationError: NSError?
        var writeError: Error?
        coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinationError) { url in
            do {
                var current = try ProjectDocument.load(url)
                try commitMediaResult(result, basedOn: original, into: &current)
                let existing = try FileWrapper(url: url, options: [])
                try current.package(preserving: existing).write(to: url, options: .atomic, originalContentsURL: nil)
            } catch { writeError = error }
        }
        if let coordinationError { throw coordinationError }
        if let writeError { throw writeError }
    }

    @MainActor
    static func importFiles(arguments: [String: Any], into document: inout ProjectDocument) async throws -> [String: Any] {
        guard let paths = arguments["paths"] as? [String], (1...50).contains(paths.count) else {
            throw ProposalError.invalid("请提供 1–50 个有效的本地文件路径。")
        }
        let append = arguments["appendToTimeline"] as? Bool ?? false
        var addedMedia: [Clip] = []
        for raw in paths {
            let url = URL(fileURLWithPath: raw).standardizedFileURL
            guard FileManager.default.isReadableFile(atPath: url.path) else {
                throw ProposalError.invalid("无法读取媒体文件：\(url.lastPathComponent)")
            }
            let type = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType
            let clip = if type?.conforms(to: .image) == true {
                try await StillImage.makeClip(from: url)
            } else {
                try await Timeline.inspect(url)
            }
            addedMedia.append(clip)
        }
        let locked = Set((document.trackStates ?? [:]).filter { $0.value.locked }.keys)
        if append && addedMedia.contains(where: { locked.contains($0.track) }) { throw EditError.lockedTrack }
        let addedTimeline = append ? TimelineEditing.appendSources(addedMedia, to: document.clips, locked: locked) : []
        document.media = (document.media ?? document.clips) + addedMedia
        if append {
            document.clips.append(contentsOf: addedTimeline)
        }
        return [
            "importedCount": addedMedia.count,
            "appendedToTimeline": append,
            "media": addedMedia.map { ["id": $0.id.uuidString, "name": $0.name, "duration": $0.duration, "lane": $0.track] },
            "timelineClips": addedTimeline.map { ["id": $0.id.uuidString, "name": $0.name, "lane": $0.track] }
        ]
    }

    @MainActor
    static func autoReframeAndApply(arguments: [String: Any], document: inout ProjectDocument) async throws -> [String: Any] {
        guard let rawID = arguments["clipID"] as? String, let clipID = UUID(uuidString: rawID),
              let idx = document.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ProposalError.invalid("未找到指定 clipID 的时间线片段。")
        }
        let zoom = arguments["zoom"] as? Double ?? 1.15
        let target = document.clips[idx]
        let keyframes = try await MediaAnalysis.generateFaceTrackingKeyframes(for: target, targetZoom: zoom)
        document.clips[idx].keyframes = keyframes
        return [
            "clipID": target.id.uuidString,
            "clipName": target.name,
            "keyframeCount": keyframes.count,
            "zoom": zoom
        ]
    }

    static func renderHTMLEffectAndPlace(arguments: [String: Any], document: inout ProjectDocument) async throws -> [String: Any] {
        guard let html = arguments["html"] as? String, !html.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ProposalError.invalid("请提供要渲染的 HTML 代码。")
        }
        let title = (arguments["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let duration = arguments["duration"] as? Double ?? 3.0
        let lane = max(1, min(32, arguments["lane"] as? Int ?? 2))
        let canvas = document.effectiveCanvas
        var clip = try await HTMLMotionRenderer.renderToClip(
            html: html,
            title: (title?.isEmpty == false ? title! : "HTML 动效"),
            duration: duration,
            width: canvas.width,
            height: canvas.height,
            fps: canvas.fps
        )
        clip.lane = lane
        if let pos = arguments["position"] as? Double, pos >= 0 {
            clip.position = pos
        } else {
            clip.position = 0
        }
        var pool = document.media ?? []
        pool.append(clip)
        document.media = pool
        document.clips.append(clip)
        var lanesSet = document.timelineLanes ?? []
        lanesSet.insert(lane)
        document.timelineLanes = lanesSet
        return [
            "clipID": clip.id.uuidString,
            "title": clip.name,
            "lane": lane,
            "position": clip.position ?? 0,
            "duration": clip.length,
            "filePath": clip.url.path
        ]
    }

    static func mutateDesignStyle(arguments: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (arguments["action"] as? String ?? "list").lowercased()
        let all = DesignStyleStore.allStyles()
        switch action {
        case "list":
            return [
                "activeStyle": document.designStyle?.name ?? "",
                "styles": all.map { [
                    "id": $0.id.uuidString,
                    "name": $0.name,
                    "accentHex": $0.accentHex,
                    "captionPreset": $0.captionStyle.preset.rawValue,
                    "defaultFilter": $0.defaultFilter.rawValue
                ] }
            ]
        case "apply":
            guard let name = arguments["name"] as? String,
                  let matched = all.first(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) else {
                throw ProposalError.invalid("未找到指定名称的 Design Style 预设。")
            }
            document.designStyle = matched
            document.captionStyle = matched.captionStyle
            if matched.defaultFilter != .none {
                for i in document.clips.indices where document.clips[i].track > 0 {
                    document.clips[i].colorFilter = matched.defaultFilter
                }
            }
            return ["applied": matched.name, "accentHex": matched.accentHex]
        case "save":
            let name = (arguments["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { throw ProposalError.invalid("请提供要保存的风格名称。") }
            let style = DesignStyle(
                name: name,
                accentHex: (arguments["accentHex"] as? String) ?? document.designStyle?.accentHex ?? "#F59E0B",
                captionStyle: document.effectiveCaptionStyle,
                defaultFilter: document.clips.first(where: { $0.track > 0 })?.colorFilter ?? .none,
                titleKind: document.designStyle?.titleKind ?? .lowerThird
            )
            try DesignStyleStore.saveCustomStyle(style)
            document.designStyle = style
            return ["saved": style.name, "id": style.id.uuidString]
        default:
            throw ProposalError.invalid("不支持的 action：\(action)")
        }
    }

    static func mutateMotionGraphics(arguments: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (arguments["action"] as? String ?? "list").lowercased()
        switch action {
        case "list":
            let list = document.overlays ?? []
            return [
                "count": list.count,
                "overlays": list.map { [
                    "id": $0.id.uuidString,
                    "kind": $0.kind.rawValue,
                    "start": $0.start,
                    "end": $0.end,
                    "title": $0.title,
                    "subtitle": $0.subtitle ?? ""
                ] }
            ]
        case "add":
            guard let title = (arguments["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty,
                  let start = arguments["start"] as? Double, let end = arguments["end"] as? Double else {
                throw ProposalError.invalid("添加动效字卡需要 title、start 和 end。")
            }
            let kind = MotionGraphicOverlay.Kind(rawValue: arguments["kind"] as? String ?? "lower_third") ?? .lowerThird
            let pos = CaptionStyle.VerticalPosition(rawValue: arguments["position"] as? String ?? "bottom") ?? .bottom
            let item = MotionGraphicOverlay(
                kind: kind,
                start: start,
                end: end,
                title: title,
                subtitle: arguments["subtitle"] as? String,
                accentHex: (arguments["accentHex"] as? String) ?? document.designStyle?.accentHex ?? "#F59E0B",
                position: pos
            )
            guard item.isValid else { throw ProposalError.invalid("动效字卡时间范围或文案无效。") }
            var list = document.overlays ?? []
            list.append(item)
            list.sort { $0.start < $1.start }
            document.overlays = list
            return ["added": item.id.uuidString, "count": list.count]
        case "remove":
            guard let raw = arguments["overlayID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("请提供有效的 overlayID。")
            }
            var list = document.overlays ?? []
            list.removeAll { $0.id == id }
            document.overlays = list.isEmpty ? nil : list
            return ["removed": raw, "count": list.count]
        case "clear":
            document.overlays = nil
            return ["cleared": true]
        default:
            throw ProposalError.invalid("不支持的 action：\(action)")
        }
    }

    static func isolateVoiceAndApply(arguments: [String: Any], document: inout ProjectDocument) async throws -> [String: Any] {
        guard let rawID = arguments["clipID"] as? String, let clipID = UUID(uuidString: rawID),
              let idx = document.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ProposalError.invalid("未找到指定 clipID 的时间线片段。")
        }
        let enabled = arguments["enabled"] as? Bool ?? true
        let strength = min(1.0, max(0.1, arguments["strength"] as? Double ?? 0.8))
        let target = document.clips[idx]
        var fx = target.audioEffects ?? AudioEffectSettings()
        fx.voiceIsolation = enabled
        fx.voiceIsolationStrength = strength
        if !fx.isActive {
            document.clips[idx].audioEffects = nil
            document.clips[idx].processedAudioURL = nil
            return [
                "clipID": target.id.uuidString,
                "clipName": target.name,
                "voiceIsolation": false,
                "message": "已关闭人声隔离并恢复原始音频。"
            ]
        }
        let renderedURL = try await MediaAnalysis.renderAudioEffects(for: target, settings: fx)
        document.clips[idx].audioEffects = fx
        document.clips[idx].processedAudioURL = renderedURL
        return [
            "clipID": target.id.uuidString,
            "clipName": target.name,
            "voiceIsolation": true,
            "strength": strength,
            "processedAudioPath": renderedURL.path
        ]
    }

    static func transcribeAndApply(arguments: [String: Any], document: inout ProjectDocument) async throws -> [String: Any] {
        let positioned = Timeline.positioned(document.clips)
        guard !positioned.isEmpty else {
            throw ProposalError.invalid("当前时间线上没有音视频片段，请先将素材放到时间线上。")
        }
        let target: Clip
        if let rawID = (arguments["clipID"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !rawID.isEmpty {
            if let uuid = UUID(uuidString: rawID), let exact = positioned.first(where: { $0.id == uuid }) {
                target = exact
            } else {
                let matches = positioned.filter { $0.id.uuidString.lowercased().hasPrefix(rawID.lowercased()) }
                guard matches.count == 1, let match = matches.first else {
                    throw ProposalError.invalid("找不到指定的片段 clipID：\(rawID)")
                }
                target = match
            }
        } else {
            guard let fallback = positioned.first(where: { $0.track == 1 }) ?? positioned.first else {
                throw ProposalError.invalid("当前时间线上没有可转写的片段。")
            }
            target = fallback
        }

        let langArg = (arguments["language"] as? String ?? "auto").lowercased()
        let localeID: String = switch langArg {
        case "zh", "zh-cn", "zh-hans": "zh-CN"
        case "en", "en-us": "en-US"
        case "ja", "ja-jp": "ja-JP"
        case "ko", "ko-kr": "ko-KR"
        default: "auto"
        }

        let transcript = try await SpeechCaptions().prepare(target.url, locale: Locale(identifier: localeID))
        document.transcripts = (document.transcripts ?? []).filter { $0.source != transcript.source } + [transcript]

        let maxChars = document.effectiveCanvas.isPortrait ? 13 : 18
        let sentences = transcript.groupedTimelineSentences(for: target, maxCharacters: maxChars)
        let generateCaptions = arguments["generateCaptions"] as? Bool ?? true
        let replaceExisting = arguments["replaceExistingCaptions"] as? Bool ?? false
        var addedCount = 0
        if generateCaptions {
            let cues = sentences.map { Caption(start: $0.start, end: $0.end, text: $0.text) }.filter(\.isValid)
            addedCount = cues.count
            if replaceExisting {
                document.captions = cues.sorted { $0.start < $1.start }
            } else {
                document.captions = ((document.captions ?? []) + cues).sorted { $0.start < $1.start }
            }
        }

        var style = document.effectiveCaptionStyle
        var styleChanged = false
        if let presetRaw = arguments["stylePreset"] as? String, let preset = CaptionStyle.Preset(rawValue: presetRaw) {
            style.preset = preset
            styleChanged = true
        }
        if let animRaw = arguments["animation"] as? String, let anim = CaptionStyle.Animation(rawValue: animRaw) {
            style.animation = anim == .none ? nil : anim
            styleChanged = true
        }
        if let colorRaw = arguments["textColor"] as? String, let color = CaptionStyle.TextColor(rawValue: colorRaw) {
            style.textColor = color == .auto ? nil : color
            styleChanged = true
        }
        if let scale = arguments["fontScale"] as? Double, (0.6...1.8).contains(scale) {
            style.fontScale = scale
            styleChanged = true
        }
        if let posRaw = arguments["verticalPosition"] as? String, let pos = CaptionStyle.VerticalPosition(rawValue: posRaw) {
            style.position = pos
            styleChanged = true
        }
        if styleChanged {
            document.captionStyle = style == .standard ? nil : style
        }

        return [
            "status": "completed",
            "clipID": target.id.uuidString,
            "clipName": target.name,
            "language": localeID,
            "segmentCount": transcript.segments.count,
            "sentenceCount": sentences.count,
            "generatedCaptions": generateCaptions,
            "addedCaptionCount": addedCount,
            "totalCaptionCount": document.captions?.count ?? 0,
            "captionStyle": [
                "preset": style.preset.rawValue,
                "animation": style.effectiveAnimation.rawValue,
                "textColor": style.effectiveTextColor.rawValue,
                "fontScale": style.fontScale,
                "position": style.position.rawValue
            ],
            "sentences": sentences.prefix(120).map { ["start": $0.start, "end": $0.end, "text": $0.text] }
        ]
    }

    static func encodeJSON(_ object: [String: Any]) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
        return String(decoding: data, as: UTF8.self)
    }

    @MainActor
    static func mutateTimelines(arguments: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = arguments["action"] as? String ?? "list"
        switch action {
        case "list":
            break
        case "create":
            let canvas = CanvasSettings(
                width: arguments["width"] as? Int ?? document.effectiveCanvas.width,
                height: arguments["height"] as? Int ?? document.effectiveCanvas.height,
                fps: arguments["fps"] as? Int ?? document.effectiveCanvas.fps
            )
            guard canvas.isValid else { throw ProposalError.invalid("无效的时间线画幅参数。") }
            let name = arguments["name"] as? String ?? "新时间线"
            let copy = arguments["copyCurrent"] as? Bool ?? false
            try document.createSequence(named: name, canvas: canvas, copyCurrent: copy)
        case "duplicate_vertical":
            let name = arguments["name"] as? String ?? "\(document.currentSequenceName) · 9:16竖屏"
            let vertical = CanvasSettings(width: 1080, height: 1920, fps: document.effectiveCanvas.fps)
            try document.createSequence(named: name, canvas: vertical, copyCurrent: true)
        case "switch":
            guard let idStr = arguments["sequenceID"] as? String, let id = UUID(uuidString: idStr) else {
                throw ProposalError.invalid("切换时间线需要有效的 sequenceID。")
            }
            document.switchSequence(to: id)
        case "rename":
            guard let name = arguments["name"] as? String else {
                throw ProposalError.invalid("重命名时间线需要提供 name。")
            }
            document.renameActiveSequence(to: name)
        case "delete":
            document.deleteActiveSequence()
        default:
            throw ProposalError.invalid("未知的时间线操作：\(action)")
        }
        return [
            "activeSequenceID": document.currentSequenceID.uuidString,
            "activeSequenceName": document.currentSequenceName,
            "sequences": document.sequenceSummaries.map {
                [
                    "id": $0.id.uuidString,
                    "name": $0.name,
                    "width": $0.canvas.width,
                    "height": $0.canvas.height,
                    "fps": $0.canvas.fps,
                    "clipCount": $0.clipCount,
                    "isActive": $0.isActive
                ]
            }
        ]
    }
}

enum LiveMCPSocketClient {
    struct Envelope: Codable {
        var ok: Bool
        var blocks: [MCPContentBlock]?
        var error: String?
    }

    static func callAsync(socketURL: URL, tool: String, arguments: [String: Any], projectPath: String?) async throws -> [MCPContentBlock]? {
        let argsData = try JSONSerialization.data(withJSONObject: arguments)
        return try await Task.detached(priority: .userInitiated) {
            let parsed = (try? JSONSerialization.jsonObject(with: argsData)) as? [String: Any] ?? [:]
            return try call(socketURL: socketURL, tool: tool, arguments: parsed, projectPath: projectPath)
        }.value
    }

    static func call(socketURL: URL, tool: String, arguments: [String: Any], projectPath: String?) throws -> [MCPContentBlock]? {
        let fd = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd >= 0 else { return nil }
        defer { Darwin.close(fd) }

        var addr = sockaddr_un()
        addr.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
        addr.sun_family = sa_family_t(AF_UNIX)
        let utf8 = Array(socketURL.path.utf8)
        let maxLen = MemoryLayout.size(ofValue: addr.sun_path) - 1
        guard utf8.count <= maxLen else { return nil }
        withUnsafeMutableBytes(of: &addr.sun_path) { buffer in
            for (index, byte) in utf8.enumerated() { buffer[index] = byte }
            buffer[utf8.count] = 0
        }
        let addrLen = socklen_t(MemoryLayout<sockaddr_un>.size)
        let connected = withUnsafePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { Darwin.connect(fd, $0, addrLen) }
        }
        guard connected == 0 else { return nil }

        var request: [String: Any] = ["tool": tool, "arguments": arguments]
        if let projectPath { request["projectPath"] = projectPath }
        var payload = try JSONSerialization.data(withJSONObject: request)
        payload.append(10)
        let written = payload.withUnsafeBytes { raw -> Int in
            guard let base = raw.baseAddress else { return -1 }
            return Darwin.write(fd, base, payload.count)
        }
        guard written == payload.count else { return nil }
        Darwin.shutdown(fd, SHUT_WR)

        var response = Data()
        var chunk = [UInt8](repeating: 0, count: 16_384)
        while response.count <= 8_000_000 {
            let count = Darwin.read(fd, &chunk, chunk.count)
            if count > 0 {
                response.append(contentsOf: chunk[..<count])
                if response.contains(10) { break }
            } else {
                break
            }
        }
        guard let line = response.split(separator: 10, maxSplits: 1).first,
              let decoded = try? JSONDecoder().decode(Envelope.self, from: Data(line)) else {
            // The live editor may already have committed this edit. Never replay it offline.
            throw ProposalError.invalid("实时工具响应中断，请先检查工程状态。")
        }
        if decoded.ok {
            return decoded.blocks ?? []
        }
        throw ProposalError.invalid(decoded.error ?? "WinureChatCut 实时工具调用失败。")
    }
}

@MainActor
final class LiveMCPServer {
    struct EditorSession {
        let id: String
        var title: () -> String
        var fileURL: () -> URL?
        var document: () -> ProjectDocument
        var updateDocument: ((inout ProjectDocument) throws -> Void) throws -> Void
        var queueProposal: (EditProposal, String?) -> Void
        var applyProposal: (EditProposal, String?) throws -> String
        var liveCallbacks: ExpandedMCPTools.LiveCallbacks? = nil
    }

    static let shared = LiveMCPServer()

    private var sessions: [String: EditorSession] = [:]
    private var activeSessionID: String?
    private var listenFD: Int32 = -1
    private var socketPath: String?
    private var acceptQueue: DispatchQueue?

    func register(_ session: EditorSession) {
        sessions[session.id] = session
        activeSessionID = session.id
    }

    func activate(_ id: String) {
        if sessions[id] != nil { activeSessionID = id }
    }

    func unregister(_ id: String) {
        sessions.removeValue(forKey: id)
        if activeSessionID == id {
            activeSessionID = sessions.keys.sorted().first
        }
    }

    func start(socketURL: URL? = nil) {
        guard listenFD < 0 else { return }
        guard let target = try? (socketURL ?? StoragePaths.mcpSocket()) else { return }
        let utf8 = Array(target.path.utf8)
        var addr = sockaddr_un()
        let maxLen = MemoryLayout.size(ofValue: addr.sun_path) - 1
        guard utf8.count <= maxLen else { return }

        unlink(target.path)
        let fd = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd >= 0 else { return }

        var noSigPipe: Int32 = 1
        setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &noSigPipe, socklen_t(MemoryLayout<Int32>.size))

        addr.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
        addr.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &addr.sun_path) { buffer in
            for (index, byte) in utf8.enumerated() { buffer[index] = byte }
            buffer[utf8.count] = 0
        }
        let addrLen = socklen_t(MemoryLayout<sockaddr_un>.size)
        let bound = withUnsafePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { Darwin.bind(fd, $0, addrLen) }
        }
        guard bound == 0, Darwin.listen(fd, 16) == 0 else {
            Darwin.close(fd)
            return
        }
        chmod(target.path, 0o600)
        listenFD = fd
        socketPath = target.path

        let queue = DispatchQueue(label: "dev.winurechatcut.live-mcp", qos: .userInitiated, attributes: .concurrent)
        acceptQueue = queue
        queue.async {
            while true {
                let client = Darwin.accept(fd, nil, nil)
                if client < 0 { break }
                queue.async { Self.handleClient(client) }
            }
        }
    }

    func shutdown() {
        if listenFD >= 0 {
            Darwin.close(listenFD)
            listenFD = -1
        }
        if let socketPath {
            unlink(socketPath)
            self.socketPath = nil
        }
    }

    private nonisolated static func handleClient(_ client: Int32) {
        var noSigPipe: Int32 = 1
        setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &noSigPipe, socklen_t(MemoryLayout<Int32>.size))

        var input = Data()
        var buffer = [UInt8](repeating: 0, count: 8192)
        while input.count <= 2_000_000 {
            let count = Darwin.read(client, &buffer, buffer.count)
            if count > 0 {
                input.append(contentsOf: buffer[..<count])
                if input.contains(10) { break }
            } else {
                break
            }
        }
        let line = input.split(separator: 10, maxSplits: 1).first.map { Data($0) } ?? input
        Task.detached {
            defer { Darwin.close(client) }
            guard var encoded = await response(for: line) else { return }
            encoded.append(10)
            encoded.withUnsafeBytes { raw in
                guard let base = raw.baseAddress else { return }
                var offset = 0
                while offset < raw.count {
                    let count = Darwin.write(client, base.advanced(by: offset), raw.count - offset)
                    if count < 0 && errno == EINTR { continue }
                    guard count > 0 else { return }
                    offset += count
                }
            }
        }
    }

    private static func response(for line: Data) async -> Data? {
        let envelope: LiveMCPSocketClient.Envelope
        do {
            guard let json = try JSONSerialization.jsonObject(with: line) as? [String: Any],
                  let tool = json["tool"] as? String else {
                throw ProposalError.invalid("Invalid IPC payload.")
            }
            let arguments = json["arguments"] as? [String: Any] ?? [:]
            let projectPath = json["projectPath"] as? String
            let blocks = try await LiveMCPServer.shared.dispatch(tool: tool, arguments: arguments, projectPath: projectPath)
            envelope = LiveMCPSocketClient.Envelope(ok: true, blocks: blocks, error: nil)
        } catch {
            envelope = LiveMCPSocketClient.Envelope(ok: false, blocks: nil, error: error.localizedDescription)
        }
        return try? JSONEncoder().encode(envelope)
    }

    private func resolveSession(arguments: [String: Any], projectPath: String?) -> EditorSession? {
        if let id = arguments["sessionId"] as? String, let matched = sessions[id] {
            return matched
        }
        let requestedPath = (arguments["projectPath"] as? String) ?? projectPath
        if let requestedPath, !requestedPath.isEmpty {
            let clean = URL(fileURLWithPath: requestedPath).standardizedFileURL.path
            return sessions.values.first { $0.fileURL()?.standardizedFileURL.path == clean }
        }
        if let activeSessionID, let active = sessions[activeSessionID] {
            return active
        }
        return sessions.values.first
    }

    private func dispatch(tool: String, arguments: [String: Any], projectPath: String?) async throws -> [MCPContentBlock] {
        let defaultURL = projectPath.map { URL(fileURLWithPath: $0) }
        if tool == "list_projects" {
            let saved = (try? ProjectLibrary.local().list()) ?? []
            let openPaths = Set(sessions.values.compactMap { $0.fileURL()?.standardizedFileURL.path })
            var list: [[String: Any]] = sessions.values.map { session in
                [
                    "sessionId": session.id,
                    "name": session.title(),
                    "path": session.fileURL()?.path ?? "",
                    "isOpen": true,
                    "isActive": session.id == activeSessionID
                ]
            }
            for item in saved where !openPaths.contains(item.url.standardizedFileURL.path) {
                list.append([
                    "name": item.name,
                    "path": item.url.path,
                    "modified": ISO8601DateFormatter().string(from: item.modified),
                    "isOpen": false,
                    "isActive": false
                ])
            }
            return [.text(try MCPToolCatalog.encodeJSON([
                "liveAppConnected": true,
                "openWindowCount": sessions.count,
                "projects": list
            ]))]
        }

        if let explicitPath = (arguments["projectPath"] as? String) ?? projectPath,
           !explicitPath.isEmpty,
           resolveSession(arguments: arguments, projectPath: projectPath) == nil {
            return try await MCPToolCatalog.executeOffline(name: tool, arguments: arguments, defaultProject: URL(fileURLWithPath: explicitPath))
        }

        guard let session = resolveSession(arguments: arguments, projectPath: projectPath) else {
            return try await MCPToolCatalog.executeOffline(name: tool, arguments: arguments, defaultProject: defaultURL)
        }

        let doc = session.document()
        switch tool {
        case "get_active_project":
            let context = try EditProposal.context(
                doc.clips, doc.captions ?? [],
                canvas: doc.effectiveCanvas, markers: doc.markers ?? [], transcripts: doc.transcripts ?? []
            )
            return [.text(try MCPToolCatalog.encodeJSON([
                "liveWindow": true,
                "sessionId": session.id,
                "name": session.title(),
                "projectPath": session.fileURL()?.path ?? "",
                "clipCount": doc.clips.count,
                "captionCount": doc.captions?.count ?? 0,
                "canvas": context["canvas"] ?? [:],
                "fingerprint": context["fingerprint"] ?? ""
            ]))]

        case "read_timeline":
            var context = try EditProposal.context(
                doc.clips, doc.captions ?? [],
                mediaPool: doc.media ?? doc.clips,
                canvas: doc.effectiveCanvas, markers: doc.markers ?? [],
                captionStyle: doc.effectiveCaptionStyle, autoDuckBGM: doc.autoDuckBGM == true,
                sequences: doc.sequenceSummaries, transcripts: doc.transcripts ?? []
            )
            context["liveWindow"] = true
            context["sessionId"] = session.id
            context["projectName"] = session.title()
            if let path = session.fileURL()?.path { context["projectPath"] = path }
            return [.text(try MCPToolCatalog.encodeJSON(context))]

        case "manage_timelines":
            var updated = doc
            let result = try MCPToolCatalog.mutateTimelines(arguments: arguments, document: &updated)
            if arguments["action"] as? String != "list" {
                let captured = updated
                try session.updateDocument { $0 = captured }
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "read_transcript", "find_transcript", "detect_silences", "detect_scene_cuts", "detect_beats", "analyze_multicam_sync", "clean_script", "validate_project", "search_fonts", "inspect_frames":
            return try await MCPToolCatalog.executeReadAnalysis(name: tool, arguments: arguments, document: doc, includeImageBlock: true)

        case "transcribe_clip":
            var updated = doc
            let result = try await MCPToolCatalog.transcribeAndApply(arguments: arguments, document: &updated)
            try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "isolate_voice":
            var updated = doc
            let result = try await MCPToolCatalog.isolateVoiceAndApply(arguments: arguments, document: &updated)
            try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "manage_design_style":
            var updated = doc
            let result = try MCPToolCatalog.mutateDesignStyle(arguments: arguments, document: &updated)
            if arguments["action"] as? String == "apply" {
                try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "manage_motion_graphics":
            var updated = doc
            let result = try MCPToolCatalog.mutateMotionGraphics(arguments: arguments, document: &updated)
            if arguments["action"] as? String != "list" {
                try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "render_html_effect":
            var updated = doc
            let result = try await MCPToolCatalog.renderHTMLEffectAndPlace(arguments: arguments, document: &updated)
            try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "auto_reframe":
            var updated = doc
            let result = try await MCPToolCatalog.autoReframeAndApply(arguments: arguments, document: &updated)
            try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "import_media":
            var updated = doc
            let result = try await MCPToolCatalog.importFiles(arguments: arguments, into: &updated)
            try commitMediaResult(updated, basedOn: doc, sessionID: session.id)
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "propose_edit":
            if let supplied = arguments["revision"], (supplied as? String) != (try ExpandedMCPTools.revision(doc)) {
                throw ProposalError.invalid("工程已变化，请重新 inspect_item 后再提交提案。")
            }
            var cleanArgs = arguments
            let autoApply = cleanArgs.removeValue(forKey: "autoApply") as? Bool ?? false
            let summary = cleanArgs.removeValue(forKey: "summary") as? String
            cleanArgs.removeValue(forKey: "sessionId")
            cleanArgs.removeValue(forKey: "projectPath")
            let data = try JSONSerialization.data(withJSONObject: cleanArgs)
            var proposal = try JSONDecoder().decode(EditProposal.self, from: data)
            proposal.fingerprint = try EditProposal.signature(
                doc.clips, doc.captions ?? [], canvas: doc.effectiveCanvas, markers: doc.markers ?? []
            )
            _ = try proposal.apply(to: doc)
            if autoApply {
                let status = try session.applyProposal(proposal, summary)
                return [.text(try MCPToolCatalog.encodeJSON([
                    "status": "applied",
                    "message": status,
                    "sessionId": session.id,
                    "operationCount": proposal.operations.count
                ]))]
            } else {
                session.queueProposal(proposal, summary)
                let encoded = try JSONEncoder().encode(proposal)
                return [.text(String(decoding: encoded, as: UTF8.self))]
            }

        default:
            if ExpandedMCPTools.toolNames.contains(tool) {
                return try await ExpandedMCPTools.execute(
                    name: tool,
                    arguments: arguments,
                    loadDocument: { session.document() },
                    saveDocument: { mutate in try session.updateDocument(mutate) },
                    live: session.liveCallbacks
                )
            }
            return try await MCPToolCatalog.executeOffline(name: tool, arguments: arguments, defaultProject: session.fileURL() ?? defaultURL)
        }
    }

    private func commitMediaResult(_ result: ProjectDocument, basedOn original: ProjectDocument,
                                   sessionID: String) throws {
        guard let session = sessions[sessionID] else {
            throw ProposalError.invalid("目标工程窗口已关闭。")
        }
        try session.updateDocument { current in
            try MCPToolCatalog.commitMediaResult(result, basedOn: original, into: &current)
        }
    }
}
