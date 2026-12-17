# CAD QA log: Compact Digital Camera

Each design change gets an "Update N" entry: what changed and how it was checked.

**How to check:**
- **Asserts:** `openscad -o /tmp/x.csg -D 'PART="none"' digital_camera.scad` gives no WARNING or ERROR.
- **Export:** export every changed part and mesh-check it: watertight, consistent winding, one body.
- **Interference:** each `chk_*` part is an `intersection()`:
  - **EMPTY:** the top-level object is empty, so the parts don't overlap. Two faces that only touch also often
    come out empty.
  - **TOUCH:** a zero-volume result (or a file with no faces), so the parts only touch.
  - **MUST COLLIDE:** a real volume, a deliberate overlap: a switch pressed, a click, a hook.
- **The upgrade:** run the fit checks again with `-D 'sensor="cm3"'`.

## Update 1 (2026-12-17): first design

Owner: "make one which is digital, compact and take good quality images too". Choices:
- **Sensor:** "something in budget, after we could upgrade it": the 8 MP IMX219 (Camera Module 2 size) now, with the
  Camera Module 3 as the upgrade.
- **No screen:** phone preview.
- **Shape:** small rangefinder style.

**Design:**
- **Bought parts' sizes:**
  - the Pi Zero 2 W and both camera modules from Raspberry Pi's mechanical drawings (RP-008358, RPI-CAM-V2_1,
    RP-008153);
  - everything else from listings (MEASURE in the file).
- **The camera modules:** both have the same board, holes and lens position, so one body takes both.
  - The bosses, the square hole for the lens block and the barrel's bore are sized for the CM3's 10.8 mm block.
  - The barrel's window is sized for the deeper IMX219 lens.
  - Window radius = lens opening + distance × tan(37.5° + 2.5°): 6.8 mm.
- **The camera cable:**
  - The module's socket and the Pi's socket are at right angles. A flat cable bends only across its width, so one
    45° fold is needed.
  - With a horizontal Pi, the fold fits only behind the module. So the module is mounted with its socket at the top,
    the cable turns over it and down behind it, and the app flips the picture.
  - A crease near the module would have needed a 51 mm tall body. A sideways (portrait) module would have given
    portrait pictures.
- **Layout:**
  - **Left:** the battery stands on its long edge on a shelf, with the tripod nut's boss under it. The charge board
    sits behind it, its USB-C in the left end.
  - **Right:** the Pi sits on the back cover's posts. Its microSD card comes out through the right end, with a
    finger scoop.
  - **Under the top:** the top deck, a perfboard held by the encoder's nut and one boss.
- **Back cover:** 3 screws on the left and in the middle, plus 2 hooks into slots in the right end (the Pi fills the
  right end, so it has no room for bosses). The cover goes in tilted about 10°. An assert checks that this tilt
  shortens it by more than the hooks' length.
- **Cold shoe:** standard slot. The frame finder's foot has a 1 mm springy strip with a bump that clicks into a
  notch in the shoe's wall. A first try with a bump under the foot couldn't work: the shoe allows only 0.15 mm of
  lift, and the finder's neck sits over that part of the foot.
- **Frame finder:** the peep and the frame are 22 mm apart, and the frame is 2 × 22 × tan(half angle). That gives
  26.5 × 20.0 mm (IMX219) or 28.6 × 16.4 mm (CM3).

**Fixed while checking:**
- The power button's flange hit the perfboard's boss and the status LED. The boss moved between the status LED and
  the EV LEDs, the LED pitch went from 4.5 to 4.0, the knob from 14 to 13 mm, and the flange to 1.0 mm.
- The battery's end-stop rib cut into the camera module. It now hangs from the top, above the cable and behind the
  module. It first floated loose: 2 bodies in the body's mesh.
- The cable's turn over the module was drawn into the module (a sign error).
- The shutter button's flange caught the inside corner's rounding by 0.4 mm, so the button moved 0.5 mm left.
- The knob's 24 ridges sat on its facet corners (48 bad edges). They now have a 2.5° offset and 16 facets.

**Checks (all as expected):**

