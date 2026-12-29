#!/bin/sh
# The cave's own things out of their scripts (tools/sculpt/cave_*.py) into the game:   sh tools/world/cave_shapes.sh drips|lies|life [name,name]      (and the open land's small beasts, tools/sculpt/critters.py:   sh tools/world/cave_shapes.sh critters)
# They go to assets/models/shapes and game/shapes as cave_<name>.<0 near, 1 further off>.res; game/src/cave_dress.gd loads them by name, no list knows them.
cd "$(dirname "$0")/../.." || exit 1
R=$(pwd -W 2>/dev/null || pwd); G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
W=$R/build/raw/cave_shapes; mkdir -p "$W"; rm -rf "$W/glb"
P="$R/tools/sculpt/cave_$1.py"; [ -f "$P" ] || P="$R/tools/sculpt/$1.py"
. tools/gate.sh; gate 5
ONLY=$2 "$B" -b --factory-startup -P "$P" -- "$W/$1" 2>&1 | grep "PIECE\|Error\|error\|line \|SAVED" 
python tools/sculpt/pieces_glb.py "$W/$1" "$W/glb" > /dev/null || exit 1
"$G" --path game --headless --audio-driver Dummy --script "$R/tools/art/to_shapes.gd" -- "$W/glb" "$R/assets/models/shapes" 2>&1 | grep -c "SHAPE"
for f in "$W"/glb/*.glb; do n=$(basename "$f" .glb); cp assets/models/shapes/$n.*.res game/shapes/; done
