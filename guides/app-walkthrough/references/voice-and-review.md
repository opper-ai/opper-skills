# Voice, captions and frame review

The steps every narrated film shares, as small scripts that ran as written in December 2026. Save each one under the
name in its first line. `app-walkthrough` and `concept-explainer` carry the same copy of this file, so either skill
works when it is installed alone.

All of them read the key from `OPPER_API_KEY`. Never print the key, and never write it into a script.

## Which models

Model lists change. Check that an id is still listed before using it, and pick the nearest one if it is gone.

| Job | Worked in 2026-12 | Where to check |
|---|---|---|
| Voice | `elevenlabs/eleven_v4` | `GET /v3/audio/models?type=tts` |
| Word times | `elevenlabs/scribe_v2`, with names in `parameters.keyterms` | `GET /v3/audio/models?type=stt` (word timestamps are mentioned in `description`, there is no flag for them) |
| Frame review | `gemini/gemini-3.8-flash` or `anthropic/claude-sonnet-5-5` | `GET /v3/models` (one that takes images) |

## Choosing the voice

List them with `GET /v3/audio/voices?model=elevenlabs/eleven_v4`. Render the first line of the script in three that fit
and let the user choose by ear.

**You cannot hear them, so do not claim to.** A transcript shows that the words are right, not that the voice sounds
good. If the user is not there to choose, use "Brian" from that list, say so when you deliver, and send the other two
samples with the film: changing the voice later is one retake.

## One file per line

```python
# tts.py lines.json outdir voice_id [model]: one mp3 per line, skipping files that exist, then durations.json
import base64, json, os, subprocess, sys, urllib.request
lines, out, voice = json.load(open(sys.argv[1])), sys.argv[2], sys.argv[3]
model = sys.argv[4] if len(sys.argv) > 4 else "elevenlabs/eleven_v4"
os.makedirs(out, exist_ok=True); durs = []
for i, text in enumerate(lines, 1):
    path = f"{out}/v{i}.mp3"
    if not os.path.exists(path):
        req = urllib.request.Request("https://api.opper.ai/v3/audio/speech", method="POST",
            data=json.dumps({"model": model, "input": text, "voice": voice, "format": "mp3"}).encode(),
            headers={"Authorization": "Bearer " + os.environ["OPPER_API_KEY"], "Content-Type": "application/json"})
        audio = json.load(urllib.request.urlopen(req, timeout=180))["audio"]["b64_json"]
        open(path, "wb").write(base64.b64decode(audio))
    durs.append(float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                               "-of", "csv=p=0", path])))
json.dump(durs, open(f"{out}/durations.json", "w")); print("seconds per line:", durs)
```

A changed line keeps its old file, so delete that line's `v<n>.mp3` and its transcript before running again.

## Word times

```python
# stt.py audio out.json [name ...]: transcript with word times; extra arguments are names to spell right
import base64, json, os, subprocess, sys, urllib.request
src, out, names = sys.argv[1], sys.argv[2], sys.argv[3:]
mp3 = subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-vn", "-ac", "1", "-ar", "16000", "-b:a", "64k", "-f", "mp3", "-"],
                     capture_output=True, check=True).stdout
body = {"model": "elevenlabs/scribe_v2", "audio": "data:audio/mpeg;base64," + base64.b64encode(mp3).decode()}
if names: body["parameters"] = {"keyterms": names}
req = urllib.request.Request("https://api.opper.ai/v3/audio/transcriptions", method="POST", data=json.dumps(body).encode(),
    headers={"Authorization": "Bearer " + os.environ["OPPER_API_KEY"], "Content-Type": "application/json"})
r = json.load(urllib.request.urlopen(req, timeout=300))
r["words"] = [w for w in r["words"] if w["word"].strip()]
json.dump(r, open(out, "w")); print(r["text"])
```

Run it once per line and read what it prints: a name said wrong is cheapest to fix now.

## The voice track

Each line at its start, mixed at its own level, then two loudness passes to -16 LUFS. The peak target is -2.0 dBTP, not
-1.5: AAC encoding raises peaks a little, and two films made with -1.5 measured -1.4 in the finished file.

