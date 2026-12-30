#!/bin/sh
# The panels under a floor, from their script to the game: sh tools/sculpt/skirts.sh <work folder>
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$1"; mkdir -p "$W"; W=$(cd "$W" && (pwd -W 2>/dev/null || pwd))
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; gate 5
"$B" -b --factory-startup -P "$ROOT/tools/sculpt/skirts.py" -- "$W/skirts" 2>&1 | grep 'PIECE\|Error\|line '
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/skirts.gd" -- "$W/skirts" | grep -v '^Godot\|^$'
