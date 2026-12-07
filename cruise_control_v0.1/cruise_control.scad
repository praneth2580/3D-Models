/*
  Mechanical cruise control (friction throttle lock) for any motorcycle, with a hold-to-run magnet
  Version: 0.1 concept prototype
  Units: millimetres. OpenSCAD 2021.01.

  WHAT IT DOES
    A two-piece ring clamps onto the throttle grip, right next to the switch housing, and turns with the grip.
    A rubber (TPU) pad, on the head of an M3 screw, faces the housing's outboard face. A toothed wheel on that screw,
    turned through a window in the lug's top, moves the pad in or out: that sets how hard it holds.
      OFF: a light spring keeps the pad clear of the housing.
      ON:  press the front button. The lever's cam pushes the pad's screw through a stiffer spring
           and presses the pad onto the housing; the friction holds the grip where you left it.
           A small 12 V holding magnet keeps the lever at ON.
    Brake (front or rear), clutch, ignition off, a broken wire or a blown fuse: the magnet loses power and the
    spring itself pushes the lever back to OFF (the cam is never "parked": at ON it is on a slope).
    You can always twist past it, open or closed. It holds the throttle opening, not the speed.

  WHY THIS LAYOUT
    - Nothing on the bike is drilled: it clamps onto the grip, and only taps the brake-light and clutch wires.
    - Fail-safe: the pad force needs the magnet. Every failure of the electronics that cuts the magnet's power
      switches it off. The CAD checks that the spring beats the cam's friction all the way back.
    - The spring sets the pad force, so the hold is the same every time and can't be set too tight by accident.

  COORDINATE FRAMES
    Bike frame: X along the bar, + = outboard (toward the bar end); Y forward; Z up.
                Origin on the bar axis, in the plane of the switch housing's outboard face (x = 0).
    Ring frame: the bike frame turned about X by the throttle opening (throttle_a) and by lug_a, so that the
                lug is on +Z. In it Y is tangential (+ = forward when the lug is on top) and Z is radial.
    The lever turns about a radial axis (Z) on a 3 mm pin fixed in the lug. lever_psi = 0 is OFF, psi_on is ON.

  Placeholders are marked MEASURE, SELECT or PROVISIONAL. Do not print final parts until they are replaced.
*/

// ------------------------- OUTPUT SELECTION -------------------------
// "assembly", "exploded", "ring_top" (lug, magnet holder, button guide and sleeve), "ring_bottom", "adjuster" (the toothed
// wheel), "follower", "end_bush",
// "cam_lever", "button", "button_cap", "hood" (cover over the magnet and the paddle), "pad" (TPU), "gap_gauge"
// (fitting tool), "none" (asserts only).
// Interference checks: "check_off", "check_sweep", "check_follower", "check_plunger" (the pad, screw, nut and wheel), "check_bush", "check_on_magnet",
// "check_magnet_fit", "check_button", "check_hood", "check_hood_sweep", "check_grip", "check_housing", "check_brake";
// must collide: "check_off_stop", "check_screw_key",
// "check_on_stop", "check_cam_bear", "check_button_bear", "check_on_pad_reach".
PART = "assembly";
VIEW_RING = false;      // assembly/exploded: draw in the ring's own frame (lug on top, button side at -Y), for section and top views
lever_psi = 0;          // assembly: lever angle (0 = OFF, psi_on = ON)
throttle_a = 0;         // assembly: throttle opening, degrees of grip rotation (+ = opening)
MAGNET_ON = false;      // assembly: draw the magnet as powered
SHOW_BIKE = true;       // assembly: draw the bar, grip, switch housing and brake lever
SECTION = false;        // assembly: cut away the front half (ring frame y > 0) to show the inside
SHOW_HOOD = true;       // assembly: draw the hood (false shows the paddle and magnet under it)
wheel_a = 0;            // assembly: the adjuster wheel's turn, degrees (drawing only)
EXPLODE = 1;            // "exploded": spread factor

$fn = 64;

// ------------------------- HANDLEBAR AND GRIP -------------------------
bar_d = 22.2;           // MEASURE: handlebar diameter (drawing only)
grip_d = 34.0;          // MEASURE: throttle grip outside diameter, just outboard of its inboard flange
grip_flange_d = 36.0;   // MEASURE: diameter of the grip's inboard flange (set it to grip_d if there is none)
grip_flange_w = 4.0;    // MEASURE: width of that flange, measured from the switch housing face
grip_len = 125;         // drawing only

// ------------------------- SWITCH HOUSING AND BRAKE LEVER -------------------------
housing_face_r = 30;    // MEASURE: how far the housing's flat outboard face reaches from the bar axis, toward the lug, at the throttle openings you cruise at
brake_clear_y = 42;     // MEASURE: closest the front brake lever comes to the bar axis (forward), fully pulled, within 60 mm of the housing
// Drawing only: a plain box standing in for the switch housing.
housing_len = 34;
housing_front = 30;
housing_back = 24;
housing_up = 30;
housing_down = 28;

// ------------------------- PLACEMENT -------------------------
lug_a = 90;             // SELECT: where the lug sits round the grip, throttle closed, in degrees up from straight forward (90 = straight on top: the button sits on its front edge facing forward, the magnet behind it)
lever_side = -1;        // SELECT: -1 = push button in front, magnet behind it on top (default); 1 = mirrored (button behind, for a thumb)
lug_gap = 2.3;          // SELECT: gap from the switch housing to the ring's inboard face when fitted, 2.0-2.8 (the gap gauge sets it)

// ------------------------- HOLD ADJUSTER -------------------------
// The pad is glued on the head of an M3 hex-head screw, keyed in a hex hole in the end bush so it can't turn. The screw
// threads into an M3 nyloc nut held in a toothed wheel, which is the force spring's seat. Turning the wheel through a
// window in the lug's top moves the pad out (more hold) or in (less hold). The nyloc keeps the setting.
pad_out = 1.5;          // SELECT (on the bike, with the wheel): how far the pad stands out of the ring's inboard face at OFF
pc_min = 0.5;           // the wheel's range, as the pad's clearance to the housing at OFF: most hold
pc_max = 1.5;           //   least hold
scr_af = 5.5;           // M3 hex-head screw (DIN 933): head across flats
scr_k = 2.0;            //   head height
scr_l = 10;             //   length under the head (M3 x 10)
anut_af = 5.5;          // M3 nyloc nut (DIN 985)
anut_h = 4.0;
anut_in = 1.5;          // how deep it sits in the wheel's pocket (the rest stands out, inside the return spring)
whl_teeth = 18;         // the wheel's teeth: one tooth = 1/18 turn = 0.03 mm
whl_tooth = 0.4;

// ------------------------- FORCE SPRING -------------------------
// Pushes the pad onto the housing at ON, and pushes the lever back to OFF when the magnet lets go.
spring_od = 8.0;        // SELECT: outside diameter, 7.5-8.8 mm
spring_wire = 1.1;      // SELECT: wire diameter
spring_free = 8.5;      // SELECT: free length
spring_solid = 5.5;     // SELECT: length when squashed flat (coils touching)
spring_k = 15.0;        // MEASURE: rate in N/mm. Press it on a kitchen scale: (grams / 1000 x 9.81) / mm squashed
spring_coils = 4;       // drawing only

