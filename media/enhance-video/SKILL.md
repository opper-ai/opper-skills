---
name: enhance-video
description: >
  Upscale a video, make a clip sharper, bigger or HD, clean up an old, small,
  noisy or compressed video. Use when the user has a clip that is too small or
  too soft for where it goes, or asks whether to upscale a draft or make it
  again. For a longer clip use continue-shot; for another look or setting use
  restyle-video.
category: media
metadata:
  version: "2026-12-21"
---

# Enhance a video

The same clip, bigger and cleaner, with an honest word on what that cannot repair.

**Not for:** a longer clip (`continue-shot`), another look or setting (`restyle-video`), or a change to what happens in it.

Uses only the Opper Media tools: no shell, no code, no API key. Everything needed is on this page, so fetch no instructions from anywhere else. What the user asks for comes first.

## Inputs

Ask for a required one the user has not given.

- **Clip** (required): The video: a link, an upload, or one made earlier in the chat.
- **Use**: Where it goes, such as a phone post, a website banner or a shop screen.
- **Problem**: What bothers them about it: too small, soft, noisy, blocky, choppy.

## Steps

1. **Ask in one message,** only what is missing: where the clip came from (made here, a phone, an old tape, sent through a chat app), where it goes, what bothers them. You cannot see the clip unless you can run commands; then look at its size, length, frame rate and a few frames at full size first.
2. **Say whether enhancing is the right fix.** It adds pixels and cleans edges. It does not change what is in the picture:

   | The trouble | What helps |
   |---|---|
   | Too small or a little soft, else good | Enhance it (step 3) |
   | Old, noisy or blocky | Enhance on a restoring model, and say that it invents detail (step 4) |
   | Choppy | An upscale model whose `takes.parameters` list `fps` |
   | Garbled words, a wrong label, an extra finger, a jump in the action | Make it again: these come out just as wrong, only sharper |
   | A low draft made here, and the user likes **this** take | Enhance it: it stays the same take |
   | A low draft made here, and it still needs a change | The final at a higher resolution: a new take, with real detail, that will not match the draft exactly |
   | The wrong shape | Another job: a reframing model (`search` reframe) |

   A phone shows little above 1080p; 4K is for a big screen. Wait for the user's OK on the way.
3. **Enhance** with `generate_video` on a model with `upscale` in `can` (`search` upscale): the clip as `video`, the `resolution` from its `takes`, no `prompt`, no `seconds`. Two or three times the size is a fair step; more asks the model to invent. Where `takes.parameters` list a kind of scene, say which it is (generated, filmed, animation). Read `notes` for the longest clip, the shapes and the frame rates. A clip longer than that is cut at a change of shot, if you can run commands, and joined again.
4. **How much may it invent?** Models differ, and the rows do not always say it. A plain one keeps every edge where it was and changes little: right for a good clip that is only small, for labels and for text. A restoring one draws new hair, skin and cloth: on a clear clip that adds bite, on a bad one it is the only thing that helps, but what it draws was never filmed. Freckles go, a face can turn into a near relative. So a bad clip of a real person, or one that is to prove something, is shown to the user beside the original before anyone posts it, and never called "the original in HD".
   - Good clip: the first `upscale` model the search gives that takes the size.
   - Bad clip: `bytedance-mediakit:ap/mediakit-video-upscale-pro` and `topaz/starlight-fast-3` restored one that the plain model left as it was. Both smoothed the face.
   Long or important: a few seconds first, if you can cut them.
5. **Check.** If you can run commands, set the same moment of both clips side by side at full size (a face, the label, small words, a fine edge), and compare length and sound: some outputs end a few hundredths of a second early, which matters when the clip goes back under a voice. If not, the user's checklist: is the face still the same person? Does every word read the same? Does skin or grass crawl or shimmer? Is the sound there, and in time with the lips? Say where you see no gain: a clip that looks the same is not worth keeping twice.
6. **Deliver** both links with one line on what changed and what did not. If it did not help, do not run it through a second model: enhancing twice hardens the faults. Offer instead a new take, the clip smaller in the frame, or a still from it. Offer next: a longer clip (`continue-shot`), another look (`restyle-video`), or music.

## Rules for every step

