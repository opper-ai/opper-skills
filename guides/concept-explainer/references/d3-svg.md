# D3 or plain SVG: data stories

[D3](https://d3js.org) binds real data to SVG marks with exact scales and axes. Plain SVG (no library) is enough for a
handful of shapes. **Pick it when** the explainer is about real numbers: a usage curve, latency percentiles, a map,
costs over a month, a distribution that shifts.

## Render: every attribute a function of time

D3's own `.transition()` runs on a timer and cannot be seeked frame by frame, so do not use it. Write one
`render(t)` that sets every attribute from `t`, using D3 for scales, axes, shapes and interpolators:

```js
const x = d3.scaleTime().domain(d3.extent(data, d => d.day)).range([80, 1840]);
const y = d3.scaleLinear().domain([0, d3.max(data, d => d.calls)]).range([980, 160]);
const line = d3.line(d => x(d.day), d => y(d.calls));
const ease = d3.easeCubicInOut, clamp = v => Math.max(0, Math.min(1, v));
function render(t) {
  const k = ease(clamp((t - W(2, 'grows')) / 2.5));                 // the line draws in over 2.5 s from its word
  const shown = data.slice(0, Math.max(2, Math.round(k * data.length)));
  d3.select('#series').attr('d', line(shown));
  d3.select('#peak').attr('opacity', clamp((t - W(3, 'peak')) / .4));
}
```

Then either:

- put the page in **HyperFrames** with a GSAP timeline whose `onUpdate` calls `render(tl.time())`
  ([hyperframes.md](hyperframes.md)), or
- step it with **Playwright**: for each frame `n`, `page.evaluate(t => render(t), n / 30)` and `page.screenshot()`,
  then `ffmpeg -framerate 30 -i f%05d.png -c:v libx264 -pix_fmt yuv420p render.mp4`.

## Data honesty

- Real data says where it is from on screen (a source line under the chart). Invented data says "Illustrative".
- Axes start at zero for bars; label units; round numbers the voice says the same way the screen shows them.
- Let a viewer read: hold a finished chart for a second or two after the line that explains it.
