"""KEEP=1 blender -b --factory-startup -P tools/sculpt/roundwood.py -- <work>/roundwood : the thick round timbers he builds with (Robin, 2026-12-30: "We need thick round beams so you can actually see them on the edges of the house"):
pine logs with the bark off, a little uneven, their knots and the long cracks they dry in, the ends cut across and pale. Lengthwise along x about nought, .16 thick from the middle; roundA two metres, roundB 2.8, three of each.
What lies past the length (|x| > half of it) is the cut end: game/src/timbers.gd lays one out to the length there is, and leaves the end away where the next goes on. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
RAD = .16; BASE = ['#ad8a5f', '#a5845c', '#b59166']; BAST = '#8a6240'; DARK = '#4a3424'; CUT = '#d9b985'; NA = 18
def one(name, half, seed):
    R = np.random.RandomState(seed); L = half * 2; base = hx(BASE[seed % 3]); kn = [(R.uniform(-half + .16, half - .16), R.uniform(0, 6.283), R.uniform(.017, .029)) for _ in range(int(L * 2.6))]
    edge = lambda x: ss(half, half - .10, np.abs(x))                                    # at its ends every log is the same round, so that two in line meet
    near_ = lambda x, A, k: np.sqrt((x - k[0]) ** 2 + (RAD * np.angle(np.exp(1j * (A - k[1])))) ** 2)
    def rad(x, A):
        x, A = np.broadcast_arrays(np.asarray(x, float), np.asarray(A, float)); q = noise(np.cos(A) * 1.5 + seed, np.sin(A) * 1.5, x * .8 + 7) - .5; h = noise(np.cos(A) * 4 + seed, np.sin(A) * 4, x * 1.9 + 3) - .5; r = 1 + (.13 * q + .045 * h) * edge(x)
        for k in kn: r = r + .085 * np.exp(-(near_(x, A, k) / .062) ** 2) * edge(x)
        return RAD * r
    def at(x, A, lift=0.0): x, A = np.broadcast_arrays(np.asarray(x, float), np.asarray(A, float)); r = rad(x, A) + lift; return np.stack([x, np.cos(A) * r, np.sin(A) * r], -1)
    def tone(x, A):
        x, A = np.broadcast_arrays(np.asarray(x, float), np.asarray(A, float)); s = noise(np.cos(A) * 7 + seed, np.sin(A) * 7, x * .9); t = noise(np.cos(A) * 2.3 + seed + 9, np.sin(A) * 2.3, x * 1.4); c = base * (.80 + .30 * s + .16 * t)[..., None]
        b = ss(.60, .72, noise(np.cos(A) * 3.1 + seed + 21, np.sin(A) * 3.1, x * 1.1)) * .50; c = lerp(c, hx(BAST) * (.9 + .3 * s)[..., None], b[..., None])       # bast that the iron left, in long strips
        for k in kn: d = near_(x, A, k); c = lerp(c, base * .62, (np.exp(-(d / (k[2] * 2.1)) ** 2) * .75)[..., None])
        return c * (1 - .30 * ss(half - .012, half, np.abs(x)))[..., None]
    X = np.concatenate([[-half, -half + .012], np.linspace(-half + .11, half - .11, int(round(L / .115))), [half - .012, half]]); A = np.arange(NA) / NA * 6.28319; XX, AA = np.meshgrid(X, A, indexing='ij'); P = at(XX, AA); C = tone(XX, AA); m = len(X)
    i, k = np.meshgrid(np.arange(m - 1), np.arange(NA), indexing='ij'); a, b = (i * NA + k).ravel(), (i * NA + (k + 1) % NA).ravel(); f = np.concatenate([np.stack([a, b, b + NA], 1), np.stack([a, b + NA, a + NA], 1)]); s = Skin(P.reshape(-1, 3), f); s.normals()
    if (s.n * (s.p * V(0, 1, 1))).sum(1).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = C.reshape(-1, 3); out = [s]
    def strip(x0, x1, a0, a1, w, c, lift, n, wob=.0, sd=0, p=1.0):                      # a line that lies on it, thin at both ends
        t = np.linspace(0, 1, n + 1); x = lerp(x0, x1, t); aa = lerp(a0, a1, t) + wob * (noise(t * 5 + sd, sd * 1.7) - .5) / RAD; h = w * .5 * np.maximum(.04, np.sin(np.pi * np.clip(t, .0, 1)) ** p) / RAD; q = np.stack([at(x, aa - h, lift), at(x, aa + h, lift)], 1).reshape(-1, 3); g = np.array([z for j in range(n) for z in ((2 * j, 2 * j + 1, 2 * j + 3), (2 * j, 2 * j + 3, 2 * j + 2))]); y = Skin(q, g); o = q * V(0, 1, 1); o /= np.linalg.norm(o, axis=1, keepdims=True)
        if (np.cross(q[g[:, 1]] - q[g[:, 0]], q[g[:, 2]] - q[g[:, 0]]) * o[g[:, 0]]).sum() < 0: y.f = g[:, ::-1]
        y.n = o; y.c = np.clip(np.repeat(np.atleast_2d(c(x, aa)) if callable(c) else np.tile(np.asarray(c, float), (n + 1, 1)), 2, 0), 0, 1); return y
    for j in range(int(L * 21)):                                                       # the grain, drawn
        l = R.uniform(.10, .42); x0 = R.uniform(-half + .02, half - .02 - l); a0 = R.uniform(0, 6.283); out.append(strip(x0, x0 + l, a0, a0 + R.uniform(-.05, .05), R.uniform(.004, .008), lambda x, aa: tone(x, aa) * .66, .0014, 4, .012, j + seed))
    for j in range(2 + seed % 2):                                                      # it cracked as it dried
        l = R.uniform(.45, min(1.25, L * .5)); x0 = R.uniform(-half + .04, half - .04 - l); a0 = (j * 2.2 + seed) % 6.283 + R.uniform(-.3, .3); tw = R.uniform(-.16, .16); w = R.uniform(.009, .014); out += [strip(x0 - .02, x0 + l + .02, a0 - .001, a0 + tw, w * 2.1, lambda x, aa: tone(x, aa) * .80, .0016, 12, .035, 40 + j + seed, .8), strip(x0, x0 + l, a0, a0 + tw, w, hx(DARK), .0024, 12, .035, 40 + j + seed, .7)]
    for (x, a0, e) in kn:                                                              # its knots
        B = np.arange(9) / 9 * 6.28319; q = np.concatenate([at(x + np.cos(B) * e * z * 1.35, a0 + np.sin(B) * e * z / RAD, .0018 + .0008 * n) for n, z in enumerate((1.5, 1.0, .72))] + [at(np.array([x]), np.array([a0]), .0040)]); g = np.array([z for t in (0, 9) for i_ in range(9) for z in ((t + i_, t + (i_ + 1) % 9, t + 9 + (i_ + 1) % 9), (t + i_, t + 9 + (i_ + 1) % 9, t + 9 + i_))] + [(18 + i_, 18 + (i_ + 1) % 9, 27) for i_ in range(9)]); y = Skin(q, g); o = q * V(0, 1, 1); o /= np.linalg.norm(o, axis=1, keepdims=True)
        if (np.cross(q[g[:, 1]] - q[g[:, 0]], q[g[:, 2]] - q[g[:, 0]]) * o[g[:, 0]]).sum() < 0: y.f = g[:, ::-1]
        y.n = o; y.c = np.concatenate([np.tile(base * .80, (9, 1)), np.tile(base * .46, (9, 1)), np.tile(hx('#7c5434'), (9, 1)), [hx('#4a3020')]]); out.append(y)
    for e in (-1, 1):                                                                  # the cut across it: its edge taken off, the rings of its years, two cracks from the heart
        ring = at(np.full(NA, e * (half + .0008)), A); r2 = ring * V(1, .90, .90) + V(e * .017, 0, 0); q = np.concatenate([ring, r2]); g = np.array([z for i_ in range(NA) for z in ((i_, (i_ + 1) % NA, NA + (i_ + 1) % NA), (i_, NA + (i_ + 1) % NA, NA + i_))]); y = Skin(q, g); o = unit_rows(q * V(0, 1, 1)) + V(e, 0, 0)
        if (np.cross(q[g[:, 1]] - q[g[:, 0]], q[g[:, 2]] - q[g[:, 0]]) * o[g[:, 0]]).sum() < 0: y.f = g[:, ::-1]
        y.n = unit_rows(o); y.c = np.concatenate([np.tile(base * .70, (NA, 1)), np.tile(hx(CUT) * .92, (NA, 1))]); h = face(r2, V(e, 0, 0), CUT, seed + (e > 0) * 5, k=6); h.c = lerp(np.tile(hx(CUT) * .96, (len(h.c), 1)), h.c, .55); out += [y, h]
    O.add(name, join(out))
def unit_rows(a): return a / (np.linalg.norm(a, axis=1, keepdims=True) + 1e-9)
for i in range(3): one('roundA%d' % i, 1.0, 3 + i * 4); one('roundB%d' % i, 1.4, 5 + i * 4)
O.save()