| Check | Result |
|---|---|
| chk_pi (Pi with its parts' room and the card vs body), also with sensor cm3 | EMPTY |
| chk_pi_cover (Pi on its posts) | EMPTY (touching faces) |
| chk_module (IMX219 on its bosses) | TOUCH |
| chk_module_cm3 (the upgrade in the same body) | EMPTY (touching faces) |
| chk_fov (a 37.5° cone from each lens vs body + finder), both sensors | EMPTY: nothing in the picture |
| chk_battery (on its shelf) | TOUCH |
| chk_ip (charge board: USB-C on the cover, edge at its stop) | TOUCH |
| chk_usb (a USB-C plug pushed home) | EMPTY |
| chk_sd (the card pulled out 0–12 mm) | EMPTY |
| chk_deck (perfboard, encoder, switches, LEDs vs body) | TOUCH |
| chk_parts (deck, battery, charge board vs Pi, both modules, cable, nut), also with sensor cm3 | EMPTY |
| chk_ribbon (the cable vs everything except its two sockets), also with sensor cm3 | EMPTY |
| chk_caps (buttons' flanges under the top) | TOUCH |
| chk_caps_switch (buttons resting on the switches) | TOUCH |
| chk_caps_press (pressed 0.3 mm) | MUST COLLIDE (2 bodies) |
| chk_knob | EMPTY |
| chk_cover | TOUCH |
| chk_cover_hold (cover pulled 0.5 mm back) | MUST COLLIDE: the hooks hold the right end |
| chk_cover_parts | TOUCH: the USB-C socket |
| chk_finder, chk_finder_cm3 | EMPTY |
| chk_finder_click (finder 2 mm out) | MUST COLLIDE: the click holds it |
| chk_cap (lens cap) | MUST COLLIDE (3 bodies): its ribs grip the barrel |
| chk_nut | TOUCH |

**Mesh check:** all 7 printed parts are watertight single bodies with no bad edges. `camera_assembled` (view only)
has 3 bodies (the buttons are separate).

**App:** `firmware/camera_app.py` passes `python3 -m py_compile`, and `setup.sh` passes `bash -n`. Neither has been
run on a Pi yet.

**Not modelled or checked yet:**
- the wires;
- the real sizes of the parts marked MEASURE;
- the app on the real camera;
- the battery life (estimated);
- the IMX219 module's real lens depth (`cm_top("imx219")`, 8.0, MEASURE): the window would need to grow if it sits
  deeper.

## Update 2 (2026-12-17): 26 mm shorter

Owner: "make it width less longer", meaning shorter from end to end. It was 125.3 mm long because the battery
(52 mm) stood beside the Pi (65 mm).

**What changed:**
- **New layout, seen from behind:**
  - **Left end:** the charge board against the back cover, with the camera module in front of it.
  - **Next:** the cable's S-bend.
  - **The rest:** the Pi on the back cover, with the battery standing on its long edge on the floor in front of it.
- **Size:** 125.3 × 46 × 20 → **99.3 × 47 × 21.2 mm**. Same 2000 mAh battery.
  - The body is 1.2 mm deeper (`D_in` 16 → 17.2), so the battery fits in front of the Pi's parts (`y_bt0` =
    Pi front + `pi_top` + 0.4).
  - It is 1 mm taller (`z_ti` 44 → 45), so the battery fits under the perfboard.
- **Camera cable:** it now runs right, flat in front of the charge board (`y_r2` = charge board front + 1.6), then
  drops 1.5 mm in a gentle S-bend (`x_s0`..`x_s1`, 3.6 mm) into the Pi's socket. That replaces the half turn.
  The path needs about 45 mm, so the shopping list now says a 60 mm cable, not 60–150 mm.
- **Lens:** `x_l` = `x_s0` − 8, as far right as the cable's down-run allows: x 19.4.
- **Tripod nut:** now under the lens (`x_nut` = `x_l`). Its pocket ends at `z_nb`. The charge board (`z_ip0` 9) and
  the module (`z_mtop` = `z_nb` + 0.5 + board) keep it in, so the lens centre rises to z 23.3, about the middle of
  the height.
- **Cold shoe:** over the lens (`x_shoe` = `x_l` − 1), so the finder sits closer to the lens's axis (less
  parallax).
- **Battery:** held by 2 ribs from the front wall at its ends (`x_bt0` = module + 1.8) and thin tape on the front
  wall. A Kapton layer on its back faces the Pi, 0.4 mm away (README, known issues).
- **Cover:** the third screw moved above the S-bend (`x_p0` − 3.0; at −1.7 its boss met the power button's
  flange: `chk_caps` 0.7 mm³). It now tilts 12° to clear its hooks, since a shorter cover needs more tilt.
- **Front panel:** the line round the body follows the height (`z_line` = H − 9.5).

**Checks:** asserts pass. Every `chk_*` gives the same result as in Update 1, with two changes:
- `chk_battery` is now EMPTY: the battery stands 0.3 mm over the floor.
- `chk_nut` is TOUCH, with no faces: the nut tested against the body, battery, charge board, both modules and the
  cable.

`chk_pi`, `chk_parts`, `chk_fov` and `chk_ribbon` also pass with `sensor="cm3"`.

**Mesh:** all 7 printed parts are watertight single bodies with no bad edges (body 28.8 cm³, cover 9.0 cm³).
