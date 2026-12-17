# Compact Digital Camera

A small, rangefinder-style digital camera you can print and build. Inside are a **Raspberry Pi Zero 2 W**, an
**8 MP Sony IMX219 camera module** and a 2000 mAh battery. It has no screen. You frame with a small frame finder that
slides into the cold shoe. When you want to see or share a picture, hold the dial for 2 seconds: the camera makes its
own Wi-Fi network, and your phone shows the live view, a shutter button and every picture, ready to download.

- **Size:** 99 × 47 × 21 mm, plus a 7 mm lens barrel and the grip (finder off): about a deck of cards. About
  35–50 g printed, and about 130–140 g with everything inside.
- **Pictures:** 8 MP JPEGs (3280 × 2464). There's also a **RAW (DNG)** setting for editing later.
- **Controls:** the shutter button; an **EV dial** (−2 … +2 in half steps) whose setting five small LEDs on the top
  show; a power button; a status LED.
- **Upgrade path:** the **Camera Module 3** (12 MP, autofocus, HDR) has the same board size, holes and lens position.
  Unscrew one, screw in the other: **same body, same cable**. Reprint only the frame finder.
- **Cost:** about **₹4,000–6,000 (est.)** for everything, printing included (see "What to buy").

**Status:** designed and modelled (v1). Every part has been checked in CAD for fit and clearance, including the
lens's whole field of view and the Camera Module 3 upgrade. Nothing has been printed or built yet. The app is written
but **not yet run on the real camera**. The sizes of the parts marked MEASURE come from listings: check yours first.

![The camera](images/dc_front.png)

## How it works (in plain words)

- **The parts inside, seen from behind:**
  - **Left end:** a coin-sized charge/boost board (IP5306) against the back cover. It charges the battery from the
    USB-C socket on the left end and turns the battery's 3.7 V into the 5 V the Pi needs.
  - **The rest of the length:** the Pi Zero 2 W, screwed to the back cover with its parts facing forward (its
    microSD card comes out through a slot in the right end), and the flat battery standing on its long edge in front
    of it. Putting the battery in front of the Pi, not beside it, is what keeps the camera 99 mm long (it was
    125 mm).
  - **Front left:** the camera module, in front of the charge board, is screwed to the inside of the front wall.
    Its lens looks out through a short barrel, and the barrel's window is sized so nothing shows in the picture's
    corners.
  - **Under the top:** a strip of perfboard holds the switches, the LEDs and the dial.
- **Taking a picture:** press the shutter button. The Pi switches the sensor from its quick preview mode to full
  resolution, takes the picture, saves it to the card, and makes sure it's written (so a flat battery can't lose it).
  The status LED blinks fast while it saves: about 1–2 seconds.
- **EV dial:** turn it to make pictures brighter (+) or darker (−). The camera still sets the exposure itself, and the
  dial shifts it. The LEDs show the setting for 4 seconds after you turn it, and a half step lights two neighbouring
  LEDs. The setting is kept when you switch off.
- **Press the dial:** RAW on or off. All five LEDs flash twice for on, once for off. With RAW on, each picture also
  saves a DNG file (about 10 MB) with everything the sensor saw, for editing on a computer.
- **Hold the dial for 2 s:** Wi-Fi on or off, and the status LED blinks slowly while it's on.
  1. On your phone, join "Camera-xxxx" (the password is set in `camera.service`).
  2. Open **http://10.42.0.1**: live view, Shoot, EV, RAW and the list of pictures (tap one to download).
  3. The page also sets the camera's clock from your phone: the Pi has no clock battery.
- **Power:** press the power button to start; it takes about 20–25 seconds, until the status LED comes on. Press it
  again to shut down cleanly. See WIRING.md for how one button does both.
- **Why it's this shape:** the Pi's camera socket and the module's socket are at right angles. In a flat case the
  cable needs one fold, so it runs over the top of the module, down behind it, folds once, and goes right, past the
  charge board, into the Pi.
  The module is mounted upside down for that, and the app turns the picture the right way up.

![Inside, back cover off](images/dc_inside.png)

## Picture quality: what to expect

- **Good light:** sharp, clean 8 MP pictures with good colour, about like a mid-range phone from a few years ago.
  Raspberry Pi's image processing tunes the IMX219 well.
- **Low light:** the small sensor gets noisy indoors in dim light. Use a steady hand and the − EV side, or turn on RAW
  and clean it up on a computer.
- **Phones still win in dim light**, because they merge many frames into one. This camera gives you single, honest
  frames, a real RAW file, and a camera you made.
- **Focus:** the IMX219 module is fixed-focus, sharp from about 1 m to infinity. Closer than that needs a turn of its
  lens (a small tool usually comes with the module), or the Camera Module 3 with autofocus.
