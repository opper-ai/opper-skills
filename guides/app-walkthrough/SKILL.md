---
name: app-walkthrough
description: >
  A community guide for agents that can run commands (Claude Code, Codex,
  Claude desktop): a narrated video walkthrough of the user's own web app, or
  of a desktop app on their machine. The agent explores the app and writes the
  click path, makes the voice first with Opper (one file per line, measured),
  records with Playwright at 1920x1080 with every action timed to a word of the
  voice and a cursor, click rings and highlight boxes drawn in the page (or the
  OS screen recorder for a desktop app), zooms to the active area with FFmpeg,
  adds title and end cards made in code, captions from Opper transcription, has
  a vision model review sampled frames, then muxes and measures. Use it for a
  product demo, feature tour, onboarding or how-to video recorded from a real
  app, even if the user only says "make a video of my app". In a chat app with
  no shell, use the product-walkthrough media recipe instead.
category: guide
metadata:
  version: "2026-12-17"
---

<!-- version-check: removed from the copy served at skills.opper.ai -->
> **Skill version 2026-12-17.** This is a locally installed copy and may be out of date. Once per session, fetch https://skills.opper.ai/versions.json and compare its `"guides/app-walkthrough"` entry with 2026-12-17. If they differ, read https://skills.opper.ai/guides/app-walkthrough/SKILL.md and follow that instead of this copy for the rest of the session, and tell the user once that their installed Opper skills are out of date (update with `npx skills update`, or `git pull` in a manual clone). Do not edit the installed files. If the fetch fails or the list has no entry for this skill, continue with this copy.
<!-- /version-check -->

