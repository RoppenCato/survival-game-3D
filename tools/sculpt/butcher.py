"""blender -b --factory-startup -P tools/sculpt/butcher.py -- <work>/butcher : what the butcher at his home works with, and what comes of it (Bruce, 2027-01-01), with Murray, AD's kit.
hookBeam, smokeHut, knifeRack, knifeRackIron; smokedHam, sausage, sausagePot, feastRoast; and hangBoar, hangDeer, hangWolf: the game's own beasts, their skins bent on their own bones (carcass.py).
Things stand on the ground, z 0, their front toward -y (the game's +z). A beast has 0,0,0 where the hook bears it.      sh tools/sculpt/one.sh butcher <work> [names]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
from lines import barked, grained, slivers
S_ = borrow('smithy', KIT, ['GLOWS', 'TAU', 'glede', 'coals', 'STONES'])
D_ = borrow('dishes', KIT, ['ball', 'lump', 'leaf', 'bowl'])
TAU, GLOWS, lump, leaf, pea = S_.TAU, S_.GLOWS, D_.lump, D_.leaf, D_.ball
OUT_ = Set(sys.argv[sys.argv.index('--') + 1])
NAMES = sys.argv[sys.argv.index('--') + 2:]
CORD_ = '#b89a68'


def add(name, make, k=.55, ground=0, far=.22, vox=None, plain=None, thin=None):
    if (NAMES and name not in NAMES[0].split(',')) or not want(name): return
    s = join([q for q in make() if q is not None])
    if s.n is None: s.normals()
    s.w = np.where(s.w == GLOWS, GLOWS, 0.)
    n = thin or max(200, int(len(s.f) * (far if plain is None else .16)))
    if plain is not None:
        q = join([q for q in plain() if q is not None])
        if k: ao(q, vox, k, ground)
        q.w = np.where(q.w == GLOWS, GLOWS, 0.)
        n = evened(far_of(q, n), q)
    OUT_.put(name, s, n, vox, k, ground)


def evened(f, s, r=.045):
    """a far shape's corners get the mean colour of the near one's skin round them, not that of its nearest corner: a board's corners lie in its dark edges"""
    from mathutils.kdtree import KDTree
    a, b, c = s.p[s.f[:, 0]], s.p[s.f[:, 1]], s.p[s.f[:, 2]]
    A = np.linalg.norm(np.cross(b - a, c - a), axis=1)
    R = np.random.RandomState(5)
    k = R.choice(len(A), 60000, p=A / A.sum())
    u = np.sqrt(R.rand(len(k)))[:, None]; v = R.rand(len(k))[:, None]
    mix = lambda Q: Q[s.f[k, 0]] * (1 - u) + Q[s.f[k, 1]] * u * (1 - v) + Q[s.f[k, 2]] * u * v
    P, N, C = mix(s.p), mix(s.n), mix(s.c)
    N /= np.linalg.norm(N, axis=1)[:, None] + 1e-9
    t = KDTree(len(P))
    flat = V(1, 1, .14)        # far up and down, so that the boards, whose middle corners are gone, are not as dark all over as at their foot
    for i, p in enumerate(P): t.insert(p * flat, i)
    t.balance()
    if f.n is None: f.normals()
    for i in range(len(f.p)):
        if f.w[i] == GLOWS: continue
        L = np.array([j for _, j, _ in t.find_range(f.p[i] * flat, r)], int)
        L = L[N[L] @ f.n[i] > .6] if len(L) else L
        if len(L) > 3: f.c[i] = np.minimum(C[L].mean(0) * 1.08, 1)
    return f


def forged(P, r, sides=8, seg=18, tint='#50535a', bright=.0):
    """iron under the hammer: dark scale, worn bright where hands and weight go"""
    def paint(t, a, p):
        n = noise(p[:, 0] * 50, p[:, 1] * 50, p[:, 2] * 50)
        return lerp(hx(tint), hx('#a9adb0'), np.clip(n * .5 - .1 + bright, 0, 1)[:, None]) * (.8 + .3 * n)[:, None]
    return tube([V(*p) for p in P], r, sides, seg, paint, cap=True)


def around_(c, r, n, rad, z0=0., z1=0., col=CORD_):
    """cord wound n times round something upright at c"""
    T = np.linspace(0, TAU * n, int(14 * n) + 1)
    return cord([(c[0] + math.cos(t) * r, c[1] + math.sin(t) * r, c[2] + lerp(z0, z1, t / (TAU * n))) for t in T], rad, col)


# ---------------------------------------------------------------- where the beasts hang

HOOKS = (-.81, -.27, .27, .81)      # along the beam
SEAT = 2.20                         # how high over the ground the stick between a beast's hocks lies in the hook


def hook_beam():
    """two forked posts set in the ground with stones about their feet, a stout barked beam in the forks, four iron hooks on rope"""
    L = []
    bz = 2.43
    for s in (-1, 1):
        x = s * 1.13
        post = log((x, 0, -.30), (x - s * .01, 0, 2.28), .088, .076, c=hx('#7b6148'), seed=5 + s, sides=16, seg=14, knots=3, peel=.55)
        L += [post, barked(post, 70, 7 + s)]
        for d in (-1, 1):      # the fork, as the tree grew it
            L.append(log((x - s * .01, d * .012, 2.18), (x - s * .01 + s * .01, d * .125, 2.62 + .03 * d), .060, .046, c=hx('#7b6148'), seed=20 + s * 3 + d, sides=12, seg=5, peel=.5))
        for d in (-1, 1):      # a strut before and behind, let into the post and pegged
            L.append(log((x + s * .02, d * .56, -.16), (x, d * .055, 1.16), .050, .042, c=hx('#86694c'), seed=30 + s * 3 + d, sides=11, seg=6, peel=.7))
            L.append(log((x - s * .03, d * .10, 1.06), (x + s * .11, d * .10, 1.07), .013, .013, c=hx('#c3a37a'), sides=7, seg=1, bark=0))
        R = np.random.RandomState(40 + s)
        for i in range(8):
            a = i / 8 * TAU + .2
            L.append(cobble((x + math.cos(a) * .165, math.sin(a) * .165, .030), (R.uniform(.062, .088), R.uniform(.055, .075), R.uniform(.045, .065)), int(i + 50 * (s + 2)), ['#928b84', '#857f7a', '#9d958a'], moss=.35))
        L += [cord([(x + dx + .01 * math.sin(k), math.cos(k / 13 * TAU) * .112, bz - .045 + math.sin(k / 13 * TAU) * .135) for k in range(14)], .011, CORD_) for dx in (-.045, -.020, .006)]
    beam = log((-1.32, 0, bz), (1.32, 0, bz + .01), .086, .080, c=hx('#876b4f'), seed=3, sides=18, seg=16, knots=4, peel=.65, bend=-.012)
    L += [beam, barked(beam, 130, 3, (1, 0, 0)), disc((-1.321, 0, bz), (-1, 0, 0), .078, 3), disc((1.321, 0, bz + .01), (1, 0, 0), .073, 5)]
    for i, x in enumerate(HOOKS):
        for dx in (-.014, .008): L.append(cord([(x + dx, math.cos(k / 14 * TAU) * .094, bz + math.sin(k / 14 * TAU) * .095) for k in range(15)], .0085, CORD_))      # two turns about the beam, and the eye of the hook in them
        L.append(tube([V(x + math.cos(t) * .020, 0, bz - .113 + math.sin(t) * .020) for t in np.linspace(0, TAU, 15)], [.0065], 7, 20, lambda t, a, p: hx('#4d5056') * (.8 + .4 * noise(p[:, 0] * 90, p[:, 2] * 90, 1))[:, None]))
        z = SEAT
        L.append(forged([(x, 0, bz - .130), (x + .002, 0, z + .070), (x + .002, .024, z + .030), (x, .030, z + .008), (x, .016, z - .012), (x, -.006, z - .014), (x, -.027, z + .002), (x, -.036, z + .030), (x, -.046, z + .046)], [.0075, .0080, .0090, .0095, .0095, .0095, .0085, .0065, .0020], 9, 30, bright=.12))
    return L


