# Standard TTS, Voice Selection, Cloning & Delivery Controls

Read this reference when generating speech with Standard TTS (`submit_voice` with `voiceRef` alone), auditioning catalog voices, cloning a reusable voice (`manage_voice`), or directing expressive TTS/cloned-voice delivery. For Seed Audio 1.5 multimodal audio, read `seed-audio-1-5.md`.

## Standard TTS Workflow

1. Choose a concrete voice with the audition flow below. Every option comes from `manage_voice action="list" voiceType="all"` for the current request, with the target narration `language` and the conversation `locale`. Never build options from memory, translated names, filenames, or broad traits.
2. Submit with the chosen entry's `voiceRef` alone; never add `provider` or `voiceId` to it. (With Seed Audio 1.5, `voiceRef` may be paired with `provider:"seed-audio"` and `modelId:"seed-audio-1.5"` so the backend auto-resolves its reference audio.) Submit only entries whose `supportedUses` includes `tts`. The legacy `provider` + `voiceId` pair is only for a voice the host attached with those values; follow that attachment's hidden context.
3. `submit_voice` only creates an audio asset. Placing, replacing, trimming, and aligning it on the timeline is a separate step with timeline tools.
4. Keep standalone narration in one `submit_voice` call when it fits the selected model's per-request limit (ElevenLabs `eleven_multilingual_v2` / `eleven_v4`: 10,000 chars; `eleven_v3`: 5,000 chars; `eleven_flash_v2_5`: 40,000 chars). If the script exceeds the limit, split at sentence boundaries without dropping or rewriting text, keep the same voice/model, and deliver continuous narration when requested. Also split when the user asks for separate clips or a visual workflow needs them. Separate lines or sound effects for one step go together in one `submit_generation_batch` call (external MCP callers obtain user approval first).
5. Use only the controls in the chosen entry's `capabilities.supportedControls` and `capabilities.controls.models`; never infer support from a voice name or family. A cloned voice's empty list still takes delivery cues written in its text, so it stays a candidate for expressive requests. Never claim stable age, regional accent, pronunciation dictionary, or exact duration control.
6. **Japanese narration** (including a Chinese conversation asking for Japanese): list with `language="ja"` (never `other`) and `locale` set to the conversation language. Audition with the returned Japanese sample; `sampleLanguage` tells which language a sample actually speaks, so never relabel a Chinese or English sample as Japanese. Cloned voices keep their own sample language. For a chosen Doubao official voice, add `explicitLanguage:"ja"` when submitting. Keep returned voice names.

## TTS Model & Route Facts

- **Catalog authority**: Always read `modelGuidance` and `capabilities.controls.models` from the live `manage_voice` entry. Keep the default model (`eleven_multilingual_v2` for ElevenLabs) when it supports the request; select `eleven_v3` explicitly for official `audioTags` when advertised, and note that `eleven_v4` / `eleven_v4_turbo` do not accept numeric `speed`.
- **No native ElevenLabs speech-to-speech**: `submit_voice` exposes TTS and Seed Audio 1.5, not ElevenLabs's `/v1/speech-to-speech` endpoint; use Seed Audio 1.5 (`seed-audio-1-5.md`) for voice swaps, accent/emotion restyling, and timbre-locked re-voicing.
- **Cloned-voice route**: Saved cloned voices (`CustomVoice`) run on Fish Audio (with numeric `speed`, no pause-length or duration fields, and natural-language `[cue]` syntax in `text`) and can also be referenced directly by Seed Audio 1.5 via `voiceRef`/`customVoiceId`.

## Language and Pronunciation Confidence

Read the selected entry's `modelGuidance` and `capabilities.controls.models` from the current catalog. Explain known limitations for that voice/model and target language; missing language guidance means uncertainty, not proof of incompatibility or universal support. Catalog tags, sample language, and a successful job do not guarantee the requested language, accent, or pronunciation. Do not invent a static language allowlist or denylist.

When the language is unfamiliar or uncertain for the selected voice/model, a specific accent is requested, or the user reports a language or pronunciation failure, explain the uncertainty and offer one short sample (about 10 seconds) before generating or placing the full narration or batch. Generate that sample only with the user's authorization under the applicable payment rules in `SKILL.md`; never describe it as free. Use representative requested text with the same selected voice and model. Share the sample and wait for the user to listen and confirm the language, accent, and pronunciation before continuing. If rejected, stop and discuss the next authorized step; do not automatically retry or switch voices. Reuse an already accepted representative sample instead of charging for another. If the user explicitly chooses to proceed without a sample, disclose that quality remains unverified and respect their authorized scope.

Transcription can suggest the likely language and words, not prove accent or pronunciation quality. Sound levels do not establish listening. If you have not actually heard the audio, say which checks remain unverified rather than claim it sounds correct or natural.

