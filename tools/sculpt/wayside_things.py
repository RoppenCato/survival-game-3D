"""KEEP=1 blender -b --factory-startup -P tools/sculpt/wayside_things.py -- <work>/wayside_things [names] : what stands about those who are met in the wild (src/wayside_sets.gd; Robin, 2026-12-31: "poor people at a smaller camp in the
woods", "women picking flowers in the mountains/forest"). Poor folk's things: cut in the wood, tied with bast, saved out of a boat. Written in the game's own measure through G(x, y, z): y up, z before it (toward the fire).
Brought in by tools/sculpt/one.sh. docs/state/wayside.md."""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
_s = open(os.path.join(HERE, 'life_things.py'), encoding='utf8').read().replace('\r\n', '\n'); [exec(_s[_s.index(a):_s.index(b)], globals()) for a, b in (('def G(', '# ---- hay'), ('def water(', '# ---- wool'))]      # the hands' things have the helpers these use as well
BARKS = ['#7a6046', '#6d543c', '#866a4d', '#8d7a5c']; CUT = '#d9b884'; BAST = '#b49a6a'
RND = lambda s: np.random.RandomState(s)
def limb(P, r, c=BARKS[0], seed=0, sides=7, ends=True):
    """a pole with its bark on; pale where it was cut"""
    P = [G(*p) for p in P]; r = r if isinstance(r, list) else [r, r]; n = max(3, int(sum(np.linalg.norm(b - a) for a, b in zip(P[:-1], P[1:])) / .28))
    L = [tube(P, r, sides, n, lambda t, A, p: np.clip(hx(c) * (.74 + .46 * noise(p[:, 0] * 11 + seed, p[:, 1] * 11, p[:, 2] * 6))[:, None], 0, 1), lambda t, A: .14 * (noise(np.cos(A) * 1.4 + seed, np.sin(A) * 1.4, t * 6) - .5))]
    if ends: L += [stud(P[0], P[0] - P[1], r[0] * .96, .006, CUT, 1.05), stud(P[-1], P[-1] - P[-2], r[-1] * .96, .006, CUT, 1.05)]
    return L
def lash(c, r, d=(0, 1, 0), turns=4, seed=0):
    d = unit(G(*d)); S = unit(np.cross(d, V(.2, .9, .3))); U = np.cross(d, S); A = np.linspace(0, 6.2832 * turns, turns * 11)
    return cord([G(*c) + (S * math.cos(a) + U * math.sin(a)) * r + d * ((a / 6.2832 - turns / 2) * .013) for a in A], .0065, BAST, sides=3)
def fork(x, z, top, lean=(0, 0), seed=0, r=.034, deep=.30):
    """a stake with a fork at its top, driven into the ground"""
    a, b, c = (x, -deep, z), (x + lean[0] * .5, top * .5, z + lean[1] * .5), (x + lean[0], top - .10, z + lean[1]); L = limb([a, b, c], [r * 1.05, r * .95, r * .85], BARKS[seed % 4], seed)
    for s in (-1, 1): L += limb([c, (c[0] + s * .045, top, c[2]), (c[0] + s * .075, top + .10, c[2])], [r * .75, r * .62, r * .55], BARKS[seed % 4], seed + 5 + s, 6)
    return L
def stake(): return fork(0, 0, 1.0, (.015, .02), 3)
def frame():
    """a roof that is begun: two forks, the pole over them, the first of its rafters and what is to go on lying under it"""
    w, h = 1.15, 1.92; L = fork(-w, 0, h, (.03, 0), 1, .044, .38) + fork(w, 0, h, (-.03, .02), 2, .042, .38) + limb([(-w - .28, h + .035, .01), (0, h + .015, 0), (w + .30, h + .045, .015)], [.042, .040, .036], BARKS[2], 9) + [lash((-w + .03, h + .02, 0), .062, (1, 0, 0)), lash((w - .03, h + .025, .02), .060, (1, 0, 0))]
    for i, (x, q) in enumerate(((-.92, .02), (-.42, -.03), (.12, .03))): L += limb([(x + q, h + .15, .14), (x, h * .5, -.80), (x - q, -.05, -1.62)], [.024, .030, .034], BARKS[(i + 1) % 4], 20 + i, 6)
    for i, (x, z, a, l) in enumerate(((.55, -.62, .15, 1.9), (.62, -.80, .02, 2.1), (.60, -.98, -.10, 1.8), (.60, -.72, .08, 1.7))): y = .035 + (.055 if i == 3 else 0); d = V(math.cos(a), 0, math.sin(a)) * l * .5; L += limb([(x - d[0], y, z - d[2]), (x, y + .008, z), (x + d[0], y + .01, z + d[2])], [.034, .032, .026], BARKS[i % 4], 40 + i, 6)
    return L
def oars():
    def oar(y0, seed, turn):
        q = lambda x, y, z: (x * math.cos(turn) - z * math.sin(turn), y, x * math.sin(turn) + z * math.cos(turn)); L = [haft([q(-1.15, y0, 0), q(0, y0 + .004, 0), q(.75, y0 + .002, 0)], [.024, .027, .024], WORN, 7, 7, seed)]
        L.append(flat([[q(x, y0 + .002, -w), q(x, y0 + .002, w)] for x, w in ((.70, .024), (.88, .052), (1.10, .066), (1.36, .066), (1.42, .052))], .017, '#94795a')); return L
    L = oar(.030, 1, .03) + oar(.032, 4, .17); L += [flat([[(-.95 + q * .10, .024, .36 + q * .05), (-.90 + q * .10, .024, .53 + q * .05)] for q in (0, 5, 10, 15)], .026, '#7f6950')]
    return L + [cord([G(.10 + math.cos(a) * (.12 + .010 * a / 6.28), .065 + .010 * (a / 6.28), -.02 + math.sin(a) * (.10 + .008 * a / 6.28)) for a in np.linspace(0, 6.2832 * 4, 60)], .0085, '#a8946c', sides=4)]
def tub():
    r, h = .29, .33; st = lambda A, z, i: np.clip(hx('#8f7351') * (.80 + .30 * noise(np.floor(A / 6.2832 * 16 + .01) * 7.3, z * 3, z * 0))[:, None] * np.where(np.abs((A / 6.2832 * 16) % 1) < .10, .68, 1.)[:, None], 0, 1)
    L = [lathe([(.0005, .0), (r * .90, 0), (r, h), (r - .022, h), (r * .87, .05), (.0005, .05)], 16, st, (0, 0, 0))] + [tube([G(math.cos(a) * q, y, math.sin(a) * q) for a in np.linspace(0, 6.2832, 17)], [.010], 4, 16, hx('#6a5136')) for y, q in ((.07, r * .935), (.25, r * .99))]
    w = water(0, h - .075, r - .026); n, m = 11, 7; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3))      # a shirt in it, half over the rim
    for i, u in enumerate(np.linspace(0, 1, n)):
        for j, v in enumerate(np.linspace(-1, 1, m)): x = lerp(-.06, r + .055, u) if u < .82 else r + .055 + .012 * math.sin(v * 5); y = h - .055 + .030 * one(u * 6, v * 3, 2) + (.075 * ss(.45, .80, u)) - (.24 * ss(.80, 1.0, u)); P[i, j] = G(x, y, v * (.13 + .03 * math.sin(u * 7)) + .03 * one(u * 5, v)); C[i, j] = hx('#b5ad98') * (.76 + .34 * one(u * 9, v * 4, 5))
    return L + [w, sheet(P, np.clip(C, 0, 1), .010)]
