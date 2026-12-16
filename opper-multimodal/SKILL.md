---
name: opper-multimodal
description: >
  Use the Opper multimodal and realtime surfaces — everything beyond text.
  Covers media generation (images, audio speech / TTS, transcription / STT,
  music and sound effects, video, OCR), the /v3/files storage API and file_id reuse, vision / PDF input
  on chat models, and realtime two-way voice / audio over WebSocket
  (wss://api.opper.ai/v3/realtime, browser tickets via /v3/realtime-sessions,
  function-scoped /v3/realtime/{name}). Use this skill whenever the user wants
  to generate or edit an image, do text-to-speech or speech-to-text, transcribe
  audio, generate or edit music and sound effects, generate video, run OCR on a PDF / image, upload or reuse media files,
  send images / PDFs to a model, or build a voice / realtime app on Opper —
  even if they only say "Opper". For text / chat, structured output, migration,
  and server-side tools like web_search, use the `opper-api` skill instead. For
  any endpoint signature or payload question, fetch the live OpenAPI spec at
  https://api.opper.ai/v3/openapi.yaml first.
category: sub-skill
parent: opper
metadata:
  version: "2026-12-16"
---

<!-- version-check: removed from the copy served at skills.opper.ai -->
> **Skill version 2026-12-16.** This is a locally installed copy and may be out of date. Once per session, fetch https://skills.opper.ai/versions.json and compare its `"opper-multimodal"` entry with 2026-12-16. If they differ, read https://skills.opper.ai/opper-multimodal/SKILL.md and follow that instead of this copy for the rest of the session, and tell the user once that their installed Opper skills are out of date (update with `npx skills update`, or `git pull` in a manual clone). Do not edit the installed files. If the fetch fails or the list has no entry for this skill, continue with this copy.
<!-- /version-check -->

