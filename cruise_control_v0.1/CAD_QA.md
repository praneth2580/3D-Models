# CAD checks: revision 0.1

## Update 1 (2026-12-06): first version, friction only (not published)

- **The design:** a ring on the grip with a QR-style cam lever, pinned to a flat plunger rod. The spring pressed the pad on, and the cam's high side pulled it off, over a 0.5 mm over-centre hump.
- **What it caught:**
  - `check_on_pad_reach` showed the pad stopping 0.5 mm short of the housing: its recess had been left out of the clearance maths. Fixed.
  - The full check run was then stopped part-way, because the computer was low on memory.
- **Superseded the same day** by Update 2, before anything was published.

## Update 2 (2026-12-06): hold-to-run magnet (owner: "add safeties ... electronic", released by the front brake, rear brake and clutch)

**Why the mechanism changed:**
- **The problem:** in Update 1 the spring pushed the lever toward ON. A magnet could only have been a "kicker", which isn't fail-safe.
- **The force path is reversed:** the cam now pushes the follower, the force spring and the pad. So the spring always pushes the lever back toward OFF.
- **ON is on a slope**, not a flat dwell. A 12 V holding magnet (P20/15) holds the paddle there.
- **Losing power for any reason releases it.** The circuit is in `WIRING.md` (MOSFET, brake-light tap, clutch input, optional OFF button).

**Parts:** `ring_top` (lug and magnet holder), `ring_bottom`, `plunger`, `follower`, `end_bush`, `cam_lever` (paddle with a pocket for a 20 × 20 × 3 mm steel plate), `pad`, `gap_gauge`.

**Problems found and fixed during this update:**
1. **Cam shape:**
   - The first cam was drawn as radius against angle. Against a flat follower the real lift was quite different: lift at OFF 4.9 mm instead of 3.5, slope at ON 1.1 mm/rad, and the release-margin assert failed.
   - The cam is now built as the envelope of the follower's face (contact point = h·u + h′·u⊥), so the lift is exactly the designed curve. The asserts confirm it: lift 3.5 at OFF and 6.9 at ON.
2. **Force-spring assert:** it measured past the magnet stop. It now uses the stop (ON + 1.5°).
3. **Magnet pocket:** it started 0.3 mm too deep, so the magnet overlapped the holder's back wall (`check_magnet_fit`, 58 mm³). Fixed.
4. **OFF stop:** the lever's clearance cut started at −4°, so nothing stopped the lever just past OFF (`check_off_stop` empty). The cut now starts at −1°, and the lug stops the lever at about −7°.
5. **Assembly:** the plunger head (Ø10.6) and the springs could not get into the bore through the 5.4 mm lever slot or the 6.4 mm nose hole.
   - The bore is now open at the housing end and closed by a pressed-in `end_bush`, which only carries the return spring.
   - The follower is now a plain disc, so the cam slope was eased (5.2 → 3.9 mm/rad) to keep the contact on the disc (offset ≤ 3.9 mm on a 5.3 mm radius).
   - A side channel lets the lever slide in before the pin.
6. **Mesh slivers:** `ring_top` had 9 bad edges, from slivers in the lever-clearance cut (2° steps). With 2.5° steps it is clean.
7. **Print orientations:** they were fixed so no part needs support. The plunger's and follower's small spring spigots were dropped; the 11 mm bore centres the 9 mm spring.

**Asserts** (`PART="none"`): no warnings. The echoed values at the defaults:
- plunger axis at r 24.5 mm; lug from x 2.5 to 34.2 mm; pin at x 28.7; magnet axis 28.5 mm from the bar axis;
- cam lift 3.5 mm at OFF, 6.9 at ON; slope at ON 3.9 mm/rad;
- pad 1.0 mm clear at OFF; pad force at ON 32.7 N;
- hold 0.40 N·m (0.23–0.50 over `lug_gap` 3.5–2.0), against an assumed 0.25 N·m throttle;
- spring torque at ON 127 N·mm, so the magnet holds 5.3 N at 24 mm (rated 25 N);
- release margin 1.38 mm/rad: the spring torque beats cam and pin friction at μ 0.3 at every angle while the pad still presses.

