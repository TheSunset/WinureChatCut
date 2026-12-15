# Fix Spoken Mistakes

Use this workflow when the recording itself contains a wrong word, name, number, or short phrase and the user wants to correct that spoken content while keeping the original speaker's voice and timing.

## 1. Confirm the correction

Identify the speaker, the exact wording that was spoken, the corrected wording, and the local region to repair. Verify the source audio rather than assuming a transcript error is audible:

- If the recording is correct and only the transcript is wrong, correct the transcript and stop.
- If the user wants a full rewrite or new narration, use the ordinary voiceover path in `audio` (`SKILL.md`).
- If the source is ambiguous, ask for the target clip or phrase rather than guessing.

The target video may be split to isolate the repair region, but keep its visible playback and all later timeline timing unchanged. Ask before making a visual change or moving later content.

## 2. Synthesis paths

Choose the path that preserves the most original recording at the lowest cost (see `seed-audio-1-5.md` and `tts-and-cloning.md` for engine details, and `estimate_generation` for live quotes):

### Path A — Seed Audio 1.5 shortest pause-bounded clause replacement (default)

Fixes a spoken mistake in the speaker's own voice without creating a persistent voice clone. **Replace only the shortest complete clause bounded by real pauses (~2–4 s)**:

- **Why not a long multi-clause sentence (7–10+ s)?** Overwriting untouched clauses discards good original speech and increases lip-sync drift.
- **Why not a <1 s mid-clause cut?** Cutting inside continuous co-articulated speech without natural pauses on either side breaks airflow and cadence, and breaks when replacement wording changes length.
- **Why a shortest pause-bounded clause works best:** Replacing the single short clause between real silence/breath pauses preserves natural co-articulation and cadence across both transitions while keeping 80%+ of the original recording untouched.

Steps:

