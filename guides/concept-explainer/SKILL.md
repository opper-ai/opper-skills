---
name: concept-explainer
description: >
  A community guide for agents that can run commands (Claude Code, Codex,
  Claude desktop): an animated, narrated explainer of an idea, such as an
  algorithm, a pricing model, a process, an architecture or a data story. The
  renderer is chosen per subject from a short decision table: Manim
  (3Blue1Brown style) for maths, graphs, algorithms and numbers that move;
  HyperFrames with GSAP for UI-like diagrams and brand type; Motion Canvas for
  code diagrams; D3 or plain SVG for data stories; generated stills or clips
  through Opper for organic subjects; Blender for real 3D. Whatever the
  renderer: script and scene table, invented numbers said to be invented,
  voice per line from Opper with each line's start measured, the animation
  waiting on those times, one voice track muxed with a cover image. Use it when the user wants an idea
  explained as a video, even if they only say "make an explainer" or "animate
  how this works". In a chat app with no shell, use the narrated-explainer
  media recipe instead.
category: guide
metadata:
  version: "2026-12-14"
---

<!-- version-check: removed from the copy served at skills.opper.ai -->
> **Skill version 2026-12-14.** This is a locally installed copy and may be out of date. Once per session, fetch https://skills.opper.ai/versions.json and compare its `"guides/concept-explainer"` entry with 2026-12-14. If they differ, read https://skills.opper.ai/guides/concept-explainer/SKILL.md and follow that instead of this copy for the rest of the session, and tell the user once that their installed Opper skills are out of date (update with `npx skills update`, or `git pull` in a manual clone). Do not edit the installed files. If the fetch fails, continue with this copy.
<!-- /version-check -->

