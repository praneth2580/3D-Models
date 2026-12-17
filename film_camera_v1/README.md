# Half-Frame Film Camera

A fully mechanical 35 mm camera you can print: no battery and no electronics. It takes any old **M42 screw-mount SLR lens** (Helios, Pentax Takumar, Zenit and many more) and ordinary **135 film** cassettes. It shoots **half frames, 18 × 24 mm, upright**, so a 36-exposure roll gives about 72 pictures.

The shutter is a printed focal-plane shutter with two blades. Its speeds are **1/250, 1/125, 1/60 and B** (nominal: calibrate them, see below). You wind with a knob: **winding also cocks the shutter**, and the film stops after every frame. Only the 2 blade springs are bought springs; every other spring is a thin arm printed into its part. The **viewfinder is inside the body**: the top rises at the left end into a housing with a small **optical finder** (2 bought lenses). You look through an **eyepiece with a soft eyecup** in the camera's back, and see the picture's frame for a 35 mm lens, with corner marks for a 58 mm lens. You focus with the lens's own distance scale.

**Update 3 (fewer parts, a modern look):** 21 printed parts (was 24) and no glued joints. The release button and its plunger are one part; the speed slider's tab is part of its carriage (no knob); the pressure pad is part of the back door; the wind knob clicks onto its spool with springy fingers (no screw). The open wire-frame finder became the closed tunnel finder, and the top has a rounded edge, a flush round release button and a slider tab. See "Printed springs and snaps" below for which mechanisms are printed flexures and why the shutter's two pivots stay as pins.

**Update 4 (the finder inside the body):** the finder box on top became a raised left end of the top cover, flush with the camera's back and front, with a real optical finder inside: a concave front lens and a convex eyepiece, an eyecup on the back (TPU), a window frame at the front. The rewind knob sits on top of it. 23 printed parts.

**Status:** designed and modelled (v1). Every part has been checked in CAD: assembly, every shutter state, every speed, light paths. Nothing has been printed or built yet. The shutter speeds come from a nominal blade acceleration and **must be calibrated** on the real camera. The canister's sizes are placeholders: **measure** a real one first.

![The camera](images/fc_front.png)

## How it works (in plain words)

**Light path.** The lens screws into a printed **mount ring**. A thin shim under the ring sets the exact lens-to-film distance (45.46 mm for M42), which is what makes infinity sharp. The light goes through a tunnel to the **gate**, an 18 × 24 mm window. The film lies flat behind the gate, pressed onto it by a **pressure pad** printed on the back door.

