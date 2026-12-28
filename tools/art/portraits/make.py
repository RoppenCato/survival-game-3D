"""The portraits of everybody with a name (game/ui/portrait/<name>.png, 480 by 576): the figure of the game itself, posed and lit (pose.py, in Blender without a window) and drawn over (paint.py), so that
the picture beside the talk is the one who walks there. What they wear is asked of folk.gd (looks.gd); how each holds himself is the table below.
  python tools/art/portraits/make.py <out folder> [name ..] [paint=1 (only the drawing, over the maps kept in <out>/maps)] [k=2 (so many times the finished size)]
After it: import once (engine ... --headless --import)."""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + '/../../..').replace('\\', '/'); MAIN = 'C:/dev/SG 3D'
BLENDER = os.environ.get('BLENDER', 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'); GODOT = next(p for p in (ROOT + '/engine/Godot_v4.8-stable_win64_console.exe', MAIN + '/engine/Godot_v4.8-stable_win64_console.exe') if os.path.exists(p))
WOMEN = 'hallveig jorunn dagny bera halla liv sigrun vigdis gunnhild frida nanna asa'.split()
def who(turn, look, nod, tilt, age, smile, brow, lid=0., high=.55, **k): return dict(turn=turn, look=look, nod=nod, tilt=tilt, age=age, face=dict(smile=smile, brow=brow, lid=lid), high=high, **k)
# turn: the shoulders, degrees to the picture's right; look: the head beyond them; nod: down; tilt: the crown to the right
FOLK = {
    'hallveig': who(24, 10, 2, -3, 1.0, .35, [.55, -.15], .1),                      # leads the blot: old, and sees through you
    'aslak': who(36, -8, 7, 3, 1.2, -.15, [.65, -.40], .1),              # a grief he does not speak of
    'gamli': who(20, 6, 2, 5, 1.1, .80, [.30, .30], .1),                       # an old fisherman who likes company
    'jorunn': who(20, -8, 3, 4, .35, .35, [.05, .30], .10),                           # the salt-wife: a shrewd half smile, nearly straight at you
    'eadric': who(38, -20, -2, 4, .20, .70, [.05, .30], 0),                    # out of the south, an easy smile
    'arnfinn': who(34, -14, 4, 0, .30, -.05, [-.25, -.05], 0),           # a smith with a neck like an ox
    'gorm': who(28, -12, 6, 2, .55, .30, [.45, .35], .35),                     # the broadest of them, and the kindest
    'eyvind': who(18, 18, 4, -4, .35, -.10, [.65, -.15], .1),                       # brows that worry
    'ketil': who(44, -2, -2, -2, .95, .15, [.05, -.15], -.05),                      # past fifty, burnt by the wind
    'thorir': who(42, -28, -3, 5, .35, .65, [.30, .35], .20),                    # a laugh in his eyes, over his shoulder
    'mundi': who(14, 14, -3, -5, 0, .60, [.35, .30], .1),                           # young, freckled
    'ingolf': who(10, 12, 3, 3, .90, .10, [.30, -.20], 0),                          # grown grey
    'hakon': who(42, -4, -3, -2, 0, .10, [-.25, .05], 0),                           # young and straight-browed
    'dagny': who(10, 20, -3, 6, 0, .80, [.30, .25], .1),                       # the young one
    'bera': who(32, -22, -3, -3, .40, -.15, [-.15, .35], 0),                   # nobody's fool
    'halla': who(40, -24, 5, 2, .12, .35, [-.10, .40], -.05),                  # a look that has weighed you
    'liv': who(28, -10, -2, 5, 0, .35, [.30, .30], .15),                         # who laughs
    'sigrun': who(44, 4, 3, 0, .10, -.10, [.25, -.10], 0),                     # who says little
    'vigdis': who(12, 8, 0, 3, .10, .45, [.10, .20], 0),                       # from the fields
    'gunnhild': who(18, 2, 2, -4, .25, .60, [.25, .20], 0),                    # broad and brown
    'frida': who(40, 4, -4, 0, .50, .15, [.05, 0], -.10),                      # her eyes narrowed at the glitter
    'nanna': who(34, -14, 5, -6, 0, .35, [.55, .15], .2),                      # the youngest, eyes too big for her face
    'arnor': who(26, -6, 5, 2, .5, 0, [0, 0], 0, glb='arnor', wear=['body']),      # the smith of the burnt steading: his figure is a piece of its own
    'asa': who(14, 10, 5, -5, .95, .50, [.50, -.20], 0),                       # hollow-cheeked, grey, kind
}
if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a]; kv = dict(a.split('=') for a in sys.argv[1:] if '=' in a); out = os.path.abspath(A[0]).replace('\\', '/'); names = A[1:] or list(FOLK); maps = out + '/maps'; os.makedirs(maps, exist_ok=True); k = float(kv.get('k', 2))
    if 'paint' not in kv:
        subprocess.run([GODOT, '--headless', '--path', ROOT + '/game', '--script', HERE + '/looks.gd', '--', 'quiet=1'], env=dict(os.environ, OUTJ=out + '/looks.json'), capture_output=True, timeout=90); L = {n.split()[-1].lower(): o for n, o in json.load(open(out + '/looks.json')).items()}
        L['arnor'] = dict(wear=['body'], tint={}); J = [{**dict(name=n, woman=n in WOMEN, sink=.020 if n in WOMEN else .006, wear=L[n]['wear'], tint=L[n]['tint'], out=maps, size=[int(480 * k), int(576 * k)]), **FOLK[n]} for n in names]; J, own = [j for j in J if 'glb' not in j], [[j] for j in J if 'glb' in j]
        def run(t): f = '%s/jobs%d.json' % (out, t[0]); json.dump(t[1], open(f, 'w')); return subprocess.run([BLENDER, '-b', '--factory-startup', '-P', HERE + '/pose.py', '--', f], stdout=open('%s/log%d.txt' % (out, t[0]), 'w'), stderr=subprocess.STDOUT, creationflags=0x4000 if os.name == 'nt' else 0)
        with ThreadPoolExecutor(3) as pool: list(pool.map(run, enumerate([q for q in own + [J[i::3] for i in range(3)] if q])))      # three at a time, each with eight threads and out of the way of other work
    sys.path.insert(0, HERE); import paint
    with ThreadPoolExecutor(3) as pool: list(pool.map(lambda n: paint.paint(maps, n, out, dict(woman=n in WOMEN, young=n in WOMEN and FOLK[n]['age'] < .5)), names))
