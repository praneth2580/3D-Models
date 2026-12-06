/*
  Mechanical cruise control (friction throttle lock) for any motorcycle, with a hold-to-run magnet
  Version: 0.1 concept prototype
  Units: millimetres. OpenSCAD 2021.01.

  WHAT IT DOES
    A two-piece ring clamps onto the throttle grip, right next to the switch housing, and turns with the grip.
    A rubber (TPU) pad on a plunger faces the housing's outboard face.
      OFF: a light spring keeps the pad clear of the housing.
      ON:  press the paddle in, toward the housing. The lever's cam pushes the plunger through a stiffer spring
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
// "assembly", "exploded", "ring_top" (lug and magnet holder), "ring_bottom", "plunger", "follower", "end_bush",
// "cam_lever", "pad" (TPU), "gap_gauge" (fitting tool), "none" (asserts only).
// Interference checks: "check_off", "check_sweep", "check_follower", "check_plunger", "check_bush", "check_on_magnet",
// "check_magnet_fit", "check_grip", "check_housing", "check_brake"; must collide: "check_off_stop",
// "check_on_stop", "check_cam_bear", "check_on_pad_reach".
PART = "assembly";
lever_psi = 0;          // assembly: lever angle (0 = OFF, psi_on = ON)
throttle_a = 0;         // assembly: throttle opening, degrees of grip rotation (+ = opening)
MAGNET_ON = false;      // assembly: draw the magnet as powered
SHOW_BIKE = true;       // assembly: draw the bar, grip, switch housing and brake lever
SECTION = false;        // assembly: cut away the front half (ring frame y > 0) to show the inside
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
lug_a = 90;             // SELECT: where the lug sits round the grip, throttle closed (90 = on top, 120 = top-rear, 60 = top-front)
lever_side = 1;         // SELECT: 1 = paddle and magnet in front (index finger), -1 = behind (thumb); mirrors the lever
lug_gap = 2.5;          // SELECT: gap from the switch housing to the ring's inboard face when fitted, 2.0-3.5. This sets the hold: smaller gap = more friction

// ------------------------- FORCE SPRING -------------------------
// Pushes the pad onto the housing at ON, and pushes the lever back to OFF when the magnet lets go.
spring_od = 9.0;        // SELECT: outside diameter, 8.5-10 mm
spring_wire = 1.2;      // SELECT: wire diameter
spring_free = 10.0;     // SELECT: free length
spring_solid = 6.0;     // SELECT: length when squashed flat (coils touching)
spring_k = 15.0;        // MEASURE: rate in N/mm. Press it on a kitchen scale: (grams / 1000 x 9.81) / mm squashed
spring_coils = 4;       // drawing only

// ------------------------- RETURN SPRING -------------------------
// A light spring round the plunger's nose: lifts the pad off the housing at OFF.
rspring_od = 8.0;       // SELECT: outside diameter, 7-10 mm
rspring_wire = 0.4;     // SELECT
rspring_free = 6.0;     // SELECT
rspring_solid = 2.0;    // SELECT
rspring_k = 0.3;        // SELECT: N/mm, about (any light spring)

// ------------------------- HOLDING MAGNET -------------------------
// 12 V DC holding electromagnet ("electric lifting magnet", type P20/15): a round coil with an M3 thread in its
// back. Its armature is a flat mild-steel plate glued into the lever's paddle.
magnet_d = 20;          // SELECT: diameter
magnet_h = 15;          // SELECT: length
magnet_pull = 25;       // SELECT: rated holding force, N (2.5 kg)
plate_w = 20;           // SELECT: armature: square mild-steel plate (not stainless), plate_w x plate_w x plate_t
plate_t = 3;            // SELECT

// ------------------------- FRICTION -------------------------
mu = 0.5;               // PROVISIONAL: friction coefficient of the TPU pad on the housing's plastic (dry; less when wet)
mu_cam = 0.3;           // PROVISIONAL: printed cam on the printed follower, and the lever on its pin
throttle_torque = 0.25; // MEASURE: torque the throttle's return spring makes at a cruising opening, in N m (see README: string + luggage scale)

// ------------------------- DESIGN VALUES (normally left alone) -------------------------
gap_min = 2.0;          // allowed lug_gap range
gap_max = 3.5;
squeeze = 0.3;          // ring bore is this much smaller than the grip (radius), so the clamp bites
split_gap = 0.8;        // gap between the ring halves before tightening
ring_wall = 3.5;
ear_h = 10;             // clamp ears, each side of the split
ear_w = 7;
screw_clear = 3.4;      // M3 clamp screws
screw_head_d = 6.2;
screw_head_depth = 3;
nut_af = 5.6;           // M3 nyloc, across flats + clearance
nut_depth = 4.2;

bore_d = 11.0;          // plunger bore
wall_t = 2.0;           // end bush: closes the bore at the housing end, the nose slides through it
nose_d = 6.0;
pad_d = 6.0;
pad_t = 2.0;
pad_recess = 0.5;       // the pad sits this deep in a recess in the nose
pad_out = 1.5;          // pad face beyond the lug face at OFF
head_d = 10.6;
head_l = 3.0;
L_rs_off = 4.5;         // return spring length at OFF (head to wall)
fol_t = 3.0;            // follower: a disc in the bore; the force spring on one side, the cam on the other
cam_clear_off = 0.2;    // the cam stands this far off the follower at OFF (the follower rests on the bore's end)
lug_wall = 1.6;
lug_w = 18;
clevis_e = 5.5;         // lug beyond the pin

pin_d = 3.0;            // 3 mm steel dowel pin, radial, fixed in the lug
pin_hole_fix = 2.9;     // press fit in the lug
pin_hole_free = 3.3;    // the lever turns on it
cam_t = 5.0;            // lever plate thickness (the cam, the handle)
slot_t = cam_t + 0.4;

// Cam: lift toward the follower h(psi) = cam_low + cam_rise * (psi / psi_on)^cam_n. Still rising at ON, so the
// spring always pushes the lever back toward OFF; the magnet holds it.
cam_low = 3.5;
cam_rise = 3.4;
cam_n = 1.0;
psi_on = 50;
psi_over = 8;           // profile continues past ON (the magnet is the stop)
beta_h = 40;            // handle direction in the lever frame = world direction at OFF (ON = beta_h + psi_on = 90)
handle_w = 7;
R_arm = 24;             // pin to the armature centre
paddle_t = 8;
paddle_h = plate_w + 2;
paddle_w = plate_w + 2;
z_m_off = 4.0;          // magnet axis above the lever plate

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

function pad_clear_at(gap) = gap - pad_out;
pad_clear = pad_clear_at(lug_gap);  // pad face to the housing at OFF
head_travel_max = L_rs_off - rspring_solid;

// D = follower travel toward the housing; the head follows until the pad lands (or the return spring is solid).
function D_of(psi) = max(0, cam_h(psi) - h_off - cam_clear_off);
function head_d_of(psi, housing = true) = min(D_of(psi), housing ? pad_clear : head_travel_max);
function F_pad(psi) = D_of(psi) <= pad_clear ? 0 :
    spring_k * (spring_free - L_fs_off + D_of(psi) - pad_clear) - rspring_k * (rspring_free - L_rs_off + pad_clear);
F_on = F_pad(psi_on);
rise_eff = cam_rise - cam_clear_off;
T_hold = mu * F_on * r_b / 1000;    // N m
T_hold_min = mu * (spring_k * (spring_free - L_fs_off + rise_eff - pad_clear_at(gap_max))) * r_b / 1000;
T_hold_max = mu * (spring_k * (spring_free - L_fs_off + rise_eff - pad_clear_at(gap_min))) * r_b / 1000;
L_fs_on_min = L_fs_off - (D_of(psi_on + 1.5) - pad_clear_at(gap_min));   // shortest the force spring gets (the magnet stops the lever)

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
echo(str("CRUISE: pad clearance at OFF ", pad_clear, " mm; pad force at ON ", F_on, " N; hold torque ", T_hold, " N m (", T_hold_min, " .. ", T_hold_max, " over gaps ", gap_max, " .. ", gap_min, "); throttle needs ", throttle_torque));
echo(str("CRUISE: spring torque at ON ", tau_on, " N mm; magnet must hold ", magnet_need, " N at ", R_arm, " mm (rated ", magnet_pull, " N); release margin ", rel_min, " mm/rad (> 0 = springs back on its own)"));

// ------------------------- CHECKS -------------------------
assert(r_b - bore_d / 2 >= grip_r + 1.5, "plunger bore too close to the grip");
assert(r_b - bore_d / 2 >= flange_r + 0.5, "plunger bore too close to the grip flange");
assert(r_b + pad_d / 2 <= housing_face_r, "the pad overhangs the housing face: move the lug (lug_a) or check housing_face_r");
assert(lug_gap >= gap_min && lug_gap <= gap_max, str("lug_gap must be ", gap_min, "-", gap_max, " mm"));
assert(pad_clear_at(gap_min) >= 0.4, "pad too close to the housing at OFF with the smallest lug_gap");
assert(head_travel_max >= pad_clear_at(gap_max) + 0.3, "return spring goes solid before the pad lands, at the largest lug_gap");
assert(rise_eff - pad_clear_at(gap_max) >= 1.0, "too little spring compression at ON with the largest lug_gap");
assert(L_fs_on_min >= spring_solid + 0.5, "force spring goes solid");
assert(spring_od <= bore_d - 0.4 && rspring_od <= head_d, "spring too fat for the bore");
assert(rspring_od - 2 * rspring_wire >= nose_d + 0.3, "return spring too thin for the nose");
assert(cam_low - pin_hole_free / 2 >= 1.8, "too little lever round the pin");
assert(s_max <= head_d / 2 - 1.0, "the cam's contact runs off the follower");
assert(rel_min >= 1.0, "the spring can't reliably push the lever back to OFF against friction: steeper cam or less mu_cam");
assert(magnet_pull >= 2.5 * magnet_need, "magnet too weak: longer R_arm, bigger magnet, or a gentler cam slope at ON");
assert(T_hold >= 1.2 * throttle_torque, "hold torque too low for your throttle: reduce lug_gap or use a stiffer spring");
assert(T_hold_max <= 1.2, "hold torque can exceed 1.2 N m: too hard to override, use a softer spring");
assert(R_arm + magnet_d / 2 + 2 <= brake_clear_y - 3, "the magnet holder comes within 3 mm of the brake lever: try lever_side = -1 or another lug_a");

// ------------------------- PARTS (ring frame, lug on +Z, OFF) -------------------------
module grip_bore() {
    x_flange = grip_flange_w + 0.5;
    translate([x_flange, 0, 0]) rotate([0, 90, 0]) cylinder(r = grip_r - squeeze, h = 100);
    translate([-1, 0, 0]) rotate([0, 90, 0]) cylinder(r = flange_r + 0.5, h = x_flange + 1);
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
        x = x0 + 8;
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
        translate([x_mag_face - magnet_h - 2.5, R_arm, z_m]) rotate([0, 90, 0]) cylinder(d = magnet_d + 4, h = magnet_h + 2.2);
        translate([x_mag_face - magnet_h - 2.5, ear_y - ear_w / 2, 0]) cube([magnet_h + 2.2, ear_w, ear_h]);
    }
    // web to the lug
    hull() {
        translate([x_mag_face - magnet_h - 2.5, R_arm - 4, z_m - 4]) cube([magnet_h + 2.2, 1, 8]);
        translate([x_mag_face - magnet_h - 2.5, 0, r_b]) cube([magnet_h + 2.2, 1, 6]);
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
            rotate(beta_h) translate([R_arm - paddle_w / 2, -handle_w / 2]) square([1, handle_w]);
        }
    }
}
module paddle_box(grow = 0) {
    rotate([0, 0, beta_h]) translate([R_arm - paddle_w / 2 - grow, -paddle_t / 2 - grow, z_m_off - paddle_h / 2 - grow])
        cube([paddle_w + 2 * grow, paddle_t + 2 * grow, paddle_h + 2 * grow]);
}
module lever_sweep(psi_a, psi_b) {
    translate([x_pin, 0, r_b]) {
        translate([0, 0, -slot_t / 2]) linear_extrude(slot_t) offset(r = 0.4)
            union() { for (p = [psi_a:2.5:psi_b]) rotate(p) lever_outline(); rotate(psi_b) lever_outline(); }
        for (p = [psi_a:3:psi_b - 0.01]) hull() { rotate([0, 0, p]) paddle_box(0.4); rotate([0, 0, min(p + 3, psi_b)]) paddle_box(0.4); }
    }
}

module ring_top() {
    difference() {
        union() {
            intersection() {
                ring_shell();
                translate([x0 - 1, -60, split_gap / 2]) cube([x_end - x0 + 2, 120, 60]);
            }
            difference() {
                union() { lug_block(); magnet_holder(); }
                lever_sweep(-1, psi_on + 3);
            }
        }
        grip_bore();
        // the bore, open at the housing end (the end bush closes it), ending at the follower's OFF position
        translate([x0 - 1, 0, r_b]) rotate([0, 90, 0]) cylinder(d = bore_d, h = x_fol1 - x0 + 1);
        // channel for sliding the lever in from the side, before the pin goes in
        translate([x_pin - cam_h(psi_on + psi_over) - 0.6, 0, r_b - slot_t / 2]) cube([cam_h(psi_on + psi_over) + cam_low + 1.2, 60, slot_t]);
        // pin: through the top wall, blind into the ring below
        translate([x_pin, 0, r_b - slot_t / 2 - 3]) cylinder(d = pin_hole_fix, h = 30, $fn = 24);
        magnet_cavity();
        screw_holes(true);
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

// Plunger at OFF: nose (pad end) through the wall, and the head (the force spring's seat).
module plunger() {
    difference() {
        union() {
            translate([x0, 0, r_b]) rotate([0, 90, 0]) cylinder(d = nose_d, h = x_head0 - x0 + 0.01);
            translate([x_head0, 0, r_b]) rotate([0, 90, 0]) cylinder(d = head_d, h = head_l);
        }
        translate([x0 - 0.01, 0, r_b]) rotate([0, 90, 0]) cylinder(d = pad_d + 0.3, h = pad_recess);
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
module end_bush() {
    difference() {
        translate([x0, 0, r_b]) rotate([0, 90, 0]) cylinder(d = bore_d - 0.05, h = wall_t);
        translate([x0 - 1, 0, r_b]) rotate([0, 90, 0]) cylinder(d = nose_d + 0.4, h = wall_t + 2);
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
        rotate([0, 0, beta_h]) translate([R_arm - plate_w / 2 - 0.2, paddle_t / 2 - plate_t, z_m_off - plate_w / 2 - 0.2])
            cube([plate_w + 0.4, plate_t + 1, plate_w + 0.4]);
        // finger ridges on the trailing face
        for (i = [-2:2]) rotate([0, 0, beta_h]) translate([R_arm + i * 3.5, -paddle_t / 2, z_m_off])
            cube([1.2, 1.2, paddle_h - 4], center = true);
    }
}
module armature_local() {
    rotate([0, 0, beta_h]) translate([R_arm - plate_w / 2, paddle_t / 2 - plate_t, z_m_off - plate_w / 2]) cube([plate_w, plate_t, plate_w]);
}

module cam_lever_at(psi) { translate([x_pin, 0, r_b]) rotate([0, 0, psi]) cam_lever_local(); }
module armature_at(psi) { translate([x_pin, 0, r_b]) rotate([0, 0, psi]) armature_local(); }
module follower_at(psi) { translate([-D_of(psi), 0, 0]) follower(); }
module plunger_at(psi, housing = true) { translate([-head_d_of(psi, housing), 0, 0]) { plunger(); pad(); } }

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
    for (s = [-1, 1]) translate([x0 + 8, s * ear_y, 0]) {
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
C_LEVER = [0.93, 0.47, 0.13];
C_PLUNGER = [0.78, 0.80, 0.82];
C_STEEL = [0.62, 0.63, 0.66];

module unit(psi = lever_psi, th = throttle_a, housing = true) {
    ring_frame(th) {
        cut(C_RING) ring_top();
        cut(C_RING) end_bush();
        cut(C_RING) ring_bottom();
        cut(C_LEVER) cam_lever_at(psi);
        cut(C_STEEL) armature_at(psi);
        cut(C_PLUNGER) translate([-head_d_of(psi, housing), 0, 0]) plunger();
        cut([0.1, 0.1, 0.1]) translate([-head_d_of(psi, housing), 0, 0]) pad();
        cut([0.90, 0.90, 0.92]) follower_at(psi);
        cut([0.85, 0.85, 0.80]) springs_at(psi, housing);
        cut(MAGNET_ON ? [0.95, 0.20, 0.12] : [0.45, 0.46, 0.50]) magnet_part();
        if (!SECTION) color([0.8, 0.1, 0.1]) magnet_wires();
        color([0.75, 0.75, 0.78]) pin_part();
        cut(C_STEEL) clamp_screws();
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
if (PART == "assembly") {
    unit();
    if (SHOW_BIKE) bike();
}
else if (PART == "exploded") {
    e = EXPLODE;
    ring_frame(0) {
        color(C_RING) render() ring_top();
        color(C_RING) translate([0, 0, -34 * e]) render() ring_bottom();
        color(C_STEEL) translate([0, 0, -34 * e]) for (s = [-1, 1]) translate([x0 + 8, s * ear_y, -ear_h - 8 * e]) {
            cylinder(d = 3, h = 16); cylinder(d = nut_af / cos(30) - 0.4, h = 4, $fn = 6);
        }
        color(C_STEEL) for (s = [-1, 1]) translate([x0 + 8, s * ear_y, ear_h + 8 * e]) {
            cylinder(d = 3, h = 13); translate([0, 0, 13]) cylinder(d = 5.5, h = 3);
        }
        translate([-30 * e, -44 * e, 6 * e]) {
            color(C_PLUNGER) render() plunger();
            color([0.1, 0.1, 0.1]) translate([-8 * e, 0, 0]) pad();
            color([0.85, 0.85, 0.80]) translate([x_wall1 - 4 * e, 0, r_b]) rotate([0, 90, 0]) coil(L_rs_off, rspring_od, rspring_wire, 5);
            color([0.85, 0.85, 0.80]) translate([x_head1 + 4 * e, 0, r_b]) rotate([0, 90, 0]) coil(L_fs_off, spring_od, spring_wire, spring_coils);
            color([0.90, 0.90, 0.92]) translate([10 * e, 0, 0]) follower();
            color(C_RING) translate([-14 * e, 0, 0]) end_bush();
        }
        color(C_LEVER) translate([16 * e, 0, 26 * e]) render() cam_lever_at(0);
        color(C_STEEL) translate([16 * e, 0, 26 * e]) translate([x_pin, 0, r_b]) rotate([0, 0, 0]) rotate([0, 0, beta_h]) translate([0, 10 * e, 0]) rotate([0, 0, -beta_h]) armature_local();
        color([0.75, 0.75, 0.78]) translate([0, 0, 50 * e]) pin_part();
        color([0.45, 0.46, 0.50]) translate([-12 * e, 14 * e, 0]) magnet_part();
    }
}
// Printable parts, in print orientation
else if (PART == "ring_top") translate([0, 0, x_end]) rotate([0, 90, 0]) ring_top();
else if (PART == "ring_bottom") translate([0, 0, x_end]) rotate([0, 90, 0]) ring_bottom();
else if (PART == "plunger") translate([0, 0, x_head1]) rotate([0, 90, 0]) translate([0, 0, -r_b]) plunger();           // head down
else if (PART == "follower") translate([0, 0, -x_fol0]) rotate([0, -90, 0]) translate([0, 0, -r_b]) follower();
else if (PART == "end_bush") translate([0, 0, -x0]) rotate([0, -90, 0]) translate([0, 0, -r_b]) end_bush();
else if (PART == "cam_lever") translate([0, 0, paddle_t / 2]) rotate([90, 0, 0]) rotate([0, 0, -beta_h])              // on the paddle's back
    mirror([0, lever_side < 0 ? 1 : 0, 0]) cam_lever_local();
else if (PART == "pad") cylinder(d = pad_d, h = pad_t);
else if (PART == "gap_gauge") linear_extrude(lug_gap) gap_gauge();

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
if (PART == "check_plunger")      for (p = [0, psi_on]) intersection() { plunger_at(p); ring_top(); }           // empty
if (PART == "check_bush")         for (p = [0, psi_on]) intersection() { plunger_at(p); end_bush(); }           // empty
if (PART == "check_on_magnet")    intersection() { lever_all(psi_on); magnet_part(); }                          // touch
if (PART == "check_magnet_fit")   intersection() { magnet_part(); ring_top(); }                                 // empty
if (PART == "check_grip")         intersection() {                                                             // empty
                                      grip_solid();
                                      union() { for (p = [0:9:psi_on]) lever_all(p); plunger_at(psi_on, false); magnet_part(); }
                                  }
if (PART == "check_housing")      for (th = [0:20:100]) intersection() {                                        // empty
                                      housing_ring_frame(th);
                                      union() { ring_top(); ring_bottom(); lever_all(0); lever_all(psi_on); plunger_at(0); }
                                  }
if (PART == "check_brake")        intersection() {                                                             // empty
                                      brake_ring_frame(0);
                                      union() { ring_top(); lever_all(0); lever_all(psi_on); }
                                  }
// must collide
if (PART == "check_off_stop")     intersection() { cam_lever_at(-8); ring_top(); }                              // the lug stops the lever past OFF
if (PART == "check_on_stop")      intersection() { lever_all(psi_on + 1.5); magnet_part(); }                    // the magnet stops it at ON
if (PART == "check_cam_bear")     intersection() { translate([0.1, 0, 0]) follower_at(psi_on / 2); cam_lever_at(psi_on / 2); }  // the cam pushes the follower
if (PART == "check_on_pad_reach") intersection() { plunger_at(psi_on); translate([0.1, 0, 0]) housing_ring_frame(0); }  // the pad reaches the housing
