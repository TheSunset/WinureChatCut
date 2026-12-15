# Voiceover Video Sync

Use this reference from the `audio` skill to align narration and visuals. Preserve which medium drives timing: an existing visual target uses the visual-led workflow below; a new MG sequence built around narration uses the narration-led workflow. Do not change an accepted timing direction implicitly.

## New MG driven by narration

When narration drives a new MG sequence and no existing visual windows constrain it, split the confirmed script into semantic/visual beats and follow `audio` (`tts-and-cloning.md` or `seed-audio-1-5.md`) for voice choice and generation. Generate the audio segments first, then use the completed assets' actual durations to set MG windows and duration. Estimates are planning budgets only; do not freeze timeline windows or finalize dependent MG timing from them. Keep deliberate gaps and holds explicit.

Place MG and audio on separate tracks, then check the complete composition for semantic and timing alignment. If an existing visual target already determines timing, use the visual-led workflow instead.

## Existing visuals drive timing

The per-segment visual-anchor sync map and duration-fit rules below apply to **audio-only TTS** (Standard TTS or Seed Audio 1.5 without `videoAssetId`), which generates speech with independent pacing and cannot observe the picture. Single-pass **reference-video re-voicing** (Seed Audio 1.5 with `videoAssetId`, see `seed-audio-1-5.md`) observes picture cadence and pauses directly across a continuous video or edited span, so it does not require per-cut sync-map splitting:

- For spoken footage, `videoAssetId` follows visual cadence and pauses in one pass (auto-filling `text` from an existing transcript when wording is unchanged, or taking complete verbatim `text` for edits/new lines).
- For speech-free footage passed via `videoAssetId`, section timing cues can be noted in `performancePrompt`; if visual alignment is not tight enough, segmented audio-only TTS remains available as a fallback.
- Prefer separate tracks by default: keep `includeBgm:false` on `submit_voice` and place background music on an independent `submit_music` track so volume, ducking, and track swaps remain editable.

### When to Use

- The user has an existing video, timeline, screen recording, slide animation, product demo, B-roll edit, MG explainer, or similar visual sequence.
- The user provides narration text, asks you to write narration, or asks to add, replace, redo, dub, or generate voiceover for that visual sequence.
- The timeline already has narration/voiceover and the user asks to trim, speed up, slow down, reorder, replace, or retime the visuals while keeping the existing voiceover aligned.
- The video has meaningful visual sections: slide changes, product states, screen steps, chart/data moments, scene cuts, action beats, or key visual events.

Do not wait for the user to explicitly ask for sync. If there is a visual target, assume the narration should respect the visual content and pacing unless the user only wants a standalone audio asset. Do not use this as the main path for cutting original human speech (use `talking-head-guide`).

## Workflow

1. Read the project state and identify the exact visual target: timeline range, video asset, selected item, or full composition. If multiple candidates are plausible, ask which one should receive voiceover.
2. Check whether the conversation already contains a usable narration plan, storyboard, or script table. Treat it as a draft sync map, not approved TTS input. Reuse it only when it names visual anchors and time ranges for the same current visual target; verify only missing or uncertain boundaries instead of restarting the whole review.
3. Keep the sync map tied to the current visual state. If an edit changes where visual content appears after the map was made, mark affected rows stale and rebuild/patch them from the current timeline/asset state before placing or reusing voiceover.
4. Understand the visuals before generating audio. Use project reads, timeline screenshots, and `inspect_asset` for source-frame sampling when needed. Segment the target by visible content changes, not arbitrary equal intervals.
5. Build a visual-voiceover sync map from actual visual evidence before generating or placing audio. For each segment, record: visual start/end frame or time, visual anchor, evidence, assigned narration text, target duration, estimated TTS duration, fit status (`fits` / `too long` / `uncertain`), placement start frame/time, and confidence/uncertainty.
6. Split or write narration to fit the visual map when using **audio-only TTS** (Standard TTS or Seed Audio 1.5 without `videoAssetId`): keep each TTS segment tied to one visual segment or one intentional multi-shot beat rather than one unguided long audio file across multiple visual states. For short windows, prefer phrase-length copy over full sentences. Do not submit audio-only TTS for a line whose fit status is `too long` or `uncertain` until you tighten wording, split the line, adjust supported speed, or ask the user to approve the timing tradeoff.
   - **Reference-video re-voicing (`videoAssetId`)**: by contrast, Seed Audio 1.5 with `videoAssetId` observes the supplied video's pacing, cadence, and pauses in one pass across a continuous clip or edited span without per-cut splitting.
7. Follow `tts-and-cloning.md`'s audition workflow if the user has not picked a voice for new narration or an explicit voice swap. (When preserving an existing speaker's voice on spoken footage, follow `seed-audio-1-5.md`'s non-overlapping reference rule instead of opening a voice picker.)
8. After each TTS segment finishes, read the real audio duration before placing it. If real duration exceeds its visual window or makes narration describe a visual not currently on screen, fix the mismatch before final delivery (tighten/split narration, adjust supported speech speed, shift placement, extend/hold a visual only when it preserves the edit, or ask the user when the tradeoff changes meaning/style).
9. Place each voiceover segment only after the actual-duration fit check passes, at the matching visual start time. Decide whether to mute, duck, replace, or mix existing audio/music/SFX based on user intent.
10. After patching or rebuilding stale rows, read back updated timeline positions before claiming completion. Confirm caption text, spoken content, visual segment, placement, and actual audio duration correspond.
11. Run a final coverage check before delivery. Every expected visual segment should have matching voiceover or an explicit reason for silence; voiceover should not start before its visual appears, and old voiceover should not remain over retimed footage. If the turn changed narration-backed visual timing, include a `Final sync check` before saying the edit is complete.
12. Verify after placement: read back item start/end/duration and inspect representative frames around each segment start, middle, and end.

## Rules

- Do not drop a single unguided audio-only TTS track over a multi-section video and call it done (use per-segment sync for audio-only TTS, or reference-video Seed Audio 1.5 when re-voicing a continuous span).
- Do not let a TTS segment talk about a visual that has already disappeared or has not appeared yet.
- Do not rewrite user-provided narration in a way that changes claims, names, numbers, or intended meaning just to fit timing. Ask or preserve meaning.
- Do not cover meaningful original speech unless the user asked to replace, dub, mute, or voice over it.
- Do not treat slide/video length as enough evidence or use equal division as placement boundaries; inspect visible anchors and content-change frames.
- Do not silently switch from visual-driven sync to narration-driven timing. Ask before extending visuals, allowing desync, overlapping voiceover, or letting narration drive the cut.
- Do not treat a completed TTS asset as ready for placement before its real duration passes the sync map's fit check.
- Do not end a retiming turn immediately after timeline edits; read back updated item positions and report a `Final sync check`.

## Output Format

When planning or reporting execution, use this compact shape:

- `target_visual`: asset/item/timeline range
- `segments`: visual range, visual anchor, narration text, TTS asset, audio duration, target duration, estimated duration, fit status, placement range, mismatch handling, map status
- `mix`: what happened to original audio/music
- `Final sync check`: pass/fail per segment, stale-map fixes, coverage gaps, and any timing fixes applied