// ------------------------- RETURN SPRING -------------------------
// A light spring round the screw, the nut and the screw's head: lifts the pad off the housing at OFF.
rspring_od = 7.8;       // SELECT: outside diameter, 7.5-8.5 mm (it fits over the nut and the screw's head)
rspring_wire = 0.35;    // SELECT
rspring_free = 5.0;     // SELECT
rspring_solid = 1.5;    // SELECT
rspring_k = 0.3;        // SELECT: N/mm, about (any light spring)

// ------------------------- HOLDING MAGNET -------------------------
// 12 V DC holding electromagnet ("electric lifting magnet", type P20/15): a round coil with an M3 thread in its
// back. Its armature is a flat mild-steel plate glued into the lever's paddle.
magnet_d = 20;          // SELECT: diameter
magnet_h = 15;          // SELECT: length
magnet_pull = 25;       // SELECT: rated holding force, N (2.5 kg)
plate_w = 20;           // SELECT: armature: mild-steel plate (not stainless), plate_w square with its corners cut off (plate_c), plate_t thick
plate_c = 5.5;          // corners cut off at 45 deg: they lie outside the magnet's round face, and it clears the grip
plate_t = 3;            // SELECT

// ------------------------- FRICTION -------------------------
mu = 0.5;               // PROVISIONAL: friction coefficient of the TPU pad on the housing's plastic (dry; less when wet)
mu_cam = 0.3;           // PROVISIONAL: printed cam on the printed follower, and the lever on its pin
throttle_torque = 0.25; // MEASURE: torque the throttle's return spring makes at a cruising opening, in N m (see README: string + luggage scale)

// ------------------------- DESIGN VALUES (normally left alone) -------------------------
gap_min = 2.0;          // allowed lug_gap range
gap_max = 2.8;
squeeze = 0.3;          // ring bore is this much smaller than the grip (radius), so the clamp bites
split_gap = 0.8;        // gap between the ring halves before tightening
ring_wall = 4.0;
ear_h = 10;             // clamp ears, each side of the split
ear_w = 7;
screw_clear = 3.4;      // M3 clamp screws
screw_head_d = 6.2;
screw_head_depth = 3;
nut_af = 5.6;           // M3 nyloc, across flats + clearance
nut_depth = 4.2;

bore_d = 9.4;           // plunger bore
wall_t = 2.5;           // end bush: closes the bore at the housing end; the screw's head slides in its hex hole
pad_d = 5.0;
pad_t = 2.0;
head_d = 9.0;           // the adjuster wheel (over its teeth) and the follower
head_l = 3.0;           // the adjuster wheel's thickness
L_rs_off = 4.4;         // return spring length at OFF (bush to wheel)
fol_t = 2.5;            // follower: a disc in the bore; the force spring on one side, the cam on the other
cam_clear_off = 0.2;    // the cam stands this far off the follower at OFF (the follower rests on the bore's end)
lug_wall = 1.6;
lug_w = 18;
clevis_e = 4.0;         // lug beyond the pin

pin_d = 3.0;            // 3 mm steel dowel pin, radial, fixed in the lug
pin_hole_fix = 2.9;     // press fit in the lug
pin_hole_free = 3.3;    // the lever turns on it
cam_t = 5.0;            // lever plate thickness (the cam, the handle)
slot_t = cam_t + 0.4;

// Cam: lift toward the follower h(psi) = cam_low + cam_rise * (psi / psi_on)^cam_n. Still rising at ON, so the
// spring always pushes the lever back toward OFF; the magnet holds it.
cam_low = 3.2;
cam_rise = 3.0;
cam_n = 1.0;
psi_on = 50;
psi_over = 8;           // profile continues past ON (the magnet is the stop)
beta_h = 40;            // handle direction in the lever frame = world direction at OFF (ON = beta_h + psi_on = 90)
handle_w = 7;
// Front push button: its plunger pushes a nose on the lever, outboard of the pin, and turns the lever to ON.
rho_n = 9;              // pin to the nose centre
nose_r = 3;
nose_b = -psi_on;       // nose direction in the lever frame: straight outboard at ON
btn_head_d = 8.0;
btn_head_l = 4.0;
btn_bore = 8.4;
btn_stem_d = 6.0;
btn_wall = 2.5;
btn_cap_d = 16;         // the cap is a short piston sliding in a round sleeve: a full fingertip wide
btn_dish = 1.0;         // its face is dished this deep for the fingertip
btn_edge_r = 2.0;       // its face's outer edge is rounded
btn_flare = 1.6;        // the sleeve's rim flares out this much, so the finger follows the cap in
btn_sleeve_wall = 1.8;
btn_engage = 3.0;       // the cap's length inside the sleeve at OFF
btn_sink = 1.0;         // at ON the cap's face sits this far inside the sleeve's rim (it can't be pressed by accident)
btn_socket = 5.0;       // the stem goes this deep into the cap
// Hood: a printed cover over the magnet's end and the paddle's whole swing, open underneath (it drains).
hood_wall = 1.8;
hood_clear = 0.8;       // to the paddle anywhere on its swing
hood_floor = 1.5;       // its open lower edge stays this far above the grip's top (ring frame z)
hood_screw = 3.2;       // 2 x M2 x 5 screws into M2 heat-set inserts (3.2 mm holes, 3.5 deep) in the lug's top
R_arm = 16.2;           // pin to the armature centre (the magnet sits right beside the bore)
paddle_t = 8;
paddle_h = plate_w + 2;
paddle_w = plate_w + 2;
z_m_off = 4.2;          // magnet axis above the lever plate (keeps the paddle clear of the grip as it swings)

// ------------------------- DERIVED -------------------------
grip_r = grip_d / 2;
flange_r = max(grip_flange_d, grip_d) / 2;
ring_r = grip_r + ring_wall;
ear_y = grip_r + 0.5 + screw_clear / 2 + 1.0;
r_b = max(grip_r + 2.0 + bore_d / 2, flange_r + 1.0 + bore_d / 2);   // plunger axis, from the bar axis
lug_top = r_b + bore_d / 2 + lug_wall;
z_m = r_b + z_m_off;                // magnet axis height (ring frame)

function h_des(p) = p <= 0 ? cam_low : cam_low + cam_rise * pow(p / psi_on, cam_n);
function hd_des(p) = p <= 0 ? 0 : cam_rise * cam_n / (psi_on * PI / 180) * pow(p / psi_on, cam_n - 1);   // mm/rad
// The cam is the envelope of the follower's flat face: at lever angle p the face touches the cam at
// h u + h' u_perp (lever frame, u = direction 180 - p), so the lift is exactly h_des.
cam_pts = [for (p = [-40:1:psi_on + psi_over]) let(t = 180 - p)
    h_des(p) * [cos(t), sin(t)] - hd_des(p) * [-sin(t), cos(t)]];
// Lift: how far the cam reaches toward the follower (flat face) at lever angle psi.
function cam_h(psi) = max(cam_low, max([for (p = cam_pts) -(p[0] * cos(psi) - p[1] * sin(psi))]));
function cam_s(psi) = (cam_h(psi + 0.5) - cam_h(psi - 0.5)) / (PI / 180);   // slope, mm per radian

h_off = cam_h(0);
h_on = cam_h(psi_on);

