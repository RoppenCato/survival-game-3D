"""The bag and he himself as real things: carved oak and sewn leather, cut as a relief and lit from the upper left.
    python tools/ui/carve.py [out dir] [only,these]      (writes game/ui/art/*.png and carved.json: how wide each is, how far its corners reach)
Drawn at twice the size they stand at (900 units down the screen), worked at four times. Needs numpy and Pillow only.
A height for every point (what is cut, what stands up) gives the light; the colour is oak, leather, iron or linen; the ink line lies heavier on the shadow side."""
import json, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '../../game/ui/art')
ONLY = sys.argv[2].split(',') if len(sys.argv) > 2 else []
S = 4                                    # points to a unit while working; half of it when written
TAU = np.pi * 2
INK = np.array([31, 19, 12]) / 255.0
SPEC = {}

def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * (t[..., None] if isinstance(t, np.ndarray) else t)

def grid(w, h):
    y, x = np.mgrid[0:int(h * S), 0:int(w * S)].astype(np.float32)
    return (x + 0.5) / S, (y + 0.5) / S

def blur(a, s):
    """About a gaussian, s in units: three boxes."""
    r = max(1, int(round(s * S * 0.98)))
    for ax in (0, 1):
        for _ in range(3):
            p = np.pad(a, [(r + 1, r) if i == ax else (0, 0) for i in range(2)], mode='edge').cumsum(ax, dtype=np.float64)
            n = a.shape[ax]
            a = ((np.take(p, range(2 * r + 1, 2 * r + 1 + n), ax) - np.take(p, range(0, n), ax)) / (2 * r + 1)).astype(np.float32)
    return a

def noise(shape, fx, fy, seed):
    """Smooth, 0 to 1; fx, fy: how far apart its hills are, in units."""
    h, w = shape
    g = np.random.default_rng(seed).random((int(h / (fy * S)) + 4, int(w / (fx * S)) + 4)).astype(np.float32)
    im = Image.fromarray(g).resize((int(g.shape[1] * fx * S) + 1, int(g.shape[0] * fy * S) + 1), Image.BICUBIC)
    return np.asarray(im)[int(fy * S):int(fy * S) + h, int(fx * S):int(fx * S) + w]

def fbm(shape, fx, fy, seed, n=4):
    o = 0; a = 0.5
    for k in range(n):
        o = o + a * noise(shape, max(0.4, fx / 2 ** k), max(0.4, fy / 2 ** k), seed + k); a *= 0.5
    return o / (1 - 0.5 ** n)

# ---- what it is made of: [its colour, how rough it is] ----

def oak(shape, seed, base='#74502f', dark='#452c19', upright=False, plank=0):
    if upright:
        c, r = oak(shape[::-1], seed, base, dark, False, plank)
        return c.transpose(1, 0, 2), r.T
    h, w = shape
    y = (np.arange(h, dtype=np.float32) / S)[:, None]
    warp = fbm(shape, 150, 24, seed, 3) * 34
    ring = (y + warp) / 7.5
    band = 0.5 + 0.5 * np.sin(ring * TAU * 0.5 + 3 * fbm(shape, 60, 9, seed + 9, 2))
    fine = fbm(shape, 46, 1.5, seed + 20, 3)
    pore = step(0.66, 0.80, noise(shape, 9, 0.55, seed + 31)) * step(0.35, 0.75, band)
    t = np.clip(0.50 * band + 0.75 * (fine - 0.5) + 0.42 * (fbm(shape, 120, 40, seed + 40, 3) - 0.5) + 0.22, 0, 1)
    c = mix(rgb(dark), rgb(base), t)
    c = c * (1 - 0.20 * pore)[..., None]
    r = 0.12 * band + 0.10 * fine - 0.20 * pore
    if plank:
        k = np.floor((y + 0.0) / plank); d = np.abs((y / plank - k) - 0.5) * plank
        tone = np.random.default_rng(seed + 7).random(64)[k.astype(int) % 64] - 0.5
        c = c * (1 + 0.16 * tone)[..., None]
        r = r - 1.6 * step(plank / 2 - 1.1, plank / 2 - 0.2, d)
    return c.astype(np.float32), r.astype(np.float32)

def leather(shape, seed, base='#6d4226', dark='#432414'):
    h, w = shape
    rng = np.random.default_rng(seed)
    cell = 2.3
    gx, gy = int(w / (cell * S)) + 3, int(h / (cell * S)) + 3
    pts = (rng.random((gy, gx, 2)) + np.stack(np.meshgrid(np.arange(gx), np.arange(gy)), -1) - 1) * cell
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) / S
    cx, cy = (xx / cell).astype(int) + 1, (yy / cell).astype(int) + 1
    d1 = np.full(shape, 9e9, np.float32); d2 = d1.copy()
    for j in (-1, 0, 1):
        for i in (-1, 0, 1):
            p = pts[np.clip(cy + j, 0, gy - 1), np.clip(cx + i, 0, gx - 1)]
            d = np.hypot(xx - p[..., 0], yy - p[..., 1]).astype(np.float32)
            d2 = np.minimum(d2, np.maximum(d1, d)); d1 = np.minimum(d1, d)
    crack = 1 - step(0.0, 0.42, d2 - d1)
    worn = fbm(shape, 70, 60, seed + 3, 4)
    c = mix(rgb(dark), rgb(base), np.clip(0.55 + 1.5 * (worn - 0.5) + 0.35 * (fbm(shape, 7, 7, seed + 8, 3) - 0.5), 0, 1))
    c = c * (1 - 0.16 * crack)[..., None]
    return c.astype(np.float32), (-0.10 * crack + 0.9 * (fbm(shape, 34, 28, seed + 11, 3) - 0.5)).astype(np.float32)

def iron(shape, seed):
    c = mix(rgb('#35312d'), rgb('#5e5850'), fbm(shape, 9, 9, seed, 4))
    return c.astype(np.float32), 0.5 * fbm(shape, 4, 4, seed + 2, 3)

def light(c, H, k=1.0, soft=0.30, deep=0.55):
    """Lit from the upper left; the far side of what stands up lies in ink, the hollows are darker."""
    H = H.astype(np.float32)
    gy, gx = np.gradient(blur(H, 0.22) * S)
    n = np.sqrt(gx * gx + gy * gy + 1.0 / (k * k))
    d = (0.48 * gx + 0.62 * gy + 0.62 / k) / n - 0.62        # 0 on the level
    o = c * (1 + np.where(d > 0, 0.85, 1.0) * d)[..., None]
    warm = np.clip(d, 0, 1)[..., None] * np.array([0.20, 0.14, 0.05])
    cool = np.clip(-d, 0, 1)[..., None] * np.array([-0.02, -0.005, 0.03])
    o = o + warm + cool
    low = np.clip(blur(H, 3.0) - H, 0, 4) / 4
    return np.clip(o * (1 - deep * low)[..., None], 0, 1)

