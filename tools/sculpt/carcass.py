"""The game's own beasts hung by their hind legs (Bruce, 2027-01-01), for butcher.py: hung('boar' | 'deer' | 'wolf') gives their skin out of game/models/<beast>.glb, every bone turned
to where it hangs, so that fur and colours are the same as on the living one; and the stick through the hocks, lashed, which lies in the hook. 0,0,0 is where the hook bears the stick.
Worked out in the game's axes (y up, the beast looks along +z), handed over in Blender's. Run alone with python it tells how long each one hangs."""
import json, struct, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
TYPES = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}

# how each one hangs: size, half the way between the hocks, and the way each bone points (x is outward); neck and head: degrees they are turned back up from hanging straight on in the spine's own line; tail: each of its bones' way, (up, out from the back)
HANG = {
    'boar': dict(size=1.0, apart=.165, shank=(-.02, -1, -.10), thigh=(-.02, -1, .16), cannon=(.10, .60, -.80), up=(.02, -.78, -.62), lo=(-.02, -.97, -.22), ft=(.0, -.95, -.30), spine=90, neck=6, head=2, tail=((-.72, .70),)),
    'deer': dict(size=.90, apart=.150, shank=(-.05, -1, -.06), thigh=(-.02, -1, .10), cannon=(.06, .52, -.85), up=(.03, -.70, -.70), lo=(.0, -.96, -.26), ft=(.0, -.93, -.36), spine=90, neck=8, head=22, tail=((-.55, .83),), smooth=40),
    'wolf': dict(size=1.0, apart=.140, shank=(-.06, -1, -.08), thigh=(-.03, -1, .12), cannon=(.06, .56, -.83), up=(.03, -.80, -.55), lo=(.0, -.97, -.22), ft=(.0, -.97, -.20), spine=90, neck=8, head=14, tail=((-.25, .97), (-.97, .25))),
}


