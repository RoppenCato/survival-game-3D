"""blender -b --factory-startup -P tools/sculpt/masonry.py -- <work>/masonry : what he builds in stone (Robin, 2026-12-31: "Do a big update on castle looks"): walls, the low wall, the breastwork with its gaps, openings and the gate, the corners.
x along the piece, z up from its foot, the outside toward -y; as thick as the wall is, .26 to either side. Laid in courses that are the same in every one of them (BANDS), and at its ends each course reaches past the piece or stops short of it by
as much as in all the others (TEETH): so the next one along goes on stone between stone, and what stands over it as well. Few and large stones with a big one here and there, in a warm mortar that lies almost flush.
Every stone has a number (in the paint's fourth byte and u), and <work>/masonry.parts.json says what each is: [role, its course + 32 * the run it lies in]. A second coat of paint, the limewash, is in <work>/masonry.lime.json's file. Brought in by tools/sculpt/masonry.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
BANDS = [0, .38, .64, 1.00, 1.24, 1.56, 1.80, 2.02, 2.28, 2.58, 2.80]
TEETH = [.10, -.09, .12, -.11, .09, -.12, .10, -.08, .11, -.10]
HALF = .26; N = len(BANDS) - 1
STONE, CORE, LEFT, RIGHT, WOOD, COIN, HEAD = range(7)      # as in game/src/masonry.gd
LOOK = os.environ.get('STONES', 'D')      # three sets of greys were looked at side by side (2026-12-31): this is the one that was taken
GREY = {'A': ['#9c958a', '#8d867c', '#a8a196', '#827c74', '#968c7c', '#a09a92'], 'D': ['#a8a298', '#98938a', '#b4aea3', '#8c8880', '#a69c8b', '#a0a099'], 'E': ['#b5afa3', '#a6a095', '#c0baad', '#9a958b', '#b3a994', '#acaca4']}[LOOK]
MORTAR = {'A': '#8b8275', 'D': '#978f81', 'E': '#a89f8f'}[LOOK]; CUT = {'A': '#aba497', 'D': '#b3ada1', 'E': '#c0b9ab'}[LOOK]; EARTH = '#4a4338'
BEAM_ = ['#533a28', '#4a3323', '#5d422f']; LIME = hx('#ece9e1'); SAID, SECOND = {}, {}
def wave(x, z):
    """how far a course line lies out of level there: no line goes dead straight, and as it comes round again every two metres it goes on from piece to piece, turned round or not"""
    a = np.clip(z / .3, 0, 1) * np.clip((2.8 - z) / .22, 0, 1); return a * (.017 * np.sin(math.pi * x + z * 4.1) + .012 * np.sin(2 * math.pi * x + z * 7.7 + 1) + .008 * np.cos(math.pi * x * 3 + z * 5.3))
def cells(n):
    """the skin of a cube, n squares to a side"""
    return cube(n)
def stone(x0, x1, z0, z1, y0, y1, seed, c=GREY, n=None, sq=8.0, lump=.07, cuts=2, back=None, lean=(0, 0), joint=.011, gives=.010, moss=0.0, tone=.07, edge=None):
    """one stone in its place: from x0 to x1, z0 to z1, y0 (its face) to y1. lean: how much its left and its right joint lean; joint: half the mortar beside it; edge: how round a dressed stone's edges are"""
    R = np.random.RandomState(seed); w, h, d = x1 - x0 - joint * 2, z1 - z0 - joint * 2, y1 - y0
    if n is None: n = 4 if w * h > .075 else 3
    p, f = cells(n)
    if edge is None: p = p * ((np.abs(p) ** sq).sum(1) ** (-1 / sq))[:, None]
    else:      # a box with its edges taken off, whatever its size: the outermost squares are the edge
        hs = np.array([w / 2, d / 2, h / 2]); e = np.minimum(edge, hs * .45); m = 1 - 2 / n; a = np.abs(p); flat = np.where(a > m + 1e-6, 1.0, a / m * 1.0) * np.sign(p) * (hs - e); q = np.where(a > m + 1e-6, np.sign(p), 0.0); p = (flat + e * q / np.maximum(1, np.linalg.norm(q, axis=1))[:, None]) / hs
    for i in range(cuts): q = unit(R.choice([-1, 1], 3) * np.array([R.uniform(.5, 1), R.uniform(.1, .5), R.uniform(.5, 1)])); m = (p @ q).max() * R.uniform(.84, .97); p = p - np.maximum(0, p @ q - m)[:, None] * q
    p = p * (1 + lump * (noise(p[:, 0] * 1.4 + seed * .37, p[:, 1] * 1.1, p[:, 2] * 1.4) - .5))[:, None]
    s = Skin(p * np.array([w / 2, d / 2, h / 2]), f); u = (p[:, 0] + 1) / 2; s.p[:, 0] += p[:, 2] * lerp(lean[0], lean[1], u)      # joints that lean, as stones are
    s.p[:, 1] += np.where(p[:, 1] < 0, 1, -1) * (R.uniform(-gives, gives) + (noise(p[:, 0] * 1.7 + seed, p[:, 2] * 1.7, seed * .11) - .5) * gives * 1.6) * (np.abs(p[:, 1]) > .5); s.normals()
    w_ = s.p * 7 + seed * 1.7; b = fbm(w_[:, 0], w_[:, 1], w_[:, 2]); g = noise(s.p[:, 0] * 2.1 + seed, s.p[:, 1] * 2, s.p[:, 2] * 3.3)
    s.c = col(c, R) * R.uniform(1 - tone, 1 + tone) * (.90 + .20 * b)[:, None] * (.95 + .10 * g)[:, None] * (1 + .06 * s.n[:, 2:3]); s.c = lerp(s.c, s.c * np.array([1.05, .99, .90]), (ss(.55, .8, noise(w_[:, 0] * .5 + 9, w_[:, 1] * .5, w_[:, 2] * .5)) * .7)[:, None])
    if moss: s.c = lerp(s.c, hx('#6d7143') * (.75 + .5 * b)[:, None], np.clip(ss(.45, .7, s.n[:, 2] * .8 + .6 * (g - .4)) * moss, 0, 1)[:, None])
    s.c = np.clip(s.c, 0, 1)
    if back is not None: k = (s.n[s.f].mean(1) @ np.array(back, float)) < .6; s.f = s.f[k]
    s.p = s.p + V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2); s.w[:] = 0; return s
