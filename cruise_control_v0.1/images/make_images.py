#!/usr/bin/env python3
"""Renders the project's still images from ../cruise_control.scad with OpenSCAD.

Usage (from anywhere):  python images/make_images.py [name ...]
Set OPENSCAD to the OpenSCAD binary if it isn't on PATH (on Windows use openscad.com).
"""
import os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "..", "cruise_control.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")
W, H = 1600, 1000

# name: (camera tx,ty,tz,rx,ry,rz,dist, {settings})
SHOTS = {
    "front_view":  ((22, 10, 10, 65, 0, 145, 200), {}),
    "on_cruising": ((22, 10, 10, 65, 0, 145, 200), {"lever_psi": 50, "throttle_a": 25, "MAGNET_ON": "true"}),
    "rider_view":  ((26, 0, 16, 55, 0, 25, 190), {"lever_psi": 50, "MAGNET_ON": "true"}),
    "lever_off":   ((24, -4, 20, 0, 0, 0, 160), {"SHOW_BIKE": "false", "VIEW_RING": "true", "SHOW_HOOD": "false"}),
    "lever_on":    ((24, -4, 20, 0, 0, 0, 160), {"SHOW_BIKE": "false", "VIEW_RING": "true", "SHOW_HOOD": "false", "lever_psi": 50, "MAGNET_ON": "true"}),
    "section_off": ((17, 0, 20, 90, 0, 180, 120), {"SECTION": "true", "VIEW_RING": "true", "SHOW_HOOD": "false"}),
    "section_on":  ((17, 0, 20, 90, 0, 180, 120), {"SECTION": "true", "VIEW_RING": "true", "SHOW_HOOD": "false", "lever_psi": 50, "MAGNET_ON": "true"}),
    "exploded":    ((8, -8, 10, 62, 0, 30, 300), {"PART": '"exploded"', "EXPLODE": 0.8, "SHOW_BIKE": "false", "VIEW_RING": "true"}),
}

def render(name):
    cam, settings = SHOTS[name]
    out = os.path.join(HERE, name + ".png")
    cmd = [OPENSCAD, "-o", out, f"--imgsize={W},{H}", "--colorscheme=Tomorrow",
           "--camera=" + ",".join(str(v) for v in cam)]
    for k, v in settings.items():
        cmd += ["-D", f"{k}={v}"]
    cmd.append(SCAD)
    r = subprocess.run(cmd, capture_output=True, text=True)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "WARNING" in l or "ERROR" in l]
    return name, r.returncode, bad

if __name__ == "__main__":
    names = sys.argv[1:] or list(SHOTS)
    with ThreadPoolExecutor(2) as ex:
        for name, code, bad in ex.map(render, names):
            print(f"{name}: {'ok' if code == 0 and not bad else 'FAILED'}", *bad, sep="\n  " if bad else "")
