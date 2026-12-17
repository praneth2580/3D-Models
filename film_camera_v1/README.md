# Half-Frame Film Camera

A fully mechanical 35 mm camera you can print: no battery and no electronics. It takes any old **M42 screw-mount SLR lens** (Helios, Pentax Takumar, Zenit and many more) and ordinary **135 film** cassettes. It shoots **half frames, 18 × 24 mm, upright**, so a 36-exposure roll gives about 72 pictures.

The shutter is a printed focal-plane shutter with two blades. Its speeds are **1/250, 1/125, 1/60 and B** (nominal: calibrate them, see below). You wind with a knob, and the film stops after every frame. A frame finder on top has frames for a 58 mm and a 35 mm lens. You focus with the lens's own distance scale.

**Status:** designed and modelled (v1). Every part has been checked in CAD: assembly, every shutter state, every speed, light paths. Nothing has been printed or built yet. The shutter speeds come from a nominal blade acceleration and **must be calibrated** on the real camera. The canister's sizes are placeholders: **measure** a real one first.

![The camera](images/fc_front.png)

## How it works (in plain words)

**Light path.** The lens screws into a printed **mount ring**. A thin shim under the ring sets the exact lens-to-film distance (45.46 mm for M42), which is what makes infinity sharp. The light goes through a tunnel to the **gate**, an 18 × 24 mm window. The film lies flat behind the gate, pressed onto its rails by a **pressure plate** on the back door.

**The shutter: two blades, one after the other.** Two flat printed blades run sideways in two thin channels just in front of the film. Each blade is pulled to the right by its own small extension spring.
- **Cocked:** both blades are pulled back to the left and latched. Blade 1 (nearest the film) covers the frame, and blade 2 sits beside it, overlapping it so no light gets past.
- **Release:** the release button tips a small seesaw. Its tooth lifts out of a notch in blade 1's head, and blade 1 runs to the right. Now the frame is open.
- **Trip:** blade 1's head lifts a small "dog" hanging from the **trip lever**. The lever's hook lets go of blade 2, which follows and covers the frame again.
- **Speed:** how far blade 1 has run when it lifts the dog sets the delay. The **speed knob** slides the dog along the lever (a printed detent clicks it into 4 positions). Near the start gives 1/250, further on 1/125, then 1/60. Both blades start from rest with the same spring, so they move the same way. Every point of the frame is therefore uncovered for the same time: the delay.
- **B:** at B the release has a short stop. It lands on a pad on the dog's carriage and holds the lever up while you press. Let go, and blade 2 runs.

**Cocking.** The slider on top (the **"< COCK"** knob) pushes blade 1 back to the left. A finger on blade 1 pushes blade 2 back with it, still overlapping, so no light gets in while you cock. Both latches drop into their notches, and a spring returns the slider.

![The shutter, step by step](images/fc_shutter.png)

**Film transport.**
- **Where the film goes:** the cassette sits on the left. The film runs across the gate, half round an 8-tooth **sprocket**, and onto the **take-up spool** under the wind knob on the right.
- **One frame per wind:** a frame is 4 perforations (19 mm), half a turn of the sprocket. A **stop pawl** drops into one of the 2 notches on the sprocket's top, so the film stops after each frame.
- **To wind on:** after a shot, keep the release pressed (it also pushes the pawl out), start turning the wind knob, let go, and wind until it stops.
- **To rewind:** turn the **rewind knob** (with its crank pin) on the left. The sprocket turns backward, and its notches' ramps push the pawl out by themselves.

**Nothing stops you cocking and firing twice on the same frame.** That gives double exposures on purpose: just remember to wind after each shot.

![Loaded, back open](images/fc_back.png)

## Parts to print

Print everything in **black** PETG (or ASA): it must be opaque.

