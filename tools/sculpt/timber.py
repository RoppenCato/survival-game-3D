"""The wood of a big broad-leaved tree seen close: bole, limbs and roots grown together into one skin, so that no limb is a pipe stuck into another,
with the furrows of its bark running up the bole and out along the limbs.
  grown(stems, bark, seed) -> Skin     stems: [(points, radii)], the bole first; tree(kind, ..) puts the kind's own foot under it, stump(kind, ..) is that foot alone, cut
The thin ends in the leaves stay plain tubes (out.tube), begun inside the skin where it stops."""
from out import *
from lines import slivers
# One foot for every tree of a kind, so that the one stump the kind has (stump, below) is the foot that stood there. r: the bole's radius above it; n roots that end at `reach`
# metres (never beyond bark * 1.15 * 4.5 of gather.gd: as a tree is felled its shader leaves with the stump what lies nearer); tall: how high the foot goes up the bole;
# wide: how much of the web there is between the roots; N: how many ridges the bark has round it
KIND = {'oak': dict(r=.412, seed=38, n=6, reach=1.38, tall=1.0, wide=1.0, N=17, cols=('#3a2f27', '#84745d', '#6f6c5a', '#ab9b83'), bark=31, step=.155, deep=.044),
        'elm': dict(r=.449, seed=319, n=6, reach=1.38, tall=1.05, wide=1.0, N=22, cols=('#3d342e', '#8a7b6a', '#75755f', '#a89b88'), bark=311, step=.125, deep=.034),
        'pine': dict(r=.262, seed=20, n=6, reach=1.12, tall=.75, wide=1.15, N=14, cols=('#3b2d26', '#7d6553', '#6e6052', '#a28d78'), bark=11, step=.11, deep=.026, moss=.55, row=.11),
        'birch': dict(r=.170, seed=51, n=5, reach=.80, tall=.55, wide=1.0, N=8, cols=('#2c2521', '#6d5d50', '#5c5148', '#93816f'), bark=51, step=.105, deep=.022, vox=.03, k=.07, moss=.5, thin=.012, row=.15)}
WEB = np.array([(-.95, 1.55), (-.60, 1.38), (-.35, 1.18), (-.18, .98), (-.04, .78), (.08, .58), (.20, .40), (.33, .25), (.47, .135), (.62, .06), (.78, .02), (.95, 0)]); WEB = np.array([spline(WEB, u) for u in np.linspace(0, 1, 27)])     # height, and how much wider than the bole
def feet(R, r, n, H0, reach, tall=1.0):
    """a bole's roots: ridges down the foot of it that lie down along the ground, grow thin on the way and are under it before they are `reach` from the middle, each with a side root"""
    L = []; a0 = R.uniform(0, 6.28); m = reach / 1.38
    for i in range(n):
        a = a0 + i / n * 6.283 + R.uniform(-.24, .24); e = reach * R.uniform(.82, 1); bend = R.uniform(-.34, .34); w = R.uniform(.85, 1.15); s = 1 if R.rand() < .5 else -1; h = R.uniform(.85, 1.2)
        def on(d, z, turn=0.0): t = a + bend * max(0, d - r) / reach + .10 * math.sin(d * 9 / m + i) * ss(r, r * 1.8, d) + turn * s; return V(math.cos(t) * d, math.sin(t) * d, z)
        L.append(([on(r * .52, .95 * H0 * h), on(r * .82, .50 * H0 * h), on(max(r * 1.30, e * .40), .20 * H0), on(e * .66, .040), on(e * .81, -.008), on(e * .92, -.050), on(e, -.30)], [r * .20, r * .33 * w, r * .33 * w, r * .225 * w, r * .125, r * .070, r * .04]))
        L.append(([on(e * .52, .060), on(e * .70, .008, .22), on(e * .85, -.040, .36), on(e * .96, -.28, .42)], [r * .17 * w, r * .125, r * .070, r * .04]))
    return L
