import Foundation

enum TimelinePlacement: Equatable {
    case append, insert, overwrite
}

enum TimelineCommand {
    case copy, cut, paste, pasteInsert, pasteEffects, duplicate, delete, rippleDelete, selectAll, deselect, properties
    case rippleTrimStart, rippleTrimEnd
    case step(Int), nudge(Int), moveTrack(Int)
    case toggleEnabled, splitAll, toggleLink, toggleInspector
    case selectAfter(trackOnly: Bool), selectBefore(trackOnly: Bool)
    case setZoneIn, setZoneOut, clearZone, setZoneFromSelection
    case jumpMarker(forward: Bool), deleteMarkerAtPlayhead
    case deleteGap(TimelineGap)
    case removeTransition(Clip.ID)
}

struct TimelineGap: Codable, Hashable {
    var track: Int
    var start: Double
    var end: Double

    var duration: Double { max(0, end - start) }
}

struct CutRange: Codable, Hashable {
    var start: Double
    var end: Double
}

enum TimelineEditing {
    static var autoSplitEnabled: Bool {
        UserDefaults.standard.object(forKey: "autoSplitVideoAudio") as? Bool ?? true
    }

    // Pick a free lane so adding a video never overwrites music or another video's dialogue.
    static func sourceParts(_ clip: Clip, on placed: [Clip], locked: Set<Int>,
                            split: Bool = autoSplitEnabled) -> [Clip] {
        guard split, clip.canDetachAudio, let start = clip.position else { return [clip] }
        let occupied = Set(placed.compactMap { other -> Int? in
            let offset = other.position ?? 0
            guard other.track < 0, offset < start + clip.length - 0.000001,
                  offset + other.length > start + 0.000001 else { return nil }
            return other.track
        })
        guard let lane = (1...32).map({ -$0 }).first(where: { !locked.contains($0) && !occupied.contains($0) }),
              let pair = clip.detachedAudioPair(audioLane: lane) else { return [clip] }
        return [pair.video, pair.audio]
    }

    static func appendSources(_ sources: [Clip], to existing: [Clip], locked: Set<Int>,
                              split: Bool = autoSplitEnabled, portrait: Bool = false) -> [Clip] {
        var placed = Timeline.positioned(existing)
        for source in sources {
            var clip = source
            clip.id = UUID()
            clip.linkGroupID = nil
            clip.position = placed.filter { $0.track == clip.track }.map { ($0.position ?? 0) + $0.length }.max() ?? 0
            if portrait, clip.track > 0, clip.verticalBlurFill == nil { clip.verticalBlurFill = true }
            let parts = sourceParts(clip, on: placed, locked: locked, split: split)
            placed.append(contentsOf: parts)
        }
        return Array(placed.dropFirst(existing.count))
    }

    static let frame = 1.0 / 30

    static func frameDuration(fps: Int) -> Double {
        1.0 / Double(max(1, fps))
    }

    static func moveCaption(_ caption: Caption, delta: Double, snapPoints: [Double],
                            snapDistance: Double, fps: Int = 30) -> Caption {
        guard delta.isFinite else { return caption }
        let step = frameDuration(fps: fps)
        let length = caption.end - caption.start
        let requested = max(0, caption.start + delta)
        let candidates = snapPoints.flatMap { [$0, $0 - length] }.filter { $0 >= 0 && $0.isFinite }
        let nearest = candidates.min { abs($0 - requested) < abs($1 - requested) }
        let start = nearest.flatMap { abs($0 - requested) <= snapDistance ? $0 : nil }
            ?? ((requested / step).rounded() * step)
        var moved = caption
        moved.start = start
        moved.end = start + length
        return moved.isValid ? moved : caption
    }

