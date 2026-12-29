"""The clouds with a shape, worked out as real bodies of mist and not painted: heaps of puffs, a flat ragged underside, wisps where they come apart; and the light that falls into each from six sides
(right, left, above, below, from behind, from before), so that the same picture is right at every hour, with the sun before him, behind the cloud or down at the sea. Our own, nothing taken from anywhere.

  python tools/sky/clouds.py [out folder or -] [which,which] [scale 1 or 0.5]        some two minutes for all sixteen, four at a time; with some named the others stay as they are; needs numpy and Pillow
  -> game/sky/clouds_a.png  red: lit from the right, green: from the left, blue: from above, alpha: how thick
     game/sky/clouds_b.png  red: from below, green: from behind, blue: from before, alpha: how deep in the cloud one looks (0 at its thin edges)
     game/sky/clouds.json   where each lies in the sheets
  4 by 4 cells of 768 by 384; the foot of a cloud stands at the foot of its cell. src/clouds.gd says which cell is what."""
import sys, os, json
import numpy as np
from multiprocessing import Pool
from PIL import Image

W, H, D = 768, 384, 224            # the body: across, up, and in; it is two wide, one high and DEEP deep
DEEP = 1.16
F = np.float32

def noise(n, seed, kind):
    """A block of noise that joins at its edges. puff: round heads close together (one less the way to the nearest of strewn points); soft: smooth."""
    R = np.random.default_rng(seed)
    c = (np.arange(64) + .5) / 64 * n
    if kind == 'soft':
        g = R.random((n, n, n)).astype(F)
        i = np.floor(c - .5).astype(int); f = (c - .5 - i).astype(F); f = f * f * (3 - 2 * f)
        for ax in range(3):
            s = [1, 1, 1]; s[ax] = -1
            q = f.reshape(s)
            g = np.take(g, i % n, ax) * (1 - q) + np.take(g, (i + 1) % n, ax) * q
        return g
    p = R.random((n, n, n, 3)).astype(F)
    o = np.full((64, 64, 64), 9, F)
    i = np.floor(c).astype(int); f = (c - i).astype(F)
    for a in (-1, 0, 1):
        for b in (-1, 0, 1):
            for e in (-1, 0, 1):
                q = p[np.ix_((i + a) % n, (i + b) % n, (i + e) % n)]
                d = (a + q[..., 0] - f[:, None, None]) ** 2 + (b + q[..., 1] - f[None, :, None]) ** 2 + (e + q[..., 2] - f[None, None, :]) ** 2
                o = np.minimum(o, d)
    return 1 - np.clip(np.sqrt(o), 0, 1)

def sample(N, xs, ys, zs, k, off):
    """The block N at the crossings of three axes, k blocks to a unit."""
    g = N
    for ax, v in ((0, zs), (1, ys), (2, xs)):
        u = (v * k + off[ax]) * 64
        i = np.floor(u).astype(int); f = (u - i).astype(F)
        s = [1, 1, 1]; s[ax] = -1
        f = f.reshape(s)
        g = np.take(g, i % 64, ax) * (1 - f) + np.take(g, (i + 1) % 64, ax) * f
    return g

def grow(g, shape):
    for ax, n in enumerate(shape):
        u = np.clip((np.arange(n) + .5) / n * g.shape[ax] - .5, 0, g.shape[ax] - 1.001)
        i = u.astype(int); f = (u - i).astype(F)
        s = [1, 1, 1]; s[ax] = -1
        f = f.reshape(s)
        g = np.take(g, i, ax) * (1 - f) + np.take(g, i + 1, ax) * f
    return g

# what each cell is: (kind, seed, how wide, how high, how many heads)
CELLS = [('heap', 3, .86, .84, 3), ('heap', 11, .80, .92, 2), ('heap', 24, .90, .74, 4), ('tower', 5, .62, .95, 2),
         ('small', 7, .74, .46, 3), ('small', 15, .62, .52, 2), ('small', 22, .80, .38, 3), ('small', 31, .54, .40, 2),
         ('bank', 4, .97, .60, 6), ('bank', 13, .97, .46, 8), ('bank', 27, .97, .72, 5), ('flat', 6, .94, .26, 5),
         ('flat', 18, .92, .20, 4), ('rag', 9, .88, .34, 4), ('rag', 21, .80, .30, 3), ('flat', 35, .95, .32, 6)]

