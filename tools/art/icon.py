"""A thing's picture for the bag, drawn from its sculpt (out.py's packed form), in the manner of the others in game/ui/icon: lit from the upper left, a dark soft edge, nothing behind it.
  python tools/art/icon.py <stem> <piece> <out.png> [turn=-24 tip=14 roll=0 size=160 fill=.84 cut=-9 spin=0: first so far round its own z, for what stands or hangs]
The piece is seen along its own z (a shield's face), turned and tipped by so many degrees; a haft stands up z: turn=0 tip=-90 roll=-45, and cut=.2 leaves out what is lower, so that a long thing's head can be seen. Then `python tools/ui/lit.py`, and import once."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sculpt'))
from pieces_glb import read

def draw(stem, name, out, turn=-24., tip=14., roll=0., size=160, fill=.84, cut=-9., spin=0.):
    p, n, c, w, f = read(stem)[name][0][:5]; c = np.asarray(c, float); c = c / 255 if c.max() > 1.5 else c; a, b, r = np.radians([turn, tip, roll]); f = np.asarray(f).reshape(-1, 3); f = f[p[f][:, :, 2].max(1) > cut]; p = np.maximum(p, (-9, -9, cut)); own = np.unique(f); p[np.setdiff1d(np.arange(len(p)), own)] = p[own[0]]
    M = np.array([[np.cos(r), -np.sin(r), 0], [np.sin(r), np.cos(r), 0], [0, 0, 1]]) @ np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]]) @ np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    s = np.radians(spin); M = M @ np.array([[np.cos(s), -np.sin(s), 0], [np.sin(s), np.cos(s), 0], [0, 0, 1]]); p = p @ M.T; n = n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9) @ M.T; S = size * 4; lo, hi = p[:, :2].min(0), p[:, :2].max(0); k = S * fill / (hi - lo).max(); q = (p[:, :2] - (lo + hi) / 2) * k * (1, -1) + S / 2
    L = np.array([-.45, .62, .64]); L /= np.linalg.norm(L); lit = .60 + .62 * np.clip(n @ L, 0, 1); col = np.clip(c[:, :3] * lit[:, None], 0, 1)
    Z = np.full((S, S), -1e9); C = np.zeros((S, S, 3)); f = np.asarray(f).reshape(-1, 3)
    for t in f:
        x, y = q[t, 0], q[t, 1]; d = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0])
        if d >= 0: continue      # looks away (y runs down in a picture)
        x0, x1, y0, y1 = int(x.min()), int(x.max()) + 1, int(y.min()), int(y.max()) + 1; X, Y = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1)); u = ((X - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (Y - y[0])) / d; v = ((x[1] - x[0]) * (Y - y[0]) - (X - x[0]) * (y[1] - y[0])) / d
        z = p[t[0], 2] * (1 - u - v) + p[t[1], 2] * u + p[t[2], 2] * v; m = (u >= -.02) & (v >= -.02) & (u + v <= 1.02); m &= z > Z[Y, X]; X, Y, u, v = X[m], Y[m], u[m, None], v[m, None]; Z[Y, X] = z[m]; C[Y, X] = col[t[0]] * (1 - u - v) + col[t[1]] * u + col[t[2]] * v
    A = (Z > -1e8).astype(float); near = np.where(A > 0, Z, Z[A > 0].min() - .05); step = sum(np.clip(np.roll(near, s, ax) - near - .006, 0, .02) / .02 for ax in (0, 1) for s in (-3, 3)); C *= (1 - .55 * np.clip(step, 0, 1))[..., None]      # a line where one part stands over another
    im = Image.fromarray((np.dstack([C, A]) * 255 + .5).astype('uint8')).resize((size, size), Image.LANCZOS); a_ = np.asarray(im, float) / 255; al = a_[..., 3:]
    e = Image.fromarray((A * 255).astype('uint8')).filter(ImageFilter.MaxFilter(19)).filter(ImageFilter.GaussianBlur(3.2)).resize((size, size), Image.LANCZOS); e = np.asarray(e, float)[..., None] / 255 * .92; ink = np.array([.135, .095, .075])
    o = a_[..., :3] * al + ink * e * (1 - al); oa = al + e * (1 - al); Image.fromarray((np.clip(np.dstack([np.where(oa > .004, o / np.maximum(oa, .004), ink), oa]), 0, 1) * 255 + .5).astype('uint8')).save(out)
if __name__ == '__main__':
    kv = {k: float(v) if '.' in v or k != 'size' else int(v) for k, v in (a.split('=') for a in sys.argv[4:])}; draw(*sys.argv[1:4], **kv); print('ICON', sys.argv[3])
