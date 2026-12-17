# Recording: Playwright for web apps, the OS recorder for desktop apps

The code below is what made the test film. Adapt the selectors and cues; keep the structure: one overlay script, one
recorder that reads `cues.json`, a sync flash, and a log of wanted against actual times.

## The browser: use the Chrome that is already there

`chromium.launch({ channel: 'chrome' })` drives the user's installed Google Chrome with a fresh, empty profile: no
bookmarks, no logins, nothing of theirs on screen. Playwright then needs only its own small video encoder. Playwright's
own Chromium is the fallback when Chrome is missing (drop `channel` everywhere).

```bash
npm i playwright                                   # about 20 MB, in the working folder
npx playwright install --dry-run ffmpeg chromium   # prints the folders this version needs: look whether they exist
npx playwright install ffmpeg                      # 1.4 MB: needed to record video, also with the installed Chrome
npx playwright install chromium                    # only without Chrome: about 590 MB on disk
```

The last two download into a cache shared by every project, so they are part of the install question
([What it needs](../SKILL.md#what-it-needs-and-asking-first)). Each Playwright version wants its own browser build: one
already in the cache may belong to another version. If the dry run names a folder that is missing, ask before
downloading instead of hunting for an older Playwright that matches.

## Sign-in without touching the password

The user signs in in a visible browser; the recorder reuses the saved session.

```js
// signin.mjs: run once, the user signs in, then press Enter in the terminal.
import { chromium } from 'playwright';
const b = await chromium.launch({ channel: 'chrome', headless: false });
const ctx = await b.newContext({ viewport: { width: 1920, height: 1080 } });
const p = await ctx.newPage(); await p.goto(process.argv[2]);
console.log('Sign in in the browser window, then press Enter here.');
await new Promise(r => process.stdin.once('data', r));
await ctx.storageState({ path: '/tmp/walkthrough-session.json' });   // a credential: outside the repo, deleted after delivery
await b.close();
```

The recorder then opens its context with `storageState: '/tmp/walkthrough-session.json'`. If the session expires
mid-job, ask the user to sign in again; never script the sign-in form.

## The overlay: cursor, click rings, highlight boxes

Injected with `context.addInitScript({ path: 'overlay.js' })`, so it is in every page, also after navigation. The
cursor position is kept in `sessionStorage` so it does not jump back to the centre on a new page.

```js
(() => {
  const ACCENT = '#3CCBB0';
  const css = `
  #__cur{position:fixed;left:0;top:0;width:28px;height:28px;z-index:2147483647;pointer-events:none;
    filter:drop-shadow(0 2px 3px rgba(0,0,0,.35));transform:translate(-3px,-2px)}
  .__ring{position:fixed;z-index:2147483646;pointer-events:none;border:3px solid ${ACCENT};border-radius:50%;
    width:16px;height:16px;margin:-8px 0 0 -8px;animation:__r .6s ease-out forwards}
  @keyframes __r{from{transform:scale(1);opacity:1}to{transform:scale(4);opacity:0}}
  .__box{position:absolute;z-index:2147483640;pointer-events:none;border:3px solid ${ACCENT};border-radius:10px;
    box-shadow:0 0 0 4px rgba(60,203,176,.18);opacity:0;transition:opacity .25s}
  #__flash{position:fixed;inset:0;background:#ff00ff;z-index:2147483647}`;
  let pos = [960, 540];
  function set(x, y) { pos = [x, y]; const c = document.getElementById('__cur');
    if (c) { c.style.left = x + 'px'; c.style.top = y + 'px'; } sessionStorage.setItem('__cur', JSON.stringify(pos)); }
  const ready = () => {
    const st = document.createElement('style'); st.textContent = css; document.documentElement.appendChild(st);
    const c = document.createElement('div'); c.id = '__cur';
    c.innerHTML = '<svg viewBox="0 0 24 24" width="28" height="28"><path d="M3 2l7.5 19 2.6-7.9L21 10.6z" fill="#111" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg>';
    document.documentElement.appendChild(c);
    const p = JSON.parse(sessionStorage.getItem('__cur') || '[960,540]'); set(p[0], p[1]);
  };
  const ease = t => t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
  const tween = (ms, f) => new Promise(res => { const t0 = performance.now();
    const step = now => { const k = Math.min(1, (now - t0) / ms); f(ease(k)); k < 1 ? requestAnimationFrame(step) : res(); };
    requestAnimationFrame(step); });
  window.__demo = {
    move(x, y, ms) { const [x0, y0] = pos;   // a slight arc reads as a hand, not a robot
      return tween(ms, e => set(x0 + (x - x0) * e, y0 + (y - y0) * e - Math.sin(Math.PI * e) * 30)); },
    ring() { const r = document.createElement('div'); r.className = '__ring';
      r.style.left = pos[0] + 'px'; r.style.top = pos[1] + 'px';
      document.documentElement.appendChild(r); setTimeout(() => r.remove(), 700); },
    box(rect, pad = 8) { const b = document.createElement('div'); b.className = '__box';
      Object.assign(b.style, { left: rect.x + scrollX - pad + 'px', top: rect.y + scrollY - pad + 'px',
        width: rect.width + 2 * pad + 'px', height: rect.height + 2 * pad + 'px' });
      document.body.appendChild(b); requestAnimationFrame(() => b.style.opacity = 1); },
    clear() { document.querySelectorAll('.__box').forEach(b => { b.style.opacity = 0; setTimeout(() => b.remove(), 300); }); },
    scroll(y, ms) { const y0 = scrollY; return tween(ms, e => window.scrollTo(0, y0 + (y - y0) * e)); },
    flash(on) { if (on) { const f = document.createElement('div'); f.id = '__flash'; document.documentElement.appendChild(f); }
      else document.getElementById('__flash')?.remove(); },
  };
  document.readyState === 'loading' ? document.addEventListener('DOMContentLoaded', ready) : ready();
})();
```

Boxes are placed in page coordinates, so they scroll with the content. If the app scrolls an inner panel instead of
the window, clear the boxes before scrolling it and draw them again after.

## The recorder

`cues.json` holds each line's start on the recording clock, its duration and the words the transcript heard
(`{"starts": [...], "durations": [...], "words": [[{"word": "Here", "start": 0.12}, ...], ...], "end": 44.5}`).

```js
import { chromium } from 'playwright';
import fs from 'node:fs';
const cues = JSON.parse(fs.readFileSync('cues.json'));
const norm = s => s.toLowerCase().replace(/[^a-z0-9]/g, '');
const word = (line, w, n = 0) => {           // recording time at which a word of a line is said (whole word, n-th time)
  const hits = cues.words[line - 1].filter(x => norm(x.word) === norm(w));
  if (!hits[n]) throw new Error(`no "${w}" in line ${line}: ${cues.words[line - 1].map(x => x.word).join(' ')}`);
  return cues.starts[line - 1] + hits[n].start; };

