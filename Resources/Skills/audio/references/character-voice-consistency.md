# Character Voice Consistency Across Multi-Shot Clips

Use this reference from the `audio` skill when keeping recurring speaking characters' voices consistent across multiple generated shots, scenes, or episodes in short films and short dramas.

Department handoffs apply when specialist skills are installed; otherwise use the current brief and available native owners directly. A character sheet establishes appearance, not an audible voice.

## Recurring roles: voice first before picture

Default to **voice first** for recurring speaking roles. Record a scratch read or synthesize the intended lines in the selected voice (or generate an audio-only Seed Audio 1.5 master track locking up to 6 characters via `referenceAudioAssetIds`; see `seed-audio-1-5.md`), and audition the actual performance rather than inferring delivery from a catalog sample.

With writing tools, record the accepted audio's asset ID/source interval and acceptance evidence in a native scene/item production note with exact `{sceneId,elementId}` ownership (read `read_screenplay({documentId,production:true})` first; on Desktop update `body.notes` in `writingSource.path`, on Web use `edit_screenplay.notes` while preserving unrelated rich body and metadata). Only when writing tools are absent use the scene's `production/breakdown.md` entry.

Give `video-gen` the accepted audio for a supported `refAudios` route, and preserve the audio separately—conditioning does not establish verbatim or identical voice reproduction until the output is heard and compared. Check `video-gen` route eligibility early (e.g., Seedance audio references use reference mode rather than strict first/last-frame slots; realistic faces need eligible identity basis).

## Repair ladder for existing takes

Choose from what must remain fixed rather than restarting every returning role with native dialogue:

1. **Keep a usable native performance**: Listen for exact words, speaker, timbre, accent, delivery, and sync. A passing native take can stay; its face alone does not prove its voice matches the recurring role.
2. **Re-voice in place while keeping the picture**: Use Seed Audio 1.5 (`seed-audio-1-5.md`) with `videoAssetId` (a single shot or a stitched scene `timeline://` span up to 360 s) + up to 6 locked character `voiceRef` / 5–10 s `referenceAudioAssetIds` to fix drifted timbre, flat delivery, slurred speech, or cut-seam room-tone jumps without regenerating video. Enable `includeSfx:true, includeBgm:false` when the cut also needs unified picture-synced Foley and room ambience, and keep score on a separate `submit_music` track. (If a take carries unwanted baked-in music or mixed noise alongside usable dialogue, split it first with `separateAssetId`.)
3. **Replace the reading or regenerate against accepted speech**: Update the accepted-reading locator and either re-attach to `video-gen` or place the separate audio on the timeline and check joins and sync.
4. **Change the mouth only when explicitly requested**: Use `lipsync` only for an explicit mouth-to-final-audio request; soundtrack replacement alone does not authorize it. Use `video-translation` for translated speech.

## One `Voice:` binding, re-read before use

Record the exact catalog-returned **`voiceRef`** as a literal **`Voice:` fact in the base character definition's existing `description`** when writing tools are callable (read `read_production` and the source screenplay first; Desktop edits the returned writing source, Web uses `edit_production` / `edit_screenplay.elements`, preserving unrequested fields; fall back to `production/breakdown.md` only when writing tools are absent). Costume/state assets inherit the base character's binding.

**Re-read `Voice:` before every voice call**, including for a state. Confirm current catalog access and supported use. Keep opaque `voiceRef` bindings out of visual prompt prose and user-facing cards (show the saved voice name instead). A selected voice is a reusable identity choice, not permission for unlimited speech or new video takes.

## Review in context

Listen across adjacent clips and joins for words, language, speaker, timbre, pacing, mouth agreement, and unwanted background sound. Keep unreviewed properties unverified. When "the same person sounds different," compare the actual recordings and `Voice:` binding rather than editing the visual face sheet.
