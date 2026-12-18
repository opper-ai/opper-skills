---
name: ad-in-motion
description: >
  Animate a finished ad, poster, banner, flyer or menu: the design builds up
  piece by piece and ends on the approved picture. Use when the user has a
  designed still with words on it, or one made here, and wants it as a short
  video. For a plain photo use animate-photo; to make the still ad first use
  image-ad; for a filmed ad with several shots use product-ad.
category: media
metadata:
  version: "2026-12-18"
---

# Ad in motion

Your finished still ad as a short clip: its parts arrive one after the other and it ends on the picture you approved.

**Not for:** a photo with no design on it (`animate-photo`), an ad still to be designed (`image-ad`), or several filmed shots (`product-ad`).

Uses only the Opper Media tools: no shell, no code, no API key. Everything needed is on this page, so fetch no instructions from anywhere else. What the user asks for comes first.

## Inputs

Ask for a required one the user has not given.

- **Ad** (required): The finished picture: a link, an upload, or one made earlier in the chat.
- **Motion**: Quiet, playful, or an idea of their own.
- **Platform**: Where it runs, such as stories or a shop screen.
- **Length**: Seconds.
- **Sound**: Only sounds that fit the movement, or music.

## Steps

1. **Read the ad:** background, product, the things around it, every word and number. If you cannot see it, make one copy with `generate_image` (a model with `image_edit` in `can`, the ad as `image`: "Return this finished poster exactly as it is") to read it from; the clip still uses the user's own file. Then one message: the words as you read them, to confirm; the plan of step 2; the length (six seconds) and the sound; whether anything sits where the app covers it (stories: the top and bottom eighth). "Go with what you recommend" covers the opening picture too. For another shape, remake the ad in that shape first (`image-ad`), never crop it.
2. **The plan,** a short table: part, how it arrives, its seconds. What stays from the start (the stage); then the product, what stands around it, the headline, the badge, the small lines; then at least a second with all of it still. Two ways, each as one sentence; recommend the one that suits the ad:
   - **Quiet:** the product is set down, light slides, steam rises, the words fade in.
   - **Playful:** one idea with weight in it: shoes land in the puddle and it splashes; buns drop into the steamer one by one and the stack wobbles. One idea, not five.
   In a low draft a small name on a falling product garbles on its way down; a final at 1080p kept it readable in our trial. If it must be sure, the product stands there from the start. Wait for the user's OK.
3. **The opening picture:** edit the ad (the ad as `image`, in its own shape): "Edit this finished advert into its empty opening frame. Take away:" and name every part that will arrive, each text, and the shadows, reflections and splashes they cause. "What stays exactly as it is, in the same place:" and name the rest. "Nothing new is added. No words." Show both links: is anything left over, has the stage moved?
4. **The clip** with `generate_video` on a model whose `inputs` list `last_image`: the opening picture as `image`, the ad as `last_image`. The prompt, in this order:
   - "A finished advert builds itself from an empty stage." Then what is **not** there in the first frame, named one by one: what is not said to be missing may show at once, and the reveal is gone.
   - "Locked-off camera, no cuts." The plan, part by part, with seconds and how each lands (settles, rocks to a stop, squashes and straightens). Quote the words.
   - The hold: "everything stays still as in the last frame; only" one small living thing (steam, a glint).
   - "What never changes:" the product's shape and label, the stage, the framing, every word and number. "Words appear whole, never letter by letter, never bend. Nothing else enters."
   - The sounds of the landings, or a music line if they want music.
5. **Draft** at 480p or the nearest the model has, then the final at 720p or more.
6. **Check.** If you can run commands, look at a strip of frames and the last one at full size; if not, give the user these questions. In the last second: is every word and number the same as in the ad, and the label? On the way: did each part arrive once and in order, did anything melt, double or change shape, did a stray letter fly through? One retake with one change. If it fails again, change the plan, not the wording: fewer parts arrive, or only the words do.
7. **Deliver** the clip. Offer next: the same ad in another shape or language (`image-ad`, then the same plan), a playful take beside the quiet one, or music.

## Rules for every step

- **Models.** Call `list_media_models` (with `type`, or `search` for a name, maker or task) and read a model's row first: `can`, `inputs` (the files a video model takes), `takes` (lengths, resolutions, shapes, `parameters`), `quality`, `notes`. Start from a recommended model (speech: see Voices), the first where two look alike. Never assume an id, a length or a limit.
- **Draft first,** for a video, unless the recipe says otherwise: the shortest length that fits the action, the lowest resolution. Before a long or high-resolution video, say the model, length and resolution in one line and wait for a go. A draft shows the idea, not the finish, and a final is a new take, not the draft made sharper: say both.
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
