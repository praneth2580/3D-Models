#!/usr/bin/env python3
"""Renders video/cruise_demo.mp4 from ../cruise_control.scad (1280 x 720, 24 fps, 36 s).

Every frame is an OpenSCAD preview render of the real CAD, with -D settings for the lever angle, the throttle
opening, the section cut and the explode factor. Captions are drawn with Pillow.

Usage:  python video/make_video.py [--jobs 8] [--test t1,t2,...]   (--test writes a contact sheet instead)
Needs:  Pillow and imageio-ffmpeg (use a venv). Set OPENSCAD to the binary if it isn't on PATH
        (on Windows: openscad.com).
"""
import argparse, hashlib, math, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "..", "cruise_control.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")
FRAMES = os.path.join(HERE, "frames")
W, H, FPS = 1280, 720, 24

PSI_OFF, PSI_ON = 0, 50
RIDER = (22, 10, 10, 65, 0, 145, 200)
SIDE = (17, 0, 20, 90, 0, 180, 110)
TOP = (24, -4, 20, 0, 0, 0, 160)

def ease(u):
    u = min(max(u, 0.0), 1.0)
    return u * u * (3 - 2 * u)

def lerp(a, b, u):
    return a + (b - a) * u

# Each scene: (duration s, function(u) -> (camera, settings, caption))
def s_title(u):
    return RIDER, {}, ("MECHANICAL CRUISE CONTROL", "A friction throttle lock with electronic safeties, for any motorcycle")

def s_orbit(u):
    cam = (22, 10, 10, 65, 0, lerp(100, 190, ease(u)), 210)
    return cam, {}, "It clamps onto the throttle grip, next to the switch housing. Nothing on the bike is drilled."

def s_open(u):
    return RIDER, {"throttle_a": 25 * ease(u)}, "OFF: the ring simply turns with the grip."

def s_press(u):
    psi = lerp(PSI_OFF, PSI_ON, ease(u * 1.4))
    on = "true" if u > 0.7 else "false"
    return RIDER, {"throttle_a": 25, "lever_psi": psi, "MAGNET_ON": on}, "Press the button on the front: ON. A magnet under the hood holds the lever there."

def s_section(u):
    t = u * 6.0
    if t < 1.5: psi = PSI_ON
    elif t < 2.2: psi = lerp(PSI_ON, PSI_OFF, ease((t - 1.5) / 0.7))
    elif t < 4.0: psi = PSI_OFF
    else: psi = lerp(PSI_OFF, PSI_ON, ease((t - 4.0) / 1.2))
    on = "true" if (t < 1.5 or t > 5.2) else "false"
    cap = ("ON: the cam pushes the follower; the spring presses the pad onto the housing" if psi > 40 else
           "OFF: a light spring lifts the pad 1 mm clear of the housing" if psi < 10 else "")
    return SIDE, {"SECTION": "true", "VIEW_RING": "true", "SHOW_HOOD": "false", "lever_psi": psi, "MAGNET_ON": on}, cap

def s_adjust(u):
    t = u * 4.0
    if t < 0.5: po = 1.5
    elif t < 1.8: po = lerp(1.5, 1.8, ease((t - 0.5) / 1.3))
    elif t < 3.2: po = lerp(1.8, 1.2, ease((t - 1.8) / 1.4))
    else: po = lerp(1.2, 1.5, ease((t - 3.2) / 0.8))
    po = round(po, 3)
    cap = ("Set the hold: turn the toothed wheel through the window on top (0.5 mm a turn)." if t < 1.8 else
           "Out = more hold, in = less. A nyloc nut keeps the setting.")
    return SIDE, {"SECTION": "true", "VIEW_RING": "true", "SHOW_HOOD": "false", "pad_out": po,
                  "wheel_a": round((po - 1.5) * 720, 1)}, cap

def s_hold(u):
    t = u * 4.5
    if t < 1.0: th = 25
    elif t < 2.5: th = lerp(25, 40, ease((t - 1.0) / 1.5))
    else: th = lerp(40, 20, ease((t - 2.5) / 2.0))
    cap = ("It holds the throttle where you leave it." if t < 1.0 else
           "Twist it to change speed: you can always override it, open or closed.")
    return RIDER, {"throttle_a": th, "lever_psi": PSI_ON, "MAGNET_ON": "true"}, cap

def s_brake(u):
    t = u * 4.0
    if t < 1.0: psi, on, th = PSI_ON, "true", 20
    elif t < 1.4: psi, on, th = lerp(PSI_ON, PSI_OFF, ease((t - 1.0) / 0.4)), "false", 20
    else: psi, on, th = PSI_OFF, "false", lerp(20, 0, ease((t - 1.6) / 1.0))
    cap = ("Brake or clutch: the magnet loses power..." if t < 1.0 else
           "...the spring pushes the lever back to OFF, and the button pops out.")
    if t < 2.2:
        return TOP, {"throttle_a": th, "lever_psi": psi, "MAGNET_ON": on, "SHOW_BIKE": "false", "VIEW_RING": "true", "SHOW_HOOD": "false"}, cap
    return RIDER, {"throttle_a": th, "lever_psi": psi, "MAGNET_ON": on}, cap

