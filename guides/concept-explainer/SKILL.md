---
name: concept-explainer
description: >
  A community guide for agents that can run commands (Claude Code, Codex,
  Claude desktop): an animated, narrated explainer of an idea, such as an
  algorithm, a pricing model, a process, an architecture or a data story. The
  renderer is chosen per subject from a short decision table: Manim
  (smooth shapes on a dark ground) for maths, graphs, algorithms and numbers that move;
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
  version: "2026-12-17"
---

<!-- version-check: removed from the copy served at skills.opper.ai -->
> **Skill version 2026-12-17.** This is a locally installed copy and may be out of date. Once per session, fetch https://skills.opper.ai/versions.json and compare its `"guides/concept-explainer"` entry with 2026-12-17. If they differ, read https://skills.opper.ai/guides/concept-explainer/SKILL.md and follow that instead of this copy for the rest of the session, and tell the user once that their installed Opper skills are out of date (update with `npx skills update`, or `git pull` in a manual clone). Do not edit the installed files. If the fetch fails or the list has no entry for this skill, continue with this copy.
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
| Maths, graphs, algorithms, queues, numbers that move, a process with things flowing through it | **Manim** (Community) | Exact geometry, counters and curves in Python; dark, calm, legible; two in-house films liked | [manim.md](references/manim.md) |
| UI-like diagrams, product concepts, layouts with brand type and logos | **HyperFrames + GSAP** | HTML and SVG with real fonts and CSS; the stack in `video-production` | [hyperframes.md](references/hyperframes.md) |
| Code explained line by line, diagrams that rearrange, a talk-style tutorial | **Motion Canvas** | Generator-based TypeScript scenes, code blocks with diffing, a timeline editor | [motion-canvas.md](references/motion-canvas.md) |
| A data story: real series, maps, distributions, a chart that builds | **D3 or plain SVG** | Real data bound to marks, exact scales and axes | [d3-svg.md](references/d3-svg.md) |
| Organic subjects: nature, people, places, materials, a metaphor | **Generated stills or clips through Opper** | What code cannot draw well; with code overlays for anything read | [opper-media.md](references/opper-media.md) |
| Real 3D: a machine, a building, a molecule, a camera move through space | **Blender** | Real lighting and depth, scripted in Python | [blender.md](references/blender.md) |

[Remotion](references/remotion.md) (React) fits teams that already write React, but a company may need its paid licence: check before choosing it.

One film can mix them: a Manim diagram layer over a generated still, a HyperFrames title over a Manim scene. Keep one renderer as the clock and treat the others as layers placed on its times.

## What it needs, and asking first

| Needed | For | Check | If missing |
|---|---|---|---|
| FFmpeg with ffprobe | sound, captions, the final film | `ffmpeg -version` | system-wide: `brew install ffmpeg`, `apt install ffmpeg`, `winget install ffmpeg` |
| Python 3 | the small scripts | `python3 --version` | system-wide |
| The renderer, chosen above | the picture | in its reference file | Manim: about 230 MB in the working folder, plus Cairo and Pango system-wide. HyperFrames, Motion Canvas, Remotion, D3: Node packages in the working folder, and a headless browser. Blender: a desktop application |
| `OPPER_API_KEY` | voice, captions, review | is it set? (never print it) | the user creates one at platform.opper.ai |

**Being asked for a film is not a yes to installing software.** Before anything else, check what is there (the commands above change nothing). If something is missing:

1. **Ask once, in the brief:** what is missing, what it is for, its size, where it goes, and the exact command. Then wait for the answer.
2. **Keep it in the working folder** where the tool allows it (`npm i`, a uv venv). **System-wide installs** (`brew`, `apt`, `winget`, anything with `sudo`) and shared caches are named as such in the question; offer that the user runs them.
3. **On a no, or with nobody there to answer,** install nothing system-wide. Use what is there or say what cannot be made without it.
4. **After delivery,** list what was installed and offer to remove it. Never remove anything that was there before.

What is already installed is a fair reason to pick one renderer over another that suits the subject equally well. Say so in the brief.

## Steps

### 1. Brief

One message that proposes: who watches and the one takeaway; the length (45 to 120 seconds); the renderer, with its reason; the look (for Manim, the house style: dark, a few accent colours, one sans-serif); the voice, from three voices reading the first line; voice only, with no music, unless the user asks; captions; and **anything that has to be installed** (above). Then wait for a go-ahead. If nobody is there to answer, go on with the defaults, install nothing system-wide, and list the choices you made when you deliver.

**Voices:** the default is ElevenLabs v4 "Brian" through Opper (`elevenlabs/eleven_v4`; find his id with `GET /v3/audio/voices?model=elevenlabs/eleven_v4`). Offer three, Brian and two others that suit the subject, each reading the real first line, and let the user choose by ear. You cannot hear them: if nobody chooses, use Brian and deliver the other two samples with the film.

### 2. Script, scene table, facts