def ink(c, m, a=1.0, col=INK): return mix(c, col, np.clip(m * a, 0, 1))

# ---- shapes: how far outside its edge a point is, in units ----

def rect(x, y, x0, y0, w, h, r=0.0):
    qx = np.abs(x - x0 - w / 2) - w / 2 + r; qy = np.abs(y - y0 - h / 2) - h / 2 + r
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r

def arched(x, y, cx, top, half, high):
    r = np.hypot(x - cx, y - top - half) - half
    b = np.maximum(np.abs(x - cx) - half, y - top - high)
    return np.where(y < top + half, r, b)

# ---- strands plaited: over and under ----

def strand(H, line, pts, z, r, gap=1.1, high=1.0, spine=0.0):
    """One strand along pts (units), z its turn: where it goes over (z > 0) it is laid last, with a cut beside it. Gives the pieces, low ones first."""
    pts = np.asarray(pts, np.float32); z = np.asarray(z)
    cut = [0] + [i for i in range(1, len(z)) if (z[i] > 0) != (z[i - 1] > 0)] + [len(z) - 1]
    return [(z[(a + b) // 2] > 0, pts[max(0, a - 1):b + 2], r, gap, high, spine) for a, b in zip(cut, cut[1:]) if b > a]

def lay(H, line, pieces):
    for over, p, r, gap, high, spine in sorted(pieces, key=lambda q: q[0]):
        m = r + gap + 1
        x0, y0 = np.maximum(((p.min(0) - m) * S).astype(int), 0); x1, y1 = ((p.max(0) + m) * S).astype(int) + 1
        x1 = min(x1, H.shape[1]); y1 = min(y1, H.shape[0])
        if x1 <= x0 or y1 <= y0: continue
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32); xx = (xx + 0.5) / S; yy = (yy + 0.5) / S
        best = np.full(xx.shape, 9e9, np.float32); at = np.zeros(xx.shape, np.int32)
        for i in range(len(p)):
            d = (xx - p[i, 0]) ** 2 + (yy - p[i, 1]) ** 2
            q = d < best; best[q] = d[q]; at[q] = i
        d = np.sqrt(best); side = (at > 0) & (at < len(p) - 1)
        body = side & (d <= r); edge = side & (d > r) & (d <= r + gap)
        u = np.clip(d / r, 0, 1)
        prof = high * (1.0 - u ** 3.2)
        if spine: prof = prof - spine * np.exp(-(((u - 0.52) / 0.13) ** 2))
        h, l = H[y0:y1, x0:x1], line[y0:y1, x0:x1]
        h[body] = prof[body]; l[body] = 0.85 * (np.clip((u - 0.86) / 0.14, 0, 1))[body]
        if spine: l[body] = np.maximum(l[body], 0.45 * np.exp(-(((u - 0.52) / 0.10) ** 2))[body])
        h[edge] = -0.35 * high; l[edge] = 1.0

def plait(path, normal, half, turn, n=3, start=0.0):
    """n strands plaited along a path of points one apart: [(points, z)]."""
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(path, axis=0).T))])
    o = []
    for j in range(n):
        t = s / turn * TAU + j * TAU / n + start
        off = half * np.sin(t)
        o.append((path + normal * off[:, None], np.sin(2 * t) if n == 3 else (1 if j else -1) * np.cos(t)))
    return o

