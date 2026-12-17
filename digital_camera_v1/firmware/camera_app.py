#!/usr/bin/env python3
"""Compact digital camera: the app that runs on the Raspberry Pi Zero 2 W.

What it does
  - Shutter button: takes a picture (JPEG, plus a DNG raw file when RAW is on) into DCIM.
  - EV dial (rotary encoder): exposure compensation -2 ... +2 in half steps. The five EV LEDs on the top show it
    for a few seconds after you turn or press the dial (a half step lights two neighbours).
  - Press the dial: RAW on/off (all five LEDs flash twice = on, once = off).
  - Hold the dial 2 s: Wi-Fi on/off. With Wi-Fi on, the camera makes its own network; join it with your phone and
    open http://10.42.0.1 : live view, shoot, EV, and the pictures to download. The status LED blinks slowly while
    Wi-Fi is on.
  - Status LED: on = ready, fast blink = saving.
  - Power button: wired to GPIO3 with the "gpio-shutdown" overlay, so Linux shuts down cleanly (see setup.sh);
    this app doesn't touch it.

Pins (BCM numbers; physical pin in brackets): shutter 17 (11), encoder A 27 (13), B 22 (15), dial push 23 (16),
EV LEDs 5 (29), 6 (31), 13 (33), 19 (35), 26 (37), status LED 12 (32). Switches pull to GND (internal pull-ups).

Written for Raspberry Pi OS Bookworm (Lite) with picamera2 and gpiozero. Not yet run on the real camera: see the
README's "First power-up".
"""
import io
import json
import os
import socket
import subprocess
import threading
import time
from http import server
from socketserver import ThreadingMixIn
from urllib.parse import parse_qs, urlparse

from gpiozero import LED, Button, RotaryEncoder
from libcamera import Transform, controls
from picamera2 import Picamera2
from picamera2.encoders import MJPEGEncoder
from picamera2.outputs import FileOutput

# ------------------------- settings -------------------------
DCIM = os.environ.get("CAM_DIR", "/home/pi/DCIM")
STATE = os.path.join(DCIM, ".camera_state.json")
FLIP = os.environ.get("CAM_FLIP", "1") == "1"       # the module is mounted with its cable socket at the top
JPEG_QUALITY = 93
PREVIEW_SIZE = (800, 600)
SSID_PREFIX = "Camera"
WIFI_PASSWORD = os.environ.get("CAM_WIFI_PASSWORD", "camera1234")   # set your own in the service file
PORT = 80

PIN_SHUTTER, PIN_ENC_A, PIN_ENC_B, PIN_DIAL = 17, 27, 22, 23
PIN_EV = [5, 6, 13, 19, 26]
PIN_STATUS = 12
EV_STEPS = [x / 2 for x in range(-4, 5)]          # -2.0 ... +2.0
EV_SHOW = 4.0                                      # seconds the EV LEDs stay lit


class Camera:
    def __init__(self):
        os.makedirs(DCIM, exist_ok=True)
        self.lock = threading.Lock()
        self.state = {"ev": 0.0, "raw": False, "counter": 0}
        try:
            with open(STATE) as f:
                self.state.update(json.load(f))
        except (OSError, ValueError):
            pass
        self.cam = Picamera2()
        self.transform = Transform(hflip=1, vflip=1) if FLIP else Transform()
        self.has_af = "AfMode" in self.cam.camera_controls
        self.preview_cfg = self.cam.create_video_configuration(
            main={"size": PREVIEW_SIZE, "format": "YUV420"}, transform=self.transform, buffer_count=4)
        self.cam.configure(self.preview_cfg)
        self.cam.options["quality"] = JPEG_QUALITY
        self.cam.start()
        self.apply_controls()
        self.stream = StreamOutput()
        self.encoder = None
        self.viewers = 0

    def save_state(self):
        tmp = STATE + ".tmp"
        with open(tmp, "w") as f:
            json.dump(self.state, f)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, STATE)

    def apply_controls(self):
        c = {"ExposureValue": float(self.state["ev"])}
        if self.has_af:
            c["AfMode"] = controls.AfModeEnum.Continuous
        self.cam.set_controls(c)

    def still_config(self):
        c = {"ExposureValue": float(self.state["ev"])}
        if self.has_af:
            c["AfMode"] = controls.AfModeEnum.Continuous
        kw = {"raw": {}} if self.state["raw"] else {}
        return self.cam.create_still_configuration(
            main={"size": self.cam.sensor_resolution}, transform=self.transform, buffer_count=1, controls=c, **kw)

    def set_ev(self, ev):
        ev = min(EV_STEPS, key=lambda e: abs(e - ev))
        with self.lock:
            self.state["ev"] = ev
            self.apply_controls()
            self.save_state()
        return ev

    def toggle_raw(self):
        with self.lock:
            self.state["raw"] = not self.state["raw"]
            self.save_state()
        return self.state["raw"]

    def next_name(self):
        self.state["counter"] += 1
        return os.path.join(DCIM, "IMG_%05d" % self.state["counter"])

    def shoot(self):
        with self.lock:
            streaming = self.encoder is not None
            if streaming:
                self.cam.stop_encoder()
            base = self.next_name()
            req = self.cam.switch_mode_and_capture_request(self.still_config())
            try:
                req.save("main", base + ".jpg")
                if self.state["raw"]:
                    req.save_dng(base + ".dng")
            finally:
                req.release()
            for ext in (".jpg", ".dng"):
                if os.path.exists(base + ext):
                    fd = os.open(base + ext, os.O_RDONLY)
                    os.fsync(fd)
                    os.close(fd)
            self.save_state()
            os.sync()
            if streaming:
                self.encoder = MJPEGEncoder()
                self.cam.start_encoder(self.encoder, FileOutput(self.stream))
        return os.path.basename(base) + ".jpg"

    def viewer(self, delta):
        with self.lock:
            self.viewers = max(0, self.viewers + delta)
            if self.viewers and self.encoder is None:
                self.encoder = MJPEGEncoder()
                self.cam.start_encoder(self.encoder, FileOutput(self.stream))
            elif not self.viewers and self.encoder is not None:
                self.cam.stop_encoder()
                self.encoder = None