## Voice Selection & Audition

When the user needs a new or swapped voice and has not chosen a concrete preset, treat broad words like "middle-aged male", "warm female", or "professional" as requirements for filtering candidate voices. Never build voice options from memory, translated names, filenames, or broad descriptions.

Use the user conversation language for the surrounding reply, `form-visual label`, `visual-option name`, `summary`, and `submit_label` (`Submit` / `提交` / `Enviar`). Use the target narration language only to choose the voice catalog.

1. Call `manage_voice action="list" voiceType="all"` with target narration `language`, user conversation `locale`, and explicit requirements (gender, age, tone, use case).
2. If no preset matches all explicit requirements, say there is no exact match and offer the closest supported presets with a clear caveat.
3. Keep returned ready cloned voices with previews first, followed by 2–4 matching returned official voices (keep the shortlist focused, typically 3–5 playable voices). Never drop the user's ready cloned voices because of their sample language, empty `supportedControls`, or missing official catalog tags; keep them eligible without promising language support or native pronunciation (use the confidence check above).
4. When the choice remains with the user, load `widget-forms` and render the combined voice selection for the active host below. Wait for the submitted choice. Under explicit delegation, select a suitable returned catalog entry and explain the reason (this does not replace cloning consent or paid approval).
5. Keep each option's type, submission ID, display label, preview URL, summary, and `voiceRef` tied to the same `manage_voice` entry in context. Only an existing voice option maps to a voice entry; clone and Other are branch actions, never voice IDs for TTS. Submit the selected entry's exact `voiceRef` directly.

### Built-in ChatCut Desktop / Web / Managed ACP Picker

On the embedded ChatCut audition surface, declare the native actions you want explicitly (`action="clone-voice"` and `action="open-voice-library"`) so the form shows exactly the entries this turn needs (or set `allow_more="false"` for a closed list); keep the shortlist focused (typically 3–5 playable voices). Do not use external host form tools in this runtime:

```html
<widget submit_label="Submit">
  <form-visual
    id="voiceId"
    label="For Chinese voiceover, I recommend a few voices to try:"
    required="true"
  >
    <visual-option
      value="<returned voiceId or customVoiceId>"
      name="<returned English name>"
      media="<returned sampleUrl or previewUrl>"
      media-kind="audio"
      summary="<returned English summary>"
    />
    <visual-option action="clone-voice" />
    <visual-option action="open-voice-library" />
  </form-visual>
</widget>
```

### External Codex / External Claude Audition Form

Every external voice recommendation or selection form must contain all three entries in the same single-choice group (even when the shortlist has only two candidates or already contains ready cloned voices):

1. Existing voice options with their current audition players: ready cloned voices first, followed by matching official candidates.
2. A label-only clone action (`clone_voice`, without audio): `Clone my voice` / `克隆我的音色` / `Clonar mi voz` (or `Clone another voice` / `克隆其他音色` / `Clonar otra voz` when a ready clone exists). Never filter out the clone entry by plan, slot count, free-trial status, or provider availability; creation preflight runs after the user chooses it.
3. An explicit `Other` / `其他` / `Otra` entry that opens free-text input.

Wait for the submitted choice. `clone_voice` enters the cloning flow on the next turn; `Other` refines requirements and refreshes audition unless it explicitly names a concrete voice or clone. Never treat `Other` text as an official voice ID or silently select a default.

- **External Codex**: Use `ask_followup_questions` with `type:"single"` and `variant:"voice"`, `id:"clone_voice"` (no `audioUrl`), and `id:"__other__"`. Pass each returned `previewUrl` verbatim as `audioUrl` (never prepend or reconstruct URLs). After submission, map the display name back to its entry and submit `voiceRef` without another confirmation.
- **External Claude**: Render `widget-forms`' combined voice-card recipe. Resolve each official `sampleMediaKey` through `widget-forms`' bundled `references/widget-media.json`; use a label-only card when absent and never process the original official sample URL. Keep ready custom voices as label-only choices and audition their runtime `previewUrl` through a supported host media surface or ChatCut. In Claude Code, use a unique provider-neutral localized display name as `data-value` (append `" (2)"` for duplicates), keep voice IDs only in context, and use an ephemeral DOM audio key.

## Voice Cloning (`manage_voice`)

A request to narrate in the user's own voice ("my own voice", "my cloned voice", or a workflow that clones when none is ready) is a concrete source choice, not a request for official options. Audition only the user's ready cloned voices with the host's clone entry below, or take the clone route directly when none is ready. Offer official voices only if the user declines cloning or asks for them. An unfamiliar language alone does not authorize switching away from the user's chosen voice; explain uncertainty and offer the short sample above.