1. **Locate the shortest pause-bounded clause**: Read **word-level timestamps and silence markers** in the transcript to find the nearest real silence/breath pauses immediately before and after the mistaken word (typically ~2–4 s — use an internal clause pause inside a long sentence rather than regenerating the whole sentence).
2. **Unify the acoustic floor first**: Because AI speech generation outputs a clean studio floor while real camera or microphone recordings carry room tone or echo, apply free local `isolate_voice` (`voice-isolation.md`) across the untouched original speech track first so both sides share the same clean studio floor across the pause boundaries (skip only if the source is already clean dry studio/AI audio).
3. **Anchor the speaker cleanly**: Pass **5–10 s of clean, non-overlapping original speaker speech** (`referenceAudioAssetIds`) from other sentences and open `performancePrompt` with natural timbre binding + matching neutral conversational pace (see `seed-audio-1-5.md`).
4. **Generate with visual pacing on on-camera video, then splice only the pause-bounded clause**:
   - **On-camera video (≥4 s)**: Export and upload a **tight 4–6 s muted video window on the client**, then pass its `videoAssetId` covering that clause plus adjacent context (meeting Seed Audio 1.5's ≥4 s video reference bound) with `includeSfx:false`, `includeBgm:false` so the model watches the speaker's real mouth and matches fast/natural cadence without forced speed-up. **Do not overwrite the whole 4–6 s window** — trim the generated audio and drop **only the shortest 2–4 s pause-bounded clause** into the timeline from the preceding pause to the following pause (matching loudness, with brief fades inside the pauses).
   - **Audio-only recordings or clips <4 s**: Generate that shortest pause-bounded clause with **audio-only** Seed Audio 1.5 (`includeSfx:false`, `includeBgm:false`, no `videoAssetId`), dropping it cleanly pause-to-pause with loudness matching, brief fades inside the pauses, and at most tiny speed adjustment (≤ ~1.08×) only if slightly longer than the slot.
5. **Disclose transparently**: Explicitly tell the user which exact clause/time span was AI-regenerated and keep the original audio track recoverable.

### Path B — Persistent cloned voice + narrow slot replacement (Steps 3–6 below)

Creates or reuses a saved `CustomVoice` and replaces only the narrow mistaken word slot with character-billed Standard TTS. Replacing an isolated 1–2 word slot in standard TTS often mismatches surrounding coarticulation and pacing (forcing unnatural speed-ups), whereas Path A generates natural coarticulation across the containing clause without creating a persistent clone. Reserve Path B for when the user already has or wants a reusable cloned voice saved for future projects, or when Seed Audio 1.5 is unavailable.

## 3. Path B: Resolve the speaker's cloned voice

Check the user's saved cloned voices for possible ready candidates. Catalog metadata and previews do not prove that a voice belongs to the speaker in the video, so do not decide the match yourself.

- Unless the user already selected a cloned voice for this speaker in the current request, present the relevant candidates and ask them to confirm which voice matches.
- Before presenting those candidates, determine whether the current project contains a usable clean passage from this speaker. When it does, render the saved-voice audition as `<form-visual id="speakerCloneId" allow_more="false">`. Include only playable saved voices and an optional plain-text choice with `value="clone_from_project"` for cloning from the speaker's clean project audio. Keep `speakerCloneId` for older editors, where `id="voice"`, `id="voiceId"`, and `id="voiceRef"` add a manual cloning action. Omit `action="clone-voice"` because it opens the manual recording and upload dialog.
- Immediately after that audition widget, add one short localized sentence:
  - Chinese: `如果这些都不是，直接告诉我；我可以用当前项目里这位说话人的清晰音频重新克隆，不需要重新录制或上传。`
  - English: `If none of these match, tell me; I can clone a new voice from this speaker's clear audio in the current project without another recording or upload.`
  - Spanish: `Si ninguna coincide, dímelo; puedo clonar una voz nueva usando el audio claro de esta persona en el proyecto, sin volver a grabar ni subir archivos.`
- If the user says none match or asks to clone from the current project, follow `tts-and-cloning.md`'s Agent-driven cloning flow: run creation preflight, collect the missing name, preview text, and explicit authorization in an Agent widget, then clone from the resolved audio asset. Do not open the editor cloning dialog.
- Use a ready voice only after user confirmation. Ask the user to record or upload a new sample only when the current project does not contain a usable passage.

Do not clone or use a third party's voice without permission, and do not silently substitute a different official or cloned voice.

## 4. Path B: Generate and prepare the edit in parallel

Once the corrected text, selected voice, and target region are confirmed, start generating the corrected speech. While generation is running, prepare only the local timeline region:

1. Isolate a short video segment around the mistake, retaining enough nearby sound for a clean transition.
2. Identify which timeline item produces the mistaken speech. If it comes from embedded audio on the isolated video segment, detach that audio; if it already comes from a separate audio item, edit that item directly.
3. Identify the exact span occupied by the mistaken speech and preserve that duration as the replacement slot.
4. Keep the original result recoverable until the replacement speech is ready. Do not move later clips or close the replacement slot.

## 5. Path B: Replace and fit the corrected speech

After generation succeeds, remove or silence only the mistaken speech and place the corrected speech at the same local position. The replacement must end within the original slot:

1. Prefer concise wording and naturally tighter delivery when regeneration can produce a better fit.
2. If still slightly too long, adjust only the replacement audio's speed by the smallest amount needed.
3. Never cut off the end of a spoken sound, and never speed or move surrounding original speech merely to make room.
4. If a natural correction cannot fit, ask whether the user prefers shorter wording or a wider timing change. A shorter replacement may leave a natural pause.

## 6. Blend and review

Match surrounding language, delivery, loudness, and room feel. Smooth only the local entry and exit of the replacement so unrelated audio remains untouched. Verify that:

- the incorrect speech is no longer audible;
- the corrected wording is exact and intelligible;
- the replacement does not overlap later speech;
- the picture and later timeline timing have not changed;
- there are no clicks, doubled words, abrupt ambience changes, or hard cuts;
- the user is shown the exact region to review.

Audio replacement does not repair visible mouth movement. When the speaker is shown in close-up and the new sounds differ visibly, disclose the likely lip mismatch and offer a visual cover or `lipsync` only if the user wants one.
