import AVFoundation
import CoreGraphics
import Foundation
import CryptoKit
import ImageIO
import UniformTypeIdentifiers

/// Additional client-side MCP tools aligned with ChatCut's local editing, playback,
/// project, library, memory, skill, and on-device Vision workflows.
enum ExpandedMCPTools {
    struct LiveCallbacks {
        var playbackState: (() -> [String: Any])?
        var controlPlayback: ((String, Double?, Double?) -> [String: Any])?
        var undoRedo: ((String, Int) -> [String: Any])?
        var recordScreen: ((String) async throws -> [String: Any])?
    }

    static let toolNames: Set<String> = Set(toolSchemas.compactMap { $0["name"] as? String })

    static let editingWorkflow = """
    Read read_project and inspect_item first. Plan from actual assets, locked lanes and linked IDs.
    Use read_script for speech. For an aligned linked pair cut_ranges cuts both streams once;
    for move, trim or remove include each intended linked ID in the same batch.
    Simulate operations with edit_item (commit omitted) using the inspected revision. Check the resulting
    clips, captions and duration. Simulation IDs are temporary. For review submit the same operations and original revision via
    propose_edit and wait for approval. Only when direct editing is authorized use edit_item with commit=true
    and the original revision. Never submit both. After a commit re-read inspect_item, validate_project and
    preview_timeline near cuts. If interrupted or stale, re-read before deciding what remains. Never replay
    blindly. Distinguish simulated, awaiting review, applied and exported. Never edit project files directly.
    """

    @MainActor
    static func revision(_ doc: ProjectDocument) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        var hash = SHA256()
        func add<T: Encodable>(_ value: T) throws { hash.update(data: try encoder.encode(value)) }
        try add(doc.currentSequenceID)
        try add(doc.clips)
        try add(doc.media)
        try add(doc.captions)
        try add(doc.effectiveCanvas)
        try add(doc.markers)
        try add(doc.effectiveCaptionStyle)
        try add(doc.autoDuckBGM)
        try add(doc.trackStates)
        try add(doc.writingDocs)
        try add(doc.transcripts)
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    @MainActor
    private static func inspect(_ doc: ProjectDocument) throws -> [String: Any] {
        var result = try EditProposal.context(doc.clips, doc.captions ?? [], mediaPool: doc.media ?? doc.clips,
            canvas: doc.effectiveCanvas, markers: doc.markers ?? [], captionStyle: doc.effectiveCaptionStyle,
            autoDuckBGM: doc.autoDuckBGM == true, transcripts: doc.transcripts ?? [])
        result["revision"] = try revision(doc)
        result["sequenceID"] = doc.currentSequenceID.uuidString
        result["lockedLanes"] = (doc.trackStates ?? [:]).filter { $0.value.locked }.keys.sorted()
        result["effectNames"] = Clip.visualEffects.map(\.name)
        result["durationSeconds"] = Timeline.positioned(doc.clips).map { ($0.position ?? 0) + $0.length }.max() ?? 0
        return result
    }

