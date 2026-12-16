# Opper Media cookbook

Worked examples that chain the media skills. Each one starts from what a person says in a chat and names the skills that carry it. Nothing here is needed to use a skill: every skill stands on its own.

## 1. A product launch from one photo

**Say:** "Here is a photo of my new backpack. I need pictures for the shop and a short ad for Instagram."

1. `product-photos`: two or three directions, a pick, then the set: three by default (clean, in use, detail), or as many as you ask for.
2. `product-ad`: the chosen still becomes a reference for the ad, three or four shots in one clip.
3. `voiceover`: one line over the ad, in a voice that suits the read.

**You end with:** three stills, one clip (or an edit list for several shots) and the voice files.

## 2. A creator-style clip with subtitles

**Say:** "Make an ad of someone recommending my tea, fifteen seconds, for Instagram."

1. `creator-ad`: the script, an invented presenter with the product, then the ad as one clip in which she speaks and does something. With a voice file that must be heard as it is: an avatar take plus product cutaways.
2. The same skill checks the words on a draft, and gives a subtitle file if you want captions.

**You end with:** one clip with speech, action and sound, in the shape of the place it runs. Captions and titles, if you want them, go on in your editor.

## 3. An explainer for a feature

**Say:** "Explain how our booking flow works in 45 seconds. I have five screenshots."

1. `narrated-explainer`, walkthrough lane: one line per screen, in the words on the screen. The screenshots are never sent through a model.
2. The voice is made first, one file per line. An opening picture is generated; the screens stay as they are.

**You end with:** an edit list (screens, lines, voice files, how long each holds). The parts are joined in your video editor.

## 4. A story, then the next episode

**Say:** "A claymation series about two rival bakers. Make episode one."

1. `series-episode`: the series bible, a sheet per character, the shot list, frames, then clips.
2. Keep the bible and the sheets. For episode two, paste the bible and the sheet links into a new chat and ask for the next episode.
3. `continue-shot` when one shot should run longer.

**You end with:** the shots in order as an edit list, and a bible that makes the next episode match.

## 5. A film that hits set moments

**Say:** "Six seconds: a paper boat is set on a stream, drifts under a bridge, comes out into sunlight. Watercolour."

1. `storyboard-film`: a storyboard with a time per keyframe, the keyframes as stills, then one clip that passes through them.

**You end with:** one clip when the keyframes fit one clip; ordered clips for a longer piece.

## 6. Christmas from one photo of the dog

**Say:** "Here is our dog. I want a card for the family and a calendar for my mum."

1. `holiday-greeting`: the dog in a handmade scene, then a short clip in which the greeting writes itself into the picture.
2. `picture-calendar`: twelve months with the same dog, the dates written out first and birthdays marked.

**You end with:** a clip to send, and twelve pages to print.

## Which skill for what

| You have | You want | Skill |
|---|---|---|
| A product photo | Shop pictures | `product-photos` |
| A product photo or page | A video ad | `product-ad` |
| A product and a line | A person saying it to camera | `creator-ad` |
| A photo | The photo, moving | `animate-photo` |
| A topic, or your screenshots | Narration over pictures | `narrated-explainer` |
| Characters and a story | An episode, and more episodes | `series-episode` |
| A storyboard or keyframes | A clip through them | `storyboard-film` |
| A clip | A longer clip | `continue-shot` |
| A script or a clip | A voice track | `voiceover` |
| A name, or a family or pet photo | A card, a Santa message or a song | `holiday-greeting` |
| A pet, a family or an idea | A calendar for a year, or a countdown | `picture-calendar` |
| A shop or a brand | A holiday story ad | `holiday-ad` |
| Anything else | One image, clip, voice line, piece of music, sound effect or transcript | `opper-media` |

## What the examples share

- A plan in words comes first, then the voice if there is one, then stills, then clips. Stills are quick to change; clips are not.
- A draft is short and low resolution, so you see the idea sooner.
- The same sentence describes a product or a character in every prompt.
- Words, logos and interface text are added in your editor, never generated. Three skills are the exception, because the words are the piece: a greeting card, a calendar page and the shop sign in a holiday ad.
- A piece of several clips ends as an edit list. These tools do not join clips yet.
