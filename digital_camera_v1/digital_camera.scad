/*
  COMPACT DIGITAL CAMERA v1: a small rangefinder-style digital camera built round a Raspberry Pi Zero 2 W and a
  Raspberry Pi camera module. OpenSCAD 2021.01. PART selects what to show or export (list at the end).

  Owner's choices (2026-12-17): "make one which is digital, compact and take good quality images too"; then:
  "something in budget, after we could upgrade it" (sensor), "no screen, phone preview", "small rangefinder style".
  So: the budget 8 MP IMX219 module (Camera Module 2 size, or an IMX219 board of the same size) now; the 12 MP
  Camera Module 3 (autofocus, HDR) later is a straight swap: same board size, same holes, same lens position
  (Raspberry Pi's drawings RPI-CAM-V2_1 and RP-008153), and the body is made for both. No screen: you frame with a
  small frame finder that slides into the cold shoe, and when you want to see the picture you turn on Wi-Fi and
  open the camera's page on your phone (live view, shoot, download). A generic, original design.

  How it is laid out (plain words), seen from behind:
    - left end: the small charge/boost board (IP5306, USB-C through the left end) against the back cover, and in
      front of it the camera module, screwed to the inside of the front wall; its lens looks out through a short
      lens barrel;
    - the rest: the Pi Zero 2 W, screwed to the back cover with its parts facing forward (its microSD card comes out
      through the right end), and in front of it the 2000 mAh LiPo (103450) standing on its long edge;
    - under the top: a strip of perfboard with the power button, a status LED, five EV LEDs, the EV dial (a rotary
      encoder) and the shutter button.
  The camera module's cable runs from its top edge over the module, down behind it, takes one flat 45-degree fold
  and runs right, past the charge board's front, then steps back (a gentle S) into the Pi's camera socket. (A flat cable can only bend across its width; the Pi's socket and the
  module's socket are at right angles, so one fold is needed. It's the usual way: fold once, firmly, and leave it.)

  Frame: x to the right as you hold the camera (seen from behind), y forward (toward the subject), z up. Right-handed,
  so nothing is mirrored. Origin: the body's left end (x = 0), back face (y = 0) and bottom (z = 0).

  Values marked MEASURE are from listings or estimates: check your own parts before printing.
*/

PART = "assembled";
sensor = "imx219";      // SELECT: "imx219" (budget: Camera Module 2 or a same-size IMX219 board) or "cm3" (Camera Module 3)
FINDER = true;          // show the frame finder in the cold shoe (views)
CAP = false;            // show the lens cap (views)
COVER = true;           // show the back cover (views)
EXPL = 0;               // exploded view distance (views)
$fn = 48;
eps = 0.01;

// ------------------------- BOUGHT PARTS -------------------------
// Raspberry Pi Zero 2 W (Raspberry Pi mechanical drawing RP-008358): 65 x 30, corner radius 3, 4 x 2.75 holes 3.5 from the edges
pi_l = 65; pi_w = 30; pi_r = 3; pi_hin = 3.5; pi_hd = 2.75;
pi_t = 1.0;             // MEASURE: board thickness
pi_top = 3.0;           // MEASURE: tallest parts on the component side (camera socket, chips, the screws' heads)
pi_bot = 1.6;           // MEASURE: the underside's tallest part (the microSD socket)
csi_w = 17;             // MEASURE: the camera socket's length along the board's end
csi_d = 5.0;            // MEASURE: the camera socket's depth from the board's end
sd_c = 15.5;            // MEASURE: the microSD card's middle, from the board's USB edge
sd_card = [11, 1.0];    // card width, thickness
sd_out = 2.5;           // MEASURE: how far the card's end stands out past the board's end

// Camera modules (Raspberry Pi drawings): board 23.862 x 25; 2.2 holes 2 and 14.5 from the edge opposite the cable's
// socket and 2 from the sides (21 apart); the lens 9.462 from the socket's edge, in the middle of the 25 mm side.
cm_w = 23.862; cm_h = 25; cm_hd = 2.2;
cm_hx = [2, 14.5];      // holes from the edge opposite the socket
cm_hs = 21;             // holes apart, across
cm_lens = 9.462;        // lens centre from the socket's edge
function cm_t(s) = s == "cm3" ? 1.12 : 1.0;      // board thickness (CM3 drawing 1.12)
function cm_blk(s) = s == "cm3" ? 10.8 : 8.5;    // lens block (square)
function cm_top(s) = s == "cm3" ? 11.3 : 8.0;    // board back to the lens's front: CM3 11.3 (drawing); IMX219 8.0 MEASURE
cm_conn = [20.8, 5.5, 2.6];  // the cable socket on the board's front, along its edge: length, depth, height (height MEASURE)
cm_back = 1.2;          // MEASURE: parts on the board's back
function fov(s) = s == "cm3" ? [66, 41] : [62.2, 48.8];   // horizontal, vertical angle of view (degrees)
fov_half = 37.5;        // half the diagonal angle of view: both modules about 37
fov_m = 2.5;            // margin for the lens window
lens_r0 = 2.5;          // MEASURE: radius of the lens's front opening

// Battery: 103450 LiPo, 2000 mAh, with its protection board (MEASURE): length (x), width (z), thickness (y)
batt = [52, 34, 10];
// Charge/boost board (IP5306, 5 V 2.1 A, USB-C), MEASURE: board [x, z, thickness], USB-C socket [z, y height], how
// far the socket stands out past the board's left edge, and its 4 charge LEDs' window [x, z, w, h] from the board's
// bottom-left corner (seen from behind)
ip = [25, 21, 1.6];
ip_usb = [8.94, 3.26];
ip_usb_out = 0.6;
ip_led = [13, 3, 9, 2.4];

// EC11 rotary encoder with an M7 bushing (MEASURE): body footprint (x, y), body height, bushing, shaft from the body's top
enc_body = [12.4, 13.4]; enc_h = 6.5; enc_bush = [7, 5]; enc_shaft = 15; enc_flat = 4.5;
tact = [6, 3.5, 5.0];   // 6 x 6 tactile switch: body, body height, height to the actuator's top (6x6x5)
tact_act = 3.5;         // actuator diameter
led_d = 3; led_h = 5.3; // 3 mm LEDs
nut_af = 11.11; nut_t = 5.56;   // 1/4"-20 hex nut