# ---------------------------------------------------------------- hams and sausages

def ham(c, k=1.0, yaw=0., seed=1, cut=False, col=('#4a2415', '#8a4a26')):
    """a smoked ham hanging by its shank from c: c is where its cord is tied, the round of it below"""
    f = Field((-.13, -.11, -.40), (.13, .11, .02), .0065)
    f.ell((.004, 0, -.262), (.088, .066, .104))
    f.ell((-.022, .004, -.205), (.064, .054, .085), .03)
    f.chain([(-.012, 0, -.17), (-.004, 0, -.10), (0, 0, -.040)], [.048, .030, .019], .035)
    f.push(lambda X, Y, Z: .006 * (noise(X * 22 + seed, Y * 22, Z * 13) - .5))
    if cut: f.d = np.maximum(f.d, -Z_cut(f) - .300).astype(F)
    m = f.mesh(1500)
    m.normals()
    p = m.p
    n = fbm(p[:, 0] * 17 + seed, p[:, 1] * 17, p[:, 2] * 9)
    m.c = lerp(hx(col[0]), hx(col[1]), ss(.30, .72, n)[:, None]) * (1 + .22 * np.clip(m.n[:, 2], -.4, 1))[:, None]
    bone = log((0, 0, -.055), (.002, 0, .004), .0125, .0150, c=hx('#d8c39a'), sides=9, seg=3, bark=.02, end='#e8d9b6')
    L = [m, bone, around_((0, 0, -.036), .0225, 3, .0042, -.007, .007)]
    M = rot(0, 0, yaw)
    for q in L: q.p = q.p * k @ M.T + np.array(c, float); q.n = None; q.normals()
    return L


def Z_cut(f): return np.broadcast_to(f.ax[2][None, None, :], f.d.shape)


def links(P, r, seed=0, n=3, sides=14, col=('#7a3020', '#a85334')):
    """a string of sausages along P, pinched and tied between each two: P a path, n links"""
    K = 26 * n
    t = np.linspace(0, 1, K + 1)
    u = (t * n) % 1.0
    u[-1] = 1.0
    fat = np.clip(np.sin(np.pi * np.clip(u, 0, 1)), 0, 1) ** .34
    rr = np.maximum(r * fat, r * .16)
    def paint(T, a, p):
        g, s = noise(p[:, 0] * 46 + seed, p[:, 1] * 46, p[:, 2] * 46), noise(p[:, 0] * 150 + seed, p[:, 1] * 150, p[:, 2] * 150)
        c = lerp(hx(col[0]), hx(col[1]), np.clip(g * 1.3 - .1, 0, 1)[:, None])
        end = np.minimum((T * n) % 1, 1 - (T * n) % 1)
        return lerp(c, hx('#d99a72'), (ss(.66, .78, s) * .65)[:, None]) * (.62 + .38 * ss(.0, .12, end))[:, None]
    L = [tube(P, rr, sides, K, paint, cap=True)]
    Q = np.array([spline(np.array(P, float), i / n) for i in range(n + 1)])
    for i, q in enumerate(Q):
        d = unit(spline(np.array(P, float), min(1, i / n + .01)) - spline(np.array(P, float), max(0, i / n - .01)))
        s = unit(np.cross(d, V(.13, .2, 1)))
        w = np.cross(d, s)
        L.append(cord([q + (s * math.cos(k / 5 * TAU) + w * math.sin(k / 5 * TAU)) * r * .24 + d * (k / 11 - .5) * r * .22 for k in range(12)], r * .085, '#d9c694'))
        if i in (0, n): L.append(tube([q, q + d * (1 if i else -1) * r * .45 + V(0, 0, r * .1), q + d * (1 if i else -1) * r * .8], [r * .15, r * .11, r * .14], 7, 4, hx(col[1]) * .8, cap=True))
    return L


# ---------------------------------------------------------------- the smoking house

W = .75                    # half its breadth and depth, without the eaves
FOOT = .27                 # how high the stones go
PEAK, FALL = 2.215, .66    # the underside of the roof at the ridge, and how far it falls for a metre aside
DOOR = (-.30, .30, 1.50)   # from, to, how high
GAP = 1.90                # over this the front gable is open to the smoke
FLOOR = .115               # of beaten earth, over the grass
OPEN = .42                 # how far the door stands open, radians


def under(x): return PEAK - FALL * np.abs(x)


def sooty(q):
    """what hangs or stands in the smoke"""
    q.c = lerp(q.c, hx('#1d1612'), .72)
    return q