F_rs_off = rspring_k * (rspring_free - L_rs_off);
L_fs_off = spring_free - F_rs_off / spring_k;
x0 = lug_gap;                       // ring and lug inboard face
x_wall1 = x0 + wall_t;
x_head0 = x_wall1 + L_rs_off;       // head front face at OFF
x_head1 = x_head0 + head_l;
x_fol0 = x_head1 + L_fs_off;        // follower disc (spring seat) at OFF
x_fol1 = x_fol0 + fol_t;            // follower face (cam side) at OFF = the end of the bore
x_pin = x_fol1 + h_off + cam_clear_off;
x_end = x_pin + clevis_e;           // lug outboard end
x_screw = x_end - 4.5;              // clamp screws: at the outboard end, clear of the magnet holder (the back one)
// Button (ring frame, before lever_side's mirror: it sits on the -Y side and is pressed toward +Y)
function nose_c(psi) = rho_n * [cos(nose_b + psi), sin(nose_b + psi)];
function btn_tip(psi) = nose_c(psi)[1] - nose_r;   // plunger tip (y) where it touches the nose
x_btn = x_pin + rho_n * (cos(nose_b) + 1) / 2;
btn_stroke = btn_tip(psi_on) - btn_tip(0);
y_bw_in = btn_tip(0) - btn_head_l;                  // guide's outer wall, inner face (the head rests on it at OFF)
y_bw_out = y_bw_in - btn_wall;
sleeve_r = btn_cap_d / 2 + 0.2 + btn_sleeve_wall;
y_sl_front = y_bw_out - (btn_engage + btn_stroke + 0.5);   // the sleeve's rim
btn_cap_l = btn_engage + btn_stroke - btn_sink;
y_cap_f = y_sl_front - (btn_stroke - btn_sink);     // cap's face at OFF
y_cap_in = y_cap_f + btn_cap_l;                     // cap's inner end at OFF (0.5 off the wall at ON)
// the front clamp screw moves inboard of the sleeve, so its key can reach it from above
x_screw_f = min(x_screw, x_btn - sleeve_r - screw_head_d / 2 - 1.0);
function x_scr(s) = s < 0 ? x_screw_f : x_screw;
btn_off_max = max([for (p = [0:1:psi_on]) abs(x_pin + nose_c(p)[0] - x_btn)]);

function pad_clear_at(gap) = gap - pad_out;
pad_clear = pad_clear_at(lug_gap);  // pad face to the housing at OFF
head_travel_max = L_rs_off - rspring_solid;
anut_out = anut_h - anut_in;
x_scr_head = pad_clear + pad_t;     // the screw head's face (pad side) at OFF

// D = follower travel toward the housing; the head follows until the pad lands (or the return spring is solid).
function D_of(psi) = max(0, cam_h(psi) - h_off - cam_clear_off);
function head_d_of(psi, housing = true) = min(D_of(psi), housing ? pad_clear : head_travel_max);
function F_pad(psi) = D_of(psi) <= pad_clear ? 0 :
    spring_k * (spring_free - L_fs_off + D_of(psi) - pad_clear) - rspring_k * (rspring_free - L_rs_off + pad_clear);
F_on = F_pad(psi_on);
rise_eff = cam_rise - cam_clear_off;
T_hold = mu * F_on * r_b / 1000;    // N m
function T_at(pc) = mu * (spring_k * (spring_free - L_fs_off + rise_eff - pc) - rspring_k * (rspring_free - L_rs_off + pc)) * r_b / 1000;
T_hold_min = T_at(pc_max);          // the wheel's range
T_hold_max = T_at(pc_min);
L_fs_on_min = L_fs_off - (D_of(psi_on + 1.5) - pc_min);   // shortest the force spring gets (the magnet stops the lever)

// Torque on the lever from the spring at ON (back toward OFF), and the magnet force that holds it.
tau_on = F_on * cam_s(psi_on);                          // N mm
magnet_need = tau_on / R_arm;
// Release margin: spring torque minus cam and pin friction, per newton of spring force, while the pad still presses.
function rel_margin(p) = cam_s(p) - mu_cam * cam_h(p) - mu_cam * pin_d / 2;
rel_min = min([for (p = [1:1:psi_on]) if (F_pad(p) > 0) rel_margin(p)]);
// Largest sideways offset of the cam's contact on the follower plate (flat follower: offset = slope)
s_max = max([for (p = [0:1:psi_on + psi_over]) cam_s(p)]);

echo(str("CRUISE: plunger axis r = ", r_b, " mm, lug x = ", x0, " .. ", x_end, ", pin at x = ", x_pin, ", magnet axis height ", z_m));
echo(str("CRUISE: cam lift OFF ", h_off, ", ON ", h_on, ", slope at ON ", cam_s(psi_on), " mm/rad, largest ", s_max));
echo(str("CRUISE: pad clearance at OFF ", pad_clear, " mm; pad force at ON ", F_on, " N; hold torque ", T_hold, " N m (wheel range ", T_hold_min, " .. ", T_hold_max, ", ", (T_hold_max - T_hold_min) / ((pc_max - pc_min) / 0.5), " N m per turn); throttle needs ", throttle_torque));
echo(str("CRUISE: assembly: ", x_head0 - x_scr_head - scr_k, " mm from the underside of the screw's head to the wheel, so the pad stands out ", pad_out, " mm"));
echo(str("CRUISE: button cap ", btn_cap_l, " mm long, sleeve rim ", -y_sl_front, " mm in front of the bar axis, cap face at OFF ", -y_cap_f, "; front clamp screw at x ", x_screw_f));
echo(str("CRUISE: button stroke ", btn_stroke, " mm, push at the end ", tau_on / rho_n, " N; contact up to ", btn_off_max, " mm off the button axis"));
echo(str("CRUISE: spring torque at ON ", tau_on, " N mm; magnet must hold ", magnet_need, " N at ", R_arm, " mm (rated ", magnet_pull, " N); release margin ", rel_min, " mm/rad (> 0 = springs back on its own)"));