def write(name, c, a=None, w=None, h=None, corner=None):
    if ONLY and name not in ONLY: return
    a = np.ones(c.shape[:2]) if a is None else a
    p = np.dstack([c * a[..., None], a])                    # halved with its clearness taken into account
    p = (p[0::2, 0::2] + p[1::2, 0::2] + p[0::2, 1::2] + p[1::2, 1::2]) / 4
    q = np.dstack([p[..., :3] / np.maximum(p[..., 3:], 1e-4), p[..., 3:]])
    Image.fromarray((np.clip(q, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA').save(os.path.join(OUT, name + '.png'))
    SPEC[name] = {'w': c.shape[1] // S, 'h': c.shape[0] // S}
    if corner: SPEC[name]['slice'] = corner
    print(name, SPEC[name])

# ---- the shapes the bag's boards share (src/ui/bag.gd keeps the same numbers) ----

W, GEAR, PACK = 444, 420, 376
CHEST, MAKE = 216, (640, 596)
ARCH = (222.0, 44.0, 92.0, 318.0)          # its middle, its top, half its width, how high
JAMB = 27.0
SLOT, STEP_ = 58.0, 63.0
PLACES = [(24.0, 100.0 + i * 66.0) for i in range(4)] + [(W - 24.0 - SLOT, 100.0 + i * 66.0) for i in range(4)]
X0 = W / 2 - (STEP_ * 6 - 5) / 2
BELT = 34.0
ROWS = 120.0
PANEL = (22.0, 428.0, 400.0, 140.0)         # the extra things on the great board: round his neck, and the bags
MORE = [(40.0, 478.0)] + [(152.0 + i * STEP_, 478.0) for i in range(4)]
STRIP = (98, 372)
POCKETS = [(X0 + i * STEP_, BELT) for i in range(6)] + [(X0 + i * STEP_, ROWS + j * STEP_) for j in range(3) for i in range(6)]

def round_arch(off, foot):
    """A path up, over and down again, off units outside the window: points one apart, and which way is out."""
    cx, top, half, high = ARCH
    R = half + off
    up = np.arange(top + high - foot, top + half, -1.0)
    a = np.linspace(np.pi, TAU, int(np.pi * R))
    p = np.concatenate([np.stack([np.full(len(up), cx - R), up], 1), np.stack([cx + R * np.cos(a), top + half + R * np.sin(a)], 1), np.stack([np.full(len(up), cx + R), up[::-1]], 1)])
    n = np.concatenate([np.tile([-1.0, 0.0], (len(up), 1)), np.stack([np.cos(a), np.sin(a)], 1), np.tile([1.0, 0.0], (len(up), 1))])
    return p.astype(np.float32), n.astype(np.float32)

def along(x0, y0, x1, y1):
    n = int(np.hypot(x1 - x0, y1 - y0))
    t = np.linspace(0, 1, n)[:, None]
    v = np.array([x1 - x0, y1 - y0]) / n
    return (np.array([x0, y0]) * (1 - t) + np.array([x1, y1]) * t).astype(np.float32), np.tile([v[1], -v[0]], (n, 1)).astype(np.float32)

def knot(cx, cy, R, k=4, turn=0.0):
    """One strand that goes three times round and binds itself: four loops outward, eight crossings."""
    t = np.linspace(0, TAU * 3, 900)
    r = R * (2 + np.cos(k * t / 3)) / 3.0
    return np.stack([cx + r * np.cos(t + turn), cy + r * np.sin(t + turn)], 1), np.sin(k * t / 3)

def sunk(x, y, H, line, x0, y0, w, h, r=4.0, deep=3.2):
    d = rect(x, y, x0, y0, w, h, r)
    H -= deep * (1 - step(-2.6, 0.3, d))
    H += 0.9 * np.exp(-((d - 1.9) / 1.0) ** 2)
    np.maximum(line, 0.9 * np.exp(-((d + 0.2) / 0.55) ** 2), out=line)
    return d

def moulding(x, y, H, line, w, h):
    """The rim of a board: a rounded outer edge, a hollow and a bead."""
    d = -rect(x, y, 0, 0, w, h, 5.0)
    H += 2.6 * step(0, 4.0, d) - 1.5 * np.exp(-((d - 11.6) / 1.1) ** 2)
    for at, k in ((0.8, 1.0), (11.6, 0.75)): np.maximum(line, k * np.exp(-((d - at) / 0.75) ** 2), out=line)
    # a rope laid in it
    s = np.where((np.minimum(x, w - x) < np.minimum(y, h - y)), y, x)
    u = (d - 7.4) / 2.7; on = np.abs(u) < 1
    lay_ = np.abs(np.sin((s + (d - 7.4) * 0.9) / 7.4 * np.pi))
    H += np.where(on, np.sqrt(np.clip(1 - u * u, 0, 1)) * 1.7 * np.sqrt(lay_), 0)
    np.maximum(line, np.where(on, 0.72 * (1 - step(0.0, 0.34, lay_)), 0), out=line)
    np.maximum(line, 0.6 * np.exp(-((np.abs(u) - 1.12) / 0.16) ** 2), out=line)
    return d

def carve(H, line, ground, pieces, where=None):
    """Strands laid on ground (cut down where they lie)."""
    Hp = np.full(H.shape, -9.0, np.float32); lp = np.zeros(H.shape, np.float32)
    lay(Hp, lp, pieces)
    got = Hp > -8
    if where is not None: got &= where
    H[got] = ground[got] + Hp[got]; line[got] = np.maximum(line, lp)[got]
    return got

def nail(H, line, c, x, y, px, py, r, col, up=1.0):
    d = np.hypot(x - px, y - py)
    q = d < r
    H[q] = (H + 0 * d)[q] * 0 + (up + 1.4 * r * np.sqrt(np.clip(1 - (d / r) ** 2, 0, 1)))[q]
    c[q] = col
    np.maximum(line, np.exp(-((d - r) / 0.6) ** 2), out=line)

def seam(H, c, line, path, col, long=5.2, gap=3.4, r=0.95):
    """Stitches of waxed thread along a path."""
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(path, axis=0).T))])
    at = 2.0
    while at + long < s[-1]:
        i, j = np.searchsorted(s, [at, at + long])
        a, b = path[i], path[min(j, len(path) - 1)]
        m = r + 3
        X0, Y0 = np.maximum(((np.minimum(a, b) - m) * S).astype(int), 0); X1, Y1 = ((np.maximum(a, b) + m) * S).astype(int)
        yy, xx = np.mgrid[Y0:min(Y1, H.shape[0]), X0:min(X1, H.shape[1])].astype(np.float32); xx = (xx + 0.5) / S; yy = (yy + 0.5) / S
        v = b - a; L = max(1e-3, float(np.hypot(*v)))
        t = np.clip(((xx - a[0]) * v[0] + (yy - a[1]) * v[1]) / (L * L), 0, 1)
        d = np.hypot(xx - a[0] - t * v[0], yy - a[1] - t * v[1])
        w = (slice(Y0, Y0 + xx.shape[0]), slice(X0, X0 + xx.shape[1]))
        H[w] -= 0.9 * np.exp(-((d - 1.3) / 0.9) ** 2)
        q = d < r
        H[w][q] += (1.3 * np.sqrt(np.clip(1 - (d / r) ** 2, 0, 1)))[q]
        c[w][q] = (col * (0.86 + 0.24 * (0.5 + 0.5 * np.sin((t * L * 2.6 + d) * 3)))[..., None])[q]
        np.maximum(line[w], 0.8 * np.exp(-((d - r - 0.25) / 0.42) ** 2), out=line[w])
        at += long + gap

def box_path(x0, y0, w, h, r):
    p = []
    for cx, cy, a in ((x0 + w - r, y0 + r, -np.pi / 2), (x0 + w - r, y0 + h - r, 0), (x0 + r, y0 + h - r, np.pi / 2), (x0 + r, y0 + r, np.pi)):
        t = np.linspace(a, a + np.pi / 2, 14); p.append(np.stack([cx + r * np.cos(t), cy + r * np.sin(t)], 1))
    q = np.concatenate(p + [p[0][:1]]); o = []
    for a, b in zip(q, q[1:]): o.append(a + (b - a) * np.linspace(0, 1, max(2, int(np.hypot(*(b - a)))) + 1)[:-1, None])
    return np.concatenate(o).astype(np.float32)

def finish(c, H, line, k=0.55, a=0.72, dirt=0.55):
    o = light(c, H, k)
    o = ink(o, np.clip(blur(line, 0.8), 0, 1), dirt)
    return ink(o, np.clip(line, 0, 1), a)

BRONZE, THREAD = rgb('#a87d3c'), rgb('#cdb585')

# ---- one way: a carved door of oak, and a satchel ----