**Mesh checks** (`tools/stl_check.py`): all 8 STLs are one shell with no bad edges.

| Part | Volume |
|---|---|
| `ring_top` | 18.6 cm³ |
| `ring_bottom` | 9.9 cm³ |
| `cam_lever` | 3.1 cm³ |
| `plunger` | 0.43 cm³ |
| `follower` | 0.26 cm³ |
| `end_bush` | 0.12 cm³ |
| `pad` | 0.06 cm³ |
| `gap_gauge` | 5.8 cm³ |

**Interference results** (`tools/check.sh`, full run on the final CAD, all ok):

| Check | Want | Got |
|---|---|---|
| `check_off`: lever vs ring top, OFF | empty | empty |
| `check_sweep`: lever vs ring top, 0–45° in 9° steps | empty | empty |
| `check_follower`: follower vs ring top, OFF and ON | touch | touch (it rests on the end of the bore at OFF) |
| `check_plunger`: plunger vs ring top, OFF and ON | empty | empty |
| `check_bush`: plunger vs end bush, OFF and ON | empty | empty |
| `check_on_magnet`: lever and plate vs magnet, ON | touch | touch |
| `check_magnet_fit`: magnet vs its holder | empty | empty |
| `check_grip`: lever at every angle, plunger at full travel, magnet vs grip | empty | empty |
| `check_housing`: ring, lever (OFF and ON), plunger vs housing, throttle 0–100° | empty | empty |
| `check_brake`: ring and lever vs the brake lever, fully pulled (`brake_clear_y` 42) | empty | empty |
| `check_off_stop`: lever at −8° vs lug | collide | 0.21 mm³ |
| `check_on_stop`: lever at ON + 1.5° vs magnet | collide | 183 mm³ |
| `check_cam_bear`: follower pushed 0.1 mm into the cam, at mid-travel | collide | 0.67 mm³ |
| `check_on_pad_reach`: housing moved 0.1 mm toward the pad, ON | collide | 2.8 mm³ |

**Images:** all 8 re-rendered (`images/make_images.py`). **Video:** `video/cruise_demo.mp4` re-rendered, 32 s, 768 frames.

**Not checked:**
- the real shape of any switch housing or brake lever (both are drawn as simple shapes);
- the rider's hand;
- friction values;
- the magnet's real holding force across the printed tolerances;
- the circuit, which is drawn but not built;
- road use.

## Update 3 (2026-12-06): compact (owner: "Will the electronic version be compact? Build that version")

The magnet holder and the swinging paddle made the electronic version the bulkiest part. It stays one design; this replaces Update 2's layout.

**What changed:**
- **Shorter stack:**
  - return spring 6 → 5 mm free (3.5 mm at OFF);
  - end bush 2 → 1.5 mm; head 3 → 2.5 mm; follower 3 → 2.5 mm;
  - clevis 5.5 → 4 mm beyond the pin.
  - The lug now runs 2.5–30.2 mm from the housing (was 2.5–34.2).
  - Because the return spring is shorter, `lug_gap` is now 2.0–3.0 mm (was 2.0–3.5).
- **Magnet tucked in:** it moved from 24 to 17.5 mm from the pin (`R_arm`), right beside the bore (an assert keeps 1.2 mm of wall). Its axis is 3.5 mm above the plunger axis (was 4).
  - At 0, 1.5 and 2.5 mm the paddle hit the grip or the ring during its swing (47.9 and 4.4 mm³ at 1.5 and 2.5); at 3.5 mm it is clear.
  - The magnet holds 7.3 N (rated 25 N, 3.4×).
