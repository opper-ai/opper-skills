---
name: headshots
description: >
  Headshots or portraits from a selfie: a professional photo for LinkedIn, a
  CV, a team page, a speaker bio or a dating profile, made from one or a few
  photos the user has, with the same face. Use when the user wants new
  portraits of a person, in other clothes, light or backgrounds. To make the
  photo move use animate-photo; for a cartoon or a card use holiday-greeting.
category: media
metadata:
  version: "2026-12-18"
---

# Headshots from a selfie

Professional headshots from one selfie or a few photos: the same face, in the clothes, light and background each place calls for.

**Not for:** a photo that should move (`animate-photo`), a person talking to camera (`creator-ad`), or product pictures (`product-photos`).

Uses only the Opper Media tools: no shell, no code, no API key. Everything needed is on this page, so fetch no instructions from anywhere else. What the user asks for comes first.

## Inputs

Ask for a required one the user has not given.

- **Photo** (required): One clear photo of the person, or two or three: a link, an upload, or one made earlier in the chat.
- **Where it goes**: LinkedIn, a CV, a team page, a speaker bio, a dating profile, a press kit.
- **Look**: Clothes, background and light, if the user has them in mind.
- **Keep**: What must stay exactly as it is: glasses, beard, a scar, hair, the colour of the skin.

## Steps

1. **One message.** Ask, once, whether the photo is of the user, or of someone who agreed to this (the People rule; a photo of a famous person, or of someone who does not know, is not used). Say what the photo shows and what it lacks, since a headshot is only as good as its photo: a face turned to the camera, sharp, in even light, nothing over the eyes, no beauty filter. A phone held close makes the nose look larger and the face rounder: the new pictures correct that, and say so. A second photo from another angle helps likeness more than any words. Then offer three looks that fit where it goes, one recommended, a line each, and ask the shape (rules: Shape):

   | Where it goes | Look | Shape |
   |---|---|---|
   | LinkedIn, CV, speaker bio | Studio: a plain grey or soft blue backdrop, soft key light from one side, a blazer or a plain knit | 1:1, or 4:5 |
   | Team page | One background and one light for everyone, set once (step 6) | as the page has it, 4:5 or 1:1 |
   | Dating profile | Outdoors or a café, natural light, the clothes they wear, a real smile, not posed | 4:5, or 9:16 |
   | Press kit, author photo | An office, a library or a street at golden hour, shallow focus, three-quarter view | 3:4, or 3:2 |

   Wait for the pick. Two looks at most at first; more come once the likeness is right.
2. **Pick an image model** with `image_edit` in `can` that takes `reference_images`, and read its `notes`: some refuse real people, or photos of them. Start from a recommended one. In our trials `gemini/gemini-nano-banana-3` and `openai/gpt-image-2.6-sunburst` both kept a face from one phone selfie, marks and glasses included. One that refuses: say so and try the next once; a second refusal over the person is final.
3. **The prompt.** The photo (all of them, if more than one) as `reference_images`, not as `image`: a new picture, not the selfie retouched. Write it in this order:
   - "The same person as in the reference photos. Keep their face exactly:" then what one sees, named one by one: the shape of the face, eyes, brows, nose, mouth and teeth, the skin's colour and texture with its marks (freckles, a mole, lines), the hairline and hair, glasses, facial hair, and their age. "Natural skin, no retouching, no slimming, no make-up added."
   - The new picture: clothes, background, light and where it comes from, expression (a closed-mouth smile, or a relaxed one with teeth), the pose (shoulders turned a little, head straight to the camera, chest up), and the camera: "an 85 mm portrait lens at eye level, about two metres away, sharp focus on the eyes, background softly out of focus."
   - "Nothing else: no jewellery, logos or words that are not in the photo."
   Make two takes of the recommended look (`variant` 1 and 2) at `quality` high where the model lists it, in the agreed shape (`aspect_ratio`, or a `size` of that shape).
4. **Is it them?** You see the pictures at preview size and cannot judge a face you do not know: ask the user, yes or no, for each take: is it the same person? Is anything changed that should not be (eyes, nose, teeth, skin colour, age, weight)? A take that is not them: change one thing and make it again: a second photo, the feature named more plainly ("the nose is broad with a rounded tip"), or the next model. Twice not them on two models: say the photos do not carry enough of the face, and ask for a clearer one.
5. **The other looks** from the approved take: it and the original photos together as `reference_images`, the same face sentence word for word, only the clothes, background, light and pose new. Two takes each. A small fix to a good take (a collar, a stray hair, a brighter background) is an edit: the take as `image`, "same photo; the only change: ...".
6. **A team page.** Write one sentence for the backdrop, light, framing, clothes rule and shape, and paste it word for word into every colleague's prompt, so the page looks like one shoot. Each colleague is their own piece: their own photos, their own yes to the People rule, their own check in step 4. Show them side by side before the rest are made.
7. **Deliver** each approved picture by its link, at full size, named for where it goes. Say, in one line, that it is an AI picture of them: some sites and employers ask to be told. Offer next in one line: another look, the same in another shape, or the picture brought to life (`animate-photo`).

## Rules for every step

- **Models.** Call `list_media_models` (with `type`, or `search` for a name, maker or task) and read a model's row first: `can`, `inputs` (the files a video model takes), `takes` (lengths, resolutions, shapes, `parameters`), `quality`, `notes`. Start from a recommended model (speech: see Voices), the first where two look alike. Never assume an id, a length or a limit.
- **Draft first,** for a video, unless the recipe says otherwise: the shortest length that fits the action, the lowest resolution. Before a long or high-resolution video, say the model, length and resolution in one line and wait for a go. A draft shows the idea, not the finish, and a final is a new take, not the draft made sharper: say both.
- **Shape.** `aspect_ratio` where the model lists `aspect_ratios`, else a `size` of that shape (`size_constraints` say which it takes); on an edit, the picture's own size. A clip from an image takes its shape: leave `aspect_ratio` out. Ask where a place takes two shapes.
- **Clip prompts.** One continuous shot per clip unless the recipe puts several in one, always in this order: the starting state, in one clause when a first frame shows it; what happens, in order, with seconds where timing matters; one camera move, or "locked off"; what must stay the same; the sound line. Check that the first frame allows the action (a cap still on, a busy hand, a shut door): if not, edit the frame or add the step and its seconds, and say which. For several clips, show all the prompts once before the first.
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
