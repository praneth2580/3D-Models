#!/usr/bin/env python3
"""Renders video/digital_demo.mp4 (1280 x 720, 24 fps) and ../images/dc_video_poster.png from the CAD.

Every frame is an OpenSCAD preview of video/digital_anim.scad (which includes ../digital_camera.scad), with -D
settings for the lens cap, the finder, the back cover, the EV dial and its LEDs, the shutter button and the explode
distance. Captions, and the phone in the last scene (a drawn mock-up of the camera's web page), are drawn with Pillow.

Usage:  python3 video/make_digital_video.py [--jobs 4] [--test t1,t2,...]   (--test writes a contact sheet instead)
Needs:  Pillow and imageio-ffmpeg (use a venv). Set OPENSCAD to the binary if it isn't on PATH.
Frames are cached in video/frames/ by their settings (not committed): delete it after a CAD change.
"""
import argparse, hashlib, math, os, subprocess
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "digital_anim.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")
FRAMES = os.path.join(HERE, "frames")
W, H, FPS = 1280, 720, 24

def ease(u):
    u = min(max(u, 0.0), 1.0)
    return u * u * (3 - 2 * u)

def lerp(a, b, u):
    return a + (b - a) * u

def orbit(c, r, ang, h):   # eye on a circle round the centre c (angle in deg, height above c)
    a = math.radians(ang)
    return (c[0] + r * math.cos(a), c[1] + r * math.sin(a), c[2] + h) + tuple(c)

def mix(c1, c2, u):
    return tuple(lerp(a, b, u) for a, b in zip(c1, c2))

# the camera's frame: x right as held, y forward (the lens), z up; the body is 99 x 21 x 47 from the origin
C = (50, 12, 28)
FRONT = orbit(C, 230, 108, 70)
BACK = orbit(C, 230, -125, 130)
TOP = (50, -95, 175, 62, 12, 44)
LENSV = orbit((38, 20, 26), 170, 70, 45)
PHONE = (-20, 250, 120, 15, 12, 30)

ON = {"CAP_Y": -1, "FINDER_Y": 0, "COVER_Y": 0}

def st(**kw):
    d = dict(ON)
    d.update(kw)
    return d

def ev_leds(ev):   # -2 ... +2 in half steps: a half step lights the 2 LEDs either side
    k = ev + 2
    return [int(k)] if k == int(k) else [int(math.floor(k)), int(math.ceil(k))]

def leds(lst):
    return "[" + ",".join(str(i) for i in lst) + "]"

# Each scene: (duration s, function(u) -> (camera, settings, caption))
def s_title(u):
    return FRONT, st(CAP_Y=0), ("COMPACT DIGITAL CAMERA", "8 MP, RAW, an EV dial, and your phone as the screen")

def s_orbit(u):
    return orbit(C, 250, lerp(55, 55 - 300, ease(u)), 120), st(CAP_Y=0), \
        "A Raspberry Pi Zero 2 W and an 8 MP Sony IMX219 in a printed body: 99 x 47 x 21 mm."

def s_cap(u):
    y = 40 * ease(u * 1.5)
    return LENSV, st(CAP_Y=round(y, 2) if u < 0.8 else -1), \
        "Lens cap off. The Camera Module 3 (12 MP, autofocus) is a straight swap later."

def s_finder(u):
    y = 45 * (1 - ease(u * 1.4))
    cam = orbit((55, 0, 45), 230, -150, 110)
    return cam, st(FINDER_Y=round(y, 2)), "The frame finder slides into the cold shoe from behind and clicks in."

