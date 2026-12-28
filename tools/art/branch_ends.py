"""How the branches end: every free end of the wood in a tree's near shape, by the width of its last ring.
    python tools/art/branch_ends.py <folder of .glb> [limit in cm, 1.5]
A pipe of wood has two open rings, the thinner one is its end; a ring that is shut (a snapped stub) or that another piece of wood goes on out of is not a fault."""
import sys, json, struct, glob, os
import numpy as np
from collections import defaultdict
def read(f):
    d = open(f, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; j = json.loads(d[20:20 + n]); b = d[28 + n:]; T = {5121: 'u1', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; W = dict(SCALAR=1, VEC2=2, VEC3=3, VEC4=4)
    def acc(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; w = W[a['type']]; t = np.dtype(T[a['componentType']]); o = v.get('byteOffset', 0) + a.get('byteOffset', 0); s = v.get('byteStride', 0); return np.frombuffer(b, t, a['count'] * w, o).reshape(-1, w) if not s or s == w * t.itemsize else np.stack([np.frombuffer(b, t, w, o + k * s) for k in range(a['count'])])
    m = min(j['meshes'], key=lambda q: 'far' in q.get('name', '') or q.get('name', '').endswith('.1')); q = m['primitives'][0]; return acc(q['attributes']['POSITION']).astype(float), acc(q['attributes']['COLOR_0']), acc(q['indices']).ravel().reshape(-1, 3) if 'indices' in q else None, [x.get('name') for x in j['meshes']]
def ends(f):
    p, c, ix, names = read(f); ix = np.arange(len(p)).reshape(-1, 3) if ix is None else ix.astype(int); c = c[:, :3].astype(float); green = c[:, 1] > np.maximum(c[:, 0], c[:, 2]) * 1.02
    _, w = np.unique(np.round(p, 5), axis=0, return_inverse=True); w = w.ravel(); t = ix[~green[ix].all(1)]; t = w[t]; pos = np.zeros((w.max() + 1, 3)); pos[w] = p
    par = np.arange(len(pos))
    def root(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for a, b, d in t: ra = root(a); par[root(b)] = ra; par[root(d)] = ra
    use = defaultdict(int)
    for f_ in t:
        for a, b in ((f_[0], f_[1]), (f_[1], f_[2]), (f_[2], f_[0])): use[(min(a, b), max(a, b))] += 1
    nb = defaultdict(list)
    for (a, b), k in use.items():
        if k == 1 and a != b: nb[a].append(b); nb[b].append(a)
    seen, L = set(), defaultdict(list)
    for s in nb:
        if s in seen: continue
        st, ring = [s], []
        while st:
            a = st.pop()
            if a in seen: continue
            seen.add(a); ring.append(a); st += nb[a]
        q = pos[ring]; m = q.mean(0); L[root(s)].append((2 * np.linalg.norm(q - m, axis=1).mean(), m, len(ring), q))
    out = []
    size = defaultdict(int)
    for a in t[:, 0]: size[root(a)] += 1
    for r, l in L.items():
        if len(l) == 2 and size[r] >= 12: out.append(min(l, key=lambda e: e[0]))
    E = np.array(list(use)); own = np.array([root(a) for a in E[:, 0]]); A, B = pos[E[:, 0]], pos[E[:, 1]]; res = []
    for d, m, n, q in out:       # does other wood go on through the ring?
        w = np.linalg.svd(q - m)[2][2]; a, b = (A - m) @ w, (B - m) @ w; x = (a * b < 0) & (own != root(np.argmin(np.linalg.norm(pos - q[0], axis=1)))); k = (a[x] / (a[x] - b[x]))[:, None]; h = A[x] + (B[x] - A[x]) * k; res.append((d, m, n, m[1] > 0 and (np.linalg.norm(h - m, axis=1) < d * .62).sum() < 3))
    return res, len(L), len(t), len(ix)
if __name__ == '__main__':
    lim = float(sys.argv[2]) if len(sys.argv) > 2 else 1.5
    for f in sorted(glob.glob(sys.argv[1] + '/*.glb')):
        e, n, wood, faces = ends(f); up = [x for x in e if x[1][1] > 0]; saw = [x for x in up if x[3]]; bad = [x for x in saw if x[0] * 100 > lim]; w = max(saw, key=lambda x: x[0])
        print('%-12s faces %6d wood %6d  ends %4d (%d more go on in other wood)  over %.1f cm: %d  widest %.1f cm at %s' % (os.path.basename(f)[:-4], faces, wood, len(saw), len(up) - len(saw), lim, len(bad), w[0] * 100, np.round(w[1], 1)))