    static func split(_ clips: [Clip], id: Clip.ID, at time: Double, fps: Int = 30) -> (clips: [Clip], right: Clip)? {
        let minLen = frameDuration(fps: fps)
        guard time.isFinite, let index = clips.firstIndex(where: { $0.id == id }) else { return nil }
        let clip = clips[index]
        let start = clip.position ?? 0
        let end = start + clip.length
        guard time - start >= minLen - 0.000001, end - time >= minLen - 0.000001,
              let left = fragment(clip, from: start, to: time),
              let right = fragment(clip, from: time, to: end, newIdentity: true) else { return nil }
        var result = clips
        result.replaceSubrange(index...index, with: [left, right])
        return (result, right)
    }

    /// Splits a clip and (optionally) any unlocked sibling clips sharing the same `linkGroupID` at `time`,
    /// assigning a fresh shared `linkGroupID` to the right-hand fragments so they remain synchronized.
    static func splitLinked(
        _ clips: [Clip],
        id: Clip.ID,
        at time: Double,
        fps: Int = 30,
        linked: Bool = true,
        lockedTracks: Set<Int> = []
    ) -> (clips: [Clip], rightIDs: [Clip.ID])? {
        guard let anchor = clips.first(where: { $0.id == id }) else { return nil }
        let targets: [Clip]
        if linked, let group = anchor.linkGroupID {
            targets = clips.filter { $0.linkGroupID == group && !lockedTracks.contains($0.track) }
        } else {
            targets = [anchor]
        }
        var current = clips
        var rightIDs: [Clip.ID] = []
        let rightGroup = anchor.linkGroupID != nil ? UUID() : nil
        for target in targets {
            guard let splitResult = split(current, id: target.id, at: time, fps: fps) else {
                if target.id == id { return nil }
                continue
            }
            current = splitResult.clips
            if let rightGroup, let idx = current.firstIndex(where: { $0.id == splitResult.right.id }) {
                current[idx].linkGroupID = rightGroup
            }
            rightIDs.append(splitResult.right.id)
        }
        guard !rightIDs.isEmpty else { return nil }
        return (current, rightIDs)
    }

    /// Splits every unlocked clip spanning `time` across all tracks, preserving linkGroupID pairs on the right half.
    static func splitAll(
        _ clips: [Clip],
        at time: Double,
        fps: Int = 30,
        lockedTracks: Set<Int> = []
    ) -> (clips: [Clip], rightIDs: [Clip.ID])? {
        let minLen = frameDuration(fps: fps)
        guard time.isFinite else { return nil }
        var current = clips
        var rightIDs: [Clip.ID] = []
        var newGroupForOld: [UUID: UUID] = [:]
        let candidates = clips.filter { clip in
            guard !lockedTracks.contains(clip.track) else { return false }
            let start = clip.position ?? 0
            let end = start + clip.length
            return time - start >= minLen - 0.000001 && end - time >= minLen - 0.000001
        }
        for target in candidates {
            guard let splitResult = split(current, id: target.id, at: time, fps: fps) else { continue }
            current = splitResult.clips
            if let oldGroup = target.linkGroupID {
                let mapped = newGroupForOld[oldGroup] ?? UUID()
                newGroupForOld[oldGroup] = mapped
                if let idx = current.firstIndex(where: { $0.id == splitResult.right.id }) {
                    current[idx].linkGroupID = mapped
                }
            }
            rightIDs.append(splitResult.right.id)
        }
        guard !rightIDs.isEmpty else { return nil }
        return (current, rightIDs)
    }

    /// Removes or ripple-deletes the timeline interval `[range.start, range.end]` across all unlocked tracks.
    static func cutZone(
        _ range: CutRange,
        from clips: [Clip],
        ripple: Bool,
        lockedTracks: Set<Int> = []
    ) -> [Clip] {
        guard range.start.isFinite, range.end.isFinite, range.end > range.start else { return clips }
        let span = range.end - range.start
        var result: [Clip] = []
        for clip in clips {
            if lockedTracks.contains(clip.track) {
                result.append(clip)
                continue
            }
            let start = clip.position ?? 0
            let end = start + clip.length
            if end <= range.start + 0.000001 {
                result.append(clip)
            } else if start >= range.end - 0.000001 {
                var shifted = clip
                if ripple { shifted.position = max(0, start - span) }
                result.append(shifted)
            } else {
                if range.start - start > 0.000001, let left = fragment(clip, from: start, to: range.start) {
                    result.append(left)
                }
                if end - range.end > 0.000001, var right = fragment(clip, from: range.end, to: end, newIdentity: true) {
                    if ripple { right.position = max(0, range.start) }
                    result.append(right)
                }
            }
        }
        return result
    }

