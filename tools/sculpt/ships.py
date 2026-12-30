"""blender -b --factory-startup -P tools/sculpt/ships.py -- <work>/ships [names] : the ships he builds, each out of one table of measures (Glen, 2026-12-29).

After the finds: the faering from Gokstad, a karve in two sizes between Gokstad's small boats and Skuldelev 3, a longship of 20 oars (Skuldelev 5) and one of 30 (between Gokstad and
Skuldelev 2), the knarr from Skuldelev 1. A hull is a net P(s, u): s from stern (-1) to bow (1), u from the keel (0) to the rail (1); every strake runs out on the curve of the stem.
Everything is written as (across, along, up): along is toward the bow, 0 the loaded waterline; W() turns it into Blender's own way.

What the game reads besides the points: UV.x is when a piece is laid as she is built (a step of eight and how far on in it, times 32), UV.y what colour it takes (game/shaders/ship.gdshaderinc):
0 its own, 1 the tar, 2 the painted strake, 3 its own with the grain upright, 4 and 5 the shields' two paints. Where people sit, oars go and ropes are made fast is written to <work>/ships_marks.json (game/data/ships.json)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
from village_kit import _head

TAU = 2 * math.pi
WOOD, PALE, DARKW = ['#a5855c', '#98784f', '#ad8e65'], ['#b3946a', '#a88760', '#bd9d73'], ['#7d6145', '#6f553c', '#866a4c']
IRONC, ROPE, HEMP = '#46464a', '#a58f68', '#b29a6e'
KEEL, LOW, RIBS, HIGH, DECK, RIG, PAINT = range(7)          # the steps she is built in
OWN, TARRED, TRIM, POLE, PA, PB = 0, 1, 2, 3, 4, 5

SHIPS = {
    'faering':  dict(L=6.4,  B=1.52, D=.58,  draft=.20, rise=.52, flat=.56, strakes=3,  room=.98, rows=2, mast=.05,  masth=3.7, yard=1.55, sail=2.45, th=.018, stem=.62, foot=1.05),
    'karve':    dict(L=10.8, B=2.78, D=1.12, draft=.42, rise=.78, flat=.58, strakes=8,  room=.96, rows=4, mast=.03,  masth=6.9, yard=2.75, sail=4.10, th=.024, stem=1.0, foot=1.75),
    'karve2':   dict(L=15.6, B=3.60, D=1.42, draft=.55, rise=1.00, flat=.62, strakes=10, room=.98, rows=7, mast=.02,  masth=9.2, yard=3.90, sail=5.75, th=.026, stem=1.2, foot=2.05),
    'snekke':   dict(L=18.8, B=3.00, D=1.14, draft=.45, rise=1.10, flat=.70, strakes=8,  room=.94, rows=10, mast=.02, masth=8.8, yard=3.80, sail=5.50, th=.025, stem=1.2, foot=1.95),
    'skeid':    dict(L=25.6, B=3.80, D=1.42, draft=.58, rise=1.45, flat=.72, strakes=10, room=.96, rows=15, mast=.02, masth=11.4, yard=5.10, sail=7.10, th=.027, stem=1.5, foot=2.25),
    'knarr':    dict(L=15.2, B=4.80, D=2.06, draft=.80, rise=1.20, flat=.56, strakes=12, room=.98, rows=3, mast=.03,  masth=10.2, yard=4.60, sail=6.40, th=.030, stem=1.35, foot=2.70),
}
SEC = {   # her middle, from the keel to the rail: how far out and how high
    'karve':  ([0, .12, .28, .44, .58, .72, .86, 1], [.035, .20, .45, .68, .845, .945, .99, 1.0], [0, .045, .115, .23, .385, .58, .79, 1.0]),
    'long':   ([0, .12, .28, .44, .58, .72, .86, 1], [.035, .22, .49, .71, .855, .94, .985, 1.0], [0, .05, .125, .24, .39, .575, .785, 1.0]),
    'knarr':  ([0, .12, .28, .44, .58, .72, .86, 1], [.030, .17, .41, .65, .84, .96, 1.0, .985], [0, .05, .13, .25, .40, .585, .79, 1.0]),
    'faer':   ([0, .12, .28, .44, .58, .72, .86, 1], [.045, .19, .43, .63, .78, .88, .95, 1.0], [0, .06, .16, .29, .44, .62, .81, 1.0]),
}
def W(x, a, z): return np.stack(np.broadcast_arrays(np.asarray(x, float), -np.asarray(a, float), np.asarray(z, float)), -1)

# ---------------------------------------------------------------- what everything is made of

def mark(s, order, group=OWN):
    """when it is laid and what colour it takes"""
    s.uv = np.tile(np.array([round(order * 32) / 255, group / 255.0]), (len(s.p), 1)); return s
def net(P, N, C, flip=None):
    """a sheet of points [m, n, 3] seen from the side its normals point to"""
    m, n = P.shape[:2]; a = (np.arange(m - 1)[:, None] * n + np.arange(n - 1)[None]).ravel()
    f = np.concatenate([np.stack([a, a + n, a + n + 1], 1), np.stack([a, a + n + 1, a + 1], 1)])
    p, nn = P.reshape(-1, 3), N.reshape(-1, 3); g = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
    bad = (g * nn[f[:, 0]]).sum(1) < 0; f[bad] = f[bad][:, ::-1]
    f = f[np.linalg.norm(g, axis=1) > 1e-10]
    s = Skin(p.copy(), f); s.n = nn.copy(); s.c = np.clip(np.broadcast_to(C, P.shape).reshape(-1, 3), 0, 1).copy(); return s
def slat(a, b, w, t, up=(0, 0, 1), c=WOOD, R=None, seg=1, under=False, taper=1.0):
    """a plain board of few faces: its grain comes from the shader. a, b the middle of its upper side"""
    a, b = np.array(a, float), np.array(b, float); D, S, U = frame(a, b, up); base = col(c, R) * (R.uniform(.88, 1.10) if R is not None else 1); L = []
    T = np.linspace(0, 1, seg + 1); mid = a + (b - a) * T[:, None]; wid = (w / 2 * (1 + (taper - 1) * T))[:, None]; e = min(.012, w * .12, t * .4)
    def face(o0, o1, n, k): L.append(net(np.stack([o0, o1], 1), np.broadcast_to(n, (seg + 1, 2, 3)), base * k))
    tl, tr = mid - S * (wid - e), mid + S * (wid - e); sl, sr = mid - S * wid - U * e, mid + S * wid - U * e; bl, br = sl - U * (t - e), sr - U * (t - e)
    face(tl, tr, U, 1.0); face(sl, tl, unit(U - S), 1.10); face(tr, sr, unit(U + S), 1.10); face(bl, sl, -S, .74); face(sr, br, S, .74)
    if under: face(br, bl, -U, .6)
    for q, n in ((0, -D), (-1, D)): P = np.stack([np.stack([tl[q], tr[q]]), np.stack([bl[q], br[q]])]); L.append(net(P, np.broadcast_to(n, (2, 2, 3)), base * .86))
    return join(L)
def nail(p, d, r=.011, c='#4a4642'):
    d = unit(d); S = unit(np.cross(d, V(.2, .1, 1))); U = np.cross(d, S); A = np.arange(6) / 6 * TAU; P = np.concatenate([p + S * (np.cos(A) * r)[:, None] + U * (np.sin(A) * r)[:, None], [p + d * r * .55]])
    s = Skin(P, [(i, (i + 1) % 6, 6) for i in range(6)]); v = np.cross(P[1] - P[0], P[6] - P[0]) @ d
    if v < 0: s.f = s.f[:, ::-1]
    s.n = np.concatenate([np.tile(d, (6, 1)) + (P[:6] - p) / r * .6, [d]]); s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); s.c = np.tile(hx(c), (7, 1)) * np.array([.8] * 6 + [1.25])[:, None]; return s
_rib = ribbon
def ribbon(P, w, h, c, up): return _rib(P, w, np.full(len(P), h), c, up)
def timb(P, w, h, up, c, seg, sides=6, seed=0):
    """a bent timber, squared a little"""
    return strip(P, w, h, up, c, seg, seed, sides, .30)

# ---------------------------------------------------------------- the hull's own form

class Hull:
    def __init__(h, name):
        h.name = name; q = SHIPS[name]; [setattr(h, k, v) for k, v in q.items()]; h.A = h.L / 2; h.kf = h.flat * h.A; h.zr = h.D - h.draft          # the rail's height amidships
        h.zb, h.zs = h.zr + h.rise, h.zr + h.rise * .90; h.long = name in ('snekke', 'skeid'); u, X, Z = SEC['knarr' if name == 'knarr' else 'faer' if name == 'faering' else 'long' if h.long else 'karve']
        U = np.linspace(0, 1, 201); h.U = U; P = np.stack([np.array(X), np.array(Z)], 1); C = np.array([spline(P, t) for t in np.interp(U, u, np.linspace(0, 1, len(u)))]); h.X, h.Z = C[:, 0] * h.B / 2, C[:, 1] * h.D - h.draft
        h.stem_ = [h._bez(h.zs), h._bez(h.zb)]
    def _bez(h, zt):
        A, k, d = h.A, h.kf, h.draft; P = [V(k, -d), V(k + .62 * (A - k), -d), V(A - .10 * (A - k), -d + .40 * (zt + d)), V(A, zt)]; t = np.linspace(0, 1, 401)[:, None]
        return P[0] * (1 - t) ** 3 + 3 * P[1] * t * (1 - t) ** 2 + 3 * P[2] * t * t * (1 - t) + P[3] * t ** 3
    def end(h, u, bow):          # where a line of planks comes to the stem
        q = .30 + .70 * np.asarray(u, float) ** .92; i = q * 400; B = h.stem_[1 if bow else 0]; k = np.arange(401); return np.interp(i, k, B[:, 0]), np.interp(i, k, B[:, 1])
    def keelz(h, a, bow): B = h.stem_[1 if bow else 0]; return np.where(np.abs(a) <= h.kf, -h.draft, np.interp(np.abs(a), B[:, 0], B[:, 1]))
    def _raw(h, s, u):
        s, u = np.broadcast_arrays(np.asarray(s, float), np.clip(np.asarray(u, float), 0, 1)); m = np.abs(s); ab, zb = h.end(u, True); as_, zs = h.end(u, False); Ae = np.where(s >= 0, ab, as_); Ze = np.where(s >= 0, zb, zs)
        al = lerp(2.0, 3.1, u) if h.long else lerp(1.80, 2.65, u) if h.name != 'knarr' else lerp(1.75, 3.0, u); f = np.clip(1 - m ** al, 0, 1) ** lerp(1.0, .84, u); x = np.interp(u, h.U, h.X) * f + .028 * (1 - f)
        a = s * Ae; zm = np.interp(u, h.U, h.Z); g = m ** lerp(3.4, 2.5, u); z = zm + (Ze - zm) * g; w = (1 - u) ** 6; z = z * (1 - w) + np.where(s >= 0, h.keelz(a, True), h.keelz(a, False)) * w; return x, a, z
    def P(h, s, u, o=0.0, side=1):
        """a point of the skin, o metres outside it; side 1 is port (+x), -1 starboard"""
        x, a, z = h._raw(s, u)
        if np.any(np.asarray(o) != 0): n = h.N(s, u); x, a, z = x + n[..., 0] * o, a + n[..., 1] * o, z + n[..., 2] * o
        return np.stack([np.maximum(x, 0) * side, a, z], -1)
    def N(h, s, u):
        s, u = np.broadcast_arrays(np.asarray(s, float), np.asarray(u, float)); e = .004; s0, s1, u0, u1 = np.clip(s - e, -1, 1), np.clip(s + e, -1, 1), np.clip(u - e, 0, 1), np.clip(u + e, 0, 1)
        d = lambda A, B: np.stack([A[i] - B[i] for i in range(3)], -1); n = np.cross(d(h._raw(s, u1), h._raw(s, u0)), d(h._raw(s1, u), h._raw(s0, u))); n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-12; return np.where(n[..., :1] < 0, -n, n)
    def at(h, a, u, o=0.0, side=1): ae = h.end(u, np.mean(a) >= 0)[0]; return h.P(np.clip(np.asarray(a, float) / ae, -1, 1), u, o, side)
    def out(h, a, u, side=1): ae = h.end(u, np.mean(a) >= 0)[0]; return h.N(np.clip(np.asarray(a, float) / ae, -1, 1), u) * np.array([side, 1, 1])
    def wide(h, a, z, o=-.03):          # half her breadth within, so far along and so high up
        u = np.linspace(0, 1, 120); q = h.at(np.full(120, a), u, o); return float(np.interp(z, q[:, 2], q[:, 0], left=0))
    def u_at(h, a, z): u = np.linspace(0, 1, 240); q = h.at(np.full(240, a), u); return float(np.interp(z, q[:, 2], u))
def B_(p): p = np.asarray(p, float); return np.stack([p[..., 0], -p[..., 1], p[..., 2]], -1)          # (across, along, up) to Blender

# ---------------------------------------------------------------- strakes

def strakes(h, near, ports):
    """clinker: each strake laps over the one beneath, in planks scarfed together, its nails along the lap. ports: the strake the oars go through and where"""
    L = []; NS = h.strakes; R = np.random.RandomState(11); lap = .036 / (h.D + h.B / 2) * 2.2; E = np.linspace(.012, 1, NS + 1); split = max(1, int(round(NS * .56))); m = max(18, int(h.L / (.34 if near else 1.3))); tau = np.linspace(-1, 1, m + 1); S = np.sign(tau) * (1 - (1 - np.abs(tau)) ** 1.28)
    rows = [0, .30, .62, .86, 1.0] if near else [0, 1.0]; tone = np.array([1.04, 1.0, .97, .70, .55]) if near else np.array([1.04, .72])
    for i in range(NS):
        u0, u1 = E[i], min(1.0, E[i + 1] + (lap if i < NS - 1 else 0)); top = i == NS - 1; stage = LOW if i < split else HIGH; k0, kn = (i, split) if stage == LOW else (i - split, NS - split)
        g = TRIM if top else TARRED; n = max(1, int(round(h.L / 4.4))); cuts = np.sort(np.concatenate([[-1, 1], np.linspace(-1, 1, n + 1)[1:-1] + ((i * .618) % 1 - .5) * (1.1 / n)])) if near and n > 1 else np.array([-1.0, 1.0])
        for side in (-1, 1):
            for j, (c0, c1) in enumerate(zip(cuts[:-1], cuts[1:])):
                s = np.unique(np.concatenate([[c0], S[(S > c0 + .004) & (S < c1 - .004)], [c1]])); order = stage + .04 + .92 * (k0 + (j + .5) / (len(cuts) - 1)) / kn; tint = R.uniform(.90, 1.06)
                holes = [p for p in ports if p[0] == i and p[2] == side and c0 < p[1] / h.A < c1] if near else []
                P = []
                def sheet_(sv, vv, off, n_out, colr, grp, tn):
                    ss_, v_ = np.meshgrid(sv, vv, indexing='ij'); u_ = u0 + (u1 - u0) * v_; o = h.th * (1 - v_) + off; q = h.P(ss_, u_, o, side); N = h.N(ss_, u_) * np.array([side, 1, 1]) * n_out; x = q[..., 1] * 2.2
                    gr = noise(x + i * 9.1 + side, v_ * 2.2 + i * 3, 1.7); C = colr * (tint * (.80 + .36 * gr))[..., None] * tn[None, :, None]; P.append(mark(net(B_(q), B_(N), C), order, grp))
                white = np.ones(3) * .93
                spans = [(s, None)]
                if holes:          # between the ports the plank is whole, round each it is laid by hand
                    spans = []; a_ = float(s[0])
                    for p in sorted(holes, key=lambda p: p[1]):
                        sc = p[1] / h.A; w_ = .17 / h.A; spans += [(np.unique(np.concatenate([[a_], s[(s > a_ + .003) & (s < sc - w_ - .003)], [sc - w_]])), None), (np.array([sc - w_, sc + w_]), p)]; a_ = sc + w_
                    spans.append((np.unique(np.concatenate([[a_], s[s > a_ + .003]])), None))
                for sv, p in spans:
                    if p is None: sheet_(sv, rows, h.th, 1, white, g, tone); sheet_(sv, [0, .5, 1] if near else [0, 1], 0, -1, hx('#8f7049'), OWN, np.array([.80, 1.0, .92]) if near else np.array([.9, .9]))
                    else: P += port(h, i, u0, u1, sv, p, side, order, g, white * tint, tone)
                q0 = h.P(s, np.full(len(s), u0), 0.0, side); q1 = h.P(s, np.full(len(s), u0), h.th * 2, side); N = -np.cross(np.gradient(q0, axis=0), q1 - q0); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9; N = np.where(N[:, 2:] > 0, -N, N)          # its lower edge, that throws the lap's line
                P.append(mark(net(B_(np.stack([q0, q1], 1)), B_(np.stack([N, N], 1)), white * .60 * tint), order, g)); L += P
                if near and j:          # the scarf between two planks
                    z0, z1 = h.P(c0 + .012, u0 + .01, h.th * 2.1, side), h.P(c0 - .012, u1 - lap, h.th * 1.15, side); L.append(mark(ribbon([B_(z0), B_((z0 + z1) / 2), B_(z1)], .007, .002, '#3b2c20', V(side, 0, 0)), order))
            if near and i:          # the nails
                step = .23 if h.L < 20 else .27; a = np.arange(-h.A * .95, h.A * .95, step); u_ = u0 + lap * .5; ae = h.end(u_, True)[0]; a = a[np.abs(a) < ae * .97]; q = h.P(a / ae, np.full(len(a), u_), h.th * 1.9, side); N = h.N(a / ae, np.full(len(a), u_)) * np.array([side, 1, 1])
                L.append(mark(join([nail(p, n_) for p, n_ in zip(B_(q), B_(N))]), stage + .04 + .92 * (k0 + 1) / kn))
    return L
def port(h, i, u0, u1, sv, p, side, order, g, white, tone):
    """an oar's hole: the plank round it, its rim, and the lid that shuts it, turned aside"""
    c, w = p[1], .17; K = 24; A = (np.arange(K + 1) + .5) / K * TAU; r = .062; uc = (u0 + u1) / 2 - .002; per = float(np.linalg.norm(h.P(c / h.A, u1) - h.P(c / h.A, u0))) / (u1 - u0); ca, sa = np.cos(A), np.sin(A); q = 1 / np.maximum(np.abs(ca), np.abs(sa)); L = []
    sq, vq = np.clip(ca * q, -1, 1), np.clip(sa * q, -1, 1); us, vs = (sv[0] + sv[1]) / 2 + sq * (sv[1] - sv[0]) / 2, uc + np.where(vq > 0, vq * (u1 - uc), vq * (uc - u0)); ho = lambda k: (c / h.A + ca * r * k / h.A, uc + sa * r * k / per)
    corner = np.arange(K + 1); rings_ = [(us, vs)] + [ho(k) for k in (1.6, 1.0)]
    S_, U_ = np.stack([x[0] for x in rings_], 1), np.stack([x[1] for x in rings_], 1); v = (U_ - u0) / (u1 - u0)
    for off, d, cc, gr in ((h.th, 1, white, g), (0, -1, hx('#8f7049'), OWN)):
        q_ = h.P(S_, U_, h.th * (1 - v) + off, side); N = h.N(S_, U_) * np.array([side, 1, 1]) * d; L.append(mark(net(B_(q_), B_(N), np.ones(q_.shape) * cc * np.array([.95, .80, .62])[None, :, None]), order, gr))
    a, b = (h.P(*ho(1.0), h.th * (1 - (ho(1.0)[1] - u0) / (u1 - u0)) + o, side) for o in (0, h.th)); cen = h.P(c / h.A, uc, 0, side); N = cen - a; N /= np.linalg.norm(N, axis=1, keepdims=True); L.append(mark(net(B_(np.stack([a, b], 1)), B_(np.stack([N, N], 1)), hx('#5a432d')), order))
    n = h.out(c, uc, side); z = B_(h.P((c - .15) / h.A, uc + .02 / per, h.th * 1.9, side)); D, S, U = frame(z, z + B_(n), (0, 0, 1)); lid = lathe([(.074, 0), (.076, .010), (.068, .016), (.001, .018)], 12, '#8b6b46'); lid.n = (lid.n @ np.stack([S, U, D])); lid.p = lid.p @ np.stack([S, U, D]) + z; L.append(mark(lid, PAINT + .1)); L.append(mark(nail(z + D * .018 + U * .045, D, .012), PAINT + .1)); return L