**The shutter: two blades, one after the other.** Two flat printed blades run sideways in two thin channels just in front of the film. Each blade is pulled to the right by its own small extension spring.
- **Cocked:** both blades are pulled back to the left and latched. Blade 1 (nearest the film) covers the frame, and blade 2 sits beside it, overlapping it so no light gets past.
- **Release:** the release button tips a small seesaw. Its tooth lifts out of a notch in blade 1's head, and blade 1 runs to the right. Now the frame is open.
- **Trip:** blade 1's head lifts a small "dog" hanging from the **trip lever**. The lever's hook lets go of blade 2, which follows and covers the frame again.
- **Speed:** how far blade 1 has run when it lifts the dog sets the delay. The **speed tab** on top (part of the dog's carriage) slides the dog along the lever (a printed detent clicks it into 4 positions). Near the start gives 1/250, further on 1/125, then 1/60. Both blades start from rest with the same spring, so they move the same way. Every point of the frame is therefore uncovered for the same time: the delay.
- **B:** at B the release has a short stop. It lands on a pad on the dog's carriage and holds the lever up while you press. Let go, and blade 2 runs.

**Cocking: the wind does it.** There is no cocking knob. Under the sprocket sits a small gear (24 teeth) that turns a **crank** gear (12 teeth) twice as fast, so the crank makes one full turn per frame.
- The crank's pin runs in a slot in the **slider** (a "scotch yoke"): as the crank turns, the slider goes 5.6 mm to the left and back again.
- The slider's other end has a pin in a slot in the **cocking lever**, which stands upright in front of the shutter and turns about an M2 screw. Its long arm multiplies the slider's 5.6 mm into the 22.9 mm that blade 1 must go back.
- Its nose pushes blade 1's lug to the left. A finger on blade 1 pushes blade 2 back with it, still overlapping, so no light gets in. Both latches drop into their notches, and the lever goes back out of the way: the crank brings it back, so it needs no return spring.
- When the stop pawl stops the wind, the crank is at a dead centre (the lever fully right). A little play in the stop doesn't move the lever at all.
- Winding gets a little stiffer while it cocks (about the first quarter of each frame).

**Springs.** The 2 blade springs are the only bought springs (a printed spring would creep while the shutter sits cocked, and the speeds would drift). The trip lever, the latch seesaw and the stop pawl each have a thin printed arm (a "leaf", 0.7 mm thick) with a bump that presses on the cover or the bay's front wall. They bend at most about 1 %, which PETG takes for many thousands of shots. If one feels weak, print that part with a thicker leaf (`lf_t`).

**Printed springs and snaps (compliant parts).** Where a part only has to bend a little, the camera uses the plastic's own springiness instead of a separate spring, pin or screw:

| Where | What bends | Replaces |
|---|---|---|
| Trip lever, seesaw, stop pawl | A 0.7 mm leaf with a bump | 3 coil springs |
| Speed carriage | A tongue with a bump that clicks into 4 notches | A detent spring and ball |
| Back door | Its latch tab, hooked round the body's end | A catch |
| Wind knob | 4 fingers round its socket clicking into a groove on the spool | The M2 screw (new in Update 3) |

**Why the shutter's two pivots stay as pins:** the trip lever is lifted by the running blade 1. A printed hinge is a spring as well, and with the room there is, it would need about 2 N to bend, close to the blade's own spring. That would slow blade 1 and change every speed. A screw pivot turns with almost no force. The seesaw swings about 7°, more than a printed hinge of the length that fits there can bend without wearing out.

**The finder.** There is no room for a finder inside the original body: the shutter's mechanism fills its top and the film runs across its middle. So the top cover rises at the camera's left end (as you hold it) into a housing, flush with the back and the front, and the finder is inside it. The rewind knob sits on its top.
- **Optics:** it's a **reversed Galilean finder**, the kind in most compact cameras: a **concave lens** at the front and a **convex lens** (the eyepiece) at the back, 20 mm apart. Distant things look sharp and about half size (magnification `ob_f / ep_f` = 0.56). There's nothing to focus.
- **The frame:** a thin printed **mask** right behind the front lens has a window cut to the picture's frame for a **35 mm** lens, and 4 small corner ticks for a **58 mm** lens (the Helios 44). Its size is worked out from the lenses and from where your eye sits (`eye_r`). Seen through the eyepiece the mask is close to your eye, so its edges look a little soft: that is normal for this kind of finder.
- **Eyepiece and eyecup:** the eyepiece sits in a bore in the back face. A soft TPU **eyecup** pushes into the bore, clicks into a groove, and holds the eyepiece on its ledge; its stepped window frames the eyepiece. Rest your brow on it.
- **Front:** a printed **window frame** with 2 small screws holds the front lens in.
- **Parallax:** like any finder beside the lens, it is a little off at close distances: below about 2 m, aim slightly down and toward the lens. With a **35 mm** lens on, the lens's barrel shows in the view's corner nearest the lens (any finder on this side would see it); the 58 mm view is clear.
![The finder, cut along its axis: eyecup and eyepiece (left), the tunnel, the frame mask and the concave front lens](images/fc_finder_cut.png)

- **The lenses** are bought, and their sizes are settings (`ob_f`, `ob_d`, `ob_t`, `ep_f`, `ep_d`, `ep_te`, `ep_tc`): set them from your lenses and the model moves everything to suit. The checks in the file refuse lenses that don't fit (the eyepiece's focal length must be longer than the front lens's, and their spacing must fit the housing).

![The shutter, step by step](images/fc_shutter.png)

**Film transport.**
- **Where the film goes:** the cassette sits on the left. The film runs across the gate, half round an 8-tooth **sprocket**, and onto the **take-up spool** under the wind knob on the right.
- **One frame per wind:** a frame is 4 perforations (19 mm), half a turn of the sprocket. A **stop pawl** drops into one of the 2 notches on the sprocket's top, so the film stops after each frame.
- **To wind on (and cock):** after a shot, press the release (it also pushes the pawl out), start turning the wind knob, **let go at once**, and wind until it stops. Don't hold the release through the wind: while it's pressed blade 1's latch is lifted, so the shutter wouldn't stay cocked.
- **To rewind:** turn the **rewind knob** (with its crank pin) on the left. The sprocket turns backward, and its notches' ramps push the pawl out by themselves.

**No accidental double exposures:** the shutter cocks only by winding on to a fresh frame.

![Loaded, back open](images/fc_back.png)

## Parts to print

Print everything in **black** PETG (or ASA): it must be opaque.

| Part | Qty | Notes |
|---|---|---|
| `body` | 1 | The main block: film chambers, gate pocket, shutter bay, spring bay, lens boss, hinge, tripod nut pocket |
| `top_cover` | 1 | Deck with the finder's housing at the left end (the lenses' bores, the frame mask, the tunnel), the speed slot and marks, the release button's bore |
| `finder_window` | 1 | Window frame at the front: holds the front lens (2 M2 × 6 countersunk screws) |
| `eyecup` | 1 | **TPU** (flexible): pushes into the eyepiece's bore and holds the eyepiece in; rest your brow on it |
| `bottom_plate` | 1 | Closes the spring bay; holds the tripod nut in; its block fills the cocking drive's well and carries the crank |
| `door` | 1 | Back door with the pressure pad, a light-trap tongue, hinge knuckles, a springy latch and the film guide at the sprocket |
| `mount_ring` | 1 | M42 × 1 female thread + the aperture pin pusher (`pin_push`) |
| `gate_plate` | 1 | The gate (18 × 24) and blade 1's channel; film runs on its back |
| `divider` | 1 | Between the 2 blade channels |
| `blade1`, `blade2` | 1 each | 0.8 mm blades with heads; print flat, as smooth as possible |
| `trip_lever` | 1 | With the hook for blade 2, the detent notches and its printed leaf spring |
| `carriage` | 1 | The speed carriage: slides on the trip lever, with the dog, the B pad and the speed tab that comes up through the cover |
| `seesaw` | 1 | Blade 1's latch, with its printed leaf spring |
| `release` | 1 | The release button and plunger in one: tips the seesaw, stops on the B pad, pushes the stop pawl out |
| `crank` | 1 | 12-tooth gear + disc + pin (module 0.5 gear: see the print notes) |
| `slider` | 1 | The yoke round the crank's pin, with the pin for the lever |
| `cock_lever` | 1 | Upright lever in front of the shutter; its nose cocks blade 1 |
| `sprocket` | 1 | 8 teeth, 2-notch stop cam on top, the 24-tooth cocking gear underneath |
| `stop_pawl` | 1 | Slides in 2 rails in front of the cam; printed leaf spring |
| `takeup_spool` | 1 | With a slit for the film's leader |
| `wind_knob`, `rewind` | 1 each | The wind knob clicks onto the spool; the rewind knob and its fork are one part |

