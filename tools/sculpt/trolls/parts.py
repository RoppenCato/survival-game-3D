"""What every troll has, each in its own way: hands, feet, eyes with lids, ears, a mouth that opens. All are laid down in a frame of their own (`At`), so a hand is made once and turned to its arm."""
from clay import *

class At:
    """forms given in a frame of their own: turned by R (its columns are the frame's axes), scaled by s, set at t"""
    def __init__(s, clay, R=None, t=(0, 0, 0), scale=1.0): s.c, s.R, s.t, s.s = clay, np.eye(3) if R is None else np.asarray(R, float), np.array(t, float), scale
    def p(s, q): return np.asarray(q, float) @ s.R.T * s.s + s.t
    def d(s, q): return np.asarray(q, float) @ s.R.T
    def inv(s, q): return (np.asarray(q, float) - s.t) @ s.R / s.s
    def ell(s, bone, c, r, k=0.0, R=None, mode='add'): s.c.ell(bone, s.p(c), np.array(r, float) * s.s, k * s.s, s.R if R is None else s.R @ R, mode); return s
    def limb(s, bone, a, b, ra, rb, k=0.0, flat=None, up=(0, 1, 0), mode='add'): s.c.limb(bone, s.p(a), s.p(b), ra * s.s, rb * s.s, k * s.s, flat, s.d(up), mode); return s
    def chain(s, bone, P, R, k=0.0, flat=None, up=(0, 1, 0), mode='add', seg=1): s.c.chain(bone, s.p(P), np.array(R, float) * s.s, k * s.s, flat, s.d(up), mode, seg); return s
    def put(s, bone, f, lo, hi, k=0.0, mode='add'):
        c = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]); w = s.p(c); R, t, sc = s.R, s.t, s.s
        def g(X, Y, Z): x, y, z = X - t[0], Y - t[1], Z - t[2]; return f(*((R[0, i] * x + R[1, i] * y + R[2, i] * z) / sc for i in range(3))) * sc
        s.c.put(bone, g, w.min(0), w.max(0), k * s.s, mode); return s
    def sub(s, R=None, t=(0, 0, 0), scale=1.0): return At(s.c, s.R @ (np.eye(3) if R is None else R), s.p(t), s.s * scale)

SIDES = (('L', 1), ('R', -1))
def mir(p, sd): return np.asarray(p, float) * V(sd, 1, 1)

# ------------------------------------------------------------------------------------------------- hands

def hand(clay, rig, sd, W, along, back, o, marks):
    """a hand at the wrist W: `along` the way its fingers point, `back` the way its back looks. o: palm (wide, long, thick), fingers [[lengths], radius, where across (-1 to 1), spread in degrees], thumb {l, r, out}, curl.
    Gives back the frame and the nails. Bones: hand, f<i><j>, th<j> with the side's letter."""
    s = 'L' if sd > 0 else 'R'; R = frame(along, back); H = At(clay, R, W); wide, long, thick = o['palm']; par = rig.names.index('hand' + s); nails = []; hb = 'hand' + s; tw = 1 if (R[:, 0] @ V(sd, 0, 0)) != 0 else 1
    # x of the frame: which way is his thumb? given by o['thumbx'] (+1 or -1)
    tx = o['thumbx']; bow = o.get('bow', .12)
    H.limb(hb, (0, -.02 * long, 0), (0, long * .35, 0), wide * .30, wide * .36, .05, thick / wide * 1.15, (0, 0, 1))
    H.ell(hb, (0, long * .55, -.02 * thick), (wide * .50, long * .52, thick * .50), .06)
    H.ell(hb, (tx * wide * .27, long * .32, -thick * .36), (wide * .24, long * .34, thick * .34), .05)      # the ball of the thumb
    H.ell(hb, (-tx * wide * .30, long * .38, -thick * .32), (wide * .17, long * .40, thick * .30), .05)
    curl = o.get('curl', 14)
    for i, (L, r, across, spread) in enumerate(o['fingers']):
        b = V(across * wide * .42, long * (.93 - .10 * across * across), thick * .10); D = rz(-spread) @ V(0, 1, 0); p = b; prev = hb; ang = curl * .5
        H.limb(hb, (across * wide * .22, long * .35, thick * .16), b, r * .62, r * .86, .03)      # the bone in the back of the hand
        for j, l in enumerate(L):
            n = 'f%d%d%s' % (i, j, s); ang += curl; q = p + rz(-spread) @ (rx(-ang + curl) @ V(0, l, 0)); rig.add(n, prev, H.p(p), r * .22); ra, rb = r * (1 - .10 * j), r * (1 - .10 * (j + 1))
            H.limb(n, p, q, ra * .90, rb * .82, .012 if j else .035); H.ell(n, p + V(0, 0, r * .16), V(1.12, .95, 1.10) * ra, .016)      # the knuckle
            H.ell(n, (p + q) / 2 + rz(-spread) @ (rx(-ang + curl) @ V(0, 0, -r * .24)), V(.86 * ra, l * .42, .74 * ra), .016)      # the pad under it
            dq = unit(q - p); up = rz(-spread) @ (rx(-ang + curl) @ V(0, 0, 1))
            for h in (-.35, 0, .35): marks.line([H.p(p + dq * h * r * .9 + np.cross(dq, up) * ra * x + up * ra * (1.12 - .55 * x * x)) for x in (-.72, 0, .72)], r * .13, r * .10, .5, .8)
            if j == len(L) - 1:
                H.ell(n, q - dq * rb * .1 - up * rb * .15, V(.92, 1.0, .82) * rb, .014); nails.append((n, H.p(q - dq * rb * .55 + up * rb * .50), H.d(unit(dq + up * .10)), H.d(up), r * o.get('nail', 1.7), rb * 1.42))
            p, prev = q, n
    T = o['thumb']; p = V(tx * wide * .40, long * .22, -thick * .10); D = unit(V(tx * T.get('out', .75), .62, -.42)); prev = hb
    for j, l in enumerate(T['l']):
        n = 'th%d%s' % (j, s); r = T['r'] * (1 - .08 * j); q = p + D * l; rig.add(n, prev, H.p(p), r * .25); H.limb(n, p, q, r * (.95 if j else 1.05), r * .84, .02 if j else .06); H.ell(n, p, V(1.08, 1.08, 1.08) * r, .02); up = unit(V(tx * -.15, .35, 1) - D * (V(tx * -.15, .35, 1) @ D))
        if j == len(T['l']) - 1: H.ell(n, q - D * r * .1, V(.95, 1, .85) * r * .86, .014); nails.append((n, H.p(q - D * r * .5 + up * r * .52), H.d(D), H.d(up), T['r'] * o.get('nail', 1.7), r * 1.35))
        p, prev, D = q, n, unit(D + V(-tx * .30, .22, -.10))
    return H, nails

