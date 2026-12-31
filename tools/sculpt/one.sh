#!/bin/sh
# One small set of our own things, from its script to the game: sh tools/sculpt/one.sh <script without .py> <work folder> [name,name: only these]      (leanto)
# Blender makes near and far, they become the game's packed shapes in assets/models/shapes, their rows go into new.json, and tools/shapes.py lays them in game/shapes.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$2"; mkdir -p "$W/glb" "$W/res"; W=$(cd "$W" && (pwd -W 2>/dev/null || pwd))
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; gate 5
"$B" -b --factory-startup -P "$ROOT/tools/sculpt/$1.py" -- "$W/$1" $3 2>&1 | grep -v '^Blender\|^$\|^Read\|quit'
N=$(python -c "import json,sys; print(' '.join(json.load(open(sys.argv[1]))))" "$W/$1.json"); [ -n "$N" ] || exit 1
python tools/sculpt/pieces_glb.py "$W/$1" "$W/glb" $N >/dev/null || exit 1
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/to_shapes.gd" -- "$W/glb" "$W/res" | grep -v '^Godot\|^$'
python - "$W" "$1" <<'P'
import json, shutil, sys, os
W, n = sys.argv[1:]; J = json.load(open(f'{W}/{n}.json')); f = 'assets/models/shapes/new.json'; new = json.load(open(f, encoding='utf8'))
for k, d in J.items():
    new[k] = {'mat': 'thing', **new.get(k, {}), 'box': d['box'], 'n': len(d['lods'])}
    for r in os.listdir(W + '/res'):
        if r.rsplit('.', 2)[0] == k: shutil.copyfile(f'{W}/res/{r}', f'assets/models/shapes/{r}')
    print(k, d['box'], [(l['v'], l['t']) for l in d['lods']])
json.dump(new, open(f, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=0)
P
python tools/shapes.py "$(echo $N | tr ' ' ',')"
