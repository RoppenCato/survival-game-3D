"""What gives the town's houses their depth (Floyd, for Angus, GD, 2026-12-31), on top of city.py: roofs whose foot is bent out over the wall, thick soft eaves, reed laid in ragged courses, painted boards at the gables with the
ends of the beams under them, timbers sawn crooked, plants that climb. Robin, 2026-12-31, of the houses one builds: "Yeah this looks so much better": the town is of the same family, richer and older. The shades are measured against
game/src/shades.gd (`IS`). A face is a map at(a, b, h) as in city.py: a to the right, b up, h out."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city import *
from lines import slivers
# --- the shades. Whoever is in the shade under this sky is lit by grass and sea: a wall's own hue must be under 38 or it turns green there (measured 2026-12-31: '#d9cba8', hue 43, came out as 48 in the sun and 57 in the shade)
ROOFS = dict(       # each covering in three shades
    shake=dict(brown=['#84664b', '#76593f', '#937457', '#6b5039', '#8b6d52', '#a08263'], grey=['#8f8175', '#7e7166', '#9d9084', '#73665b', '#8a7a6b', '#a59789'], tar=['#5d4b3f', '#524136', '#6a5749', '#493a30', '#655246', '#735f50']),
    tile=dict(red=['#b0593c', '#a24d33', '#bd6a4a', '#95442e', '#b4623f', '#c57a56'], brown=['#94523a', '#874732', '#a26146', '#7a3f2d', '#9a5a40', '#ac7052'], pale=['#bf7a55', '#b26c49', '#cb8a65', '#a56040', '#c08259', '#d29a74']),
    thatch=dict(old=['#9b7f5e', '#8a7052', '#ad9170', '#776048'], new=['#b98f5c', '#a87f4e', '#c8a16c', '#936d40'], grey=['#8f7e69', '#80705c', '#a08f78', '#6d5e4d']),
    turf=dict(green=None), board=dict(grey=None))
BOARD = dict(red=['#73402f', '#69392a', '#7d4835'], tar=['#4a3729', '#433124', '#523d2e'], ochre=['#a5753d', '#996b36', '#b08047'], blue=['#51606a', '#495761', '#5a6a74'], white=['#d2c2a4', '#c7b698', '#dccdb0'], oak=['#8a6b4c', '#7d6043', '#977757'], green=['#5d6650', '#545c48', '#676f58'])
CARVED = dict(red='#b9775a', tar='#a5814f', ochre='#dcb97c', blue='#a9b4b6', white='#a4553c', oak='#c39d6b', green='#b3aa7c')          # what is cut into them, paler than the board
WALLT = dict(frame=['#543b29', '#4b3424', '#5f4430', '#452f20'], tar=['#43332a', '#3b2c24', '#4d3b30', '#35271f'], rust=['#6b3f2e', '#613728', '#754836', '#583124'], oak=['#7a5d42', '#6d5239', '#87694c', '#624932'], pale=['#93785b', '#866c50', '#a08567', '#796147'])          # timbers of a frame
# --- a roof's side
def bent(half, y0, y1, eave, rise, over, s, kick=.45, ends=None):
    """one side of a roof whose ridge runs along y: straight from the wall's top up to the ridge, and over the wall it bends out by `kick` (radians, at its tip). at(t, b, h): t across, 0 to 1, b up it from its tip, h out of it; and how long it is.
    ends(q): from which y to which it reaches at q, metres up from the wall's top, where it is not a plain oblong"""
    S = math.hypot(half, rise); a0 = math.atan2(rise, half); q = np.linspace(-over, 0, 25); ang = a0 - kick * (-q / over) ** .8; d = over / 24; mid = (ang[1:] + ang[:-1]) / 2
    dx = np.concatenate([np.cumsum((np.cos(mid) * d)[::-1])[::-1], [0]]); dz = np.concatenate([np.cumsum((np.sin(mid) * d)[::-1])[::-1], [0]])
    def at(t, b, h):
        t, b, h = np.broadcast_arrays(np.asarray(t, float), np.asarray(b, float) - over, np.asarray(h, float)); n = b < 0; k = np.where(n, np.interp(b, q, ang), a0); X = np.where(n, half + np.interp(b, q, dx), half - b * math.cos(a0)); Z = np.where(n, eave - np.interp(b, q, dz), eave + b * math.sin(a0)); b_ = b + over * (b < -over) * 0
        f = np.minimum(0, b + over); X, Z = X - f * np.cos(ang[0]), Z + f * np.sin(ang[0])          # past its tip it goes on as it was going
        e0, e1 = ends(b) if ends else (y0, y1); yy = e0 + (e1 - e0) * t if s > 0 else e1 + (e0 - e1) * t
        return np.stack([s * (X + h * np.sin(k)), yy, Z + h * np.cos(k)], -1)
    at.tip = (half + dx[0], eave - dz[0]); return at, S + over
