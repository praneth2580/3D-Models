# CAD QA log: Half-Frame Film Camera

Each design change gets an "Update N" entry: what changed and how it was checked.

**How to check:**
- **Asserts:** `openscad -o /tmp/x.csg -D 'PART="none"' film_camera.scad` gives no WARNING or ERROR.
- **Export:** export every changed part and mesh-check it: watertight, consistent winding, one body.
- **Interference:** each `chk_*` part is an `intersection()`:
  - **EMPTY:** the top-level object is empty, so the parts don't overlap.
  - **TOUCH:** a zero-volume result, so the parts only touch.
  - **MUST COLLIDE:** a real volume, the deliberate overlap of a latch, a stop or a detent.

## Update 1 (2026-12-17): first design

Owner's choices:
- **Film:** 35 mm (135).
- **Optics:** an old SLR lens mount, M42 screw.
- **Shutter:** fully mechanical.
- **Frame:** half frame, 18 × 24.

**What was built:**
- **Shutter:** a two-blade focal-plane shutter with a delayed trip. A speed carriage with a dog on the trip lever sets the delay: 1/250, 1/125, 1/60 (nominal, `a_nom` 125 m/s²) and B (the release's stop on the carriage's pad holds the lever).
- **Cocking:** a slider whose pusher takes blade 1 back, and blade 1's finger takes blade 2.
- **Film transport:** an 8-tooth sprocket with a 2-notch stop cam and a stop pawl. The release frees the pawl, and rewinding cams it out.
- **The rest:** a take-up spool, a rewind fork, the M42 mount ring with a shim and an aperture-pin pusher, a frame finder, a hinged back door with a light-trap tongue, and the tripod nut in the body.

Derived: blade stroke 22.5. Dog x [12.40, 15.45, 29.02, 32.9]; trip travel [1.0, 4.0, 17.36, 21.18] mm; nominal times [4, 8, 16.7] ms. Body 151.8 × 68 × 32.5 mm (+ the lens boss to 45.46 from the film).

**Found and fixed while checking:**
- **Handedness:** the frame (x right seen from behind, y up, z forward) is left-handed. Everything is now mirrored in x at the end (`OUT()`), and the M42 thread is drawn left-handed so it comes out right-handed.
- **Extrusion:** the body, cover and bottom plate were extruded mirrored front to back. They now use `xz_extrude()`.
- **Stop cam:** its notches' square faces and ramps were the wrong way round for the winding direction.
- **Trip model:**
  - Blade 2 is free once the hook has risen `t_eng`. `t_clr` is now only the margin (`d_clr`), checked with an assert: the hook is clear before blade 1 stops, at every timed speed.
  - The dog's lift uses the lever's effective arm `e_c`: tilting also slides the dog along its 45° chamfer.
- **Gate plate's clamp bosses:** they filled the plate's ear pockets. They now start at the plate's front face, so the ears are clamped between the bosses and the screw heads, with a foot on the bay's back wall.
- **Sprocket's bearing plate:** the stop pawl's post passed through it, and the pressed seesaw dipped into it. Fixed with a slot and a notch.
- **Canister:** its lip ran into the gate plate. The chamber moved 1.9 mm left, and the lip now sits at the film plane.
- **Top cover:**
  - Its rails hit the speed carriage riding up on blade 1, and the plunger's sleeve hit the plunger. Both are gone.
  - The cocking slider is now guided by its stem and a second pin in the same slot. The slot's ends are its stops (`ck_max` = S + ot + 0.3).
  - Its return spring now runs from a hook at the slider's left end to an anchor by the trip pivot: 22 mm at rest, 46 mm cocked.
- **Speed detent:** the knob's detent pin in the cover would have dragged on the trip lever while it swings. The detent is now a springy tongue in the carriage's front wall, with a bump that clicks into 4 notches in the bar. The knob just rises with the lever, and the speed slot runs 1.3 mm past B for the stem's lean.
- **Release:** a collar on top of the cover guides the stem and stops the button at the full stroke.
- **Tripod:** the tripod boss on the bottom plate went into the body. The 1/4"-20 nut now sits in a pocket in the body (at z 17.5, in front of the spring bay), held in by the plate.
- **Door:** it needed notches for the body's hinge knuckles, and the sprocket guide needed grooves for the teeth and flanges.
- **Stop pawl:** it got 2 guide rails, hanging from the bearing plate.
- **Pinched edges:**
  - The wind knob's knurl now uses a 7.5° offset and 60 facets.
  - The mount ring's cone lead-in became a 0.5 mm counterbore: a cone on the helix always left pinched edges.