- **Script:** one line per beat, full spoken sentences. **Plan 140 words per minute of finished film:** the voice itself is faster (165 to 190 words a minute in four films), and the gaps and the opening slide take the rest. Write identifiers as they are said ("meta dot routing dot served") and keep their written form for the screen and the captions.
- **Scene table:** for each line, what is on screen and which word triggers each change. A scene changes at a line boundary; inside a line, things move on words.
- **Facts:** every claim from a source (the docs, the code, the user). **When the user's claim and the docs disagree,** ask; if nobody answers, narrate what the source says, leave the claim out, and put it first in the delivery message. **Invented numbers and names are said to be invented**, on screen ("Illustrative numbers" in a corner) and in the brief. Prefer names that cannot be read as a real vendor or customer.

### 3. Voice per line, measured

Make every line through Opper (one file per line, `tts.py`), and transcribe each line for word timings (`stt.py`, with brand names as key terms). Both scripts and the models are in [voice-and-review.md](references/voice-and-review.md). Read the transcripts back: a name said wrong is cheapest to fix now.

Lay the lines end to end with a gap (0.6 to 0.8 s) after a short opening slide, and write `cues.json`: each line's start, its duration, its words with their start times, and the end. The scene and the mux both read it, so nobody types a time by hand.

### 4. Animate to the times

The renderer waits for the voice, never the other way round:

- **Manim:** an `upto(t)` helper waits until scene time `t`; `W(line, word)` gives the time a word is said. Each beat is `self.upto(W(3, "fails")); self.play(...)`. Details and the house style in [manim.md](references/manim.md).
- **Or one function of time,** in any renderer: `frame(t)` draws the whole picture for a time, and the render loop calls it for every frame. Nothing can be late, any moment can be drawn alone for a check, and the frames can be shared out over the processor's cores ([manim.md](references/manim.md#one-function-of-time)). It suits pictures where everything moves at once; a list of `play` calls suits step by step builds.
- **Timeline renderers** (GSAP, Motion Canvas, Remotion, Blender): place each tween or keyframe at the cue's time, read from `cues.json`.
- **Start a move just before its word** (0.2 to 0.5 s) and land it on the word. A scene change goes in the gap between lines, in **one** animation (old out, new title and new shapes in): queued transitions are what made cues late in the test.
- **Report late cues.** Have the timing helper print any cue it reached late. More than about 0.15 s late: shorten or merge the animations before it.
- Frame 0 is a finished picture (the cover): an opening slide that fades as the first scene comes in.

### 5. Draft, look, then render

Render a fast draft (Manim `-ql --fps 15` took 10 seconds for 55 seconds of film), make a contact sheet, and look at it yourself: text off the frame, shapes over labels, leftovers from the last scene. Fix, then render at 1920x1080, 30 fps, and **make the contact sheet again from the finished film**, one frame a second: stills drawn one at a time looked right in one film while the render kept the first scene's shapes on screen to the end.

### 6. One voice track, muxed with a cover

Level the voice track first (`track.py`: each line at its start, about -16 LUFS, peaks aimed at -2.0 dBTP), make the captions from it (next step), then join picture, voice, subtitles and the cover image in one command: [the mux](references/manim.md#the-mux), the same for every renderer. **Do not use `-shortest` with a cover image**: the cover is a one-frame stream and the film is cut to nothing.

### 7. Captions and review

Transcribe the finished voice track and run `captions.py`: words from the script (the written form), timings from the transcript, at most two lines of 42 characters, no overlaps, and code such as `async: true` kept together. It writes the `.srt` for the mux.

Then a vision model looks at a frame every 2 seconds plus one inside each spoken stretch, each with the words heard so far (`review.py`; `gemini/gemini-3.8-flash` and `anthropic/claude-sonnet-5-5` both worked), and reports defects: overlapping, garbled or cut-off text, a leftover from the last scene, a picture that contradicts the words, a highlight on the wrong thing, a typo, a number the narration contradicts. Look at what it flags before acting; look at a contact sheet yourself either way, and measure length and loudness. The scripts are in [voice-and-review.md](references/voice-and-review.md).

### 8. Deliver

The film (H.264, AAC 48 kHz, `+faststart`), the `.srt`, the voice samples, and the working folder: script, `cues.json`, the scene file, the scripts. Offer to remove what you installed. Say what is measured (length, loudness, late cues) and what is judged.

## Music

Default is voice only: in-house explainers were liked without music, and music under a dense explanation competes with it. If the user asks for a bed, follow [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) (generated score, ducked 10 to 12 LU under the voice).

## What a test run measured (2026-12)

"How fallbacks work in Opper" in Manim: 7 lines of Brian, 55 seconds, 72 animations keyed to 30 words. The draft render took 10 seconds and the 1080p render a few minutes on a laptop. Merging scene transitions into one animation each took the late cues from five (up to 0.6 s) to one (0.15 s). The vision review found nothing; looking at the frames found the failure badge sitting over a label. Voice, samples and transcriptions cost under 10 cents; a review round about 11 cents.