// ------------------------- BODY -------------------------
wall = 2.0;             // body walls
back_t = 2.0;           // back cover
D_in = 17.2;            // inside depth (back cover to the front wall): the Pi, then the battery in front of it
D = back_t + D_in + wall;   // 21.2
y_fi = back_t + D_in;   // front wall's inside face (19.2)
z_fl = wall;            // floor's top
z_ti = 45.0;            // top wall's underside (the battery stands under the top deck)
H = z_ti + wall;        // 47
r_body = 5;             // rounded ends (seen from behind)

// Pi: posts on the back cover hold it 2.6 off the cover (the microSD socket hangs under it)
post_h = 2.6;
y_pb = back_t + post_h;          // board back
y_pf = y_pb + pi_t;              // board front (component side)
z_p0 = z_fl + 1.0;               // its USB edge 1 mm above the floor
// Battery: in front of the Pi, standing on its long edge on the floor (stuck to the front wall's inside with thin tape)
y_bt0 = y_pf + pi_top + 0.4;     // battery's back face: just in front of the Pi's parts
z_bt0 = z_fl + 0.3;
// Along x, seen from behind: the charge board at the left end (the camera module in front of it), the cable's S-bend,
// then the Pi (the battery in front of it). (Before 2026-12-17 the battery stood beside the Pi: 125.3 mm long.)
rib_w = 16; rib_t = 0.3;         // the camera cable
x_ip0 = wall + 0.2;              // charge board's left edge (its USB-C through the left end)
x_s0 = x_ip0 + ip[0] + 0.2;      // the cable's S-bend into the Pi's socket, from here ...
x_s1 = x_s0 + 3.6;               // ... to here
x_p0 = x_s1 + 1.0;
W = x_p0 + pi_l + 0.3 + wall;
// Tripod nut: in the floor under the lens; its pocket's top
z_nb = z_fl + 0.4 + nut_t + 0.4;
// Camera module: its board's front 3 mm behind the front wall (on 4 bosses); socket at the TOP edge
boss_h = 3.0;
y_mf = y_fi - boss_h;            // module board's front face
function y_mb(s) = y_mf - cm_t(s);
x_l = x_s0 - rib_w / 2;          // lens centre: as far right as the cable allows (it comes down behind the module, left of the S-bend)
z_mtop = z_nb + 0.5 + cm_w;      // module's top edge (the cable's socket): the module sits just above the tripod nut
x_bt0 = x_l + cm_h / 2 + 1.8;    // battery, right of the module (a rib between)
x_bt1 = x_bt0 + batt[0];
z_l = z_mtop - cm_lens;          // lens centre height
z_mbot = z_mtop - cm_w;
function lens_y(s) = y_mb(s) + cm_top(s);
// Lens barrel: deep enough for the taller module (CM3), window wide enough for the deeper lens (IMX219)
bar_r = 12;
y_bpi = lens_y("cm3") + 0.7;     // barrel's front plate, inside face
bar_pl = 1.2;
y_bar = y_bpi + bar_pl;          // barrel's front
bore_r = 8.3;                    // inside the barrel: the CM3's 10.8 block turned any way fits (diagonal 15.3)
win_r = lens_r0 + (y_bar - lens_y("imx219")) * tan(fov_half + fov_m);

// Top deck: perfboard strip under the top wall, the encoder hangs from the top wall on its nut
pb_t = 1.6;
z_pbt = z_ti - enc_h;            // perfboard's top
z_pbb = z_pbt - pb_t;
pb_x = [x_p0 + 1, W - wall - 1];
pb_y = [back_t + 1, y_fi - 1];
y_ctl = (back_t + y_fi) / 2;     // controls' line
x_pwr = x_p0 + 4.5;
x_stat = x_pwr + 6.5;
ev_n = 5; ev_pitch = 4.0; y_ev = y_ctl - 1.5;
x_ev0 = x_stat + 9;               // the perfboard's boss sits between the status LED and the EV LEDs
function x_ev(i) = x_ev0 + i * ev_pitch;
x_enc = x_ev(ev_n - 1) + 8.6;
x_sh = W - wall - 6.8;            // its flange clears the inside corner's rounding
knob_d = 13;
sh_d = 9; pw_d = 7;              // button caps
flange = 1.0;                    // the caps' flange outside the hole
fl_t = 0.8;
pb_boss_x = x_stat + 4.5;

// Charge board: upright at the left end behind the camera module, its parts facing the back cover, USB-C out of the
// left end
z_ip0 = 9.0;
y_ipb = back_t + ip_usb[1];      // board's back face (USB-C touches the cover)
y_ipf = y_ipb + ip[2];
z_usb = z_ip0 + ip[1] / 2;
y_usb = back_t + ip_usb[1] / 2;
// Tripod nut: under the lens
x_nut = x_l;
// Cover screws (into corner bosses) and the right end's hooks
scr = [[wall + 3, z_fl + 3], [wall + 3, z_ti - 3], [x_p0 - 3.0, z_ti - 4]];   // the third above the cable's S-bend, clear of the power button's flange
boss_d = 5.0; boss_y1 = y_bt0 + 1.0;
hook_z = [[5, 11], [27, 35]];
hook_l = 1.1; hook_slot = [0.9, 3.0];
// Cold shoe (over the lens): standard slot 18.6 wide, 2 high
x_shoe = x_l - 1;
shoe = [24, 18.5, 4.2];          // block: width, depth, height
shoe_slot = [18.7, 2.1];
shoe_throat = 12.6;
shoe_y0 = 0.5;
y_click = shoe_y0 + 9.5;         // the finder's click along the shoe
// Finder: rear peep and front frame 22 apart
f_len = 22;
f_bar = 1.6;
y_peep = -2;
function f_frame(s) = [2 * f_len * tan(fov(s)[0] / 2), 2 * f_len * tan(fov(s)[1] / 2)];
z_fb = H + shoe[2] + 4.3;        // frame's inner bottom edge
function z_eye(s) = z_fb + f_frame(s)[1] / 2;

