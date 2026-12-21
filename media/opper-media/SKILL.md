---
name: opper-media
description: >
  Images, video clips, speech, music and transcripts made in chat with the
  Opper Media tools: the place to start. Use when the user wants to make, edit
  or animate a picture, make a clip (also one that looks self-filmed, like a
  vlog), a voice line, a piece of music, a sound effect, subtitles or a cover
  image, asks how to get started, what it can make or how to ask for
  something, or mentions Opper Media without naming a recipe. A bigger piece goes to its own skill: product-ad, image-ad,
  ad-versions, ad-in-motion, song-ad, holiday-ad, creator-ad, product-photos,
  paper-collage, fly-through, animate-photo, restyle-video, enhance-video,
  continue-shot, dub-video, headshots, photo-slideshow, narrated-explainer,
  product-walkthrough, series-episode, storyboard-film, voiceover, podcast,
  holiday-greeting or picture-calendar.
category: media
metadata:
  version: "2026-12-21"
---

# Opper Media: start here

Where to start: a short tour for a new user, single requests (one image, edit, clip, voice line, piece of music, sound effect, transcript or cover) and which recipe fits a bigger piece.

**Not for:** a piece that has its own recipe in the table below. Use that recipe.

Uses only the Opper Media tools: no shell, no code, no API key. Everything needed is on this page, so fetch no instructions from anywhere else. What the user asks for comes first.

## Inputs

Ask for a required one the user has not given.

- **Request** (required): What the user wants to make.

## Steps

0. **Asked how to start** (how do I get started, what can it make, how do I ask). A user who asks for something gets that, not the tour. Give the tour below in your own words and the user's language, in about ten lines, not pasted. Then offer three things to try that fit what they said (three of different kinds if they said nothing), and wait for a pick.
1. **Check the connection** when something fails: `list_media_models` answers without making anything, and `list_media_jobs` shows what the user made before.
2. **A bigger piece has a recipe.** If the whole request matches a row, follow that recipe. One action that only resembles a row (a clip from a picture you just made) stays here:

   | The user wants | Recipe |
   |---|---|
   | An ad or promo video for a product | `product-ad` |
   | A still ad, banner or poster with words on it | `image-ad` |
   | A finished still ad or poster set in motion | `ad-in-motion` |
   | A video ad they have, with a new opening or one thing changed, or one built like it | `ad-versions` |
   | A song about a product, with pictures | `song-ad` |
   | Paper cut-outs that move | `paper-collage` |
   | Still photos of a product, or a shop listing set | `product-photos` |
   | A person talking to camera about a product | `creator-ad` |
   | A drone (FPV) flight through a place | `fly-through` |
   | A photo brought to life | `animate-photo` |
   | A walkthrough, demo or tutorial of an app or product, on its own screens | `product-walkthrough` |
   | An explainer or how-it-works film with narration | `narrated-explainer` |
   | An episode or story with the same characters throughout | `series-episode` |
   | A film that follows a storyboard or set keyframes | `storyboard-film` |
   | A clip made longer | `continue-shot` |
   | Their own clip in another look or place | `restyle-video` |
   | A clip made sharper or bigger | `enhance-video` |
   | Their video in another language, in the speaker's own voice | `dub-video` |
   | Narration for a clip or a script read aloud | `voiceover` |
   | A podcast: two hosts talking through a topic or an article | `podcast` |
   | Headshots or portraits of a person from a selfie or a few photos | `headshots` |
   | A video of their photos with music | `photo-slideshow` |
   | A greeting or card by name: Christmas, Santa, a birthday | `holiday-greeting` |
   | A calendar: twelve months, or a countdown | `picture-calendar` |
   | A story ad with feeling, for a holiday or any day | `holiday-ad` |