def balls(kind, seed, wide, high, heads):
    R = np.random.default_rng(seed)
    hx = np.sort(R.uniform(-.62, .62, heads)) * wide if heads > 2 else np.array([-.28, .24]) * wide * R.uniform(.7, 1.2, 2)
    hh = R.uniform(.50, 1., heads); hh[R.integers(heads)] = 1.
    hw = R.uniform(.13, .30, heads) * (1.35 if kind in ('heap', 'small', 'tower') else 1.) * wide
    def top(x): return high * np.max(hh * np.maximum(np.exp(-((x - hx) / hw) ** 2), .15 * np.exp(-((x - hx) / (hw * 2.4)) ** 2))) * (np.clip((wide - abs(x)) / (.62 * wide), 0, 1) ** .9 if kind == 'bank' else np.clip((wide - abs(x)) / (.22 * wide), 0, 1) ** .5)      # a bank runs out to both sides, or it ends like a wall
    L = []
    n = {'heap': 26, 'tower': 26, 'small': 18, 'bank': 44, 'flat': 40, 'rag': 18}[kind]
    for _ in range(n * 9):
        if len(L) >= n: break
        x = R.uniform(-wide, wide); t = top(x)
        if t < .05: continue
        r = R.uniform(.34, .70) * min(t, .40) * (1. if kind != 'flat' else .8) + .02
        z = R.normal(0, .5) * .22 * (.35 + .65 * min(1, t / .5))      # a ridge, not a wall: the front of it must swell and draw back
        y = .05 + R.uniform(0, 1) ** .7 * max(0., t - r * 1.05)
        if abs(x) + r > .95 or abs(z) + r > DEEP * .5 - .16: continue
        L.append((x, max(y, .04 + r * .25), z, r))
    more = []
    for x, y, z, r in L:      # heads upon heads upon heads, most of them where he sees them: before and above
        for _ in range(7 if kind in ('heap', 'tower', 'small') else 5):
            v = R.normal(0, 1, 3); v[2] = abs(v[2]) * (1 if R.random() < .85 else -1); v[1] = v[1] * .8 + .35; v /= np.linalg.norm(v)
            q = r * R.uniform(.28, .58)
            p = np.array([x, y, z]) + v * r * R.uniform(.84, 1.02)
            for c in [(p, q)] + [(p + u * q * .95, q * R.uniform(.34, .56)) for u in (lambda m: m / np.linalg.norm(m, axis=1, keepdims=True))(R.normal(0, 1, (3, 3)) + v * .9)]:
                if abs(c[0][0]) + c[1] < .97 and c[0][1] + c[1] < .96 and abs(c[0][2]) + c[1] < DEEP * .5 - .05: more.append((*c[0], c[1]))
    return np.array(L + more, F)