    /// Computes selectable empty gaps between consecutive clips (including leading gap from 0) on every track.
    static func gaps(in clips: [Clip]) -> [TimelineGap] {
        let grouped = Dictionary(grouping: clips, by: \.track)
        var result: [TimelineGap] = []
        for (track, items) in grouped {
            let sorted = items.sorted { ($0.position ?? 0) < ($1.position ?? 0) }
            var cursor = 0.0
            for clip in sorted {
                let s = clip.position ?? 0
                if s - cursor >= 0.05 {
                    result.append(TimelineGap(track: track, start: cursor, end: s))
                }
                cursor = max(cursor, s + clip.length)
            }
        }
        return result
    }

    /// Closes a selected gap by shifting subsequent clips left (single track or all unlocked tracks).
    static func closeGap(_ gap: TimelineGap, in clips: [Clip], allTracks: Bool, lockedTracks: Set<Int> = []) -> [Clip] {
        let shift = gap.duration
        guard shift > 0.0001 else { return clips }
        return clips.map { clip in
            guard !lockedTracks.contains(clip.track) else { return clip }
            guard allTracks || clip.track == gap.track else { return clip }
            let pos = clip.position ?? 0
            guard pos >= gap.end - 0.001 else { return clip }
            var moved = clip
            moved.position = max(0, pos - shift)
            return moved
        }
    }

    /// Compacts all clips on a track (e.g. main video track V1) sequentially from 0 with zero gaps.
    static func compactTrack(_ track: Int, in clips: [Clip], lockedTracks: Set<Int> = []) -> [Clip] {
        guard !lockedTracks.contains(track) else { return clips }
        let sortedIDs = clips.filter { $0.track == track }
            .sorted { ($0.position ?? 0) < ($1.position ?? 0) }
        var newPositions: [Clip.ID: Double] = [:]
        var cursor = 0.0
        for clip in sortedIDs {
            newPositions[clip.id] = cursor
            cursor += clip.length
        }
        return clips.map { clip in
            guard let pos = newPositions[clip.id] else { return clip }
            var moved = clip
            moved.position = pos
            return moved
        }
    }

    static func cut(_ ranges: [CutRange], from clip: Clip, in clips: [Clip],
                    ripple: Bool, rippleAllTracks: Bool = false, lockedTracks: Set<Int> = []) -> [Clip]? {
        let start = clip.position ?? 0
        let end = start + clip.length
        guard (1...100).contains(ranges.count), ranges.allSatisfy({
            $0.start.isFinite && $0.end.isFinite && $0.start >= start && $0.end <= end && $0.end > $0.start
        }) else { return nil }
        guard !lockedTracks.contains(clip.track) else { return nil }
        // Cut aligned linked streams together, preserving a distinct group per surviving interval.
        let siblings = clips.filter { clip.linkGroupID != nil && $0.linkGroupID == clip.linkGroupID && $0.id != clip.id }
        guard siblings.allSatisfy({ !lockedTracks.contains($0.track) &&
            abs(($0.position ?? 0) - start) < 0.000001 && abs($0.length - clip.length) < 0.000001 }) else { return nil }
        let affected = Set(siblings.map(\.track) + [clip.track])
        let ordered = ranges.sorted { $0.start < $1.start }
        var kept: [Clip] = []
        var cursor = start
        var removed = 0.0
        for range in ordered + [CutRange(start: end, end: end)] {
            guard range.start >= cursor else { return nil }
            if range.start - cursor > 0.000001 {
                guard var piece = fragment(clip, from: cursor, to: range.start, newIdentity: !kept.isEmpty) else { return nil }
                if ripple { piece.position = max(start, cursor - removed) }
                kept.append(piece)
            }
            removed += range.end - range.start
            cursor = range.end
        }
        if !siblings.isEmpty {
            for i in kept.indices.dropFirst() { kept[i].linkGroupID = UUID() }
        }
        var result: [Clip] = []
        for item in clips {
            if siblings.contains(where: { $0.id == item.id }) {
                for (i, part) in kept.enumerated() {
                    let from = start + (part.start - clip.start) / clip.effectiveSpeed
                    let itemStart = item.position ?? 0
                    guard var linked = fragment(item, from: max(itemStart, from),
                                                to: min(itemStart + item.length, from + part.length), newIdentity: i > 0) else { return nil }
                    linked.position = part.position
                    linked.linkGroupID = part.linkGroupID
                    result.append(linked)
                }
                continue
            }
            if item.id == clip.id {
                result.append(contentsOf: kept)
                continue
            }
            var adjusted = item
            if ripple {
                if affected.contains(item.track) {
                    let position = item.position ?? 0
                    guard position >= end || position + item.length <= start else { return nil }
                    if position >= end { adjusted.position = max(0, position - removed) }
                } else if rippleAllTracks && !lockedTracks.contains(item.track) {
                    let position = item.position ?? 0
                    let shift = ordered.reduce(0.0) { total, cut in
                        total + max(0, min(position, cut.end) - cut.start)
                    }
                    adjusted.position = max(0, position - shift)
                }
            }
            result.append(adjusted)
        }
        return result
    }