def foot(kind, at=(0, 0), k=1.0, reach=None):
    """the foot of a tree of this kind: the points and radii its bole begins with, and its roots. Between the roots the bole widens into the ground as a web, so that the ground line runs out between them
    and no root stands as a leg with a hollow behind it, on the flat or down a slope. at: where its middle is; k: how large (a birch of two stems has two); reach: how far its roots go, if not as the kind's"""
    K = KIND[kind]; o = V(at[0], at[1], 0); r = K['r'] * k
    return [o + V(0, 0, z * K['tall'] * k) for z, w in WEB], [r * (1.04 + w * K['wide']) for z, w in WEB], [([o + q for q in P], q_) for P, q_ in feet(np.random.RandomState(K['seed'] + (at[0] > 0)), r * 1.12, K['n'], K['tall'] * k, reach or K['reach'])]
def tree(kind, axis, radii, more=(), at=(0, 0), k=1.0, reach=None, **kw):
    """the skin of a whole tree of a kind: its foot, then its own bole (axis, radii: from about 1.3 m up) and limbs (more)"""
    P, q, R = foot(kind, at, k, reach); a = axis[0] - V(at[0], at[1], 0); P = [p + V(a[0], a[1], 0) * max(0, (p[2] - .5 * k) / (a[2] - .5 * k)) ** 1.6 for p in P]        # it begins to lean above the cut
    K = {**{a: b for a, b in KIND[kind].items() if a in ('step', 'deep', 'vox', 'k', 'moss', 'thin', 'row')}, **kw}
    return grown([(P + list(axis), q + list(radii))] + R + list(more), KIND[kind]['cols'], KIND[kind]['bark'], N0=KIND[kind]['N'], foot=KIND[kind]['tall'] * k, **K)
def along(p, Q, q):
    """how far each point is from a stem's skin (Q its middle line, q its radius there)"""
    best = np.full(len(p), 1e9)
    for a, b, ra, rb in zip(Q[:-1], Q[1:], q[:-1], q[1:]): d = b - a; L = d @ d + 1e-12; t = np.clip((p - a) @ d / L, 0, 1); best = np.minimum(best, np.linalg.norm(p - a - t[:, None] * d, axis=1) - lerp(ra, rb, t))
    return best