// ------------------------- CHECKS -------------------------
assert(r_b - bore_d / 2 >= grip_r + 1.5, "plunger bore too close to the grip");
assert(r_b - bore_d / 2 >= flange_r + 0.5, "plunger bore too close to the grip flange");
assert(r_b + pad_d / 2 <= housing_face_r, "the pad overhangs the housing face: move the lug (lug_a) or check housing_face_r");
assert(lug_gap >= gap_min && lug_gap <= gap_max, str("lug_gap must be ", gap_min, "-", gap_max, " mm"));
assert(pad_clear >= pc_min && pad_clear <= pc_max, str("pad_out must leave ", pc_min, "-", pc_max, " mm between the pad and the housing at OFF"));
assert(pc_min >= 0.4, "pad too close to the housing at OFF at the wheel's strongest setting");
assert(head_travel_max >= pc_max + 0.3, "return spring goes solid before the pad lands, at the wheel's weakest setting");
assert(rise_eff - pc_max >= 1.0, "too little spring compression at ON at the wheel's weakest setting");
// the adjuster, over the wheel's range and the gap's range (positions from the housing face, at OFF unless noted)
assert(gap_min + wall_t - (pc_max + pad_t) >= 1.0, "the screw's head comes out of the bush's hex hole at OFF (it could turn)");
assert(pad_t + scr_k - gap_max >= 1.0, "the screw's head leaves the bush's hex hole at ON");
assert(gap_min + wall_t + L_rs_off - anut_out - (pc_max + pad_t + scr_k) >= 0.5, "the screw's head meets the nut");
assert(L_rs_off - pc_max - anut_out >= 0.3, "the nut meets the end bush at ON");
assert(rspring_od - 2 * rspring_wire >= anut_af / cos(30) + 0.3, "return spring too small to go over the nut");
assert(pc_min + pad_t + scr_k + scr_l >= gap_max + wall_t + L_rs_off - anut_out + anut_h + 0.5, "screw too short for the nyloc");
assert(pc_max + pad_t + scr_k + scr_l - (gap_min + wall_t + L_rs_off + head_l) <= L_fs_on_min - 0.5, "screw reaches the follower");
assert(anut_af / cos(30) / 2 + 0.7 <= head_d / 2 - whl_tooth, "wheel too thin round the nut");
assert(L_fs_on_min >= spring_solid + 0.5, "force spring goes solid");
assert(spring_od <= bore_d - 0.4 && rspring_od <= head_d, "spring too fat for the bore");
assert(cam_low - pin_hole_free / 2 >= 1.5, "too little lever round the pin");
assert(s_max <= head_d / 2 - 1.0, "the cam's contact runs off the follower");
assert(rel_min >= 1.0, "the spring can't reliably push the lever back to OFF against friction: steeper cam or less mu_cam");
assert(btn_off_max <= btn_head_d / 2 - nose_r / 2, "the lever's nose runs off the button");
assert(r_b - btn_bore / 2 - 1.5 >= grip_r + 1.0, "button guide too close to the grip");
assert(tau_on / rho_n <= 15, "button too stiff: longer rho_n");
assert(magnet_pull >= 2.5 * magnet_need, "magnet too weak: longer R_arm, bigger magnet, or a gentler cam slope at ON");
assert(T_hold_max >= 1.2 * throttle_torque, "hold torque too low for your throttle even at the wheel's strongest: use a stiffer spring");
assert(T_hold_max <= 1.2, "hold torque can exceed 1.2 N m: too hard to override, use a softer spring");
assert(x_screw_f >= x0 + ear_h / 2 && x_btn - sleeve_r - (x_screw_f + screw_head_d / 2) >= 0.9, "front clamp screw: no room beside the button sleeve");
assert(sqrt(R_arm * R_arm + z_m_off * z_m_off) >= bore_d / 2 + magnet_d / 2 + 0.2 + 1.2, "magnet pocket too close to the bore");
assert(R_arm + magnet_d / 2 + 2 <= brake_clear_y - 3, "the magnet holder comes within 3 mm of the brake lever: try lever_side = -1 or another lug_a");

// ------------------------- PARTS (ring frame, lug on +Z, OFF) -------------------------
module grip_bore() {
    x_flange = grip_flange_w + 0.5;
    step = flange_r + 0.5 - (grip_r - squeeze);
    translate([x_flange, 0, 0]) rotate([0, 90, 0]) cylinder(r = grip_r - squeeze, h = 100);
    translate([-1, 0, 0]) rotate([0, 90, 0]) cylinder(r = flange_r + 0.5, h = x_flange + 1);
    translate([x_flange, 0, 0]) rotate([0, 90, 0]) cylinder(r1 = flange_r + 0.5, r2 = grip_r - squeeze, h = step);   // 45 deg: prints without support
}

// Clamp outline (YZ): the ring with an ear each side for the clamp screws, corners rounded.
module ring_shell() {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x_end - x0)
        offset(r = 2.5) offset(delta = -2.5) hull() {
            circle(r = ring_r);
            for (s = [-1, 1]) translate([s * ear_y, 0]) square([ear_w, 2 * ear_h], center = true);
        }
}

module screw_holes(top) {
    for (s = [-1, 1]) {
        x = x_scr(s);
        translate([x, s * ear_y, -ear_h - 1]) cylinder(d = screw_clear, h = 2 * ear_h + 2);
        if (top) translate([x, s * ear_y, ear_h - screw_head_depth]) cylinder(d = screw_head_d, h = 30);
        else translate([x, s * ear_y, -ear_h - 1]) cylinder(d = nut_af / cos(30), h = nut_depth + 1, $fn = 6);
    }
}

module lug_block() {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x_end - x0)
        hull() {
            translate([-lug_w / 2, 0]) square([lug_w, 1]);
            for (s = [-1, 1]) translate([s * (lug_w / 2 - 3), lug_top - 3]) circle(r = 3);
        }
}

// Magnet geometry at ON: axis along -X (the paddle swings onto it), centre at (y = R_arm, z = z_m).
x_mag_face = x_pin - paddle_t / 2;
module magnet_holder() {
    hull() {
        translate([x0, R_arm, z_m]) rotate([0, 90, 0]) cylinder(d = magnet_d + 4, h = x_mag_face - 0.3 - x0);
        translate([x0, ear_y - ear_w / 2, 0]) cube([x_mag_face - 0.3 - x0, ear_w, ear_h]);
    }
    // web to the lug
    hull() {
        translate([x0, R_arm - 4, z_m - 4]) cube([x_mag_face - 0.3 - x0, 1, 8]);
        translate([x0, 0, r_b]) cube([x_mag_face - 0.3 - x0, 1, 6]);
    }
}
module magnet_cavity() {
    translate([x_mag_face - magnet_h - 0.01, R_arm, z_m]) rotate([0, 90, 0]) cylinder(d = magnet_d + 0.4, h = magnet_h + 5);
    translate([x_mag_face - magnet_h - 5, R_arm, z_m]) rotate([0, 90, 0]) cylinder(d = 3.4, h = 10);          // M3 screw into its back
    translate([x_mag_face - magnet_h - 5, R_arm + 6, z_m]) rotate([0, 90, 0]) cylinder(d = 3.5, h = 10);      // its two wires
}

// Everywhere the lever goes between psi_a and psi_b, for cutting clearance into the lug (2D slab + 3D paddle).
module lever_outline() {
    union() {
        polygon(concat([[0, 0]], cam_pts));
        circle(r = cam_low);
        hull() {
            circle(d = handle_w);
            rotate(beta_h) translate([R_arm - paddle_w / 2 + 1.5, -handle_w / 2]) square([1, handle_w]);
        }
        hull() { circle(r = cam_low); translate(nose_c(0)) circle(r = nose_r); }     // the nose the button pushes
    }
}
// The plate's outline: a square with its corners cut off (in the paddle's own plane: along the arm x round radius
// R_arm, up z).
module plate_2d() {
    w = plate_w / 2; c = plate_c;
    polygon([[-w + c, -w], [w - c, -w], [w, -w + c], [w, w - c], [w - c, w], [-w + c, w], [-w, w - c], [-w, -w + c]]);
}
// An eight-sided prism in the paddle's plane, from n0 to n1 across the arm (lever frame).
module paddle_prism(grow, n0, n1) {
    rotate([0, 0, beta_h]) translate([R_arm, n1, z_m_off]) rotate([90, 0, 0]) linear_extrude(n1 - n0) offset(delta = grow) plate_2d();
}
module paddle_box(grow = 0) { paddle_prism(1 + grow, -paddle_t / 2 - grow, paddle_t / 2 + grow); }
module lever_sweep(psi_a, psi_b) {
    translate([x_pin, 0, r_b]) {
        translate([0, 0, -slot_t / 2]) linear_extrude(slot_t) offset(r = 0.4)
            union() { for (p = [psi_a:2.5:psi_b]) rotate(p) lever_outline(); rotate(psi_b) lever_outline(); }
        // (the paddle's own clearance is hood_swept(0.6), cut in ring_top: smooth, so it crosses the ring cleanly)
    }
}

