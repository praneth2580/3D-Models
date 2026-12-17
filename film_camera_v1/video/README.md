# The film camera's video

`film_demo.mp4` (1280 × 720, 24 fps, 37 s) is rendered straight from the CAD in `../film_camera.scad` by `make_film_video.py`; `film_anim.scad` only places the parts for each scene. Change the design, delete `frames/`, re-run the script, and the video follows.

| Time | Scene |
|---|---|
| 0–2.5 s | Title |
| 2.5–7.5 s | Orbit: from the lens round to the back |
| 7.5–10.5 s | The finder's eyepiece and eyecup in the raised left end |
| 10.5–14 s | Loading: the door swings open on the cassette, the film and the take-up spool |
| 14–19 s | Winding (top cover off): one crank turn moves the film one frame and cocks the shutter |
| 19–26 s | The shutter in slow motion at 1/60: the release frees blade 1, blade 1 lifts the dog, blade 2 follows |
| 26–30 s | The speed tab slides through 1/250, 1/125, 1/60 and B |
| 30–34.5 s | Taken apart |
| 34.5–37 s | Closing card |

```sh
python3 make_film_video.py --jobs 4                 # all frames -> film_demo.mp4, and ../images/fc_video_poster.png
python3 make_film_video.py --test 1,9,16,22,28,32   # a contact sheet of a few times (s)
```

It needs OpenSCAD, plus Pillow and imageio-ffmpeg (use a venv). Frames are cached in `frames/` by their settings (not committed): **delete `frames/` after a CAD change**, or the video keeps the old frames. About 1 s a frame; 6–8 minutes on 4 cores.

The script holds a few numbers echoed from the CAD (the blade stroke, the release's stroke, the speed carriage's positions, the trip travels and the cocking table `CK`). If the shutter changes, echo them again (see the comments in the script).