When the user has already supplied or identified usable local audio or video in the current project for this cloning request, do not open the native flow or ask them to upload again. Resolve the source asset, call `manage_voice` with `voiceType:"custom"` and `action:"check-create-access"`, then collect only missing voice name, preview text, and explicit authorization through `widget-forms`. After authorization, call `manage_voice voiceType:"custom" action:"clone"` with that audio or video asset ID (plus `languageCode` when known). Desktop extracts the video's complete default audio track locally and uploads only audio; pass video directly without extracting or converting another audio asset. Detached timeline audio still references its original video asset. Timeline trims are not applied. Reference audio must be 10–180 seconds and ≤25 MiB after extraction (this size cap does not apply to the original video); never silently truncate out-of-range references.

### Built-in ChatCut Desktop / Managed ACP (No Reference Supplied Yet)

Do not collect the recording, name, preview copy, or authorization in chat. Explain briefly that ChatCut will open the native flow, then emit exactly one atomic tag on its own line:

```html
<clone-voice />
```

Immediately after the tag, add one short localized sentence asking the user to select the saved voice from the menu that opens, then send a message to continue (`保存后，在弹出的菜单中选择音色，再发消息给我继续。` / `After saving, select your voice from the menu that opens, then send me a message to continue.`), then stop and wait. The Desktop dialog owns recording/upload, 10 s–3 min validation, name, editable preview text, authorization, entitlement checks, cloning, playback comparison, retry, and saving. Saving opens the voice menu without attaching the voice to the draft; saving/previewing does not grant speech-generation permission.

### External Codex / External Claude Cloning

Reuse any reference supplied for this request. Before asking for missing inputs, call `manage_voice voiceType:"custom" action:"check-create-access"`. If blocked by plan or quota, explain and stop intake. Load `widget-forms` and collect only the missing voice name, editable preview text (1–100 Unicode characters; default localized suggestion `这是你的克隆音色，希望你喜欢这个效果。` / `This is your cloned voice. I hope you like the result.` / `Esta es tu voz clonada. Espero que te guste el resultado.`), and explicit consent (initially unselected: user owns or has permission to clone the voice and will not use it for impersonation, fraud, or unlawful purposes). Preserve user preview text verbatim; ask them to shorten overlong values. When no reference exists, ask for 10–180 s (recommend 30–60 s clean solo speech) via composer attachment, import with Desktop `push_asset`, and pass the returned asset ID (never a raw local path or URL). Submit `manage_voice` with `voiceType:"custom"`, `action:"clone"`, `sourceAssetId`, `name`, `previewText`, and `confirmedConsent:true`, let the user preview and decide whether to use or retry (free clone preview does not authorize final TTS).

A cloned-voice attachment or exact voice ID/ref resolves directly; a saved name resolves only when unique (ask if duplicated/ambiguous).

## Expressive Delivery Controls (Standard TTS & Cloned Voices)

- Use only controls listed in the chosen entry's `capabilities.supportedControls`. Controls guide delivery; pick a voice whose sample already fits, then use controls for moderate changes.
- Place text cues right before the short phrase they affect (prefer one clear cue at a transition over stacked/conflicting cues). Cues must describe how the voice sounds, never visual actions.
- Start pacing/pauses with punctuation and sentence structure; split into separate `submit_voice` calls when exact clip-level timing or independent retries matter. Listen before judging performance.
- **Official voices with `audioTags` (`eleven_v3`)**: Write inline bracket tags directly in `text`, e.g. `[happy]`, `[sad]`, `[angry]`, `[excited]`, `[curious]`, `[sarcastic]`, `[crying]`, `[thoughtful]`, `[surprised]`, `[whispers]`, `[laughs]`, `[sighs]`, `[exhales]`, `[inhales deeply]`, `[clears throat]`, `[slowly]`, `[pause]`, `[short pause]`, `[long pause]`, `[rushed]`, `[strong French accent]`, `[singing]`. SSML `<break>` tags are not supported. Combine with advertised `speed` (0.7–1.2) / `stability` (0–1) for overall delivery.
- **Official voices with emotion & direction controls (Doubao)**: Use only listed controls (speed, loudness, pitch, emotion + intensity, short natural-language `performancePrompt` such as `痛心但克制，语速稍慢，像新闻专题旁白` or `欢乐一点，像朋友介绍`, and supported target language/dialect).
- **Cloned voices (Fish Audio)**: Put natural-language cues in square brackets inside `text` (e.g. `[calm] 先别着急。[excited] 好消息是，我们已经找到解决办法了！`, `[whisper]`, `[laugh]`, `[sigh]`, `[gasp]`, `[pause]`, `[emphasis]`). Do not use `(parenthesis)` syntax or a separate `emotion` field. Keep default clone preview lines untagged unless the user added cues.