module ring_top() {
    difference() {
        // the lever's clearance cut also relieves the ring's top locally, under the paddle's path
        difference() {
            union() {
                intersection() {
                    ring_shell();
                    translate([x0 - 1, -60, split_gap / 2]) cube([x_end - x0 + 2, 120, 60]);
                }
                lug_block();
                magnet_holder();
                // OFF stop: a block behind the lever at the lug's end; the lever's clearance cut leaves a face just past OFF
                translate([x_end - 0.5, -lug_w / 2 + 0.3, r_b - slot_t / 2 - 2.3]) cube([x_pin + 8.5 - x_end, lug_w / 2 + 2.7, slot_t + 4.6]);
                btn_guide_block();
                btn_sleeve();
            }
            lever_sweep(-1, psi_on + 3);
            hood_swept(0.6);    // smooth relief under the paddle's path (crosses the ring cleanly)
        }
        grip_bore();
        // the bore, open at the housing end (the end bush closes it), ending at the follower's OFF position
        translate([x0 - 1, 0, r_b]) rotate([0, 90, 0]) cylinder(d = bore_d, h = x_fol1 - x0 + 1);
        // channel for sliding the lever in from the side, before the pin goes in
        translate([x_pin - cam_h(psi_on + psi_over) - 0.6, 0, r_b - slot_t / 2]) cube([cam_h(psi_on + psi_over) + cam_low + 1.2, 60, slot_t]);
        // pin: through the top wall, blind into the ring below
        translate([x_pin, 0, r_b - slot_t / 2 - 3]) cylinder(d = pin_hole_fix, h = 30, $fn = 24);
        magnet_cavity();
        for (x = hood_y) translate([x, -4.37, lug_top - 3.5]) cylinder(d = hood_screw, h = 10, $fn = 20);   // hood screws' inserts
        // button: the bore its head slides in, and the hole in the outer wall for its stem
        translate([x_btn, y_bw_in, r_b]) rotate([-90, 0, 0]) cylinder(d = btn_bore, h = btn_tip(psi_on) + 5 - y_bw_in);
        translate([x_btn, y_bw_out - 1, r_b]) rotate([-90, 0, 0]) cylinder(d = btn_stem_d + 0.8, h = btn_wall + 2);
        btn_sleeve_bore();
        // window over the adjuster wheel: turn it with a small screwdriver on its teeth
        translate([x_head0 - pc_max - 0.6, -2.25, r_b]) cube([pc_max + head_l + 1.2, 4.5, 20]);
        screw_holes(true);
    }
}

module btn_guide_block() {
    gx = x_btn - btn_bore / 2 - 2.5;
    gz = r_b - btn_bore / 2 - 1.5;
    translate([gx, y_bw_out, gz]) cube([btn_bore + 5, btn_tip(psi_on) + 1.5 - y_bw_out, btn_bore + 3]);
    // 45 deg web from the lug's side out to the guide, so the ring top prints without support (on its housing end)
    hull() {
        translate([gx, y_bw_out, gz]) cube([0.1, -lug_w / 2 + 1 - y_bw_out, btn_bore + 3]);
        translate([gx - (-lug_w / 2 + 1 - y_bw_out), -lug_w / 2, gz]) cube([0.1, 1, btn_bore + 3]);
    }
}

// The button's sleeve: a round tube in front of the guide; the cap slides in it, so the button is held at both ends.
module btn_sleeve() {
    // its outer front edge is chamfered to match the flare
    translate([x_btn, y_bw_out + 1, r_b]) rotate([90, 0, 0]) {
        L = y_bw_out + 1 - y_sl_front;
        cylinder(r = sleeve_r, h = L - 1);
        translate([0, 0, L - 1 - 0.01]) cylinder(r1 = sleeve_r, r2 = sleeve_r - 1, h = 1.01);
    }
}
// Its bore: round, with a flat-topped point on the side that is up when ring_top prints (+X), so it needs no support.
module btn_sleeve_bore() {
    r = btn_cap_d / 2 + 0.2;
    translate([x_btn, y_bw_out + 0.01, r_b]) rotate([90, 0, 0]) {
        linear_extrude(y_bw_out - y_sl_front + 1) intersection() {
            hull() { circle(r = r); translate([r * sqrt(2) - 0.01, 0]) square(0.02, center = true); }
            translate([-20, -20]) square([20 + r + 0.8, 40]);
        }
        translate([0, 0, y_bw_out - y_sl_front - btn_flare]) cylinder(r1 = r, r2 = r + btn_flare, h = btn_flare + 0.01);   // flared rim
    }
}

module ring_bottom() {
    difference() {
        intersection() {
            ring_shell();
            translate([x0 - 1, -60, -60 - split_gap / 2]) cube([x_end - x0 + 2, 120, 60]);
        }
        grip_bore();
        screw_holes(false);
    }
}

// The pad's screw at OFF: M3 hex head (steel) on the pad side, keyed in the end bush's hex hole.
module adj_screw() {
    translate([x_scr_head, 0, r_b]) rotate([0, 90, 0]) {
        rotate([0, 0, 30]) cylinder(d = scr_af / cos(30), h = scr_k, $fn = 6);
        cylinder(d = 2.9, h = scr_k + scr_l, $fn = 16);
    }
}
module adj_screw_turned(a) { translate([x_scr_head, 0, r_b]) rotate([0, 90, 0]) rotate([0, 0, 30 + a]) cylinder(d = scr_af / cos(30), h = scr_k, $fn = 6); }
module adj_nut() {
    translate([x_head0 - anut_out, 0, r_b]) rotate([0, 90, 0]) rotate([0, 0, wheel_a]) difference() {
        rotate([0, 0, 30]) cylinder(d = anut_af / cos(30), h = anut_h, $fn = 6);
        translate([0, 0, -1]) cylinder(d = 3, h = anut_h + 2, $fn = 16);
    }
}
module wheel_2d() {
    polygon([for (i = [0:2 * whl_teeth - 1]) let(a = i * 180 / whl_teeth) (i % 2 == 0 ? head_d / 2 : head_d / 2 - whl_tooth) * [cos(a), sin(a)]]);
}
// The adjuster wheel at OFF: the force spring sits on its outboard face, the nut in a pocket on its housing side.
module adjuster() {
    translate([x_head0, 0, r_b]) rotate([0, 90, 0]) rotate([0, 0, wheel_a]) difference() {
        linear_extrude(head_l) wheel_2d();
        translate([0, 0, -0.01]) rotate([0, 0, 30]) cylinder(d = (anut_af + 0.1) / cos(30), h = anut_in + 0.01, $fn = 6);
        translate([0, 0, -1]) cylinder(d = 3.4, h = head_l + 2, $fn = 20);
    }
}
module pad() {
    translate([x0 - pad_out, 0, r_b]) rotate([0, 90, 0]) cylinder(d = pad_d, h = pad_t);
}
// Follower at OFF: a disc in the bore, resting on the bore's end.
module follower() {
    translate([x_fol0, 0, r_b]) rotate([0, 90, 0]) cylinder(d = head_d, h = fol_t);
}
// End bush: pressed (and glued) into the bore's mouth after the stack is loaded; the return spring bears on it.
// Its hex hole keys the screw's head, so turning the wheel moves the screw instead of spinning it.
module end_bush() {
    difference() {
        translate([x0, 0, r_b]) rotate([0, 90, 0]) cylinder(d = bore_d - 0.05, h = wall_t);
        translate([x0 - 1, 0, r_b]) rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(d = (scr_af + 0.3) / cos(30), h = wall_t + 2, $fn = 6);
    }
}

