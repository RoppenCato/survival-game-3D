#!/bin/sh
# Skuggaby and the cold land, from script to game: sh tools/sculpt/cold.sh <set> <work> [name,name ..]     (sets: town, things, nature)
# Blender makes near and far, they become the game's packed shapes in assets/models/shapes and are laid in game/shapes; what the game needs to know of the houses goes to assets/models/cold_buildings.json.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$2"; mkdir -p "$W"
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; gate 5      # one Blender at a time, and only when there is room (tools/gate.sh)
rm -rf "$W/glb" "$W/res"; mkdir -p "$W/glb" "$W/res"
KEEP=1 "$B" -b --factory-startup -P "$ROOT/tools/sculpt/cold_$1.py" -- "$W/cold$1" $3 2>&1 | grep -v '^Blender\|^$\|^Read\|quit'
N=$(python tools/sculpt/cold_lay.py names "$W/cold$1.json" "$3"); [ -n "$N" ] || exit 1
python tools/sculpt/pieces_glb.py "$W/cold$1" "$W/glb" $N >/dev/null || exit 1
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/to_shapes.gd" -- "$W/glb" "$W/res" | grep -v '^SHAPE\|^Godot\|^$'
python tools/sculpt/cold_lay.py "$W" "$1" "$(echo $N | tr ' ' ',')"
rm -rf "$W/glb" "$W/res"
