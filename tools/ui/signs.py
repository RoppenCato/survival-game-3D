"""The runes' signs as the game draws them: tools/sculpt/runesigns.json into one sheet of white signs on clear (game/ui/art/signs.png) and their strokes (game/ui/art/signs.json),
read by Runes.sign and Runes.strokes.  python tools/ui/signs.py
Each stroke is a knife's cut: a wedge that goes in thin, is broadest a third of the way and runs out in a point; where two meet they join. Nothing is a pen's line of one width."""
import json, math, os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
W, H, PAD, U = 232, 304, 26, 18.0          # a cell, its margin and how many points one step of the field is
COLS = 8

def cut(a, k, strokes, seed):
    """the darkness of a cell: 1 in the cut, 0 outside it, soft over a point"""
    y, x = np.mgrid[0:H * 2, 0:W * 2] / 2.0 + .25
    rnd = np.random.default_rng(seed)
    xs = [p[0] for s in strokes for p in s]; ys = [p[1] for s in strokes for p in s]
    ox = W / 2 - (min(xs) + max(xs)) / 2 * U; oy = H / 2 - (min(ys) + max(ys)) / 2 * U
    out = np.zeros_like(x)
    for s in strokes:
        P = np.array(s) * U + [ox, oy]
        if len(P) > 2 and k in ROUND: P = smooth(P)
        L = np.hypot(*(P[1:] - P[:-1]).T); at = np.concatenate([[0], np.cumsum(L)]); all_ = at[-1]
        d = np.full(x.shape, 1e9)
        w0 = rnd.uniform(.92, 1.06) * 13.0
        ph = rnd.uniform(0, 9, 3)
        for i in range(len(P) - 1):
            a0, b0 = P[i], P[i + 1]; v = b0 - a0
            t = np.clip(((x - a0[0]) * v[0] + (y - a0[1]) * v[1]) / max(1e-6, v @ v), 0, 1)
            q = np.hypot(x - a0[0] - v[0] * t, y - a0[1] - v[1] * t)
            e = at[i] + t * L[i]; u = e / all_
            closed = np.allclose(P[0], P[-1])
            w = np.ones_like(u) if closed else (.36 + .64 * np.sin(np.clip(e / 46, 0, 1) * np.pi / 2)) * (.10 + .90 * np.sin(np.clip((all_ - e) / max(60, all_ * .42), 0, 1) * np.pi / 2))
            w = w0 * w * (1 + .035 * np.sin(e / 17 + ph[0]) + .025 * np.sin(e / 7.3 + ph[1]))
            d = np.minimum(d, q - w)
        out = np.maximum(out, np.clip(.5 - d, 0, 1))
    return out.reshape(H, 2, W, 2).mean((1, 3))

ROUND = {'bloodlust', 'bloodDebt', 'stoneGuard', 'strong', 'ram', 'goat', 'einherjar'}

def smooth(P, n=10):
    """a line through the points, round"""
    Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); o = []
    for i in range(1, len(Q) - 2):
        for j in range(n):
            t = j / n; p0, p1, p2, p3 = Q[i - 1:i + 3]
            o.append(.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    return np.array(o + [P[-1]])

def main():
    d = {k: v['strokes'] for k, v in json.load(open(os.path.join(ROOT, 'tools/sculpt/runesigns.json'), encoding='utf-8')).items() if 'strokes' in v}
    rows = math.ceil(len(d) / COLS)
    sheet = np.zeros((rows * H, COLS * W))
    for i, (k, s) in enumerate(d.items()): sheet[i // COLS * H:i // COLS * H + H, i % COLS * W:i % COLS * W + W] = cut(None, k, s, i + 3)
    a = (sheet * 255).astype(np.uint8)
    im = Image.merge('LA', (Image.new('L', (a.shape[1], a.shape[0]), 255), Image.fromarray(a)))
    im.save(os.path.join(ROOT, 'game/ui/art/signs.png'), optimize=True)
    json.dump({'w': W, 'h': H, 'cols': COLS, 'signs': d}, open(os.path.join(ROOT, 'game/ui/art/signs.json'), 'w', newline='\n'), separators=(',', ':'))
    print('SIGNS:', len(d), im.size, os.path.getsize(os.path.join(ROOT, 'game/ui/art/signs.png')) // 1024, 'KB')
    return im

if __name__ == '__main__': main()
