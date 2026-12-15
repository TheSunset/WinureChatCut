import Foundation

/// Loads bundled local creative catalogs (ColorPresets, LUTs, Effects, Transitions, Fonts)
/// from either the main app bundle or the companion `Contents/Helpers/winurechatcut-mcp` helper.
enum LocalResourceCatalog {
    struct CatalogItem: Codable, Hashable {
        var id: String
        var name: String
        var category: String
        var kind: String
        var description: String
        var path: String?
    }

    struct FontCatalogEntry: Codable, Hashable {
        var family: String
        var source: String
        var subsets: [String]
    }

    struct FilmColorPreset: Identifiable, Codable, Hashable {
        var id: String
        var name: String
        var subtitle: String
        var exposure: Double
        var contrast: Double
        var saturation: Double
        var temperature: Double
        var filmGrain: Double
        var vignette: Double
        var colorFilter: ColorFilterPreset
        var swatchStartHex: String
        var swatchEndHex: String
        var sourcePath: String
    }

    private static func resourcesRoot() -> URL? {
        let fm = FileManager.default
        var candidates: [URL] = []
        if let res = Bundle.main.resourceURL {
            candidates.append(res)
        }
        // When invoked from Contents/Helpers/winurechatcut-mcp, sibling Resources is at ../Resources
        let execDir = Bundle.main.bundleURL
        candidates.append(execDir.deletingLastPathComponent().appendingPathComponent("Resources", isDirectory: true))
        candidates.append(execDir.appendingPathComponent("Contents/Resources", isDirectory: true))
        // Development tree fallback
        let cwd = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
        candidates.append(cwd.appendingPathComponent("Resources", isDirectory: true))

        for dir in candidates {
            if fm.fileExists(atPath: dir.appendingPathComponent("LUTs").path) ||
               fm.fileExists(atPath: dir.appendingPathComponent("Effects").path) {
                return dir
            }
        }
        return Bundle.main.resourceURL
    }

    static func filmColorPresets() -> [FilmColorPreset] {
        guard let root = resourcesRoot() else { return [] }
        let dir = root.appendingPathComponent("ColorPresets", isDirectory: true)
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
        ) else { return [] }