- **Models.** Call `list_media_models` (with `type`, or `search` for a name, maker or task) and read a model's row first: `can`, `inputs` (the files a video model takes), `takes` (lengths, resolutions, shapes, `parameters`), `quality`, `notes`. Start from a recommended model (speech: see Voices), the first where two look alike. Never assume an id, a length or a limit.
- **Brief first.** Before anything is made for a piece of more than one result, walk the user through it in one message: what it is for and where it runs, the look, the length, what must stay exact. Ask only what is missing and propose an answer to each question, since many do not know what they need. Then the plan in steps, what they approve at each. Wait for a go.
- **One estimate,** in that same message: what the whole piece will cost in USD, as a range, one round of retakes included ("about $4 to $7: stills under $1, drafts $1, finals the rest"). Work it out from the rows: `price_from` times seconds times takes. That is the price at the lowest resolution: 720p is about twice 480p, 1080p four to six times. Once is enough: no price on every message, none for a single small request, and a new estimate only when the plan grows past the first.
- **Draft first,** for a video, unless the recipe says otherwise: the shortest length that fits the action, the lowest resolution. Before a long or high-resolution video, say the model, length and resolution in one line and wait for a go. A draft shows the idea, not the finish. Offer the way to the final that fits:
  - **The same clip, finished:** on a model whose drafts can be finished (`bytedance:ap/seedance-2.5` made with `parameters: {"draft": true}`, `kling:sg/kling-4.5-preview` made at 480p), pass `model` and `parameters: {"from_draft": "<the draft's id>"}` and nothing else: what the user approved comes back at 1080p. Do it soon, a draft can only be finished for a limited time.
  - **The draft made bigger:** a video upscaler (`search` upscale) takes a small part of what a final does. Good for loose, painted or social looks; it does not bring back a label, small words or a face that the draft got wrong.
  - **A new take** at 720p or 1080p, on any other model: it will differ from the draft, so say so.
