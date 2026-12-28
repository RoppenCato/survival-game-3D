"""The wood of a big broad-leaved tree seen close: bole, limbs and roots grown together into one skin, so that no limb is a pipe stuck into another,
with the furrows of its bark running up the bole and out along the limbs.
  grown(stems, bark, seed) -> Skin     stems: [(points, radii)], the bole first; roots(..) gives the feet of it as stems of their own
The thin ends in the leaves stay plain tubes (out.tube), begun inside the skin where it stops."""
from out import *
def feet(R, r, n, H0=1.0, out_=3.1, deep=.42, reach=None):
    """a bole's roots: low ridges down the foot of it that run out over the ground and into it, every other one forked; they end well under the ground, for a tree on a slope.
    With reach (metres): they lie down along the ground, grow thin on the way and are under it before they are that far from the middle, each with a side root. An oak's
    may not go beyond 1.40: as it is felled the shader keeps with the stump what lies within that (gather.gd "foot")"""
    L = []; a0 = R.uniform(0, 6.28)
    for i in range(n if reach else 0):
        a = a0 + i / n * 6.283 + R.uniform(-.24, .24); e = reach * R.uniform(.82, 1); bend = R.uniform(-.34, .34); w = R.uniform(.85, 1.15); s = 1 if R.rand() < .5 else -1; h = R.uniform(.85, 1.2)
        def on(d, z, turn=0.0): t = a + bend * max(0, d - r) / reach + .10 * math.sin(d * 9 + i) * ss(r, r * 1.8, d) + turn * s; return V(math.cos(t) * d, math.sin(t) * d, z)
        L.append(([on(r * .50, .92 * H0 * h), on(r * .74, .44 * H0 * h), on(r * 1.05, .15 * H0), on(e * .62, .030), on(e * .79, -.008), on(e * .91, -.050), on(e, -.30)], [r * .20, r * .34 * w, r * .34 * w, r * .215 * w, r * .118, r * .070, r * .04]))
        L.append(([on(e * .50, .055), on(e * .68, .005, .22), on(e * .84, -.040, .36), on(e * .96, -.28, .42)], [r * .17 * w, r * .125, r * .070, r * .04]))
    if reach: return L
    for i in range(n):
        a = a0 + i / n * 6.283 + R.uniform(-.28, .28); q = R.uniform(.80, 1.22); bend = R.uniform(-.5, .5); w = R.uniform(.85, 1.15)
        def at(u, z, turn=0.0): t = a + bend * max(0, u - 1) * .22 + turn; return V(math.cos(t) * r * u, math.sin(t) * r * u, z)
        L.append(([at(.50, .92 * H0 * q), at(.74, .46 * H0 * q), at(1.10, .17 * H0), at(1.62 * q, .045), at(2.3 * q, -.07), at(out_ * q, -deep)], [r * .20, r * .34 * w, r * .36 * w, r * .27 * w, r * .19, r * .07]))
        if i % 2: L.append(([at(1.30 * q, .10), at(1.95 * q, .01, .30), at(2.7 * q, -deep * .8, .46)], [r * .20 * w, r * .16, r * .05]))
    return L
def along(p, Q, q):
    """how far each point is from a stem's skin (Q its middle line, q its radius there)"""
    best = np.full(len(p), 1e9)
    for a, b, ra, rb in zip(Q[:-1], Q[1:], q[:-1], q[1:]): d = b - a; L = d @ d + 1e-12; t = np.clip((p - a) @ d / L, 0, 1); best = np.minimum(best, np.linalg.norm(p - a - t[:, None] * d, axis=1) - lerp(ra, rb, t))
    return best
