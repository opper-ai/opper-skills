# Blender: real 3D

[Blender](https://www.blender.org) (GPL) for explainers that need depth and light: a device taken apart, a data
centre, a molecule, a camera moving through a space. **Pick it only when 3D carries the idea;** a 2D diagram is
faster to make, change and read.

## Setup and render from the command line

Install only after a yes: [asking first](../SKILL.md#what-it-needs-and-asking-first).

```bash
blender -b -P build.py -- cues.json              # build the scene from Python, headless
blender -b scene.blend -o //frames/f_##### -F PNG -a   # render every frame as PNG (resumable after a crash)
ffmpeg -framerate 30 -i frames/f_%05d.png -c:v libx264 -pix_fmt yuv420p -crf 17 render.mp4
```

In `build.py` (Blender's `bpy`), set the output to 1920x1080 at 30 fps and the frame range to the film's length from
`cues.json`, then key every change at `frame = round(t * 30)`:

```python
import bpy, json, sys
C = json.load(open(sys.argv[sys.argv.index("--") + 1]))
scn = bpy.context.scene
scn.render.resolution_x, scn.render.resolution_y, scn.render.fps = 1920, 1080, 30
scn.frame_start, scn.frame_end = 1, int(C["end"] * 30)
part = bpy.data.objects["Fan"]
for t, z in [(C["starts"][2] - .3, 0.0), (C["starts"][2] + 1.2, 0.6)]:   # lift on line 3
    part.location.z = z; part.keyframe_insert("location", index=2, frame=round(t * 30))
```

- Draft in EEVEE at a low sample count; render the final in Cycles only if the light matters.
- Labels and numbers do not belong in the 3D scene: overlay them in code afterwards, where they stay sharp.
- Key camera moves to the gaps between lines, and hold still while a line explains what is on screen.
- The voice is laid by the mux from `cues.json` ([the mux](manim.md#the-mux)).
