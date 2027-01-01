"""Shapes made out of others, put in the list of shapes and into the game:   python tools/sculpt/cut_line.py [stall_cloth]
cut_line.gd (as it is): the washing lines cut in two; stall_cloth.gd: the cloths over the market stalls."""
import json, os, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
main = R.replace('\\', '/').split('/.claude/')[0]
said = subprocess.run([main + '/engine/Godot_v4.8-stable_win64_console.exe', '--path', R + '/game', '--headless', '--script', R + '/tools/sculpt/%s.gd' % (sys.argv[1] if len(sys.argv) > 1 else 'cut_line')], capture_output=True, text=True, encoding='utf8').stdout
print(said)
new = json.loads(next(l for l in said.splitlines() if l.startswith('LIST '))[5:])
at = R + '/assets/models/shapes/new.json'
raw = open(at, encoding='utf8').read()
old = json.loads(raw)
old.update(new)
json.dump(old, open(at, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=0)
subprocess.run([sys.executable, R + '/tools/shapes.py', ','.join(new)], check=True)