def smoke_hut(near=True):
    cracks = slivers if near else lambda *a, **k: None      # the far shape takes its colours from the nearest corner: no cracks among them
    L = []
    R = np.random.RandomState(11)
    # the foot: field stones in two courses, a flat one at the door
    for c, (z, h) in enumerate(((.055, .088), (.195, .078))):
        for side in range(4):
            at = -W - .02
            while at < W - .02:
                w = R.uniform(.17, .29)
                w = min(w, W + .04 - at) if W + .04 - at > .12 else W + .04 - at
                m = at + w / 2
                x, y = ((m, -W), (W, m), (-m, W), (-W, -m))[side]
                at += w
                if side == 0 and DOOR[0] - .05 < x < DOOR[1] + .05: continue
                r = (w * .54, .115, h) if side in (0, 2) else (.115, w * .54, h)
                L.append(cobble((x, y, z + R.uniform(-.008, .008)), r, int(R.randint(9999)), ['#8f8a82', '#7d7872', '#a19a8d', '#86827c'], 12, 8, 3.6, moss=.45 if c else .25))
    L.append(ashlar((0, -W - .05, .075), (.33, .19, .065), 77, '#98928a', 6, moss=.15))
    # four corner posts, the plate and the sill
    for x in (-1, 1):
        for y in (-1, 1): L.append(sooty(board((x * (W - .05), y * (W - .05), FOOT - .06), (x * (W - .05), y * (W - .05), under(W - .05) - .02), .095, .095, (0, 1, 0), DARK, seed=int(60 + x * 2 + y), seg=7)))
        L.append(board((x * (W - .01), -W + .02, FOOT + .010), (x * (W - .01), W - .02, FOOT + .010), .085, .10, (x, 0, 0), DARK, seg=6, seed=70 + x))
    for y in (-1, 1):
        if y > 0: L.append(board((-W + .02, y * (W - .01), FOOT + .010), (W - .02, y * (W - .01), FOOT + .010), .085, .10, (0, y, 0), DARK, seg=6, seed=75))
        else: L += [board((a, -W + .01, FOOT + .010), (b, -W + .01, FOOT + .010), .085, .10, (0, -1, 0), DARK, seg=3, seed=76 + i) for i, (a, b) in enumerate(((-W + .02, DOOR[0] - .01), (DOOR[1] + .01, W - .02)))]
    # the walls: upright riven boards, every other one laid over the joint of its neighbours
    def wall(side):
        """boards on one side: 0 the front, 1 the right, 2 the back, 3 the left"""
        n = 9
        e = np.linspace(-W - .01, W + .01, n + 1)
        for i in range(n):
            m, w = (e[i] + e[i + 1]) / 2, e[i + 1] - e[i]
            over = i % 2
            off = W + (.046 if over else .022)
            z0, z1 = FOOT + R.uniform(-.050, -.020), under(W) - .01
            if side in (0, 2):
                z1 = under(m) - .015
                if side == 0:
                    z1 = min(z1, GAP)
                    if DOOR[0] - .02 < m < DOOR[1] + .02: z0 = DOOR[2] + .055
            a = [(m, -off), (off, m), (m, off), (-off, m)][side]
            tone = PL if R.rand() < .55 else GREY
            L.append(board((a[0], a[1], z0), (a[0] + R.uniform(-.006, .006) * (side in (0, 2)), a[1], z1), w * (1.14 if over else 1.02), .024, [(0, -1, 0), (1, 0, 0), (0, 1, 0), (-1, 0, 0)][side], tone, int(R.randint(9999)), 7, .010, dirt=.55))
    n0 = len(L)
    for side in range(4): wall(side)
    L.append(cracks(join(L[n0:]), 420, lambda p, N: Z_, (.12, .55), (.004, .010), (.48, .72), 31, lambda p, N: np.abs(N[:, 2]) < .5, light=.25))      # the grain, and where the boards have split
    # within: dark with smoke. One box of soot, open at the door and at the gap
    dark = lambda p: lerp(hx('#1b1512'), hx('#33261d'), noise(p[:, 0] * 9, p[:, 1] * 9, p[:, 2] * 5)[:, None])
    i = W - .055      # well in from the boards, so that the far shape does not take its dark for theirs
    def pane(P, n):
        q = sheet_flat(P)
        if (q.n @ np.array(n, float)).mean() < 0: q.f = q.f[:, ::-1]; q.normals()
        q.c = dark(q.p)
        L.append(q)
    def sheet_flat(P):
        a, b = np.meshgrid(np.linspace(0, 1, 7), np.linspace(0, 1, 9), indexing='ij')
        P = np.array(P, float)
        q = (P[0] * (1 - a)[..., None] + P[1] * a[..., None]) * (1 - b)[..., None] + (P[3] * (1 - a)[..., None] + P[2] * a[..., None]) * b[..., None]
        j, k = np.meshgrid(np.arange(6), np.arange(8), indexing='ij')
        j = (j * 9 + k).ravel()
        s = Skin(q.reshape(-1, 3), np.concatenate([np.stack([j, j + 9, j + 10], 1), np.stack([j, j + 10, j + 1], 1)]))
        s.normals()
        return s
    top = under(i)
    for s in (-1, 1): pane([(s * i, -i, .02), (s * i, i, .02), (s * i, i, top), (s * i, -i, top)], (-s, 0, 0))
    pane([(-i, i, .02), (i, i, .02), (i, i, top), (-i, i, top)], (0, -1, 0))
    pane([(-i, i, top), (i, i, top), (.01, i, PEAK), (-.01, i, PEAK)], (0, -1, 0))
    for a, b in ((-i, DOOR[0]), (DOOR[1], i)): pane([(a, -i, .02), (b, -i, .02), (b, -i, top), (a, -i, top)], (0, 1, 0))
    pane([(DOOR[0], -i, DOOR[2] + .02), (DOOR[1], -i, DOOR[2] + .02), (DOOR[1], -i, top), (DOOR[0], -i, top)], (0, 1, 0))
    pane([(-i, -i, top), (i, -i, top), ((PEAK - GAP) / FALL, -i, GAP), (-(PEAK - GAP) / FALL, -i, GAP)], (0, 1, 0))
    floor = sheet_flat([(-i, -i, FLOOR), (i, -i, FLOOR), (i, i, FLOOR), (-i, i, FLOOR)])
    floor.c = lerp(hx('#3a2c20'), hx('#54432f'), noise(floor.p[:, 0] * 8, floor.p[:, 1] * 8, 1)[:, None])
    L.append(floor)
    # the door: a frame, a leaf of three boards on two battens, hung on withies, a wooden latch
    for x in DOOR[:2]: s = np.sign(x); L.append(board((x + s * .035, -W - .045, .10), (x + s * .035, -W - .045, DOOR[2] + .05), .075, .060, (0, -1, 0), DARK, seed=90 + int(s), seg=6))
    L.append(board((DOOR[0] - .11, -W - .050, DOOR[2] + .070), (DOOR[1] + .11, -W - .050, DOOR[2] + .070), .095, .070, (0, -1, 0), DARK, seed=93, seg=5))
    leaf_ = []
    w = (DOOR[1] - DOOR[0] - .012) / 3
    for k in range(3): leaf_.append(board((w * (k + .5), 0, .15), (w * (k + .5), 0, DOOR[2] + .010), w * .985, .026, (0, -1, 0), PL, seed=100 + k, seg=8, rag=.006, dirt=.45))
    for z in (.42, 1.22):
        leaf_.append(board((.03, -.026, z), (w * 3 - .03, -.026, z + .01), .085, .026, (0, -1, 0), DARK, seed=int(110 + z * 10), seg=4))
        leaf_ += [log((w * (k + .5), -.036, z + .005), (w * (k + .5), -.049, z + .005), .010, .009, c=hx('#c3a37a'), sides=7, seg=1, bark=0) for k in range(3)]
        leaf_.append(cord([(.045, -.042, z - .02), (.02, -.050, z), (-.035, -.040, z + .005), (-.045, .0, z + .005), (.0, .020, z), (.035, .016, z)], .010, '#7a5c3c'))
    leaf_.append(board((w * 3 - .17, -.050, .83), (w * 3 - .025, -.050, .84), .045, .022, (0, -1, 0), ['#a8814f'], seed=120, seg=2))
    leaf_.append(log((w * 3 - .10, -.045, .80), (w * 3 - .10, -.085, .80), .014, .016, c=hx('#a8814f'), sides=9, seg=2, bark=.02))
    M = rot(0, 0, -OPEN)
    for q in leaf_: q.p = q.p @ M.T + V(DOOR[0] + .006, -W - .060, 0); q.n = None; q.normals()
    L += leaf_ + [cracks(join(leaf_[:3]), 60, lambda p, N: Z_, (.12, .45), (.004, .009), (.48, .72), 33, lambda p, N: np.abs(N[:, 2]) < .5, light=.25)]
    # what hangs within: two rods across, hams and a string of sausages near the door, more behind
    for y, z in ((-.40, 1.50), (.12, 1.56)): L.append(log((-W + .03, y, z), (W - .03, y, z), .019, .018, c=hx('#5a4230'), seed=int(130 + y * 10), sides=9, seg=6))
    for x, y, z, k, t, s in ((.205, -.42, 1.43, 1.05, .5, 2), (-.36, -.40, 1.43, .95, -.4, 5), (.30, .12, 1.49, 1.1, 1.2, 8), (-.10, .12, 1.49, 1.0, .1, 9), (-.45, .12, 1.49, .92, 2.0, 12)):
        L += ham((x, y, z), k, t, s, col=('#5a2b17', '#a45a2c'))
        L.append(cord([(x - .012, y - .015, z - .02), (x - .010, y - .026, z + .07), (x, y, z + .094), (x + .010, y + .026, z + .07), (x + .012, y + .015, z - .02)], .0045, CORD_))
    for x0, y, z in ((-.06, -.40, 1.50), (.50, .12, 1.56)):
        P = [V(x0 - .085 * math.cos(t) * (1 - .25 * abs(math.sin(t))), y - .024, z - .02 - .33 * math.sin(t)) for t in np.linspace(0, math.pi, 13)]
        L += links(P, .023, 3, 4, 12, ('#7a2f1c', '#b55a34'))
        L += [cord([(x0 + s * .085, y - .024, z - .02), (x0 + s * .075, y - .020, z + .020), (x0 + s * .075, y + .020, z + .010)], .0035, CORD_) for s in (-1, 1)]
    # the fire that only smoulders: a ring of stones, ash, a bed of embers, two alder sticks
    at = (.02, -.06)
    for k in range(9): a = k / 9 * TAU; L.append(cobble((at[0] + math.cos(a) * .215, at[1] + math.sin(a) * .215, FLOOR + .040), (.060, .058, .055), 140 + k, ['#5d5650', '#6b645c']))
    ash = ball((at[0], at[1], FLOOR + .005), (.19, .19, .045), 6, hx('#8b857c'), 16, 7, .2, 0)
    ash.c = lerp(hx('#57504a'), hx('#a59e94'), noise(ash.p[:, 0] * 30, ash.p[:, 1] * 30, 2)[:, None])
    L += [ash] + [glow_soft(S_.glede(.125, .125, .050, FLOOR + .030, 4, at))]
    L += [log((at[0] - .20, at[1] + .06, FLOOR + .090), (at[0] + .05, at[1] - .02, FLOOR + .060), .026, .022, c=hx('#3a2c24'), seed=7, sides=9, seg=5, char=False), log((at[0] + .16, at[1] + .12, FLOOR + .085), (at[0] - .02, at[1] + .00, FLOOR + .065), .024, .020, c=hx('#4a382b'), seed=8, sides=9, seg=5)]
    # the roof
    L += roof(R)
    # alder for the smoke, split and piled by the left wall
    for row in range(3):
        for k in range(4 - row): L.append(split((-W - .36, -.50 + k * .135 + row * .066, .060 + row * .098), (-W - .105, -.50 + k * .135 + row * .066 + R.uniform(-.01, .01), .060 + row * .098), .076, R.uniform(0, 6.28), 1.5, int(150 + row * 5 + k)))
    return L