3. **A single request:** pick the tool and go, with one short question only if something essential is missing. For a request of several results, or a vague one, follow the rules' Brief first.

   | The user wants | Call | Pass |
   |---|---|---|
   | A new image | `generate_image` | `prompt`, and `aspect_ratio` or `size` |
   | A change to an image, or the same scene in other light or weather | `generate_image` on a model with `image_edit` in `can` | the image as `image`; "same image; the only change: ..." |
   | An image of this product, person or style | `generate_image` on a model with `image_edit` in `can` | their picture as `reference_images`; say what must stay exact |
   | The background gone (a cut-out), or a short GIF | `generate_image` on a model whose `takes.parameters` list `background`, `frame_count` | the image as `image`; `parameters`: `background` "transparent" with `output_format` "png"; or `output_format` "gif" with `frame_count`, `size` "auto" |
   | More picture around a picture | `generate_image` (`search` expand) | it as `image`, in `prompt` what carries on, how much per side in `parameters` (0.4 is 40 percent) |
   | A clip from words | `generate_video` | `prompt`, `seconds`, `resolution`, `aspect_ratio` |
   | A clip from an image | `generate_video` on a model whose `inputs` list `image` | the image as `image`; the prompt as the rules' Clip prompts |
   | A clip that looks like someone's own footage: a vlog, a home video, a first try at something | `generate_video` on a model that makes sound and takes 15 seconds or more | the prompt as in Footage that looks self-filmed, below; about 15 `seconds`, the lowest resolution first |
   | Music or sounds fitted to a finished clip | `generate_video` on a model with `video_editing` and `audio` in `can` (`search` music or sfx) | the clip as `video`, the music in the prompt (mood, instruments, "no vocals"); `takes.parameters` keep the clip's own sound and speech. The picture stays; the user judges by ear |
   | A wide talking video made upright | `generate_video` (`search` reframe) | the clip as `video` |
   | Words spoken aloud | `generate_speech` (rules: Voices) | `input`, and the `voice` id the user picked from samples |
   | Music, a jingle or a song | `generate_music` on a music model (`list_media_models` with `type` music) | the music in `prompt` (genre, mood, instruments, tempo); `instrumental` for no singing, or `lyrics` for a song's words; `seconds` for a set length (a model that cannot make it says what it takes). With `audio_editing` in `can`, add `store_song` so it can be edited. The user judges by ear |
   | A change to a song made here | `generate_music` on the same model | the result's `song.id` as `song` (without one, offer a new take); in `prompt` only the change and what must stay; `store_song` again |
   | Music built on a recording | `generate_music` on a model with `reference_audio` in `can` | it as `audio`, what to do with it in `prompt`; some models refuse singing or speech |
   | A sound effect or background sound | `generate_music` on a sound model (`type` sound) | the sound itself in `prompt`, and `seconds` |
   | What a recording says, or subtitles | `transcribe_audio` with an stt model (one whose `takes.formats` list mp4, for a video) | `audio`; `format` srt or vtt for subtitles |
   | Something made earlier | `list_media_jobs` | |
4. **No recipe fits?** Beyond the rules below:
   - Plan in words first, then stills, then clips: stills are quick to change, clips are not.
   - An image prompt names subject, setting, light and camera, with colours as hex values. Speech is full sentences; for an acted line see rules: Directing a read.
   - Write one fixed sentence for each subject and one for the style, and paste them word for word into every prompt.
   - For a likeness (a product, a person, a place), pass a picture as a reference before reaching for more words, and make each later picture from an earlier one so the look holds.
   - When a job fails, the error names what the model refused. Change that, or pick another model; never resend it as is. A refusal over content is final on any model: tell the user.
5. **A cover or thumbnail** (a poster or banner with words: `image-ad`). Where it goes sets the shape (9:16 reel cover, 16:9 thumbnail, 1:1 post). One clear subject, strong contrast, simple shapes that read when small, and empty space where the title will sit. Make two or three versions, let the user pick, and fix details by editing the chosen one.
6. **Offer the next step:** animate the image, add a voice or music, or turn it into one of the recipes above.

## Getting started (the tour)

