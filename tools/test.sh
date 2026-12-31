#!/bin/sh
# One of the rule tests in game/tests, without a window or a sound:  sh tools/test.sh build_test [arguments]
cd "$(dirname "$0")/.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
N=$1; shift
. tools/gate.sh; gate 6
timeout ${T:-110} "$G" --path game --headless --audio-driver Dummy --script "res://tests/$N.gd" -- "$@" 2>&1 | grep -v '^$\|RIDs of type\|_free_rids\|ObjectDB\|resources still' | awk -v L=${L:-120} '!s[$0]++ && c++ < L; /SCRIPT ERROR/ {n++} END {if (n) print "!! " n " script errors: the test did not run to its end"}'
