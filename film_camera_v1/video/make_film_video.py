#!/usr/bin/env python3
"""Renders video/film_demo.mp4 (1280 x 720, 24 fps) and ../images/fc_video_poster.png from the CAD.

Every frame is an OpenSCAD preview of video/film_anim.scad (which includes ../film_camera.scad), with -D settings
for the scene, the blades, the release, the crank, the door, the speed carriage and the explode distance.
Captions are drawn with Pillow.

Usage:  python3 video/make_film_video.py [--jobs 4] [--test t1,t2,...]   (--test writes a contact sheet instead)
Needs:  Pillow and imageio-ffmpeg (use a venv). Set OPENSCAD to the binary if it isn't on PATH.
Frames are cached in video/frames/ by their settings (not committed): delete it after a CAD change.
"""
import argparse, hashlib, math, os, subprocess
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "film_anim.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")
FRAMES = os.path.join(HERE, "frames")
W, H, FPS = 1280, 720, 24

# from film_camera.scad (echoed): the blades' stroke, the release's stroke, the speed carriage's positions,
# blade 1's travel when blade 2 goes (per setting)
S, PL = 21.4, 2.2
DOG = [11.2758, 14.3219, 27.8884, 31.2]
D_EFF = [1.0, 4.0, 17.3611, 20.6226]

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

FRONT = (-190, -260, 150, -5, -15, 0)
BACK = (170, 260, 140, -5, 0, -2)
TOP = (-20, -120, 250, 0, -12, 10)
MECH = (20, -175, 45, -12, -3, 0)
FINDER = (85, 125, 75, 34, 6, 44)   # the eyepiece and its eyecup, from behind
SPEED = (-25, 55, 95, -25, -2, 33)   # from behind and above, as you hold it: the marks read the right way

# film_camera.scad's ck_s(th) every 10 deg from 0 to 180 (echoed): where the cocking lever's nose has pushed blade 1
CK = [-1, -0.85, -0.398, 0.355, 1.41, 2.758, 4.379, 6.233, 8.261, 10.384, 12.511, 14.551, 16.424, 18.067, 19.438,
      20.514, 21.284, 21.4, 21.4]

def ck_s(th):
    k = min(max(th, 0), 180) / 10
    i = min(int(k), 17)
    return lerp(CK[i], CK[i + 1], k - i)

# Each scene: (duration s, function(u) -> (camera, settings, caption))
def s_title(u):
    return FRONT, {}, ("HALF-FRAME FILM CAMERA", "Fully mechanical, 35 mm film, M42 lenses, 3D printed")

def s_orbit(u):
    ang = lerp(-126, 54, ease(u))
    return orbit((-5, -8, 0), 320, ang, 150), {}, "No battery: springs and levers. 72 half-frame pictures (18 x 24 mm) on a 36-exposure roll."

def s_finder(u):
    cam = mix(BACK, FINDER, ease(u * 1.6))
    return cam, {}, "The finder sits inside the raised left end: an eyepiece in a soft eyecup."

def s_load(u):
    door = 150 * ease(u * 1.4)
    return BACK, {"SCENE": '"back"', "DOOR": round(door, 2)}, \
        "Load: the door swings open. The cassette goes in on the left, the leader onto the take-up spool."

def s_wind(u):
    # the crank's one turn: 180 -> 0 cocks (blade 1 pushes blade 2 back), 0 -> -180 brings the lever back
    th = lerp(180, -180, ease(u * 1.15))
    s = ck_s(th) if th >= 0 else min(0.0, ck_s(-th))
    cam = mix(TOP, (-10, -175, 235, -5, -10, 8), ease(u))
    return cam, {"SCENE": '"top"', "COCK": round(th, 2), "S1": round(s, 3), "S2": round(s, 3), "WIND": round((180 - th) * 0.9, 1)}, \
        "Wind: one turn moves the film one frame AND cocks the shutter (top cover off)."

def s_shoot(u):
    t = u * 7.0
    spd = 2
    press = PL * ease(t / 0.6) if t < 4.6 else PL * (1 - ease((t - 4.6) / 0.6))
    T = 2.4                                   # blade 1's run, slowed right down
    td = T * math.sqrt(D_EFF[spd] / S)         # blade 2 goes when blade 1 has run D_EFF (same acceleration)
    tt = t - 0.8
    s1 = 0 if tt < 0 else min(S, S * (tt / T) ** 2)
    s2 = 0 if tt < td else min(S, S * ((tt - td) / T) ** 2)
    if t < 0.8: cap = "Press the release: the seesaw lets blade 1 go."
    elif s2 <= 0: cap = "Blade 1 runs and opens the frame... (slowed right down)"
    elif s2 < S: cap = "...and lifts the dog: blade 2 follows and closes it. The gap between them is the exposure."
    else: cap = "Done: the frame is covered again until the next wind."
    return MECH, {"SCENE": '"mech"', "SPD": spd, "PRESS": round(press, 3), "S1": round(s1, 3), "S2": round(s2, 3)}, cap

def s_speed(u):
    # slide the tab 1/250 -> 1/125 -> 1/60 -> B and back to 1/125
    stops = [DOG[0], DOG[1], DOG[2], DOG[3], DOG[1]]
    k = min(u * 4, 3.999)
    i = int(k)
    xd = lerp(stops[i], stops[i + 1], ease((k - i) * 1.5))
    names = ["1/250", "1/125", "1/60", "B", "1/125"]
    near = names[i + 1] if (k - i) > 0.5 else names[i]
    return SPEED, {"SCENE": '"speed"', "XD": round(xd, 3)}, f"Set the speed with the tab on top: 1/250, 1/125, 1/60 or B.   [{near}]"

def s_exploded(u):
    e = 28 * ease(u * 1.5)
    cam = orbit((-5, -8, 36), lerp(330, 470, ease(u * 1.5)), lerp(-120, -95, u), lerp(150, 185, ease(u * 1.5)))
    return cam, {"SCENE": '"exploded"', "EX": round(e, 2)}, \
        "23 printed parts, 2 finder lenses, 2 steel springs, M2 screws and a tripod nut. No glue."

def s_end(u):
    return FRONT, {}, ("Free to download and print", "CC BY-NC-SA 4.0")

SCENES = [(2.5, s_title), (5.0, s_orbit), (3.0, s_finder), (3.5, s_load), (5.0, s_wind), (7.0, s_shoot),
          (4.0, s_speed), (4.5, s_exploded), (2.5, s_end)]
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
    out = os.path.join(HERE, "film_demo.mp4")
    writer = imageio_ffmpeg.write_frames(out, (W, H), fps=FPS, codec="libx264", pix_fmt_out="yuv420p",
                                         output_params=["-crf", "23"])
    writer.send(None)
    for p, s in zip(pngs, specs):
        writer.send(compose(p, s[2]).tobytes())
    writer.close()
    cam, st, _ = frame_at(POSTER_T)
    Image.open(render(cam, st)).convert("RGB").save(os.path.join(HERE, "..", "images", "fc_video_poster.png"))
    print(out, f"{len(pngs)} frames, {TOTAL:.1f} s")

if __name__ == "__main__":
    main()