const DRY = !!process.env.DRY;               // DRY=1 node record.mjs: the same path and timing, nothing recorded
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1,
  ...(DRY ? {} : { recordVideo: { dir: 'raw', size: { width: 1920, height: 1080 } } }) });   // without size it is scaled down
await ctx.addInitScript({ path: 'overlay.js' });
const page = await ctx.newPage();

let T0 = 0; const log = [];
const now = () => (Date.now() - T0) / 1000;
const at = async (t, what) => { const d = t - now(); if (d > 0) await page.waitForTimeout(d * 1000);
  log.push({ want: +t.toFixed(2), got: +now().toFixed(2), what }); };
const rect = async loc => { await loc.waitFor({ state: 'visible' }); const r = await loc.boundingBox();
  if (!r) throw new Error('no box for ' + loc); return r; };
const moveXY = (x, y, ms) => page.evaluate(([x, y, ms]) => __demo.move(x, y, ms), [x, y, ms]);
const move = async (loc, ms = 700) => { const r = await rect(loc); await moveXY(r.x + r.width / 2, r.y + r.height / 2, ms); };
// for what is pointed at and not clicked: rest just past the lower right corner, so the arrow does not cover the text
const near = async (loc, ms = 600) => { const r = await rect(loc); await moveXY(r.x + r.width + 6, r.y + r.height - 2, ms); };
const ring = () => page.evaluate(() => __demo.ring());
const box = async (loc, pad = 8) => page.evaluate(([r, pad]) => __demo.box(r, pad), [await rect(loc), pad]);
const clear = () => page.evaluate(() => __demo.clear());
const scrollTo = async (loc, top = 160, ms = 900) => { const r = await rect(loc); const y = await page.evaluate(() => scrollY);
  await page.evaluate(([y, ms]) => __demo.scroll(y, ms), [y + r.y - top, ms]); };

