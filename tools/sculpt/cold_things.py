"""What stands about in Skuggaby's lanes, on its quay and round its hall (read by cold_town.py): racks, sledges, skis, stalls, lights, stairs and bridges, and the rock of the cave's mouth.
In Blender's axes, z up; the front looks toward -y. What a man bumps into, stands on, sits on or is lit by is noted for the game (cold_buildings.json)."""

def seeded(make): return lambda a, c, r0, r1, cols, seed=0, *q, **k: make(a, c, r0, r1, cols, int(abs(seed)) + 1, *q, **k)      # a seed counted from a place may come out below 0
log, pole = seeded(log), seeded(pole)
def rnd3(R): v = R.normal(size=3); return v / np.linalg.norm(v)
def thing_(name, **q): d = note(name, shapes=[name]); [d.setdefault(k, []) for k in ('solids', 'slabs', 'lamps', 'fires', 'seats', 'walls', 'smokes')]; d.update(q); return d
def solid(d, x, y, r, h):
    if not far(): d['solids'].append([round(x, 2), round(-y, 2), r, h])
def slab(d, x0, x1, y0, y1, z, to=None):
    """something one stands on; to: how high it is at its -y edge, if it slopes"""
    if not far(): d['slabs'].append({**dict(x0=x0, x1=x1, z0=round(-y1, 3), z1=round(-y0, 3), y=round(z, 3)), **({} if to is None else {'to': round(to, 3)})})
def lit(d, p, e=1.0, reach=8, under=False):
    if not far(): d['lamps'].append(dict(at=g3(p), warm=True, under=under, e=e, reach=reach))
def burn(d, p, size=.5, e=2.0, reach=10):
    if not far(): d['fires'].append(dict(at=g3(p), size=size, e=e, reach=reach))
def capped(b, a, c, w, h=.10, seed=0):
    """snow along a rail or a beam"""
    a, c = V(*a), V(*c); D = c - a; L = np.linalg.norm(D[:2]); b.white(turn(snowsheet(lambda u, v: np.stack([u, v, (u / max(L, .1) + .5) * D[2]], -1), (-L / 2, L / 2), (-w / 2, w / 2), h, seed, (.03, .03), .02, w * .5, min(.03, w * .35), step=.24, corner=w * .4), math.atan2(D[1], D[0]), tuple((a + c) / 2 - V(0, 0, D[2] / 2))))


# ---------------------------------------------------------------- food and hides hung to dry

