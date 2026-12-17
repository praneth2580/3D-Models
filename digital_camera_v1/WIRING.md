# Wiring: Compact Digital Camera

Everything runs from one 1-cell LiPo through a small charge/boost board (IP5306, USB-C). The Pi Zero 2 W does the
rest. There is no board to order: the controls sit on a strip of perfboard under the top, wired to the Pi's GPIO pads.

## Power

```
LiPo 103450 (2000 mAh) ──JST── IP5306 board  B+ / B−
                               IP5306  5V OUT+ ──── Pi pin 2 (5 V)
                               IP5306  5V OUT− ──── Pi pin 6 (GND)
                               IP5306  KEY ──|<── BAT43 ──┐
Pi pin 5 (GPIO3) ─────────────────────|<── BAT43 ─────────┤
                                                          POWER button ── GND
```

- Use 24–26 AWG silicone wire for the 5 V and GND (about 0.6 A while shooting), as short as you can.
- **One power button, two jobs.** Two small Schottky diodes (BAT43; anodes at KEY and at GPIO3, cathodes joined at
  the button) let one button pull both lines low without connecting them together.
  - **Camera off:** a press tells the IP5306 to switch its 5 V on, and the Pi boots. Startup takes about 20–25 s;
    the status LED comes on when it's ready.
  - **Camera on:** a press pulls GPIO3 low. The `gpio-shutdown` overlay (set by `setup.sh`) shuts Linux down
    cleanly, and the status LED goes out. The IP5306 switches itself off after about 30 s at the halted Pi's tiny
    current. If it doesn't (its LEDs stay lit), double-press the button: that's the IP5306's own "off". **Never
    double-press while the camera is still on**: it cuts the power before Linux has finished.
- Use Schottky diodes (BAT43, 1N5819), not 1N4148: the IP5306's KEY and the Pi's GPIO3 must see a clear "low"
  (about 0.3 V through a Schottky, against about 0.7 V through a 1N4148).
- **Charging:** plug USB-C into the left end. The IP5306 charges the battery, and its 4 LEDs show the level through
  the slot marked CHG on the back. While charging it also powers the Pi, so the camera may start up: that's normal.
- Check your IP5306 board **has a KEY pad or button** (most "5 V 2 A Type-C charge/discharge" boards have a small
  button: solder the wire to its pad). If yours has none, fit a slide switch in the 5 V OUT+ wire instead, and
  switch off only after the status LED has gone out.

## Controls (perfboard under the top)

| Part | Pi GPIO (BCM) | Pi pin | Other side |
|---|---|---|---|
| Shutter button (6 × 6 × 5 tactile) | GPIO17 | 11 | GND |
| EV dial: encoder A | GPIO27 | 13 | — |
| EV dial: encoder B | GPIO22 | 15 | — |
| EV dial: encoder C (middle pin) | — | — | GND |
| EV dial: push switch | GPIO23 | 16 | GND |
| EV LED −2 | GPIO5 | 29 | 470 Ω → LED → GND |
| EV LED −1 | GPIO6 | 31 | 470 Ω → LED → GND |
| EV LED 0 | GPIO13 | 33 | 470 Ω → LED → GND |
| EV LED +1 | GPIO19 | 35 | 470 Ω → LED → GND |
| EV LED +2 | GPIO26 | 37 | 470 Ω → LED → GND |
| Status LED | GPIO12 | 32 | 470 Ω → LED → GND |
| Power button | GPIO3 (through a BAT43) | 5 | GND (see Power) |
| GND | — | 39 (or 9, 14, 20, 25, 30, 34) | perfboard's GND rail |

- The switches need no resistors: the app turns on the Pi's internal pull-ups.
- The LEDs are 3 mm. Use a green one for EV 0 and the status LED, and white or amber for the others. With 470 Ω
  they draw about 2–3 mA each, which is plenty behind a printed hole. Use 1 kΩ if they're too bright.
- **Wire to the Pi's pads directly**: no header pins (the Pi is 1 mm from the cover). Use thin wire (30 AWG
  wire-wrap or strands of a ribbon cable) from the perfboard down to the Pi's top edge: it's about 10 mm.
- **Perfboard:** a strip about 63 × 15 mm. Lay it out from left to right as on the top: the power button, the status
  LED, the 5 EV LEDs at 4.0 mm, the encoder, the shutter button. It sits over the Pi and the battery.
  Hold it under the top to mark the positions before soldering (the CAD's `deck()` has the exact positions). The encoder holds the right end (its nut on the top), and
  an M2 × 5 screw into the boss holds the left end.
- **LED height:** solder each LED with its dome just level with the top's outer face (push the board up into place,
  then solder).

## Camera cable

- Use a **Pi Zero camera cable** (22-pin to 15-pin), about **60 mm** long. The path needs about 45 mm; the extra
  folds flat behind the module. Don't use a 150 mm one: there's no room for that much.
- The 15-pin end goes into the camera module's socket, contacts toward the board. The module is mounted with its
  socket at the **top**.
- **The path:** up out of the module's socket, over its top edge, down behind the module, then **one firm 45° fold**
  so the cable runs to the right, flat in front of the charge board, then a gentle S-bend back into the Pi's socket
  (the Pi's camera-socket end faces the charge board). Fold it once, crease it with a fingernail, and don't unfold it
  again. Fold any extra flat behind the module (there's about 5 mm between the module and the cable's run).
- Since the module is upside down, the app flips the picture (`CAM_FLIP=1`).

## Bring-up (before closing the camera)

1. **Power, without the Pi:** connect the battery to the IP5306 and press KEY. Measure 5.0–5.2 V at OUT.
2. **Pi on the bench:** flash Raspberry Pi OS Lite (64-bit) with Raspberry Pi Imager, setting a user name, Wi-Fi
   and SSH. Boot it from a USB charger, copy the `firmware/` folder over, and run `sudo ./setup.sh`. Then set your
   own Wi-Fi password in `/etc/systemd/system/camera.service`.
3. **Camera:** `rpicam-hello --list-cameras` must show the imx219 (or imx708 for the Camera Module 3).
4. **Controls:** with the app running (`sudo systemctl status camera`), turn the dial (the EV LEDs follow it) and
   press the shutter (`ls ~/DCIM`). Hold the dial for 2 s, join the "Camera-…" network from your phone, and open
   http://10.42.0.1.
5. **Power button:** press it and the Pi shuts down (status LED off). Press it again and the camera starts.

## Upgrades later

- **Camera Module 3 (12 MP, autofocus, HDR):** unscrew the IMX219 module and screw the Camera Module 3 in its place
  with its socket at the top. Same cable, same body. The app finds the autofocus by itself. Reprint only the frame
  finder with `sensor = "cm3"`: its view is wider and less tall.
- **HQ Camera (bigger sensor, interchangeable lenses):** needs a different front: a later version.