EV_SEQ = [0, 0.5, 1, 1.5, 1, 0.5, 0, -0.5, -1, -0.5, 0]
def s_controls(u):
    t = u * 6.0
    if t < 4.0:
        k = min(int(t / 4.0 * len(EV_SEQ)), len(EV_SEQ) - 1)
        ev = EV_SEQ[k]
        return TOP, st(DIAL=round(-ev * 2 * 18, 1), EV_LIT=leds(ev_leds(ev)), STAT="true"), \
            f"Turn the dial for exposure: the LEDs show -2 ... +2 EV.   [EV {ev:+.1f}]"
    p = 0.0
    if 4.2 < t < 4.7: p = 0.8
    blink = "true" if (t < 4.7 or int((t - 4.7) * 8) % 2 == 0) else "false"
    return TOP, st(SHUTTER=p, EV_LIT=leds([2]), STAT=blink), "Press the shutter: the status LED blinks fast while it saves."

def s_inside(u):
    y = 40 * ease(u * 1.6)
    cam = mix(BACK, orbit(C, 200, -100, 60), ease(u * 1.2))
    return cam, st(COVER_Y=round(y, 2) if u < 0.75 else -1), \
        "Inside: the Pi Zero 2 W, a 2000 mAh LiPo, a USB-C charge board and the camera module."

def s_exploded(u):
    e = 14 * ease(u * 1.5)
    return orbit((50, 12, 40), lerp(260, 320, ease(u * 1.5)), lerp(-100, -60, u), 140), st(EX=round(e, 2)), \
        "7 printed parts. The rest is off the shelf: no PCB to order, a perfboard strip for the controls."

def s_phone(u):
    return PHONE, st(EV_LIT=leds([2]), STAT="true"), \
        ("PHONE", "No screen: hold the dial 2 s and your phone joins the camera's Wi-Fi for live view and downloads.")

def s_end(u):
    return FRONT, st(CAP_Y=0), ("Free to download and print", "CC BY-NC-SA 4.0")

SCENES = [(2.5, s_title), (6.0, s_orbit), (3.0, s_cap), (3.5, s_finder), (6.0, s_controls), (4.0, s_inside),
          (4.0, s_exploded), (5.0, s_phone), (2.5, s_end)]
TOTAL = sum(d for d, _ in SCENES)
POSTER_T = 1.2   # the title scene's camera, rendered without the card

def frame_at(t):
    for d, f in SCENES:
        if t < d or f is SCENES[-1][1]:
            return f(min(t / d, 1.0))
        t -= d

def render(cam, settings):
    key = hashlib.md5(repr((cam, sorted(settings.items()))).encode()).hexdigest()[:16]
    out = os.path.join(FRAMES, key + ".png")
    if not os.path.exists(out):
        cmd = [OPENSCAD, "-o", out, f"--imgsize={W},{H}", "--colorscheme=Tomorrow", "--projection=p",
               "--camera=" + ",".join(f"{v:.3f}" for v in cam)]
        for k, v in settings.items():
            cmd += ["-D", f"{k}={v}"]
        cmd.append(SCAD)
        subprocess.run(cmd, capture_output=True)
    return out

def font(size, bold=False):
    for name in (["DejaVuSans-Bold.ttf", "arialbd.ttf"] if bold else ["DejaVuSans.ttf", "arial.ttf"]):
        for d in ("", "/usr/share/fonts/truetype/dejavu/"):
            try:
                return ImageFont.truetype(d + name, size)
            except OSError:
                pass
    return ImageFont.load_default()