- **Battery:** about 2 hours of on-time (est.) from 2000 mAh. Switch off between bursts of shooting, because start-up
  is about 20 s.

## Parts to print

Print in PETG (or ASA). Black or dark grey looks best. Silver PLA/PETG for the knob and the shutter button gives the
rangefinder look.

| Part | Qty | Notes |
|---|---|---|
| `body` | 1 | One piece: walls, front, top with the controls' holes, cold shoe, lens barrel, grip, strap lugs, tripod nut pocket, the screw and board bosses. Print it standing on its bottom: the top is a 16 mm bridge |
| `back_cover` | 1 | Pi posts, hooks for the right end, thumb rest, window for the charge LEDs. Print it outside face down |
| `ev_knob` | 1 | Push-on, D-shaped bore for the encoder's shaft |
| `shutter_button`, `power_button` | 1 each | Fitted from inside before the perfboard: their flange stops them falling out |
| `finder` | 1 | Frame finder for the cold shoe (`sensor` sets the frame: reprint it for the Camera Module 3) |
| `lens_cap` | 1 | Optional, push-on |

All parts together are about 42 cm³ solid (54 g). With normal walls and infill, expect **35–50 g**, roughly
**₹250–550** at a print service (est.).

## What to buy

| Item | For | Qty | Price (INR) |
|---|---|---|---|
| Raspberry Pi Zero 2 W (no header) | The camera's computer | 1 | ₹1,700–1,950 (Robu, Robocraze) |
| 8 MP IMX219 camera module, Camera Module 2 size (25 × 24 mm, 4 holes 21 × 12.5) | The sensor and lens | 1 | ₹800–1,850 (est.; listings vary a lot) |
| Pi Zero camera cable, 22-pin to 15-pin, about 60 mm (not the long 150 mm ones) | Module to Pi (about 45 mm needed) | 1 | ₹100–250 (est.) |
| LiPo 103450, 3.7 V 2000 mAh, with protection board and JST lead | Power | 1 | ₹350–600 (est.) |
| IP5306 charge/boost board, USB-C, 5 V 2.1 A, with a KEY button | Charging and 5 V | 1 | ₹80–150 (Robocraze, Flyrobo) |
| microSD card, 32 GB, A1 / Class 10 | System and pictures | 1 | ₹300–500 (est.) |
| EC11 rotary encoder with push switch, M7 bushing, 15 mm D shaft | EV dial | 1 | ₹30–80 (est.) |
| 6 × 6 × 5 mm tactile switches | Shutter, power | 2 | ₹10–20 (est.) |
| 3 mm LEDs (2 green, 4 white or amber) | EV scale, status | 6 | ₹20–40 (est.) |
| 470 Ω resistors, 2 × BAT43 (or 1N5819) Schottky diodes, perfboard | The top deck | 1 set | ₹40–80 (est.) |
| M2 screws (5 and 8 mm, self-tapping) + 4 × M2.5 × 5 | Cover (3), camera module (4), perfboard (1), Pi (4) | 1 set | ₹100–200 (est.) |
| 1/4"-20 hex nut | Tripod socket | 1 | ₹10–30 (est.) |
| Thin wire (30 AWG wire-wrap, 24–26 AWG silicone for power), foam tape | Wiring, holding the battery | 1 set | ₹100–200 (est.) |

**Total without printing: about ₹3,650–5,950 (est.).** With printing: **about ₹4,000–6,500 (est.).** Small parts:
Lamington Road. Screws and the nut: Nagdevi Street. The website's "What to buy" section has search links for each item.

**Upgrade later:** Raspberry Pi Camera Module 3 (12 MP, autofocus, HDR), about ₹2,900–3,250 (Robocraze, Vishaworld).

## Build order

1. **Print** the body and the back cover first, and test-fit the bought parts: the Pi on its posts, the battery, the
   charge board, the module on its bosses. If a MEASURE size is off, change it in `digital_camera.scad` and reprint.
2. **Set up the Pi on the bench** (WIRING.md, "Bring-up"): flash Raspberry Pi OS Lite, run `firmware/setup.sh`, and
   check the camera works before anything goes in the body.
3. **Tripod nut:** drop the 1/4"-20 nut into its pocket in the floor under the lens, from inside. The charge board
   and the camera module above it keep it in.
4. **Camera module:** screw it to the 4 bosses behind the lens (M2 × 5) with its **cable socket at the top**, and
   fit the cable's 15-pin end.
5. **Top deck:**
   - Push the shutter and power buttons up into their holes from inside.
   - Screw the encoder into the top with its nut, and push the LEDs into their holes.
   - Solder everything onto the perfboard in place, then screw the perfboard's left end to its boss (M2 × 5).