def strip(P, N, c, seed=0, tone=.10, ends_=None, every=1):
    """a sheet through rows of points P [m, n, 3], each row with its own way of looking N [m, 3 or n, 3]; a row twice makes an edge. every=2: each two columns are a slip by themselves, joined to nothing"""
    m, n = P.shape[:2]; i, k = np.meshgrid(np.arange(m - 1), np.arange(0, n - 1, every), indexing='ij'); a = (i * n + k).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + 1, a + n + 1], 1), np.stack([a, a + n + 1, a + n], 1)])); s.n = np.broadcast_to(N[:, None] if np.ndim(N) == 2 else N, P.shape).reshape(-1, 3).copy()
    v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); s.f = s.f[np.linalg.norm(v, axis=1) > 1e-9]; v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); bad = (v * s.n[s.f].mean(1)).sum(1) < 0; s.f[bad] = s.f[bad][:, ::-1]
    c = np.asarray(c, float); s.c = np.clip(np.broadcast_to(c if c.ndim > 1 else c[None, None], P.shape).reshape(-1, 3) * (1 + tone * 2 * (noise(s.p[:, 0] * 5 + seed, s.p[:, 1] * 5, s.p[:, 2] * 5) - .5))[:, None], 0, 1); return s
def swept(at, P, w, h0, h1, pal, seed=0, step=.22, ch=.014, grain=2.2, caps=True, wave=None, back=None):
    """a timber sawn along the line P (a, b of a face), w broad, from h0 to h1 out of it: its front, its two sides and its ends. It may be bent as a knee is. wave(l): how much its lower edge is cut into, by the way along it"""
    P = np.array(P, float); L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))]); n = max(len(P), 2 if far_() and len(P) == 2 else int(L[-1] / step) + 1); n = max(2, n // 2) if far_() else n; T = np.linspace(0, L[-1], n); Q = np.stack([np.interp(T, L, P[:, i]) for i in (0, 1)], 1); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1)[:, None] + 1e-9; S = np.stack([D[:, 1], -D[:, 0]], 1); W = np.broadcast_to(np.interp(T / L[-1], np.linspace(0, 1, len(w)), w) if isinstance(w, (list, tuple)) else w, (n,)) / 2; R = rs(seed + 5); lo = W - (wave(T) if wave is not None else 0)
    if not far_(): W = W * (1 + .035 * (noise(T * 2.1 + seed, T * 0) - .5) * 2)
    e = 0 if far_() else ch; J = [(-1, h0, 'l'), (-1, h1 - e, 'l'), (-1, h1 - e, 'c'), (-1, h1, 'c'), (-1, h1, 'f'), (1, h1, 'f'), (1, h1, 'd'), (1, h1 - e, 'd'), (1, h1 - e, 'r'), (1, h0, 'r')] if not far_() else [(-1, h0, 'l'), (-1, h1, 'l'), (-1, h1, 'f'), (1, h1, 'f'), (1, h1, 'r'), (1, h0, 'r')]
    m = Q[n // 2]; p0 = at(np.array([m[0]]), np.array([m[1]]), np.array([0.]))[0]; A = unit(at(np.array([m[0] + .02]), np.array([m[1]]), np.array([0.]))[0] - p0); B = unit(at(np.array([m[0]]), np.array([m[1] + .02]), np.array([0.]))[0] - p0); N = unit(at(np.array([m[0]]), np.array([m[1]]), np.array([.02]))[0] - p0); c = hx(pal[R.randint(len(pal))]) * R.uniform(.90, 1.10); rows, nn, cc = [], [], []; g = .88 + .26 * noise(T * 1.1 + seed, T * 0 + 3)
    for sg, h, k in J:
        o = (W if sg < 0 else lo) - (e if k in 'cfd' and h == h1 and not far_() else 0); q = Q + S * (sg * o)[:, None]; rows.append(at(q[:, 0], q[:, 1], np.full(n, h))); s_ = A[None] * S[:, :1] * sg + B[None] * S[:, 1:] * sg; nn.append({'f': np.tile(N, (n, 1)), 'l': s_, 'r': s_, 'c': unit_(s_ * .6 + N), 'd': unit_(s_ * .6 + N)}[k]); up = (s_ @ Z__)[:, None]; cc.append(np.clip(c * {'f': 1.0, 'c': 1.13, 'd': 1.10, 'l': .90, 'r': .90}[k] * (1 + (.10 * up if k in 'lr' else 0)) * g[:, None], 0, 1))
    O_ = [strip(np.stack(rows), np.stack(nn), np.stack(cc), seed, .06)]
    if back or back is None and h0 < -.03: O_.append(strip(np.stack([rows[0], rows[-1]]), np.tile(-N, (2, 1)), np.stack([np.clip(c * .86 * g[:, None], 0, 1)] * 2), seed, .06))          # what one sees from behind it as well
    if caps:
        for i, sg in ((0, -1), (-1, 1)): q = [r[i] for r in rows if True]; q = [q[0], q[1], q[4 if not far_() else 2], q[5 if not far_() else 3], q[-1]]; s = Skin(np.array(q), [(0, 1, 2), (0, 2, 3), (0, 3, 4)]); d = unit((A * D[i, 0] + B * D[i, 1]) * sg); s.n = np.tile(d, (5, 1)); v = np.cross(s.p[1] - s.p[0], s.p[2] - s.p[0]); s.f = s.f[:, ::-1] if v @ d < 0 else s.f; s.c = np.tile(np.clip(c * 1.16, 0, 1), (5, 1)); O_.append(s)
    if grain and not far_():          # the ink of the grain along its front
        for _ in range(int(L[-1] * grain + R.rand())):
            l0 = R.uniform(0, .8); l1 = min(1., l0 + R.uniform(.12, .5)); t = np.linspace(l0, l1, 7) * L[-1]; o = R.uniform(-.7, .7); q = np.stack([np.interp(t, T, Q[:, i]) for i in (0, 1)], 1) + np.stack([np.interp(t, T, S[:, i]) for i in (0, 1)], 1) * (np.interp(t, T, W) * o)[:, None]; O_.append(ribbon(at(q[:, 0], q[:, 1], np.full(7, h1 + .0015)), .003, np.array([.0006, .002, .0032, .0036, .003, .002, .0006]), hexd(c * R.uniform(.45, .68)), N))
    return join(O_)
Z__ = V(0, 0, 1)
def unit_(v): return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
def hexd(c): return '#%02x%02x%02x' % tuple(int(np.clip(v, 0, 1) * 255) for v in c)
def arc_(a, b, bow, n=7):
    """a line from a to b that swings out by bow to its right, as a knee does"""
    a, b = np.array(a, float), np.array(b, float); t = np.linspace(0, 1, n)[:, None]; d = b - a; s = np.array([d[1], -d[0]]) / (np.hypot(*d) + 1e-9); return a + d * t + s * bow * 4 * t * (1 - t)
def lip(at, W, lo, hi, pal, seed, b=0.0):
    """the blunt edge a roof ends in at its foot, from lo to hi over its line: boards laid double, shadowed below"""
    n = max(2, int(W / .5)) if not far_() else 2; t = np.linspace(0, 1, n); P = np.stack([at(t, t * 0 + b + .10, t * 0 + lo), at(t, t * 0 + b, t * 0 + lo), at(t, t * 0 + b, t * 0 + lo), at(t, t * 0 + b - .015, t * 0 + hi)]); f = at(np.array([.5]), np.array([b - .1]), np.array([0.]))[0] - at(np.array([.5]), np.array([b]), np.array([0.]))[0]; f = unit(f); d = -unit(at(np.array([.5]), np.array([b]), np.array([.1]))[0] - at(np.array([.5]), np.array([b]), np.array([0.]))[0]); c = hx(pal[0]); return strip(P, np.stack([d, d, f, f]), np.stack([np.tile(c * k, (n, 1)) for k in (.40, .5, .62, .92)]), seed)
def verge(at, b0, b1, t, o, lo, hi, kind, seed, thick=.055, plait=True, wave=True, out=0.0):
    """the board that closes a gable, along a roof's edge from b0 to b1, from lo to hi over the roof's line; o: the way out of the gable (+1 or -1 along y). A plait is cut along it, paler, and its lower edge is worked"""
    F = lambda a, b, h: at(t, a, b) + V(0, o, 0) * np.asarray(h, float)[..., None]; n = 12 if not far_() else 4; b = np.linspace(b0, b1, n); m = (lo + hi) / 2; L = [swept(F, np.stack([b, b * 0 + m], 1) if True else None, hi - lo, out, out + thick, BOARD[kind], seed, .20, .010, 1.6, back=True)]
    if plait and not far_():
        l = b1 - b0 - .16; k = np.linspace(0, l, int(l * 16)); a = .24 * (hi - lo); f = 2 * math.pi / .34
        for sg in (1, -1): L.append(ribbon(F(b0 + .08 + k, m + sg * a * np.sin(k * f), k * 0 + out + thick + .003), .020, np.full(len(k), .006), CARVED[kind], V(0, o, 0)))
        for z in (lo + .025, hi - .025): L.append(ribbon(F(np.linspace(b0 + .04, b1 - .04, n), np.full(n, z), np.full(n, out + thick + .002)), .012, np.full(n, .003), CARVED[kind], V(0, o, 0)))
    return join(L)
def strawed(s, seed, dense=None, down=None):
    """the straws themselves, thin lines down a thatched slope, dark and light: without them a roof is a cloth spread over a house (Robin, 2026-12-31: "Theres like no texture to it")"""
    s.normals(); g = np.linalg.norm(np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]), axis=1).sum() / 2; dense = dense or np.clip(52 * (60 / g) ** .4, 52, 125); way = lambda p, N: (V(0, 0, -1) if down is None else down) + N * 0
    return [q for q in (slivers(s, int(g * dense * k), way, l, w, sh, seed + i, light=li, lift=.004) for i, (k, l, w, sh, li) in enumerate(((.55, (.16, .52), (.006, .014), (.62, .80), .45), (.45, (.07, .22), (.008, .020), (.70, .86), .55)))) if q is not None]
