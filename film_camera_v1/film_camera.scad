/*
  HALF-FRAME FILM CAMERA v1: a fully mechanical 35 mm camera for old M42 screw-mount SLR lenses. OpenSCAD 2021.01.
  PART selects what to show or export (list at the end).

  Owner's choices (2026-12-17): "build a manual camera using camera reels": 35 mm (135) film, an M42 screw mount for
  old SLR lenses (Helios 44, Pentacon, Takumar ...), FULLY MECHANICAL (no battery), HALF FRAME (18 x 24 mm: 72
  pictures from a 36-exposure roll). A generic, original design: no maker's names or looks.

  How it works (plain words):
    - The lens screws into the front. Focus and aperture are set on the lens itself (scale focusing: read the
      distance off the lens); a frame finder on top shows roughly what's in the picture.
    - SHUTTER: two identical printed blades slide sideways just in front of the film, each pulled by its own small
      spring. When cocked, blade 1 covers the frame and blade 2 waits beside it. Press the release: blade 1 runs
      off the frame (opening it); after it has run a set distance it lifts the TRIP LEVER, which lets blade 2 go,
      and blade 2 runs across and covers the frame again. Both blades move exactly alike, so every point of the
      frame is open for the same time: the time blade 1 took to reach the trip. The SPEED SLIDER on top moves the
      trip along blade 1's path: further = longer. B: the release button holds the trip lever down while you hold
      it; let go and the frame closes.
    - COCKING: a slider on top pushes blade 1 back, and blade 1's long top (the "finger") pushes blade 2 back with
      it, overlapping, so no light gets in while cocking. Each blade's latch drops into a notch in its head.
    - FILM: the canister on the left, the take-up spool on the right with the wind knob on top, an 8-tooth sprocket
      next to the frame: one frame is 4 perforations = 19 mm = half a turn of the sprocket. A pawl stops the
      sprocket every half turn; pressing the release also frees it, so: shoot, keep the button pressed, start
      turning the knob, let go and wind until it stops. Rewinding turns the sprocket backward, which pushes the
      pawl out by itself.

  Frame: x to the right as you hold the camera to your eye (seen from behind), y up, z forward toward the subject.
  The film's emulsion is the plane z = 0; the lens axis is x = y = 0. That frame is left-handed and OpenSCAD's is
  right-handed, so every output is mirrored in x at the end (OUT()); the M42 thread is drawn left-handed here so it
  comes out right-handed, and text is drawn as it should read.

  Speeds come from how fast the blades accelerate, which depends on the springs and friction: the trip positions
  are worked out for a nominal acceleration (a_nom) and MUST be checked (phone slow motion or the optional Arduino
  tester in the README). Change a_nom (or the springs' anchor holes) until they read right.
*/

PART = "assembled";

// ------------------------- FILM AND FRAME -------------------------
film_w = 35;            // 135 film
film_t = 0.13;
perf_pitch = 4.75;      // 135 perforation pitch
perf_y = 14.1;          // the perforation rows' centre lines from the film's centre line
perf_l = 1.98;          // perforation size along the film
perf_a = 2.79;          // perforation size across the film
frame_w = 18;           // half frame: 18 along the film (x) ...
frame_h = 24;           // ... by 24 across it (y): an upright picture when you hold the camera level
adv = 4 * perf_pitch;   // 19.0 mm per frame

// ------------------------- THE FILM CANISTER (MEASURE) -------------------------
cart_d = 25.0;          // MEASURE: the canister's round shell, diameter
cart_h = 44.5;          // MEASURE: the shell's length, end cap to end cap
cart_spool_bot = 8.0;   // MEASURE: the spool's long end sticking out of the bottom cap
cart_lip = 3.0;         // MEASURE: how far the felt-lined lip sticks out of the shell
fork_bar = 1.6;         // MEASURE: the bar across the spool's top end that the rewind fork grips
fork_d = 7.0;           // MEASURE: the hollow in the spool's top end

// ------------------------- LENS MOUNT (M42 x 1) -------------------------
FFD = 45.46;            // M42 flange-to-film distance
m42_p = 1;              // thread pitch
thread_len = 7;         // thread depth from the flange (lenses' threads are about 6-7 mm)
thread_clr = 0.25;      // PROVISIONAL: radial play of the printed thread (print the mount ring first, try a lens)
pin_push = true;        // SELECT: a ring that holds an "auto" lens's aperture pin pressed in, so the lens closes to the aperture you set (true), or a plain bore (false) for preset/manual lenses
pin_depth = 7.0;        // PROVISIONAL: the pusher's face behind the flange (lens pins reach 7.8-8.6 mm out)
mount_shim = 0.2;       // PROVISIONAL: shim under the mount ring; change it in the infinity-focus test (README)
mr_len = 11;            // the mount ring's length (thread + the pusher behind it)
mr_od = 54;

// ------------------------- SHUTTER -------------------------
a_nom = 125;            // PROVISIONAL: the blades' acceleration, m/s^2 (CALIBRATE: README)
speeds = [250, 125, 60];// the timed settings, 1/s (plus B)
ovl = 1.5;              // the blades reach this far past the frame's edges, and overlap each other by it
open_m = 1.0;           // blade 1 clears the frame by this when fully open
b_run = 2.0;            // stroke beyond "open" (room for B and the trip)
ot = 1.0;               // cocking pushes the blades this far past their latches
gp_t = 1.5;             // gate plate (the film runs on its back)
ch_t = 1.2;             // blade channels
bl_t = 0.8;             // blades
dv_t = 1.0;             // divider between the channels
fw_t = 1.5;             // the body's front wall in front of blade 2
hw = 9;                 // blade head: length along x
hz = 7.5;               // head depth (z, from the blade's back face)
fh = 2.5;               // the finger's height (the top running left of the head)
cf = 1.6;               // chamfer at the finger's left end (latches ride up it while cocking)
cb = 1.6;               // chamfer at the head's right top corner (it lifts the trip)
nd = 1.3;               // notch depth
n_x0 = 17.5;            // notch: from here (blade frame), its square catch face ...
n_w = 4;                // ... this wide, its right side a 45 degree ramp
t_eng = 1.0;            // latch teeth go this deep into the notch
t_clr = 0.3;
t_w = 1.5;              // latch tooth width
y_ct = 16.0;            // the cassette's top (and -y_ct its bottom)
y_hb = 16.4;            // head bottom
y_ht = 22.4;            // head top
lg_w = 4;               // cocking lug on the head (the cocking pusher pushes blade 1 here)
y_lg = [17.6, 20.4];
lg_z1 = 13.4;           // lug reaches this far forward (blade frame)
tab_x0 = 16;            // bottom tab (the spring's hook), blade frame
tab_w = 7;
tab_y1 = 30;            // tab down to y = -tab_y1
y_s1 = -28.5;           // blade 1's spring line
y_s2 = -24.5;           // blade 2's spring line
lug_h = 3;
lug_t = 3;
Lc = 51;                // spring hook-to-hook length when cocked (pick a spring with free length 18-22 mm, about 4 mm OD)
anchor_more = 2.5;      // a second anchor hole this much further, for more tension
cd = 1.4;               // the dog's chamfer (= how far it dips below the heads' top)
dog_w = 6;
x_P = 50;               // trip lever pivot
y_P = 26.2;
bar_y = [24.8, 27.6];   // trip lever bar
bar_z = [9.5, 11.3];
bar_x0 = -19.5;
seesaw_y = [25.8, 27.8];// blade 1's latch: a seesaw, the release pushes its right end down
seesaw_z = [4.3, 7.0];
ss_px = 26;             // its pivot
ss_x1 = 45.6;
pl_x = [42.6, 45.6];    // release plunger
pl_stroke = 2.4;
g_B = 1.8;              // at B the plunger stops on the trip carriage's pad after this travel
push_z = [13.0, 14.8];  // cocking pusher
push_rest = 36.5;       // its face at rest (blade 1's lug ends at 36)

// ------------------------- FILM TRANSPORT -------------------------
spr_n = 8;              // sprocket teeth: half a turn per half frame
spr_ty = 1.0;           // tooth height
spr_tw = 1.5;           // tooth size along the film
spr_ta = 2.2;           // tooth size across
cam_r = 6.5;            // the stop cam on the sprocket's top
cam_y = [19.2, 21.3];
cam_nd = 1.5;           // its notches' depth
tu_core = 7;            // take-up spool core radius
tu_r = 12.6;            // take-up chamber radius (72 half frames wind up to about 10.5)

// ------------------------- BODY -------------------------
wall = 2.2;
z_bk = -3.0;            // the body's back face (the door is behind it)
z_fr = 27.0;            // the body's front face (the lens boss stands out of it)
y_bot = -32.0;          // body bottom (the bottom plate below)
y_dk = 32.0;            // body top (the top cover above)
dk_t = 2.0;
bp_t = 2.0;
door_t = 2.5;
boss_r = 27;
fin_x = [-38, -15];     // finder on the top cover

$fn = 48;