    static func rippleCaptions(_ captions: [Caption], cutting ranges: [CutRange]) -> [Caption] {
        guard !captions.isEmpty, !ranges.isEmpty else { return captions }
        let ordered = ranges.filter { $0.start.isFinite && $0.end.isFinite && $0.end > $0.start }
            .sorted { $0.start < $1.start }
        guard !ordered.isEmpty else { return captions }
        func warp(_ time: Double) -> Double {
            let shift = ordered.reduce(0.0) { total, cut in
                total + max(0, min(time, cut.end) - cut.start)
            }
            return max(0, time - shift)
        }
        return captions.compactMap { cue in
            var updated = cue
            updated.start = warp(cue.start)
            updated.end = warp(cue.end)
            guard updated.end - updated.start >= 0.05, updated.isValid else { return nil }
            return updated
        }.sorted { $0.start < $1.start }
    }

    static func smoothAudio(_ clips: [Clip], fadeSeconds: Double = 0.03) -> [Clip] {
        let fade = min(0.5, max(0.005, fadeSeconds))
        return Timeline.positioned(clips).map { input in
            var clip = input
            guard clip.volume != 0, clip.length >= fade * 2.5 else { return clip }
            if (clip.fadeIn ?? 0) < fade { clip.fadeIn = fade }
            if (clip.fadeOut ?? 0) < fade { clip.fadeOut = fade }
            return clip.isValid ? clip : input
        }
    }

    // Accepts resolved timeline positions. Preserve the original ID on the first surviving section.
    static func place(_ incoming: [Clip], on existing: [Clip], operation: TimelinePlacement) -> [Clip]? {
        guard !incoming.isEmpty, incoming.allSatisfy(\.isValid) else { return nil }
        switch operation {
        case .append: return existing + incoming
        case .insert:
            var current = existing
            for clip in incoming {
                guard let position = clip.position else { return nil }
                var next: [Clip] = []
                for item in current {
                    let start = item.position ?? 0
                    let end = start + item.length
                    guard item.track == clip.track, end > position else {
                        next.append(item)
                        continue
                    }
                    var right = item
                    if start < position {
                        guard let left = fragment(item, from: start, to: position),
                              let remainder = fragment(item, from: position, to: end, newIdentity: true) else { return nil }
                        next.append(left)
                        right = remainder
                    }
                    right.position = (right.position ?? 0) + clip.length
                    guard right.isValid else { return nil }
                    next.append(right)
                }
                next.append(clip)
                current = next
            }
            return current
        case .overwrite:
            let cuts = Dictionary(grouping: incoming, by: \.track)
            var result: [Clip] = []
            for item in existing {
                var remaining = [item]
                for cut in cuts[item.track] ?? [] {
                    let cutStart = cut.position ?? 0
                    let cutEnd = cutStart + cut.length
                    remaining = remaining.flatMap { section -> [Clip] in
                        let start = section.position ?? 0
                        let end = start + section.length
                        guard cutStart < end, cutEnd > start else { return [section] }
                        let left = fragment(section, from: start, to: cutStart)
                        let right = fragment(section, from: cutEnd, to: end, newIdentity: left != nil)
                        return [left, right].compactMap { $0 }
                    }
                }
                result.append(contentsOf: remaining)
            }
            return result + incoming
        }
    }