PH = np.array([0, .17, .5, .83])       # where the four corners of a ridge stand between two clefts
def grown(stems, cols, seed, step=.155, deep=.044, vox=.05, top=5.8, k=.16, moss=.8, low=-.42, thin=.05, row=.10, rough=None, over=None, N0=None, foot=None):
    """one skin over all the stems up to `top`: each stem a net of its own whose columns run along the clefts and the ridges of its bark, drawn onto one common body with rounded joints, and cut away where the next stem takes over; rough(z): how much of the bark's relief there is at a height; over(p, c): a last word on the colour; N0: so many ridges round the bole; foot: so high its foot is, where its rows lie closer and its radii are those of the skin itself, however steep it widens"""
    dark, a_, b_, pale = (hx(c) for c in cols); pts = np.concatenate([np.array(P, float) for P, r in stems]); m_ = max(np.max(r) for P, r in stems) + .3; lo, hi = pts.min(0) - m_, pts.max(0) + m_; lo[2] = low - .3; hi[2] = min(hi[2], top + .4); f = Field(lo, hi, vox); S_ = []
    for j, (P, r) in enumerate(stems):
        P = np.array(P, float); T = np.linspace(0, 1, 240 if foot and not j else 90); Q = np.array([spline(P, t) for t in T]); q = np.interp(T, np.linspace(0, 1, len(r)), r); ok = np.nonzero((Q[:, 2] < top) & ((q >= thin) | (Q[:, 2] < .3)))[0]
        if len(ok) < 6: continue
        Q, q = Q[:ok[-1] + 1], q[:ok[-1] + 1]; x = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))]); n = max(5, int(round(x[-1] / (row * (1 if Q[:, 2].mean() < 2.2 else 1.6))))); X = np.linspace(0, x[-1], n + 1)
        if foot and not j: xf = float(np.interp(foot, Q[:, 2], x)); a_n, b_n = max(8, int(round(xf / (row * .8)))), max(4, int(round((x[-1] - xf) / (row * 1.6)))); X = np.concatenate([np.linspace(0, xf, a_n + 1), np.linspace(xf, x[-1], b_n + 1)[1:]]); n = a_n + b_n
        Q = np.stack([np.interp(X, x, Q[:, i]) for i in range(3)], 1); q = np.interp(X, x, q)
        if foot and not j: dq = np.gradient(q, X); f.chain(Q + (np.gradient(Q, axis=0) / np.gradient(X)[:, None]) * (q * dq)[:, None], q * np.sqrt(1 + dq ** 2), 0)       # the balls that lie against a skin of these radii
        else: f.chain(Q[::2] if n > 10 else Q, q[::2] if n > 10 else q, k if j else 0)
        S_.append((Q, q, X, j))
    out = []; 
    for w, (Q, q, X, j) in enumerate(S_):
        N = N0 if N0 and not j else max(4, int(round(6.2832 * np.median(q) / step))); na = N * 4; base = (np.arange(N)[:, None] + PH).ravel() / N * 6.2832; col = np.repeat(np.arange(N), 4); ph = np.tile([0, 1, 2, 3], N); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); u = np.cross(D[0], V(.13, .98, .17)); u /= np.linalg.norm(u); p, c, seam = [], [], []; sd = seed + j * 5.3
        for i in range(len(Q)):
            u = u - D[i] * (u @ D[i]); u /= np.linalg.norm(u); v = np.cross(D[i], u); g = max(.08, q[i]); A = base + (noise(np.cos(base) * g * 3.2 + sd, np.sin(base) * g * 3.2, X[i] * 1.15) - .5) * 9.0 / N; d = u * np.cos(A)[:, None] + v * np.sin(A)[:, None]
            R = np.full(na, q[i] * .55); on = np.ones(na, bool); st = vox * .5
            for _ in range(int((q[i] * 1.6 + .25) / st)):       # outward to the common skin
                z = f.at(Q[i] + d * R[:, None]); on &= z < 0; R = np.where(on, R + np.maximum(st * .5, np.minimum(-z, st * 2)), R)
                if not on.any(): break
            far = ss(.60, .30, noise(col * 3.7 + sd, 0 * col, X[i] * 1.35)); cl = np.where(ph == 0, lerp(.15, 1, far), 0); hb = np.sin(col * 127.1 + sd) * 43758.5453; hb = hb - np.floor(hb); y = (X[i] / .62 + hb * 5 + .5 * noise(col * 1.3, 0 * col + sd, X[i])) % 1; br = np.where(ph > 0, ss(.10, .03, np.minimum(y, 1 - y)), 0); k_ = deep * ss(.02, .30, q[i]); la = noise(np.cos(A) * g * 20, np.sin(A) * g * 20 + sd, X[i] * 7); p0 = Q[i] + d * R[:, None]; Bs = np.stack([along(p0, S_[o][0], S_[o][1]) for o in range(len(S_))]); own = Bs[w].copy(); Bs[w] = 9; sm = ss(.0, .10, Bs.min(0) - own); seam.append(sm); ro = 1.0 if rough is None else rough(p0[:, 2]); k_ = k_ * sm * ro; R = R + k_ * (np.array([-.55, .18, .42, .18])[ph] * np.where(ph == 0, cl * 1.5 - .3, 1) - .55 * br + .35 * (la - .5)); p.append(Q[i] + d * R[:, None])
            cc = lerp(np.broadcast_to(a_, (na, 3)), b_, ss(.34, .66, .6 * noise(np.cos(A) * 1.4 + 4, np.sin(A) * 1.4 + sd, X[i] * .9) + .4 * hb)[:, None]); cc = lerp(cc, pale, (np.array([0, .25, .85, .25])[ph] * ss(.35, .75, la) * .8)[:, None]) * (.84 + .30 * noise(np.cos(A) * g * 9, np.sin(A) * g * 9 + sd, X[i] * 3.1))[:, None]; cc = lerp(cc, dark, np.clip((cl * .92 + br * .55) * ro, 0, 1)[:, None]); c.append(lerp(lerp(a_, dark, .16) * (.80 + .36 * noise(p0[:, 0] * 6 + seed, p0[:, 1] * 6, p0[:, 2] * 5))[:, None], cc, sm[:, None]))
        P, C = np.array(p), np.array(c); m = len(Q); i, a = np.meshgrid(np.arange(m - 1), np.arange(na), indexing='ij'); e, h = (i * na + a).ravel(), (i * na + (a + 1) % na).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([e, h, h + na], 1), np.stack([e, h + na, e + na], 1)])); s.normals(); s.c = C.reshape(-1, 3); e_ = np.eye(3) * vox * .7; G = np.stack([f.at(s.p + e_[o]) - f.at(s.p - e_[o]) for o in range(3)], 1); G /= np.linalg.norm(G, axis=1, keepdims=True) + 1e-9; s.n = lerp(G, s.n, np.array(seam).ravel()[:, None]); s.n /= np.linalg.norm(s.n, axis=1, keepdims=True) + 1e-9; B = np.stack([along(s.p, S_[o][0], S_[o][1]) for o in range(len(S_))]); mine = B[w] <= B.min(0) + .004; own = B[w].copy(); B[w] = 9; s.p = s.p - G * (np.clip(own - B.min(0) - .004, 0, .05) * .45)[:, None]        # beyond the seam a skin goes in under its neighbour: no edge of it stands off
        keep = mine[s.f].any(1) & (s.p[s.f][:, :, 2].max(1) > low - .02); s.f = s.f[keep]; t = np.unique(s.f)
        if not len(t): continue
        re = np.zeros(len(s.p), int); re[t] = np.arange(len(t)); o = Skin(s.p[t], re[s.f]); o.c, o.n = s.c[t], s.n[t]; o.w = np.zeros(len(t)); out.append(o)
    s = join(out); p, n = s.p, s.n; z = p[:, 2]; mo = ss(1.9, .05, z) * ss(-.5, .8, np.sin(np.arctan2(p[:, 1], p[:, 0]) + 1)) * (.15 + 1.2 * noise(p[:, 0] * 4 + seed, p[:, 1] * 4, z * 2.6)) + ss(.45, .95, n[:, 2]) * ss(.42, .62, noise(p[:, 0] * 3, p[:, 1] * 3 + seed, z * 3)) * .8; c = lerp(s.c, hx('#6d7a35') * (.72 + .5 * noise(p[:, 0] * 9, p[:, 1] * 9, z * 9))[:, None], np.clip(mo * moss, 0, .8)[:, None]); s.c = np.clip(c * (.78 + .22 * ss(-.05, .8, z))[:, None], 0, 1); s.c = s.c if over is None else np.clip(over(p, s.c), 0, 1); print('TIMBER', len(s.p), 'corners', len(s.f), 'faces'); return s
