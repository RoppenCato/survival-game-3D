#!/bin/sh
# Runs the game from the command line with what stands after it as its own arguments; each message once:  tools/run.sh shot=C:/out.png eye=80,3,0 yaw=1
# Works from any worktree (the engine is not in git: it is found in the main folder). The window opens beyond the edge of the screen (SEE=1 to see it).
cd "$(dirname "$0")/.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
[ -f game/.godot/global_script_class_cache.cfg ] || "$G" --path game --headless --import >/dev/null 2>&1
AT="--position -6000,-6000"; [ -n "$SEE" ] && AT=
timeout ${T:-60} "$G" --path game --resolution ${W:-1600}x${H:-900} $AT ${GODOT:-} -- quiet=1 "$@" 2>&1 | grep -v '^$' | grep -v 'RIDs of type\|_free_rids\|WASAPI\|audio_driver_wasapi' | cut -c1-320 | awk '!s[$0]++' | head -${L:-70}
