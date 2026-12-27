#!/bin/sh
# Runs the game from the command line with what stands after it as its own arguments; each message once:  tools/run.sh shot=C:/out.png eye=80,3,0 yaw=1
cd "$(dirname "$0")/.." && timeout ${T:-60} engine/Godot_v4.8-stable_win64_console.exe --path game --resolution ${W:-1600}x${H:-900} ${GODOT:-} -- "$@" 2>&1 | grep -v '^$' | cut -c1-320 | awk '!s[$0]++' | head -${L:-70}
