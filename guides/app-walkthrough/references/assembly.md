# Assembly: the clock, zoom, cards, mux and retakes

Each part is a small script that reads `cues.json`, so a retake runs the chain again without hand edits
([`retake.sh`](#one-command-for-a-retake)). The voice, the voice track, the captions and the frame review are in
[voice-and-review.md](voice-and-review.md).

## The clock: `cues.json`

Made before recording, from the measured voice lines and their transcripts (`tts.py` and `stt.py`).

```python
# cues.py: lay the lines on the recording clock; GAPS is the silence before each line, in seconds
import json
GAPS, TAIL = [1.0, 0.8, 1.7], 1.6        # one per line: 0.8 between lines, 1.5 or more where a page loads or scrolls
d = json.load(open("voice/durations.json")); starts, t = [], 0.0
assert len(GAPS) == len(d), f"{len(d)} lines, {len(GAPS)} gaps"
for gap, x in zip(GAPS, d): t += gap; starts.append(round(t, 3)); t += x
words = [json.load(open(f"voice/t{i + 1}.json"))["words"] for i in range(len(d))]
json.dump({"starts": starts, "durations": d, "words": words, "end": round(t + TAIL, 3)}, open("cues.json", "w"))
print(starts, "end", round(t + TAIL, 2))
```

## The camera: zoom and pan with FFmpeg

Keyframes are `[time, zoom, centre x, centre y]` on the recording clock, in 1920x1080 pixels. The camera eases between
keys and holds where two keys are equal. `zoompan` crops in whole pixels, which judders on slow moves, so it runs on a
2x upscale.

```python
# zoom.py keys.json 30 > zoom.txt, then: ffmpeg -i rec.mp4 -filter_script:v zoom.txt ... zoomed.mp4
import json, sys
keys, fps, S = json.load(open(sys.argv[1])), float(sys.argv[2]), 2
T = f"(in/{fps})"
def ease(a, b, t0, t1):
    s = f"clip(({T}-{t0})/{t1 - t0},0,1)"; return f"({a}+({b - a})*{s}*{s}*(3-2*{s}))"
def piecewise(i):                      # i = 1 zoom, 2 centre x, 3 centre y; only positions scale with the upscale
    k = S if i > 1 else 1; e = str(keys[-1][i] * k)
    for a, b in reversed(list(zip(keys, keys[1:]))):
        e = f"if(lt({T},{b[0]}),{ease(a[i] * k, b[i] * k, a[0], b[0]) if a[i] != b[i] else a[i] * k},{e})"
    return e
print(f"scale=3840:2160:flags=lanczos,zoompan=z='{piecewise(1)}':x='{piecewise(2)}-iw/zoom/2'"
      f":y='{piecewise(3)}-ih/zoom/2':d=1:s=1920x1080:fps={fps:g}")
```

The test film's keys: full page while the home page loads and the first click happens, 1.55x on step one, 1.7x on the
code block, 1.6x on step three, moving only during scrolls. Check a frame inside every key's hold: one wrong scale
(the zoom multiplied along with the positions) made everything 3x and was only visible in the frames. Where the page
has a sticky header, set the centre so the header is wholly in or wholly out of the picture: a zoom that cuts it in
half looks like a mistake.

## Title and end cards

Write the card as HTML and let the same Playwright render it: real type, the product's colours, exact text.

```js
// cards.mjs: title.png and end.png
import { chromium } from 'playwright';
const card = (kicker, title, sub) => `<body style="margin:0;width:1920px;height:1080px;display:flex;flex-direction:column;
  justify-content:center;padding-left:200px;box-sizing:border-box;background:#fbfcfc;font-family:Inter,sans-serif">
  <div style="font-size:34px;color:#1f9e88;font-weight:600">${kicker}</div>
  <div style="font-size:112px;font-weight:700;color:#14181d;margin-top:18px">${title}</div>
  <div style="font-size:44px;color:#5b6470;margin-top:22px">${sub}</div></body>`;
const browser = await chromium.launch({ channel: 'chrome' });
const page = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
for (const [file, ...text] of [
  ['title.png', 'Opper docs', 'Your first call', 'From the docs to a working call, in under a minute'],
  ['end.png', 'docs.opper.ai', 'Make your first call', 'All you need is an API key'],
]) { await page.setContent(card(...text)); await page.screenshot({ path: file }); }
await browser.close();
```

Use the product's logo from its official SVG if the user has one; without one, set the name in type. Never redraw a
logo by eye.

## Picture: cards, recording, cards

```bash
# title 2.5 s, recording, end card; 0.4 s crossfades; a 0.6 s fade out at the end
ffmpeg -loop 1 -t 2.5 -framerate 30 -i title.png -i raw/zoomed.mp4 -loop 1 -t $END_LEN -framerate 30 -i end.png \
  -filter_complex "[0]fps=30,format=yuv420p,setsar=1,settb=1/30[a];[1]fps=30,format=yuv420p,setsar=1,settb=1/30[b];\
[2]fps=30,format=yuv420p,setsar=1,settb=1/30[c];[a][b]xfade=transition=fade:duration=0.4:offset=2.1[ab];\
[ab][c]xfade=transition=fade:duration=0.4:offset=$END_AT,fade=t=out:st=$FADE_AT:d=0.6[v]" \
  -map "[v]" -c:v libx264 -crf 17 -r 30 raw/picture.mp4
```

- `xfade` needs every input on the same frame rate and timebase (`fps=30,...,settb=1/30`); without it FFmpeg stops
  with a timebase mismatch.
- With a 2.5 s title and a 0.4 s crossfade, recording time 0 is film time 2.1: add that to every line start.
- Durations in filter options need a leading zero (`d=0.6`, not `d=.6`).

## The mux

The voice track (`track.py`), its transcript and the captions come from [voice-and-review.md](voice-and-review.md). The
captions are timed on the voice track, which already runs on the film's clock, so picture, voice and subtitles go
together in one step:

```bash
ffmpeg -i raw/picture.mp4 -i raw/voice.wav -i film.srt -map 0:v -map 1:a -map 2 -c:v copy -c:a aac -b:a 192k \
  -c:s mov_text -metadata:s:s:0 language=eng -movflags +faststart film.mp4
```

## One command for a retake

Keep this with the film. Change a line, a selector or a zoom key and run it again: only what changed is made anew.

```bash
# retake.sh: voice, clock, recording, picture, track, captions, film, review. VOICE is the voice id, NAMES the key terms
set -e; cd "$(dirname "$0")"; mkdir -p raw
ff() { ffmpeg -v error -y "$@"; }; calc() { python3 -c "print(round($1,3))"; }
python3 tts.py lines.json voice "$VOICE"
for f in voice/v*.mp3; do t=voice/t$(basename "$f" .mp3 | tr -d v).json; [ -f "$t" ] || python3 stt.py "$f" "$t" $NAMES; done
python3 cues.py; node record.mjs
ff -i raw/walk.webm -vf fps=30 -c:v libx264 -crf 14 -pix_fmt yuv420p raw/cfr.mp4
ff -ss "$(python3 syncflash.py raw/cfr.mp4)" -i raw/cfr.mp4 -c:v libx264 -crf 14 -pix_fmt yuv420p raw/rec.mp4
python3 zoom.py keys.json 30 > zoom.txt
ff -i raw/rec.mp4 -filter_script:v zoom.txt -c:v libx264 -crf 16 -pix_fmt yuv420p raw/zoomed.mp4
node cards.mjs
END_LEN=3; END_AT=$(calc "2.1+$(ffprobe -v error -show_entries format=duration -of csv=p=0 raw/zoomed.mp4)-0.4")
TOTAL=$(calc "$END_AT+$END_LEN"); FADE_AT=$(calc "$TOTAL-0.6")
N="fps=30,format=yuv420p,setsar=1,settb=1/30"
ff -loop 1 -t 2.5 -framerate 30 -i title.png -i raw/zoomed.mp4 -loop 1 -t $END_LEN -framerate 30 -i end.png -filter_complex \
  "[0]$N[a];[1]$N[b];[2]$N[c];[a][b]xfade=transition=fade:duration=0.4:offset=2.1[ab];[ab][c]xfade=transition=fade:duration=0.4:offset=$END_AT,fade=t=out:st=$FADE_AT:d=0.6[v]" \
  -map "[v]" -c:v libx264 -crf 17 -r 30 raw/picture.mp4
python3 track.py voice 2.1 "$TOTAL" raw/voice.wav
python3 stt.py raw/voice.wav raw/words.json $NAMES; python3 captions.py captions.json raw/words.json film.srt
ff -i raw/picture.mp4 -i raw/voice.wav -i film.srt -map 0:v -map 1:a -map 2 -c:v copy -c:a aac -b:a 192k -c:s mov_text \
  -metadata:s:s:0 language=eng -movflags +faststart film.mp4
python3 review.py film.mp4 raw/words.json
```

`NAMES` is split on spaces, so it holds one-word names only; pass longer names to `stt.py` by hand.

## Delivery checks

- `ffprobe`: 1920x1080, 30 fps constant, H.264 and AAC 48 kHz, the length you planned.
- A contact sheet (`fps=1/2,scale=384:-1,tile=6x5`) looked at by the agent, plus full-size frames at each zoom hold.
- Loudness and peak measured on the finished film, not assumed: about -16 LUFS, peak under -1.5 dBTP.
- The film does what its title card says: a card that promised "Search by task" opened a film that never searched.
- The saved session deleted; no real data in the working folder.
