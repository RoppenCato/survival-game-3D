"""The portraits of everybody with a name (game/ui/portrait/<name>.png, 480 by 576): the figure of the game itself, posed and lit (pose.py, in Blender without a window) and drawn over (paint.py), so that
the picture beside the talk is the one who walks there. What they wear is asked of folk.gd (looks.gd); how each holds himself is the table below.
  python tools/art/portraits/make.py <out folder> [name ..] [paint=1 (only the drawing, over the maps kept in <out>/maps)] [k=2 (so many times the finished size)]
After it: import once (engine ... --headless --import)."""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + '/../../..').replace('\\', '/'); MAIN = 'C:/dev/SG 3D'
BLENDER = os.environ.get('BLENDER', 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'); GODOT = next(p for p in (ROOT + '/engine/Godot_v4.8-stable_win64_console.exe', MAIN + '/engine/Godot_v4.8-stable_win64_console.exe') if os.path.exists(p))
WOMEN = 'hallveig jorunn dagny bera halla liv sigrun vigdis gunnhild frida nanna asa eadgyth gyda estrid bodil wulfrun grima snaefrid ulfhild bergljot asgerd oddny'.split()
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
    'butcher': who(24, -10, 3, 4, .45, .75, [.35, .35], .12),              # the one who comes to his home (Bruce, 2027-01-01; LORE? no name yet): broad, well fed, glad to see you
    'asa': who(14, 10, 5, -5, .95, .50, [.50, -.20], 0),                       # hollow-cheeked, grey, kind
    # the south and the north: those of whom the book has a page (game/text/waters.json, about), with everybody's heads and their own clothes, in the north without the furs
    'onund': who(30, -12, -2, 0, .7, .15, [-.10, -.10], .1), 'eadgyth': who(22, -6, -3, 2, .8, -.10, [.10, -.10], .05), 'toste': who(36, -10, 3, 0, .5, -.35, [-.35, -.10], 0), 'ubbe': who(14, 4, 2, -2, .8, .10, [.30, 0], .3),
    'osric': who(26, 6, 4, 4, .7, .65, [.35, .20], .1), 'gyda': who(18, -8, 0, 5, .5, .45, [-.10, .40], 0), 'skjalm': who(40, -24, 2, 3, .35, .50, [.10, .35], .15), 'estrid': who(30, -14, 6, -3, .4, .20, [-.15, .30], .1),
    'bodil': who(16, 6, 0, 4, .35, .75, [.30, .30], .1), 'palne': who(24, 8, 8, -2, .6, -.45, [.50, -.20], .2), 'alfric': who(34, -10, 6, 5, 1.0, .30, [.60, -.10], .25), 'godwin': who(20, -4, 2, 3, .5, -.20, [.60, -.20], -.1),
    'tyge': who(38, -16, 3, 4, 1.2, .20, [.10, .40], .1), 'wulfrun': who(28, -10, -3, 0, .8, -.20, [-.30, -.10], 0), 'cenred': who(22, 8, 3, 4, .9, .70, [.40, .20], .1), 'asser': who(32, -8, 5, 0, .5, -.30, [.40, -.30], .15),
    'frode': who(42, -26, 1, 4, .4, .60, [-.10, .40], .2), 'hemming': who(34, -10, -6, -2, .45, .25, [-.30, .10], .05), 'grima': who(18, 4, 0, 3, 1.1, .40, [.40, .10], .05), 'olvir': who(26, -12, 2, 4, .9, .80, [.30, .30], .2),
    'snaefrid': who(36, -18, -2, 0, 0, .15, [0, .10], -.05), 'skeggi': who(28, -16, -6, 3, .4, .20, [.35, .10], 0), 'bard': who(12, 14, 3, -4, .5, .20, [.50, -.10], .3), 'ulfhild': who(38, -16, 2, -3, .2, .30, [-.20, .10], 0),
    'bergljot': who(20, 6, 3, 5, .5, .80, [.35, .30], .15), 'asgerd': who(30, -20, 5, 3, .45, .30, [-.10, .35], .1), 'eilif': who(40, -6, 4, 0, .7, -.10, [.10, -.05], .25), 'oddny': who(24, -12, 1, 4, .35, .50, [.15, .35], .05),
}
# he is not one of folk.gd's: what he wears is the line given to Fig.person
HIM = dict(wear=['head_butcher', 'head_butcher_hair', 'shirtBroad', 'shirtBroad_trim', 'forearms', 'apronHide', 'apronHide_trim', 'trousers', 'boots'], tint=dict(shirtBroad='d6c8a8', shirtBroad_trim='d9ccae', trousers='6a5a4a'))
if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a]; kv = dict(a.split('=') for a in sys.argv[1:] if '=' in a); out = os.path.abspath(A[0]).replace('\\', '/'); names = A[1:] or list(FOLK); maps = out + '/maps'; os.makedirs(maps, exist_ok=True); k = float(kv.get('k', 2))
    if 'paint' not in kv:
        subprocess.run([GODOT, '--headless', '--path', ROOT + '/game', '--script', HERE + '/looks.gd', '--', 'quiet=1'], env=dict(os.environ, OUTJ=out + '/looks.json'), capture_output=True, timeout=90); L = {n.split()[-1].lower(): o for n, o in json.load(open(out + '/looks.json')).items()}
        L['arnor'] = dict(wear=['body'], tint={}); L['butcher'] = HIM; J = [{**dict(name=n, woman=n in WOMEN, sink=.020 if n in WOMEN else .006, wear=L[n]['wear'], tint=L[n]['tint'], out=maps, size=[int(480 * k), int(576 * k)]), **FOLK[n]} for n in names]; J, own = [j for j in J if 'glb' not in j], [[j] for j in J if 'glb' in j]
        def run(t): f = '%s/jobs%d.json' % (out, t[0]); json.dump(t[1], open(f, 'w')); return subprocess.run([BLENDER, '-b', '--factory-startup', '-P', HERE + '/pose.py', '--', f], stdout=open('%s/log%d.txt' % (out, t[0]), 'w'), stderr=subprocess.STDOUT, creationflags=0x4000 if os.name == 'nt' else 0)
        with ThreadPoolExecutor(3) as pool: list(pool.map(run, enumerate([q for q in own + [J[i::3] for i in range(3)] if q])))      # three at a time, each with eight threads and out of the way of other work
    sys.path.insert(0, HERE); import paint
    with ThreadPoolExecutor(3) as pool: list(pool.map(lambda n: paint.paint(maps, n, out, dict(woman=n in WOMEN, young=n in WOMEN and FOLK[n]['age'] < .5)), names))