await page.goto(START_URL, { waitUntil: 'networkidle' });
// off camera, before the flash: close what would cover the page, with the most private choice on a cookie banner
const reject = page.getByRole('button', { name: /^(reject all|only necessary|decline)$/i });
if (await reject.count()) await reject.first().click();
await page.waitForTimeout(800);
await page.evaluate(() => __demo.flash(true)); await page.waitForTimeout(240);
await page.evaluate(() => __demo.flash(false)); T0 = Date.now();   // zero: the first frame after the flash

// One block per line. Start a move about half a second before its word; land the ring or box on the word.
const card = page.locator('[data-component-part="card-content-container"]', { hasText: 'Five minutes' });
await at(word(2, 'open') - .6, 'to card'); await clear(); await move(card, 800);
await at(word(2, 'quick'), 'click'); await ring(); await page.waitForTimeout(120); await card.click();
await page.waitForLoadState('networkidle');
// after a scroll, move the cursor: it otherwise sits on whatever scrolled under it
await at(cues.starts[3] - .9, 'scroll'); await clear(); await scrollTo(stepTwo, 120);
await at(word(4, 'point'), 'step 2'); await box(stepTwo); await near(stepTwo);   // pointed at, not clicked
// ...
await at(cues.end, 'end');
const v = DRY ? null : await page.video().path(); await ctx.close(); await browser.close();
if (v) { fs.renameSync(v, 'raw/walk.webm'); fs.writeFileSync('raw/actions.json', JSON.stringify(log, null, 1)); }
console.log('late:', JSON.stringify(log.filter(l => l.got - l.want > .15)));
```

- **`word()` matches whole words.** An earlier version matched the start of a word, so "EU" found "Europe" first and the
  click came 0.84 s late. Ask for the word as the transcript heard it; the error lists the line's words. If it misheard one
  ("routes" came back as "roots"), pass that word to `stt.py` as a key term and transcribe the line again.
- **Sticky headers:** a bar that stays at the top covers what is scrolled under it. Read its height in the dry run and
  give `scrollTo` a `top` larger than that (pages can stack two: a site header and a tab bar).
- The cookie button is only a guess at common labels. Find the real one while exploring and use its exact name.
- Playwright's video is 25 fps WebM. Convert to constant 30 fps before anything else (assembly).
- Code blocks: many docs themes give each code line an element (`.line`), so a box can go round exactly one line.
- Keep the page as the viewer would see it. Do not hide parts of the product to make the film tidier; mask only
  what is private.

## Masking

In a web app, mask in the page before recording, in the same init script or a second one:

```js
// blur what must not be read, and replace what must not be seen at all
const css = `[data-testid=user-email], .api-key-value, .avatar { filter: blur(8px) !important; }`;
document.addEventListener('DOMContentLoaded', () => {
  const s = document.createElement('style'); s.textContent = css; document.head.appendChild(s);
  for (const el of document.querySelectorAll('.account-name')) el.textContent = 'Demo Workspace';
});
```

Elements that render late need a `MutationObserver`, or a mask applied again after each navigation. On a recording
you cannot change (a desktop app), blur a fixed region in FFmpeg for the seconds it shows:

```bash
ffmpeg -i rec.mp4 -filter_complex "[0]crop=420:40:1380:22,boxblur=12[b];[0][b]overlay=1380:22:enable='between(t,3,11)'" out.mp4
```

The frame review checks for secrets again; masking is the first line, not the only one.

## Drawn frame by frame

For screens that are images or HTML rather than a live app. The page holds the screens and one function, `seek(t)`; nothing in it animates by itself (no CSS transitions, no `requestAnimationFrame`).

```js
// in film.html: everything is worked out from t. at(line, word) reads cues.json, ease() is 0..1 with soft ends
window.END = cues.end;
window.seek = t => {
  const [zoom, cx, cy] = between(CAMERA, t);                      // [[time, zoom, centre x, centre y], ...], eased
  cam.style.transform = `translate(${960 - cx * zoom}px, ${540 - cy * zoom}px) scale(${zoom})`;
  screenA.style.opacity = 1 - ease(t, click, click + .15);        // the old screen out first,
  screenB.style.opacity = ease(t, click + .17, click + .35);      // then the new one in: never two texts at once
  const b = button.getBoundingClientRect();                       // the ring and the pointer take their place from the page
  // pointer along an eased path, ring for half a second after the press, highlight and caption from their word times
};
window.ready = true;
```

```js
// film.mjs: node film.mjs film.html out.mp4 5
import { chromium } from 'playwright'; import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const [page, out, tabs = 4] = process.argv.slice(2), FPS = 30, dir = out + '.frames'; fs.mkdirSync(dir, { recursive: true });
const browser = await chromium.launch({ channel: 'chrome' });
const open = async () => { const p = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
  await p.goto('file://' + path.resolve(page)); await p.waitForFunction('window.ready'); await p.evaluate('document.fonts.ready.then(() => 1)'); return p; };