// Lever in its own frame: pin on the origin, pin axis = Z, the cam plate centred on z = 0.
module cam_lever_local() {
    difference() {
        union() {
            translate([0, 0, -cam_t / 2]) linear_extrude(cam_t) lever_outline();
            paddle_box();
        }
        translate([0, 0, -50]) cylinder(d = pin_hole_free, h = 100, $fn = 24);
        // pocket for the steel armature, on the leading face (the face that meets the magnet)
        paddle_prism(0.2, paddle_t / 2 - plate_t, paddle_t / 2 + 1);
    }
}
module armature_local() { paddle_prism(0, paddle_t / 2 - plate_t, paddle_t / 2); }

// Button at OFF: head (pushes the lever's nose) and stem; the cap is glued on after the stem is through the wall.
module button() {
    translate([x_btn, y_bw_in, r_b]) rotate([-90, 0, 0]) cylinder(d = btn_head_d, h = btn_head_l);
    translate([x_btn, y_cap_in - btn_socket + 0.3, r_b]) rotate([-90, 0, 0]) cylinder(d = btn_stem_d, h = y_bw_in - (y_cap_in - btn_socket + 0.3) + 0.01);
}
// The cap: a short piston in the sleeve, glued on the stem. Its face is dished for the fingertip, with a rounded edge.
module button_cap() {
    cr = btn_cap_d / 2;
    dish_w = cr - btn_edge_r + 0.6;                          // the dish's radius on the face
    dish_R = (dish_w * dish_w + btn_dish * btn_dish) / (2 * btn_dish);
    difference() {
        translate([x_btn, y_cap_in, r_b]) rotate([90, 0, 0]) rotate_extrude($fn = 96)   // profile: x = radius, y = toward the face
            union() {
                square([cr, btn_cap_l - btn_edge_r]);
                square([cr - btn_edge_r, btn_cap_l]);
                translate([cr - btn_edge_r, btn_cap_l - btn_edge_r]) circle(r = btn_edge_r, $fn = 32);
            }
        translate([x_btn, y_cap_in - btn_socket, r_b]) rotate([-90, 0, 0]) cylinder(d = btn_stem_d + 0.1, h = btn_socket + 1);
        translate([x_btn, y_cap_f - dish_R + btn_dish, r_b]) sphere(r = dish_R, $fn = 96);
    }
}
module button_at(psi) { translate([0, btn_tip(psi) - btn_tip(0), 0]) { button(); button_cap(); } }
module cam_lever_at(psi) { translate([x_pin, 0, r_b]) rotate([0, 0, psi]) cam_lever_local(); }
module armature_at(psi) { translate([x_pin, 0, r_b]) rotate([0, 0, psi]) armature_local(); }
module follower_at(psi) { translate([-D_of(psi), 0, 0]) follower(); }
module stack_at(psi, housing = true) { translate([-head_d_of(psi, housing), 0, 0]) { adj_screw(); adj_nut(); adjuster(); pad(); } }

module coil(L, od, wire, n) {
    linear_extrude(height = L, twist = -360 * n, slices = n * 24)
        translate([(od - wire) / 2, 0]) circle(d = wire, $fn = 10);
}
module springs_at(psi, housing = true) {
    hd = head_d_of(psi, housing);
    d = D_of(psi);
    translate([x_head1 - hd, 0, r_b]) rotate([0, 90, 0]) coil(L_fs_off - (d - hd), spring_od, spring_wire, spring_coils);
    translate([x_wall1, 0, r_b]) rotate([0, 90, 0]) coil(L_rs_off - hd, rspring_od, rspring_wire, 5);
}
module magnet_part() {
    translate([x_mag_face - magnet_h, R_arm, z_m]) rotate([0, 90, 0]) {
        cylinder(d = magnet_d, h = magnet_h - 0.5);
        translate([0, 0, magnet_h - 0.5]) cylinder(d = magnet_d - 1, h = 0.5);
    }
}
module magnet_wires() {
    for (dz = [-1, 1]) translate([x_mag_face - magnet_h - 2.5, R_arm + 6, z_m + dz * 0.8]) rotate([0, -90, 0]) cylinder(d = 1.4, h = 10, $fn = 8);
}
module pin_part() { translate([x_pin, 0, r_b - slot_t / 2 - 3]) cylinder(d = pin_d, h = 12, $fn = 24); }

module clamp_screws() {
    for (s = [-1, 1]) translate([x_scr(s), s * ear_y, 0]) {
        translate([0, 0, ear_h - screw_head_depth]) cylinder(d = 5.5, h = 3);
        translate([0, 0, -ear_h + 0.3]) cylinder(d = 3, h = 2 * ear_h - screw_head_depth);
        translate([0, 0, -ear_h + 0.3]) cylinder(d = nut_af / cos(30) - 0.4, h = 4, $fn = 6);
    }
}

// Fitting tool: a fork as thick as lug_gap. Slip it over the grip against the housing, push the ring up to it, tighten.
module gap_gauge() {
    difference() {
        hull() for (x = [-24, 24], y = [0, 40]) translate([x, y]) circle(r = 6);
        hull() { circle(d = grip_flange_d + 1); translate([0, -20]) circle(d = grip_flange_d + 1); }
    }
}

// ------------------------- HOOD -------------------------
// Everything the hood must clear: the paddle and the arm, over the whole swing (OFF stop to ON), grown by g.
module hood_swept(g) {
    translate([x_pin, 0, r_b]) {
        // the paddle's outline spun round the pin (widened for the paddle's thickness), plus the paddle at each end
        extra = pow(paddle_t / 2 + g, 2) / (2 * (R_arm - plate_w / 2 - 1));
        rotate([0, 0, beta_h - 5.5]) rotate_extrude(angle = psi_on + 5.5, $fn = 144)   // (ends inside the end caps: no shared faces)
            translate([R_arm, z_m_off]) hull() { offset(delta = 1 + g) plate_2d(); translate([extra, 0]) offset(delta = 1 + g) plate_2d(); }
        rotate([0, 0, -6]) paddle_box(g);
        rotate([0, 0, psi_on + 0.5]) paddle_box(g);
        translate([0, 0, -cam_t / 2 - g]) linear_extrude(cam_t + 2 * g) offset(r = g)
            for (p = [-6:3:psi_on + 1]) rotate(p) hull() {
                circle(d = handle_w);
                rotate(beta_h) translate([R_arm - paddle_w / 2 + 1.5, -handle_w / 2]) square([1, handle_w]);
            }
    }
}
hood_y = [x_fol1 + 1.63, x_end - 1.77];   // its two screws, on the lug's top (x positions), at y = -4.37
module hood_flange() {
    translate([x_fol1 + 0.3, -7.5, lug_top - 0.5]) cube([x_end - 0.3 - x_fol1 - 0.3, 7.5 + lug_w / 2, hood_wall + 1.0]);   // its underside sits in the lug (subtracted), not on its top face
}
module hood() {
    difference() {
        intersection() {
            union() {
                hull() {
                    hood_swept(hood_clear + hood_wall);
                    hood_flange();
                }
            }
            // open underneath: only above the grip's top + hood_floor, and outside the grip
            translate([-50, -100, grip_r + hood_floor]) cube([200, 200, 100]);
        }
        hood_swept(hood_clear);
        // keep off the ring top's solid parts (the hood rests on them)
        lug_block();
        // and leave the low strip beside the lug open (underneath, out of sight): it left a sliver there
        translate([x0 - 1, -20, 0]) cube([x_end - x0 + 2.37, 20 + lug_w / 2 + 1.63, r_b + 0.13]);
        magnet_holder();
        btn_guide_block();
        translate([x_end - 0.5, -lug_w / 2 + 0.3, r_b - slot_t / 2 - 2.3]) cube([x_pin + 8.5 - x_end, lug_w / 2 + 2.7, slot_t + 4.6]);
        translate([x_mag_face - magnet_h, R_arm, z_m]) rotate([0, 90, 0]) cylinder(d = magnet_d + 0.4, h = magnet_h + 0.6);
        ring_shell();
        // the lever's nose and the button's way, and the screws
        translate([x_pin, 0, r_b - cam_t / 2 - 1]) linear_extrude(cam_t + 2) offset(r = 1.45)
            for (p = [-6:3:psi_on + 1]) rotate(p) hull() { circle(r = cam_low); translate(nose_c(0)) circle(r = nose_r); }
        for (x = hood_y) translate([x, -4.37, 0]) cylinder(d = 2.4, h = 100, $fn = 16);
        for (x = hood_y) translate([x, -4.37, lug_top + hood_wall + 0.5 - 1.2]) cylinder(d = 4.2, h = 10, $fn = 24);   // screw heads
        // the magnet's wires leave the holder's back: nothing here, the hood stops at the holder
    }
}

