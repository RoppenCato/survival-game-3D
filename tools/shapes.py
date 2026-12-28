"""Puts Murray, AD's own shapes (assets/models/shapes, from tools/sculpt) into the game over the exported ones. Then the trees get their twigs again
(tools/export/twigs.gd), or they keep their leaves in winter. Run again after every tools/export:   python tools/shapes.py"""
import json, os, shutil, subprocess
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src, dst, lst = R + '/assets/models/shapes', R + '/game/shapes', R + '/game/data/home/shapes.json'
new = json.load(open(src + '/new.json', encoding='utf8'))
raw = open(lst, encoding='utf8').read()
old = json.loads(raw)
n = 0
for f in sorted(os.listdir(src)):
    if f.endswith('.res'):
        shutil.copyfile(src + '/' + f, dst + '/' + f); n += 1
added = [k for k in new if k not in old]
old.update(new)
json.dump(old, open(lst, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, separators=(',', ':') if '\n' not in raw.strip() else None, indent=None if '\n' not in raw.strip() else 0)
print(n, 'shapes copied;', len(new), 'in the list, new:', ', '.join(added))
main = R.split('/.claude/')[0].split('\\.claude\\')[0]
subprocess.run([main + '/engine/Godot_v4.8-stable_win64_console.exe', '--path', R + '/game', '--headless', '--script', R + '/tools/export/twigs.gd'], check=True)