const first = await open(), N = Math.round(await first.evaluate('window.END') * FPS);
await Promise.all([...Array(+tabs).keys()].map(async k => { const p = await open();
  for (let i = k; i < N; i += +tabs) { await p.evaluate(t => window.seek(t), i / FPS);
    await p.screenshot({ path: `${dir}/${String(i).padStart(5, '0')}.jpg`, type: 'jpeg', quality: 95 }); } }));
await browser.close();
execFileSync('ffmpeg', ['-y', '-framerate', `${FPS}`, '-i', `${dir}/%05d.jpg`, '-vf', 'scale=in_range=pc:out_range=tv', '-c:v', 'libx264', '-crf', '15', '-pix_fmt', 'yuv420p', out]);
```

- Take the screenshots of the app at two or three times the size they show at (`deviceScaleFactor: 3`), so a 1.5x zoom is still sharp.
- A clip inside the film is drawn from its own frames on a `<canvas>`, loaded before `window.ready`, never from a playing `<video>`.
- Keep a strip of about 110 pixels at the bottom free for captions at every zoom: in one draft the caption sat on the very button the line named.
- A screen of somebody else's product that had to be redrawn says so on the picture.

## Finding the sync flash

```python
# syncflash.py: print the time of the first frame after the magenta flash in a 30 fps CFR file
import subprocess, sys
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1], "-t", "30", "-vf", "scale=4:4,format=rgb24",
                      "-f", "rawvideo", "-"], capture_output=True).stdout
last = None
for i in range(len(raw) // 48):
    px = raw[i * 48:(i + 1) * 48]
    r, g, b = (sum(px[c::3]) / 16 for c in range(3))
    if r > 200 and b > 200 and g < 60: last = i
    elif last is not None: break
print(round((last + 1) / 30, 4))
```

```bash
ffmpeg -i raw/walk.webm -vf fps=30 -c:v libx264 -crf 14 -pix_fmt yuv420p raw/cfr.mp4
ffmpeg -ss "$(python3 syncflash.py raw/cfr.mp4)" -i raw/cfr.mp4 -c:v libx264 -crf 14 -pix_fmt yuv420p raw/rec.mp4
```

The recording clock and the film clock now agree to about one frame.

## Desktop apps

Ask first, then record one window or a region, never the whole screen unasked. Turn on Do Not Disturb.

| OS | Command |
|---|---|
| macOS | `screencapture -v -k -C -R<x,y,w,h> -V<seconds> rec.mov` (`-k` shows clicks, `-C` the cursor; needs Screen Recording permission for the terminal) |
| Windows | `ffmpeg -f gdigrab -framerate 30 -i title="App window title" rec.mp4` |
| Linux (X11) | `ffmpeg -f x11grab -framerate 30 -video_size 1920x1080 -i :0.0+0,0 rec.mp4` |

- Start the recorder, flash the screen or a known window state as the sync mark, then drive the app (the agent's
  computer-use tools or the app's own scripting) or let the user follow `path.md` while the voice plays.
- Timing in another app is loose. Instead of timing clicks to the voice, note the time of each step as it happens
  (the agent's log, or the user's clicks seen in the frames), then cut each step and hold its last frame until its line
  ends: `trim` and `tpad=stop_mode=clone:stop_duration=<s>` per step, then `concat`.
- Draw boxes over the recording with `drawbox=x=..:y=..:w=..:h=..:color=0x3CCBB0@1:t=4:enable='between(t,a,b)'` at
  the steps' times and places.
- Retina screens record at twice the point size: scale to 1920 wide before zooming, and measure regions in pixels of
  the recording, not in screen points.
