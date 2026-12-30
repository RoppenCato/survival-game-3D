"""The ! and ? of the quests, and the cogwheel on a bag (Robin, 2026-12-30: "The exclamation marks look weird, like they are cut off"):   python tools/ui/asks.py [out dir]
Gilded, cast letters: a stroke with round ends whose width swells and thins as a broad pen's does, raised to a ridge as a chisel leaves it and lit from the upper left; an ink rim round it, a little heavier on the shadow side.
Every edge is reckoned (the distance from the shape), not painted, so that nothing is cut and all is as sharp at any size. Two of each: ask_* over people's heads and on the ribbon, with a soft dark
shadow; quest_* on the maps, smaller, with a breath of paper round it. Writes the pictures and asks.json. Then import once."""
import json, os, sys
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '../../game/ui/art')
SPEC = {}
INK = np.array([38, 23, 13.])

def ramp(t, stops):
    t = np.clip(t, 0, 1)
    return np.stack([np.interp(t, [s[0] for s in stops], [s[1][i] for s in stops]) for i in range(3)], -1)

GOLD = [(0, (112, 58, 14)), (.28, (178, 104, 24)), (.52, (232, 164, 42)), (.72, (250, 200, 82)), (.9, (255, 232, 158)), (1, (255, 248, 218))]
BRASS = [(0, (62, 38, 18)), (.3, (112, 74, 34)), (.55, (168, 122, 62)), (.76, (208, 166, 98)), (1, (248, 224, 166))]
BRIGHT = [(0, (104, 62, 20)), (.3, (172, 112, 38)), (.55, (232, 172, 72)), (.76, (252, 212, 122)), (1, (255, 246, 208))]

def smooth(P, n=60):
    """a round line through points [x, y, half its width]"""
    P = np.array(P, float); Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]; t = np.linspace(0, 1, n, endpoint=False)[:, None]
        o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(o + [P[-1:]])

def stroke(X, Y, P):
    d = np.full(X.shape, 1e9)
    for x, y, r in smooth(P): d = np.minimum(d, np.hypot(X - x, Y - y) - r)
    return d

DOT = lambda X, Y: np.hypot(X, Y - 12.1) - 3.35
SHAPES = {
    'new': (26, 42, lambda X, Y: np.minimum(stroke(X, Y, [(0, -11.4, 4.5), (0, -6, 3.9), (0, -.5, 2.9), (0, 4.0, 1.85)]), DOT(X, Y))),
    'done': (32, 42, lambda X, Y: np.minimum(stroke(X, Y, [(-6.9, -8.2, 2.35), (-5.2, -12.2, 2.5), (-.4, -14.1, 2.9), (4.9, -12.0, 3.5), (6.0, -7.3, 3.55), (3.0, -3.3, 3.0), (.5, .1, 2.4), (0, 4.0, 1.8)]), DOT(X, Y)))}

def cog(X, Y, teeth=8, r=7.0, high=2.7, half=1.75, hole=2.9):
    a = np.arctan2(Y, X); step = 2 * np.pi / teeth; a = (a + step / 2) % step - step / 2; l = np.hypot(X, Y)
    u, v = l * np.cos(a), l * np.sin(a)                                  # a tooth lies along u
    w = half - (u - r) * .16                                             # and narrows outwards
    q = np.stack([np.abs(u - (r + high / 2 - 1)) - (high / 2 + .4), np.abs(v) - w + .6], -1)
    tooth = np.hypot(np.maximum(q[..., 0], 0), np.maximum(q[..., 1], 0)) + np.minimum(q.max(-1), 0) - .6
    k = 1.1; d1 = l - r; h = np.clip(.5 + .5 * (d1 - tooth) / k, 0, 1)    # and grows out of the wheel without a seam
    return np.maximum(d1 * (1 - h) + tooth * h - k * h * (1 - h), hole - l)

def draw(name, w, h, f, T, k=1., bevel=2.6, rim=1.9, tone=GOLD, halo=None, y0=0., S=3, cut=0.):
    n = T * S; X, Y = np.meshgrid((np.arange(w * n) + .5) / n - w / 2, (np.arange(h * n) + .5) / n - h / 2 - y0)
    X, Y = X / k, Y / k; d = f(X, Y) * k; e = 1.2 / n
    t = np.clip(-d / bevel, 0, 1); z = (np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1)) * .8 * (1 - cut) + t * .62 * cut) * bevel      # cut: how much of a chisel's ridge there is in it, for a cast thing's round back
    gy, gx = np.gradient(z, 1 / n); m = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1); L = np.array([-.52, -.66, .54])
    lit = (-gx * L[0] - gy * L[1] + L[2]) * m; H = L + [0, 0, 1]; H = H / np.linalg.norm(H)
    shine = np.clip((-gx * H[0] - gy * H[1] + H[2]) * m, 0, 1) ** 26
    body = ramp(.10 + .72 * np.clip(lit, -.1, 1) + .34 * shine, tone)
    cover = lambda q, s=1.: np.clip(.5 - q / (e * 2 * s), 0, 1)
    inside, ink = cover(d), np.maximum(cover(d - rim), cover(f(X - .5, Y - .7) * k - rim))
    if halo is not None: under, far = np.array(halo, float), .92 * np.exp(-np.maximum(d - rim, 0) ** 2 / 3.6)
    else: under, far = np.array([16, 9, 4.]), .55 * np.exp(-np.maximum(f(X - .9, Y - 1.5) * k - rim, 0) ** 2 / 4.5)
    edge = np.clip(np.minimum(np.minimum(np.arange(w * n)[None, :], w * n - 1 - np.arange(w * n)[None, :]), np.minimum(np.arange(h * n)[:, None], h * n - 1 - np.arange(h * n)[:, None])) / (1.2 * n), 0, 1)
    far = far * edge                                                       # and that is gone before the picture's end
    a = far; C = np.broadcast_to(under, body.shape) * a[..., None]
    for col, q in ((INK, ink), (body, inside)): C = C * (1 - q[..., None]) + col * q[..., None]; a = a * (1 - q) + q
    im = np.concatenate([C, a[..., None] * 255], -1).reshape(h * T, S, w * T, S, 4).mean((1, 3))
    A = im[..., 3:]; im[..., :3] = np.where(A > 0, im[..., :3] / np.maximum(A / 255, 1e-6), INK)
    assert im[[0, -1]][..., 3].max() < 3 and im[:, [0, -1]][..., 3].max() < 3, name + ' reaches the edge of its picture'
    Image.fromarray(np.clip(im + .5, 0, 255).astype(np.uint8), 'RGBA').save(os.path.join(OUT, name + '.png'), optimize=True); SPEC[name] = {'w': w, 'h': h}

for n, (w, h, f) in SHAPES.items():
    draw('quest_' + n, w, h, f, 3, k=.94, bevel=4.2, cut=.75, halo=(246, 234, 204))
    draw('ask_' + n, round(w * 1.4) + 4, round(h * 1.4) + 4, f, 4, k=1.4, bevel=6.2, cut=.75, rim=2.5)
draw('cog', 30, 30, cog, 4, bevel=1.5, rim=1.25, tone=BRASS)
draw('cog_over', 30, 30, cog, 4, bevel=1.5, rim=1.25, tone=BRIGHT)
json.dump(SPEC, open(os.path.join(OUT, 'asks.json'), 'w'), separators=(',', ':'))
print(SPEC)
