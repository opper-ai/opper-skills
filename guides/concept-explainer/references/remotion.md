# Remotion: React, with a licence check first

[Remotion](https://www.remotion.dev) renders React components to video: `useCurrentFrame()` gives the frame, and
every style is computed from it. It suits teams that already build their product in React and want the explainer to
reuse their components.

**Check the licence before choosing it.** Remotion is free for individuals and small teams, but companies above a
size need a paid company licence. Read [remotion.dev/license](https://www.remotion.dev/license) and ask the user to
confirm their company is covered. If not, use HyperFrames with GSAP ([hyperframes.md](hyperframes.md)), which does the
same job with HTML.

## Setup and timing

Install only after a yes: [asking first](../SKILL.md#what-it-needs-and-asking-first).

```bash
npx create-video@latest          # scaffolds a project; npx remotion studio to preview, npx remotion render to export
```

Read `cues.json` and turn seconds into frames:

```tsx
import cues from '../cues.json';
const f = (t: number) => Math.round(t * 30);
export const Explainer = () => {
  const frame = useCurrentFrame();
  const fail = interpolate(frame, [f(W(3, 'fails')), f(W(3, 'fails') + .35)], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  return <AbsoluteFill style={{ background: '#0E1116' }}>
    <Box label="Provider X" border={`rgba(252,98,85,${fail})`} />
    <Audio src={staticFile('voice.wav')} />   {/* or leave audio out and use the shared mux */}
  </AbsoluteFill>;
};
```

Set the composition to 1920x1080, 30 fps, and `durationInFrames = f(cues.end)`.