// Grip and thumb rest; the line round the body and the front panel
z_line = H - 9.5;
panel_x = [4.5, W - 27];
grip_x = [W - 25, W - 1.5];
grip_t = 5.5;
thumb_x = [W - 21, W - 4];

// ------------------------- CHECKS ON THE NUMBERS -------------------------
assert(cm_hx[1] - cm_w + cm_lens > -0.2, "lens and holes from the drawing");
assert(x_bt0 - 1.4 >= x_l + cm_h / 2 + 0.1, "camera module clear of the battery's rib");
assert(x_l - cm_h / 2 >= wall + 0.5, "camera module inside the left end");
assert(x_bt1 + 1.4 <= W - wall - 0.5, "battery and its stop inside the right end");
assert(y_mb("cm3") - cm_back >= y_r2 + 2.0, "room for the cable between the charge board and the module");
assert(z_mtop + 1.5 + (y_r1 - y_r2) / 2 + 0.5 <= z_ti, "the cable turns over the module under the top");
assert(x_l + rib_w / 2 <= x_s0 && pb_x[0] >= x_s1, "the cable's turn is clear of the S-bend; the perfboard starts past it");
assert(z_p0 + pi_w <= z_pbb - 1.5, "Pi under the perfboard's pins");
assert(z_bt0 + batt[1] <= z_pbb - 0.4, "battery under the perfboard");
assert(y_bt0 + batt[2] <= y_fi - 0.1, "battery in front of the Pi, behind the front wall");
assert(z_ip0 >= z_nb + 0.4, "charge board above the tripod nut");
assert(z_ip0 + ip[1] <= scr[1][1] - boss_d / 2 - 0.3 && z_ip0 >= scr[0][1] + boss_d / 2 + 0.3, "charge board between the cover screws");
assert(z_mbot >= z_nb + 0.4, "module above the tripod nut");
assert(x_enc + knob_d / 2 + 0.8 <= x_sh - sh_d / 2 - 2.0, "dial clear of the shutter button's collar");
assert(x_ev(ev_n - 1) + led_d / 2 + 0.8 <= x_enc - enc_body[0] / 2, "EV LEDs clear of the encoder");
assert(enc_body[1] <= D_in - 0.6, "encoder fits the depth");
assert(x_sh + tact[0] / 2 <= pb_x[1], "shutter switch on the perfboard");
assert(z_pbt + tact[2] <= z_ti - 0.3, "switches below the top wall");
assert(win_r < bar_r - 1.5, "lens window inside the barrel");
assert(bore_r > cm_blk("cm3") / sqrt(2) + 0.3, "barrel bore takes the CM3 block");
assert((W - 2 * wall - 0.3) * (1 - cos(12)) >= hook_l + 0.4, "the cover tilts in (12 degrees) past its hooks");