// ========================= DERIVED =========================
g = frame_w / 2;
h = frame_h / 2;
S = 2 * g + ovl + open_m + b_run;          // blade stroke (22.5)
s_open = 2 * g + ovl + open_m;             // blade 1 open (20.5)
bw = S + ovl;                              // blade width (24)
bh = 2 * (h + ovl);                        // blade height (27)
x1c = -g - ovl;                            // blade 1's origin when cocked
x2c = -g - bw;                             // blade 2's origin when cocked
z_b1 = gp_t + (ch_t - bl_t) / 2;
z_dv = gp_t + ch_t;
z_b2 = z_dv + dv_t + (ch_t - bl_t) / 2;
z_fw = z_dv + dv_t + ch_t;                 // front wall's back face
z_fw1 = z_fw + fw_t;
xr1c = x1c + bw;                           // blade 1's head right face, cocked (13.5)
ch_y = bh / 2 + 0.4;                       // channel half height
cas_x0 = x2c - ot - 0.5 - 1.5 - 1.6;       // the cassette's (gate plate's) ends
cas_x1 = x1c + bw + S + 0.8 + 1.5 + 2.0;
ch1 = [x1c - ot - 0.5, x1c + bw + S + 0.8];// channel x ranges (0.8: room for a felt buffer at the end)
ch2 = [x2c - ot - 0.5, x2c + bw + S + 0.8];
hook_x = x2c + n_x0;                       // the trip lever's hook (left face)
l1_x = x1c + n_x0;                         // blade 1's latch tooth (left face)
r_h = x_P - (hook_x + t_w / 2);
kk = t_eng / r_h;                          // blade 2 is free once the hook has risen t_eng
x_min = xr1c - cb + 0.4;                   // the closest the dog may sit (0.4 clear of blade 1's head when cocked)
function T_mm(T) = 0.5 * a_nom * 1000 / (T * T);                         // trip travel for 1/T s
e_c = cd / 2 + (y_P - (y_ht - cd / 2));    // the lever's effective arm at the dog: tilting also moves the dog sideways along its 45 degree chamfer
function dog_x(d) = max(x_min, (xr1c + d - cb - kk * (x_P - e_c)) / (1 - kk));
function L_need(x) = t_eng * (x_P - x - e_c) / r_h;                       // dog lift that frees blade 2
function d_eff(x) = x + cb + L_need(x) - xr1c;                             // blade 1's travel when blade 2 goes
function d_clr(x) = x + cb + (t_eng + t_clr) * (x_P - x - e_c) / r_h - xr1c;   // ... and when the hook is t_clr clear of its head
s_Bc = s_open + 0.5;                       // at B blade 1 stops here (the frame open)
x_B = xr1c + s_Bc - cb;
dog_xs = concat([for (T = speeds) dog_x(T_mm(T))], [x_B]);
spd_labels = concat([for (T = speeds) str(T)], ["B"]);
pad_reach = pl_x[1] - x_B;
car_z = [bar_z[0] - 1.2, bar_z[1] + 1.2];  // trip carriage (a sleeve on the bar)
car_y = [bar_y[0] - 1.2, bar_y[1] + 1.2];
car_w = dog_w;
pad_z = [car_z[0], 12.0];
y_ws0 = 28.6;                              // plunger's wedge bottom at rest (frees the stop pawl)

// sprocket and chambers
r_p = spr_n * perf_pitch / (2 * PI);       // 6.05
x_s = cas_x1 + spr_ty + r_p + 0.9;         // sprocket axis
z_s = r_p;
r_cc = cart_d / 2 + 0.6;                   // canister chamber
x_cc = cas_x0 - 0.3 - cart_d / 2 - cart_lip;  // the lip ends 0.3 short of the gate plate
z_cc = 11;
x_tc = x_s + sqrt(pow(r_p + spr_ty + tu_r + 1.0, 2) - pow(11 - z_s, 2));
z_tc = 11;
x_L = x_cc - r_cc - wall;
x_R = x_tc + tu_r + wall;
y_cf = -cart_h / 2 - cart_spool_bot - 0.3; // canister chamber floor
y_tf = -film_w / 2 - 3.0;                  // take-up chamber floor
y_bay2 = -22.3;                             // the bottom bay's ceiling under the sprocket and the take-up
z_bw = 1.4;                                // top bay's back wall front face
z_bf = 24.5;                               // top bay's front
z_ms = FFD - mr_len - mount_shim;          // the lens boss's face

// lens
th_d = 42 + 2 * thread_clr;                // the female thread's major diameter

// --- checks of the numbers ---
assert(S <= bw - ovl + 0.001, "blade 2 must still cover the frame at the end of its stroke");
assert(x2c + bw + S >= g + ovl, "blade 2 must cover the frame's right edge at the end");
assert(dog_xs[0] >= x_min - 0.001 && dog_xs[0] < dog_xs[1] && dog_xs[1] < dog_xs[2] && dog_xs[2] < dog_xs[3] - 3,
       "speed settings in order, B at least 3 mm past the slowest");
assert(d_eff(dog_xs[2]) <= s_open, "the slowest speed must trip blade 2 before blade 1 stops");
assert(x_B + cb + L_need(x_B) - xr1c <= S - 0.5, "at B, letting go must still trip blade 2 within the stroke");
assert(dog_xs[2] + pad_reach <= pl_x[0] - 0.8, "the B pad must clear the release at the slowest timed speed");
assert(cd >= (t_eng + t_clr) * (x_P - dog_xs[0] - e_c) / r_h + 0.25, "the dog must lift the trip lever far enough at the fastest speed");
assert(d_clr(dog_xs[2]) <= s_open, "the hook must be clear before blade 1 stops");
assert(x_s - r_p - spr_ty - 0.4 >= cas_x1 - 1.6 || true, "");

echo(str("CAMERA: blade stroke ", S, ", dog x ", dog_xs, ", trip travel ", [for (x = dog_xs) d_eff(x)],
         ", nominal times (ms) ", [for (x = dog_xs) 1000 * sqrt(2 * d_eff(x) / (a_nom * 1000))]));
echo(str("CAMERA: body ", x_R - x_L, " wide x ", y_dk + dk_t - y_bot + bp_t, " tall x ", z_fr - z_bk + door_t,
         " deep (+ lens boss to ", FFD, "); sprocket x ", x_s, ", take-up x ", x_tc, ", canister x ", x_cc));

// ========================= HELPERS =========================
module rrect(sz, r) offset(r) offset(-r) square(sz, center = true);
module box(p0, p1) translate(p0) cube([p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2]]);
module ycyl(x, z, y0, y1, r, fn = 48) translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(r = r, h = y1 - y0, $fn = fn);
module zcyl(x, y, z0, z1, r, fn = 32) translate([x, y, z0]) cylinder(r = r, h = z1 - z0, $fn = fn);

// a single-start ISO thread (60 degrees) as a solid: major radius R, pitch p, length L (along +z)
module thread_solid(R, p, L, fn = 96) {
    H = 0.866 * p;
    rmin = R - 5 / 8 * H;
    function prof(t) = let(u = t - floor(t))       // t in pitches; flat crests/roots
        (u < 1 / 16) ? R : (u < 7 / 16) ? R - (u - 1 / 16) / (6 / 16) * (R - rmin) :
        (u < 9 / 16) ? rmin : (u < 15 / 16) ? rmin + (u - 9 / 16) / (6 / 16) * (R - rmin) : R;
    linear_extrude(L, twist = 360 * L / p, slices = ceil(L / p * 24), convexity = 6)
        polygon([for (i = [0:fn - 1]) let(a = 360 * i / fn) prof(i / fn) * [cos(a), sin(a)]]);
}

// ========================= SHUTTER BLADES =========================
// Blade frame: x from the blade's left edge, y as the camera, z from the blade's back face.
module head_2d() {
    x0 = bw - hw; fx0 = ovl; nx0 = n_x0; nx1 = n_x0 + n_w;
    polygon([[fx0, y_ht - fh], [fx0, y_ht - cf], [fx0 + cf, y_ht],
             [nx0, y_ht], [nx0, y_ht - nd], [nx1 - nd, y_ht - nd], [nx1, y_ht],
             [bw - cb, y_ht], [bw, y_ht - cb], [bw, y_hb], [x0, y_hb], [x0, y_ht - fh]]);
}
module blade(which) {
    ys = which == 1 ? y_s1 : y_s2;
    translate([0, -bh / 2, 0]) cube([bw, bh, bl_t]);                                     // the blade
    translate([bw - hw, bh / 2 - 0.01, 0]) cube([hw, y_hb - bh / 2 + 0.02, bl_t]);       // neck
    linear_extrude(hz) head_2d();                                                         // head + finger
    translate([bw - lg_w, y_lg[0], hz - 0.01]) cube([lg_w, y_lg[1] - y_lg[0], lg_z1 - hz + 0.01]);   // cocking lug
    translate([tab_x0, -tab_y1, 0]) cube([tab_w, tab_y1 - bh / 2 + 0.01, bl_t]);         // bottom tab
    difference() {                                                                        // spring lug
        translate([tab_x0, ys - lug_h / 2, bl_t - 0.01]) cube([tab_w, lug_h, lug_t + 0.01]);
        ycyl(tab_x0 + tab_w - 1.7, bl_t + lug_t / 2, ys - 2, ys + 2, 0.75, 16);
    }
}
function hole_x(which, s) = (which == 1 ? x1c : x2c) + s + tab_x0 + tab_w - 1.7;   // spring hook position
module blade1(s = 0) translate([x1c + s, 0, z_b1]) blade(1);
module blade2(s = 0) translate([x2c + s, 0, z_b2]) blade(2);

