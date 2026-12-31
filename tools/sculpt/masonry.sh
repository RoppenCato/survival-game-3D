#!/bin/sh
# What he builds in stone, from its script to the game: sh tools/sculpt/masonry.sh <work folder> [masonry.wall0 ..]      (only those are packed anew)
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$1"; shift; mkdir -p "$W"; W=$(cd "$W" && (pwd -W 2>/dev/null || pwd))
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; gate 5
"$B" -b --factory-startup -P "$ROOT/tools/sculpt/masonry.py" -- "$W/masonry" 2>&1 | grep 'Error\|line '
timeout 100 "$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/masonry.gd" -- "$W/masonry" "$@" 2>&1 | grep -v '^Godot\|^$'