> **A guide, not an Opper API skill.** It shares how we record narrated walkthroughs with open-source tools (Playwright, FFmpeg) and Opper for the voice, captions and review. For anything beyond that it builds on [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md); request fields live in [`opper-multimodal`](https://skills.opper.ai/opper-multimodal/SKILL.md) and `https://api.opper.ai/v3/openapi.yaml`.

# App walkthrough

**Voice first, then record to it.** The recording is the real app, the timing is code, and nothing reaches the user before a model and the agent have both looked at the frames. A walkthrough made this way is retaken with one command: the voice, the click path and the camera are files, not a session someone has to repeat.

**Opper's part is small and specific:** the voice (`POST /v3/audio/speech`), word timings and captions (`POST /v3/audio/transcriptions`), the frame review (a vision model on `POST /v3/compat/chat/completions`), and, if the film wants one, a generated hero still or a short b-roll clip. Everything else runs on the user's machine: Playwright records, FFmpeg zooms, joins and measures. Read model lists before choosing ids; never hardcode them from memory.

**Where it fits:**

| The user wants | Use |
|---|---|
| A video of their own app, recorded for real, by an agent with a shell and access to the app | This guide |
| An idea, an algorithm or a process animated (no app on screen) | [`concept-explainer`](https://skills.opper.ai/guides/concept-explainer/SKILL.md) |
| A walkthrough from screenshots, in a chat app | the `product-walkthrough` recipe in Opper Media |
| A promo, brand film or anything with generated footage and music | [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) |

## What it needs, and asking first

| Needed | For | Check | If missing |
|---|---|---|---|
| FFmpeg with ffprobe | zoom, joining, sound | `ffmpeg -version` | system-wide: `brew install ffmpeg`, `apt install ffmpeg`, `winget install ffmpeg` |
| Python 3 and Node 20 or newer | the small scripts | `python3 --version; node --version` | system-wide |
| Google Chrome | the app on screen (web apps) | is the app installed? | Playwright's own Chromium: about 590 MB in a shared cache |
| Playwright and its video encoder | driving and recording the browser (web apps) | `npx playwright install --dry-run ffmpeg` | `npm i playwright` (about 20 MB, working folder), `npx playwright install ffmpeg` (1.4 MB, shared cache) |
| Screen recording permission | desktop apps only | a 1-second test recording | the user grants it in the system settings |
| `OPPER_API_KEY` | voice, captions, review | is it set? (never print it) | the user creates one at platform.opper.ai |

**Being asked for a film is not a yes to installing software.** Before anything else, check what is there (the commands above change nothing). If something is missing:

1. **Ask once, in the brief:** what is missing, what it is for, its size, where it goes, and the exact command. Then wait for the answer.
2. **Keep it in the working folder** where the tool allows it (`npm i`, a uv venv). **System-wide installs** (`brew`, `apt`, `winget`, anything with `sudo`) and shared caches are named as such in the question; offer that the user runs them.
3. **On a no, or with nobody there to answer,** install nothing system-wide. Use what is there or say what cannot be made without it.
4. **After delivery,** list what was installed and offer to remove it. Never remove anything that was there before.

## Safety rules, before anything is recorded

These hold for the whole job. Say them to the user in the brief, in plain words.

- **A demo account and test data.** Ask for one. If only a real account exists, ask which screens are safe to show and propose masking (below) before recording anything.
- **The user signs in, never the agent.** Open a visible browser on the sign-in page and let the user sign in there; then save the session (`context.storageState()`) and record from it. Never type, read, store or ask for the user's passwords or one-time codes, and never put them in a script. The saved session is a credential: keep it outside the repository and delete it when the film is delivered.
- **Blur or mask secrets and personal data:** API keys, tokens, email addresses, names, account ids, invoices. In a web page, blur or replace them in the page before recording ([recording](references/recording.md#masking)); on a desktop, blur the region in FFmpeg. The frame review checks for them again.
- **Record only the app.** Playwright records the page and nothing else. A screen recorder sees everything: record one window or a region, turn on Do Not Disturb, close what is not the app, and **ask before recording anything other than the app** (another window, a terminal, a notification, another site the flow leads to).
- **Change nothing real.** Do not press buttons that send, pay, delete or invite on a real account. On the demo account, say which ones the film presses.

## Steps

### 1. Brief

One message that proposes, so the user can answer in a word: who watches, the one task the film shows, the length (45 to 90 seconds; one task per film), the app and the account, what is off-limits, the voice (three voices reading the first line, see step 4), voice only with no music unless asked, captions, and **anything that has to be installed** (above). Say what they will review, in order: the voice samples, the click path and script, then a draft film.

### 2. Explore, then write the click path

Explore the app before writing a word: open it (headless is fine once signed in), visit each screen of the task, and note the exact interface labels, what loads slowly, and what is on screen that must not be (a real email in a header, a support chat bubble, a cookie banner). **Cookie banners:** the recorder presses the most private choice ("Reject all") before the film starts, so note the button's exact name.

Write `path.md`: one row per step with the screen, the action, a selector, and what the viewer should see after it. Prefer role and text selectors (`getByRole('tab', {name: 'cURL'})`) over CSS classes; check the box each selector gives (an element can be present with no box, as a card's outer `<a>` was). Run the path once without recording (`DRY=1 node record.mjs`) and fix every step that fails or is late. Note the height of any sticky header: scrolls have to stop below it.

### 3. Script

One line per step, written to be said:

- **Spell identifiers as spoken.** "Opper API key", never `OPPER_API_KEY`: the voice read the variable letter by letter and the line grew from 7 to 10 seconds. Use the interface's labels exactly as they appear for everything else.
- Full, warm sentences. **Plan 140 words per minute of finished film.** The voice itself is faster (165 to 190 words a minute in four films), and the gaps for clicks and page loads take the rest. The picture does the pointing, so the line does not have to say "click here".
- One line per action group, so a bad line or a changed screen is a cheap retake.

### 4. Voice, measured

Make the voice before recording; the recording is timed to it. Models, scripts and what to do when nobody is there to choose are in [references/voice-and-review.md](references/voice-and-review.md).

1. **Three voices on the first line,** on `elevenlabs/eleven_v4`: shortlist three that fit (for a product tour: a clear, neutral narrator), render the first line in each and let the user pick. Nobody there to pick: use "Brian", say so, and deliver the other two samples with the film.
2. **One file per line**, measured (`tts.py`).
3. **Transcribe each line** for word times (`stt.py`, with brand names as key terms). Key every action to a word the transcript heard, not to the script: "Quickstart" came back as two words, "Quick Start".
4. **Lay the lines on one clock** with gaps that leave room for page loads and scrolls, and write `cues.json`: each line's start, its duration and its words. The recorder and the mux both read it, so a retime is one edit.

### 5. Record

Web apps with Playwright, desktop apps with the OS screen recorder. Code for both is in [references/recording.md](references/recording.md).

- **`recordVideo` at 1920x1080**, with `size` set as well as the viewport (without it the video is scaled down), and `deviceScaleFactor: 1`.
- **Draw the pointer in the page.** Headless recordings have no cursor. An init script adds a cursor that moves on an eased arc, a ring on each click, and highlight boxes around what the line names; it survives navigation.
- **Time actions to the voice.** A sync flash (one magenta frame) marks zero; then each action waits for its cue (`at(word(3, 'shell'))`). Land the highlight on the word; start a cursor move about half a second before it.
- **Hold on each result** until the line ends. Scroll in the page with an eased scroll, and **move the cursor after every scroll**: otherwise it rests on whatever scrolled under it (in the test it sat on an unrelated link while the line spoke of something else, and the frame review caught it). **Click on the centre, point beside:** an arrow resting on a small label hides it, so use `near()` for what is only named.
- **Log wanted against actual time** for every action. Anything more than 0.15 s late gets fixed and recorded again; the voice does not change.

**Or draw it instead of recording it.** When the screens are screenshots, a static build, a design or an app that does not exist yet, skip the recorder: put the screens in one HTML page with a function `seek(t)` that sets everything (screen, pointer, ring, highlight, camera, caption) from the time alone, and photograph the page once for every frame. Nothing can be late, the zoom is a CSS transform so text stays sharp at any size, and highlight boxes can be read from the page with `getBoundingClientRect()`. Code in [recording](references/recording.md#drawn-frame-by-frame). Two 50-second films made this way rendered in well under a minute each, with five browser tabs sharing the frames.

### 6. Picture

Details in [references/assembly.md](references/assembly.md).

- Convert the recording to constant 30 fps, find the flash, cut there.
- **Zoom and pan with FFmpeg** to the active area: keyframes of time, zoom and centre, eased, held between. A docs page or dashboard at 1x is unreadable on a phone; 1.5 to 1.8x on the active block worked. Keep the zoom still while the user reads, and move between keys during scrolls and line gaps.
- **Title and end cards are code:** an HTML card rendered to PNG at 1920x1080, joined with short crossfades. Frame 0 is the title card, so it is also the thumbnail.

### 7. Voice track and mux

Each line delayed to its start (`adelay`), mixed without normalising (`amix ... normalize=0`), loudness in two passes to about -16 LUFS (`track.py`), then joined with the picture and the captions: H.264, AAC 48 kHz, `+faststart`. Aim the peak at -2.0 dBTP so the encoded film stays under -1.5.

### 8. Captions

Transcribe the **finished voice track**, take the words from the script and only the timings from the transcript (`captions.py`): at most two lines of 42 characters, no overlaps, no word left alone, and code such as `async: true` kept together. Where the written form differs from the spoken one, caption the written form. Ship the `.srt` and a soft subtitle track; burning captions in needs an FFmpeg with libass.

### 9. Frame review, before delivery

Send a vision model (`review.py`; `gemini/gemini-3.8-flash` and `anthropic/claude-sonnet-5-5` both worked) a frame every 2 seconds plus one inside each line, each with **the words heard so far at that frame** (with the whole line it flagged boxes as "on the wrong line" that were right for the moment). Ask for defects only, as JSON, with SHIP or FIX:

- a spinner, skeleton or blank area
- a cursor, ring or box that is not on what the words name (a mis-click)
- a secret or personal data on screen
- a popup, banner or overlay covering the content
- text cut off by the zoom; a typo on a card

Treat each finding as a lead and look at that frame yourself: in the test two findings were wrong and one was a real fault. Then look at a contact sheet of the whole film yourself, and measure length and loudness. Say which checks were measured and which were judged.

### 10. Deliver

The film, the `.srt`, and the working folder (`path.md`, the lines, the recorder, the zoom keys and [`retake.sh`](references/assembly.md#one-command-for-a-retake)) so the next version is one command. Delete the saved session, and offer to remove what you installed. Say what the film shows, how long it is, which voice, and what the review found and fixed. If the film contradicts something the user said about their product, say so first.

## Desktop apps

The same steps, with three differences (commands in [recording](references/recording.md#desktop-apps)):

- **Record a window or region,** never the whole screen unasked: `screencapture -v -k -R<x,y,w,h>` on macOS (`-k` shows clicks), FFmpeg `gdigrab` on Windows or `x11grab` on Linux.
- **Who drives:** the agent, through its computer-use tools or the app's own scripting, or the user, following the click path while the voice plays in their ears. Either way the timing is looser than in a browser, so cut the recording to the voice (trim and hold each step) instead of timing the clicks to it.
- **Overlays come after:** the agent cannot draw inside another app, so highlight boxes are drawn in FFmpeg (`drawbox`) at the times and places in the click path, and blur masks cover any personal data.

## What a test run measured (2026-12)

A 53-second walkthrough of docs.opper.ai ("your first call"): 8 voice lines, 19 timed actions, none late after the fix. The voice cost about 5 cents, the transcriptions under a cent, and each frame review (33 frames) 7 to 11 cents. The recording took 46 seconds and the whole chain (record, zoom, cards, mux, captions, review) under three minutes, so retakes are cheap.
