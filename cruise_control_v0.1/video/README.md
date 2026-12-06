# Demo video (v0.1)

`cruise_demo.mp4` (1280 × 720, 24 fps, 32 s) is rendered from the real CAD in `../cruise_control.scad` by `make_video.py`. Change the design, re-run the script, and the video updates with it. The magnet is drawn red while it is powered.

| Time | Scene |
|---|---|
| 0–2.5 s | Title |
| 2.5–6.5 s | Orbit: the ring on the grip, next to the switch housing |
| 6.5–9 s | The throttle opens with the lever OFF: the ring turns with the grip |
| 9–11.5 s | The button on the front is pressed in to ON, and the magnet holds the lever |
| 11.5–17.5 s | Side section: ON (pad on the housing), the magnet lets go and the lever returns to OFF (pad lifts), ON again |
| 17.5–22 s | Held at ON, then twisted open and closed past the friction (override) |
| 22–26 s | Brake or clutch: the magnet loses power, the spring pushes the lever back to OFF, the button pops out, the throttle closes |
| 26–30 s | Exploded view of the parts |
| 30–32 s | Closing card |

```sh
python video/make_video.py --jobs 3             # full render (frames are cached; re-run to resume)
python video/make_video.py --test 1,9,14,20,25  # contact sheet of single frames
```

It needs Pillow and imageio-ffmpeg (use a venv). On Windows set `OPENSCAD` to `openscad.com`. Frames are cached in `video/frames/` (not committed). Use few jobs on a machine short of memory.
