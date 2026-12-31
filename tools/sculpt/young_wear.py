"""What children wear that no grown one does (src/young.gd), made out of the people's own pieces, without Blender:
  python tools/sculpt/young_wear.py            kidDress and kidDress_shift (a girl's plain gown: a child's chest, its hem at the calf), kidFeet and kidShins (bare, from the hero's) into game/models/people.glb
Again after `dress`, `dress_shift` or the hero's `feet` and `legs` were made anew."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from moves import Figure
from mend import arrays, put_back
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'models')
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def used(A):
    """only the corners its triangles still have"""
    k, i = np.unique(A['indices'].ravel(), return_inverse=True)
    return {**{n: v[k] for n, v in A.items() if n != 'indices'}, 'indices': i.astype('<u2').reshape(-1, 1)}
def cut(A, low=None, high=None):
    """what lies above `low` (or under `high`), cut off level there"""
    A = dict(A); y = A['POSITION'][:, 1]; t = A['indices'].reshape(-1, 3); inside = (y > low) if low is not None else (y < high)
    A['indices'] = t[inside[t].any(1)].reshape(-1, 1); P = A['POSITION'].copy(); P[:, 1] = np.maximum(y, low) if low is not None else np.minimum(y, high); A['POSITION'] = P
    return used(A)
def normals(A, where):
    """new ones there, corners that lie on each other sharing theirs"""
    P = A['POSITION']; t = A['indices'].reshape(-1, 3).astype(int); f = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]]); u, k = np.unique(np.round(P, 4), axis=0, return_inverse=True); k = k.ravel()
    n = np.zeros((len(u), 3)); [np.add.at(n, k[t[:, i]], f) for i in range(3)]; n = n[k]; n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); o = A['NORMAL']; n *= np.sign((n * o).sum(1, keepdims=True) + 1e-9)
    w = where[:, None]; m = o * (1 - w) + n * w; A['NORMAL'] = (m / np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9)).astype('<f4')
def flat(A, off):
    """a child's chest: what stands out before a plain rounded front is laid back to it"""
    P = A['POSITION'].copy(); x, y, z = P.T; hy = np.interp(y, [1.00, 1.08, 1.24, 1.34, 1.42, 1.50], [.112, .104, .102, .098, .086, .062]) + off
    front = hy * np.sqrt(np.clip(1 - (x / .205) ** 2, .02, 1)); w = ss(1.02, 1.10, y) * ss(1.52, 1.44, y) * ss(.185, .150, np.abs(x)); over = np.maximum(z - front, 0) * w
    P[:, 2] = z - over * .97; A = dict(A); A['POSITION'] = P.astype('<f4'); near = w * ss(-.02, .03, z); normals(A, near)
    C = A['COLOR_0'].astype(float); b = near > .3; m = np.median(C[(y > .95) & (y < 1.08) & (z > .03)] if ((y > .95) & (y < 1.08) & (z > .03)).any() else C[b], axis=0); C = C + (m - C) * (near * .55)[:, None]; C[:, 3] = A['COLOR_0'][:, 3]      # the shade that lay under it goes as well
    P = A['POSITION'].copy(); k = 1 + .13 * np.exp(-((y - 1.08) / .10) ** 2) - .07 * np.exp(-((y - .90) / .10) ** 2); body = np.abs(P[:, 0]) < .19; P[body, 0] *= k[body]; P[body, 2] = (P[body, 2] + .015) * (1 + (k[body] - 1) * .7) - .015; A['POSITION'] = P.astype('<f4')      # and no waist or hips yet
    A['COLOR_0'] = np.clip(C, 0, 65535).astype('<u2'); print('FLAT', 'most laid back %.3f m' % over.max(), int((over > .004).sum()), 'corners'); return A
def toned(A, like):
    C = A['COLOR_0'].astype(float); C[:, :3] *= like[:3] / C[:, :3].mean(0); A = dict(A); A['COLOR_0'] = np.clip(C, 0, 65535).astype('<u2'); return A

p, h = Figure(os.path.join(ROOT, 'people.glb')), Figure(os.path.join(ROOT, 'hero.glb'))
D, J = arrays(p, 'dress'); put_back(p, 'kidDress', flat(cut(D, low=.27), .004), J)
S, J = arrays(p, 'dress_shift'); put_back(p, 'kidDress_shift', flat(cut(S, low=.95), -.003), J)
skin = arrays(p, 'armsF')[0]['COLOR_0'].astype(float).mean(0)
F, J = arrays(h, 'feet'); put_back(p, 'kidFeet', toned(F, skin), J)
L, J = arrays(h, 'legs'); put_back(p, 'kidShins', toned(cut(L, high=.44), skin), J)
p.save(os.path.join(ROOT, 'people.glb')) if hasattr(p, 'save') else None
