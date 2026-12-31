"""KEEP=1 blender -b --factory-startup -P tools/sculpt/walls.py -- <work>/walls : what a wall he builds has round it by itself (Robin, 2026-12-30: "Its so easy to make a building into a square box"): the stones along its foot, the flat stone
before a door, the round posts against a long side; and the planks round a stair's opening in a floor; what closes a wall he has pushed out or in: its cheeks, the boards over it, the sill under it, the beam along its head and the knees that bear it over the ground.
Laid out by game/src/dress.gd. x along the wall, z up, outside toward -y, as in build.py. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv[sys.argv.index('--') + 1:]; sys.argv = ['x', '--', _a[0], 'none']
import build as B
from build import *
from lined import slab
H = 2.9

def foot(seed):
    """a row of field stones, half sunk, large and small, no two alike"""
    r = np.random.RandomState(400 + seed); L = []; x = -1.0
    while x < .93:
        w = r.choice([.20, .27, .36, .48]) * r.uniform(.9, 1.1); w = min(w, 1.02 - x) if x + w > .84 else w; h = min(.33, r.uniform(.17, .25) + w * .16); d = r.uniform(.13, .175)
        L.append(stone((x + w / 2, r.uniform(-.02, .012), h * .16), (w * .53, d, h * .92), .16, 13, 9, 2.7)); x += w
    x = -.9
    while x < .85:
        if r.rand() < .6: s = r.uniform(.06, .10); L.append(stone((x, -.17 - r.uniform(0, .05), .02), (s * 1.3, s, s * .8), .3, 9, 6, 3.0))
        x += r.uniform(.26, .52)
    return L

def step():
    """the flat stone before a door, and a smaller one at each side"""
    return [slab((0, -.12, -.05), .60, .33, .16, 71, .2, deep=.8), stone((.66, -.02, .0), (.16, .13, .15), .3, 10, 7, 3), stone((-.64, .0, .0), (.13, .12, .13), .3, 10, 7, 3)]

def post():
    """a round post against the wall, notched to it, on a stone of its own; its head cut aslant"""
    r = .098; L = [log((0, 0, .02), (0, 0, H - .16), r * 1.05, r * .94, ['#8d7252', '#80664a', '#9a7f5c'], 53, 12, 9, .06, end=ENDW, knots=3)]
    for z in (.62, 2.26): L.append(timber((-.135, -.005, z), (.135, -.005, z), .062, 2 * r + .045, (0, -1, 0), c=OAK, ch=.012, seg=2)); L.append(stud((.0, -r - .026, z), (0, -1, 0), .013, .014, '#c9a878'))
    return L

def cheek(d, n):
    """the side of a bay: boards on end between the old line (y nought) and the wall (y -d); it is clipped to its height by the game"""
    L = []
    for i, (a, b) in enumerate(widths(.055, d - .055, n, 210 + n)): y = -(a + b) / 2; x = (i % 2 - .5) * .016; L.append(plank((x, y, .05), (x, y, H), b - a + .02, .040, (1, 0, 0), seg=5))
    return L + [timber((0, -.03, .055), (0, -d + .03, .055), .11, .085, (0, 0, 1), c=OAK, seg=2), timber((0, -.035, 0), (0, -.035, H), .075, .092, (1, 0, 0), c=OAK, seg=7)]

def roof(d, over):
    """boards over it, each lapping the one below, their ends bound; flat: the game slants it"""
    L = []; e = d + over; n = max(2, round(e / .19)); s = (e + .02) / n
    for i in range(n):
        y0 = .04 - s * i; z = .012 if i % 2 else .0
        L.append(timber((-1.0, y0 - s / 2 - .012, .020 + z), (1.0, y0 - s / 2 - .012, .020 + z), s + .045, .020, (0, -.10, 1), c=OAK, ch=.006, seg=7))
    return L + moulding(-e - .005, .020) + [timber((x, .02, -.018), (x, -e + .03, -.018), .058, .052, (0, 0, 1), c=OAK, seg=2) for x in (-.62, .62)]

def moulding(y, z):
    """the small worked edge along such boards: a rounded list, and a thinner one set back under it"""
    return [timber((-1, y, z), (1, y, z), .026, .034, (0, 0, 1), c=OAK, ch=.010, seg=7), timber((-1, y + .012, z - .025), (1, y + .012, z - .025), .020, .020, (0, 0, 1), c=OAK, ch=.007, seg=7)]

def rim(d, over):
    """the board along the free end of such a roof"""
    e = d + over; return [timber((0, .04, .035), (0, -e - .02, .035), .092, .034, (1, 0, 0), c=OAK, ch=.010, seg=3)]

def lid(d):
    """thin boards from the line of the wall to the pushed one, with a worked list along both, as one sees them from within"""
    L = []; n = 2 if d < .5 else 4
    for i, (a, b) in enumerate(widths(0, d + .05, n, 77 + n)): L.append(plank((-1, -(a + b) / 2, .008 + .004 * (i % 2)), (1, -(a + b) / 2, .008 + .004 * (i % 2)), b - a + .012, .020, (0, 0, 1), c=OAK, seg=6))
    for y, t in ((-.014, .032), (-d + .104, .028)): L += [timber((-1, y, -.012), (1, y, -.012), t, .030, (0, 0, 1), c=OAK, ch=.010, seg=6)]
    return L

def sill(d):
    """the floor carried on to the wall, in the floor's own colour and level with it, and the dark beam it lies on (its shade is in it: the game gives the whole shape the floor's)"""
    L = []; n = 2 if d < .5 else 4
    for i, (a, b) in enumerate(widths(0, d + .05, n, 77 + n)): L.append(plank((-1, -(a + b) / 2, -.012 + .003 * (i % 2)), (1, -(a + b) / 2, -.012 + .003 * (i % 2)), b - a + .012, .036, (0, 0, 1), c=['#927551', '#866a48', '#9a7d58'], seg=6))
    return L + [timber((-1, -d, -.085), (1, -d, -.085), .13, .165, (0, 0, 1), c=['#45321f', '#3f2e1c', '#4b3823'], seg=6)]

def head(): return [timber((-1, 0, 0), (1, 0, 0), .15, .175, (0, -1, 0), c=OAK, seg=6)]
def edge_(): return [timber((-1, 0, 0), (1, 0, 0), .115, .13, (0, -1, 0), c=OAK, seg=6)]

def well():
    """the frame of planks round the opening for a stair: one over the ends of the floor's boards, one before them; nought is the edge, the opening toward -y"""
    return [timber((-1, .052, .014), (1, .052, .014), .034, .155, (0, 1, 0), c=OAK, ch=.010, seg=7), timber((-1, -.012, -.078), (1, -.012, -.078), .170, .030, (0, -1, 0), c=OAK, ch=.008, seg=7)]