def foot(clay, rig, sd, A, yaw, o, marks):
    """a foot under the ankle A, turned out by yaw degrees: o: long, wide, high (of the instep), toes [[length, radius, across]]. It stands on y = 0. Bones: foot, toe."""
    s = 'L' if sd > 0 else 'R'; R = ry(yaw * sd); B = At(clay, R, (A[0], 0, A[2])); L, w, h = o['long'], o['wide'], A[1]; fb, tb = 'foot' + s, 'toe' + s; nails = []
    B.limb(fb, (0, h, 0), (0, h * .45, -.02 * L), w * .40, w * .46, .06)
    B.ell(fb, (0, w * .33, -.17 * L), (w * .42, w * .34, w * .46), .05)      # the heel
    B.chain(fb, [(0, h * .62, .02 * L), (-.02 * sd * w, h * .46, .22 * L), (0, w * .26, .46 * L)], [w * .42, w * .42, w * .32], .07, .8)
    B.ell(fb, (sd * .16 * w, w * .20, .38 * L), (w * .36, w * .21, .26 * L), .05); B.ell(fb, (-sd * .20 * w, w * .22, .36 * L), (w * .36, w * .23, .28 * L), .05)
    rig.add(tb, fb, B.p((0, w * .16, .54 * L)), w * .12)
    for i, (l, r, ac) in enumerate(o['toes']):
        b = V(ac * w * .48, r * 1.0, .53 * L - abs(ac) ** 2 * .06 * L); q = b + V(ac * .10 * l, r * .35, l * .5); e = q + V(ac * .05 * l, -r * .55, l * .42); B.limb(tb, b - V(0, 0, .10 * L), b, r * .9, r * 1.02, .04); B.limb(tb, b, q, r * 1.0, r * .92, .016); B.limb(tb, q, e, r * .90, r * .84, .012); B.ell(tb, q + V(0, r * .18, 0), V(1.08, 1.0, .9) * r, .014)
        nails.append((tb, B.p(e + V(0, r * .52, -r * .15)), B.d((ac * .15, -.18, 1)), B.d((0, 1, .15)), r * o.get('nail', 1.25), r * 1.5))
        for z in (-.4, 0, .4): marks.line([B.p(q + V(x * r, r * (1.18 - .5 * x * x), z * r)) for x in (-.7, 0, .7)], r * .15, r * .12, .5, .8)
    B.put(None, lambda X, Y, Z: Y - .004, (-w, -.2, -L), (w, .02, L * 1.3), .02, 'cut')      # flat under the sole
    return B, nails