def gear_oak(name='gear', w=W, h=GEAR, more=()):
    """The board he himself stands in: a doorway with carved posts, sockets for what he wears, a shelf for three numbers. more: sockets for the extra things under it, in a sunk panel; what is left at its right is for his numbers."""
    x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, 5, '#835a35', '#50331d')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    cx, top, half, high = ARCH
    d = arched(x, y, cx, top, half, high)
    foot = y < top + high
    on = (d > 0) & (d < JAMB) & foot
    ground = np.where(on, -1.7, 0.0).astype(np.float32)
    H += ground
    path, n = round_arch(JAMB / 2, 13.0)
    pieces = []
    for p, z in plait(path, n, 7.4, 58.0, 3): pieces += strand(H, line, p, z, 3.6, 1.1, 2.8, 0.6)
    got = carve(H, line, ground, pieces, on)
    line = np.maximum(line, np.where(on & ~got, 0.46, 0)).astype(np.float32)
    for at in (1.3, JAMB - 1.3): H += np.where(foot, 3.6 * np.exp(-((d - at) / 1.5) ** 2), 0)
    for at in (3.4, JAMB - 3.4): line = np.maximum(line, np.where(foot, 0.7 * np.exp(-((d - at) / 0.6) ** 2), 0))
    # the posts' feet
    for px in (cx - half - JAMB - 3, cx + half - 3):
        q = rect(x, y, px, top + high - 16, JAMB + 6, 18, 2.0)
        H = np.where(q < 0, 3.2 * step(0, 2.4, -q) + 0.6 + 0.9 * np.cos((y - top - high + 7) / 2.4) * step(3, 5, -q), H)
        line = np.where(q < -0.8, line * 0, line); line = np.maximum(line, np.exp(-((q + 0.3) / 0.6) ** 2))
    # a knot cut in either corner over it, and a small one under the quiver
    pieces = []
    for kx, ky, R, th in ((55.0, 53.0, 31.0, 3.0), (W - 55.0, 53.0, 31.0, 3.0)):
        p, z = knot(kx, ky, R, 4, np.pi / 4)
        q = np.hypot(x - kx, y - ky) - R
        H += -1.5 * (1 - step(3.0, 6.0, q))
        line = np.maximum(line, 0.30 * (1 - step(1.5, 4.5, q))); line = np.maximum(line, 0.55 * np.exp(-((q - 5.0) / 0.6) ** 2))
        pieces += strand(H, line, p, z, th, 0.9, 2.5, 0.0)
    H = H.astype(np.float32); line = line.astype(np.float32)
    carve(H, line, np.full(shape, -1.5, np.float32), pieces)
    moulding(x, y, H, line, w, h)
    floor = np.zeros(shape, np.float32)
    if more:
        q = rect(x, y, *PANEL, 5.0)
        H -= 1.8 * (1 - step(-2.2, 0.2, q)); line = np.maximum(line, 0.7 * np.exp(-((q + 0.2) / 0.6) ** 2)); c = mix(c, c * 0.80, 1 - step(-1.6, -0.2, q))
    for px, py in PLACES + list(more):
        q = sunk(x, y, H, line, px - 1, py - 1, SLOT + 2, SLOT + 2)
        floor = np.maximum(floor, 1 - step(-2.2, -0.2, q))
    c = mix(c, c * 0.40 + 0.02, floor)
    # the threshold: a shelf for the three signs
    q = rect(x, y, 20, 374, W - 40, 30, 3.0)
    H -= 1.4 * (1 - step(-1.6, 0.2, q)); line = np.maximum(line, 0.6 * np.exp(-((q + 0.2) / 0.55) ** 2)); c = mix(c, c * 0.72, 1 - step(-1.4, -0.2, q))
    H += rough * 0.8
    write(name, finish(c, H, line, 0.55, 0.66, 0.42), 1 - step(-0.6, 0.6, rect(x, y, 0, 0, w, h, 5.0)))

def pack_leather():
    """The bag: a satchel with a belt across it for the six he has at hand, and sewn pockets."""
    x, y = grid(W, PACK); shape = x.shape
    c, rough = leather(shape, 3, '#7d4c2b', '#4d2b17')
    out = -rect(x, y, 0, 0, W, PACK, 22.0)
    H = (4.0 * (1 - np.exp(-np.clip(out, 0, 99) / 5.0))).astype(np.float32); line = np.exp(-((out - 0.6) / 0.8) ** 2).astype(np.float32)
    # the edge is bound with a darker strip, sewn on
    bind = 1 - step(10.6, 11.4, out)
    c = mix(c, c * np.array([0.62, 0.58, 0.60]), bind); H += 1.0 * bind; line = np.maximum(line, 0.8 * np.exp(-((out - 11.2) / 0.6) ** 2))
    # the belt over the top: what he has at hand hangs in it
    b = rect(x, y, -20, BELT - 9, W + 40, SLOT + 18, 0)
    belt = 1 - step(-0.4, 0.4, b)
    c2, r2 = leather(shape, 21, '#5b3520', '#371d10')
    c = mix(c, c2, belt); H = np.where(b < 0, 5.2 + 1.6 * step(0, 3.2, -b), H); line = np.where(b < 0, line * 0, line)
    line = np.maximum(line, np.exp(-((b) / 0.8) ** 2)); H = H - 1.6 * np.exp(-(np.clip(b, 0, 99) / 3.0) ** 2) * (b > 0)
    H = H + rough * np.where(b < 0, 0.6, 1.0)
    # the pockets
    floor = np.zeros(shape, np.float32)
    for px, py in POCKETS:
        q = rect(x, y, px - 0.5, py - 0.5, SLOT + 1, SLOT + 1, 7.0)
        H = H - 3.6 * (1 - step(-3.4, 0.4, q)) + 1.1 * np.exp(-((q - 2.0) / 1.3) ** 2)
        line = np.maximum(line, 0.95 * np.exp(-((q + 0.1) / 0.6) ** 2)); floor = np.maximum(floor, 1 - step(-2.6, -0.2, q))
    c = mix(c, c * 0.40 + 0.015, floor)
    H = H.astype(np.float32); line = line.astype(np.float32)
    seam(H, c, line, box_path(5.8, 5.8, W - 11.6, PACK - 11.6, 17.0), THREAD)
    for yy in (BELT - 4.6, BELT + SLOT + 4.6): seam(H, c, line, along(14, yy, W - 14, yy)[0], THREAD * 0.85, 4.4, 3.6, 0.8)
    # pressed into the leather at the foot, beside the button: a plait
    pieces = []
    path, n = along(38, PACK - 40, 268, PACK - 40)
    for p, z in plait(path, n, 5.2, 46.0, 3): pieces += strand(H, line, p, z, 2.3, 0.9, 1.5, 0.0)
    q = rect(x, y, 34, PACK - 50, 238, 20, 3)
    H = H - 1.3 * (1 - step(-1.4, 0.4, q)); line = np.maximum(line, 0.45 * np.exp(-((q + 0.2) / 0.6) ** 2)); c = mix(c, c * 0.72, 1 - step(-1.2, 0, q))
    H = H.astype(np.float32); line = line.astype(np.float32)
    carve(H, line, H - 0.4, pieces)
    for px in (19.0, W - 19.0):
        for py in (BELT + 12, BELT + SLOT - 12): nail(H, line, c, x, y, px, py, 4.2, BRONZE, 7.0)
    write('pack', finish(c, H, line, 0.6), 1 - step(-0.6, 0.6, -out))