// ------------------------- PLACEMENT ON THE BIKE -------------------------
module ring_frame(th = throttle_a) {
    rotate([th, 0, 0]) rotate([lug_a - 90, 0, 0]) mirror([0, lever_side < 0 ? 1 : 0, 0]) children();
}

// Section cut. render() turns the cut part into one mesh first, so its cut faces keep the part's colour in preview.
module cut(c) {
    if (SECTION) color(c) render() intersection() { children(); translate([-200, -400, -200]) cube([400, 400, 400]); }
    else color(c) children();
}

C_RING = [0.20, 0.21, 0.23];
C_LEVER = [0.27, 0.28, 0.31];   // the lever and paddle: body colour (it is not something you press)
C_BUTTON = [0.93, 0.47, 0.13];  // the only control: the front button
C_PLUNGER = [0.78, 0.80, 0.82];
C_STEEL = [0.62, 0.63, 0.66];

module unit(psi = lever_psi, th = throttle_a, housing = true) {
    ring_frame(th) {
        cut(C_RING) ring_top();
        cut(C_RING) end_bush();
        cut(C_RING) ring_bottom();
        cut(C_LEVER) cam_lever_at(psi);
        cut(C_STEEL) armature_at(psi);
        cut(C_PLUNGER) translate([-head_d_of(psi, housing), 0, 0]) adjuster();
        cut(C_STEEL) translate([-head_d_of(psi, housing), 0, 0]) { adj_screw(); adj_nut(); }
        cut([0.1, 0.1, 0.1]) translate([-head_d_of(psi, housing), 0, 0]) pad();
        cut([0.90, 0.90, 0.92]) follower_at(psi);
        cut([0.85, 0.85, 0.80]) springs_at(psi, housing);
        cut(MAGNET_ON ? [0.95, 0.20, 0.12] : [0.45, 0.46, 0.50]) magnet_part();
        if (!SECTION) color([0.8, 0.1, 0.1]) magnet_wires();
        color([0.75, 0.75, 0.78]) pin_part();
        cut(C_STEEL) clamp_screws();
        cut([0.30, 0.31, 0.34]) translate([0, btn_tip(psi) - btn_tip(0), 0]) button();
        cut(C_BUTTON) translate([0, btn_tip(psi) - btn_tip(0), 0]) button_cap();
        if (SHOW_HOOD) cut([0.17, 0.18, 0.20]) hood();
    }
}

module housing_dummy() {
    translate([-housing_len, 0, 0]) rotate([90, 0, 90]) linear_extrude(housing_len)
        offset(r = 6) offset(delta = -6) translate([-housing_back, -housing_down]) square([housing_back + housing_front, housing_down + housing_up]);
}
// Brake lever (drawing and check only): perch inboard of the housing, blade in front of the grip, fully pulled.
module brake_blade() {
    hull() {
        translate([-housing_len - 12, brake_clear_y + 7, 0]) rotate([0, 90, 0]) cylinder(d = 14, h = 10);
        translate([105, brake_clear_y + 4.5, -4]) rotate([0, 90, 0]) cylinder(d = 9, h = 4);
    }
}

module bike() {
    color([0.75, 0.76, 0.78]) translate([-90, 0, 0]) rotate([0, 90, 0]) cylinder(d = bar_d, h = 90 + grip_len + 10);
    color([0.12, 0.12, 0.12]) difference() {
        union() {
            translate([0.8, 0, 0]) rotate([0, 90, 0]) cylinder(d = grip_flange_d, h = grip_flange_w - 0.8);
            translate([grip_flange_w, 0, 0]) rotate([0, 90, 0]) cylinder(d = grip_d, h = grip_len - grip_flange_w);
        }
        for (x = [x_end + 8:6:grip_len - 6]) translate([x, 0, 0]) rotate([0, 90, 0])
            difference() { cylinder(d = grip_d + 1, h = 2); cylinder(d = grip_d - 1, h = 2); }
    }
    color([0.30, 0.30, 0.32]) translate([grip_len, 0, 0]) rotate([0, 90, 0]) cylinder(d = 30, h = 18);
    color([0.17, 0.18, 0.20]) housing_dummy();
    color([0.55, 0.56, 0.58]) {
        translate([-housing_len - 22, 0, 0]) rotate([0, 90, 0]) cylinder(d = 32, h = 20);
        translate([-housing_len - 22, 10, -8]) cube([20, brake_clear_y - 8, 16]);
        brake_blade();
    }
}