# ---------------------------------------------------------------- keel, stems, ribs, deck

def backbone(h, near):
    L = []; seg = 60 if near else 18; w = .046 * h.stem_k
    for bow in (True, False):
        sg = 1 if bow else -1; B = h.stem_[1 if bow else 0][:: 20 if near else 80]; path = [V(0, sg * a, z) for a, z in B]; back = [unit(V(0, sg * (B[min(i + 1, len(B) - 1)][1] - B[max(i - 1, 0)][1]), -(B[min(i + 1, len(B) - 1)][0] - B[max(i - 1, 0)][0]))) for i in range(len(B))]
        P = [B_(p + n * (.045 * h.stem_k)) for p, n in zip(path, back)]; top = P[-1]; hh = np.linspace(.070, .098, len(P)) * h.stem_k
        s = strip(P, [w * 1.05] * len(P), list(hh), lambda q, P=np.array(P), n=np.array([B_(x) for x in back]): n[np.argmin(np.linalg.norm(P - q, axis=1))], '#7d5c3e', seg // 2, 3, 8, .34); L.append(mark(s, KEEL + (.62 if bow else .45)))
    y = np.linspace(-h.kf - .1, h.kf + .1, 24 if near else 8); L.append(mark(strip([B_(V(0, a, h.keelz(a, a >= 0) - .050 * h.stem_k)) for a in y], [w * 1.05] * 2, [.080 * h.stem_k] * 2, Z_, '#6b4e35', seg, 5, 8, .30), KEEL + .10)); return L
def ribs(h, near):
    L = []; up = DECK
    for j, a in enumerate(h.frames):
        o = RIBS + .06 + .88 * (j + .5) / len(h.frames); us = np.concatenate([np.linspace(.62, .02, 9 if near else 4), np.linspace(.02, .62, 9 if near else 4)]); sd = np.array([-1] * (len(us) // 2) + [1] * (len(us) // 2))
        P = [B_(h.at(a, u, -.042 if u > .1 else -.075, s)) for u, s in zip(us, sd)]; L.append(mark(timb(P, [.040] * 2, [.030, .034, .046, .034, .030], lambda q, a=a: unit(V(-q[0], 0, h.D * .55 - q[2])), DARKW[j % 3], 22 if near else 8, 6, j), o))
        for s in (-1, 1):
            a2 = a + h.room / 2
            if abs(a2) < h.A * .84 and near: Q = [B_(h.at(a2, u, -.028, s)) for u in np.linspace(.52, .965, 7)]; L.append(mark(timb(Q, [.026] * 2, [.022] * 2, lambda q, s=s: unit(V(-s, 0, .35)), DARKW[(j + 1) % 3], 9, 6, j + 40), HIGH + .97))
    return L
def rail(h, near):
    L = []; T = np.linspace(-.985, .985, 60 if near else 16); w = .030 + .012 * min(1.3, h.stem_k)
    for s in (-1, 1):
        q = h.P(T, np.ones(len(T)), .006, s); q[:, 2] += .016; L.append(mark(timb(list(B_(q)), [w] * 2, [.022 + .006 * h.stem_k] * 2, Z_, '#7a5b3d', 70 if near else 18, 6, s), HIGH + .99))
        if near: q = h.P(T * .96, np.full(len(T), .90), -.034, s); L.append(mark(timb(list(B_(q)), [.018] * 2, [.030] * 2, lambda p, s=s: unit(V(-s, 0, .2)), '#7d6145', 60, 6, 9 + s), HIGH + .98))
    return L
def deck(h, near):
    """beams at the deck's height with their knees, and loose boards from one to the next. h.decks: [from, to, how high]"""
    L = []; R = np.random.RandomState(5); H = sorted(h.beams); nb = len(H)
    for j, a in enumerate(H):
        z = h.deckz(a); x = h.wide(a, z - .05, -.02); o = DECK + .04 + .40 * j / nb
        L.append(mark(slat(B_((-x, a, z)), B_((x, a, z)), .15, .10, c=DARKW, R=R, seg=2, under=near), o))
        for s in (-1, 1):
            top = h.at(a, .955, -.035, s); mid = h.at(a, h.u_at(a, z + .30), -.045, s); K = [V(s * (x - .42), a, z + .012), V(s * (x - .17), a, z + .040), mid, top]
            if near: L.append(mark(timb([B_(k) for k in K], [.034, .040, .040, .028], [.012, .046, .042, .026], lambda q, s=s: unit(V(-s, 0, .9)), DARKW[j % 3], 12, 6, j * 3 + s), o + .03))
    if h.decks:
        for a0, a1, lo in h.decks:
            E = [a0] + [b for b in H if a0 + .3 < b < a1 - .3] + [a1]
            for j, (e0, e1) in enumerate(zip(E[:-1], E[1:])):
                o = DECK + .46 + .34 * ((e0 + e1) / 2 + h.A) / h.L; z = lo; full = max(h.wide(e0, z, -.05), h.wide(e1, z, -.05)); w = .235 if near else .47; n = int(math.ceil(full / w)) + 1
                for i in range(-n, n + 1):          # each board as long as her side lets it be
                    xc = i * w; xe = abs(xc) + w / 2 - .02; aa = np.linspace(e0 + .008, e1 - .008, 9); ok = [a for a in aa if h.wide(a, z, -.045) > xe]
                    if len(ok) < 2: continue
                    L.append(mark(slat(B_((xc, min(ok), z + R.uniform(-.004, .003))), B_((xc, max(ok), z + R.uniform(-.004, .003))), w - .008, .028, c=PALE, R=R), o))
        for a, z0, z1 in h.steps_:          # the riser where one deck stands higher than the next
            x = h.wide(a, (z0 + z1) / 2, -.03); L.append(mark(slat(B_((-x, a, (z0 + z1) / 2)), B_((x, a, (z0 + z1) / 2)), z1 - z0, .035, up=(0, np.sign(a), 0) if a > 0 else (0, -1, 0), c=WOOD, R=R, seg=2), DECK + .5));
    return L
def thwart(h, a, z, o, R, w=.25, knees=True):
    x = h.wide(a, z - .02, -.02); L = [mark(slat(B_((-x, a, z)), B_((x, a, z)), w, .040, c=WOOD, R=R, seg=2, under=True), o)]
    if knees:
        for s in (-1, 1): L.append(mark(timb([B_(V(s * (x - .30), a, z + .016)), B_(V(s * (x - .10), a, z + .036)), B_(h.at(a, h.u_at(a, z + .20), -.030, s)), B_(h.at(a, .95, -.026, s))], [.020, .026, .026, .018], [.010, .030, .030, .018], lambda q, s=s: unit(V(-s, 0, .9)), DARKW[0], 9), o + .02))
    return L
def chest(c, R, w=.70, d=.34, t=.38):
    """a rower's own sea chest: broader at its foot, a lid, two iron bands and a hasp. c the middle of its foot; its length lies across the ship"""
    L = []; c = np.array(c, float); cc = [WOOD, PALE, DARKW][R.randint(3)]; k = .035; low = [(-w / 2 - k, -d / 2 - k), (w / 2 + k, -d / 2 - k), (w / 2 + k, d / 2 + k), (-w / 2 - k, d / 2 + k)]; up_ = [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]; base = col(cc, R) * R.uniform(.86, 1.05)
    for i in range(4):
        j = (i + 1) % 4; a, b, e, f = (B_(c + V(low[i][0], low[i][1], 0)), B_(c + V(low[j][0], low[j][1], 0)), B_(c + V(up_[i][0], up_[i][1], t - .05)), B_(c + V(up_[j][0], up_[j][1], t - .05))); n = unit(np.cross(b - a, e - a)); m = (a + b + e + f) / 4 - B_(c + V(0, 0, t / 2)); n = n if n @ m > 0 else -n
        L.append(net(np.stack([np.stack([a, b]), np.stack([e, f])]), np.broadcast_to(n, (2, 2, 3)), np.stack([np.stack([base * .72] * 2), np.stack([base * 1.0] * 2)])))
    L.append(slat(B_(c + V(-w / 2 - .02, 0, t)), B_(c + V(w / 2 + .02, 0, t)), d + .04, .055, c=[cc[2]], R=R))
    for s in (-1, 1): L.append(slat(B_(c + V(s * w * .30, -d / 2 - .021, t + .004)), B_(c + V(s * w * .30, d / 2 + .021, t + .004)), .035, .010, c=[IRONC]))
    return join(L)
def coil(c, r=.17, n=4, seed=0): c = np.array(c, float); return [ring(B_(c + V(0, 0, .02 + k * .027)), r - .012 * (k % 2), .017, HEMP, Z_, 5, 18) for k in range(n)] + [cord([B_(c + V(r, 0, .06)), B_(c + V(r + .10, -.18, .02)), B_(c + V(-.05, -.42, .02))], .015, HEMP, sides=4)]
def barrel(c, r=.24, t=.62, seed=0):
    c = B_(np.array(c, float)); prof = [(.001, 0), (r * .86, 0), (r, t * .32), (r * 1.02, t * .5), (r, t * .68), (r * .86, t), (r * .78, t), (r * .78, t - .03), (.001, t - .03)]
    return [lathe(prof, 16, lambda A, z, i: hx('#8f6f4a') * (.72 + .34 * noise(np.floor(A / TAU * 14) * 3.7 + seed, z * 2))[:, None] * np.where(np.abs((A / TAU * 14) % 1 - .5) > .42, .72, 1.0)[:, None], c)] + [ring(c + Z_ * t * q, r * k, .010, '#6b543a', Z_, 4, 18) for q, k in ((.12, .955), (.26, 1.005), (.74, 1.005), (.88, .955))]
def anchor(c, a=0.0):
    """iron, its stock of wood, lying on the deck"""
    c = np.array(c, float); q = lambda x, y, z=.05: B_(c + V(x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a), z)); L = [tube([q(0, -.55), q(0, 0), q(0, .52)], [.020, .022, .026], 6, 6, hx(IRONC)), tube([q(-.33, .22), q(-.22, .45), q(0, .55), q(.22, .45), q(.33, .22)], [.010, .020, .026, .020, .010], 6, 12, hx(IRONC)), log(q(-.36, -.44, .06), q(.36, -.44, .06), .032, .026, '#7d6145', None, 7, 2, .04), ring(q(0, -.62), .055, .010, IRONC, Z_, 5, 12)]
    for s in (-1, 1): L.append(slat(q(s * .34, .16, .062), q(s * .24, .34, .062), .10, .012, c=[IRONC], taper=.3))
    return L
def lantern(p):
    """a horn lantern hung on a bent iron at the stern"""
    p = np.array(p, float); q = lambda *v: B_(p + V(*v)); L = [tube([q(0, -.30, -.62), q(0, -.28, -.10), q(0, -.18, .16), q(0, 0, .17)], [.013, .012, .010, .009], 5, 14, hx(IRONC)), lathe([(.001, 0), (.070, 0), (.074, .018), (.060, .024), (.001, .024)], 10, IRONC, q(0, 0, -.12)), lathe([(.076, .19), (.055, .23), (.020, .262), (.001, .264)], 10, IRONC, q(0, 0, -.12)), ring(q(0, 0, .155), .020, .005, IRONC, X_, 4, 10)]
    L += [tube([q(math.cos(a) * .064, math.sin(a) * .064, -.10), q(math.cos(a) * .064, math.sin(a) * .064, .07)], [.005], 4, 1, hx(IRONC)) for a in np.arange(4) / 4 * TAU + .4]; L.append(lathe([(.052, .02), (.055, .10), (.052, .195)], 10, '#e8c98a', q(0, 0, -.12))); return L
def fish(h, c, k):
    """the mast's partner on the deck, that Gokstad has: a great carved fish of oak, open aft so that the mast can be laid down"""
    f = Field(V(c[0] - .34 * k, -c[1] - 1.30 * k, c[2] - .10), V(c[0] + .34 * k, -c[1] + 1.30 * k, c[2] + .34 * k), .026 * k); m = V(c[0], -c[1], c[2]); f.chain([m + V(0, -1.15 * k, .01), m + V(0, -.45 * k, .055 * k), m + V(0, .40 * k, .055 * k), m + V(0, 1.15 * k, .01)], [.08 * k, .20 * k, .20 * k, .08 * k], .05 * k, flat=.62, up=(0, 0, 1)); f.ell(m + V(0, 0, .07 * k), V(.24, .42, .13) * k, .08 * k); f.halve(2, c[2] - .02, 1)
    s = f.mesh(1100 if k < 1.2 else 1500); woodskin(s, '#8a6845', '#4c3524', f, .05, 5, 1); return s

# ---------------------------------------------------------------- how each is laid out

def lay_out(name):
    h = Hull(name); h.stem_k = h.stem; h.ports = []; h.seats = []; h.hold = []; h.decks = []; h.steps_ = []; ma = h.mast * h.A * 2 * .5 + (.25 if name != 'faering' else .30); h.ma = ma; r = h.room
    n = h.rows; h.frames = [ma + (j + .5) * r for j in range(-int(h.L), int(h.L)) if abs(ma + (j + .5) * r) < h.A * .80]; h.beams = [] if name == 'faering' else [a for a in h.frames if abs(a) < h.A * .74]
    mid = {'karve': -.12, 'karve2': 0.0, 'snekke': -.04, 'skeid': .02, 'knarr': -.42}.get(name, -.09); h.zd = mid
    if name != 'faering':
        hi = {'karve': .20, 'karve2': .27, 'snekke': .24, 'skeid': .30, 'knarr': 1.02}[name]; f0 = {'karve': .52, 'karve2': .56, 'snekke': .66, 'skeid': .70, 'knarr': .30}[name] * h.A; af, aa = min(h.beams, key=lambda a: abs(a - f0)), min(h.beams, key=lambda a: abs(a + f0)); end = h.A * .90
        h.decks = [(aa, af, mid), (af, end, mid + hi), (-end, aa, mid + hi)]; h.steps_ = [(af, mid, mid + hi), (aa, mid, mid + hi)]
    h.stairs = [(af, -1, mid, hi / 3), (aa, 1, mid, hi / 3)] if name == 'knarr' else []
    def deckz(a): return next((z for a0, a1, z in h.decks if a0 <= a < a1), mid)
    h.deckz = deckz
    # where the oars go: tholes on the rail of the small ones, holes in the strake of the great
    if name == 'faering': P = [-.62, .98]
    elif name == 'knarr': P = [h.steps_[0][0] + .95, h.steps_[0][0] + 1.93, h.steps_[1][0] - .55]
    else:
        base = [ma + (j + .10) * r for j in range(-n, n)]; first = min(range(len(base) - n + 1), key=lambda i: abs(np.mean(base[i:i + n]) + .15 * r)); P = base[first:first + n]
    hole = name in ('karve2', 'snekke', 'skeid')
    for a in P:
        z = h.deckz(a); up = {'faering': 0}.get(name, .43)
        for s in (1, -1):
            if hole:
                u = h.u_at(a, z + up); i = int(np.clip((u - .012) / ((1 - .012) / h.strakes), 0, h.strakes - 2)); uc = .012 + (i + .5) * (1 - .012) / h.strakes; q = h.at(a, uc, h.th, s); h.ports.append((i, a, s))
            else: q = h.at(a, 1.0, .005, s) + V(0, 0, .075)
            sz = z + .40 if name != 'karve' and name != 'faering' else q[2] - .40; sx = s * max(0.30, h.wide(a + .56, sz, -.05) - (.62 if name != 'faering' else .45)); sx = s * .0 if name == 'faering' else sx
            h.seats.append(dict(port=q, seat=V(sx, a + .56, sz), side=s, foot=z))
    return h

def dress(h, near):
    """tholes or chests, thwarts, the mast's fish, cleats, what lies about, the painted strake's carving"""
    L = []; R = np.random.RandomState(3); n = h.name
    if n == 'faering':
        for a, z in ((-1.95, .20), (-.06, .17), (1.54, .19)): L += thwart(h, a, z, DECK + .5, R, .24)
        for i in range(-2, 3): L.append(mark(slat(B_((i * .17, -1.7, h.zd)), B_((i * .17, 1.7, h.zd)), .155, .022, c=PALE, R=R, seg=3), DECK + .3)) if abs(i) < 3 and h.wide(1.7, h.zd) > abs(i) * .17 - .1 else None
    elif n == 'karve':
        for a in sorted({round(float(q['seat'][1]), 3) for q in h.seats}): L += thwart(h, a, h.seats[0]['seat'][2], DECK + .86, R, .27)
        a = -h.A * .70; L += thwart(h, a, h.deckz(a) + .36, DECK + .9, R, .30)
    else:
        for q in h.seats: c = q['seat']; L.append(mark(chest(V(c[0], c[1], q['foot']), R, .62 if n != 'skeid' else .68, .34, .40), DECK + .9))
    if not h.ports:          # a thole of naturally grown wood and its strap
        for q in h.seats:
            p, s = B_(q['port']), q['side']; L.append(mark(join([strip([p + V(0, .17, -.045), p + V(0, .04, -.030), p + V(0, -.02, .03), p + V(0, -.06, .115)], [.022, .025, .022, .012], [.014, .022, .026, .016], Z_, '#8a6845', 8), cord([p + V(0, -.030, .055), p + V(-s * .03, .04, .035), p + V(0, .10, -.02), p + V(s * .02, .05, -.01)], .007, '#6b4a34', sides=4)]), DECK + .95))
    if n != 'faering': L.append(mark(fish(h, V(0, h.ma, h.deckz(h.ma)), min(1.45, .62 + h.L / 34)), RIG + .06))
    else: L.append(mark(slat(B_((0, h.ma - .30, -.055)), B_((0, h.ma + .30, -.055)), .16, .05, c=DARKW, R=R), RIG + .06)); L += thwart(h, h.ma, .245, RIG + .05, R, .17, False)
    if h.marks['step']:
        x, a, w, l, z = h.marks['step']; lo = h.deckz(a)
        for i in range(4): xx = x - w + (i + .5) * w / 2; L.append(mark(slat(B_((xx, a - l, z)), B_((xx, a + l, z)), w / 2 - .008, .030, c=PALE, R=R), DECK + .88))
        for e in (-1, 1): L.append(mark(slat(B_((x - w + .01, a + e * (l - .06), (lo + z - .03) / 2)), B_((x + w - .01, a + e * (l - .06), (lo + z - .03) / 2)), z - .03 - lo, .035, up=(0, -e, 0), c=WOOD, R=R, under=True), DECK + .87))
        for e in (-1, 1): L.append(mark(slat(B_((x + e * (w - .03), a - l + .05, (lo + z - .03) / 2)), B_((x + e * (w - .03), a + l - .05, (lo + z - .03) / 2)), z - .03 - lo, .035, up=(e, 0, 0), c=WOOD, R=R, under=True), DECK + .87))
    # cleats for the ropes, and the boss the steering oar turns on
    for q in h.marks['cleats']: p = B_(np.array(q)); L.append(mark(timb([p + V(0, -.11, .02), p + V(0, -.03, 0), p + V(0, .03, 0), p + V(0, .11, .02)], [.012, .018, .018, .012], [.010, .016, .016, .010], (-np.sign(p[0]), 0, .3), '#7a5a3b', 8), RIG + .3))
    a = h.marks['oar'][1]; q = h.at(a, .93, h.th, -1); L.append(mark(cobble(B_(q + V(-.03, 0, -.02)), (.09 * h.stem_k, .12 * h.stem_k, .13 * h.stem_k), 5, ['#7a5a3b'], 12, 8, 3), RIG + .4))
    if not near: return L
    # the painted strake is carved at bow and stern: a band that winds, and lozenges between
    top = 1 - (1 - .012) / h.strakes; us = top + .5 / h.strakes
    for s in (-1, 1):
        for e in (-1, 1):
            t0 = .60 if n != 'faering' else .55; T = np.linspace(t0, .955, 34); k = (T - t0) / (.955 - t0); amp = .28 / h.strakes * np.linspace(1, .4, 34)
            for ph in (0, math.pi): q = h.P(T * e, us + amp * np.sin(k * 5.2 * math.pi + ph), h.th * 1.75 + .003, s); L.append(mark(ribbon(list(B_(q)), .024 * h.stem_k ** .5, .008, OCHRE, V(s, 0, 0)), PAINT + .30 + .1 * (e > 0), TRIM if n == 'faering' else OWN))      # the first ship is plain: hers is carved, not gilt
    # what lies about
    for a, s, z0, up in h.stairs:          # two broad steps up out of the hold
        for i in (1, 2):
            m = a + s * STAIR * (2.5 - i); z = z0 + up * i
            L.append(mark(slat(B_((-.44, m, z)), B_((.44, m, z)), STAIR + .02, .045, c=PALE, R=R, seg=2), DECK + .92))
            for x in (-.40, .40): L.append(mark(slat(B_((x, m - STAIR / 2, z - .045)), B_((x, m + STAIR / 2, z - .045)), .05, up * i - .045, c=DARKW, R=R, under=True), DECK + .90))
            e = m + s * STAIR / 2; L.append(mark(slat(B_((-.40, e, z - .03)), B_((.40, e, z - .03)), up * i - .03, .02, up=tuple(np.array(B_((0, s, 0))) - np.array(B_((0, 0, 0)))), c=WOOD, R=R), DECK + .91))
    zf, zb = h.deckz(h.A * .72), h.deckz(-h.A * .78)
    if n == 'faering': L.append(mark(join(coil(V(.05, 2.25, h.zd + .06), .13, 3)), PAINT + .5)); L.append(mark(join(bucket(tuple(B_(V(-.15, -1.35, h.zd))), .10, .17)), PAINT + .6))
    else:
        k = h.wide(h.A * .66, zf + .1); L.append(mark(join(anchor(V(k * .30, h.A * .70, zf + .005), .5)), PAINT + .52)); L.append(mark(join(coil(V(-k * .38, h.A * .66, zf), .19, 5)), PAINT + .5)); L.append(mark(join(coil(V(.42 * h.B / 2, h.ma - .75, h.deckz(h.ma - .75)), .16, 4)), PAINT + .55)); L.append(mark(join(bucket(tuple(B_(V(-.36 * h.B / 2, -h.A * .50, h.deckz(-h.A * .50)))), .13, .22)), PAINT + .6))
        if n != 'karve': L.append(mark(join(barrel(V(.40, h.ma - 1.5 if n != 'knarr' else -h.A * .55, h.deckz(h.ma - 1.5 if n != 'knarr' else -h.A * .55)), .22, .58, 2)), PAINT + .62))
    q = join(lantern(np.zeros(3))); q.p = q.p * (.62 if n == 'faering' else .92) + B_(np.array(h.marks['lantern'])); L.append(mark(q, PAINT + .7)); return L

def waterline(h, wl):
    """half her breadth and half her length where the water meets her, and the power of the curve between: breadth (1 - far ** power)"""
    a = np.linspace(-h.A, h.A, 81); w = np.array(wl); B = w.max(); L = float(np.abs(a[w > .05]).max()) + .06; k = np.abs(a) < L * .97; P = np.linspace(1.6, 5, 69); return [round(float(B), 3), round(L, 3), round(float(P[np.argmin([((B * (1 - np.abs(a[k] / L) ** p) - w[k]) ** 2).sum() for p in P])]), 2)]
STAIR = .32
STEP = {'karve2': .14, 'skeid': .42, 'knarr': .30}          # a low stage for the helmsman where her sides stand high: he sees over them, and the tiller comes to his hand
def marks_of(h):
    """what the game asks about her (game/src/keels.gd)"""
    n = h.name; f = lambda v: [round(float(x), 3) for x in v]; D = {}; ao_ = -h.A * (.76 if n != 'skeid' else .80); oar = h.at(ao_, 1.0, .02, -1) + V(-.10 * h.stem_k, 0, -.02)
    D['L'], D['B'], D['draft'], D['D'], D['rows'] = h.L, h.B, h.draft, h.D, h.rows; wl = [h.wide(a, 0.0, 0.0) for a in np.linspace(-h.A, h.A, 81)]; D['wl'] = waterline(h, wl)
    # her side at every half metre: how far along, half her breadth at the deck and at the rail, the rail's height, the deck's
    st = np.linspace(-h.A * .93, h.A * .93, int(h.L / .4)); D['side'] = [f((a, max(0, h.wide(a, h.deckz(a) + .02, -.06)), h.at(a, 1.0)[0], h.at(a, 1.0)[2], h.deckz(a), h.keelz(a, a >= 0))) for a in st]
    D['oars'] = [dict(port=f(q['port']), seat=f(q['seat']), foot=round(float(q['foot']), 3), side=q['side'], hole=bool(h.ports)) for q in h.seats]
    D['stem'] = [f((0, h.A + .045 * h.stem, h.zb)), f((0, -h.A - .045 * h.stem, h.zs))]; D['stemk'] = h.stem; D['oar'] = f(oar); a = ao_ + (.02 if n != 'faering' else .25); zst = h.deckz(a)
    D['helm'] = f((oar[0] + .95 * h.stem_k + (.24 if n != 'faering' else .10), ao_ + .16 * h.stem_k, zst)); D['bow'] = f((0, h.A * .62, h.deckz(h.A * .62))); up = STEP.get(n, 0); D['helm'][2] = round(D['helm'][2] + up, 3); D['step'] = [D['helm'][0], D['helm'][1], .46, .50, D['helm'][2]] if up else []; D['mast'] = f((0, h.ma, h.deckz(h.ma) - .05)); D['masth'], D['yard'], D['sail'], D['foot'] = h.masth, h.yard, h.sail, h.foot
    c = []; [c.append(f(h.at(a, .93, -.05, s))) for a in (-h.A * .42, -h.A * .62) for s in (1, -1)]; D['cleats'] = c          # the sheets', then the braces'
    D['shrouds'] = [f(h.at(h.ma - .15 - .42 * j * (1 if h.L > 8 else .6), 1.0, .02, s)) for j in range(2 if n == 'faering' else 3 if h.L < 16 else 4) for s in (1, -1)]; D['lantern'] = f((.10, -h.A * .90 + .06, h.at(-h.A * .90, 1.0)[2] + (.34 if n == 'faering' else .50))); D['decks'] = [f(q) for q in h.decks]; D['stairs'] = [f((a, s * STAIR, z, up)) for a, s, z, up in h.stairs]
    D['props'] = [f(h.at(a, .50, h.th * 2, 1)) for a in np.linspace(-h.kf * .86, h.kf * .86, max(2, int(h.L / 3.4)))]
    # great loot: the free deck along her middle; in the knarr all of her hold
    zs = [a for a in np.arange(-h.A * .55, h.A * .55, .95) if abs(a - h.ma) > .8]; D['hold'] = [f((x, a, h.deckz(a))) for a in zs for x in (([-1.1, 0, 1.1] if h.deckz(a) < -.2 else []) if n == 'knarr' else [0.0] if h.L > 8 else [])]; D['hold'] = [q for q in D['hold'] if not any(abs(q[0]) < .9 and 0 < (q[1] - a) * s < 1.1 for a, s, z, up in h.stairs)]; D['hold'] = D['hold'] or [f((0, 1.9 if n == 'faering' else -1.2, h.zd))]
    h.marks = D; return D

def shields(h, near):
    """one to each oar, over the rail and lapped a little, bound to it; and between them where the rooms are wide"""
    exec(_head('karve_looks.py', "RS, AT = .36", "if want('railShields')"), globals()); L, A, B = [], [], []; globals()['RS'] = {'faering': .27, 'karve': .37, 'karve2': .40, 'snekke': .39, 'skeid': .42, 'knarr': .40}[h.name]
    a0, a1 = min(q['port'][1] for q in h.seats), max(q['port'][1] for q in h.seats); step = {'faering': .62, 'karve': .62, 'karve2': .66, 'snekke': .64, 'skeid': .66, 'knarr': .70}[h.name]; a0, a1 = max(min(a0 - .2, -h.A * .50), h.marks['oar'][1] + .62), max(a1 + .2, h.A * (.52 if h.name != 'faering' else .40)); n = int((a1 - a0) / step) + 1
    for s in (-1, 1):
        for i in range(n):
            a = a0 + (a1 - a0) * i / (n - 1); p = h.at(a, 1.0, h.th, s); u = unit(p - h.at(a, .80, h.th, s) + V(0, 0, .25)); d = unit(h.at(a + .05, 1.0, 0, s) - h.at(a - .05, 1.0, 0, s)); o = np.cross(d, u); o = unit(o * (1 if o[0] * s > 0 else -1)); c = p + o * (.045 + .012 * (i % 2)) + V(0, 0, .03)
            if near: shield(B_(c), B_(unit(o + d * .10)), B_(u), i + (30 if s > 0 else 0), L, (A, B)[i % 2]); L += [cord([B_(p + o * .02 + V(0, k, .06)), B_(p + V(-.03 * s, k, .055)), B_(p + V(-.045 * s, k, -.05))], .007, HEMP, sides=4) for k in (-.03, .03)]
            else:
                Z = B_(unit(o)); X = unit(np.cross(B_(u), Z)); Y = np.cross(Z, X); g = np.arange(10) / 10 * TAU; rim = B_(c) + (X[None] * np.cos(g)[:, None] + Y[None] * np.sin(g)[:, None]) * RS; q = Skin(np.concatenate([[B_(c) + Z * .05], rim + Z * .03]), [(0, 1 + k, 1 + (k + 1) % 10) for k in range(10)]); q.n = np.tile(Z, (11, 1)); q.c = np.full((11, 3), .86); (A, B)[i % 2].append(q); w = Skin(rim.copy() , [(0, k + 1, k) for k in range(1, 9)]); w.n = np.tile(-Z, (10, 1)); w.c = np.tile(hx('#a9794c'), (10, 1)); L.append(w)
    return join([mark(join(L), PAINT), mark(join(A), PAINT, PA), mark(join(B), PAINT, PB)])

def tent(h, near):
    """a voyager's: a tent on her foredeck between two pairs of carved boards, as Gokstad's, and a pot on its chain over a hearth stone"""
    L = []; R = np.random.RandomState(11); n = h.name; k = min(1.0, .62 + h.L / 40) if n != 'faering' else .60; a0, a1 = (h.A * .46, h.A * .46 + 2.2 * k) if n != 'faering' else (.95, 2.25); z = h.deckz(a0 + .3); H = 1.75 * k; w = min(1.15 * k, h.wide(a1, z + .1, -.12) + .12)
    for a in (a0, a1):
        for s in (-1, 1):
            f_, t_ = V(s * w, a, z), V(-s * .20 * k, a, z + H + .30 * k); L.append(slat(B_(f_ + V(0, .02 * s, 0)), B_(t_ + V(0, .02 * s, 0)), .13 * k, .030, up=(0, 1, 0), c=WOOD, R=R, seg=3, under=True)); L.append(ball(B_(t_ + V(-s * .05, .02 * s, .05)), (.10 * k, .035, .07 * k), 3, hx('#8a6845'), 8, 6, 0, 0))
        L.append(slat(B_((-w * .95, a, z + .06)), B_((w * .95, a, z + .06)), .10, .035, c=WOOD, R=R))
    L.append(tube([B_(V(0, a0 - .16, z + H)), B_(V(0, a1 + .16, z + H))], [.030], 7, 4, hx('#8a6845')))
    m = 14 if near else 7
    for s in (-1, 1):          # the cloth: broad stripes of undyed and brown wool, hanging a little
        X = np.linspace(0, 1, 7); A = np.linspace(a0 + .03, a1 - .03, m + 1); P = np.array([[V(s * (.02 + (w - .06) * x), a, z + .05 + (H + .02 - .05) * (1 - x) - .10 * k * math.sin(math.pi * x) * (.75 + .25 * math.sin(a * 9))) for x in X] for a in A]); N = np.cross(np.gradient(P, axis=0), np.gradient(P, axis=1)); N /= np.linalg.norm(N, axis=-1, keepdims=True) + 1e-9; N *= np.sign(N[..., 2:3] + 1e-9)
        C = np.where((np.arange(m + 1) // 2 % 2 == 0)[:, None, None], hx('#cdbf9f'), hx('#7d6248')) * np.ones((m + 1, 7, 3)); L.append(net(B_(P), B_(N), C)); L.append(net(B_(P - N * .006), B_(-N), C * .62))
    if n != 'faering':
        a = h.ma + 1.25; zz = h.deckz(a); L.append(cobble(B_(V(0, a, zz + .05)), (.36, .30, .07), 7, ['#8b8780'], 14, 8, 2)); L += [tube([B_(V(.42 * math.cos(q), a + .42 * math.sin(q), zz)), B_(V(.02 * math.cos(q), a + .02 * math.sin(q), zz + 1.05))], [.016, .013], 6, 3, hx(IRONC)) for q in (.4, 2.5, 4.6)]; L.append(cord([B_(V(0, a, zz + 1.03)), B_(V(0, a, zz + .55))], .008, IRONC, sides=4)); L.append(pot(B_(V(0, a, zz + .26)), .17, [(.01, 0), (.55, .06), (.95, .5), (1, 1.0), (.90, 1.45), (.98, 1.6), (.86, 1.58), (.80, 1.3), (.01, 1.2)], '#46413e'))
    return L
def rack(h, near):
    """a raider's: spears and axes ready in a frame before the mast, and a gilded vane on a staff in her bow"""
    L = []; R = np.random.RandomState(12); a = h.ma + (.62 if h.name != 'faering' else .30); z = h.deckz(a); k = 1.0 if h.name != 'faering' else .6; w = .62 * k; n = 7 if h.name != 'faering' else 4
    for x in (-w, w): L.append(timb([B_(V(x, a, z)), B_(V(x, a, z + 1.02 * k))], [.032, .030], [.032, .030], Y_, '#7d6145', 5))
    for y in (.30, .95): L.append(slat(B_((-w - .05, a, z + y * k)), B_((w + .05, a, z + y * k)), .08, .035, c=WOOD, R=R))
    for i in range(n):
        x = lerp(-w * .86, w * .86, i / (n - 1)); e = R.uniform(-.03, .03); top = 2.05 * k + R.uniform(-.1, .1); L.append(tube([B_(V(x, a - .05, z + .03)), B_(V(x + e, a - .02, z + top))], [.013, .012], 6, 3, hx(['#9a7b55', '#8a6845'][i % 2])))
        if near: q = V(x + e, a - .02, z + top); L.append(slat(B_(q), B_(q + V(0, 0, .24)), .052, .012, up=(0, 1, 0), c=['#9aa0a4'], R=R, taper=.12)); L.append(tube([B_(q - V(0, 0, .09)), B_(q + V(0, 0, .02))], [.018, .013], 6, 2, hx('#7d8488')))
    if near:
        for i in (0, 1): x = (-.30, .28)[i] * k; q = V(x, a + .06, z + .50 * k); L.append(tube([B_(q), B_(q + V(.03, .01, .52 * k))], [.015, .013], 6, 3, hx('#8a6845'))); L.append(slat(B_(q + V(.03, .01, .50 * k)), B_(q + V(.17, .01, .47 * k)), .13, .016, up=(0, 1, 0), c=['#868c90'], R=R, taper=1.5))
    a = h.A * (.80 if h.name != 'faering' else .74); q = V(0, a, h.at(a, 1.0)[2] - .15); t = q + V(0, .05, 1.25 * k + .1); L.append(tube([B_(q - V(0, 0, .35)), B_(t)], [.020, .016], 7, 3, hx('#7d6145')))
    P = [t + V(0, -.02, -.02), t + V(0, -.50 * k, -.02), t + V(0, -.44 * k, -.20 * k), t + V(0, -.25 * k, -.36 * k), t + V(0, -.02, -.46 * k)]
    for s in (-1, 1): f = Skin(np.array([B_(p + V(s * .005, 0, 0)) for p in P]), [(0, i, i + 1) if s > 0 else (0, i + 1, i) for i in range(1, 4)]); f.n = np.tile(B_(V(s, 0, 0)), (5, 1)); f.c = np.tile(hx('#c79a3e'), (5, 1)) * np.array([1.05, 1.12, .92, .9, 1.0])[:, None]; L.append(f)
    if near: L += [cord([B_(lerp(P[1], P[4], u) + V(0, 0, 0)), B_(lerp(P[1], P[4], u) + V(0, -.02, -.13))], .007, '#96392c', sides=4) for u in (.1, .35, .6, .85)]; L.append(ball(B_(t + V(0, 0, .03)), (.03, .03, .03), 3, hx('#c79a3e'), 8, 6, 0, 0))
    return L
def hurdles(h, near):
    """a cargo ship's: wattle hurdles round her hold, and lashings ready on their pins"""
    L = []; R = np.random.RandomState(13); f = h.name == 'faering'; a0, a1 = (h.ma + .75, h.A * .62) if f else (h.ma - h.L * .15, h.ma + h.L * .15); hh = .42 if f else .62
    for s in (-1, 1):
        z = h.deckz((a0 + a1) / 2); x = min(h.wide(a0, z + .05, -.10), h.wide(a1, z + .05, -.10)) * (.80 if h.name in ('karve', 'faering') else .34 if h.name in ('snekke', 'skeid', 'karve2') else .92); n = max(3, int((a1 - a0) / .34)); T = np.linspace(a0, a1, n)
        for a in T: L.append(tube([B_(V(s * x, a, z)), B_(V(s * x, a, z + hh + R.uniform(-.02, .05)))], [.017, .013], 6, 2, hx('#7a6048')))
        for j in range(int(hh / (.055 if near else .11))): y = z + .05 + j * (.055 if near else .11); L.append(tube([B_(V(s * x + .020 * (1 if (i + j) % 2 else -1), a, y + R.uniform(-.006, .006))) for i, a in enumerate(T)], [.013 if near else .024], 5, n * (3 if near else 1), hx(['#94784f', '#866b46', '#a38658'][R.randint(3)])))
        if near: L += [ring(B_(V(s * x, a, z + hh - .10)), .07, .012, HEMP, X_, 5, 14) for a in (T[1], T[-2])]
    return L

def make(name):
    h = lay_out(name); marks_of(h); out = []
    for near in (True, False):
        L = strakes(h, near, h.ports) + backbone(h, near) + ribs(h, near) + rail(h, near) + deck(h, near) + dress(h, near); s = join(L); s.w[:] = 0; ao(s, max(.05, h.L / 260), .55, None); out.append(s)
    O.add('ship_' + name + 'Hull', *out); q = [shields(h, k) for k in (True, False)]
    for s in q: s.w[:] = 0; ao(s, .05, .45, None)
    O.add('ship_' + name + 'Shields', *q)
    for part, f in (('Mast', mast), ('Yard', yard)):
        q = [join(f(h, k)) for k in (True, False)]
        for s in q: s.w[:] = 0; mark(s, 1 / 32) if part == 'Yard' else None
        O.add('ship_' + name + part, *q)
    for part, f in (('voyager', tent), ('raider', rack), ('cargo', hurdles)):
        q = [join(f(h, k)) for k in (True, False)]
        for s in q: s.w[:] = 0; ao(s, .05, .4, None); mark(s, 1 / 32)
        O.add('ship_' + name + 'Fit_' + part, *q)
    return h.marks

def rope(P, r, seg=None, c=ROPE): return tube([B_(np.array(p, float)) for p in P], [r], 5, seg or max(2, len(P) * 3), hx(c))
def mast(h, near):
    """the mast with its top, shrouds with their wooden toggles, the stay to her stem; all to her own origin"""
    m = np.array(h.marks['mast']); k = h.masth / 9; H = h.masth; f = lambda z: m + V(0, 0, z); r0 = .062 + .0085 * H; L = []; top = f(H * .93)
    L.append(mark(log(B_(f(-.3)), B_(f(H)), r0, r0 * .52, ['#9a7b55', '#8e7049', '#a5865f'], None, 12 if near else 7, 14 if near else 4, .05), RIG + .16, POLE)); L.append(mark(ball(B_(f(H + .02)), (r0 * .62, r0 * .62, r0 * .5), 2, hx('#7a5a3b'), 10, 6, 0, 0), RIG + .17))
    if near:
        for z in (.30, .925): L += [mark(ring(B_(f(H * z + d)), r0 * (1.02 - .48 * z), .013, HEMP, Z_, 5, 14), RIG + .17) for d in (0, .03, .06)]
    for i, q in enumerate(h.marks['shrouds']):
        q = np.array(q); d = unit(top - q); e = q + d * .62; o = RIG + .24 + .04 * (i // 2); L.append(mark(rope([top, e] if not near else [top, lerp(top, e, .5) + V(0, 0, -.03 * k), e], .011 + .003 * k), o))
        if near:
            L.append(mark(rope([e, e + d * -.30 + V(.012, .012, 0), q], .009), o)); L.append(mark(rope([e, e + d * -.30 - V(.012, .012, 0), q - V(0, 0, .06)], .009), o)); L.append(mark(slat(B_(e + d * .16), B_(e - d * .10), .055, .022, up=(1, 0, .2), c=['#7a5a3b']), o))
    s = np.array(h.marks['stem'][0]) - V(0, .10 * h.stem, .30 * h.stem); L.append(mark(rope([top, s] if not near else [top, lerp(top, s, .5) + V(0, 0, -.10 * k), s], .012 + .003 * k), RIG + .36)); s2 = np.array(h.marks['stem'][1]) + V(0, .14, -.24 * h.stem)
    L.append(mark(rope([top, s2] if not near else [top, lerp(top, s2, .5) + V(0, 0, -.12 * k), s2], .010 + .002 * k), RIG + .36)); return L
def yard(h, near):
    """the spar the sail hangs from, thickest at the mast, bound to it with a parrel of wood; its middle the origin, forward of the mast"""
    w = h.yard + .22; k = h.masth / 9; r = .040 + .008 * h.masth; n = 9; P = [B_(V(x, 0, .10 * k * (1 - (x / w) ** 2) - .06 * k)) for x in np.linspace(-w, w, n)]; L = [tube(P, [r * .45, r * .8, r, r * .8, r * .45], 9 if near else 6, 22 if near else 6, hx('#9a7b55'))]
    if near:
        L += [ring(B_(V(x, 0, .10 * k * (1 - (x / w) ** 2) - .06 * k)), r * (1.25 - .45 * abs(x) / w), .008, HEMP, X_, 4, 12) for x in np.linspace(-h.yard, h.yard, int(h.yard * 5))]; L.append(tube([B_(V(-r * 1.6, -.02, .02)), B_(V(-r * 2.6, -.20, .0)), B_(V(0, -.36 - r, -.02)), B_(V(r * 2.6, -.20, 0)), B_(V(r * 1.6, -.02, .02))], [.022], 6, 16, hx('#6f553c')))
    return L
def steer(near):
    """the steering oar on her starboard quarter: it turns on a boss, held by a withy; the origin is where it turns, at the rail; the tiller comes in over the side toward him"""
    f = lambda x, a, z: B_(V(x, a, z)); L = [tube([f(.0, .02, .24), f(0, 0, .05), f(-.02, -.05, -.7), f(-.02, -.10, -1.15)], [.044, .050, .052, .050], 9, 10, hx('#8a6845'))]; T = np.linspace(0, 1, 9); front = lerp(.05, .10, T ** 1.5); back = -.13 - .34 * np.sin(np.clip(T * 1.18, 0, 1) * math.pi * .62) + .16 * ss(.86, 1.0, T); z = -.86 - 1.30 * T; th = lerp(.044, .012, T); rows = []
    for i in range(9): rows.append([(-.02 + s_ * th[i] * w, lerp(front[i], back[i], q) - .06, z[i]) for s_, q, w in ((1, 0, .25), (1, .22, 1), (1, .7, .8), (1, 1, .15), (-1, 1, .15), (-1, .7, .8), (-1, .22, 1), (-1, 0, .25))])
    P = B_(np.array(rows)); a = np.array([[i * 8 + j, i * 8 + (j + 1) % 8, i * 8 + 8 + (j + 1) % 8, i * 8 + 8 + j] for i in range(8) for j in range(8)]); fc = np.concatenate([a[:, [0, 1, 2]], a[:, [0, 2, 3]], [[64, 64 + j, 65 + j] for j in range(1, 7)], [[0, j + 1, j] for j in range(1, 7)]]); s = Skin(P.reshape(-1, 3), fc); s.normals(); c = P.reshape(-1, 3).mean(0)
    if ((s.p - c) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.tile(hx('#86663f'), (len(s.p), 1)) * (.84 + .3 * noise(s.p[:, 1] * 14, s.p[:, 2] * 1.6, 1))[:, None]; L.append(s)
    L.append(tube([f(-.02, .02, .17), f(.24, .06, .19), f(.58, .11, .185), f(.95, .16, .16)], [.026, .024, .021, .024], 8, 10, hx('#7a5a3b'))); L.append(ball(f(.98, .165, .158), (.034, .034, .034), 4, hx('#7a5a3b'), 10, 6, 0, 0))
    if near: L += [ring(f(0, 0, zz), .056, .011, '#5f4a34', Z_, 5, 14) for zz in (.02, .05, -.03)]
    return L
def oar(near):
    """a rower's oar: the origin where it lies in its hole; the loom inboard (along -z in the game), the blade out along +z, its flat upright"""
    f = lambda x, a, z: B_(V(x, a, z)); r = 9 if near else 5; L = [tube([f(0, -1.02, 0), f(0, -.80, 0), f(0, -.78, 0), f(0, .4, 0), f(0, 2.4, 0), f(0, 3.0, 0)], [.019, .019, .031, .034, .028, .022], r, 18 if near else 6, hx('#a98a5f'))]; T = np.linspace(0, 1, 8); w = .022 + .058 * np.sin(np.clip(T * 1.25, 0, 1) * math.pi / 2) - .012 * ss(.9, 1, T); rows = [[(s_ * .012 * k, 2.85 + 1.15 * t, q * w[i]) for s_, q, k in ((1, 1, .3), (1, 0, 1), (1, -1, .3), (-1, -1, .3), (-1, 0, 1), (-1, 1, .3))] for i, t in enumerate(T)]
    P = B_(np.array(rows)); a = np.array([[i * 6 + j, i * 6 + (j + 1) % 6, i * 6 + 6 + (j + 1) % 6, i * 6 + 6 + j] for i in range(7) for j in range(6)]); s = Skin(P.reshape(-1, 3), np.concatenate([a[:, [0, 1, 2]], a[:, [0, 2, 3]], [[42, 42 + j, 43 + j] for j in range(1, 5)]])); s.normals()
    if ((s.p - s.p.mean(0)) * s.n * [1, 0, 1]).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.tile(hx('#b3946a'), (len(s.p), 1)); L.append(s)
    if near: L += [ring(f(0, a, 0), .036, .007, '#6b4a34', Y_, 4, 10) for a in (-.05, .0, .05)]
    return L

ROOT = os.path.dirname(os.path.dirname(HERE)); FILE = STEM + '_marks.json'; M = json.load(open(FILE)) if os.path.exists(FILE) else {}
for name in SHIPS:
    if want(name): M[name] = make(name)
def line(near): return [tube([V(0, 0, 0), V(0, -1, 0)], [1.0], 5 if near else 3, 1, hx(ROPE))]          # a rope from one place to another: the game draws it out (Vessel._line)
def roll(near):
    """the sail furled along its yard: one long lumpy roll, tied at every arm's length; white, tinted in the game. Half its length and its thickness are 1"""
    T = np.linspace(0, 1, 25); P = [V(lerp(-1, 1, t), 0, 0) for t in T]; f = lambda t, A: .10 * np.sin(A * 3 + t * 40) * .5 + .16 * (noise(np.cos(A) * 1.5, np.sin(A) * 1.5, t * 14) - .5) - .22 * np.exp(-(((t * 9) % 1 - .5) / .10) ** 2); c = lambda t, A, p: np.ones((len(p), 3)) * (.92 * (.72 + .5 * noise(np.cos(A) * 2, np.sin(A) * 2, t * 26)) * (1 - .45 * np.exp(-(((t * 9) % 1 - .5) / .05) ** 2)))[:, None]
    return [tube(P, [.35, .95, 1, 1, 1, 1, 1, .95, .35], 12 if near else 6, 60 if near else 18, c, f)]
for name, f in (('shipSteer', steer), ('shipOar', oar), ('shipLine', line), ('shipRoll', roll)):
    if want(name):
        q = [join(f(k)) for k in (True, False)]
        for s in q: s.w[:] = 0; ao(s, .04, .4, None) if name in ('shipSteer', 'shipOar') else None; mark(s, 1 / 32, POLE if name == 'shipSteer' else OWN)
        O.add(name, *q)
json.dump(M, open(FILE, 'w'), separators=(',', ':'))
O.save()