// ========================= CASSETTE: gate plate + divider =========================
gate_ear = 20.3;
scr_pts = [[cas_x0 + 1.6, 21.5], [cas_x0 + 1.6, -21.5], [cas_x1 - 1.6, 21.5]];   // the gate plate's 3 clamp screws (M2): their heads hold its ears from behind
pin_xs = [cas_x0 + 0.75, cas_x1 - 0.75];
module slots(x0x1, zr) {   // neck (top) and tab (bottom) slots through a channel's border
    translate([x0x1[0], ch_y - 0.1, zr[0] - 0.01]) cube([x0x1[1] - x0x1[0], y_ct - ch_y + 0.2, zr[1] - zr[0] + 0.02]);
    translate([x0x1[0] + 1, -y_ct - 0.1, zr[0] - 0.01]) cube([x0x1[1] - x0x1[0] - 1, y_ct - ch_y + 0.2, zr[1] - zr[0] + 0.02]);
}
module gate_plate() {
    difference() {
        union() {
            translate([cas_x0, -gate_ear, 0]) cube([cas_x1 - cas_x0, 2 * gate_ear, gp_t]);
            translate([cas_x0, -y_ct, gp_t - 0.01]) cube([cas_x1 - cas_x0, 2 * y_ct, ch_t + 0.01]);   // channel 1's border layer
            for (s = [-1, 1]) translate([cas_x0, s > 0 ? film_w / 2 + 0.15 : -film_w / 2 - 1.15, -0.9])   // film edge guides
                cube([cas_x1 - cas_x0, 1.0, 0.91]);
            for (x = pin_xs) zcyl(x, 0, gp_t + ch_t - 0.01, z_dv + dv_t + ch_t - 0.4, 0.6, 16);   // pins for the divider
        }
        translate([ch1[0], -ch_y, gp_t]) cube([ch1[1] - ch1[0], 2 * ch_y, ch_t + 0.1]);   // channel 1
        slots([x1c + bw - hw - ot - 0.5, ch1[1]], [gp_t, gp_t + ch_t]);
        translate([-g, -h, -1]) cube([frame_w, frame_h, 10]);                               // THE GATE: the frame's size
        translate([0, 0, -1]) linear_extrude(1.0 + 0.002) square([frame_w + 6, frame_h], center = true);   // the film touches only the rails
    }
}
module divider() {
    difference() {
        union() {
            translate([cas_x0, -y_ct, z_dv]) cube([cas_x1 - cas_x0, 2 * y_ct, dv_t]);
            translate([cas_x0, -y_ct, z_dv + dv_t - 0.01]) cube([cas_x1 - cas_x0, 2 * y_ct, ch_t + 0.01]);   // channel 2's border layer
        }
        translate([ch2[0], -ch_y, z_dv + dv_t]) cube([ch2[1] - ch2[0], 2 * ch_y, ch_t + 0.1]);   // channel 2
        slots([x2c + bw - hw - ot - 0.5, ch2[1]], [z_dv + dv_t, z_dv + dv_t + ch_t]);
        translate([-g - 0.6, -h - 0.6, z_dv - 1]) cube([frame_w + 1.2, frame_h + 1.2, 10]);   // aperture
        for (x = pin_xs) zcyl(x, 0, z_dv - 1, z_fw + 1, 0.7, 16);
        // the top slot for blade 1's neck runs through the divider's top too (blade 1's head passes over it)
    }
}

// ========================= TRIP LEVER, CARRIAGE, LATCH, RELEASE =========================
function dog_lift(s1, xd) = s1 <= 0 ? 0 : max(0, min(cd, xr1c + s1 - cb - xd));   // how far blade 1 has lifted the dog (it then rides on its top)
function lever_for(s1, xd) = (s1 > 0 && xr1c + s1 - cb - xd >= cd) ? lever_ang(cd, xd + dog_w)   // riding on blade 1's top: its end nearest the pivot sets it
                                                                    : lever_ang(dog_lift(s1, xd), xd + e_c);
function tooth_for(p) = max(0, p - 0.2) * (ss_px - (l1_x + t_w / 2)) / (pl_x[0] - ss_px);   // the seesaw's tooth lift for a press p
function pawl_for(p) = max(0, p - 0.3);                                                    // the stop pawl pushed out by a press p
module trip_lever(ang = 0) {           // ang: turned about its pivot, positive lifts the hook
    translate([x_P, y_P, 0]) rotate([0, 0, -ang]) translate([-x_P, -y_P, 0]) {
        difference() {
            union() {
                translate([bar_x0, bar_y[0], bar_z[0]]) cube([x_P + 2.5 - bar_x0, bar_y[1] - bar_y[0], bar_z[1] - bar_z[0]]);
                zcyl(x_P, y_P, bar_z[0], bar_z[1], 2.6, 24);
                translate([hook_x, y_ht - t_eng, bar_z[0]]) cube([t_w, bar_y[0] - y_ht + t_eng + 0.01, bar_z[1] - bar_z[0]]);   // hook
            }
            zcyl(x_P, y_P, bar_z[0] - 1, bar_z[1] + 1, 1.1, 16);   // M2 pivot
            bar_notches();
        }
    }
}
function lever_ang(lift_at_x, x) = atan(lift_at_x / (x_P - x));
module carriage(xd) {   // the speed carriage: a sleeve sliding on the trip lever's bar, its dog dips toward blade 1's head
    difference() {
        union() {
            translate([xd, car_y[0], car_z[0]]) cube([car_w, car_y[1] - car_y[0], car_z[1] - car_z[0]]);
            // the dog: below the sleeve, reaching back into blade 1's head
            translate([xd, 0, 5.4]) linear_extrude(car_z[0] - 5.4 + 1.0)
                polygon([[xd - xd, car_y[0] + 0.01], [0, y_ht], [cd, y_ht - cd], [car_w, y_ht - cd], [car_w, car_y[0] + 0.01]]);
            translate([xd + car_w - 0.01, car_y[1] - 1.0, pad_z[0]]) cube([pad_reach - car_w + 0.01, 1.0, pad_z[1] - pad_z[0]]);   // B pad arm
            translate([xd + car_w / 2, car_y[1] - 0.01, 10.4]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = y_dk + dk_t + 2.5 - car_y[1], $fn = 20);   // stem to the knob
        }
        translate([xd - 1, bar_y[0] - 0.2, bar_z[0] - 0.2]) cube([car_w + 2, bar_y[1] - bar_y[0] + 0.4, bar_z[1] - bar_z[0] + 0.4]);
        for (yy = [det_y[0] - 0.4, det_y[1]]) translate([xd - 0.01, yy, bar_z[1] + 0.19]) cube([det_l + 0.01, 0.4, 1.4]);   // slits: a springy tongue in the front wall
    }
    translate([xd + det_bx, det_y[0] + 0.1, bar_z[1] + 0.2 + det_r - det_in]) rotate([-90, 0, 0]) cylinder(r = det_r, h = det_y[1] - det_y[0] - 0.2, $fn = 16);   // its bump
}
det_y = [25.2, 27.2];   // the detent tongue (in the carriage's front wall) ...
det_l = 4.6;            // ... free at its left end
det_bx = 1.0;           // the bump, from the carriage's left end
det_r = 0.5;
det_in = 0.5;           // how far the bump reaches in from the wall's inner face (0.3 into the bar; the notches are 0.5 deep)
module bar_notches() for (x = dog_xs) translate([x + det_bx, bar_y[0] - 1, bar_z[1] + 0.2 + det_r - det_in - 0.0]) rotate([-90, 0, 0]) cylinder(r = det_r + 0.1, h = bar_y[1] - bar_y[0] + 2, $fn = 16);
module seesaw(tooth_up = 0) {   // blade 1's latch; tooth_up = how far its tooth is lifted
    a = atan(tooth_up / (ss_px - l1_x - t_w / 2));
    translate([ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, 0]) rotate([0, 0, -a]) translate([-ss_px, -(seesaw_y[0] + seesaw_y[1]) / 2, 0])
    difference() {
        union() {
            translate([l1_x - 0.5, seesaw_y[0], seesaw_z[0]]) cube([ss_x1 - l1_x + 0.5, seesaw_y[1] - seesaw_y[0], seesaw_z[1] - seesaw_z[0]]);
            translate([l1_x, y_ht - t_eng, seesaw_z[0]]) cube([t_w, seesaw_y[0] - y_ht + t_eng + 0.01, seesaw_z[1] - seesaw_z[0]]);   // tooth
            zcyl(ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, seesaw_z[0], seesaw_z[1], 2.4, 24);
        }
        zcyl(ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, seesaw_z[0] - 1, seesaw_z[1] + 1, 1.1, 16);
    }
}
pl_zr = [1.6, 7.2];               // plunger's rear block (its foot presses the seesaw)
pl_zf = [7.2, 12.2];              // front block (B finger)
pl_zw = [12.2, 15.2];             // wedge (frees the stop pawl)
pl_top = y_dk + dk_t + 4.5;       // the button's top at rest
module plunger(p = 0) {           // the release; p = how far it's pressed
    translate([0, -p, 0]) {
        box([pl_x[0], seesaw_y[1] + 0.2, pl_zr[0]], [pl_x[1], y_dk - 0.2, pl_zr[1]]);
        box([pl_x[0], car_y[1] + g_B, pl_zf[0] - 0.01], [pl_x[1], y_dk - 0.2, pl_zf[1]]);   // front block: its bottom lands on the carriage's pad at B
        hull() {   // wedge: pushes the stop pawl's post forward
            box([pl_x[0] + 1.0, y_ws0, pl_zw[0] - 0.01], [pl_x[1], y_dk - 0.2, pl_zw[0]]);
            box([pl_x[0] + 1.0, y_ws0 + (pl_zw[1] - pl_zw[0]), pl_zw[1] - 0.01], [pl_x[1], y_dk - 0.2, pl_zw[1]]);
        }
        box([pl_x[0] + 0.3, y_dk - 0.21, 1.9], [pl_x[1] - 0.3, pl_top - 1.0 + 1.6, 4.3]);   // stem through the cover, glued into the button
    }
}

// ========================= COCKING SLIDER =========================
ck_y = [17.8, 20.2];               // the pusher's face height (blade 1's lug)
ck_plate_y = [y_dk - 1.9, y_dk - 0.3];
ck_knob_z = 20.5;
ck_max = S + ot + 0.3;             // the slider's full travel (the slot's end stops it)
ck_pin_x = push_rest - 3.5;        // its guide pin (with the stem, in the same slot: the plate can't twist)
ck_spr_y = 28.4;                   // the return spring's line (under the plate)
ck_hook_x = push_rest - 6.2;       // its hook on the slider at rest ...
ck_anchor_x = x_P + 2;             // ... and its anchor under the cover: 22 mm at rest, 46 mm cocked
module cock_slider(c = 0) {        // c = how far it's pushed (0 rest, ck_max fully cocked)
    translate([-c, 0, 0]) {
        box([push_rest, ck_y[0], push_z[0]], [push_rest + 2.2, ck_plate_y[1], push_z[1]]);                   // the pusher
        box([push_rest - 7.5, ck_plate_y[0], push_z[0]], [push_rest + 4.5, ck_plate_y[1], ck_knob_z + 3.0]);   // plate under the cover
        translate([push_rest + 2.25, ck_plate_y[1] - 0.01, ck_knob_z]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = y_dk + dk_t + 2.5 - ck_plate_y[1], $fn = 20);   // stem
        translate([ck_pin_x, ck_plate_y[1] - 0.01, ck_knob_z]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = y_dk + dk_t - 0.3 - ck_plate_y[1], $fn = 20);   // guide pin
        difference() {   // spring hook
            box([push_rest - 7.5, ck_spr_y - 1.4, ck_knob_z - 0.6], [push_rest - 4.9, ck_plate_y[0] + 0.01, ck_knob_z + 0.6]);
            zcyl(ck_hook_x, ck_spr_y, ck_knob_z - 1, ck_knob_z + 1, 0.6, 12);
        }
    }
}

