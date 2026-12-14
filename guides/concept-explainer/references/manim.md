# Manim: maths, graphs, algorithms and numbers that move

[Manim Community](https://www.manim.community) (MIT) renders animation from Python. It is the renderer for an idea
made of shapes, arrows, counters and curves: a queue filling, a request moving through a chain, a price that changes
with load. This file is drawn from three in-house films that worked: routing by capacity (1:53), profile-aware pools
(1:32) and how fallbacks work (0:55).

## Setup

Manim runs in its own uv venv and needs Cairo and Pango (it draws text with Pango), plus FFmpeg on the path.

```bash
brew install cairo pango pkg-config ffmpeg          # macOS; Debian/Ubuntu: apt install libcairo2-dev libpango1.0-dev pkg-config ffmpeg
uv venv --python 3.12 .venv-manim
VIRTUAL_ENV=$PWD/.venv-manim uv pip install manim
.venv-manim/bin/manim --version                     # Manim Community v0.22.1 in 2026-12
```

- **Fonts:** Pango needs a font it can load, not a web font. Name a system font (`"Avenir Next"` on macOS) or
  download a TTF and wrap the scene in `with register_font("Inter.ttf"):`. A `.woff2` does nothing. Code goes in a
  monospace font (`"Menlo"`, or a TTF such as JetBrains Mono).
- **Draft:** `manim -ql --fps 15 scene.py Scene` (seconds). **Final:** `manim -r 1920,1080 --fps 30 scene.py Scene`.
  **A still** (the cover, a storyboard frame): `manim -s -r 1920,1080 scene.py Cover`.
- Output lands in `media/videos/<file>/<quality>/` and `media/images/<file>/`.

## The clock: `cues.json`, `upto(t)` and `W(line, word)`

```python
import json, re
from manim import *

C = json.load(open("cues.json")); A = C["starts"]       # written by the plan step from the measured voice

def W(line, word, n=0):
    """Scene time at which `word` is said in voice line `line` (1-based): the line's start plus the word's start."""
    key = re.sub(r"[^a-z0-9]", "", word.lower())
    hits = [s for w, s in C["words"][line - 1] if re.sub(r"[^a-z0-9]", "", w.lower()).startswith(key)]
    return A[line - 1] + hits[n]                      # n picks the second "models" in "backup models in the models array"

class Explainer(Scene):
    def upto(self, t):
        """Wait until scene time t. Animations happen between waits, so the picture is on time for the voice."""
        d = t - self.time
        if d < -.1:
            print(f"LATE by {-d:.2f}s for cue at {t:.2f}")   # merge or shorten the animations before this cue
        if d > 1 / 60:
            self.wait(d)

    def construct(self):
        self.upto(W(3, "fails")); self.play(provider.animate.set_stroke(RED_), run_time=.35)
```

The plan step that writes `cues.json`:

```python
import json
LEAD, GAP, TAIL = 1.5, 0.8, 1.6                        # opening slide, gap between lines, hold at the end
d = json.load(open("voice/durations.json")); A = []; t = LEAD + .3
for x in d: A.append(round(t, 2)); t += x + GAP
words = [[(w["word"], w["start"]) for w in json.load(open(f"voice/v{i}.words.json"))["words"]] for i in range(1, len(d) + 1)]
json.dump({"lead": LEAD, "starts": A, "durations": d, "words": words, "end": round(A[-1] + d[-1] + TAIL, 2)},
          open("cues.json", "w"))
```

The earlier films typed the offsets by hand (`A = [LEAD + a for a in (0.6, 12.5, ...)]`, from `silencedetect`); the
word lookup removes that step and keeps every beat on its word after a retake.

**Continuous motion** (a clock that drives counters, dots moving along paths, bars filling) uses a `ValueTracker`
that advances with `dt` and updaters that read it, so dozens of objects move while `upto` waits:

```python
self.clk = ValueTracker(0); self.clk.add_updater(lambda m, dt: m.increment_value(dt)); self.add(self.clk)
def upto(self, t):
    self.clk.set_value(self.time); d = t - self.time
    if d > 1 / 60: self.wait(d)
# every moving dot is a list of (time, position) keyframes; one updater places it from clk each frame
```

Clear all updaters before the closing fade, or the fade fights them.

## The house style

What the liked films share. Keep it unless the brief asks for another look.

```python
FONT = "Avenir Next"
BL = "#58C4DD"; OR = "#FF9F5A"; TEAL_ = "#5CD0B3"; YEL = "#FFD54A"; RED_ = "#FC6255"
GREY_ = "#8A9099"; DIM = "#2A3038"; EDGE = "#5B6470"; CARD = "#151A21"; BG = "#0E1116"
config.background_color = BG

def T(s, size=26, color=WHITE, weight=NORMAL, font=FONT):
    return Text(s, font=font, font_size=size, color=color, weight=weight)

def card(x, y, w, h, col=EDGE):
    return RoundedRectangle(width=w, height=h, corner_radius=.2, stroke_color=col, stroke_width=2.5,
                            fill_color=CARD, fill_opacity=1).move_to([x, y, 0])
```

- **Dark background, one accent per meaning:** blue for the customer or the request, teal for success and "inside the
  profile", red for errors and limits, yellow for rules and lines you must not cross, grey for context.
- **A title and a subtitle per scene** at the top (`T(a, 38-40, WHITE, SEMIBOLD)` at y 3.4 to 3.5, subtitle 24 grey at
  y 2.85 to 2.95). The title changes at the line boundary, with the old one leaving upward as the new one arrives.
- **"Illustrative numbers"** (or "Illustrative names and numbers") in grey, 18, bottom right, for the whole film when
  anything on screen is invented.
- **Cards, not bare text:** rounded rectangles on a slightly lighter fill, labels centred, numbers in the accent colour.
- **Requests are dots** that travel along smooth paths (`MoveAlongPath` over `set_points_smoothly`) and change colour
  on the outcome. Things that fill are slots, not percentages.
- **A failure is a badge on the box's corner** (a red ring with a cross on a background disc), never a cross over the
  label: in the test the cross sat on "Provider X" until it moved to the corner.
- **Live numbers** (`7 / 10`, `429s: 5`) are `always_redraw` or a `become` on a key change, so they count as things move.
- **An opening slide that is also the cover:** a big two-colour title, a one-line promise, and a small version of the
  film's key diagram. Render it as a still (`Cover` scene) for the thumbnail and keep it as frame 0.
- **Layout:** the frame is 14.2 by 8 units. Keep text inside x of plus or minus 6.6. Code in a 24 to 26 point monospace
  line runs about 0.3 units per character: count before placing (`models = ["eu-host/model-a", ...]` ran off the
  right edge at 26 and fit at 24, centred).

## Scene changes and late cues

Each `self.play` takes its `run_time` before the next `upto` can wait, so a chain of transitions pushes later cues
back. In the fallbacks film, five cues were late (up to 0.6 s) until each scene change became one call:

```python
def title(a, b="", extra=(), rt=.5):     # the new title, the old one out, and anything else, in one animation
    ...
    self.play(*title_anims, *extra, run_time=rt)

self.upto(A[4] - .3)
title("A rule can take one out", "skipped, with no error",
      [FadeOut(old_badge), FadeOut(dot), chain[0][0].animate.set_stroke(EDGE)])
```

The first scene arrives with the opening slide leaving, in the same call, so the first line does not wait for it.

## Stills for a storyboard

Before animating a long film, render one still per scene (`manim -s`) with the scene at its key moment, and show them
beside their lines. The profile-pools film kept the stills in their own file (`stills.py`) with the palette and the
helpers, and the animated scene imported them, so the storyboard and the film share one look by construction.

## Transparent layers

To put a Manim diagram over HyperFrames or a generated clip: `manim -r 1920,1080 --fps 30 --format mov -t scene.py
Layer` writes a qtrle `.mov` with alpha; FFmpeg `overlay` places it. Read the same `cues.json` in both.

## The mux

Lay `voice/v1..vN.mp3` at the line starts, bring the track to -16 LUFS in two passes, join it with the render, and
attach the cover:

```python
import json, subprocess
c = json.load(open("cues.json")); A, n = c["starts"], len(c["starts"])
run = lambda *a: subprocess.run(["ffmpeg", "-v", "error", "-y", *a], check=True)
ins = sum([["-i", f"voice/v{i + 1}.mp3"] for i in range(n)], [])
fc = "".join(f"[{i}]aformat=sample_rates=48000:channel_layouts=stereo,adelay={int(a * 1000)}:all=1[a{i}];" for i, a in enumerate(A))
fc += "".join(f"[a{i}]" for i in range(n)) + f"amix=inputs={n}:normalize=0,apad,atrim=0:{c['end']}[m]"
run(*ins, "-filter_complex", fc, "-map", "[m]", "-ar", "48000", "voice/voice-raw.wav")
m = subprocess.run(["ffmpeg", "-i", "voice/voice-raw.wav", "-af", "loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json",
                    "-f", "null", "-"], capture_output=True, text=True).stderr
j = json.loads(m[m.rindex("{"):m.rindex("}") + 1])
run("-i", "voice/voice-raw.wav", "-af", f"loudnorm=I=-16:TP=-1.5:LRA=11:measured_I={j['input_i']}:measured_TP={j['input_tp']}"
    f":measured_LRA={j['input_lra']}:measured_thresh={j['input_thresh']}:offset={j['target_offset']}:linear=true",
    "-ar", "48000", "voice/voice.wav")
run("-i", "cover.png", "-q:v", "2", "voice/cover.jpg")
run("-i", "render.mp4", "-i", "voice/voice.wav", "-i", "voice/cover.jpg", "-map", "0:v", "-map", "1:a", "-map", "2",
    "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-disposition:v:1", "attached_pic", "-movflags", "+faststart", "film.mp4")
```

- `normalize=0` keeps each line at its own level; `amix` would otherwise divide by the number of inputs.
- **No `-shortest`** with the cover: it is a one-frame stream and the film came out a fraction of a second long.
- With a subtitle track as well, map the streams explicitly and keep the cover's disposition:
  `-map 0:v:0 -map 0:a -map 0:v:1 -map 1 -c copy -c:s mov_text -disposition:v:1 attached_pic`.
- The earlier films did this as a shell script (`mux.sh`) with the delays typed in; reading `cues.json` keeps the
  picture and the voice on one source of times.

Measured on the fallbacks film: -16.0 LUFS, -1.4 dBFS peak, 55.16 s, picture and sound the same length.