def fish_(b, p, ln, R, seed):
    """a cod, split and dry, hung by its tail with another"""
    p = V(*p)
    for sg in (-1, 1):
        d = unit(V(sg * R.uniform(.08, .22), R.uniform(-.12, .12), -1)); S = unit(V(d[2], 0, -d[0]) + V(0, R.uniform(-.4, .4), 0)); cc = hx(['#b9a585', '#a8916f', '#cbbb9b'][seed % 3]) * R.uniform(.82, 1.1); W = [.012, .035, .075, .10, .085, .055, .02] if not far() else [.02, .10, .03]; T = np.linspace(0, 1, len(W)); N = np.cross(d, S)
        P = np.array([[p + d * ln * t + S * w * k + N * (.022 * (1 - k * k) * (0 < t < 1)) * s for k, s in ((-1, 0), (0, 1), (1, 0), (0, -1))] for t, w in zip(T, W)]); C = np.array([[cc * (.75 + .35 * noise(t * 7 + seed, k * 3.1)) * (1.08 if k == 1 else .92) for k in range(4)] for t in T]); s = net(P, C, loop=True); s.normals()
        if ((s.p - s.p.mean(0)) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
        b += s


def fishrack(b):
    d = thing_('cold_fishrack', size=[4.6, 2.2]); R = np.random.RandomState(1001)
    for x in (-2.1, 2.1):
        for sg in (-1, 1): b += pole((x, sg * 1.05, -.2), (x * .98, sg * -.12, 3.15), .070, .050, OLDGREY, int(x) + sg, pick(9, 5), pick(6, 2)); solid(d, x, sg * .9, .16, 2.0); b.white(cushion((x, sg * 1.0, .0), .28, .22, .14, sg + 4, sag=0))
        b += pole((x, -.72, 1.0), (x, .72, 1.0), .042, .040, OLDGREY, 3, pick(7, 4), 2)
    rails = [(0, 3.02), (-.42, 2.10), (.42, 2.10), (-.70, 1.30)]
    for y, z in rails: b += pole((-2.45, y, z), (2.45, y, z - .03), .045, .040, OLDGREY, int(z * 9), pick(8, 4), pick(8, 2)); capped(b, (-2.35, y, z + .035), (2.35, y, z + .005), .07, .10, int(z * 7))
    for y, z in rails[:3]:
        for i in range(pick(15, 8)):
            if R.rand() < .88: fish_(b, (-2.0 + 4.0 * (i + .5) / pick(15, 8) + R.uniform(-.05, .05), y, z - .03), R.uniform(.55, .80), R, i)
piece('cold_fishrack', fishrack)


def hiderack(b):
    """reindeer hides laced in frames of poles, leaning; one with the hair still on"""
    d = thing_('cold_hiderack', size=[3.6, 1.6]); R = np.random.RandomState(1011)
    for k, (x, a, col) in enumerate(((-.95, .10, '#c9b491'), (.95, -.12, '#8d7560'))):
        o = Bag(); w, h = .80, 1.02
        for sg in (-1, 1): o += pole((sg * w, 0, -.15), (sg * w * .97, 0, 2.35), .048, .040, SMOKED, k + sg, pick(8, 4), pick(6, 2)); o += pole((-w * 1.12, sg * .02, 1.12 + sg * h * .96), (w * 1.12, sg * .02, 1.12 + sg * h * .96), .040, .036, SMOKED, k * 3 + sg, pick(8, 4), 3)
        n = pick(30, 14); A = np.arange(n) / n * PI2; e = 1 + .10 * np.cos(4 * A + .78 * 4) + R.uniform(-.04, .04, n); q = .86; hair = k == 1; rows = []
        for t in (1.0, .82, .5, .2, .0): rows.append(np.stack([np.sign(np.cos(A)) * np.abs(np.cos(A)) ** .72 * w * q * e * t, -.02 - .05 * (1 - t) ** 1.2 * 1.0 + 0 * A, 1.12 + np.sign(np.sin(A)) * np.abs(np.sin(A)) ** .72 * h * q * e * t], 1))
        P = np.array(rows); g = noise(P[..., 0] * 3 + k, P[..., 2] * 3); C = np.clip(lerp(hx(col), hx('#e6dcc8') if hair else hx('#a98d68'), (ss(.45, .75, g) * (.75 if hair else .5))[..., None]) * (.86 + .2 * noise(P[..., 0] * 13, P[..., 2] * 5))[..., None], 0, 1)
        for fl in (False, True): s = net(P + V(0, .012 * fl, 0), C * (.8 if fl else 1), loop=True, flip=fl); s.normals(); o += s
        if o.wood[-2].n[:, 1].mean() > 0: [setattr(s, 'f', s.f[:, ::-1]) or s.normals() for s in o.wood[-2:]]
        if not far():
            for i in range(0, n, 2): p = P[0, i]; c, s_ = math.cos(A[i]), math.sin(A[i]); m = max(abs(c), abs(s_)); o += cord([tuple(p), (c / m * w * .98, 0, 1.12 + s_ / m * h * .95)], .007, '#cdb88f')
        b.put(o, a, (x, 0, 0)); solid(d, x, 0, .5, 2.2); capped(b, (x - .85, 0, 2.13), (x + .85, 0, 2.13), .06, .10, k)
        b += pole((x, .85, -.1), (x, .02, 1.75), .040, .034, SMOKED, 9 + k, pick(7, 4), 3); b.white(drift([(x - .9, -.05), (x, -.12), (x + .9, 0)], .42, .20, 30 + k))
piece('cold_hiderack', hiderack)


# ---------------------------------------------------------------- over the snow

def runner(b, y, ln, z, up, w=.07, c=PALE, seed=0):
    """a sledge's runner, bent up before"""
    Q = [(-ln / 2, y, .05), (ln * .15, y, .045), (ln * .40, y, .11), (ln * .52, y, .30 * up), (ln * .53, y, .52 * up)]; T = np.linspace(0, 1, pick(22, 7)); P = np.array([spline(np.array(Q, float), t) for t in T]); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); N = np.stack([-D[:, 2], D[:, 1] * 0, D[:, 0]], 1); h = .035; R_ = np.array([[p + V(0, a * w / 2, 0) + n * k * h for a, k in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p, n in zip(P, N)]); s = net(R_, hx(c[seed % len(c)]) * .95, loop=True); s.normals()
    if ((s.p - np.repeat(P, 4, 0)) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    b += s


def sledge(ln, w, z, load):
    def make(b):
        name = 'cold_sledge_%d' % (1 + ['wood', 'hay', 'bare'].index(load)); d = thing_(name, size=[ln, w]); R = np.random.RandomState(1021 + len(load))
        for sg in (-1, 1):
            runner(b, sg * w * .42, ln, z, 1.0, seed=sg + 1)
            for i in range(4): x = lerp(-ln * .42, ln * .30, i / 3); b += beam((x, sg * w * .42, .06), (x, sg * w * .40, z), .08, .06, PALE, V(1, 0, 0), i)
            b += beam((-ln * .48, sg * w * .42, z), (ln * .40, sg * w * .42, z + .02), .07, .07, PALE, V(0, 0, 1), sg + 5); b += tube([(ln * .40, sg * w * .42, z + .02), (ln * .50, sg * w * .41, z * .92), (ln * .53, sg * w * .40, .54)], [.032], pick(6, 4), 5, col=hx(PALE[0]))
        for i in range(4): x = lerp(-ln * .42, ln * .30, i / 3); b += beam((x, -w * .46, z - .07), (x, w * .46, z - .07), .09, .07, PALE, V(0, 0, 1), i + 9)
        n = 6
        for i in range(n): y = lerp(-w * .36, w * .36, i / (n - 1)); b += beam((-ln * .49, y, z + .045), (ln * .38, y, z + .045), w * .13, .035, OLDGREY, V(0, 0, 1), i + 20, seg=pick(5, 1))
        b += pole((ln * .53, -w * .5, .52), (ln * .53, w * .5, .52), .030, .030, PALE, 3, pick(8, 4), 2); top = z + .06
        if load == 'wood':
            for i, (y, zz) in enumerate([(-.36, 0), (-.12, 0), (.12, 0), (.36, 0), (-.24, 1), (0, 1), (.24, 1), (-.12, 2), (.12, 2)]): b += log((-ln * .47 + R.uniform(-.1, .1), y * w * 1.02, top + .13 + zz * .21), (ln * .36 + R.uniform(-.12, .12), y * w * 1.02 + R.uniform(-.03, .03), top + .13 + zz * .21), .125, .105, SMOKED if i % 2 else OLDGREY, 60 + i, pick(11, 5), pick(8, 2), .06, '#d6b283')
            b += [tube([(x, -w * .53, top), (x, -w * .32, top + .52), (x, w * .32, top + .52), (x, w * .53, top)], [.018], pick(5, 3), pick(9, 4), col=hx('#8a7452')) for x in (-ln * .28, ln * .16)]; b.white(turn(snowsheet(lambda u, v: np.stack([u, v, top + .60 - np.abs(v) * .75], -1), (-ln * .44, ln * .32), (-w * .34, w * .34), .14, 5, (.05, .05), .06, .12, .05, step=.24, corner=.15))); b.white(cushion((ln * .02, 0, top + .58), .5, .3, .13, 5, sag=0))
        elif load == 'hay':
            f = Field((-ln * .62, -w * .95, top - .25), (ln * .52, w * .95, top + 1.35), pick(.06, .15)); f.box((-.06 * ln, 0, top + .42), (ln * .40, w * .60, .42), None, .30, .2); f.ell((-.10 * ln, 0, top + .75), (ln * .32, w * .52, .38), .3); f.push(lambda X, Y, Z: .10 * (fbm(X * 1.7, Y * 1.7, Z * 1.7) - .5) * 2 + .02 * (noise(X * 5, Y * 16, Z * 22) - .5) * 2); s = f.mesh(pick(2600, 300)); s.normals(); s.c = np.clip(hx('#b39a5c') * (.66 + .60 * noise(s.p[:, 0] * 7, s.p[:, 1] * 20, s.p[:, 2] * 26))[:, None], 0, 1); s.w = np.zeros(len(s.p)); b += s; P = s.p[(np.abs(s.n[:, 2]) < .5) & (s.p[:, 2] < top + .7)]; b += tufts(P[R.permutation(len(P))[:60]], np.array([0, 0, -1.0]), 5, .20, 5) if not far() else []; b += [tube([(x, -w * .50, top), (x, -w * .69, top + .40), (x, -w * .50, top + .92), (x, 0, top + 1.16), (x, w * .50, top + .92), (x, w * .69, top + .40), (x, w * .50, top)], [.020], pick(5, 3), pick(12, 4), col=hx('#7a6343')) for x in (-ln * .26, ln * .14)]; b.white(cushion((-.09 * ln, 0, top + 1.04), ln * .30, w * .40, .20, 7, sag=.25))
        else: capped(b, (-ln * .44, 0, top), (ln * .30, 0, top), w * .60, .09, 7); furry(b, (-ln * .22, .02, top + .06), .46, .36, 3, .3, .05)
        solid(d, -ln * .28, 0, w * .5, .9); solid(d, ln * .06, 0, w * .5, .9); solid(d, ln * .34, 0, w * .4, .7); b.white(drift([(-ln * .45, w * .55), (0, w * .62), (ln * .4, w * .5)], .40, .18, 9)); b += cord([(ln * .53, -w * .3, .50), (ln * .72, -.1, .10), (ln * .95, .12, .03), (ln * 1.02, -.1, .03)], .013, '#8a7452') if not far() else []
    return make
import out as OUT_
piece('cold_sledge_1', sledge(3.4, 1.25, .46, 'wood')); piece('cold_sledge_2', sledge(3.2, 1.35, .46, 'hay')); piece('cold_sledge_3', sledge(2.2, .85, .36, 'bare'))


def ski(b, a, c, ln, w=.10, seed=0, cc=PALE):
    """one ski from its tail a, along the way c, its point bent up"""
    c = unit(c); S = unit(np.cross(c, V(0, 1, 0)) if abs(c[1]) < .8 else np.cross(c, V(1, 0, 0))); N = np.cross(S, c); T = np.linspace(0, 1, pick(20, 6)); col = vary(cc[seed % len(cc)], np.random.RandomState(seed)); P = []
    for t in T: q = w / 2 * (min(1, .82 + t) if t < .86 else max(.04, 1 - ((t - .86) / .14) ** 2.2)); o = V(*a) + c * ln * t + N * (.24 * max(0, (t - .82) / .18) ** 2 + .016 * math.sin(t * math.pi)); h = .012 + .010 * math.sin(min(1, t * 1.05) * math.pi); P.append([o - S * q - N * .006, o + S * q - N * .006, o + S * q * .8 + N * h, o - S * q * .8 + N * h])
    s = net(np.array(P), col, loop=True); s.normals(); m = np.repeat(np.array(P).mean(1), 4, 0)
    if ((s.p - m) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    b += s; o = V(*a) + c * ln * .46 + N * .02
    if not far(): b += tube([o - S * w * .55, o + N * .075, o + S * w * .55], [.014], 5, 7, col=hx('#6b4a32'))


def skis(kind):
    def make(b):
        d = thing_('cold_skis_%d' % kind); R = np.random.RandomState(1031 + kind)
        if kind == 1:            # two pairs stood in the snow, their one stick beside them
            for i, (x, y, l) in enumerate([(-.28, 0, 2.35), (-.15, .03, 2.28), (.22, .10, 2.05), (.34, .09, 2.10)]): ski(b, (x, y, -.12), (R.uniform(-.05, .05), .10, 1), l, seed=i, cc=PALE if i < 2 else WORN_)
            b += pole((.06, .0, -.1), (.10, .22, 1.75), .018, .015, PALE, 5, pick(7, 4), 3); b += pole((.48, .0, -.1), (.40, .24, 1.6), .018, .015, PALE, 6, pick(7, 4), 3); b.white(cushion((0, .03, -.04), .62, .32, .20, 5, sag=0)); solid(d, 0, 0, .4, 1.6)
        else:                    # a rail along a wall with five pairs on it, tall and short
            for x in (-1.35, 1.35): b += carvedpost((x, .12, -.1), 1.35, .075, 3, foot=False); solid(d, x, .12, .12, 1.2)
            b += beam((-1.55, .12, 1.22), (1.55, .12, 1.22), .10, .09, PALE, V(0, 0, 1), 4, seg=4); capped(b, (-1.5, .12, 1.27), (1.5, .12, 1.27), .08, .08, 5)
            for i in range(9): ski(b, (-1.15 + i * .28 + (i % 2) * -.10, -.20 + R.uniform(-.03, .03), -.05), (R.uniform(-.04, .04), .24, 1), [2.4, 2.35, 1.5, 1.5, 2.2, 2.2, 1.1, 1.1, 2.6][i], seed=i, cc=PALE if i % 4 < 2 else WORN_)
            b.white(drift([(-1.5, -.25), (0, -.30), (1.5, -.22)], .36, .16, 6)); solid(d, 0, 0, .3, 1.2); solid(d, -.7, 0, .3, 1.2); solid(d, .7, 0, .3, 1.2)
    return make
WORN_ = ('#8d6b48', '#a07b52', '#7d5f43')
piece('cold_skis_1', skis(1)); piece('cold_skis_2', skis(2))


# ---------------------------------------------------------------- light

def lamppost(b):
    d = thing_('cold_lamppost'); b += carvedpost((0, 0, -.2), 2.95, .12, 7); c = bracket(b, (0, -.10, 2.55), (0, -1, 0), 3, .62, .10); lit(d, c, 1.2, 9); solid(d, 0, 0, .2, 2.8); b.white(cushion((0, 0, 2.73), .19, .19, .20, 4)); b.white(cushion((0, .06, -.02), .40, .34, .18, 6, sag=0)); b += lathe([(.135, 0), (.145, .01), (.145, .05), (.135, .06)], pick(14, 7), MADDER, (0, 0, 1.92))
piece('cold_lamppost', lamppost)


def firebowl(b):
    """a hollowed stone on a cairn with a fire in it: they burn on the quay and where a lane begins"""
    d = thing_('cold_firebowl'); R = np.random.RandomState(1041)
    for j in range(3):
        n = 6 - j; r = .40 - j * .07
        for i in range(n): a = i / n * PI2 + j * .5; b += turn(ashlar((0, 0, 0), (.22, .17, .13), 1041 + i + j * 9, ROCKS, pick(4, 1), .05, 3, 4.0, .2), a + math.pi / 2, (math.cos(a) * r * .72, math.sin(a) * r * .72, .10 + j * .22))
    b += lathe([(.001, .60), (.24, .60), (.40, .72), (.46, .88), (.42, .93), (.34, .86), (.20, .80), (.001, .78)], pick(18, 8), ROCKS[1], (0, 0, 0), bump=lambda A, z: .06 * (noise(np.cos(A) * 2, np.sin(A) * 2, z * 3) - .5)); b += [log((math.cos(a) * .30, math.sin(a) * .30, .84), (-math.cos(a) * .12, -math.sin(a) * .12, 1.0), .045, .035, ['#2b2320', '#4a3427'], i, 6, 2, .1, '#6b4630') for i, a in enumerate((.3, 1.7, 3.0, 4.4))]; burn(d, (0, 0, .92), .55, 2.4, 12); solid(d, 0, 0, .52, 1.0); b.white(cushion((.1, .30, -.02), .62, .34, .22, 7, sag=0))
piece('cold_firebowl', firebowl)


def snowlamp(b):
    """balls of snow piled into a cone with a candle inside, as children make them by the door at midwinter"""
    d = thing_('cold_snowlamp'); z, r, j = 0, .30, 0; R = np.random.RandomState(1051)
    while r > .04:
        n = max(1, int(round(PI2 * r / .165)))
        for i in range(n): a = (i + (j % 2) * .5) / n * PI2; s = OUT_.ball((math.cos(a) * r * (n > 1), math.sin(a) * r * (n > 1), z + .085), .085, j * 9 + i + 1, hx(SNOW), pick(8, 5), pick(6, 3), .10, 0.0); b.white(paintsnow(s, i))
        z += .135; r -= .058; j += 1
    a, l = panes(V(0, 0, .22), .22, .24, V(0, -1, 0), 1, 1, 3, bars=PALE) if False else ([], []); s = lathe([(.001, .06), (.16, .06), (.18, .16), (.10, .36), (.001, .50)], pick(12, 6), '#f0a040', (0, 0, 0)); s.w[:] = .62; b.shine(s); lit(d, (0, -.05, .30), .9, 6); solid(d, 0, 0, .34, .6)
piece('cold_snowlamp', snowlamp)


# ---------------------------------------------------------------- hung between the posts (4 m from the one to the other, the ends at 0)

WOOLS = (MADDER, WELD, WOAD, MILK, '#7a8a4a', '#a5563a')
def star(b, p, r, seed):
    """a star of straw, seen from both sides"""
    p = V(*p); a0 = seed * .7; Y = V(math.sin(seed), math.cos(seed), 0); X = np.cross(Y, V(0, 0, 1))
    for i in range(4): a = a0 + i * math.pi / 4; d = X * math.cos(a) + V(0, 0, 1) * math.sin(a); b += beam(p - d * r, p + d * r, .020, .008, ('#d9bf7a', '#c9a95e'), Y, i)
    b += beam(p - X * .025, p + X * .025, .05, .02, (MADDER,), Y, 3)
def ball_(b, p, r, c, seed): s = OUT_.ball(V(*p), r, seed + 1, hx(c), pick(9, 5), pick(7, 4), .08, 0.0); s.c = np.clip(s.c * (.80 + .4 * noise(s.p[:, 0] * 40, s.p[:, 1] * 40, s.p[:, 2] * 40))[:, None], 0, 1); b += s


def garland(kind):
    def make(b):
        d = thing_('cold_garland_%d' % kind); a, c = (-2.0, 0, 0), (2.0, 0, 0)
        if kind == 1:           # balls of dyed wool, large and small
            swag(b, a, c, .42, lambda bb, p, i: ball_(bb, p - V(0, 0, .05 + .03 * (i % 3)), [.075, .052, .064][i % 3], WOOLS[i % 6], i), 3, .21, MADDER)
        elif kind == 2:         # small lamps, and a star of straw between each and the next
            swag(b, a, c, .38, lambda bb, p, i: bb.put(lantern((0, 0, 0), .62, i, .10), i, tuple(p - V(0, 0, .22))) if i % 2 == 0 else star(bb, p - V(0, 0, .16), .13, i), 4, .52); [lit(d, (x, 0, -.55), .8, 7, True) for x in (-.8, .8)]
        else:                   # hanks of yarn hung to dry, and strips of weaving
            def hang_(bb, p, i):
                cc = WOOLS[(i * 5) % 6]
                if i % 3 == 2: T = np.linspace(0, 1, pick(7, 3)); P = np.array([[(p[0] + u * .10, p[1] + .02 * math.sin(t * 6 + i), p[2] - t * .62) for u in (-1, 1)] for t in T]); C = np.array([[hx(MILK if int(t * 9) % 3 == 1 else cc)] * 2 for t in T]); bb += [net(P, C), net(P + V(0, .006, 0), C * .85, flip=True)]
                else: bb += [tube([p, p + V(sg * .05, 0, -.10), p + V(sg * .055, 0, -.32), p + V(sg * .01, 0, -.42)], [.018, .030, .030, .018], pick(6, 4), pick(7, 3), col=hx(cc)) for sg in (-1, 1)]
            swag(b, a, c, .30, hang_, 5, .27)
        b += [tube([(x, 0, .07), (x + .01, -.06, .0), (x, 0, -.06)], [.014], pick(5, 3), 4, col=hx('#8a7452')) for x in (-2.0, 2.0)]
    return make
for k_ in (1, 2, 3): piece('cold_garland_%d' % k_, garland(k_))


# ---------------------------------------------------------------- the market and the lane

def cloth_(b, dye, seed):
    """the cloth over the counter's front: its bands are strips of their own, so that their edges are clean"""
    fold = lambda x, q: V(x, *[(-.40, .935), (-.80, .935), (-.86, .90), (-.875, .72), (-.86, .52), (-.88, .40)][int(q)]) if q == int(q) else lerp(fold(x, math.floor(q)), fold(x, math.ceil(q)), q - math.floor(q)); hang_ = lambda x, q: fold(x, q) - V(0, .022 * math.sin(x * 9 + seed) * min(1, max(0, q - 2)), .02 * math.sin(x * 14) * (q >= 5))
    for x0, x1, side in ((-1.05, -.86, 0), (-.86, -.74, 1), (-.74, .74, 0), (.74, .86, 1), (.86, 1.05, 0)):
        for q0, q1, along in ((0, 1, 0), (1, 2, 0), (2, 2.7, 0), (2.7, 3.2, 1), (3.2, 4.4, 0), (4.4, 4.6, 1), (4.6, 5, 0)):
            X = np.linspace(x0, x1, max(2, pick(int((x1 - x0) * 11), int((x1 - x0) * 4)))); c = hx(MILK if (side + along) % 2 else dye) * (.86 if side and along else 1); s = net(np.array([[hang_(x, q0), hang_(x, q1)] for x in X]), c); s.normals()
            if s.n[:, 1].mean() - s.n[:, 2].mean() > 0: s.f = s.f[:, ::-1]; s.normals()
            b += s


def stall(kind):
    """a counter under the great roof, no awning: shelves behind, goods before, a lamp over them"""
    def make(b):
        d = thing_('cold_stall_%d' % kind, size=[2.8, 1.8]); R = np.random.RandomState(1061 + kind); cloth = (MADDER, WOAD, WELD)[kind - 1]
        for x in (-1.25, 1.25):
            b += carvedpost((x, .72, 0), 2.35, .075, kind + int(x), foot=False); solid(d, x, .72, .14, 2.2); b += [beam((x * .92, y, 0), (x * .92, y, .86), .10, .08, PALE, V(0, 1, 0), 3) for y in (-.62, -.12)]
        b += beam((-1.42, .72, 2.32), (1.42, .72, 2.32), .13, .13, PALE, V(0, 0, 1), 4, seg=3); b += plait((-1.2, .64, 2.32), (1.2, .64, 2.32), .10, (0, -1, 0), WORN, None, 2, 9, .3, .02, 3) if not far() else []
        b += [beam((-1.35, -.74 + i * .20, .90), (1.35, -.74 + i * .20, .90), .195, .05, BOARD, V(0, 0, 1), i, seg=pick(4, 1)) for i in range(4)]; b += [beam((-1.2, .72, z), (1.2, .72, z), .34, .04, BOARD, V(0, 0, 1), 7 + i, seg=3) for i, z in enumerate((1.15, 1.70))]
        cloth_(b, cloth, kind)
        c = V(.55, .35, 1.78); b += beam((.55, .72, 2.22), (.55, .20, 2.22), .05, .06, WALNUT, V(0, 0, 1), 4); b.put(lantern((0, 0, 0), 1.0, kind, .12), 0, tuple(c)); lit(d, c, 1.1, 7, True)
        for x in (-1, 0, 1): solid(d, x, -.42, .42, .95)
        if kind == 1:            # toys of bone and wood
            for i in range(6): horse(b, (-1.0 + i * .30, -.62 + .10 * (i % 2), .94), .10 + .02 * (i % 3), i, (PALE[0], '#cfc6b2', MADDER, WALNUT, WOAD, PALE[1])[i])
            for i in range(4): b += lathe([(.001, 0), (.035, .045), (.045, .07), (.012, .085), (.008, .12), (.001, .12)], pick(10, 5), WOOLS[i], (.90 + .11 * (i % 2), -.62 + .12 * (i // 2), .93))
            for i in range(3): trolldoll(b, (-.95 + i * .26, .66, 1.18), .26, i)
            for i in range(3): boat_(b, (.15 + i * .34, .66, 1.20), .24, i)
            for i in range(5): horse(b, (-1.0 + i * .42, .66, 1.73), .13, i + 7, WOOLS[i])
        elif kind == 2:          # wool, yarn, mittens and bands
            for i in range(pick(16, 9)): ball_(b, (-1.0 + (i % 6) * .19, -.60 + (i // 6) * .15, .99 + .02 * (i % 2)), .075, WOOLS[(i * 5) % 6], i)
            for i in range(5): b += [beam((.45, -.66 + j * .012, .945 + i * .035), (1.0, -.62, .945 + i * .035), .40 - .02 * i, .032, (WOOLS[(i * 2 + 1) % 6],), V(0, 0, 1), i) for j in (0,)]
            for i in range(9): b += [tube([(-1.05 + i * .26, .60, 2.24), (-1.05 + i * .26 + sg * .045, .60, 2.10), (-1.05 + i * .26 + sg * .045, .60, 1.88), (-1.05 + i * .26, .60, 1.80)], [.018, .03, .03, .018], pick(6, 4), pick(7, 3), col=hx(WOOLS[i % 6])) for sg in (-1, 1)]
            for i in range(4): b += [beam((-1.05 + i * .5, .70, 1.19 + j * .05), (-.70 + i * .5, .70, 1.19 + j * .05), .26, .045, (WOOLS[(i + j) % 6],), V(0, 0, 1), i + j) for j in range(3)]
        else:                    # what one eats: cheeses, flat bread, dried apples on strings, a pot
            for i in range(5): b += lathe([(.001, 0), (.13, 0), (.14, .02), (.14, .08), (.13, .10), (.001, .10)], pick(16, 7), ('#d9b25e', '#c98f3e', '#e2cf96')[i % 3], (-.95 + (i % 3) * .28 + (i > 2) * .14, -.60, .925 + (i > 2) * .10))
            for i in range(9): b += lathe([(.001, 0), (.15, .003), (.155, .012), (.001, .016)], pick(14, 6), '#b98a4e', (.02, -.58, .93 + i * .014))
            b += lathe([(.10, 0), (.15, .05), (.16, .14), (.12, .20), (.135, .23), (.11, .21), (.001, .12)], pick(16, 7), '#8d5a3c', (.42, -.60, .925)); b += lathe([(.08, 0), (.12, .06), (.10, .16), (.11, .19), (.09, .17), (.001, .08)], pick(14, 6), '#5d6b74', (.76, -.56, .925))
            for k in range(3): swag(b, (-1.1 + k * .75, .60, 2.24), (-.50 + k * .75, .60, 2.24), .20, lambda bb, p, i: ball_(bb, p, .032, ('#b9552f', '#c9803a')[i % 2], i), k, .085)
            for i in range(6): fish_(b, (-.1 + i * .22, .74, 1.70), .42, R, i) if i % 2 else None
        dry(b.wood)              # they stand under the market's roof, or a lane's
    return make


def horse(b, p, k, seed, c):
    """a little horse as a father cuts it on winter evenings"""
    p = V(*p); o = Bag(); cc = (c,) if isinstance(c, str) else c; o += tube([(-.9, 0, 1.0), (-.3, 0, 1.08), (.4, 0, 1.05), (.75, 0, 1.45), (1.0, 0, 1.95)], [.30, .36, .34, .24, .18], pick(8, 4), pick(9, 4), col=hx(cc[0]), cap=True); o += tube([(.85, 0, 2.0), (1.25, 0, 1.85), (1.55, 0, 1.62)], [.20, .20, .12], pick(7, 4), pick(4, 2), col=hx(cc[0]), cap=True); o += [tube([(x, y, 1.0), (x * 1.02, y, 0)], [.15, .12], pick(6, 3), 1, col=hx(cc[0]) * .9, cap=True) for x in (-.72, .42) for y in (-.18, .18)]; o += tube([(-.95, 0, 1.1), (-1.25, 0, .8), (-1.22, 0, .35)], [.09, .10, .03], pick(5, 3), 3, col=hx(cc[0]) * .8); b.put(o, seed * 1.3, tuple(p), k)


def trolldoll(b, p, k, seed):
    """a small troll of rag and fur, with a big nose and a tail"""
    p = V(*p); o = Bag(); C = (WOOLS[seed % 6], '#8d6b4c', '#5b4636'); o += OUT_.ball((0, 0, .36), np.array([.26, .22, .34]), 3 + seed, hx(C[1]), pick(9, 5), pick(7, 4), .12, 0.0); o += OUT_.ball((0, -.02, .80), np.array([.22, .20, .20]), 5 + seed, hx('#c79a70'), pick(9, 5), pick(7, 4), .08, 0.0); o += OUT_.ball((0, -.24, .78), np.array([.07, .12, .07]), 7, hx('#c98262'), pick(7, 4), pick(5, 3), .05, 0.0); o += [OUT_.ball((sg * .22, 0, .84), np.array([.09, .03, .07]), 8, hx('#c79a70'), 6, 4, .05, 0.0) for sg in (-1, 1)]; o += [tube([(sg * .22, 0, .52), (sg * .36, -.06, .36), (sg * .34, -.10, .20)], [.06, .055, .06], pick(5, 3), 3, col=hx(C[1])) for sg in (-1, 1)]; o += [OUT_.ball((sg * .12, -.08, .05), np.array([.10, .15, .06]), 9, hx(C[2]), 6, 4, .05, 0.0) for sg in (-1, 1)]; o += lathe([(.25, .22), (.27, .30), (.24, .42), (.22, .42)], pick(10, 5), C[0]); R = np.random.RandomState(seed); o += [tube([(0, 0, .92), V(0, 0, .96) + V(R.uniform(-.14, .14), R.uniform(-.05, .14), .10), V(0, 0, .88) + V(R.uniform(-.28, .28), R.uniform(-.05, .24), .22)], [.03, .022, .006], 3, 3, col=hx(C[2])) for _ in range(pick(16, 5))]; b.put(o, .2 * (seed - 1), tuple(p), k)


def boat_(b, p, k, seed):
    T = np.linspace(-1, 1, pick(11, 5)); w = lambda t: .26 * max(0, 1 - abs(t) ** 2.4) + .01; P = np.array([[(t, -w(t), .24 + .22 * t * t), (t, -w(t) * .6, .06 + .12 * t ** 4), (t, 0, .02 + .20 * t ** 4), (t, w(t) * .6, .06 + .12 * t ** 4), (t, w(t), .24 + .22 * t * t)] for t in T]); C = hx(PALE[seed % 3]); o = Bag(); s = net(P, C); s2 = net(P * V(1, .92, 1) + V(0, 0, .012), C * .8, flip=True); s.normals(); s, s2 = (s, s2) if s.n[:, 2].mean() < 0 else (net(P, C, flip=True), net(P * V(1, .92, 1) + V(0, 0, .012), C * .8)); o += [s, s2]; o += tube([(0, 0, .04), (0, 0, .95)], [.028], 5, 1, col=hx(PALE[0])); q = np.array([[(x, .02 - .07 * math.sin(v * 3.1), .40 + v * .5) for v in (0, .5, 1)] for x in (-.30, -.1, .1, .30)]); cq = np.array([[hx(MADDER if i % 2 else MILK)] * 3 for i in range(4)]); o += [net(q, cq), net(q + V(0, .008, 0), cq, flip=True)]; b.put(o, .25, tuple(V(*p) - V(0, 0, .02)), k * .55)
for k_ in (1, 2, 3): piece('cold_stall_%d' % k_, stall(k_))


def toys(b):
    """what the children left on a hide by the wall: a horse, a troll, a boat, a top"""
    thing_('cold_toys'); furry(b, (0, 0, .02), .62, .46, 4, .2, .035); horse(b, (-.22, -.10, .05), .13, 1, PALE); horse(b, (-.36, .12, .05), .09, 3, '#cfc6b2'); trolldoll(b, (.10, .08, .05), .34, 0); boat_(b, (.34, -.14, .07), .40, 1); b += lathe([(.001, 0), (.05, .06), (.06, .09), (.014, .11), (.01, .16), (.001, .16)], pick(10, 5), MADDER, (.02, -.24, .05)); ball_(b, (.36, .16, .12), .07, WOAD, 3); dry(b.wood)
piece('cold_toys', toys)


def snowtroll(b):
    """a troll the children made of snow: great nose, arms of birch, a tail; somebody gave him a scarf"""
    d = thing_('cold_snowtroll'); G = lambda c, r, s_, a=9: b.white(paintsnow(OUT_.ball(V(*c), np.array(r, float), s_, hx(SNOW), pick(16, 7), pick(12, 5), .10, 0.0), s_)); G((0, 0, .46), (.62, .56, .52), 1); G((0, -.02, 1.12), (.46, .42, .42), 2); G((0, -.08, 1.66), (.36, .33, .31), 3); G((0, -.52, 1.60), (.17, .36, .17), 4); G((.18, .55, .22), (.16, .42, .15), 5); [G((sg * .42, .02, 1.78), (.17, .08, .24), 6 + sg) for sg in (-1, 1)]; [G((sg * .30, -.34, .10), (.22, .30, .14), 9 + sg) for sg in (-1, 1)]
    b += [OUT_.ball((sg * .13, -.37, 1.76), .042, 1, hx('#2b2624'), 7, 5, .1, 0.0) for sg in (-1, 1)]; b += [OUT_.ball((x, -.385 + abs(x) * .25, 1.455 + .5 * x * x), .020, 1, hx('#2b2624'), 6, 4, .1, 0.0) for x in np.linspace(-.17, .17, 7)]
    for sg in (-1, 1): Q = [(sg * .36, -.04, 1.24), (sg * .72, -.16, 1.36 + sg * .10), (sg * 1.0, -.26, 1.60 + sg * .16)]; b += tube(Q, [.028, .022, .012], pick(6, 3), 4, col=hx('#6f5a4c')); b += [tube([Q[2], V(*Q[2]) + V(sg * .12 + x, -.04, .13)], [.011, .004], 4, 1, col=hx('#6f5a4c')) for x in (-.10, 0, .09)]
    b += [tube([V(0, -.08, 1.93), V(x * .4, y * .3 - .06, 2.05), V(x, y - .04, 2.02 + z)], [.014, .010, .004], 4, 2, col=hx('#5d4a45')) for x, y, z in ((-.22, .1, .06), (-.12, -.05, .14), (.02, .1, .18), (.13, -.04, .13), (.24, .1, .05))]; b += tube([(math.cos(a) * .35, -.05 + math.sin(a) * .33, 1.42 + .02 * math.sin(a * 3)) for a in np.linspace(0, PI2, 15)], [.052], pick(7, 4), pick(24, 9), col=hx(MADDER)); b += tube([(.20, -.33, 1.41), (.24, -.44, 1.20), (.22, -.45, .98)], [.05, .045, .05], pick(6, 4), 4, col=hx(MADDER)); solid(d, 0, 0, .6, 1.8)
piece('cold_snowtroll', snowtroll)


def loose(name, make, roofed=False, **q):
    """roofed: it stands under a lane's roof, and the season lays no snow on it"""
    def whole(b): make(b, thing_(name, **q)); dry(b.wood) if roofed else 0
    piece(name, whole)
def chairs_(b, d): trollchair(b, (0, 0, 0), 0, 1.0, 3); d['seats'].append(dict(at=[0, .72, .05], yaw=0.0, big=True)) if not far() else 0; solid(d, 0, 0, .5, .75)
loose('cold_trollchair', chairs_, True)
def trolltable(b, d):
    b += [beam((-1.15, -.42 + i * .28, .98), (1.15, -.42 + i * .28, .98), .272, .09, BOARD, V(0, 0, 1), i, seg=pick(5, 1)) for i in range(4)]; b += [log((x, y, 0), (x * .96, y * .94, .94), .095, .08, PALE, int(x * 3), pick(9, 5), 3) for x in (-.95, .95) for y in (-.34, .34)]; b += [beam((x, -.34, .30), (x, .34, .30), .10, .08, PALE, V(0, 0, 1), 3) for x in (-.93, .93)]; [solid(d, x, 0, .48, 1.0) for x in (-.7, 0, .7)]
loose('cold_trolltable', trolltable, True)
def bench(b, d):
    b += [beam((-1.2, -.12 + i * .22, .45), (1.2, -.12 + i * .22, .45), .215, .07, BOARD, V(0, 0, 1), i, seg=pick(5, 1)) for i in range(2)]; b += [beam((x, -.02, 0), (x, -.02, .42), .36, .09, PALE, V(0, 1, 0), 4) for x in (-.95, .95)]; furry(b, (-.55, 0, .49), .42, .30, 2, .1, .055, .16); furry(b, (.45, 0, .49), .48, .30, 5, -.1, .055, .14); d['seats'] += [dict(at=[x, .50, .02], yaw=0.0) for x in (-.6, .3)] if not far() else []; [solid(d, x, 0, .26, .5) for x in (-.9, -.3, .3, .9)]
loose('cold_bench', bench, True)
def cooking(b, d):
    """the great kettle over an open fire: the snow has gone from round it"""
    A = np.arange(pick(16, 8)) / pick(16, 8) * PI2; P = np.array([np.stack([np.cos(A) * r * (1 + .1 * np.sin(A * 3)), np.sin(A) * r * (1 + .1 * np.cos(A * 2)), np.full(len(A), z)], 1) for r, z in ((1.35, .03), (1.0, .05), (.5, .07), (.01, .08))]); b += up_net(P, lerp(hx('#4a4038'), hx('#6d5f52'), noise(P[..., 0] * 3, P[..., 1] * 3)[..., None]), loop=True)
    for i in range(11): a = i / 11 * PI2; b += turn(ashlar((0, 0, 0), (.17, .13, .12), 1081 + i, ROCKS, pick(3, 1), .0, 3, 4.0, .2), a + 1.57, (math.cos(a) * .60, math.sin(a) * .60, .10))
    for i in range(3): a = i / 3 * PI2 + .5; b += pole((math.cos(a) * 1.05, math.sin(a) * 1.05, .02), (-math.cos(a) * .10, -math.sin(a) * .10, 2.45), .045, .032, SMOKED, i, pick(8, 4), 5); solid(d, math.cos(a) * .95, math.sin(a) * .95, .12, 1.2)
    b += cord([(0, 0, 2.28), (0, 0, 1.28)], .012, '#3a3431'); b += lathe([(.001, .52), (.22, .54), (.40, .68), (.46, .90), (.42, 1.06), (.46, 1.12), (.44, 1.13), (.39, 1.06), (.001, 1.02)], pick(22, 9), '#35312f'); b += tube([(-.44, 0, 1.08), (-.36, 0, 1.24), (0, 0, 1.33), (.36, 0, 1.24), (.44, 0, 1.08)], [.014], pick(6, 3), pick(12, 5), col=hx('#35312f')); b += lathe([(.001, 1.035), (.39, 1.035)], pick(18, 8), '#8d5a34') if not far() else []; b += [log((math.cos(a) * .52, math.sin(a) * .52, .12), (-math.cos(a) * .1, -math.sin(a) * .1, .26), .05, .04, ['#2b2320', '#4a3427'], i, 7, 2, .1, '#6b4630') for i, a in enumerate((.2, 1.5, 2.8, 4.1, 5.3))]; burn(d, (0, 0, .14), .62, 2.8, 12); solid(d, 0, 0, .66, 1.1)
loose('cold_kettle', cooking, True)


# ---------------------------------------------------------------- Skuggaby's copper lamp, as something of his own to hang on a wall (metres from the wall at the hook's plate; -y is out into the room)

COPPER, IRON_ = hx('#b8683a'), hx('#3d3633')
LAMP_Y, FLAME = -.25, V(0, -.25, -.236)
def hammer(a, z, r, seed): return ss(.22, .74, noise(np.cos(a) * r * 78 + seed, np.sin(a) * r * 78, z * 78))          # the blows, each a thumb's breadth: 1 on the crown between them
def beaten(k=1.0, seed=0, r=.085):
    """copper as the hammer left it: pale on the crowns, dark in the dents, a breath of green where it is never rubbed"""
    def colour(a, z, i):
        dent = hammer(a, z, r, seed); old = noise(a * 1.6 + seed + 9, z * 30, 2.0)
        c = COPPER * k * (.62 + .52 * dent)[:, None]; c = lerp(c, hx('#e7a56b'), (dent ** 3 * .38)[:, None]); return lerp(c, hx('#6f8f78'), (ss(.66, .92, old) * .34)[:, None])
    return colour
def close_rows(L, step=.0072):
    """a profile laid with rows close enough for the hammer's marks"""
    P = [V(*L[0])]
    for q in L[1:]: m = 1 if far() else max(1, int(round(np.linalg.norm(V(*q) - P[-1]) / step))); a = P[-1]; P += [a + (V(*q) - a) * (x + 1) / m for x in range(m)]
    return P
def link(c, D, S, ln, w, r):
    """one link of a chain: an eye drawn long, lying in the plane of D and S"""
    return tube([V(*c) + D * math.sin(a) * ln / 2 + S * math.cos(a) * w / 2 for a in np.linspace(0, PI2, 9)], [r], 4, 8, col=IRON_ * 1.15)
def copperlamp(b, d):
    Y = LAMP_Y; o = (0, Y, 0)
    # the plate: a leaf of iron with two nails, the arm out from it with a curl under it, and its tip turned up to hold the ring
    leaf = [(0, .078), (.020, .040), (.027, .0), (.020, -.040), (0, -.078), (-.020, -.040), (-.027, .0), (-.020, .040)]; rim = np.array([[(x * k, y, z * k) for x, z in leaf] for k, y in ((1, .0), (1, -.006), (.72, -.011), (.02, -.012))]); b += net(rim, IRON_ * (.85 + .4 * noise(rim[..., 0] * 90, rim[..., 2] * 90))[..., None], loop=True, flip=True)
    b += [OUT_.ball(V(0, -.011, z), .0065, 3, IRON_ * 1.5, pick(7, 4), pick(5, 3), .1, 0.0) for z in (.046, -.046)]
    arm = [(0, -.004, .004), (0, -.060, .030), (0, -.140, .052), (0, -.215, .044), (0, -.250, .012), (0, -.268, .010), (0, -.284, .032), (0, -.278, .052)]
    b += tube(arm, [.0085, .0080, .0072, .0068, .0066, .0060, .0050, .0032], pick(7, 3), pick(26, 8), col=lambda t, a, p: IRON_ * (.80 + .55 * (np.sin(a * 2 + t * 60) > .3) * (t < .55))[:, None], cap=True)
    b += tube([(0, -.008, -.030), (0, -.040, -.036), (0, -.064, -.016), (0, -.056, .008), (0, -.036, .004), (0, -.038, -.012)], [.0060, .0058, .0050, .0044, .0038, .0026], pick(6, 3), pick(16, 5), col=IRON_, cap=True)
    top, rim_r, rim_z = -.020, .092, -.256
    if not far(): b += link((0, Y, top + .012), V(0, 0, 1), V(1, 0, 0), .040, .030, .0034)
    b += OUT_.ball(V(0, Y, top - .012), .0095, 5, COPPER * .8, pick(9, 4), pick(6, 3), .05, 0.0)
    # three chains from the ring to the bowl's rim, link by link, each second one across
    for i in range(3):
        a = i / 3 * PI2 + math.pi / 2; p, q = V(0, Y, top - .014), V(math.cos(a) * rim_r, Y + math.sin(a) * rim_r, rim_z + .006); L = np.linalg.norm(q - p); D = (q - p) / L; S = unit(np.cross(D, V(0, 0, 1))); U = np.cross(D, S); n = int(L / .0165)
        if far(): b += tube([p, q], [.0032], 3, 1, col=IRON_); continue
        b += [link(p + D * (j + .5) / n * L, D, S if j % 2 else U, L / n * 1.32, .0115, .0021) for j in range(n)]; b += link(q - V(0, 0, .006), V(0, 0, 1), unit(V(math.cos(a), math.sin(a), 0)), .020, .016, .0026)
    # the bowl, beaten out of one sheet: a rolled rim, a drop under it; the oil within
    B = [(.001, -.352), (.007, -.350), (.010, -.343), (.006, -.336), (.012, -.332), (.045, -.324), (.074, -.304), (.090, -.278), (.094, -.258), (.099, -.254), (.099, -.249), (.092, -.247), (.086, -.256), (.080, -.276), (.060, -.290), (.001, -.292)]
    b += lathe(close_rows(B[4:9]), pick(54, 9), beaten(1.0, 2), o, bump=lambda A, z: .050 * (hammer(A, z, .085, 2) - .5)); b += lathe(B[:5], pick(9, 5), COPPER * .9, o); b += lathe(B[8:], pick(26, 9), beaten(1.0, 4), o)
    b += lathe([(.082, -.272), (.001, -.271)], pick(16, 6), '#3a2414', o)
    # a twisted band round it, raised from within
    if not far(): b += tube([(math.cos(a) * .0885, Y + math.sin(a) * .0885, -.281) for a in np.linspace(0, PI2, 25)], [.0034], 6, 48, col=lambda t, a, p: lerp(COPPER * .62, hx('#e2a26a'), ss(-.2, .7, np.sin(a + t * PI2 * 22))[:, None]))
    # the hood over the flame: a bell between the chains, its holes cut as moons and drops, the light coming out of them
    H = [(.071, -.222), (.074, -.219), (.071, -.215), (.066, -.200), (.057, -.180), (.044, -.160), (.028, -.145), (.012, -.137), (.008, -.130), (.011, -.123), (.007, -.115), (.001, -.112)]
    b += lathe(close_rows(H[2:8]), pick(44, 8), beaten(.92, 7, .06), o, bump=lambda A, z: .045 * (hammer(A, z, .06, 7) - .5)); b += lathe(H[:3], pick(28, 8), COPPER * .8, o); b += lathe(H[7:], pick(9, 5), COPPER, o)
    b += lathe([(.071, -.222), (.052, -.184), (.024, -.150), (.001, -.143)][::-1], pick(16, 6), hx('#e08a3c') * .9, o)
    def hole(a, z, w, h, moon_=False):
        r = np.interp(-z, [.112, .137, .145, .160, .180, .200, .215], [.001, .012, .028, .044, .057, .066, .071]) ; dz = .001; r2 = np.interp(-(z + dz), [.112, .137, .145, .160, .180, .200, .215], [.001, .012, .028, .044, .057, .066, .071]); e = V(math.cos(a), math.sin(a), 0); t = V(-math.sin(a), math.cos(a), 0); up = unit(e * (r2 - r) + V(0, 0, dz)); N = unit(np.cross(t, up)); N = N if N @ e > 0 else -N; c = V(0, Y, z) + e * r + N * .0016
        if moon_:          # between two circles that meet in its horns
            g, o_ = .62, .42; g2 = math.atan2(math.sin(g), math.cos(g) - o_); r_ = math.hypot(math.cos(g) - o_, math.sin(g)); u = np.linspace(0, 1, 13)
            P = np.array([[c + t * w * (m + k * math.cos(x)) + up * h * k * math.sin(x) for x in y0 + (PI2 - 2 * y0) * u] for m, k, y0 in ((0, 1, g), (o_, r_, g2))])
        else: A = np.linspace(0, PI2, 10); P = np.array([[c + t * math.sin(x) * w * k0 * (1 - .45 * max(0, math.cos(x))) + up * math.cos(x) * h * k0 for x in A] for k0 in (1.0, .02)])
        for flip in (False, True): s = net(P, hx('#ffc060'), flip=flip); s.w[:] = .80; b.shine(s)
    for i in range(6): a = i / 6 * PI2 - math.pi / 2; hole(a, -.194, .0150, .0150, True) if i % 2 == 0 else hole(a, -.194, .0070, .0130)
    if not far(): [hole(i / 12 * PI2 + .26, -.169 if i % 2 else -.173, .0036, .0044) for i in range(12)]
    # wick and flame
    b += tube([(0, Y, -.274), (.002, Y, -.258)], [.0042, .0036], 5, 2, col=hx('#241a14')); f = lathe([(.001, -.262), (.010, -.254), (.0135, -.243), (.010, -.226), (.004, -.210), (.001, -.200)], pick(10, 5), lambda a, z, i: lerp(hx('#ffe6a0'), hx('#ff9a34'), ss(-.248, -.206, z)[:, None]), o); f.w[:] = .95; b.shine(f)
    lit(d, FLAME, 1.0, 6, True)
# the copper lamp the game has is decor.py's since 2026-12-31 (this one read as eastern): do not lay it over that
piece('copperLamp', lambda b: (copperlamp(b, thing_('copperLamp')), dry(b.wood)), ground=None, vox=.008)


def woodstack(b, d):
    stack(b, (1.6, .30), (-1.6, .30), 1.45, .60, 3); stack(b, (-1.6, .28), (1.6, .28), 1.45, .60, 9); [solid(d, x, 0, .5, 1.5) for x in (-1.2, -.4, .4, 1.2)]
    for x in (-1.68, 1.68): b += [pole((x, y, -.2), (x * 1.01, y, 1.72), .05, .04, SMOKED, int(x) + 3, pick(8, 4), 3) for y in (-.12, .62)]
    b.white(drift([(-1.7, -.35), (0, -.42), (1.7, -.34)], .40, .22, 5))
loose('cold_woodstack', woodstack)
def fence(b, d):
    """round poles laid aslant between pairs of stakes, the snow deep on them: 3 m of it"""
    for x in (-1.5, -.5, .5, 1.5): b += [pole((x + sg * .02, sg * .10, -.3), (x, sg * .10, 1.38), .040, .030, OLDGREY, int(x * 2) + sg, pick(7, 4), 3) for sg in (-1, 1)]; b += [tube([(x, -.13, z), (x + .04, 0, z - .03), (x, .13, z)], [.016], 4, 3, col=hx('#7d6a4c')) for z in (.55, 1.0)] if not far() else []
    for i in range(9):
        x = -1.95 + i * .27; lo, hi = max(0, (-1.62 - x) / 1.9), min(1, (1.72 - x) / 1.9); at = lambda t: V(x + 1.9 * t, .03 * (i % 2) - .015, .10 + 1.10 * t); b += pole(at(lo), at(hi), .042, .034, OLDGREY, i + 9, pick(8, 4), pick(6, 2)); b.white(snowline_([at(lo), at((lo + hi) / 2), at(hi)], .040, i))
    b.white(drift([(-1.6, .05), (0, .12), (1.6, .02)], .50, .30, 6)); d['walls'].append([-1.5, 0, 1.5, 0, .10, 1.15, -1.0]) if not far() else 0
def snowline_(Q, r, seed):
    T = np.linspace(0, 1, pick(12, 4)); P = np.array([spline(np.array(Q, float), t) for t in T]); h = .07 * np.minimum(1, np.minimum(T, 1 - T) * 8) * (.5 + noise(T * 6 + seed, 3)); return paintsnow(up_net(np.array([[p + V(0, y * r, z * r + k * hh) for y, z, k in ((-1.1, .3, 0), (-.9, .8, .6), (0, 1, 1), (.9, .8, .6), (1.1, .3, 0))] for p, hh in zip(P, h)]), V(1, 1, 1)), seed)
loose('cold_fence', fence, size=[3.0, .5])
def hay(b, d):
    b += pole((0, 0, -.3), (.06, 0, 3.6), .075, .045, OLDGREY, 4, pick(9, 5), 5); prof = [(1.0, 0), (1.22, .20), (1.34, .8), (1.32, 1.35), (1.18, 1.85), (.90, 2.28), (.55, 2.58), (.22, 2.74), (.02, 2.78)]; s = lathe([tuple(spline(np.array(prof), t)) for t in np.linspace(0, 1, pick(30, 9))], pick(40, 12), '#a89058', bump=lambda A, z: .10 * (noise(np.cos(A) * 2.4, np.sin(A) * 2.4, z * 2) - .5) * 2); s.c = np.clip(s.c * (.66 + .62 * noise(s.p[:, 0] * 17, s.p[:, 1] * 17, s.p[:, 2] * 5))[:, None], 0, 1); b += s; R = np.random.RandomState(3); P = s.p[(s.p[:, 2] > .1)]; b += tufts(P[R.permutation(len(P))[:80]], np.array([0, 0, -1.0]), 5, .30, 5) if not far() else []; rocksnow(b, s, .34, 4, .42); b.white(drift([(1.2 * math.cos(a), 1.2 * math.sin(a)) for a in np.linspace(0, 5.6, 12)], .5, .30, 8)); solid(d, 0, 0, 1.2, 2.2)
loose('cold_hay', hay)
def upturned(b, d):
    """a boat laid up for the winter, keel to the sky on two trestles, the snow deep on her"""
    Ln = 5.2; W = lambda t: .82 * max(0, 1 - abs(t) ** 2.6) ** .8 + .02; H = lambda t: .58 - .55 * abs(t) ** 4; T = np.linspace(-1, 1, pick(23, 9)); z0 = .62; rows = []
    A = np.linspace(-1, 1, pick(13, 7)); P = np.array([[(t * Ln / 2, W(t) * math.sin(a * 1.5), z0 - .42 * abs(t) ** 2.4 * (abs(a) > .9) * .5 + H(t) * math.cos(a * 1.5) ** .8 * 1.0) for a in A] for t in T]); g = np.array([[hx(['#6d5542', '#5d4737'][int((a + 1) * 6) % 2]) * (.85 + .25 * noise(t * 5, a * 9)) for a in A] for t in T]); s = up_net(P, g); b += s; q = Skin(s.p - V(0, 0, .03), s.f[:, ::-1]); q.c, q.w = s.c * .55, s.w; q.normals(); b += q; b += tube([(t * Ln / 2, 0, z0 + H(t) + .05) for t in np.linspace(-.98, .98, 14)], [.045], pick(6, 4), pick(20, 7), col=hx('#5a4637'))
    b.white(turn(snowsheet(lambda u, v: np.stack([u, v, z0 + np.vectorize(H)(np.clip(u / Ln * 2, -1, 1)) - .62 * np.abs(v) ** 1.7], -1), (-Ln * .43, Ln * .43), (-.50, .50), .26, 5, (.08, .08), .10, .2, .05, step=.3, corner=.4)))
    for x in (-1.4, 1.4): b += beam((x, -.85, z0 - .06), (x, .85, z0 - .06), .13, .12, OLDGREY, V(0, 0, 1), 3); b += [pole((x, y, -.15), (x, y * .92, z0 - .08), .055, .05, OLDGREY, int(x + y * 3), pick(8, 4), 2) for y in (-.72, .72)]; solid(d, x, 0, .75, 1.2)
    solid(d, 0, 0, .7, 1.2); b.white(drift([(-2.4, .75), (0, 1.0), (2.4, .7)], .55, .40, 6)); b.white(drift([(-2.0, -.85), (.5, -.95), (2.2, -.8)], .42, .24, 7))
loose('cold_boat', upturned, size=[5.2, 1.7])


def well(b, d):
    """the well house: four carved posts and a small roof of their own over a curb of stone, the water never quite freezing"""
    n = 12; [b.__iadd__(turn(ashlar((0, 0, 0), (.27, .17, .15), 1101 + i + j * 20, ROCKS, pick(4, 1), .05, 3, 5.0, .14), (i + j * .5) / n * PI2 + 1.57, (math.cos((i + j * .5) / n * PI2) * .92, math.sin((i + j * .5) / n * PI2) * .92, .12 + j * .26))) for j in range(3) for i in range(n)]
    A = np.arange(18) / 18 * PI2; b += up_net(np.array([np.stack([np.cos(A) * r, np.sin(A) * r, np.full(18, .30)], 1) for r in (.80, .3, .01)]), hx('#22384f'), loop=True); b += dry(lathe([(.80, .28), (.82, .80)], 18, ROCKS[2])) if False else []
    for x in (-1.25, 1.25):
        for y in (-1.05, 1.05): b += carvedpost((x, y, 0), 2.55, .12, int(x + y * 2)); solid(d, x, y, .18, 2.5)
        b += beam((x, -1.3, 2.62), (x, 1.3, 2.62), .17, .17, PALE, V(0, 0, 1), 3, seg=3)
    r = Roof(1.35, 2.70, 4.05, -1.25, 1.25, .45, .40, 1.14, .24); r.build(b, 9, .44, None, 1.1, ice=.6); barge(b, r, -1.25 - .33, -1, .18, seed=4, horns=.55); barge(b, r, 1.25 + .33, 1, .18, seed=5, horns=.55); b += log((-1.25, 0, 2.15), (1.25, 0, 2.15), .10, .10, SMOKED, 4, pick(10, 5), 6); b += beam((-1.25, -1.05, 2.15), (-1.25, 1.05, 2.15), .10, .12, PALE, V(0, 0, 1), 5); b += beam((1.25, -1.05, 2.15), (1.25, 1.05, 2.15), .10, .12, PALE, V(0, 0, 1), 6); b += [tube([(-.10 + i * .06, .11 * math.cos(t), 2.15 + .11 * math.sin(t)) for t in np.linspace(0, PI2, 9)], [.014], 4, 9, col=hx('#8a7452')) for i in range(4)] if not far() else []; b += cord([(.08, -.11, 2.12), (.08, -.10, 1.20)], .014, '#8a7452')
    b += lathe([(.001, .86), (.15, .86), (.175, 1.16), (.155, 1.16), (.001, .92)], pick(14, 7), PALE[1], (.08, -.10, 0)); b += [lathe([(.158, .92), (.166, .93), (.170, .97), (.163, .98)], pick(14, 7), SMOKED[0], (.08, -.10, dz)) for dz in (0, .13)]; b += lathe([(.001, 0), (.15, 0), (.18, .30), (.16, .30), (.001, .06)], pick(14, 7), PALE[2], (1.0, -.95, 0)); b.white(turn(join([cushion((math.cos(a) * .92, math.sin(a) * .92, .74), .30, .16, .12, i, a + 1.57, sag=.05) for i, a in enumerate(np.arange(8) / 8 * PI2)]))); b += icicles([(math.cos(a) * .98, math.sin(a) * .98, .62) for a in np.linspace(3.3, 6.1, 9)], 4, .3, .10); c = bracket(b, (-1.25, -1.16, 2.18), (0, -1, 0), 4, .42, .08); lit(d, c, 1.0, 8); [solid(d, math.cos(a) * .6, math.sin(a) * .6, .5, .85) for a in (0, 1.57, 3.14, 4.71)]
loose('cold_well', well, size=[3.4, 3.2])


# ---------------------------------------------------------------- the quay, bridges, stairs

ICEQ = ('#e2f0f5', '#a9cddd', '#6f9fbd', '#3e6d90')
def ring_ice(b, x, y, z, r, seed): s = lathe([(r + .02, z + .16), (r + .10, z + .10), (r + .30, z + .02), (r + .42, z - .06)], pick(14, 7), ICEQ[1], (x, y, 0), bump=lambda A, zz: .25 * (noise(np.cos(A) * 2 + seed, np.sin(A) * 2, 1) - .5)); s.c = lerp(s.c, hx(ICEQ[0]), noise(s.p[:, 0] * 5, s.p[:, 1] * 5)[:, None]); b += s
def quay(kind):
    """4 m of quay along y, 3.4 wide, its deck at 1.05 over the ice (0). 1: a length, 2: its end, with lamps and a ladder"""
    def make(b, d):
        for y in (-1.3, 1.3):
            for x in (-1.5, 1.5): b += log((x * 1.04, y, -1.8), (x, y, 1.0 if kind == 1 or y > 0 else 1.0), .17, .15, SMOKED, int(x + y * 3) + 9, pick(12, 6), pick(8, 3), .05); ring_ice(b, x * 1.02, y, 0, .17, int(x + 3 * y)); solid(d, x, y, .24, .9)
            b += beam((-1.75, y, .90), (1.75, y, .90), .22, .20, PALE, V(0, 0, 1), int(y) + 3, seg=3); b += [beam((-1.5, y, .10), (1.5, y, .78), .09, .10, SMOKED, V(0, 1, 0), 5), beam((1.5, y + .1, .10), (-1.5, y + .1, .78), .09, .10, SMOKED, V(0, 1, 0), 6)]
        n = 13; [b.__iadd__(beam((-1.72 + vj(i), -2 + (i + .5) * 4 / n, 1.03), (1.72 + vj(i + 9), -2 + (i + .5) * 4 / n, 1.03), 4 / n - .02, .07, OLDGREY, V(0, 0, 1), i + 30, seg=pick(4, 1))) for i in range(n)]; slab(d, -1.72, 1.72, -2, 2, 1.07)
        for sg in (-1, 1): b.white(turn(snowsheet(lambda u, v: np.stack([v + sg * 1.38, u, u * 0 + 1.06], -1), (-2.0, 2.0), (-.28, .28), .13, kind + sg, (.0, .05), .05, .10, .05, step=.3, corner=.05))); b.white(icicles([(sg * 1.75, -1.9, 1.0), (sg * 1.75, 1.9, 1.0)], kind + sg + 5, .55, .14, .8))
        b.white(cushion((.3, .9, 1.05), .55, .34, .09, 4, .4, sag=0))
        if kind == 2:
            for x in (-1.5, 1.5): b += carvedpost((x, -1.72, .9), 2.35, .13, int(x) + 5); c = bracket(b, (x, -1.72 - .10, 2.85), (0, -1, 0), int(x) + 4, .5, .08); lit(d, c, 1.3, 10); solid(d, x, -1.72, .2, 3.0); b.white(cushion((x, -1.72, 3.25), .19, .19, .20, 5))
            for x in (-.5, .5): b += log((x, -1.86, .8), (x, -1.86, 1.62), .11, .10, SMOKED, 7, pick(10, 5), 2); b.white(cushion((x, -1.86, 1.60), .14, .14, .13, 6)); b += tube([(x + math.cos(t) * .125, -1.86 + math.sin(t) * .125, 1.18 + .012 * t) for t in np.linspace(0, PI2 * 3, 30)], [.020], 5, pick(40, 12), col=hx('#a08a62')) if not far() else []; solid(d, x, -1.86, .16, 1.6)
            b += [beam((sg * .24, -2.03, -.6), (sg * .24, -2.03, 1.12), .06, .07, PALE, V(0, -1, 0), 3) for sg in (-1, 1)]; b += [beam((-.24, -2.05, z), (.24, -2.05, z), .05, .05, PALE, V(0, 0, 1), 3) for z in (.12, .42, .72, 1.02)]
        else: b += beam((-1.60, -2, 1.13), (-1.60, 2, 1.13), .12, .12, PALE, V(0, 0, 1), 8, seg=3); b += beam((1.60, -2, 1.13), (1.60, 2, 1.13), .12, .12, PALE, V(0, 0, 1), 9, seg=3)
    return make
def vj(i): return .05 * (noise(i * 1.7, 3.3) - .5) * 2
loose('cold_quay_1', quay(1), size=[3.6, 4.0]); loose('cold_quay_2', quay(2), size=[3.6, 4.0])


def bridge(b, d):
    """a small arched bridge over a cleft or a frozen brook: 6 m from the one bank to the other along y, 2.6 wide, its ends at 0, its middle at .62"""
    z = lambda y: .62 * (1 - (y / 3.0) ** 2)
    for sg in (-1, 1): b += tube([(sg * 1.15, y, z(y) - .26) for y in np.linspace(-3.3, 3.3, 9)], [.17, .15, .17], pick(11, 5), pick(20, 6), col=lambda t, a, p: lerp(hx(SMOKED[0]), hx(SMOKED[1]), noise(p[:, 0] * 9, p[:, 1] * 1.5, p[:, 2] * 9)[:, None]))
    n = 21
    for i in range(n): y = -3.0 + (i + .5) * 6 / n; a = math.atan(-.62 * 2 * y / 9); dy = math.cos(a) * .125; dz = math.sin(a) * .125; P0, P1 = (-1.30 + vj(i), y, z(y) - .05), (1.30 + vj(i + 7), y, z(y) - .05); b += beam(P0, P1, 6 / n - .015, .07, OLDGREY, V(0, -math.sin(a), math.cos(a)), i + 40, seg=pick(3, 1))
    for i in range(6): y0, y1 = -3 + i, -2 + i; slab(d, -1.3, 1.3, y0, y1, z(y1) - .01, z(y0) - .01)
    for sg in (-1, 1):
        for y in (-2.7, -.95, .95, 2.7): b += carvedpost((sg * 1.24, y, z(y) - .3), 1.42, .075, int(y * 3) + sg, foot=False, band=(.6, .9)); solid(d, sg * 1.24, y, .12, z(y) + 1.1)
        Q = [(sg * 1.24, y, z(y) + 1.0) for y in np.linspace(-2.95, 2.95, 9)]; b += tube(Q, [.055], pick(8, 4), pick(18, 6), col=hx(PALE[0])); b += tube([(x, y, q - .42) for x, y, q in Q], [.035], pick(6, 4), pick(14, 5), col=hx(PALE[1])); b.white(snowline_(Q, .055, sg + 2)); b.white(turn(snowsheet(lambda u, v: np.stack([v + sg * 1.06, u, .62 * (1 - (u / 3) ** 2) - .02], -1), (-2.95, 2.95), (-.14, .14), .10, 3 + sg, (.0, .04), .04, .08, .04, step=.35, corner=.05))); b.white(icicles([(sg * 1.30, y, z(y) - .14) for y in np.linspace(-2.2, 2.2, 7)], sg + 9, .55, .13, .85)); d['walls'].append([round(sg * 1.27, 2), -2.9, round(sg * 1.27, 2), 2.9, .06, 1.4, -1.0]) if not far() else 0
        for y in (-3.1, 3.1): b += turn(ashlar((0, 0, 0), (.52, .36, .40), int(y) + sg + 1130, ROCKS, pick(5, 2), .1, 4, 3.6, .25), .2 * sg, (sg * 1.35, y, -.18)); b.white(cushion((sg * 1.40, y, .18), .46, .34, .18, int(y) + sg + 3, sag=0))
loose('cold_bridge', bridge, size=[2.9, 6.6])


def stairs(b, d):
    """steps hewn in the rock, 4.4 m wide between low walls of stone: up 1.08 over 2.40 along y. One stands on the next (at y + 2.4, 1.08 higher) for as long a flight as is wanted; under a lane's roof"""
    R = np.random.RandomState(1141); n = 6
    for i in range(n):
        z = (i + 1) * .18; y0 = -1.2 + i * .40; xs = np.r_[-2.2, np.sort(R.uniform(-1.6, 1.6, 2)), 2.2]
        for k in range(3): a, c = xs[k], xs[k + 1]; b += ashlar(((a + c) / 2, y0 + .23, z - .16), ((c - a) / 2 - .008, .245, .17), 1141 + i * 5 + k, ROCKS, pick(4, 1), .0, 2, 12.0, .05)
        slab(d, -2.2, 2.2, y0, y0 + .40, z); X = np.linspace(-2.1, 2.1, pick(20, 7)); w = .10 + .16 * noise(X * 1.3 + i, 3.3) + .30 * ss(1.2, 2.1, np.abs(X)); P = np.array([[(x, y0 + .44, z + .10 * min(1, q * 4)), (x, y0 + .44 - q * .5, z + .09 * min(1, q * 4)), (x, y0 + .44 - q, z + .005)] for x, q in zip(X, w)]); b.white(paintsnow(up_net(P[:, ::-1], V(1, 1, 1)), i))
    for sg in (-1, 1):
        for i in range(3): y = -.80 + i * .80; z = .45 + i * .36; b += turn(ashlar((0, 0, 0), (.27, .42, .42), 1160 + i + sg * 5, ROCKS, pick(5, 2), .1, 3, 6.0, .14), 0, (sg * 2.42, y, z)); b.white(cushion((sg * 2.42, y, z + .38), .30, .46, .20, i + sg + 2, sag=.05))
        d['walls'].append([round(sg * 2.42, 2), -1.2, round(sg * 2.42, 2), 1.2, .24, 2.0, -1.0]) if not far() else 0
    b += up_net(np.array([[(-2.2, -1.2, -.12), (2.2, -1.2, -.12)], [(-2.2, 1.2, .95), (2.2, 1.2, .95)]]), hx('#4d4a50'))
loose('cold_stairs', stairs, size=[5.2, 2.4])


def ramp(b, d):
    """logs laid crosswise up a slope, for sledges and for those with great feet: 4.4 wide, up 1.08 over 4.0 along y"""
    n = 22
    for i in range(n): y = -2 + (i + .5) * 4 / n; z = (y + 2) / 4 * 1.08; b += log((-2.2 + vj(i), y, z - .055), (2.2 + vj(i + 9), y, z - .055), .088, .080, OLDGREY, i + 50, pick(9, 5), pick(5, 1), .04)
    slab(d, -2.2, 2.2, -2, 2, 1.09, .02); b.white(cushion((-1.2, .2, .55), .6, .5, .10, 4, sag=0)) if False else 0
    for sg in (-1, 1): b += log((sg * 2.28, -2.1, -.02), (sg * 2.28, 2.1, 1.11), .13, .12, SMOKED, 5 + sg, pick(10, 5), 6); b.white(snowline_([V(sg * 2.28, -2.0, .0), V(sg * 2.28, 0, .55), V(sg * 2.28, 2.0, 1.08)], .13, sg + 3))
loose('cold_ramp', ramp, size=[4.8, 4.0])


# ---------------------------------------------------------------- the cave's mouth, round the great hall

def hallrock(b, d):
    """the mountain over the hall: the hall's back half (cold_hall, the same middle and turn) stands in it, and behind its open back the way goes on in, 7 m wide and 5.4 high, to y 24. Its foot goes into the slope on both sides and behind"""
    void = [((-6.7, -12, -1), (6.7, 10.6, 5.6)), ((-5.6, -12, 5.0), (5.6, 10.4, 8.6)), ((-3.6, -12, 8.0), (3.6, 10.2, 11.2)), ((-1.7, -12, 10.6), (1.7, 10.0, 13.6))]; R = np.random.RandomState(12); bored = [((R.uniform(-.25, .25), 10.6 + i * 2.7, 1.5), (R.uniform(3.7, 4.2), 2.7, R.uniform(3.6, 4.6))) for i in range(7)]
    s = crag((0, 14.0, 3.0), (15.5, 12.0, 15.5), 7, pick(40000, 4600), pick(.27, .52), void, [((-12.5, 9.0, 1.0), (7.0, 8.0, 8.5)), ((12.0, 10.0, 1.0), (7.5, 8.5, 10.5)), ((-6.0, 16, 4), (9, 8, 13))], planes=18, rough=.26, bored=bored); inn = lambda p: (p[:, 1] > 2.0) & (p[:, 1] < 26) & (np.abs(p[:, 0]) < 7.1) & (p[:, 2] < 13.9 - np.abs(p[:, 0]) * 1.25) | (p[:, 1] > 9) & (np.abs(p[:, 0]) < 4.8) & (p[:, 2] < 6.8); rockpaint(s, 4, inn, .8); b += s; rocksnow(b, s, .75, 4, .50)
    for sg in (-1, 1): d['walls'] += [[sg * 7.2, -9.6, sg * 9.5, -2.0, .8, 9.0, -1.0], [sg * 3.6, -24, sg * 3.6, -10.6, .3, 9.0, -1.0]] if not far() else []
    d['rooms'] = [dict(x0=-3.5, x1=3.5, z0=-26.0, z1=-10.0, y=.10, eave=4.4, ridge=5.4, along=0)]; d['slabs'] += [dict(x0=-3.5, x1=3.5, z0=-26.0, z1=-10.0, y=.10)] if not far() else []
    Y = np.linspace(9.6, 26, pick(18, 6)); X = np.linspace(-4.3, 4.3, pick(12, 4)); P = np.array([[(x, y, .10 + .03 * noise(x * 2, y * 2)) for x in X] for y in Y]); b += dry(up_net(P, lerp(hx('#5d5759'), hx('#857d78'), noise(P[..., 0] * 1.3, P[..., 1] * 1.3)[..., None])))
    for y in (13.0, 18.5):
        for sg in (-1, 1): b += dry(carvedpost((sg * 3.05, y, .1), 4.3, .24, int(y) + sg)); solid(d, sg * 3.05, y, .32, 4)
        b += dry(beam((-3.4, y, 4.5), (3.4, y, 4.5), .30, .32, PALE, V(0, 0, 1), 4, seg=4)); c = V(2.45, y - .3, 2.75); b += beam((2.95, y - .3, 3.28), (2.40, y - .3, 3.28), .07, .08, WALNUT, V(0, 0, 1), 3); b.put(lantern((0, 0, 0), 1.5, int(y), .16), 0, tuple(c)); lit(d, c, 1.7, 11, True)
loose('cold_hall_rock', hallrock, size=[30, 26])


# ---------------------------------------------------------------- the boathouse

def faering(b, Ln=5.4, seed=0):
    """a rowing boat of three strakes a side, right way up, her keel at 0"""
    W = lambda t: .80 * max(0, 1 - abs(t) ** 2.4) ** .85 + .015; sheer = lambda t: .56 + .42 * abs(t) ** 2.6; keel = lambda t: .06 + .52 * abs(t) ** 5; T = np.linspace(-1, 1, pick(27, 9))
    def at(t, u): a = u * 1.5; return V(t * Ln / 2, W(t) * math.sin(a), keel(t) + (sheer(t) - keel(t)) * (1 - math.cos(a)) ** .9)
    for sg in (-1, 1):
        for i in range(3):
            u0, u1 = i / 3, (i + 1.12) / 3; col = vary(['#6d5542', '#7a604a', '#5d4737'][i], np.random.RandomState(i + seed), .06); P = []
            for t in T: p0, p1 = at(t, u0), at(t, min(u1, 1.02)); e = unit(np.cross(p1 - p0, V(1, 0, 0))); e = e if e[1] > 0 else -e; P.append([p0 + e * .008, p0 + e * .028, p1 + e * .028, p1 + e * .006])
            P = np.array(P) * V(1, sg, 1); s = net(P, np.clip(col * (.85 + .25 * noise(P[..., 0] * 1.5 + i, P[..., 2] * 9))[..., None], 0, 1), loop=True, flip=sg > 0); b += s
        b += tube([at(t, 1.0) * V(1, sg, 1) + V(0, 0, .02) for t in T], [.032], pick(6, 4), pick(26, 8), col=hx('#8a6d50'))
    for t in (-.52, -.18, .18, .52): b += tube([at(t, abs(q)) * V(1, .97 * (np.sign(q) if q else 1), 1) + V(0, 0, .02) for q in np.linspace(-1, 1, pick(15, 7))], [.030], pick(6, 4), pick(14, 6), col=hx('#8a6d50'))
    for t in (-.45, 0.05, .50): w = W(t) * .93; b += beam((t * Ln / 2, -w, .40), (t * Ln / 2, w, .40), .20, .035, BOARD, V(0, 0, 1), 3)
    b += tube([(t * Ln / 2 * (1 + .05 * abs(t) ** 6), 0, keel(t) - .03 + .52 * max(0, abs(t) - .93) / .07) for t in np.linspace(-1, 1, 25)], [.045], pick(7, 4), pick(36, 10), col=hx('#5a4637')); b += [pole((-1.7, sg * .42, .50), (1.9, sg * .30, .55), .024, .020, PALE, sg + 3, pick(7, 4), 3) for sg in (-1, 1)]; b += [beam((1.5, sg * .33, .545), (2.15, sg * .285, .56), .11, .022, PALE, V(0, 0, 1), sg + 5) for sg in (-1, 1)]


def boathouse(b):
    """open to the water under a great bargeboard, its walls of stone below and log above"""
    h = House('cold_boathouse', 5.6, 8.8, 3.0, 6.2, .15, 0.0, .3, .75, (1.3, .6), 1.14, seed=105); h.holes[0] = [(.35, 5.25, -1, 9)]
    for i in (1, 2, 3): at, way, L = line(h.sides[i]); b += footing([tuple(at(t)) for t in np.linspace(0, L, 9)], -.6, .95, .42, 105 + i, size=(.28, .5)); b += logwall(h.sides[i], .90, 2.98 if i != 2 else 3.10, .15, 1, [], 105 + i, i == 2)
    for x in (-2.75, 2.75): b += carvedpost((x, h.y0 - .55, -.2), 3.15, .20, int(x) + 5); h.d['solids'].append([x, round(.55 - h.y0, 2), .28, 4]) if not far() else 0; b += knee((x * .95, h.y0 - .55, 1.9), (x * .55, h.y0 - .55, 2.92), .10, .15, PALE, 3, (x * .2, 0, .5)); b += beam((x, h.y0 - 1.2, 3.0), (x, h.y0 + .4, 3.0), .20, .22, PALE, V(0, 0, 1), 3)
    b += beam((-3.0, h.y0 - .55, 3.02), (3.0, h.y0 - .55, 3.02), .26, .28, PALE, V(0, 0, 1), 9, seg=5); b += plait((-2.5, h.y0 - .69, 3.02), (2.5, h.y0 - .69, 3.02), .18, (0, -1, 0), WORN, None, 3, 10, .3, .03, 4); h.gable(b, h.y1, 1, 3.05, [], 107); h.gable(b, h.y0 - .45, -1, 3.15, [], 108); h.roof.build(b, 105, .55, None, 1.05); barge(b, h.roof, h.y0 - 1.23, -1, seed=12); barge(b, h.roof, h.y1 + .60, 1, seed=13, plaited=False); face(b, h, h.y0 - .50, 4.7, .75, 3); h.drifts(b, 1, .5, 8.3, .8, .65, 4); h.drifts(b, 2, .3, 5.3, .8, .7, 5); h.drifts(b, 3, .4, 8.4, .75, .6, 6); c = bracket(b, (2.75, h.y0 - .75, 2.55), (0, -1, 0), 4, .45, .08); lit(h.d, c, 1.2, 9); h.collide(); return h


def boathouse_in(b, h):
    P = np.array([[(x, y, .03 + .03 * noise(x * 2, y * 2)) for x in np.linspace(-2.7, 2.7, 12)] for y in np.linspace(-4.9, 4.3, 18)]); b += up_net(P, lerp(hx('#5d5147'), hx('#87776a'), noise(P[..., 0] * 1.3, P[..., 1] * 1.3)[..., None]))
    for i in range(6): b += log((-1.5, -4.2 + i * 1.35, .09), (1.5, -4.2 + i * 1.35, .09), .085, .08, OLDGREY, i + 3, 9, 4)
    o = Bag(); faering(o, 5.4, 2); b.put(o, math.pi / 2, (-.35, -.5, .16)); [solid(h.d, -.35, y, .62, 1.0) for y in (-2.4, -1.2, 0, 1.2)]
    for y in (-2.6, .6): b += beam((-2.7, y, 3.05), (2.7, y, 3.05), .20, .22, SMOKED, V(0, 0, 1), 5, seg=4)
    b += log((-1.3, -3.6, 3.27), (-1.0, 3.9, 3.27), .09, .06, PALE, 8, 9, 6); b += [pole((1.0 + i * .13, -3.4, 3.22), (1.1 + i * .13, 1.6, 3.22), .026, .022, PALE, i, 7, 4) for i in range(5)]; swag(b, (2.55, -3.6, 2.5), (2.55, 2.8, 2.5), .35, lambda bb, p, i: ball_(bb, p - V(.06, 0, .07), .075, ('#8d6b48', '#6d5542')[i % 2], i), 3, .32)
    X = np.linspace(-3.4, 2.6, 34); N_ = np.array([[(2.52 - .10 * k, y, 2.48 - .35 * 4 * ((y + 3.6) / 6.4) * (1 - (y + 3.6) / 6.4) - k * (.62 + .10 * math.sin(y * 3))) for k in np.linspace(0, 1, 9)] for y in X])
    for i in range(0, len(X), 1): b += tube(N_[i], [.006], 3, 8, col=hx('#a08a62'))
    for k in range(1, 9): b += tube(N_[:, k], [.006], 3, 30, col=hx('#a08a62'))
    shelf_(b, (-1.4, 4.12, 1.35), (1, 0, 0), (0, -1, 0), 2.4, 9, 3); props(h, ('barrel', 2.15, 3.7, .05, 0), ('barrel', 1.55, 3.85, .05, 40), ('bucket', -2.3, 2.6, .05, 0), ('crate', 2.25, -2.9, .05, 80)); c = V(0, 2.4, 2.35); b += cord([(0, 2.4, 3.0), (0, 2.4, 2.70)], .010, '#3a3431'); b.put(lantern((0, 0, 0), 1.1, 6, .10), .5, tuple(c)); lit(h.d, c, 1.2, 8, True)
house('cold_boathouse', boathouse, boathouse_in)