def wisps(a, b, seed, w=.050, v=1):
    """straw or reed lies in wisps, each with a shade and a cut end of its own: their two edges, side by side from a to b [2 n], and by wisp the shade of either edge and how far it stands out at its cut end. Sharp edges between shades make straw of a slope; strokes strewn over a smooth one are crumbs on dough"""
    R = rs(seed); n = max(2, int((b - a) / w)); q = .3 + R.gamma(2.2, .34, n); q[[0, -1]] = .45; e = np.concatenate([[0], np.cumsum(q)]); e = a + (b - a) * e / e[-1]; far = w > .1; v = .55 if far else v; k = 1 + v * (R.uniform(.80, 1.13, n) * np.where(R.rand(n) < .12, .82, 1) - 1); cut = (not far) * R.uniform(-.040, .045, n)          # v: from afar they are broader, must not look like shingles, and all end alike, else pinholes of sky stand between them
    return np.stack([e[:-1], e[1:]], 1).ravel(), np.stack([k * .93, k * 1.05], 1).ravel(), (cut[:, None] + (not far) * R.uniform(-.012, .012, (n, 2))).ravel()
def astray(n, seed, by=.009):
    """how far to the side the edges of n wisps lie in one row: neighbours share theirs, so that nothing opens between them"""
    e = rs(seed).normal(0, by, n + 1); e[[0, -1]] = 0; return np.stack([e[:-1], e[1:]], 1).ravel()