def splits(n, seed, base, wide, long=.46):
    """split wood laid up by hand: wedges, their white side out"""
    R = RND(seed); L = []; row = 0; k = 0
    while k < n:
        m = base - (row % 2) if row < 3 else base - row + 1
        for i in range(max(1, m)):
            if k >= n: break
            x = (i - (m - 1) / 2) * wide + R.uniform(-.015, .015); y = .055 + row * .098 + R.uniform(-.006, .006); a = R.uniform(0, 6.28); r = R.uniform(.052, .066); l = long * R.uniform(.92, 1.06); z = R.uniform(-.03, .03); tilt = R.uniform(-.05, .05)
            tri = [(x + math.cos(a + t) * r * q, y + math.sin(a + t) * r * q) for t, q in ((0, 1.), (1.1, .92), (2.2, 1.), (4.2, .78))]; P = np.zeros((2, 5, 3)); C = np.zeros((2, 5, 3))
            for e in (0, 1):
                for j in range(5): X, Y = tri[j % 4]; P[e, j] = G(X + tilt * (e - .5) * l, Y, z + (e - .5) * l)
            col = [CUT, '#cda671', '#e0c594'][k % 3]
            for j, c in enumerate((BARKS[k % 4], BARKS[k % 4], col, col)): q = P[:, [j, j + 1]]; L.append(sheet(q, np.tile(hx(c) * R.uniform(.80, 1.02), (2, 2, 1)), .002))
            for e in (0, 1): L.append(sheet(np.array([[P[e, 0], P[e, 1]], [P[e, 3], P[e, 2]]]), np.tile(hx(CUT) * R.uniform(.92, 1.08), (2, 2, 1)), .003))
            k += 1
        row += 1
    return L
def stack(): return splits(19, 4, 6, .118) + [q for s in (-1, 1) for q in limb([(s * .40, -.2, .02), (s * .405, .30, 0), (s * .41, .56, -.01)], [.020, .017], BARKS[1], 3 + s, 6)]
def trunk():
    """a birch that was felled, its branches off, two lengths sawn"""
    R = RND(6); c = '#cfc8ba'; bark = lambda s: lambda t, A, p: np.clip(lerp(hx(c), hx('#4b4138'), ss(.66, .74, noise(p[:, 0] * 5 + s, p[:, 1] * 22, p[:, 2] * 22))[:, None]) * (.80 + .3 * noise(p[:, 0] * 9 + s, p[:, 1] * 9, p[:, 2] * 9))[:, None], 0, 1); L = []
    def bole(P, r, s): P = [G(*p) for p in P]; L.append(tube(P, r, 10, 12, bark(s), lambda t, A: .06 * (noise(np.cos(A) + s, np.sin(A), t * 5) - .5))); [L.append(stud(p, p - q, k * .97, .008, CUT, 1.04)) for p, q, k in ((P[0], P[1], r[0]), (P[-1], P[-2], r[-1]))]
    bole([(-.50, .125, 0), (.5, .115, .03), (1.55, .095, -.02)], [.135, .125, .105], 2); bole([(-1.02, .130, -.04), (-.62, .130, .0)], [.138, .136], 5); bole([(-1.42, .130, .16), (-1.10, .130, .42)], [.140, .139], 8)
    for x, a, l in ((.15, .7, .12), (.55, 2.4, .10), (.95, 1.3, .15), (1.25, 2.9, .09)): L += limb([(x, .11 + math.sin(a) * .09, math.cos(a) * .09), (x + .05, .11 + math.sin(a) * (.09 + l), math.cos(a) * (.09 + l))], [.024, .018], '#b9ad9a', int(x * 9), 6)
    for i in range(26): r = R.uniform(.10, .55); a = R.uniform(0, 6.28); q = np.array([-.55 + math.cos(a) * r * 1.2, .008, math.sin(a) * r]); d = R.uniform(0, 6.28); u = np.array([math.cos(d), .1, math.sin(d)]) * R.uniform(.02, .045); v = np.array([-math.sin(d), .05, math.cos(d)]) * .014; L.append(flat([[q - u + v, q - u - v], [q + u + v, q + u - v]], .005, ('#e2c793', '#cfae78', '#ecd9ae')[i % 3]))
    return L