def core(x0, x1, z0, z1, half, seed, c=MORTAR, holes=None):
    """the mortar the stones lie in: a box, soft and uneven, its two long sides in squares"""
    L = []; nx, nz = max(2, int((x1 - x0) / .17)), max(2, int((z1 - z0) / .16))
    for s in (-1, 1):
        u, z = np.meshgrid(np.linspace(x0, x1, nx + 1), np.linspace(z0, z1, nz + 1), indexing='ij'); h = half + .010 * (noise(u * 3 + seed, z * 3, s) - .5); i, k = np.meshgrid(np.arange(nx), np.arange(nz), indexing='ij'); j = (i * (nz + 1) + k).ravel(); f = np.concatenate([np.stack([j, j + nz + 1, j + nz + 2], 1), np.stack([j, j + nz + 2, j + 1], 1)]); f = f if s < 0 else f[:, ::-1]
        q = Skin(np.stack([u, s * h, z], 2).reshape(-1, 3), f); q.normals(); q.c = (hx(c) * (.90 + .18 * noise(u * 9 + seed, z * 9))[..., None]).reshape(-1, 3); L.append(q)
    for a, b, C, D in ((V(x0, -half, z0), V(x0, half, z0), V(x0, half, z1), V(x0, -half, z1)), (V(x1, half, z0), V(x1, -half, z0), V(x1, -half, z1), V(x1, half, z1)), (V(x0, -half, z1), V(x0, half, z1), V(x1, half, z1), V(x1, -half, z1))):
        q = Skin([a, C, b, a, D, C], [(0, 1, 2), (3, 4, 5)]); q.normals(); m = V((x0 + x1) / 2, 0, (z0 + z1) / 2)
        if ((a - m) @ q.n[0]) < 0: q.f = q.f[:, ::-1]; q.normals()
        q.c[:] = hx(c) * .85; L.append(q)
    return join(L)