def glow_soft(s):
    """embers under their own ash: redder and dimmer than a smith's"""
    k = s.c @ np.array([.3, .59, .11])
    s.c = np.clip(lerp(hx('#4a170b'), hx('#e0601f'), np.clip(k * 1.5 - .15, 0, 1)[:, None]), 0, 1)
    s.w[:] = GLOWS
    return s


def roof(R):
    """birch bark on rafters, two spans of sod over it with grass on them, a log along each eaves that holds the sod, and crossed boards at the gables"""
    L = []
    Y = W + .20                       # how far it goes out over the gables
    run = W + .235                    # and aside, over the walls
    ca, sa = 1 / math.hypot(1, FALL), FALL / math.hypot(1, FALL)
    slope = run / ca
    N = lambda s: V(s * sa, 0, ca)
    def at(s, y, u, h): return V(s * u * ca, y, PEAK - u * sa) + N(s) * h
    for s in (-1, 1):
        for y in (-Y + .10, -.34, .34, Y - .10): L.append((sooty if abs(y) < W else lambda q: q)(board(at(s, y, .02, -.030), at(s, y, slope - .03, -.030), .065, .055, N(s), DARK, seed=int(160 + 9 * y + s), seg=5)))
        for k in range(5):            # bark, its lower edge showing under the sod, curling a little
            y0, y1 = -Y + .03 + k * (2 * Y - .06) / 5, -Y + .03 + (k + 1) * (2 * Y - .06) / 5
            u, v = np.meshgrid(np.linspace(0, slope + .05 + R.uniform(0, .03), 7), np.linspace(y0 - .02, y1 + .02, 6), indexing='ij')
            P = np.array([[at(s, v[i, j], u[i, j], .012 + .006 * (k % 2) - .020 * ss(slope - .05, slope + .08, u[i, j]) + .004 * math.sin(v[i, j] * 21)) for j in range(6)] for i in range(7)])
            n = noise(P[..., 1] * 6 + k, P[..., 0] * 20)
            c = lerp(np.broadcast_to(hx('#a78560'), P.shape), hx('#4f3a2a'), (ss(.55, .72, n) * .8)[..., None])
            L.append(sheet(P, lerp(c, hx('#1d1612'), (.9 * ss(W + .02, W - .06, np.abs(P[..., 1])) * ss(W + .10, W - .02, np.abs(P[..., 0])))[..., None]), .008))
    for y0, y1, f in ((-Y + .03, -W, lambda q: q), (-W, W, sooty), (W, Y - .03, lambda q: q)): L.append(f(log((0, y0, PEAK - .042), (0, y1, PEAK - .042), .062, .062, c=hx('#7b6148'), seed=170, sides=12, seg=6)))      # the ridge pole
    # the sod: one skin from the one eaves over the ridge to the other
    thick = .135
    U = np.concatenate([-np.linspace(slope - .015, .0, 15)[:-1], np.linspace(0, slope - .015, 15)])
    YY = np.linspace(-Y + .025, Y - .025, 34)
    u, y = np.meshgrid(U, YY, indexing='ij')
    s_ = np.where(u < 0, -1., 1.)
    a = np.abs(u)
    h = thick + .030 * (noise(u * 3.4 + 2, y * 3.4) - .5) * 2 + .014 * (noise(u * 10, y * 10) - .5) * 2 - .055 * ss(slope - .10, slope, a) - .030 * ss(Y - .10, Y, np.abs(y))
    def place(u, y, h):
        s_ = np.where(u < 0, -1., 1.)
        a = np.abs(u)
        r = .16                       # trodden round at the ridge
        k = ss(r, 0, a)
        x, z = a * ca + h * sa * (1 - k), PEAK - a * sa + h * lerp(ca, 1.0, k) - .020 * k
        return np.stack([s_ * x, y, z], -1)
    P = place(u, y, h)
    c = lerp(np.broadcast_to(hx('#6f8240'), P.shape), hx('#8a8f4a'), ss(.5, .8, noise(u * 6, y * 6))[..., None])
    c = lerp(c, hx('#55692f'), ss(.46, .2, noise(u * 3.5, y * 3.5 + 7))[..., None]) * (.80 + .40 * noise(u * 15, y * 15))[..., None]
    L.append(grid(P, c, (0, 0, 1)))
    earth = lambda P, q: lerp(np.broadcast_to(hx('#463325'), P.shape), hx('#64733a'), ss(.62, .96, q)[..., None]) * (.70 + .55 * noise(P[..., 0] * 22 + P[..., 1] * 20, P[..., 2] * 24))[..., None]
    q = np.linspace(0, 1, 5)
    for e, w in ((0, -1), (-1, 1)):      # its cut edge at the gables
        A = np.stack([place(U, np.full(len(U), YY[e]) + .012 * math.sin(k * 5) * w, .020 + (h[:, e] - .020) * t) for k, t in enumerate(q)])
        A[-1] = P[:, e]
        L.append(grid(A, earth(A, np.broadcast_to(q[:, None], A.shape[:2])), (0, w, 0)))
    for e, w in ((0, -1), (-1, 1)):      # and at the eaves
        A = np.stack([place(np.full(len(YY), U[e]), YY, .020 + (h[e] - .020) * t) for t in q])
        A[-1] = P[e]
        L.append(grid(A, earth(A, np.broadcast_to(q[:, None], A.shape[:2])), (w, 0, 0)))
    for s in (-1, 1):
        e = log(at(s, -Y - .03, slope + .035, .060), at(s, Y + .03, slope + .035, .060), .044, .040, c=hx('#8a6a48'), seed=int(180 + s), sides=12, seg=9, peel=.4)
        L += [e, barked(e, 40, 181 + s, (0, 1, 0))]
        for y in (-.62, 0, .62): L.append(tube([at(s, y, slope - .16, -.02), at(s, y, slope + .01, -.012), at(s, y, slope + .095, .012), at(s, y, slope + .098, .085), at(s, y, slope + .078, .118)], [.016, .017, .015, .010], 8, 12, hx('#7d6246'), cap=True))
    n0 = len(L)
    for y in (-Y - .008, Y + .008):      # the gable boards, crossed at the top and cut to a plain beak
        for s in (-1, 1):
            o = .012 * s * np.sign(-y)
            L.append(board(at(s, y + o, -.215, .055), at(s, y + o, slope + .050, .055), .125, .024, (0, np.sign(y), 0), PL, seed=int(190 + s * 3 + (y > 0)), seg=9, taper=1.0))
        L.append(log((0, y - .030 * np.sign(-y) * -1, PEAK + .075), (0, y + .035 * np.sign(y), PEAK + .075), .014, .014, c=hx('#c3a37a'), sides=8, seg=1, bark=0))
    for s in (-1, 1): L.append(slivers(join(L[n0:n0 + 3] + L[n0 + 3:n0 + 6]), 34, lambda p, N, s=s: V(s * ca, 0, -sa), (.12, .45), (.004, .009), (.50, .74), 35 + s, lambda p, N, s=s: (p[:, 0] * s > .05) & (np.abs(N[:, 1]) > .5), light=.25))
    # grass, longest where the sod is deepest, and a few flowers
    k = 1500
    uu, yy = R.uniform(-slope + .04, slope - .04, k), R.uniform(-Y + .05, Y - .05, k)
    cl = noise(uu * 4 + 3, yy * 4)
    keep = R.rand(k) < 1.5 * ss(.30, .72, cl) + .22
    uu, yy, cl = uu[keep], yy[keep], cl[keep]
    k = len(uu)
    hh = thick + .030 * (noise(uu * 3.4 + 2, yy * 3.4) - .5) * 2 - .055 * ss(slope - .10, slope, np.abs(uu)) - .022
    p = place(uu, yy, hh)
    gs = np.array([hx(z) for z in ('#758a42', '#8a9450', '#5f7638', '#a09a58')])[R.randint(4, size=k)] * R.uniform(.82, 1.15, (k, 1))
    Dn = np.stack([R.normal(0, .30, k) + np.sign(uu) * .25, R.normal(0, .30, k), np.ones(k)], 1)
    Nn = np.stack([np.sign(uu) * sa, 0 * uu, np.full(k, ca)], 1)
    g = cards(p, Dn, Nn, R.uniform(.011, .020, k), R.uniform(.055, .115, k) * (.7 + .8 * cl), gs, 0, .12, 1.18)
    g.w[:] = 0
    b = Skin(g.p.copy(), g.f[:, ::-1].copy())
    b.c, b.w, b.n = g.c * .9, g.w.copy(), g.n.copy()
    L += [g, b]
    for j in range(16):
        v = place(np.array([R.uniform(-slope + .15, slope - .15)]), np.array([R.uniform(-.8, .8)]), np.array([thick + .055]))[0]
        L += [ball(v, (.013, .013, .007), j, hx(('#e6e0cf', '#d9b23f', '#a884a0')[j % 3]), 7, 4, .1, 0)]
    return L


