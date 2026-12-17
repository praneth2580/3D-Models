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