- **Eight-sided paddle and plate:** the corners are cut off 5.5 mm at 45°, outside the magnet's round face.
- **Clamp screws:** moved to the outboard end (`x_screw`). The front one used to sit under the magnet holder, with its access hole running into the magnet's pocket.
- **OFF stop block:** with the shorter clevis, nothing stopped the lever just past OFF (`check_off_stop` empty). A block at the lug's end, behind the lever, now does: 4.3 mm³ at −8°.
- **Ring top prints on its housing end:**
  - The old orientation (outboard end down) left the magnet holder's front face overhanging about 8 mm of air. That was true of Update 2 as well.
  - Now the holder runs down to the bed and its pocket faces up.
  - The grip-flange step in the bore is a 45° cone.
- **Mesh fixes:**
  - the arm now overlaps the paddle instead of ending on its face (2 bad edges);
  - the stop block and the paddle clearance cut were nudged apart (4 bad edges).
- **The magnet's screw** is M3 × 8 (the back wall is now 4.7 mm).

**Size**, from the union of both ring halves and the lever at every angle:

| | Before (Update 2) | Now |
|---|---|---|
| Along the grip | 55.6 mm | 48.1 mm |
| Front to back | 59.7 mm | 53.2 mm |
| Height | 61.0 mm | 60.5 mm |

That is about 23 % less bounding volume.

**Printed weight:** 41 → 36 g.

**Asserts:** all pass, with no warnings:
- pad force 32.7 N;
- hold 0.40 N·m (0.32–0.50 over gaps 3.0–2.0);
- release margin 1.38 mm/rad;
- magnet 7.3 N at 17.5 mm.

**Mesh checks:** all 8 STLs are one shell with no bad edges.

| Part | Volume |
|---|---|
| `ring_top` | 16.7 cm³ |
| `ring_bottom` | 8.5 cm³ |
| `cam_lever` | 2.5 cm³ |
| `plunger` | 0.35 cm³ |
| `follower` | 0.22 cm³ |
| `end_bush` | 0.09 cm³ |

**Interference results** (full run on the final CAD, all 14 ok):
- empty or touch as wanted: `check_off`, `check_sweep`, `check_follower` (touch), `check_plunger`, `check_bush`, `check_on_magnet` (touch), `check_magnet_fit`, `check_grip`, `check_housing`, `check_brake`;
- must collide, and do: `check_off_stop` 4.26 mm³, `check_on_stop` 132 mm³, `check_cam_bear` 0.67 mm³, `check_on_pad_reach` 2.82 mm³.

**Images** re-rendered. **Video:** not re-rendered in this update (the render was stopped for low memory); done in Update 4.

## Update 4 (2026-12-06): push button on the front (owner: "the button ... should be on the front side, something like atlasmoto.com")

**First try, whole unit at the front:** with `lug_a` = 40 the paddle and magnet sat at the front, at bar height. The magnet holder then reached 44.7 mm forward of the bar axis, and `check_brake` collided by 166 mm³ with the fully pulled brake lever (`brake_clear_y` 42). It was dropped.

**What was built: a small push button at the front, with the magnet on top.**
- **Layout:** `lever_side` = −1 (the magnet goes behind the lug, the button side in front) and `lug_a` = 70 (the lug on top, tilted 20° forward).
- **Lever:** it gains a nose 10 mm from the pin (`rho_n`), straight outboard at ON.
- **Button:** a `button` (Ø9 head, Ø5 stem) slides in a guide on `ring_top`. A `button_cap` is glued on after the stem is through the guide's wall.
  - Pressing the button 7.7 mm turns the lever 50° onto the magnet.
  - The push is at most 12.7 N, at the end of the travel.
  - The nose's contact stays within 1.8 mm of the button's axis (head radius 4.5).
- **State shown by the button:** it stays in while ON. When the magnet lets go, the lever's nose pushes it back out.
- **Guide support:** a 45° web from the lug's side out to the guide, so `ring_top` still prints without support.
- **Lever print orientation:** it now prints with its pin upright and a little support under the cam plate (the nose and the paddle point in different directions).
- **`VIEW_RING`:** a new setting that draws in the ring's own frame (it undoes the throttle angle, `lug_a` and the mirror), for the top and section pictures.
- **New asserts:** the nose stays on the button; the guide clears the grip; the push is at most 15 N.

