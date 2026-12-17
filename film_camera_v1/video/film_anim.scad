// One frame of the film camera's video (make_film_video.py sets the state with -D).
// Everything is drawn from ../film_camera.scad; this file only places the parts for each scene.
include <../film_camera.scad>
PART = "none";            // the main file draws nothing; the scenes below do

SCENE = "assembled";      // assembled | back | top | mech | speed | exploded
XD = -1;                  // the speed carriage's position (-1: from SPD); between settings while the tab slides
WIND = 0;                 // the wind knob's and the take-up spool's turn (deg)
EX = 0;                   // explode distance (mm)
CUT = false;              // back scene: without the top cover

module turn_y(x, z, a) translate([x, 0, z]) rotate([0, a, 0]) translate([-x, 0, -z]) children();

// the mechanism with the carriage at any xd (the main file's mechanism() takes a setting index)
module mech_at(s1, s2, xd, press, cock) {
    a = lever_for(s1, xd);
    color(C_BLADE1) blade1(s1);
    color(C_BLADE2) blade2(s2);
    color(C_LEVER) trip_lever(a);
    color(C_MECH) carriage_at(xd, a);
    color(C_MECH) seesaw(tooth_for(press));
    color(C_ACCENT) release(press);
    color(C_MECH) cock_drive(cock);
    color(C_MECH) stop_pawl(pawl_for(press));
}
xd_now = XD >= 0 ? XD : dog_xs[SPD];

module knobs() color(C_KNOB) { turn_y(x_tc, z_tc, WIND) wind_knob(); rewind(); }
module finder_parts() { color("#24262a") finder_window(); color(C_EYECUP) eyecup(); finder_lenses(); }

module scene() {
    if (SCENE == "assembled" || SCENE == "speed") {
        color(C_BODY) body();
        color("#24262a") { gate_plate(); divider(); }
        mech_at(S1, S2, xd_now, PRESS, COCK);
        color(C_MECH) { sprocket_at(COCK); turn_y(x_tc, z_tc, WIND) takeup_spool(); }
        color(C_RING) mount_ring();
        color(C_COVER) top_cover();
        knobs();
        finder_parts();
        color(C_COVER) bottom_plate();
        color(C_BODY) door();
        lens_standin();
    }
    else if (SCENE == "back") {
        color(C_BODY) body();
        color("#24262a") gate_plate();
        color(C_MECH) { sprocket_at(COCK); turn_y(x_tc, z_tc, WIND) takeup_spool(); }
        canister(); film();
        color(C_RING) mount_ring(); lens_standin();
        if (!CUT) { color(C_COVER) top_cover(); knobs(); finder_parts(); }
        color(C_ACCENT) release(PRESS);
        color(C_MECH) carriage_at(xd_now, 0);
        color(C_COVER) bottom_plate();
        door_open(DOOR) color(C_BODY) door();
    }
    else if (SCENE == "top") {   // the cover off: the shutter's bay from above
        color(C_BODY) body();
        color("#24262a") { gate_plate(); divider(); }
        mech_at(S1, S2, xd_now, PRESS, COCK);
        springs(S1, S2);
        color(C_MECH) { sprocket_at(COCK); turn_y(x_tc, z_tc, WIND) takeup_spool(); }
        canister(); film();
        color(C_RING) mount_ring(); lens_standin();
    }
    else if (SCENE == "mech") {  // the shutter alone, the gate seen through
        mech_at(S1, S2, xd_now, PRESS, COCK);
        springs(S1, S2);
        color("#3a3d42", 0.35) { gate_plate(); divider(); }
        color(C_MECH) sprocket_at(COCK);
    }
    else if (SCENE == "exploded") {
        e = EX;
        color(C_BODY) body();
        color("#24262a") { gate_plate(); divider(); }
        color(C_BLADE1) blade1(0); color(C_BLADE2) blade2(0);
        translate([0, 0.9 * e, 0]) {
            color(C_LEVER) trip_lever(0);
            color(C_MECH) { carriage_at(dog_xs[SPD], 0); seesaw(0); stop_pawl(0); }
            color(C_ACCENT) release(0);
        }
        translate([0, -0.9 * e, 0]) color(C_MECH) cock_drive(180);
        translate([0, -1.6 * e, 0]) color(C_COVER) bottom_plate();
        translate([0, 0.6 * e, 0]) color(C_MECH) { sprocket(); takeup_spool(); }
        translate([0, 1.7 * e, 0]) {
            color(C_COVER) top_cover();
            translate([0, 0, 1.1 * e]) { color("#24262a") finder_window(); translate([0, 0, -0.5 * e]) color("#a9c8dc", 0.55) ob_lens(); }
            translate([0, 0, -1.4 * e]) { color(C_EYECUP) eyecup(); translate([0, 0, 0.6 * e]) color("#a9c8dc", 0.55) ep_lens(); }
        }
        translate([0, 2.5 * e, 0]) knobs();
        translate([0, 0, -1.2 * e]) color(C_BODY) door();
        translate([0, 0, 0.7 * e]) color(C_RING) mount_ring();
        translate([0, 0, 1.6 * e]) lens_standin();
    }
}

rotate([90, 0, 0]) mirror([1, 0, 0]) scene();   // as VIEW = true: y up, the front facing -Y