    private static func fragment(_ clip: Clip, from start: Double, to end: Double, newIdentity: Bool = false) -> Clip? {
        let originalStart = clip.position ?? 0
        let originalEnd = originalStart + clip.length
        let rate = clip.effectiveSpeed
        guard start >= originalStart, end <= originalEnd, end - start > 0.000001 else { return nil }
        var piece = clip
        if newIdentity { piece.id = UUID() }
        piece.position = start
        if start > originalStart {
            piece.start = clip.start + (start - originalStart) * rate
            piece.fadeIn = nil
        }
        if end < originalEnd {
            piece.end = min(clip.end, clip.start + (end - originalStart) * rate)
            piece.fadeOut = nil
        }
        if let finalZoom = clip.zoomEnd {
            let initialZoom = clip.zoom ?? 1
            piece.zoom = initialZoom + (finalZoom - initialZoom) * ((start - originalStart) / clip.length)
            piece.zoomEnd = initialZoom + (finalZoom - initialZoom) * ((end - originalStart) / clip.length)
        }
        return piece.isValid ? piece : nil
    }
}

enum TimelineDragKind {
    case move, head, tail, slip
}

struct TimelineDrag {
    static func edit(_ clip: Clip, kind: TimelineDragKind, delta: Double, lane: Int,
                     snapPoints: [Double], snapDistance: Double, fps: Int = 30) -> Clip {
        let position = clip.position ?? 0
        let end = position + clip.length
        let frame = TimelineEditing.frameDuration(fps: fps)
        let fpsDouble = Double(max(1, fps))
        let rate = clip.effectiveSpeed
        var edited = clip
        func snapped(_ target: Double, to points: [Double]) -> Double {
            guard snapDistance > 0, let nearest = points.min(by: { abs($0 - target) < abs($1 - target) }),
                  abs(nearest - target) <= snapDistance else { return target }
            return nearest
        }
        func legalTime(_ target: Double, lower: Double, upper: Double) -> Double {
            min(upper, max(lower, (target * fpsDouble).rounded() / fpsDouble))
        }

        switch kind {
        case .move:
            let candidates = snapPoints.flatMap { [$0, $0 - clip.length] }.filter { $0 >= 0 }
            edited.position = legalTime(snapped(position + delta, to: candidates), lower: 0, upper: 86_400)
            if (lane < 0) == (clip.track < 0) { edited.lane = lane }
        case .head:
            let maxChange = max(0, clip.length - frame)
            let minimum = max(0, position - clip.start / rate)
            let next = legalTime(snapped(position + delta, to: snapPoints),
                                 lower: minimum, upper: min(86_400, position + maxChange))
            edited.start = clip.start + (next - position) * rate
            edited.position = next
        case .tail:
            let minimum = position + min(frame, clip.length)
            let maximum = end + (clip.duration - clip.end) / rate
            let next = legalTime(snapped(end + delta, to: snapPoints), lower: minimum, upper: maximum)
            edited.end = min(clip.duration, clip.end + (next - end) * rate)
        case .slip:
            let sourceSpan = clip.end - clip.start
            let maxStart = max(0, clip.duration - sourceSpan)
            let nextStart = legalTime(clip.start - delta * rate, lower: 0, upper: maxStart)
            edited.start = nextStart
            edited.end = min(clip.duration, nextStart + sourceSpan)
        }
        return edited.isValid ? edited : clip
    }
}