| Part | Qty | Notes |
|---|---|---|
| `body` | 1 | The main block: film chambers, gate pocket, shutter bay, spring bay, lens boss, hinge, tripod nut pocket |
| `top_cover` | 1 | Deck with the frame finder, the slots for speed and cocking, the release's collar |
| `bottom_plate` | 1 | Closes the spring bay; holds the tripod nut in |
| `door` | 1 | Back door with a light-trap tongue, hinge knuckles, a springy latch and the film guide at the sprocket |
| `pressure_plate` | 1 | Glued onto the door's 2 pins |
| `mount_ring` | 1 | M42 × 1 female thread + the aperture pin pusher (`pin_push`) |
| `gate_plate` | 1 | The gate (18 × 24) and blade 1's channel; film runs on its back |
| `divider` | 1 | Between the 2 blade channels |
| `blade1`, `blade2` | 1 each | 0.8 mm blades with heads; print flat, as smooth as possible |
| `trip_lever` | 1 | With the hook for blade 2 and the detent notches |
| `carriage` | 1 | The speed carriage: slides on the trip lever, with the dog and the B pad |
| `seesaw` | 1 | Blade 1's latch |
| `plunger` | 1 | The release: tips the seesaw, stops on the B pad, pushes the stop pawl out |
| `cock_slider` | 1 | The cocking pusher with its stem, guide pin and spring hook |
| `sprocket` | 1 | 8 teeth, 2-notch stop cam on top |
| `stop_pawl` | 1 | Slides in 2 rails in front of the cam |
| `takeup_spool` | 1 | With a slit for the film's leader |
| `wind_knob`, `rewind` | 1 each | The rewind knob and its fork are one part |
| `speed_knob`, `cock_knob`, `release_button` | 1 each | Glued onto their stems |

All parts together are 218 cm³ solid (277 g). With normal walls and infill, expect about **150–200 g**, roughly **₹900–2,000** at a print service (est.). The body is most of it.

**Print notes:**
- **Blades:** print flat, at 0.1–0.12 mm layers, black. Hold each one up to a phone torch: no light may come through. If any does, paint it matte black.
- **Mount ring:** print it first, with its thread axis vertical. Screw a lens in (see "Adjust it" below).
- **Inside:** paint every inside surface matte black, or use flocking: the bay, the tunnel, the chambers. It stops reflections and leaks.

## What to buy

| Item | For | Qty | Price (INR) |
|---|---|---|---|
| An M42 lens: Helios 44-2 58 mm f/2 (or any M42 lens) | The lens | 1 | ₹2,500–5,000 used (est.; OLX, camera shops) |
| Spring assortment: small extension and compression springs | 2 blade springs (about 4 mm OD, 18–22 mm free, stretched to 51 mm), the cocking slider's return (about 3 mm OD, about 20 mm free), 2 lever springs (about 4 mm OD, about 7 mm), the stop pawl's (about 2 mm OD, about 9 mm) | 1 box | ₹300–600 (est.) |
| M2 screw assortment (6–14 mm, self-tapping into plastic) | 2 pivots (M2 × 14 for the trip lever, M2 × 10 for the seesaw), 3 gate clamps, 2 spring anchors, 4 + 4 cover and bottom screws, the wind knob (M2 × 10) | 1 box | ₹200–400 (est.) |
| M2.5 × 8 countersunk screws + M2.5 heat-set inserts (3.5 OD) | The mount ring | 4 + 4 | ₹150–300 (est.) |
| 1/4"-20 hex nut | Tripod socket | 1 | ₹10–30 (est.) |
| 2 mm steel rod, 60 mm | The door's hinge pin | 1 | ₹30–80 (est.) |
| Black self-adhesive felt sheet | Light seals: under the cover's slots, round the release's stem, the door's groove | 1 sheet | ₹100–250 (est.) |
| Matte black paint or flocking sheet | The insides | 1 | ₹150–400 (est.) |
| 35 mm film (Kodak Gold 200, 36 exp.) | Shooting | 1+ | ₹1,299–2,330 a roll |