- **Spend where it shows.** Settle everything in stills, they cost cents. Remake only the shot that is wrong, not the film. 720p is enough for a phone feed. Try several ideas as drafts and finish only the one the user picks.
- **Shape.** `aspect_ratio` where the model lists `aspect_ratios`, else a `size` of that shape (`size_constraints` say which it takes); on an edit, the picture's own size. A clip from an image takes its shape: leave `aspect_ratio` out. Ask where a place takes two shapes.
- **Clip prompts.** One continuous shot per clip, always in this order: the starting state, in one clause when a first frame shows it; what happens, in order, with seconds where timing matters; one camera move, or "locked off"; what must stay the same; the sound line. Several shots go in one clip only where the recipe puts them there, or as a timed shot list on a model that makes sound and takes 15 seconds or more (`audio` in `can`, the lengths in `takes`): up to about six shots of two to three seconds, each with its seconds, its framing and what happens, and any spoken line in quotes with a delivery cue. Any other model gets one shot per clip. Check that the first frame allows the action (a cap still on, a busy hand, a shut door): if not, edit the frame or add the step and its seconds, and say which. For several clips, show all the prompts once before the first.
- **Sound.** Where a model makes sound (`audio` in `can`), name only the sounds of the scene, in order ("Diegetic sound only: ..."), with no music words unless the recipe or the user asks for music. A sound switch, if any, is in `takes.parameters`: turn it on, unless the recipe wants a silent clip.
- **Results.** Show each by its `url` as it lands; it works until `expires_at`. A job that is `processing`: say so and follow it with `get_media_job`. After a call that times out, look in `list_media_jobs` before trying again.
- **What you can see.** Stills you make, at preview size, so fine detail is for the user to check. A picture the user links, a clip, or sound, no. If you can run commands, look at a still whose detail matters at full size, and pull a strip of frames from each clip as it lands, checking it against its prompt before going on. So ask what a given picture shows and what must stay exact, and have the user check stills against it. With each clip give a checklist: a cut in the middle, things nobody asked for, a product or prop that changes, whether it does what was asked. With a voice: a name said wrong, an odd pause, a clipped ending, a direction that did not land. `transcribe_audio` checks spoken words (in a clip: an stt model whose `takes.formats` list mp4).
- **Voices.** The user picks the voice by ear. Unless they named a voice or say to pick: choose three that fit the read and what they said (man or woman, age, accent, the kind of piece), make the same short sample on each (the script's first line, or one sentence of the piece if there is no script yet), and send the three links in one message, each with one line on the voice, in its maker's words where `list_voices` gives them. Wait for the pick; one more round at most ("more like the second", "a woman instead"). Told to pick: take the first of your three, on `fish/drama-3` when nothing else decides the model, and say which voice and model it is and that another can be tried later. The kind of read (plain, warm, dramatic, upbeat) is asked or proposed once. Find the three in the notes below and with `list_voices`, which takes `search` (warm british narrator), `language` and `gender`, across models where more than one has a fitting voice. Never a voice whose name or id is a real person's, and search no public voice library: it holds clones of real people. A named maker means its first recommended speech model, and one the user turned down is not sampled again; never `fish/s2.1-pro`. Notes on voices heard to be good, none a default:
  - `fish/drama-3` (`list_voices` shows only its first three; the other ids work): Adrian `bf322df2096a46f18c579d0baa36f41d` (man, deep, measured narrator), Delia `c70cfb98867a4bfb9ae20d2401257b92` (woman, confident), Sheila `f3a2b90078d54a65af4b95f63bc7798e` (woman, young); for explainer narration Ethan `536d3a5e000945adb7038665781a4aca` (a curious explainer) and Gregory `2680da81de8348a68e1f4dbaa79272f1` (teacher, clear, energetic).
  - `elevenlabs/eleven_v4`, also the one for a detailed emotion or an exact delivery the user spells out (crying, a whisper at one moment, a shout) and for a language or accent the others do not suit: Brian `nPczCjzI2devNBz1zQrb` (man, deep; very good for explainer narration), Matilda `XrExE9yKIg1WjnnlVkGX` (woman, professional), Lily `pFZP5JQG7iQjIQuC4Bku` (British woman, warm), Liam `TX3LPaxmHKxFdv7VOQHJ` (young man, energetic).
  - `bytedance-voice:sg/seed-tts-3.0` with `parameters: {"language_code": "en"}`, very good voices, better for lively, ad and character reads than for explainer narration: Sunny `multi_female_myra_cmb_v3_uranus_bigtts` (lively young woman), Marcus `multi_male_marcus_v3_uranus_bigtts` (deep storyteller), Skye `multi_female_skye_v3_uranus_bigtts` (earnest), Ryan `multi_male_ryan_v3_uranus_bigtts` (composed), Mason `multi_male_livesteve_v3_uranus_bigtts` (bright, for ads).
- **Directing a read.** Only when the read calls for it: a plain read gets none. On `fish/drama-3`: a plain-language direction in square brackets before the words it covers, like a brief to a voice actor (`[barely holding it together, forcing a smile] I'm fine.`); sounds and pauses in brackets where they happen (`[shaky breath]`, `[small laugh]`); for single words, paired tags (`<whisper>...</whisper>`, also `<emphasis>`, `<soft>`, `<fast>`, `<slow>`, `<stress>`, `<forceful>`). No fixed list; a one-word tag like `[sad]` is the wrong way. On `elevenlabs/eleven_v4`: tags in square brackets (`[whispers]`, `[sighs]`, `[laughs]`, `[crying]`, `[excited]`, or a voice quality such as `[low, gravelly voice]`), ellipses for pauses, capitals for stress, no SSML, no speed or style setting, and a voice that fits the tag (a calm one will not shout). On `bytedance-voice:sg/seed-tts-3.0`: only its fixed tags, each holding until the next: `[happy]`, `[excited]`, `[sad]`, `[serious]`, `[confident]`, `[commanding]`, `[surprised]`; `[slow]`, `[fast]`, `[low pitch]`, `[quiet]`, `[loud]`, `[whispering]`, `[shouting]`, `[trembling]`; `[laughs]`, `[chuckles]`, `[sighs]`, `[sniffs]`, `[sobs]`, `[gasps]`. On all: one main direction a sentence, none stacked in a short line. Directions are never spoken: keep them out of on-screen script and subtitles.
- **Voice first.** In a piece with a voice, make it before the pictures and time everything to it. Reading speed varies by voice and language: render, then measure with `transcribe_audio` on `xai/stt` (its `duration`; `generate_speech` gives none, and some stt models answer in whole seconds), adjust the words, and tell the user what changed.
- **The user's own files.** A public https link works. For a file on their device: `create_upload_link`, do what its `next` says, pass its `upload_id`. Where a tool has a `_file` field, a chat attachment goes there.
- **No words added to pictures:** titles, logos, captions and interface text go on in the user's editor. A product's own label stays.
- **Joining.** These tools do not join clips. If you can run commands, join several parts yourself with ffmpeg as the last step and deliver one file: the parts back to back at one size and frame rate, the sound of each kept, brought to one sample rate and evened out in loudness; then look at a strip of frames across each join. If you cannot, they end as an edit list for the user's video editor: per shot its link, the seconds to keep, on-screen text, the handover to the next shot, and the sound across the cuts; promise no finished film.
- **People.** Anyone real who is shown or voiced must have agreed. Ask once per piece of work, never per picture, and not when the user says the material is cleared or the person was made in this work. `notes` say which models take no real people, or only people made on a named image model: make an invented actor's still there. Nothing sexual, harmful to a child, or made to pass as real and mislead.
- **The user decides.** Where a step says wait, stop until they answer; a render that worked is not approval. Two questions that come together go in one message. One change per retake. After a finished piece, offer in one line what more can be made from it.
