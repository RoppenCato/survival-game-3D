"""Draws the sheet the trolls' skin takes its finest grain from (game/models/troll_hide.png): it repeats, 1024 across. r, g: how it rises along the two ways; b: pores and the fine creases between them; a: the great cracks, for
what is more stone than skin.   python tools/sculpt/trolls/hide_sheet.py"""
import numpy as np, os
from PIL import Image
N = 1024
def pn(n, seed, o=1):
    out = t = 0; a = 1
    for q in range(o):
        m = n * 2 ** q; g = np.random.RandomState(seed + q).rand(m, m); x = np.arange(N) / N * m; i = x.astype(int); f = x - i; f = f * f * (3 - 2 * f); j = (i + 1) % m
        A = g[np.ix_(i, i)] * (1 - f)[None] + g[np.ix_(i, j)] * f[None]; B = g[np.ix_(j, i)] * (1 - f)[None] + g[np.ix_(j, j)] * f[None]; out = out + a * (A * (1 - f)[:, None] + B * f[:, None]); t += a; a *= .5
    return out / t
def vor(n, seed, wx=0, wy=0):
    g = np.random.RandomState(seed); ox, oy, h = g.rand(n, n), g.rand(n, n), g.rand(n, n); y, x = np.meshgrid(np.arange(N) / N * n, np.arange(N) / N * n, indexing='ij'); x = x + wx; y = y + wy; bx, by = np.floor(x).astype(int), np.floor(y).astype(int); f1 = np.full((N, N), 9.); f2 = f1.copy(); who = np.zeros((N, N))
    for i in (-1, 0, 1):
        for k in (-1, 0, 1): cx, cy = bx + i, by + k; mx, my = cx % n, cy % n; d = np.hypot(cx + .08 + .84 * ox[my, mx] - x, cy + .08 + .84 * oy[my, mx] - y); c = d < f1; f2 = np.where(c, f1, np.minimum(f2, d)); who = np.where(c, h[my, mx], who); f1 = np.minimum(f1, d)
    return f1, f2, who
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def w(n, s, m): return (pn(n, s, 2) - .5) * m
def blur(x):
    for a in (0, 1): x = (np.roll(x, 1, a) + 2 * x + np.roll(x, -1, a)) / 4
    return x
a1, a2, h1 = vor(9, 1, w(8, 11, 1.4), w(8, 12, 1.4)); gate = ss(.40, .60, pn(4, 51, 2)); big = (1 - ss(0, .05 + .10 * pn(6, 31), a2 - a1)) * gate
s1, s2, h4 = vor(26, 7, w(16, 21, 1.2), w(16, 22, 1.2)); big = np.maximum(big, .7 * (1 - ss(0, .10, s2 - s1)) * ss(.45, .62, pn(5, 61, 2)))
b1, b2, h2 = vor(46, 2, w(24, 13, 1.3), w(24, 14, 1.3)); fold = 1 - ss(0, .26, b2 - b1)                      # the lozenges of old skin
c1, c2, h5 = vor(92, 9, w(40, 15, 1.2), w(40, 16, 1.2)); fine = 1 - ss(0, .30, c2 - c1)
p1, p2, h3 = vor(120, 3); pore = ss(.34, .05, p1) * (h3 > .55); lump = np.sqrt(np.clip(1 - (s1 / .30) ** 2, 0, 1)) * (h4 > .82)
H = .5 + .13 * (pn(6, 41, 3) - .5) + .085 * np.sqrt(ss(0, .5, b2 - b1)) + .045 * np.sqrt(ss(0, .5, c2 - c1)) - .08 * pore - .16 * big + .10 * lump + .05 * (h2 - .5)
H = blur(H); gx, gy = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * N / 2, (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * N / 2; s = 26.
im = np.stack([np.clip(gx / s * .5 + .5, 0, 1), np.clip(gy / s * .5 + .5, 0, 1), blur(np.clip(fold * .55 + fine * .22 + pore * .55, 0, 1)), blur(np.clip(big, 0, 1))], -1)
Image.fromarray((im * 255 + .5).astype('u1'), 'RGBA').save(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'game', 'models', 'troll_hide.png')); print('hide', gx.std())
