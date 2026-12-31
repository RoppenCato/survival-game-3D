"""python tools/art/city_walk.py [name ...] : does the data of the city's buildings (assets/models/city_buildings.json) let a man go where he should? He is a disc of 0.28 m, 1.75 m high, who steps up 0.45 m.
From the ground, and from the walk where there is one, every place he can reach is filled in; told are the floors he reaches and those he does not. walk=<name> also draws it from above."""
import json, sys, os, math
import numpy as np
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'); D = json.load(open(os.path.join(ROOT, 'assets/models/city_buildings.json'), encoding='utf8')); C, R, H, UP, DOWN = .10, .28, 1.75, .45, .60
def inside(P, X, Z):
    s = np.ones(X.shape, bool); a = sum(P[i][0] * P[(i + 1) % len(P)][1] - P[(i + 1) % len(P)][0] * P[i][1] for i in range(len(P))); g = 1 if a > 0 else -1
    for (x0, z0), (x1, z1) in zip(P, P[1:] + P[:1]): s &= ((x1 - x0) * (Z - z0) - (z1 - z0) * (X - x0)) * g >= -1e-6
    return s
def height(q, X, Z):
    P, y = np.array(q['q'], float), np.array(q['y'], float)
    if np.ptp(y) < 1e-6: return np.full(X.shape, y[0])
    A = np.c_[P, np.ones(len(P))]; k = np.linalg.lstsq(A, y, rcond=None)[0]; return k[0] * X + k[1] * Z + k[2]
def far(w, X, Z):
    x0, z0, x1, z1, h = w[:5]; dx, dz = x1 - x0, z1 - z0; l = dx * dx + dz * dz + 1e-9; t = ((X - x0) * dx + (Z - z0) * dz) / l; n = math.sqrt(l); al = np.maximum(0, np.maximum(-t, t - 1)) * n; ac = np.maximum(0, np.abs((X - x0) * dz - (Z - z0) * dx) / n - h); return np.hypot(al, ac)
def walk(name):
    d = D[name]; W = d.get('walls', []); S = d.get('stands', []); xs = [v for w in W for v in (w[0], w[2])] + [p[0] for q in S for p in q['q']]; zs = [v for w in W for v in (w[1], w[3])] + [p[1] for q in S for p in q['q']]; x = np.arange(min(xs) - 2, max(xs) + 2, C); z = np.arange(min(zs) - 2, max(zs) + 2, C); X, Z = np.meshgrid(x, z, indexing='ij')
    L = [np.zeros(X.shape)] + [np.where(inside(q['q'], X, Z), height(q, X, Z), np.nan) for q in S]; free = []
    for y in L:
        f = ~np.isnan(y)
        for w in W: f &= ~((far(w, X, Z) < R) & (w[5] < y + H) & (w[6] > y + UP))
        for q in L:          # nothing low over his head
            with np.errstate(invalid='ignore'): f &= ~((q > y + UP + .2) & (q < y + H) & (q > .1))
        free.append(f)
    seen = [np.zeros(X.shape, bool) for _ in L]; seen[0][0, 0] = True
    if 'walk' in d: seen[0][0, 0] = True; i = np.argmin(np.abs(x - (min(p[0] for q in S for p in q['q']) + .1))) if d.get('len') else None
    if 'walk' in d and d.get('len'):
        for k, y in enumerate(L):
            if k and np.nanmax(np.nan_to_num(y, nan=-99)) > d['walk'] - .1: j = np.argwhere(free[k] & (np.abs(X - x[i]) < .5)); [seen[k].__setitem__(tuple(j[len(j) // 2]), True)] if len(j) else None
    elif 'walk' in d:          # a tower: he comes along the wall
        for k, y in enumerate(L):
            if k and abs(np.nanmin(np.nan_to_num(y, nan=99)) - d['walk']) < .1: j = np.argwhere(free[k] & (X < -d['radius'] - .0)); [seen[k].__setitem__(tuple(j[len(j) // 2]), True)] if len(j) else None
    # filled in row by row: a run of free cells at a time, and through to the other floors where one steps over
    n, m = X.shape; Y = np.nan_to_num(np.stack(L), nan=-99.0); F = np.stack(free); N = len(L); seen_ = np.stack(seen) & F; todo = [tuple(t) for t in np.argwhere(seen_)]; Yl, Fl, sl = Y.tolist(), F.tolist(), seen_.tolist(); near = [[k for k in range(N) if (F[k] & F[a]).any() or k == 0 or a == 0 or True] for a in range(N)]
    tops = [np.argwhere(F[k]) for k in range(N)]; box = [(t[:, 0].min() - 1, t[:, 0].max() + 1, t[:, 1].min() - 1, t[:, 1].max() + 1) if len(t) else (9, 0, 9, 0) for t in tops]
    while todo:
        k, a, b = todo.pop(); y = Yl[k][a][b]
        for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            c, e = a + da, b + db
            if not (0 <= c < n and 0 <= e < m): continue
            for q in range(N):
                if box[q][0] <= c <= box[q][1] and box[q][2] <= e <= box[q][3] and not sl[q][c][e] and Fl[q][c][e] and -DOWN <= Yl[q][c][e] - y <= UP: sl[q][c][e] = True; todo.append((q, c, e))
    seen = list(np.array(sl))
    levels = {}
    for k, y in enumerate(L[1:], 1):
        if np.isnan(y).all(): continue
        a, b = levels.get(round(float(np.nanmax(y)), 1), (0, 0)); levels[round(float(np.nanmax(y)), 1)] = (a + seen[k].sum(), b + free[k].sum())
    return X, Z, L, free, seen, levels
if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a]; O = dict(a.split('=', 1) for a in sys.argv[1:] if '=' in a); bad = 0
    for n in A or sorted(k for k in D if D[k].get('walls') or D[k].get('stands')):
        X, Z, L, free, seen, lv = walk(n); t = ['%s: %d%%' % (y, 100 * a / max(1, b)) for y, (a, b) in sorted(lv.items())]; f = [y for y, (a, b) in lv.items() if a < .6 * b or b == 0]; bad += bool(f); print(('?? ' if f else 'ok ') + n, '  '.join(t))
        if 'out' in O:
            from PIL import Image
            im = np.full(X.shape + (3,), 235, np.uint8)
            for w in D[n].get('walls', []): im[far(w, X, Z) <= 0] = np.minimum(im[far(w, X, Z) <= 0], (120, 110, 100) if w[5] < 1 else (190, 170, 150))
            for k in range(1, len(L)): c = np.array([[90, 150, 220], [90, 190, 90], [230, 150, 60], [200, 90, 160], [90, 200, 200]][k % 5]); m = seen[k]; im[m] = (im[m] * .5 + c * .5).astype(np.uint8); m = free[k] & ~seen[k]; im[m] = (220, 40, 40)
            Image.fromarray(np.flipud(im.transpose(1, 0, 2)[::-1])).resize((X.shape[0] * 3, X.shape[1] * 3), 0).save(os.path.join(O['out'], n + '_walk.png'))
    print('CITY WALK: %d of %d with a floor he cannot reach' % (bad, len(A or D)))