// ------------------------- HELPERS -------------------------
module box(a, b) translate(a) cube(b - a);
module ycyl(x, z, y0, y1, r, fn = 48) translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(r = r, h = y1 - y0, $fn = fn);
module zcyl(x, y, z0, z1, r, fn = 48) translate([x, y, z0]) cylinder(r = r, h = z1 - z0, $fn = fn);
module xcyl(y, z, x0, x1, r, fn = 48) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(r = r, h = x1 - x0, $fn = fn);
module rrect(w, h, r) offset(r) offset(-r) square([w, h]);
// the body's outline seen from behind (x, z)
module body_2d(g = 0) translate([-g, -g]) rrect(W + 2 * g, H + 2 * g, r_body + g);
module inner_2d(g = 0) translate([wall - g, wall - g]) rrect(W - 2 * wall + 2 * g, H - 2 * wall + 2 * g, 1.2 + g);
// extrude an (x, z) outline along y
module along_y(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

// ------------------------- BOUGHT PARTS (for checks and pictures) -------------------------
module pi_board() {
    // seen from behind: the component side faces forward, its camera socket at the left end, microSD at the right
    translate([x_p0, y_pb, z_p0]) {
        difference() {
            along_y(0, pi_t) rrect(pi_l, pi_w, pi_r);
            for (x = [pi_hin, pi_l - pi_hin], z = [pi_hin, pi_w - pi_hin]) ycyl(x, z, -1, 2, pi_hd / 2, 16);
        }
    }
}
module pi_env() {   // board + room for its parts
    pi_board();
    translate([x_p0, y_pf - eps, z_p0]) along_y(0, pi_top) rrect(pi_l, pi_w, pi_r);
    translate([x_p0 + pi_l - 14, y_pb - pi_bot, z_p0 + sd_c - 7.5]) cube([14, pi_bot + eps, 15]);   // microSD socket
}
module sd_card(out = 0) translate([x_p0 + pi_l - 12 + out, y_pb - 1.3 - sd_card[1] / 2, z_p0 + sd_c - sd_card[0] / 2]) cube([12 + sd_out, sd_card[1], sd_card[0]]);
module csi_socket() translate([x_p0, y_pf, z_p0 + pi_w / 2 - csi_w / 2]) cube([csi_d, 1.6, csi_w]);

module cam_module(s = sensor, conn = true, board = true, lens = true) {
    // board: x across (the lens at x_l), z: the socket's edge at the top
    if (board) {
        translate([x_l - cm_h / 2, y_mb(s), z_mbot]) difference() {
            cube([cm_h, cm_t(s), cm_w]);
            for (x = [cm_h / 2 - cm_hs / 2, cm_h / 2 + cm_hs / 2], z = cm_hx) ycyl(x, z, -1, 3, cm_hd / 2, 16);
        }
        translate([x_l - cm_h / 2 + 4, y_mb(s) - cm_back, z_mbot + 3]) cube([cm_h - 8, cm_back + eps, cm_w - 9]);   // parts on the back
        if (conn) translate([x_l - cm_conn[0] / 2, y_mf - eps, z_mtop - cm_conn[1]]) cube([cm_conn[0], cm_conn[2], cm_conn[1]]);
    }
    // lens block and lens
    b = cm_blk(s);
    if (lens) {
        translate([x_l - b / 2, y_mf - eps, z_l - b / 2]) cube([b, cm_top(s) - cm_t(s) - 1.2, b]);
        ycyl(x_l, z_l, y_mf, lens_y(s), lens_r0 + 0.6, 32);
    }
}
module battery() translate([x_bt0, y_bt0, z_bt0]) cube([batt[0], batt[2], batt[1]]);
module ip_board() {
    translate([x_ip0, y_ipb, z_ip0]) cube([ip[0], ip[2], ip[1]]);
    translate([x_ip0 - ip_usb_out, back_t, z_usb - ip_usb[0] / 2]) cube([7.35, ip_usb[1], ip_usb[0]]);    // USB-C socket
    translate([x_ip0 + ip_led[0], y_ipb - 0.8, z_ip0 + ip_led[1]]) cube([ip_led[2], 0.8 + eps, ip_led[3]]); // the LEDs
}
module usb_plug() {   // a USB-C plug pushed home: metal shell into the socket, its moulding outside
    translate([x_ip0 - ip_usb_out - 6.6 + 0.3, y_usb - 1.25, z_usb - 4.1]) cube([6.6, 2.5, 8.2]);
    translate([x_ip0 - ip_usb_out - 6.6 + 0.3 - 20, y_usb - 3.2, z_usb - 6.1]) cube([20, 6.4, 12.2]);
}
module tripod_nut() translate([x_nut, y_ctl, z_fl + 0.4]) rotate([0, 0, 30]) cylinder(d = nut_af / cos(30), h = nut_t, $fn = 6);

// the camera cable: over the module's top, down behind it, one flat fold, right past the charge board, an S-bend back
// into the Pi's socket
y_r1 = y_mf + 1.3;               // leaves the socket
y_r2 = y_ipf + 1.6;              // behind the module (in front of the charge board's pins)
y_r3 = y_pf + 0.9;               // into the Pi's socket
z_band = [z_p0 + pi_w / 2 - rib_w / 2, z_p0 + pi_w / 2 + rib_w / 2];
module ribbon() {
    r1 = (y_r1 - y_r2) / 2;
    // up out of the socket
    translate([x_l - rib_w / 2, y_r1 - rib_t / 2, z_mtop]) cube([rib_w, rib_t, 1.5]);
    // over the top (a half turn about x)
    translate([x_l - rib_w / 2, (y_r1 + y_r2) / 2, z_mtop + 1.5]) rotate([0, 90, 0]) linear_extrude(rib_w)
        difference() { intersection() { circle(r = r1 + rib_t / 2); translate([-r1 - 1, -r1 - 1]) square([r1 + 1, 2 * r1 + 2]); } circle(r = r1 - rib_t / 2); }
    // down behind the module
    translate([x_l - rib_w / 2, y_r2 - rib_t / 2, z_band[1]]) cube([rib_w, rib_t, z_mtop + 1.5 - z_band[1]]);
    // the fold, then right (one layer further back), past the charge board
    y_run = y_r2 - rib_t;
    translate([x_l - rib_w / 2, y_run - rib_t / 2, z_band[0]]) cube([x_s0 - (x_l - rib_w / 2), rib_t, rib_w]);
    // the S-bend back to the socket's level (drawn straight)
    hull() {
        translate([x_s0 - eps, y_run - rib_t / 2, z_band[0]]) cube([eps, rib_t, rib_w]);
        translate([x_s1, y_r3 - rib_t / 2, z_band[0]]) cube([eps, rib_t, rib_w]);
    }
    translate([x_s1, y_r3 - rib_t / 2, z_band[0]]) cube([x_p0 + csi_d - 0.5 - x_s1, rib_t, rib_w]);
}

// top deck: perfboard, encoder, switches, LEDs
module deck() {
    difference() {
        box([pb_x[0], pb_y[0], z_pbb], [pb_x[1], pb_y[1], z_pbt]);
        zcyl(pb_boss_x, y_ctl, z_pbb - 1, z_pbt + 1, 1.1, 16);
    }
    // encoder: body up to the top wall, bushing and shaft through it
    translate([x_enc - enc_body[0] / 2, y_ctl - enc_body[1] / 2, z_pbt]) cube([enc_body[0], enc_body[1], enc_h]);
    zcyl(x_enc, y_ctl, z_ti, z_ti + enc_bush[1], enc_bush[0] / 2, 32);
    difference() {
        zcyl(x_enc, y_ctl, z_ti + enc_bush[1] - eps, z_ti + enc_shaft, 3, 32);
        translate([x_enc - 4, y_ctl - 3 + enc_flat, z_ti + enc_shaft - 7]) cube([8, 4, 8]);
    }
    translate([x_enc, y_ctl, z_ti + wall]) cylinder(d = 10.4, h = 2, $fn = 6);   // M7 nut on top
    // tactile switches (shutter, power)
    for (x = [x_sh, x_pwr]) {
        translate([x - tact[0] / 2, y_ctl - tact[0] / 2, z_pbt]) cube([tact[0], tact[0], tact[1]]);
        zcyl(x, y_ctl, z_pbt + tact[1] - eps, z_pbt + tact[2], tact_act / 2, 24);
    }
    // LEDs: their domes flush with the top
    for (p = concat([[x_stat, y_ctl]], [for (i = [0:ev_n - 1]) [x_ev(i), y_ev]])) {
        zcyl(p[0], p[1], H - led_h, H - led_d / 2, led_d / 2, 20);
        translate([p[0], p[1], H - led_d / 2]) sphere(d = led_d, $fn = 20);
        zcyl(p[0], p[1], H - led_h, H - led_h + 1, 1.9, 20);
        for (dx = [-1.27, 1.27]) translate([p[0] + dx - 0.25, p[1] - 0.25, z_pbt]) cube([0.5, 0.5, H - led_h - z_pbt + eps]);
    }
}

// ------------------------- BODY -------------------------
module shell_outer() {
    // main block with its front and back edges softened
    difference() {
        hull() {
            along_y(0.6, D - 0.6) body_2d();
            along_y(0, D) body_2d(-0.6);
        }
        // a line round the front and ends: the "top plate" look of a rangefinder
        difference() { box([-5, 1.5, z_line - 0.4], [W + 5, D + 5, z_line + 0.4]); box([0.5, -1, z_line - 1], [W - 0.5, D - 0.5, z_line + 1]); }
        // the front's panel, a little recessed (the lens barrel and the grip stand on it)
        translate([0, D - 0.4, 0]) along_y(0, 1) translate([panel_x[0], z_fl + 2]) rrect(panel_x[1] - panel_x[0], z_line - 2 - z_fl - 2, 2);
    }
    // grip on the front's right
    hull() for (x = [grip_x[0] + 4, grip_x[1] - 4], z = [z_fl + 4, z_ti - 3])
        translate([x, D - 1, z]) rotate([-90, 0, 0]) cylinder(r1 = 4, r2 = 3.2, h = grip_t + 1, $fn = 32);
    // lens barrel
    ycyl(x_l, z_l, D - 1, y_bar - 0.8, bar_r, 96);
    hull() { ycyl(x_l, z_l, y_bar - 0.81, y_bar - 0.8, bar_r, 96); ycyl(x_l, z_l, y_bar - eps, y_bar, bar_r - 0.8, 96); }
    // strap lugs
    for (s = [0, 1]) let (x = s == 0 ? -1.2 : W + 1.2)
        hull() for (dz = [-2.5, 2.5]) ycyl(x, 39 + dz, D / 2 - 4, D / 2 + 4, 2.6, 32);
    // cold shoe
    translate([x_shoe - shoe[0] / 2, shoe_y0, H - eps]) cube([shoe[0], shoe[1], shoe[2] + eps]);
    // collars round the buttons
    zcyl(x_sh, y_ctl, H - eps, H + 0.8, sh_d / 2 + 2.0, 48);
    zcyl(x_pwr, y_ctl, H - eps, H + 1.6, pw_d / 2 + 1.6, 40);
}
module body() {
    difference() {
        union() {
            difference() {
                shell_outer();
                along_y(-1, y_fi) inner_2d();     // the cavity (open at the back)
            }
            // cover screw bosses
            for (i = [0:len(scr) - 1]) let (p = scr[i]) hull() {
                ycyl(p[0], p[1], back_t, boss_y1, boss_d / 2, 32);
                if (i == 0) box([wall - 0.5, back_t, wall - 0.5], [p[0], boss_y1, p[1]]);
                if (i == 1) box([wall - 0.5, back_t, p[1]], [p[0], boss_y1, z_ti + 0.5]);
                if (i == 2) box([p[0] - boss_d / 2, back_t, p[1]], [p[0] + boss_d / 2, boss_y1, z_ti + 0.5]);
            }
            // camera module bosses
            for (dx = [-cm_hs / 2, cm_hs / 2], z = cm_hx) ycyl(x_l + dx, z_mbot + z, y_mf, y_fi + 0.5, 2.2, 32);
            // perfboard's boss
            zcyl(pb_boss_x, y_ctl, z_pbt, z_ti + 0.5, 2.4, 32);
            // tripod nut boss under the lens
            box([x_nut - 8, back_t + 0.4, z_fl - 0.5], [x_nut + 8, y_fi + 0.5, z_nb]);
            // battery's end stops: ribs from the front wall, in front of the Pi
            for (x = [x_bt0 - 1.4, x_bt1 + 0.2]) box([x, y_bt0 + 0.5, z_fl - 0.5], [x + 1.2, y_fi + 0.5, z_bt0 + batt[1] - 4]);
        }
        // lens: the module's block through the front wall, the bore, the window
        translate([x_l - 6.1, y_fi - 0.5, z_l - 6.1]) cube([12.2, D - y_fi + 1, 12.2]);
        ycyl(x_l, z_l, y_fi - eps, y_bpi, bore_r, 64);
        translate([x_l, lens_y("imx219"), z_l]) rotate([-90, 0, 0]) cylinder(r1 = lens_r0 + 0.01, r2 = lens_r0 + 40 * tan(fov_half + fov_m), h = 40, $fn = 64);
        // groove round the barrel's front
        difference() { ycyl(x_l, z_l, y_bar - 2.2, y_bar - 1.6, bar_r + 1, 96); ycyl(x_l, z_l, y_bar - 3, y_bar - 1, bar_r - 0.4, 96); }
        // module boss pilot holes (M2 x 5 self-tapping)
        for (dx = [-cm_hs / 2, cm_hs / 2], z = cm_hx) ycyl(x_l + dx, z_mbot + z, y_mf - 1, y_fi + 1.5, 0.85, 16);
        // cover screws' pilot holes (M2 x 8)
        for (p = scr) ycyl(p[0], p[1], back_t - 1, boss_y1 - 0.6, 0.85, 16);
        // perfboard's boss pilot (M2 x 5)
        zcyl(pb_boss_x, y_ctl, z_pbt - 1, z_ti - 1, 0.85, 16);
        // top: encoder bushing, buttons, LEDs
        zcyl(x_enc, y_ctl, z_ti - 1, H + 1, enc_bush[0] / 2 + 0.2, 32);
        zcyl(x_sh, y_ctl, z_ti - 1, H + 2, sh_d / 2 + 0.25, 48);
        zcyl(x_pwr, y_ctl, z_ti - 1, H + 3, pw_d / 2 + 0.25, 40);
        for (p = concat([[x_stat, y_ctl]], [for (i = [0:ev_n - 1]) [x_ev(i), y_ev]])) zcyl(p[0], p[1], z_ti - 1, H + 1, led_d / 2 + 0.08, 20);
        // engraved scale and labels on the top
        translate([0, 0, H - 0.5]) linear_extrude(1) {
            for (i = [0:ev_n - 1]) translate([x_ev(i), y_ev + 5.0]) text(["-2", "-1", "0", "+1", "+2"][i], size = 2.0, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
            translate([x_ev(2), y_ev - 4.3]) text("EV", size = 2.0, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
        // cold shoe slot (open at the back)
        translate([x_shoe - shoe_slot[0] / 2, -1, H + 0.6]) cube([shoe_slot[0], shoe_y0 + shoe[1] - 1.5 + 1, shoe_slot[1]]);
        translate([x_shoe - shoe_throat / 2, -1, H + 0.6 + shoe_slot[1] - eps]) cube([shoe_throat, shoe_y0 + shoe[1] - 1.5 + 1, shoe[2]]);
        zcyl(x_shoe + 9.15, y_click, H + 0.4, H + 0.6 + shoe_slot[1] + 0.2, 0.7, 24);   // notch for the finder's click
        // strap holes
        for (x = [-1.2, W + 1.2]) ycyl(x, 39, -1, D + 1, 1.6, 24);
        // left end: USB-C, its plug's recess
        translate([-1, y_usb, z_usb]) rotate([0, 90, 0]) linear_extrude(wall + 2) offset(0.25) square([ip_usb[0], ip_usb[1]], center = true);
        translate([-1, y_usb + 0.3, z_usb]) rotate([0, 90, 0]) linear_extrude(1 + 1.3) offset(2.6) offset(-2.6) square([13.4, 7.0], center = true);
        // right end: microSD slot and a finger scoop
        translate([W - wall - 1, y_pb - 2.4, z_p0 + sd_c - 6.5]) cube([wall + 2, 2.3, 13]);
        translate([W + 4.0, y_pb - 1.3, z_p0 + sd_c]) rotate([-90, 0, 0]) translate([0, 0, -6]) cylinder(r = 5.6, h = 12, $fn = 48);
        // the cover's hooks' slots in the right end
        for (h = hook_z) box([W - wall - 0.5, hook_slot[0], h[0] - 0.3], [W - wall + hook_l + 0.2, hook_slot[1], h[1] + 0.3]);
        // tripod: the nut drops into its pocket from inside, the screw comes up through the floor
        translate([x_nut, y_ctl, z_fl + 0.4]) rotate([0, 0, 30]) cylinder(d = (nut_af + 0.35) / cos(30), h = z_nb + 1, $fn = 6);   // the charge board and the module above keep it in
        zcyl(x_nut, y_ctl, -1, z_fl + 1, 3.4, 32);
    }
}

// ------------------------- BACK COVER -------------------------
module back_cover() {
    difference() {
        union() {
            along_y(0, back_t) inner_2d(-0.15);
            // hooks into the right end
            for (h = hook_z) box([W - wall - 0.2, 1.0, h[0]], [W - wall + hook_l, 2.0, h[1]]);
            // Pi posts
            for (x = [x_p0 + pi_hin, x_p0 + pi_l - pi_hin], z = [z_p0 + pi_hin, z_p0 + pi_w - pi_hin]) ycyl(x, z, back_t - eps, y_pb, 2.5, 32);
            // charge board's stop (its right edge)
            box([x_ip0 + ip[0] + 0.1, back_t - eps, z_ip0 + 3], [x_ip0 + ip[0] + 1.3, y_ipf - 0.2, z_ip0 + ip[1] - 3]);
            // thumb rest
            hull() for (x = [thumb_x[0] + 3, thumb_x[1] - 3], z = [28, z_ti - 4]) translate([x, 0.01, z]) rotate([90, 0, 0]) cylinder(r1 = 3, r2 = 2.2, h = 2.4, $fn = 32);
        }
        // Pi screws' pilots (M2.5 x 5 from the front, through the Pi)
        for (x = [x_p0 + pi_hin, x_p0 + pi_l - pi_hin], z = [z_p0 + pi_hin, z_p0 + pi_w - pi_hin]) ycyl(x, z, 0.6, y_pb + 1, 1.05, 16);
        // cover screws: countersunk M2
        for (p = scr) { ycyl(p[0], p[1], -1, back_t + 1, 1.15, 16); translate([p[0], -0.01, p[1]]) rotate([-90, 0, 0]) cylinder(r1 = 2.1, r2 = 1.15, h = 0.95, $fn = 24); }
        // window for the charge board's LEDs
        translate([x_ip0 + ip_led[0] - 0.4, -1, z_ip0 + ip_led[1] - 0.4]) cube([ip_led[2] + 0.8, back_t + 2, ip_led[3] + 0.8]);
        translate([x_ip0 + ip_led[0] + ip_led[2] / 2, 0.4, z_ip0 + ip_led[1] + ip_led[3] + 3.2]) rotate([90, 0, 0]) linear_extrude(1)
            text("CHG", size = 2.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// ------------------------- KNOBS AND BUTTONS -------------------------
knob_z0 = H + 2 + 0.6;          // above the M7 nut
knob_h = z_ti + enc_shaft + 1.2 - knob_z0;
module ev_knob() {
    difference() {
        union() {
            zcyl(x_enc, y_ctl, knob_z0, knob_z0 + knob_h - 1, knob_d / 2, 72);
            hull() { zcyl(x_enc, y_ctl, knob_z0 + knob_h - 1 - eps, knob_z0 + knob_h - 1, knob_d / 2, 72); zcyl(x_enc, y_ctl, knob_z0 + knob_h - eps, knob_z0 + knob_h, knob_d / 2 - 0.8, 72); }
        }
        for (i = [0:23]) translate([x_enc, y_ctl, knob_z0 + 1.2]) rotate([0, 0, i * 15 + 2.5]) translate([knob_d / 2 + 0.25, 0, 0]) cylinder(r = 0.75, h = knob_h, $fn = 16);   // offset off the knob's facets
        // D bore
        intersection() {
            zcyl(x_enc, y_ctl, knob_z0 - 1, z_ti + enc_shaft + 0.3, 3.1, 32);
            translate([x_enc - 4, y_ctl - 3.1, knob_z0 - 1]) cube([8, enc_flat + 3.1 + 0.1, 30]);
        }
        // room for the nut and the bushing
        zcyl(x_enc, y_ctl, knob_z0 - 1, knob_z0 + 1.4, 6.0, 48);
        // a dot on top
        translate([x_enc, y_ctl + knob_d / 2 - 2.6, knob_z0 + knob_h - 0.6]) cylinder(r = 0.8, h = 1, $fn = 16);
    }
}
module cap(x, d, top, press = 0) translate([0, 0, -press]) {
    // flange under the top wall, stem down to the switch, the button through the wall
    zcyl(x, y_ctl, z_ti - fl_t, z_ti, d / 2 + flange, 48);
    zcyl(x, y_ctl, z_pbt + tact[2], z_ti - fl_t + eps, tact_act / 2 + 0.3, 24);
    difference() {
        hull() { zcyl(x, y_ctl, z_ti - eps, top - 0.6, d / 2, 48); zcyl(x, y_ctl, top - 0.6, top, d / 2 - 0.6, 48); }
        translate([x, y_ctl, top + 8 - 0.6]) sphere(r = 8, $fn = 64);
    }
}
module shutter_button(press = 0) cap(x_sh, sh_d, H + 2.6, press);
module power_button(press = 0) cap(x_pwr, pw_d, H + 1.2, press);

// ------------------------- FRAME FINDER (slides into the cold shoe) -------------------------
module finder(s = sensor) {
    fr = f_frame(s);
    ze = z_eye(s);
    y_fr = y_peep + f_len;
    // foot (with the click) and neck
    difference() {
        translate([x_shoe - 9.1, shoe_y0 + 0.6, H + 0.65]) cube([18.2, shoe[1] - 2.5, 1.95]);
        // a slot beside the right edge leaves a 1 mm springy strip: its bump clicks into the shoe's notch
        translate([x_shoe + 9.1 - 1.0 - 0.8, y_click - 5, H + 0.6]) cube([0.8, 10, 2.1]);
    }
    intersection() {
        zcyl(x_shoe + 8.95, y_click, H + 0.65, H + 2.6, 0.6, 24);
        translate([x_shoe + 9.1 - eps, y_click - 1, H + 0.6]) cube([1, 2, 2.1]);
    }
    translate([x_shoe - 6.0, shoe_y0 + 0.6, H + 0.6 + 1.95]) cube([12.0, shoe[1] - 2.5, H + shoe[2] + 0.8 - (H + 0.6 + 1.95)]);
    // keel from the peep to the frame, under the line of sight
    translate([x_shoe - 2, y_peep - 0.75, H + shoe[2] + 0.8 - eps]) cube([4, y_fr - y_peep + 1.5, z_fb - 0.5 - (H + shoe[2] + 0.8) + eps]);
    translate([x_shoe - 6, shoe_y0 + 0.6, H + shoe[2] + 0.8 - eps]) cube([12, shoe[1] - 2.5, 1.6]);
    // rear: the peep
    difference() {
        hull() { ycyl(x_shoe, ze, y_peep - 0.75, y_peep + 0.75, 5, 48); translate([x_shoe - 2, y_peep - 0.75, z_fb - 1]) cube([4, 1.5, 1]); }
        ycyl(x_shoe, ze, y_peep - 1, y_peep + 1, 1.2, 24);
    }
    // front: the frame (its inner edges are the picture's edges, seen from the peep)
    translate([0, y_fr - 0.75, 0]) along_y(0, 1.5) difference() {
        translate([x_shoe - fr[0] / 2 - f_bar, z_fb - f_bar]) rrect(fr[0] + 2 * f_bar, fr[1] + 2 * f_bar, 1.5);
        translate([x_shoe - fr[0] / 2, z_fb]) square(fr);
    }
    // a centre mark at the frame's bottom
    translate([x_shoe - 0.4, y_fr - 0.75, z_fb - eps]) cube([0.8, 1.5, 1.2]);
}

// ------------------------- LENS CAP -------------------------
module lens_cap() {
    difference() {
        hull() { ycyl(x_l, z_l, y_bar - 5.5, y_bar + 1.2 - 0.6, bar_r + 0.2 + 1.2, 96); ycyl(x_l, z_l, y_bar + 1.2 - 0.6, y_bar + 1.2, bar_r + 0.2 + 0.6, 96); }
        ycyl(x_l, z_l, y_bar - 6, y_bar, bar_r + 0.2, 96);
    }
    // grip rib on the inside: presses on the barrel
    for (a = [0:120:240]) translate([x_l, 0, z_l]) rotate([0, a, 0]) translate([bar_r + 0.2 - 0.25, y_bar - 5, -1.5]) cube([0.5, 3, 3]);
}

// ------------------------- ASSEMBLY -------------------------
C_BODY = "#2c2e33"; C_TRIM = "#c9ccd1"; C_PCB = "#1f6e43"; C_BAT = "#7f93a8"; C_RIB = "#d9a441";
module insides(s = sensor) {
    color(C_PCB) pi_board();
    color("#3a3d42") { csi_socket(); translate([x_p0 + pi_l - 14, y_pb - pi_bot, z_p0 + sd_c - 7.5]) cube([14, pi_bot, 15]); }
    color("#2a2a2a") sd_card();
    color(C_PCB) cam_module(s, lens = false);
    color("#141518") cam_module(s, board = false);
    color("#2b3a55") ycyl(x_l, z_l, lens_y(s) - 0.3, lens_y(s) + 0.02, lens_r0 - 0.4, 32);   // the glass
    color(C_BAT) battery();
    color("#264d8c") ip_board();
    color(C_RIB) ribbon();
    color("#6b8f71") deck();
    color("#9aa0a6") tripod_nut();
}
module assembled(s = sensor, cover = COVER, finder_on = FINDER, cap_on = CAP, ex = EXPL) {
    color(C_BODY) body();
    translate([0, -ex, 0]) insides(s);
    color(C_TRIM) translate([0, 0, ex]) { ev_knob(); shutter_button(); }
    color("#8b2f2f") translate([0, 0, ex]) power_button();
    if (cover) color(C_BODY) translate([0, -2 * ex, 0]) back_cover();
    if (finder_on) color("#3a3d42") translate([0, -ex, 1.6 * ex]) finder(s);
    if (cap_on) color("#1d1e21") translate([0, ex, 0]) lens_cap();
}

// ------------------------- PART SELECTOR -------------------------
// Printed parts (as they print):
if (PART == "body") body();                                       // print on its bottom (floor down)
else if (PART == "back_cover") translate([0, 0, 0]) rotate([90, 0, 0]) translate([0, -back_t, 0]) back_cover();   // outside face down
else if (PART == "ev_knob") translate([-x_enc, -y_ctl, knob_z0 + knob_h]) rotate([180, 0, 0]) ev_knob();  // top down
else if (PART == "shutter_button") translate([-x_sh, -y_ctl, -(z_ti - fl_t)]) shutter_button();
else if (PART == "power_button") translate([-x_pwr, -y_ctl, -(z_ti - fl_t)]) power_button();
else if (PART == "finder") translate([-x_shoe, 0, 0]) rotate([90, 0, 0]) translate([0, -(y_peep + f_len + 0.75), 0]) finder();   // frame face down
else if (PART == "lens_cap") translate([-x_l, -z_l, y_bar + 1.2]) rotate([-90, 0, 0]) rotate([180, 0, 0]) translate([0, 0, 0]) lens_cap();
// Views:
else if (PART == "assembled") assembled();
else if (PART == "camera_assembled") union() { body(); back_cover(); ev_knob(); shutter_button(); power_button(); finder(); }
else if (PART == "inside") assembled(cover = false, finder_on = false);
else if (PART == "exploded") assembled(ex = 14, finder_on = true);
else if (PART == "none") { }
// Checks (see CAD_QA.md): EMPTY = no overlap; TOUCH = zero volume; MUST COLLIDE = a real overlap on purpose
else if (PART == "chk_pi") intersection() { body(); union() { pi_env(); sd_card(); } }                         // EMPTY
else if (PART == "chk_pi_cover") intersection() { back_cover(); union() { pi_env(); sd_card(); } }             // TOUCH: posts under the board
else if (PART == "chk_module") intersection() { body(); cam_module(); }                                        // TOUCH: the bosses
else if (PART == "chk_module_cm3") intersection() { body(); cam_module("cm3"); }                               // TOUCH: the upgrade fits the same body
else if (PART == "chk_fov") intersection() { union() { body(); finder(); }
    for (s = ["imx219", "cm3"]) translate([x_l, lens_y(s) + 0.05, z_l]) rotate([-90, 0, 0]) cylinder(r1 = lens_r0, r2 = lens_r0 + 60 * tan(fov_half), h = 60, $fn = 48); }   // EMPTY: nothing in the picture
else if (PART == "chk_battery") intersection() { battery(); union() { body(); ip_board(); back_cover(); tripod_nut(); } }   // TOUCH: on its shelf
else if (PART == "chk_ip") intersection() { ip_board(); union() { body(); back_cover(); } }                   // TOUCH: USB-C on the cover, edge at its stop
else if (PART == "chk_usb") intersection() { body(); usb_plug(); }                                             // EMPTY: the plug goes home
else if (PART == "chk_sd") intersection() { body(); for (o = [0, 4, 8, 12]) sd_card(o); }                      // EMPTY: the card comes out
else if (PART == "chk_deck") intersection() { body(); deck(); }                                                // TOUCH: encoder under the top, the boss
else if (PART == "chk_parts") intersection() {                                                                  // EMPTY: the insides clear each other
    union() { deck(); battery(); ip_board(); }
    union() { pi_env(); cam_module(); cam_module("cm3"); ribbon(); tripod_nut(); } }
else if (PART == "chk_ribbon") intersection() { ribbon(); union() { body(); back_cover(); battery(); ip_board(); deck();
    translate([0, 0, 0]) difference() { pi_env(); translate([x_p0 - 1, y_pf - 1, z_p0]) cube([csi_d + 1, 5, pi_w]); }
    cam_module("imx219", false); cam_module("cm3", false); } }                                                  // EMPTY
else if (PART == "chk_caps") intersection() { body(); union() { shutter_button(); power_button(); } }         // TOUCH: flanges under the top
else if (PART == "chk_caps_switch") intersection() { deck(); union() { shutter_button(); power_button(); } }  // TOUCH: resting on the switches
else if (PART == "chk_caps_press") intersection() { deck(); union() { shutter_button(0.3); power_button(0.3); } }   // MUST COLLIDE (2 bodies): pressing reaches the switches
else if (PART == "chk_knob") intersection() { ev_knob(); union() { body(); shutter_button(); deck(); } }       // EMPTY
else if (PART == "chk_cover") intersection() { body(); back_cover(); }                                          // TOUCH
else if (PART == "chk_cover_hold") intersection() { body(); translate([0, -0.5, 0]) back_cover(); }            // MUST COLLIDE: the hooks hold the right end
else if (PART == "chk_cover_parts") intersection() { back_cover(); union() { battery(); ip_board(); deck(); cam_module(); ribbon(); } }   // TOUCH: the USB-C socket
else if (PART == "chk_finder") intersection() { body(); finder(); }                                             // TOUCH: the click sits in its dimple
else if (PART == "chk_finder_click") intersection() { body(); translate([0, -2, 0]) finder(); }               // MUST COLLIDE: the click holds it in
else if (PART == "chk_finder_cm3") intersection() { body(); finder("cm3"); }                                    // TOUCH
else if (PART == "chk_cap") intersection() { body(); lens_cap(); }                                              // MUST COLLIDE (3 bodies): the ribs grip the barrel
else if (PART == "chk_nut") intersection() { tripod_nut(); union() { body(); battery(); ip_board(); cam_module(); cam_module("cm3"); ribbon(); } }   // EMPTY / TOUCH

echo(str("DIGICAM: body ", W, " x ", H, " x ", D, " (+ lens barrel ", y_bar - D, ", grip ", grip_t, "); lens at x ", x_l, " z ", z_l,
    "; window r ", win_r, "; finder frame ", f_frame(sensor), "; knob height ", knob_h));