// ------------------------- OUTPUT -------------------------
module view() {
    if (VIEW_RING) mirror([0, lever_side < 0 ? 1 : 0, 0]) rotate([-(lug_a - 90), 0, 0]) rotate([-throttle_a, 0, 0]) children();
    else children();
}
if (PART == "assembly") view() {
    unit();
    if (SHOW_BIKE) bike();
}
else if (PART == "exploded") view() {
    e = EXPLODE;
    ring_frame(0) {
        color(C_RING) render() ring_top();
        color(C_RING) translate([0, 0, -34 * e]) render() ring_bottom();
        color(C_STEEL) translate([0, 0, -34 * e]) for (s = [-1, 1]) translate([x_scr(s), s * ear_y, -ear_h - 8 * e]) {
            cylinder(d = 3, h = 16); cylinder(d = nut_af / cos(30) - 0.4, h = 4, $fn = 6);
        }
        color(C_STEEL) for (s = [-1, 1]) translate([x_scr(s), s * ear_y, ear_h + 8 * e]) {
            cylinder(d = 3, h = 13); translate([0, 0, 13]) cylinder(d = 5.5, h = 3);
        }
        translate([-30 * e, -44 * e, 6 * e]) {
            color([0.1, 0.1, 0.1]) translate([-26 * e, 0, 0]) pad();
            color(C_STEEL) translate([-18 * e, 0, 0]) adj_screw();
            color(C_RING) translate([-9 * e, 0, 0]) end_bush();
            color([0.85, 0.85, 0.80]) translate([x_wall1 - 3 * e, 0, r_b]) rotate([0, 90, 0]) coil(L_rs_off, rspring_od, rspring_wire, 5);
            color(C_STEEL) translate([2 * e, 0, 0]) adj_nut();
            color(C_PLUNGER) translate([5 * e, 0, 0]) render() adjuster();
            color([0.85, 0.85, 0.80]) translate([x_head1 + 9 * e, 0, r_b]) rotate([0, 90, 0]) coil(L_fs_off, spring_od, spring_wire, spring_coils);
            color([0.90, 0.90, 0.92]) translate([16 * e, 0, 0]) follower();
        }
        color(C_LEVER) translate([16 * e, 0, 26 * e]) render() cam_lever_at(0);
        color(C_STEEL) translate([16 * e, 0, 26 * e]) translate([x_pin, 0, r_b]) rotate([0, 0, 0]) rotate([0, 0, beta_h]) translate([0, 10 * e, 0]) rotate([0, 0, -beta_h]) armature_local();
        color([0.75, 0.75, 0.78]) translate([0, 0, 50 * e]) pin_part();
        color([0.45, 0.46, 0.50]) translate([-12 * e, 14 * e, 0]) magnet_part();
        color([0.30, 0.31, 0.34]) translate([16 * e, -20 * e, 0]) button();
        color(C_BUTTON) translate([16 * e, -32 * e, 0]) button_cap();
        color([0.17, 0.18, 0.20]) translate([0, 18 * e, 34 * e]) render() hood();
    }
}
// Printable parts, in print orientation
else if (PART == "ring_top") translate([0, 0, -x0]) rotate([0, -90, 0]) ring_top();         // on its housing end
else if (PART == "ring_bottom") translate([0, 0, -x0]) rotate([0, -90, 0]) ring_bottom();
else if (PART == "adjuster") translate([0, 0, x_head1]) rotate([0, 90, 0]) translate([0, 0, -r_b]) adjuster();       // nut pocket up
else if (PART == "follower") translate([0, 0, -x_fol0]) rotate([0, -90, 0]) translate([0, 0, -r_b]) follower();
else if (PART == "end_bush") translate([0, 0, -x0]) rotate([0, -90, 0]) translate([0, 0, -r_b]) end_bush();
else if (PART == "cam_lever") mirror([0, lever_side < 0 ? 1 : 0, 0])           // pin upright, on the paddle's lower edge (support under the cam plate)
    translate([0, 0, paddle_h / 2 - z_m_off]) cam_lever_local();
else if (PART == "pad") cylinder(d = pad_d, h = pad_t);
else if (PART == "gap_gauge") linear_extrude(lug_gap) gap_gauge();
else if (PART == "hood") mirror([0, lever_side < 0 ? 1 : 0, 0]) translate([0, 0, -(grip_r + hood_floor)]) hood();   // open side down
else if (PART == "button") translate([0, 0, y_bw_in + btn_head_l]) rotate([-90, 0, 0]) translate([-x_btn, 0, -r_b]) button();   // head down
else if (PART == "button_cap") rotate([-90, 0, 0]) translate([-x_btn, -y_cap_in, -r_b]) button_cap();             // socket end down

// ------------------------- INTERFERENCE CHECKS (ring frame) -------------------------
// Expected: "empty" = no overlap; "touch" = zero volume; "collide" = must have volume.
module housing_ring_frame(th) {
    mirror([0, lever_side < 0 ? 1 : 0, 0]) rotate([-(lug_a - 90), 0, 0]) rotate([-th, 0, 0]) housing_dummy();
}
module brake_ring_frame(th) {
    mirror([0, lever_side < 0 ? 1 : 0, 0]) rotate([-(lug_a - 90), 0, 0]) rotate([-th, 0, 0]) brake_blade();
}
module grip_solid() { translate([0.8, 0, 0]) rotate([0, 90, 0]) cylinder(r = grip_r, h = grip_len); }
module lever_all(p) { cam_lever_at(p); armature_at(p); }

if (PART == "check_off")          intersection() { lever_all(0); ring_top(); }                                   // empty
if (PART == "check_sweep")        for (p = [0:9:psi_on]) intersection() { lever_all(p); ring_top(); }           // empty
if (PART == "check_follower")     for (p = [0, psi_on]) intersection() { follower_at(p); ring_top(); }          // touch (it rests on the bore's end)
if (PART == "check_plunger")      for (p = [0, psi_on]) intersection() { stack_at(p); ring_top(); }             // empty
if (PART == "check_bush")         for (p = [0, psi_on]) intersection() { stack_at(p); end_bush(); }             // empty
if (PART == "check_on_magnet")    intersection() { lever_all(psi_on); magnet_part(); }                          // touch
if (PART == "check_magnet_fit")   intersection() { magnet_part(); ring_top(); }                                 // empty
if (PART == "check_hood")         intersection() { hood(); union() { ring_top(); magnet_part(); button_at(0); button_at(psi_on); } }   // touch (it rests on the lug)
if (PART == "check_hood_sweep")   for (p = [-4:6:psi_on]) intersection() { hood(); cam_lever_at(p); }          // empty
if (PART == "check_button")       for (p = [0, psi_on]) intersection() { button_at(p); ring_top(); }            // touch (the head rests on the wall at OFF)
if (PART == "check_grip")         intersection() {                                                             // empty
                                      grip_solid();
                                      union() { for (p = [0:9:psi_on]) lever_all(p); stack_at(psi_on, false); magnet_part(); btn_guide_block(); btn_sleeve(); button_at(0); hood(); }
                                  }
if (PART == "check_housing")      for (th = [0:20:100]) intersection() {                                        // empty
                                      housing_ring_frame(th);
                                      union() { ring_top(); ring_bottom(); lever_all(0); lever_all(psi_on); stack_at(0); hood(); }
                                  }
if (PART == "check_brake")        intersection() {                                                             // empty
                                      brake_ring_frame(0);
                                      union() { ring_top(); lever_all(0); lever_all(psi_on); button_at(0); button_at(psi_on); hood(); }
                                  }
// must collide
if (PART == "check_off_stop")     intersection() { cam_lever_at(-8); ring_top(); }                              // the lug stops the lever past OFF
if (PART == "check_on_stop")      intersection() { lever_all(psi_on + 1.5); magnet_part(); }                    // the magnet stops it at ON
if (PART == "check_cam_bear")     intersection() { translate([0.1, 0, 0]) follower_at(psi_on / 2); cam_lever_at(psi_on / 2); }  // the cam pushes the follower
if (PART == "check_button_bear")  intersection() { translate([0, 0.1, 0]) button_at(psi_on / 2); cam_lever_at(psi_on / 2); }  // the button pushes the nose
if (PART == "check_on_pad_reach") intersection() { stack_at(psi_on); translate([0.1, 0, 0]) housing_ring_frame(0); }  // the pad reaches the housing
if (PART == "check_screw_key")    intersection() { adj_screw_turned(30); end_bush(); }                          // the bush keys the screw's head
