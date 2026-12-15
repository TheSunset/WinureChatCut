# Independent Music, Vocal Songs & Standalone SFX

Read this reference for independent background music (`submit_music` instrumental), original sung songs with lyrics (`submit_music` song), music-driven video generation (MV / beat-synced clips), or standalone sound effects (`browse_library` → `submit_sound`).

## Background Music vs. Vocal Songs (`submit_music`)

`submit_music` creates one new audio asset per job on Mureka (`mureka-9` by default for `generationType:"instrumental"` with automatic duration, switching to `mureka-9.5` when `durationSeconds` is set; `mureka-9.5` for `generationType:"song"`):

| Field             | Contract & limits                                                                                                                                                                                 |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `generationType`  | `"instrumental"` (default) or `"song"`                                                                                                                                                            |
| `prompt`          | Required for instrumental; optional music/vocal direction for song; max 1,024 chars                                                                                                               |
| `lyrics`          | Required and non-empty for song (max 5,000 chars); invalid for instrumental                                                                                                                       |
| `gender`          | Optional `"female"` or `"male"` vocal preference for song (best-effort, not a guarantee)                                                                                                          |
| `durationSeconds` | Optional target duration in integer seconds (`120`–`300`, 2–5 minutes) for either mode; omit for Auto; uses `mureka-9.5` (switches instrumental pricing) and overrides duration hints in `prompt` |
| `name`            | Optional descriptive asset name                                                                                                                                                                   |

**Capability boundaries**:

- `submit_music` creates **new original music only**—it has no model selector, source-audio input, region edit, remix, stem separation, or track extension controls, and does not guarantee exact beat, drop, or lyric timestamps. Trim, fade, loop, or duck on the timeline for editorial timing.
- **Target duration (`durationSeconds`)**: Optional `120`–`300` integer seconds (2–5 minutes) for either instrumental or vocal song mode; omit it for automatic length. Setting `durationSeconds` runs on `mureka-9.5` (raising instrumental cost from `mureka-9` to `mureka-9.5` pricing), overrides duration hints in `prompt`, and cannot be combined with reference audio (`instrumental_id`, `vocal_id`, `reference_id`, `melody_id` in Mureka's API; invalid values return HTTP 400 with no task created and no charge). Shorter lengths (such as 15–60 s) and exact second-level cutoffs are not supported—returned length is an approximate target duration measured in milliseconds, so trim, fade, or loop the returned track on the timeline.
- **No vocals-only / a cappella mode**: For an explicit full-track a cappella, vocals-only, no-instruments, or no-backing request, explain before quoting or submitting that ChatCut music generation has no vocals-only mode and song mode can add accompaniment (keep this disclosure on retries and continuations; use song mode only if the user explicitly accepts possible accompaniment).
- Sung songs support Chinese, English, Japanese, Korean, Portuguese, Spanish, German, French, Italian, and Russian lyrics.
- Never route an ordinary BGM request to vocal song generation, even if the prompt is stylistically ambiguous. Infer instrumental backing music from the brief when it supports an edit or speech; ask only when the vocal/instrumental choice is materially ambiguous.

### Instrumental BGM Workflow

1. Combine concise direction in `prompt`:
   - genre or instrumentation: `"minimal electronic"`, `"warm acoustic guitar"`, `"cinematic piano"`;
   - energy: `"upbeat"`, `"calm"`, `"tense"`, `"confident"`;
   - role: `"under a product walkthrough"`, `"intro sting"`, `"background bed under speech"`;
   - constraints: `"not distracting"`, `"no vocals"`, `"short loop feel"` when needed.
2. Call `submit_music` with `generationType:"instrumental"`, `prompt`, optional `durationSeconds` (`120`–`300` integer seconds for a 2–5 minute target length on `mureka-9.5`; omit for Auto on `mureka-9`), and a descriptive `name` (or batch alongside other cues in `submit_generation_batch`).
3. Wait with `track_progress` (`target:"generation"`, `action:"wait"`, `jobId`; end the turn normally when automatic follow-up is registered).

### Vocal Song Workflow (`generationType:"song"`)

Use only after the user explicitly asks for a sung song, vocals, lyrics-to-song, theme song with words, or vocal MV song:

1. **Resolve lyrics before spending credits**:
   - Preserve user-supplied lyrics as-is unless they ask for a rewrite; never copy lyrics from a copyrighted/named song the user did not supply.
   - When asked to write a song without lyrics, draft a compact original structure (`[Verse]`, `[Chorus]`, optional `[Bridge]`) from the brief. For an external host, include the lyrics in the quoted scope so payment approval can cover the resolved song under a current supported quote and explicit scoped confirmation. In the built-in or managed ACP Agent, preserve existing music authorization without another payment prompt. Pause for separate lyric review only when requested or when a consequential creative choice remains unresolved.
2. Decide only creative details that materially affect the result (language, genre/mood, tempo, instrumentation, arrangement, singing style, optional `gender`, optional `durationSeconds` in `120`–`300` integer seconds for a 2–5 minute target length or omit for Auto). Do not imitate a named living artist.
3. Put the music/vocal direction in `prompt` and the actual lyrics in `lyrics`—never duplicate lyrics in `prompt`.
4. Call `submit_music` with `generationType:"song"`, `lyrics`, optional `prompt`, optional `gender`, optional `durationSeconds` (`120`–`300` integer seconds for a 2–5 minute target length; omit for Auto), and a descriptive `name`—submit one song job by default (unless the user explicitly requests multiple variants), wait via `track_progress`, and report/place the completed asset as requested.

## Fit Music to the Cut

Fit an existing or generated track's source in-point, timeline placement, opening level, and ending to the actual cut and briefed sound cue:

- An independently editable BGM bed can move when picture changes; a locked master that drove generated video performance keeps its timing relationship (below).
- Lower volume or duck BGM under narration—never cover speech with loud music.
- Use waveform and time-local loudness evidence to locate entries, lifts, and tails; adjust trims, fades, and levels while preserving picture and linked ambience. Whole-track loudness does not establish local balance or a clean phrase ending. Listen to the composed cut (or report measured timing/levels honestly as unverified if listening is unavailable).

## Using Music to Drive Video Generation (MV / Beat-Synced Clips)

When dance, performance, or motion must land on a song's beats, lock the music track **before** generating dependent video clips (ordinary dramatic coverage does not need to wait for music):

1. Select a usable supplied track or generate and approve the song/instrumental first; track selection is not permission for extra songs.
2. Record the exact source-song interval and intended output interval for each music-dependent clip (compute frames from actual fps and duration).
3. Export the exact needed audio stretch (temporarily muting/soloing only as needed and always restoring prior track states afterward), verify its actual start and length, and register it with `push_asset` (`folder` set to the Music bin) to attach as a `refAudios` input in `video-gen`.
4. Keep the locked song master fixed during editing: adjust picture around the locked song rather than shifting a vocal master when an earlier clip changes length. If dance misses the beat, diagnose whether the excerpt, timeline placement, or generated motion is at fault before rerolling video.

## Standalone Sound Effects (`browse_library` → `submit_sound`)

- **Search the free Sound Effects library first**: call `browse_library` with the sound-effects category and a descriptive query, then place returned assets with `edit_item`.
- Use `submit_sound` (ElevenLabs SFX) only when the user explicitly asks for a generated/original sound or the library has no suitable match.
- **Tool limits**: `prompt` max 450 chars; `durationSeconds` 0.5–22 s (defaults to 4 s); optional `promptInfluence` (0–1, default 0.3) and `name`; no loop control exposed. Measure actual output audio length when exact placement matters.
- Describe the sound concretely—source, setting, and style (`"footsteps on a wooden floor in an empty room"`, `"cinematic whoosh"`, `"8-bit game coin"`).
- Prefer separate SFX tracks over fused `includeSfx:true` on Seed Audio 1.5 whenever individual cues need independent timing or level control.