def landscape():
    """What is seen through the doorway: a fjord on a clear day, painted flat with an inked line, as in an old print."""
    cx, top, half, high = ARCH
    w, h = 2 * half + 6, high + 6
    x, y = grid(w, h); shape = x.shape
    sky = mix(rgb('#a9c6c4'), rgb('#efe3c2'), step(0, h * 0.52, y))
    cloud = step(0.52, 0.66, fbm(shape, 90, 16, 4, 4)) * (1 - step(h * 0.18, h * 0.46, y))
    c = mix(sky, rgb('#f3ead2'), 0.7 * cloud)
    def ridge(at, tall, wide, seed, col, inked, n=5):
        nonlocal c
        r = at - tall * fbm((4 * S * 13, shape[1]), wide, 50, seed, n)[1]
        d = y - r[None, :]
        c = mix(c, rgb(col) * (0.94 + 0.12 * fbm(shape, 26, 60, seed + 3, 3))[..., None], step(-0.2, 0.2, d))
        c = ink(c, np.exp(-((d - 0.3) / 0.55) ** 2), inked)
    ridge(h * 0.60, 96, 92, 12, '#a3b6b0', 0.28); ridge(h * 0.62, 62, 62, 31, '#7f9a90', 0.40)
    sea = y - h * 0.575
    c = mix(c, mix(rgb('#8fb4b4'), rgb('#5f9094'), step(0, 40, sea)), step(-0.2, 0.2, sea))
    c = mix(c, rgb('#dbe6da'), 0.55 * step(0.62, 0.70, noise(shape, 22, 1.1, 8)) * step(2, 4, sea))
    def spruce(px, foot, tall, col, seed):
        nonlocal c
        t = (y - (foot - tall)) / tall
        lobes = 9
        k = np.clip(t, 0, 1) * lobes
        wide = tall * 0.21 * (np.clip(t, 0, 1) * 0.86 + 0.05) * (0.62 + 0.48 * (k - np.floor(k)) + 0.10 * np.sin(px + np.floor(k) * 2.4 * np.sign(x - px)))
        d = np.abs(x - px + 0.35 * np.sin(y * 1.3 + seed)) - wide
        q = (t > 0) & (t < 0.96)
        m = np.where(q, 1 - step(-0.3, 0.3, d), 0)
        trunk = ((np.abs(x - px) < tall * 0.017 + 0.3) & (t > 0.9) & (t < 1.03))
        c = np.where(trunk[..., None], rgb('#4a3220'), c)
        shade = 0.80 + 0.32 * (1 - step(-0.6, 0.6, (x - px) / np.maximum(wide, 0.2))) - 0.30 * (k - np.floor(k) < 0.22)
        c = mix(c, rgb(col) * shade[..., None], m)
        c = ink(c, np.where(q, np.exp(-((d + 0.2) / 0.45) ** 2), 0), 0.75)
    ridge(h * 0.72, 20, 70, 44, '#8ea35d', 0.55, 3)
    for i, (px, f, t) in enumerate([(9, .715, 62), (22, .72, 80), (37, .715, 56), (w - 10, .71, 88), (w - 26, .715, 66), (w - 41, .715, 46), (50, .71, 36)]): spruce(px, h * f, t, ['#4c6b4a', '#3f5e45', '#577650'][i % 3], i + 3)
    ridge(h * 0.83, 14, 90, 51, '#7d9550', 0.45, 3)
    blade = step(0.60, 0.72, noise(shape, 1.0, 6.5, 71)) * step(h * 0.76, h * 0.86, y)
    c = mix(c, rgb('#5f7a3c'), 0.55 * blade)
    c = c * (1 - 0.30 * step(h * 0.86, h, y))[..., None]
    q = np.hypot((x - w / 2) / 62, (y - (h - 37)) / 8); c = ink(c, 1 - step(0.55, 1.0, q), 0.34, rgb('#2f3a1c'))
    c = c * (0.95 + 0.08 * fbm(shape, 3, 3, 91, 2))[..., None]
    # the wall is thick: the reveal lies in shadow at the left and the top
    q = -arched(x, y, w / 2, 3, half, high); s = -arched(x - 5.0, y - 6.0, w / 2, 3, half, high)
    c = ink(c, 1 - step(-1, 5, s), 0.36, rgb('#241a2a')); c = ink(c, np.exp(-((q - 0.4) / 1.0) ** 2), 0.95)
    write('window', c, 1 - step(-0.5, 0.3, -q))
    write('window_mask', np.ones(shape + (3,)), 1 - step(-1.6, -0.8, -q))

# ---- the boards beside it, of the same oak ----

def board(name, w, h, seed):
    x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, seed, '#835a35', '#50331d')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    moulding(x, y, H, line, w, h)
    H += rough * 0.8
    write(name, finish(c, H, line, 0.55, 0.66, 0.42), 1 - step(-0.6, 0.6, rect(x, y, 0, 0, w, h, 5.0)))

MENU = (1250, 716)                          # src/ui/settings.gd
def menu():
    """The menu and all that can be set: a post with a plait down it between the ways out and the rest."""
    w, h = MENU
    x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, 37, '#835a35', '#50331d')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    moulding(x, y, H, line, w, h)
    d = rect(x, y, 258, 22, 20, h - 44, 3.0)
    H += -2.4 * (1 - step(-2.6, 0.3, d)) + 0.9 * np.exp(-((d - 2.2) / 1.0) ** 2); np.maximum(line, 0.9 * np.exp(-((d + 0.1) / 0.6) ** 2), out=line)
    p, n = along(268, 27, 268, h - 27)
    H = H.astype(np.float32); line = line.astype(np.float32)
    carve(H, line, np.full(shape, 1.0, np.float32), [q for a, z in plait(p, n, 4.6, 46.0) for q in strand(H, line, a, z, 2.6, 0.9, 2.4, 0.35)])
    write('menu', finish(c, (H + rough * 0.8).astype(np.float32), line, 0.55, 0.66, 0.42), 1 - step(-0.6, 0.6, rect(x, y, 0, 0, w, h, 5.0)))

def chest():
    """A chest with its lid up, seen from above: rooms with walls between, iron at the corners."""
    w, h = W, CHEST
    x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, 15, '#946a40', '#5d3f25')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    d = -rect(x, y, 0, 0, w, h, 4.0)
    H += 2.6 * step(0, 4.0, d) - 1.5 * np.exp(-((d - 13.6) / 1.1) ** 2)
    for at, k in ((0.8, 1.0), (13.6, 0.75)): np.maximum(line, k * np.exp(-((d - at) / 0.75) ** 2), out=line)
    floor = np.zeros(shape, np.float32)
    for px, py in [(X0 + i * STEP_, 27.0 + j * STEP_) for j in range(2) for i in range(6)]:
        q = rect(x, y, px - 1, py - 1, SLOT + 2, SLOT + 2, 1.5)
        H = H - 6.0 * (1 - step(-4.5, 0.3, q)); line = np.maximum(line, 0.9 * np.exp(-(q / 0.5) ** 2)); floor = np.maximum(floor, 1 - step(-4.0, -0.4, q))
    c = mix(c, c * 0.44, floor); H = H + rough * 0.8
    ic, ir = iron(shape, 8)
    for sx in (0, 1):
        for sy in (0, 1):
            X = x if sx == 0 else w - x; Y = y if sy == 0 else h - y
            q = np.minimum(np.maximum(X - 62, Y - 15), np.maximum(X - 15, Y - 62)); m = q < 0
            c[m] = ic[m]; H = np.where(m, 3.0 + 1.0 * step(0, 1.8, -q) + ir, H); line = np.where(m, 0, line); line = np.maximum(line, np.exp(-(q / 0.7) ** 2))
            for nx, ny in ((8, 8), (30, 7.5), (54, 7.5), (7.5, 30), (7.5, 54)):
                nail(H, line, c, x, y, nx if sx == 0 else w - nx, ny if sy == 0 else h - ny, 2.4, rgb('#6e675e'), 4.0)
    write('chest', finish(c, H, line, 0.55, 0.7, 0.5), 1 - step(-0.6, 0.6, -d))

