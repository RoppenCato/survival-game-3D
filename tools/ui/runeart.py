"""The blank stones the runes' signs are cut in on the glass (src/ui/rune_flap.gd, src/ui/charge.gd), with the tools of carve.py: a height for every point, lit from the upper left.
    python tools/ui/runeart.py [out dir] [only,these]      (writes game/ui/art/*.png and game/ui/art/runes.json; then import once)
stone_1..3    a blank standing stone, 72 by 92 units; Runes.sign is laid on it"""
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

if __name__ == '__main__':
    blank('stone_1', 3, 3.0, 1.0); blank('stone_2', 8, -4.0, 1.25); blank('stone_3', 14, 1.0, 0.8)
    bildstone()
    if ONLY and 'runeoak' in ONLY: bildstone('runeoak', True)
    old = os.path.join(OUT, 'runes.json')
    if os.path.exists(old): SPEC.update({k: v for k, v in json.load(open(old)).items() if k not in SPEC})
    json.dump(SPEC, open(old, 'w'), indent=1)
