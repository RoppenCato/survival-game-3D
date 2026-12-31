#!/bin/sh
# The plain far shapes of what is built, and the sheet with their pictures (tools/sculpt/plain.py): sh tools/sculpt/plain.sh <work folder>      (some six minutes)
# After a house, a wall or a stone has been made anew: they are made out of the shapes in game/shapes (`python tools/sculpt/plain_pack.py old` names those that have changed since). Always all of them, for they share one sheet: game/shapes/plain.res.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); mkdir -p "$1" && W=$(cd "$1" && (pwd -W 2>/dev/null || pwd)) || exit 1
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"; rm -rf "$W/bin" "$W/far" "$W/out"; mkdir -p "$W/bin" "$W/far" "$W/out"
T=280 L=900 LIGHT=1 GODOT="--headless" sh tools/run.sh water=south bot=flat_dump out="$W/bin" most=270 > "$W/dump.txt" 2>&1; [ -f "$W/bin/kinds.json" ] || { tail -20 "$W/dump.txt"; exit 1; }
python tools/sculpt/plain_pack.py names "$W/bin" > "$W/names.txt" || exit 1; . tools/gate.sh; gate 5
P=""; for i in 0 1; do "$B" -b --factory-startup --python-exit-code 1 -P tools/sculpt/plain.py -- "$W/bin" "$W/far" "$W/names.txt" $i/2 > "$W/plain$i.txt" 2>&1 & P="$P $!"; done
for p in $P; do wait $p || { tail -8 "$W"/plain[01].txt; exit 1; }; done; grep -h "^PLAIN" "$W"/plain[01].txt
python tools/sculpt/plain_pack.py "$W/far" "$W/out" || exit 1
for n in $(python -c "import json,os; print(' '.join(json.load(open('game/shapes/plain.json'))) if os.path.exists('game/shapes/plain.json') else '')"); do rm -f "game/shapes/$n.far.res"; done
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/plain_res.gd" -- "$W/out" "$ROOT/game/shapes" | grep PLAIN; cp "$W/out/plain.json" game/shapes/plain.json
