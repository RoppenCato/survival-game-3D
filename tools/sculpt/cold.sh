#!/bin/sh
# Skuggaby and the cold land, from script to game: sh tools/sculpt/cold.sh <set> <work> [name,name ..]     (sets: town, things, nature)
# Blender makes near and far, they become the game's packed shapes in assets/models/shapes and are laid in game/shapes; what the game needs to know of the houses goes to assets/models/cold_buildings.json.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$2"; mkdir -p "$W"
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
rm -rf "$W/glb" "$W/res"; mkdir -p "$W/glb" "$W/res"
KEEP=1 "$B" -b --factory-startup -P "$ROOT/tools/sculpt/cold_$1.py" -- "$W/cold$1" $3 2>&1 | grep -v '^Blender\|^$\|^Read\|quit' || true
if [ -n "$3" ]; then python tools/sculpt/pieces_glb.py "$W/cold$1" "$W/glb" $(echo "$3" | tr ',' ' ') >/dev/null || exit 1; else python tools/sculpt/pieces_glb.py "$W/cold$1" "$W/glb" >/dev/null || exit 1; fi
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/to_shapes.gd" -- "$W/glb" "$W/res" | grep -v '^SHAPE\|^Godot\|^$'
python tools/sculpt/cold_lay.py "$W" "$1" "$3"