def grid(P, C, n):
    """a net of points with a colour each, its faces toward n"""
    a, b = P.shape[:2]
    i, j = np.meshgrid(np.arange(a - 1), np.arange(b - 1), indexing='ij')
    q = (i * b + j).ravel()
    s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([q, q + b, q + b + 1], 1), np.stack([q, q + b + 1, q + 1], 1)]))
    s.normals()
    if (s.n @ np.array(n, float)).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.clip(C.reshape(-1, 3), 0, 1)
    return s


# ---------------------------------------------------------------- his knives

def blade(x, y0, z, long, wide, kind, metal, edge, seed, face=1):
    """a knife lying on its side at x, its point toward -y from y0; kind: boning (slim), skinning (broad, its point swept up), cleaving (a broad straight back)"""
    n = 30
    T = np.linspace(0, 1, n)
    if kind == 'bone': back, belly = .30 - .18 * T ** 3, -.34 + .42 * T ** 2.6
    elif kind == 'skin': back, belly = .36 + .16 * T ** 2 - .10 * ss(.75, 1, T), -.52 - .22 * np.sin(T * 2.7) + .98 * ss(.58, 1, T) ** 1.6
    else: back, belly = .42 - .50 * ss(.70, 1, T) ** 1.5, -.56 + .16 * ss(.80, 1, T) ** 2
    belly = np.minimum(belly, back - .03)
    P, C = np.zeros((n, 7, 3)), np.zeros((n, 7, 3))
    for i, t in enumerate(T):
        lo, hi = belly[i] * wide, back[i] * wide
        th = lerp(.0040, .0014, t)
        for j, (v, h) in enumerate(((lo, .0), (lo + (hi - lo) * .26, .62), (lo + (hi - lo) * .68, 1.0), (hi, .85), (hi, -.85), (lo + (hi - lo) * .68, -1.0), (lo + (hi - lo) * .26, -.62))):
            P[i, j] = (x + v * face, y0 - t * long, z + h * th)
            q = noise(v * 300 + seed, t * 9, 2)
            C[i, j] = lerp(hx(metal), hx(edge), np.clip((1.0 if j == 0 else .62 if j in (1, 6) else .0) + .22 * (q - .5), 0, 1)) * (.92 + .16 * q)
    return [loft(P, C, V(0, 1, 0), V(0, -1, 0), hx(metal) * .7)]


def grip_(x, y0, z, long, r, wood, fit, seed, fine):
    """a handle from y0 toward +y: wood or bone over the tang, a ferrule before it, a knob behind"""
    prof = lambda t: r * (.86 + .22 * math.sin(t * 3.0) + .16 * ss(.80, .97, t) - .30 * ss(.97, 1.0, t))
    m = 16
    T = np.linspace(0, 1, m)
    P = [V(x + .0015 * math.sin(t * 3), y0 + t * long, z) for t in T]
    def paint(t, a, p):
        g = noise(p[:, 0] * 240 + seed, p[:, 1] * 16, p[:, 2] * 240)
        c = hx(wood) * (.72 + .5 * g)[:, None]
        for k in ((.30, .36, .42) if fine else ()): c = lerp(c, hx('#3a2a1e'), np.exp(-((t - k) / .012) ** 2)[:, None] * .8)      # lines cut round it, rubbed with soot
        return c
    L = [tube(P, [prof(t) for t in T], 12, 30, paint, cap=True)]
    L.append(tube([V(x, y0 - .004, z), V(x, y0 + .016, z)], [r * 1.02, r * 1.05], 12, 3, lambda t, a, p: hx(fit) * (.85 + .3 * noise(p[:, 0] * 200, p[:, 2] * 200, 1))[:, None], cap=True))
    if fine: L.append(tube([V(x, y0 + long - .010, z), V(x, y0 + long + .006, z)], [r * 1.12, r * .95], 12, 3, hx(fit), cap=True))
    return L