```python
# track.py voicedir offset total out.wav: cues.json starts + offset, mixed and levelled
import json, subprocess, sys
vdir, offset, total, out = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), sys.argv[4]
starts = [s + offset for s in json.load(open("cues.json"))["starts"]]; n = len(starts)
fc = "".join(f"[{i}]aformat=sample_rates=48000:channel_layouts=stereo,adelay={int(s * 1000)}:all=1[a{i}];"
             for i, s in enumerate(starts))
fc += "".join(f"[a{i}]" for i in range(n)) + f"amix=inputs={n}:normalize=0,apad,atrim=0:{total}[m]"
ins = sum([["-i", f"{vdir}/v{i + 1}.mp3"] for i in range(n)], [])
subprocess.run(["ffmpeg", "-v", "error", "-y", *ins, "-filter_complex", fc, "-map", "[m]", "-ar", "48000", out + ".raw.wav"], check=True)
def loudnorm(extra, *dest):
    err = subprocess.run(["ffmpeg", "-hide_banner", "-y", "-i", out + ".raw.wav", "-af",
                          "loudnorm=I=-16:TP=-2.0:LRA=11:print_format=json" + extra, *dest],
                         capture_output=True, text=True, check=True).stderr
    return json.loads(err[err.rindex("{"):err.rindex("}") + 1])
m = loudnorm("", "-f", "null", "-")
r = loudnorm(f":linear=true:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
             f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}", "-ar", "48000", out)
print("loudness", r["output_i"], "LUFS, peak", r["output_tp"], "dBTP,", r["normalization_type"])
```

`normalization_type` can come back `dynamic` although the script asks for `linear`: the plain gain would have pushed a
peak over the target, so FFmpeg evens the level out instead. For a voice-only track that is fine. Measure the finished
film either way: `ffmpeg -i film.mp4 -af ebur128=peak=true -f null -` should read about -16 LUFS with a peak under -1.5.

## Captions

The words come from the script and only the times from the transcript, so code and product names are spelled as written.
Transcribe the voice track, and give the script a file of caption lines (`captions.json`): the same lines as the voice,
with the written form where it differs ("meta dot routing" is captioned `meta.routing`).

```python
# captions.py captions.json words.json out.srt: at most two lines of 42 characters, no overlaps, no stray words
import difflib, json, re, sys
lines, T = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))["words"]
norm = lambda s: re.sub(r"[^a-z0-9]", "", s.lower())
W = [(w, i) for i, line in enumerate(lines) for w in line.split()]           # (written word, its line)
st, en = [None] * len(W), [None] * len(W)
for a, b, size in difflib.SequenceMatcher(None, [norm(w) for w, _ in W], [norm(t["word"]) for t in T], autojunk=False).get_matching_blocks():
    for k in range(size): st[a + k], en[a + k] = T[b + k]["start"], T[b + k]["end"]
i = 0
while i < len(W):                         # words written differently from how they are said ("202") share the gap they sit in
    if st[i] is not None: i += 1; continue
    j = i
    while j < len(W) and st[j] is None: j += 1
    n = j - i; lo = en[i - 1] if i else 0; hi = st[j] if j < len(W) else lo + .35 * n
    if W[i][1] != W[i - 1][1]: lo = max(lo, hi - .35 * n)                     # at a line's start, stay near its next word
    for k in range(n): st[i + k], en[i + k] = lo + (hi - lo) * k / n, lo + (hi - lo) * (k + 1) / n
    i = j
text = lambda g: " ".join(W[k][0] for k in g)
glued = lambda k: bool(re.search(r"\w:$", W[k][0]) and k + 1 < len(W) and re.match(r"(true|false|null|\d|[\"'\[{])", W[k + 1][0]))
def split(g, limit, punct=14):            # the best place to break: near the middle, after punctuation, never inside "async: true"
    def score(m):
        a, b = text(g[:m]), text(g[m:])
        return (abs(len(a) - len(b)) - (punct if re.search(r"[,;:.?!]$", a) else 0)
                + 500 * glued(g[m - 1]) + 100 * (max(len(a), len(b)) > limit))
    m = min(range(1, len(g)), key=score); return g[:m], g[m:]
def fit(g): return [g] if len(text(g)) <= 80 or len(g) < 2 else sum((fit(p) for p in split(g, 80, 60)), [])
cues = []
for i in range(len(lines)):               # a cue never crosses a voice line; a sentence of a few words joins its neighbour
    own, sentences, cur = [k for k in range(len(W)) if W[k][1] == i], [], []
    for k in own:
        cur.append(k)
        if re.search(r"[.?!][\"')]?$", W[k][0]) or k == own[-1]: sentences.append(cur); cur = []
    merged = []
    for s in sentences:
        if merged and min(len(text(s)), len(text(merged[-1]))) < 16 and len(text(merged[-1] + s)) <= 80: merged[-1] += s
        else: merged.append(s)
    cues += sum((fit(s) for s in merged), [])
def ts(t): ms = round(t * 1000); return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"
out = []
for n, g in enumerate(cues):
    end = en[g[-1]] + .25
    if n + 1 < len(cues): end = min(end, st[cues[n + 1][0]] - .04)
    body = text(g) if len(text(g)) <= 42 else "\n".join(text(p) for p in split(g, 42))
    out.append(f"{n + 1}\n{ts(st[g[0]])} --> {ts(end)}\n{body}\n")
open(sys.argv[3], "w").write("\n".join(out)); print("\n".join(out))
```

