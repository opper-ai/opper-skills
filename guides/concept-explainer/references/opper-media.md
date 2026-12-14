# Generated stills and clips through Opper: organic subjects

Code draws diagrams; it draws a forest, a kitchen or a crowd badly. When the idea is best told with a picture of the
world (a metaphor, a place, people at work, a material), generate the pictures through Opper and keep code for
everything a viewer reads.

**Request fields and model lists** are in [`opper-multimodal`](https://skills.opper.ai/opper-multimodal/SKILL.md)
(`POST /v3/images`, `POST /v3/videos`, `GET /v3/images/models`, `GET /v3/videos/models`). The craft (prompts, editing
a still instead of regenerating it, clip drift, sound) is in
[`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) and its
[generated films](https://skills.opper.ai/guides/video-production/references/generated-films.md) notes. Do not
duplicate them; follow them.

## The order that keeps it cheap and consistent

1. **Voice and `cues.json` first,** as for every renderer: they set how long each picture must hold.
2. **One hero still** in the chosen style; the user approves the look.
3. **The other stills** with the hero as a reference image, so palette and characters hold. A still that builds on
   the one before it is an edit of that one.
4. **Stills held with a slow push** (FFmpeg `zoompan`, or a CSS transform in HyperFrames) are enough for most beats.
   Make a clip only where motion explains something, as long as its line plus half a second, rounded up to a length
   the model takes; draft one before ordering the rest.
5. **Text, numbers and labels are code overlays** (HyperFrames, or a transparent Manim layer): generators garble
   letters.

## Mixing with a diagram renderer

A common shape: a generated still sets the scene for a line, then a Manim or HyperFrames diagram explains the
mechanism over a dimmed version of it. Keep one `cues.json`; the still's hold and the diagram's beats both read it.
