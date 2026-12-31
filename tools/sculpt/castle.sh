#!/bin/sh
# One of the castle's sets, or some pieces of it, from script to game: sh tools/sculpt/castle.sh <script without .py> <work folder> [name,name]      (city_hoard, city_towers, city_keeps, city_castle, city_walls)
# As one.sh, with names: only those are made anew. Rows of data go into assets/models/city_buildings.json by the script itself.
cd "$(dirname "$0")/../.." || exit 1; ROOT=$(pwd -W 2>/dev/null || pwd); W="$2"; mkdir -p "$W/glb" "$W/res"; W=$(cd "$W" && (pwd -W 2>/dev/null || pwd))
G="C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe"; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
. tools/gate.sh; gate 5; rm -f "$W/res/"*
"$B" -b --factory-startup --python-exit-code 1 -P "$ROOT/tools/sculpt/$1.py" -- "$W/$1" $3 > "$W/log.txt" 2>&1 || { tail -25 "$W/log.txt"; exit 1; }
grep -v '^Blender\|^$\|^Read\|quit' "$W/log.txt"
# (a house made anew has its roof as a shape of its own beside it, <name>_<cover>: that comes along unasked, or the town is laid with a roof nobody has)
N=$(python -c "import json,sys; J=list(json.load(open(sys.argv[1]))); n=[q for q in sys.argv[2].split(',') if q]; print(' '.join(k for k in J if not n or k in n or any(k.startswith(q+'_') for q in n)))" "$W/$1.json" "$3"); [ -n "$N" ] || exit 1
rm -f "$W/glb/"*; python tools/sculpt/pieces_glb.py "$W/$1" "$W/glb" $N >/dev/null || exit 1
"$G" --path game --headless --audio-driver Dummy --script "$ROOT/tools/art/to_shapes.gd" -- "$W/glb" "$W/res" | grep -v '^Godot\|^$'
python - "$W" "$1" "$N" <<'P'
import json, shutil, sys, os
W, n, N = sys.argv[1:]; J = json.load(open(f'{W}/{n}.json')); f = 'assets/models/shapes/new.json'; new = json.load(open(f, encoding='utf8'))
for k in N.split():
    d = J[k]; new[k] = {**new.get(k, {}), 'box': d['box'], 'mat': new.get(k, {}).get('mat', 'thing'), 'n': len(d['lods'])}
    for r in os.listdir(W + '/res'):
        if r.split('.')[0] == k: shutil.copyfile(f'{W}/res/{r}', f'assets/models/shapes/{r}')
    print(k, d['box'], [(l['v'], l['t']) for l in d['lods']])
json.dump(new, open(f, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=0)
P
python tools/shapes.py "$(echo $N | tr ' ' ',')"