def reed(at, b0, b1, W, seed, pal=None, th=.36, lay=.62, moss=.2, round_=.24, tuft=1.0, rods=(0,)):
    """reed laid thick: course over course, each with its ragged edge and the shade under it, its foot cut blunt and its sides rounded off; rods: over which courses hazel is laid and sewn crosswise"""
    R = rs(seed + 5); pal = pal or ROOFS['thatch']['new']; p = np.array([hx(c) for c in pal]); n = max(2, int(round((b1 - b0) / lay))); lay = (b1 - b0) / n; near = not far_(); r = min(round_, W * .2)
    L = []; LIP = []; US = []; BACK = []; N1 = lambda t: unit(at(np.array([t]), np.array([lay]), np.array([1.]))[0] - at(np.array([t]), np.array([lay]), np.array([0.]))[0])
    for i in range(n):
        U, own, cut = wisps(0, W, seed * 7 + i, (.045 if i else .032) * (.72 if W < 5 else 1) if near else .13, .8 if i == 0 else 1); fall = np.sqrt(np.clip(1 - (1 - np.clip(np.minimum(U, W - U) / r, 0, 1)) ** 2, 0, 1))
        b = b0 + i * lay; cut = cut * (i > 0); rag = (.10 * noise(U * 2.3 + seed, U * 0 + i * 3.1) + .02) * (.35 if i == 0 else 1); g = noise(U * .8 + seed, U * 0 + i * .7); q = noise(U * 8 + seed, U * 0 + i * 1.7); up = min(b1 + .05, b + lay * 1.18)
        J = [(.16, -.03, .34), (0., -.02, .46), (-.03, th * .35, .74), (-.02, th * .78, .92), (.05, th + .015, 1.04)] if i == 0 else [(.015, th - .11, .40), (0., th + .010, .86), (.08, th + .036, 1.06)]
        if not near: J = [(0., -.02, .46), (.02, th + .010, 1.04)] if i == 0 else [(0., th + .034, 1.01)]          # few rows a course: all roofs of the town are drawn from afar at once
        J += [(lay * .60, th + .024, .97), (up - b, th + .004, .54)] if near else [(up - b, th + .004, .60)]
        LIP.append(-rag - cut); US.append(U); P, C = [], []
        # its own cut end is all in which a wisp's edges differ from its neighbour's: higher up one would see light between them
        for bb, h, k in J: hh = np.where(h > 0, h * fall, h) + (.05 * (g - .5) + .02 * (q - .5) if near and h > .1 else 0) * fall; P.append(at((np.maximum.accumulate(U + astray(len(U) // 2, seed * 3 + i * 9 + len(P), .009 if i else .003)) if near else U) / W, b + bb - rag * (bb < lay * .3) - cut * (bb < .02), hh)); c = lerp(p[0][None], p[1], ss(.35, .75, q)[:, None]); c = lerp(c, p[2], (ss(.50, .74, g) * .7)[:, None]); c = lerp(c, p[3], (ss(.60, .85, noise(U * 2.3 + seed, U * 0 + bb + i * 2.)) * .55)[:, None]); c = lerp(c, hx('#7d7c46')[None], (ss(.58, .78, noise(U * .5 + seed + 4, U * 0 + (b + bb) * .5)) * moss)[:, None]); C.append(c * k * (own * (.95 + .10 * noise(U * 3 + seed, U * 0 + bb * 5 + i)))[:, None])
        P = np.stack(P); s = strip(P, np.tile(N1(.5), (len(J), 1)), np.stack(C), seed + i, .04, every=2); s.normals(); m = (s.n @ N1(.5)) < -.2; s.n[m] *= 1; L.append(s)
        if i:          # behind the cut ends, which differ, one dark edge without a gap: from below one would look in between two wisps and out at the sky
            u = np.linspace(0, W, max(3, int(W / (.4 if near else .8)))); k = lambda x: np.interp(u, U, x); o = .05 * (k(g) - .5) * k(fall); BACK.append(strip(np.stack([at(u / W, b + .055 - k(rag), k(fall) * (th + q_) + o) for q_ in ((-.17, .024) if near else (-.07, .024))]), np.tile(N1(.5), (2, 1)) * .3 - unit(at(np.array([.5]), np.array([b + .1]), np.array([0.]))[0] - at(np.array([.5]), np.array([b]), np.array([0.]))[0]), p[1] * np.array([.36, .50])[:, None, None] * np.ones((1, len(u), 1)), seed))
    if near:
        L += strawed(join(L), seed, 26) + BACK; m = int(W * n * 13 * tuft); i = R.randint(0, n, m); tt = R.uniform(.03, .97, m); e_ = np.array([np.interp(t * W, US[j], LIP[j]) for t, j in zip(tt, i)]); bb = b0 + i * lay + e_ + .045; h = np.where(i == 0, R.uniform(.03, th, m), th + .012); q = at(tt, bb, h); d = at(tt, bb - .3, h + .015) - q; nn = at(tt, bb, h + .1) - q; L.append(straws(q, d + R.normal(0, .030, (m, 3)), nn, R.uniform(.07, .15, m), .014, seed, pal, (.72, 1.30)))          # and at each course's lower edge the ends of its straws
        for i in rods:
            b = b0 + (i % n) * lay + lay * .30; h = th + .085; u = np.linspace(.12, W - .12, max(2, int(W / .45))); HZ = ['#6e4f35', '#7d5c3f', '#5f432d']
            for k in (0, .26): L.append(tube(at(u / W, u * 0 + b + k, u * 0 + h + .01 * np.sin(u * 5)), [.016], 5, len(u), hx(HZ[0])));
            v = np.arange(.12, W - .30, .30); L.append(bars(at(v / W, v * 0 + b, v * 0 + h + .012), at((v + .26) / W, v * 0 + b + .26, v * 0 + h + .012), .024, .018, N1(.5), HZ, seed, 1, grain=0)); L.append(bars(at((v + .26) / W, v * 0 + b, v * 0 + h + .02), at(v / W, v * 0 + b + .26, v * 0 + h + .02), .024, .018, N1(.5), HZ, seed + 3, 1, grain=0))
    else:          # from afar its hazel is two dark rods
        L += BACK
        for i in rods: v = np.linspace(.12, W - .12, max(2, int(W / 2.2))) / W; b = b0 + (i % n) * lay + lay * .30 + np.repeat([0, .26], len(v) - 1); L.append(bars(at(np.tile(v[:-1], 2), b, b * 0 + th + .085), at(np.tile(v[1:], 2), b, b * 0 + th + .085), .05, .03, N1(.5), ['#6e4f35', '#5f432d'], seed, 1, ends=False))
    return join(L)
def logends(x0, x1, y, o, z, r, seed, c='#6b4a33'): return None
# --- what grows on a wall
LEAF = dict(vine=('#5d7a35', '#6d8a3f', '#517030', '#7d974a', '#47632b'), rose=('#4c6a34', '#5b7a3e', '#41602d', '#698646'), hop=('#7d9a48', '#8dab55', '#6d8a3c', '#9db863'))
def climber(at, u, z0, high, wide, seed, kind='rose', bloom='#c96a6a', n=520, lattice=True):
    """a plant led up a wall on a trellis of laths: roses with their flowers, a vine, hops. Round about u, from z0 up"""
    R = rs(seed); L = []; near = not far_(); N = frame_at(at, np.array([u]), np.array([z0 + .5]))[2][0]
    if lattice and near:
        X = np.linspace(u - wide / 2, u + wide / 2, max(2, int(wide / .42) + 1)); Z = np.arange(z0 + .35, z0 + high * .9, .52); P0 = [at(x, z0 - .05, .055) for x in X] + [at(X[0] - .08, z, .075) for z in Z]; P1 = [at(x, z0 + high * .92, .055) for x in X] + [at(X[-1] + .08, z, .075) for z in Z]; L.append(bars(P0, P1, .035, .022, N, ['#8f7657', '#806849'], seed, 2, grain=0))
    S = []
    for i in range(max(2, int(wide / .5))):
        a, b = u + R.uniform(-.18, .18) * wide, z0; d = R.uniform(-.5, .5); Q = [(a, b)]
        for k in range(9): d = d * .7 + R.normal(0, .38); a = np.clip(a + math.sin(d) * high / 9, u - wide / 2, u + wide / 2); b = b + abs(math.cos(d)) * high / 9 * R.uniform(.75, 1.1); Q.append((a, min(b, z0 + high)))
        S.append(np.array(Q)); L.append(tube(at(S[-1][:, 0], S[-1][:, 1], np.full(10, .085)), [.022, .008], 5 if near else 3, 10 if near else 4, hx('#6a5038')))
    Q = np.concatenate([np.stack([np.interp(np.linspace(0, 9, 24), np.arange(10), q[:, i]) for i in (0, 1)], 1) for q in S]); n = n if near else n // 6; w = np.clip((Q[:, 1] - z0) / high, 0, 1) ** .7 + .12; i = R.choice(len(Q), n, p=w / w.sum()); a = Q[i, 0] + R.normal(0, .17, n) * min(1, wide); b = np.maximum(z0 + .1, Q[i, 1] + R.normal(0, .17, n)); h = R.uniform(.07, .24, n); p = at(a, b, h); FA, FB, FN = frame_at(at, a, b); D = -FB * R.uniform(.2, 1, n)[:, None] + FA * R.normal(0, .8, n)[:, None] + FN * R.uniform(.1, .6, n)[:, None]; M = FN + FA * R.normal(0, .4, n)[:, None] + FB * R.uniform(0, .7, n)[:, None]
    c = np.array([hx(q) for q in LEAF[kind]])[R.randint(len(LEAF[kind]), size=n)] * R.uniform(.82, 1.16, n)[:, None] * (.80 + .9 * (h[:, None] - .07)); k = 2.4 if not near else 1.; z = R.uniform(.07, .12, n) * k; L.append((cards if not near else lobed)(p, D, M, z * 1.25, z * 1.2, c, 0, .12))
    if bloom:
        m = int(n * (.11 if near else .10)); j = R.choice(n, m, replace=False); q = at(a[j], b[j], h[j] + .05); F = frame_at(at, a[j], b[j]); r = R.uniform(.045, .075, m) * (1 if near else 1.7); BL = hx(bloom); d = F[2] + F[0] * R.normal(0, .5, m)[:, None] + F[1] * R.uniform(-.2, .6, m)[:, None]; d = unit_(d); s1 = unit_(np.cross(d, F[1])); s2 = np.cross(d, s1); K = 7 if near else 4; t = np.arange(K) / K * 6.2832; ring_ = q[:, None] + (s1[:, None] * np.cos(t)[None, :, None] + s2[:, None] * np.sin(t)[None, :, None]) * r[:, None, None] * (1 + .12 * np.cos(t * 5))[None, :, None]; P = np.concatenate([ring_, (q + d * r[:, None] * .45)[:, None]], 1); f = np.array([(x, (x + 1) % K, K) for x in range(K)]); s = Skin(P.reshape(-1, 3), (np.arange(m)[:, None, None] * (K + 1) + f[None]).reshape(-1, 3)); s.n = np.repeat(d, K + 1, 0); cc = np.repeat((BL * R.uniform(.85, 1.15, (m, 1)))[:, None], K + 1, 1); cc[:, -1] *= .78; s.c = np.clip(cc.reshape(-1, 3), 0, 1); v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); bad = (v * s.n[s.f[:, 0]]).sum(1) < 0; s.f[bad] = s.f[bad][:, ::-1]; L.append(s)
    for s in L[-2 if bloom else -1:]: v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); bad = (v * s.n[s.f[:, 0]]).sum(1) < 0; s.f[bad] = s.f[bad][:, ::-1]
    return join([q for q in L if q is not None])
def flowerbox(at, u, z, w, seed, blooms=('#c8574a', '#e0a24c', '#ead9c0'), out=.05):
    """a box of boards on a window's sill, full of what flowers"""
    R = rs(seed); near = not far_(); N = frame_at(at, np.array([u]), np.array([z]))[2][0]; c = ['#7d5a3f', '#6f4f37', '#8a664a']; L = [bar(at(u - w / 2, z - .10, out + .20), at(u + w / 2, z - .10, out + .20), .20, .03, N, c, seed, 3, grain=2), bars([at(u - w / 2 + .015, z - .10, out), at(u + w / 2 - .015, z - .10, out)], [at(u - w / 2 + .015, z - .10, out + .20), at(u + w / 2 - .015, z - .10, out + .20)], .20, .03, frame_at(at, np.array([u]), np.array([z]))[0][0], c, seed + 1, 1, grain=0), bar(at(u - w / 2, z - .04, out + .10), at(u + w / 2, z - .04, out + .10), .18, .03, Z__, ['#4a3a2c'], seed + 2, 1, grain=0)]
    n = int(w * (110 if near else 16)); a = R.uniform(u - w / 2 + .03, u + w / 2 - .03, n); h = out + R.uniform(.03, .19, n); p = at(a, np.full(n, z - .02), h); FA, FB, FN = frame_at(at, a, np.full(n, z)); D = FB * R.uniform(.3, 1, n)[:, None] + FA * R.normal(0, .5, n)[:, None] + FN * R.uniform(-.2, 1.0, n)[:, None]; hang = R.rand(n) < .25; D[hang] = (FN * .9 - FB * .5 + FA * R.normal(0, .3, n)[:, None])[hang]; M = FN + FB * .6; k = 1 if near else 2.6; c = np.array([hx(q) for q in LEAF['rose']])[R.randint(4, size=n)] * R.uniform(.9, 1.2, n)[:, None]; L.append((lobed if near else cards)(p, D, M, R.uniform(.03, .05, n) * k, R.uniform(.12, .22, n) * (1 if near else 1.2), c, 0, .1)); L.append(flip_right(L.pop()))
    m = int(w * (34 if near else 9)); a = R.uniform(u - w / 2 + .02, u + w / 2 - .02, m); q = at(a, z + R.uniform(-.04, .16, m), out + R.uniform(.08, .30, m)); F = frame_at(at, a, a * 0 + z); r = R.uniform(.026, .045, m) * (1 if near else 1.8); B = np.array([hx(x) for x in blooms])[R.randint(len(blooms), size=m)] * R.uniform(.88, 1.12, m)[:, None]; d = unit_(F[2] + F[1] * .5 + R.normal(0, .3, (m, 3))); s1 = unit_(np.cross(d, F[1])); s2 = np.cross(d, s1); K = 6 if near else 4; t = np.arange(K) / K * 6.2832; P = np.concatenate([q[:, None] + (s1[:, None] * np.cos(t)[None, :, None] + s2[:, None] * np.sin(t)[None, :, None]) * r[:, None, None], (q + d * r[:, None] * .5)[:, None]], 1); f = np.array([(x, (x + 1) % K, K) for x in range(K)]); s = Skin(P.reshape(-1, 3), (np.arange(m)[:, None, None] * (K + 1) + f[None]).reshape(-1, 3)); s.n = np.repeat(d, K + 1, 0); s.c = np.clip(np.repeat(B, K + 1, 0), 0, 1); L.append(flip_right(s)); return join(L)
def flip_right(s): v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); bad = (v * s.n[s.f[:, 0]]).sum(1) < 0; s.f[bad] = s.f[bad][:, ::-1]; return s
# --- volumes that are set on a house. Each is made with its face toward the street (-y), its wall's plane at y = 0, and then laid where it belongs
def laid_(L, x, y, turn=0., z=0.):
    """turn: 0 to the street, 90 to +x, 180 to the yard, -90 to -x"""
    a = math.radians(turn); c, s = round(math.cos(a), 6), round(math.sin(a), 6); M = np.array([[c, s, 0], [-s, c, 0], [0, 0, 1.]]); out = []
    for q in L:
        if q is None: continue
        if q.n is None: q.normals()
        q.p = q.p @ M + np.array([x, y, z]); q.n = q.n @ M; out.append(q)
    return out
KN_ = lambda x, y0: (lambda a, b, h: np.stack(np.broadcast_arrays(x - np.asarray(h, float), y0 - np.asarray(a, float), np.asarray(b, float)), -1))          # what stands out from a wall, seen from its side
def knee(x, y0, z, out, drop, pal, seed, w=.13, t=.12, bow=.10, foot=.05):
    """a grown knee under what juts out: from `drop` under z at the wall up to z, `out` before it"""
    return swept(KN_(x, y0), arc_((-.03, z - drop), (out, z), bow, 7), [w * 1.15, w, w * .9, w, w * 1.1], -t / 2, t / 2, pal, seed, .16, .012, 1.4)
def beamends(X, y0, y1, z, pal, seed, w=.16, t=.19, end='#9c7854'): return bars([(x, y1, z) for x in X], [(x, y0, z) for x in X], w, t, (0, 0, 1), pal, seed, 3, ch=.03, grain=1, end=end)
def pentroof(x0, x1, z, out, drop, seed, pal, wood, board='tar', hold='knee', cover='shake', lip_=True):
    """a small roof along a wall: x0 to x1, its top edge at z on the wall, reaching `out` and falling `drop`"""
    ln = math.hypot(out, drop); C, K = out / ln, drop / ln; W = x1 - x0; at = lambda t, b, h: np.stack(np.broadcast_arrays(x0 + W * np.asarray(t, float), -(out - np.asarray(b, float) * C + np.asarray(h, float) * K), z - drop + np.asarray(b, float) * K + np.asarray(h, float) * C), -1); n = V(0, -K, C)
    L = [shakes(lambda t, b, h: at(t, b, h + .03), -.02, ln + .02, lambda b: W, seed, pal, moss=.4, th=.030, show=.22), lip(at, W, -.05, .05, ['#6b5441'], seed)]; m = max(2, int(W / .55) + 1); T = np.linspace(.04, .96, m)
    L.append(strip(np.stack([at(np.array([0., 1.]), np.full(2, b), np.full(2, .022)) for b in (.01, ln)]), np.tile(n, (2, 1)), np.tile(hx('#4a3a2e'), (2, 2, 1)), seed))
    u = strip(np.stack([at(np.array([0., 1.]), np.full(2, b), np.full(2, -.045)) for b in (.01, ln)]), np.tile(-n, (2, 1)), np.tile(hx('#5a493a'), (2, 2, 1)), seed); L.append(u)
    if not far_(): L.append(bars(at(T, T * 0 + .03, T * 0 - .085), at(T, T * 0 + ln - .02, T * 0 - .085), .075, .085, n, wood, seed + 1, 2, grain=0))
    L.append(bar(at(0., .10, -.14) + V(.02, 0, 0), at(1., .10, -.14) - V(.02, 0, 0), .10, .11, n, wood, seed + 2, 5, grain=1))
    if hold == 'knee': k = max(2, int(round(W / 1.5)) + 1); L += [knee(x, 0, z - drop - .16, out - .12, min(.75, out * 1.1), wood, seed + 5 + i, .10, .09, .06) for i, x in enumerate(np.linspace(x0 + .10, x1 - .10, k))]
    L.append(bar(at(0., ln + .01, .05), at(1., ln + .01, .05), .14, .05, n, wood, seed + 3, 4, grain=1)); return L
