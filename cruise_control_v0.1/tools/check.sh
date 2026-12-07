#!/bin/sh
# Interference checks for cruise_control.scad. Each check renders an intersection() of two parts:
#   empty   = no overlap ("top level object is empty")
#   touch   = parts only touch (zero-volume result)
#   collide = must overlap (a deliberate stop)
# Usage (from the project folder): sh tools/check.sh [extra -D settings...]   (19 checks, about 12-15 minutes)
# On Windows set OPENSCAD to openscad.com (e.g. "/c/Program Files/OpenSCAD/openscad.com").
OPENSCAD=${OPENSCAD:-openscad}
TMP=${TMPDIR:-${TEMP:-/tmp}}
fail=0
run() {
    name=$1; want=$2; shift 2
    out="$TMP/cc_$name.stl"; rm -f "$out"
    log=$("$OPENSCAD" -o "$out" -D "PART=\"$name\"" "$@" cruise_control.scad 2>&1)
    if echo "$log" | grep -q "ERROR\|WARNING:"; then echo "$log" | grep "ERROR\|WARNING:"; fi
    if echo "$log" | grep -q "top level object is empty"; then got=empty
    else got=$(python3 tools/stl_volume.py "$out" 2>/dev/null || python tools/stl_volume.py "$out"); fi
    case "$got" in
        empty) res=empty ;;
        0.000*|-0.000*) res=touch ;;
        *) res="collide ($got mm3)" ;;
    esac
    ok=FAIL
    case "$want" in
        empty) [ "$res" = empty ] && ok=ok ;;
        touch) { [ "$res" = touch ] || [ "$res" = empty ]; } && ok=ok ;;
        collide) case "$res" in collide*) ok=ok ;; esac ;;
    esac
    [ $ok = FAIL ] && fail=1
    printf '%-20s want %-8s got %-24s %s\n' "$name" "$want" "$res" "$ok"
}
run check_off          empty "$@"
run check_sweep        empty "$@"
run check_follower     touch "$@"
run check_plunger      empty "$@"
run check_bush         empty "$@"
run check_on_magnet    touch "$@"
run check_magnet_fit   empty "$@"
run check_button       touch "$@"
run check_hood         touch "$@"
run check_hood_sweep   empty "$@"
run check_grip         empty "$@"
run check_housing      empty "$@"
run check_brake        empty "$@"
run check_off_stop     collide "$@"
run check_on_stop      collide "$@"
run check_cam_bear     collide "$@"
run check_button_bear  collide "$@"
run check_on_pad_reach collide "$@"
run check_screw_key    collide "$@"
exit $fail