**Size** (lever swing and button included): X 2.5–50.6, Y −25.4 to 37.8, Z −20.5 to 44.4 mm, so about 48 × 63 × 65 mm. That is about 14 % more bounding volume than Update 3, because of the tilt and the button. The button reaches 37.8 mm forward of the bar axis.

**Printed weight:** about 40 g.

**Mesh checks:** all 10 STLs are one shell with no bad edges.
- `ring_top`: 18.3 cm³;
- `cam_lever`: 2.8 cm³;
- `button`: 0.51 cm³;
- `button_cap`: 0.35 cm³.

**Interference results** (full run on the final CAD, all 16 ok):
- empty or touch as wanted: `check_off`, `check_sweep`, `check_follower` (touch), `check_plunger`, `check_bush`, `check_on_magnet` (touch), `check_magnet_fit`, `check_button` (touch: the head rests on the guide's wall at OFF), `check_grip` (now includes the guide and the button), `check_housing`, `check_brake` (now includes the button at OFF and ON);
- must collide, and do: `check_off_stop` 16.3 mm³ (the nose and the button stop it too), `check_on_stop` 132 mm³, `check_cam_bear` 0.67 mm³, `check_button_bear` 0.50 mm³ (the button pushes the nose), `check_on_pad_reach` 2.82 mm³.

**Images** re-rendered:
- new: `front_view` (the button at the front);
- `rider_view` is now ON;
- the top, section and exploded views use `VIEW_RING`;
- `front.png` was removed.

**Video** re-rendered: 32 s, 768 frames, with the button pressed and popping out.

## Update 5 (2026-12-07): the paddle hidden (owner: "why is the previous button there??", then "do both")

The lever's paddle still looked like a button: orange, with finger ridges. Both fixes are in:
- **Body colour:** the finger ridges are gone, and the lever and paddle are drawn in the body's colour (`C_LEVER`). Only the front button is orange (`C_BUTTON`).
- **Hood:** a new part, `hood`, a printed cover over the magnet's end and the paddle's whole swing (OFF stop to ON).
  - It clears the paddle by `hood_clear` 1.0 mm, with a `hood_wall` of 1.8 mm.
  - It is open underneath (its lower edge is 1.5 mm above the grip's top), so it drains.
  - It is held by 2 × M2 × 6 self-tapping screws into pilot holes in the lug's top (`hood_y`). It also covers the pin's top.
  - The swept region inside it is the paddle's outline spun round the pin with `rotate_extrude`, plus the paddle at each end of its swing. A first version built it from hulls in 3° steps and left 11–14 bad edges, from near-coincident faces.
  - A thin sliver beside the lug was removed by leaving the low strip there open (it is underneath and out of sight).
- **New setting:** `SHOW_HOOD` (default true). The top and section pictures and the video's top and section shots turn it off to show the mechanism.

**Size:** X 2.5–56.5, Y −25.4 to 37.8, Z −20.5 to 48.6 mm, so about 54 × 63 × 69 mm. The hood adds 6 mm along the grip and 4 mm in height.

**Printed weight:** about 49 g. The hood is 7.3 cm³.

**Mesh checks:** `hood`, `cam_lever` (2.9 cm³) and `ring_top` (18.3 cm³) are each one shell with no bad edges.

**Interference results** (all 18 ok on the final CAD):
- The full `tools/check.sh` now takes longer than 10 minutes. It ran in two parts:
  - the first eleven checks in one run;
  - the other seven one at a time.
  - The hood checks were re-run after the hood's last change.
- New: `check_hood` (hood vs ring top, magnet and button: touch, as it rests on the lug) and `check_hood_sweep` (lever at −8° to 50° vs hood: empty).
- `check_grip`, `check_housing` and `check_brake` now include the hood: all empty.
- The must-collide checks are unchanged: `check_off_stop` 16.3, `check_on_stop` 132, `check_cam_bear` 0.67, `check_button_bear` 0.50, `check_on_pad_reach` 2.82 mm³.

**Images and video** re-rendered (32 s, 768 frames).

## Update 6 (2026-12-07): slimmer and stronger; a fail-safe switch chain (owner: "make it a lot smaller, specially slimmer and stronger", then "a better method than the electromagnet, slimmer? and if anything fails it should default to not work")

**Concepts looked at and rejected:**
- **A magnet brake ring** (magnets on the ring gripping a steel arc on the switch housing). A Ø20 magnet above a 34 mm grip needs its centre at r ≥ 28.5, so its face reaches r ≈ 40. A switch housing's flat face reaches only about 28–30, so most of each magnet would grip nothing.
- **A "door" magnet near the pin.** The Ø20 plate can't come closer than about 13 mm to the pin (it would hit the pin and the bore) unless the magnet rises. Measured with `R_arm` 13 and `z_m_off` 9.5: 47.6 × 54.2 × 67.8 mm, so shorter and narrower but 6 mm taller. Not slimmer, so dropped.
- **Other holders:**
  - a solenoid latch: weaker for its size, and needs careful angles to stay fail-safe;
  - shape-memory wire: has to stay hot, varies with weather;
  - a motor or servo: stays put when power fails;
  - a cable: fails to release.
  The holding magnet stays.

**What changed (slimmer, stronger):**
- **Smaller stack:**
  - force spring Ø8 × 1.1 × 8.5 (was Ø9 × 1.2 × 10), same 15 N/mm;
  - bore 9.4 (was 11), head and follower Ø9, nose and pad Ø5;
  - return spring Ø7 × 0.35.
  - The plunger axis is at r 23.7 (was 24.5) and the lug's top at r 30.0 (was 31.6).
- **Cam:** `cam_low` 3.2, `cam_rise` 3.0, so the slope at ON is 3.44 mm/rad and the contact stays on the Ø9 follower.
  - Pad force is 29.8 N and hold 0.35 N·m (0.27–0.41 over `lug_gap` 2.8–2.0; the range was narrowed to 2.0–2.8).
  - Release margin 1.13 mm/rad (at least 1.0 required). `cam_low` assert relaxed to 1.5 mm round the pin hole.
- **Magnet:** `R_arm` 16.2 (was 17.5); `z_m_off` 4.2 (3.5 let the paddle's lower corner touch the grip by 0.3 mm³ at OFF). It now holds 6.3 N (rated 25 N).
- **Button:** `rho_n` 9 (travel 6.9 mm, push up to 11.4 N); head Ø8 in an 8.4 mm bore (9.4 put the guide too close to the grip).
- **Placement:** `lug_a` 90, no tilt. The button sits on the lug's front edge, facing forward.
- **Strength:**
  - `ring_wall` 4.0 (was 3.5);
  - the hood's screws go into M2 heat-set inserts (3.2 × 3.5 holes in the lug's top) instead of self-tapping into plastic.
- **Hood:**
  - It follows the swing from −6° (the lever stops at about −4°) with `hood_clear` 0.8.
  - Its flange's underside sits 0.5 mm into the lug, which is subtracted. Its top face used to coincide with the lug's top and left a zero-thickness fin.
  - The spun swing shape (`rotate_extrude`) now ends inside its end caps: shared faces had made 2 bad edges.
- **Paddle relief in the ring:** the thicker ring met the paddle's path.
  - `ring_top` is now cut by `hood_swept(0.6)`, a smooth relief under the paddle.
  - That replaced the stepped paddle hulls in `lever_sweep`, which met the ring's surface almost tangentially and left 4 bad edges.

**Fail-safe electronics (WIRING.md rewritten):**
- **No circuit board:** the magnet's power runs fuse → S1 front brake → S2 rear brake → S3 clutch → S4 optional NC OFF button → magnet. A READY LED sits across the magnet.
- **Switches:** S1–S3 are roller micro-switches wired COM + NO, mounted so the lever or pedal at rest holds them pressed. Braking releases them.
- **Faults:** a broken wire, a loose connector, a slipped bracket, a blown fuse, the ignition off or a dead coil all open the chain, which means OFF. Only a switch stuck closed keeps that one control from releasing it; the pre-ride test catches that.
- **Kapton tape** on the magnet's face prevents leftover magnetism holding the plate.

**Size:** X 2.3–52.6, Y −34.0 to 27.6, Z −21.0 to 41.5 mm, so about 50 × 62 × 63 mm (was 54 × 63 × 69 mm): about 18 % less bounding volume.

**Printed weight:** about 45 g (was 49). Mesh checks: all 11 STLs are one shell with no bad edges.

**Interference results** (all 18 ok, run in two batches):
- empty or touch: `check_off`, `check_sweep`, `check_follower` (now empty), `check_plunger`, `check_bush`, `check_on_magnet` (touch), `check_magnet_fit`, `check_button` (touch), `check_hood` (touch), `check_hood_sweep` (now from −4°, the OFF stop; at −8° the lever can't get there), `check_grip`, `check_housing`, `check_brake`;
- must collide, and do: `check_off_stop` 13.6, `check_on_stop` 122, `check_cam_bear` 0.61, `check_button_bear` 0.50, `check_on_pad_reach` 1.96 mm³.

## Update 7 (2026-12-07): adjustable hold, and a sturdier button (owner: "have adjustable tensioning and the button has a cylindrical support make it more sturdy")

**Adjustable hold (new parts `adjuster`, new `end_bush`; `plunger` removed):**
- **Where an adjuster can go:**
  - The lever's pin sits on the bore's axis at the outboard end, so nothing can reach the stack along the axis from outside.
  - Moving the pin (an eccentric) would tilt the paddle against the magnet's face and cost most of its hold, so it was rejected.
  - With a light return spring, any change in the stack's length shows up as a change in the pad's clearance at OFF. That clearance is exactly what sets the hold, the same as `lug_gap`.
- **The design:**
  - The pad is glued on the head of an M3 × 10 hex-head screw (DIN 933). The head slides in a hex hole (5.8 across flats) in the end bush, now 2.5 mm long, so the screw can't turn.
  - The screw threads into an M3 nyloc nut, pressed 1.5 mm into a Ø9 × 3 toothed wheel (18 teeth, 0.4 deep). The wheel is the force spring's seat. The nut stands 2.5 mm out of the wheel, inside the return spring (now Ø7.8 × 0.35, ID 7.1, over the nut's corners at 6.35).
  - The wheel shows through a 4.5 mm-wide window in the lug's top. Turning it moves the screw and the pad, 0.5 mm a turn.
- **New settings:**
  - `pad_out` (SELECT, set on the bike); the wheel's range is `pc_min`/`pc_max` 0.5–1.5 mm of pad clearance at OFF;
  - `scr_*`, `anut_*`, `whl_*`; `wheel_a` (drawing only).
- **Hold range:** 0.23–0.41 N·m (pad force 19–34 N), 0.09 N·m a turn. The default is unchanged: 0.35 N·m, 29.8 N.
- **New asserts**, checked over the wheel's range and `lug_gap` 2.0–2.8:
  - the screw's head stays at least 1.0 mm in the hex hole at OFF and at ON;
  - the head stays 0.5 mm clear of the nut;
  - the nut stays 0.3 mm clear of the bush at ON;
  - the return spring fits over the nut;
  - the screw is long enough for the nyloc, and stays clear of the follower;
  - the wheel has enough wall round the nut.

  The hold asserts now use the wheel's range: the strongest setting must give 1.2 × `throttle_torque`, and the strongest must stay under 1.2 N·m.
- **Cost in length:** the bush (+1.0 mm), the return spring's room (+0.9 mm) and the wheel (+0.5 mm) make the lug 2.4 mm longer: `x_end` is now 30.6 (was 28.2). Everything outboard moves with it.

**Sturdier button:**
- The cap is now a Ø12 × 8.9 mm piston that slides in a round sleeve on the guide's front: bore Ø12.4, wall 1.8, Ø16 outside. The button's Ø8 head slides in its own bore at the other end, so the button is guided at both ends.
- The stem is now Ø6 (was Ø5), through a Ø6.8 hole that doesn't guide it, and goes 5 mm into the cap.
- **Settings:**
  - `btn_engage` 3.0: the cap's length inside the sleeve at OFF;
  - `btn_sink` 1.0: at ON the cap's face sits 1 mm inside the chamfered rim, so it can't be pressed by accident.
- **Position:** the sleeve's rim is 26.8 mm in front of the bar axis. The cap's face at OFF is 32.7 mm in front (was 27.6), 9 mm short of the brake lever's 42.
- **Printing:** the sleeve's bore has a flat-topped teardrop on the side that is up in print (+X), so it prints without support inside. Its outside needs a little support.
- **Front clamp screw:** the sleeve covered its head, so it moved inboard to `x_screw_f` 21.9 (the back screw stays at `x_screw` 26.1). The CAD asserts a hex key clears the sleeve.

**Size:** X 2.3–55.0, Y −34.0 to 32.7, Z −21.0 to 41.5 mm, so about 53 × 67 × 63 mm (was 50 × 62 × 63 mm).

**Printed weight:** about 50 g (was 45). The volumes are: `ring_top` 18.6, `ring_bottom` 9.2, `adjuster` 0.12, `end_bush` 0.10, `button` 0.61 and `button_cap` 0.84 cm³.

**Mesh checks:** all 11 STLs are one shell with no bad edges.

**Interference results** (all 19 ok; run three at a time):
- empty or touch:
  - `check_off`, `check_sweep`, `check_follower`, `check_magnet_fit`;
  - `check_plunger` (now the pad, screw, nut and wheel vs the ring top), `check_bush` (the same vs the bush, with the head in its hex hole);
  - `check_on_magnet` (touch), `check_button` (touch: the cap in its sleeve is empty), `check_hood` (touch), `check_hood_sweep`;
  - `check_grip` (now with the sleeve), `check_housing`, `check_brake`.
- must collide, and do:
  - `check_off_stop` 13.6, `check_on_stop` 122, `check_cam_bear` 0.61, `check_button_bear` 0.50, `check_on_pad_reach` 1.96 mm³;
  - new: `check_screw_key` 1.58 mm³ (the screw's head turned 30° collides with the bush, so the hex keys it).

**Images and video:** all re-rendered. The video gains a 4 s "set the hold" scene (section view, `pad_out` 1.5 → 1.8 → 1.2 → 1.5 with the wheel turning) and is now 36 s.

## Update 8 (2026-12-07): a wider, more comfortable button (owner: "make the button part more like a button, a bit more wider and ergonomic")

- **Cap:** Ø16 (`btn_cap_d`, was 12), still 8.9 mm long, now made by `rotate_extrude`:
  - its face is dished 1.0 mm deep for the fingertip (`btn_dish`; a sphere through the face, inside the rounded edge);
  - its outer edge is rounded with a 2 mm radius (`btn_edge_r`).
- **Sleeve:** bore Ø16.4, Ø20 outside (the wall is still 1.8).
  - Its rim flares out 1.6 mm at 45° (`btn_flare`), so the finger follows the cap the 1 mm it sinks at ON.
  - The outer front edge is chamfered 1 mm.
  - The bore's flat-topped print point now spans 5.2 mm, which bridges.
- **Front clamp screw:** moved to x 19.9 (derived, `x_screw_f`), so a hex key still clears the wider sleeve. The assert holds with 1.0 mm to spare.
- **Unchanged:** travel, push force, and where the cap and sleeve sit along the button's axis. The overall size stays about 53 × 67 × 63 mm; the wider sleeve stays inside the old outline.
- **Printed weight:** about 52 g. `ring_top` is 18.8 cm³ and `button_cap` 1.5 cm³.
- **Mesh checks:** `ring_top` and `button_cap` are each one shell with no bad edges.
- **Interference results:** all 19 ok, re-run on the final CAD.
  - Same values as Update 7: `check_button` touch, `check_grip`, `check_brake`, `check_housing` empty.
  - Must collide, and do: `check_screw_key` 1.58, `check_button_bear` 0.50 mm³, and the others as before.
- **Images and video:** re-rendered.