6. **Charge board and battery:** wire them (WIRING.md). Put the charge board in at the left end, behind the camera
   module, with its USB-C in the left end's hole and its parts facing the back. Stand the battery on its long edge on
   the floor between the two ribs, its lead at its left end, and stick it to the front wall's inside with thin
   double-sided tape. Put a strip of Kapton (or other heat-proof) tape on its back: the Pi sits just behind it.
7. **Pi:**
   - Screw it to the cover's posts (M2.5 × 5 from the front), with its microSD socket toward the right end.
   - Solder the wires from the perfboard and the power wires to its pads.
   - Fit the camera cable into its socket: run it over the module, down behind it, fold it once at 45° and take it
     left, as in WIRING.md.
8. **Close:** hook the cover's right edge into the right end's slots first (tilt the cover about 12°), lay it down
   and screw it on with 3 M2 × 8 countersunk screws.
9. **Knob and finder:** push the EV knob onto the shaft, and slide the finder into the shoe from behind until it
   clicks.

## Using it

- **Start:** press the power button and wait for the status LED (about 20 s).
- **Frame:** put your eye close to the finder's peep hole. The frame's inside edges are the picture's edges. For
  subjects closer than about 2 m, aim a little left of and below what the frame shows: the finder sits above and to
  the left of the lens.
- **Shoot:** press the shutter. Use the dial if the picture is too bright or too dark.
- **Phone:** hold the dial for 2 s, join Camera-xxxx, open http://10.42.0.1.
- **Copy the pictures:** download them on the phone page, or take out the microSD card and read the `DCIM` folder
  on a computer (the card's Linux partition needs a reader that can open ext4, so the phone page is easier).
- **Off:** press the power button. The status LED goes out, and the charge board switches itself off after about
  30 s (if its LEDs stay on, double-press the button).
- **Charge:** USB-C on the left end. The CHG window on the back shows the level.

## Adjust it

- **Your parts' sizes** (MEASURE in `digital_camera.scad`): `batt` (the battery), `ip`, `ip_usb_out`, `ip_led` (the
  charge board), `pi_t`, `pi_top`, `pi_bot`, `sd_c`, `sd_out` (the Pi), `cm_top("imx219")`, `cm_conn`, `cm_back`
  (the camera module), `enc_*` (the encoder), `tact` (the switches).
- **Camera Module 3:** set `sensor = "cm3"` and reprint only the `finder`. The body takes both modules already.
- **Picture upside down?** Set `CAM_FLIP=0` in `/etc/systemd/system/camera.service` and restart.
- **Wi-Fi password:** `CAM_WIFI_PASSWORD` in the same file (8 characters or more).

## Known issues and next steps

- **Not built yet.** The app (`firmware/camera_app.py`) is written against picamera2's documented calls, but it has
  only been syntax-checked. Expect small fixes on the first power-up.
- **The battery sits 0.4 mm in front of the Pi.** The Pi's chip gets warm (about 50–60 °C under a long Wi-Fi
  session). A layer of Kapton tape on the battery's back keeps the chip's corners off it. Switch the Wi-Fi off when
  you don't need it, and don't charge while streaming for a long time.
- **The Pi Zero 2 W has 512 MB of memory.** If full-resolution capture fails with a memory error, add
  `dtoverlay=vc4-kms-v3d,cma-256` to `config.txt`, or capture at a lower size.
- **Start-up takes about 20 seconds** (Linux). A later version could trim it with a lighter boot.
- **No battery gauge in the app:** the IP5306 board's LEDs show the level only through the back window.
- **The finder is offset from the lens** (parallax), so for close subjects use the phone's live view.
- **Next:** the HQ Camera (bigger sensor, interchangeable lenses) needs a new front, and a small status display could
  come later.

## Files

- `digital_camera.scad`: the whole camera (OpenSCAD 2021.01). Set `PART` to export a part (`PART="none"` only checks
  the asserts). Views: `assembled`, `inside`, `exploded`, `camera_assembled`. Checks: `chk_*` (see `CAD_QA.md`).
  Frame: x right (seen from behind), y forward, z up.
- `parts/`: binary STLs.
- `firmware/`: `camera_app.py` (the app), `setup.sh`, `camera.service`.
- `WIRING.md`: power, controls, the cable, bring-up.
- `CAD_QA.md`: what was checked, and how.
- `images/`: renders.
- `video/`: `digital_demo.mp4` (36.5 s: the cap, the finder, the dial and its LEDs, inside, taken apart, the phone as the screen), made from the CAD by `make_digital_video.py` (see `video/README.md`).

License: CC BY-NC-SA 4.0 (the repository's `LICENSE.md`).
