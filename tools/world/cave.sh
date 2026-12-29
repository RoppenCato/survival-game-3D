#!/bin/sh
# The old cave anew out of its description (assets/world/cave.json): sh tools/world/cave.sh     (quick: hardly any light, for trying a lay-out); CAVE=cave_north sh tools/world/cave.sh the north's
cd "$(dirname "$0")/../.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
node --max-old-space-size=8000 tools/world/cave.js "$@" && "$G" --path game --headless --script "$(pwd -W 2>/dev/null || pwd)/tools/export/cave.gd" -- "$(pwd -W 2>/dev/null || pwd)/build/raw/${CAVE:-cave}" 2>&1 | grep "cave:\|ERROR"
[ "${CAVE:-cave}" = cave ] && "$G" --path game --headless --script "$(pwd -W 2>/dev/null || pwd)/tools/export/cave_ground.gd" -- res://data/cave.res 2>&1 | grep "cave:\|ERROR: c"      # where its spiders go about