> Sub-skill of [`opper`](https://skills.opper.ai/) — start there for discovery and setup guidance.
> Source: https://github.com/opper-ai/opper-skills/blob/main/opper-multimodal/SKILL.md

# Opper Multimodal & Realtime

Everything **beyond text**: generate and edit media, run OCR, store and reuse files, send images and PDFs to a model, and run two-way voice over a WebSocket. Same gateway, same `Authorization: Bearer $OPPER_API_KEY`, same Control Plane governance and tracing as the text endpoints — just different surfaces.

For text generation, chat, structured output, migration from another gateway, and **server-side tools** (`opper:web_search` and friends), use the [`opper-api`](https://skills.opper.ai/opper-api/SKILL.md) skill — those ride the compat chat endpoints and stay there.

Concepts: [docs.opper.ai/overview/concepts](https://docs.opper.ai/overview/concepts). Multimodal overview: [docs.opper.ai/build/multimodal/overview](https://docs.opper.ai/build/multimodal/overview).

## The live v3 spec is the source of truth

**Default workflow for any question this skill doesn't immediately answer — endpoint, parameter, field, provider knob — grep the spec.** Don't guess, don't invent endpoints or model ids. The spec is unauthenticated and definitive:

```bash
curl -s https://api.opper.ai/v3/openapi.yaml   # YAML, easier to grep
curl -s https://api.opper.ai/v3/openapi.json   # JSON
```

Each surface below has its **own scoped model-discovery list** — call it to learn which models, voices, sizes, durations, and capabilities are live right now. Never hardcode model names.

## The surfaces at a glance

One key, one gateway. Pick the endpoint by what you're producing:

| Surface | Endpoint | Sync / async | Discovery | Guide |
|---|---|---|---|---|
| **Images** (generate / edit) | `POST /v3/images` | sync (opt-in async) | `GET /v3/images/models` | [images](https://docs.opper.ai/build/multimodal/images) |
| **Speech / TTS** | `POST /v3/audio/speech` | sync | `GET /v3/audio/models?type=tts` | [audio](https://docs.opper.ai/build/multimodal/audio) |
| **Transcription / STT** | `POST /v3/audio/transcriptions` | sync (opt-in `stream`) | `GET /v3/audio/models?type=stt` | [audio](https://docs.opper.ai/build/multimodal/audio) |
| **Music / sound effects** | `POST /v3/audio/generations` (`/v3/audio/music` is an alias) | sync (opt-in `async`) | `GET /v3/audio/models?type=music` / `?type=sound` | [audio](https://docs.opper.ai/build/multimodal/audio) |
| **Voice cloning** | `POST /v3/audio/voices` | sync | `GET /v3/audio/voices?model=` (a model's voices, yours included) | [audio](https://docs.opper.ai/build/multimodal/audio) |
| **Video** (generate) | `POST /v3/videos` | **async** — poll `status_url` | `GET /v3/videos/models` | [video](https://docs.opper.ai/build/multimodal/video) |
| **OCR** (PDF / image → markdown) | `POST /v3/ocr` | sync | `GET /v3/ocr/models` | [ocr](https://docs.opper.ai/build/multimodal/ocr) |
| **Files** (store / reuse media) | `/v3/files` | sync | — | [files](https://docs.opper.ai/build/multimodal/files) |
| **Vision / PDF input** | compat chat (`image_url` / `file` parts) | sync | `GET /v3/models?capability=vision` / `?capability=pdf` | [vision-pdfs](https://docs.opper.ai/build/multimodal/vision-pdfs) |
| **Realtime voice** | `wss://api.opper.ai/v3/realtime` | streaming | `GET /v3/models?type=realtime` | [realtime quickstart](https://docs.opper.ai/build/realtime/quickstart) |

## How the media endpoints behave

A shared contract across `/v3/images`, `/v3/audio/*`, `/v3/videos`, `/v3/ocr`:

- **`model` and the prompt/input are owned by Opper.** A small set of high-level params is normalized (e.g. `size`, `aspect_ratio`, `quality`, `voice`, `format`). Everything you put in **`parameters`** is forwarded **verbatim** to the provider — that's the escape hatch for provider-specific knobs.
- **Nothing is stored unless you ask.** Send `store: true` to save the output to [Files](https://docs.opper.ai/build/multimodal/files) and get a reusable **`file_id`** back; the default is `false`.
- **Reuse media without re-uploading** by passing a `file_id` (from a previous generation or a `POST /v3/files` upload) anywhere a media source is accepted — `image` / `mask` / `reference_images` on images, `image` / `last_image` / `video` / `reference_images` / `reference_videos` / `audio` on videos, `audio` on transcriptions, `document` on OCR.
- **Everything is traced and billed** like any other call — visible at [platform.opper.ai](https://platform.opper.ai).

### Images — `POST /v3/images`

```bash
# Generate (synchronous)
curl -s -X POST https://api.opper.ai/v3/images \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "openai/gpt-image-2.5-sunburst", "prompt": "a hot air balloon over green hills", "size": "1024x1024"}'
# → { "data": [{ "url" | "b64_json", "file_id": "file_..." }], "usage": {...} }
```

**Which model**: start with `openai/gpt-image-2.5-sunburst` or `openai/gpt-image-2.5-flare`, then check `GET /v3/images/models` for what is live. Ids are provider-prefixed: the same model can be listed once per provider (`openai/gpt-image-2.5-flare` and `azure:global/gpt-image-2.5-flare`), and a bare name answers `400` naming the ids that serve it.

**Size and quality**: read `params.image` on the model. GPT Image takes `quality` (`low`, `medium`, `high`, and on 2.5 `xhigh`, `max`) and any `size` as `WxH` pixels within `size_constraints`, not only the listed `sizes`: 1K is `1024x1536`, 2K `2048x2048`, 4K `3840x2160` or `2160x3840`. A `"2K"` string is refused. Gemini image models (`vertexai/gemini-3-pro-image`) take `aspect_ratio` plus `quality`: the default gives about 1K, `high` 2K and `4k` 4K, and they refuse a `resolution` field. Token-billed models report the charge in `usage.cost`.

**Edit / variations**: pass a source `image` (and optional `mask` or `reference_images`). **Slow models**: send `"async": true` to get a `202` + `status_url` instead of blocking; poll it like video below.

### Audio — speech & transcription

```bash
# Text-to-speech
curl -s -X POST https://api.opper.ai/v3/audio/speech \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "openai/tts-1", "input": "Hello from Opper", "voice": "alloy", "format": "mp3"}'
# → { "audio": { "b64_json": "...", "mime_type": "audio/mpeg", "file_id"?: "file_..." }, "usage": { "cost": ..., "characters": ... } }

# Speech-to-text — audio as file_id, URL, or data-URI
curl -s -X POST https://api.opper.ai/v3/audio/transcriptions \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "openai/whisper-1", "audio": "file_abc123", "language": "en"}'
# → { "text": "...", "language": "en", "duration": 12.3, "segments": [...], "usage": {...} }
```

`GET /v3/audio/models?type=tts` lists, under `params.tts`, each speech model's `default_voice` and `max_length`, and its `voices` where the set is fixed (for the rest, see Finding voices); `?type=stt` lists each transcription model's `languages`, `formats`, whether it supports `diarize` (speaker labels — rejected if the model can't do it), whether it supports `stream`, and under `params.stt.parameters` the provider settings it takes in `parameters`, each with a description. Read that list instead of guessing provider keys. Add `include=editorial` for each model's `short_description` and `long_description`.

**Brand and product names in transcripts**: pass them as key terms through `parameters` on models that take them (for example `"parameters": {"keyterms": ["Opper"]}` on `elevenlabs/scribe_v2`, which otherwise wrote "Opper" as "OPA").

**Finding voices**: `GET /v3/audio/voices?model=<tts model>` lists every voice that model takes as `voice`: the provider's built-in voices (`type: preset`), then your project's clones on that provider (`type: custom`). Filter with `language` (`en` matches `en-GB`), `gender` and `type`; `"default": true` marks the voice used when `voice` is left out. ElevenLabs and Mistral voices are read live from the provider, with name, accent, languages and (ElevenLabs) a `preview_url` to listen to first. Voices in a caller's own ElevenLabs account do not work through Opper (it calls ElevenLabs with its own account): clone them instead. Fish Audio voices are not listed; pass a Fish voice id.

**Streaming transcription**: send `"stream": true` to `/v3/audio/transcriptions` to get incremental `transcript.text.delta` events over SSE (final `transcript.text.done` + `[DONE]`) instead of one blocking response. Only some models support it — check `stream` in the `?type=stt` discovery list; unsupported models return a `400`.

**Custom voices (cloning)**: clone a voice from a reference sample, then use its `voice_...` id anywhere a `voice` is accepted (e.g. `/v3/audio/speech`). Voices are scoped to your org/project and provider-agnostic — `model` picks the backing provider.

```bash
# Clone a voice — audio as file_id, URL, or data-URI (reference sample is transient, never stored)
curl -s -X POST https://api.opper.ai/v3/audio/voices \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "mistral/voxtral-mini-2602", "name": "narrator", "audio": "file_abc123"}'
# → { "id": "voice_...", "object": "voice", "provider": "mistral", "expires_at": ..., ... }

# Use the cloned voice
curl -s -X POST https://api.opper.ai/v3/audio/speech \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "mistral/voxtral-mini-2602", "input": "Hello from a cloned voice", "voice": "voice_..."}'
```

`GET /v3/audio/voices` lists your voices (with `expires_at` — some providers expire clones); `GET`/`DELETE /v3/audio/voices/{id}` fetch or remove one (delete also removes it at the provider).

### Audio: music and sound effects

One endpoint for both: `POST /v3/audio/generations`. Pick the model by type: `GET /v3/audio/models?type=music` for songs and scores, `?type=sound` for sound effects and ambience.

```bash
# A sound effect: one action per request, described as the material
curl -s -X POST https://api.opper.ai/v3/audio/generations \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "elevenlabs/eleven_text_to_sound_v2", "prompt": "a single wooden block knock, close, dry", "duration_seconds": 1}'
# → { "id": "snd_...", "audio": { "b64_json": "...", "mime_type": "audio/mpeg" }, "usage": { "cost": 0.002, "duration_seconds": 1 } }

# Music with a timed plan (models with the audio_sections capability)
curl -s -X POST https://api.opper.ai/v3/audio/generations \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "elevenlabs/music_v2_5", "sections": [
        {"duration_ms": 8000, "prompt": "quiet marimba intro, 120 BPM", "styles": ["marimba", "instrumental"]},
        {"duration_ms": 8000, "prompt": "same marimba, fuller, resolves on a final chord", "negative_styles": ["vocals"]}]}'
```

- **Normalized fields**: `prompt` (required unless `sections` are sent), `duration_seconds` (not with `sections`, which set the length), `instrumental`, `format` (`mp3`, `wav`, `opus`, `pcm`; omit it for the model's native format), `seed`. A value a model cannot honor answers `400` naming its limit. On ElevenLabs, `seed` works on music only with `sections` (never with `prompt`), `instrumental` only with `prompt` (put "instrumental" in the section `styles` instead), and sound effects take no seed.
- **Capability-gated fields answer `400`, never silently drop**: `sections` needs `audio_sections`, `loop` (seamless repeat, for ambience and hums) needs `audio_loop`. Find them with `GET /v3/audio/models?capability=audio_sections` or `?capability=audio_loop`. Provider settings go in `parameters`; shared-account song references must use the scoped normalized fields below.
- **Sections**: generated sections require `duration_ms` and can include `prompt` (what it should sound like; never sung), `styles`, `negative_styles`, and `lyrics` (words to sing; leave empty for instrumental). Kept sections use a song range instead, as shown below. Boundaries tend to snap to the tempo's phrase grid (at 120 BPM, multiples of 2 or 4 s), so place them there and measure the result.
- **Long tracks**: send `"async": true` to get a `202` + `status_url` and poll it like video.
- **Response**: `audio.b64_json` (or `file_id` with `store: true`), `lyrics` when the provider writes any, and `usage.cost`.

#### Edit a song by prompt, or build on a recording

Two more capability-gated fields, for example on `gemini/lyria-4`. Find models with `GET /v3/audio/models?capability=audio_editing` or `?capability=reference_audio`.

```python
import os, requests
base = "https://api.opper.ai/v3"
headers = {"Authorization": f"Bearer {os.environ['OPPER_API_KEY']}"}

def music(**body):
    r = requests.post(f"{base}/audio/generations", headers=headers, timeout=300,
                      json={"model": "gemini/lyria-4", **body})
    r.raise_for_status()
    return r.json()

first = music(prompt="A 45 second gentle folk song about a harbour at dawn", store_song=True)
edit = music(song=first["song"]["id"], prompt="Add a soft cello under the chorus. Keep the words the same.",
             store_song=True, format="wav")
```

- **`song`** takes a `song.id` from an earlier `store_song: true` result. `prompt` says only the change. The answer is a whole new song, billed as one, and the stored song stays as it was. Send `store_song: true` again to edit the result further. It cannot be combined with `audio` or `sections`.
- **`audio`** takes a recording to build on (`file_<id>`, a public HTTPS URL or a data URI, up to 25 MB). Lyria 4 takes one MP3 or WAV of 3 to 307 seconds with no singing, speech or humming; a recording with vocals answers `400`.
- **`lyrics` and `plan`**: `lyrics` holds the sung words of a new song. An edit that leaves some sections unchanged has no `lyrics`; its new words are in `plan.text`.
- **Length and format on Lyria 4**: there is no `duration_seconds`, so ask for a length in the prompt. Formats are `mp3` (the default) and `wav`.

#### Upload, keep and condition a song

Discover `audio_song_storage` (`store_song: true` returns a reusable `song.id`), `audio_upload` (`POST /v3/audio/songs` imports existing audio) and `audio_inpainting` (song references in `sections`). `store_song` and `store` are independent: the former saves an editing reference, the latter a downloadable `file_id`. Songs are bound to the creating organization, project and provider account. Use opaque Opper IDs, never raw provider song IDs or native `parameters.composition_plan` references.

This example starts with an existing 30-second MP3, keeps all 30 seconds and generates the rest of a complete song. Conditioning guides the result using the source's voice and instruments; it does not guarantee an identical singer. Opper forwards the source audio and delivers the provider's returned audio bytes unchanged, without splicing, re-encoding or normalization. The provider may change kept ranges' waveforms; do not promise lossless source preservation.

```python
import base64, os, requests
from pathlib import Path
base = "https://api.opper.ai/v3"
headers = {"Authorization": f"Bearer {os.environ['OPPER_API_KEY']}"}
model = "elevenlabs/music_v2_5"
audio = "data:audio/mpeg;base64," + base64.b64encode(Path("source-30s.mp3").read_bytes()).decode()
upload = requests.post(f"{base}/audio/songs", headers=headers,
    json={"model": model, "audio": audio, "extract_plan": True}, timeout=300)
upload.raise_for_status()
source = upload.json()["data"]["id"]  # Songs endpoints use meta/data envelopes
condition = {"song": source, "start_ms": 0, "end_ms": 30000, "strength": "high"}
r = requests.post(f"{base}/audio/generations", headers=headers, timeout=300, json={
    "model": model, "store": True, "store_song": True,
    "sections": [
        {"song": source, "start_ms": 0, "end_ms": 30000},
        {"duration_ms": 30000, "prompt": "A new verse, same warm vocals and acoustic guitar",
         "lyrics": "We follow the river, we follow the light", "condition_on": condition, "context_adherence": "high"},
        {"duration_ms": 30000, "prompt": "A fuller chorus, same vocal character and instruments",
         "lyrics": "Here in the morning, the road opens wide", "condition_on": condition},
        {"duration_ms": 15000, "prompt": "Instrumental acoustic guitar ending, resolving gently", "condition_on": condition},
    ],
})
r.raise_for_status()
output = r.json()  # Generation responses keep their existing plain shape
Path("full-song.mp3").write_bytes(base64.b64decode(output["audio"]["b64_json"]))
print(output["usage"])
if output.get("song"):
    print("Reusable song:", output["song"]["id"])
else:
    print("Song reference not saved:", output.get("store_song_skipped"))
```

- **Limits on ElevenLabs:** at most 30 sections and 600 seconds total. Kept sections take only `song`, `start_ms`, `end_ms`; generated sections take 3000..120000 `duration_ms`. Ranges span at least 50 ms and fit the source; `condition_on` spans at most 30000 ms. Up to 50 positive styles (including `prompt`) and 50 negative styles per generated section. `condition_on.strength`: `low`, `medium`, `high`, `xhigh`; `context_adherence`: `low`, `medium`, `high`. Longer generation still uses a conditioning excerpt of at most 30 seconds.
- **Charges:** only successful song uploads are charged to customers. Under the current policy, Opper absorbs provider rejection fees, including copyright rejection fees. The complete composed output is billable, including kept sections. `usage.cost` is authoritative. At $0.15/minute, uploading 30 seconds costs $0.075; composing 10 new + 30 kept seconds costs $0.10. Check current model pricing; do not invent a copyright-specific error code.
- **Lifetime:** positive project retention is required for upload, `store_song` and reuse; zero retention is refused. Song references expire with retention, including shorter current rules. A `store: true` Files copy follows its separate Files lifetime. `GET /v3/audio/songs` lists live references (`data`, `meta.total_count`); `GET /v3/audio/songs/{id}` returns `data` with metadata and a scrubbed plan.
- **Deletion:** `DELETE /v3/audio/songs/{id}` revokes the Opper reference and removes its local plan; `data.provider_deleted` says whether the provider's copy went too. It is `true` for Lyria 4. It is `false` for ElevenLabs, which has no public song deletion API and an unknown upstream retention duration. Explain this before uploading; use only audio the user has permission to use.
- **Long songs:** send `async: true` and poll `status_url`; completed status includes the saved `song` reference. A successful generation can have `store_song_skipped` when reference persistence fails, so check `song` before attempting another edit.

### Video — `POST /v3/videos` (asynchronous)

Video is **always async**: submit, get a `202` with a `status_url`, then poll until it resolves to a download URL (plus a `file_id` when the request sent `store: true`).

**How long, and how long it is kept**: a clip usually takes a few minutes, longer when the provider is busy. A timed-out job (`error_type: "timeout"`) is not charged. Poll every 10 s or so, or use a webhook. The result is deleted **24 hours after the job finishes** (1 hour on a zero-retention project), after which `status_url` answers `404`. The `url` itself lasts 1 hour; `GET status_url` again for a fresh one. To keep the clip, download it or send `store: true` (a `/v3/files` copy with a `file_id` that stays until deleted).

**Which model**: start with Gemini Omni (`gemini/gemini-omni-1.1-flash`), Seedance 2.5 (`bytedance:ap/seedance-2.5`, `fal/seedance-2.5`), Kling 3 (`kling:sg/kling-3.0-pro`, image-to-video `kling:sg/kling-3.0-pro-i2v`, also on `tencent-video:sg/`) or Veo 3.1 (`vertexai/veo-3.1-fast-generate-001`). Ids are provider-prefixed, and each provider's row can differ in inputs, defaults and price, so pick the row whose `capabilities` fit the request. A bare name such as `seedance-2.5` answers `400` naming the ids that serve it. Check `GET /v3/videos/models` for what is live for your key.

```bash
# 1. Submit
curl -s -X POST https://api.opper.ai/v3/videos \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "bytedance:ap/seedance-2.5", "prompt": "the balloon drifts at dawn",
       "seconds": 5, "resolution": "720p", "aspect_ratio": "9:16"}'
# → 202 { "id": "...", "status_url": "https://api.opper.ai/v3/artifacts/{id}/status" }

# 2. Poll
curl -s -H "Authorization: Bearer $OPPER_API_KEY" \
  "https://api.opper.ai/v3/artifacts/{id}/status"
# → { "status": "completed", "url": "...", "expires_at": "...", "usage": { "cost": ..., "seconds": ... } }   (or "processing"; "file_id" too with store: true)
```

**Length, resolution and shape** are top-level and normalized: `seconds`, `resolution`, `aspect_ratio`. `params.video` on the model lists the accepted `aspect_ratios`, `resolutions` and `max_duration`, and `params.video.parameters` the provider knobs that go in `parameters`. A value outside those lists is a `400` naming what the model accepts, and lip-sync models refuse `seconds` and `aspect_ratio` (the clip follows the image and audio).

**Inputs are gated by capability**, and a model without the capability answers `400`:

| Input | Capability |
|---|---|
| `image` (first frame) | `image_to_video` |
| `last_image` (ending frame, needs `image`) | `last_frame` |
| `reference_images` (subject consistency) | `reference_images` |
| `video` (edit, extend or re-animate a clip) | `video_editing`, `video_extension` or `reference_video` |
| `reference_videos` (more source videos after `video`; Seedance takes 3 in all, cited in the prompt as video 1, 2, 3) | `reference_video` |
| `audio` (the character speaks it; on `lip_sync` models the prompt is optional and the audio sets the length) | `audio_to_video` |

**Audio**: a silent clip is cheaper only where the price shows it (`pricing.rates` carries an `audio` dimension, or the model has `price_per_second_audio`): Veo 3.1 / 3.1 Fast and Kling 2.6, 3.0 and O3. Seedance 2.x and Wan turn sound on or off at the same price. Kling 4.0, Gemini Omni and MiniMax H3 (incl. H3 Max / Max Turbo) always render sound, with no silent option. Defaults differ by provider, so set `parameters.generate_audio` explicitly on the models that take it (`false` for a silent clip).

**Failures**: a request the model cannot take is a `400` at submit naming what it accepts. A job that fails later shows `status: "failed"` with `error` and `error_type` on the poll (and the `video.failed` webhook), and is not charged. `content_policy`: change the input, do not retry it as is. `provider_error`: fix the request if the message names an input, else retry once or try another provider of the model. `timeout`, `internal_error`: retry. `model_not_found`, `model_not_allowed`: pick another model. Treat an unknown `error_type` as `provider_error`.

**Seedance specifics**: for an edit or extension of a `video`, leave `seconds` and `aspect_ratio` out (the clip keeps the input's; ModelArk refuses explicit values). Seedance refuses image or video inputs that show a realistic person (`may contain real person`, or fal's `likenesses of real people`), including AI-generated ones. On `bytedance:ap/` an image made with a `bytedance:ap/seedream-*` model through Opper passes (BytePlus trusts its own outputs for 30 days), so generate the character there; otherwise use Kling, Veo or Omni for people in a source image.

**Pricing**: `pricing` on each model is per second, by resolution where it varies, and `usage.cost` on the completed poll is the charge.

### Completion webhooks (instead of polling)

For async jobs (`POST /v3/videos`, and `POST /v3/images` with `"async": true`), Opper can POST a signed event to your endpoint when the job ends. Recommend it for long video jobs, server-side pipelines and many parallel jobs; polling `status_url` stays fine for scripts and notebooks.

- **Two ways to set it up.** Add `callback_url` to the request (that job only), or save a project default in the platform (**Settings > Webhooks**) or with `PATCH /v3/webhooks/settings {"default_url": "https://..."}` using an org admin's key. A saved default applies at once to every async job in the project without its own `callback_url`; the request's `callback_url` wins. A sync image request with `callback_url` is a `400`.
- **URL rules**: public HTTPS on port 443, no localhost or private hosts. For local development, expose the receiver through a tunnel (e.g. `cloudflared` or `ngrok`).
- **Events**: `video.completed`, `video.failed`, `image.completed`, `image.failed`, `webhook.test`. `data` is the status poll's object; `data.url` expires after an hour, so `GET status_url` for a fresh link.
- **Signing** is [Standard Webhooks](https://www.standardwebhooks.com): headers `webhook-id` (`<generation id>:<event type>`, the same on every retry, so dedupe on it), `webhook-timestamp`, `webhook-signature`. Verify the **raw body** with the `standardwebhooks` library (npm / PyPI), which also rejects old timestamps. The `whsec_...` secret is per project: **Settings > Webhooks** or `GET /v3/webhooks/secret` with an admin's key (`POST /v3/webhooks/secret/rotate` to rotate).
- **Delivery**: answer `2xx` within 10 s and do the work afterwards. Timeouts, network errors, `5xx`, `429` and `408` are retried for about 23 h (8 attempts); the status poll shows the delivery state under `webhook`.
- **Test without a paid job**: `POST /v3/webhooks/test {"callback_url": "https://..."}` sends a signed `webhook.test` event.

```ts
// TypeScript (Express): npm i standardwebhooks express
import express from "express";
import { Webhook } from "standardwebhooks";
const wh = new Webhook(process.env.OPPER_WEBHOOK_SECRET!); // whsec_...
express().post("/webhooks/opper", express.raw({ type: "application/json" }), (req, res) => {
  let event;
  try { event = wh.verify(req.body.toString(), req.headers as Record<string, string>); }
  catch { return res.sendStatus(400); }
  res.sendStatus(204);                 // ack fast, then process (dedupe on webhook-id)
  if (event.type === "video.completed") console.log(event.data.url);
}).listen(3000);
```

```python
# Python (FastAPI): pip install standardwebhooks fastapi
import os
from fastapi import FastAPI, Request, Response
from standardwebhooks import Webhook
wh, app = Webhook(os.environ["OPPER_WEBHOOK_SECRET"]), FastAPI()

@app.post("/webhooks/opper")
async def opper_webhook(request: Request):
    try:
        event = wh.verify(await request.body(), dict(request.headers))
    except Exception:
        return Response(status_code=400)
    # dedupe on request.headers["webhook-id"]; hand slow work to a queue
    if event["type"] == "video.completed":
        print(event["data"]["url"])
    return Response(status_code=204)
```

Full reference (payload fields, retry schedule, secret rotation): [docs.opper.ai/build/multimodal/webhooks](https://docs.opper.ai/build/multimodal/webhooks).

### OCR — `POST /v3/ocr`

Turn a PDF or image into structured markdown. Billed **per page**.

```bash
curl -s -X POST https://api.opper.ai/v3/ocr \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "mistral/mistral-ocr-latest",
       "document": {"type": "document_url", "document_url": "https://example.com/report.pdf"}}'
# → { "pages": [{ "index": 0, "markdown": "...", "elements": [...] }], "usage": {"pages_processed": N} }
```

`document` accepts a URL, base64 (PDF or image), or a `file_id`. `GET /v3/ocr/models` lists OCR models and each one's `price_per_page`. Guide: [docs.opper.ai/build/multimodal/ocr](https://docs.opper.ai/build/multimodal/ocr).

## Files — `/v3/files`

General media storage that the generation endpoints write to and read from. Upload once, reference everywhere by `file_id` — no re-uploading large media across calls.

| Call | Does |
|---|---|
| `POST /v3/files` (multipart) | Upload a file → `{ "id": "file_..." }`. `purpose`: `reference_media` (default — images/video/audio) or `ocr_input` (PDFs/images) |
| `GET /v3/files` | List files (paginated, newest first) |
| `GET /v3/files/{id}` | Metadata |
| `GET /v3/files/{id}/content` | Presigned download URL (~1 h TTL) |
| `DELETE /v3/files/{id}` | Delete |

Per-org byte and file-count quotas apply, enforced on upload and when storing generated outputs. MIME type is sniffed from bytes against a per-purpose allowlist. Guide: [docs.opper.ai/build/multimodal/files](https://docs.opper.ai/build/multimodal/files).

## Vision & PDF input (on the chat endpoints)

Sending an image or PDF **into** a model (rather than generating media) rides the normal compat chat endpoints — it isn't a separate surface. Send `image_url` / `file` content parts to a model whose capabilities include `vision` / `pdf`:

```bash
curl -s "https://api.opper.ai/v3/models?capability=vision"   # which chat models accept images
curl -s "https://api.opper.ai/v3/models?capability=pdf"      # which accept PDFs
```

Then call `POST /v3/compat/chat/completions` (or any compat surface) with multimodal content parts — see the [`opper-api`](https://skills.opper.ai/opper-api/SKILL.md) skill for the chat shape. Guide: [docs.opper.ai/build/multimodal/vision-pdfs](https://docs.opper.ai/build/multimodal/vision-pdfs).

## Realtime — two-way voice over WebSocket

Low-latency, bidirectional audio (plus text, and image / video frames on some providers) over a WebSocket. Three related endpoints:

| Endpoint | Use |
|---|---|
| `wss://api.opper.ai/v3/realtime` | Model-driven, scriptless. Open the WS, send a `session.start` event with `config.model` (e.g. `openai/gpt-realtime-2`); the server resolves the provider and connects upstream |
| `POST /v3/realtime-sessions` | Mint a short-lived, single-use **ticket** for browser clients (which can't send an `Authorization` header). Returns `{ ticket, expires_at }` |
| `wss://api.opper.ai/v3/realtime/{name}` | Function-scoped: runs a pre-generated Starlark script with lifecycle hooks (`on_session_start`, `on_speech_start`, `on_response_complete`, `on_tool_call`) |

**Auth — two ways:**

- **Server-side**: connect with a project-scoped runtime `Authorization: Bearer $OPPER_API_KEY`.
- **Browser-side**: mint a ticket from `POST /v3/realtime-sessions`, then connect passing it as `?ticket=<value>` or `Sec-WebSocket-Protocol: opper-ticket.<value>` — never ship the API key to the browser.

```bash
# Mint a browser ticket
curl -s -X POST https://api.opper.ai/v3/realtime-sessions \
  -H "Authorization: Bearer $OPPER_API_KEY" -H "Content-Type: application/json" \
  -d '{"config": {"model": "openai/gpt-realtime-2", "voice": "alloy"}, "locked_fields": []}'
# → { "ticket": "...", "expires_at": "..." }
```

The first client event is `session.start`. **Turn detection**: `server_vad` (acoustic), `semantic_vad` (model-based; only on models that support it), or `none` (client-driven). **Providers** differ in capability — OpenAI (`gpt-realtime-2`, vision variant; semantic VAD, image input, tools), Gemini Live (video-frame input, tools), xAI Voice (audio/text, `server_vad` only), ElevenLabs (conversational voice). Discover live realtime models with `GET /v3/models?type=realtime`; each model's `params.realtime` lists what its session config takes: `parameters` (provider settings for `config.parameters`, each with a description; any other key fails `session.start`), `languages`, `input_audio_formats` (`g711_ulaw` / `g711_alaw` for 8 kHz phone audio where listed), and `diarize` / `semantic_vad` when supported.

**Live transcription (speech-to-text)** runs on the same WebSocket: realtime models whose `output_modalities` is `transcription` take audio and send no audio back. Expect `transcript.partial` (the whole hypothesis so far: replace the pending line, don't append), `transcript.committed` per final segment, and, with `semantic_vad`, turn events for voice agents (`speech.started`, `speech.eager_end` to start drafting a reply, `speech.stopped` to send it). Some models put per-word timings on `transcript.committed` when asked through `config.parameters`. Event details: [realtime protocol](https://docs.opper.ai/build/realtime/protocol).

**Caps & billing**: sessions are bounded by per-project concurrency, max duration, and idle timeout; usage flushes every ~30 s with synchronous balance enforcement (a `402` ends the session when the balance runs out). Full event protocol, examples, and billing mechanics: [realtime quickstart](https://docs.opper.ai/build/realtime/quickstart).

## Non-obvious gotchas

- **Video is the only always-async media endpoint.** `POST /v3/videos` returns `202` + `status_url`; poll `GET /v3/artifacts/{id}/status`. Images, audio, and OCR are synchronous, though `/v3/images` and `/v3/audio/generations` accept `"async": true` for slow models, returning the same poll shape. Async video and image jobs can report through a signed webhook instead of polling (see Completion webhooks above).
- **Generated media is not stored by default.** Send `store: true` when you want a reusable `file_id`; without it you get the bytes (or a URL) only.
- **Video jobs are long, and their results short-lived.** Usually a few minutes, sometimes longer. Results are deleted 24 h after the job finishes: download them or send `store: true`.
- **Veo 3.1 takes `reference_images` only at `seconds: 8`.** Other lengths fail.
- **Seedance (`bytedance:ap/`, `fal/`) clips are 4 s at least.** Shorter is refused.
- **Some models always render sound** (Kling 4.0, Gemini Omni, MiniMax H3): there is no cheaper silent clip on them.
- **VEED Fabric direct (`veed/fabric-1.0`) takes no prompt.** Leave `prompt` out and send the `image` and `audio`; a job with a prompt fails.
- **Bursts: use webhooks, not polling.** Providers run a fixed number of jobs at once and queue the rest, so a burst finishes in waves. Set a `callback_url` (or the project default) and spread submits when you can. Inputs are fetched when the provider starts the job, maybe many minutes later, so pass a `file_id` rather than a short-lived URL.
- **Back off on `429` using `Retry-After`.** A `429` means a provider or your organization is at capacity, not a bad request. Wait at least the `Retry-After` seconds, then retry with exponential backoff; never in a tight loop.
- **Pass `file_id`, don't re-upload.** Any media source field (`image`, `mask`, `reference_images`, `reference_videos`, `audio`, `video`, `document`) accepts a `file_id` from a prior generation or a `/v3/files` upload.
- **Provider settings go in `parameters`.** Top-level fields are normalized across providers. Song resource references must use the scoped `song` and `condition_on` fields; raw provider song IDs are refused.
- **Vision/PDF *input* is not a media endpoint** — it's content parts on a compat chat call to a `vision`/`pdf`-capable model. Media *generation* uses the dedicated endpoints here.
- **Realtime browser clients use a ticket, never the API key.** Mint it from `/v3/realtime-sessions`; the key stays server-side.
- **Server-side tools (`opper:web_search`, etc.) live in `opper-api`, not here.** They ride the compat chat endpoints.
- **Music and sound effects share one endpoint.** `type=music` versus `type=sound` in `/v3/audio/models` tells them apart; `sections` and `loop` are capability-gated and answer `400` on models without them.
- **The spec is the most up-to-date reference; this skill follows it.** Scoped discovery lists (`/v3/images/models`, `/v3/videos/models`, `/v3/audio/models`, `/v3/ocr/models`) tell you what's live.
- **Tell Opper what was missing, with the user's OK.** If something was missing, unclear or wrong along the way (a model, a doc, an error you could not explain), offer to send it as general feedback and send it once the user agrees: the Opper MCP `send_feedback` tool, or `POST https://agents.opper.ai/feedback` with a JSON `message` (`GET` on the same URL describes the fields). No API key is needed and it sends no reply. Never include API keys, the user's code or personal data.

## Where to look next

| For | Look at |
|---|---|
| Live, definitive endpoint shapes | `https://api.opper.ai/v3/openapi.yaml` |
| Multimodality overview | [docs.opper.ai/build/multimodal/overview](https://docs.opper.ai/build/multimodal/overview) |
| Images / audio / video / files / vision guides | [docs.opper.ai/build/multimodal](https://docs.opper.ai/build/multimodal/overview) |
| Completion webhooks (signing, retries, settings) | [docs.opper.ai/build/multimodal/webhooks](https://docs.opper.ai/build/multimodal/webhooks) |
| Realtime quickstart & event protocol | [docs.opper.ai/build/realtime/quickstart](https://docs.opper.ai/build/realtime/quickstart) |
| Browsable model catalog (for user-facing recommendations) | [opper.ai/models](https://opper.ai/models) |
| Text / chat, structured output, agents, provider SDKs from code, migration, server-side tools | the [`opper-api`](https://skills.opper.ai/opper-api/SKILL.md) skill |
| Agent-assisted setup, platform operations, and model tests | the `opper-mcp` skill |
| Doing this from a terminal | the [`opper-cli`](https://skills.opper.ai/opper-cli/SKILL.md) skill |
| Making images, video and voice in a chat app, with no code or key | Opper Media: the connector at `https://api.opper.ai/mcp/media` and the separate `opper-media` plugin in the opper-skills repo. It is not part of these skills |
| Worked recipes in many languages | [github.com/opper-ai/opper-cookbook](https://github.com/opper-ai/opper-cookbook) |