def cloud(n, w=W, h=H, d=D):
    kind, seed, wide, high, heads = CELLS[n]
    R = np.random.default_rng(seed + 100)
    puff = noise(5, seed, 'puff'); puff2 = noise(7, seed + 1, 'puff'); soft = noise(6, seed + 2, 'soft')
    ax = lambda m, a, b: ((np.arange(m) + .5) / m * (b - a) + a).astype(F)
    B = balls(kind, seed, wide, high, heads)
    # the heap of puffs, coarse, its whole shape bent a little
    cw, ch, cd = 256, 128, 74
    X, Y, Z = ax(cw, -1, 1), ax(ch, 0, 1), ax(cd, -DEEP / 2, DEEP / 2)
    off = R.random((9, 3)) * 7
    wx = (sample(soft, X, Y, Z, .55, off[0]) - .5) * .12; wy = (sample(soft, X, Y, Z, .55, off[1]) - .5) * .09
    s = np.zeros((cd, ch, cw), F); K = 60.
    for x, y, z, r in B:      # each only where it is near enough to count
        m = r + .16
        i, j, k = (slice(max(0, int((c - m - a0) / (a1 - a0) * n)), max(0, int((c + m - a0) / (a1 - a0) * n) + 2)) for c, a0, a1, n in ((z, -DEEP / 2, DEEP / 2, cd), (y, 0, 1, ch), (x, -1, 1, cw)))
        q = np.sqrt((X[None, None, k] + wx[i, j, k] - x) ** 2 + ((Y[None, j, None] + wy[i, j, k] - y) * 1.06) ** 2 + (Z[i, None, None] - z) ** 2) - r
        s[i, j, k] += np.exp(np.clip(-q * K, -40, 40))
    s = -np.log(s + 1e-4) / K
    s = grow(s, (d, h, w))
    x, y, z = ax(w, -1, 1), ax(h, 0, 1), ax(d, -DEEP / 2, DEEP / 2)
    Yy = y[None, :, None]
    # heads on every size, finer and finer; softer and torn low down and at the ends
    fine = np.zeros_like(s)
    amp = {'heap': 1., 'tower': 1., 'small': .92, 'bank': .9, 'flat': .75, 'rag': .7}[kind]
    for k, a, N, o in ((1.05, .085, puff, 2), (2.1, .050, puff2, 3), (4.3, .017, puff, 4), (8.7, .009, puff2, 5)): fine += (sample(N, x, y, z, k, off[o]) - .52) * a * amp
    tear = sample(soft, x, y, z, .9, off[6]) * .45 + sample(soft, x, y, z, 2.2, off[7]) * .33 + sample(soft, x, y, z, 5.1, off[8]) * .22 - .5
    low = np.clip(1 - (Yy - .05) / (.30 * high + .06), 0, 1)
    ends = np.clip((np.abs(x)[None, None] / wide - .62) / .38, 0, 1)
    loose = np.clip(low * .8 + ends * .75 + {'rag': .85, 'flat': .5}.get(kind, 0.), 0, 1)
    s = s - fine * (1.15 - .5 * loose) + tear * (.05 + .30 * loose) + loose * .012
    foot = .055 + (sample(soft, x, np.zeros(1, F), z, .8, off[3]) - .5) * .05 + (sample(soft, x, np.zeros(1, F), z, 2.6, off[4]) - .5) * .03      # it is flat below, but not cut with a knife
    s = np.maximum(s, (foot - Yy) * .85 + tear * .10)
    edge = .010 + .075 * loose
    den = np.clip(-s / edge, 0, 1); den = den * den * (3 - 2 * den) * (1 - .45 * loose) * (.72 + .55 * np.clip(-s / .12, 0, 1))
    den *= np.clip((.995 - np.abs(x)[None, None]) / .03, 0, 1) * np.clip((.985 - Yy) / .03, 0, 1) * np.clip((DEEP / 2 - np.abs(z)[:, None, None]) / .03, 0, 1)
    # which way its skin leans, so that every head has a light and a dark side of its own
    g = s
    for _ in range(max(2, int(round(9 * w / W)))):
        for a in (0, 1, 2): g = .5 * g + .25 * (np.roll(g, 1, a) + np.roll(g, -1, a))
    gz, gy, gx = np.gradient(g, DEEP / d, 1 / h, 2 / w)
    m = 1 / (np.sqrt(gx * gx + gy * gy + gz * gz) + 1e-3); gx *= m; gy *= m; gz *= m
    del s, fine, tear, loose, low, g, m
    SIG = 58.
    def blur(p, k):
        for a in (0, 1):
            p = p * (1 - 2 * k) + k * (np.roll(p, 1, a) + np.roll(p, -1, a))
        return p
    def fall(ax, back, ds, lean):
        """Light that comes in along an axis: one part straight, one that has been thrown about in the mist and comes deeper and softer."""
        o = np.empty_like(den); m = den.shape[ax]
        sh = [q for i, q in enumerate(den.shape) if i != ax]
        a = np.ones(sh, F); b = np.ones(sh, F)
        for i in (range(m - 1, -1, -1) if back else range(m)):
            q = np.take(den, i, ax) * SIG * ds
            t = np.clip(np.take(lean, i, ax) * (.72 if back else -.72) + .34, 0, 1.06)
            v = .70 * a * (.22 + .78 * t) + .30 * b * (.6 + .4 * t)
            if ax == 0: o[i] = v
            elif ax == 1: o[:, i] = v
            else: o[:, :, i] = v
            a = blur(a * np.exp(-q * .42), .05); b = blur(b * np.exp(-q * .10), .22)
        return o
    dx, dy, dz = 2 / w, 1 / h, DEEP / d
    see = np.exp(-np.cumsum(den[::-1], 0)[::-1] * SIG * dz)            # what is left on the way to the eye, who stands at +z
    part = see * (np.exp(den * SIG * dz) - 1.)                         # how much each bit of it gives him
    thick = 1 - see[0]
    tot = part.sum(0) + 1e-5
    # single scattering is weak right at the skin: gives the heads their dark clefts
    out = {}
    for name, a, back, ds in (('right', 2, True, dx), ('left', 2, False, dx), ('above', 1, True, dy), ('below', 1, False, dy), ('behind', 0, False, dz), ('before', 0, True, dz)):
        out[name] = (fall(a, back, ds, (gz, gy, gx)[a]) * part).sum(0) / tot
    mean = (part * np.cumsum(den[::-1], 0)[::-1]).sum(0) / tot
    deep = 1 - np.exp(-den.sum(0) * dz * SIG * .16)
    pic = lambda v: v[::-1]
    return n, {k: pic(v).astype(F) for k, v in out.items()}, pic(thick).astype(F), pic(deep).astype(F)

