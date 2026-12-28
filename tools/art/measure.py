"""Numbers on every movement of a figure, straight from its .glb:  python tools/art/measure.py game/models/hero.glb [clip ...]
For each clip: seconds; low = the lowest and the highest that its lowest corner gets over the ground (cm); slip = how far a standing foot strays from an
even slide (cm, for gaits; the even speed is `pace` in m/s); seam = how far the last pose is from the first (cm, for loops: one frame's step is right);
jerk = the greatest jump of any bone between two frames beside its neighbours' (cm); back = joints that bend the wrong way (degrees)."""
import json, struct, sys, numpy as np
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
class Glb:
    def __init__(s, path):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = json.loads(b[20:20 + n]); s.bin = b[28 + n:]; s.nodes = s.j['nodes']; s.par = [-1] * len(s.nodes)
        for i, q in enumerate(s.nodes):
            for c in q.get('children', []): s.par[c] = i
        s.order = []; seen = set()
        def go(i):
            if i in seen: return
            if s.par[i] >= 0: go(s.par[i])
            seen.add(i); s.order.append(i)
        for i in range(len(s.nodes)): go(i)
        s.names = [q.get('name', str(i)).replace('mixamorig:', '') for i, q in enumerate(s.nodes)]
    def acc(s, i):
        a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); k = NC[a['type']]; at = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride', 0)
        if st and st != t.itemsize * k: raw = np.frombuffer(s.bin, 'u1', st * a['count'], at).reshape(-1, st)[:, :t.itemsize * k]; o = np.frombuffer(raw.tobytes(), t).reshape(-1, k)
        else: o = np.frombuffer(s.bin, t, a['count'] * k, at).reshape(-1, k)
        if a.get('normalized'): o = o / np.iinfo(t).max
        return o.astype(float)
    def clip(s, name, fps=30):
        """the global matrices of every node at each frame: [frames, nodes, 4, 4]"""
        a = next(q for q in s.j['animations'] if q['name'] == name); T = max(s.j['accessors'][q['input']]['max'][0] for q in a['samplers']); T0 = min(s.j['accessors'][q['input']]['min'][0] for q in a['samplers']); n = int(round((T - T0) * fps)) + 1; ts = T0 + np.arange(n) / fps
        tr = np.array([q.get('translation', [0, 0, 0]) for q in s.nodes], float)[None].repeat(n, 0); ro = np.array([q.get('rotation', [0, 0, 0, 1]) for q in s.nodes], float)[None].repeat(n, 0); sc = np.array([q.get('scale', [1, 1, 1]) for q in s.nodes], float)[None].repeat(n, 0)
        for c in a['channels']:
            q = a['samplers'][c['sampler']]; x, y = s.acc(q['input'])[:, 0], s.acc(q['output']); i = c['target']['node']; p = c['target']['path']
            if p == 'rotation':
                y = y.copy()
                for k in range(1, len(y)):
                    if y[k] @ y[k - 1] < 0: y[k] = -y[k]
            o = np.stack([np.interp(ts, x, y[:, k]) for k in range(y.shape[1])], 1)
            if p == 'rotation': ro[:, i] = o / np.linalg.norm(o, axis=1, keepdims=True)
            elif p == 'translation': tr[:, i] = o
            else: sc[:, i] = o
        return s.world(tr, ro, sc)
    def world(s, tr, ro, sc):
        n = len(tr); x, y, z, w = (ro[..., k] for k in range(4)); M = np.zeros((n, len(s.nodes), 4, 4)); M[..., 3, 3] = 1
        M[..., 0, 0], M[..., 0, 1], M[..., 0, 2] = 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w); M[..., 1, 0], M[..., 1, 1], M[..., 1, 2] = 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w); M[..., 2, 0], M[..., 2, 1], M[..., 2, 2] = 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)
        M[..., :3, :3] *= sc[..., None, :]; M[..., :3, 3] = tr; G = M.copy()
        for i in s.order:
            if s.par[i] >= 0: G[:, i] = G[:, s.par[i]] @ M[:, i]
        return G
    def rest(s): return s.world(np.array([q.get('translation', [0, 0, 0]) for q in s.nodes], float)[None], np.array([q.get('rotation', [0, 0, 0, 1]) for q in s.nodes], float)[None], np.array([q.get('scale', [1, 1, 1]) for q in s.nodes], float)[None])
    def skins(s, only=None, step=1):
        o = []
        for i, q in enumerate(s.nodes):
            if 'mesh' not in q or 'skin' not in q or only and q['name'] not in only: continue
            for p in s.j['meshes'][q['mesh']]['primitives']:
                A = p['attributes']; sk = s.j['skins'][q['skin']]; o.append((q['name'], s.acc(A['POSITION'])[::step], np.array(sk['joints'])[s.acc(A['JOINTS_0'])[::step].astype(int)], s.acc(A['WEIGHTS_0'])[::step], s.acc(sk['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1), np.array(sk['joints'])))
        return o
    def skinned(s, G, sk):
        """the corners of a skin in one frame's pose"""
        n, P, J, W, IB, JN = sk; inv = np.zeros((len(s.nodes), 4, 4)); inv[JN] = IB; M = np.einsum('nij,njk->nik', G, inv); Ph = np.c_[P, np.ones(len(P))]; return np.einsum('vk,vkij,vj->vi', W, M[J], Ph)[:, :3]
FEET = {'man': ['LeftToeBase', 'RightToeBase'], 'four': ['fL_to', 'fR_to', 'hL_to', 'hR_to']}
def report(path, clips):
    g = Glb(path); four = 'fL_to' in g.names or 'hL_to' in g.names; feet = [n for n in FEET['four' if four else 'man'] if n in g.names]; S = [q for q in g.skins(step=5) if not q[0].startswith(('hammer', 'cape'))]; ix = {n: i for i, n in enumerate(g.names)}; print('==', path.split('/')[-1].split('\\')[-1])
    for a in g.j['animations']:
        n = a['name']
        if clips and n not in clips: continue
        G = g.clip(n); F = len(G); pos = G[:, :, :3, 3]; low = np.array([min(g.skinned(G[f], q)[:, 1].min() for q in S) for f in range(F)]); jo = [i for i, q in enumerate(g.nodes) if g.names[i] in ix and 'mesh' not in q]
        d2 = np.linalg.norm(pos[2:, jo] - 2 * pos[1:-1, jo] + pos[:-2, jo], axis=2) if F > 2 else np.zeros((1, 1)); jk = d2.max(); jb = g.names[jo[int(d2.max(0).argmax())]]; seam = np.linalg.norm(pos[-1, jo] - pos[0, jo], axis=1).max(); step = np.linalg.norm(np.diff(pos[:, jo], axis=0), axis=2).max(1).mean() if F > 1 else 0
        o = '%-10s %5.2f s  low %5.1f..%4.1f  seam %5.1f (a frame %4.1f)  jerk %4.1f %-10s' % (n, (F - 1) / 30, low.min() * 100, low.max() * 100, seam * 100, step * 100, jk * 100, jb)
        if n in ('walk', 'run', 'jog', 'trot', 'sneak_walk', 'leap', 'carry'):
            v, sl = [], []
            for q in feet:
                p = pos[:, ix[q]]; h = p[:, 1]; dz = np.diff(p[:, 2]) * 30; on = (h[:-1] < h.min() + .03) & (h[1:] < h.min() + .03) & (dz < 0); v += list(-dz[on]); sl += list(np.diff(p[:, 0])[on])
            if v: o += '  pace %.2f m/s, uneven %.0f%%' % (np.mean(v), 100 * np.std(v) / max(np.mean(v), 1e-6))
        if four and 'fL_lo' in ix:
            for l in ('fL', 'hL'):
                if l + '_up' not in ix: continue
                A, B, C = pos[:, ix[l + '_up']], pos[:, ix[l + '_lo']], pos[:, ix[l + '_ft']]; k = np.degrees(np.arccos(np.clip(np.einsum('ij,ij->i', (B - A) / np.linalg.norm(B - A, axis=1, keepdims=True), (C - B) / np.linalg.norm(C - B, axis=1, keepdims=True)), -1, 1))); o += ' %s bends %d..%d' % (l, k.min(), k.max())
        print(o)
if __name__ == '__main__': report(sys.argv[1], sys.argv[2:])
