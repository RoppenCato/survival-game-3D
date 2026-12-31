"""blender -b --factory-startup -P tools/sculpt/city_pale.py -- <work>/city_pale [names] : a town's wall of pointed logs, for towns too small for one of stone (Floyd, for Angus, GD, 2026-12-31; tools/world/grow_town.py sets it round a town).
Lengths of three metres that stand upright on falling ground, their middle over x = 0, the outer side to -y; a gate four and a half metres wide under a guard's floor with a roof of its own, its two leaves laid open into the town."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_volumes import *
def rowed(name, kind, f): r = Row(name); r['kind'] = kind; f(r); keep(r)
def pales(x0, x1, z, y, seed, dip=.9, r=.125):
    """logs side by side, each with a point hewn to it, none quite as tall, as thick or as straight as the next"""
    R = rs(seed); L = []; x = x0; far = far_()
    while x < x1 - .02:
        d = min(x1 - x, 2 * r * R.uniform(.86, 1.16)); d = x1 - x if x1 - x - d < .12 else d; q = d / 2; h = z + R.uniform(-.16, .14); a = V(x + q, y + R.uniform(-.02, .02), 0); lean = V(R.uniform(-.012, .012), R.uniform(-.014, .014), 0); k = hx(['#8a7a64', '#7a6a55', '#94836c', '#6f604d', '#857158'][R.randint(5)]) * R.uniform(.88, 1.08); n = 8 if not far else 5
        zs = np.array([-dip, .0, h * .35, h * .7, h - .34, h - .04, h]) if not far else np.array([-dip, h - .34, h]); w = np.array([1.05, 1.03, 1., .98, .96, .16, .02]) if not far else np.array([1.03, .97, .03]); T = np.arange(n) / n * 6.2832 + R.uniform(0, 1); P = np.array([[a + lean * zz + V(math.cos(t) * q * u, math.sin(t) * r * u, zz) for t in T] for zz, u in zip(zs, w)])
        C = np.array([[k * (.80 + .20 * abs(math.sin(j * 2.1 + i * .3 + seed))) * (.72 if zz < .15 else 1.) for j in range(n)] for i, zz in enumerate(zs)]); C[-2:] = hx('#c2a176') * R.uniform(.85, 1.05); F = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(zs) - 1) for j in range(n)]
        s = Skin(P.reshape(-1, 3), np.array([t for f in F for t in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))])); s.c = np.clip(C, 0, 1).reshape(-1, 3); L.append(s); x += d
    return L
def length(seed, z=3.3):
    c = TIMB['grey'] if 'grey' in TIMB else OAKG; L = pales(-1.5, 1.5, z, 0, seed)
    if not far_(): L += [bars([(-1.52, .17, h) for h in (1.05, 2.35)], [(1.52, .17, h) for h in (1.05, 2.35)], .13, .11, (0, 1, 0), c, seed + 5, 4, grain=1)] + [cord([V(x + .09 * math.cos(t), .17 + .10 * math.sin(t), h) for t in np.linspace(0, 6.4, 9)], .014) for x in (-1.0, .1, 1.1) for h in (1.05, 2.35)]
    return L
for i, s in enumerate((6101, 6111, 6121)): both('city_pale_%d' % (i + 1), lambda: length(s, (3.3, 3.2, 3.4)[i]), .06, None); rowed('city_pale_%d' % (i + 1), 'pale', lambda r: r.wall(-1.5, 0, 1.5, 0, .16, -1., 3.2))
def gate():
    h, d, z, c = 2.35, 2.7, 3.35, TIMB['dark']; P = [(x, y) for x in (-h, h) for y in (-.25, d - .25)]; m = d / 2 - .25; e = d / 2; far = far_()
    L = [bars([(x, y, -1.) for x, y in P], [(x, y, z + 2.2) for x, y in P], .30, .30, (0, 1, 0), c, 6201, 6, ch=.04, grain=2), bars([(-h - .5, y, z) for y in (-.25, d - .25)], [(h + .5, y, z) for y in (-.25, d - .25)], .28, .30, Z_, c, 6202, 6, grain=2), bars([(x, -.6, z + .02) for x in (-h, h)], [(x, d + .1, z + .02) for x in (-h, h)], .24, .26, Z_, c, 6203, 5, grain=2)]
    L.append(quadz(-h, h, -.45, d - .1, z + .17, '#7a6046')); L.append(joists(-h, h, -.35, d - .15, z + .06, 6204, 'dark', gap=.5, h=.14))
    A = [(s * h, y, z - .95) for s in (1, -1) for y in (-.25, d - .25)]; B = [(s * (h - .85), y, z - .12) for s in (1, -1) for y in (-.25, d - .25)]; L.append(bars(A, B, .16, .17, (0, 1, 0), c, 6205, 3, grain=1))
    for y, sg in ((-.25, 1), (d - .25, -1)): L.append(planks(PL_(y - sg * .02, sg), -h, h, z + .12, flat_top(z + 1.12), [], 6210 + sg, 'brown', batten=False, double=True))
    for x, sg in ((-h, 1), (h, -1)): L.append(planks(SD_(-x, -sg), -.25, d - .25, z + .12, flat_top(z + 1.12), [], 6214 + sg, 'brown', batten=False, double=True))
    if not far: L.append(bars([(-h, y, z + 1.17) for y in (-.25, d - .25)], [(h, y, z + 1.17) for y in (-.25, d - .25)], .20, .09, Z_, c, 6218, 4, grain=1))
    roof = turned([q for q in roofed(e + .10, -h - .1, h + .1, z + 2.15, 1.25, 6220, 'shake', over=.45, wood='dark', horns=True, plait=True) if q is not None])
    for q in roof: q.p = q.p + V(0, m, 0)
    L += roof
    for s in (1, -1):          # its leaves, open into the town along the way
        at = lambda u, zz, hh, s=s: np.stack(np.broadcast_arrays(np.asarray(s * (h - .20)) - s * np.asarray(hh, float), .05 + np.asarray(u, float), np.asarray(zz, float)), -1)
        L.append(planks(at, 0., 2.15, .10, flat_top(2.95), [], 6230 + s, 'oak', batten=False, double=True)); L.append(bars([at(.05, q, .07) for q in (.55, 1.5, 2.45)], [at(2.1, q, .07) for q in (.55, 1.5, 2.45)], .15, .06, nrm(at), OAKG, 6234 + s, 3, grain=1))
    return [k for k in L if k is not None]
both('city_paleGate_1', gate, .08, None)
rowed('city_paleGate_1', 'pale', lambda r: [r.wall(s * 2.35, -.4, s * 2.35, 2.6, .20, -1., 5.6) for s in (1, -1)])
O.save()