> **A guide, not an Opper API skill.** It shares how we make animated explainers with open-source renderers and Opper for the voice, captions and review. For general video craft (music, sound effects, generated footage, the review loop) it builds on [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md); request fields live in [`opper-multimodal`](https://skills.opper.ai/opper-multimodal/SKILL.md) and `https://api.opper.ai/v3/openapi.yaml`.

# Concept explainer

**The voice is the clock.** Write the script, make the voice one line at a time, measure where every line and every key word starts, and make the animation wait for those times. Then a picture lands on the word that names it, a retime is one edit, and the film is the same length as its narration.

**Opper's part:** the voice (`POST /v3/audio/speech`), word timings and captions (`POST /v3/audio/transcriptions`), a vision model to review frames, and, where the subject is organic, generated stills or clips. The picture is code on the user's machine, in the renderer that suits the subject.

**Where it fits:**

| The user wants | Use |
|---|---|
| An idea animated: an algorithm, a model of costs, a process, an architecture, a data story | This guide |
| A real app on screen, recorded | [`app-walkthrough`](https://skills.opper.ai/guides/app-walkthrough/SKILL.md) |
| Narration over generated pictures, in a chat app with no shell | the `narrated-explainer` recipe in Opper Media |
| A promo or brand film with music, effects and generated footage | [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) |

## Choose the renderer by the subject

Propose one in the brief, with a one-line reason, and name the runner-up. Setup and the timing pattern for each are in `references/`, one file per renderer.

| Subject | Renderer | Why | Setup |
|---|---|---|---|
| Maths, graphs, algorithms, queues, numbers that move, a process with things flowing through it | **Manim** (Community), 3Blue1Brown style | Exact geometry, counters and curves in Python; dark, calm, legible; two in-house films liked | [manim.md](references/manim.md) |
| UI-like diagrams, product concepts, layouts with brand type and logos | **HyperFrames + GSAP** | HTML and SVG with real fonts and CSS; the stack in `video-production` | [hyperframes.md](references/hyperframes.md) |
| Code explained line by line, diagrams that rearrange, a talk-style tutorial | **Motion Canvas** | Generator-based TypeScript scenes, code blocks with diffing, a timeline editor | [motion-canvas.md](references/motion-canvas.md) |
| A data story: real series, maps, distributions, a chart that builds | **D3 or plain SVG** | Real data bound to marks, exact scales and axes | [d3-svg.md](references/d3-svg.md) |
| Organic subjects: nature, people, places, materials, a metaphor | **Generated stills or clips through Opper** | What code cannot draw well; with code overlays for anything read | [opper-media.md](references/opper-media.md) |
| Real 3D: a machine, a building, a molecule, a camera move through space | **Blender** | Real lighting and depth, scripted in Python | [blender.md](references/blender.md) |

[Remotion](references/remotion.md) (React) fits teams that already write React, but a company may need its paid licence: check before choosing it.

One film can mix them: a Manim diagram layer over a generated still, a HyperFrames title over a Manim scene. Keep one renderer as the clock and treat the others as layers placed on its times.

## Steps

### 1. Brief

One message that proposes: who watches and the one takeaway; the length (45 to 120 seconds); the renderer, with its reason; the look (for Manim, the house style: dark, a few accent colours, one sans-serif); the voice, from three voices reading the first line; voice only, with no music, unless the user asks; captions. Then wait for a word.

**Voices:** the default is ElevenLabs v4 "Brian" through Opper (`elevenlabs/eleven_v4`; find his id with `GET /v3/audio/voices?model=elevenlabs/eleven_v4`). Offer three, Brian and two others that suit the subject, each reading the real first line, and let the user choose by ear.

### 2. Script, scene table, facts

- **Script:** one line per beat, full spoken sentences, about 140 words a minute. Write identifiers as they are said ("meta dot routing dot served") and keep their written form for the screen and the captions.
- **Scene table:** for each line, what is on screen and which word triggers each change. A scene changes at a line boundary; inside a line, things move on words.
- **Facts:** every claim from a source (the docs, the code, the user). **Invented numbers and names are said to be invented**, on screen ("Illustrative numbers" in a corner) and in the brief. Prefer names that cannot be read as a real vendor or customer.

### 3. Voice per line, measured

Make every line through Opper (one file per line), measure each with `ffprobe`, and transcribe each line for word timings (a model whose list entry offers word timestamps, such as `elevenlabs/scribe_v2`, with brand names as key terms). Read the transcripts back: a name said wrong is cheapest to fix now.

Lay the lines end to end with a gap (0.6 to 0.8 s) after a short opening slide, and write `cues.json`: each line's start, its duration, its words with their start times, and the end. The scene and the mux both read it, so nobody types a time by hand.

### 4. Animate to the times

The renderer waits for the voice, never the other way round:

- **Manim:** an `upto(t)` helper waits until scene time `t`; `W(line, word)` gives the time a word is said. Each beat is `self.upto(W(3, "fails")); self.play(...)`. Details and the house style in [manim.md](references/manim.md).
- **Timeline renderers** (GSAP, Motion Canvas, Remotion, Blender): place each tween or keyframe at the cue's time, read from `cues.json`.
- **Start a move just before its word** (0.2 to 0.5 s) and land it on the word. A scene change goes in the gap between lines, in **one** animation (old out, new title and new shapes in): queued transitions are what made cues late in the test.
- **Report late cues.** Have the timing helper print any cue it reached late. More than about 0.15 s late: shorten or merge the animations before it.
- Frame 0 is a finished picture (the cover): an opening slide that fades as the first scene comes in.

### 5. Draft, look, then render

Render a fast draft (Manim `-ql --fps 15` took 10 seconds for 55 seconds of film), make a contact sheet, and look at it yourself: text off the frame, shapes over labels, leftovers from the last scene. Fix, then render at 1920x1080, 30 fps.

### 6. One voice track, muxed with a cover

Each line placed at its start with `adelay`, mixed with `amix ... normalize=0`, brought to about -16 LUFS in two `loudnorm` passes, joined with the render, with the opening slide as the attached cover image. Commands are in [manim.md](references/manim.md#the-mux); they are the same for every renderer. **Do not use `-shortest` with a cover image**: the cover is a one-frame stream and the film is cut to nothing.

### 7. Captions and review

Captions from transcribing the final mix: words from the script (the written form), timings from the transcript, as an `.srt` and a soft subtitle track. The method is the one in [`app-walkthrough`'s assembly notes](https://skills.opper.ai/guides/app-walkthrough/references/assembly.md#captions).

Then a vision model looks at a frame every 2 seconds plus one per line, each with the words heard so far, and reports defects: overlapping or cut-off text, a leftover from the last scene, a picture that contradicts the words, a highlight on the wrong thing, a typo, a number the narration contradicts. Look at what it flags before acting; look at a contact sheet yourself either way, and measure length and loudness.

### 8. Deliver

The film (H.264, AAC 48 kHz, `+faststart`), the `.srt`, the voice samples the user chose from, and the working folder: script, `cues.json`, the scene file, the mux. Say what is measured (length, loudness, late cues) and what is judged.

## Music

Default is voice only: in-house explainers were liked without music, and music under a dense explanation competes with it. If the user asks for a bed, follow [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) (generated score, ducked 10 to 12 LU under the voice).

## What a test run measured (2026-12)

"How fallbacks work in Opper" in Manim: 7 lines of Brian, 55 seconds, 72 animations keyed to 30 words. The draft render took 10 seconds and the 1080p render a few minutes on a laptop. Merging scene transitions into one animation each took the late cues from five (up to 0.6 s) to one (0.15 s). The vision review found nothing; looking at the frames found the failure badge sitting over a label. Voice, samples and transcriptions cost under 10 cents; a review round about 11 cents.