def one(q): return cloud(*q)

def boxes(A):
    """Where each cloud lies in the sheet, close round it: x, y, w, h."""
    h, w = A.shape[0] // 4, A.shape[1] // 4; o = []
    for n in range(16):
        a = A[n // 4 * h:n // 4 * h + h, n % 4 * w:n % 4 * w + w, 3] > 7
        if not a.any(): o.append([n % 4 * w, n // 4 * h, w, h]); continue
        ys = np.where(a.sum(1) > 2)[0]; xs = np.where(a.sum(0) > 3)[0]
        o.append([int(n % 4 * w + xs[0]), int(n // 4 * h + ys[0]), int(xs[-1] - xs[0] + 1), int(ys[-1] - ys[0] + 1)])
    return o

def spread(v, a):
    """Colour carried out under the empty round it, or a dark rim comes in with the smaller pictures."""
    was = v; v = v * a; w = a.copy()
    for k in (1, 2, 4, 8, 16, 32):
        for ax in (0, 1):
            v = v + .5 * (np.roll(v, k, ax) + np.roll(v, -k, ax)); w = w + .5 * (np.roll(w, k, ax) + np.roll(w, -k, ax))
    k = np.clip(a / .06, 0, 1)
    return was * k + v / (w + 1e-6) * (1 - k)

if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    out = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] != '-' else os.path.join(here, '..', '..', 'game', 'sky')
    which = [int(q) for q in sys.argv[2].split(',')] if len(sys.argv) > 2 and sys.argv[2] != '-' else range(16)
    k = float(sys.argv[3]) if len(sys.argv) > 3 else 1.
    w, h, d = int(W * k), int(H * k), int(D * k)
    A = np.zeros((h * 4, w * 4, 4), np.uint8); B = A.copy()
    if len(which) < 16 and k == 1 and os.path.exists(os.path.join(out, 'clouds_a.png')): A, B = (np.array(Image.open(os.path.join(out, 'clouds_%s.png' % q))) for q in 'ab')      # a few made anew among the others
    with Pool(int(os.environ.get("N", 4))) as p:      # some 2.5 GB of memory each at full size
        for n, L, a, deep in p.imap_unordered(one, [(n, w, h, d) for n in which]):
            y, x = n // 4 * h, n % 4 * w
            to = lambda v: (np.clip(v, 0, 1) * 255 + .5).astype(np.uint8)
            q = {}
            for name, v in L.items():
                top = np.percentile(v[a > .5], 98.5) if (a > .5).any() else 1.
                q[name] = to(spread(np.clip(v / top, 0, 1), a))
            A[y:y + h, x:x + w] = np.stack([q['right'], q['left'], q['above'], to(a)], -1)
            B[y:y + h, x:x + w] = np.stack([q['below'], q['behind'], q['before'], to(deep)], -1)
            print(n, CELLS[n][0], flush=True)
    os.makedirs(out, exist_ok=True)
    Image.fromarray(A).save(os.path.join(out, 'clouds_a.png')); Image.fromarray(B).save(os.path.join(out, 'clouds_b.png'))
    json.dump({'size': [A.shape[1], A.shape[0]], 'box': boxes(A)}, open(os.path.join(out, 'clouds.json'), 'w', newline='\n'))