Read the result once. Ship the `.srt` and a soft subtitle track in the film (`-c:s mov_text`). Burning captions in needs
an FFmpeg with libass (Homebrew's FFmpeg 8 has neither `subtitles` nor `drawtext`); without it, render caption images and
overlay them.

## Frame review by a vision model

One request with a frame every 2 seconds plus one inside each spoken stretch, each with the words heard so far.

```python
# review.py film.mp4 words.json [model]: defects only, as JSON, with SHIP or FIX
import base64, json, os, subprocess, sys, urllib.request
film, T = sys.argv[1], json.load(open(sys.argv[2]))["words"]
model = sys.argv[3] if len(sys.argv) > 3 else "gemini/gemini-3.8-flash"
total = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", film]))
runs = [[T[0]]]                                                              # spoken stretches, split at pauses
for a, b in zip(T, T[1:]): runs.append([b]) if b["start"] - a["end"] > .5 else runs[-1].append(b)
times = sorted({float(t) for t in range(0, int(total), 2)} | {round(r[0]["start"] + .6 * (r[-1]["end"] - r[0]["start"]), 2) for r in runs})
def heard(t):
    for r in runs:
        if r[0]["start"] <= t <= r[-1]["end"] + .5: return " ".join(w["word"] for w in r if w["start"] <= t)
    return "(no voice: a pause, a title or an end card)"
def jpeg(t):
    return base64.b64encode(subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t), "-i", film, "-map", "0:v:0", "-frames:v", "1",
        "-vf", "scale=1280:-1", "-q:v", "4", "-f", "image2", "-c:v", "mjpeg", "-"], capture_output=True, check=True).stdout).decode()
content = [{"type": "text", "text": "You review frames of a narrated video before it is delivered. For each frame you get its "
    "time and the words heard so far (the picture for a word lands as it is said, so judge each frame against the last words). "
    "Report only real defects: a loading spinner, skeleton or blank area; a cursor, click ring or highlight that is not on the "
    "thing the words name; a secret or personal data on screen (an API key value, token, password, email address, a real "
    "person's name or photo, an account id); a popup, cookie banner or overlay covering the content; overlapping, garbled or "
    "cut-off text; a leftover from the previous scene; a number or label the words contradict; a typo. Placeholders such as "
    'your-api-key are fine. Answer JSON only: {"defects":[{"t":seconds,"kind":"...","detail":"..."}],"verdict":"SHIP" or "FIX"}'}]
for t in times:
    content += [{"type": "text", "text": f"t={t}s, heard: {heard(t)}"},
                {"type": "image_url", "image_url": {"url": "data:image/jpeg;base64," + jpeg(t)}}]
req = urllib.request.Request("https://api.opper.ai/v3/compat/chat/completions", method="POST",
    data=json.dumps({"model": model, "messages": [{"role": "user", "content": content}], "response_format": {"type": "json_object"}}).encode(),
    headers={"Authorization": "Bearer " + os.environ["OPPER_API_KEY"], "Content-Type": "application/json"})
print(len(times), "frames", json.load(urllib.request.urlopen(req, timeout=600))["choices"][0]["message"]["content"])
```

Treat each finding as a lead and open that frame yourself before changing anything. Given whole lines instead of the
words heard so far, the reviewer flagged boxes that were right for the moment, and a frame caught halfway through a
crossfade reads as garbled text: look half a second to either side. It also misses things, so look at a
contact sheet of the whole film (`ffmpeg -i film.mp4 -map 0:v:0 -vf fps=1/2,scale=384:-1,tile=6x6 -frames:v 1 sheet.png`).
