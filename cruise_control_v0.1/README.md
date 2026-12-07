# Mechanical cruise control

A printed friction throttle lock for any motorcycle, with electronic safeties. Press the button on the front of the grip and the throttle stays where you left it, so your right hand can rest on a long, open road. Touch either brake or the clutch and a hold-to-run magnet lets go, and the lever springs back to OFF by itself. Twist the grip and you override it at once. Nothing on the bike is drilled or replaced.

**Bikes:** any motorcycle with a round throttle grip next to a switch housing (cable or ride-by-wire throttle). Three small switches are added at the brake lever, the brake pedal and the clutch lever. Every bike-specific size is a setting.
**Revision:** 0.1 concept prototype.
**CAD:** OpenSCAD 2021.01, millimetres: [`cruise_control.scad`](cruise_control.scad).
**Wiring:** [`WIRING.md`](WIRING.md).
**Cost:** about ₹830–1,930 in Mumbai ([`SHOPPING_LIST_INDIA.md`](SHOPPING_LIST_INDIA.md)).
**Website:** https://praneth2580.github.io/3D-Models/cruise_control_v0.1/ (3D viewer and free downloads). **License:** CC BY-NC-SA 4.0, see the root [`LICENSE.md`](../LICENSE.md).

> **Prototype status:** this is a dimensioned concept model. It has not been fitted to a bike or tested on the road. Values marked **MEASURE**, **SELECT** or **PROVISIONAL** in the `.scad` file are placeholders. Read [Safety](#safety) before you fit it.

![Cruising: button pressed in, lever held by the magnet](images/on_cruising.png)

## What it is, and what it isn't

- **It is a throttle lock.** It holds the throttle *opening*, not the speed. On a climb the bike slows down, and downhill it speeds up, just as if you held the grip still yourself. Holding a set speed would need engine electronics. This doesn't touch the engine at all.
- **It never locks.** The hold comes from friction set by a spring, only a little stronger than the throttle's own return spring. You can always turn the grip by hand against it, either way.
- **You can set how hard it holds**, on the bike, with a small toothed wheel under a window in the lug's top.
- **It lets go when you brake or pull the clutch**, like a car's cruise control.
- **If anything fails, it switches OFF:** the magnet's power runs through a chain of switches that are held closed by your levers at rest. A broken wire, a loose connector, a slipped bracket, a blown fuse, the ignition off or a flat battery all open the chain. There is no electronics in between to fail the wrong way.

## How it works

![Section, ON](images/section_on.png)

1. **A ring clamps onto the throttle grip**, right next to the switch housing. It is two halves held by two M3 screws, and it turns with the grip.
2. **The stack:** a lug on top of the ring holds, from the housing outward:
   - a rubber (TPU) **pad** facing the housing's outboard face, glued on the head of an M3 screw;
   - a toothed **adjuster wheel**, threaded on that screw with a nyloc nut: it sets how far the pad stands out;
   - a stiff **force spring**;
   - a flat **follower**.
3. **The lever** turns on a 3 mm steel pin in the lug. It has three parts:
   - its cam pushes on the follower;
   - a **paddle**, with a steel plate in its face, swings onto a small 12 V **holding magnet** on top, behind the lug. You never touch the paddle: a printed **hood** covers it and the magnet;
   - a **nose** sticks out on the front side.
4. **The push button** sits on the front edge of the lug, facing forward, where your index finger reaches. Its cap slides in a round sleeve, and its stem pushes the lever's nose.
   - **OFF:** a light return spring keeps the pad 1 mm clear of the housing. The ring turns freely with the grip, and the button stands out.
   - **ON:** press the button straight back, about 6.9 mm, until the lever clicks onto the magnet. The button stays in while it's ON, its face 1 mm inside the sleeve's rim. The cam pushes the follower about 2.8 mm, the pad lands on the housing, and the force spring presses it on with about 30 N. The pad's friction holds the grip where it is. The magnet holds the lever there.
   - **Release:** press either brake, pull the clutch, or switch off the ignition, and the magnet loses power. The force spring itself pushes the lever back to OFF and the pad lifts, and the lever's nose pushes the button back out. The throttle is then free; let go of it and it closes as normal.

| OFF | ON |
|---|---|
| ![Lever OFF](images/lever_off.png) | ![Lever ON](images/lever_on.png) |
| ![Section OFF](images/section_off.png) | ![Section ON](images/section_on.png) |

### Why it's built this way (the mechanical decisions)

- **Friction against the switch housing.** The housing is the only part next to the grip that doesn't turn, and it's on every bike. So nothing has to be bolted to the bar or the bar end.
- **The spring sets the force, not your thumb.** The pad always presses with the same force, so the hold is the same every time. You can't over-tighten it by accident and end up with a throttle you can't close.
- **Adjustable hold, without moving the ring:**
  - The pad sits on the head of an M3 hex-head screw. The screw's head slides in a hex hole in the end bush, so it can't turn.
  - The screw threads into a nyloc nut held in a toothed wheel, which is the force spring's seat.
  - Turn the wheel through a window in the lug's top and the screw, with the pad, moves out or in. Out leaves a smaller gap to the housing at OFF, so the spring is squeezed more at ON: more hold.
  - One turn is 0.5 mm, about 7.5 N of pad force (0.09 N·m). The range runs from about 0.23 to 0.41 N·m. The nyloc nut keeps the setting against vibration.
  - The limits are worked out in the CAD: the pad stays at least 0.5 mm clear of the housing at OFF, the spring never goes solid, and the screw's head stays in its hex hole over the whole range.
- **The cam is never "parked".** At ON the cam is still on a slope (3.4 mm of lift per radian), so the spring always pushes the lever back toward OFF. Only the magnet keeps it at ON. Without power it can't stay on.
- **Friction can't hold it on either.** The CAD checks every angle on the way back where the pad is still pressing. It works out the spring's push on the lever, minus the cam's and the pin's friction (taken as 0.3, which is high for this). The push still wins, by 1.1 mm/rad (the CAD requires at least 1.0).
- **Leverage for the magnet.** The paddle is 16.2 mm from the pin, so the magnet only has to hold about 6.3 N. Its rating is 25 N, so there is almost four times what's needed.
- **The magnet's face is parallel to the bar**, and the paddle swings straight onto it. The plate meets it flat, which is what a holding magnet needs.
- **Only one thing to press:**
  - The paddle and the magnet sit under a hood, and the lever is the body's colour. The orange button is the only control you see.
  - The hood covers the paddle's whole swing and is open underneath, so rain drains out.
  - It goes on last, with two M2 screws into heat-set inserts in the lug's top, and it also stops the lever's pin from walking out.
- **Button at the front, magnet behind:**
  - The front is where your index finger already is. But it is also where the brake lever comes back when you pull it.
  - So only the small button faces forward (it reaches 28 mm forward of the bar's centre). The bulky magnet sits behind the lug, clear of the lever.
  - The button pushes a nose on the lever 9 mm from the pin, so the push is about 11 N at the end of its travel, and less before that. The button stays in while the cruise control is ON, which shows you its state.
- **A sturdy button:**
  - The cap is a wide Ø16 × 8.9 mm piston, a full fingertip across, that slides in a round sleeve (Ø20, part of the ring). Its face is dished 1 mm to fit the fingertip, and its edge is rounded (2 mm), so it is comfortable to press, even with a glove. The button's Ø8 head slides in its own bore at the other end, so it is guided at both ends and can't be bent or knocked sideways.
  - Its stem is Ø6 (was Ø5) and goes 5 mm into the cap.
  - At ON the cap sits 1 mm inside the sleeve's rim, so a knock can't press it by accident. The rim flares out 1.6 mm, so your finger follows the cap in.
  - The front clamp screw moved inboard of the sleeve, so a hex key still reaches it from above.
- **Slim and strong:**
  - A smaller force spring (Ø8) keeps the bore at 9.4 mm, so the lug stands only 13 mm above the grip.
  - The magnet sits right beside the bore, 16.2 mm from the pin, and the hood follows the paddle's swing closely.
  - The paddle and plate have their corners cut off, outside the magnet's round face, so the paddle clears the grip with the magnet sitting low.
  - The ring wall is 4 mm thick, and the hood is held by screws in heat-set inserts.
  - The whole unit, hood and button included, fits in about 53 × 67 × 63 mm. The clamp reaches 28 mm along the grip. (The adjuster made the lug 2.4 mm longer and the button's sleeve made it 5 mm deeper.)
  - The big parts that set the size are the magnet (Ø20 × 15 mm), the paddle that covers its face, and the paddle's 50° swing. A smaller holding magnet strong enough isn't sold here.

### The numbers (default settings)

| | |
|---|---|
| Pad position | 23.7 mm from the bar axis (Ø5 pad) |
| Force spring | Ø8 mm, 1.1 mm wire, 8.5 mm free, about 15 N/mm |
| Pad force at ON | about 30 N |
| Hold torque | about 0.35 N·m with friction 0.5 |
| Hold adjustment | 0.23–0.41 N·m (pad force 19–34 N) with the wheel; 0.09 N·m per turn |
| Throttle return torque (typical, MEASURE yours) | about 0.15–0.35 N·m |
| Magnet load at ON | 6.3 N (rated 25 N) |
| Button | 6.9 mm travel; push up to about 11 N (it rises toward the end of the travel); Ø16 dished cap in a Ø20 sleeve |
| Size, hood and button included | about 53 × 67 × 63 mm; 28 mm along the grip; the button reaches 33 mm forward of the bar's centre |
| Printed parts | about 52 g |

## Safety

Please read all of this before fitting it.

- **Do the pre-ride test every time** (in [`WIRING.md`](WIRING.md)). Engine off: engage it, then check that the front brake, the rear brake and the clutch each make it snap back to OFF.
- **Check that you can override it.** With it ON, you must be able to roll the throttle fully closed with one easy twist. If you can't, it's set too tight: turn the wheel for less hold (below), or fit a softer spring.
- **Check that the throttle still snaps shut** with the lever OFF, from full open, at every steering angle. Nothing may rub or pull on the magnet's lead.
- **Check the brake lever.** Pull the front brake lever fully. It must not touch the button, the ring or the hood.
- **Use it only on open, empty roads**, with both hands on the bars. It is a rest for your wrist, not a reason to let go. Never ride hands-off.
- **The one fault that can keep it ON** is a switch stuck closed: its contacts welded, or its button jammed pressed. That control alone then no longer releases it; the others still do, and you can always roll the throttle closed by hand. The pre-ride test catches it (see [`WIRING.md`](WIRING.md)).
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
| `brake_clear_y` | Pull the front brake lever fully, and measure how close the lever comes to the bar centre near the housing. The button needs about 33 mm, plus 3 mm clearance (the CAD checks it against a drawn lever) |
| `lug_a` | Where the lug sits round the grip (90 = straight on top, the button facing forward) |
| `lever_side` | −1 = button in front, magnet behind it on top (default); 1 = mirrored, with the button behind for your thumb |
| `throttle_torque` | How hard your throttle pulls back (below) |
| `spring_k` | Your force spring's rate (below) |

**Throttle return torque:** engine off, wind a string twice round the grip, hook a luggage scale to it and pull the throttle open to a cruising position (about a quarter). Read the scale while you let it back slowly. Torque in N·m = kg × 9.81 × grip radius in metres (34 mm grip: 1 kg ≈ 0.17 N·m). The CAD checks that the hold is at least 1.2× this.

**Spring rate:** stand the spring on a kitchen scale and press it down 2 mm with a flat piece. Rate in N/mm = grams ÷ 1000 × 9.81 ÷ 2.

## Parts

| Part | File | Material |
|---|---|---|
| Ring, top half, with the lug and magnet holder | `ring_top.stl` | PETG or ASA |
| Ring, bottom half | `ring_bottom.stl` | PETG or ASA |
| Adjuster wheel (toothed) | `adjuster.stl` | PETG or ASA |
| End bush (hex hole for the pad's screw) | `end_bush.stl` | PETG or ASA |
| Follower | `follower.stl` | PETG or ASA |
| Lever with paddle and nose | `cam_lever.stl` | PETG or ASA |
| Push button, and its cap | `button.stl`, `button_cap.stl` | PETG or ASA |
| Hood (over the magnet and the paddle) | `hood.stl` | PETG or ASA |
| Pad | `pad.stl` | TPU 95A (or cut a Ø5 mm disc from 2 mm rubber sheet) |
| Gap gauge (fitting tool) | `gap_gauge.stl` | anything |
| Force spring, Ø8 × 1.1 × 8.5 mm (about 15 N/mm); return spring, Ø7.8 × 0.35 × 5 mm (light; it goes over the nut) | bought | steel |
| M3 × 10 hex-head screw (DIN 933, fully threaded) and an M3 nyloc nut (DIN 985): the pad's screw and the wheel's nut | bought | steel |
| 12 V holding magnet P20/15, and a 20 × 20 × 3 mm mild-steel plate with its corners cut off (5.5 mm at 45°) | bought | |
| 3 × 12 mm steel dowel pin; 2 × M3 × 16 screws + nyloc nuts; 1 × M3 × 8 screw (for the magnet); 2 × M2 × 5 screws + 2 M2 heat-set inserts (for the hood) | bought | steel |
| The switch chain: fuse, 3 micro-switches, optional OFF button, READY LED, Kapton tape for the magnet's face | see [`WIRING.md`](WIRING.md) | |

**Printing:**
- The STLs are already in print orientation. The lever needs a little support under its cam plate, the ring top under the outside of the button's sleeve, and the hood may want support under its roof. The sleeve's bore has a flat-topped point on its upper side so it prints without support inside.
- Ring halves: standing on their housing end (the magnet's pocket faces up), at 100 % infill or 5+ walls.
- Adjuster wheel: on its flat face, nut pocket up. Follower and end bush: flat.
- Lever: on the lower edge of its paddle, with the pin hole upright.
- Button: on its head. Cap: on its socket end. Hood: on its open side.

## Build

1. **Make the pad's screw:** press the M3 nyloc nut into the wheel's hex pocket, nylon end first. Screw the M3 × 10 hex-head screw into it from the pocket side until there is **4.4 mm** between the underside of the screw's head and the wheel. Glue the pad onto the screw's head (CA glue for rubber; for TPU, rough it with sandpaper first).
   **Cut the steel plate's four corners off** (5.5 mm at 45°, so it matches the pocket) and glue it into the paddle's pocket with epoxy, flush and flat.
2. **Fit the magnet** into its holder on the ring top, face first, and screw it in from behind (from the ring's housing end) with the M3 × 8 screw. Its face should stand about 0.3 mm proud of the holder.
3. **Load the stack** into the bore from the housing end, in this order:
   - the follower;
   - the force spring;
   - the wheel with its screw, wheel first (the pad toward you);
   - the return spring, over the nut and the screw's head;
   - then press the end bush into the bore's mouth, its hex hole over the screw's head, flush with the lug's face, with a drop of CA (keep the glue off the hex hole).

   The bush only holds the light return spring, and stops the screw turning; the pad's force goes through the cam and the pin.
4. **Fit the button:** push the button, stem first, into its guide from the inside (from the lever's slot), so the stem comes out through the hole in the front wall into the round sleeve. Slide the cap into the sleeve, onto the stem, and glue it with CA (keep the glue off the sleeve). It must slide freely.
5. **Fit the lever:** slide its cam in through the channel at the side of the lug, into the slot against the follower, with its nose in front of the button's head. Push the 3 mm pin down through the top of the lug, the lever, and into the blind hole below. A drop of CA at the top stops it walking out.
6. **Check the lever:** pressing the button should swing it freely onto the magnet. With no power, press the button and let go: the lever springs back, and it pushes the button out.
7. **Fit the hood:** press the two M2 heat-set inserts into the holes in the lug's top with a soldering iron, then screw the hood on over the magnet and the paddle with two M2 × 5 screws. It covers the pin's top too. Check that the button still swings the lever fully onto the magnet with the hood on.
8. **Fit the ring:**
   - Put the gap gauge round the grip, flat against the switch housing.
   - Close the two ring halves round the grip, pushed up against the gauge, with the lug on top (throttle closed).
   - Tighten both M3 screws evenly until the ring can't turn on the grip.
   - Take the gauge out.
9. **Wire it** ([`WIRING.md`](WIRING.md)) and do the bring-up and the pre-ride test.
10. **Set the hold** with the cruise control OFF:
    - Put a small flat screwdriver on the wheel's teeth through the window in the lug's top.
    - With the lug on top: push the top of the wheel **back, toward you, for more hold**, and **forward for less**.
    - One full turn (18 teeth) moves the pad 0.5 mm and changes the hold by about 0.09 N·m.
    - Keep the pad 0.5–1.5 mm clear of the housing at OFF (a strip of card should pass), so it can't drag.
    - Then do the override check in [Safety](#safety). If the wheel's range isn't enough, refit the ring with `lug_gap` between 2.0 and 2.8 mm, or change the spring.

## Known issues and next steps

- **Where your hand goes:** the clamp reaches about 28 mm along the grip from the housing. The hood sits on top, behind the lug, where the web between your thumb and index finger may rest on it. Your hand will sit a little further out than usual. Try `lug_a` and `lever_side` on a printed test ring before printing the final parts.
- **The lever and button are loose at OFF** (the cam stands 0.2 mm off the follower there), so they may rattle.
- **The magnet draws current whenever the ignition is on**, about 0.1–0.25 A (est.), even at OFF. That's small next to a headlight.
- **The pad rubs the housing:** it may polish the housing's paint or texture over time where it sweeps.
- **Friction values** (`mu` = 0.5 for the pad, `mu_cam` = 0.3 for the cam) are estimates. Measure the real hold and set it with the wheel.
- **The wheel's window is on top**, so rain can get into the bore. It drains out round the screw's head at the housing end. Check that the screw and nut don't rust (use zinc-plated or stainless ones).

## Files

- `cruise_control.scad`: the CAD. `PART=` selects a part; `PART="none"` runs only the asserts.
- `WIRING.md`: the switch chain, why every fault switches it off, fitting the switches, bring-up and the pre-ride test.
- `tools/check.sh`: the interference checks; `tools/stl_check.py`, `tools/stl_volume.py`: mesh checks.
- `images/make_images.py`: renders the pictures. `video/make_video.py`: renders `video/cruise_demo.mp4`.
- `CAD_QA.md`: what was checked, and the log of every change.