# ---- the second satchel: all he has hung on, in one board of any size, laid together out of pieces (src/ui/bag.gd, _paint_second) ----

BAGS = dict(rim=44, period=8.6, pale=rgb('#efc391'))
HIDE = (rgb('#7d4c2b') + rgb('#4d2b17')) / 2 * 1.04      # what the pieces are laid on: the bag's own leather, about its middle

def round_and_round(a, over):
    """A field that goes on into itself at its edges: its last `over` points laid across its first."""
    for ax in (0, 1):
        n = a.shape[ax] - over
        t = np.linspace(0, 1, over, dtype=np.float32); t = t * t * (3 - 2 * t)
        t = t.reshape([-1 if i == ax else 1 for i in range(a.ndim)])
        head = np.take(a, range(over), ax) * t + np.take(a, range(n, n + over), ax) * (1 - t)
        a = np.concatenate([head, np.take(a, range(over, n), ax)], ax)
    return a

def bags_hide(size=360, over=64):
    """The leather itself, that can be laid side by side."""
    shape = ((size + over) * S,) * 2
    c, rough = leather(shape, 63, '#784829', '#54301b')      # evener than the other bag's: more of it lies bare
    c, rough = round_and_round(c, over * S), round_and_round(rough, over * S)
    pad = 8 * S
    c = np.pad(c, ((pad, pad), (pad, pad), (0, 0)), 'wrap'); rough = np.pad(rough, pad, 'wrap')
    o = finish(c, rough.astype(np.float32), np.zeros(rough.shape, np.float32), 0.6)
    write('bags_hide', o[pad:-pad, pad:-pad])

def laid(name, H, line, tone=None, keep=None, corner=None):
    """What is cut into leather or lies on it, alone, to be laid over any leather: where it is darker ink, where it is lighter pale, and how much. keep: where it is a stuff of its own (its colour in tone)."""
    base = np.broadcast_to(HIDE, H.shape + (3,)).astype(np.float32)
    c = base if tone is None else tone
    lit = finish(c, H.astype(np.float32), line.astype(np.float32), 0.6)
    dark = np.clip(((base - lit) * (base - INK)).sum(-1) / ((HIDE - INK) ** 2).sum(), 0, 1)
    pale = np.clip(((lit - base) * (BAGS['pale'] - base)).sum(-1) / ((BAGS['pale'] - HIDE) ** 2).sum(), 0, 1)
    up = (lit.mean(-1) > base.mean(-1))[..., None]
    col = np.where(up, BAGS['pale'], INK); a = np.where(up[..., 0], pale, dark)
    if keep is not None:
        k = keep[..., None]; aa = np.maximum(a, keep)
        col = (col * (a * (1 - keep))[..., None] + lit * k) / np.maximum((a * (1 - keep) + keep)[..., None], 1e-4)
        a = aa
    write(name, col, a, corner=corner)

def bags_rim():
    """Its edge: bound with a darker strip, sewn on. Nothing within, and the sides can be laid side by side (ten stitches long)."""
    m, one = BAGS['rim'], BAGS['period']
    w = int(round(m * 2 + one * 10))
    x, y = grid(w, w); shape = x.shape
    out = -rect(x, y, 0, 0, w, w, 22.0)
    H = (4.0 * (1 - np.exp(-np.clip(out, 0, 99) / 5.0)) - 4.0).astype(np.float32); line = np.exp(-((out - 0.6) / 0.8) ** 2).astype(np.float32)
    bind = 1 - step(10.6, 11.4, out)
    H += 1.0 * bind; line = np.maximum(line, 0.8 * np.exp(-((out - 11.2) / 0.6) ** 2))
    fine, rough = leather(shape, 64, '#6a4025', '#5f3a21')
    c = mix(np.broadcast_to(HIDE, shape + (3,)), fine * np.array([0.62, 0.58, 0.60]) * 1.05, bind).astype(np.float32)
    H = H + 0.5 * rough * bind
    # the stitches keep one measure along the sides: the corners are begun and ended on it
    p = 5.8; r = 16.2
    q = np.linspace(0, np.pi / 2, 60)
    bow = np.concatenate([np.stack([np.arange(w - m - 1.0, w - p - r, 0.5), np.full(len(np.arange(w - m - 1.0, w - p - r, 0.5)), p)], 1),
        np.stack([w - p - r + r * np.sin(q), p + r - r * np.cos(q)], 1),
        np.stack([np.full(len(np.arange(p + r, m, 0.5)), w - p), np.arange(p + r, m, 0.5)], 1)]).astype(np.float32)
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(bow, axis=0).T))]) - 1.0
    long = float(s[-1]); n = round(long / one); fit = long / n                # so many of them round a corner, from where one side ends to where the next begins
    H = H.astype(np.float32); line = line.astype(np.float32)
    def turned(a, k):
        for _ in range(k): a = np.stack([w - a[:, 1], a[:, 0]], 1)
        return a.astype(np.float32)
    for k in range(4):
        for i in range(10):
            u = np.arange(m + i * one - 0.3, m + i * one + 7.1, 0.25)
            seam(H, c, line, turned(np.stack([u, np.full(len(u), p)], 1), k), THREAD, 5.2, 99)
        for i in range(n):
            a0 = i * fit + 1.7
            u = np.arange(a0 - 2, min(long, a0 + 5.5), 0.25)
            seam(H, c, line, turned(np.stack([np.interp(u, s, bow[:, 0]), np.interp(u, s, bow[:, 1])], 1), k), THREAD, 5.2, 99)
    lit = finish(c, H, line, 0.6)
    keep = (1 - step(11.0, 12.4, out)) * step(-0.6, 0.6, out)
    base = np.broadcast_to(HIDE, shape + (3,))
    dark = np.clip(((base - lit) * (base - INK)).sum(-1) / ((HIDE - INK) ** 2).sum(), 0, 1) * step(-0.6, 0.6, out)
    a = np.maximum(keep, dark * (1 - step(m - 14, m - 6, out)))
    write('bags_rim', mix(np.broadcast_to(INK, shape + (3,)), lit, np.clip(keep / np.maximum(a, 1e-4), 0, 1)), a, corner=m)

def bags_pocket():
    """One sewn pocket: 58 within, 7 round it."""
    w = SLOT + 14
    x, y = grid(w, w)
    H = np.zeros(x.shape, np.float32); line = np.zeros(x.shape, np.float32)
    q = rect(x, y, 6.5, 6.5, SLOT + 1, SLOT + 1, 7.0)
    H = H - 3.6 * (1 - step(-3.4, 0.4, q)) + 1.1 * np.exp(-((q - 2.0) / 1.3) ** 2)
    line = np.maximum(line, 0.95 * np.exp(-((q + 0.1) / 0.6) ** 2))
    base = np.broadcast_to(HIDE, x.shape + (3,)).astype(np.float32)
    laid('bags_pocket', H, line, mix(base, base * 0.40 + 0.015, 1 - step(-2.6, -0.2, q)))