        return files
            .filter { $0.pathExtension.lowercased() == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .compactMap { url -> FilmColorPreset? in
                guard let data = try? Data(contentsOf: url),
                      let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
                    return nil
                }
                let stem = url.deletingPathExtension().lastPathComponent
                let name = (obj["name"] as? String) ?? stem
                let color = obj["color"] as? [String: Any] ?? [:]
                let rawExp = color["exposure"] as? Double ?? 0.0
                let rawCon = color["contrast"] as? Double ?? 1.0
                let rawSat = color["saturation"] as? Double ?? 1.0
                let rawTemp = color["temperature"] as? Double ?? 6500.0
                let richness = color["richness"] as? Double ?? 0.0

                // Approximate average HSL saturation attenuation from the preset JSON
                let hslSatKeys = [
                    "hslSaturationRed", "hslSaturationOrange", "hslSaturationYellow",
                    "hslSaturationGreen", "hslSaturationAqua", "hslSaturationBlue",
                    "hslSaturationPurple", "hslSaturationMagenta"
                ]
                let hslVals = hslSatKeys.compactMap { color[$0] as? Double }
                let avgHslDelta = hslVals.isEmpty ? 0.0 : (hslVals.reduce(0, +) / Double(hslVals.count)) / 100.0
                let effectiveSat = max(0.0, min(1.8, rawSat * max(0.2, 1.0 + avgHslDelta * 0.55)))

                let lower = stem.lowercased()
                let subtitle: String
                let grain: Double
                let vignette: Double
                let filter: ColorFilterPreset
                let startHex: String
                let endHex: String
                let adjustedTemp: Double
                let adjustedContrast: Double

                if lower == "tx3200" || rawSat <= 0.05 {
                    subtitle = "高感黑白胶片 · 强颗粒高对比"
                    grain = 0.45
                    vignette = 0.22
                    filter = .noirMono
                    startHex = "#1E2024"
                    endHex = "#8E939B"
                    adjustedTemp = 0.0
                    adjustedContrast = max(1.18, rawCon)
                } else if lower == "70s" {
                    subtitle = "70 年代复古暖调 · 怀旧胶片"
                    grain = 0.28
                    vignette = 0.16
                    filter = .film70s
                    startHex = "#C97A3E"
                    endHex = "#5A3826"
                    adjustedTemp = 0.14
                    adjustedContrast = max(1.04, rawCon + richness * 0.06)
                } else if lower == "ag200" {
                    subtitle = "Agfa 200 彩色负片 · 低饱和通透"
                    grain = 0.22
                    vignette = 0.12
                    filter = .warmVintage
                    startHex = "#3E7B7D"
                    endHex = "#C28F5E"
                    adjustedTemp = 0.06
                    adjustedContrast = max(1.06, rawCon)
                } else {
                    subtitle = String(format: "胶片预设 · %.0fK / 饱和度 %.2f", rawTemp, effectiveSat)
                    grain = 0.20
                    vignette = 0.10
                    filter = .none
                    startHex = "#D97706"
                    endHex = "#334155"
                    adjustedTemp = max(-1, min(1, (rawTemp - 6500.0) / 3500.0))
                    adjustedContrast = rawCon
                }

                return FilmColorPreset(
                    id: "color-preset:\(lower)",
                    name: name,
                    subtitle: subtitle,
                    exposure: rawExp,
                    contrast: adjustedContrast,
                    saturation: effectiveSat,
                    temperature: adjustedTemp,
                    filmGrain: grain,
                    vignette: vignette,
                    colorFilter: filter,
                    swatchStartHex: startHex,
                    swatchEndHex: endHex,
                    sourcePath: url.path
                )
            }
    }

    static func colorPresets() -> [CatalogItem] {
        filmColorPresets().map { preset in
            CatalogItem(
                id: preset.id,
                name: preset.name,
                category: "color_preset",
                kind: "color_preset",
                description: preset.subtitle,
                path: preset.sourcePath
            )
        }
    }

    static func luts() -> [CatalogItem] {
        guard let root = resourcesRoot() else { return [] }
        let dir = root.appendingPathComponent("LUTs", isDirectory: true)
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
        ) else { return [] }

        return files
            .filter { $0.pathExtension.lowercased() == "cube" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .map { url in
                let stem = url.deletingPathExtension().lastPathComponent
                return CatalogItem(
                    id: "lut:\(stem)",
                    name: stem,
                    category: "lut",
                    kind: "lut",
                    description: "3D .cube color lookup table",
                    path: url.path
                )
            }
    }

    static func effects(kind: String? = nil) -> [CatalogItem] {
        guard let root = resourcesRoot() else { return [] }
        let dir = root.appendingPathComponent("Effects", isDirectory: true)
        let specs: [(file: String, key: String, kind: String)] = [
            ("builtin-pixel-effects.json", "pixelEffects", "video_effect"),
            ("builtin-pixel-transitions.json", "pixelTransitions", "video_transition"),
            ("builtin-audio-effects.json", "audioEffects", "audio_effect"),
            ("builtin-audio-transitions.json", "audioTransitions", "audio_transition")
        ]
        var items: [CatalogItem] = []
        for spec in specs {
            if let kind, !kind.isEmpty, kind != "all", kind != spec.kind, kind != "effects" {
                continue
            }
            let fileURL = dir.appendingPathComponent(spec.file)
            guard let data = try? Data(contentsOf: fileURL),
                  let rootObj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let arr = rootObj[spec.key] as? [[String: Any]] else { continue }
            for entry in arr {
                guard let id = entry["id"] as? String,
                      let name = (entry["name"] as? String) ?? (entry["displayName"] as? String) else { continue }
                let category = (entry["category"] as? String) ?? spec.kind
                let desc = (entry["description"] as? String) ?? ""
                items.append(CatalogItem(
                    id: id,
                    name: name,
                    category: category,
                    kind: spec.kind,
                    description: desc,
                    path: fileURL.path
                ))
            }
        }
        return items
    }

    static func bundledGoogleFonts() -> [FontCatalogEntry] {
        guard let root = resourcesRoot() else { return [] }
        let dir = root.appendingPathComponent("Fonts/google", isDirectory: true)
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
        ) else { return [] }

        var entries: [FontCatalogEntry] = []
        var seen = Set<String>()
        for url in files where url.pathExtension.lowercased() == "json" {
            guard let data = try? Data(contentsOf: url),
                  let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let family = obj["fontFamily"] as? String, !family.isEmpty else { continue }
            let key = family.lowercased()
            guard !seen.contains(key) else { continue }
            seen.insert(key)
            let subsets = obj["subsets"] as? [String] ?? []
            entries.append(FontCatalogEntry(family: family, source: "bundled_google_catalog", subsets: subsets))
        }
        return entries.sorted { $0.family.localizedCaseInsensitiveCompare($1.family) == .orderedAscending }
    }

    static func searchFonts(query: String = "") -> (system: [String], catalog: [FontCatalogEntry]) {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let system = MediaAnalysis.searchSystemFonts(query: q)
        let allCatalog = bundledGoogleFonts()
        let filteredCatalog: [FontCatalogEntry]
        if q.isEmpty {
            filteredCatalog = allCatalog
        } else {
            filteredCatalog = allCatalog.filter { $0.family.localizedCaseInsensitiveContains(q) }
        }
        return (system, filteredCatalog)
    }

    static func browse(category: String = "all", query: String = "", limit: Int = 50) -> [String: Any] {
        let cat = category.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let maxItems = max(1, min(200, limit))

        var pool: [CatalogItem] = []
        switch cat {
        case "lut", "luts":
            pool = luts()
        case "color", "color_preset", "color_presets":
            pool = colorPresets()
        case "video_effect", "video_effects", "pixel_effects":
            pool = effects(kind: "video_effect")
        case "video_transition", "video_transitions", "transitions":
            pool = effects(kind: "video_transition") + effects(kind: "audio_transition")
        case "audio_effect", "audio_effects":
            pool = effects(kind: "audio_effect")
        case "audio_transition", "audio_transitions":
            pool = effects(kind: "audio_transition")
        case "effects":
            pool = effects(kind: nil)
        case "fonts":
            let found = searchFonts(query: q)
            return [
                "category": "fonts",
                "query": q,
                "systemFontCount": found.system.count,
                "catalogFontCount": found.catalog.count,
                "systemFonts": Array(found.system.prefix(maxItems)),
                "catalogFonts": found.catalog.prefix(maxItems).map {
                    ["family": $0.family, "source": $0.source, "subsets": $0.subsets]
                }
            ]
        default:
            pool = luts() + colorPresets() + effects(kind: nil)
        }

        if !q.isEmpty {
            pool = pool.filter {
                $0.name.localizedCaseInsensitiveContains(q) ||
                $0.description.localizedCaseInsensitiveContains(q) ||
                $0.category.localizedCaseInsensitiveContains(q) ||
                $0.id.localizedCaseInsensitiveContains(q)
            }
        }

        let sliced = Array(pool.prefix(maxItems))
        return [
            "category": cat.isEmpty ? "all" : cat,
            "query": q,
            "totalMatches": pool.count,
            "returnedCount": sliced.count,
            "items": sliced.map { item -> [String: Any] in
                var dict: [String: Any] = [
                    "id": item.id,
                    "name": item.name,
                    "category": item.category,
                    "kind": item.kind,
                    "description": item.description
                ]
                if let path = item.path { dict["path"] = path }
                return dict
            }
        ]
    }
}