def s_exploded(u):
    cam = (8, -8, lerp(16, 10, ease(u * 1.6)), 62, 0, 30, lerp(200, 300, ease(u * 1.6)))
    return cam, {"PART": '"exploded"', "EXPLODE": round(0.8 * ease(u * 1.6), 3), "SHOW_BIKE": "false", "VIEW_RING": "true"},         "Eleven printed parts, two springs, an M3 screw and nut, a 12 V magnet, a steel plate, a pin."

def s_end(u):
    return RIDER, {"lever_psi": PSI_ON, "throttle_a": 20, "MAGNET_ON": "true"}, ("Free to download and print", "CC BY-NC-SA 4.0")

SCENES = [(2.5, s_title), (4.0, s_orbit), (2.5, s_open), (2.5, s_press), (6.0, s_section), (4.0, s_adjust),
          (4.5, s_hold), (4.0, s_brake), (4.0, s_exploded), (2.0, s_end)]
TOTAL = sum(d for d, _ in SCENES)

def frame_at(t):
    for d, f in SCENES:
        if t < d or f is SCENES[-1][1]:
            return f(min(t / d, 1.0))
        t -= d

def render(cam, settings):
    key = hashlib.md5(repr((cam, sorted(settings.items()))).encode()).hexdigest()[:16]
    out = os.path.join(FRAMES, key + ".png")
    if not os.path.exists(out):
        cmd = [OPENSCAD, "-o", out, f"--imgsize={W},{H}", "--colorscheme=Tomorrow",
               "--camera=" + ",".join(f"{v:.3f}" for v in cam)]
        for k, v in settings.items():
            cmd += ["-D", f"{k}={v:.3f}" if isinstance(v, float) else f"{k}={v}"]
        cmd.append(SCAD)
        subprocess.run(cmd, capture_output=True)
    return out

def font(size, bold=False):
    for name in (["arialbd.ttf", "DejaVuSans-Bold.ttf"] if bold else ["arial.ttf", "DejaVuSans.ttf"]):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()

def compose(png, caption):
    im = Image.open(png).convert("RGB")
    d = ImageDraw.Draw(im, "RGBA")
    if isinstance(caption, tuple):        # title card
        d.rectangle([0, 0, W, H], fill=(20, 22, 26, 150))
        f1, f2 = font(54, True), font(30)
        for text, f, y in ((caption[0], f1, H // 2 - 50), (caption[1], f2, H // 2 + 20)):
            w = d.textlength(text, font=f)
            d.text(((W - w) / 2, y), text, font=f, fill=(255, 255, 255))
    elif caption:
        f = font(28)
        w = d.textlength(caption, font=f)
        d.rectangle([0, H - 70, W, H], fill=(20, 22, 26, 200))
        d.text(((W - w) / 2, H - 52), caption, font=f, fill=(255, 255, 255))
    return im

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--test", help="comma-separated times: write a contact sheet")
    a = ap.parse_args()
    os.makedirs(FRAMES, exist_ok=True)
    times = [float(x) for x in a.test.split(",")] if a.test else [i / FPS for i in range(int(TOTAL * FPS))]
    specs = [frame_at(t) for t in times]
    with ThreadPoolExecutor(a.jobs) as ex:
        pngs = list(ex.map(lambda s: render(s[0], s[1]), specs))
    if a.test:
        thumbs = [compose(p, s[2]).resize((W // 2, H // 2)) for p, s in zip(pngs, specs)]
        cols = 2
        sheet = Image.new("RGB", (cols * W // 2, math.ceil(len(thumbs) / cols) * H // 2), "white")
        for i, t in enumerate(thumbs):
            sheet.paste(t, ((i % cols) * W // 2, (i // cols) * H // 2))
        out = os.path.join(FRAMES, "contact_sheet.png")
        sheet.save(out)
        print(out)
        return
    import imageio_ffmpeg
    out = os.path.join(HERE, "cruise_demo.mp4")
    writer = imageio_ffmpeg.write_frames(out, (W, H), fps=FPS, codec="libx264", pix_fmt_out="yuv420p",
                                         output_params=["-crf", "23"])
    writer.send(None)
    for p, s in zip(pngs, specs):
        writer.send(compose(p, s[2]).tobytes())
    writer.close()
    print(out, f"{len(pngs)} frames, {TOTAL:.1f} s")

if __name__ == "__main__":
    main()
