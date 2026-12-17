import Foundation

@main
enum TimelineDragSmoke {
    static func main() {
        let clip = Clip(url: URL(fileURLWithPath: "/tmp/sample.mp4"), duration: 20,
                        start: 2, end: 12, position: 5, lane: 1)
        func edit(_ kind: TimelineDragKind, delta: Double, lane: Int = 1, snapPoints: [Double] = []) -> Clip {
            TimelineDrag.edit(clip, kind: kind, delta: delta, lane: lane, snapPoints: snapPoints, snapDistance: 0.2)
        }
        let head = edit(.head, delta: 3)
        precondition(head.position == 8 && head.start == 5 && head.end == 12)
        let extensionAtHead = edit(.head, delta: -10)
        precondition(extensionAtHead.position == 3 && extensionAtHead.start == 0)
        let tail = edit(.tail, delta: -3)
        precondition(tail.position == 5 && tail.start == 2 && tail.end == 9)
        precondition(edit(.tail, delta: 30).end == 20)
        precondition(edit(.tail, delta: -30).length >= 0.033)
        let moved = edit(.move, delta: 1.91, lane: 2, snapPoints: [7])
        precondition(moved.position == 7 && moved.track == 2 && moved.length == 10)
        precondition(edit(.move, delta: 2, lane: -1).track == 1)
        let caption = Caption(start: 1, end: 1.5, text: "字幕")
        let captionMoved = TimelineEditing.moveCaption(caption, delta: 0.46, snapPoints: [2], snapDistance: 0.1)
        precondition(captionMoved.id == caption.id && captionMoved.start == 1.5 && captionMoved.end == 2)
        let captionAtZero = TimelineEditing.moveCaption(caption, delta: -9, snapPoints: [], snapDistance: 0)
        precondition(captionAtZero.start == 0 && captionAtZero.end == 0.5)
        let audio = Clip(url: clip.url, duration: 20, end: 12, position: 0, lane: -1, audioOnly: true)
        let source = Clip(url: clip.url, duration: 20, start: 1, end: 4, position: 8, lane: 1)
        let split = TimelineEditing.split([clip, audio], id: clip.id, at: 8)!
        precondition(split.clips[0].id == clip.id && split.clips[0].end == 5)
        precondition(split.right.id != clip.id && split.right.start == 5 && split.right.position == 8)
        precondition(split.clips[2] == audio && TimelineEditing.split([clip], id: clip.id, at: 5) == nil)

        let inserted = TimelineEditing.place([source], on: [clip, audio], operation: .insert)!
        precondition(inserted[0].position == 5 && inserted[0].end == 5)
        precondition(inserted[1].position == 11 && inserted[1].start == 5 && inserted[2] == audio)
        precondition(inserted.last == source)

        let overwritten = TimelineEditing.place([source], on: [clip, audio], operation: .overwrite)!
        precondition(overwritten[0].id == clip.id && overwritten[0].end == 5)
        precondition(overwritten[1].position == 11 && overwritten[1].start == 8)
        precondition(overwritten[2] == audio && overwritten.last == source)
        precondition(Set(overwritten.map(\.id)).count == overwritten.count)

        // Verify automatic video/audio detachment + linked split synchronization
        var avClip = Clip(url: clip.url, duration: 20, start: 0, end: 10, position: 0, lane: 1, hasAudio: true)
        avClip.volume = 0.9
        let pair = avClip.detachedAudioPair(audioLane: -1)!
        let parts = TimelineEditing.appendSources([avClip, avClip], to: [pair.audio], locked: [-2], split: true)
        precondition(parts.map(\.track) == [1, -3, 1, -1])
        precondition(parts.map(\.position) == [0, 0, 10, 10])
        precondition(parts[0].linkGroupID == parts[1].linkGroupID && parts[0].linkGroupID != parts[2].linkGroupID)
        precondition(TimelineEditing.sourceParts(avClip, on: [], locked: [], split: false) == [avClip])
        var silent = avClip
        silent.hasAudio = false
        precondition(TimelineEditing.sourceParts(silent, on: [], locked: [], split: true) == [silent])
        var styled = avClip
        for effect in Clip.visualEffects { styled[keyPath: effect.key] = 0.05 }
        let styledPair = styled.detachedAudioPair()!
        precondition(Clip.visualEffects.allSatisfy { styledPair.audio[keyPath: $0.key] == nil })
        styled.clearVisualEffects()
        precondition(styled == avClip)
        precondition(pair.video.volume == 0 && pair.audio.track == -1 && pair.audio.volume == 0.9)
        precondition(pair.video.linkGroupID != nil && pair.video.linkGroupID == pair.audio.linkGroupID)
        let linkedSplit = TimelineEditing.splitLinked([pair.video, pair.audio], id: pair.video.id, at: 4, fps: 30, linked: true)!
        precondition(linkedSplit.clips.count == 4 && linkedSplit.rightIDs.count == 2)
        let rightClips = linkedSplit.clips.filter { linkedSplit.rightIDs.contains($0.id) }
        precondition(rightClips.count == 2 && rightClips[0].linkGroupID == rightClips[1].linkGroupID && rightClips[0].linkGroupID != pair.video.linkGroupID)

        print("Timeline edit rules passed: trim, snapping, compatible moves, split, insert, overwrite, and linked A/V split.")
    }
}