    static let toolSchemas: [[String: Any]] = [
        ["name": "inspect_item", "description": "Inspect active timeline, media, effects, links, locks and revision. Times in seconds.",
         "inputSchema": ["type": "object", "properties": ["sessionId": ["type": "string"], "projectPath": ["type": "string"]], "additionalProperties": false]],
        ["name": "edit_item", "description": "Simulate a batch by default. commit=true writes immediately with revision check. " + EditProposal.operationInstructions,
         "inputSchema": { () -> [String: Any] in
            var schema = EditProposal.inputSchema
            var properties = schema["properties"] as! [String: Any]
            properties["sessionId"] = ["type": "string"]
            properties["projectPath"] = ["type": "string"]
            properties["revision"] = ["type": "string"]
            properties["commit"] = ["type": "boolean", "default": false]
            schema["properties"] = properties
            schema["required"] = ["revision", "operations"]
            return schema
         }()],
        // 1. Memory & Skills
        [
            "name": "manage_memory",
            "description": "List, read, write, or delete persistent global AI editing memories shared across projects.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "read", "write", "delete"]],
                    "name": ["type": "string"],
                    "names": ["type": "array", "items": ["type": "string"]],
                    "description": ["type": "string"],
                    "content": ["type": "string"],
                    "expectedVersion": ["type": "integer"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_skill",
            "description": "List, read, write, or delete user-defined editing workflow skills stored locally.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "read", "write", "delete"]],
                    "id": ["type": "string"],
                    "title": ["type": "string"],
                    "summary": ["type": "string"],
                    "content": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],

        // 2. Live Playback, Preview, History, Export, Recording
        [
            "name": "control_playback",
            "description": "Control or query live editor playback: get_state, play, pause, toggle, seek (seconds), set_rate (0.25-4.0).",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["get_state", "play", "pause", "toggle", "seek", "set_rate"]],
                    "time": ["type": "number"],
                    "rate": ["type": "number"],
                    "sessionId": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "preview_timeline",
            "description": "Render one or more composed timeline preview frames as PNG at specified timeline seconds.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "times": ["type": "array", "items": ["type": "number"], "description": "Timeline timestamps in seconds (1-6 frames)."],
                    "time": ["type": "number", "description": "Single timeline timestamp in seconds."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "edit_history",
            "description": "Undo or redo edits in the live editor window, or list/save/restore project snapshots.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["undo", "redo", "list_snapshots", "save_snapshot", "restore_snapshot", "delete_snapshot"]],
                    "steps": ["type": "integer", "minimum": 1, "maximum": 20],
                    "name": ["type": "string"],
                    "snapshotID": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "export",
            "description": "Export the active timeline to video (mp4, hevc, prores4444, gif), audio (m4a), subtitles (srt, ass, txt), or NLE interchange (fcpxml, edl).",
            "inputSchema": [
                "type": "object",
                "required": ["format"],
                "properties": [
                    "format": ["type": "string", "enum": ["mp4", "hevc", "prores4444", "gif", "m4a", "srt", "ass", "txt", "fcpxml", "edl"]],
                    "outputPath": ["type": "string", "description": "Optional destination path; defaults to ~/Movies/WinureChatCut Exports."],
                    "burnCaptions": ["type": "boolean"],
                    "exportUHD": ["type": "boolean"],
                    "start": ["type": "number"],
                    "end": ["type": "number"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "record_screen",
            "description": "Query status, start, or stop local macOS ScreenCaptureKit screen recording in the live editor.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["status", "start", "stop"]],
                    "sessionId": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],

        // 3. Atomic Script, Captions, Audio & Timeline Operations
        [
            "name": "read_script",
            "description": "Read the spoken script of the active timeline as numbered sentences with timeline start/end seconds.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "clipID": ["type": "string"],
                    "maxCharacters": ["type": "integer"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "apply_script",
            "description": "Direct rough cut. Supply cutRanges OR deleteSentenceIndices with clipID, maxCharacters and scriptRevision from read_script. Ripples captions and linked streams.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "clipID": ["type": "string"],
                    "deleteSentenceIndices": ["type": "array", "items": ["type": "integer"], "minItems": 1, "uniqueItems": true],
                    "scriptRevision": ["type": "string", "description": "From read_script. Repeat the same clipID and maxCharacters."],
                    "maxCharacters": ["type": "integer"],
                    "cutRanges": [
                        "type": "array",
                        "items": [
                            "type": "object",
                            "required": ["start", "end"],
                            "properties": [
                                "start": ["type": "number"],
                                "end": ["type": "number"]
                            ]
                        ]
                    ],
                    "rippleAllTracks": ["type": "boolean"],
                    "smoothAudio": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "read_captions",
            "description": "Read all timeline captions and the active captionStyle configuration.",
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
            "name": "edit_captions",
            "description": "Add, update, replace, delete, or restyle timeline captions directly.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["add", "update", "delete", "replace_all", "clear", "set_style"]],
                    "captionID": ["type": "string"],
                    "start": ["type": "number"],
                    "end": ["type": "number"],
                    "text": ["type": "string"],
                    "captions": [
                        "type": "array",
                        "items": [
                            "type": "object",
                            "required": ["start", "end", "text"],
                            "properties": [
                                "start": ["type": "number"],
                                "end": ["type": "number"],
                                "text": ["type": "string"]
                            ]
                        ]
                    ],
                    "preset": ["type": "string"],
                    "animation": ["type": "string"],
                    "textColor": ["type": "string"],
                    "fontScale": ["type": "number"],
                    "position": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "smooth_audio",
            "description": "Apply micro-fades to adjacent audio cut boundaries on the timeline to remove clicks/pops.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "fadeSeconds": ["type": "number", "description": "Default 0.03s (0.005-0.25s)."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "retarget_audio",
            "description": "Adjust a music/BGM clip's duration to match a target timeline length using loop/trim and smooth fade-out.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID", "targetDuration"],
                "properties": [
                    "clipID": ["type": "string"],
                    "targetDuration": ["type": "number"],
                    "fadeOutSeconds": ["type": "number"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "split_item",
            "description": "Split a timeline clip (or all unlocked tracks) at a specified timeline timestamp in seconds.",
            "inputSchema": [
                "type": "object",
                "required": ["time"],
                "properties": [
                    "time": ["type": "number"],
                    "clipID": ["type": "string", "description": "Optional; when omitted splits all unlocked clips crossing `time`."],
                    "linked": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "edit_track",
            "description": "Add, rename, mute, hide, lock, compact, or remove a timeline track lane (V1=1, V2=2, A1=-1, A2=-2).",
            "inputSchema": [
                "type": "object",
                "required": ["action", "lane"],
                "properties": [
                    "action": ["type": "string", "enum": ["add", "rename", "set_state", "compact", "remove"]],
                    "lane": ["type": "integer"],
                    "name": ["type": "string"],
                    "muted": ["type": "boolean"],
                    "hidden": ["type": "boolean"],
                    "locked": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "edit_clip_links",
            "description": "Link multiple clips into a synchronized group, unlink clips, or detach audio from a video clip.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["link", "unlink", "detach_audio"]],
                    "clipIDs": ["type": "array", "items": ["type": "string"]],
                    "clipID": ["type": "string"],
                    "audioLane": ["type": "integer"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_markers",
            "description": "List, add, update, delete, or clear timeline markers.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list", "add", "delete", "clear"]],
                    "time": ["type": "number"],
                    "title": ["type": "string"],
                    "markerID": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],

        // 4. Project, Assets, Media Pool, Library & URL Ingest
        [
            "name": "read_project",
            "description": "Read detailed project metadata: canvas, sequences, media bins, snapshots, writing docs, design style, overlays, and track configuration.",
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
            "name": "edit_project",
            "description": "Update project-level settings such as canvas width/height/fps, autoDuckBGM, or active sequence name.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "width": ["type": "integer"],
                    "height": ["type": "integer"],
                    "fps": ["type": "integer"],
                    "autoDuckBGM": ["type": "boolean"],
                    "sequenceName": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "duplicate_project",
            "description": "Duplicate an existing .winurecut project in the local project library.",
            "inputSchema": [
                "type": "object",
                "required": ["projectPath"],
                "properties": [
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "delete_project",
            "description": "Move a .winurecut project from the local library to macOS Trash.",
            "inputSchema": [
                "type": "object",
                "required": ["projectPath"],
                "properties": [
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "browse_assets",
            "description": "Browse media assets in the current project's media pool, optionally filtered by kind (video/audio/image) or query.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "kind": ["type": "string", "enum": ["all", "video", "audio", "image"]],
                    "query": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "inspect_asset",
            "description": "Inspect technical metadata (codec, resolution, duration, audio tracks, file size, timeline usage) of a media asset by ID or path.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "assetID": ["type": "string"],
                    "path": ["type": "string"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "manage_media_pool",
            "description": "Rename, remove, or organize media pool assets into bins.",
            "inputSchema": [
                "type": "object",
                "required": ["action"],
                "properties": [
                    "action": ["type": "string", "enum": ["list_bins", "create_bin", "delete_bin", "move_to_bin", "rename_asset", "remove_asset"]],
                    "assetID": ["type": "string"],
                    "binID": ["type": "string"],
                    "name": ["type": "string"],
                    "alsoRemoveFromTimeline": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "browse_library",
            "description": "Browse WinureChatCut's bundled local creative library: LUTs (.cube), Color Presets, Video/Audio Effects, Transitions, and Fonts.",
            "inputSchema": [
                "type": "object",
                "properties": [
                    "category": ["type": "string", "enum": ["all", "luts", "color_presets", "video_effects", "video_transitions", "audio_effects", "audio_transitions", "effects", "fonts"]],
                    "query": ["type": "string"],
                    "limit": ["type": "integer", "minimum": 1, "maximum": 200]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "import_url",
            "description": "Download a video, audio, or image from an HTTPS URL (via local yt-dlp if available, or direct download) and import it into the project.",
            "inputSchema": [
                "type": "object",
                "required": ["url"],
                "properties": [
                    "url": ["type": "string"],
                    "appendToTimeline": ["type": "boolean"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],

        // 5. On-Device Vision
        [
            "name": "detect_people",
            "description": "Detect and cluster distinct people/speakers in a video clip using Apple Vision, returning timestamps and a numbered face contact sheet.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "sampleInterval": ["type": "number"],
                    "maxFrames": ["type": "integer"],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ],
        [
            "name": "select_matte_object",
            "description": "Run on-device Apple Vision person segmentation at a timestamp, return a matte preview PNG, and optionally enable portraitCutout keying on the clip.",
            "inputSchema": [
                "type": "object",
                "required": ["clipID"],
                "properties": [
                    "clipID": ["type": "string"],
                    "time": ["type": "number"],
                    "applyCutout": ["type": "boolean", "description": "When true, enables portraitCutout keying on the target clip."],
                    "sessionId": ["type": "string"],
                    "projectPath": ["type": "string"]
                ],
                "additionalProperties": false
            ]
        ]
    ]

    /// Executes an expanded tool against either a live editor document or an offline `.winurecut` document.
    @MainActor
    static func execute(
        name: String,
        arguments: [String: Any],
        loadDocument: () throws -> ProjectDocument,
        saveDocument: ((inout ProjectDocument) throws -> Void) throws -> Void,
        live: LiveCallbacks?
    ) async throws -> [MCPContentBlock] {
        switch name {
        case "inspect_item":
            return [.text(try MCPToolCatalog.encodeJSON(try inspect(loadDocument())))]
        case "edit_item":
            let commit = arguments["commit"] as? Bool ?? false
            let data = try JSONSerialization.data(withJSONObject: arguments)
            var proposal = try JSONDecoder().decode(EditProposal.self, from: data)
            var response = ""
            func stage(_ doc: inout ProjectDocument) throws {
                guard let revisionID = arguments["revision"] as? String, revisionID == (try revision(doc)) else {
                    throw ProposalError.invalid("工程已变化，请重新 inspect_item 后调整操作。")
                }
                proposal.fingerprint = try EditProposal.signature(doc.clips, doc.captions ?? [],
                    canvas: doc.effectiveCanvas, markers: doc.markers ?? [])
                let next = try proposal.apply(to: doc)
                var result = try inspect(next)
                result["status"] = commit ? "applied" : "simulated"
                if !commit { result["revision"] = revisionID }
                response = try MCPToolCatalog.encodeJSON(result)
                doc = next
            }
            if commit { try saveDocument(stage) }
            else {
                var copy = try loadDocument()
                try stage(&copy)
            }
            return [.text(response)]
        case "manage_memory":
            return [.text(try MCPToolCatalog.encodeJSON(try handleManageMemory(arguments)))]

        case "manage_skill":
            return [.text(try MCPToolCatalog.encodeJSON(try handleManageSkill(arguments)))]

        case "browse_library":
            let cat = arguments["category"] as? String ?? "all"
            let q = arguments["query"] as? String ?? ""
            let limit = arguments["limit"] as? Int ?? 50
            return [.text(try MCPToolCatalog.encodeJSON(LocalResourceCatalog.browse(category: cat, query: q, limit: limit)))]

        case "control_playback":
            guard let ctrl = live?.controlPlayback else {
                throw ProposalError.invalid("当前没有已连接的实时编辑器窗口，无法控制播放。")
            }
            let action = arguments["action"] as? String ?? "get_state"
            let time = arguments["time"] as? Double
            let rate = arguments["rate"] as? Double
            return [.text(try MCPToolCatalog.encodeJSON(ctrl(action, time, rate)))]

        case "record_screen":
            guard let rec = live?.recordScreen else {
                throw ProposalError.invalid("当前没有已连接的实时编辑器窗口，无法控制录屏。")
            }
            let action = arguments["action"] as? String ?? "status"
            let res = try await rec(action)
            return [.text(try MCPToolCatalog.encodeJSON(res))]

        case "duplicate_project":
            guard let path = arguments["projectPath"] as? String, !path.isEmpty else {
                throw ProposalError.invalid("请提供 projectPath。")
            }
            let lib = try ProjectLibrary.local()
            let targetURL = URL(fileURLWithPath: path).standardizedFileURL
            let existing = try lib.list()
            guard let entry = existing.first(where: { $0.url.standardizedFileURL.path == targetURL.path }) else {
                throw ProposalError.invalid("在本地项目库中未找到该项目：\(path)")
            }
            let beforePaths = Set(existing.map { $0.url.standardizedFileURL.path })
            try lib.duplicate(entry)
            let created = (try? lib.list())?.first(where: { !beforePaths.contains($0.url.standardizedFileURL.path) })
            return [.text(try MCPToolCatalog.encodeJSON([
                "duplicated": true,
                "duplicatedPath": created?.url.path ?? "",
                "name": created?.name ?? "\(entry.name) 副本"
            ]))]

        case "delete_project":
            guard let path = arguments["projectPath"] as? String, !path.isEmpty else {
                throw ProposalError.invalid("请提供 projectPath。")
            }
            let lib = try ProjectLibrary.local()
            let targetURL = URL(fileURLWithPath: path).standardizedFileURL
            guard let entry = try lib.list().first(where: { $0.url.standardizedFileURL.path == targetURL.path }) else {
                throw ProposalError.invalid("在本地项目库中未找到该项目：\(path)")
            }
            try lib.trash(entry)
            return [.text(try MCPToolCatalog.encodeJSON(["trashed": true, "path": entry.url.path]))]

        case "preview_timeline":
            let doc = try loadDocument()
            return try await handlePreviewTimeline(arguments, document: doc)

        case "edit_history":
            return [.text(try MCPToolCatalog.encodeJSON(try handleEditHistory(arguments, loadDocument: loadDocument, saveDocument: saveDocument, live: live)))]

        case "export":
            let doc = try loadDocument()
            let res = try await handleExport(arguments, document: doc)
            return [.text(try MCPToolCatalog.encodeJSON(res))]

        case "read_script":
            let doc = try loadDocument()
            return [.text(try MCPToolCatalog.encodeJSON(try handleReadScript(arguments, document: doc)))]

        case "apply_script":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleApplyScript(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "read_captions":
            let doc = try loadDocument()
            let style = doc.effectiveCaptionStyle
            let cues = (doc.captions ?? []).sorted { $0.start < $1.start }
            return [.text(try MCPToolCatalog.encodeJSON([
                "count": cues.count,
                "captionStyle": [
                    "preset": style.preset.rawValue,
                    "animation": style.effectiveAnimation.rawValue,
                    "textColor": style.effectiveTextColor.rawValue,
                    "fontScale": style.fontScale,
                    "position": style.position.rawValue
                ],
                "captions": cues.map { ["id": $0.id.uuidString, "start": $0.start, "end": $0.end, "text": $0.text] }
            ]))]

        case "edit_captions":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleEditCaptions(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "smooth_audio":
            let fade = min(0.25, max(0.005, arguments["fadeSeconds"] as? Double ?? 0.03))
            var count = 0
            try saveDocument { doc in
                doc.clips = TimelineEditing.smoothAudio(doc.clips, fadeSeconds: fade)
                count = doc.clips.count
            }
            return [.text(try MCPToolCatalog.encodeJSON(["smoothed": true, "fadeSeconds": fade, "clipCount": count]))]

        case "retarget_audio":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleRetargetAudio(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "split_item":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleSplitItem(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "edit_track":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleEditTrack(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "edit_clip_links":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleEditClipLinks(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "manage_markers":
            let action = (arguments["action"] as? String ?? "list").lowercased()
            if action == "list" {
                let doc = try loadDocument()
                let list = (doc.markers ?? []).sorted { $0.time < $1.time }
                return [.text(try MCPToolCatalog.encodeJSON([
                    "count": list.count,
                    "markers": list.map { ["id": $0.id.uuidString, "time": $0.time, "title": $0.title] }
                ]))]
            }
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleManageMarkers(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "read_project":
            let doc = try loadDocument()
            return [.text(try MCPToolCatalog.encodeJSON(handleReadProject(doc)))]

        case "edit_project":
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleEditProject(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "browse_assets":
            let doc = try loadDocument()
            return [.text(try MCPToolCatalog.encodeJSON(handleBrowseAssets(arguments, document: doc)))]

        case "inspect_asset":
            let doc = try loadDocument()
            let res = try await handleInspectAsset(arguments, document: doc)
            return [.text(try MCPToolCatalog.encodeJSON(res))]

        case "manage_media_pool":
            let action = (arguments["action"] as? String ?? "list_bins").lowercased()
            if action == "list_bins" {
                let doc = try loadDocument()
                let bins = (doc.mediaBins ?? []).map {
                    ["id": $0.id.uuidString, "name": $0.name, "itemCount": $0.items.count]
                }
                return [.text(try MCPToolCatalog.encodeJSON(["count": bins.count, "bins": bins]))]
            }
            var result: [String: Any] = [:]
            try saveDocument { doc in
                result = try handleManageMediaPool(arguments, document: &doc)
            }
            return [.text(try MCPToolCatalog.encodeJSON(result))]

        case "import_url":
            let res = try await handleImportURL(arguments, saveDocument: saveDocument)
            return [.text(try MCPToolCatalog.encodeJSON(res))]

        case "detect_people":
            let doc = try loadDocument()
            return try await handleDetectPeople(arguments, document: doc)

        case "select_matte_object":
            let doc = try loadDocument()
            return try await handleSelectMatteObject(arguments, document: doc, saveDocument: saveDocument)

        default:
            throw ProposalError.invalid("Unknown expanded tool: \(name)")
        }
    }

    // MARK: - Handlers

    private static func handleManageMemory(_ args: [String: Any]) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "list").lowercased()
        switch action {
        case "list":
            let list = GlobalMemoryStore.list()
            return [
                "count": list.count,
                "memories": list.map { [
                    "name": $0.name,
                    "description": $0.description,
                    "version": $0.version,
                    "updatedAt": ISO8601DateFormatter().string(from: $0.updatedAt)
                ] }
            ]
        case "read":
            var names = args["names"] as? [String] ?? []
            if let single = args["name"] as? String, !single.isEmpty { names.append(single) }
            let entries = GlobalMemoryStore.read(names: names)
            return [
                "count": entries.count,
                "memories": entries.map { [
                    "name": $0.name,
                    "description": $0.description,
                    "content": $0.content,
                    "version": $0.version
                ] }
            ]
        case "write":
            guard let name = args["name"] as? String, !name.isEmpty,
                  let content = args["content"] as? String else {
                throw ProposalError.invalid("写入记忆需要提供 name 与 content。")
            }
            let desc = args["description"] as? String ?? ""
            let expected = args["expectedVersion"] as? Int
            let saved = try GlobalMemoryStore.write(name: name, description: desc, content: content, expectedVersion: expected)
            return ["saved": true, "name": saved.name, "version": saved.version]
        case "delete":
            guard let name = args["name"] as? String, !name.isEmpty else {
                throw ProposalError.invalid("删除记忆需要提供 name。")
            }
            let removed = GlobalMemoryStore.delete(name: name)
            return ["deleted": removed, "name": name]
        default:
            throw ProposalError.invalid("不支持的 manage_memory action：\(action)")
        }
    }

    private static func handleManageSkill(_ args: [String: Any]) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "list").lowercased()
        switch action {
        case "list":
            let list = UserSkillStore.list()
            return [
                "count": list.count,
                "skills": list.map { ["id": $0.id, "title": $0.title, "summary": $0.summary] }
            ]
        case "read":
            guard let id = args["id"] as? String, !id.isEmpty else {
                throw ProposalError.invalid("读取用户 Skill 需要提供 id。")
            }
            guard let content = UserSkillStore.read(id: id) else {
                throw ProposalError.invalid("未找到用户 Skill：\(id)")
            }
            return ["id": id, "content": content]
        case "write":
            guard let id = args["id"] as? String, !id.isEmpty,
                  let content = args["content"] as? String else {
                throw ProposalError.invalid("写入用户 Skill 需要提供 id 与 content。")
            }
            let saved = try UserSkillStore.write(id: id, title: args["title"] as? String, summary: args["summary"] as? String, content: content)
            return ["saved": true, "id": saved.id, "title": saved.title]
        case "delete":
            guard let id = args["id"] as? String, !id.isEmpty else {
                throw ProposalError.invalid("删除用户 Skill 需要提供 id。")
            }
            let removed = UserSkillStore.delete(id: id)
            return ["deleted": removed, "id": id]
        default:
            throw ProposalError.invalid("不支持的 manage_skill action：\(action)")
        }
    }

    @MainActor
    private static func handlePreviewTimeline(_ args: [String: Any], document: ProjectDocument) async throws -> [MCPContentBlock] {
        guard !document.clips.isEmpty else {
            throw ProposalError.invalid("当前时间线为空，无法渲染预览帧。")
        }
        let built = try await Timeline.build(
            document.clips,
            trackStates: document.trackStates ?? [:],
            canvas: document.effectiveCanvas,
            captions: document.captions ?? [],
            captionStyle: document.effectiveCaptionStyle,
            overlays: document.overlays ?? [],
            autoDuckBGM: document.autoDuckBGM == true
        )
        let totalDur = max(0.05, built.composition.duration.seconds)
        var times = (args["times"] as? [Double]) ?? []
        if let single = args["time"] as? Double { times.append(single) }
        if times.isEmpty { times = [min(totalDur * 0.5, max(0, totalDur - 0.1))] }
        let clamped = Array(times.prefix(6)).map { max(0, min(totalDur - 0.02, $0)) }

        let gen = AVAssetImageGenerator(asset: built.composition)
        gen.videoComposition = built.picture
        gen.appliesPreferredTrackTransform = true
        gen.maximumSize = CGSize(width: 960, height: 960)
        gen.requestedTimeToleranceBefore = CMTime(seconds: 0.05, preferredTimescale: 600)
        gen.requestedTimeToleranceAfter = CMTime(seconds: 0.05, preferredTimescale: 600)

        var blocks: [MCPContentBlock] = []
        var renderedInfo: [[String: Any]] = []
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("WinureChatCutPreview", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        for t in clamped {
            let cm = CMTime(seconds: t, preferredTimescale: 600)
            guard let cg = try? await gen.image(at: cm).image else { continue }
            let data = NSMutableData()
            guard let dest = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else { continue }
            CGImageDestinationAddImage(dest, cg, nil)
            guard CGImageDestinationFinalize(dest) else { continue }
            let png = data as Data
            let fileURL = dir.appendingPathComponent("preview-\(Int(t * 1000))ms-\(UUID().uuidString.prefix(5)).png")
            try? png.write(to: fileURL, options: .atomic)
            blocks.append(.imagePNG(png))
            renderedInfo.append(["time": (t * 100).rounded() / 100, "width": cg.width, "height": cg.height, "path": fileURL.path])
        }
        blocks.append(.text(try MCPToolCatalog.encodeJSON([
            "duration": (totalDur * 100).rounded() / 100,
            "frames": renderedInfo
        ])))
        return blocks
    }

    @MainActor
    private static func handleEditHistory(
        _ args: [String: Any],
        loadDocument: () throws -> ProjectDocument,
        saveDocument: ((inout ProjectDocument) throws -> Void) throws -> Void,
        live: LiveCallbacks?
    ) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "list_snapshots").lowercased()
        switch action {
        case "undo", "redo":
            guard let undoRedo = live?.undoRedo else {
                throw ProposalError.invalid("撤销/重做需要连接实时编辑器窗口；离线模式请使用快照操作。")
            }
            let steps = max(1, min(20, args["steps"] as? Int ?? 1))
            return undoRedo(action, steps)
        case "list_snapshots":
            let doc = try loadDocument()
            let snaps = (doc.snapshots ?? []).map { [
                "id": $0.id.uuidString,
                "name": $0.name,
                "clipCount": $0.clips.count,
                "createdAt": ISO8601DateFormatter().string(from: $0.createdAt)
            ] }
            return ["count": snaps.count, "snapshots": snaps]
        case "save_snapshot":
            let name = (args["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "AI 快照"
            var savedID = ""
            try saveDocument { doc in
                let snap = doc.saveSnapshot(name: name)
                savedID = snap.id.uuidString
            }
            return ["saved": true, "snapshotID": savedID, "name": name]
        case "restore_snapshot":
            guard let raw = args["snapshotID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("恢复快照需要有效的 snapshotID。")
            }
            var ok = false
            try saveDocument { doc in ok = doc.restoreSnapshot(id: id) }
            guard ok else { throw ProposalError.invalid("未找到指定的快照 ID。") }
            return ["restored": true, "snapshotID": raw]
        case "delete_snapshot":
            guard let raw = args["snapshotID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("删除快照需要有效的 snapshotID。")
            }
            try saveDocument { doc in doc.deleteSnapshot(id: id) }
            return ["deleted": true, "snapshotID": raw]
        default:
            throw ProposalError.invalid("不支持的 edit_history action：\(action)")
        }
    }

    @MainActor
    private static func handleExport(_ args: [String: Any], document: ProjectDocument) async throws -> [String: Any] {
        let fmt = (args["format"] as? String ?? "mp4").lowercased()
        let outURL: URL
        if let raw = (args["outputPath"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            outURL = URL(fileURLWithPath: raw).standardizedFileURL
            try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        } else {
            let dir = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Movies/WinureChatCut Exports", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let safeName = document.currentSequenceName.replacingOccurrences(of: "/", with: "-")
            let ext = fmt == "prores4444" ? "mov" : (fmt == "hevc" ? "mp4" : fmt)
            outURL = dir.appendingPathComponent("\(safeName)-\(Int(Date().timeIntervalSince1970)).\(ext)")
        }

        switch fmt {
        case "srt":
            try Caption.srt(document.captions ?? []).write(to: outURL, atomically: true, encoding: .utf8)
            return ["exported": true, "format": "srt", "outputPath": outURL.path]
        case "ass":
            let text = Caption.ass(document.captions ?? [], style: document.effectiveCaptionStyle, canvas: document.effectiveCanvas)
            try text.write(to: outURL, atomically: true, encoding: .utf8)
            return ["exported": true, "format": "ass", "outputPath": outURL.path]
        case "txt":
            let text = (document.captions ?? []).sorted { $0.start < $1.start }.map(\.text).joined(separator: "\n")
            try text.write(to: outURL, atomically: true, encoding: .utf8)
            return ["exported": true, "format": "txt", "outputPath": outURL.path]
        case "fcpxml":
            let xml = try await FinalCutExport.render(document.clips, canvas: document.effectiveCanvas, markers: document.markers ?? [])
            try xml.write(to: outURL, atomically: true, encoding: .utf8)
            return ["exported": true, "format": "fcpxml", "outputPath": outURL.path]
        case "edl":
            let edl = FinalCutExport.renderEDL(document.clips, title: document.currentSequenceName, fps: document.effectiveCanvas.fps)
            try edl.write(to: outURL, atomically: true, encoding: .utf8)
            return ["exported": true, "format": "edl", "outputPath": outURL.path]
        case "mp4", "hevc", "prores4444", "gif", "m4a":
            guard !document.clips.isEmpty else {
                throw ProposalError.invalid("时间线为空，无法导出音视频。")
            }
            let built = try await Timeline.build(
                document.clips,
                trackStates: document.trackStates ?? [:],
                canvas: document.effectiveCanvas,
                captions: [],
                captionStyle: .standard,
                overlays: document.overlays ?? [],
                autoDuckBGM: document.autoDuckBGM == true
            )
            let range: Range<Double>?
            if let s = args["start"] as? Double, let e = args["end"] as? Double, e > s {
                range = s..<e
            } else {
                range = nil
            }
            let audioOnly = fmt == "m4a"
            let delivery: VideoDeliveryFormat = switch fmt {
            case "hevc": .hevc
            case "prores4444": .proRes4444
            case "gif": .gif
            default: .mp4
            }
            let burn = args["burnCaptions"] as? Bool ?? true
            let uhd = args["exportUHD"] as? Bool ?? false
            try await built.export(
                to: outURL,
                captions: (!audioOnly && burn) ? (document.captions ?? []) : [],
                captionStyle: document.effectiveCaptionStyle,
                overlays: document.overlays ?? [],
                audioOnly: audioOnly,
                range: range,
                format: delivery,
                exportUHD: uhd
            )
            return ["exported": true, "format": fmt, "outputPath": outURL.path]
        default:
            throw ProposalError.invalid("不支持的导出格式：\(fmt)")
        }
    }

    @MainActor
    private static func handleReadScript(_ args: [String: Any], document: ProjectDocument) throws -> [String: Any] {
        let positioned = Timeline.positioned(document.clips)
        let target: Clip
        if let raw = args["clipID"] as? String, !raw.isEmpty {
            target = try findClip(raw, in: positioned)
        } else if let primary = positioned.first(where: { $0.track == 1 }) ?? positioned.first {
            target = primary
        } else {
            throw ProposalError.invalid("当前时间线上没有片段。")
        }
        guard let transcript = (document.transcripts ?? []).first(where: { $0.source == target.url }) else {
            throw ProposalError.invalid("片段「\(target.name)」尚未转写，请先调用 transcribe_clip。")
        }
        let maxChars = args["maxCharacters"] as? Int ?? (document.effectiveCanvas.isPortrait ? 18 : 28)
        guard (1...1000).contains(maxChars) else { throw ProposalError.invalid("分句字数必须在 1 到 1000 之间。") }
        let sentences = transcript.groupedTimelineSentences(for: target, maxCharacters: maxChars)
        let token = try revision(document) + "-\(target.id)-\(maxChars)"
        return [
            "clipID": target.id.uuidString,
            "clipName": target.name,
            "scriptRevision": token,
            "maxCharacters": maxChars,
            "sentenceCount": sentences.count,
            "sentences": sentences.enumerated().map { idx, s in
                ["index": idx, "start": s.start, "end": s.end, "text": s.text]
            }
        ]
    }

    @MainActor
    private static func handleApplyScript(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        var requested = args["cutRanges"] as? [[String: Any]]
        if args["deleteSentenceIndices"] != nil {
            let script = try handleReadScript(args, document: document)
            guard requested == nil, let indices = args["deleteSentenceIndices"] as? [Int],
                  Set(indices).count == indices.count, args["clipID"] is String,
                  let token = args["scriptRevision"] as? String, token == script["scriptRevision"] as? String,
                  let sentences = script["sentences"] as? [[String: Any]],
                  indices.allSatisfy({ sentences.indices.contains($0) }) else {
                throw ProposalError.invalid("文稿已变化或句子索引无效，请重新 read_script。")
            }
            requested = indices.map { sentences[$0] }
        }
        guard let rawRanges = requested, !rawRanges.isEmpty else {
            throw ProposalError.invalid("请提供非空的 cutRanges 数组。")
        }
        let ranges: [CutRange] = try rawRanges.map { item in
            guard let s = item["start"] as? Double, let e = item["end"] as? Double, e > s else {
                throw ProposalError.invalid("cutRanges 中存在无效的 start/end。")
            }
            return CutRange(start: s, end: e)
        }
        let positioned = Timeline.positioned(document.clips)
        let target: Clip
        if let raw = args["clipID"] as? String, !raw.isEmpty {
            target = try findClip(raw, in: positioned)
        } else if let primary = positioned.first(where: { $0.track == 1 }) ?? positioned.first {
            target = primary
        } else {
            throw ProposalError.invalid("当前时间线上没有可剪辑片段。")
        }
        let locked = Set((document.trackStates ?? [:]).filter { $0.value.locked }.map(\.key))
        let rippleAll = args["rippleAllTracks"] as? Bool ?? false
        guard var next = TimelineEditing.cut(
            ranges, from: target, in: positioned,
            ripple: true, rippleAllTracks: rippleAll, lockedTracks: locked
        ) else {
            throw ProposalError.invalid("无法在目标片段上执行文稿删减（可能存在重叠或轨道已锁定）。")
        }
        if args["smoothAudio"] as? Bool ?? true {
            next = TimelineEditing.smoothAudio(next)
        }
        document.clips = next
        if let cues = document.captions {
            document.captions = TimelineEditing.rippleCaptions(cues, cutting: ranges)
        }
        let removedSeconds = ranges.reduce(0.0) { $0 + ($1.end - $1.start) }
        return [
            "applied": true,
            "cutCount": ranges.count,
            "removedSeconds": (removedSeconds * 100).rounded() / 100,
            "remainingClips": document.clips.count
        ]
    }

    private static func handleEditCaptions(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "").lowercased()
        switch action {
        case "add":
            guard let start = args["start"] as? Double, let end = args["end"] as? Double,
                  let text = args["text"] as? String else {
                throw ProposalError.invalid("添加字幕需要 start、end 与 text。")
            }
            let cue = Caption(start: start, end: end, text: text)
            guard cue.isValid else { throw ProposalError.invalid("字幕时间范围或文字无效。") }
            document.captions = ((document.captions ?? []) + [cue]).sorted { $0.start < $1.start }
            return ["addedID": cue.id.uuidString, "totalCount": document.captions?.count ?? 0]
        case "update":
            guard let raw = args["captionID"] as? String, let id = UUID(uuidString: raw),
                  var cues = document.captions,
                  let idx = cues.firstIndex(where: { $0.id == id }) else {
                throw ProposalError.invalid("未找到指定的 captionID。")
            }
            if let s = args["start"] as? Double { cues[idx].start = s }
            if let e = args["end"] as? Double { cues[idx].end = e }
            if let t = args["text"] as? String { cues[idx].text = t }
            guard cues[idx].isValid else { throw ProposalError.invalid("更新后的字幕无效。") }
            cues.sort { $0.start < $1.start }
            document.captions = cues
            return ["updatedID": raw, "totalCount": cues.count]
        case "delete":
            guard let raw = args["captionID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("删除字幕需要有效的 captionID。")
            }
            document.captions?.removeAll { $0.id == id }
            return ["deletedID": raw, "totalCount": document.captions?.count ?? 0]
        case "replace_all":
            guard let list = args["captions"] as? [[String: Any]] else {
                throw ProposalError.invalid("replace_all 需要提供 captions 数组。")
            }
            let cues = list.compactMap { item -> Caption? in
                guard let s = item["start"] as? Double, let e = item["end"] as? Double,
                      let t = item["text"] as? String else { return nil }
                let c = Caption(start: s, end: e, text: t)
                return c.isValid ? c : nil
            }.sorted { $0.start < $1.start }
            document.captions = cues
            return ["replaced": true, "totalCount": cues.count]
        case "clear":
            document.captions = nil
            return ["cleared": true, "totalCount": 0]
        case "set_style":
            var style = document.effectiveCaptionStyle
            if let raw = args["preset"] as? String, let p = CaptionStyle.Preset(rawValue: raw) { style.preset = p }
            if let raw = args["animation"] as? String, let a = CaptionStyle.Animation(rawValue: raw) { style.animation = a == .none ? nil : a }
            if let raw = args["textColor"] as? String, let c = CaptionStyle.TextColor(rawValue: raw) { style.textColor = c == .auto ? nil : c }
            if let scale = args["fontScale"] as? Double, (0.6...2.2).contains(scale) { style.fontScale = scale }
            if let raw = args["position"] as? String, let pos = CaptionStyle.VerticalPosition(rawValue: raw) { style.position = pos }
            document.captionStyle = style == .standard ? nil : style
            return ["styleUpdated": true, "preset": style.preset.rawValue]
        default:
            throw ProposalError.invalid("不支持的 edit_captions action：\(action)")
        }
    }

    private static func handleRetargetAudio(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        guard let raw = args["clipID"] as? String,
              let targetDuration = args["targetDuration"] as? Double, targetDuration >= 0.2 else {
            throw ProposalError.invalid("retarget_audio 需要有效的 clipID 与 targetDuration (>=0.2s)。")
        }
        var placed = Timeline.positioned(document.clips)
        let target = try findClip(raw, in: placed)
        guard let idx = placed.firstIndex(where: { $0.id == target.id }) else {
            throw ProposalError.invalid("未找到目标音频片段。")
        }
        let fadeOut = min(3.0, max(0.05, args["fadeOutSeconds"] as? Double ?? 1.2))
        let startPos = target.position ?? 0
        let rate = target.effectiveSpeed
        let availableTimelineLen = (target.duration - target.start) / rate

        if targetDuration <= availableTimelineLen {
            placed[idx].end = min(target.duration, target.start + targetDuration * rate)
            placed[idx].fadeOut = min(fadeOut, placed[idx].length * 0.4)
            document.clips = placed
            return ["mode": "trimmed", "finalDuration": placed[idx].length, "clipCount": 1]
        }

        // Loop the audio clip seamlessly to cover targetDuration, applying fade-out on the final segment
        var remaining = targetDuration
        var cursor = startPos
        var generated: [Clip] = []
        let unitSrcLen = max(0.5, target.end - target.start)
        let unitTimelineLen = unitSrcLen / rate
        placed.remove(at: idx)
        var loopIndex = 0
        while remaining > 0.05 && loopIndex < 24 {
            var seg = target
            seg.id = loopIndex == 0 ? target.id : UUID()
            seg.position = cursor
            if remaining >= unitTimelineLen {
                seg.end = min(target.duration, target.start + unitSrcLen)
                seg.fadeIn = loopIndex == 0 ? target.fadeIn : 0.04
                seg.fadeOut = 0.04
            } else {
                seg.end = min(target.duration, target.start + remaining * rate)
                seg.fadeIn = loopIndex == 0 ? target.fadeIn : 0.04
                seg.fadeOut = min(fadeOut, max(0.05, seg.length * 0.4))
            }
            if seg.isValid {
                generated.append(seg)
                cursor += seg.length
                remaining -= seg.length
            } else {
                break
            }
            loopIndex += 1
        }
        placed.append(contentsOf: generated)
        document.clips = placed
        return ["mode": "looped", "segmentCount": generated.count, "finalDuration": (cursor - startPos)]
    }

    private static func handleSplitItem(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        guard let time = args["time"] as? Double, time >= 0 else {
            throw ProposalError.invalid("split_item 需要提供有效的 time（秒）。")
        }
        let placed = Timeline.positioned(document.clips)
        let fps = document.effectiveCanvas.fps
        let locked = Set((document.trackStates ?? [:]).filter { $0.value.locked }.map(\.key))
        if let raw = args["clipID"] as? String, !raw.isEmpty {
            let clip = try findClip(raw, in: placed)
            let linked = args["linked"] as? Bool ?? true
            guard let res = TimelineEditing.splitLinked(placed, id: clip.id, at: time, fps: fps, linked: linked, lockedTracks: locked) else {
                throw ProposalError.invalid("无法在 \(String(format: "%.2fs", time)) 处分割该片段。")
            }
            document.clips = res.clips
            return ["split": true, "newRightClipIDs": res.rightIDs.map(\.uuidString)]
        } else {
            guard let res = TimelineEditing.splitAll(placed, at: time, fps: fps, lockedTracks: locked) else {
                throw ProposalError.invalid("在 \(String(format: "%.2fs", time)) 处没有可分割的未锁定片段。")
            }
            document.clips = res.clips
            return ["split": true, "newRightClipIDs": res.rightIDs.map(\.uuidString)]
        }
    }

    private static func handleEditTrack(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        guard let lane = args["lane"] as? Int, lane != 0, (-32...32).contains(lane) else {
            throw ProposalError.invalid("lane 需为 -32 到 32 之间的非零整数（如 1=V1, -1=A1）。")
        }
        let action = (args["action"] as? String ?? "").lowercased()
        switch action {
        case "add":
            document.timelineLanes = (document.timelineLanes ?? []).union([lane])
            if let name = args["name"] as? String, !name.isEmpty {
                var names = document.trackNames ?? [:]
                names[lane] = name
                document.trackNames = names
            }
            return ["lane": lane, "action": "add"]
        case "rename":
            let name = (args["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            var names = document.trackNames ?? [:]
            names[lane] = name.isEmpty ? nil : name
            document.trackNames = names.isEmpty ? nil : names
            return ["lane": lane, "name": name]
        case "set_state":
            var states = document.trackStates ?? [:]
            var cur = states[lane] ?? TimelineTrackState()
            if let m = args["muted"] as? Bool { cur.muted = m }
            if let h = args["hidden"] as? Bool { cur.hidden = h }
            if let l = args["locked"] as? Bool { cur.locked = l }
            states[lane] = cur == TimelineTrackState() ? nil : cur
            document.trackStates = states.isEmpty ? nil : states
            return ["lane": lane, "muted": cur.muted, "hidden": cur.hidden, "locked": cur.locked]
        case "compact":
            let locked = Set((document.trackStates ?? [:]).filter { $0.value.locked }.map(\.key))
            document.clips = TimelineEditing.compactTrack(lane, in: Timeline.positioned(document.clips), lockedTracks: locked)
            return ["lane": lane, "compacted": true]
        case "remove":
            guard document.trackStates?[lane]?.locked != true else {
                throw ProposalError.invalid("目标轨道已锁定，请先解锁。")
            }
            document.clips = Timeline.positioned(document.clips).filter { $0.track != lane }
            if abs(lane) > 1 {
                document.timelineLanes?.remove(lane)
                document.trackNames?.removeValue(forKey: lane)
                document.trackStates?.removeValue(forKey: lane)
            }
            return ["lane": lane, "removed": true]
        default:
            throw ProposalError.invalid("不支持的 edit_track action：\(action)")
        }
    }

    private static func handleEditClipLinks(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "").lowercased()
        var placed = Timeline.positioned(document.clips)
        switch action {
        case "link":
            let ids = Set((args["clipIDs"] as? [String] ?? []).compactMap(UUID.init(uuidString:)))
            guard ids.count >= 2 else { throw ProposalError.invalid("link 至少需要 2 个有效的 clipIDs。") }
            let groupID = UUID()
            for i in placed.indices where ids.contains(placed[i].id) {
                placed[i].linkGroupID = groupID
            }
            document.clips = placed
            return ["linked": true, "linkGroupID": groupID.uuidString, "count": ids.count]
        case "unlink":
            var ids = Set((args["clipIDs"] as? [String] ?? []).compactMap(UUID.init(uuidString:)))
            if let single = args["clipID"] as? String, let u = UUID(uuidString: single) { ids.insert(u) }
            guard !ids.isEmpty else { throw ProposalError.invalid("unlink 需要提供 clipID 或 clipIDs。") }
            let groups = Set(placed.filter { ids.contains($0.id) }.compactMap(\.linkGroupID))
            for i in placed.indices where ids.contains(placed[i].id) || (placed[i].linkGroupID.map { groups.contains($0) } == true) {
                placed[i].linkGroupID = nil
            }
            document.clips = placed
            return ["unlinked": true]
        case "detach_audio":
            guard let raw = args["clipID"] as? String else { throw ProposalError.invalid("detach_audio 需要 clipID。") }
            let clip = try findClip(raw, in: placed)
            guard let idx = placed.firstIndex(where: { $0.id == clip.id }) else {
                throw ProposalError.invalid("未找到目标片段。")
            }
            let audioLane = min(-1, max(-32, args["audioLane"] as? Int ?? -1))
            guard let pair = placed[idx].detachedAudioPair(audioLane: audioLane) else {
                throw ProposalError.invalid("该片段不包含可分离的音频轨道。")
            }
            placed[idx] = pair.video
            placed.append(pair.audio)
            document.clips = placed
            return ["detached": true, "videoClipID": pair.video.id.uuidString, "audioClipID": pair.audio.id.uuidString, "audioLane": audioLane]
        default:
            throw ProposalError.invalid("不支持的 edit_clip_links action：\(action)")
        }
    }

    private static func handleManageMarkers(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "").lowercased()
        switch action {
        case "add":
            guard let time = args["time"] as? Double, time >= 0 else {
                throw ProposalError.invalid("添加标记需要有效的 time（秒）。")
            }
            let title = (args["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let marker = TimelineMarker(time: time, title: (title?.isEmpty == false) ? title! : "标记")
            guard marker.isValid else { throw ProposalError.invalid("标记参数无效。") }
            document.markers = ((document.markers ?? []) + [marker]).sorted { $0.time < $1.time }
            return ["addedID": marker.id.uuidString, "count": document.markers?.count ?? 0]
        case "delete":
            guard let raw = args["markerID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("删除标记需要有效的 markerID。")
            }
            document.markers?.removeAll { $0.id == id }
            return ["deletedID": raw, "count": document.markers?.count ?? 0]
        case "clear":
            document.markers = nil
            return ["cleared": true]
        default:
            throw ProposalError.invalid("不支持的 manage_markers action：\(action)")
        }
    }

    private static func handleReadProject(_ doc: ProjectDocument) -> [String: Any] {
        let canvas = doc.effectiveCanvas
        return [
            "activeSequenceID": doc.currentSequenceID.uuidString,
            "activeSequenceName": doc.currentSequenceName,
            "canvas": ["width": canvas.width, "height": canvas.height, "fps": canvas.fps, "aspect": canvas.shortAspectLabel],
            "autoDuckBGM": doc.autoDuckBGM == true,
            "clipCount": doc.clips.count,
            "mediaPoolCount": (doc.media ?? doc.clips).count,
            "captionCount": doc.captions?.count ?? 0,
            "markerCount": doc.markers?.count ?? 0,
            "overlayCount": doc.overlays?.count ?? 0,
            "snapshotCount": doc.snapshots?.count ?? 0,
            "writingDocCount": doc.writingDocs?.count ?? 0,
            "designStyle": doc.designStyle?.name ?? "",
            "sequences": doc.sequenceSummaries.map { [
                "id": $0.id.uuidString, "name": $0.name,
                "width": $0.canvas.width, "height": $0.canvas.height, "fps": $0.canvas.fps,
                "clipCount": $0.clipCount, "isActive": $0.isActive
            ] },
            "mediaBins": (doc.mediaBins ?? []).map { ["id": $0.id.uuidString, "name": $0.name, "itemCount": $0.items.count] },
            "trackNames": Dictionary(uniqueKeysWithValues: (doc.trackNames ?? [:]).map { ("\($0.key)", $0.value) })
        ]
    }

    private static func handleEditProject(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        if args["width"] != nil || args["height"] != nil || args["fps"] != nil {
            let cur = document.effectiveCanvas
            let next = CanvasSettings(
                width: args["width"] as? Int ?? cur.width,
                height: args["height"] as? Int ?? cur.height,
                fps: args["fps"] as? Int ?? cur.fps
            )
            guard next.isValid else { throw ProposalError.invalid("无效的画幅参数（宽高需为 240-3840 偶数，fps 为 24/25/30/60）。") }
            document.canvas = next == .landscape1080p ? nil : next
        }
        if let duck = args["autoDuckBGM"] as? Bool {
            document.autoDuckBGM = duck ? true : nil
        }
        if let seqName = args["sequenceName"] as? String, !seqName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            document.renameActiveSequence(to: seqName)
        }
        return handleReadProject(document)
    }

    private static func handleBrowseAssets(_ args: [String: Any], document: ProjectDocument) -> [String: Any] {
        let kind = (args["kind"] as? String ?? "all").lowercased()
        let q = (args["query"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let pool = document.media ?? document.clips
        let usage = Dictionary(grouping: document.clips, by: { $0.url.standardizedFileURL }).mapValues(\.count)

        let filtered = pool.filter { clip in
            let assetKind: String = if clip.originalURL != nil { "image" }
                else if clip.audioOnly == true || clip.track < 0 { "audio" }
                else { "video" }
            if kind != "all" && assetKind != kind { return false }
            if !q.isEmpty && !clip.name.localizedCaseInsensitiveContains(q) && !clip.url.lastPathComponent.localizedCaseInsensitiveContains(q) {
                return false
            }
            return true
        }
        return [
            "count": filtered.count,
            "assets": filtered.map { clip -> [String: Any] in
                let assetKind = clip.originalURL != nil ? "image" : ((clip.audioOnly == true || clip.track < 0) ? "audio" : "video")
                return [
                    "id": clip.id.uuidString,
                    "name": clip.name,
                    "kind": assetKind,
                    "duration": (clip.duration * 100).rounded() / 100,
                    "path": clip.url.path,
                    "hasAudio": clip.hasAudio != false,
                    "timelineUsageCount": usage[clip.url.standardizedFileURL] ?? 0
                ]
            }
        ]
    }

    private static func handleInspectAsset(_ args: [String: Any], document: ProjectDocument) async throws -> [String: Any] {
        let pool = document.media ?? document.clips
        let targetURL: URL
        var matchedClip: Clip?
        if let rawID = args["assetID"] as? String, !rawID.isEmpty {
            matchedClip = try findClip(rawID, in: pool)
            targetURL = matchedClip!.url
        } else if let rawPath = args["path"] as? String, !rawPath.isEmpty {
            targetURL = URL(fileURLWithPath: rawPath).standardizedFileURL
            matchedClip = pool.first { $0.url.standardizedFileURL == targetURL }
        } else {
            throw ProposalError.invalid("inspect_asset 需要提供 assetID 或 path。")
        }

        let fm = FileManager.default
        let exists = fm.fileExists(atPath: targetURL.path)
        let fileSize = (try? targetURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        var info: [String: Any] = [
            "path": targetURL.path,
            "name": matchedClip?.name ?? targetURL.lastPathComponent,
            "exists": exists,
            "fileSizeBytes": fileSize
        ]
        if let matchedClip { info["assetID"] = matchedClip.id.uuidString }
        if exists {
            let asset = AVURLAsset(url: targetURL)
            if let dur = try? await asset.load(.duration), dur.seconds.isFinite {
                info["duration"] = (dur.seconds * 100).rounded() / 100
            }
            if let vTrack = try? await asset.loadTracks(withMediaType: .video).first {
                let sz = (try? await vTrack.load(.naturalSize)) ?? .zero
                let tx = (try? await vTrack.load(.preferredTransform)) ?? .identity
                let oriented = CGRect(origin: .zero, size: sz).applying(tx).standardized.size
                let fps = (try? await vTrack.load(.nominalFrameRate)) ?? 0
                info["videoWidth"] = Int(oriented.width.rounded())
                info["videoHeight"] = Int(oriented.height.rounded())
                info["fps"] = (Double(fps) * 100).rounded() / 100
            }
            let audioTracks = (try? await asset.loadTracks(withMediaType: .audio)) ?? []
            info["audioTrackCount"] = audioTracks.count
        }
        return info
    }

    private static func handleManageMediaPool(_ args: [String: Any], document: inout ProjectDocument) throws -> [String: Any] {
        let action = (args["action"] as? String ?? "").lowercased()
        switch action {
        case "create_bin":
            let name = (args["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { throw ProposalError.invalid("创建素材文件夹需要提供 name。") }
            let bin = MediaBin(name: name, items: [])
            document.mediaBins = (document.mediaBins ?? []) + [bin]
            return ["created": true, "binID": bin.id.uuidString, "name": bin.name]
        case "delete_bin":
            guard let raw = args["binID"] as? String, let id = UUID(uuidString: raw) else {
                throw ProposalError.invalid("删除素材文件夹需要有效的 binID。")
            }
            document.mediaBins?.removeAll { $0.id == id }
            return ["deleted": true, "binID": raw]
        case "move_to_bin":
            guard let rawAsset = args["assetID"] as? String, let assetID = UUID(uuidString: rawAsset) else {
                throw ProposalError.invalid("move_to_bin 需要有效的 assetID。")
            }
            let targetBinID = (args["binID"] as? String).flatMap(UUID.init(uuidString:))
            var bins = document.mediaBins ?? []
            for i in bins.indices {
                bins[i].items.remove(assetID)
                if bins[i].id == targetBinID { bins[i].items.insert(assetID) }
            }
            document.mediaBins = bins
            return ["moved": true, "assetID": rawAsset, "binID": targetBinID?.uuidString ?? ""]
        case "rename_asset":
            guard let rawAsset = args["assetID"] as? String, let assetID = UUID(uuidString: rawAsset),
                  let name = args["name"] as? String, !name.isEmpty else {
                throw ProposalError.invalid("rename_asset 需要 assetID 与 name。")
            }
            var pool = document.media ?? document.clips
            guard let idx = pool.firstIndex(where: { $0.id == assetID }) else {
                throw ProposalError.invalid("未找到指定素材。")
            }
            pool[idx].title = name
            document.media = pool
            return ["renamed": true, "assetID": rawAsset, "name": name]
        case "remove_asset":
            guard let rawAsset = args["assetID"] as? String, let assetID = UUID(uuidString: rawAsset) else {
                throw ProposalError.invalid("remove_asset 需要有效的 assetID。")
            }
            let pool = document.media ?? document.clips
            guard let removed = pool.first(where: { $0.id == assetID }) else {
                throw ProposalError.invalid("未找到指定素材。")
            }
            document.media = pool.filter { $0.id != assetID }
            for i in (document.mediaBins ?? []).indices { document.mediaBins?[i].items.remove(assetID) }
            if args["alsoRemoveFromTimeline"] as? Bool == true {
                let targetURL = removed.url.standardizedFileURL
                document.clips = Timeline.positioned(document.clips).filter { $0.url.standardizedFileURL != targetURL }
            }
            return ["removed": true, "assetID": rawAsset]
        default:
            throw ProposalError.invalid("不支持的 manage_media_pool action：\(action)")
        }
    }

    @MainActor
    private static func handleImportURL(
        _ args: [String: Any],
        saveDocument: ((inout ProjectDocument) throws -> Void) throws -> Void
    ) async throws -> [String: Any] {
        guard let raw = args["url"] as? String, let url = LinkedMediaDownload.url(from: raw) else {
            throw ProposalError.invalid("请提供有效的 HTTPS 媒体链接。")
        }
        let append = args["appendToTimeline"] as? Bool ?? false
        let destDir = try StoragePaths.root().appendingPathComponent("Linked Media", isDirectory: true)
        try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)

        // Prefer local yt-dlp if installed (for YouTube/Bilibili/social links), fallback to direct HTTPS download
        let downloadedURL: URL
        var isImage = false
        if let ytdlp = findYTDLP(), !isDirectMediaExtension(url.pathExtension) {
            let jobDir = destDir.appendingPathComponent("yt-\(UUID().uuidString.prefix(8))", isDirectory: true)
            try FileManager.default.createDirectory(at: jobDir, withIntermediateDirectories: true)
            let outTemplate = jobDir.appendingPathComponent("%(title).80s.%(ext)s").path
            let fetched = try await runYTDLP(executable: ytdlp, url: url.absoluteString, outputTemplate: outTemplate, in: jobDir)
            downloadedURL = fetched
        } else {
            let file = try await LinkedMediaDownload.download(from: url, into: destDir)
            downloadedURL = file.url
            isImage = file.type.conforms(to: .image)
        }

        let clip = isImage ? try await StillImage.makeClip(from: downloadedURL) : try await Timeline.inspect(downloadedURL)
        var placedID: String?
        try saveDocument { doc in
            doc.media = (doc.media ?? doc.clips) + [clip]
            if append {
                let locked = Set((doc.trackStates ?? [:]).filter { $0.value.locked }.keys)
                guard !locked.contains(clip.track) else { throw EditError.lockedTrack }
                let parts = TimelineEditing.appendSources([clip], to: doc.clips, locked: locked)
                placedID = parts.first?.id.uuidString
                doc.clips.append(contentsOf: parts)
            }
        }
        var res: [String: Any] = [
            "imported": true,
            "assetID": clip.id.uuidString,
            "name": clip.name,
            "path": clip.url.path,
            "duration": clip.duration,
            "appendedToTimeline": append
        ]
        if let placedID { res["timelineClipID"] = placedID }
        return res
    }

    private static func findYTDLP() -> URL? {
        let fm = FileManager.default
        let candidates = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/Applications/ChatCut.app/Contents/Resources/yt-dlp/yt-dlp"
        ]
        if let found = candidates.first(where: { fm.isExecutableFile(atPath: $0) }) {
            return URL(fileURLWithPath: found)
        }
        for dir in (ProcessInfo.processInfo.environment["PATH"] ?? "").split(separator: ":") {
            let p = "\(dir)/yt-dlp"
            if fm.isExecutableFile(atPath: p) { return URL(fileURLWithPath: p) }
        }
        return nil
    }

    private static func isDirectMediaExtension(_ ext: String) -> Bool {
        ["mp4", "mov", "m4v", "mp3", "m4a", "wav", "aac", "png", "jpg", "jpeg", "webp"].contains(ext.lowercased())
    }

    private static func runYTDLP(executable: URL, url: String, outputTemplate: String, in directory: URL) async throws -> URL {
        try await Task.detached(priority: .userInitiated) {
            let proc = Process()
            proc.executableURL = executable
            proc.arguments = ["--no-playlist", "-f", "mp4/best[ext=mp4]/best", "-o", outputTemplate, url]
            let errPipe = Pipe()
            proc.standardOutput = FileHandle.nullDevice
            proc.standardError = errPipe
            try proc.run()
            proc.waitUntilExit()
            guard proc.terminationStatus == 0 else {
                let err = String(decoding: errPipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                throw ProposalError.invalid("yt-dlp 下载失败：\(err.prefix(200))")
            }
            let files = (try? FileManager.default.contentsOfDirectory(
                at: directory, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
            )) ?? []
            guard let first = files.first else {
                throw ProposalError.invalid("yt-dlp 未生成可读取的媒体文件。")
            }
            return first
        }.value
    }

    @MainActor
    private static func handleDetectPeople(_ args: [String: Any], document: ProjectDocument) async throws -> [MCPContentBlock] {
        guard let raw = args["clipID"] as? String else { throw ProposalError.invalid("detect_people 需要 clipID。") }
        let clip = try findClip(raw, in: Timeline.positioned(document.clips))
        let interval = args["sampleInterval"] as? Double ?? 1.0
        let maxFrames = args["maxFrames"] as? Int ?? 24
        let result = try await MediaAnalysis.detectPeople(in: clip, sampleInterval: interval, maxFrames: maxFrames)
        let summary = try MCPToolCatalog.encodeJSON([
            "clipID": result.clipID.uuidString,
            "clipName": result.clipName,
            "sampledFrames": result.sampledFrames,
            "peopleCount": result.people.count,
            "contactSheetPath": result.contactSheetURL?.path ?? "",
            "people": result.people.map { p in [
                "personID": p.personID,
                "label": p.label,
                "appearanceCount": p.appearanceCount,
                "firstSeenTimeline": p.firstSeenTimeline,
                "lastSeenTimeline": p.lastSeenTimeline,
                "sampleTimestamps": p.sampleTimestamps,
                "representativeBox": [
                    "x": p.representativeBox.x, "y": p.representativeBox.y,
                    "width": p.representativeBox.width, "height": p.representativeBox.height
                ]
            ] }
        ])
        if let png = result.contactSheetPNG {
            return [.imagePNG(png), .text(summary)]
        }
        return [.text(summary)]
    }

    @MainActor
    private static func handleSelectMatteObject(
        _ args: [String: Any],
        document: ProjectDocument,
        saveDocument: ((inout ProjectDocument) throws -> Void) throws -> Void
    ) async throws -> [MCPContentBlock] {
        guard let raw = args["clipID"] as? String else { throw ProposalError.invalid("select_matte_object 需要 clipID。") }
        let clip = try findClip(raw, in: Timeline.positioned(document.clips))
        let time = args["time"] as? Double
        let result = try await MediaAnalysis.selectMatteObject(in: clip, at: time)
        var applied = false
        if args["applyCutout"] as? Bool == true {
            try saveDocument { doc in
                if let idx = doc.clips.firstIndex(where: { $0.id == clip.id }) {
                    doc.clips[idx].keying = KeyingSettings(mode: .portraitCutout)
                    applied = true
                }
            }
        }
        let summary = try MCPToolCatalog.encodeJSON([
            "clipID": result.clipID.uuidString,
            "clipName": result.clipName,
            "timelineTime": result.timelineTime,
            "sourceTime": result.sourceTime,
            "foregroundCoverage": result.foregroundCoverage,
            "boundingBox": [
                "x": result.boundingBox.x, "y": result.boundingBox.y,
                "width": result.boundingBox.width, "height": result.boundingBox.height
            ],
            "previewPath": result.previewURL.path,
            "recommendedKeyingMode": result.recommendedKeyingMode,
            "appliedPortraitCutout": applied
        ])
        return [.imagePNG(result.previewPNG), .text(summary)]
    }

    private static func findClip(_ raw: String, in clips: [Clip]) throws -> Clip {
        if let uuid = UUID(uuidString: raw), let exact = clips.first(where: { $0.id == uuid }) {
            return exact
        }
        let matches = clips.filter { $0.id.uuidString.lowercased().hasPrefix(raw.lowercased()) }
        if matches.count == 1, let match = matches.first { return match }
        throw ProposalError.invalid("找不到指定的片段 ID：\(raw)")
    }
}
