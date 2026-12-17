// One frame of the digital camera's video (make_digital_video.py sets the state with -D).
// Everything is drawn from ../digital_camera.scad; this file only places the parts for each scene.
include <../digital_camera.scad>
PART = "none";            // the main file draws nothing; the scenes below do

CAP_Y = -1;               // the lens cap pulled forward this far (-1: not shown)
FINDER_Y = 0;             // the finder slid back this far out of the shoe (-1: not shown)
COVER_Y = 0;              // the back cover pulled back this far (-1: not shown)
DIAL = 0;                 // the EV dial's turn (deg)
EV_LIT = [];              // which EV LEDs are lit (0 = -2 ... 4 = +2)
STAT = false;             // the status LED lit
SHUTTER = 0;              // the shutter button pressed (mm)
EX = 0;                   // explode distance (mm)

module led_glow(p, c) color(c) translate([p[0], p[1], H - led_d / 2 + 0.05]) sphere(d = led_d + 0.3, $fn = 24);

module scene() {
    color(C_BODY) body();
    translate([0, -EX, 0]) insides(sensor);
    color(C_TRIM) translate([0, 0, EX]) {
        translate([x_enc, y_ctl, 0]) rotate([0, 0, DIAL]) translate([-x_enc, -y_ctl, 0]) ev_knob();
        shutter_button(SHUTTER);
    }
    color("#8b2f2f") translate([0, 0, EX]) power_button();
    if (COVER_Y >= 0) color(C_BODY) translate([0, -COVER_Y - 2 * EX, 0]) back_cover();
    if (FINDER_Y >= 0) color("#3a3d42") translate([0, -FINDER_Y - EX, 1.6 * EX]) finder(sensor);
    if (CAP_Y >= 0) color("#1d1e21") translate([0, CAP_Y + EX, 0]) lens_cap();
    for (i = EV_LIT) led_glow([x_ev(i), y_ev], i == 2 ? "#7dff7a" : "#ffb84a");   // EV 0 green, the others amber (WIRING.md)
    if (STAT) led_glow([x_stat, y_ctl], "#7dff7a");
}
scene();