def earth():
    """ground turned over with a spade: clods in rows, dark, a rim of turned sod on the wood's side and the first of what they have put into it"""
    R = RND(11); n, m = 12, 25; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); L = []; edge = lambda a: 1 + .13 * math.sin(a * 2 + .6) + .08 * math.sin(a * 3 + 2) + .05 * math.sin(a * 5)
    for j in range(m):
        a = 6.2832 * j / (m - 1)
        for i in range(n):
            t = i / (n - 1); x, z = math.cos(a) * 1.12 * t * edge(a), math.sin(a) * .78 * t * edge(a); g = one(x * 7, z * 7, 3); y = (.030 + .040 * math.sin(z * 17) ** 2 + .045 * (g - .5)) * (1 - ss(.80, 1.0, t)) - .05 * ss(.90, 1.0, t); P[i, j] = G(x, y, z); C[i, j] = lerp(hx('#4a372a'), hx('#77593f'), ss(.3, .75, g + .8 * (y - .03) * 6)) * (.86 + .24 * one(x * 21, z * 21))
    s = sheet(P, np.clip(C, 0, 1), .004); L.append(s)
    for i in range(38): a = R.uniform(0, 6.28); t = R.uniform(0, 1) ** .6 * .93; r = R.uniform(.030, .062); L.append(ball(tuple(G(math.cos(a) * 1.12 * t * edge(a), .045, math.sin(a) * .78 * t * edge(a))), (r * 1.2, r, r * .7), i, hx(['#5a4332', '#4d392b', '#6b5039'][i % 3]) * R.uniform(.9, 1.1), 7, 5, .22, 0))
    for i in range(11): a = 3.6 + i * .19 + R.uniform(-.04, .04); r = R.uniform(.075, .10); q = G(math.cos(a) * 1.16 * edge(a), .045, math.sin(a) * .82 * edge(a)); b = ball(tuple(q), (r * 1.35, r, r * .62), 60 + i, hx('#5a4a30'), 8, 5, .25, 0); up = ss(.3, .9, b.n[:, 2])[:, None]; b.c = np.clip(lerp(b.c, hx('#7d8a46') * R.uniform(.85, 1.05), up), 0, 1); L.append(b)
    for i in range(9): x = -.62 + .30 * (i % 5) + R.uniform(-.03, .03); z = (-.19, .19)[i // 5] + R.uniform(-.02, .02); L.append(plant(tuple(G(x, .055, z)), R, 5, .085, .030, ['#6f8f45', '#86a354', '#5d7f3c'], .9))
    return L
def cow(x, z, a, k, c, seed):
    """a spruce cone on four twigs, as children in Scandinavia have always had them"""
    R = RND(seed); d = np.array([math.sin(a), 0, math.cos(a)]); s = np.array([math.cos(a), 0, -math.sin(a)]); y = .052 * k; q = np.array([x, y, z]); L = []; b = ball((0, 0, 0), 1, seed, hx(c), 9, 9, .0, 0); t = b.p[:, 1]; A = np.arctan2(b.p[:, 2], b.p[:, 0]); r = 1 + .13 * np.sign(np.sin(A * 4 + t * 16)) * np.abs(np.sin(t * 13))
    p = np.stack([b.p[:, 0] * r * .021 * k, t * .056 * k, b.p[:, 2] * r * .021 * k], 1); w = s[None] * p[:, 0:1] + d[None] * p[:, 1:2] + np.array([0, 1, 0])[None] * p[:, 2:3] + q; b.p = np.stack([w[:, 0], -w[:, 2], w[:, 1]], 1); b.c = np.clip(hx(c) * (.70 + .5 * ss(.95, 1.12, r))[:, None], 0, 1); b.normals(); b.w[:] = 0; L.append(b)
    for u in (-.030, .030):
        for v in (-1, 1): L += [haft([tuple(q + d * u * k), tuple(q + d * u * 1.15 * k + s * v * .020 * k - np.array([0, y + .006, 0]))], [.0042 * k, .0034 * k], '#6b5136', 4, 1, seed)]
    return L + [haft([tuple(q + d * .050 * k + np.array([0, .008, 0])), tuple(q + d * .066 * k + s * v * .022 * k + np.array([0, .026 * k, 0]))], [.0030 * k, .0018 * k], '#d8c9a4', 4, 1) for v in (-1, 1)]
def farm():
    """Aud's: a fence of twigs in a ring, a byre of bark, seven cows of cones and a bigger one, a pond in a shell"""
    R = RND(21); L = []; rr = lambda a: .47 * (1 + .10 * math.sin(a * 2 + 1) + .05 * math.sin(a * 3)); A = np.linspace(.35, 6.0, 25)
    for i, a in enumerate(A): x, z = math.cos(a) * rr(a), math.sin(a) * rr(a); L += [haft([(x, -.03, z), (x + R.uniform(-.012, .012), R.uniform(.075, .105), z + R.uniform(-.012, .012))], [.0065, .0045], BARKS[i % 4], 5, 1, i)]
    for y in (.030, .062): L.append(cord([G(math.cos(a) * rr(a) + .006 * math.sin(i * 3.14), y + .006 * math.sin(i * 1.7), math.sin(a) * rr(a) + .006 * math.cos(i * 3.14)) for i, a in enumerate(np.linspace(.35, 6.0, 50))], .0052, '#7f6a4a', sides=4))
    for i, (x, z) in enumerate(((-.30, -.20), (-.20, -.31), (-.06, -.34))): L += [haft([(x, -.01, z), (x + .01, .10, z + .01)], [.008, .007], BARKS[1], 5, 1, i)]
    for k in range(3): L.append(flat([[(-.36 + .03 * k + u * .36, .128 + .012 * math.sin(u * 3.1) - .006 * k, -.17 - u * .19 - .08 * k), (-.30 + .03 * k + u * .36, .150 - .006 * k, -.10 - u * .19 - .07 * k)] for u in (0, .33, .66, 1)], .007, ['#8a6a4b', '#7a5c40', '#9a7a56'][k]))
    for i, (x, z, a, k) in enumerate(((.10, .12, .6, 1.0), (.22, .02, 1.9, 1.0), (-.03, .22, 2.6, .92), (.02, -.05, -.4, 1.05), (.24, .22, -1.2, .9), (-.20, .10, 1.2, .72), (-.24, .17, 1.5, .70), (.13, -.20, 3.0, 1.35))): L += cow(x, z, a, k, ['#8a6240', '#a3764c', '#74513a', '#94683f'][i % 4], 70 + i)
    L += [lathe([(.075, .006), (.058, .018), (.052, .010), (.0005, .006)], 12, '#d8d2c2', tuple(G(.30, .0, -.16))), ] ; w = water(0, .013, .051); w.p = w.p + G(.30, 0, -.16); L.append(w)
    for i in range(13): a = R.uniform(0, 6.28); r = R.uniform(.52, .62); L.append(ball(tuple(G(math.cos(a) * r, .010, math.sin(a) * r)), (.022, .019, .013), i, hx(['#9a968c', '#b3aea2', '#7f7c75'][i % 3]), 6, 4, .1, 0))
    return L
def snare():
    """for hares: a young tree bent down with a noose of twisted hair hung at a hare's height, twigs set to either side so that he goes where he is wanted"""
    R = RND(31); L = limb([(-.02, -.2, -.95), (0, .55, -.98), (.01, 1.02, -.72), (0, 1.10, -.36), (0, .98, -.08)], [.021, .018, .014, .010, .007], '#93815f', 2, 6); L.append(cord([G(0, .98, -.08), G(.004, .55, -.02), G(0, .275, 0)], .0040, '#c9bb97', sides=4)); L.append(cord([G(.088 * math.sin(a), .185 + .092 * math.cos(a), .004 * math.sin(a * 2)) for a in np.linspace(0, 6.2832, 19)], .0036, '#4d4237', sides=4))
    for s in (-1, 1): L += limb([(s * .115, -.12, 0), (s * .110, .33, 0)], [.012, .010], BARKS[1], 5 + s, 6)
    L += limb([(-.15, .292, .002), (.15, .300, .002)], [.009, .008], BARKS[2], 9, 5)
    for s in (-1, 1):
        for i in range(8): x = s * (.19 + i * .075); L += [haft([(x, -.05, R.uniform(-.03, .03)), (x + s * R.uniform(-.02, .05), R.uniform(.20, .34), R.uniform(-.05, .05))], [.0075, .0040], BARKS[i % 4], 4, 2, i)]
        for i in range(5): x = s * R.uniform(.22, .68); L.append(plant(tuple(G(x, .16, 0)), R, 5, .10, .022, ['#4f6b3a', '#5f7f45'], .5))
    return L
HERB = [('#efeade', '#7d8f52'), ('#e8d9a0', '#6f8a4a'), ('#d8b43c', '#6a8443'), ('#8d6fa8', '#6d8850'), ('#efeade', '#86955c'), ('#c9728a', '#6b8747')]
def bunch(x, z, a, k, y=.012, long=.30, n=9, up=None, seed=0):
    """stems tied together, their heads one way"""
    R = RND(seed); d = np.array([math.sin(a), 0, math.cos(a)]); s = np.array([math.cos(a), 0, -math.sin(a)]); u = np.array([0, 1., 0]); L = []
    if up is not None: d, s = np.array([math.sin(a) * up, 1., math.cos(a) * up]), np.array([math.cos(a), 0, -math.sin(a)]); d = d / np.linalg.norm(d); u = np.cross(s, d)
    c = np.array([x, y, z])
    for i in range(n):
        v = R.uniform(-1, 1); h = R.uniform(0, 1); l = long * R.uniform(.82, 1.05); b = c + d * l + s * v * .062 + u * (.012 + .035 * h); L.append(tube(GG([tuple(c - d * .05 + s * v * .012 + u * (.004 + .012 * h)), tuple(c + d * l * .45 + s * v * .018 + u * (.010 + .018 * h)), tuple(b)]), [.0032, .0024], 3, 2, hx(HERB[k][1]), cap=False))
        r = R.uniform(.017, .026); f = ball((0, 0, 0), 1, i + seed, hx(HERB[k][0]) * R.uniform(.88, 1.04), 5, 4, .30, 0); f.p = f.p * np.array([r, r, r * .62]) + G(*tuple(b)); f.normals(); f.w[:] = 0; L.append(f)
        if i % 3 == 0: L.append(plant(tuple(G(*tuple(c + d * l * .6 + s * v * .03 + u * .015))), R, 2, .055, .014, [HERB[k][1], '#5f7a3d'], .4))
    L.append(cord([G(*tuple(c + d * .06 + s * math.cos(t) * .019 + u * (.014 + math.sin(t) * .015))) for t in np.linspace(0, 6.6, 8)], .0032, '#c9b48a', sides=3)); return L
def spread():
    """a cloth in the grass and the day's picking on it, bunch by bunch"""
    n, m = 15, 11; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3))
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(-1, 1, m)): g = one(u * 2.6 + 3, v * 2.6); e = max(abs(u), abs(v)); P[i, j] = G(u * .68 + .03 * math.sin(v * 4), .045 + .050 * (g - .5) - .055 * ss(.80, 1., e), v * .47 + .025 * math.sin(u * 5)); C[i, j] = hx('#d9d0bb' if abs(abs(v) - .82) > .05 else '#8d4a3c') * (.84 + .24 * one(u * 9, v * 9, 4))
    L = [sheet(P, np.clip(C, 0, 1), .006)]
    for i, (x, z, a, k) in enumerate(((-.50, -.16, .10, 0), (-.34, -.14, -.05, 0), (-.18, -.17, .06, 1), (-.02, -.13, -.04, 1), (.16, -.16, .08, 2), (.33, -.14, -.10, 3), (.50, -.18, .05, 5))): L += bunch(x, z, a, k, .050, seed=80 + i * 7)
    return L + [q for i in range(5) for q in [haft([(-.2 + i * .09, .062, .34 + .02 * (i % 2)), (-.05 + i * .09, .066, .30)], [.0030, .0022], '#7d8f52', 3, 2, i)]]