class StreamOutput(io.BufferedIOBase):
    def __init__(self):
        self.frame = None
        self.cond = threading.Condition()

    def write(self, buf):
        with self.cond:
            self.frame = buf
            self.cond.notify_all()


class Panel:
    """Buttons, dial and LEDs on the top."""

    def __init__(self, cam, wifi):
        self.cam, self.wifi = cam, wifi
        self.ev_leds = [LED(p) for p in PIN_EV]
        self.status = LED(PIN_STATUS)
        self.shutter = Button(PIN_SHUTTER, bounce_time=0.03)
        self.dial = RotaryEncoder(PIN_ENC_A, PIN_ENC_B, max_steps=0)
        self.push = Button(PIN_DIAL, bounce_time=0.03, hold_time=2.0)
        self.held = False
        self.hide_at = 0.0
        self.shutter.when_pressed = self.on_shutter
        self.dial.when_rotated_clockwise = lambda: self.step(+0.5)
        self.dial.when_rotated_counter_clockwise = lambda: self.step(-0.5)
        self.push.when_held = self.on_hold
        self.push.when_released = self.on_release
        threading.Thread(target=self.ev_timer, daemon=True).start()
        self.ready()

    def ready(self):
        if self.wifi.on:
            self.status.blink(on_time=0.15, off_time=1.6)
        else:
            self.status.on()

    def show_ev(self):
        ev = self.cam.state["ev"]
        p = ev + 2
        lit = {int(p)} if p == int(p) else {int(p), int(p) + 1}
        for i, led in enumerate(self.ev_leds):
            led.value = i in lit
        self.hide_at = time.monotonic() + EV_SHOW

    def ev_timer(self):
        while True:
            time.sleep(0.2)
            if self.hide_at and time.monotonic() > self.hide_at:
                self.hide_at = 0.0
                for led in self.ev_leds:
                    led.off()

    def flash_all(self, n):
        for _ in range(n):
            for led in self.ev_leds:
                led.on()
            time.sleep(0.25)
            for led in self.ev_leds:
                led.off()
            time.sleep(0.2)
        self.show_ev()

    def step(self, d):
        self.cam.set_ev(self.cam.state["ev"] + d)
        self.show_ev()

    def on_shutter(self):
        self.status.blink(on_time=0.06, off_time=0.06)
        try:
            self.cam.shoot()
        finally:
            self.ready()

    def on_hold(self):
        self.held = True
        self.wifi.toggle()
        self.ready()

    def on_release(self):
        if self.held:
            self.held = False
            return
        self.flash_all(2 if self.cam.toggle_raw() else 1)


class Wifi:
    """The camera's own Wi-Fi network (NetworkManager hotspot): off until you hold the dial."""

    CON = "camera-hotspot"

    def __init__(self):
        self.on = False
        self.ssid = "%s-%s" % (SSID_PREFIX, socket.gethostname()[-4:])

    def toggle(self):
        if self.on:
            subprocess.run(["nmcli", "connection", "down", self.CON], check=False)
            self.on = False
        else:
            r = subprocess.run(["nmcli", "device", "wifi", "hotspot", "ifname", "wlan0", "con-name", self.CON,
                                "ssid", self.ssid, "password", WIFI_PASSWORD], check=False)
            self.on = r.returncode == 0


