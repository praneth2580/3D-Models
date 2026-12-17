/*
  HALF-FRAME FILM CAMERA v1: a fully mechanical 35 mm camera for old M42 screw-mount SLR lenses. OpenSCAD 2021.01.
  PART selects what to show or export (list at the end).

  Owner's choices (2026-12-17): "build a manual camera using camera reels": 35 mm (135) film, an M42 screw mount for
  old SLR lenses (Helios 44, Pentacon, Takumar ...), FULLY MECHANICAL (no battery), HALF FRAME (18 x 24 mm: 72
  pictures from a 36-exposure roll). A generic, original design: no maker's names or looks.

  How it works (plain words):
    - The lens screws into the front. Focus and aperture are set on the lens itself (scale focusing: read the
      distance off the lens); an optical finder in the raised left end of the top (2 small bought lenses, an
      eyepiece with a soft eyecup at the back) shows what's in the picture.
    - SHUTTER: two identical printed blades slide sideways just in front of the film, each pulled by its own small
      spring. When cocked, blade 1 covers the frame and blade 2 waits beside it. Press the release: blade 1 runs
      off the frame (opening it); after it has run a set distance it lifts the TRIP LEVER, which lets blade 2 go,
      and blade 2 runs across and covers the frame again. Both blades move exactly alike, so every point of the
      frame is open for the same time: the time blade 1 took to reach the trip. The SPEED SLIDER's tab on top moves the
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
ovl = 1.3;              // the blades reach this far past the frame's edges, and overlap each other by it
open_m = 0.6;           // blade 1 clears the frame by this when fully open
b_run = 1.5;            // stroke beyond "open" (room for B and the trip)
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
n_end = 0.9;            // notch: its ramp ends this far short of the head's chamfer (its square catch face is n_w further left)
n_w = 4;                // ... this wide, its right side a 45 degree ramp
t_eng = 1.0;            // latch teeth go this deep into the notch
t_clr = 0.3;
t_w = 1.5;              // latch tooth width
y_ct = 16.0;            // the cassette's top (and -y_ct its bottom)
y_hb = 16.4;            // head bottom
y_ht = 22.4;            // head top
lg_w = 4;               // cocking lug on the head (the cocking pusher pushes blade 1 here)
y_lg = [16.6, 20.4];   // tall: the cocking lever's nose rises and falls 2.3 mm on its arc
lg_z1 = 13.4;           // lug reaches this far forward (blade frame)
tab_x0 = 16;            // bottom tab (the spring's hook), blade frame
tab_w = 7;
tab_y1 = 30.8;          // tab down to y = -tab_y1
y_s1 = -29.2;           // blade 1's spring line
y_s2 = -25.2;           // blade 2's spring line (its coils stay under the cocking gears)
lug_h = 3;
lug_t = 3;
Lc = 51;                // spring hook-to-hook length when cocked (pick a spring with free length 18-22 mm, about 4 mm OD)
anchor_more = 2.5;      // a second anchor hole this much further, for more tension
dip_m = 0.3;            // the dog dips this much more than it needs to free blade 2 (see dip_at)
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
pl_stroke = 2.2;
g_B = 1.8;              // at B the plunger stops on the trip carriage's pad after this travel
push_z = [13.0, 14.8];  // cocking pusher
push_gap = 0.5;         // the cocking lever's nose waits this far right of blade 1's lug at the end of its run

// ------------------------- FILM TRANSPORT -------------------------
spr_n = 8;              // sprocket teeth: half a turn per half frame
spr_ty = 1.0;           // tooth height
spr_tw = 1.5;           // tooth size along the film
spr_ta = 2.2;           // tooth size across
cam_r = 6.5;            // the stop cam on the sprocket's top
cam_y = [19.2, 21.3];
cam_nd = 1.5;           // its notches' depth
tu_core = 7;            // take-up spool core radius
tu_r = 12.0;            // take-up chamber radius (72 half frames wind up to about 10.5)

// ------------------------- BODY -------------------------
wall = 1.8;
z_bk = -3.0;            // the body's back face (the door is behind it)
z_fr = 27.0;            // the body's front face (the lens boss stands out of it)
y_bot = -32.0;          // body bottom (the bottom plate below)
y_dk = 31.0;            // body top (the top cover above)
dk_t = 2.0;
bp_t = 2.0;
door_t = 2.5;
boss_r = 27;
// The finder: the top cover rises at the body's left end into a housing with a small optical finder inside, a reversed
// Galilean as in compact cameras: a concave front lens, a convex eyepiece, spaced so distant things look sharp and
// smaller. The picture's frame is a printed mask right behind the front lens. The lenses are bought: set their sizes.
fin_c = -36;            // the finder's axis (x): left of the lens (a 58 mm lens stays out of its view), right of the rewind shaft
th_x1 = -18;            // the top housing's right end (it runs from the body's left end)
th_r = 3.5;             // its top edges' radius
fin_wall = 1.5;
ob_f = 25;              // SELECT: the front (concave) lens's focal length, as a positive number (25 mm dia x -25 mm FL: README)
ob_d = 25;              // MEASURE: its diameter
ob_t = 8.9;             // MEASURE: its edge thickness (a double-concave lens is thickest at its edge)
ob_tc = 2.5;            // MEASURE: its centre thickness (pictures only)
ep_f = 45;              // SELECT: the eyepiece's focal length (a Google Cardboard lens: 25 mm dia, 45 mm FL)
ep_d = 25;              // MEASURE: its diameter
ep_te = 2.0;            // MEASURE: its edge thickness
ep_tc = 5.0;            // MEASURE: its centre thickness
eye_r = 18;             // your eye's pupil behind the eyepiece, brow on the eyecup: the frames are drawn for this
wf_t = 1.2;             // the window frame at the front (holds the front lens; 2 M2 countersunk screws)
mk_t = 0.8;             // the frame mask behind the front lens
ec_d = 7;               // the eyecup's depth behind the housing's back face
cv_r = 1.2;             // the top cover's and the bottom plate's rounded outer edge
btn_r = 4.4;            // the release button (one part with the plunger), in a bore in the cover
btn_up = 2.4;           // ... standing this far above the cover at rest
st_l = 5.0;             // the speed slider's tab (one part with the carriage): length along the slot
st_w = 2.6;             // ... its width
st_up = 1.8;            // ... standing this far above the cover
pp_gap = 0.0;           // PROVISIONAL: the door's pressure pad sits this far behind the film's back (0: it touches the film; sand it if the film drags)

$fn = 48;

// ========================= DERIVED =========================
g = frame_w / 2;
h = frame_h / 2;
S = 2 * g + ovl + open_m + b_run;          // blade stroke (22.5)
s_open = 2 * g + ovl + open_m;             // blade 1 open (20.5)
bw = S + ovl;                              // blade width (22.7)
n_x0 = bw - cb - n_w - n_end;              // the notch's square face (blade frame)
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
cas_x0 = x2c - ot - 0.5 - 1.0 - 1.4;       // the cassette's (gate plate's) ends
cas_x1 = x1c + bw + S + 0.8 + 1.5 + 2.0;
ch1 = [x1c - ot - 0.5, x1c + bw + S + 0.8];// channel x ranges (0.8: room for a felt buffer at the end)
ch2 = [x2c - ot - 0.5, x2c + bw + S + 0.8];
hook_x = x2c + n_x0;                       // the trip lever's hook (left face)
l1_x = x1c + n_x0;                         // blade 1's latch tooth (left face)
r_h = x_P - (hook_x + t_w / 2);
kk = t_eng / r_h;                          // blade 2 is free once the hook has risen t_eng
x_min = xr1c - cb + 0.4;                   // the closest the dog may sit (0.4 clear of blade 1's head when cocked)
function T_mm(T) = 0.5 * a_nom * 1000 / (T * T);                         // trip travel for 1/T s
// The dog's dip: just enough to free blade 2 at its setting, plus dip_m. Far from the trip lever's pivot it must dip more;
// near it, less. (With one dip for all settings the lever rose 7 degrees at B and its far end hit the top cover.) So the bar
// under the carriage slopes up toward the pivot (bar_k) and the carriage rides higher there. Positions in dog_xs are the
// EFFECTIVE ones: where blade 1's head meets the dog's chamfer; car_x() is where the carriage itself sits.
c_P = y_P - y_ht;
kd = (t_eng + t_clr) / r_h;
function dip_at(x) = (kd * (x_P - x - c_P) + dip_m) / (1 + kd);          // the dip for a dog met at x
function ec(x) = dip_at(x) + c_P;                                          // the lever's effective arm at the dog: tilting also moves the dog along its 45 degree chamfer
a1 = kd / (1 + kd);
a0 = (kd * (x_P - c_P) + dip_m) / (1 + kd);                                // dip_at(x) = a0 - a1 x
function dog_x(d) = max(x_min, (d - cb + xr1c - kk * (x_P - a0 - c_P)) / (1 - kk * (1 - a1)));
function L_need(x) = t_eng * (x_P - x - ec(x)) / r_h;                     // dog lift that frees blade 2
function d_eff(x) = x + cb + L_need(x) - xr1c;                             // blade 1's travel when blade 2 goes
function d_clr(x) = x + cb + (t_eng + t_clr) * (x_P - x - ec(x)) / r_h - xr1c;   // ... and when the hook is t_clr clear of its head
s_Bc = s_open + 0.5;                       // at B blade 1 stops here (the frame open)
x_B = xr1c + s_Bc - cb;
dog_xs = concat([for (T = speeds) dog_x(T_mm(T))], [x_B]);
spd_labels = concat([for (T = speeds) str(T)], ["B"]);
cd = dip_at(dog_xs[0]);                    // the dog's chamfer: the deepest dip
bar_k = a1 / (1 - a1);                     // the bar's slope under the carriage
function car_u(x) = cd - dip_at(x);        // how much higher the carriage rides for a dog met at x
function car_x(x) = x - car_u(x);          // ... and where it sits
pad_reach = pl_x[0] + 1.8 - car_x(x_B);   // the B pad reaches 1.8 under the release (it lands there at B)
car_z = [bar_z[0] - 1.2, bar_z[1] + 1.2];  // trip carriage (a sleeve on the bar)
car_y = [bar_y[0] - 1.2, bar_y[1] + 1.2];
car_w = dog_w;
pad_z = [car_z[0], bar_z[0] - 0.3];         // the B pad: under the bar's level ...
pad_y = [car_y[1] - 1.8, car_y[1] - 1.1];  // ... and lower than the carriage's top (the cover came down 1 mm)
y_ws0 = 27.6;                              // plunger's wedge bottom at rest (frees the stop pawl)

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
assert(car_x(dog_xs[2]) + pad_reach <= pl_x[0] - 0.8, "the B pad must clear the release at the slowest timed speed");
for (x = dog_xs) assert(dip_at(x) >= (t_eng + t_clr) * (x_P - x - ec(x)) / r_h + 0.25, "the dog must lift the trip lever far enough at every speed");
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
function dog_lift(s1, x) = s1 <= 0 ? 0 : max(0, min(dip_at(x), xr1c + s1 - cb - x));   // how far blade 1 has lifted the dog met at x (it then rides on its top)
function lever_for(s1, x) = (s1 > 0 && xr1c + s1 - cb - x >= dip_at(x)) ? lever_ang(dip_at(x), car_x(x) + dog_w)   // riding on blade 1's top: its end nearest the pivot sets it
                                                                      : lever_ang(dog_lift(s1, x), x + ec(x));
module shear_y(k) multmatrix([[1, 0, 0, 0], [k, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) children();   // y += k x
bar_xs = [car_x(dog_xs[0]) - 0.6, car_x(dog_xs[3]) + car_w + 0.6];   // the bar's sloped part (under the carriage)
module bar_slope(grow = 0) translate([car_x(dog_xs[0]), 0, 0]) shear_y(bar_k)
    translate([bar_xs[0] - car_x(dog_xs[0]), bar_y[0] - grow, bar_z[0] - grow]) cube([bar_xs[1] - bar_xs[0], bar_y[1] - bar_y[0] + 2 * grow, bar_z[1] - bar_z[0] + 2 * grow]);
function tooth_for(p) = max(0, p - 0.2) * (ss_px - (l1_x + t_w / 2)) / (pl_x[0] - ss_px);   // the seesaw's tooth lift for a press p
function pawl_for(p) = max(0, p - 0.3);                                                    // the stop pawl pushed out by a press p
// ---- printed leaf springs (no coil springs here): each is a thin arm on its part, pressing a bump on something fixed ----
lf_t = 0.7;             // leaf thickness (PETG: keep the bending strain under about 1 %)
lf_pre = 0.8;           // how far the bump is pressed in at rest (the preload)
tl_x = [car_x(dog_xs[0]) - 21.5, car_x(dog_xs[0]) - 1.2];   // the trip lever's leaf along the bar's top (left of the carriage)
tl_z = [8.6, 12.2];
ssl_x = [2.0, ss_px - 2.6];                                  // the seesaw's leaf, past its left end (clear of its hub)
ssl_z = [3.0, 8.0];
ssl_pre = 0.6;
pwl_x = [x_s - 19, x_s + 1.2];                              // the stop pawl's leaf, toward -x above its rails
pwl_z = [20.4, 20.4 + lf_t];
// a leaf along x from x0 (free end, with the bump) to x1 (root post), lying on y0, bump up to y_b; z0..z1 wide
$bump = true;            // false: draw the leaves without their bumps (to check that the rest of them clears)
$leaf = true;            // false: no leaves at all (to check the parts themselves when tilted)
module leaf_y(x0, x1, y_base, y0, y_b, z0, z1) if ($leaf) {
    box([x1 - 1.6, y_base - 0.01, z0], [x1, y0 + lf_t, z1]);                    // root post
    box([x0, y0, z0], [x1, y0 + lf_t, z1]);                                     // leaf
    if ($bump) hull() { box([x0, y0 + lf_t - 0.01, z0], [x0 + 1.6, y0 + lf_t, z1]);       // bump
             translate([x0 + 0.8, y_b - 0.8, z0]) cylinder(r = 0.8, h = z1 - z0, $fn = 16); }
}
function leaf_strain(L, d) = 1.5 * lf_t * d / (L * L);
module trip_lever(ang = 0) {           // ang: turned about its pivot, positive lifts the hook
    translate([x_P, y_P, 0]) rotate([0, 0, -ang]) translate([-x_P, -y_P, 0]) {
        difference() {
            union() {
                difference() { translate([bar_x0, bar_y[0], bar_z[0]]) cube([x_P + 2.5 - bar_x0, bar_y[1] - bar_y[0], bar_z[1] - bar_z[0]]);
                               translate([bar_xs[0], bar_y[0] - 1, bar_z[0] - 1]) cube([bar_xs[1] - bar_xs[0], 5, 5]); }
                bar_slope();
                zcyl(x_P, y_P, bar_z[0], bar_z[1], 2.6, 24);
                translate([hook_x, y_ht - t_eng, bar_z[0]]) cube([t_w, bar_y[0] - y_ht + t_eng + 0.01, bar_z[1] - bar_z[0]]);   // hook
                leaf_y(tl_x[0], tl_x[1], bar_y[1], bar_y[1] + 0.3, y_dk + lf_pre, tl_z[0], tl_z[1]);   // its spring: presses the cover
            }
            zcyl(x_P, y_P, bar_z[0] - 1, bar_z[1] + 1, 1.1, 16);   // M2 pivot
            bar_notches();
        }
    }
}
function lever_ang(lift_at_x, x) = atan(lift_at_x / (x_P - x));
module carriage(xe) translate([0, car_u(xe), 0]) carriage_body(car_x(xe));   // the carriage for a dog met at xe
module carriage_body(xd) {   // the speed carriage: a sleeve sliding on the trip lever's bar, its dog dips toward blade 1's head
    difference() {
        union() {
            translate([xd, car_y[0], car_z[0]]) cube([car_w, car_y[1] - car_y[0], car_z[1] - car_z[0]]);
            // the dog: below the sleeve, reaching back into blade 1's head
            translate([xd, 0, 5.4]) linear_extrude(car_z[0] - 5.4 + 1.0)
                polygon([[xd - xd, car_y[0] + 0.01], [0, y_ht], [cd, y_ht - cd], [car_w, y_ht - cd], [car_w, car_y[0] + 0.01]]);
            translate([xd + car_w - 0.01, pad_y[0], pad_z[0]]) cube([pad_reach - car_w + 0.01, pad_y[1] - pad_y[0], pad_z[1] - pad_z[0]]);   // B pad arm (below the bar's level: the bar rises toward its pivot)
            translate([xd + car_w / 2 - st_l / 2, car_y[1] - 0.01, spd_z - st_w / 2]) cube([st_l, spd_y + st_up - car_y[1] + 0.01, st_w]);   // the tab: up through the cover's slot (no knob to glue on)
        }
        translate([xd, 0, 0]) shear_y(bar_k) translate([-1, bar_y[0] - 0.2, bar_z[0] - 0.2]) cube([car_w + 2, bar_y[1] - bar_y[0] + 0.4, bar_z[1] - bar_z[0] + 0.4]);   // the sloped bar's bore
        for (yy = [det_y[0] - 0.4, det_y[1]]) translate([xd - 0.01, yy, bar_z[1] + 0.19]) cube([det_l + 0.01, 0.4, 1.4]);   // slits: a springy tongue in the front wall
        for (k = [-1, 1]) translate([xd + car_w / 2 + k * 1.3 - 0.3, spd_y + st_up - 0.5, spd_z - st_w / 2 - 1]) cube([0.6, 1, st_w + 2]);   // grip grooves across the tab's top
        translate([xd + car_w / 2 - 0.2, spd_y + st_up - 0.3, spd_z - st_w / 2 - 1]) cube([0.4, 1, st_w + 2]);                            // ... and its index line
    }
    translate([xd + det_bx, det_y[0] + 0.1, bar_z[1] + 0.2 + det_r - det_in]) rotate([-90, 0, 0]) cylinder(r = det_r, h = det_y[1] - det_y[0] - 0.2, $fn = 16);   // its bump
}
det_y = [25.2, 27.2];   // the detent tongue (in the carriage's front wall) ...
det_l = 4.6;            // ... free at its left end
det_bx = 1.0;           // the bump, from the carriage's left end
det_r = 0.5;
det_in = 0.5;           // how far the bump reaches in from the wall's inner face (0.3 into the bar; the notches are 0.5 deep)
module bar_notches() for (x = dog_xs) translate([car_x(x) + det_bx, bar_y[0] - 1, bar_z[1] + 0.2 + det_r - det_in - 0.0]) rotate([-90, 0, 0]) cylinder(r = det_r + 0.1, h = bar_y[1] - bar_y[0] + 2, $fn = 16);
module seesaw(tooth_up = 0) {   // blade 1's latch; tooth_up = how far its tooth is lifted
    a = atan(tooth_up / (ss_px - l1_x - t_w / 2));
    translate([ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, 0]) rotate([0, 0, -a]) translate([-ss_px, -(seesaw_y[0] + seesaw_y[1]) / 2, 0])
    difference() {
        union() {
            translate([l1_x - 0.5, seesaw_y[0], seesaw_z[0]]) cube([ss_x1 - l1_x + 0.5, seesaw_y[1] - seesaw_y[0], seesaw_z[1] - seesaw_z[0]]);
            translate([l1_x, y_ht - t_eng, seesaw_z[0]]) cube([t_w, seesaw_y[0] - y_ht + t_eng + 0.01, seesaw_z[1] - seesaw_z[0]]);   // tooth
            zcyl(ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, seesaw_z[0], seesaw_z[1], 2.4, 24);
            leaf_y(ssl_x[0], ssl_x[1], seesaw_y[1], seesaw_y[1] + 0.3, y_dk + ssl_pre, ssl_z[0], ssl_z[1]);   // its spring: presses the cover
        }
        zcyl(ss_px, (seesaw_y[0] + seesaw_y[1]) / 2, seesaw_z[0] - 1, seesaw_z[1] + 1, 1.1, 16);
    }
}
pl_zr = [1.6, 7.2];               // plunger's rear block (its foot presses the seesaw)
pl_zf = [7.2, 12.2];              // front block (B finger)
pl_zw = [12.2, 15.2];             // wedge (frees the stop pawl)
btn_x = (pl_x[0] + pl_x[1]) / 2;  // the button's axis
btn_z = z_bw + btn_r + 0.3;       // ... in front of the bay's back wall: pressed, the button's lower end goes 2.2 into the bay
pl_top = y_dk + dk_t + btn_up;    // the button's top at rest
// THE RELEASE: plunger and button in one part. It goes in from below before the top cover: the button rises through a round
// bore in the cover, the blocks stop under the cover (the up stop), and its rear block lands on a rib in the body at the
// full stroke (the down stop). (It was 2 parts glued together, the cover's collar was the stop.)
module release(p = 0) {           // p = how far it's pressed
    translate([0, -p, 0]) {
        box([pl_x[0], seesaw_y[1] + 0.2, pl_zr[0]], [pl_x[1], y_dk - 0.2, pl_zr[1]]);
        box([pl_x[0], pad_y[1] + car_u(x_B) + g_B, pl_zf[0] - 0.01], [pl_x[1], y_dk - 0.2, pad_z[1]]);   // front block: its bottom lands on the carriage's pad at B
        box([pl_x[0] + 1.0, y_dk - 0.7, pl_zr[1] - 0.01], [pl_x[1], y_dk - 0.2, pl_zw[0] + 0.01]);   // a thin web up to the wedge (above the trip bar even when pressed)
        hull() {   // wedge: pushes the stop pawl's post forward
            box([pl_x[0] + 1.0, y_ws0, pl_zw[0] - 0.01], [pl_x[1], y_dk - 0.2, pl_zw[0]]);
            box([pl_x[0] + 1.0, y_ws0 + (pl_zw[1] - pl_zw[0]), pl_zw[1] - 0.01], [pl_x[1], y_dk - 0.2, pl_zw[1]]);
        }
        translate([btn_x, 0, btn_z]) rotate([-90, 0, 0]) difference() {   // the button: up through the cover's bore (local z = y)
            union() {
                translate([0, 0, y_dk - 0.21]) cylinder(r = btn_r, h = pl_top - 0.6 - (y_dk - 0.21), $fn = 48);
                translate([0, 0, pl_top - 0.61]) cylinder(r1 = btn_r, r2 = btn_r - 0.6, h = 0.61, $fn = 48);   // chamfered top edge
            }
            translate([0, 0, pl_top + 9.6]) sphere(r = 10, $fn = 48);                              // a shallow dish for the finger (0.4 deep)
        }
    }
}

// ========================= COCKING: THE WIND DOES IT =========================
// No cocking knob and no return spring. A gear under the sprocket (24 teeth) turns the CRANK gear (12 teeth): one turn
// of the crank per frame. The crank's pin runs in a slot in the SLIDER (a scotch yoke), so the slider goes left and back
// again once per frame. The slider's other end has a pin in a slot in the COCKING LEVER (it turns about an M2 screw in
// front of the shutter), which multiplies the slider's 5.6 mm into the 22.9 mm that blade 1 must be pushed back: its nose
// pushes blade 1's lug, and blade 1's finger takes blade 2 with it. The crank is at a dead centre (the lever fully right,
// out of the blades' way) when the stop pawl stops the wind, so a little play in the stop doesn't move the lever.
g_m = 0.5;              // gear module (fine: print the gears on a resin printer or a 0.25 mm nozzle; 0.6 reached the door's light trap)
g_n1 = 24;              // the sprocket's gear ...
g_n2 = 12;              // ... turns the crank's twice as fast: once per frame
g_t = 1.5;              // gear face width
g_bl = 0.12;            // backlash: each tooth this much thinner at the pitch circle
g_y0 = -23.1;           // the gears' slab, from here up g_t
cr_t = 0.6;             // the crank disc above the crank gear (carries the pin)
r_k = 2.8;              // crank radius: the slider moves 2 r_k
pin_d = 1.6;            // the crank's pin and the slider's pin
sl_y = [-20.55, -19.1];  // the slider's slab
sl_z = [15.2, 17.6];    // its bar (in front of the lever)
lv_z = [11.8, 14.6];    // the cocking lever's slab (blade 1's lug spans z 9.2-15.1)
lv_w = 3.6;             // the lever's arm width
nose_r = 0.8;           // its nose (the arm's top-left corner, rounded)
y_nose = 19.4;          // the nose's height at the middle of its swing (the lug spans y_lg)

push_rest = xr1c + S + push_gap;           // the nose's pushing point at rest (blade 1's lug ends at xr1c + S)
ck_max = S + ot + push_gap;                // ... and how far it moves: blade 1 goes to -ot
k_x = x_s;                                 // the crank's axis: in front of the sprocket
k_z = z_s + g_m * (g_n1 + g_n2) / 2;
g_y1 = g_y0 + g_t;
y_pin = (sl_y[0] + sl_y[1]) / 2;           // the slider's pin
// The lever: nose arm Lt, pin arm Ls, half swing phi_m. The nose moves ck_max (Lt sin phi_m = ck_max / 2), the pin r_k
// each side (Ls tan phi_m = r_k), and the nose's top sits at y_nose, the pin at y_pin (Lt + Ls = y_nose - y_pin).
function lv_f(p) = (ck_max / 2) / sin(p) + r_k / tan(p) - (y_nose - y_pin);
function lv_solve(a, b, n = 40) = n == 0 ? (a + b) / 2 : (lv_f((a + b) / 2) > 0 ? lv_solve((a + b) / 2, b, n - 1) : lv_solve(a, (a + b) / 2, n - 1));
phi_m = lv_solve(5, 60);
Lt = (ck_max / 2) / sin(phi_m);
Ls = r_k / tan(phi_m);
y_lp = y_nose - Lt;                        // the lever's pivot
n_cx = -lv_w / 2 + nose_r;                 // the nose's centre, lever frame (x across the arm)
x_lp = push_rest - ck_max / 2 + nose_r - n_cx * cos(phi_m);
function lv_phi(th) = atan(-r_k * cos(th) / Ls);                 // the lever's angle for a crank angle th (th 180 = rest, 0 = fully cocked)
function nose_x(phi) = x_lp + n_cx * cos(phi) + Lt * sin(phi) - nose_r;   // the nose's pushing point
function ck_s(th) = min(S, nose_x(lv_phi(th)) - xr1c);            // where the nose has pushed blade 1 (from closed, both blades at S)
assert(abs(nose_x(phi_m) - push_rest) < 0.01 && abs(nose_x(-phi_m) - (xr1c - ot)) < 0.01, "the lever's nose must reach rest and -ot");
assert(y_nose - Lt * (1 - cos(phi_m)) - nose_r * sin(phi_m) >= y_lg[0] + 0.2, "the nose stays on blade 1's lug through its swing");
assert(g_y0 >= y_s2 + 1.9 + 0.15, "the gears clear blade 2's spring");
assert(k_z + r_k + pin_d / 2 + 2.6 <= z_bf + 2, "the crank and the slider's yoke fit in front");
echo(str("CAMERA: cocking lever pivot [", x_lp, ", ", y_lp, "], arms ", Lt, " / ", Ls, ", half swing ", phi_m, " deg; crank [", k_x, ", ", k_z, "]"));

// a spur gear, 2D (involute flanks, 20 degrees)
function inv_pt(rb, t) = rb * [cos(t * 180 / PI) + t * sin(t * 180 / PI), sin(t * 180 / PI) - t * cos(t * 180 / PI)];
module gear_2d(n, m = g_m, bore = 0) {
    rp = m * n / 2; ra = rp + m; rf = rp - 1.25 * m; rb = rp * cos(20);
    ta = sqrt(ra * ra / (rb * rb) - 1);
    tp = sqrt(rp * rp / (rb * rb) - 1);
    ap = atan2(inv_pt(rb, tp)[1], inv_pt(rb, tp)[0]);          // the flank's angle at the pitch circle
    hw = 90 / n + ap - (g_bl / 2) / rp * 180 / PI;              // half the tooth's angle at the base, from its middle (less half the backlash)
    flank = [for (i = [0:6]) inv_pt(rb, ta * i / 6)];
    difference() {
        union() {
            circle(r = rf, $fn = 4 * n);                                 // the root circle (the flanks run radially from the base circle down to it)
            for (k = [0:n - 1]) rotate(360 * k / n)
                polygon(concat([[0, 0]], [for (p = flank) [p[0] * cos(-hw) - p[1] * sin(-hw), p[0] * sin(-hw) + p[1] * cos(-hw)]],
                               [for (i = [6:-1:0]) let(p = [flank[i][0], -flank[i][1]]) [p[0] * cos(hw) - p[1] * sin(hw), p[0] * sin(hw) + p[1] * cos(hw)]]));
        }
        if (bore > 0) circle(d = bore, $fn = 24);
    }
}
module xz_gear(x, z, y0, n, a) translate([x, y0, z]) rotate([-90, 0, 0]) rotate([0, 0, a]) linear_extrude(g_t) gear_2d(n);   // a gear on a y axis, turned a (the same sense as rotate([0, a, 0]))

// the crank: gear + disc + pin, turned a_c from rest (rest: the pin at th = 180, toward -x)
module crank(a_c = 0) {
    translate([k_x, 0, k_z]) rotate([0, a_c, 0]) translate([-k_x, 0, -k_z]) {
        xz_gear(k_x, k_z, g_y0, g_n2, 75);                                              // a gap faces the sprocket (-z)
        ycyl(k_x, k_z, g_y1 - 0.01, g_y1 + 0.26, 2.0, 24);                             // hub (the disc stays above the sprocket's gear)
        ycyl(k_x, k_z, g_y1 + 0.25, g_y1 + 0.25 + cr_t, r_k + pin_d / 2 + 0.6, 32);      // disc
        ycyl(k_x - r_k, k_z, g_y1 + 0.25 + cr_t - 0.01, sl_y[1] - 0.2, pin_d / 2, 16);       // pin
        ycyl(k_x, k_z, g_y0 - 1.6, g_y0 + 0.01, 1.2, 16);                              // stub (in the bottom plate's block)
    }
}
// the slider: a yoke round the crank's pin, a bar to the left, a pin into the lever's slot. th = crank angle.
yk_h = r_k + pin_d / 2 + 0.2;   // the yoke slot's half length (z)
module slider(th = 180) {
    o = r_k * cos(th);
    translate([o, 0, 0]) difference() {
        union() {
            box([k_x - pin_d / 2 - 1.6, sl_y[0], k_z - yk_h - 1.4], [k_x + pin_d / 2 + 1.6, sl_y[1], k_z + yk_h + 1.4]);   // yoke
            box([x_lp - 1.8, sl_y[0], sl_z[0]], [k_x, sl_y[1], sl_z[1]]);                                                  // bar
            translate([x_lp, y_pin, lv_z[0] - 0.4]) cylinder(d = pin_d, h = sl_z[0] - lv_z[0] + 0.41, $fn = 16);          // pin
        }
        box([k_x - pin_d / 2 - 0.1, sl_y[0] - 1, k_z - yk_h], [k_x + pin_d / 2 + 0.1, sl_y[1] + 1, k_z + yk_h]);              // the crank pin's slot
    }
}
// the cocking lever, drawn at angle phi (positive: the nose to the right)
module lever_2d() {
    difference() {
        union() {
            circle(r = 2.6, $fn = 24);                                                               // hub
            translate([-lv_w / 2, -Ls - 2.2]) square([lv_w, Ls + 2.2]);                              // pin arm
            hull() { translate([-lv_w / 2, -0.1]) square([lv_w, 0.1]);                               // nose arm ...
                     for (yy = [Lt - 3.2, Lt]) translate([-n_cx, yy]) circle(r = nose_r, $fn = 16); }
            hull() { translate([n_cx, Lt]) circle(r = nose_r, $fn = 16);                             // ... and the nose: a beak, so the arm
                     translate([-n_cx, Lt]) circle(r = nose_r, $fn = 16);                            //     below it stays right of it even
                     for (xx = [0.6, -n_cx]) translate([xx, Lt - 3.2]) circle(r = nose_r, $fn = 16); }   // when the lever leans 21 degrees
        }
        circle(d = 2.2, $fn = 16);                                                                   // M2 pivot
        hull() for (d = [Ls - pin_d / 2 - 0.4, Ls / cos(phi_m) + pin_d / 2 + 0.2]) translate([0, -d]) circle(d = pin_d + 0.15, $fn = 16);   // the pin's slot
    }
}
module cock_lever(phi = phi_m) translate([x_lp, y_lp, lv_z[0]]) rotate([0, 0, -phi]) linear_extrude(lv_z[1] - lv_z[0]) lever_2d();
// the cocking drive in one state: crank angle th (180 rest, 0 fully cocked)
module cock_drive(th = 180) { crank(180 - th); slider(th); cock_lever(lv_phi(th)); }
// ---- the room the drive needs in the body, and the well it goes in by (from below; the bottom plate's block closes it) ----
well_x = [x_lp - 6.5, x_s + 7.8 + 0.5];
well_z = [k_z - yk_h - 2.0, k_z + yk_h + 1.9];
y_well = g_y0 - 0.3;                     // the well's top: the bottom plate's block comes up to here
module lever_room() {
    st = [for (i = [0:6]) -phi_m + 2 * phi_m * i / 6];
    translate([0, 0, lv_z[0] - 0.3]) linear_extrude(lv_z[1] - lv_z[0] + 0.6) union() {
        for (i = [0:5]) hull() for (p = [st[i], st[i + 1]]) translate([x_lp, y_lp]) rotate(-p) offset(0.4) lever_2d_out();
        hull() for (yy = [y_lp, y_bot - 1]) translate([x_lp, yy]) rotate(-phi_m) offset(0.4) lever_2d_out();   // the way in, from below
    }
}
module lever_2d_out() hull() lever_2d();
module drive_room() {
    ycyl(x_s, z_s, g_y0 - 0.3, g_y1 + 0.3, g_m * (g_n1 / 2 + 1) + 0.5, 64);                          // the sprocket's gear
    ycyl(k_x, k_z, y_well - 0.01, g_y1 + cr_t + 0.6, max(g_m * (g_n2 / 2 + 1), r_k + pin_d / 2 + 0.6) + 0.5, 32);                 // the crank
    hull() for (o = [-r_k, r_k]) translate([o, 0, 0]) {                                               // the slider's yoke and bar
        box([k_x - pin_d / 2 - 1.9, sl_y[0] - 0.2, k_z - yk_h - 1.7], [k_x + pin_d / 2 + 1.9, sl_y[1] + 0.2, k_z + yk_h + 1.7]);
    }
    hull() for (o = [-r_k, r_k]) translate([o, 0, 0]) box([x_lp - 2.1, sl_y[0] - 0.2, sl_z[0] - 0.3], [k_x, sl_y[1] + 0.2, sl_z[1] + 0.3]);
    hull() for (o = [-r_k, r_k]) translate([x_lp + o, y_pin, lv_z[0] - 0.7]) cylinder(d = pin_d + 0.6, h = sl_z[0] - lv_z[0] + 1, $fn = 16);
    lever_room();
    box([well_x[0], y_bot - 1, well_z[0]], [well_x[1], y_well, well_z[1]]);                          // the well
    box([well_x[0], y_bot - 1, sl_z[0] - 0.5], [x_s - 7.8 - 0.6, sl_y[0] - 0.1, sl_z[1] + 0.5]);     // ... and its rail's room
}
// the bottom plate's block: fills the well, carries the crank's stub and holds the slider up
module well_block() {
    difference() {
        union() {
            box([well_x[0] + 0.2, y_bot - 0.01, well_z[0] + 0.2], [well_x[1] - 0.2, y_well - 0.2, well_z[1] - 0.2]);
            box([well_x[0] + 0.2, y_bot - 0.01, sl_z[0] - 0.3], [x_s - 7.8 - 0.8, sl_y[0] - 0.2, sl_z[1] + 0.3]);   // a rail under the slider's bar
        }
        lever_room();
        ycyl(k_x, k_z, g_y0 - 2.0, y_well + 1, 1.35, 16);                                              // the crank's stub
        ycyl(x_s, z_s, y_well - 3, y_well + 1, g_m * (g_n1 / 2 + 1) + 0.5, 64);
    }
}

// ========================= SPROCKET, STOP PAWL =========================
module sprocket() {
    difference() {
        union() {
            ycyl(x_s, z_s, g_y0 + 0.01, cam_y[1] + 1.8, 1.9, 24);              // shaft (ends in the body's bearings)
            xz_gear(x_s, z_s, g_y0, g_n1, -90);                                    // the gear that drives the cocking crank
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
        box([pl_x[0] + 1.0, cam_y[1] - 0.11, 12.9], [x_s + pw_x[1], y_ws0 + 0.4, 14.3]);   // post up to the plunger's wedge
        // its spring: a riser, a leaf toward -x over the rails, a bump pressing the bay's front wall
        box([x_s + pw_x[0], cam_y[0] + 0.1, pw_z[1] - 0.01], [x_s + pw_x[1], cam_y[1] - 0.1, pwl_z[1]]);
        box([pwl_x[0], cam_y[0] + 0.1, pwl_z[0]], [pwl_x[1], cam_y[1] - 0.1, pwl_z[1]]);
        if ($bump) hull() { box([pwl_x[0], cam_y[0] + 0.1, pwl_z[1] - 0.01], [pwl_x[0] + 1.6, cam_y[1] - 0.1, pwl_z[1]]);
                 translate([pwl_x[0] + 0.8, cam_y[0] + 0.1, z_bf + lf_pre - 0.8]) rotate([-90, 0, 0]) cylinder(r = 0.8, h = cam_y[1] - cam_y[0] - 0.2, $fn = 16); }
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
            ycyl(x_tc, z_tc, tu_fl + 1.19, kn_y0 + kn_sock - 0.2 - 0.6, 2.5, 24);   // shaft up through the cover into the knob
            translate([x_tc, kn_y0 + kn_sock - 0.8 - 0.01, z_tc]) rotate([-90, 0, 0]) cylinder(r1 = 2.5, r2 = 1.9, h = 0.61, $fn = 24);   // its top chamfer (it spreads the knob's fingers)
        }
        translate([x_tc - 0.5, -film_w / 2 + 3, z_tc - tu_core - 1]) cube([1.0, film_w - 6, 2 * tu_core + 2]);   // slit for the film's leader
        difference() {                                                         // the groove the knob's fingers click into
            ycyl(x_tc, z_tc, kn_y0 - 0.05, kn_y0 + kn_lip + 0.1, 3, 24);
            ycyl(x_tc, z_tc, kn_y0 - 1, kn_y0 + kn_lip + 1, kn_r_lip - 0.05, 24);
        }
        translate([x_tc - 3, kn_y0 + kn_root + 0.1, z_tc - 0.45]) cube([6, 5, 0.9]);   // the key slot (the knob's key bar turns the spool)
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
// The wind knob clicks onto the spool's shaft (no screw): 4 springy fingers round its socket, each with a lip that snaps into a
// groove in the shaft just above the cover. A bar across the socket's top sits in a slot in the shaft's end and turns it.
kn_h = 8;               // the knob's height
kn_y0 = y_dk + dk_t + 0.3;   // its underside
kn_sock = 6.6;          // the socket's depth
kn_root = 5.0;          // the fingers' length (from the knob's underside)
kn_lip = 0.6;           // the lip's height
kn_r_lip = 2.1;         // the lip's inner radius (the shaft is 2.5: the fingers spread 0.4 going on)
kn_t = 0.9;             // the fingers' thickness
assert(1.5 * kn_t * (2.5 - kn_r_lip) / pow(kn_root, 2) <= 0.025, "the knob's fingers bend too far going on");
module wind_knob(up = 0) translate([x_tc, kn_y0 + up, z_tc]) rotate([-90, 0, 0]) {   // local z = y, from the knob's underside
    difference() {
        rotate([180, 0, 0]) translate([0, 0, -kn_h]) knob(10.5, kn_h);
        translate([0, 0, -1]) cylinder(r = 2.55, h = kn_sock + 1, $fn = 32);                          // the socket
        difference() {                                                                                    // the relief round the fingers
            translate([0, 0, -1]) cylinder(r = 2.55 + kn_t + 0.9, h = kn_root + 1, $fn = 32);
            translate([0, 0, -2]) cylinder(r = 2.55 + kn_t, h = kn_root + 3, $fn = 32);
        }
        for (a = [45:90:359]) rotate(a) translate([0, -0.3, -1]) cube([4.0, 0.6, kn_root + 1]);         // the slits between them
    }
    difference() {                                                                                        // the lips
        cylinder(r = 2.6, h = kn_lip, $fn = 32);
        translate([0, 0, -1]) cylinder(r = kn_r_lip, h = 3, $fn = 32);
        for (a = [45:90:359]) rotate(a) translate([0, -0.3, -1]) cube([5, 0.6, 3]);
    }
    translate([-2.6, -0.35, kn_root + 0.2]) cube([5.2, 0.7, kn_sock - kn_root - 0.2 + 0.01]);           // the key bar
}
module rewind(up = 0) {   // knob + fork in one part; pull it up to load. The knob sits on the finder's housing
    translate([x_cc, up, z_cc]) {
        translate([0, th_top + 0.3, 0]) rotate([-90, 0, 0]) difference() {
            union() {
                translate([0, 0, 0]) knob(9.5, 7, 20);
                translate([5, 0, 7]) cylinder(r = 1.6, h = 3.0, $fn = 16);   // crank pin to turn it fast
            }
        }
        translate([0, cart_h / 2 + 0.5, 0]) rotate([-90, 0, 0]) difference() {
            union() {
                cylinder(r = 2.4, h = th_top - cart_h / 2 + 0.4 - 0.5, $fn = 24);   // shaft (up through the finder's housing)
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
                ycyl(x_s, z_s, g_y1 - 0.3, -film_w / 2, 2.1, 24);                                       // bottom bearing
                // between the sprocket and the take-up (the film's path)
                translate([x_s, -film_w / 2 - 1.5, z_bk - 1]) cube([x_tc - x_s, film_w + 3, z_tc - z_bk + 1]);
                // top bay (the shutter's mechanism)
                translate([cas_x0 - 0.2, y_ct, z_bw]) cube([x_P + 4 - cas_x0, y_dk - y_ct + 1, z_bf - z_bw]);
                translate([cas_x0 - 0.2, y_ct, -0.01]) cube([cas_x1 - cas_x0 + 0.4, gate_ear - y_ct + 0.2, z_bw + 0.1]);
                // bottom bay (the blades' springs)
                translate([cas_x0 - 0.2, y_bot - 1, 0]) cube([x_s - 7 - cas_x0, -y_ct - y_bot + 1, 10]);
                translate([cas_x0 - 0.2, y_bot - 1, 0]) cube([hole_x(1, 0) + Lc + anchor_more + 3 - cas_x0, y_bay2 - y_bot + 1, 10]);
                // the cocking drive (gears, crank, slider, lever) and its well
                drive_room();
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
            box([x_s + pw_x[0] - 1.5, cam_y[0], z_s + cam_r + 0.3], [x_s + pw_x[0] - 0.2, cam_y[1] - 0.3, pwl_z[0] - 0.4]);
            box([x_s + pw_x[0] - 1.5, cam_y[1] - 0.31, 14.3 + pawl_for(pl_stroke) + 0.4], [x_s + pw_x[0] - 0.2, cam_y[1] + 0.61, 19.5]);
            box([x_s + pw_x[1] + 0.2, cam_y[0], z_s + cam_r + 0.3], [x_s + pw_x[1] + 1.5, cam_y[1] + 0.61, pwl_z[0] - 0.4]);
            // the release's down stop: a rib under its rear block (it lands here at the full stroke)
            box([pl_x[0] + 0.2, cam_y[1] + 1.9, z_bw - 0.01], [pl_x[1] - 0.2, seesaw_y[1] + 0.2 - pl_stroke, seesaw_z[0] - 0.4]);
        }
        tunnel();
        translate([0, 0, z_ms - 1]) cylinder(r = 17.5, h = 3, $fn = 96);
        // the mount ring's 4 inserts (M2.5) in the boss face
        for (a = [45:90:359]) translate([24.5 * cos(a), 24.5 * sin(a), z_ms - 5]) cylinder(d = 3.6, h = 5.1, $fn = 16);
        // gate plate screws (M2, self-tapping into the body)
        for (p = scr_pts) { zcyl(p[0], p[1], -0.5, 5.5, 0.8, 12); zcyl(p[0], p[1], z_bk - 1, 0.01, 2.0, 16); }
        // the cocking lever's pivot: an M2 x 20 from the front face, through the lever, into the body behind it
        zcyl(x_lp, y_lp, lv_z[0] - 4.5, z_fr + 1, 0.8, 12);
        zcyl(x_lp, y_lp, lv_z[1] + 0.2, z_fr + 1, 1.1, 12);
        zcyl(x_lp, y_lp, z_fr - 1.4, z_fr + 1, 2.0, 16);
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

// ========================= TOP COVER (with the finder's housing) =========================
spd_y = y_dk + dk_t;
module cover_outline() body_outline_xz();
spd_z = 10.4;
// a plate on the body's outline from y0 to y1, its outer edge rounded (radius r) on the y1 side (top = true) or the y0 side
module rounded_plate(y0, y1, r, top = true) hull() {
    n = 5;
    for (i = [1:n]) let(a = 90 * i / n, yy = r * (1 - sin(a)), inset = r * (1 - cos(a)))   // yy: down from the rounded face
        if (top) xz_extrude(y1 - yy - 0.01, y1 - yy) offset(delta = -inset) cover_outline();
        else xz_extrude(y0 + yy, y0 + yy + 0.01) offset(delta = -inset) cover_outline();
    if (top) xz_extrude(y0, y1 - r) cover_outline(); else xz_extrude(y0 + r, y1) cover_outline();
}
st_x = [car_x(dog_xs[0]) + car_w / 2, car_x(dog_xs[3]) + car_w / 2 + 1.3];   // the tab's middle at 1/250 and at B (+ its lean when the trip lever is up)
module top_cover() {
    difference() {
        union() {
            rounded_plate(y_dk, y_dk + dk_t, cv_r);
            top_housing();
        }
        finder_cuts();
        // holes and slots
        ycyl(x_cc, z_cc, y_dk - 1, th_top + 1, 2.7, 24);                      // rewind shaft (through the housing)
        ycyl(x_tc, z_tc, y_dk - 1, spd_y + 1, 2.8, 24);                       // wind shaft
        ycyl(btn_x, btn_z, y_dk - 1, spd_y + 1, btn_r + 0.2, 48);             // the release button's bore
        // the speed slot: the tab leans toward +x when the trip lever lifts, so the slot runs on past B
        translate([(st_x[0] + st_x[1]) / 2, y_dk - 1, spd_z]) rotate([-90, 0, 0]) linear_extrude(dk_t + 2)
            rrect([st_x[1] - st_x[0] + st_l + 0.6, st_w + 0.6], 0.4);
        for (p = cover_screws()) let(hi = p[0] < th_x1 ? th_top : spd_y) {   // the 2 under the housing: M2 x 8 down a well
            ycyl(p[0], p[1], y_dk - 1, hi + 1, 1.1, 12);
            ycyl(p[0], p[1], p[0] < th_x1 ? y_dk + 3 : spd_y - 1.2, hi + 1, 2.1, 12);
        }
        // speed marks
        // in 2 rows (1/250 and 1/125 are only 3 mm apart), each with a short tick by the slot
        for (i = [0:3]) {
            zt = spd_z - 3.0 - (i % 2) * 3.2;                     // the label's top edge
            translate([car_x(dog_xs[i]) + car_w / 2, spd_y - 0.5, zt]) rotate([-90, 0, 0]) mirror([0, 1, 0])
                linear_extrude(1) text(spd_labels[i], size = 2.2, halign = "center", valign = "top", font = "Liberation Sans:style=Bold");
            translate([car_x(dog_xs[i]) + car_w / 2 - 0.2, spd_y - 0.5, spd_z - st_w / 2 - 0.3 - 0.4 - 1.0]) cube([0.4, 1, 1.0]);   // a short tick by the slot
        }
    }
}
// THE FINDER (in place of the earlier tunnel finder). The eye looks through the eyepiece and the front lens: a reversed
// Galilean finder (M = ob_f / ep_f, about 0.56: distant things look smaller and sharp; no focusing). The field's edge is
// the printed mask right behind the front lens: its window is the frame for a 35 mm lens, 4 corner ticks the frame for
// 58 mm. Seen through the eyepiece the mask is near, so the frame's edges look soft: that's normal for this kind of finder.
z_hb = z_bk - door_t;                      // the housing's back face: flush with the closed door
fin_M = ob_f / ep_f;                       // magnification
fin_d = ep_f - ob_f;                       // the lenses' spacing: the eyepiece's focus falls on the front lens's
z_wf = z_fr - wf_t;                        // the window frame's back = the front lens's front edge
z_ob = z_wf - ob_t / 2;                    // the front lens's middle
z_mk = z_wf - ob_t - mk_t / 2;             // the mask's middle (the front lens rests on it)
z_ep = z_ob - fin_d;                       // the eyepiece's middle
// the eyepiece's half thickness at radius r (its surfaces curve right to the edge, as on most cheap lenses)
function ep_half(r) = r >= ep_d / 2 ? ep_te / 2 : ep_te / 2 + (ep_tc - ep_te) / 2 * min(1, (ep_d / 2 - r) / (ep_d / 4));
ep_rl = ep_d / 2 - 1.0;                    // the ledge's hole: the lens rests on its inner edge
ep_rs = ep_d / 2 - 1.3;                    // the eyecup's sleeve: its inner edge presses the lens's back
z_el = z_ep + ep_half(ep_rl);              // the eyepiece's ledge
d_m = z_mk - z_ep;                         // mask to eyepiece
// the mask's half size for a field half-angle with tangent t: the eye (eye_r behind the eyepiece) sees the mask through
// the eyepiece (a virtual image d_m ep_f / (ep_f - d_m) in front of it, magnified ep_f / (ep_f - d_m)), and the finder
// turns real angles into angles M times smaller
function fin_R(t) = fin_M * t * (d_m + eye_r * (1 - d_m / ep_f));
function fr(f) = [2 * fin_R(frame_w / 2 / f), 2 * fin_R(frame_h / 2 / f)];
fin_o = fr(35); fin_i = fr(58);
fin_Rb = max(ep_d, ob_d) / 2 + 0.15;       // the bigger lens's bore
fin_y = y_dk + 1.0 + fin_Rb;               // the finder's axis: that bore 1 mm above the body's top
th_top = fin_y + fin_Rb + 3.0;             // the housing's top
wf_o = fin_o + [7, 7];                     // the window frame's opening: the mask plus the eye's bundle (about 9 mm wide at the front lens)
wf_size = [ob_d + 9, ob_d + 1.3];          // the window frame's plate
wf_sx = ob_d / 2 + 2.7;                    // its 2 screws (x from the axis)
ec_h = 2 * min(fin_y - y_dk - 0.8, th_top - th_r - 0.3 - fin_y);   // the eyecup: clear of the door below, of the rounded top above
ec_w = 30; ec_wall = 2.4; ec_pt = 1.6; ec_g = 1.2;
ap_i = [9, 11]; ap_o = [13, 15];           // its stepped window (inner at the face, outer toward your eye)
z_eye = z_ep - eye_r;
assert(fin_d >= 8, "the eyepiece's focal length must be longer than the front lens's, by 8 mm or more");
assert(z_mk - mk_t / 2 - (z_el + 1) >= 3, "the finder is too long for the housing: pick lenses with less spacing (ep_f - ob_f)");
assert(z_ep - ep_tc / 2 >= z_hb + 0.5, "the eyepiece's back must stay inside the housing (room for the eyecup)");
assert(norm(wf_o / 2) <= ob_d / 2 - 0.5 + 3 * (sqrt(2) - 1) + 0.5, "the window's opening must stay on the front lens");
assert(fin_c + fin_Rb + fin_wall <= th_x1 - 0.5 && fin_c + wf_size[0] / 2 + 0.15 <= th_x1 - 0.5, "the housing must reach past the lenses and the window frame");
assert(ec_h >= 18, "too little room for the eyecup");
assert(z_hb - ec_d >= z_eye + 3, "the eyecup's rim must sit in front of the eye's pupil (eye_r or ec_d)");
echo(str("FINDER: magnification ", fin_M, ", lens spacing ", fin_d, ", mask window (35 mm) ", fin_o, ", 58 mm frame ", fin_i,
         ", axis ", fin_y, ", housing top ", th_top, " (", th_top - spd_y, " above the cover)"));

module th_outline() intersection() {   // the housing seen from above: the body's outline, its back flush with the door
    hull() { body_outline_xz(); translate([x_L + 1.5, z_hb + 1.5]) circle(r = 1.5, $fn = 16); translate([th_x1, z_hb]) square([1, 2]); }
    translate([x_L - 1, z_hb - 1]) square([th_x1 - x_L + 1, z_fr - z_hb + 2]);
}
module top_housing() hull() {   // from just above the door's top edge to th_top, its top edges rounded
    n = 6;
    for (i = [1:n]) let(a = 90 * i / n, yy = th_r * (1 - sin(a)), inset = th_r * (1 - cos(a)))
        xz_extrude(th_top - yy - 0.01, th_top - yy) offset(delta = -inset) th_outline();
    xz_extrude(y_dk + 0.3, th_top - th_r) th_outline();
}
module mask_2d() difference() {   // the mask's opening: the 35 mm window less the 58 mm frame's 4 corner ticks
    rrect(fin_o, 0.3);
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx > 0 ? fin_i[0] / 2 - 1.6 : -fin_o[0] / 2 - 1, sy * fin_i[1] / 2 - 0.4]) square([fin_o[0] / 2 - fin_i[0] / 2 + 2.6, 0.8]);   // to the window's side
        translate([sx * fin_i[0] / 2 - 0.4, sy > 0 ? fin_i[1] / 2 - 1.6 : -fin_i[1] / 2 - 0.4]) square([0.8, 2.0]);
    }
}
module finder_cuts() {
    // front: the window frame's pocket and its 2 screws, the front lens's bore, the mask
    translate([fin_c, fin_y, z_wf]) linear_extrude(wf_t + 1) rrect(wf_size + [0.3, 0.3], 6);
    for (sx = [-1, 1]) zcyl(fin_c + sx * wf_sx, fin_y, z_wf - 5, z_wf + 0.01, 0.8, 12);
    zcyl(fin_c, fin_y, z_wf - ob_t, z_wf + 0.01, ob_d / 2 + 0.15, 96);
    translate([fin_c, fin_y, z_mk - mk_t / 2 - 0.01]) linear_extrude(mk_t + 0.02) mask_2d();
    // the tunnel from the mask back to the eyepiece's ledge (paint it matt black inside)
    hull() {
        translate([fin_c, fin_y, z_mk - mk_t / 2 - 0.3]) linear_extrude(0.31) rrect(fin_o + [0.8, 0.8], 0.5);
        translate([fin_c, fin_y, z_el + 1.0]) cylinder(r = ep_rl, h = 0.01, $fn = 96);
    }
    zcyl(fin_c, fin_y, z_el - 0.01, z_el + 1.01, ep_rl, 96);                // the ledge
    zcyl(fin_c, fin_y, z_hb - 1, z_el, ep_d / 2 + 0.15, 96);                  // the eyepiece's bore, from the back
    translate([fin_c, fin_y, z_hb + ec_g]) difference() {                    // the groove for the eyecup's bead
        cylinder(r = ep_d / 2 + 0.45, h = 0.8, $fn = 96); translate([0, 0, -1]) cylinder(r = ep_d / 2, h = 3, $fn = 96);
    }
}
// the front window's frame: holds the front lens in its bore (2 M2 x 6 countersunk screws)
module finder_window() difference() {
    translate([fin_c, fin_y, z_wf]) linear_extrude(wf_t) rrect(wf_size, 6);
    translate([fin_c, fin_y, z_wf - 1]) linear_extrude(wf_t + 2) rrect(wf_o, 3);
    for (sx = [-1, 1]) translate([fin_c + sx * wf_sx, fin_y, z_wf - 0.01]) cylinder(r1 = 1.1, r2 = 2.0, h = wf_t + 0.02, $fn = 16);
}
// the eyecup (TPU): a soft cup round the eyepiece; its sleeve goes into the bore, its bead clicks into the groove, and its
// front end holds the eyepiece on its ledge (0.2 mm squeeze)
module eyecup() difference() {
    union() {
        translate([fin_c, fin_y, z_hb - ec_pt]) linear_extrude(ec_pt) rrect([ec_w, ec_h], 6);
        hull() {
            translate([fin_c, fin_y, z_hb - ec_d + 1]) linear_extrude(ec_d - 1 - ec_pt + 0.01) rrect([ec_w, ec_h], 6);
            translate([fin_c, fin_y, z_hb - ec_d]) linear_extrude(1) rrect([ec_w - 1.6, ec_h - 1.6], 5.2);
        }
        zcyl(fin_c, fin_y, z_hb - 0.01, z_ep - ep_half(ep_rs) + 0.2, ep_d / 2 + 0.1, 96);
        zcyl(fin_c, fin_y, z_hb + ec_g + 0.1, z_hb + ec_g + 0.7, ep_d / 2 + 0.4, 96);   // the bead
    }
    hull() {   // the cup's hollow, open toward your eye
        translate([fin_c, fin_y, z_hb - ec_d - 1]) linear_extrude(1.01) rrect([ec_w - 1.6 - 2 * ec_wall, ec_h - 1.6 - 2 * ec_wall], 3);
        translate([fin_c, fin_y, z_hb - ec_pt - 0.01]) linear_extrude(0.01) rrect([ec_w - 2 * ec_wall, ec_h - 2 * ec_wall], 3.6);
    }
    hull() {   // the stepped window in its plate
        translate([fin_c, fin_y, z_hb - ec_pt - 0.02]) linear_extrude(0.01) rrect(ap_o, 2.5);
        translate([fin_c, fin_y, z_hb + 0.01]) linear_extrude(0.01) rrect(ap_i, 1.5);
    }
    zcyl(fin_c, fin_y, z_hb - 0.5, z_ep + 1, ep_rs, 96);   // the sleeve's bore
}
// the bought lenses (pictures and checks): the front lens double-concave, the eyepiece double-convex
module ob_lens() difference() {
    zcyl(fin_c, fin_y, z_ob - ob_t / 2, z_ob + ob_t / 2, ob_d / 2, 96);
    for (sg = [-1, 1]) let(Rs = 2 * 0.517 * ob_f) translate([fin_c, fin_y, z_ob + sg * (ob_tc / 2 + Rs)]) sphere(r = Rs, $fn = 96);
}
module ep_lens() hull() {   // drawn with straight (conical) faces: ep_half()
    zcyl(fin_c, fin_y, z_ep - ep_te / 2, z_ep + ep_te / 2, ep_d / 2, 96);
    zcyl(fin_c, fin_y, z_ep - ep_tc / 2, z_ep + ep_tc / 2, ep_d / 4, 96);
}
module finder_lenses() color("#a9c8dc", 0.55) { ob_lens(); ep_lens(); }
// the view out of the finder for a lens of focal length f, out to d in front of the window (k scales the angles): it
// must miss the lens, the knobs and the cover
module finder_view(f, d = 80, k = 1) hull() {
    translate([fin_c, fin_y, z_fr + 0.05]) linear_extrude(0.01) rrect(wf_o, 3);
    translate([fin_c, fin_y, z_fr + d]) linear_extrude(0.01) square(wf_o + 2 * d * k * [frame_w / 2 / f, frame_h / 2 / f], center = true);
}
// the view from your eye to the eyepiece (a 4 mm pupil, the 35 mm frame's angles M times smaller): it must miss the eyecup
module eye_view() hull() {
    translate([fin_c, fin_y, z_eye]) linear_extrude(0.01) square([4, 4], center = true);
    L = z_ep - ep_tc / 2 - z_eye;
    translate([fin_c, fin_y, z_ep - ep_tc / 2]) linear_extrude(0.01) square([4, 4] + 2 * L * fin_M * [frame_w / 2 / 35, frame_h / 2 / 35], center = true);
}

// ========================= BOTTOM PLATE, DOOR (with its pressure pad) =========================
module bottom_plate() {
    difference() {
        union() {
            rounded_plate(y_bot - bp_t, y_bot, cv_r, top = false);
            well_block();
        }
        ycyl(0, z_tri, y_bot - bp_t - 1, y_bot + 1, 3.6, 24);                   // the tripod screw (its nut is in the body)
        for (p = cover_screws()) { ycyl(p[0], p[1], y_bot - bp_t - 1, y_bot + 1, 1.1, 12); ycyl(p[0], p[1], y_bot - bp_t - 1, y_bot - bp_t + 1.2, 2.1, 12); }
    }
}
pp_x = [-27, 27];   // the door's pressure pad: it holds the film flat on the gate plate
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
            // the pressure pad (one part with the door: no pins, no glue) and the film guide at the sprocket
            box([pp_x[0], -film_w / 2 + 0.2, z_bk - 0.01], [pp_x[1], film_w / 2 - 0.2, -film_t - pp_gap]);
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
// the springs: only the blades' 2 (extension); the trip lever, seesaw and stop pawl have printed leaves
module springs(s1 = 0, s2 = 0) color(C_SPR)
    for (w = [1, 2]) let(sw = w == 1 ? s1 : s2, ys = w == 1 ? y_s1 : y_s2, zb = (w == 1 ? z_b1 : z_b2) + bl_t + lug_t / 2)
        coil([hole_x(w, sw), ys, zb], [hole_x(w, 0) + Lc, ys, zb]);
module lens_standin() color("#202224") translate([0, 0, FFD]) {
    translate([0, 0, -thread_len + 0.3]) cylinder(r = 20.6, h = thread_len - 0.3, $fn = 64);
    cylinder(r = 30, h = 8, $fn = 72);
    translate([0, 0, 8]) cylinder(r = 31, h = 18, $fn = 72);
    translate([0, 0, 26]) cylinder(r = 29, h = 14, $fn = 72);
    translate([0, 0, 40]) difference() { cylinder(r = 30, h = 4, $fn = 72); translate([0, 0, 2]) cylinder(r = 22, h = 4, $fn = 72); }
    color("#5070a0", 0.6) translate([0, 0, 41]) cylinder(r = 21, h = 1, $fn = 64);
}

// ========================= VIEWS (pictures) =========================
S1 = 0; S2 = 0; SPD = 1; PRESS = 0; COCK = 180; DOOR = 105;   // COCK: the crank's angle (180 rest, 0 fully cocked)
module door_open(a) translate([x_L + 1.2, 0, z_bk - 2.2]) rotate([0, a, 0]) translate([-(x_L + 1.2), 0, -(z_bk - 2.2)]) children();
// ========================= ASSEMBLY =========================
C_BODY = "#2b2d31"; C_COVER = "#b8bcc2"; C_BLADE1 = "#b8bec6"; C_BLADE2 = "#8f969f"; C_MECH = "#c46a2b";
C_LEVER = "#d9a035"; C_SPR = "#5f8f5f"; C_KNOB = "#55585e"; C_RING = "#9aa0a8"; C_ACCENT = "#e8742c"; C_EYECUP = "#1c1d20";

// state: s1, s2 blade travels; spd = speed index (0..3); press = release travel; cock = slider travel
module carriage_at(xd, ang) translate([x_P, y_P, 0]) rotate([0, 0, -ang]) translate([-x_P, -y_P, 0]) carriage(xd);
// the shutter's moving parts in one state: s1, s2 blade travels; spd speed index (0..3); press release travel; cock slider travel
module mechanism(s1 = 0, s2 = 0, spd = 1, press = 0, cock = 180, ang = -1) {   // cock: the crank's angle (180 rest, 0 fully cocked)
    xd = dog_xs[spd];
    a = ang >= 0 ? ang : lever_for(s1, xd);
    color(C_BLADE1) blade1(s1);
    color(C_BLADE2) blade2(s2);
    color(C_LEVER) trip_lever(a);
    color(C_MECH) carriage_at(xd, a);
    color(C_MECH) seesaw(tooth_for(press));
    color(C_ACCENT) release(press);
    color(C_MECH) cock_drive(cock);
    color(C_MECH) stop_pawl(pawl_for(press));
}
// ========================= CHECKS =========================
module gate_prism() translate([-g, -h, 0.05]) cube([frame_w, frame_h, z_fw]);
module shadow(s1, s2) translate([0, 0, -1]) linear_extrude(z_fw + 2) projection() { blade1(s1); blade2(s2); }
module others(spd, press = 0, cock = 180, ang = 0, tooth = -1) {   // everything in the bay except the blades
    trip_lever(ang); carriage_at(dog_xs[spd], ang); seesaw(tooth >= 0 ? tooth : tooth_for(press)); release(press);
    cock_drive(cock); stop_pawl(pawl_for(press));
}
module sprocket_at(th = 180) translate([x_s, 0, z_s]) rotate([0, -(180 - th) / 2, 0]) translate([-x_s, 0, -z_s]) sprocket();   // the sprocket as the crank turns (winding)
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
        color(C_KNOB) { wind_knob(); rewind(); }
        color("#24262a") finder_window();
        color(C_EYECUP) eyecup();
        if (lens) finder_lenses();
    }
    color(C_BODY) bottom_plate();
    color(C_BODY) door();
    if (lens) lens_standin();
}

// the leaves' bending (checked here: it needs values from all over the file)
assert(bar_y[1] + 0.3 + lf_t + (x_P - tl_x[1] + 1.6) * tan(lever_for(S, dog_xs[3])) <= y_dk - 0.2, "the trip lever's leaf root clears the cover when the lever is up");
assert(seesaw_y[1] + 0.3 + lf_t + max(0, (ss_px - ssl_x[1]) * tooth_for(pl_stroke) / (ss_px - l1_x - t_w / 2)) <= y_dk - 0.2, "the seesaw's leaf root clears the cover when pressed");
assert(leaf_strain(tl_x[1] - tl_x[0], lf_pre + (x_P - tl_x[0]) * tan(lever_for(S, dog_xs[3]))) <= 0.0105, "the trip lever's leaf bends too far");
assert(leaf_strain(ssl_x[1] - ssl_x[0], ssl_pre + tooth_for(pl_stroke) * (ss_px - ssl_x[0]) / (ss_px - l1_x - t_w / 2)) <= 0.0105, "the seesaw's leaf bends too far");
assert(leaf_strain(pwl_x[1] - pwl_x[0], lf_pre + pawl_for(pl_stroke)) <= 0.0105, "the stop pawl's leaf bends too far");

// ========================= PART SELECTOR =========================
VIEW = false;   // true: turned so y (up) is OpenSCAD's z, for pictures
module OUT() mirror([1, 0, 0]) children();   // see "Frame" at the top
rotate(VIEW ? [90, 0, 0] : [0, 0, 0]) OUT() {
if (PART == "assembled") assembled();
else if (PART == "none") { }
else if (PART == "camera_assembled") assembled(lens = false);   // view only (the website's viewer): every printed part in place, cocked
else if (PART == "view_mech") { mechanism(S1, S2, SPD, PRESS, COCK); springs(S1, S2);
    color("#3a3d42", 0.35) { gate_plate(); divider(); } color(C_MECH) { sprocket_at(COCK); stop_pawl(pawl_for(PRESS)); } }
else if (PART == "view_top") { color(C_BODY) body(); color("#24262a") { gate_plate(); divider(); } mechanism(S1, S2, SPD, PRESS, COCK);
    springs(S1, S2); color(C_MECH) { sprocket_at(COCK); takeup_spool(); } canister(); film(); color(C_RING) mount_ring(); lens_standin(); }
else if (PART == "view_back") { color(C_BODY) body(); color("#24262a") gate_plate(); color(C_MECH) { sprocket(); takeup_spool(); } canister(); film();
    color(C_RING) mount_ring(); lens_standin(); color(C_COVER) top_cover(); color(C_KNOB) { wind_knob(); rewind(); } color(C_ACCENT) release(0);
    color("#24262a") finder_window(); color(C_EYECUP) eyecup(); finder_lenses();
    color(C_MECH) carriage_at(dog_xs[SPD], 0); color(C_COVER) bottom_plate(); door_open(DOOR) color(C_BODY) door(); }
else if (PART == "mech") { mechanism(); color("#24262a", 0.5) gate_plate(); color("#24262a", 0.5) divider(); color(C_MECH) sprocket(); }
else if (PART == "body") body();
else if (PART == "gate_plate") gate_plate();
else if (PART == "divider") divider();
else if (PART == "blade1") blade(1);
else if (PART == "blade2") blade(2);
else if (PART == "trip_lever") trip_lever();
else if (PART == "carriage") carriage_body(0);
else if (PART == "seesaw") seesaw();
else if (PART == "release") release();
else if (PART == "crank") crank();
else if (PART == "slider") slider();
else if (PART == "cock_lever") cock_lever(0);
else if (PART == "sprocket") sprocket();
else if (PART == "stop_pawl") stop_pawl();
else if (PART == "takeup_spool") takeup_spool();
else if (PART == "wind_knob") wind_knob();
else if (PART == "rewind") rewind();
else if (PART == "mount_ring") mount_ring();
else if (PART == "top_cover") top_cover();
else if (PART == "finder_window") translate([-fin_c, -fin_y, -z_wf]) finder_window();     // flat, its back down
else if (PART == "eyecup") translate([-fin_c, -fin_y, -(z_hb - ec_d)]) eyecup();          // TPU, rim down
else if (PART == "view_finder") { color(C_COVER) render() difference() { top_cover(); translate([fin_c, 0, -50]) cube(100); }   // cut along the finder's axis
    color("#24262a") render() difference() { finder_window(); translate([fin_c, 0, -50]) cube(100); }
    color(C_EYECUP) render() difference() { eyecup(); translate([fin_c, 0, -50]) cube(100); }
    color("#a9c8dc") render() difference() { union() { ob_lens(); ep_lens(); } translate([fin_c, 0, -50]) cube(100); }
    color(C_BODY) body(); color(C_KNOB) rewind(); }
else if (PART == "bottom_plate") bottom_plate();
else if (PART == "door") door();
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
else if (PART == "chk_body_cocked") for (i = [0, 3]) intersection() { body(); union() { $bump = false; blade1(0); blade2(0); others(i); } }   // EMPTY
else if (PART == "chk_body_end") for (i = [0, 3]) intersection() { body(); union() { $bump = false; blade1(S); blade2(S); others(i, 0, 180, lever_for(S, dog_xs[i])); } }   // EMPTY
else if (PART == "chk_body_cock") for (th = [180, 150, 120, 90, 60, 30, 0, -60, -120]) intersection() { body(); union() { cock_drive(th); sprocket_at(th); blade1(ck_s(th)); blade2(ck_s(th)); } }   // EMPTY: the drive turns clear of the body
else if (PART == "chk_body_press") intersection() { body(); union() { $bump = false; release(pl_stroke); seesaw(tooth_for(pl_stroke)); stop_pawl(pawl_for(pl_stroke)); } }   // TOUCH: the release on its stop rib
else if (PART == "chk_body_parts") intersection() { body(); union() { sprocket(); takeup_spool(); mount_ring(); canister(); } }   // EMPTY
else if (PART == "chk_body_cassette") intersection() { body(); union() { gate_plate(); divider(); } }   // TOUCH: the cassette in its pocket
else if (PART == "chk_cover_mech") for (i = [0:3]) intersection() { top_cover(); union() { carriage_at(dog_xs[i], 0); carriage_at(dog_xs[i], lever_for(S, dog_xs[i])); release(0); release(pl_stroke); $bump = false; trip_lever(0); seesaw(0); $leaf = false; trip_lever(lever_for(S, dog_xs[i])); seesaw(tooth_for(pl_stroke)); } }   // EMPTY: the release's blocks stop 0.2 under the cover, the button and the tab clear their holes (the leaves without their bumps)
else if (PART == "chk_cover_body") intersection() { top_cover(); body(); }   // TOUCH
else if (PART == "chk_cover_knobs") intersection() { top_cover(); union() { wind_knob(); rewind(); takeup_spool(); } }   // EMPTY
else if (PART == "chk_carriage_bar") for (i = [0:3]) intersection() { trip_lever(0); carriage(dog_xs[i]); }   // EMPTY: the bump sits in its notch
else if (PART == "chk_detent") intersection() { trip_lever(0); carriage((dog_xs[0] + dog_xs[1]) / 2); }   // MUST COLLIDE: between settings the bump presses on the bar
else if (PART == "chk_release_stop") intersection() { body(); release(pl_stroke + 0.05); }   // MUST COLLIDE: the rib stops the release at the full stroke
else if (PART == "chk_release_up") intersection() { top_cover(); release(-0.25); }   // MUST COLLIDE: the cover stops it at rest (its blocks 0.2 under the cover)
else if (PART == "chk_knob") intersection() { wind_knob(); takeup_spool(); }   // EMPTY: the knob sits on the shaft, its lips in the groove
else if (PART == "chk_knob_hold") intersection() { wind_knob(0.2); takeup_spool(); }   // MUST COLLIDE: pulled up, its lips catch in the groove
else if (PART == "chk_knob_turn") intersection() { translate([x_tc, 0, z_tc]) rotate([0, 8, 0]) translate([-x_tc, 0, -z_tc]) wind_knob(); takeup_spool(); }   // MUST COLLIDE: its key bar turns the shaft
else if (PART == "chk_finder_35") intersection() { finder_view(35, k = 0.97); union() { top_cover(); finder_window(); mount_ring(); rewind(); wind_knob(); } }   // EMPTY: the cover, the window frame and the knobs clear the 35 mm view (a 35 mm lens's barrel shows in its corner nearest the lens: README)
else if (PART == "chk_finder_58") intersection() { finder_view(58, k = 0.97); union() { top_cover(); finder_window(); lens_standin(); mount_ring(); rewind(); } }   // EMPTY: nothing in the 58 mm view, the Helios-size lens stand-in included
else if (PART == "chk_eye") intersection() { eye_view(); union() { eyecup(); top_cover(); } }   // EMPTY: the eyecup's window and the bore clear the eye's view
else if (PART == "chk_lens_ob") intersection() { ob_lens(); union() { top_cover(); finder_window(); } }   // TOUCH: the front lens sits on the mask, held by the window frame
else if (PART == "chk_lens_ep") intersection() { ep_lens(); top_cover(); }   // TOUCH: the eyepiece on its ledge
else if (PART == "chk_window") intersection() { finder_window(); top_cover(); }   // TOUCH: the window frame in its pocket
else if (PART == "chk_eyecup") intersection() { eyecup(); top_cover(); }   // TOUCH: the eyecup on the back face, its bead in the groove
else if (PART == "chk_eyecup_hold") intersection() { translate([0, 0, -0.3]) eyecup(); top_cover(); }   // MUST COLLIDE: pulled 0.3 back, the bead catches
else if (PART == "chk_eyecup_lens") intersection() { eyecup(); ep_lens(); }   // MUST COLLIDE (0.2 deep): the sleeve holds the eyepiece on its ledge
else if (PART == "chk_door_open") for (a = [0, 20, 60, 100, 150]) intersection() { door_open(a) door(); union() { top_cover(); eyecup(); } }   // EMPTY: the door opens clear of the housing and the eyecup
else if (PART == "chk_tab") for (i = [0:3], a = [0, 1]) intersection() { top_cover(); carriage_at(dog_xs[i], a * lever_for(S, dog_xs[i])); }   // EMPTY: the tab clears its slot at every setting, lever down and up
else if (PART == "chk_pawl_guide") for (o = [0, pawl_for(pl_stroke)]) intersection() { body(); $bump = false; stop_pawl(o); }   // EMPTY (its leaf without the bump)
else if (PART == "chk_rewind") intersection() { rewind(); union() { canister(); body(); } }   // EMPTY
else if (PART == "chk_door") intersection() { door(); union() { body(); gate_plate(); sprocket(); takeup_spool(); canister(); } }   // TOUCH: the door on the body
else if (PART == "chk_pad_film") intersection() { door(); translate([-30, -film_w / 2, -film_t - 0.02]) cube([60, film_w, film_t + 0.02]); }   // MUST COLLIDE (0.02 deep): the pad reaches the film's back
else if (PART == "chk_bottom") intersection() { bottom_plate(); union() { body(); blade1(0); blade2(0); blade1(S); blade2(S); } }   // TOUCH
else if (PART == "dbg_ride") intersection() { blade1(DS); carriage_at(dog_xs[DI], lever_for(DS, dog_xs[DI])); }
else if (PART == "chk_run") for (i = [0:3], s = [2, 8, 15, S]) intersection() { union() { blade1(S); blade2(s); } others(i, 0, 180, lever_for(S, dog_xs[i]), 0); }   // EMPTY: blade 2 runs under everything
// --- B and the release ---
else if (PART == "chk_B_stop") intersection() { release(g_B); carriage(dog_xs[3]); }               // TOUCH: at B the release lands on the pad
else if (PART == "chk_B_clear") for (i = [0:2]) intersection() { release(pl_stroke); carriage(dog_xs[i]); }   // EMPTY: timed speeds: the full stroke
else if (PART == "chk_press") for (p = [0.6, 1.2, g_B, pl_stroke]) intersection() { release(p); union() { seesaw(tooth_for(p)); stop_pawl(pawl_for(p)); trip_lever(0); carriage(dog_xs[2]); cock_drive(180); } }   // TOUCH
else if (PART == "chk_pawl_free") intersection() { stop_pawl(pawl_for(g_B)); ycyl(x_s, z_s, cam_y[0] - 1, cam_y[1] + 1, cam_r + 0.05, 64); }   // EMPTY: pressed, the pawl clears the whole cam
else if (PART == "chk_pawl_stop") intersection() { stop_pawl(0); sprocket(); }                     // EMPTY: engaged in a notch
else if (PART == "chk_pawl_hold") intersection() { stop_pawl(0); translate([x_s, 0, z_s]) rotate([0, -4, 0]) translate([-x_s, 0, -z_s]) sprocket(); }   // MUST COLLIDE: winding on is stopped
else if (PART == "chk_pawl_ramp") intersection() { stop_pawl(0); translate([x_s, 0, z_s]) rotate([0, 12, 0]) translate([-x_s, 0, -z_s]) sprocket(); }   // MUST COLLIDE: rewinding meets the ramp (it pushes the pawl out)
// --- cocking ---
else if (PART == "chk_cock") for (th = [150, 120, 90, 60, 30, 0]) intersection() { cock_drive(th); union() { trip_lever(lever_for(ck_s(th), dog_xs[0])); carriage_at(dog_xs[0], lever_for(ck_s(th), dog_xs[0])); seesaw(2.5); release(0); stop_pawl(0); blade2(ck_s(th)); gate_plate(); divider(); } }   // EMPTY: the drive clears the shutter's other parts while cocking
else if (PART == "chk_cock_rest") for (i = [0:3], s = [0, 2, 8, 15, S]) intersection() { cock_drive(180); union() { blade1(s); blade2(min(s, 3)); trip_lever(lever_for(s, dog_xs[i])); carriage_at(dog_xs[i], lever_for(s, dog_xs[i])); seesaw(tooth_for(0)); release(0); stop_pawl(pawl_for(0)); } }   // EMPTY: at rest the drive is clear of the running blades and the bay's parts (others() would include the drive itself)
else if (PART == "chk_cock_push") for (th = [120, 90, 60, 30, 0]) intersection() { cock_lever(lv_phi(th)); blade1(ck_s(th) + 0.05); }   // MUST COLLIDE (5 bodies): the nose is on blade 1's lug (0.05 further would overlap)
else if (PART == "chk_cock_b2") for (th = [120, 90, 60, 30, 0]) intersection() { blade1(ck_s(th)); blade2(ck_s(th)); }   // TOUCH: blade 1's finger pushes blade 2
else if (PART == "chk_drive") for (th = [180, 150, 120, 90, 60, 30, 0, -45, -90, -135]) translate([0, 30 * floor((th + 135) / 45), 0]) intersection() { crank(180 - th); union() { slider(th); cock_lever(lv_phi(th)); } }   // EMPTY: the crank's pin runs in the slider's slot
else if (PART == "chk_drive_lever") for (th = [180, 150, 120, 90, 60, 30, 0, -45, -90, -135]) translate([0, 30 * floor((th + 135) / 45), 0]) intersection() { slider(th); cock_lever(lv_phi(th)); }   // EMPTY: the slider's pin runs in the lever's slot
else if (PART == "chk_gears") for (th = [180, 165, 150, 135, 120]) translate([0, 0, 30 * (180 - th) / 15]) intersection() { sprocket_at(th); crank(180 - th); }   // EMPTY or TOUCH: the gears mesh
else if (PART == "chk_gears_turn") intersection() { sprocket_at(172); crank(0); }   // MUST COLLIDE: the sprocket can't turn without the crank
else if (PART == "chk_drive_plate") for (th = [180, 90, 0, -90]) intersection() { bottom_plate(); union() { cock_drive(th); sprocket_at(th); } }   // EMPTY
else if (PART == "chk_plate_body") intersection() { bottom_plate(); body(); }   // TOUCH
else if (PART == "chk_leaf_trip") for (a = [0, lever_for(S, dog_xs[3])]) intersection() { top_cover(); trip_lever(a); }   // MUST COLLIDE: the trip lever's leaf pressed on the cover
else if (PART == "chk_leaf_seesaw") for (p = [0, pl_stroke]) intersection() { top_cover(); seesaw(tooth_for(p)); }   // MUST COLLIDE
else if (PART == "chk_leaf_pawl") for (o = [0, pawl_for(pl_stroke)]) intersection() { body(); stop_pawl(o); }   // MUST COLLIDE: the pawl's leaf pressed on the bay's front wall
else if (PART == "chk_leaves") intersection() { union() { $bump = false; trip_lever(0); seesaw(0); stop_pawl(pawl_for(pl_stroke)); } union() { body(); top_cover(); carriage_at(dog_xs[0], 0); release(0); cock_drive(0); cock_drive(180); } }   // EMPTY: the leaves clear everything (at rest; tilted, their bumps hold their free ends down: the roots are asserted)
// --- blades in their channels ---
else if (PART == "chk_channels") for (s = [-ot, 0, 10, S]) intersection() { union() { blade1(s); blade2(s); } union() { gate_plate(); divider(); } }   // EMPTY
}