def bags_seam(name, up):
    """Between two bags: a crease with a thread along it, that can be laid as long as it takes."""
    one = BAGS['period']; end = 14
    long = int(round(end * 2 + one * 10)); w = 16
    x, y = grid(w, long) if up else grid(long, w)
    H = np.zeros(x.shape, np.float32); line = np.zeros(x.shape, np.float32)
    along_, across = (y, x - w / 2) if up else (x, y - w / 2)
    fade = step(0.0, 5.0, along_) * step(0.0, 5.0, long - along_)
    H -= fade * 1.5 * np.exp(-(across / 1.7) ** 2)
    H += fade * 0.5 * np.exp(-((np.abs(across) - 4.6) / 1.6) ** 2)
    line = (fade * 0.42 * np.exp(-(across / 0.8) ** 2)).astype(np.float32); H = H.astype(np.float32)
    c = np.broadcast_to(HIDE, x.shape + (3,)).astype(np.float32).copy()
    was = c.copy()
    for i in range(12):
        a0 = end + (i - 1) * one + 1.7
        if a0 < 5 or a0 + 5 > long - 5: continue
        u = np.arange(a0 - 2, a0 + 5.0, 0.25); z = np.full(len(u), w / 2)
        seam(H, c, line, np.stack([z, u] if up else [u, z], 1).astype(np.float32), THREAD * 0.80, 4.6, 99, 0.75)
    keep = np.clip(np.abs(c - was).sum(-1) * 9, 0, 1).astype(np.float32)
    laid(name, H, line, c, keep, [1, end, 1, end] if up else [end, 1, end, 1])

def bags_plait():
    """Pressed into the leather at its foot, as on the other: a plait as long as it takes."""
    turn, end, h = 46.0, 23.0, 24
    long = int(end * 2 + turn * 3)
    x, y = grid(long, h)
    H = np.zeros(x.shape, np.float32); line = np.zeros(x.shape, np.float32)
    path, n = along(5, h / 2, long - 5, h / 2)
    s = np.arange(len(path))
    pieces = []
    for j in range(3):
        t = (path[:, 0] - end) / turn * TAU + j * TAU / 3
        pieces += strand(H, line, path + n * (5.2 * np.sin(t))[:, None], np.sin(2 * t), 2.3, 0.9, 1.5, 0.0)
    q = rect(x, y, 2, 2, long - 4, h - 4, 3)
    H = H - 1.3 * (1 - step(-1.4, 0.4, q)); line = np.maximum(line, 0.45 * np.exp(-((q + 0.2) / 0.6) ** 2))
    base = np.broadcast_to(HIDE, x.shape + (3,)).astype(np.float32)
    H = H.astype(np.float32); line = line.astype(np.float32)
    carve(H, line, H - 0.4, pieces)
    laid('bags_plait', H, line, mix(base, base * 0.72, 1 - step(-1.2, 0, q)), corner=[end, 1, end, 1])

def second():
    bags_hide(); bags_rim(); bags_pocket(); bags_seam('bags_seam', False); bags_seam('bags_seam_up', True); bags_plait()

def beside():
    """The old way of the screen: the extra things on a narrow board of their own beside him."""
    w, h = STRIP; x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, 31, '#835a35', '#50331d', upright=True)
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    moulding(x, y, H, line, w, h)
    floor = np.zeros(shape, np.float32)
    for i in range(5):
        q = sunk(x, y, H, line, (w - SLOT) / 2 - 1, 22 + i * 66.0 - 1 + (10 if i else 0), SLOT + 2, SLOT + 2)
        floor = np.maximum(floor, 1 - step(-2.2, -0.2, q))
    c = mix(c, c * 0.40 + 0.02, floor); H += rough * 0.8
    write('extra', finish(c, H, line, 0.55, 0.66, 0.42), 1 - step(-0.6, 0.6, rect(x, y, 0, 0, w, h, 5.0)))

def rings():
    """Round a place: the pointer is on it (a thin line of brass), and what he holds just now (a stout one)."""
    for name, w, wide, col, k in (('pocket_over', 62, 1.5, '#e2bf74', 1.0), ('pocket_now', 66, 2.6, '#e8c679', 1.6), ('bag_over', 66, 1.5, '#e2bf74', 1.0)):
        x, y = grid(w, w)
        q = np.abs(rect(x, y, 3.5, 3.5, w - 7, w - 7, 14.0 if name == 'bag_over' else 7.5)) - wide
        H = (k * np.sqrt(np.clip(-q / wide, 0, 1))).astype(np.float32)
        o = finish(np.broadcast_to(rgb(col), x.shape + (3,)), H, np.exp(-((q + 0.1) / 0.45) ** 2).astype(np.float32), 0.8, 0.8, 0.1)
        write(name, o, 1 - step(0.2, 0.9, q), corner=20)
    x, y = grid(16, 16)
    H = np.zeros(x.shape, np.float32); line = H.copy(); c = np.zeros(x.shape + (3,)) + 0.1
    nail(H, line, c, x, y, 7.4, 7.0, 4.4, rgb('#7b7267'))
    d = np.hypot(x - 7.4, y - 7.0); fall = 0.42 * (1 - step(3.0, 7.0, np.hypot(x - 8.6, y - 8.8)))
    write('nail', mix(np.zeros(x.shape + (3,)) + 0.06, finish(c, H, line, 0.5, 0.8, 0.1), 1 - step(4.6, 5.2, d)), np.maximum(1 - step(4.6, 5.2, d), fall))

# ---- what stands on the glass while he plays (src/hud.gd keeps the same numbers) ----

STAVES = (484, 86)                          # as long as they get; the shorter ones are cut between their two ends
STAVE = ((12, 34, 480, 22), (49, 25, 444, 13))   # each: its top, how high, where it ends, how high its trough is

def trough(x, y, H, line, c, x0, y0, w, h, r=3.0):
    """Cut in for a bar: dark, with a thin rim of bronze let in round it."""
    q = rect(x, y, x0, y0, w, h, r)
    H -= 3.4 * (1 - step(-2.4, 0.2, q)) - 1.3 * np.exp(-((q - 1.9) / 1.0) ** 2)
    np.maximum(line, np.exp(-((q + 0.1) / 0.6) ** 2), out=line); np.maximum(line, 0.55 * np.exp(-((q - 3.9) / 0.5) ** 2), out=line)
    c = mix(c, np.broadcast_to(rgb('#170d08'), c.shape), 1 - step(-1.8, -0.2, q))
    return mix(c, BRONZE, 0.85 * np.exp(-((q - 1.9) / 0.94) ** 2))