def knife_rack(fine):
    """a board with three knives under a strap, and what they are whetted on"""
    wood = ['#6a4a32'] if fine else ['#a98459']
    b = board((-.205, 0, .011), (.205, 0, .011), .345, .022, c=wood, seed=7 if fine else 4, seg=10, wear=.8, end='#8a6a48' if fine else END)
    L = [b, grained(b, 46, 5, X_)]
    if fine:
        for y in (-.150, .150): L.append(board((-.20, y, .0235), (.20, y, .0235), .012, .003, c=['#3d2a1d'], seed=9, seg=2, crack=0))      # a line cut along each edge
    for x in (-.02, .02): L.append(cord([(x * .5, .165, .012), (x, .185, .016), (x * 1.2, .215, .014), (0, .235, .013)], .0035, CORD_))
    metal, edge, fit = ('#7d858c', '#e9eef0', '#c79a4e') if fine else ('#a9623f', '#f0b48a', '#6f4a32')
    hand = ('#e6d8b8', '#d9c8a2', '#e2d2ae') if fine else ('#c39a63', '#8f6540', '#b58a58')
    z = .034
    for x, long, wide, kind, k in ((-.135, .195, .048, 'cleave', 0), (-.045, .180, .050, 'skin', 1), (.040, .190, .026, 'bone', 2)):
        y0 = .020
        L += blade(x, y0, z, long * (1.03 if fine else 1), wide * (1.06 if fine else 1), kind, metal, edge, k * 7 + 3)
        L += grip_(x, y0, z, .118, .0125, hand[k], fit, k * 5 + 2, fine)
    # two straps of hide across, nailed between the knives
    for y, h in ((.072, .0135), (-.055, .0072)):
        X = np.linspace(-.190, .100, 40)
        up = sum(np.exp(-((X - x - o * (h < .010)) / (.021 if h > .010 else w)) ** (2 if h > .010 else 6)) for x, o, w in ((-.135, -.004, .034), (-.045, -.005, .036), (.040, 0, .019))) * (h + .0075) + .026
        P = np.array([[V(x, y + d, q) for d in (-.0095, -.003, .003, .0095)] for x, q in zip(X, up)])
        L.append(sheet(P, lerp(np.broadcast_to(hx('#6d4529'), P.shape), hx('#93653c'), noise(P[..., 0] * 60, P[..., 1] * 60)[..., None]), .003))
        for x in (-.184, -.090, -.003, .092): L.append(ball((x, y, .0305), (.0052, .0052, .0035), 3, hx(fit) * 1.05, 8, 5, .05, 0))
    if fine:                          # a steel, round, with a ring to hang it by
        L.append(forged([(.145, .030, .033), (.145, -.155, .030)], [.0068, .0062, .0035], 10, 14, '#70777e', .25))
        L += grip_(.145, .030, .033, .095, .0115, '#4a3122', fit, 8, True)
        L.append(tube([V(.145 + math.cos(t) * .012, .140 + math.sin(t) * .012, .031) for t in np.linspace(0, TAU, 15)], [.0026], 6, 20, hx(fit)))
    else:                             # a whetstone of grey schist, worn hollow in the middle, on its thong
        s = board((.145, -.135, .034), (.145, .070, .034), .034, .020, c=['#8b9295'], seed=6, seg=10, end='#9aa1a3', crack=0, wear=.6)
        s.p[:, 0] = .145 + (s.p[:, 0] - .145) * (1 - .22 * np.exp(-((s.p[:, 1] + .035) / .055) ** 2))
        L += [s, cord([(.145, .064, .034), (.152, .090, .027), (.138, .112, .026), (.120, .098, .026), (.134, .074, .030)], .0028, CORD_)]
    return L


# ---------------------------------------------------------------- food

def cut_face(s, c, d, paint, lift=.0012, rings=15, n=40):
    """the flat of a cut through s at c, its normal d, laid as a net of its own so that there are corners enough to paint: paint(u, v, r), r 1 at the rind"""
    d = unit(d)
    e1 = unit(np.cross(d, Z_ if abs(d[2]) < .9 else X_))
    e2 = np.cross(d, e1)
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    t = BVHTree.FromPolygons(s.p.tolist(), s.f.tolist())
    A = np.arange(n) / n * TAU
    R_ = []
    for a in A:                       # how far the rind is from the middle, just under the cut
        w = e1 * math.cos(a) + e2 * math.sin(a)
        hit = t.ray_cast(Vector(c - d * .004 + w * .4), Vector(-w))
        R_.append(.4 - hit[3] if hit[0] else .01)
    R_ = np.array(R_)
    P, C = [], []
    for k in np.linspace(1, .02, rings):
        u, v = np.cos(A) * R_ * k, np.sin(A) * R_ * k
        P.append(c + d * lift + np.outer(u, e1) + np.outer(v, e2))
        C.append(paint(u, v, np.full(n, k)))
    P, C = np.array(P), np.array(C)
    P, C = np.concatenate([P, P[:, :1]], 1), np.concatenate([C, C[:, :1]], 1)
    q = grid(P, C, d)
    q.n = np.tile(d, (len(q.p), 1))
    return q


def smoked_ham():
    """a whole ham lying on its side, cut into at the thick end: dark rind, a rim of fat, the red of the meat and the bone in it"""
    f = Field((-.20, -.13, -.11), (.17, .13, .12), .0055)
    f.ell((-.060, .004, 0), (.112, .092, .068))
    f.ell((.010, .020, -.004), (.090, .066, .054), .03)
    f.chain([(.02, .010, 0), (.085, .004, .002), (.128, 0, .002)], [.056, .034, .0215], .035)
    f.push(lambda X, Y, Z: .006 * (noise(X * 14, Y * 24, Z * 24) - .5))
    d = unit(V(-1, -.34, .30))
    X, Y, Z = f.grid()[1:]
    f.d = np.maximum(f.d, X * d[0] + Y * d[1] + Z * d[2] - .098).astype(F)
    m = f.mesh(0)
    m = m.thin(9000)
    m.normals()
    p = m.p
    n = fbm(p[:, 0] * 15, p[:, 1] * 15, p[:, 2] * 15)
    rind = lerp(hx('#4b2413'), hx('#9a5429'), ss(.28, .70, n)[:, None]) * (1 + .18 * m.n[:, 2])[:, None]
    # the net the cord left in it
    rind = rind * (1 - .30 * (np.exp(-((((p[:, 0] + p[:, 1] * 1.1) / .040) % 1 - .5) / .09) ** 2) + np.exp(-((((p[:, 0] - p[:, 1] * 1.1) / .040) % 1 - .5) / .09) ** 2)).clip(0, 1) * ss(.06, .0, p[:, 0]))[:, None]
    m.c = np.clip(rind, 0, 1)
    def meat(u, v, r):
        A = np.arctan2(v, u)
        g = noise(u * 60, v * 60, 3)
        c = lerp(hx('#9c372f'), hx('#c96a55'), g[:, None])
        vein = np.exp(-((r - .50 - .10 * np.sin(A * 2 + 1)) / .05) ** 2) * (.5 + .5 * np.sin(A * 3))
        c = lerp(c, hx('#efd8b8'), np.clip(vein, 0, 1)[:, None] * .85)
        c = lerp(c, hx('#f1dfc2'), ss(.76, .84, r + .05 * (g - .5))[:, None])
        c = lerp(c, hx('#6b3419'), ss(.95, .99, r)[:, None])
        b = np.hypot(u - .010, v + .004)
        c = lerp(c, hx('#f3e9d0'), ss(.0190, .0150, b)[:, None])
        return lerp(c, hx('#a87a64'), ss(.0085, .0060, b)[:, None])
    on = (m.n @ d > .9) & (p @ d > .094)
    L = [cut_face(m, p[on].mean(0) * .5 + d * (.098 - .5 * (p[on].mean(0) @ d)), d, meat)]
    L += [m, log((.112, 0, .002), (.172, -.002, .004), .0135, .0165, c=hx('#dcc79e'), sides=12, seg=4, bark=.02, end='#efe2c0')]
    L += [cord([(.124 + k * .0008, math.cos(k / 8 * TAU) * .0238, .002 + math.sin(k / 8 * TAU) * .0238) for k in range(26)], .0040, '#d3ba84'), cord([(.144, .020, .006), (.165, .050, -.030), (.200, .066, -.058), (.232, .040, -.062), (.222, .006, -.062), (.190, .000, -.056)], .0040, '#d3ba84')]
    lo = min(q.p[:, 2].min() for q in L)
    for q in L: q.p = q.p + V(0, 0, -lo); q.n = None; q.normals()
    return L


