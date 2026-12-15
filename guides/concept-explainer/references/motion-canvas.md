# Motion Canvas: code diagrams

[Motion Canvas](https://motioncanvas.io) (MIT) writes scenes as TypeScript generator functions: each `yield*` is a
step of the animation. Its `Code` node highlights, selects and morphs code between versions, which makes it the
renderer for "this line changes, and here is what that does".

**Pick it when** the explainer walks through code (an SDK call growing a `models` array, a config diff), or a diagram
that rearranges itself step by step, in a talk-like style.

## Setup

Install only after a yes: [asking first](../SKILL.md#what-it-needs-and-asking-first).

```bash
npm init @motion-canvas@latest     # scaffolds a project with the editor; npm start opens it in the browser
```

Scenes live in `src/scenes/*.tsx` and are listed in `src/project.ts`. Set the project to 1920x1080 at 30 fps in the
editor's settings (or the project's `settings`), and add the voice as the project's audio track so the editor plays it
while you scrub. Render from the editor (image sequence by default; the `@motion-canvas/ffmpeg` exporter writes a
video). Check the docs for the version you install: the exporter and settings moved between releases.

## Timing to the voice

Motion Canvas has time events (`yield* waitUntil('fails')`) that you drag on the editor's timeline. For an explainer,
set them from `cues.json` instead, so a retake changes no code: keep a running clock and wait up to each cue.

```tsx
import cues from '../../cues.json';
let clock = 0;
function* upto(t: number) { if (t > clock) yield* waitFor(t - clock); clock = Math.max(clock, t); }
function* anim(task: ThreadGenerator, dur: number) { yield* task; clock += dur; }   // count what you play

export default makeScene2D(function* (view) {
  const code = createRef<Code>();
  view.add(<Code ref={code} fontSize={36} code={`model="us-host/model-a"`} />);
  yield* upto(W(4, 'models', 1) - .3);
  yield* anim(code().code.append(`\nmodels=["eu-host/model-a", "eu-host/model-b"]`, .6), .6);
});
```

`W(line, word)` is the same lookup as in [manim.md](manim.md#the-clock-cuesjson-uptot-and-wline-word). The film is
the silent render plus the voice laid from `cues.json` ([the mux](manim.md#the-mux)).
