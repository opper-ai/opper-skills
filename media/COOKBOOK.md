# Opper Media cookbook

Worked examples that chain the media skills. Each one starts from what a person says in a chat and names the skills that carry it. Nothing here is needed to use a skill: every skill stands on its own.

New here? Ask: How do I get started with Opper Media?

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

## 3. A walkthrough of a feature

**Say:** "Show how our booking flow works in 45 seconds. I have five screenshots."

1. `product-walkthrough`: one line per step, in the words on the screen. The screenshots are never sent through a model.
2. The voice is made first, and the pointer, the zooms and the captions are placed on its words.

**You end with:** the finished film and its subtitles where your assistant can run code; otherwise the voice files and an edit list (screen, pointer, zoom and seconds per line) for your video editor.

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

## 7. One offer, everywhere

**Say:** "25% off my running shoes until 31 January. I need it for the feed, for stories and for the screen in the shop."

1. `image-ad`: the words first, three takes, then the approved one remade as a story and as a wide picture.
2. `ad-in-motion`: the story and the wide one build themselves up and end on the approved picture.
3. `song-ad`: a fifteen second song with the name in it, for those who listen.

**You end with:** stills and clips with the same words on them, and a song.

## Which skill for what

| You have | You want | Skill |
|---|---|---|
| A product photo | Shop pictures, or a listing set | `product-photos` |
| A product photo or page | A video ad | `product-ad` |
| A product and a line | A person saying it to camera | `creator-ad` |
| A photo | The photo, moving | `animate-photo` |
| A topic | Narration over pictures | `narrated-explainer` |
| Screenshots or a recording of your app | A walkthrough or tutorial | `product-walkthrough` |
| Characters and a story | An episode, and more episodes | `series-episode` |
| A storyboard or keyframes | A clip through them | `storyboard-film` |
| A clip | A longer clip | `continue-shot` |
| A script or a clip | A voice track | `voiceover` |
| A name, or a family or pet photo | A card, a Santa message or a song | `holiday-greeting` |
| A pet, a family or an idea | A calendar for a year, or a countdown | `picture-calendar` |
| A shop, a product or a brand | A story ad, for a holiday or any day | `holiday-ad` |
| An offer or a message | A still ad with the words on it | `image-ad` |
| A finished still ad | The ad, building itself up | `ad-in-motion` |
| A video ad you already have | New openings, one thing swapped, or a new ad on its structure | `ad-versions` |
| A product with a name that sings | A song with pictures | `song-ad` |
| A problem your product takes away | Paper cut-outs that tell it | `paper-collage` |
| A photo of a place, or an idea of one | A drone flight through it | `fly-through` |
| Your own clip | The same clip in another look or place | `restyle-video` |
| A small or soft clip | The same clip, sharper | `enhance-video` |
| A clip with speech | The clip in another language, in the same voice | `dub-video` |
| A selfie or a few photos of a person | Professional headshots | `headshots` |
| A topic, an article or notes | A two-host podcast | `podcast` |
| A set of photos | A video of them with music | `photo-slideshow` |
| Anything else | One image, clip, voice line, piece of music, sound effect or transcript | `opper-media` |

## What the examples share

- A plan in words comes first, then the voice if there is one, then stills, then clips. Stills are quick to change; clips are not.
- A draft is short and low resolution, so you see the idea sooner.
- The same sentence describes a product or a character in every prompt.
- Words, logos and interface text are added in your editor, never generated. A few skills are the exception, because the words are the piece: a greeting card, a calendar page, the shop sign in a story ad, a still ad and the pictures of a listing set.
- A piece of several clips ends as an edit list. These tools do not join clips yet.