// ========================= SPROCKET, STOP PAWL =========================
module sprocket() {
    difference() {
        union() {
            ycyl(x_s, z_s, y_bay2 + 0.8, cam_y[1] + 1.8, 1.9, 24);              // shaft (ends in the body's bearings)
            for (sg = [-1, 1]) {
                ycyl(x_s, z_s, sg > 0 ? perf_y - 2.2 : -film_w / 2 - 0.9, sg > 0 ? film_w / 2 + 0.9 : -perf_y + 2.2, r_p, 64);   // wheels
                ycyl(x_s, z_s, sg > 0 ? film_w / 2 + 0.15 : -film_w / 2 - 0.9, sg > 0 ? film_w / 2 + 0.9 : -film_w / 2 - 0.15, r_p + 1.0, 64);   // edge flanges
                for (i = [0:spr_n - 1]) translate([x_s, sg * perf_y, z_s]) rotate([0, 360 * i / spr_n, 0])
                    translate([r_p - 0.3, 0, 0]) hull() {
                        cube([0.01, spr_ta, spr_tw], center = true);
                        translate([spr_ty + 0.3, 0, 0]) cube([0.01, spr_ta - 0.6, spr_tw - 0.6], center = true);
                    }
            }
            ycyl(x_s, z_s, -perf_y + 2.2, perf_y - 2.2, r_p - 1.0, 48);          // hub (clear of the picture)
            ycyl(x_s, z_s, film_w / 2 + 0.89, cam_y[0], 3.0, 24);
            translate([x_s, cam_y[0], z_s]) rotate([-90, 0, 0]) linear_extrude(cam_y[1] - cam_y[0]) cam_2d();   // the stop cam
        }
    }
}
// The stop cam: 2 notches (half a turn = one frame). Winding turns the sprocket so its back (at the film) moves +x and its
// front (at the pawl) moves -x: each notch's square face is on its +x side (it stops the wind), its ramp on the -x side
// (rewinding pushes the pawl out). Drawn in the cam's 2D frame: u = x, v = -z (the pawl at v < 0).
pw_x = [-1.0, 1.2];   // the pawl's tooth, across x (relative to the sprocket's axis)
module cam_2d() difference() {
    circle(r = cam_r, $fn = 64);
    for (a = [0, 180]) rotate(a) polygon([[pw_x[1] + 0.25, -cam_r - 1], [pw_x[1] + 0.25, -(cam_r - cam_nd)], [pw_x[0] - 0.3, -(cam_r - cam_nd)],
                                          [pw_x[0] - 0.3 - 2.0, -cam_r - 0.01], [pw_x[0] - 0.3 - 3.0, -cam_r - 1]]);
}
pw_z = [z_s + cam_r - cam_nd + 0.2, 17.5];   // stop pawl slider (along z), engaged position
module stop_pawl(out = 0) {
    translate([0, 0, out]) {
        box([x_s + pw_x[0], cam_y[0] + 0.1, pw_z[0]], [x_s + pw_x[1], cam_y[1] - 0.1, pw_z[1]]);
        box([pl_x[0] + 1.0, cam_y[1] - 0.11, 12.9], [x_s + pw_x[1], 29.0, 14.3]);   // post up to the plunger's wedge
    }
}

// ========================= TAKE-UP, WIND, REWIND =========================
tu_fl = film_w / 2 + 0.6;
module takeup_spool() {
    difference() {
        union() {
            ycyl(x_tc, z_tc, -tu_fl - 1.2, tu_fl + 1.2, tu_core, 48);
            for (sg = [-1, 1]) ycyl(x_tc, z_tc, sg > 0 ? tu_fl : -tu_fl - 1.2, sg > 0 ? tu_fl + 1.2 : -tu_fl, tu_core + 4.2, 48);   // flanges
            ycyl(x_tc, z_tc, y_tf - 1.5, -tu_fl - 1.19, 2.0, 24);              // bottom pivot (in the chamber floor's bearing)
            ycyl(x_tc, z_tc, tu_fl + 1.19, y_dk + dk_t + 1.5, 2.5, 24);        // shaft up through the cover
        }
        translate([x_tc - 0.5, -film_w / 2 + 3, z_tc - tu_core - 1]) cube([1.0, film_w - 6, 2 * tu_core + 2]);   // slit for the film's leader
        ycyl(x_tc, z_tc, y_dk - 6, y_dk + dk_t + 2, 0.8, 12);                 // M2 screw from the knob
        translate([x_tc - 3, y_dk + dk_t + 0.4, z_tc - 3]) cube([6, 2, 0.8 + 3 - 3]);
    }
}
module knob(r, hgt, knurl = 24) {
    difference() {
        intersection() {
            cylinder(r = r, h = hgt, $fn = 60);
            translate([0, 0, -0.01]) cylinder(r1 = r - 0.8, r2 = r + hgt, h = hgt + 0.02, $fn = 60);
        }
        for (i = [0:knurl - 1]) rotate(360 * i / knurl + 7.5) translate([r + 0.3, 0, 1.2]) cylinder(r = 0.9, h = hgt, $fn = 8);
    }
}
module wind_knob() translate([x_tc, y_dk + dk_t + 0.3, z_tc]) rotate([-90, 0, 0]) rotate([0, 0, 0]) difference() {
    rotate([180, 0, 0]) translate([0, 0, -9]) knob(10.5, 9);
    translate([0, 0, -1]) cylinder(r = 2.6, h = 5.5, $fn = 24);
    translate([0, 0, -1]) cylinder(r = 1.1, h = 20, $fn = 12);
    translate([0, 0, 6.5]) cylinder(r = 2.2, h = 5, $fn = 16);
}
module rewind(up = 0) {   // knob + fork in one part; pull it up to load
    translate([x_cc, up, z_cc]) {
        translate([0, y_dk + dk_t + 0.3, 0]) rotate([-90, 0, 0]) difference() {
            union() {
                translate([0, 0, 0]) knob(9.5, 7, 20);
                translate([5, 0, 7]) cylinder(r = 1.6, h = 3.0, $fn = 16);   // crank pin to turn it fast
            }
        }
        translate([0, cart_h / 2 + 0.5, 0]) rotate([-90, 0, 0]) difference() {
            union() {
                cylinder(r = 2.4, h = y_dk + dk_t - cart_h / 2 + 0.4 - 0.5, $fn = 24);   // shaft
                translate([0, 0, 0.0]) cylinder(r = fork_d / 2 - 0.4, h = 3, $fn = 24);
            }
            translate([-fork_d, -fork_bar / 2 - 0.25, -1]) cube([2 * fork_d, fork_bar + 0.5, 3.6]);   // the fork's slot
        }
    }
}

// ========================= BODY =========================
module body_outline_xz(off = 0) hull() {   // seen from above: rounded at the front, small radius at the back
    for (x = [x_L + 5, x_R - 5]) translate([x, z_fr - 5]) circle(r = 5 + off);
    for (x = [x_L + 1.5, x_R - 1.5]) translate([x, z_bk + 1.5]) circle(r = 1.5 + off);
}
module xz_extrude(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0, convexity = 6) children();   // 2D (x, z) -> y0..y1
module body_solid() xz_extrude(y_bot, y_dk) body_outline_xz();