def nails_of(L, rig, col, black=.0, seed=0):
    out = []
    for i, (bone, at, way, up, long, wide) in enumerate(L): k = hash1(i * 31 + seed); q = nail(at, way, up, long * (.75 + .5 * k), wide, np.array(col) * (.8 + .4 * hash1(i * 7 + seed)), bend=.30 + .25 * k); q.w = rig.one(bone, len(q.p)); out.append(q)
    return out

# ------------------------------------------------------------------------------------------------- the face

def eye(H, rig, sd, E, r, open_=(16, -20), tilt=0.0, bone='head', k=.012, sock=1.45):
    """the hollow, the lids round it (the upper one on a bone of its own, `lid`), nothing of the ball itself. open_: how many degrees over and under straight ahead the lids' edges stand"""
    s = 'L' if sd > 0 else 'R'; E = np.array(E, float); lb = 'lid' + s; rig.add(lb, 'head', H.p(E), r * H.s * .10); H.ell(bone, E + V(0, 0, r * .45), V(1, .8, 1) * r * sock, r * .5, mode='cut')
    a, b = math.radians(open_[0]), math.radians(open_[1]); ct, st = math.cos(math.radians(tilt * sd)), math.sin(math.radians(tilt * sd))
    def lid(up):
        def f(X, Y, Z):
            x, y, z = X - E[0], Y - E[1], Z - E[2]; x, y = x * ct + y * st, -x * st + y * ct; q = np.sqrt(x * x + y * y + z * z); sh = np.maximum(q - r * 1.30, r * 1.01 - q); g = (y * math.cos(a) - z * math.sin(a)) if up else -(y * math.cos(b) - z * math.sin(b)); return np.maximum(sh, -g)
        return f
    m = r * 1.35; H.put(lb, lid(True), E - m, E + m, k); H.put(bone, lid(False), E - m, E + m, k)
def eyeball(H, rig, sd, E, r, look=(0, 0, 1), iris=.52, pupil=.26, cols=('d8c9a0', '9a6a1e', '120c08'), slit=1.0, veins='a8563c', m=2.0, bone=None):
    """the ball: its pole is what it looks with. cols: the white, the iris, the pupil"""
    look = unit(V(*look)); q = ball(H.p(E), r * H.s, n=16, R=H.R @ frame(V(0, 1, 0) - look * look[1], look)); L = q.local; a = np.arccos(np.clip(L[:, 2], -1, 1)); a2 = np.arctan2(np.hypot(L[:, 0] / slit, L[:, 1]), L[:, 2]); t = np.arctan2(L[:, 1], L[:, 0]); w, i, p = (hx(c) for c in cols)
    c = lerp(w, hx(veins), (ss(.5, 1.5, a) * (.35 + .5 * noise(t * 5, a * 3)))[:, None]); ir = i * (.62 + .75 * noise(t * 7, a * 4)[:, None]) * (1.25 - .7 * ss(iris * .6, iris, a)[:, None]); c = lerp(c, ir, (1 - ss(iris * .96, iris * 1.04, a))[:, None]); c = lerp(c, p, (1 - ss(pupil * .9, pupil * 1.05, a2))[:, None]); c = lerp(c, w * .25, (np.exp(-((a - iris) / .05) ** 2) * .6)[:, None]); q.c = np.clip(c, 0, 1); q.m[:] = m + .9 * (1 - ss(iris * .9, iris * 1.1, a)); q.a[:] = 1; q.uv = L[:, :2] * np.where(L[:, 2] > 0, 1, 3)[:, None]; q.seed = np.full(len(q.p), hash1(int(sd * 5 + 77))); q.w = rig.one(bone or 'head', len(q.p)); q.c = lerp(w, hx(veins), (ss(.5, 1.5, a) * (.35 + .5 * noise(t * 5, a * 3)))[:, None]); return q      # iris and pupil: the shader draws them (uv: across the ball)
def ear(H, rig, sd, P, way, out, long, wide, bone='head', torn=0.0, thick=.016, k=.02, cup=.45, name='ear'):
    """a big ear: a cupped leaf from P along `way`, its hollow looking `out`; torn: a notch out of its edge"""
    s = 'L' if sd > 0 else 'R'; R = frame(way, out); eb = name + s; rig.add(eb, bone, H.p(P), .06 * H.s); P = np.array(P, float)
    def f(X, Y, Z):
        x, y, z = X - P[0], Y - P[1], Z - P[2]; x, y, z = (R[0, i] * x + R[1, i] * y + R[2, i] * z for i in range(3)); u = y / long; w = wide * .5 * np.sqrt(np.clip(np.sin(np.clip(u * .93 + .10, 0, 1) * np.pi), 0, 1)) * (1.12 - .5 * u) + 1e-4
        if torn: w = w * (1 - torn * np.exp(-((u - .62) / .06) ** 2) * (x > 0)) * (1 - .6 * torn * np.exp(-((u - .30) / .035) ** 2) * (x < 0))
        e = x / w; bowl = cup * wide * .5 * (np.minimum(e * e, 1.6) - .30) + .10 * long * u * u; th = thick * (1.5 - .7 * u) * (1 + 1.1 * np.exp(-((np.abs(e) - .92) / .16) ** 2)); edge = (np.abs(x) - w) * .8; return np.maximum(np.maximum(np.abs(z - bowl) * .80 - th, edge - th * .3), np.maximum(-y - .02, y - long)) * .85
    m = long * 1.15; H.put(eb, f, P - m, P + m, k); H.ell(bone, P, V(.8, 1.2, .8) * wide * .30, .05); return R