def load(kind):
    b = open(os.path.join(HERE, '../../game/models', kind + '.glb'), 'rb').read()
    n = struct.unpack('<I', b[12:16])[0]
    J, B = json.loads(b[20:20 + n]), b[28 + n:]
    def acc(i):
        a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]
        t, w = np.dtype(TYPES[a['componentType']]), WIDE[a['type']]
        at, step = v.get('byteOffset', 0) + a.get('byteOffset', 0), v.get('byteStride', 0) or t.itemsize * w
        q = np.ndarray((a['count'], w), t, B, at, (step, t.itemsize)).copy()
        return q.astype(float) / np.iinfo(t).max if a.get('normalized') else q
    p = J['meshes'][0]['primitives'][0]
    A = {k: acc(i) for k, i in p['attributes'].items()}
    s = J['skins'][0]
    names = [J['nodes'][i]['name'] for i in s['joints']]
    bind = np.linalg.inv(acc(s['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float))
    up = {c: i for i, x in enumerate(J['nodes']) for c in x.get('children', [])}
    parent = {J['nodes'][i]['name']: J['nodes'][up[i]]['name'] for i in s['joints']}
    return A, acc(p['indices']).reshape(-1, 3).astype(int), names, {n: bind[i][:3, 3] for i, n in enumerate(names)}, parent


def rx(d):
    c, s = np.cos(np.radians(d)), np.sin(np.radians(d))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def unit(v):
    v = np.array(v, float)
    return v / np.linalg.norm(v)


def onto(a, b):
    """the shortest turn that brings a's way onto b's"""
    a, b = unit(a), unit(b)
    v, c = np.cross(a, b), a @ b
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c) if c > -.9999 else np.diag([1., -1., -1.])


def parts(p, F):
    """which piece of the beast each corner belongs to, and how many corners that piece has: the skin is one, every tuft and eye its own"""
    u, inv = np.unique(p.round(5), axis=0, return_inverse=True)
    inv = inv.ravel(); G = inv[F]; lab = np.arange(len(u))
    while True:
        m, n = lab[G].min(1), lab.copy()
        for i in range(3): np.minimum.at(n, G[:, i], m)
        n = n[n]
        if (n == lab).all(): break
        lab = n
    _, L, n = np.unique(lab[inv], return_inverse=True, return_counts=True)
    L = L.ravel()
    return L, n


def dressed(kind, keep=1.):
    """the hung skin with its eyes closed and keep of its tufts, the fewer the broader"""
    q, m, c, F, P, (A, at, names) = pose(kind)
    p = A['POSITION']
    L, n = parts(p, F)
    ok = np.ones(len(p), bool)
    skin = n[L] > 400
    for l in np.flatnonzero((n == 20) | (n == {'wolf': 160}.get(kind, 86))):
        e = L == l
        if p[e][:, 2].mean() < at['head'][2] or abs(p[e][:, 0].mean()) < .02 or c[e].mean() > .6 and n[l] != 20: continue
        if n[l] == 20: ok[e] = False; continue          # the light in the eye is out
        o = p[e].mean(0); r = np.ptp(p[e], axis=0).max() / 2
        d = np.linalg.norm(p - o, axis=1)
        near = skin & (d < r * 3.2) & (d > r * 1.5)
        lid = np.median(c[near], axis=0) * .92
        y = (p[e][:, 1] - o[1]) / r
        rim = skin & (d < r * 1.9); c[rim] += (lid - c[rim]) * (.85 * np.clip((1.9 - d[rim] / r) / .5, 0, 1))[:, None]
        c[e] = np.where(((y < -.12) & (y > -.55))[:, None], lid * .35, lid * (1 + .10 * np.clip(y, -1, 1))[:, None])      # the lid down, its lashes along it
    tuft = n[L] <= 30 if kind == 'boar' else n[L] <= 16
    R = np.random.RandomState(4)
    gone = R.rand(len(n)) > keep
    ok &= ~(tuft & gone[L])
    if keep < 1:
        wide = 1 / keep ** .6
        for l in np.unique(L[tuft & ok]):
            e = np.flatnonzero(L == l)
            o = q[e].mean(0)
            a = np.linalg.svd(q[e] - o)[2][0]           # along it nothing changes
            v = q[e] - o; t = np.outer(v @ a, a)
            q[e] = o + t + (v - t) * wide
    new = np.cumsum(ok) - 1
    F = new[F[ok[F].all(1)]]
    return q[ok], m[ok], c[ok], F, P


def hung(kind, keep=1.):
    from kit import Skin
    import sys
    K = sys.modules['ch1kit']
    q, m, c, F, P = dressed(kind, keep)
    s = Skin(np.stack([q[:, 0], -q[:, 2], q[:, 1]], 1), F)
    s.n = np.stack([m[:, 0], -m[:, 2], m[:, 1]], 1)
    s.c = np.clip(c, 0, 1); s.w = np.zeros(len(q))
    out = [s]
    x = abs(P['hL_ft'][0]); r = .030 if kind == 'deer' else .034
    z = -.014                                            # the stick's middle, a little under where the hook bears it
    out.append(K.log((-x - .11, .0, z), (x + .11, .0, z), .0155, .0150, c=K.hx('#b58d5c'), seed=5, sides=12, seg=8, bark=.03))
    for side in (-1, 1):
        for k in range(4):                               # each hock lashed to it, round the stick and the leg crosswise
            t = (k - 1.5) * .017
            A = np.linspace(0, 2 * np.pi, 15)
            w = .010 if k % 2 else -.010
            out.append(K.cord([(side * x + t * .8 + w * np.sin(a), (r + .012) * np.cos(a) + .004, z + t * .55 + (r + .010) * np.sin(a)) for a in A], .0062, '#b89a68'))
    return out


def pose(kind):
    """corners, their normals, colours (sRGB) and faces in the game's axes, and where the hocks are"""
    h = HANG[kind]
    A, F, names, at, parent = load(kind)
    S = rx(h['spine'])
    T = {}                                      # each bone's turn from how it stands
    for n in names: T[n] = S
    toe = 'hL_to' if 'hL_to' in at else None
    for s, x in (('L', 1), ('R', -1)):
        x = np.sign(at['h%s_lo' % s][0])
        w = lambda v: np.array([v[0] * x, v[1], v[2]])
        def bone(n, a, b, way): T[n] = onto(S @ (b - a), w(way)) @ S
        up_, lo, ft = 'h%s_up' % s, 'h%s_lo' % s, 'h%s_ft' % s
        bone(up_, at[up_], at[lo], -np.array(h['thigh']) * [-1, 1, 1])
        bone(lo, at[lo], at[ft], -np.array(h['shank']) * [-1, 1, 1])
        end = at['h%s_to' % s] if toe else at[ft] * [1, 0, 1] + [0, 0, .03]
        bone(ft, at[ft], end, h['cannon'])
        if toe: T['h%s_to' % s] = T[ft]
        up_, lo, ft = 'f%s_up' % s, 'f%s_lo' % s, 'f%s_ft' % s
        bone(up_, at[up_], at[lo], h['up'])
        bone(lo, at[lo], at[ft], h['lo'])
        bone(ft, at[ft], at['f%s_to' % s] if toe else at[ft] * [1, 0, 1], h['ft'])
        if toe: T['f%s_to' % s] = T[ft]
    T['neck'] = rx(h['spine'] - h['neck'] + 0.)
    T['head'] = rx(h['spine'] - h['head'])
    for n in ('ear.L', 'ear.R', 'eye.L', 'eye.R', 'jaw'):
        if n in T: T[n] = T['head']
    for n, to in zip(('tail', 'tail2'), h['tail']):          # it falls over and down by its own weight: (down, out from the back)
        if n == 'tail' and 'tail2' in at: d = at['tail2'] - at['tail']
        else:
            w = A['WEIGHTS_0'] * (A['JOINTS_0'] == names.index(n))
            d = np.average(A['POSITION'], axis=0, weights=w.sum(1)) - at[n]
        T[n] = rx(np.degrees(np.arctan2(to[1], to[0]) - np.arctan2(d[2], d[1])))
    P = {}
    def place(n):
        if n in P: return P[n]
        q = parent[n]
        P[n] = at[n] if q not in at else place(q) + T[q] @ (at[n] - at[q])
        return P[n]
    for n in names: place(n)
    # the hocks over where they are to hang; whatever the legs' own way out leaves over is taken by the legs
    mid = (P['hL_ft'] + P['hR_ft']) / 2
    p, nn, W, I = A['POSITION'].astype(float), A['NORMAL'].astype(float), A['WEIGHTS_0'].astype(float), A['JOINTS_0'].astype(int)
    W /= W.sum(1, keepdims=True)
    R = np.array([T[n] for n in names]); a = np.array([at[n] for n in names]); b = np.array([P[n] for n in names])
    q, m = np.zeros_like(p), np.zeros_like(p)
    for k in range(4):
        j = I[:, k]
        q += W[:, k, None] * (np.einsum('nij,nj->ni', R[j], p - a[j]) + b[j])
        m += W[:, k, None] * np.einsum('nij,nj->ni', R[j], nn)
    m /= np.linalg.norm(m, axis=1)[:, None] + 1e-9
    if 'smooth' in h:                            # where the thigh is turned right round the skin folds: eased out
        u, inv = np.unique(p.round(5), axis=0, return_inverse=True); inv = inv.ravel()
        at_ = lambda ns: sum(np.where(np.isin(I[:, k], [names.index(n) for n in ns]), W[:, k], 0) for k in range(4))
        hip, leg = at_(['hips', 'body', 'tail']), at_(['hL_up', 'hR_up'])
        k = np.zeros(len(u)); np.maximum.at(k, inv, np.clip(hip * leg * 9, 0, 1))
        Q = np.zeros_like(u); Q[inv] = q
        G = inv[F]; E = np.unique(np.sort(np.concatenate([G[:, [0, 1]], G[:, [1, 2]], G[:, [2, 0]]]), 1), axis=0)
        deg = np.bincount(E.ravel(), minlength=len(u))[:, None] + 1e-9
        for _ in range(4):                       # and a little way past it
            g = np.zeros(len(u)); np.maximum.at(g, E[:, 0], k[E[:, 1]] * .8); np.maximum.at(g, E[:, 1], k[E[:, 0]] * .8); k = np.maximum(k, g)
        for _ in range(h['smooth']):
            S_ = np.zeros_like(Q); np.add.at(S_, E[:, 0], Q[E[:, 1]]); np.add.at(S_, E[:, 1], Q[E[:, 0]])
            Q += k[:, None] * .6 * (S_ / deg - Q)
        fn = np.cross(Q[G[:, 1]] - Q[G[:, 0]], Q[G[:, 2]] - Q[G[:, 0]]); M = np.zeros_like(Q)
        for i in range(3): np.add.at(M, G[:, i], fn)
        M /= np.linalg.norm(M, axis=1)[:, None] + 1e-12
        q = Q[inv]; m = m * (1 - k[inv])[:, None] + M[inv] * k[inv][:, None]; m /= np.linalg.norm(m, axis=1)[:, None] + 1e-9
    q = (q - mid) * h['size']
    c = A['COLOR_0'][:, :3].astype(float)
    c = np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 1e-9, 1) ** (1 / 2.4) - .055)
    return q, m, c, F, {n: (P[n] - mid) * h['size'] for n in names}, (A, at, names)


if __name__ == '__main__':
    for k in HANG:
        q, m, c, F, P, (A, at, names) = pose(k)
        print(k, len(F), 'nose', q[A['POSITION'][:, 2].argmax()].round(2), 'box', q.min(0).round(2), q.max(0).round(2), 'hocks', P['hL_ft'].round(2), P['hR_ft'].round(2), 'hips', P['hL_up'].round(2), 'neck', P['neck'].round(2), 'head', P['head'].round(2))