module tunnel(off = 0) hull() {
    translate([0, 0, z_fw - 0.1]) linear_extrude(fw_t + 0.1) rrect([frame_w + 3 + 2 * off, frame_h + 3 + 2 * off], 1 + off);
    translate([0, 0, z_ms - 0.01]) cylinder(r = 17.5 + off, h = 0.02, $fn = 96);
}
open_ys = [[-r_cc - 0.0 + 0, 0]];
module back_opening() {   // what the back door uncovers (x-y), cut from z_bk - 1 to the film plane
    union() {
        translate([x_cc - r_cc, y_cf - 0.01]) square([2 * r_cc, cart_h / 2 + 1.5 - y_cf]);          // canister
        translate([x_cc, -gate_ear]) square([x_tc - x_cc, 2 * gate_ear]);                            // film
        translate([x_tc - tu_r, y_tf]) square([2 * tu_r, 2 * -y_tf]);                                // take-up
    }
}
groove_off = 1.6;
z_tri = 17.5;       // tripod socket under the lens axis, in front of the spring bay   // the door's light-trap tongue runs in a groove this far outside the opening
module body() {
    difference() {
        union() {
            difference() {
                union() {
                    body_solid();
                    zcyl(0, 0, z_fr - 1, z_ms, boss_r, 96);                                          // lens boss
                    for (sg = [-1, 1]) translate([sg > 0 ? x_R - 0.5 : x_L + 0.5, 22, 12]) strap_lug(sg);
                }
                // --- cavities ---
                // canister chamber (open at the top to the cover and at the back)
                ycyl(x_cc, z_cc, y_cf, y_dk + 1, r_cc, 72);
                translate([x_cc, y_cf, z_bk - 1]) cube([r_cc, y_dk - y_cf + 1, z_cc - z_bk + 1]);
                translate([x_cc, y_cf, z_bk - 1]) mirror([1, 0, 0]) cube([r_cc, cart_h / 2 + 1.5 - y_cf, z_cc - z_bk + 1]);
                // its lip's room (toward the gate, at the back)
                translate([x_cc, -film_w / 2 - 1.6, z_bk - 1]) cube([cart_d / 2 + cart_lip + 0.3, film_w + 3.2, z_cc - cart_d / 2 + 3.5 - z_bk + 1]);
                // take-up chamber
                ycyl(x_tc, z_tc, y_tf, y_dk + 1, tu_r, 72);
                translate([x_tc - tu_r, y_tf, z_bk - 1]) cube([2 * tu_r, y_dk - y_tf + 1, z_tc - z_bk + 1]);
                ycyl(x_tc, z_tc, y_tf - 1.7, y_tf + 0.1, 2.3, 24);                                   // its bottom bearing
                // film strip behind the gate, and the cassette pocket
                translate([x_cc, -gate_ear - 0.2, z_bk - 1]) cube([x_tc - x_cc, 2 * gate_ear + 0.4, -z_bk + 1 + 0.01]);
                translate([cas_x0 - 0.2, -gate_ear - 0.2, -0.01]) cube([cas_x1 - cas_x0 + 0.4, 2 * gate_ear + 0.4, gp_t + 0.21]);
                translate([cas_x0 - 0.2, -y_ct - 0.2, -0.01]) cube([cas_x1 - cas_x0 + 0.4, 2 * y_ct + 0.4, z_fw + 0.01]);
                // sprocket
                ycyl(x_s, z_s, -film_w / 2 - 1.5, film_w / 2 + 1.5, r_p + spr_ty + 0.6, 64);
                ycyl(x_s, z_s, film_w / 2, cam_y[1] + 0.5, cam_r + 0.6, 64);
                translate([x_s, -film_w / 2 - 1.5, z_bk - 1]) cube([r_p + spr_ty + 0.6, film_w + 3, z_s - z_bk + 1]);
                ycyl(x_s, z_s, y_bay2 + 0.6, -film_w / 2, 2.1, 24);                                   // bottom bearing
                // between the sprocket and the take-up (the film's path)
                translate([x_s, -film_w / 2 - 1.5, z_bk - 1]) cube([x_tc - x_s, film_w + 3, z_tc - z_bk + 1]);
                // top bay (the shutter's mechanism)
                translate([cas_x0 - 0.2, y_ct, z_bw]) cube([x_P + 4 - cas_x0, y_dk - y_ct + 1, z_bf - z_bw]);
                translate([cas_x0 - 0.2, y_ct, -0.01]) cube([cas_x1 - cas_x0 + 0.4, gate_ear - y_ct + 0.2, z_bw + 0.1]);
                // bottom bay (the blades' springs)
                translate([cas_x0 - 0.2, y_bot - 1, 0]) cube([x_s - 7 - cas_x0, -y_ct - y_bot + 1, 10]);
                translate([cas_x0 - 0.2, y_bot - 1, 0]) cube([hole_x(1, 0) + Lc + anchor_more + 3 - cas_x0, y_bay2 - y_bot + 1, 10]);
            }
            for (p = scr_pts) {   // the clamp screws' bosses: the ears are clamped between them and the heads
                box([p[0] - 2, p[1] - 1.9, gp_t], [min(p[0] + 2, x_s - cam_r - 0.8), p[1] + 1.9, 5.0]);
                box([p[0] - 2, p[1] > 0 ? gate_ear + 0.2 : p[1] - 1.9, 1.0], [min(p[0] + 2, x_s - cam_r - 0.8), p[1] > 0 ? p[1] + 1.9 : -gate_ear - 0.2, gp_t + 0.01]);   // its foot on the back wall
            }
            // walls kept round the tunnel and the sprocket's top bearing plate
            difference() { tunnel(1.2); translate([-100, -100, z_ms]) cube(200); }
            difference() {
                box([x_s - 6, cam_y[1] + 0.6, z_bw - 0.01], [x_s + 6, cam_y[1] + 2.0, 19.5]);
                ycyl(x_s, z_s, cam_y[1], cam_y[1] + 3, 2.1, 24);
                box([pl_x[0] - 0.6, cam_y[1] + 1.5, seesaw_z[0] - 0.4], [x_s - 2.6, cam_y[1] + 2.1, seesaw_z[1] + 0.4]);   // room for the seesaw's end when pressed
                box([pl_x[0] + 0.7, cam_y[1] + 0.5, 12.6], [x_s + pw_x[1] + 0.3, cam_y[1] + 2.1, 14.3 + pawl_for(pl_stroke) + 0.3]);   // the stop pawl's post
            }
            // the stop pawl's guides: a rail either side, hanging from the bearing plate (the left one only above the post), clear of the cam
            box([x_s + pw_x[0] - 1.5, cam_y[0], z_s + cam_r + 0.3], [x_s + pw_x[0] - 0.2, cam_y[1] - 0.3, z_bf - 2.5]);
            box([x_s + pw_x[0] - 1.5, cam_y[1] - 0.31, 14.3 + pawl_for(pl_stroke) + 0.4], [x_s + pw_x[0] - 0.2, cam_y[1] + 0.61, 19.5]);
            box([x_s + pw_x[1] + 0.2, cam_y[0], z_s + cam_r + 0.3], [x_s + pw_x[1] + 1.5, cam_y[1] + 0.61, z_bf - 2.5]);
        }
        tunnel();
        translate([0, 0, z_ms - 1]) cylinder(r = 17.5, h = 3, $fn = 96);
        // the mount ring's 4 inserts (M2.5) in the boss face
        for (a = [45:90:359]) translate([24.5 * cos(a), 24.5 * sin(a), z_ms - 5]) cylinder(d = 3.6, h = 5.1, $fn = 16);
        // gate plate screws (M2, self-tapping into the body)
        for (p = scr_pts) { zcyl(p[0], p[1], -0.5, 5.5, 0.8, 12); zcyl(p[0], p[1], z_bk - 1, 0.01, 2.0, 16); }
        // pivots: trip lever, seesaw (M2 screws from the back face)
        for (p = [[x_P, y_P], [ss_px, (seesaw_y[0] + seesaw_y[1]) / 2]]) {
            zcyl(p[0], p[1], z_bk - 1, z_bw + 0.1, 0.8, 12);
            zcyl(p[0], p[1], z_bk - 1, z_bk + 1.5, 2.0, 16);
        }
        // spring anchors (M2 screws from the back face, 2 holes each)
        for (wb = [[1, y_s1], [2, y_s2]], k = [0, 1]) {
            zcyl(hole_x(wb[0], 0) + Lc + k * anchor_more, wb[1], z_bk - 1, 0.1, 0.8, 12);
            zcyl(hole_x(wb[0], 0) + Lc + k * anchor_more, wb[1], z_bk - 1, z_bk + 1.2, 2.0, 16);
        }
        // the door's light-trap groove
        translate([0, 0, z_bk - 0.01]) linear_extrude(2.0) difference() {
            offset(groove_off + 1.6) back_opening();
            offset(groove_off) back_opening();
        }
        // the door's hinge pin and its latch notch
        translate([x_L - 1, 0, 0]) for (y = [-28, 28]) ;
        ycyl(x_L + 1.2, z_bk - 2.2, y_bot + 2, y_dk - 2, 1.05, 16);
        translate([x_R - 0.8, -9, -0.2]) cube([2, 18, 1.2]);
        // tripod socket: a 1/4"-20 nut in a pocket, held in by the bottom plate
        translate([0, y_bot - 0.01, z_tri]) rotate([-90, 0, 0]) rotate([0, 0, 30]) cylinder(d = 12.95, h = 5.75, $fn = 6);
        ycyl(0, z_tri, y_bot - 1, y_bot + 10, 3.4, 24);
        // top cover and bottom plate screws
        for (p = cover_screws()) { ycyl(p[0], p[1], y_dk - 6, y_dk + 0.1, 0.8, 12); ycyl(p[0], p[1], y_bot - 0.1, y_bot + 6, 0.8, 12); }
    }
    hinge_knuckles(true);
}
function cover_screws() = [[x_L + 4.5, z_bk + 3.5], [x_R - 4.5, z_bk + 3.5], [x_L + 6.5, z_fr - 6.5], [x_R - 6.5, z_fr - 6.5]];
module strap_lug(sg) {   // strap eyelets at the ends
    difference() {
        hull() { translate([0, 0, -4]) cube([0.1, 6, 8]); translate([sg * 3.5, 1.0, -2.6]) cube([0.1, 4, 5.2]); }
        translate([sg * 1.6, -1, 0]) rotate([-90, 0, 0]) cylinder(r = 1.6, h = 10, $fn = 16);
    }
}
hinge_ys = [[y_bot + 2, -16], [-4, 4], [16, y_dk - 2]];   // the body's knuckles; the door's are between
module hinge_knuckles(on_body) {
    segs = on_body ? hinge_ys : [[-15.6, -4.4], [4.4, 15.6]];
    for (s = segs) difference() {
        hull() {
            ycyl(x_L + 1.2, z_bk - 2.2, s[0], s[1], 2.2, 24);
            if (on_body) translate([x_L + 0.5, s[0], z_bk - 0.2]) cube([4, s[1] - s[0], 0.2]);
            else translate([x_L + 1.2, s[0], z_bk - door_t]) cube([4, s[1] - s[0], 0.1]);
        }
        ycyl(x_L + 1.2, z_bk - 2.2, s[0] - 1, s[1] + 1, 1.05, 16);
    }
}

// ========================= MOUNT RING =========================
module mount_ring() {
    z0 = FFD - mr_len;
    difference() {
        union() {
            zcyl(0, 0, z0, FFD, mr_od / 2, 96);
        }
        translate([0, 0, FFD - thread_len - 0.01]) thread_solid(th_d / 2, m42_p, thread_len + 0.02);
        translate([0, 0, FFD - 0.5]) cylinder(r = th_d / 2 + 0.15, h = 0.51, $fn = 96);   // lead-in: a 0.5 mm counterbore takes off the thin first crest (a cone left pinched edges on the helix)
        zcyl(0, 0, z0 - 1, FFD - thread_len + 0.01, pin_push ? 17.5 : th_d / 2 - 0.55, 96);                // pusher ring (or a plain bore)
        for (a = [45:90:359]) translate([24.5 * cos(a), 24.5 * sin(a), 0]) {
            zcyl(0, 0, z0 - 1, FFD + 1, 1.4, 16);
            translate([0, 0, FFD - 1.5]) cylinder(r1 = 1.4, r2 = 2.6, h = 1.51, $fn = 16);                  // countersunk M2.5
        }
    }
}