def held(): return bunch(0, -.075, 0, 1, 0, .24, 8, seed=44)      # in a fist: its string at the thumb
def flowers():
    """a basket of withies, full: they stand in it and lean over its rim"""
    L = list(basket((0, 0, 0), .20, .19, rows=6, n=14, handle=True, seed=3)); R = RND(5); L.append(ball((0, 0, .13), (.150, .150, .045), 3, hx('#5f7a3d'), 12, 6, .2, 0))
    for i in range(6): a = i * 1.05 + .3; L += bunch(math.sin(a) * .055, math.cos(a) * .055, a, [0, 1, 3, 2, 0, 5][i], .15, .20, 7, .55, 30 + i * 5)
    return L
# ---- the charcoal burner's
SOD = ['#7d9348', '#8c9f52', '#6b8240', '#979c58']; EARTH = '#5d4a37'; SOOT = '#2b2622'
def turfed(at, n, m, seed, top=.62, rows=9, across=26, th=.03, burnt=True):
    """a sheet of sods, no two of a size, grown together and dried: at(u, v) says where, u round, v up"""
    R = RND(seed); P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); hue = R.randint(0, 4, (rows + 2, across + 4)); tone = R.uniform(.70, 1.10, (rows + 2, across + 4)); ends = [np.concatenate([[0], np.cumsum(R.uniform(.55, 1.5, across))]) for _ in range(rows + 2)]; ends = [e / e[-1] for e in ends]; dry = [R.uniform(0, 1, across + 4) for _ in range(rows + 2)]
    for i in range(n):
        v = i / (n - 1)
        for j in range(m):
            u = j / (m - 1); p, o = at(u, v); g = one(p[0] * 6 + seed, p[1] * 6, p[2] * 6); g2 = one(p[0] * 2.2 + seed, p[1] * 2.2 + 4, p[2] * 2.2); w = min(.9999, max(0., v + .030 * math.sin(u * 37 + seed) + .05 * (g2 - .5))); row = int(w * rows); fv = w * rows - row; e = ends[row]; col = int(np.searchsorted(e, u, 'right') - 1); col = max(0, min(across - 1, col)); d = e[col + 1] - e[col]; fu = (u - e[col]) / d; gap = min(min(fu, 1 - fu) * d * across, min(fv, 1 - fv) * 1.1)
            lift = .040 * ss(.0, .22, gap) + .060 * (g2 - .5) + .020 * (g - .5); P[i, j] = G(*(np.array(p) + np.array(o) * lift))
            c = lerp(hx(SOD[hue[row, col]]), hx('#8a7a4c'), .15 + .55 * dry[row][col]) * tone[row, col]; c = lerp(hx(EARTH) * .85, c, .12 + .88 * ss(.02, .26, gap)); c = lerp(c, hx(EARTH) * (.75 + .5 * g), ss(top - .30, top + .10, v + .45 * (g2 - .5)) if burnt else .25 * ss(.45, .75, g)); c = lerp(c, hx(SOOT) * (.8 + .5 * g), ss(.80, 1.0, v + .15 * (g - .5)) if burnt else 0.); C[i, j] = c * (.72 + .46 * g)
    return sheet(P, np.clip(C, 0, 1), th)
def heap_():
    """wood stood on end, turf over it, earth over that: it burns for nine days without a flame. Holes along its foot let it breathe, a notched log leads up to where it is patched"""
    def at(u, v): a = u * 6.2832; k = 1 + .035 * math.sin(a * 2 + 1) + .025 * math.sin(a * 5); r = 1.86 * k * max(0., math.cos(v * 1.5708)) ** .72 + .001; y = 1.74 * math.sin(v * 1.5708) ** .92 - .10; o = np.array([math.sin(a) * math.cos(v * 1.4), math.sin(v * 1.4), math.cos(a) * math.cos(v * 1.4)]); return (math.sin(a) * r, y, math.cos(a) * r), o
    L = [turfed(at, 28, 80, 7, top=.52)]; R = RND(9)
    for i in range(9):      # its breath-holes, a stone by each
        a = i * .698 + R.uniform(-.1, .1); p, o = at(a / 6.2832, .085); q = np.array(p); L.append(ball(tuple(G(q[0] + math.sin(a) * .045, q[1] + .03, q[2] + math.cos(a) * .045)), (.085, .070, .080), i, hx('#15110f'), 8, 6, .1, 0))
        s = q + np.array([math.sin(a + .10) * .17, -.02, math.cos(a + .10) * .17]); L.append(ball(tuple(G(s[0], .05, s[2])), (.115, .090, .075), 20 + i, hx(['#8c8a84', '#7a7872', '#9a968c'][i % 3]), 8, 6, .12, 0))
    for i in range(20):      # what is laid round its foot
        a = i * .314 + R.uniform(-.05, .05)
        if i % 5 == 3: continue
        r = 1.98 + R.uniform(-.04, .05); t = a + 1.5708 + R.uniform(-.12, .12); c = np.array([math.sin(a) * r, .055, math.cos(a) * r]); d = np.array([math.sin(t), 0, math.cos(t)]) * R.uniform(.22, .30); L += limb([tuple(c - d), tuple(c + d)], [.052, .048], BARKS[i % 4], i, 6)
    a, b = np.array([.55, -.06, 2.62]), np.array([.20, 1.62, .62]); d = b - a; L += limb([tuple(a), tuple((a + b) / 2 + np.array([0, .03, 0])), tuple(b + d * .06)], [.095, .088, .078], '#9b7f5c', 3, 9)      # the notched log
    n_ = unit(np.array([0, 1., 0]) - d * (d[1] / d.dot(d)))
    for i in range(7): c = a + d * (.13 + i * .135) + n_ * .070; L.append(flat([[tuple(c + np.array([-.085, 0, 0]) + d / 2.6 * .055), tuple(c + np.array([-.085, 0, 0]) - d / 2.6 * .050 - n_ * .035)], [tuple(c + np.array([.085, 0, 0]) + d / 2.6 * .055), tuple(c + np.array([.085, 0, 0]) - d / 2.6 * .050 - n_ * .035)]], .010, CUT))
    return L
def hut():
    """split logs stood against one another, bark and turf over them, a low mouth toward the heap: he looks out at it from his bed"""
    R = RND(17); L = []; H = 2.42; r0 = 1.56; half = .34
    for i in range(30):
        a = half + .02 + (6.2832 - 2 * half - .04) * i / 29; q = R.uniform(.98, 1.05); top = H + R.uniform(-.05, .22); over = -.10 - R.uniform(0, .05); L += limb([(math.sin(a) * r0 * q, -.15, math.cos(a) * r0 * q), (math.sin(a) * r0 * .47, top * .52, math.cos(a) * r0 * .47), (math.sin(a) * over, top, math.cos(a) * over)], [.070, .058, .040], [BARKS[i % 4], '#a08763'][i % 7 == 3], 50 + i, 6)
    def at(u, v): a = half - .04 + u * (6.2832 - 2 * half + .08); r = (r0 + .13) * (1 - v * .80) * (1 + .02 * math.sin(a * 3)); return (math.sin(a) * r, v * 1.93 - .08, math.cos(a) * r), np.array([math.sin(a) * .8, .6, math.cos(a) * .8])
    L.append(turfed(at, 24, 52, 5, rows=8, across=17, burnt=False, th=.05))
    def over(u, v): a = -half + .02 + u * (2 * half - .04); v = .62 + .38 * v; r = (r0 + .13) * (1 - v * .80); return (math.sin(a) * r, v * 1.93 - .08, math.cos(a) * r), np.array([math.sin(a) * .8, .6, math.cos(a) * .8])
    L.append(turfed(over, 12, 12, 8, rows=3, across=2, burnt=False, th=.05))
    for s in (-1, 1): a = s * half; L += limb([(math.sin(a) * (r0 + .06), -.2, math.cos(a) * (r0 + .06)), (math.sin(a) * (r0 * .50 + .08), 1.24, math.cos(a) * (r0 * .50 + .10))], [.062, .052], '#a08763', 7 + s, 7)
    y = 1.17; L += limb([(-.42, y, .92), (0, y + .02, .97), (.42, y, .92)], [.050, .052, .050], '#a08763', 12, 7)
    for s in range(3): L += limb([(-.33 + s * .30, .03 + .01 * s, .95), (-.30 + s * .30, .05, -.95)], [.035, .032], BARKS[s], 80 + s, 5)
    return L