def staves():
    """His health and his breath: two carved staves that come out from behind his shield, the upper stout, the lower slender, each with a knot at its end."""
    w, h = STAVES
    x, y = grid(w, h); shape = x.shape
    c, rough = oak(shape, 65, '#8d6239', '#55371f')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32); a = np.zeros(shape, np.float32)
    for y0, hh, end, tr in STAVE:
        kx, ky = end - hh / 2, y0 + hh / 2
        k = np.hypot(x - kx, y - ky)
        u = np.minimum(rect(x, y, 40, y0, end - 40 - hh * 0.3, hh, 4.0), k - hh / 2)
        m = u < 0.6
        H = np.where(m, 3.4 * step(0, 3.6, -u), H); line = np.where(m, np.exp(-((u + 0.5) / 0.7) ** 2), line); a = np.maximum(a, 1 - step(-0.6, 0.6, u))
        c = trough(x, y, H, line, c, 86, y0 + (hh - tr) / 2, end - hh - 90, tr)
        R = hh / 2 - 4.5
        p, z = knot(kx, ky, R, 4 if hh > 30 else 3, 0.4)
        H = np.where(k < R + 2.5, H - 1.6, H).astype(np.float32); line = line.astype(np.float32)
        carve(H, line, np.full(shape, 1.0, np.float32), strand(H, line, p, z, 2.2 if hh > 30 else 1.7, 0.7, 1.8, 0.0))
    write('staves', finish(c, (H + rough * 0.7).astype(np.float32), line, 0.55, 0.72, 0.45), a)

def enamel(name, bright, deep, seed):
    """What fills a trough: laid on by hand, a light line along its top."""
    x, y = grid(400, 24); shape = x.shape
    n = fbm(shape, 26, 7, seed, 4); f = fbm(shape, 60, 1.4, seed + 5, 3); t = y / 24
    c = mix(rgb(bright), rgb(deep), np.clip(step(0.05, 0.95, t) * 0.95 + 0.5 * (n - 0.5) + 0.35 * (f - 0.5), 0, 1)) * (1 - 0.30 * step(0.72, 1.0, t))[..., None]
    write(name, mix(c, np.minimum(rgb(bright) * 1.5 + 0.05, 1), 0.55 * np.exp(-((t - 0.16) / 0.07) ** 2) * (0.35 + 0.9 * n)))

BELT6 = (17.0, 11.0)                        # how far the six pockets are from the ends of the belt, and from its edges
def belt6(name='belt6', size=SLOT, step_=STEP_):
    """The bar of six while he plays: the belt off the top of his bag. While he builds its pockets are larger (src/ui/pieces.gd)."""
    w, h = int(BELT6[0] * 2 + step_ * 5 + size), int(BELT6[1] * 2 + size)
    x, y = grid(w, h); shape = x.shape
    c, rough = leather(shape, 21, '#6a3f27', '#432615')
    out = -rect(x, y, 0, 0, w, h, 9.0)
    H = (3.6 * (1 - np.exp(-np.clip(out, 0, 99) / 2.6))).astype(np.float32); line = np.exp(-((out - 0.6) / 0.8) ** 2).astype(np.float32); H += rough * 0.7
    c, H, line = sewn(x, y, c, H, line, [(BELT6[0] + i * step_, BELT6[1]) for i in range(6)], size)
    for yy in (5.2, h - 5.2): seam(H, c, line, along(5, yy, w - 5, yy)[0], THREAD * 0.92, 4.4, 3.6, 0.8)
    for px in (8.0, w - 8.0):
        for py in (h / 2 - 14, h / 2 + 14): nail(H, line, c, x, y, px, py, 3.6, BRONZE, 5.0)
    write(name, finish(c, H, line, 0.6), 1 - step(-0.6, 0.6, -out))

def sewn(x, y, c, H, line, at, size=SLOT):
    """Pockets sewn into leather."""
    floor = np.zeros(x.shape, np.float32)
    for px, py in at:
        q = rect(x, y, px - 0.5, py - 0.5, size + 1, size + 1, 7.0)
        H = H - 3.6 * (1 - step(-3.4, 0.4, q)) + 1.0 * np.exp(-((q - 1.9) / 1.2) ** 2)
        line = np.maximum(line, 0.95 * np.exp(-((q + 0.1) / 0.6) ** 2)); floor = np.maximum(floor, 1 - step(-2.6, -0.2, q))
    lum = float((c @ np.array([.3, .59, .11])).mean())
    return mix(c, c * (0.075 / max(lum, 0.05)) + 0.015, floor), H.astype(np.float32), line.astype(np.float32)

def pocket():
    """One of them alone, for the arrows and for what waits beside the bar: 58 within, 7 of leather round it."""
    w = SLOT + 14
    x, y = grid(w, w); shape = x.shape
    c, rough = leather(shape, 22, '#6a3f27', '#432615')
    out = -rect(x, y, 0, 0, w, w, 9.0)
    H = (3.0 * (1 - np.exp(-np.clip(out, 0, 99) / 2.0)) + rough * 0.6).astype(np.float32); line = np.exp(-((out - 0.6) / 0.8) ** 2).astype(np.float32)
    c, H, line = sewn(x, y, c, H, line, [(7, 7)])
    write('pocket', finish(c, H, line, 0.6), 1 - step(-0.6, 0.6, -out), corner=20)

def badge():
    """What is at work in him: a round of oak in a ring of bronze, dark within."""
    x, y = grid(50, 50); shape = x.shape
    c, rough = oak(shape, 71, '#5b3b22', '#38230f')
    d = np.hypot(x - 25, y - 25)
    H = (rough * 0.6 - 2.0 * (1 - step(15.5, 18.5, d)) + 2.6 * np.sqrt(np.clip(1 - ((d - 20.6) / 3.0) ** 2, 0, 1))).astype(np.float32)
    c = mix(c, c * 0.45, 1 - step(16.0, 18.0, d)); c = mix(c, BRONZE * 0.86, step(17.6, 18.2, d))
    line = np.maximum(np.exp(-((d - 17.7) / 0.55) ** 2), np.exp(-((d - 23.5) / 0.7) ** 2)).astype(np.float32)
    write('badge', finish(c, H, line, 0.7, 0.8, 0.3), 1 - step(23.4, 24.4, d))

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    gear_oak(); gear_oak('himself', *MAKE, MORE); beside(); pack_leather()
    second()
    landscape(); chest(); rings()
    board('gear_bare', W, GEAR, 5)
    staves(); belt6(); belt6('belt_build', 66, 74); pocket(); badge()
    enamel('fill_hp', '#c8523d', '#8e2418', 3); enamel('fill_st', '#a9b552', '#5f7a2c', 4); enamel('fill_lost', '#e6bd84', '#b98048', 5); enamel('fill_low', '#dcb04a', '#94701f', 6)
    board('make', *MAKE, 23); board('start', 860, 500, 41); menu()
    old = os.path.join(OUT, 'carved.json')
    if ONLY and os.path.exists(old): SPEC = {**json.load(open(old)), **SPEC}
    json.dump(SPEC, open(old, 'w'), indent=1)