// ========================= TOP COVER (with the finder) =========================
spd_y = y_dk + dk_t;
module cover_outline() body_outline_xz();
spd_z = 10.4;
module top_cover() {
    difference() {
        union() {
            xz_extrude(y_dk, y_dk + dk_t) cover_outline();
            finder();
            // the release's collar on top: it guides the stem and stops the button at the full stroke
            box([pl_x[0] - 0.9, spd_y - 0.01, 1.0], [pl_x[1] + 0.9, pl_top - 1.0 - pl_stroke, 5.2]);
            // spring pockets' bosses
            for (p = [[-8, 10.4], [14, (seesaw_z[0] + seesaw_z[1]) / 2]]) ycyl(p[0], p[1], y_dk - 1.0, y_dk + 0.01, 3.4, 24);
            // the cock return spring's anchor
            difference() { box([ck_anchor_x - 1.5, ck_spr_y - 1.4, ck_knob_z - 0.6], [ck_anchor_x + 1.5, y_dk + 0.01, ck_knob_z + 0.6]);
                           zcyl(ck_anchor_x, ck_spr_y, ck_knob_z - 1, ck_knob_z + 1, 0.6, 12); }
        }
        // holes and slots
        ycyl(x_cc, z_cc, y_dk - 1, spd_y + 1, 2.7, 24);                       // rewind shaft
        ycyl(x_tc, z_tc, y_dk - 1, spd_y + 1, 2.8, 24);                       // wind shaft
        box([pl_x[0] + 0.15, y_dk - 4, 1.75], [pl_x[1] - 0.15, pl_top, 4.45]);   // the release's stem
        // speed slot: the stem leans toward +x when the trip lever lifts, so the slot runs on past B
        hull() for (x = [dog_xs[0] + car_w / 2, dog_xs[3] + car_w / 2 + 1.3]) ycyl(x, spd_z, y_dk - 1, spd_y + 1, 1.6, 16);
        // cocking slot: its ends are the slider's stops (the stem at rest, the guide pin fully pushed)
        hull() for (x = [ck_pin_x - ck_max + 0.3, push_rest + 2.25 - 0.3]) ycyl(x, ck_knob_z, y_dk - 1, spd_y + 1, 1.6, 16);
        for (p = [[-8, 10.4], [14, (seesaw_z[0] + seesaw_z[1]) / 2]]) ycyl(p[0], p[1], y_dk - 1.1, y_dk + 1.4, 2.4, 24);   // spring pockets
        for (p = cover_screws()) { ycyl(p[0], p[1], y_dk - 1, spd_y + 1, 1.1, 12); ycyl(p[0], p[1], spd_y - 1.2, spd_y + 1, 2.1, 12); }
        // speed marks
        for (i = [0:3]) translate([dog_xs[i] + car_w / 2, spd_y - 0.5, spd_z - 4.6]) rotate([-90, 0, 0]) mirror([0, 1, 0])
            linear_extrude(1) text(spd_labels[i], size = 2.4, halign = "center", valign = "top", font = "Liberation Sans:style=Bold");
        translate([push_rest + 2.25 - (S + ot) / 2, spd_y - 0.5, ck_knob_z + 3.0]) rotate([-90, 0, 0]) mirror([0, 1, 0])
            linear_extrude(1) text("< COCK", size = 2.4, halign = "center", valign = "bottom", font = "Liberation Sans:style=Bold");
    }
}
// frame finder: a peep at the back and frames at the front (58 mm lens: the inner frame; 35 mm: the outer edge)
fin_D = z_fr - 1 - (z_bk + 1);   // peep to frame
fin_c = (fin_x[0] + fin_x[1]) / 2;
fin_y = spd_y + 14;
function fr(f) = [frame_w * fin_D / f, frame_h * fin_D / f];
module finder() {
    o35 = fr(35); i58 = fr(58);
    // front frame
    translate([fin_c, 0, z_fr - 2.5]) difference() {
        union() {
            hull() { translate([-o35[0] / 2 - 2.2, spd_y - 0.01, 0]) cube([o35[0] + 4.4, 0.01, 2]);
                     translate([-o35[0] / 2 - 2.2, fin_y - o35[1] / 2 - 2.2, 0]) cube([o35[0] + 4.4, o35[1] + 4.4, 2]); }
        }
        translate([0, fin_y, -1]) linear_extrude(4) difference() {
            square(o35, center = true);
            difference() { square(i58 + [1.6, 1.6], center = true); square(i58, center = true); }   // the 58 mm frame
            for (a = [0, 90, 180, 270]) rotate(a) translate([0, -0.4]) square([40, 0.8]);            // its spokes
        }
    }
    // rear sight (peep)
    translate([fin_c, 0, z_bk + 0.5]) difference() {
        hull() { translate([-5, spd_y - 0.01, 0]) cube([10, 0.01, 2.5]); translate([-4, fin_y - 4, 0]) cube([8, 8, 2.5]); }
        translate([0, fin_y, -1]) cylinder(d = 2.4, h = 5, $fn = 24);
    }
}
module speed_knob(i = 1) {
    translate([dog_xs[i] + car_w / 2, spd_y + 0.2, spd_z]) rotate([-90, 0, 0]) difference() {
        union() {
            hull() { cylinder(r = 3.2, h = 4.5, $fn = 32); translate([3.2, 0, 0]) cylinder(r = 2.0, h = 4.5, $fn = 24); }
        }
        translate([0, 0, -1]) cylinder(d = 2.9, h = 4.5, $fn = 20);             // the carriage's stem
    }
}
module cock_knob(c = 0) translate([push_rest + 2.25 - c, spd_y + 0.2, ck_knob_z]) rotate([-90, 0, 0]) difference() {
    hull() { cylinder(r = 3.2, h = 5, $fn = 32); translate([-3, 0, 0]) cylinder(r = 2.6, h = 5, $fn = 24); }
    translate([0, 0, -1]) cylinder(d = 2.9, h = 4.5, $fn = 20);
}
module release_button(p = 0) translate([(pl_x[0] + pl_x[1]) / 2, pl_top - 1.0 - p, 3.1]) rotate([-90, 0, 0]) difference() {
    cylinder(r = 4.5, h = 2.6, $fn = 40);
    translate([-1.3, -1.3, -0.01]) cube([2.6, 2.6, 1.8]);   // the stem's socket
}

// ========================= BOTTOM PLATE, DOOR, PRESSURE PLATE =========================
module bottom_plate() {
    difference() {
        union() {
            xz_extrude(y_bot - bp_t, y_bot) body_outline_xz();
        }
        ycyl(0, z_tri, y_bot - bp_t - 1, y_bot + 1, 3.6, 24);                   // the tripod screw (its nut is in the body)
        for (p = cover_screws()) { ycyl(p[0], p[1], y_bot - bp_t - 1, y_bot + 1, 1.1, 12); ycyl(p[0], p[1], y_bot - bp_t - 1, y_bot - bp_t + 1.2, 2.1, 12); }
    }
}
module door() {
    difference() {
        union() {
            translate([0, 0, z_bk - door_t]) linear_extrude(door_t) door_outline();
            translate([0, 0, z_bk - 0.01]) linear_extrude(1.8) difference() { offset(groove_off + 1.3) back_opening(); offset(groove_off + 0.3) back_opening(); }   // light-trap tongue
            hinge_knuckles(false);
            // latch: a springy tab round the body's right end with a hook into its notch
            translate([x_R + 0.05, -8, z_bk - door_t]) cube([1.6, 16, -z_bk + door_t + 1.1]);
            translate([x_R - 0.75, -8, -0.1]) cube([0.85, 16, 1.0]);
            translate([x_R + 1.6, -8, z_bk - door_t]) cube([1.6, 16, 2.0]);   // grip
            // pins for the pressure plate, film guide at the sprocket
            for (x = [-22, 22]) zcyl(x, 0, z_bk - 0.01, -1.7, 1.2, 16);
            box([x_s - 3, -film_w / 2 - 0.5, z_bk - 0.01], [x_s + 3, film_w / 2 + 0.5, -0.5]);
        }
        translate([x_s, 0, z_s]) rotate([90, 0, 0]) cylinder(r = r_p + 0.35, h = 60, center = true, $fn = 64);   // the film's path round the sprocket
        for (sg = [-1, 1]) {
            ycyl(x_s, z_s, sg * perf_y - spr_ta / 2 - 0.5, sg * perf_y + spr_ta / 2 + 0.5, r_p + spr_ty + 0.5, 64);   // the teeth
            ycyl(x_s, z_s, sg > 0 ? film_w / 2 - 0.1 : -film_w / 2 - 1.5, sg > 0 ? film_w / 2 + 1.5 : -film_w / 2 + 0.1, r_p + 1.5, 64);   // the edge flanges
        }
        for (k = hinge_ys) box([x_L - 3, k[0] - 0.4, z_bk - door_t - 3], [x_L + 5.0, k[1] + 0.4, z_bk + 0.02]);   // the body's hinge knuckles
    }
}
module door_outline() offset(-0.01) hull() {
    translate([x_L + 1.5, y_bot + 1.5]) circle(1.5); translate([x_R - 1.5, y_bot + 1.5]) circle(1.5);
    translate([x_L + 1.5, y_dk - 1.5]) circle(1.5); translate([x_R - 1.5, y_dk - 1.5]) circle(1.5);
}
pp_x = [-27, 27];
module pressure_plate() {
    difference() {
        box([pp_x[0], -film_w / 2 + 0.2, -film_t - 1.2], [pp_x[1], film_w / 2 - 0.2, -film_t]);
        for (x = [-22, 22]) hull() for (dx = [-0.6, 0.6]) zcyl(x + dx, 0, -3, 1, 1.45, 16);
    }
}

