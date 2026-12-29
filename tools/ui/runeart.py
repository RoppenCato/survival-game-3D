"""The board of the runes and the blank stones their signs are cut in (src/ui/runes.gd), with the tools of carve.py: a height for every point, lit from the upper left.
    python tools/ui/runeart.py [out dir] [only,these]      (writes game/ui/art/*.png and game/ui/art/runes.json; then import once)
stone_1..3    a blank standing stone, 72 by 92 units; Runes.sign is laid on it
bildstone     the board he stands in at his altar: a picture stone as on Gotland, a plait along its rim, a doorway for him, eight hollows round him (PLACES below; src/ui/runes.gd keeps the same numbers)"""
import json, os
import numpy as np
from carve import *
import carve

def granite(shape, seed, base='#8f8b80', dark='#67645d', moss=0.0):
    h, w = shape
    big = fbm(shape, 90, 70, seed, 4); fine = fbm(shape, 3.2, 3.0, seed + 11, 3); grain = np.random.default_rng(seed + 5).random(shape).astype(np.float32)
    c = mix(rgb(base) * np.ones(shape + (3,)), rgb(dark), step(0.30, 0.78, big * 0.72 + fine * 0.28))
    c = mix(c, rgb('#a9a699'), 0.40 * step(0.60, 0.74, fbm(shape, 9, 7, seed + 21, 3)))
    c = mix(c, rgb('#4d4a45'), 0.42 * step(0.80, 0.86, noise(shape, 1.0, 0.9, seed + 31)))
    c = mix(c, rgb('#c4bfae'), 0.30 * step(0.83, 0.89, noise(shape, 0.9, 1.0, seed + 41)))
    # lichen, in rings and crumbs
    l = fbm(shape, 34, 30, seed + 51, 4) + 0.10 * noise(shape, 1.6, 1.6, seed + 52); c = mix(c, rgb('#8f9170'), 0.34 * step(0.655, 0.72, l)); c = mix(c, rgb('#a99a62'), 0.34 * step(0.745, 0.78, l))
    if moss > 0:
        y = (np.arange(h, dtype=np.float32) / S)[:, None] * np.ones((1, w), np.float32)
        m = step(0.0, 1.0, (y / (h / S) - 1 + moss) / moss + 0.9 * (fbm(shape, 12, 8, seed + 61, 3) - 0.5)); c = mix(c, rgb('#66743d'), 0.72 * m)
    rough = 1.7 * (fbm(shape, 16, 13, seed + 71, 4) - 0.5) + 0.8 * (fine - 0.5) + 0.10 * (grain - 0.5)
    return c.astype(np.float32), rough.astype(np.float32)

def blank(name, seed, lean, top, w=72, h=92):
    x, y = grid(w, h); shape = x.shape
    c, r = granite(shape, seed, moss=0.10)
    r_ = np.random.default_rng(seed).uniform(-1, 1, 9)
    cx = w / 2 + lean * (y - h * .5) / h
    t = np.clip((y - 5) / (h - 13), 0, 1)
    half = (24.0 + 5.0 * t + 0.9 * np.sin(y / 11 + seed) + 0.35 * np.sin(y / 3.7 + seed * 2))
    crown = 6.0 + top * np.abs((x - cx) / 26) ** 2.1 * 21 + 1.5 * np.sin(x / 7 + seed) + r_[0] * 2.4 * np.sign(x - cx) * np.minimum(1, np.abs(x - cx) / 16)
    d = np.maximum(np.abs(x - cx) - half, np.maximum(crown - y, y - (h - 6.0 + 1.0 * np.sin(x / 5 + seed))) * 0.9)
    for i, (a, k) in enumerate(((-2.45, 3.0), (-0.75, 2.2), (0.15, 1.8))):      # flakes struck off its edge
        a += r_[i + 1] * 0.25; px, py = w / 2 + np.cos(a) * 36, h * .46 + np.sin(a) * 45
        d = np.maximum(d, 6.0 + k + r_[i + 4] - np.hypot((x - px) * .75, (y - py) * .8))
    H = 7.0 * step(0, 9.0, -d) ** .6 + r * 1.3
    line = np.exp(-((d + 1.0) / 0.95) ** 2)
    o = finish(c, H.astype(np.float32), line.astype(np.float32), 0.62, 0.95, 0.25)
    o = ink(o, step(0.10, 0.62, (x - cx) / 40 + 0.15 * np.sin(y / 8)), 0.26, rgb('#2a2734'))      # its far side
    a = 1 - step(-0.35, 0.35, d)
    fall = 0.38 * (1 - step(0.5, 1.0, np.hypot((x - w / 2 - 4) / 36, (y - h + 6.5) / 5.5)))      # what it throws under it
    write(name, mix(np.zeros(shape + (3,)) + 0.07, o, a), np.maximum(a, fall))

