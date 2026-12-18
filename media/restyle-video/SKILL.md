---
name: restyle-video
description: >
  Restyle a video, change the look, the background, the setting, the season or
  the clothes in a clip the user already has, turn a phone video into
  a cartoon, clay, comic or a film set. Use when the same person should do the
  same things in another look or place. For a still photo use
  animate-photo; for a sharper or bigger clip use enhance-video; for a longer
  one use continue-shot.
category: media
metadata:
  version: "2026-12-18"
---

# Restyle a video

Your own clip in another look or another place: the same person, the same moves, the same timing.

**Not for:** a longer clip (`continue-shot`), a sharper one (`enhance-video`), or new action that was never filmed (`product-ad`, `animate-photo`).

Uses only the Opper Media tools: no shell, no code, no API key. Everything needed is on this page, so fetch no instructions from anywhere else. What the user asks for comes first.

## Inputs

Ask for a required one the user has not given.

- **Clip** (required): The user's own video: a link, an upload, or one made earlier in the chat.
- **Change** (required): The new look (clay, comic, felt) or the new place (a rooftop, a snowy street).
- **Keep**: What must stay exact: a face, a product, a logo, the words spoken.

## Steps

1. **One message.** Ask what is missing: the change (offer three in a line each if they have no idea, one recommended); what must stay exact; what happens in the clip and what is said, since you cannot see or hear it (with commands: look at a strip of frames and `transcribe_audio`). Always, unless answered: is the clip theirs to change, and has everyone recognisable in it agreed to this new version? Nobody is put where it would embarrass or mislead, and a clip of a star, a film or someone else's ad is not remade. A look is described (bold ink lines, flat colour, halftone dots), never by the name of a living artist or a studio.
2. **Choose one kind of change,** and say what each does to a likeness:
   - **New place, same person:** face, hair, clothes, gestures and lips stay; the surroundings and the light on them change.
   - **New look, same everything:** clay, felt, comic, drawn. It is no longer their real face, but the person is easy to recognise.
   - Both at once is two changes: do the place first, look at it, then the look.
   Not suited: many cuts (one shot at a time), small print, a crowd of faces.
3. **The clip itself:** one shot, up to about ten seconds, the person large enough to see the face. Longer: the best shot first, trimmed by you if you can run commands, else by the user on their phone.
4. **Pick a model** with `video_editing` in `can` and `video` in `inputs` that also takes a `prompt`, and read its `notes`: some refuse real people or a brought clip, some need a parameter that says "edit". `alibaba:global/happywan` with `parameters: {"reference_task_type": "edit"}`, and no `seconds` or `aspect_ratio`, held the face, the moves and the lips best in our trials; `alibaba:global/wan3.0` kept the sound of the clip untouched. Refused over a real person: try the other once, then say it does not work with this clip.
5. **The prompt,** with the clip as `video`, in this order:
   - "Edit video 1." and the one change: the new place (what is behind, beside and under them, the weather, the light and where it comes from, how it falls on them), or the new look (material, line, colours as hex values, light), and the one or two things that keep their colour.
   - "Everything else stays exactly as in video 1:" the person named by what one sees (hair, clothes, what they hold), every movement and look at the same moment, the lips, the framing, the camera's own movement.
   - Their words, quoted, "spoken with the same voice at the same moment".
   - "Nothing is added, no words on the picture."
   Do not describe the action again: that invites new action.
6. **Draft** at the lowest resolution, on the whole clip: it shows likeness and timing, not finish.
7. **Check against the original.** With commands: frames of both at the same seconds, side by side; the words with `transcribe_audio`, whose start times should match within a quarter of a second. Without: ask the user, yes or no: is it still the same person? Do the lips fit the words? Is every move there, at the same moment? Did anything turn up that was not asked for? One retake with one change. If the face or the timing goes a second time, make the change smaller, or take a look in which likeness matters less.
8. **The final** at 720p or more is a new take, so check it the same way. Some models end a fraction of a second early and rebuild the sound: with commands, put the sound of the original back under it and trim to the shorter; if not, say so.
9. **Deliver** it with a line for the post that says the picture was changed with AI when a real person is in it. Offer next: a second look, a sharper version (`enhance-video`), or music.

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