**Checks (all as expected):**

| Check | Result |
|---|---|
| chk_light_cocked, _ot, _cocking (s 11), _end, _bounce (blade 2 2.5 mm back) | EMPTY: the frame is covered |
| chk_light_open (blade 1 open, blade 2 not yet) | zero-volume: the frame fully open |
| chk_hold1, chk_hold2 | MUST COLLIDE: both blades held when cocked |
| chk_rest (cocked, all 4 speeds) | TOUCH |
| chk_release (blade 1 runs out under the lifted tooth), chk_release_B | EMPTY |
| chk_trip_before (4 speeds, 0.05 before the trip) | MUST COLLIDE (4 bodies) |
| chk_trip_after (4 speeds × 5 positions of blade 2, at `d_clr`) | EMPTY |
| chk_dog_cocked, chk_dog_end | EMPTY |
| chk_dog_ride | TOUCH: the dog rides on blade 1's top |
| chk_run (blade 2 runs under everything, every speed) | TOUCH |
| chk_B_stop | TOUCH; chk_B_clear (timed speeds, full stroke) EMPTY |
| chk_press (4 strokes) | TOUCH |
| chk_pawl_free (pressed at B's stroke) | EMPTY |
| chk_pawl_stop | EMPTY |
| chk_pawl_hold (winding on), chk_pawl_ramp (rewinding meets the ramp) | MUST COLLIDE |
| chk_pawl_guide | EMPTY |
| chk_cock (4 positions vs the bay's parts) | EMPTY |
| chk_cock_push, chk_cock_b2 | TOUCH |
| chk_cock_spring (the coils, at rest and cocked) | EMPTY |
| chk_cock_stop | TOUCH |
| chk_release_stop (0.05 past the stroke) | MUST COLLIDE |
| chk_carriage_bar (4 settings) | EMPTY |
| chk_detent (between settings) | MUST COLLIDE |
| chk_channels | EMPTY |
| chk_body_cocked, _end, _cock, _press, _parts | EMPTY |
| chk_body_cassette | TOUCH |
| chk_cover_mech, chk_cover_body | TOUCH |
| chk_cover_knobs, chk_rewind | EMPTY |
| chk_door, chk_bottom | TOUCH |

**Mesh check:** all 23 printed parts are watertight single bodies with no bad edges. `camera_assembled` (view only) has 16 bodies.

**Not modelled or checked yet:**
- the light seals (felt);
- the springs' real forces;
- the shutter's speeds (calibrate);
- the canister's real sizes (MEASURE).

## Update 2 (2026-12-17): smaller, winding cocks it, printed springs

Owner: "could you make it smaller and there are too many springs could you reduce that too??", then chose **"Winding cocks it"**.

**What changed:**
- **Cocking by the wind.** The cocking slider, its knob, its slot and its return spring are gone.
  - A 24-tooth gear (module 0.5; 0.6 hit the door's light trap) under the sprocket drives a 12-tooth crank gear: the crank makes one turn per frame.
  - The crank's pin (r 2.8) runs in the **slider**'s yoke: a scotch yoke, 5.6 mm stroke. The slider's pin runs in a radial slot in the upright **cocking lever** (M2 × 20 pivot from the front). The lever's arms (31.9 / 7.3 mm) multiply that to the 22.9 mm blade 1 must go back; its beak-shaped nose pushes blade 1's lug.
  - At the wind's stop the crank is at a dead centre, so play in the stop pawl doesn't move the lever. The crank brings the lever back, so it needs no spring.
  - The drive goes in from below through a well in front of the shutter. The bottom plate's block closes the well, holds the crank's stub and carries a rail under the slider.
- **Printed springs.** The trip lever, the seesaw and the stop pawl each have a 0.7 mm printed leaf with a bump (`leaf_y`). Preload 0.8 mm (seesaw 0.6), strain ≤ 1 % (assert). The 3 small coil springs and their pockets in the cover are gone. **Only the 2 blade springs remain.**
- **Smaller:** 145.6 × 67 × 32.5 mm (was 151.8 × 68).
  - The blade's overlap went to 1.3 and its run margin to 1.5, so the stroke `S` is 21.4.
  - Other changes: take-up `tu_r` 12.0, wall 1.8, a lower deck (`y_dk` 31), the canister moved in.
  - The blade's notch is now placed from its end (`n_end`): with the narrower blade the notch cut into the head's chamfer and split the blade into 2 bodies.
- **Trip lever fix (an old latent bug).** At B the lever rose 7.2°, and the bar's far end went about 9 mm up into the top cover.
  - The dog's dip now varies with the speed (`dip_at`).
  - The bar under the carriage is sloped (`bar_k`), and the carriage's bore is sheared to match, so the carriage stays level.
  - The lever now turns at most about 2.6°.
  - The B pad sits below the bar's level, and the plunger's front block lands on it. The plunger's wedge joins its body through a thin web, so the plunger is one body.
  - `pl_stroke` is now 2.2.

**Checks (all as expected):**

| Check | Result |
|---|---|
| chk_light_cocked, _ot, _cocking, _end, _bounce | EMPTY: the frame is covered |
| chk_light_open | zero-volume: the frame fully open |
| chk_hold1, chk_hold2 | MUST COLLIDE |
| chk_rest, chk_release, chk_trip_after, chk_dog_cocked, chk_dog_end, chk_run | EMPTY |
| chk_trip_before (4 speeds) | MUST COLLIDE (4 bodies) |
| chk_dog_ride | TOUCH |
| chk_B_stop | TOUCH; chk_B_clear EMPTY |
| chk_press, chk_body_press | TOUCH / EMPTY |
| chk_release_stop, chk_detent | MUST COLLIDE |
| chk_pawl_free, chk_pawl_stop, chk_pawl_guide | EMPTY |
| chk_pawl_hold, chk_pawl_ramp | MUST COLLIDE |
| chk_cock (crank at 150 … 0 deg vs the shutter, gate plate, divider) | EMPTY |
| chk_cock_push (blade 1 0.05 into the nose, 5 crank angles) | MUST COLLIDE (5 bodies): the nose is on the lug all the way |
| chk_cock_b2 | TOUCH: blade 1's finger pushes blade 2 |
| chk_drive, chk_drive_lever, chk_drive_plate, chk_gears | EMPTY |
| chk_cock_rest (the drive at rest vs the running blades and the bay's parts, 4 speeds × 5 positions) | EMPTY |
| chk_gears_turn (sprocket 4° past the crank's position) | MUST COLLIDE: the gears mesh |
| chk_leaf_trip, chk_leaf_seesaw, chk_leaf_pawl | MUST COLLIDE: each leaf's bump is preloaded on its seat |
| chk_leaves (the leaves vs everything else, at rest and cocking) | EMPTY |
| chk_carriage_bar, chk_channels, chk_cover_mech, chk_cover_knobs, chk_rewind | EMPTY |
| chk_body_cocked, _end, _cock, _parts | EMPTY |
| chk_body_cassette, chk_cover_body, chk_door, chk_bottom, chk_plate_body | TOUCH |

**Mesh check:** all 24 printed parts are watertight single bodies with no bad edges. The crank, slider and cock lever are new; cock_slider and cock_knob are gone. `camera_assembled` (view only) has 17 bodies.

**Not modelled or checked yet:**
- the printed leaves' real force (if one is weak, raise `lf_t`);
- the gears' strength at module 0.5 (resin, or a 0.25 mm nozzle);
- the cocking torque at the wind knob (highest at the start of each frame).

## Update 3 (2026-12-17): fewer parts, compliant snaps, a modern look, a keyhole finder

Owner: "in the film camera reduce the part count, use complaint mechanism, and make it look modern and add a keyhole like thing to look through to take photos".

**What changed:**
- **21 printed parts (was 24), no glued joints.**
  - **`release`** = the plunger and its button in one part. The button (`btn_r` 4.4) rises through a round bore in the cover; the cover is lowered over it.
    - Up stop: its blocks 0.2 under the cover.
    - Down stop at the full stroke: a new rib in the body under its rear block (the cover's collar is gone).
    - The button sits at `btn_z` = z_bw + btn_r + 0.3. At the old z 3.1, its lower end would have gone into the bay's back wall when pressed.
  - **Speed tab:** the carriage's stem is a flat tab (`st_l` 5 × `st_w` 2.6, `st_up` 1.8 above the cover) with grip grooves and an index line. There is no speed knob. The slot is a rounded rectangle long enough for the tab at 1/250 and at B (+1.3 for the lever's lean). The first round-ended slot clipped the tab's corners.
  - **Pressure pad** printed on the door (`pp_gap`, PROVISIONAL 0). The 2 pins and the glued plate are gone.
- **Compliant: the wind knob snaps on.** 4 fingers (`kn_t` 0.9, 5 mm long) round its socket, each with a 0.6 lip that clicks into a groove in the spool's shaft just above the cover. A key bar in the socket sits in a slot in the shaft's end. The M2 screw is gone. Assembly strain 1.5 × t × 0.4 / L² = 2.2 % (assert ≤ 2.5 %, once).
- **Not changed, on purpose:**
  - The trip lever's pivot stays an M2 pin. Blade 1 lifts that lever as it runs; a printed hinge in the room there (a cartwheel about 8 mm across) would need about 2 N at the dog and would change every speed.
  - The seesaw's pivot stays a pin: it swings 6.9°, too far for the hinge length that fits (strain over 1 %).
  - A latch merging the trip lever and the seesaw on flexures was also worked through: its levers sit in different z layers and could not be printed without supports touching the flexures.
  - The blade springs stay steel: a printed spring creeps while the shutter sits cocked.
- **Finder:** the open frames are replaced by a closed tunnel in the top cover (`finder_housing`, `finder_cuts`).
  - **Eyepiece:** a keyhole sunk 0.8 into the back face, with a 2.4 mm peep through its round head.
  - **Front window:** the 35 mm frame (`fin_o` 14.7 × 19.6 at `fin_D` 28.6), with the 58 mm frame inside on 4 spokes. The spokes now stop at the inner frame, so its middle is clear.
  - **Position:** `fin_x` -39.5 … -17.5; the window's middle 1.4 above the minimum. That leaves 0.4 mm between the 58 mm view and a Helios-size lens (worked out at each ring of the stand-in, then `chk_finder_58`).
  - The 35 mm view's corner nearest the lens is always crossed by the barrel: no position on top avoids it (in the README).
  - The housing stands 24.2 mm above the cover; the old frames stood 25.8.
- **Look:** `rounded_plate()` rounds the cover's top edge and the bottom plate's bottom edge (`cv_r` 1.2). The renders use a light grey top and bottom and an orange release; printing them grey is optional (paint the undersides black).

**New checks:**

| Check | Result |
|---|---|
| chk_release_stop (pressed 2.25 vs the body's rib) | MUST COLLIDE (0.3 mm³) |
| chk_release_up (lifted 0.25 vs the cover) | MUST COLLIDE (0.5 mm³, 3 bodies) |
| chk_body_press | EMPTY (the rib and the block share a face at the full stroke) |
| chk_tab (4 settings × lever down and up vs the cover) | EMPTY |
| chk_knob | EMPTY: the knob sits on the shaft |
| chk_knob_hold (knob lifted 0.2) | MUST COLLIDE (4 bodies: every lip catches) |
| chk_knob_turn (knob turned 8°) | MUST COLLIDE: the key bar drives the shaft |
| chk_pad_film (a 0.02 slab at the film's back) | MUST COLLIDE (37 mm³ = the pad's area) |
| chk_finder_58 (the view, 97 % of the frame, out 80 mm, vs the cover, the lens stand-in, the mount ring, the rewind knob) | EMPTY |
| chk_finder_35 (the same vs the cover without its inner frame, the mount ring and both knobs) | TOUCH only |

**All earlier checks were rerun:** every result is as in Update 2. chk_cover_mech and chk_cover_knobs are now EMPTY: the release stops 0.2 under the cover, and the knobs no longer sit on a collar.

**Mesh check:** all 21 printed parts are watertight single bodies with no bad edges (body, carriage, release, takeup_spool, wind_knob, top_cover, bottom_plate and door re-exported). `plunger`, `release_button`, `speed_knob` and `pressure_plate` are gone. `camera_assembled` (view only) has 14 bodies.

**Not modelled or checked yet:**
- the felt ring under the release's bore;
- the knob's snap force (if it's loose, lower `kn_r_lip` by 0.1);
- the film's drag on the fixed pad (sand it if needed).

**Later the same day (with the video):** the speed marks on the top cover are in 2 rows. 1/250 and 1/125 are only 3 mm apart, and their labels ran together ("25125"). Now 1/250 and 1/60 are in the first row, 1/125 and B in a second row 3.2 mm further back, text 2.2 mm, each with a short tick by the slot. They read the right way round from behind, as you hold the camera. `top_cover` re-exported (one body, 0 bad edges); chk_cover_mech, chk_tab and chk_finder_58 EMPTY, chk_finder_35 TOUCH, as before.

## Update 4 (2026-12-17): the finder inside the body

Owner: "the view finder should be inside the body, something like this" (a photo of an SLR's back: a rectangular eyepiece in a rubber eyecup, under the top). Chose a **raised left end** and a **real optical finder**.

**Why the body had to grow:** there is no free room inside the old block. The shutter's bay (trip lever, blade heads, channels) fills the top from y 16 to 31, the film runs across the middle, and the cassette's chamber opens at the top at the left. So the top cover rises at the left end (x_L … `th_x1` -18) into a housing, flush with the door's back face (`z_hb` = z_bk - door_t) and the front (z_fr), 27.3 mm above the cover (the old tunnel finder stood 24.2). The rewind knob sits on its top (its shaft 27 mm longer).

**Optics (reversed Galilean):** a double-concave front lens (`ob_f` 25, `ob_d` 25) and a double-convex eyepiece (`ep_f` 45, `ep_d` 25: a Google Cardboard lens), `fin_d` = ep_f - ob_f = 20 apart; magnification 0.56. A printed mask 0.8 behind the front lens's back (`mk_t`) is the field stop. Its window, from the lenses and the eye's place (`eye_r` 18 behind the eyepiece): R = M·t·(d_m + eye_r·(1 - d_m/ep_f)) per half-angle tangent t; 7.74 × 10.32 for 35 mm, 4 corner ticks at 4.67 × 6.23 for 58 mm. Asserts: the spacing >= 8, the tunnel >= 3 long, the eyepiece inside the housing, the window's opening on the lens, the housing past the lenses, the eyecup >= 18 tall and its rim at least 3 mm in front of the eye.
- **Front lens:** in a bore from the front, on the mask; held by `finder_window` (PETG, 2 countersunk M2 × 6 into pilots).
- **Eyepiece:** on a ledge (`ep_rl` = ep_d/2 - 1: the lens's curved face rests on the ledge's inner edge; `ep_half(r)` gives its thickness at r). The TPU `eyecup`'s sleeve goes into the bore, its bead clicks into a groove (`ec_g`), and its end presses the lens 0.2.
- **Cover screws:** the 2 under the housing are M2 × 8 down wells from its top.
- **Door:** the housing starts 0.3 above the door's top edge, and the eyecup stays above y_dk + 0.8, so the door swings clear.

**New checks:**

| Check | Result |
|---|---|
| chk_finder_35 (the 35 mm view, 97 %, out 80 mm, vs the cover, the window frame, the mount ring, both knobs) | EMPTY |
| chk_finder_58 (the 58 mm view vs the cover, the window frame, the lens stand-in, the mount ring, the rewind knob) | EMPTY |
| chk_eye (the eye's view cone, a 4 mm pupil, vs the eyecup and the cover) | EMPTY |
| chk_lens_ob (the front lens vs the cover and the window frame) | TOUCH |
| chk_lens_ep (the eyepiece vs the cover) | TOUCH (first run: 12.7 mm³; the lens's face crossed the ledge, now `ep_half`) |
| chk_window (the window frame vs the cover) | EMPTY (it sits in its pocket) |
| chk_eyecup (the eyecup vs the cover) | TOUCH |
| chk_eyecup_hold (the eyecup pulled 0.3 back) | MUST COLLIDE (4.0 mm³: the bead catches) |
| chk_eyecup_lens (the eyecup vs the eyepiece) | MUST COLLIDE (6.0 mm³, 0.2 deep: it holds the lens) |
| chk_door_open (the door at 0, 20, 60, 100, 150° vs the cover and the eyecup) | EMPTY |

**All earlier checks were rerun** (71 in all): every result is as in Update 3; chk_cover_mech, chk_cover_knobs, chk_rewind and chk_tab EMPTY, chk_cover_body TOUCH.

**Mesh check:** top_cover, rewind, finder_window and eyecup re-exported: each one watertight body, 0 bad edges. 23 printed parts, 237 cm³ solid.

**Not modelled or checked yet:** real lenses (the focal lengths set the frames: measure them); support inside the cover's 2 lens bores when printing; the eyecup's grip in TPU 95A.