# ---- the board ----

BW, BH = 712, 800
ARCH_ = (356.0, 196.0, 112.0, 470.0)
NICHE = (84.0, 104.0)
PLACES_ = [(136.0, 196.0 + i * 141.0) for i in range(4)] + [(BW - 136.0, 196.0 + i * 141.0) for i in range(4)]      # the middle of each hollow; its name stands under it

def slab(x, y):
    """How far outside the stone's outline (inside: less than nought): a broad foot, and a cap like a mushroom's."""
    cx = BW / 2
    t = np.clip((y - 150) / (BH - 150), 0, 1)
    body = np.maximum(np.abs(x - cx) - (318 + 20 * t - 16 * np.sin(np.clip((y - 90) / 190, 0, 1) * np.pi)), y - (BH - 8 + 3 * np.sin(x / 41)))
    body = np.maximum(body, 120 - y)
    cap = (np.hypot((x - cx) / 344, (y - 168) / 162) - 1) * 162
    k = 34.0; m = np.clip(0.5 + 0.5 * (cap - body) / k, 0, 1)
    d = cap * (1 - m) + body * m - k * m * (1 - m)
    return d + 1.5 * np.sin(x / 37 + y / 53) + 0.9 * np.sin(x / 17 - y / 26 + 1.3)

def rim_path(off, n=2600):
    """The way along the stone's outline, off units inside it, from one foot over the top to the other: points and which way is out."""
    cx, cy = BW / 2, 430.0
    a = np.linspace(np.pi * 0.5 + 0.735, np.pi * 2.5 - 0.735, n)
    lo = np.zeros(n); hi = np.full(n, 700.0)
    for _ in range(30):
        m = (lo + hi) / 2; q = slab(cx + np.cos(a) * m, cy + np.sin(a) * m) + off
        lo = np.where(q < 0, m, lo); hi = np.where(q < 0, hi, m)
    p = np.stack([cx + np.cos(a) * lo, cy + np.sin(a) * lo], 1)
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))]); u = np.arange(0, s[-1], 1.0)
    p = np.stack([np.interp(u, s, p[:, 0]), np.interp(u, s, p[:, 1])], 1)
    for _ in range(8): p[1:-1] = (p[:-2] + p[1:-1] * 2 + p[2:]) / 4
    v = np.gradient(p, axis=0); v /= np.hypot(*v.T)[:, None]
    return p.astype(np.float32), np.stack([v[:, 1], -v[:, 0]], 1).astype(np.float32)

