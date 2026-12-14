# Assembly: zoom, cards, voice, captions, review

Everything after the recording. Each part is a small script that reads `cues.json`, so a retake runs the chain again
without hand edits. Requests to Opper follow [`opper-multimodal`](https://skills.opper.ai/opper-multimodal/SKILL.md)
(speech, transcription) and the compat chat endpoint (review); check the live OpenAPI spec for fields.

## Voice per line, measured

```python
# tts.py lines.json outdir voice_id model: one file per line, skipping files that exist, then durations.json
import base64, json, os, subprocess, sys, urllib.request
lines, out, voice, model = json.load(open(sys.argv[1])), sys.argv[2], sys.argv[3], sys.argv[4]
os.makedirs(out, exist_ok=True); durs = []
for i, text in enumerate(lines, 1):
    path = f"{out}/v{i}.mp3"
    if not os.path.exists(path):
        req = urllib.request.Request("https://api.opper.ai/v3/audio/speech", method="POST",
            data=json.dumps({"model": model, "input": text, "voice": voice, "format": "mp3"}).encode(),
            headers={"Authorization": "Bearer " + os.environ["OPPER_API_KEY"], "Content-Type": "application/json"})
        open(path, "wb").write(base64.b64decode(json.load(urllib.request.urlopen(req, timeout=180))["audio"]["b64_json"]))
    durs.append(float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path])))
json.dump(durs, open(f"{out}/durations.json", "w"))
```

Transcribe each line the same way (`POST /v3/audio/transcriptions` with the file as a data URI and
`"parameters": {"keyterms": [...]}`); the response's `words` carry `start` and `end` per word. Read the transcript
back once: it is also the cheapest check that every name was said right.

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
(the zoom multiplied along with the positions) made everything 3x and was only visible in the frames.

## Title and end cards

Write the card as HTML and let the same Playwright render it: real type, the product's colours, exact text.

```js
const card = (kicker, title, sub) => `<body style="margin:0;width:1920px;height:1080px;display:flex;flex-direction:column;
  justify-content:center;padding-left:200px;box-sizing:border-box;background:#fbfcfc;font-family:Inter,sans-serif">
  <div style="font-size:34px;color:#1f9e88;font-weight:600">${kicker}</div>
  <div style="font-size:112px;font-weight:700;color:#14181d;margin-top:18px">${title}</div>
  <div style="font-size:44px;color:#5b6470;margin-top:22px">${sub}</div></body>`;
await page.setContent(card('Opper docs', 'Your first call', 'From the docs to a working call, in under a minute'));
await page.screenshot({ path: 'title.png' });
```

Use the product's logo from its official SVG if the user has one; never redraw a logo by eye.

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

## Voice track

```python
# each line at its film start, mixed without normalising, then two-pass loudness to -16 LUFS
fc = "".join(f"[{i}]aformat=sample_rates=48000:channel_layouts=stereo,adelay={int(s * 1000)}:all=1[a{i}];"
             for i, s in enumerate(starts))
fc += "".join(f"[a{i}]" for i in range(len(starts))) + f"amix=inputs={len(starts)}:normalize=0,apad,atrim=0:{total}[m]"
# ffmpeg -i v1.mp3 ... -filter_complex fc -map [m] -ar 48000 voice-raw.wav
# pass 1: loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json, read the JSON (the last {...} block of stderr)
# pass 2: loudnorm with measured_I, measured_TP, measured_LRA, measured_thresh, offset and linear=true
```

Join: `ffmpeg -i picture.mp4 -i voice.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -movflags +faststart`.
Measure the result (`ebur128=peak=true`): the test film read -15.8 LUFS integrated, -1.4 dBFS peak.

## Captions

1. Transcribe the final mix (mono 16 kHz MP3 is plenty) with the brand names as key terms.
2. For each line, take the transcript words inside its time span. If their count matches the script's words, give
   each script word its transcript timing; if not (a name said as two words), spread the line's words over the span.
3. Close a cue at a sentence end, at a comma once the cue has 16 characters or more, or at 34 characters, unless only
   a few words of the sentence are left (keep them, up to about 48 characters). End each cue just before the next.
4. Where a line is spoken differently from how it is written (`meta.routing.served`, `OPPER_API_KEY`), caption the
   written form: keep a second list of lines for captions.

```bash
ffmpeg -i film-clean.mp4 -i film.srt -map 0 -map 1 -c copy -c:s mov_text -metadata:s:s:0 language=eng film.mp4
```

## Frame review by a vision model

Pick a vision model from `GET /v3/models` (one that takes images on the compat endpoint), sample a frame every
2 seconds plus one at 60% of each line, and send them in one request:

```python
content = [{"type": "text", "text": "You review frames of a narrated screen-recording walkthrough before it is delivered. "
  "For each frame you get its time and the words heard so far in the current line (the action for a word lands as it "
  "is said, so judge the frame against the last words). Report only real defects: a loading spinner, skeleton or blank "
  "area; a cursor, click ring or highlight box that is not on the thing the words name; a secret or personal data on "
  "screen (API key value, token, password, email address, a real person's name or photo, an account id); a popup, "
  "cookie banner or overlay covering the content; text cut off by the frame; a typo on a title or end card. "
  "Placeholders such as your-api-key are fine. Answer JSON only: "
  '{"defects":[{"t":seconds,"kind":"...","detail":"..."}],"verdict":"SHIP" or "FIX"}'}]
for t in times:   # JPEG at 1280 wide keeps 30+ frames in one request
    content += [{"type": "text", "text": f"t={t}s, heard: {heard_so_far(t)}"},
                {"type": "image_url", "image_url": {"url": "data:image/jpeg;base64," + jpeg_b64(t)}}]
# POST /v3/compat/chat/completions {"model": ..., "messages": [{"role": "user", "content": content}],
#                                   "response_format": {"type": "json_object"}}
```

What it did in the test: given whole lines, it flagged three "mismatches", of which the two it was sure about were
wrong; given the words heard so far, it found the one real fault (the cursor left on an unrelated link after a
scroll) and, after the fix, returned SHIP. Open each flagged frame yourself before changing anything.

## Delivery checks

- `ffprobe`: 1920x1080, 30 fps constant, H.264 and AAC 48 kHz, the length you planned.
- A contact sheet (`fps=1/2,scale=384:-1,tile=6x5`) looked at by the agent, plus full-size frames at each zoom hold.
- Loudness and peak measured, not assumed.
- The saved session deleted; no real data in the working folder.