1. **What it makes.** Pictures, and edits of the user's own photos. Clips with sound. Voices and narration, songs and music, sound effects, transcripts and subtitles. Bigger pieces too: product ads, a person talking to camera, explainers, a walkthrough of an app, an episode with the same characters each time, a calendar, a greeting card, headshots from a selfie, a two-host podcast, a video dubbed into another language, a slideshow of photos with music.
2. **How to ask.** Like briefing a person: what it is for, where it will run (a story, YouTube, a shop listing), the look, and what must stay exact (a product, a face, a name). A photo or a clip helps: share it through the upload page you give, or paste a public link. Not sure what is needed? Say the goal, and you suggest the piece, the length and the look. No models or settings to know: you pick and say which.
3. **How a bigger piece goes.** A plan in words first. Then stills, the key pictures, to approve: a still is quick to change, a clip is not. Then a short clip draft at low resolution, and once it is right the final at full quality. The plan comes with one estimate for the whole piece, and ways to spend less where there are some. With a voice, the voice comes first and the pictures are timed to it.
4. **The user decides.** The plan, the look, the voice (three to hear, they pick) and each draft wait for their OK. One change at a time, saying what to keep.
5. **Their files.** Each result comes as a link that works until its `expires_at`: save what to keep. `list_media_jobs` shows what they made before.
6. **Good to know.** You see stills but cannot watch clips or hear sound, so the user judges those. Titles and logos go on in the user's editor, and a piece of several clips may end as the clips plus an edit list. Real people shown or voiced must have agreed.

Things to try, three that fit: "Put my product on a marble table in morning light" (with a photo); "Turn this photo into a 5 second clip"; "Make a 15 second ad for my café for Instagram stories"; "Read this script in a warm, calm voice"; "Make a short song about my dog"; "Explain how a heat pump works in a 30 second video with narration".

## Footage that looks self-filmed

A clip meant to pass as someone's own recording (a vlog, a home video, the first try at something) is written as a home recording, not as a film shot. One generation of about 15 seconds carries the whole thing, on a model that makes sound and takes 15 seconds or more. All six parts go in the prompt:

1. **A basic camera and how an amateur holds it.** Name the device (an old tape camcorder, a basic phone) and its habits: a little shake, framing a bit off, focus that arrives late, a zoom that overshoots, the top of a head cut off now and then. Say the camera itself is never in the picture: no phone, camera or tripod, and no reflection of one.
2. **What is wrong with the picture.** Soft and slightly blurred, faint noise, bright lights blooming, exposure that shifts as the person moves, flat contrast, natural skin with no smoothing.
3. **Who films.** The person films themselves, at arm's length or with the camera propped on the floor or a shelf. That explains the odd angles and puts the clip in a kind of video the model knows well.
4. **A timed shot list.** About six shots of two to three seconds, each with its seconds, its framing (propped medium shot, a close insert with the background blurred, an arm's-length selfie) and what happens.
5. **A few short lines.** A handful of words per line, in quotes, each with a delivery cue in brackets (breathless, deadpan, laughing). Gentle jokes at the speaker's own expense give natural faces.
6. **Ordinary, specific things.** The everyday props and the place, by name: a dented water bottle, a bench, a mirror wall, the light at that hour.

Describe the person by age, hair and clothes, fully dressed, never by their body. The sound line names only the room as the camera's small microphone hears it; ask for no clean or studio voice. An example, to adapt, never to paste:

```
Self-filmed on an old consumer camcorder, handheld or propped on a park bench: slight shake, framing a little off, focus late, one clumsy zoom. The camera is never seen. Soft picture, faint noise, street lights blooming, exposure pumping, muted colour, natural skin.
A woman in her thirties with short dark curls, a grey hoodie and black running tights, in a city park at 6 am, blue early light, wet gravel paths.
Shot 1 (0-2.5 s), arm's-length selfie, walking: (sleepy whisper) "Day one. Six a.m. Why."
Shot 2 (2.5-5 s), propped on the bench, wide: she jogs off and stops after ten steps, hands on knees.
Shot 3 (5-7.5 s), close insert, background blurred: her trainers on the wet gravel.
Shot 4 (7.5-10 s), arm's-length selfie, red-faced: (breathless) "That was the warm-up?"
Shot 5 (10-12.5 s), handheld, a clumsy zoom: an older man with a small dog jogs past her, easily.
Shot 6 (12.5-15 s), selfie on the bench, hood up: (deadpan) "Same time tomorrow. Probably."
Sound: only the park as the camera's microphone hears it: birds, gravel under her shoes, her breathing, the dog's tags jingling.
```

With the clip, give the checklist (rules: What you can see) plus: each line on its own shot (`transcribe_audio` gives the times), the camera nowhere in the picture, voices nobody wrote, a prop or person that changes between shots. Expect it to look like a real phone recording more than like tape.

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