def stool():
    """on one leg: who falls asleep on it falls off it"""
    top = lathe([(.0005, .415), (.158, .412), (.170, .432), (.165, .452), (.0005, .455)], 15, '#a98a60', (0, 0, 0)); g = noise(np.hypot(top.p[:, 0], top.p[:, 1]) * 95, top.p[:, 2] * 0, top.p[:, 0] * 4); top.c = np.clip(top.c * (.80 + .36 * g)[:, None], 0, 1)
    return [top, haft([(.0, -.10, 0), (.01, .2, .0), (0, .43, 0)], [.022, .030, .036], WORN, 7, 4, 2)] + limb([(0, .16, 0), (.13, .27, .02)], [.012, .010], BARKS[1], 4, 5, False)
def sods():
    R = RND(23); L = []; k = 0
    for row, m in enumerate((5, 4, 3, 1)):
        for i in range(m):
            x, z = (i - (m - 1) / 2) * .40 + R.uniform(-.03, .03), R.uniform(-.05, .05); y = .045 + row * .082; a = R.uniform(-.14, .14); c, s = math.cos(a), math.sin(a); q = lambda u, h, v: (x + u * c * .18 - v * s * .14, y + h, z + u * s * .18 + v * c * .14); n = 6; P = np.zeros((n, n, 3)); C = np.zeros((n, n, 3))
            for I, u in enumerate(np.linspace(-1, 1, n)):
                for J, v in enumerate(np.linspace(-1, 1, n)): g = one(u * 2 + k * 3, v * 2.); P[I, J] = G(*q(u * (1 + .08 * (g - .5)), .032 + .024 * (g - .5) - .012 * max(abs(u), abs(v)) ** 4, v)); C[I, J] = hx(SOD[k % 4] if k % 3 else '#6a5038') * (.72 + .5 * g)
            L.append(sheet(P, np.clip(C, 0, 1), .066)); k += 1
            if k % 3: L.append(plant(tuple(G(*q(R.uniform(-.7, .7), .03, R.uniform(-.7, .7)))), R, 4, .075, .012, SOD, .8))
    return L
def pit():
    """where the turf was cut, strip beside strip: the earth bare in it, an edge of grass that stands"""
    n, m = 21, 25; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); R = RND(29); L = []
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(-1, 1, m)):
            g = one(u * 4 + 9, v * 4); e = max(abs(u), abs(v)); strip_ = abs((v * 2.5 + 10) % 1 - .5); step = ss(.42, .48, strip_); y = .020 + .018 * (g - .5) + .012 * step - .09 * ss(.90, 1., e) + (.02 if (int(v * 2.5 + 10) % 2) else 0.)
            P[i, j] = G(u * .92 + .05 * math.sin(v * 5), y, v * 1.22 + .05 * math.sin(u * 4)); C[i, j] = lerp(hx('#5d4835'), hx('#3f3126'), step) * (.75 + .5 * g)
    L.append(sheet(P, np.clip(C, 0, 1), .004))
    for i in range(22): L.append(ball(tuple(G(R.uniform(-.8, .8), .045, R.uniform(-1.1, 1.1))), (R.uniform(.02, .05), R.uniform(.02, .04), R.uniform(.015, .028)), i, hx(EARTH) * R.uniform(.8, 1.2), 6, 4, .3, 0))
    return L
# ---- the woodcutter's
def axe():
    """a ground flint in a birch haft, held where the work wants it: nought at the head, its edge along x"""
    L = [haft([(0, -.075, 0), (.004, .10, 0), (-.004, .45, 0), (.004, .76, 0)], [.021, .0165, .0150, .0170], ASH, 8, 8, 3)]; P = []
    for x, h, t in ((-.085, .026, .014), (-.045, .033, .020), (.02, .038, .021), (.075, .046, .013), (.118, .052, .002)): P.append((x, h, t))
    A = np.arange(8) / 8 * 6.2832; Q = np.array([[G(x, .008 + math.sin(a) * h, math.cos(a) * t) for a in A] for x, h, t in P]); C = np.zeros(Q.shape)
    for i in range(len(P)): C[i] = hx(['#6d6f6e', '#767a7a', '#808585', '#97a0a0', '#c2c9c6'][i]) * (.82 + .32 * noise(Q[i, :, 0] * 60, Q[i, :, 1] * 60, Q[i, :, 2] * 60))[:, None]
    return L + [loft(Q, np.clip(C, 0, 1), X_, X_, hx('#5f6262'))] + [wound(-.045, -.028, .024, '#8f7a52'), wound(.044, .066, .022, '#8f7a52')]