def knee(d):
    """a beam's end out under the sill, and the knee that bears it"""
    L = [timber((0, .06, -.235), (0, -d - .10, -.235), .125, .135, (0, 0, 1), c=OAK, ch=.018, seg=3)]
    n = 7; T = np.linspace(0, 1, n); P = [V(0, -.075 - (d - .10) * t ** 1.5, -.74 + .45 * t ** .72) for t in T]
    for i in range(n - 1): D = unit(P[i + 1] - P[i]); L.append(timber(P[i] - D * .012, P[i + 1] + D * .012, .085, .082, V(1, 0, 0), c=OAK, ch=.014, seg=2, caps=i in (0, n - 2)))
    return L

if len(_a) > 1:      # only these
    _out = B.out
    B.out = lambda n, *q: _out(n, *q) if n in _a[1].split(',') else None
for i in range(3): B.out('footRow%d' % i, foot(i), .03, .5, None)
B.out('footStep', step(), .03, .5, None); B.out('wallPost', post(), .03, .5, None)
for d, t in ((.3, '3'), (.6, '6')):
    B.out('bayCheek' + t, cheek(d, 2 if d < .5 else 4), .03, .5, None); B.out('bayRoof' + t, roof(d, .17), .03, .5, None); B.out('bayRim' + t, rim(d, .17), .03, .5, None)
    B.out('bayLid' + t, lid(d), .03, .5, None); B.out('baySill' + t, sill(d), .03, .5, None); B.out('bayKnee' + t, knee(d), .03, .5, None)
B.out('bayHead', head(), .03, .5, None); B.out('bayEdge', edge_(), .03, .5, None); B.out('wellRim', well(), .03, .5, None)
O.save()