def lay(name, parts, vox=.03, k=.55, ground=None, calm=None):
    """parts: [(role, number, a skin or several)]. What has a role other than wood gets the limewash as its second coat. calm: how near its middle the courses lie level (an opening)"""
    L = []; SAID[name] = []; wood = []
    for i, (role, g, q) in enumerate(parts):
        s = join(q) if isinstance(q, list) else q
        if s.n is None: s.normals()
        if role != WOOD: s.p[:, 2] += wave(s.p[:, 0], s.p[:, 2]) * (np.clip((1.80 - s.p[:, 2]) / .22, 0, 1) if name.startswith('masonry.crown') else 1) * (1 if calm is None else ss(calm, 1, np.abs(s.p[:, 0])))
        L.append((len(s.p), i)); SAID[name].append([role, g]); parts[i] = s; wood.append(role == WOOD)
    s = join(parts); c0 = s.c.copy(); no = np.repeat([i for _, i in L], [n for n, _ in L]); wd = np.repeat(wood, [n for n, _ in L]); ao(s, vox, k, ground)
    low = (ss(.42, .02, s.p[:, 2]) * .75)[:, None]; low[wd] = 0; s.c = lerp(s.c, s.c.mean(1, keepdims=True) * V(1.07, 1.0, .88), low)
    dark = np.clip(s.c.mean(1) / (c0.mean(1) + 1e-6), 0, 1.2)      # what the corners have taken of the light
    u = noise(s.p[:, 0] * 2.2 + 3, s.p[:, 1] * 2.2, s.p[:, 2] * 2.2); v = noise(s.p[:, 0] * 11, s.p[:, 1] * 11, s.p[:, 2] * 11); worn = np.clip(ss(.62, .80, u * .75 + v * .30) * .55 + ss(.42, .0, s.p[:, 2] + .30 * (u - .5)) * .50, 0, 1)      # thin at the foot and where the rain has had it
    l = np.clip(lerp(LIME * (.95 + .08 * v)[:, None], c0, (.10 + .75 * worn)[:, None]) * (dark ** .62)[:, None], 0, 1); l[wd] = s.c[wd]; SECOND[name] = np.round(l * 255).astype(np.uint8)
    s.w = no % 256 / 255.0 + 1e-4; s.uv = np.stack([no // 256 / 255.0, np.zeros(len(no))], 1); O.add(name, s)
def split(a, b, R, lo=.24, hi=.62):
    """a course from a to b broken into stones"""
    E = [a]
    while b - E[-1] > hi: E.append(E[-1] + min(R.uniform(lo, hi), b - E[-1] - lo))
    return E + [b]
def course(L, i, a, b, R, seed, run=0, through=False, half=HALF, deep=.15, z=None, only=None, **q):
    """the stones of course i between a and b, on both sides of the wall or right through it. run: 0 it goes from end to end, 1 only its left moves with the end, 2 only its right, 3 neither"""
    z0, z1 = z or (BANDS[i], BANDS[i + 1])
    for s in ((0,) if through else (-1, 1) if only is None else (only,)):
        E = split(a, b, R); T = [0] + [R.uniform(-.026, .026) for _ in E[1:-1]] + [0]
        for j, (x0, x1) in enumerate(zip(E[:-1], E[1:])):
            y = (-half, half) if s == 0 else (-half, -half + deep) if s < 0 else (half - deep, half); two = s != 0 and z1 - z0 > .29 and .30 < x1 - x0 < .5 and R.rand() < .16 and 0 < j < len(E) - 2; m = z0 + (z1 - z0) * R.uniform(.40, .60)
            for (c, d) in ([(z0, m), (m, z1)] if two else [(z0, z1)]): L.append((STONE, i + 32 * run, stone(x0, x1, c, d, y[0], y[1], seed + len(L) * 7, back=None if s == 0 else (0, -s, 0), lean=(0, 0) if s == 0 else (T[j], T[j + 1]), **q)))
def ends_(L, seed, up=N, half=HALF, frm=0, S=1.0, **q):
    """what closes it where it ends: a stone to each course, right through, long and short by turns"""
    for role, s in ((LEFT, -1), (RIGHT, 1)):
        for i in range(frm, up): w = (.40, .25)[(i + (s > 0)) % 2]; a, b = sorted((s * (S + .012), s * (S - w))); L.append((role, i, stone(a, b, BANDS[i], BANDS[i + 1], -half - .022, half + .022, seed + i * 5 + (s > 0) * 90, **{**dict(c=[CUT] + GREY[:3], n=4, edge=.036, lump=.022, cuts=1, joint=.010, gives=.004, tone=.09), **q})))
DRESSED = dict(c=[CUT, CUT, GREY[0], GREY[2]], n=4, edge=.032, lump=.024, cuts=1, joint=.009, gives=.005, tone=.08)
# ---- the wall
for v in range(3):
    R = np.random.RandomState(900 + v); L = []; B = {}; s0 = 10000 + v * 3000
    for i, s, x in {0: [(0, -1, -.32), (4, 1, .35), (6, -1, .42), (2, 1, -.40)], 1: [(1, 1, -.25), (3, -1, .30), (7, 1, .32), (6, -1, -.45)], 2: [(0, 1, .30), (2, -1, -.35), (5, 1, -.40), (7, -1, .15)]}[v]:
        w = R.uniform(.50, .64); y = (-HALF - .003, -HALF + .15) if s < 0 else (HALF - .15, HALF + .003); L.append((STONE, i, stone(x - w / 2, x + w / 2, BANDS[i], BANDS[i + 2], y[0], y[1], 9000 + v * 100 + i, back=(0, -s, 0), n=5, tone=.05, gives=.006)))      # through two courses
        for j in (i, i + 1): B.setdefault((j, s), []).append((x - w / 2, x + w / 2))
    for i in range(N):
        if i == N - 1: course(L, i, -1 + TEETH[i], 1 + TEETH[i], R, s0, through=True); continue
        for s in (-1, 1):
            at = -1 + TEETH[i]
            for a, b in sorted(B.get((i, s), [])) + [(1 + TEETH[i], None)]:
                if a - at > .05: course(L, i, at, a, R, s0, only=s)
                at = b
    L.append((CORE, 0, core(-1, 1, -.07, 2.74, HALF - .036, v))); ends_(L, 12000 + v * 200); lay('masonry.wall%d' % v, L)
# ---- the low wall: laid dry in the fields, and in mortar on a wall, with gaps or without
for v in range(3):
    R = np.random.RandomState(930 + v); L = []; r = dict(sq=5.5, lump=.11, cuts=3, joint=.006, gives=.016, tone=.09)
    for i in range(2): course(L, i, -1 + TEETH[i], 1 + TEETH[i], R, 20000 + v * 1000, z=(-.10, BANDS[1]) if i == 0 else None, half=HALF - .01, moss=.25, **r)
    for a, b in zip(*(lambda E: (E[:-1], E[1:]))(split(-1 + TEETH[2], 1 + TEETH[2], R, .30, .66))): L.append((STONE, 2, stone(a, b, BANDS[2], BANDS[3] + R.uniform(-.06, .03), -HALF, HALF, 20500 + v * 100 + len(L), n=5, moss=.55, **r)))
    L.append((CORE, 0, core(-1, 1, -.10, .86, HALF - .06, v, EARTH))); ends_(L, 20800 + v * 200, 3, HALF - .01, edge=None, sq=6, lump=.09, moss=.35, joint=.006); lay('masonry.low%d' % v, L)
for v in range(4):
    R = np.random.RandomState(940 + v); L = []; crown = v > 1
    for i in range(2): course(L, i, -1 + TEETH[i], 1 + TEETH[i], R, 23000 + v * 1000)
    course(L, 2, -1 + TEETH[2], 1 + TEETH[2], R, 23500 + v * 1000, through=True)
    L.append((CORE, 0, core(-1, 1, -.07, .92, HALF - .036, v)))
    if crown:      # half a merlon at either end, so that one stands over every joint and on every corner, and a gap in the middle
        for run, s in ((1, -1), (2, 1)):
            e = s * (.50 + R.uniform(-.02, .02))
            for i in range(3, 6): a, b = sorted((s + TEETH[i], e + R.uniform(-.018, .018))); L.append((STONE, i + 32 * run, stone(a, b, BANDS[i], BANDS[i + 1], -HALF + .01, HALF - .01, 23700 + v * 1000 + i + run * 10, n=4, sq=9, cuts=2)))
            a, b = sorted((s, e - s * .035)); L.append((STONE, 6 + 32 * run, stone(a, b, BANDS[6] - .008, BANDS[6] + .085, -HALF - .032, HALF + .032, 23800 + v * 1000 + run, **{**DRESSED, 'joint': .002, 'edge': .022, 'cuts': 0, 'lump': .012}, ))); L.append((CORE, 32 * run, core(*sorted((s, e + s * .06)), .88, 1.78, HALF - .07, v)))
    ends_(L, 24000 + v * 200, 6 if crown else 3); lay('masonry.%s%d' % ('crown' if crown else 'breast', v % 2), L)
# ---- openings: dressed stones round them, right through the wall, long and short by turns
def about(L, R, half, lo, hi, seed, one=False, splay=0.0):
    """what stands to the left and the right of an opening from course lo to course hi. one: no room for more than one stone there"""
    for run, s in ((1, -1), (2, 1)):
        for i in range(lo, hi):
            w = (.17, .31)[(i + (s > 0)) % 2]; e = s + TEETH[i]
            if one: a, b = sorted((e, s * half)); L.append((STONE, i + 32 * run, stone(a, b, BANDS[i], BANDS[i + 1], -HALF - .008, HALF + .008, seed + i * 3 + run * 50, **DRESSED))); continue
            course(L, i, *sorted((e, s * (half + w))), R, seed + 400 + i * 40 + run, run); a, b = sorted((s * (half + w), s * half)); q = stone(a, b, BANDS[i], BANDS[i + 1], -HALF - .014, HALF + .014, seed + i * 3 + run * 50, **DRESSED)
            if splay: u = np.clip(1 - np.abs(q.p[:, 0] - s * half) / (w * .8), 0, 1); q.p[:, 0] += s * u * splay * np.clip((q.p[:, 1] + HALF * .5) / (HALF * 1.5), 0, 1); q.normals()      # wider within than without
            L.append((STONE, i + 32 * 3, q))
def hollow(L, half, z0, z1, v, foot=-.07):
    """the mortar round an opening"""
    for g, a, b, c, d in ((1, -1, -half, foot, 2.74), (2, half, 1, foot, 2.74), (3, -half - .02, half + .02, foot, z0), (3, -half - .02, half + .02, z1, 2.74)):
        if d - c > .05: L.append((CORE, 32 * g, core(a, b, c, d, HALF - .036 - (.003 if g == 3 else 0), v + g)))
def rest(L, R, seed, lo, hi, skip=()):
    for i in list(range(0, lo)) + list(range(hi, N)):
        if i not in skip: course(L, i, -1 + TEETH[i], 1 + TEETH[i], R, seed + i * 60, through=i == N - 1)
def lintel(L, i, w, R, seed, oak=False, half=HALF):
    """over an opening: one long stone, or two beams of oak"""
    for run, s in ((1, -1), (2, 1)): course(L, i, *sorted((s + TEETH[i], s * w)), R, seed + 70 * run, run)
    if oak: L.extend((WOOD, 32 * 3, [timber((-w - .10, y, (BANDS[i] + BANDS[i + 1]) / 2 - .012), (w + .10, y, (BANDS[i] + BANDS[i + 1]) / 2 - .012), BANDS[i + 1] - BANDS[i] - .03, .24, c=BEAM_, ch=.022)]) for y in (-HALF + .105, HALF - .105))
    else: L.append((STONE, i + 32 * 3, stone(-w, w, BANDS[i], BANDS[i + 1], -half - .020, half + .020, seed, **{**DRESSED, 'n': 6})))
def frame__(half, z0, z1, y=.0, w=.07, d=.12, sill=True): return [timber((s * (half - w / 2 + .012), y, z0), (s * (half - w / 2 + .012), y, z1), w, d, c=BEAM_, ch=.008) for s in (-1, 1)] + [timber((-half, y, z), (half, y, z), w, d + .01, c=BEAM_, ch=.008) for z in ((z0 + w / 2 - .01, z1 - w / 2 + .01) if sill else (z1 - w / 2 + .01,))]
for v in range(2):
    R = np.random.RandomState(960 + v); L = []; h = .36; about(L, R, h, 4, 7, 30000 + v * 2000); rest(L, R, 31000 + v * 2000, 3, 7, (7,)); lintel(L, 7, .60, R, 31500 + v * 2000, v == 1)
    for run, s in ((1, -1), (2, 1)): course(L, 3, *sorted((s + TEETH[3], s * .54)), R, 31700 + v * 2000 + run * 40, run)
    L.append((STONE, 3 + 32 * 3, stone(-.54, .54, BANDS[3], BANDS[4] + .012, -HALF - .055, HALF + .03, 31900 + v, **{**DRESSED, 'n': 6}))); hollow(L, h + .03, BANDS[3], BANDS[7], v); L.append((WOOD, 32 * 3, frame__(h, BANDS[4], BANDS[7]))); ends_(L, 32000 + v * 200); lay('masonry.window%d' % v, L, calm=.36)
R = np.random.RandomState(970); L = []; about(L, R, .062, 3, 7, 34000, splay=.20); rest(L, R, 35000, 3, 7, (7,)); lintel(L, 7, .44, R, 35500); hollow(L, .30, BANDS[3], BANDS[7], 7); [L.append((CORE, 32 * 3, (lambda q: (q.p.__setitem__((slice(None), 1), q.p[:, 1] - .124), q)[1])(core(*sorted((s * .078, s * .32)), BANDS[3] - .02, BANDS[7] + .02, .10, 4)))) for s in (-1, 1)]; ends_(L, 35800); lay('masonry.slit', L, calm=.30)
for v in range(2):
    R = np.random.RandomState(975 + v); L = []; h = .565; about(L, R, h, 0, 8, 37000 + v * 2000, one=True); lintel(L, 8, .80, R, 38000 + v * 2000, v == 1); course(L, 9, -1 + TEETH[9], 1 + TEETH[9], R, 38500 + v * 2000, through=True)
    L.append((CORE, 32, core(-1, -h - .03, -.07, 2.74, HALF - .036, 1))); L.append((CORE, 64, core(h + .03, 1, -.07, 2.74, HALF - .036, 2))); L.append((CORE, 96, core(-h - .06, h + .06, BANDS[8] + .03, 2.74, HALF - .040, 3))); L.append((STONE, 32 * 3 + 31, stone(-h, h, -.05, .035, -HALF - .10, HALF + .02, 38800 + v, **{**DRESSED, 'n': 5}))); L.append((WOOD, 32 * 3, frame__(h, 0, BANDS[8], .0, .055, .13, False))); ends_(L, 39000 + v * 200); lay('masonry.door%d' % v, L, calm=.56)
# ---- where two walls meet: larger stones, their long arm along the one wall and the other by turns. The corner is at nought, the walls go off toward -x and toward +y
L = []; b = HALF + .024
for i in range(N):
    long = .34 + (i * 37 % 5) * .035; x = (-b - long, b) if i % 2 == 0 else (-b, b); y = (-b, b) if i % 2 == 0 else (-b, b + long); q = stone(x[0], x[1], BANDS[i], BANDS[i + 1], y[0], y[1], 41000 + i, **{**DRESSED, 'joint': .009, 'gives': .003, 'c': [CUT] + GREY[:3], 'edge': .036}); q.p[:, 2] += wave(np.ones(len(q.p)), q.p[:, 2]) - wave(q.p[:, 0], q.p[:, 2]); L.append((COIN, i, q))
L.append((CORE, 0, core(-.232, .232, -.07, 2.74, .232, 5))); L.append((HEAD, 0, stone(-b - .022, b + .022, BANDS[6] - .008, BANDS[6] + .090, -b - .022, b + .022, 41200, **{**DRESSED, 'joint': .002, 'cuts': 0, 'lump': .012}))); lay('masonry.coin', L)
# ---- the gate, four metres wide. In stone an arch of cut stones or two beams of oak without, and behind it room for the leaves, a beam over them; in wood posts and a lintel. What rises over the wall (HEAD) is left out where something stands on it
S = 2.0; HG = 1.46; UP = 2.46
def sides(L, seed, hi):
    for run, s in ((1, -1), (2, 1)):
        for i in range(hi): a, b = sorted((s * S + TEETH[i], s * HG)); L.append((STONE, i + 32 * run, stone(a, b, BANDS[i], BANDS[i + 1], -HALF - .006, HALF + .006, seed + i * 3 + run * 50, **DRESSED)))
        a, b = sorted((s * S, s * (HG + .03))); L.append((CORE, 32 * run, core(a, b, -.07, 2.74, HALF - .036, 9)))
def over(L, R, seed, x_in, inner=True):
    """the wall over the opening. x_in(z): how near its middle it comes there, on its outer face"""
    for i in range(7, N):
        lo, hi = BANDS[i], BANDS[i + 1]
        for run, s in ((1, -1), (2, 1)):
            for face, c in ((-1, x_in((lo + hi) / 2)), (1, HG if lo < 2.5 else 1.78)):
                if c is None: continue
                E = split(*sorted((s * S + TEETH[i], s * c)), R, .22, .5)
                for a, b in zip(E[:-1], E[1:]): L.append((STONE, i + 32 * run, stone(a, b, lo, hi, *((-HALF, .02) if face < 0 else (-.02, HALF)), seed + len(L) * 7)))
    L.append((WOOD, 32 * 3, [timber((-1.80, .148, 2.665), (1.80, .148, 2.665), .25, .21, c=BEAM_, ch=.02)]))      # the beam within
def head(L, R, seed):
    for i, (lo, hi, w) in enumerate(((2.80, 3.05, S), (3.05, 3.30, 1.30))):
        E = split(-w, w, R, .30, .62); L.append((HEAD, 0, [stone(a, b, lo, hi, -HALF, HALF, seed + i * 40 + j) for j, (a, b) in enumerate(zip(E[:-1], E[1:]))])); L.append((HEAD, 0, core(-w + .04, w - .04, lo - .03, hi - .02, HALF - .036, 3)))
    for a0, b0, z in ((-S, -1.30, 3.05), (1.30, S, 3.05), (-1.30, 1.30, 3.30)): E = split(a0, b0, R, .45, .8); L.append((HEAD, 0, [stone(a, b, z - .01, z + .075, -HALF - .035, HALF + .035, seed + 90 + j, **{**DRESSED, 'joint': .003}) for j, (a, b) in enumerate(zip(E[:-1], E[1:]))]))
R = np.random.RandomState(980); L = []; z0 = BANDS[7]; rise = UP - z0; rad = (HG * HG + rise * rise) / (2 * rise); cz = UP - rad; a1 = math.asin(HG / rad); n = 13; t = .30; sides(L, 43000, 7)
for k in range(n):      # wedges toward the arch's middle, the middle one a little larger
    a, b = -a1 + 2 * a1 * k / n, -a1 + 2 * a1 * (k + 1) / n; T = t + (.035 if k == n // 2 else 0) - (.03 if k % 2 else 0); w = (rad + t / 2) * (b - a); q = stone(-w / 2, w / 2, 0, T, -HALF - .022, .022, 44000 + k, **{**DRESSED, 'joint': .006}); q.p[:, 0] *= (q.p[:, 2] + rad) / (rad + t / 2); m = (a + b) / 2; z = q.p[:, 2] + rad; q.p = np.stack([q.p[:, 0] * math.cos(m) + z * math.sin(m), q.p[:, 1], -q.p[:, 0] * math.sin(m) + z * math.cos(m) + cz], 1); q.normals(); L.append((COIN, 32 * 3, q))
over(L, R, 45000, lambda z: (lambda q: math.sqrt(max(q, .0)) if z < 2.6 else .30)((rad + t) ** 2 - (z - .05 - cz) ** 2))
for s in (-1, 1):      # mortar behind the stones beside the arch and over it
    for j in range(9): a, b = j * .171, (j + 1) * .171; q = core(*sorted((s * a, s * b)), cz + math.sqrt((rad + .06) ** 2 - b * b), 2.755, .10, j); q.p[:, 1] -= .124; L.append((CORE, 32 * 3, q))
head(L, R, 46000); ends_(L, 47000, S=S, half=HALF - .004); lay('masonry.gate0', L, calm=1.5)
R = np.random.RandomState(981); L = []; sides(L, 48000, 8)
for s in (-1, 1): L.append((COIN, 32 * 3, stone(*sorted((s * (HG - .16), s * 1.86)), BANDS[8], BANDS[8] + .16, -HALF - .02, .03, 48500 + s, **{**DRESSED, 'n': 5})))      # what bears the beam
over(L, R, 48600, lambda z: None if z < 2.3 else 1.84 if z < 2.79 else None); L.append((WOOD, 32 * 3, [timber((-1.90, -.125, 2.615), (1.90, -.125, 2.615), .35, .30, c=BEAM_, ch=.028)] + [log((x, -.285, 2.615), (x, -.262, 2.615), .022, c=IR, sides=6, seg=1, bark=0, end=IR) for x in (-1.6, -.8, 0, .8, 1.6)]))
head(L, R, 48800); ends_(L, 49000, S=S, half=HALF - .004); lay('masonry.gate1', L, calm=1.5)
CARVED = '#c09345'
def braid(x0, x1, y, z, h=.045, turns=9): return [tube([V(lerp(x0, x1, t), y - .006 * math.cos(t * turns * math.pi + p), z + h * math.sin(t * turns * math.pi + p)) for t in np.linspace(0, 1, turns * 6 + 1)], [.013], 4, turns * 6, hx(CARVED)) for p in (0, math.pi)]
for v in range(2):
    L = []; W = [timber((s * 1.62, 0, -.35), (s * 1.62, 0, 2.79), .32, .32, c=BEAM_, ch=.03, seg=8) for s in (-1, 1)] + [timber((s * 1.875, .0, -.30), (s * 1.875, .0, 2.50), .17, .20, c=BEAM_, ch=.02, seg=6) for s in (-1, 1)]
    W += [timber((-1.97, -.085, 2.62), (1.97, -.085, 2.62), .33, .21, c=BEAM_, ch=.028, seg=8), timber((-1.97, .10, 2.665), (1.97, .10, 2.665), .24, .15, c=BEAM_, ch=.02, seg=8)] + [timber((s * (1.46 if v else 1.50), -.10, 1.86), (s * (.98 if v else .92), -.10, 2.50), .15, .13, c=BEAM_, ch=.018, seg=4) for s in (-1, 1)] + ([] if v else braid(-1.42, 1.42, -.200, 2.62)) + pegs([(s * x, z) for s in (-1, 1) for x, z in ((1.56, 2.55), (1.68, 2.69))], -.195, .02, .02)
    L.append((WOOD, 32 * 3, W))
    if v:      # a plain one, as before a farm: its posts go up to one bar
        H = [timber((s * 1.62, 0, 2.70), (s * 1.62, 0, 3.42), .28, .28, c=BEAM_, ch=.05, seg=3) for s in (-1, 1)] + [log((-2.02, 0, 3.14), (2.02, 0, 3.14), .105, c=BEAM_[0], sides=9, seg=8)]
        L.append((HEAD, 0, H)); lay('masonry.gateW1', L, calm=9); continue
    H = [timber((s * 1.62, 0, 2.70), (s * 1.62, 0, 3.26), .28, .28, c=BEAM_, ch=.03, seg=3) for s in (-1, 1)] + [timber((-2.06, 0, 3.16), (2.06, 0, 3.16), .20, .20, c=BEAM_, ch=.024, seg=8)] + [timber((x, 0, 2.74), (x, 0, 3.08), .11, .09, c=BEAM_, ch=.012, seg=2) for x in np.linspace(-1.2, 1.2, 7)]
    H += [plank((-2.16, s * .13, 3.265), (2.16, s * .13, 3.265), .30, .032, c=['#6f5236', '#63492f'], knots=3, seg=8) for s in (-1, 1)]
    for q, s in zip(H[-2:], (-1, 1)): q.p[:, 2] += .11 - (np.abs(q.p[:, 1])) * .62      # a little roof of two boards
    H.append(log((-2.18, 0, 3.375), (2.18, 0, 3.375), .042, c=BEAM_[0], sides=7, seg=6)); L.append((HEAD, 0, H)); lay('masonry.gateW%d' % v, L, calm=9)
for side, s in (('L', 1), ('R', -1)):      # its leaves: each hangs from its outer edge and goes off toward the middle, its front toward -y
    L = []; W = 1.452; m = lambda x: s * x
    for i, (a, b) in enumerate(widths(.0, W, 6, 83 if s > 0 else 84, .22)): L.append(plank((m((a + b) / 2), 0, .05), (m((a + b) / 2), 0, 2.495), b - a - .004, .052, seg=6, knots=2))
    for z in (.42, 1.24, 2.02): L += [timber(tuple(V(m(-.03), -.034, z)), tuple(V(m(1.12), -.034, z)), .07, .013, c=[IR], ch=.004, seg=4)] + [timber((m(1.10), -.034, z), (m(1.25), -.034, z + k * .10), .042, .013, c=[IR], ch=.004, seg=1) for k in (-1, 1)] + pegs([(m(x), z) for x in (.10, .36, .62, .88, 1.08)], -.041, .015, .010, '#55575b') + [timber((m(.04), .040, z), (m(1.41), .040, z), .15, .042, seg=5)]
    L += ([timber((m(W + .005), -.030, .06), (m(W + .005), -.030, 2.49), .06, .018, c=['#6f5236'], ch=.005, seg=4)] if s > 0 else []) + [timber((m(.08), .040, .52), (m(1.36), .040, 1.15), .12, .038, seg=5), timber((m(.08), .040, 1.34), (m(1.36), .040, 1.93), .12, .038, seg=5)] + [tube([V(m(1.32) + .075 * math.sin(a), -.044 - .014 * math.sin(a / 2), 1.06 - .075 + .075 * math.cos(a)) for a in np.linspace(0, 6.283, 15)], [.011], 6, 14, hx(IR)), log((m(1.32), -.02, 1.062), (m(1.32), -.058, 1.062), .022, c=IR, sides=6, seg=1, bark=0, end=IR)]
    lay('masonry.leaf' + side, [(WOOD, 32 * 3, L)], .02, calm=9)
# ---- a small hatch in a wall of wood or clay: a hole between two logs, a frame of boards and the board that shuts it, drawn half aside
L = [timber((-.33, 0, z), (.33, 0, z), .075, .20, c=BEAM_, ch=.010) for z in (1.475, 1.785)] + [timber((s * .285, 0, 1.51), (s * .285, 0, 1.75), .07, .19, c=BEAM_, ch=.010) for s in (-1, 1)]
L += [plank((-.02, -.112, 1.63), (.40, -.112, 1.63), .235, .026, c=['#846343', '#7a5a3b'], knots=1, seg=3)] + [timber((-.33, -.112, z), (.50, -.112, z), .035, .036, c=BEAM_, ch=.006, seg=3) for z in (1.498, 1.762)]
lay('masonry.hatch', [(WOOD, 32 * 3, L)])
O.save(); json.dump(SAID, open(STEM + '.parts.json', 'w')); json.dump({k: v.tolist() for k, v in SECOND.items()}, open(STEM + '.lime.json', 'w'))
