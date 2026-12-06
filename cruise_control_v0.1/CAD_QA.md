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
