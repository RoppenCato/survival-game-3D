"""KEEP=1 blender -b --factory-startup -P tools/sculpt/leanto.py -- <work>/leanto : the shelter he can raise before he builds houses (Robin, 2026-12-30: "like 5-6 basic building stuff that you need to get around, like workbench, a
fire and what else there could be?"): a gapskjul, as men in the woods have always made it. Two forked poles, a ridge between them, rafters down to the ground behind, bark on them and spruce boughs over it, laid from below and up.
Metres, z up, open toward -y; the straw bed lies under it along x. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
R_ = np.random.RandomState(12); FY, BY, TOP, HW = -1.06, 1.34, 2.02, 1.24
BARK = ['#6b4f38', '#775a40', '#5f4632']; POLE = ['#7a6046', '#6d543c', '#866a4d']
slope = lambda t: V(0, FY + (BY - FY) * t, TOP * (1 - t)); D = unit(slope(1) - slope(0)); N = unit(V(0, -D[2], D[1])); N = N if N[2] > 0 else -N; LEN_ = np.linalg.norm(slope(1) - slope(0))
at = lambda x, u, h=0.0: V(x, 0, 0) + slope(0) + D * (u * LEN_) + N * h          # u: nought at the ridge, one at the ground behind
def pole(P, r0, r1, c, seed, sides=8):
    P = [V(*p) for p in P]; n = max(5, int(sum(np.linalg.norm(b - a) for a, b in zip(P[:-1], P[1:])) / .16))
    return tube(P, [r0, (r0 + r1) / 2, r1], sides, n, lambda t, A, p: hx(c) * (.74 + .46 * noise(p[:, 0] * 9 + seed, p[:, 1] * 9, p[:, 2] * 5))[:, None], lambda t, A: .16 * (noise(np.cos(A) * 1.4 + seed, np.sin(A) * 1.4, t * 6) - .5))
def cutend(p, d, r): return stud(p, d, r, .012, '#cdaa77', 1.05)
L = []
for s in (-1, 1):          # the forked poles, dug in; the fork's short arm
    x = s * HW; f = V(x, FY - .02, TOP - .02)
    L += [pole([(x + s * .05, FY + .03, -.42), (x + s * .02, FY, 1.0), f, (x - s * .015, FY - .085, TOP + .17)], .050, .034, POLE[0], 3 + s), pole([f - V(0, 0, .10), (x, FY + .07, TOP + .06), (x, FY + .115, TOP + .20)], .036, .026, POLE[1], 9 + s)]
    L += [cutend((x - s * .015, FY - .085, TOP + .17), (0, -.4, 1), .031), cutend((x, FY + .115, TOP + .20), (0, .3, 1), .024)]
    L += [cord([(x + .052 * math.cos(a), FY + .052 * math.sin(a), TOP - .055 + .011 * a / 2.2) for a in np.linspace(0, 6.2832 * 4, 52)], .0075, '#b49a6a')]
rz = TOP + .055
L += [pole([(-HW - .22, FY, rz + .01), (0, FY + .01, rz - .012), (HW + .20, FY, rz)], .046, .040, POLE[2], 21), cutend((-HW - .22, FY, rz + .01), (-1, 0, 0), .044), cutend((HW + .20, FY, rz), (1, 0, 0), .037)]
for i, x in enumerate(np.linspace(-HW + .02, HW - .02, 6)):          # rafters, over the ridge a hand's breadth, into the ground behind
    j = R_.uniform(-.03, .03, 3); a, b = at(x + j[0], -.075 - .03 * (i % 3), .085), at(x + j[1], 1.10, .035)
    L += [pole([a, at(x + j[2], .5, .066), b], .031, .037, POLE[i % 3], 30 + i, 7), cutend(a, -D, .028)]
L += [pole([at(-HW - .08, u, .118), at(0, u + .008, .112), at(HW + .08, u - .006, .118)], .021, .018, POLE[(k + 1) % 3], 50 + k, 6) for k, u in enumerate((.16, .42, .68, .90))]
# bark in slabs, each course over the one below
for k, (u0, u1) in enumerate(((.66, 1.045), (.40, .74), (.14, .48), (-.045, .22))):
    n = 5; e = np.linspace(-HW - .05, HW + .05, n + 1)
    for i in range(n):
        a, b = e[i] - .05, e[i + 1] + .05; h = .150 + .012 * (i % 2); m1, m2 = 6, 7; s, t = np.meshgrid(np.linspace(0, 1, m1), np.linspace(0, 1, m2), indexing='ij'); q = i * 7 + k * 31
        rag = .030 * (noise(s * 7 + q, k) - .5); u = lerp(u0, u1, t) + np.where(t > .99, rag, 0) + np.where(t < .01, -rag * .4, 0); P = np.zeros((m1, m2, 3))
        for y in range(m1):
            for z in range(m2): P[y, z] = at(lerp(a, b, s[y, z]), u[y, z], h + .030 * t[y, z] + .035 * (2 * s[y, z] - 1) ** 2 * (.4 + t[y, z]) + .018 * (noise(s[y, z] * 3 + q, t[y, z] * 3) - .5))
        L.append(sheet(P, hx(BARK[(i + k) % 3]) * (.70 + .62 * noise(s * 13 + q, t * 2.2))[..., None], .014))
# spruce boughs over it: a twig, and its side shoots hanging to both sides, flat
G0, G1, G2 = hx('#2f4a2c'), hx('#46673a'), hx('#6d8a48')
def bough(p, way, up, ln, wd, seed, n=9):
    r = np.random.RandomState(seed); S = unit(np.cross(way, up)); P, F, C = [], [], []; g = r.uniform(.84, 1.14); bend = r.uniform(-.10, .10)
    def blade(a, d, l, w, c0, c1):
        o = unit(np.cross(d, up)) * w; b = len(P); m = a + d * l * .45 + up * .012; P.extend([a - o * .35, a + o * .35, m - o, m + o, a + d * l - up * .035]); C.extend([c0 * .72, c0 * .72, c0, c0 * 1.06, c1]); F.extend([(b, b + 1, b + 3), (b, b + 3, b + 2), (b + 2, b + 3, b + 4)])
    for i in range(n):
        t = i / (n - 1); a = p + way * (ln * t) + S * (bend * ln * t * t) + up * (.030 * math.sin(t * 3.0) + .010); w = wd * (.55 + .62 * math.sin(min(1, t * 1.25 + .12) * 2.6)) * r.uniform(.85, 1.12)
        for s in (-1, 1): blade(a, unit(S * s * (.92 - .35 * t) + way * (.62 + .5 * t) - up * .10), w, .030 + .012 * r.rand(), lerp(G0, G1, r.rand()) * g, lerp(G1, G2, t * .8 + .2 * r.rand()) * g)
    blade(p + way * ln * .97, way, wd * .5, .032, G1 * g, G2 * g); s = Skin(np.array(P), np.array(F)); s.normals()
    if (s.n @ up).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.n = s.n * .35 + up * .65; s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); s.c = np.clip(np.array(C), 0, 1); return s
for k, u in enumerate(np.linspace(.86, -.05, 8)):
    n = 9
    for i in range(n):
        x = -HW - .02 + (i + .5 * (k % 2)) * (2 * HW + .04) / (n - .5) + R_.uniform(-.05, .05); q = unit(D + V(R_.uniform(-.22, .22) + .10 * x / HW, 0, 0)); L.append(bough(at(x, u, .205 + .010 * (i % 3) + .004 * k), unit(q + N * -.02), N, R_.uniform(.46, .60), R_.uniform(.17, .22), 100 + k * 20 + i))
for i, x in enumerate(np.linspace(-HW, HW, 9)): L.append(bough(at(x, -.045, .225), unit(-D * .55 + V(R_.uniform(-.3, .3), -.5, -.55)), unit(N + V(0, -.4, 0)), .30, .15, 400 + i, 7))      # a fringe over the ridge
for sx in (-1, 1): L += [bough(at(sx * (HW + .05), u, .17), unit(V(sx * .55, 0, 0) + D * .7 - N * .35), unit(N + V(sx * .5, 0, 0)), .34, .16, 430 + int(u * 100) + sx, 7) for u in np.linspace(.04, .90, 8)]
# two poles laid over the boughs hold them down, bound at the ends
for k, u in enumerate((.30, .72)):
    L += [pole([at(-HW - .16, u, .250), at(0, u + .012, .262), at(HW + .17, u - .01, .248)], .026, .022, POLE[k], 70 + k, 7), cutend(at(-HW - .16, u, .250), (-1, 0, 0), .024), cutend(at(HW + .17, u - .01, .248), (1, 0, 0), .020)]
L += [ball((math.cos(t) * .11 + s * (HW + .04), FY + math.sin(t) * .11, -.012), (.070, .062, .050), 5 + i, hx('#8d8c84') * (.82 + .24 * (i % 3) / 2), 9, 6, .10, 0) for s in (-1, 1) for i, t in enumerate(np.linspace(.3, 5.9, 5))]          # stones round their feet
add('leanTo', L, .035)
O.save()
