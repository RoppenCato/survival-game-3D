#!/bin/sh
# The cave anew out of the 2D project's bake: sh tools/export/cave.sh
cd "$(dirname "$0")/../.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
node tools/export/cave.js && "$G" --path game --headless --script "$(pwd -W 2>/dev/null || pwd)/tools/export/cave.gd" -- "$(pwd -W 2>/dev/null || pwd)/build/raw/cave" 2>&1 | grep "cave:\|ERROR"