WOOD = {'oak': '#c79f6c', 'elm': '#c29a6e', 'pine': '#e0b880', 'birch': '#e2cca4'}; HEART = {'oak': '#b18352', 'elm': '#a97b56', 'pine': '#d39c62', 'birch': '#d6b88c'}
WOOD['oldPine'], HEART['oldPine'] = '#dfb176', '#c98b52'
def rounds(kind, edge, top, seed, skirt=0.0, n=15):
    """a cut face: edge: how far out it goes at each of so many angles; top(x, y): its height. The years follow the edge inward and grow round, the heart is darker, cracks run out of it.
    skirt: the bark round it, turned down so deep over the side"""
    R = np.random.RandomState(seed + 91); m = len(edge); a = np.arange(m) / m * 6.2832; mean = edge.mean(); T = [1, .965, .955] * (skirt > 0) + list(np.linspace(.90 if skirt else 1, .07, n)) + [0]; p, c = [], []; wood, heart, dark = hx(WOOD[kind]), hx(HEART[kind]), hx('#3a2e27'); crack = R.choice(m, 4, False); far = R.uniform(.35, .72, 4)
    if skirt: x, y = np.cos(a) * (edge - .4 * skirt), np.sin(a) * (edge - .4 * skirt); p.append(np.stack([x, y, top(x, y) - skirt], 1)); c.append(np.tile(dark * 1.2, (m, 1)))
    for i, t in enumerate(T):
        e = lerp(edge, mean, (1 - t) ** 1.5) * t; x, y = np.cos(a) * e, np.sin(a) * e; b = skirt and i < 2; p.append(np.stack([x, y, top(x, y) + (.003 if b else 0)], 1))
        g = lerp(wood, heart, ss(.78, .55, t + .10 * (noise(np.cos(a) * 2 + seed, np.sin(a) * 2) - .5))[:, None]) * (.88 if i % 2 else 1.10) * (.90 + .24 * noise(x * 30 + seed, y * 9))[:, None]; g[crack] = np.where((t < far)[:, None], lerp(heart, dark, .7), g[crack]); c.append(np.tile(dark * 1.35, (m, 1)) if b else g)
    p = np.concatenate(p); i, j = np.meshgrid(np.arange(len(p) // m - 1), np.arange(m), indexing='ij'); x, y = (i * m + j).ravel(), (i * m + (j + 1) % m).ravel(); f = Skin(p, np.concatenate([np.stack([x, y, y + m], 1), np.stack([x, y + m, x + m], 1)])); f.normals()
    if f.n[:, 2].mean() < 0: f.f = f.f[:, ::-1]; f.normals()
    f.c, f.w = np.clip(np.concatenate(c), 0, 1), np.zeros(len(p)); return f
def butt(kind):
    """the wood a felled trunk shows from below. It lies deep under the ground within the bole, where nobody sees it while the tree stands (a bark that thins out before the eye would show it higher up);
    as the tree is felled the shader draws all that is low up to the cut, 0.46 m, and this with it. Its radius is gather.gd's: bark * 1.15"""
    f = rounds(kind, np.full(30, 1.15 * {'birch': .17, 'oldPine': .62}.get(kind, .27)), lambda x, y: -.36 + 0 * x if kind != 'oldPine' else -.19 + 0 * x, 7, 0, 9); f.f = f.f[:, ::-1]; f.normals(); return f
def stump(kind, k, cut=.45, over=None, rough=None, sink=.05, skin=None, r=None, seed=None, m=84, few=1000):
    """what is left of a tree of this kind: its own foot with its own bark and roots, cut off where the shader parts the trunk (gather.gd), the pale wood with its rings, stepped by the axe from two sides,
    and the strip that broke last standing up in splinters. k: how much larger the game lays a stump out than its tree, sink: how much higher; both are taken off here, so that it fits what stood there.
    skin, r, seed: for a tree that is not grown here (the old pine), its own skin to a metre up, its radius at the cut and its seed; m: corners round the cut; few: faces of the far one"""
    K = KIND.get(kind); r = r or K['r']; sd = seed or K['seed']; R = np.random.RandomState(sd + 90); s = skin or tree(kind, [V(0, 0, 1.3), V(0, 0, 2.0)], [r, r], top=1.6, over=over, rough=rough)
    if kind == 'birch': cut -= .02
    hinge = lambda x, y: x - .16 * r - .05 * r * np.sin(y / r * 4)                                  # which side of the strip that broke last
    def top(x, y):
        h = hinge(x, y); st = np.floor(noise(x / r * 5 + sd, y / r * 3.2) * 5) / 4 - .5; return cut + np.where(h > 0, -.012 - .19 * h, .05 * h) + .026 * st * ss(0, .03, np.abs(h)) + .006 * (noise(x * 40, y * 13 + sd) - .5)
    # the skin under the cut: a face across it is cut along it
    d = s.p[:, 2] - top(s.p[:, 0], s.p[:, 1]); P, C, N = [s.p], [s.c], [s.n]; F_ = [s.f[(d[s.f] <= 0).all(1)]]; n = len(s.p); E = []
    for t in s.f[(d[s.f] <= 0).any(1) & (d[s.f] > 0).any(1)]:
        o = []
        for i in range(3):
            a, b = t[i], t[(i + 1) % 3]
            if d[a] <= 0: o.append(a)
            if (d[a] <= 0) != (d[b] <= 0): u = d[a] / (d[a] - d[b]); P.append(lerp(s.p[a], s.p[b], u)[None]); C.append(lerp(s.c[a], s.c[b], u)[None]); N.append(lerp(s.n[a], s.n[b], u)[None]); o.append(n); E.append(P[-1][0]); n += 1
        F_.append(np.array([(o[0], o[i], o[i + 1]) for i in range(1, len(o) - 1)]))
    q = Skin(np.concatenate(P), np.concatenate(F_)); q.c, q.n = np.concatenate(C), np.concatenate(N); u = np.unique(q.f); re = np.zeros(len(q.p), int); re[u] = np.arange(len(u)); o = Skin(q.p[u], re[q.f]); o.c, o.n = q.c[u], q.n[u]; o.w = np.zeros(len(u))
    o.c = np.clip(o.c * V(1.17, 1.15, 1.02), 0, 1)        # a tree's bark takes a little more light in the game than a thing's (thing.gdshaderinc, LEAF)
    E = np.array(E); A = np.arctan2(E[:, 1], E[:, 0]); D = np.hypot(E[:, 0], E[:, 1]); a = np.arange(m) / m * 6.2832; w = np.abs(np.angle(np.exp(1j * (a[:, None] - A[None])))); f = rounds(kind, np.array([D[w[i] < 6.3 / m].max() if (w[i] < 6.3 / m).any() else D[w[i].argmin()] for i in range(m)]), top, sd, .045)
    f.c = np.clip(f.c * lerp(.80, 1.0, ss(0, .05, np.abs(hinge(f.p[:, 0], f.p[:, 1]))))[:, None], 0, 1); wood, heart = hx(WOOD[kind]), hx(HEART[kind]); L = [o, f]; plain = join(L); L.append(slivers(o, 620 if kind != 'birch' else 340, lambda p, N: np.stack([p[:, 0], p[:, 1], -2.2 * np.hypot(p[:, 0], p[:, 1])], 1), (.05, .20), (.006, .018), (.42, .62), sd, light=.30)); fit = lambda s: setattr(s, 'p', (s.p - V(0, 0, sink)) / k) or s
    for v in range(4):                     # what tore: rows of standing fibre along the strip, ragged as a broken stick, low toward its ends
        n = int(26 + 90 * r); y = np.linspace(-.90, .90, n) * r + R.uniform(-.3, .3, n) * r / n; x = .16 * r + .05 * r * np.sin(y / r * 4) + (v - 1.5) * .020 * (.4 + r) + R.normal(size=n) * .003; u = noise(y / r * 5 + v * 7.3, y * 0 + sd); h = (.006 + .115 * ss(.35, .95, u) ** 1.5 * R.uniform(.25, 1, n) * np.where(np.arange(n) % 2, 1, .45)) * (.55 + r) * ss(1.0, .55, np.abs(y) / r) * (1 if v in (1, 2) else .6); z = top(x, y)
        P = np.concatenate([np.stack([x, y, z - .02], 1), np.stack([x + R.normal(size=n) * .006, y, z + h], 1)]); i = np.arange(n - 1); f = np.concatenate([np.stack([i, i + 1, i + 1 + n], 1), np.stack([i, i + 1 + n, i + n], 1)]); C = np.concatenate([np.tile(lerp(wood, heart, .7) * .8, (n, 1)), wood * R.uniform(.92, 1.18, (n, 1))])
        for q in (f, f[:, ::-1]): l = Skin(P, q); l.normals(); l.n = l.n * .6 + V(0, 0, .55); l.c = C.copy(); L.append(l)
    s = fit(join(L)); s.w[:] = 0; s.c = np.clip(s.c, 0, 1); print('STUMP', kind, len(s.p), 'corners', len(s.f), 'faces')
    from ch1kit import far_of
    return s, far_of(fit(plain), few)