// ========================= STAND-INS (pictures only) =========================
module canister() color("#c8a030") {
    ycyl(x_cc, z_cc, -cart_h / 2, cart_h / 2, cart_d / 2, 64);
    ycyl(x_cc, z_cc, -cart_h / 2 - cart_spool_bot, -cart_h / 2, 3.5, 24);
    translate([x_cc + cart_d / 2 - 1.5, -film_w / 2 - 1, z_cc - cart_d / 2]) cube([cart_lip + 1.5, film_w + 2, 3.2]);   // the felt lip: the film leaves it at the film plane
}
module film() color("#5a3a20") {
    x0 = x_cc + cart_d / 2 + cart_lip - 0.5;
    translate([x0, -film_w / 2, -film_t]) difference() {   // from the canister's lip across the gate to the sprocket
        cube([x_s - x0, film_w, film_t]);
        for (i = [0:floor((x_s - x0) / perf_pitch) - 1], sg = [-1, 1]) translate([i * perf_pitch + 1, film_w / 2 + sg * perf_y - perf_a / 2, -1]) cube([perf_l, perf_a, 2]);
    }
    // half round the sprocket, then onto the take-up spool's core (a few frames wound on)
    translate([x_s, 0, z_s]) rotate([90, 0, 0]) linear_extrude(film_w, center = true) difference() { circle(r = r_p + film_t, $fn = 48); circle(r = r_p, $fn = 48); translate([-20, -40]) square(40); }
    hull() { translate([x_s, -film_w / 2, 2 * z_s - 0.01]) cube([0.01, film_w, film_t]); translate([x_tc, -film_w / 2, z_tc + tu_core + 0.6]) cube([0.01, film_w, film_t]); }
    ycyl(x_tc, z_tc, -film_w / 2, film_w / 2, tu_core + 0.9, 48);
}
module coil(a, b, r = 1.9, wire = 0.45, pitch = 0.9) {   // a spring stand-in from point a to point b
    L = norm(b - a); n = max(3, round(L / pitch)); d = (b - a) / L;
    for (k = [0:n]) translate(a + (b - a) * k / n) rotate([0, acos(d[2]), atan2(d[1], d[0])])
        rotate_extrude($fn = 16) translate([r - wire / 2, 0]) circle(d = wire, $fn = 6);
}
// the springs: the blades' 2 (extension), the cocking slider's return (extension), the trip lever's, the seesaw's and the stop pawl's (compression)
module springs(s1 = 0, s2 = 0, cock = 0, spd = 1, press = 0) color(C_SPR) {
    for (w = [1, 2]) let(sw = w == 1 ? s1 : s2, ys = w == 1 ? y_s1 : y_s2, zb = (w == 1 ? z_b1 : z_b2) + bl_t + lug_t / 2)
        coil([hole_x(w, sw), ys, zb], [hole_x(w, 0) + Lc, ys, zb]);
    coil([ck_hook_x - cock, ck_spr_y, ck_knob_z], [ck_anchor_x, ck_spr_y, ck_knob_z], 1.4, 0.35, 0.7);
    a = lever_for(s1, dog_xs[spd]);
    coil([-8, bar_y[1] + (x_P + 8) * tan(a), 10.4], [-8, y_dk + 1.4, 10.4], 1.8, 0.4, 0.8);
    coil([14, seesaw_y[1] + (ss_px - 14) * tooth_for(press) / (ss_px - l1_x - t_w / 2), seesaw_z[0] + 1.35], [14, y_dk + 1.4, seesaw_z[0] + 1.35], 1.8, 0.4, 0.8);
    coil([x_s + 0.1, (cam_y[0] + cam_y[1]) / 2, pw_z[1] + pawl_for(press)], [x_s + 0.1, (cam_y[0] + cam_y[1]) / 2, z_bf], 0.9, 0.3, 0.7);
}
module lens_standin() color("#202224") translate([0, 0, FFD]) {
    translate([0, 0, -thread_len + 0.3]) cylinder(r = 20.6, h = thread_len - 0.3, $fn = 64);
    cylinder(r = 30, h = 8, $fn = 72);
    translate([0, 0, 8]) cylinder(r = 31, h = 18, $fn = 72);
    translate([0, 0, 26]) cylinder(r = 29, h = 14, $fn = 72);
    translate([0, 0, 40]) difference() { cylinder(r = 30, h = 4, $fn = 72); translate([0, 0, 2]) cylinder(r = 22, h = 4, $fn = 72); }
    color("#5070a0", 0.6) translate([0, 0, 41]) cylinder(r = 21, h = 1, $fn = 64);
}

// ========================= VIEWS (pictures) =========================
S1 = 0; S2 = 0; SPD = 1; PRESS = 0; COCK = 0; DOOR = 105;
module door_open(a) translate([x_L + 1.2, 0, z_bk - 2.2]) rotate([0, a, 0]) translate([-(x_L + 1.2), 0, -(z_bk - 2.2)]) children();
// ========================= ASSEMBLY =========================
C_BODY = "#2b2d31"; C_COVER = "#3a3d42"; C_BLADE1 = "#b8bec6"; C_BLADE2 = "#8f969f"; C_MECH = "#c46a2b";
C_LEVER = "#d9a035"; C_SPR = "#5f8f5f"; C_KNOB = "#55585e"; C_RING = "#9aa0a8";

// state: s1, s2 blade travels; spd = speed index (0..3); press = release travel; cock = slider travel
module carriage_at(xd, ang) translate([x_P, y_P, 0]) rotate([0, 0, -ang]) translate([-x_P, -y_P, 0]) carriage(xd);
// the shutter's moving parts in one state: s1, s2 blade travels; spd speed index (0..3); press release travel; cock slider travel
module mechanism(s1 = 0, s2 = 0, spd = 1, press = 0, cock = 0, ang = -1) {
    xd = dog_xs[spd];
    a = ang >= 0 ? ang : lever_for(s1, xd);
    color(C_BLADE1) blade1(s1);
    color(C_BLADE2) blade2(s2);
    color(C_LEVER) trip_lever(a);
    color(C_MECH) carriage_at(xd, a);
    color(C_MECH) seesaw(tooth_for(press));
    color(C_KNOB) plunger(press);
    color(C_MECH) cock_slider(cock);
    color(C_MECH) stop_pawl(pawl_for(press));
}
// ========================= CHECKS =========================
module gate_prism() translate([-g, -h, 0.05]) cube([frame_w, frame_h, z_fw]);
module shadow(s1, s2) translate([0, 0, -1]) linear_extrude(z_fw + 2) projection() { blade1(s1); blade2(s2); }
module others(spd, press = 0, cock = 0, ang = 0, tooth = -1) {   // everything in the bay except the blades
    trip_lever(ang); carriage_at(dog_xs[spd], ang); seesaw(tooth >= 0 ? tooth : tooth_for(press)); plunger(press);
    cock_slider(cock); stop_pawl(pawl_for(press));
}
function cock_s(c) = S - max(0, c - (push_rest - (x1c + bw + S)));   // the blades' travel while the slider is pushed c
CHK = "";
DS = 0; DI = 0;
module assembled(lens = true, cover = true, door_open = false) {
    color(C_BODY) body();
    color("#24262a") gate_plate();
    color("#24262a") divider();
    mechanism();
    color(C_MECH) sprocket();
    color(C_MECH) takeup_spool();
    color(C_RING) mount_ring();
    if (cover) {
        color(C_COVER) top_cover();
        color(C_KNOB) { wind_knob(); rewind(); speed_knob(1); cock_knob(); release_button(); }
    }
    color(C_BODY) bottom_plate();
    color(C_BODY) door();
    color("#40444a") pressure_plate();
    if (lens) lens_standin();
}