**Total without the lens and the film: about ₹2,000–4,000 (est.).** That covers the printing (₹900–2,000) and the hardware (about ₹950–2,000). Buy the screws and nuts on Nagdevi Street, and look on Lamington Road for felt and springs. The website's "What to buy" section has search links for every item.

## Build order

1. **Mount ring and lens.** Print `mount_ring` first and screw your lens in. If it's tight, raise `thread_clr` by 0.05; if it wobbles, lower it.
2. **Paint** the insides matte black.
3. **Cassette.** Lay `gate_plate` in its pocket (film rails toward the back), put `blade1` in its channel and `divider` on its pins, then put `blade2` in its channel. Clamp it all with 3 M2 screws from the back: their heads hold the plate's ears. Glue a thin felt buffer at each channel's right end.
4. **Blade springs.** Hook each spring between its blade's lug and an anchor screw in the bottom bay (2 holes each: the second gives more tension).
5. **Top bay.**
   - **Seesaw:** M2 × 10 pivot.
   - **Trip lever:** M2 × 14 pivot, with the **carriage** slid on before.
   - **Plunger:** in its place, with its stem up through the cover.
   - **Stop pawl:** between its 2 rails, with its small spring in front of it.
   - **Cocking slider:** under the cover, with its return spring from its hook to the cover's anchor.
   - **Lever springs:** the trip lever's and the seesaw's sit in the 2 pockets under the cover.
6. **Film transport.** Put in the sprocket (its shaft in the body's bearings) and the take-up spool. Screw the cover on with 4 M2 screws.
7. **Knobs.** Glue the speed, cock and release knobs onto their stems. Screw the wind knob to the take-up shaft (M2 × 10). Push the rewind's shaft down through the cover.
8. **Bottom.** Drop the 1/4"-20 nut into its pocket and screw the bottom plate on.
9. **Door.** Hang the door on the 2 mm rod and glue the pressure plate to its pins.
10. **Light seals.** Stick black felt with a slit under each slot in the cover, and a felt washer round the release's stem.

**Test without film:**
- Cock, fire at each speed, and watch the gate from the back with the door open.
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
   - Push "< COCK" all the way, compose in the finder (58 mm lens: the inner frame; 35 mm: the outer edge), and press the release.
   - Keep it pressed, start winding, then let go and wind until it stops.
4. **At the end of the roll:** turn the rewind knob (use its crank pin) until the film comes off the sprocket, then a few more turns. Open the door and take the cassette out.

## Known issues and next steps

- **The cover's slots open into the shutter bay**, which joins the film's chamber at the sprocket. The felt seals under the slots are **not optional**. Test for light leaks with a roll you don't mind losing.
- **No frame counter yet.** Count the winds, or mark the wind knob (one frame = half a turn of the sprocket; the take-up turns less as it fills).
- **Printed blades:** a smooth, flat print matters. If a blade drags, sand its faces lightly and use a little dry graphite. Aluminium or carbon-fibre blades (cut to the same outline) would be a later upgrade.
- **Wide body** (152 mm): the cassette, the gate and the shutter's run, the sprocket and the take-up all sit side by side. A slimmer v2 could put the springs behind the take-up.

## Files

- `film_camera.scad`: the whole camera (OpenSCAD 2021.01). Set `PART` to export a part (`PART="none"` only checks the asserts). Views: `assembled`, `view_mech`, `view_top`, `view_back`, `camera_assembled`.
  - Checks: `chk_*` parts, listed in `CAD_QA.md`.
  - The frame: x right as you hold it, y up, z toward the subject. Outputs are mirrored in x at the end (see the file's header).
- `parts/`: binary STLs of every part.
- `images/`: renders.
- `CAD_QA.md`: what was checked, and how.

License: CC BY-NC-SA 4.0 (the repository's `LICENSE.md`).