def bildstone(name='bildstone', wood=False):
    x, y = grid(BW, BH); shape = x.shape
    c, r = oak(shape, 7, '#835a35', '#50331d') if wood else granite(shape, 17, '#98948a', '#77746b', 0.045)
    d = rect(x, y, 0, 0, BW, BH, 5.0) if wood else slab(x, y)
    H = (7.0 * step(0, 10.0, -d) ** .6).astype(np.float32); line = np.exp(-((d + 1.1) / 1.0) ** 2).astype(np.float32)
    # the band along its rim: sunk, a plait of three in it
    B0, B1 = 13.0, 43.0
    low = y > (BH - 74 if not wood else 1e9)      # the foot of the stone is bare: it stood in the ground
    band = (-d > B0) & (-d < B1) & ~low
    ground = np.where(band, -2.2, 0.0).astype(np.float32); H += ground
    for at in (B0, B1): H += np.where(low, 0, 2.2 * np.exp(-((-d - at) / 1.5) ** 2)); line = np.maximum(line, np.where(low, 0, 0.62 * np.exp(-((-d - at - (2.0 if at == B0 else -2.0)) / 0.62) ** 2)))
    if not wood: line = np.maximum(line, np.where((-d > B0 - 1) & (-d < B1 + 1), 0.7 * np.exp(-((y - BH + 74) / 0.8) ** 2), 0))
    path, n = rim_path((B0 + B1) / 2)
    if wood: path, n = box_path((B0 + B1) / 2, (B0 + B1) / 2, BW - B0 - B1, BH - B0 - B1, 12), None
    if n is None:
        v = np.gradient(path, axis=0); v /= np.maximum(1e-6, np.hypot(*v.T))[:, None]; n = np.stack([v[:, 1], -v[:, 0]], 1).astype(np.float32)
    pieces = []; line = line.astype(np.float32); H = H.astype(np.float32)
    for p, z in plait(path, n, 8.4, 66.0, 3): pieces += strand(H, line, p, z, 4.0, 1.1, 2.7, 0.6)
    got = carve.carve(H, line, H.copy(), pieces, band)
    line = np.maximum(line, np.where(band & ~got, 0.36, 0)).astype(np.float32)
    # the doorway he stands in
    cx, top, half, high = ARCH_
    q = arched(x, y, cx, top, half, high); foot = y < top + high
    H += np.where(foot, 2.8 * np.exp(-((q - 5.5) / 3.0) ** 2) - 2.0 * np.exp(-((q - 11.5) / 1.6) ** 2), 0)
    for at in (1.2, 9.6, 13.2): line = np.maximum(line, np.where(foot, 0.72 * np.exp(-((q - at) / 0.62) ** 2), 0))
    H -= 5.0 * (1 - step(-3, 0.4, q))
    # the eight hollows, each with a rounded top
    floor = np.zeros(shape, np.float32)
    for px, py in PLACES_:
        w, h = NICHE
        q = arched(x, y, px, py - h / 2, w / 2, h); q = np.maximum(q, y - (py + h / 2))
        H = H - 4.6 * (1 - step(-4.0, 0.4, q)) + 1.5 * np.exp(-((q - 3.2) / 1.6) ** 2)
        line = np.maximum(line, 0.95 * np.exp(-((q + 0.2) / 0.7) ** 2)); floor = np.maximum(floor, 1 - step(-3.0, -0.4, q))
    c = mix(c, c * (0.42 if wood else 0.50) + (0.02 if wood else 0.0), floor)
    H = (H + r).astype(np.float32)
    o = finish(c, H, np.clip(line, 0, 1).astype(np.float32), 0.52, 0.72, 0.40)
    o = o * (1.04 - 0.16 * step(0.2, 1.0, y / BH))[..., None]
    write(name, o, 1 - step(-0.4, 0.4, d))

if __name__ == '__main__':
    blank('stone_1', 3, 3.0, 1.0); blank('stone_2', 8, -4.0, 1.25); blank('stone_3', 14, 1.0, 0.8)
    bildstone()
    if ONLY and 'runeoak' in ONLY: bildstone('runeoak', True)
    old = os.path.join(OUT, 'runes.json')
    if os.path.exists(old): SPEC.update({k: v for k, v in json.load(open(old)).items() if k not in SPEC})
    json.dump(SPEC, open(old, 'w'), indent=1)