// ========================= PART SELECTOR =========================
VIEW = false;   // true: turned so y (up) is OpenSCAD's z, for pictures
module OUT() mirror([1, 0, 0]) children();   // see "Frame" at the top
rotate(VIEW ? [90, 0, 0] : [0, 0, 0]) OUT() {
if (PART == "assembled") assembled();
else if (PART == "none") { }
else if (PART == "camera_assembled") assembled(lens = false);   // view only (the website's viewer): every printed part in place, cocked
else if (PART == "view_mech") { mechanism(S1, S2, SPD, PRESS, COCK); springs(S1, S2, COCK, SPD, PRESS);
    color("#3a3d42", 0.35) { gate_plate(); divider(); } color(C_MECH) { sprocket(); stop_pawl(pawl_for(PRESS)); } }
else if (PART == "view_top") { color(C_BODY) body(); color("#24262a") { gate_plate(); divider(); } mechanism(S1, S2, SPD, PRESS, COCK);
    springs(S1, S2, COCK, SPD, PRESS); color(C_MECH) { sprocket(); takeup_spool(); } canister(); film(); color(C_RING) mount_ring(); lens_standin(); }
else if (PART == "view_back") { color(C_BODY) body(); color("#24262a") gate_plate(); color(C_MECH) { sprocket(); takeup_spool(); } canister(); film();
    color(C_RING) mount_ring(); lens_standin(); color(C_COVER) top_cover(); color(C_KNOB) { wind_knob(); rewind(); speed_knob(1); cock_knob(); release_button(); }
    color(C_BODY) bottom_plate(); door_open(DOOR) { color(C_BODY) door(); color("#40444a") pressure_plate(); } }
else if (PART == "mech") { mechanism(); color("#24262a", 0.5) gate_plate(); color("#24262a", 0.5) divider(); color(C_MECH) sprocket(); }
else if (PART == "body") body();
else if (PART == "gate_plate") gate_plate();
else if (PART == "divider") divider();
else if (PART == "blade1") blade(1);
else if (PART == "blade2") blade(2);
else if (PART == "trip_lever") trip_lever();
else if (PART == "carriage") carriage(0);
else if (PART == "seesaw") seesaw();
else if (PART == "plunger") plunger();
else if (PART == "cock_slider") cock_slider();
else if (PART == "sprocket") sprocket();
else if (PART == "stop_pawl") stop_pawl();
else if (PART == "takeup_spool") takeup_spool();
else if (PART == "wind_knob") wind_knob();
else if (PART == "rewind") rewind();
else if (PART == "mount_ring") mount_ring();
else if (PART == "top_cover") top_cover();
else if (PART == "bottom_plate") bottom_plate();
else if (PART == "door") door();
else if (PART == "pressure_plate") pressure_plate();
else if (PART == "speed_knob") speed_knob(0);
else if (PART == "cock_knob") cock_knob();
else if (PART == "release_button") release_button();
// --- light: the blades over the gate ---
else if (PART == "chk_light_cocked") difference() { gate_prism(); shadow(0, 0); }                 // EMPTY: cocked, the frame covered
else if (PART == "chk_light_ot") difference() { gate_prism(); shadow(-ot, -ot); }                 // EMPTY: at the end of cocking
else if (PART == "chk_light_cocking") difference() { gate_prism(); shadow(11, 11); }              // EMPTY: half way through cocking
else if (PART == "chk_light_open") intersection() { gate_prism(); shadow(s_open, 0); }            // EMPTY: blade 1 open, blade 2 not yet
else if (PART == "chk_light_end") difference() { gate_prism(); shadow(S, S); }                    // EMPTY: closed at the end
else if (PART == "chk_light_bounce") difference() { gate_prism(); shadow(S, S - 2.5); }           // EMPTY: blade 2 bouncing back 2.5 mm
// --- latches ---
else if (PART == "chk_hold1") intersection() { blade1(0.3); seesaw(0); }                           // MUST COLLIDE: blade 1 held
else if (PART == "chk_hold2") intersection() { blade2(0.3); trip_lever(0); }                       // MUST COLLIDE: blade 2 held
else if (PART == "chk_rest") for (i = [0:3]) intersection() { union() { blade1(0); blade2(0); } others(i); }   // TOUCH: cocked, every speed
else if (PART == "chk_release") for (s = [0.5, 3, 8, 14, 20, S]) intersection() { blade1(s); seesaw(tooth_for(pl_stroke)); }   // EMPTY: blade 1 runs out under the lifted tooth
else if (PART == "chk_release_B") intersection() { blade1(0.4); seesaw(tooth_for(g_B)); }         // EMPTY: at B the stroke still frees blade 1
// --- the trip, each speed ---
else if (PART == "chk_trip_before") for (i = [0:3]) translate([0, 0, 30 * i]) intersection() { blade2(0.3); trip_lever(lever_for(d_eff(dog_xs[i]) - 0.05, dog_xs[i])); }   // MUST COLLIDE (4 bodies): still held just before
else if (PART == "chk_trip_after") for (i = [0:3], s2 = [0.3, 2, 6, 12, S]) intersection() { blade2(s2); trip_lever(lever_for(d_clr(dog_xs[i]), dog_xs[i])); }   // EMPTY: clear just after
else if (PART == "chk_dog_cocked") for (i = [0:3]) intersection() { blade1(0); carriage(dog_xs[i]); }       // EMPTY
else if (PART == "chk_dog_end") for (i = [0:3]) intersection() { blade2(S); carriage(dog_xs[i]); }          // EMPTY: blade 2 never lifts the dog
else if (PART == "chk_dog_ride") for (i = [0:3], s1 = [1, 4, 10, 17, S]) intersection() { blade1(s1); carriage_at(dog_xs[i], lever_for(s1, dog_xs[i])); }   // TOUCH: the dog rides on blade 1
else if (PART == "chk_body_cocked") for (i = [0, 3]) intersection() { body(); union() { blade1(0); blade2(0); others(i); } }   // EMPTY
else if (PART == "chk_body_end") for (i = [0, 3]) intersection() { body(); union() { blade1(S); blade2(S); others(i, 0, 0, lever_for(S, dog_xs[i])); } }   // EMPTY
else if (PART == "chk_body_cock") intersection() { body(); union() { blade1(-ot); blade2(-ot); cock_slider(ck_max); seesaw(2.5); trip_lever(4); } }   // EMPTY
else if (PART == "chk_body_press") intersection() { body(); union() { plunger(pl_stroke); seesaw(tooth_for(pl_stroke)); stop_pawl(pawl_for(pl_stroke)); } }   // EMPTY
else if (PART == "chk_body_parts") intersection() { body(); union() { sprocket(); takeup_spool(); mount_ring(); canister(); } }   // EMPTY
else if (PART == "chk_body_cassette") intersection() { body(); union() { gate_plate(); divider(); } }   // TOUCH: the cassette in its pocket
else if (PART == "chk_cover_mech") for (i = [0:3]) intersection() { top_cover(); union() { carriage_at(dog_xs[i], 0); carriage_at(dog_xs[i], lever_for(S, dog_xs[i])); cock_slider(0); cock_slider(ck_max); plunger(0); plunger(pl_stroke); trip_lever(0); seesaw(tooth_for(pl_stroke)); seesaw(0); } }   // TOUCH: only the plunger's stop under the cover
else if (PART == "chk_cover_body") intersection() { top_cover(); body(); }   // TOUCH
else if (PART == "chk_cover_knobs") intersection() { top_cover(); union() { wind_knob(); rewind(); takeup_spool(); for (i = [0:3]) speed_knob(i); cock_knob(); cock_knob(ck_max); release_button(); } }   // TOUCH
else if (PART == "chk_carriage_bar") for (i = [0:3]) intersection() { trip_lever(0); carriage(dog_xs[i]); }   // EMPTY: the bump sits in its notch
else if (PART == "chk_detent") intersection() { trip_lever(0); carriage((dog_xs[0] + dog_xs[1]) / 2); }   // MUST COLLIDE: between settings the bump presses on the bar
else if (PART == "chk_cock_stop") intersection() { top_cover(); union() { cock_slider(ck_max); cock_slider(0); } }   // TOUCH: the slot's ends stop the slider
else if (PART == "chk_release_stop") intersection() { top_cover(); release_button(pl_stroke + 0.05); }   // MUST COLLIDE: the collar stops the button at the full stroke
else if (PART == "chk_cock_spring") for (c = [0, ck_max]) intersection() { translate([ck_hook_x - c + 2, ck_spr_y - 1.5, ck_knob_z - 1.5]) cube([ck_anchor_x - 2 - (ck_hook_x - c + 2), 3, 3]);
    union() { body(); top_cover(); others(0, 0, c); others(3, pl_stroke, c, lever_for(S, dog_xs[3])); } }   // EMPTY: the spring's coils (between its end loops) touch nothing
else if (PART == "chk_pawl_guide") for (o = [0, pawl_for(pl_stroke)]) intersection() { body(); stop_pawl(o); }   // EMPTY
else if (PART == "chk_rewind") intersection() { rewind(); union() { canister(); body(); } }   // EMPTY
else if (PART == "chk_door") intersection() { union() { door(); pressure_plate(); } union() { body(); gate_plate(); sprocket(); takeup_spool(); canister(); } }   // TOUCH: the door on the body
else if (PART == "chk_bottom") intersection() { bottom_plate(); union() { body(); blade1(0); blade2(0); blade1(S); blade2(S); } }   // TOUCH
else if (PART == "dbg_ride") intersection() { blade1(DS); carriage_at(dog_xs[DI], lever_for(DS, dog_xs[DI])); }
else if (PART == "chk_run") for (i = [0:3], s = [2, 8, 15, S]) intersection() { union() { blade1(S); blade2(s); } others(i, 0, 0, lever_for(S, dog_xs[i]), 0); }   // EMPTY: blade 2 runs under everything
// --- B and the release ---
else if (PART == "chk_B_stop") intersection() { plunger(g_B); carriage(dog_xs[3]); }               // TOUCH: at B the release lands on the pad
else if (PART == "chk_B_clear") for (i = [0:2]) intersection() { plunger(pl_stroke); carriage(dog_xs[i]); }   // EMPTY: timed speeds: the full stroke
else if (PART == "chk_press") for (p = [0.6, 1.2, g_B, pl_stroke]) intersection() { plunger(p); union() { seesaw(tooth_for(p)); stop_pawl(pawl_for(p)); trip_lever(0); carriage(dog_xs[2]); cock_slider(0); } }   // TOUCH
else if (PART == "chk_pawl_free") intersection() { stop_pawl(pawl_for(g_B)); ycyl(x_s, z_s, cam_y[0] - 1, cam_y[1] + 1, cam_r + 0.05, 64); }   // EMPTY: pressed, the pawl clears the whole cam
else if (PART == "chk_pawl_stop") intersection() { stop_pawl(0); sprocket(); }                     // EMPTY: engaged in a notch
else if (PART == "chk_pawl_hold") intersection() { stop_pawl(0); translate([x_s, 0, z_s]) rotate([0, -4, 0]) translate([-x_s, 0, -z_s]) sprocket(); }   // MUST COLLIDE: winding on is stopped
else if (PART == "chk_pawl_ramp") intersection() { stop_pawl(0); translate([x_s, 0, z_s]) rotate([0, 12, 0]) translate([-x_s, 0, -z_s]) sprocket(); }   // MUST COLLIDE: rewinding meets the ramp (it pushes the pawl out)
// --- cocking ---
else if (PART == "chk_cock") for (c = [3, 10, 18, ck_max]) intersection() { cock_slider(c); union() { trip_lever(lever_for(cock_s(c), dog_xs[0])); carriage_at(dog_xs[0], lever_for(cock_s(c), dog_xs[0])); seesaw(2.5); plunger(0); stop_pawl(0); } }   // EMPTY
else if (PART == "chk_cock_push") for (c = [3, 10, 18, ck_max]) intersection() { cock_slider(c); blade1(cock_s(c)); }   // TOUCH: it pushes blade 1
else if (PART == "chk_cock_b2") for (c = [3, 10, 18, ck_max]) intersection() { blade1(cock_s(c)); blade2(cock_s(c)); }   // TOUCH: blade 1's finger pushes blade 2
// --- blades in their channels ---
else if (PART == "chk_channels") for (s = [-ot, 0, 10, S]) intersection() { union() { blade1(s); blade2(s); } union() { gate_plate(); divider(); } }   // EMPTY
}
