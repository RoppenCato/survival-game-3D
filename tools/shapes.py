"""Puts Murray, AD's own shapes (assets/models/shapes, from tools/sculpt) into the game over the exported ones. Then the trees get their twigs again
(tools/export/twigs.gd), or they keep their leaves in winter. Run again after every tools/export:   python tools/shapes.py
Only some, by name:   python tools/shapes.py shield,shieldPainted      (a second; the trees are left alone unless one is among them)"""
import json, os, shutil, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src, dst, lst = R + '/assets/models/shapes', R + '/game/shapes', R + '/game/data/home/shapes.json'
new = json.load(open(src + '/new.json', encoding='utf8')); some = sys.argv[1].split(',') if len(sys.argv) > 1 else None
if some: new = {k: new[k] for k in some}
raw = open(lst, encoding='utf8').read()
old = json.loads(raw)
n = 0
for f in sorted(os.listdir(src)):
    if f.endswith('.res') and (not some or f.rsplit('.', 2)[0] in some):
        shutil.copyfile(src + '/' + f, dst + '/' + f); n += 1
added = [k for k in new if k not in old]
old.update(new)
json.dump(old, open(lst, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, separators=(',', ':') if '\n' not in raw.strip() else None, indent=None if '\n' not in raw.strip() else 0)
print(n, 'shapes copied;', len(new), 'in the list, new:', ', '.join(added))
sys.path.insert(0, R + '/tools/sculpt')
from plain_pack import old as stale      # the plain shapes far off are made out of these ones
late = stale()
if late: print('their plain shapes far off are older than they are: sh tools/sculpt/plain.sh <work folder> (%s)' % ', '.join(late[:6] + ['...'] * (len(late) > 6)))
if some and not any(old[k]['mat'] == 'tree' or k.startswith(('bush_', 'berryBush_', 'dwarfBirch_', 'city_climb_', 'city_flowerBox_', 'flowerBed_', 'flower_')) for k in some): sys.exit()      # nothing with twigs
main = R.split('/.claude/')[0].split('\\.claude\\')[0]
subprocess.run([main + '/engine/Godot_v4.8-stable_win64_console.exe', '--path', R + '/game', '--headless', '--script', R + '/tools/export/twigs.gd'], check=True)
