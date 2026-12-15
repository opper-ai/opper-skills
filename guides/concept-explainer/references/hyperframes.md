# HyperFrames with GSAP: UI-like diagrams and brand type

The stack [`video-production`](https://skills.opper.ai/guides/video-production/SKILL.md) is built on: the picture is
an HTML page, animated by one paused GSAP timeline, rendered frame by frame by
[HyperFrames](https://github.com/heygen-com/hyperframes) in headless Chrome. Read that guide's "How the work is done"
and "Assembly" sections for install (only after a yes: [asking first](../SKILL.md#what-it-needs-and-asking-first)), the linter and the rules every frame must follow; this file only adds how an
explainer times it to the voice.

**Pick it when** the explainer looks like a product: cards, panels, dashboards, a request and response, a pricing
table, logos, brand fonts, anything that should match the user's site exactly. CSS does type, layout and colour
better than any other renderer here.

## Timing to the voice

Load `cues.json` into the page and place every tween at a word, not at a guessed second:

```html
<script>
const C = await (await fetch('cues.json')).json();
const norm = s => s.toLowerCase().replace(/[^a-z0-9]/g, '');
const W = (line, word, n = 0) => C.starts[line - 1] +      // whole words: "EU" must not find "Europe"
  C.words[line - 1].filter(([w]) => norm(w) === norm(word))[n][1];
const tl = gsap.timeline({ paused: true });            // HyperFrames seeks this timeline
tl.from('#pool', { opacity: 0, y: 20, duration: .5 }, W(2, 'every') - .3)
  .to('#provider-x', { borderColor: '#FC6255', duration: .3 }, W(3, 'fails'))
  .to('#title', { text: 'A rule can take one out', duration: .01 }, C.starts[4] - .3);
</script>
```

- The timeline's length must reach `C.end`; add a final `tl.set({}, {}, C.end)` so the render does not stop early.
- Every value is a function of time: no `setTimeout`, no CSS transitions or animations running on their own clock.
- The voice is not in the page: HyperFrames renders the silent picture, and the mux lays the voice from the same
  `cues.json` ([the mux](manim.md#the-mux) is the same for every renderer; use the opening slide as the cover).

## Habits that carry over from Manim

- A title per scene that changes at the line boundary; "Illustrative numbers" in a corner when anything is invented.
- Requests as dots moving on paths (SVG `<path>` with GSAP's MotionPath plugin), outcomes in colour.
- One animation per scene change, starting just before the line, so later cues stay on time.