OAK = lambda s: lambda t, A, p: np.clip(lerp(hx('#7d705a'), hx('#8f8468'), ss(.35, .7, noise(p[:, 0] * 2 + s, np.cos(A) * 2, np.sin(A) * 2))[:, None]) * (.66 + .40 * ss(.30, .62, noise(p[:, 0] * 2.2 + s, np.cos(A) * 7, np.sin(A) * 7)) + .14 * noise(p[:, 0] * 12, np.cos(A) * 9 + s, np.sin(A) * 9))[:, None], 0, 1)
OAKS = lambda s, k: lambda t, A: k * (ss(.30, .62, noise(t * 14.0 + s, np.cos(A) * 7, np.sin(A) * 7)) - .5) + .10 * (noise(np.cos(A) * 1.6 + s, np.sin(A) * 1.6, t * 5) - .5)
LEAF = ['#56803a', '#6b9642', '#7fa84c', '#4c7336']
def bough(a, d, l, R, k=1.0):
    """an oak's branch with its leaves on, crooked as they are"""
    a, d = np.array(a, float), unit(np.array(d, float)); s = unit(np.cross(d, np.array([0, 1., .01]))); u = np.cross(s, d); c = a + d * l; b = a + d * l * .5 + s * R.uniform(-.10, .10) * l + u * .05; L = [tube(GG([tuple(a), tuple(b), tuple(c)]), [.030 * k, .020 * k, .008], 6, 5, hx('#776a53'))]
    for i in range(8):
        t = .30 + .70 * i / 7; q = (1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c; w = s * (1 if i % 2 else -1) * .26 * k * (1.2 - t * .5) + d * .16 + u * R.uniform(-.06, .12); e = q + w; L.append(tube(GG([tuple(q), tuple(e)]), [.010, .005], 4, 1, hx('#776a53')))
        for z in (.45, .8, 1.05): L.append(plant(tuple(G(*(q + w * z + u * .02))), R, 7, .125 * k, .052 * k, LEAF, .55))
    return L + [plant(tuple(G(*c)), R, 9, .14 * k, .055 * k, LEAF, .6)]
def rings(p, d, r, s=0.):
    """the end of a log: bark at the rim, pale, redder toward the heart, a ring for some of its years, and a crack"""
    o, d = np.array(p, float), unit(np.array(d, float)); c = np.array(G(*o)); K = [0, .003, .007, .010, .012, .013]
    def col(t, A, q):
        h = np.linalg.norm(q - c, axis=1) / r; g = noise(h * 34, np.cos(A) * .7 + s, np.sin(A) * .7); e = np.where(h > .93, 1., 0.); w = lerp(hx('#c4915a'), hx('#e6c88f'), ss(.45, .85, h)[:, None]); k = 1 - .45 * np.exp(-((A - 1.1 - s) / .05) ** 2) * ss(.95, .2, h); return np.clip(np.where(e[:, None] > 0, hx('#6f5a42'), w * (.80 + .32 * g)[:, None] * k[:, None]), 0, 1)
    return tube(GG([tuple(o + d * k) for k in K]), [r * 1.02, r * 1.0, r * .92, r * .66, r * .33, r * .01], 18, 14, col)
def oak():
    """she went down where he said: her bark on, her great limbs cut short or still with their leaves, chips where he cut"""
    R = RND(41); L = []; P = [(0, .47, 0), (1.2, .455, .02), (2.6, .43, .0), (3.6, .445, .08), (4.5, .46, .34), (5.5, .40, .60), (6.4, .34, .66)]; L.append(tube(GG(P), [.485, .445, .420, .370, .285, .220, .170], 26, 64, OAK(3), OAKS(3, .080)))
    L.append(rings(P[0], (-1, 0, 0), .47)); L.append(rings(P[-1], (1, -.06, .06), .165, 2))
    for i in range(8): z = -.26 + .07 * i; L.append(flat([[(.0, .52 + .02 * math.sin(i * 2), z), (-.10 - .07 * R.uniform(0, 1), .54, z + .02)], [(.0, .58, z + .05), (-.05 - .06 * R.uniform(0, 1), .57, z + .045)]], .012, '#e2c593'))      # the hinge she tore from
    def limb_(P, r, seed):
        L.append(tube(GG(P), r, 14, 20, OAK(seed), OAKS(seed, .07))); L.append(rings(P[-1], np.array(P[-1]) - np.array(P[-2]), r[-1] * .98, seed))
    limb_([(2.9, .44, .02), (3.6, .52, -.10), (4.4, .62, -.34), (5.2, .74, -.62), (5.75, .84, -.80)], [.290, .275, .225, .185, .160], 11); limb_([(2.75, .50, .08), (3.1, .95, .30), (3.30, 1.22, .42)], [.190, .160, .140], 13)
    limb_([(2.5, .42, -.20), (3.0, .34, -.62), (3.25, .30, -.90)], [.180, .140, .125], 17)
    for a, d, l in (((5.4, .52, .72), (.5, .55, .6), 1.25), ((5.9, .46, .72), (.55, .2, .8), 1.15), ((6.2, .46, .60), (.8, .55, -.1), 1.2), ((6.4, .34, .66), (1, .15, .2), 1.1), ((5.0, .84, -.62), (.3, .8, -.4), 1.1), ((5.5, .90, -.75), (.8, .5, -.2), 1.25), ((5.6, .74, -.86), (.5, .05, -.9), 1.2), ((5.8, .60, .45), (.6, .3, -.7), 1.0), ((4.7, .60, .55), (.2, .3, 1.), 1.0)): L.extend(bough(a, d, l, R, 1.15))
    return L
def lops():
    R = RND(43); L = []
    for i in range(9): a = R.uniform(-.5, .5) + (3.14 if i % 3 == 1 else 0); x, z = R.uniform(-.25, .25), R.uniform(-.45, .45); L += bough((x - math.cos(a) * .6, .07 + .055 * i, z - math.sin(a) * .5), (math.cos(a), .02, math.sin(a)), R.uniform(1.0, 1.35), R, 1.0)
    return L
def chips():
    """what the axe has thrown out, thickest at the tree"""
    R = RND(47); L = []
    for i in range(70): r = R.uniform(0, 1) ** 1.6 * 1.25 + .1; a = R.uniform(0, 6.28); q = np.array([math.cos(a) * r, .012 + .02 * math.exp(-r * 3), math.sin(a) * r]); d = R.uniform(0, 6.28); k = R.uniform(.030, .075); u = np.array([math.cos(d), R.uniform(-.2, .25), math.sin(d)]) * k; v = np.array([-math.sin(d), 0, math.cos(d)]) * k * .42; L.append(flat([[tuple(q - u - v), tuple(q - u + v)], [tuple(q + u - v), tuple(q + u + v)]], .007, ['#e2c593', CUT, '#cda671', '#b08a5a'][i % 4]))
    return L
# ---- the pedlar's
def wares():
    """his cloth on the grass: combs, needles in their case, beads on strings, two knives, spoons, a mirror of bronze"""
    n, m = 13, 10; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); L = []
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(-1, 1, m)): g = one(u * 2.4 + 5, v * 2.4); e = max(abs(u), abs(v)); P[i, j] = G(u * .58 + .02 * math.sin(v * 4), .042 + .026 * (g - .5) - .050 * ss(.82, 1., e), v * .40 + .02 * math.sin(u * 5)); C[i, j] = lerp(hx('#8c3f34'), hx('#c9a45c'), ss(.80, .84, e) * (1 - ss(.90, .93, e))) * (.78 + .38 * g)
    L.append(sheet(P, np.clip(C, 0, 1), .007)); y = .058
    def comb(x, z, a, l, c): d = np.array([math.cos(a), 0, math.sin(a)]); s = np.array([-math.sin(a), 0, math.cos(a)]); q = np.array([x, y, z]); return [flat([[tuple(q + d * l * u + s * (.004 - .010 * (1 - u * u))), tuple(q + d * l * u + s * .032)] for u in np.linspace(-1, 1, 7)], .009, c)] + [haft([tuple(q + d * l * u + s * .030), tuple(q + d * l * u + s * .062)], [.0028, .0016], c, 3, 1) for u in np.linspace(-.92, .92, 13)]
    for x, z, a, l, c in ((-.42, -.20, .2, .070, '#d9cba6'), (-.40, -.03, -.1, .060, '#cbb98d'), (-.41, .14, .15, .078, '#e0d4b4'), (-.22, -.18, 1.4, .058, '#d2c298')): L += comb(x, z, a, l, c)
    def beads(x, z, r, cols, k): return [ball(tuple(G(x + math.cos(a) * r * 1.25, y + .008, z + math.sin(a) * r)), (.0095, .0095, .0085), i, hx(cols[i % len(cols)]), 6, 4, 0, 0) for i, a in enumerate(np.linspace(0, 6.0, k))]
    L += beads(-.06, -.14, .072, ['#c8862e', '#d9a441', '#c8862e'], 19) + beads(.13, -.16, .066, ['#3f6f97', '#d8d2c2', '#3f6f97', '#a5392f'], 18) + beads(.03, .06, .080, ['#a5392f', '#d9a441', '#4f8a5c', '#d8d2c2'], 21)
    for i, (x, z, a) in enumerate(((.30, -.18, 1.3), (.38, -.17, 1.2))): d = np.array([math.cos(a), 0, math.sin(a)]); q = np.array([x, y + .004, z]); s = np.array([-math.sin(a), 0, math.cos(a)]); L += [haft([tuple(q - d * .055), tuple(q + d * .03)], [.0095, .0085], ['#5b432e', '#8a6844'][i], 6, 2), flat([[tuple(q + d * t - s * .008), tuple(q + d * t + s * w)] for t, w in ((.03, .008), (.09, .009), (.13, -.004))], .003, '#8f969a', '#b9bfc2')]
    L += [haft([(.24, y + .006, .05), (.34, y + .006, .09)], [.013, .012], '#d9cba6', 8, 2)] + [haft([(.36 + i * .014, y, .08 + i * .012), (.43 + i * .014, y, .11 + i * .012)], [.0022, .0010], '#efe6cc', 4, 1) for i in range(5)]
    mir = lathe([(.0005, .004), (.048, .004), (.052, 0), (.0005, 0)], 16, '#c79a4a', tuple(G(-.16, y + .002, .20))); L += [mir, haft([(-.11, y + .003, .20), (-.04, y + .003, .215)], [.006, .008], '#b98d44', 6, 1)]
    for i, (x, z, a) in enumerate(((.12, .24, .1), (.22, .25, -.1), (.42, .22, .5))): d = np.array([math.cos(a), 0, math.sin(a)]); q = np.array([x, y + .003, z]); L += [haft([tuple(q - d * .07), tuple(q + d * .03)], [.0045, .0055], '#a5855a', 5, 1), ball(tuple(G(*(q + d * .05))), (.030, .021, .009), i, hx('#a5855a'), 8, 5, 0, 0)]
    return L