PAGE = """<!doctype html><html><head><meta name=viewport content="width=device-width,initial-scale=1">
<title>Camera</title><style>
body{margin:0;background:#111;color:#eee;font-family:sans-serif;text-align:center}
img.live{width:100%;max-width:800px;background:#000}
button{font-size:1.2em;margin:.4em;padding:.6em 1.1em;border-radius:.5em;border:0;background:#333;color:#eee}
#shoot{background:#c33;font-size:1.5em}
#gal a{display:block;color:#9cf;margin:.2em}
</style></head><body>
<img class=live src="/stream.mjpg">
<div><button onclick="ev(-0.5)">EV &minus;</button><span id=ev></span><button onclick="ev(0.5)">EV +</button></div>
<div><button id=shoot onclick="shoot()">Shoot</button><button onclick="raw()" id=raw>RAW</button></div>
<h3>Pictures</h3><div id=gal></div>
<script>
function post(u){return fetch(u,{method:'POST'}).then(r=>r.json())}
function show(s){document.getElementById('ev').textContent=' EV '+(s.ev>0?'+':'')+s.ev+' ';
 document.getElementById('raw').textContent='RAW '+(s.raw?'on':'off')}
function ev(d){post('/ev?d='+d).then(show)}
function raw(){post('/raw').then(show)}
function shoot(){post('/shoot').then(()=>gal())}
function gal(){fetch('/photos').then(r=>r.json()).then(l=>{document.getElementById('gal').innerHTML=
 l.map(n=>'<a href="/photo/'+n+'" download>'+n+'</a>').join('')})}
post('/time?t='+Date.now()).then(show);gal();
</script></body></html>"""


def make_handler(cam):
    class Handler(server.BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def send_json(self, obj):
            body = json.dumps(obj).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            url = urlparse(self.path)
            if url.path == "/":
                body = PAGE.encode()
                self.send_response(200)
                self.send_header("Content-Type", "text/html")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            elif url.path == "/stream.mjpg":
                self.send_response(200)
                self.send_header("Content-Type", "multipart/x-mixed-replace; boundary=FRAME")
                self.end_headers()
                cam.viewer(+1)
                try:
                    while True:
                        with cam.stream.cond:
                            cam.stream.cond.wait(timeout=2)
                            frame = cam.stream.frame
                        if frame is None:
                            continue
                        self.wfile.write(b"--FRAME\r\nContent-Type: image/jpeg\r\nContent-Length: %d\r\n\r\n" % len(frame))
                        self.wfile.write(frame)
                        self.wfile.write(b"\r\n")
                except (BrokenPipeError, ConnectionResetError):
                    pass
                finally:
                    cam.viewer(-1)
            elif url.path == "/photos":
                names = sorted((n for n in os.listdir(DCIM) if n.lower().endswith((".jpg", ".dng"))), reverse=True)
                self.send_json(names[:300])
            elif url.path.startswith("/photo/"):
                name = os.path.basename(url.path[len("/photo/"):])
                path = os.path.join(DCIM, name)
                if not name or not os.path.isfile(path):
                    self.send_error(404)
                    return
                self.send_response(200)
                self.send_header("Content-Type", "image/jpeg" if name.lower().endswith(".jpg") else "image/x-adobe-dng")
                self.send_header("Content-Length", str(os.path.getsize(path)))
                self.end_headers()
                with open(path, "rb") as f:
                    while True:
                        chunk = f.read(65536)
                        if not chunk:
                            break
                        self.wfile.write(chunk)
            else:
                self.send_error(404)

        def do_POST(self):
            url = urlparse(self.path)
            q = parse_qs(url.query)
            if url.path == "/shoot":
                self.send_json({"file": cam.shoot()})
            elif url.path == "/ev":
                cam.set_ev(cam.state["ev"] + float(q.get("d", ["0"])[0]))
                self.send_json(cam.state)
            elif url.path == "/raw":
                cam.toggle_raw()
                self.send_json(cam.state)
            elif url.path == "/time":
                # the Pi has no clock battery: take the phone's time if ours is clearly behind
                t = float(q.get("t", ["0"])[0]) / 1000
                if t > time.time() + 60:
                    subprocess.run(["date", "-s", "@%d" % int(t)], check=False)
                self.send_json(cam.state)
            else:
                self.send_error(404)

    return Handler


class Server(ThreadingMixIn, server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def main():
    cam = Camera()
    wifi = Wifi()
    Panel(cam, wifi)
    Server(("", PORT), make_handler(cam)).serve_forever()


if __name__ == "__main__":
    main()
