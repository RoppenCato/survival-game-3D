"""blender -b --factory-startup -P tools/sculpt/bags.py -- <work>/bags : what he hangs on himself (Robin, 2026-12-29: more bags, equipped beside what he wears): a belt pouch drawn shut with a cord, a sack sewn of
sailcloth, a merchant's bag between two bows of wood (as those found at Hedeby), and the necklace that lies lost in the cave. They stand on the ground, their face toward -y. ONLY=a,b makes only those."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
G = borrow('ch1gear', KIT, ['H', 'nz', 'lathed', 'bagged', 'iron'])
O = Set(sys.argv[sys.argv.index('--') + 1])
def add(name, make, far=.24):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(180, int(len(s.f) * far)), k=.55, ground=None)
def folds(prof, n, deep, c0, c1, seed, sq=(1, 1), sides=72, face=None):
    """turned round z, its cloth gathered into n folds the nearer it comes to the neck; prof: (how wide, how high, how deep the folds)"""
    P, C = np.zeros((len(prof), sides, 3)), np.zeros((len(prof), sides, 3)); A = np.arange(sides) / sides * 6.283185
    for i, (r, z, k) in enumerate(prof):
        w = np.cos(A * n + 1.3 * noise(np.cos(A) * 1.7 + seed, np.sin(A) * 1.7, z * 3)) ; q = r * (1 + deep * k * w + .05 * (noise(np.cos(A) * 2.2, np.sin(A) * 2.2 + seed, z * 16) - .5))
        P[i] = np.stack([np.cos(A) * q * sq[0], np.sin(A) * q * sq[1], np.full(sides, z)], 1); s = np.clip(.52 + .46 * k * w + .5 * (noise(np.cos(A) * 5, np.sin(A) * 5 + seed, z * 40) - .5), 0, 1); C[i] = lerp(hx(c0), hx(c1), s[:, None])
    return loft(P, C, -Z_, Z_, hx(c0))
def ringof(r, z, w, c, sq=(1, 1), turns=1, a0=0., rise=0.):
    t = np.linspace(0, 6.2832 * turns, 40 * turns); return cord([(math.cos(a + a0) * r * sq[0], math.sin(a + a0) * r * sq[1], z + rise * a / 6.2832) for a in t], w, c)
def ball(c, r, col, sq=1.): return lathe([(.0005, -r * sq)] + [(r * math.sin(a), -r * sq * math.cos(a)) for a in np.linspace(.35, 2.79, 7)] + [(.0005, r * sq)], 14, col, c)

def pouch():
    s = [folds([(.030, .000, 0), (.062, .003, .1), (.082, .022, .2), (.086, .052, .3), (.074, .086, .5), (.050, .112, .8), (.033, .124, 1), (.036, .134, 1), (.052, .152, 1), (.058, .164, 1), (.050, .162, 1), (.030, .138, .6)], 11, .16, '#6b4226', '#a8703f', 3, (1, .72))]
    s += [ringof(.0345, .127, .0036, '#d8c08e', (1, .74), 2, 0, .006), cord([(.026, -.018, .128), (.050, -.046, .112), (.056, -.058, .082), (.050, -.064, .058)], .0032, '#d8c08e'), cord([(.018, -.022, .128), (.030, -.052, .108), (.030, -.066, .078), (.022, -.070, .050)], .0032, '#cdb47f')]
    s += [ball((.050, -.064, .053), .0075, '#b48d49'), ball((.022, -.070, .045), .0075, '#b48d49')]
    s += [cord([(-.060 + .0045 * math.sin(i * 1.57), -.050 - .012 * math.sin(i / 14 * 3.14), .030 + .0018 * i) for i in range(15)], .0014, '#e2cfa0')]
    return s
def clothsack():
    s = [folds([(.080, .000, 0), (.150, .006, .08), (.186, .050, .12), (.190, .130, .16), (.172, .220, .24), (.128, .292, .55), (.070, .332, 1), (.048, .346, 1), (.056, .362, 1), (.092, .392, 1), (.104, .410, 1), (.088, .406, 1), (.044, .362, .6)], 13, .15, '#a8936a', '#e0d0a8', 9, (1, .80))]
    s += [ringof(.052, .347, .0062, '#8a6a3c', (1, .82), 3, .4, .0075), cord([(.040, -.030, .352), (.078, -.070, .336), (.094, -.112, .292), (.088, -.140, .240)], .0056, '#8a6a3c'), cord([(.030, -.036, .352), (.052, -.082, .322), (.056, -.124, .268), (.044, -.146, .206)], .0056, '#96753f')]
    s += [sheet(np.array([[V(lerp(-.105, -.018, u), -(.800 * .190 + .0035) * math.sqrt(max(0, 1 - (lerp(-.105, -.018, u) / .196) ** 2)) - .002, lerp(.085, .175, v)) for v in np.linspace(0, 1, 6)] for u in np.linspace(0, 1, 7)]), np.tile(hx('#9b4a34'), (7, 6, 1)))]      # a patch out of the striped cloth
    return s
def handlebag():
    lea, dark = '#6e4329', '#3f2517'; n, m = 23, 40; A = np.arange(m) / m * 6.283185; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); sg = lambda v, p: np.sign(v) * np.abs(v) ** p
    for i, t in enumerate(np.linspace(0, 1, n)):
        w = .172 * (1 + .10 * math.sin(t * 3.0)) * (.86 + .14 * ss(0, .10, t)); d = lerp(.066, .017, ss(.12, 1, t)) * (.72 + .28 * ss(0, .10, t)); z = .235 * t; b = .006 * noise(np.cos(A) * 2, np.sin(A) * 2, t * 5)
        P[i] = np.stack([sg(np.cos(A), .55) * w, sg(np.sin(A), .80) * (d + b), np.full(m, z) - .012 * (1 - t) * np.cos(A) ** 2 * 0], 1); C[i] = lerp(hx(lea), hx('#94603a'), np.clip(.35 + .9 * (noise(np.cos(A) * 4, np.sin(A) * 3, t * 9) - .35), 0, 1)[:, None]) * (1 if t > .02 else .7)
    s = [loft(P, C, -Z_, Z_, hx(dark))]
    for y in (-.026, .026):      # the bows: ash wood, each with a hand's hole and three loops of thong down to the leather
        arc = [(lerp(-.196, .196, u), y, .262 + .085 * max(0., math.sin(u * 3.1416)) ** .8) for u in np.linspace(0, 1, 25)]; s += [cord(arc, .0125, '#c9a066'), cord([(-.200, y, .256), (.200, y, .256)], .0115, '#b98d55')]
        s += [ball((sx * .203, y, .257), .0165, '#a67c49') for sx in (-1, 1)]
        for x in (-.135, -.045, .045, .135): s += [cord([(x - .010, y * .7, .222), (x - .010, y * 1.5, .262), (x, y, .273), (x + .010, y * .4, .262), (x + .010, y * .7, .222)], .0042, dark)]
    for x in (-.118, .118): s += [cord([(x + .004 * math.sin(k * 1.57), -(.071 - .030 * k / 14), .020 + .013 * k) for k in range(15)], .0019, '#d9c69a')]
    s += [ball((0, -.050, .118), .015, '#b48d49', .8)]
    return s
def necklace():
    """beads of amber, glass and silver on a thong, a small hammer hanging from it"""
    s, col = [], ['#d08a2c', '#e0a23c', '#3f6f8f', '#d8dad6', '#c07a26', '#7f9f6a', '#e0a23c', '#d8dad6', '#a8452e']; at = lambda a: V(math.sin(a) * .100, 0, .128 - math.cos(a) * .118 * (1 if abs(a) < 1.6 else .92)); T = np.linspace(-2.75, 2.75, 60)
    s += [cord([at(a) for a in T], .0026, '#4a3320')]
    for i, a in enumerate(np.linspace(-2.25, 2.25, 25)):
        if abs(a) < .10: continue
        r = lerp(.0120, .0068, abs(a) / 2.25) * (1 if i % 2 else .82); s += [ball(tuple(at(a)), r, col[(i * 5) % 9], .92)]
    z = .010; sv = '#dfe1dc'; s += [ringof(.0075, 0, .0022, sv).move(rot(math.pi / 2), (0, 0, z - .005)), log((0, 0, z - .012), (0, 0, z - .050), .0062, .0066, sv, 4, 8, 4, .01), log((-.026, 0, z - .056), (.026, 0, z - .056), .0098, .0098, sv, 5, 8, 6, .01), ball((0, -.0085, z - .056), .0052, '#a8452e', .7)]
    return s
add('beltPouch', pouch); add('clothSack', clothsack); add('handleBag', handlebag); add('necklace', necklace, .4)
O.save()