# ---- the south's and the north's: Hroar's cart, Ymme's fork and traps, Brusi's line and his hide against the wind
def P_(a, b, w, t, up=(0, 1, 0), c=WORN, seed=0): return board(G(*a), G(*b), w, t, G(*up), c, seed, 4)
def wheel():
    """nought at its hub, it goes round x: six felloes, a spoke for each half of one, a nave of elm, the rim worn pale by the road"""
    L = []; R = .52; n = 6; rim = lambda a, r, x=0.: (x, math.cos(a) * r, math.sin(a) * r)
    for i in range(n):
        A = np.linspace(i, i + 1, 6) / n * 6.2832 + .012; Q = np.array([[G(*rim(a, r, x)) for x, r in ((-.035, R - .085), (.035, R - .085), (.038, R - .008), (.030, R), (-.030, R), (-.038, R - .008))] for a in A]); C = np.zeros(Q.shape)
        for j in range(6): k = .80 + .30 * noise(A * 9 + i, np.full(6, j * .7), np.full(6, i * 1.3)); C[:, j] = np.where(np.isin(j, (3, 4)), 1, 0) * hx('#a89a80') * k[:, None] + (0 if j in (3, 4) else 1) * hx(['#7d6749', '#86704f', '#74603f'][i % 3]) * k[:, None]
        L.append(loft(Q, np.clip(C, 0, 1), unit(Q[0].mean(0) - Q[1].mean(0)), unit(Q[-1].mean(0) - Q[-2].mean(0)), hx('#4c3c2a')))
    for i in range(12): a = (i + .5) / 12 * 6.2832; L.append(haft([rim(a, .07), rim(a, R - .07)], [.024, .017], WORN if i % 3 else ASH, 6, 2, i))
    L += [lathe_x([(-.13, .055), (-.12, .075), (-.05, .090), (.05, .090), (.12, .075), (.13, .055), (.13, .001)], '#6b563c'), lathe_x([(-.130, .001), (-.13, .055)], '#5a4833')]
    return L + [haft([(-.17, 0, 0), (.17, 0, 0)], [.030, .030], ASH, 8, 1, 2), haft([(.150, -.07, 0), (.150, .07, 0)], [.010, .008], ASH, 5, 1, 3)]
def lathe_x(prof, c):
    A = np.linspace(0, 6.2832, 15)[:-1]; Q = np.array([[G(x, math.cos(a) * r, math.sin(a) * r) for a in A] for x, r in prof]); k = np.array([[.80 + .34 * noise(np.array([math.cos(a) * 3]), np.array([math.sin(a) * 3]), np.array([x * 22]))[0] for a in A] for x, r in prof]); return loft(Q, np.clip(hx(c) * k[..., None], 0, 1), X_, -X_, hx('#4c3c2a'))
def cart():
    """the two shafts run on under the floor; she goes between them with the yoke before her withers. Nought is on the road under the axle; the wheels are things of their own and turn"""
    L = []; S = lambda s: [(s * .43, .60, -1.12), (s * .42, .66, .6), (s * .42, .76, 1.6), (s * .41, .90, 2.84)]
    for s in (1, -1): L += limb(S(s), [.050, .048, .042, .032], '#8d7a5c', 3 + s, 9)
    L += [haft([(-.62, .52, 0), (.62, .52, 0)], [.040, .040], WORN, 8, 3, 1)] + [P_((s * .43, .545, -.09), (s * .43, .545, .09), .09, .075, c='#6b563c', seed=5) for s in (1, -1)]
    for i, z in enumerate(np.linspace(-1.02, .98, 11)): L.append(P_((-.50 - .02 * (i % 3), .715, z), (.51 + .015 * ((i + 1) % 3), .715, z), .175, .028, seed=i, c=[WORN, '#8a7353', '#7b6547'][i % 3]))
    for s in (1, -1):
        for j, y in enumerate((.82, .995)): L.append(P_((s * (.50 + .02 * j), y, -1.06), (s * (.50 + .02 * j), y, 1.00), .145, .026, (s, 0, 0), ['#8a7353', '#7b6547'][j], 20 + j + s))
        for z in (-.96, -.02, .92): L += limb([(s * .535, .56, z), (s * .56, 1.17, z)], [.022, .018], BARKS[1], int(z * 9) % 7, 6)
    for j, y in enumerate((.82, .995)): L.append(P_((-.47, y, -1.06), (.47, y, -1.06), .145, .024, (0, 0, -1), ['#7b6547', '#8a7353'][j], 31 + j))
    L.append(P_((-.47, .82, 1.01), (.47, .82, 1.01), .145, .024, (0, 0, 1), '#8a7353', 35))
    # hops in long pale sacks, green where the mouth has come open; a keg of tallow under the tail
    for i, (x, z, r, h, c, o) in enumerate(((-.22, -.68, .25, .60, '#c9bb98', None), (.24, -.60, .24, .56, '#bfae88', '#93a04e'), (-.24, -.08, .25, .58, '#d0c4a2', None), (.23, .02, .25, .62, '#c4b48f', None), (-.20, .52, .24, .55, '#bba981', '#8c9a48'), (.25, .62, .23, .50, '#cdbf9c', None))): L += sack(G(x, .73, z), r, h, 60 + i, c, o is None, (.03 * (-1) ** i, .03), 1.0, 700, o)
    L += [q for q in cask_(0, .44, -.80)]
    # the yoke over her neck, its bow under it, thongs to the shafts
    L += [tube(GG([(-.50, 1.06, 2.80), (-.34, 1.14, 2.80), (-.15, 1.245, 2.80), (0, 1.265, 2.80), (.15, 1.245, 2.80), (.34, 1.14, 2.80), (.50, 1.06, 2.80)]), [.030, .040, .046, .046, .046, .040, .030], 9, 14, hx('#8f7448'))]
    L += [tube(GG([(-.235, 1.22, 2.80), (-.25, .94, 2.82), (-.17, .62, 2.86), (0, .52, 2.88), (.17, .62, 2.86), (.25, .94, 2.82), (.235, 1.22, 2.80)]), [.013], 6, 16, hx('#a08a5c'))]
    for s in (1, -1): L += [cord([G(s * .46, 1.09, 2.80), G(s * .45, .98, 2.82), G(s * .41, .90, 2.80)], .009, '#6b4a30', sides=4), lash((s * .41, .90, 2.79), .040, (0, .05, 1), 4, 3)]
    return L
def cask_(x, y, z):          # hung under the floor by two withies: what the wheel wants when it screams
    P = [(.085, -.13), (.105, -.06), (.110, 0), (.105, .06), (.085, .13)]; A = np.linspace(0, 6.2832, 13)[:-1]; Q = np.array([[G(x + d, y + math.cos(a) * r, z + math.sin(a) * r) for a in A] for r, d in P]); C = np.array([[hx('#8a6d47') * (.85 + .2 * (i % 2)) for i in range(12)] for _ in P]); return [loft(Q, np.clip(C, 0, 1), X_, -X_, hx('#9c8157'))] + [cord([G(x + d, y + .27, z), G(x + d, y + .11, z + .09), G(x + d, y - .115, z), G(x + d, y + .11, z - .09), G(x + d, y + .27, z)], .007, BAST, sides=3) for d in (-.08, .08)]