PH = np.array([0, .17, .5, .83])       # where the four corners of a ridge stand between two clefts
def grown(stems, cols, seed, step=.155, deep=.044, vox=.05, top=5.8, k=.16, moss=.8, low=-.42, thin=.05, row=.10, rough=None, over=None):
    """one skin over all the stems up to `top`: each stem a net of its own whose columns run along the clefts and the ridges of its bark, drawn onto one common body with rounded joints, and cut away where the next stem takes over; rough(z): how much of the bark's relief there is at a height; over(p, c): a last word on the colour"""
    dark, a_, b_, pale = (hx(c) for c in cols); pts = np.concatenate([np.array(P, float) for P, r in stems]); m_ = max(np.max(r) for P, r in stems) + .3; lo, hi = pts.min(0) - m_, pts.max(0) + m_; lo[2] = low - .3; hi[2] = min(hi[2], top + .4); f = Field(lo, hi, vox); S_ = []
    for j, (P, r) in enumerate(stems):
        P = np.array(P, float); T = np.linspace(0, 1, 90); Q = np.array([spline(P, t) for t in T]); q = np.interp(T, np.linspace(0, 1, len(r)), r); ok = np.nonzero((Q[:, 2] < top) & ((q >= thin) | (Q[:, 2] < .3)))[0]
        if len(ok) < 6: continue
        Q, q = Q[:ok[-1] + 1], q[:ok[-1] + 1]; x = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))]); n = max(5, int(round(x[-1] / (row * (1 if Q[:, 2].mean() < 2.2 else 1.6))))); X = np.linspace(0, x[-1], n + 1); Q = np.stack([np.interp(X, x, Q[:, i]) for i in range(3)], 1); q = np.interp(X, x, q); f.chain(Q[::2] if n > 10 else Q, q[::2] if n > 10 else q, k if j else 0); S_.append((Q, q, X, j))
    out = []; 
    for w, (Q, q, X, j) in enumerate(S_):
        N = max(4, int(round(6.2832 * np.median(q) / step))); na = N * 4; base = (np.arange(N)[:, None] + PH).ravel() / N * 6.2832; col = np.repeat(np.arange(N), 4); ph = np.tile([0, 1, 2, 3], N); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); u = np.cross(D[0], V(.13, .98, .17)); u /= np.linalg.norm(u); p, c, seam = [], [], []; sd = seed + j * 5.3
        for i in range(len(Q)):
            u = u - D[i] * (u @ D[i]); u /= np.linalg.norm(u); v = np.cross(D[i], u); g = max(.08, q[i]); A = base + (noise(np.cos(base) * g * 3.2 + sd, np.sin(base) * g * 3.2, X[i] * 1.15) - .5) * 9.0 / N; d = u * np.cos(A)[:, None] + v * np.sin(A)[:, None]
            R = np.full(na, q[i] * .55); on = np.ones(na, bool); st = vox * .5
            for _ in range(int((q[i] * 1.6 + .25) / st)):       # outward to the common skin
                z = f.at(Q[i] + d * R[:, None]); on &= z < 0; R = np.where(on, R + np.maximum(st * .5, np.minimum(-z, st * 2)), R)
                if not on.any(): break
            far = ss(.60, .30, noise(col * 3.7 + sd, 0 * col, X[i] * 1.35)); cl = np.where(ph == 0, lerp(.15, 1, far), 0); hb = np.sin(col * 127.1 + sd) * 43758.5453; hb = hb - np.floor(hb); y = (X[i] / .62 + hb * 5 + .5 * noise(col * 1.3, 0 * col + sd, X[i])) % 1; br = np.where(ph > 0, ss(.10, .03, np.minimum(y, 1 - y)), 0); k_ = deep * ss(.02, .30, q[i]); la = noise(np.cos(A) * g * 20, np.sin(A) * g * 20 + sd, X[i] * 7); p0 = Q[i] + d * R[:, None]; Bs = np.stack([along(p0, S_[o][0], S_[o][1]) for o in range(len(S_))]); own = Bs[w].copy(); Bs[w] = 9; sm = ss(.0, .10, Bs.min(0) - own); seam.append(sm); ro = 1.0 if rough is None else rough(p0[:, 2]); k_ = k_ * sm * ro; R = R + k_ * (np.array([-.55, .18, .42, .18])[ph] * np.where(ph == 0, cl * 1.5 - .3, 1) - .55 * br + .35 * (la - .5)); p.append(Q[i] + d * R[:, None])
            cc = lerp(np.broadcast_to(a_, (na, 3)), b_, ss(.34, .66, .6 * noise(np.cos(A) * 1.4 + 4, np.sin(A) * 1.4 + sd, X[i] * .9) + .4 * hb)[:, None]); cc = lerp(cc, pale, (np.array([0, .25, .85, .25])[ph] * ss(.35, .75, la) * .8)[:, None]) * (.84 + .30 * noise(np.cos(A) * g * 9, np.sin(A) * g * 9 + sd, X[i] * 3.1))[:, None]; cc = lerp(cc, dark, np.clip((cl * .92 + br * .55) * ro, 0, 1)[:, None]); c.append(lerp(lerp(a_, dark, .16) * (.80 + .36 * noise(p0[:, 0] * 6 + seed, p0[:, 1] * 6, p0[:, 2] * 5))[:, None], cc, sm[:, None]))
        P, C = np.array(p), np.array(c); m = len(Q); i, a = np.meshgrid(np.arange(m - 1), np.arange(na), indexing='ij'); e, h = (i * na + a).ravel(), (i * na + (a + 1) % na).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([e, h, h + na], 1), np.stack([e, h + na, e + na], 1)])); s.normals(); s.c = C.reshape(-1, 3); e_ = np.eye(3) * vox * .7; G = np.stack([f.at(s.p + e_[o]) - f.at(s.p - e_[o]) for o in range(3)], 1); G /= np.linalg.norm(G, axis=1, keepdims=True) + 1e-9; s.n = lerp(G, s.n, np.array(seam).ravel()[:, None]); s.n /= np.linalg.norm(s.n, axis=1, keepdims=True) + 1e-9; B = np.stack([along(s.p, S_[o][0], S_[o][1]) for o in range(len(S_))]); mine = B[w] <= B.min(0) + .004; keep = mine[s.f].any(1) & (s.p[s.f][:, :, 2].max(1) > low - .02); s.f = s.f[keep]; t = np.unique(s.f)
        if not len(t): continue
        re = np.zeros(len(s.p), int); re[t] = np.arange(len(t)); o = Skin(s.p[t], re[s.f]); o.c, o.n = s.c[t], s.n[t]; o.w = np.zeros(len(t)); out.append(o)
    s = join(out); p, n = s.p, s.n; z = p[:, 2]; mo = ss(1.9, .05, z) * ss(-.5, .8, np.sin(np.arctan2(p[:, 1], p[:, 0]) + 1)) * (.15 + 1.2 * noise(p[:, 0] * 4 + seed, p[:, 1] * 4, z * 2.6)) + ss(.45, .95, n[:, 2]) * ss(.42, .62, noise(p[:, 0] * 3, p[:, 1] * 3 + seed, z * 3)) * .8; c = lerp(s.c, hx('#6d7a35') * (.72 + .5 * noise(p[:, 0] * 9, p[:, 1] * 9, z * 9))[:, None], np.clip(mo * moss, 0, .8)[:, None]); s.c = np.clip(c * (.78 + .22 * ss(-.05, .8, z))[:, None], 0, 1); s.c = s.c if over is None else np.clip(over(p, s.c), 0, 1); print('TIMBER', len(s.p), 'corners', len(s.f), 'faces'); return s
