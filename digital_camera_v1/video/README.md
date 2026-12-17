# The digital camera's video

`digital_demo.mp4` (1280 × 720, 24 fps, 36.5 s) is rendered straight from the CAD in `../digital_camera.scad` by `make_digital_video.py`; `digital_anim.scad` only places the parts for each scene.

| Time | Scene |
|---|---|
| 0–2.5 s | Title |
| 2.5–8.5 s | Orbit |
| 8.5–11.5 s | The lens cap comes off |
| 11.5–15 s | The frame finder slides into the cold shoe |
| 15–21 s | The EV dial turns and its LEDs follow (−2 … +2 in half steps); the shutter is pressed and the status LED blinks |
| 21–25 s | The back cover comes off: the Pi, the battery, the charge board, the camera module |
| 25–29 s | Taken apart |
| 29–34 s | The phone as the screen (the web page is a drawn mock-up of the app's page) |
| 34–36.5 s | Closing card |

```sh
python3 make_digital_video.py --jobs 4                 # all frames -> digital_demo.mp4, and ../images/dc_video_poster.png
python3 make_digital_video.py --test 1,10,18,23,27,31   # a contact sheet of a few times (s)
```

It needs OpenSCAD, plus Pillow and imageio-ffmpeg (use a venv). Frames are cached in `frames/` by their settings (not committed): **delete `frames/` after a CAD change**. About 1 s a frame.
