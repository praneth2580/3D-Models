# Mechanical cruise control

A printed friction throttle lock for any motorcycle, with electronic safeties. Press the paddle in and the throttle stays where you left it, so your right hand can rest on a long, open road. Touch either brake or the clutch and a hold-to-run magnet lets go, and the lever springs back to OFF by itself. Twist the grip and you override it at once. Nothing on the bike is drilled or replaced.

**Bikes:** any motorcycle with a round throttle grip next to a switch housing (cable or ride-by-wire throttle), and a brake-light switch on the front brake. Every bike-specific size is a setting.
**Revision:** 0.1 concept prototype.
**CAD:** OpenSCAD 2021.01, millimetres: [`cruise_control.scad`](cruise_control.scad).
**Wiring:** [`WIRING.md`](WIRING.md).
**Cost:** about ₹700–1,650 in Mumbai ([`SHOPPING_LIST_INDIA.md`](SHOPPING_LIST_INDIA.md)).
**Website:** https://praneth2580.github.io/3D-Models/cruise_control_v0.1/ (3D viewer and free downloads). **License:** CC BY-NC-SA 4.0, see the root [`LICENSE.md`](../LICENSE.md).

> **Prototype status:** this is a dimensioned concept model. It has not been fitted to a bike or tested on the road. Values marked **MEASURE**, **SELECT** or **PROVISIONAL** in the `.scad` file are placeholders. Read [Safety](#safety) before you fit it.

![Cruising: lever ON, held by the magnet](images/on_cruising.png)

## What it is, and what it isn't

- **It is a throttle lock.** It holds the throttle *opening*, not the speed. On a climb the bike slows down, and downhill it speeds up, just as if you held the grip still yourself. Holding a set speed would need engine electronics. This doesn't touch the engine at all.
- **It never locks.** The hold comes from friction set by a spring, only a little stronger than the throttle's own return spring. You can always turn the grip by hand against it, either way.
- **It lets go when you brake or pull the clutch**, like a car's cruise control. It also lets go if the ignition goes off or the electronics lose power for any reason.

## How it works

![Section, ON](images/section_on.png)

1. **A ring clamps onto the throttle grip**, right next to the switch housing. It is two halves held by two M3 screws, and it turns with the grip.
2. **The stack:** a lug on top of the ring holds, from the housing outward:
   - the plunger, with a rubber (TPU) pad facing the housing's outboard face;
   - a stiff **force spring**;
   - a flat **follower**.
3. **The lever** turns on a 3 mm steel pin in the lug. Its cam pushes on the follower. Its other end is a **paddle**, with a steel plate in its face, that swings onto a small 12 V **holding magnet** at the front of the lug.
   - **OFF:** a light return spring keeps the pad 1 mm clear of the housing. The ring turns freely with the grip.
   - **ON:** press the paddle in (toward the switch housing) until it clicks onto the magnet. The cam pushes the follower about 3.2 mm, the pad lands on the housing, and the force spring presses it on with about 33 N. The pad's friction holds the grip where it is. The magnet holds the lever there.
   - **Release:** press either brake, pull the clutch, or switch off the ignition, and the magnet loses power. The force spring itself pushes the lever back to OFF and the pad lifts. The throttle is then free; let go of it and it closes as normal.

| OFF | ON |
|---|---|
| ![Lever OFF](images/lever_off.png) | ![Lever ON](images/lever_on.png) |
| ![Section OFF](images/section_off.png) | ![Section ON](images/section_on.png) |

### Why it's built this way (the mechanical decisions)

- **Friction against the switch housing.** The housing is the only part next to the grip that doesn't turn, and it's on every bike. So nothing has to be bolted to the bar or the bar end.
- **The spring sets the force, not your thumb.** The pad always presses with the same force, so the hold is the same every time. You can't over-tighten it by accident and end up with a throttle you can't close.
- **The cam is never "parked".** At ON the cam is still on a slope (3.9 mm of lift per radian), so the spring always pushes the lever back toward OFF. Only the magnet keeps it at ON. Without power it can't stay on.
- **Friction can't hold it on either.** The CAD checks every angle on the way back where the pad is still pressing. It works out the spring's push on the lever, minus the cam's and the pin's friction (taken as 0.3, which is high for this). The push still wins, by 1.4 mm/rad (the CAD requires at least 1.0).
- **Leverage for the magnet.** The paddle is 24 mm from the pin, so the magnet only has to hold about 5.3 N. Its rating is 25 N, so there is almost five times what's needed.
- **The magnet's face is parallel to the bar**, and the paddle swings straight onto it. The plate meets it flat, which is what a holding magnet needs.

### The numbers (default settings)

| | |
|---|---|
| Pad position | 24.5 mm from the bar axis (Ø6 pad) |
| Force spring | Ø9 mm, 1.2 mm wire, 10 mm free, about 15 N/mm |
| Pad force at ON | about 33 N |
| Hold torque | about 0.40 N·m with friction 0.5 (0.23–0.50 N·m over the fitting range) |
| Throttle return torque (typical, MEASURE yours) | about 0.15–0.35 N·m |
| Magnet load at ON | 5.3 N (rated 25 N) |
| Paddle travel | 50°, about 21 mm at the paddle; finger force about 5–6 N |
| Printed parts | about 41 g |

## Safety

Please read all of this before fitting it.

- **Do the pre-ride test every time** (in [`WIRING.md`](WIRING.md)). Engine off: engage it, then check that the front brake, the rear brake and the clutch each make it snap back to OFF.
- **Check that you can override it.** With it ON, you must be able to roll the throttle fully closed with one easy twist. If you can't, it's set too tight: increase `lug_gap` (move the ring 0.5 mm away from the housing) or fit a softer spring.
- **Check that the throttle still snaps shut** with the lever OFF, from full open, at every steering angle. Nothing may rub or pull on the magnet's lead.
- **Check the brake lever.** Pull the front brake lever fully. It must not touch the magnet holder, the paddle or the ring.
- **Use it only on open, empty roads**, with both hands on the bars. It is a rest for your wrist, not a reason to let go. Never ride hands-off.
- **It is not fail-safe for every fault.** A broken brake-light tap wire, or a shorted MOSFET, would stop the brakes from releasing it (see [`WIRING.md`](WIRING.md), *How it fails*). That is why the pre-ride test matters. You can still always roll the throttle closed by hand.
- **Rain lowers the friction**, so it holds less. That's the safe direction, but expect it.
- **Print it in PETG or ASA**, not PLA. PLA softens in the sun on a parked bike.
- **Check the local rules** for aftermarket throttle locks where you ride.

## What you need to measure

Every bike-specific value is a setting at the top of `cruise_control.scad` (the website lists them under *Adjust it to your hardware*):

| Setting | What to measure |
|---|---|
| `grip_d` | The grip's outside diameter just outboard of its inboard flange (calipers, or wrap a paper strip: length ÷ 3.14) |
| `grip_flange_d`, `grip_flange_w` | The flange at the grip's inboard end, if it has one |
| `housing_face_r` | How far the switch housing's flat outboard face reaches from the bar centre, upward (or toward wherever you put the lug). The pad needs about 28 mm |
| `brake_clear_y` | Pull the front brake lever fully, and measure how close the lever comes to the bar centre near the housing. The magnet holder needs 36 mm plus 3 mm clearance |
| `lug_a` | Where the lug sits round the grip (90 = on top) |
| `lever_side` | 1 = paddle and magnet in front, pressed with your index finger; −1 = behind, pressed with your thumb (use this if the brake lever is too close) |
| `throttle_torque` | How hard your throttle pulls back (below) |
| `spring_k` | Your force spring's rate (below) |

**Throttle return torque:** engine off, wind a string twice round the grip, hook a luggage scale to it and pull the throttle open to a cruising position (about a quarter). Read the scale while you let it back slowly. Torque in N·m = kg × 9.81 × grip radius in metres (34 mm grip: 1 kg ≈ 0.17 N·m). The CAD checks that the hold is at least 1.2× this.

**Spring rate:** stand the spring on a kitchen scale and press it down 2 mm with a flat piece. Rate in N/mm = grams ÷ 1000 × 9.81 ÷ 2.

## Parts

| Part | File | Material |
|---|---|---|
| Ring, top half, with the lug and magnet holder | `ring_top.stl` | PETG or ASA |
| Ring, bottom half | `ring_bottom.stl` | PETG or ASA |
| Plunger (nose and head) | `plunger.stl` | PETG or ASA |
| Follower | `follower.stl` | PETG or ASA |
| Lever with paddle | `cam_lever.stl` | PETG or ASA |
| Pad | `pad.stl` | TPU 95A (or cut a Ø6 mm disc from 2 mm rubber sheet) |
| Gap gauge (fitting tool) | `gap_gauge.stl` | anything |
| Force spring, Ø9 × 1.2 × 10 mm (about 15 N/mm); return spring, Ø8 × 0.4 × 6 mm (light) | bought | steel |
| 12 V holding magnet P20/15, and a 20 × 20 × 3 mm mild-steel plate | bought | |
| 3 × 12 mm steel dowel pin; 2 × M3 × 16 screws + nyloc nuts; 1 × M3 × 6 screw (for the magnet) | bought | steel |
| The electronics | see [`WIRING.md`](WIRING.md) | |

**Printing:**
- The STLs are already in print orientation, with no supports needed.
- Ring halves: standing on their outboard end, at 100 % infill or 5+ walls.
- Plunger: on its head. Follower: on its disc.
- Lever: lying on the back of its paddle.

## Build

1. **Glue the pad** into the recess in the plunger's nose (CA glue for rubber; for TPU, rough it with sandpaper first). **Glue the steel plate** into the paddle's pocket with epoxy, flush and flat.
2. **Fit the magnet** into its holder on the ring top, face first, and screw it in from behind with the M3 × 6 screw. Its face should stand about 0.3 mm proud of the holder.
3. **Load the stack** into the bore from the housing end, in this order:
   - the follower;
   - the force spring;
   - the plunger, head first;
   - the return spring, over the nose;
   - then press the end bush into the bore's mouth, over the nose, flush with the lug's face, with a drop of CA.
   
   The bush only holds the light return spring; the pad's force goes through the cam and the pin.
4. **Fit the lever:** slide its cam in through the channel at the front of the lug, into the slot against the follower. Push the 3 mm pin down through the top of the lug, the lever, and into the blind hole below. A drop of CA at the top stops it walking out.
5. **Check the lever:** it should swing freely between OFF and the magnet. With no power, pressing it to the magnet and letting go, it springs back.
6. **Fit the ring:**
   - Put the gap gauge round the grip, flat against the switch housing.
   - Close the two ring halves round the grip, pushed up against the gauge, with the lug on top (throttle closed).
   - Tighten both M3 screws evenly until the ring can't turn on the grip.
   - Take the gauge out.
7. **Wire it** ([`WIRING.md`](WIRING.md)) and do the bring-up and the pre-ride test.
8. **Set the hold:** do the override check in [Safety](#safety). If it holds too little, refit the ring 0.5 mm closer to the housing (a smaller `lug_gap`, 2.0 mm minimum); if it's too tight, move it further (3.5 mm maximum). Each 1 mm changes the pad force by about 15 N (0.18 N·m). Also check that the pad stands 0.5–1.5 mm clear of the housing at OFF; the springs' real lengths set that.

## Known issues and next steps

- **Where your hand goes:** the lug reaches about 34 mm along the grip from the housing, and the paddle sits in front of the grip. Your hand will sit a little further out than usual. Try `lug_a` and `lever_side` on a printed test ring before printing the final parts.
- **The lever is loose at OFF**, over about 10° (the cam stands 0.2 mm off the follower there), so it may rattle.
- **The magnet draws current whenever the ignition is on**, about 0.1–0.25 A (est.), even at OFF. That's small next to a headlight.
- **The pad rubs the housing:** it may polish the housing's paint or texture over time where it sweeps.
- **Friction values** (`mu` = 0.5 for the pad, `mu_cam` = 0.3 for the cam) are estimates. Measure the real hold and adjust `lug_gap`.

## Files

- `cruise_control.scad`: the CAD. `PART=` selects a part; `PART="none"` runs only the asserts.
- `WIRING.md`: the circuit, the parts, where to tap in, bring-up and the pre-ride test.
- `tools/check.sh`: the interference checks; `tools/stl_check.py`, `tools/stl_volume.py`: mesh checks.
- `images/make_images.py`: renders the pictures. `video/make_video.py`: renders `video/cruise_demo.mp4`.
- `CAD_QA.md`: what was checked, and the log of every change.