def sausage():
    """three links in a ring, tied between, one lying over the other's end"""
    T = np.linspace(.42, TAU - .30, 40)
    P = [V(math.cos(t) * (.088 + .010 * math.sin(3 * t)), math.sin(t) * .078, .0285 + .026 * ss(5.3, TAU - .3, t)) for t in T]
    return links(P, .0285, 5, 3, 18, ('#7c2f1d', '#b85c36'))


def sausage_pot():
    """a carved bowl of sausage and mushrooms in their own broth"""
    R_, h = .150, .094
    L = [D_.bowl(R_, h, '#b88248', '#704722')]
    for s in (-1, 1): L.append(cord([(s * (R_ - .006), -.034, h * .90), (s * (R_ + .026), -.026, h * .97), (s * (R_ + .034), 0, h * .99), (s * (R_ + .026), .026, h * .97), (s * (R_ - .006), .034, h * .90)], .0085, '#96622f'))
    top = lathe([(R_ * .895, h * .800), (R_ * .60, h * .815), (.0005, h * .82)], 40, '#8a5526', (0, 0, 0))
    g = noise(top.p[:, 0] * 26, top.p[:, 1] * 26, 0 * top.p[:, 2])
    top.c[:] = lerp(hx('#7a4519'), hx('#b97a34'), np.clip(g * 1.2 - .1, 0, 1)[:, None])
    L.append(top)
    z = h * .84
    for (x, y, a, l), s in zip(((-.045, -.048, .35, .112), (.050, .030, 2.55, .104), (-.040, .058, .10, .088)), (1, 4, 7)):      # whole ones
        d = V(math.cos(a), math.sin(a), 0)
        n_ = V(-d[1], d[0], 0)
        P = [V(x, y, z + .010) + d * (t * l / 2) + n_ * (.014 * (1 - t * t)) + V(0, 0, .006 * (1 - t * t)) for t in np.linspace(-1, 1, 9)]
        L += links(P, .0225, s, 1, 16, ('#7c2f1d', '#bd6038'))
    for x, y, a in ((.062, -.050, .4), (.088, -.022, 1.3), (.012, -.088, 2.4), (-.098, .012, .8), (-.040, -.096, 2.0), (.108, .004, .3)):      # and slices: a dark rim, pink within
        q = lathe([(.0005, 0), (.0195, 0), (.0215, .003), (.0215, .009), (.0195, .012), (.0005, .0125)], 22, '#a84a2e', (0, 0, 0))
        r = np.hypot(q.p[:, 0], q.p[:, 1])
        sp = noise(q.p[:, 0] * 190 + a * 9, q.p[:, 1] * 190, 2)
        q.c = np.where((r > .0190)[:, None], hx('#7c2f1d'), lerp(hx('#c26a4e'), hx('#efcfae'), ss(.55, .70, sp)[:, None]))
        q.p = q.p @ rot(.35 * math.sin(a * 3), .35 * math.cos(a * 2), a).T + V(x, y, z + .006)
        q.n = None
        q.normals()
        L.append(q)
    for x, y, a, k in ((.004, -.008, .5, 1.1), (.040, -.090, 2.6, .9), (.100, .030, 1.4, .95), (-.092, -.040, 3.6, .9), (.010, .100, 4.2, 1.0), (-.100, .062, .2, .8)):
        c, d = math.cos(a), math.sin(a)
        L += [lump((x, y, z + .015), .0205 * k, '#f0e2c4', '#b3966c', a, (1.15, .92, .56), a, 12, 20, .04), log((x, y, z + .010), (x + c * .031, y + d * .031, z + .007), .0070, .0082, '#efe4cb', 8, 8, 4, .02)]
    L += [leaf((x, y, z + .024), (x + math.cos(a) * .040, y + math.sin(a) * .040, z + .020), .0080, .005, '#5f8f3c', i) for i, (x, y, a) in enumerate(((-.016, -.030, .9), (.030, .006, 5.6), (-.066, .030, 2.2), (.066, .070, .4)))]
    return L