All 23 parts together are 237 cm³ solid (about 300 g). With normal walls and infill, expect about **170–220 g**, roughly **₹1,100–2,300** at a print service (est.). The body is most of it.

**Print notes:**
- **Blades:** print flat, at 0.1–0.12 mm layers, black. Hold each one up to a phone torch: no light may come through. If any does, paint it matte black.
- **Gears** (`sprocket`'s gear and `crank`): module 0.5, so the teeth are small. Ask the service for a resin (SLA) print of the crank, or FDM with a 0.25 mm nozzle; the sprocket can be resin too. Leaves: print the trip lever, seesaw and stop pawl flat as they lie in the model, so each leaf is printed along its length.
- **Mount ring:** print it first, with its thread axis vertical. Screw a lens in (see "Adjust it" below).
- **Inside:** paint every inside surface matte black, or use flocking: the bay, the lens tunnel, the chambers. It stops reflections and leaks.
- **Two-tone (optional):** the pictures show the top cover and the bottom plate in light grey. If you print them in grey or silver PETG, paint their undersides and the finder's tunnel matte black: 2 mm of a light colour may let light through. All black works the same.
- **Top cover:** print it the right way up, standing on its flat underside, so the finder's housing stands up. The lenses' bores are horizontal holes: ask for support inside the 2 big bores, or print with "support on build plate only" off and accept a rough top in them (the lenses only touch their ledges). The mask's corner ticks print as short bridges.
- **Eyecup:** TPU (95A), rim down. **Window frame:** flat, black.
- **Release:** print it lying on its side (the long blocks flat on the bed), with a little support under the button.
- **Wind knob:** print it top down, so its 4 fingers stand up.

## What to buy

| Item | For | Qty | Price (INR) |
|---|---|---|---|
| An M42 lens: Helios 44-2 58 mm f/2 (or any M42 lens) | The lens | 1 | ₹2,500–5,000 used (est.; OLX, camera shops) |
| Small extension springs (assortment) | The 2 blade springs only: about 4 mm OD, 18–22 mm free, stretched to 51 mm | 1 box | ₹200–450 (est.) |
| M2 screw assortment (6–20 mm, self-tapping into plastic) | 3 pivots (M2 × 14 for the trip lever, M2 × 10 for the seesaw, M2 × 20 from the front for the cocking lever), 3 gate clamps, 2 spring anchors, 4 + 4 cover and bottom screws (the 2 under the finder's housing M2 × 8), 2 countersunk M2 × 6 for the finder's window frame | 1 box | ₹200–400 (est.) |
| Finder front lens: double-concave, 25 mm dia, −25 mm focal length (or any concave lens: set `ob_*`) | The finder | 1 | ₹1,300–4,000 (est.; Edmund Optics India, or IndiaMART optics sellers: ask for the focal length) |
| Finder eyepiece: double-convex, 25 mm dia, 45 mm focal length (a Google Cardboard VR lens) | The finder | 1 (they come in pairs) | ₹150–400 a pair (est.; Flipkart, Amazon.in, IndiaMART) |
| M2.5 × 8 countersunk screws + M2.5 heat-set inserts (3.5 OD) | The mount ring | 4 + 4 | ₹150–300 (est.) |
| 1/4"-20 hex nut | Tripod socket | 1 | ₹10–30 (est.) |
| 2 mm steel rod, 60 mm | The door's hinge pin | 1 | ₹30–80 (est.) |
| Black self-adhesive felt sheet | Light seals: under the cover's slots, round the release's stem, the door's groove | 1 sheet | ₹100–250 (est.) |
| Matte black paint or flocking sheet | The insides | 1 | ₹150–400 (est.) |
| 35 mm film (Kodak Gold 200, 36 exp.) | Shooting | 1+ | ₹1,299–2,330 a roll |

**Total without the lens and the film: about ₹3,500–8,500 (est.).** That covers the printing (₹1,100–2,300), the hardware (about ₹950–2,000) and the finder's 2 lenses (about ₹1,450–4,400). The concave lens is the costly one: a cheap source is the finder of a used single-use (disposable) camera, which has a small concave and a small convex lens; measure them and set `ob_*` and `ep_*` (photo labs often give the empty shells away). Buy the screws and nuts on Nagdevi Street, and look on Lamington Road for felt and springs. The website's "What to buy" section has search links for every item.

## Build order

1. **Mount ring and lens.** Print `mount_ring` first and screw your lens in. If it's tight, raise `thread_clr` by 0.05; if it wobbles, lower it.
2. **Paint** the insides matte black.
3. **Cassette.** Lay `gate_plate` in its pocket (film rails toward the back), put `blade1` in its channel and `divider` on its pins, then put `blade2` in its channel. Clamp it all with 3 M2 screws from the back: their heads hold the plate's ears. Glue a thin felt buffer at each channel's right end.
4. **Blade springs.** Hook each spring between its blade's lug and an anchor screw in the bottom bay (2 holes each: the second gives more tension).
5. **Top bay.**
   - **Seesaw:** M2 × 10 pivot.
   - **Trip lever:** M2 × 14 pivot, with the **carriage** slid on before (its tab up).
   - **Release:** in its place on the seesaw's right end, its button up.
   - **Stop pawl:** between its 2 rails, its leaf's bump against the bay's front wall.
   - The trip lever's and the seesaw's leaves press on the cover's underside once the cover is on.
6. **Film transport.** Put in the sprocket (its shaft in the body's bearings) and the take-up spool. Lower the cover so the release button and the speed tab come up through their bore and slot, and screw it on with 4 M2 screws.
7. **Cocking drive (from below).** Push the cocking lever up the well in front of the shutter and screw its M2 × 20 pivot in from the camera's front. Slide the slider in so its pin enters the lever's slot. Turn the take-up spool's shaft until the stop pawl stops it, then push the crank up into the slider's slot with its pin on the cassette's side of its axle (the slider then sits fully toward the cassette): that is its rest position. Wind once by hand and check that the lever pushes the blades fully back and returns.
8. **Knobs.** Press the wind knob down onto the take-up spool's shaft, turning it until its key bar drops into the shaft's slot, then push until its fingers click into the groove. Push the rewind's shaft down through the finder's housing. (The release button and the speed tab came up through the cover when it went on.)
9. **Finder.** Paint the finder's tunnel and the mask matte black. Drop the front lens into its bore from the front (it rests on the mask) and screw the window frame over it with 2 countersunk M2 × 6. From the back, drop the eyepiece into its bore and push the eyecup in until its bead clicks into the groove: it holds the eyepiece on its ledge. Look through it at something far away: it should be sharp. If it isn't, your lenses' focal lengths differ from the settings; measure them (focus the sun or a window on paper for the convex one) and reprint the cover with the right `ob_f` and `ep_f`.
10. **Bottom.** Drop the 1/4"-20 nut into its pocket and screw the bottom plate on: its block closes the well and holds the crank.
11. **Door.** Hang the door on the 2 mm rod. Its pressure pad is printed on it: if the film drags when you wind, sand the pad's face lightly.
12. **Light seals.** Stick black felt with a slit under the speed slot, and a felt ring (a 9.5 mm hole) under the release's bore. The release's blocks press on it at rest.

**Test without film:**
- Wind (it cocks), fire at each speed, and watch the gate from the back with the door open.
- At B, hold the release: the frame stays open until you let go.

## Adjust it (calibration)

**Infinity focus** (`mount_shim`):
1. Tape tracing paper or matte tape across the film rails.
2. Set the lens to infinity and fully open, set B, and hold the release.
3. Look at something far away on the paper, with a loupe.
4. If it's sharp only at less than infinity, the lens is too far out: lower `mount_shim`. If it's sharp "beyond" infinity, raise it.
5. Print a new ring, or sand it, or add a paper shim.

**Shutter speeds** (`a_nom`):
- **The setting:** the dog positions are worked out for a nominal blade acceleration of 125 m/s² (`a_nom`, PROVISIONAL). The real value depends on your springs and on friction.
- **How to measure:** film the open back with a phone in slow motion (240 fps = 4.2 ms a frame), a bright light behind the lens. Or use a phototransistor and an Arduino timing the pulse. Measure 1/60 first.
- **Fixing it:** if every speed is too slow, use the second anchor holes (more tension) or set the measured acceleration as `a_nom` and print a new `trip_lever` and `top_cover` (the dog positions and the speed marks move). For reference: the time `t` for blade 1 to run `d` mm is `t = sqrt(2 d / a)`.

**Aperture** (`pin_push`, `pin_depth`):
- **Auto lenses:** most M42 lenses have an "auto" pin that closes the aperture only when pressed. The mount ring's pusher holds it pressed (`pin_push = true`; `pin_depth` 7.0 behind the flange is PROVISIONAL: lens pins stick out about 7.8–8.6 mm).
- **A/M switch:** if your lens has one, set it to M. Then the pin doesn't matter, and a plain bore (`pin_push = false`) is fine.

**Canister** (`cart_*`, `fork_*`, MEASURE): measure a real cassette (shell diameter and length, the spool end, the lip) before printing the body, the rewind and the door.

## Using it

1. **Load:**
   - Open the door. Pull the rewind knob up, drop the cassette in on the left, and push the knob down so its fork grips the spool.
   - Pull the film's leader across the gate, over the sprocket (its teeth in the perforations), and into the take-up's slit.
   - Wind until the film is tight and the pawl stops it. Close the door.
2. **Blank frames:** fire and wind 3 times to pass the fogged leader.
3. **Each picture:**
   - Set the speed and the lens's aperture and distance.
   - Rest your brow on the eyecup and compose (58 mm lens: inside the 4 corner marks; 35 mm: the whole window), then press the release.
   - Press the release again, start winding, let go at once, and wind until it stops: that also cocks the shutter for the next picture.
4. **At the end of the roll:** turn the rewind knob (use its crank pin) until the film comes off the sprocket, then a few more turns. Open the door and take the cassette out.

## Known issues and next steps

- **The cover's slots open into the shutter bay**, which joins the film's chamber at the sprocket. The felt seals under the slots are **not optional**. Test for light leaks with a roll you don't mind losing.
- **The finder with a 35 mm lens:** a lens's barrel is wide, so with a 35 mm lens on, it shows in the view's lower corner nearest the lens. Any finder beside the lens would see it; the 58 mm view is clear of a Helios-size lens (checked in CAD).
- **The finder's lenses are placeholders until measured:** the frames are worked out from their focal lengths. Measure yours and set `ob_*` / `ep_*` before printing the top cover. The frame's size also changes a little with how far your eye is from the eyepiece (`eye_r`, 18 mm): about 4 % for every 2 mm.
- **No frame counter yet.** Count the winds, or mark the wind knob (one frame = half a turn of the sprocket; the take-up turns less as it fills).
- **Printed blades:** a smooth, flat print matters. If a blade drags, sand its faces lightly and use a little dry graphite. Aluminium or carbon-fibre blades (cut to the same outline) would be a later upgrade.
- **Size:** 145.6 × 67 × 32.5 mm (was 151.8 × 68). The cassette, the gate and the shutter's run, the sprocket and the take-up still sit side by side; a much smaller body needs a different kind of shutter.
- **Holding the release through the wind** leaves the shutter uncocked (see "To wind on"). An interlock could come later.
- **Gears:** module 0.5 is at the limit of FDM printing; resin is safer.

## Files

- `film_camera.scad`: the whole camera (OpenSCAD 2021.01). Set `PART` to export a part (`PART="none"` only checks the asserts). Views: `assembled`, `view_mech`, `view_top`, `view_back`, `view_finder` (cut along the finder), `camera_assembled`.
  - Checks: `chk_*` parts, listed in `CAD_QA.md`.
  - The frame: x right as you hold it, y up, z toward the subject. Outputs are mirrored in x at the end (see the file's header).
- `parts/`: binary STLs of every part.
- `images/`: renders.
- `video/`: `film_demo.mp4` (37 s: the finder, loading, winding, the shutter in slow motion, the speed tab, taken apart), made from the CAD by `make_film_video.py` (see `video/README.md`).
- `CAD_QA.md`: what was checked, and how.

License: CC BY-NC-SA 4.0 (the repository's `LICENSE.md`).
