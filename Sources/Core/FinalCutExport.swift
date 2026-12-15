import AVFoundation
import Foundation

@MainActor
enum FinalCutExport {
    private struct Source {
        let id: String
        let video: Bool
        let audio: Bool
        let resource: String
    }

    static func render(_ input: [Clip], canvas: CanvasSettings = .landscape1080p,
                       markers: [TimelineMarker] = []) async throws -> String {
        guard !input.isEmpty, input.allSatisfy(\.isValid) else { throw EditError.cannotExport }
        let resolvedCanvas = canvas.isValid ? canvas : .landscape1080p
        let fps = resolvedCanvas.fps
        let clips = Timeline.positioned(input)
        var resources: [URL: Source] = [:]
        var assetXML: [String] = []
        var elements: [String] = []
        var duration = 0
        for clip in clips {
            let source: Source
            if let existing = resources[clip.url] {
                source = existing
            } else {
                let asset = AVURLAsset(url: clip.url)
                let video = try await !asset.loadTracks(withMediaType: .video).isEmpty
                let audio = try await !asset.loadTracks(withMediaType: .audio).isEmpty
                guard video || audio else { throw EditError.missingVideo(clip.name) }
                let seconds = try await asset.load(.duration).seconds
                guard seconds.isFinite, seconds > 0, seconds <= 86_400 else { throw EditError.invalidClip(clip.name) }
                let id = "r\(resources.count + 2)"
                let format = video ? " format=\"r1\"" : ""
                let xml = """
                <asset id="\(id)" name="\(escape(clip.name))" start="0s" duration="\(time(Int((seconds * Double(fps)).rounded(.up)), fps: fps))" hasVideo="\(video ? 1 : 0)" hasAudio="\(audio ? 1 : 0)"\(format)>
                  <media-rep kind="original-media" src="\(escape(clip.url.absoluteString))"/>
                </asset>
                """
                source = Source(id: id, video: video, audio: audio, resource: xml)
                resources[clip.url] = source
                assetXML.append(source.resource)
            }
            let offset = frames(clip.position ?? 0, fps: fps)
            let length = max(1, frames(clip.length, fps: fps))
            duration = max(duration, offset + length)
            let mode = clip.track < 0 && source.video ? " srcEnable=\"audio\"" : ""
            elements.append("""
            <asset-clip name="\(escape(clip.name))" ref="\(source.id)" lane="\(clip.track)" offset="\(time(offset, fps: fps))" start="\(time(frames(clip.start, fps: fps), fps: fps))" duration="\(time(length, fps: fps))"\(mode)/>
            """)
        }
        for marker in markers where marker.isValid {
            let offset = frames(marker.time, fps: fps)
            if offset <= duration {
                elements.append("""
                <marker start="\(time(offset, fps: fps))" duration="1/\(fps)s" value="\(escape(marker.title))"/>
                """)
            }
        }
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE fcpxml>
        <fcpxml version="1.10">
          <resources>
            <format id="r1" name="FFVideoFormat\(resolvedCanvas.width)x\(resolvedCanvas.height)p\(fps)" frameDuration="1/\(fps)s" width="\(resolvedCanvas.width)" height="\(resolvedCanvas.height)"/>
            \(assetXML.joined(separator: "\n"))
          </resources>
          <library><event name="WinureChatCut"><project name="WinureChatCut Timeline">
            <sequence format="r1" duration="\(time(duration, fps: fps))" tcStart="0s" tcFormat="NDF">
              <spine><gap name="Background" offset="0s" duration="\(time(duration, fps: fps))">
                \(elements.joined(separator: "\n"))
              </gap></spine>
            </sequence>
          </project></event></library>
        </fcpxml>
        """
    }

    private static func frames(_ seconds: Double, fps: Int) -> Int { Int((seconds * Double(fps)).rounded()) }
    private static func time(_ frames: Int, fps: Int) -> String { frames == 0 ? "0s" : "\(frames)/\(fps)s" }

    private static func escape(_ text: String) -> String {
        let clean = String(text.unicodeScalars.filter { scalar in
            scalar.value >= 32 && scalar.value != 0xfffe && scalar.value != 0xffff
        })
        return clean.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    /// Exports a standard CMX 3600 Edit Decision List (`.edl`) for DaVinci Resolve / Premiere Pro / Avid.
    static func renderEDL(_ clips: [Clip], title: String = "WINURECHATCUT", fps: Int = 30) -> String {
        let safeFPS = max(1, fps)
        let placed = Timeline.positioned(clips).sorted { ($0.position ?? 0) < ($1.position ?? 0) }
        func tc(_ seconds: Double) -> String {
            let totalFrames = max(0, Int((seconds * Double(safeFPS)).rounded()))
            let ff = totalFrames % safeFPS
            let totalSec = totalFrames / safeFPS
            let ss = totalSec % 60
            let mm = (totalSec / 60) % 60
            let hh = (totalSec / 3600) % 24
            return String(format: "%02d:%02d:%02d:%02d", hh, mm, ss, ff)
        }
        var lines = [
            "TITLE: \(title.uppercased())",
            "FCM: NON-DROP FRAME",
            ""
        ]
        for (idx, clip) in placed.enumerated() {
            let eventNum = String(format: "%03d", idx + 1)
            let channel = (clip.audioOnly == true || clip.track < 0) ? "A   " : (clip.hasAudio == true ? "B   " : "V   ")
            let srcIn = tc(clip.start)
            let srcOut = tc(clip.end)
            let recIn = tc(clip.position ?? 0)
            let recOut = tc((clip.position ?? 0) + clip.length)
            lines.append("\(eventNum)  AX       \(channel)  C        \(srcIn) \(srcOut) \(recIn) \(recOut)")
            lines.append("* FROM CLIP NAME: \(clip.name)")
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}
