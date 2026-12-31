#!/bin/sh
# Some of the building pieces made anew, from tools/sculpt/build.py to the game: sh tools/sculpt/pieces.sh <work folder> wall:3 daub      (a kind, or kind:which of its looks, from 1)
# Blender makes them, they become game/shapes/piece.<kind>.<n>.0.res (kept in assets/models/shapes too: they are our own now, no longer the browser version's), and tools/art/joinery.gd takes them apart anew.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$1"; shift; rm -rf "$W/glb" "$W/res"; mkdir -p "$W/glb" "$W/res"; W=$(cd "$W" && (pwd -W 2>/dev/null || pwd))
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; WANT="$*"; KINDS=$(echo "$WANT" | sed 's/:[0-9,]*//g'); gate 5
"$B" -b --factory-startup -P "$ROOT/tools/sculpt/build.py" -- "$W/build" "$(echo $KINDS | tr ' ' ',')" 2>&1 | grep 'PIECE\|Error\|line '
python tools/sculpt/pieces_glb.py "$W/build" "$W/glb" >/dev/null || exit 1
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/to_shapes.gd" -- "$W/glb" "$W/res" | grep -v '^Godot\|^$'
python - "$W" $WANT <<'P'
import glob, os, shutil, sys
W, *want = sys.argv[1:]
for q in want:
    k, _, some = q.partition(':')
    for f in sorted(glob.glob(f'{W}/res/b{k[0].upper()}{k[1:]}_*.0.res')):
        n = os.path.basename(f).split('.')[0].split('_')[1]
        if some and n not in some.split(','): continue
        for to in ('assets/models/shapes', 'game/shapes'): shutil.copyfile(f, f'{to}/piece.{k}.{int(n) - 1}.0.res')
        print('piece', k, int(n) - 1)
P
"$G" --path game --headless --script "$ROOT/tools/art/joinery.gd" -- $KINDS | grep -v '^Godot\|^$'
