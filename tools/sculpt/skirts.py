"""blender -b --factory-startup -P tools/sculpt/skirts.py -- <work>/skirts : what covers the legs under a floor (Robin, 2026-12-30: "some building pieces that fit well as wall panel for when you build those floors with legs").
x along the floor's edge from -1 to 1, z up with the floor at nought, the outside toward -y. Each hangs from just under the floor down to 5.6 m: game/src/skirts.gd lays out as much of one as there is room for, and the ground hides its foot.
  skirtA boards on end, skirtB lying slabs, skirtC wattle, skirtD crossed laths, all between posts of their own; skirtS dry stone, one face of it (the game turns it round for the other). Two of each, so that no two side by side are alike.
Every part has a number (in the paint's fourth byte and u), and <work>/skirts.parts.json says what each is: [role, number in it]. Brought in by tools/sculpt/skirts.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
TOP, BOT = -.045, -5.6
def pole(a, b, r1, r2, c=['#8d7252', '#80664a', '#9a7f5c'], **q): return log(a, b, r1, r2, c, None, 8, None, .06, end=ENDW, **q)      # as in build.py
FILL, LONG, HEAD, RAIL, LEFT, RIGHT, STONE, CORE = range(8)      # as in game/src/skirts.gd
SAID = {}
def lay(name, parts, vox=.03, k=.62):
    """parts: [(role, number, [what it is made of])]"""
    L = []; SAID[name] = []
    for i, (role, g, q) in enumerate(parts):
        s = join(q) if isinstance(q, list) else q
        if s.n is None: s.normals()
        L.append((len(s.p), i)); SAID[name].append([role, g]); parts[i] = s
    s = join(parts); ao(s, vox, k, None); no = np.repeat([i for _, i in L], [n for n, _ in L]); s.w = no % 256 / 255.0 + 1e-4; s.uv = np.stack([no // 256 / 255.0, np.zeros(len(no))], 1); O.add(name, s)
def frame_(seed, head=True):
    """its two posts, and the rail along its head"""
    L = [(LEFT if x < 0 else RIGHT, 0, [timber((x, -.034, BOT), (x, -.034, TOP), .13, .078, seed=seed + x, seg=15)]) for x in (-1, 1)]
    if head: L.append((HEAD, 0, [timber((-.95, -.030, TOP - .055), (.95, -.030, TOP - .055), .11, .056, seed=seed + 5, seg=5)] + pegs([(-.86, TOP - .055), (.86, TOP - .055)], -.057)))
    return L
for v in range(2):
    # boards on end, nailed to rails
    r = np.random.RandomState(700 + v); L = []
    for i, (a, b) in enumerate(widths(-.945, .945, 8, 710 + v, .28)):
        x = (a + b) / 2; y = -.017 - .012 * (i % 2); L.append((FILL, i, [plank((x, y, BOT), (x, y, TOP - .02), b - a + .022, .026, seg=13, knots=3)] + [stud((x + s * (b - a) * .24, y - .012, z + r.uniform(-.012, .012)), (0, -1, 0), .0085, .008, '#4a4a4c') for z in (-.72, -2.2, -3.7, -5.1) for s in (-1, 1)]))
    lay('skirtA%d' % v, L + frame_(720 + v * 9))
    # slabs, the round side out, some of the bast on them
    L = []; z = TOP - .012; i = 0
    while z > BOT:
        h = r.uniform(.165, .235); c = PINE[r.randint(4)]; q = log((-.965, .006 + r.uniform(-.004, .004), z - h / 2), (.965, .006 + r.uniform(-.004, .004), z - h / 2 + r.uniform(-.006, .006)), h * .53, h * .51, c, 730 + v * 60 + i, 11, 7, .035, end=ENDW, knots=1 + r.randint(3), up=(0, -1, 0), squeeze=.60 * .2 / h)
        k = ss(.52, .66, noise(q.p[:, 0] * 1.1 + i * 3.7, q.p[:, 2] * 9, q.p[:, 1] * 5)) * .75; q.c = lerp(q.c, hx('#7d5b3e') * (.8 + .4 * noise(q.p[:, 0] * 6, q.p[:, 1] * 30, q.p[:, 2] * 30))[:, None], k[:, None]); L.append((LONG, i, [q])); z -= h * .965; i += 1
    lay('skirtB%d' % v, L + frame_(740 + v * 9, False))
    # wattle: hazel rods in and out between stakes, a little light between them
    L = []; d = 2 / 7
    for i in range(7): x = -1 + (i + .5) * d; L.append((FILL, i, [pole((x + r.uniform(-.015, .015), -.020, BOT), (x + r.uniform(-.02, .02), -.020, TOP - .02), .023, .020)]))
    z = TOP - .10; j = 0
    while z > BOT:
        h = r.uniform(.017, .024); X = np.linspace(-.975, .975, 22); am = .028 * (1 if j % 2 else -1); c0 = hx(['#8a6b46', '#7a5e3f', '#9c7c53', '#6d5539', '#a08259'][r.randint(5)]) * r.uniform(.9, 1.15); w0 = r.uniform(0, 6)
        L.append((LONG, j, [tube([V(x, -.020 + am * math.cos((x + 1) / d * math.pi - math.pi / 2), z + .007 * math.sin(x * 4 + w0)) for x in X], [h, h * .85], 5, 21, lambda t, A, p, c=c0: c * (.78 + .44 * noise(t * 30 + j, np.cos(A) * 2))[:, None])])); z -= h * 2.25 + r.uniform(0, .008); j += 1
    lay('skirtC%d' % v, L + frame_(760 + v * 9), .02)
    # laths laid crosswise, one layer over the other
    L = []; j = 0; step = .272
    for s in (1, -1):
        c = TOP + .97 + step * .4
        while c - .97 > BOT - 1.9:
            a, b = V(-.97, -.012 - .020 * (s > 0), c - .97 * s), V(.97, -.012 - .020 * (s > 0), c + .97 * s); lo, hi = (a, b) if a[2] < b[2] else (b, a); D = hi - lo
            t = min(1.0, (TOP - .03 - lo[2]) / D[2])
            if t > .04 and hi[2] > BOT + .3: L.append((LONG, j * 2 + (s < 0), [plank(lo, lo + D * t, .058 + r.uniform(-.005, .005), .018, c=PINE, knots=0, seg=5)])); j += 1
            c -= step
    lay('skirtD%d' % v, L + frame_(780 + v * 9), .02)
# dry stone in rough courses. Where one ends the next goes on, stone between stone: the courses and how far each reaches past the end are the same in all of them
R0 = np.random.RandomState(811); BANDS = []; z = -.026
while z > BOT: h = R0.uniform(.155, .275); BANDS.append((z - h, z, (1 if len(BANDS) % 2 else -1) * R0.uniform(.055, .125))); z -= h
for v in range(2):
    r = np.random.RandomState(820 + v); L = []; n = 0
    for i, (lo, hi, o) in enumerate(BANDS):
        E = [-1 + o]; end = 1 + o
        while end - E[-1] > .50: E.append(E[-1] + min(r.uniform(.19, .47), end - E[-1] - .20))
        E.append(end)
        for j, (a, b) in enumerate(zip(E[:-1], E[1:])):
            m = (lo + hi) / 2; split_ = hi - lo > .20 and 0 < j < len(E) - 2 and r.rand() < .34; cut = lo + (hi - lo) * r.uniform(.36, .64)
            for (c, d) in ([(lo, cut), (cut, hi)] if split_ else [(lo, hi)]):
                lean = r.uniform(-.012, .012); deep = .132 if i else .138; y = -.128 + r.uniform(-.012, .010); dz = 0 if i == 0 else r.uniform(-.008, .008)
                q = ashlar(((a + b) / 2, y, (c + d) / 2 + dz), ((b - a) / 2 * 1.035, deep, (d - c) / 2 * 1.05), 8300 + v * 900 + n, ROCK, 4 if (b - a) * (d - c) > .07 or i == 0 else 3, .45 if i == 0 else .28, 3, back=(0, 1, 0) if i else None); n += 1
                if i == 0: q.p[:, 2] = np.minimum(q.p[:, 2], -.024)
                L.append((STONE, i * 4 + (1 if j == 0 else 2 if j == len(E) - 2 else 0), [q]))
    L.append((CORE, 0, [board((0, -.185, BOT), (0, -.185, -.09), 1.9, .03, (0, -1, 0), ['#332e2a'], None, 1, end='#332e2a')]))
    lay('skirtS%d' % v, L, .035, .8)
O.save(); json.dump(SAID, open(STEM + '.parts.json', 'w'))