def feast_roast():
    """the great roast: a whole loin tied in seven places, its ribs standing, herbs under the cords and round it, onions and apples on the board, the first slices cut"""
    b = board((-.285, 0, .016), (.285, 0, .016), .285, .032, c=['#b08a5a'], seed=12, seg=12, end=END, wear=.9)
    b.p[:, 1] *= (1 - .22 * ss(.19, .285, np.abs(b.p[:, 0])) ** 2)
    L = [b, grained(b, 60, 4, X_)]
    for s in (-1, 1): L.append(board((s * .275, 0, .016), (s * .345, 0, .016), .070, .026, c=['#a47d4f'], seed=14 + s, seg=3))
    # the roast itself
    f = Field((-.23, -.12, .0), (.20, .13, .20), .0055)
    f.chain([(-.150, .004, .100), (-.02, .0, .106), (.090, .002, .100)], [.066, .072, .066], .01)
    f.ell((-.03, .016, .128), (.130, .052, .044), .03)
    X, Y, Z = f.grid()[1:]
    ties = np.linspace(-.170, .088, 7)
    f.push(lambda X, Y, Z: -.0 + .0055 * (noise(X * 20, Y * 34, Z * 34) - .5) + sum(.0085 * np.exp(-((X - t) / .0062) ** 2) for t in ties))
    f.d = np.maximum(f.d, X - .112).astype(F)
    m = f.mesh(0).thin(8000)
    m.normals()
    p = m.p
    n, n2 = fbm(p[:, 0] * 18, p[:, 1] * 18, p[:, 2] * 18), noise(p[:, 0] * 60, p[:, 1] * 60, p[:, 2] * 60)
    crust = lerp(hx('#5a2a14'), hx('#a95f2b'), ss(.28, .68, n + .22 * m.n[:, 2] - .05)[:, None])
    crust = lerp(crust, hx('#d8954a'), (ss(.60, .80, n + .25 * m.n[:, 2]) * .65)[:, None])
    crust = lerp(crust, hx('#2e150c'), (ss(.66, .80, n2) * .35)[:, None])
    def within(y, z):
        r = np.hypot((y - .002) / .071, (z - .106) / .070)
        q = noise(y * 90, z * 90, 5)
        c = lerp(hx('#c8705a'), hx('#a85a3e'), ss(.35, .80, r)[:, None]) * (.90 + .22 * q)[:, None]
        c = lerp(c, hx('#e8cda4'), (np.exp(-((r - .55 - .12 * np.sin(np.arctan2(z - .106, y) * 2)) / .05) ** 2) * .7)[:, None])
        return lerp(c, hx('#6a3317'), ss(.86, .98, r)[:, None])
    m.c = np.clip(crust, 0, 1)
    L += [m, cut_face(m, V(.112, .002, .104), X_, lambda u, v, r: within(.002 + u, .104 + v))]
    for i, t in enumerate(ties):
        rr = .0665 + .006 * math.exp(-((t + .03) / .09) ** 2)
        L.append(cord([(t + .002 * math.sin(k * 2.1 + i), .004 + math.cos(k / 18 * TAU) * rr * 1.01, .108 + math.sin(k / 18 * TAU) * (rr + .006)) for k in range(19)], .0030, '#e2cf9e'))
    L.append(cord([(t, .010 * math.sin(t * 30), .181 + .004 * math.cos(t * 60) - .25 * (t + .03) ** 2) for t in np.linspace(-.17, .088, 20)], .0030, '#e2cf9e'))
    for i, t in enumerate(np.linspace(-.148, .066, 6)):      # the ribs, frenched, standing out behind
        L += [log((t, .046, .136), (t - .006 + .004 * (i % 3), .112, .190 + .005 * (i % 2)), .0082, .0068, '#eadcbd', 20 + i, 9, 5, .02), pea((t - .006 + .004 * (i % 3), .114, .1915 + .005 * (i % 2)), .0082, '#f2e8d0', .9)]
    for k, (x, lean) in enumerate(((.150, .55), (.188, .95))):      # two slices laid down before it
        n_ = 30
        A = np.arange(n_) / n_ * TAU
        prof = []
        for r, e in ((.02, .0), (.25, .0), (.45, .0), (.60, .0), (.78, .0), (.93, .0), (1, .25), (1, .75), (.93, 1), (.78, 1), (.60, 1), (.45, 1), (.25, 1), (.02, 1)): prof.append(np.stack([np.full(n_, e * .015), np.cos(A) * .064 * r, np.sin(A) * .066 * r], 1))
        P = np.array(prof)
        C = np.array([within(q[:, 1] + .002, q[:, 2] + .106) for q in P])
        C[6:8] = hx('#7a3c1c')
        q = loft(P, C, -X_, X_, hx('#a85a3e'), caps=False)
        q.p = q.p @ rot(0, lean, 0).T + V(x, .004, .040 + .064 * math.cos(lean))
        q.p[:, 2] = np.maximum(q.p[:, 2], .034)
        q.n = None
        q.normals()
        if ((q.p - q.p.mean(0)) * q.n).sum(1).mean() < 0: q.f = q.f[:, ::-1]; q.normals()
        L.append(q)
    R = np.random.RandomState(8)
    for a, r, l in [(a, .0, R.uniform(.052, .078)) for a in np.linspace(.2, TAU + .2, 15)[:-1]]:      # leaves under it, out over the board
        c, s = math.cos(a), math.sin(a)
        L.append(leaf((-.03 + c * .155, s * .062, .036), (-.03 + c * (.155 + l), s * (.062 + l * .85), .036), .019, .012, ('#4d7a35', '#5b8a3c', '#41692e')[int(a * 7) % 3], int(a * 10)))
    for x, y, t in ((-.11, -.02, .3), (-.02, .01, -.4), (.05, -.015, .5)):      # sprigs of thyme tied in on top
        q0, q1 = V(x - .040, y, .178), V(x + .040, y + .016 * math.sin(t * 5), .184)
        L.append(tube([q0, (q0 + q1) / 2 + V(0, 0, .010), q1], [.0020, .0016, .0010], 6, 8, hx('#5d4a2c')))
        k = 46
        T = R.uniform(0, 1, k)
        P = q0 + (q1 - q0) * T[:, None] + V(0, 0, .010) * (1 - (2 * T - 1) ** 2)[:, None]
        g = cards(P, np.stack([R.normal(.4, .5, k), R.normal(0, 1, k), R.uniform(.1, 1, k)], 1), np.tile(Z_, (k, 1)), .0062, .0125, np.array([hx(z) for z in ('#6f8a4a', '#86a05a', '#5a7540')])[R.randint(3, size=k)], 0, .1)
        L.append(g)
        b = Skin(g.p.copy(), g.f[:, ::-1].copy())
        b.c, b.w, b.n = g.c * .9, g.w * 0, g.n.copy()
        L.append(b)
    for x, y, r in ((-.190, -.098, .026), (-.135, -.112, .022), (.232, .072, .025)):      # onions roasted in their skins
        q = lathe([(.0005, -r * .80), (r * .5, -r * .74), (r * .95, -r * .15), (r * .92, r * .30), (r * .50, r * .74), (r * .16, r * 1.0), (r * .10, r * 1.35), (.0005, r * 1.38)], 24, lambda A, z_, i: lerp(hx('#b06a2c'), hx('#e6b265'), noise(np.cos(A) * 7, np.sin(A) * 7, z_ * 20)[:, None]), (x, y, .032 + r * .80))
        L.append(q)
    for x, y, r in ((-.235, -.040, .027), (-.240, .060, .025)):      # and apples
        q = lathe([(.0005, -r * .78), (r * .60, -r * .80), (r, -r * .05), (r * .92, r * .46), (r * .45, r * .82), (r * .08, r * .58), (.0005, r * .56)], 24, lambda A, z_, i: lerp(hx('#a8321f'), hx('#d99a3c'), (ss(.45, .8, noise(np.cos(A) * 2, np.sin(A) * 2, z_ * 9)))[:, None]), (x, y, .032 + r * .78))
        L += [q, tube([V(x, y, .032 + r * 1.32), V(x + .004, y, .032 + r * 1.95)], [.0016, .0022], 6, 3, hx('#4d3626'), cap=True)]
    L += [pea((x, y, .032 + r), r, '#a8262b') for x, y, r in ((-.075, -.106, .0085), (-.058, -.116, .0080), (-.088, -.119, .0078), (.208, -.085, .0085), (.224, -.074, .0080), (.196, -.098, .0078))]
    return L


add('hookBeam', hook_beam, far=.20)
add('smokeHut', smoke_hut, vox=.035, plain=lambda: smoke_hut(False))
add('knifeRack', lambda: knife_rack(False), k=.4)
add('knifeRackIron', lambda: knife_rack(True), k=.4)
add('smokedHam', smoked_ham, k=.3)
add('sausage', sausage, k=.5)
add('sausagePot', sausage_pot, k=.5, ground=None)
add('feastRoast', feast_roast, k=.45)
if any((not NAMES or n in NAMES[0].split(',')) and want(n) for n in ('hangBoar', 'hangDeer', 'hangWolf')):
    import carcass
    for n in ('Boar', 'Deer', 'Wolf'): add('hang' + n, lambda n=n: carcass.hung(n.lower(), .5), k=0, ground=None, plain=lambda n=n: carcass.hung(n.lower(), .07), thin=6500)
OUT_.save()