def draw_phone(im, d):
    # a phone on the right with the camera's web page (a drawn mock-up of firmware/camera_app.py's page)
    px, py, pw, ph = 900, 44, 300, 590
    d.rounded_rectangle([px, py, px + pw, py + ph], 34, fill=(24, 25, 28), outline=(70, 72, 78), width=3)
    sx, sy, sw, sh = px + 14, py + 40, pw - 28, ph - 80
    d.rounded_rectangle([sx, sy, sx + sw, sy + sh], 16, fill=(245, 246, 248))
    d.text((sx + 14, sy + 10), "10.42.0.1", font=font(15), fill=(110, 110, 118))
    # live view: a drawn scene (sky, sun, hills)
    lx, ly, lw, lh = sx + 10, sy + 38, sw - 20, int((sw - 20) * 3 / 4)
    for i in range(lh):
        c = (int(lerp(120, 205, i / lh)), int(lerp(170, 225, i / lh)), int(lerp(230, 245, i / lh)))
        d.line([lx, ly + i, lx + lw, ly + i], fill=c)
    d.ellipse([lx + lw - 70, ly + 22, lx + lw - 36, ly + 56], fill=(255, 214, 110))
    d.polygon([(lx, ly + lh), (lx, ly + lh - 60), (lx + 70, ly + lh - 105), (lx + 150, ly + lh - 55), (lx + lw, ly + lh - 90),
               (lx + lw, ly + lh)], fill=(78, 120, 86))
    d.polygon([(lx, ly + lh), (lx, ly + lh - 25), (lx + 120, ly + lh - 50), (lx + lw, ly + lh - 20), (lx + lw, ly + lh)], fill=(58, 96, 66))
    d.rectangle([lx, ly, lx + lw, ly + lh], outline=(40, 40, 44), width=2)
    d.text((lx + 8, ly + 6), "LIVE", font=font(13, True), fill=(255, 255, 255))
    # controls
    by = ly + lh + 22
    d.ellipse([sx + sw / 2 - 34, by, sx + sw / 2 + 34, by + 68], fill=(225, 60, 50), outline=(255, 255, 255), width=4)
    f = font(16, True)
    for i, (label, x0) in enumerate((("EV -", sx + 14), ("EV +", sx + sw - 74))):
        d.rounded_rectangle([x0, by + 16, x0 + 60, by + 52], 10, fill=(225, 228, 234))
        d.text((x0 + 9, by + 24), label, font=f, fill=(40, 40, 46))
    ry = by + 88
    d.text((sx + 14, ry), "EV +0.0    RAW + DNG: off", font=font(15), fill=(60, 60, 66))
    d.rounded_rectangle([sx + 14, ry + 34, sx + sw - 14, ry + 74], 10, fill=(225, 228, 234))
    d.text((sx + 30, ry + 44), "Pictures (24)  >", font=font(17, True), fill=(40, 40, 46))
    d.text((px + 50, py - 26), "the phone's page (a drawn mock-up)", font=font(14), fill=(120, 120, 126))

def compose(png, caption):
    im = Image.open(png).convert("RGB")
    d = ImageDraw.Draw(im, "RGBA")
    if isinstance(caption, tuple) and caption[0] == "PHONE":
        draw_phone(im, d)
        caption = caption[1]
    if isinstance(caption, tuple):        # title card
        d.rectangle([0, 0, W, H], fill=(20, 22, 26, 150))
        f1, f2 = font(54, True), font(30)
        for text, f, y in ((caption[0], f1, H // 2 - 50), (caption[1], f2, H // 2 + 20)):
            w = d.textlength(text, font=f)
            d.text(((W - w) / 2, y), text, font=f, fill=(255, 255, 255))
    elif caption:
        f = font(26)
        w = d.textlength(caption, font=f)
        d.rectangle([0, H - 66, W, H], fill=(20, 22, 26, 200))
        d.text(((W - w) / 2, H - 50), caption, font=f, fill=(255, 255, 255))
    return im

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--jobs", type=int, default=4)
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
    out = os.path.join(HERE, "digital_demo.mp4")
    writer = imageio_ffmpeg.write_frames(out, (W, H), fps=FPS, codec="libx264", pix_fmt_out="yuv420p",
                                         output_params=["-crf", "23"])
    writer.send(None)
    for p, s in zip(pngs, specs):
        writer.send(compose(p, s[2]).tobytes())
    writer.close()
    cam, st, _ = frame_at(POSTER_T)
    Image.open(render(cam, st)).convert("RGB").save(os.path.join(HERE, "..", "images", "dc_video_poster.png"))
    print(out, f"{len(pngs)} frames, {TOTAL:.1f} s")

if __name__ == "__main__":
    main()