def eelfork():
    """a long pole of ash and five flat springing tines of iron between which an eel is caught, not stuck. Nought where they end"""
    L = [haft([(0, .30, 0), (.004, 1.0, 0), (-.004, 1.8, .004), (0, 2.45, 0)], [.021, .0185, .0175, .0150], ASH, 8, 12, 5)]
    for i, x in enumerate((-.075, -.038, 0, .038, .075)): L.append(flat([[(x * .55 - .010, .315, 0), (x * .55 + .010, .315, 0)], [(x * 1.02 - .013, .18, .004), (x * 1.02 + .013, .18, .004)], [(x * 1.12 - .013, .06, 0), (x * 1.12 + .013, .06, 0)], [(x * 1.0 - .006, .0, 0), (x * 1.0 + .006, .0, 0)]], .005, ['#5b5e60', '#686c6e'][i % 2]))
    return L + [flat([[(-.055, .30, 0), (-.055, .335, 0)], [(.055, .30, 0), (.055, .335, 0)]], .014, '#54575a'), wound(.33, .43, .024, '#3f3b36')]
def eelpot():
    """a trap of withies lying on its side: wide where they go in, and no way out"""
    L = []; prof = [(-.42, .155), (-.36, .125), (-.20, .128), (0, .130), (.20, .115), (.34, .075), (.42, .040)]; R = RND(53); n = 18
    for i in range(n): a = i / n * 6.2832; L.append(tube(GG([(x, .13 + math.cos(a) * r, math.sin(a) * r) for x, r in prof]), [.0062], 4, 10, hx(['#8a744c', '#9c855a', '#776340'][i % 3])))
    for x in (-.40, -.30, -.18, -.06, .06, .18, .28, .37): r = np.interp(x, [p[0] for p in prof], [p[1] for p in prof]) + .004; L.append(tube(GG([(x, .13 + math.cos(a) * r, math.sin(a) * r) for a in np.linspace(0, 6.2832, 15)]), [.0070], 4, 14, hx('#6f5c3b')))
    for i in range(10): a = i / 10 * 6.2832; L.append(tube(GG([(-.42, .13 + math.cos(a) * .150, math.sin(a) * .150), (-.14, .13 + math.cos(a) * .035, math.sin(a) * .035)]), [.0055, .0040], 4, 2, hx('#97825a')))
    return L
def windhide():
    """a hide on three stakes, its foot let into the snow: it stands behind his back, bent round him"""
    n, m = 19, 9; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); L = []
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(0, 1, m)):
            g = one(u * 3 + 2, v * 3.); y = v * (1.02 + .10 * (1 - abs(u)) + .03 * math.sin(u * 9)) - .06; sag = .045 * math.sin(v * 3.14) * math.sin((u + 1) * 3.14) ** 2; P[i, j] = G(u * .92, y, .34 * u * u + sag + .02 * (g - .5)); C[i, j] = lerp(hx('#a98f70'), hx('#7a6148'), ss(.35, .75, g)) * (.80 + .28 * one(u * 14, v * 11.)) * (1.06 if v > .93 or abs(u) > .95 else 1.)
    L.append(sheet(P, np.clip(C, 0, 1), .009))
    for u in (-.90, 0, .90): z = .34 * u * u - .035; L += limb([(u * .94, -.25, z), (u * .93, .6, z - .01), (u * .92, 1.18 + .06 * (1 - abs(u)), z - .02)], [.021, .019, .015], BARKS[3], int(u * 5) + 7, 6); L.append(lash((u * .92, .98 + .08 * (1 - abs(u)), z), .030, (0, 1, 0), 3))
    return L
def jig():
    """a stick as long as a forearm, notched, the line wound along it; held at its near end"""
    L = [haft([(0, -.07, 0), (0, .10, 0), (.005, .33, 0)], [.0095, .0085, .0060], ASH, 6, 4, 9)]
    for i in range(7): L.append(cord([G(-.012 - .001 * i, .02 + .005 * i, .004), G(-.012, .12, .010 + .001 * i), G(-.010 + .002 * i, .22 - .004 * i, .004)], .0022, '#cfc7ae', sides=3))
    return L + [wound(.315, .335, .008, '#cfc7ae')]
def seat():
    """a bucket stood on its head: the good seat on the ice. Its bail lies on the ground beside it, a bit of sheepskin over its bottom"""
    r, h = .185, .36; st = lambda A, z, i: np.clip(hx('#8f7351') * (.80 + .30 * noise(np.floor(A / 6.2832 * 12 + .01) * 5.3, z * 3, z * 0))[:, None] * np.where(np.abs((A / 6.2832 * 12) % 1) < .10, .66, 1.)[:, None], 0, 1)
    L = [lathe([(r - .02, .0), (r, .0), (r * .86, h), (r * .80, h), (r * .78, h - .022), (.0005, h - .022)], 12, st, (0, 0, 0))]
    L += [tube([G(math.cos(a) * q, y, math.sin(a) * q) for a in np.linspace(0, 6.2832, 17)], [.008], 5, 16, lambda t, A, p: np.tile(hx('#a08456'), (len(p), 1))) for y, q in ((.07, r * .985 + .004), (.095, r * .98 + .004), (.29, r * .89 + .004))]
    L.append(cord([G(math.cos(a) * .20 + .02, .012 + .02 * abs(math.sin(a)), math.sin(a) * .30 + .02) for a in np.linspace(-.2, math.pi + .2, 24)], .010, '#8a7450', sides=4))
    n = 9; P = np.zeros((n, n, 3)); C = np.zeros((n, n, 3))
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(-1, 1, n)): q = max(abs(u), abs(v)); a = math.atan2(v, u); d = q * (.205 + .02 * one(math.cos(a) * 2, math.sin(a) * 2, 5)); P[i, j] = G(math.cos(a) * min(d, .172), h + .022 + .008 * one(u * 4, v * 4, 3) - max(0, d - .165) * 1.6, math.sin(a) * min(d, .172)); C[i, j] = hx('#d9cfb8') * (.82 + .30 * one(u * 9, v * 9, 7))
    return L + [sheet(P, np.clip(C, 0, 1), .020)]
def sledge_():
    """the wood sledge of src/doings_more.gd (life_things.py, sledge) without its rope, which follows his shoulder in the game; a lantern's post at its prow. Nought is on the ground under his heels when he draws it"""
    t = open(os.path.join(HERE, 'life_things.py'), encoding='utf8').read().replace('\r\n', '\n'); t = t[t.index('def sledge():'):t.index('for n, f in dict(')]; k = t.index("    for q in (-1, 1): L.append(cord([G(q * .24, .20, -.92)"); g = dict(globals()); exec(t[:k] + '    return L\n', g); L = g['sledge']()
    L += limb([(0, .20, -1.13), (.004, .66, -1.115), (0, 1.13, -1.10), (.01, 1.17, -1.03), (0, 1.14, -.95)], [.021, .019, .016, .013, .009], BARKS[3], 3, 6)
    return L + [lash((0, .24, -1.13), .030, (0, 1, 0), 3), haft([(-.12, .20, -1.13), (.12, .20, -1.13)], .016, ASH, 5, 1, 1)]
def icehole():
    """what he has thrown up round the hole he cut: crushed ice and wet snow"""
    R = RND(59); L = []
    for i in range(54): a = R.uniform(0, 6.28); r = .30 + abs(R.normal(0, .11)); k = R.uniform(.022, .060) * (1.25 - r); L.append(ball(tuple(G(math.cos(a) * r, k * .35, math.sin(a) * r)), (k * 1.2, k, k * .72), i, hx(['#dfeaf0', '#c4dbe6', '#eef4f6', '#a9cadb'][i % 4]), 6, 4, .35, 0))
    return L
for n, f in dict(way_wheel=wheel, way_cart=cart, way_eelfork=eelfork, way_eelpot=eelpot, way_windhide=windhide, way_jig=jig, way_icehole=icehole, way_sledge=sledge_, way_bucket=seat, way_stake=stake, way_frame=frame, way_oars=oars, way_tub=tub, way_stack=stack, way_log=trunk, way_earth=earth, way_farm=farm, way_snare=snare, way_spread=spread, way_flowers=flowers, way_bunch=held, way_heap=heap_, way_hut=hut, way_stool=stool, way_sods=sods, way_pit=pit, way_axe=axe, way_oak=oak, way_lops=lops, way_chips=chips, way_wares=wares).items():
    if want(n): out(n, f(), share=.30)
O.save()