# ------------------------------------------------------------------------------------------------- hides and rope

def round_him(grid, y, n, a0=0.0, a1=360.0, out=.03, mid=(0, 0)):
    """places round a body at a height, from the front (0) by his left (90) to the back: where a rope would lie"""
    A = np.radians(np.linspace(a0, a1, n, endpoint=a1 - a0 < 359.9)); D = np.stack([np.sin(A), A * 0, np.cos(A)], 1); y = np.broadcast_to(y, (n,)); r = np.full(n, .05); O = np.stack([A * 0 + mid[0], y, A * 0 + mid[1]], 1)
    for _ in range(90): h = grid.at(O + D * r[:, None]); r = r - np.clip(h - out, -.03, .03) * .8      # from within: an arm that hangs beside him is not him
    return O + D * r[:, None]
def hanging(grid, top, long, rows, out=.03, rag=.25, seed=1, folds=.02, col=(.4, .3, .2), under=None, legs=None, holes=0.0, flare=.10, thick=.008):
    """a hide that hangs from the places `top` (one beside the other), pushed off the body by grid, its lower edge torn. legs: {bone index: (which corners, how much)} is set by the caller through .u (0 top, 1 end)"""
    n = len(top); R = np.random.RandomState(seed); t = np.linspace(0, 1, n); long = np.broadcast_to(long, (n,)) * (1 - rag * (.55 * noise(t * 7 + seed, seed * .7) + .45 * noise(t * 23 + seed, seed * 1.3)) * 1.3); Q = [np.array(top, float)]; g = grid; G = g.grad(Q[0]); out_ = unit(G * V(1, 0, 1)); d = unit(V(0, -1, 0) + out_ * flare)
    for i in range(rows - 1):
        u = (i + 1) / (rows - 1); q = Q[-1] + d * (long / (rows - 1))[:, None]; h = g.at(q); need = out + folds * (.5 + .5 * np.sin(t * n * .55 + 2.2 * noise(t * 5, seed))) * u - h; q = q + g.grad(q) * np.maximum(need, 0)[:, None]; m = q.copy(); m[1:-1] = (q[:-2] + 2 * q[1:-1] + q[2:]) / 4; q = m; d = unit(.55 * unit(q - Q[-1]) + V(0, -1, 0) * .55); Q.append(q)
    P = np.stack(Q, 0); p = P.reshape(-1, 3); i, k = np.meshgrid(np.arange(rows - 1), np.arange(n - 1), indexing='ij'); a = (i * n + k).ravel(); f = np.concatenate([np.stack([a, a + n, a + n + 1], 1), np.stack([a, a + n + 1, a + 1], 1)]); s = Net(p, f); s.normals(); mid = np.sign((s.n * np.tile(out_, (rows, 1))).sum())
    if mid < 0: s.f = s.f[:, ::-1]; s.normals()
    b = Net(p - s.n * thick, s.f[:, ::-1]); b.normals(); u = np.repeat(np.linspace(0, 1, rows), n); x = np.tile(t, rows)
    for q, k in ((s, 1.0), (b, .55)): c = np.array(col)[None] * k * (.72 + .5 * fbm(p[:, 0] * 7 + seed, p[:, 1] * 5, p[:, 2] * 7))[:, None] * (1 - .35 * ss(.8, 1, u))[:, None] * (.8 + .2 * ss(0, .1, u))[:, None]; q.c = np.clip(c, 0, 1); q.m[:] = .62; q.u = u; q.x = x
    o = join([s, b]); o.u = np.concatenate([u, u]); o.x = np.concatenate([x, x]); return o
def rope(P, r, col, turns=26, sides=8, closed=True):
    P = np.array(P, float); P = np.concatenate([P, P[:1]]) if closed else P; return tube(P, [r] * len(P), sides, len(P) * 3, lambda t, a: np.array(col)[None] * (.62 + .5 * np.clip(np.sin(a * 2 + t * turns * 6.28), 0, 1))[:, None], lambda t, a: .16 * np.sin(a * 2 + t * turns * 6.28), cap=not closed, m=.4)
