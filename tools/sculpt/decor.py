"""KEEP=1 blender -b --factory-startup -P tools/sculpt/decor.py -- <work>/decor [names] : the decorations he sets about his house (Robin, 2026-12-31: "Add some more decorations (i saw the shields and supportbeams etc)"), laid out by game/src/decor.gd.
What was there already in the villages is used as it is (hangings, sacks, skeps, onions, runestones); these are what lacked:
  on a wall (y nought its face, z nought the middle of the thing): decoRack weapons on pegs, decoPegs two forks for one thing he owns, decoWreath, decoBannerA/B, decoShelf, decoLampW a lantern on a bracket, decoBowlW a bowl of oil on one
  under a beam (z nought where it hangs): decoLampO; decoCord a metre of cord, drawn out as long as it has to be
  at a window or a door (y nought the wall's middle line, z nought its foot): decoBoxA/B flowers under a window, decoFrame0/1 carved boards round a door, round a window
  along a wall (y nought its face, z nought the ground): decoStack0/1 firewood, high and low, decoHops, decoWoodbine what climbs a trellis
  on the ground: decoTubA/B flowers in half a barrel, decoPatch flowers in the grass, decoRose a dog rose, decoHerbs a bed with a wattle edge, decoMat, decoPostH a post with a horse's head, decoPoleA/B a banner on a pole (the cloth's w is how much the wind has of it), piece.whites.0/1 whitewashed stones, decoLampT a lantern that stands
x along the wall, z up, the outside toward -y; in what shines a corner's w is how much. Brought in by tools/sculpt/one.sh."""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
Y = lambda f, a, b: exec(_head_(f, a, b), globals())
def _head_(f, a, b): s = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f), encoding='utf8').read().replace('\r\n', '\n'); i = s.index(a); return s[i:s.index(b, i)]
Y('village.py', 'def ground(', '\nif want('); Y('village.py', 'def flower(', "if want('flowerBed_1'")
Y('village.py', 'def leaf2(', 'def cabbage(')
Y('village_in.py', 'BEAR, WOLF', 'def spiral(')
Y('village_in.py', 'def crock(', 'def potrow('); Y('village_in.py', 'def fringe(', '\nif want('); Y('village_in.py', 'def band(pen', 'def zig(')
PALE = ['#a98f69', '#97805c', '#b59b74']; DARKW = ['#6b523c', '#5d4733', '#775d45']; FROMWALL = V(0, -1, 0)

def out(name, L, vox=.02, k=.5, ground=None, glow=False, sway=False, share=.30):
    """near and far; glow and sway keep the corners' w"""
    if not want(name): return
    s = join(L); s.w = np.maximum(s.w, 0) if glow or sway else s.w * 0
    keep = s.c.copy(); lit = s.w > .5; ao(s, vox, k, ground)
    if glow: s.c[lit] = keep[lit]
    O.add(name, s, distant(s, max(260, int(len(s.f) * share))))
def nail(p, d=FROMWALL, r=.012): return stud(p, d, r, r, '#4a4a4c')
def pegw(x, z, l=.11, r=.0125, up=.010): return log((x, .015, z), (x, -l, z + up), r, r * .9, ['#7f6344'], None, 7, 2, .04, end=ENDW)
def both(q, dark=.82): b = Skin(q.p.copy(), q.f[:, ::-1].copy()); b.c, b.w, b.n = q.c * dark, q.w, -q.n; return [q, b]
def pickc(R, k, cc, a=.84, b=1.16): return np.array([hx(c) for c in cc])[R.randint(len(cc), size=k)] * R.uniform(a, b, k)[:, None]

# ---------------------------------------------------------------- weapons on their pegs
def blade(a, b, w, t, c0='#8d9194', c1='#c3c6c7'):
    """a flat blade from a to b, its two edges bright"""
    a, b = V(*a), V(*b); D, S, U = frame(a, b, FROMWALL); R_ = []
    for u in np.linspace(0, 1, 9): h = w / 2 * (1 - .10 * u) * (1 - ss(.80, 1.0, u) * .94) * (.55 + .45 * ss(0, .18, u)); c = a + (b - a) * u; R_.append([c - S * h, c + U * t, c + S * h, c - U * t])
    R_ = np.array(R_); m = len(R_); f = [t_ for i in range(m - 1) for k in range(4) for t_ in ((i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4), (i * 4 + k, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k))]; s = Skin(R_.reshape(-1, 3), f); s.normals()
    if ((s.p - s.p.mean(0) - np.outer((s.p - s.p.mean(0)) @ D, D)) * s.n).sum(1).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    C = np.zeros_like(R_); C[:, 0::2] = hx(c1); C[:, 1::2] = hx(c0); s.c = np.clip((C * (.88 + .2 * noise(R_[..., 0] * 30, R_[..., 2] * 30))[..., None]).reshape(-1, 3), 0, 1); s.w = np.zeros(len(s.p)); return s
def forkhook(x, z, c='#7f6344', s=1.0):
    """a fork grown so, its one arm set in the board, the other to carry"""
    return tube([V(x, -.030, z - .035 * s), V(x, -.070 * s, z - .034 * s), V(x, -.110 * s, z - .016 * s), V(x, -.130 * s, z + .030 * s), V(x, -.136 * s, z + .055 * s)], [.0150 * s, .0145 * s, .0135 * s, .0115 * s, .009 * s], 8, 12, lambda t, a, p: np.array([hx(c)]) * (.80 + .40 * noise(p[:, 0] * 60, p[:, 1] * 40, p[:, 2] * 40))[:, None], cap=True)
def rack():
    L = [plank((-.64, -.022, z), (.64, -.022, z), .085, .034, FROMWALL, c=DARKW, knots=1, seg=6) for z in (.24, -.06)]
    for z in (.24, -.06): L += [nail((s * .58, -.040, z), r=.010) for s in (-1, 1)]
    L += knot((-.52, -.040, .24), (.52, -.040, .24), .045, FROMWALL, '#a58455', .17, 8)
    for s in (-1, 1): L += [forkhook(s * .40, .355), timber((s * .40, -.020, .27), (s * .40, -.020, .39), .055, .032, FROMWALL, c=DARKW, ch=.008, seg=2)]      # the spear lies along the top on two wooden hooks
    L.append(log((-.74, -.090, .352), (.55, -.090, .352), .0145, .0135, ['#a98b5f', '#9a7c52'], 7, 9, 9, .03, end=ENDW)); L += [tube([V(.52, -.090, .352), V(.60, -.090, .352), V(.66, -.090, .352)], [.0180, .0150, .008], 9, 5, hx('#6d7073'), cap=True), blade((.63, -.090, .352), (.92, -.090, .352), .062, .008), cord([V(.505 - .0032 * i, -.090 + math.cos(i * 1.2) * .0165, .352 + math.sin(i * 1.2) * .0165) for i in range(26)], .0035, '#8d7450')]
    for dx in (-.026, .026): L.append(pegw(-.40 + dx, .215, .095, .009))      # an axe hangs by its beard on a pair of pegs, a sword in its sheath by its belt, a knife beside it
    ax_ = axe((-.40 + .10, -.075, .235), (0, 0, -1), (-1, 0, 0), .60, 5); L += ax_ if isinstance(ax_, list) else [ax_]
    x = .10; L.append(pegw(x, .225, .10, .011)); sh = lambda t, a, p: hx('#5a3f2c') * (.80 + .35 * noise(np.cos(a) * 3, np.sin(a) * 3, t * 9))[:, None]
    M = rot(0, .20, 0); hang = V(x, -.058, .12); q = lambda *p: hang + M @ V(*p)
    f = tube([q(0, 0, .0), q(0, 0, -.30), q(0, 0, -.58), q(0, 0, -.66)], [.036, .034, .028, .010], 10, 12, sh, cap=True); f.p = f.p - np.outer((f.p - hang) @ FROMWALL, FROMWALL) * .55; f.normals(); L.append(f)
    L += [timber(q(-.052, 0, .012), q(.052, 0, .012), .024, .022, FROMWALL, c=['#5f6265'], ch=.004, seg=1), log(q(0, 0, .02), q(0, 0, .115), .0125, .0115, ['#4c3626'], 5, 8, 5, .08, end='#4c3626'), ball(q(0, 0, .128), (.034, .016, .019), 5, hx('#6d7073'), 11, 6, .05, 0)]
    L += [ring(q(0, 0, -z), .034, .0065, '#8c6b3a', M @ V(0, 0, 1), 5, 14) for z in (.045, .16)]; L += [ball(q(0, 0, -.655), (.018, .014, .022), 4, hx('#8c6b3a'), 8, 5, .05, 0)]
    L.append(tube([q(-.033, -.004, -.05), V(x - .050, -.075, .19), V(x, -.090, .242), V(x + .052, -.075, .17), q(.033, -.004, -.16)], [.0085], 5, 16, hx('#6b4a30')))
    x = .45; L.append(pegw(x, .225, .08, .009)); L.append(tube([V(x - .012, -.052, .10), V(x - .010, -.062, .20), V(x, -.066, .240), V(x + .010, -.062, .20), V(x + .012, -.052, .10)], [.0055], 5, 12, hx('#6b4a30')))
    k_ = tube([V(x, -.050, .085), V(x, -.050, -.03), V(x + .006, -.050, -.17), V(x + .012, -.050, -.205)], [.020, .024, .017, .006], 9, 9, sh, cap=True); k_.p[:, 1] = -.050 + (k_.p[:, 1] + .050) * .5; k_.normals(); L += [k_, log((x, -.050, .08), (x - .004, -.050, .175), .0125, .0135, ['#b89a68'], 6, 8, 3, .06, end=ENDW), ring((x, -.050, .078), .019, .005, '#8c6b3a', (0, 0, 1), 5, 12)]
    return L
if want('decoRack'): out('decoRack', rack(), .02, .42)
if want('decoPegs'):      # a carved board with two forks: whatever one thing he owns lies in them (game/src/keepsakes.gd)
    L = [timber((-.42, -.020, 0), (.42, -.020, 0), .120, .036, FROMWALL, c=DARKW, ch=.012, seg=7)] + knot((-.14, -.038, 0), (.14, -.038, 0), .062, FROMWALL, '#a58455', .14, 9) + [nail((s * .375, -.038, dz), r=.009) for s in (-1, 1) for dz in (-.036, .036)] + [forkhook(s * .24, .010, s=1.05) for s in (-1, 1)]; out('decoPegs', L, .016, .42)

def wreath():
    """twigs wound in a ring, oak leaves, ears of barley, ox-eyes and cornflowers: what is bound at midsummer (no red bow and berries: that reads as Christmas)"""
    R = np.random.RandomState(8); L = []; r = .225
    for j in range(5): L.append(tube([V(math.cos(a) * (r + .016 * math.sin(a * 5 + j * 1.3)), -.045 + .016 * math.cos(a * 5 + j * 1.3), math.sin(a) * (r + .016 * math.sin(a * 5 + j * 1.3))) for a in np.linspace(0, 6.2832, 34)], [.0085], 5, 40, hx(HAZEL[j % 3]) * R.uniform(.8, 1.1)))
    k = 340; a = R.uniform(0, 6.2832, k); q = R.uniform(0, 6.2832, k); C = np.stack([np.cos(a), a * 0, np.sin(a)], 1); T = np.stack([-np.sin(a), a * 0, np.cos(a)], 1); n = C * np.cos(q)[:, None] + V(0, -1, 0) * np.abs(np.sin(q))[:, None]; P = C * r + V(0, -.045, 0) + n * .022; D = T * .8 + n * R.uniform(.35, .9, k)[:, None]
    L += both(cards(P, D, n, .036, R.uniform(.055, .095, k), pickc(R, k, ('#5f7a3c', '#4f6a35', '#77904a', '#6a7f3a', '#8a9a52')), 0, .30, 1.12))
    k = 90; a = R.uniform(0, 6.2832, k); C = np.stack([np.cos(a), a * 0, np.sin(a)], 1); T = np.stack([-np.sin(a), a * 0, np.cos(a)], 1); n = C * R.uniform(-.5, 1, k)[:, None] + V(0, -1, 0); P = C * (r + R.normal(0, .012, k))[:, None] + V(0, -.070, 0)
    L += both(cards(P, T * .9 + n * R.uniform(.12, .45, k)[:, None], n, .012, R.uniform(.09, .15, k), pickc(R, k, ('#d9b765', '#c9a24e', '#e2c67c')), 0, .20, 1.10))
    for i in range(13):
        a0 = i / 13 * 6.2832 + R.uniform(-.12, .12); c = V(math.cos(a0) * (r + R.normal(0, .014)), -.094, math.sin(a0) * (r + R.normal(0, .014))); white = i % 5 in (0, 2); m = 11 if white else 9; b = np.arange(m) / m * 6.2832 + R.uniform(0, 1); out_ = np.stack([np.cos(b), b * 0 - .28, np.sin(b)], 1)
        L += both(cards(np.tile(c, (m, 1)) + out_ * .008, out_, np.tile(V(0, -1, 0), (m, 1)), .0085 if white else .0105, np.full(m, .032 if white else .026), pickc(R, m, ('#eee9da', '#e2dcc8') if white else ('#4468a8', '#37568f', '#5a7dbb')), 0, .10, .9)); L.append(ball(c + V(0, -.006, 0), (.0095, .006, .0095), i, hx('#d8a52f' if white else '#2f3f74'), 7, 5, .05, 0))
    for i in range(3): a0 = 1.5708 + (i - 1) * .10; L.append(ring((math.cos(a0) * r, -.045, math.sin(a0) * r), .040, .0065, '#a98a5c', (-math.sin(a0), 0, math.cos(a0)), 5, 14))
    L.append(tube([V(-.02, -.05, r + .035), V(-.012, -.035, r + .10), V(0, -.03, r + .125), V(.012, -.035, r + .10), V(.02, -.05, r + .035)], [.0055], 5, 12, hx('#a98a5c')))
    return L + [pegw(0, r + .118, .075, .011)]
if want('decoWreath'): out('decoWreath', wreath(), .018, .40)

# ---------------------------------------------------------------- cloth
def cloth(W, H, ground_, draw, seed, at0=V(0, 0, 0), both_=False, amp=.014, wind=0.0):
    """a long cloth from a rod, W wide, H down: the picture cut out of dyed wool and laid on, on both sides where both are seen"""
    f_ = lambda u, v: np.stack([(u - .5) * W, -.034 - amp * np.sin(u * W * 15 + seed + 1.3 * np.sin(v * 3)) * (.30 + .70 * v) - .010 * v, -.030 - v * H], -1) + at0
    at = surface(f_, 0, 0); m, n = max(15, int(W * 26)), 22; u, v = np.meshgrid(np.linspace(0, 1, m), np.linspace(0, 1, n), indexing='ij'); L = [sheet(f_(u, v), hx(ground_) * (.80 + .26 * noise(u * W * 40, v * H * 12) + .10 * noise(u * 5, v * H * 60))[..., None], .010)]
    for side in ((-1, 1) if both_ else (-1,)):
        def flat(x, y, lift, side=side): p, n = at(np.asarray(x) / W + .5, np.asarray(y) / H, 0.0); n = np.where((n[:, 1] * side < 0)[:, None], -n, n); return p + n * lift, n
        def pen(poly, c, top=0, flat=flat): L.append(patch(poly, lambda x, y: flat(x, y, .0075 + .0024 * top), c, .055, .16, seed + len(L)))
        draw(pen)
    if wind:
        for s in L: s.w = np.clip((at0[2] - .05 - s.p[:, 2]) / H, 0, 1) ** 1.3 * wind
    return L
def rod(W, z=-.012, y=-.024, r=.014): return [log((-W / 2 - .07, y, z), (W / 2 + .07, y, z), r, r, PL, 40, 8, 5, .03)] + [ball((s * (W / 2 + .075), y, z), .021, 3, hx('#7a5a3a'), 9, 6, .03, 0) for s in (-1, 1)] + [cord([V((i + .5) / 6 * W - W / 2, y + math.cos(a) * r * 1.45, z + math.sin(a) * r * 1.45) for a in np.linspace(0, 6.2832, 9)], .0055, '#c9b98f') for i in range(6)]
def edges(pen, W, H, c, w=.030, inset=.030, top=.05): [band(pen, s * (W / 2 - inset) - w / 2, s * (W / 2 - inset) + w / 2, top, H - .03, c) for s in (-1, 1)]
def raven(pen, x, y, s, c, c2):
    """a raven with its wings out, as on the old banners"""
    for d in (-1, 1): pen([(x + d * a * s, y + b * s) for a, b in ((.04, -.16), (.20, -.34), (.46, -.40), (.70, -.26), (.60, -.20), (.62, -.06), (.50, -.10), (.50, .06), (.38, -.02), (.34, .14), (.24, .04), (.10, .16), (.04, .10))][::d], c); [pen(strokepoly([(x + d * .16 * s, y - .16 * s), (x + d * (.34 + .10 * i) * s, y + (-.04 - .06 * i) * s)], [.030 * s, .014 * s]), c2, 1) for i in range(3)]
    pen([(x + a * s, y + b * s) for a, b in ((-.07, -.20), (.0, -.27), (.07, -.20), (.10, .06), (.06, .22), (.15, .52), (.05, .46), (.0, .56), (-.05, .46), (-.15, .52), (-.06, .22), (-.10, .06))], c, 1)
    pen([(x + a * s, y + b * s) for a, b in ((-.06, -.24), (-.075, -.36), (-.02, -.43), (.05, -.42), (.20, -.35), (.07, -.33), (.07, -.24))], c, 1); pen([(x + (.025 + .020 * math.cos(t)) * s, y + (-.375 + .020 * math.sin(t)) * s) for t in np.linspace(0, 6.283, 8)[:-1]], c2, 2)
def points_(pen, W, y, h, n, c, top=0): [pen([(-W / 2 + (i + .1) * W / n, y), (-W / 2 + (i + .9) * W / n, y), (-W / 2 + (i + .5) * W / n, y + h)], c, top) for i in range(n)]
def bannerA(pen, W=.74, H=1.62):
    edges(pen, W, H, OCHRE); band(pen, -W / 2 + .05, W / 2 - .05, .07, .10, BONE); points_(pen, W - .14, .115, .06, 7, BONE); raven(pen, 0, .62, .52, '#2f2a2a', BONE); band(pen, -W / 2 + .05, W / 2 - .05, 1.02, 1.05, BONE)
    for i in range(3): x = (i - 1) * .19; pen([(x, 1.10), (x + .07, 1.20), (x, 1.30), (x - .07, 1.20)], OCHRE); pen([(x, 1.145), (x + .038, 1.20), (x, 1.255), (x - .038, 1.20)], '#2f2a2a', 1)
    band(pen, -W / 2 + .05, W / 2 - .05, 1.35, 1.38, BONE)
def fishmotif(pen, x, y, l, c, c2, d=1):
    """a plain fish, as cut on bone and stone"""
    q = lambda a, b: (x + d * a * l, y + b * l); up = [q(.5 - i / 7 * .82, -.150 * math.sin(math.pi * (i / 7) ** .8) - .012) for i in range(8)]; low = [q(-.32 + i / 7 * .82, .150 * math.sin(math.pi * (1 - i / 7) ** .8) + .012) for i in range(8)]
    pen((up + low)[::d], c); pen([q(-.27, -.02), q(-.50, -.16), q(-.44, 0), q(-.50, .16), q(-.27, .02)][::d], c); pen([(x + d * .33 * l + .026 * l * math.cos(t), y - .02 * l + .026 * l * math.sin(t)) for t in np.linspace(0, 6.283, 8)[:-1]], c2, 1); pen(strokepoly([q(.20, -.085), q(.165, 0), q(.20, .085)], .018 * l), c2, 1)
def bannerB(pen, W=.74, H=1.62):
    edges(pen, W, H, BONE); band(pen, -W / 2 + .05, W / 2 - .05, .07, .10, OCHRE); points_(pen, W - .14, .115, .06, 7, OCHRE); shipmotif(pen, 0, .76, .56, '#c49a5c', RED, BONE)
    for k in range(2): pen(strokepoly([(x, .86 + k * .055 + .016 * math.sin(x * 26 + k)) for x in np.linspace(-.27, .27, 15)], .017), BONE, 1)
    band(pen, -W / 2 + .05, W / 2 - .05, 1.02, 1.05, OCHRE); fishmotif(pen, .03, 1.145, .30, OCHRE, '#2c3f54'); fishmotif(pen, -.03, 1.285, .30, OCHRE, '#2c3f54', -1); band(pen, -W / 2 + .05, W / 2 - .05, 1.38, 1.41, OCHRE)
for n_, c_, d_, s_ in (('decoBannerA', '#8e3527', bannerA, 3), ('decoBannerB', '#3f5870', bannerB, 7)):
    if want(n_):
        W, H = .74, 1.62; L = cloth(W, H, c_, d_, s_) + rod(W) + fringe(lambda t: V((t - .5) * W, -.046, -.030 - H), 26, .085, BONE if s_ == 3 else OCHRE, (0, -.05, -1), s_, .0055)
        L += [cord([(-W * .42, -.024, .0), (-W * .2, -.014, .070), (0, -.008, .115), (W * .2, -.014, .070), (W * .42, -.024, .0)], .0055, '#8a7450'), nail((0, 0, .118), r=.014)]
        s = join(L); s.p[:, 1] = np.minimum(s.p[:, 1], -.002); s.p[:, 2] += H / 2 - .02; out(n_, [s], .025, .28)
def pole(n_, c_, draw, seed):
    """a banner on a pole: a crossbar under a carved head, stones at its foot. The cloth hangs free on all sides and the wind has it"""
    W, H = .82, 1.75; L = [log((0, 0, -.35), (0, 0, 4.15), .050, .036, ['#8d7252', '#9a7f5c'], seed, 11, 16, .04, end=ENDW, knots=3)]; z = 3.92
    L += [log((-W / 2 - .10, -.052, z), (W / 2 + .10, -.052, z), .021, .021, DARKW, seed + 1, 9, 6, .03, end=ENDW)] + [ball((s * (W / 2 + .11), -.052, z), .032, 4, hx('#8c6b3a'), 10, 7, .03, 0) for s in (-1, 1)] + [cord([V(.045 * math.cos(a), -.026 + .055 * math.sin(a), z + .012 * math.sin(a * 2.5 + i)) for a in np.linspace(0, 6.2832, 12)], .008, '#a98a5c') for i in range(3)]
    L += [lathe([(.036, 0), (.058, .02), (.062, .05), (.040, .08), (.030, .11), (.052, .15), (.050, .19), (.020, .24), (.001, .30)], 14, lambda A, z_, i: hx('#8c6b3a') * (.85 + .3 * noise(np.cos(A) * 3, np.sin(A) * 3, z_ * 20))[:, None], (0, 0, 4.12))]
    L += [timber((0, .0, .0), (0, .0, .50), .15, .15, FROMWALL, c=DARKW, ch=.02, seg=4), ring((0, 0, .40), .084, .012, '#3f4144', (0, 0, 1), 5, 16)]; R = np.random.RandomState(seed)
    for i in range(8): a = i / 8 * 6.2832 + R.uniform(-.2, .2); r = R.uniform(.085, .13); L.append(cobble((math.cos(a) * .19, math.sin(a) * .19, r * .42), (r * 1.1, r * .95, r * .8), None, ROCK, 10, 7, 3.4, moss=.35))
    for s in L: s.w[:] = 0
    cl = cloth(W, H, c_, draw, seed, V(0, -.018, z + .012), True, .022, .85); fr = []
    for i in range(3):      # three tongues at its foot
        x0 = -W / 2 + i * W / 3; u, v = np.meshgrid(np.linspace(0, 1, 6), np.linspace(0, 1, 5), indexing='ij'); q = v ** 1.2; X = x0 + W / 3 * (.5 + (u - .5) * (1 - q * .92)); P = np.stack([X, -.062 - .022 * np.sin((X + W / 2) * 15 + seed + 1.3 * np.sin(3)), z - .014 - H - v * .30], -1); t_ = sheet(P, hx(c_) * (.80 + .3 * noise(u * 9, v * 9 + i))[..., None], .010); t_.w = np.minimum(1, .85 + .15 * np.maximum(0, z - H - t_.p[:, 2])); fr.append(t_)
        e = tube([V(x0 + W / 6, -.062, z - H - .30), V(x0 + W / 6 + .004, -.062, z - H - .36), V(x0 + W / 6, -.062, z - H - .42)], [.010, .016, .003], 6, 5, hx(OCHRE), sway=.9); fr.append(e)
    loops = [cord([V((i + .5) / 6 * W - W / 2, -.052 + math.cos(a) * .029, z + math.sin(a) * .029) for a in np.linspace(0, 6.2832, 9)], .008, '#c9b98f') for i in range(6)]
    for q in loops: q.w[:] = 0
    out(n_, L + cl + fr + loops, .035, .34, 0.0, sway=True)
for n_, c_, d_, s_ in (('decoPoleA', '#8e3527', lambda pen: bannerA(pen, .82, 1.75), 13), ('decoPoleB', '#3f5870', lambda pen: bannerB(pen, .82, 1.75), 17)):
    if want(n_): pole(n_, c_, d_, s_)

# ---------------------------------------------------------------- a small shelf
def herbbunch(x, y, z, R, cc=('#6f8248', '#5e7040', '#86935a'), l=(.12, .21), k=34):
    P = np.stack([x + R.normal(0, .010, k), y + R.normal(0, .008, k), np.full(k, z - .027)], 1); D = np.stack([R.normal(0, .20, k), R.normal(0, .14, k) - .04, -np.ones(k)], 1)
    return both(cards(P, D, np.tile(FROMWALL, (k, 1)), .020, R.uniform(*l, k), pickc(R, k, cc, .8, 1.15), 0, .25, 1.1), .8) + [cord([V(x + math.cos(a) * .016, y + math.sin(a) * .014, z - .034) for a in np.linspace(0, 12.6, 16)], .0045), cord([(x - .008, y + .003, z - .032), (x, y + .005, z), (x + .008, y + .003, z - .032)], .0035)]
def shelf():
    T = .0; L = [plank((-.50, -.115, T - .018), (.50, -.115, T - .018), .215, .034, (0, 0, 1), c=PALE, knots=1, seg=6)]; R = np.random.RandomState(5)
    for s in (-1, 1):
        x = s * .36; L.append(timber((x, -.022, -.30), (x, -.022, -.036), .055, .044, FROMWALL, c=DARKW, ch=.008, seg=3)); P = [V(x, -.040 - .150 * t ** 1.4, lerp(-.255, -.045, t ** .75)) for t in np.linspace(0, 1, 6)]; L += [timber(P[i] - unit(P[i + 1] - P[i]) * .008, P[i + 1] + unit(P[i + 1] - P[i]) * .008, .040, .040, V(1, 0, 0), c=DARKW, ch=.008, seg=1, caps=i in (0, 4)) for i in range(5)]
    L += [timber((-.44, -.018, -.115), (.44, -.018, -.115), .060, .024, FROMWALL, c=DARKW, ch=.006, seg=4)]
    L += crock((-.37, -.120, T), .078, 'jar', '#8a5b3f') + crock((-.185, -.105, T), .066, 'jug', '#6b5443') + crock((.36, -.115, T), .074, 'pot', '#96694a') + crock((.175, -.150, T), .036, 'cup', '#a88a62') + crock((.095, -.120, T), .035, 'cup', '#96774e') + [loaf((-.03, -.125, T), .070, 4)[0]]
    for x in (-.22, -.04, .14): L.append(pegw(x, -.115, .055, .008))      # a ladle, a sieve of roots, a bunch of thyme on small pegs
    x = -.22; L += [tube([V(x, -.050, -.100), V(x + .004, -.050, -.22), V(x + .008, -.052, -.335)], [.0075, .0065, .0080], 7, 7, hx('#a98456')), lathe([(.001, -.030), (.030, -.020), (.040, .004), (.034, .004), (.022, -.014), (.001, -.020)], 14, lambda A, z, i: hx('#a07b4e') * (.85 + .3 * noise(A * 2, z * 40))[:, None], (x + .010, -.070, -.355))]
    x = -.04; h_ = lambda a: math.sqrt(max(0, .078 ** 2 - a * a)); L += [ring((x, -.048, -.225), .078, .0085, '#8b6e4a', (0, 1, .05), 6, 20), cord([(x - .012, -.048, -.150), (x, -.048, -.108), (x + .012, -.048, -.150)], .004)]
    for a in np.linspace(-.06, .06, 6): L += [tube([V(x + a, -.048, -.225 - h_(a)), V(x + a, -.048, -.225 + h_(a))], [.0032], 3, 2, hx('#c9ab74')), tube([V(x - h_(a), -.050, -.225 + a), V(x + h_(a), -.050, -.225 + a)], [.0032], 3, 2, hx('#c9ab74'))]
    return L + herbbunch(.14, -.055, -.108, R)
if want('decoShelf'): out('decoShelf', shelf(), .016, .42)

# ---------------------------------------------------------------- lamps
def lantern(c, s=1.0, foot=False):
    """oak and horn: four posts, thin panes with the light behind them, an iron cap and a ring. c: the middle of its floor"""
    c = V(*c); w, h = .080 * s, .215 * s; L = [timber(c + V(-w - .016, 0, .011), c + V(w + .016, 0, .011), 2 * w + .032, .022, (0, 0, 1), c=OAK, ch=.005), timber(c + V(-w - .011, 0, h - .008), c + V(w + .011, 0, h - .008), 2 * w + .022, .018, (0, 0, 1), c=OAK, ch=.005)] + [timber(c + V(x * w, y * w, .02), c + V(x * w, y * w, h - .012), .021, .021, FROMWALL, c=OAK, ch=.004, seg=2) for x in (-1, 1) for y in (-1, 1)]
    for q in L: q.w[:] = 0
    for k in range(4):
        a = k * math.pi / 2; d, e = V(math.sin(a), -math.cos(a), 0), V(math.cos(a), math.sin(a), 0); u, v = np.meshgrid(np.linspace(-1, 1, 7), np.linspace(0, 1, 9), indexing='ij'); P = c + d * (w - .004) + e * (u * (w - .008))[..., None] + V(0, 0, 1) * (.022 + v * (h - .042))[..., None]; g = np.clip(1.15 - np.hypot(u * .75, (v - .38) * 1.7), 0, 1)[..., None]; p_ = sheet(P, lerp(np.broadcast_to(hx('#d98a34'), P.shape), hx('#ffe6a0'), g), .003); p_.w = np.ones(len(p_.p)); L.append(p_); b_ = timber(c + d * w + V(0, 0, h * .5) - e * (w - .01), c + d * w + V(0, 0, h * .5) + e * (w - .01), .010, .010, d, c=OAK, ch=.002, seg=1, rough=0); b_.w[:] = 0; L.append(b_)
    M = [lathe([(w * 1.46, h), (w * 1.52, h + .010), (w * .95, h + .046), (w * .42, h + .080), (.001, h + .088)], 14, lambda A, z, i: hx('#4b4d50') * (.85 + .3 * noise(np.cos(A) * 3, np.sin(A) * 3, z * 20))[:, None], c), ring(c + V(0, 0, h + .106), .023, .0050, '#55585c', (0, 1, 0), 5, 12)]
    if foot: M += [timber(c + V(-w - .03, y * w, -.012), c + V(w + .03, y * w, -.012), .030, .024, (0, 0, 1), c=OAK, ch=.005, seg=2) for y in (-.8, .8)]
    return L + dull(M), c + V(0, 0, h + .128)
def dull(L):
    for q in L: q.w[:] = 0
    return L
def iron(P, r=.010): return tube([V(*p) for p in P], [r], 7, len(P) * 5, lambda t, a, p: hx('#4b4d50') * (.82 + .35 * noise(p[:, 0] * 40, p[:, 1] * 40, p[:, 2] * 40))[:, None], cap=True)
if want('decoLampW'):      # a forged arm out of an oak board, curled at its end
    L, top = lantern((0, -.255, -.235)); A = [timber((0, -.020, -.20), (0, -.020, .24), .095, .038, FROMWALL, c=DARKW, ch=.012, seg=4)] + knot((0, -.040, -.17), (0, -.040, .05), .058, FROMWALL, '#a58455', .12, 8) + [nail((0, -.042, z), r=.011) for z in (-.185, .215)]
    A += [iron([(0, -.030, .150), (0, -.120, .165), (0, -.225, .160), (0, -.290, .135), (0, -.310, .165), (0, -.285, .185), (0, -.270, .168)], .0095), iron([(0, -.032, .030), (0, -.080, .075), (0, -.150, .110), (0, -.190, .158)], .0080), iron([(0, -.255, .150), (0, -.268, .110), (0, -.255, .070), (0, -.243, .095)], .0060)]; A += [ring((0, -.255, z), .016, .0045, '#55585c', (1, 0, 0) if i % 2 else (0, 1, 0), 5, 10) for i, z in enumerate((.056, .032, .008))]
    M = join(L); M.p[:, 2] += -.120; out('decoLampW', [M] + dull(A), .016, .40, glow=True)
if want('decoLampO'):      # under a beam: a hook, a few links, the lantern; its foot .56 down
    L, top = lantern((0, 0, -.56)); A = [iron([(0, 0, .02), (0, 0, -.050), (0, -.018, -.075), (0, 0, -.095), (0, .016, -.078)], .0085)] + [ring((0, 0, -.106 - i * .027), .017, .0046, '#55585c', (1, 0, 0) if i % 2 else (0, 1, 0), 5, 10) for i in range(4)]; out('decoLampO', L + dull(A), .016, .38, glow=True)
if want('decoLampT'): L, top = lantern((0, 0, .024), 1.0, True); out('decoLampT', L, .014, .38, 0.0, glow=True)
def oilbowl(c, r=.105):
    """a bowl of soapstone with a wick over its lip"""
    c = V(*c); s = lathe([(.001, .0), (r * .50, .004), (r * .86, r * .36), (r, r * .74), (r * .90, r * .76), (r * .70, r * .40), (.001, r * .28)], 22, lambda A, z, i: hx('#7d7a74') * (.78 + .36 * noise(np.cos(A) * 4, np.sin(A) * 4, z * 40))[:, None], c, lambda A, z: .07 * np.cos(A * 3 + .4) * ss(.3 * r, .8 * r, z)); o = lathe([(r * .82, r * .60), (.001, r * .60)], 18, lambda A, z, i: np.tile(hx('#b98a35'), (len(A), 1)), c)
    return [s, o, tube([c + V(.02, .0, r * .60), c + V(-.02, -.03, r * .66), c + V(-.035, -.062, r * .86)], [.010, .010, .008], 6, 6, hx('#d8c9a4'), cap=True)]
if want('decoBowlW'):      # three chains from a forged arm
    c = V(0, -.235, -.21); r = .105; L = oilbowl(c, r); top = V(0, -.235, .115); A = [timber((0, -.020, -.12), (0, -.020, .24), .085, .036, FROMWALL, c=DARKW, ch=.012, seg=3)] + [nail((0, -.040, z), r=.011) for z in (-.095, .215)] + [iron([(0, -.030, .13), (0, -.110, .175), (0, -.200, .165), (0, -.250, .125), (0, -.243, .098), (0, -.225, .108)], .0095)]
    for i in range(3):
        a = i * 2.0944 + .4; p = c + V(math.cos(a) * r * .95, math.sin(a) * r * .95, r * .74); q = top + V(math.cos(a) * .012, math.sin(a) * .012, -.02); n = 13; L += [ring(lerp(p, q, (j + .5) / n), .0135, .0036, '#55585c', np.cross(unit(q - p), V(math.cos(a), math.sin(a), 0)) if j % 2 else V(math.cos(a), math.sin(a), .3), 4, 8) for j in range(n)]
    out('decoBowlW', dull(L + A + [ring(top - V(0, 0, .012), .020, .005, '#55585c', (0, 1, 0), 5, 12)]), .014, .40)
if want('decoCord'): out('decoCord', [cord([V(0, 0, 0), V(.002, .001, -.5), V(0, 0, -1)], .0085, '#a98a5c')], .02, .0)

# ---------------------------------------------------------------- flowers and what grows
GREENS = ['#76904a', '#688040', '#93a65c']
def bunch(L, R, spots, kinds):
    for x, y, z, tall in spots: kd, h = kinds[R.randint(len(kinds))]; L += flower((x, y, z), R, kd, h * tall * R.uniform(.80, 1.12))
KINDS = {'A': [('poppy', .30), ('daisy', .27), ('yarrow', .33), ('daisy', .24)], 'B': [('corn', .30), ('tansy', .34), ('mallow', .30), ('daisy', .25)]}
def leaves(L, R, n, at, l=(.10, .19)):
    for _ in range(n): L.append(plant(at(), R, 8, R.uniform(*l), .030, GREENS, R.uniform(.5, 1.6)))
def over(P, D, N, R, l=(.08, .17)): k = len(P); return both(cards(P, D, N, .035, R.uniform(*l, k), pickc(R, k, ('#6f8a45', '#7f9a50', '#5f7a3c')), .45, .25, 1.12))
for v in 'AB':
    if want('decoBox' + v):      # a box on two brackets, its rim a hand under the sill; the wall's face is at .085
        R = np.random.RandomState(51 if v == 'A' else 52); L = []; X0 = .58; y0, y1 = -.115, -.330; zt, zb = .865, .660; c = PALE if v == 'A' else ['#8a5b41', '#7c5139']; zm = (zt + zb) / 2; ym = (y0 + y1) / 2
        L += [plank((-X0, y1, zm), (X0, y1, zm), zt - zb, .026, FROMWALL, c=c, knots=1, seg=7), plank((-X0, y0, zm), (X0, y0, zm), zt - zb, .024, FROMWALL, c=c, knots=0, seg=5), plank((-X0, ym, zb + .012), (X0, ym, zb + .012), y0 - y1, .024, (0, 0, 1), c=c, knots=0, seg=4)] + [plank((s * (X0 - .012), ym, zb - .005), (s * (X0 - .012), ym, zt + .015), y0 - y1 + .030, .028, (s, 0, 0), c=c, knots=0, seg=3) for s in (-1, 1)]
        L += knot((-X0 + .05, y1 - .0135, zm), (X0 - .05, y1 - .0135, zm), .085, FROMWALL, '#c9a873' if v == 'A' else '#c08f5c', .19, 9)
        for s in (-1, 1): x = s * .36; L += [timber((x, -.095, zb - .20), (x, -.095, zb - .005), .055, .040, FROMWALL, c=DARKW, ch=.008, seg=2), timber((x, -.08, zb - .022), (x, y1 - .01, zb - .022), .050, .044, (0, 0, 1), c=DARKW, ch=.008, seg=2), timber((x, -.110, zb - .17), (x, y1 + .05, zb - .040), .040, .038, (1, 0, 0), c=DARKW, ch=.008, seg=2)]
        u, w = np.meshgrid(np.linspace(-1, 1, 24), np.linspace(-1, 1, 7), indexing='ij'); L.append(sheet(np.stack([u * (X0 - .02), ym + w * (y0 - y1) / 2 * .9, zt - .035 + .016 * noise(u * 9, w * 5)], -1), hx('#4b3a2b') * (.7 + .5 * noise(u * 22, w * 9))[..., None], .01)); dull(L)
        bunch(L, R, [(-X0 + .06 + (i + R.uniform(.1, .9)) * (2 * X0 - .12) / 24, R.uniform(y1 + .035, y0 - .05), zt - .03, 1.0) for i in range(24)], KINDS[v]); leaves(L, R, 26, lambda: V(R.uniform(-X0 + .05, X0 - .05), R.uniform(y1 + .03, y0 - .04), zt - .03))
        k = 30; L += over(np.stack([R.uniform(-X0 + .04, X0 - .04, k), np.full(k, y1 + .005), np.full(k, zt - .005)], 1), np.stack([R.normal(0, .35, k), -R.uniform(.25, .55, k), -np.ones(k)], 1), np.tile(V(0, -1, .3), (k, 1)), R); out('decoBox' + v, L, .022, .42, sway=True)      # some of it hangs over the edge
    if want('decoTub' + v):      # half a barrel
        R = np.random.RandomState(61 if v == 'A' else 62); r, h = .33, .36; n = 18; f = lambda A, z, i: hx('#8b6d4e') * (.74 + .48 * noise(np.floor(A / 6.2832 * n + .01) * 3.3, 1.7))[:, None] * np.where(i > 4, .55, 1)[:, None] * (.92 + .14 * noise(A * 14, z * 9))[:, None]; b_ = lambda A, z: -.040 * (np.abs(((A / 6.2832 * n) % 1) - .0) < .17)
        L = [lathe([(.001, .0), (r * .80, .0), (r * .86, .02), (r * .97, h * .55), (r, h), (r * .92, h), (r * .88, h * .80), (.001, h * .80)], 54, f, (0, 0, 0), b_), hoop(r * .895, .085, .032, .009, '#55585c', 30), hoop(r * .985, h * .78, .032, .009, '#55585c', 30)] + [stud((math.cos(a) * (r + .002), math.sin(a) * (r + .002), h * .78), (math.cos(a), math.sin(a), 0), .009, .007, '#3f4144') for a in (.9, 4.4)]
        g = ground(r * .86, r * .86, .04, 5, '#4a3a2b', '#5f4b37', 26, 7); g.p[:, 2] += h * .84; g.normals(); L.append(g); dull(L); disc_ = lambda i, m: (i * 2.4, math.sqrt((i + .5) / m) * r * .80)
        bunch(L, R, [(math.cos(a) * d, math.sin(a) * d, h * .88, 1.35 - .55 * d / r) for a, d in (disc_(i, 30) for i in range(30))], KINDS[v] + ([('mallow', .40)] if v == 'B' else [('poppy', .36)])); leaves(L, R, 30, lambda: (lambda a, d: V(math.cos(a) * d, math.sin(a) * d, h * .88))(R.uniform(0, 6.28), math.sqrt(R.rand()) * r * .86), (.12, .22))
        k = 34; a = R.uniform(0, 6.28, k); C = np.stack([np.cos(a), np.sin(a), a * 0], 1); L += over(C * r * .93 + V(0, 0, h - .005), C * R.uniform(.3, .6, k)[:, None] + V(0, 0, -1) + np.stack([R.normal(0, .3, k), R.normal(0, .3, k), a * 0], 1), C + V(0, 0, .3), R, (.07, .15)); out('decoTub' + v, L, .025, .45, 0.0, sway=True)
if want('decoPatch'):      # ox-eyes, cornflowers and yarrow in the grass, thickest in the middle
    L, R = [], np.random.RandomState(77)
    for i in range(46): a, d = i * 2.4 + R.uniform(-.3, .3), math.sqrt((i + .5) / 46) * .68; L += flower((math.cos(a) * d * 1.1, math.sin(a) * d * .9, 0), R, ('daisy', 'corn', 'daisy', 'yarrow', 'daisy')[R.randint(5)], R.uniform(.34, .50) * (1.1 - .35 * d))
    for _ in range(40): a, d = R.uniform(0, 6.28), math.sqrt(R.rand()) * .80; L.append(plant(V(math.cos(a) * d * 1.1, math.sin(a) * d * .9, 0), R, 9, R.uniform(.16, .30), .020, GREENS, R.uniform(1.2, 2.6)))
    out('decoPatch', L, .035, .40, 0.0, sway=True)
def roses(L, R, spots, n5=5, size=.044, cc=('#d98a9a', '#e6a7b2', '#c97386', '#ecc0c6'), ctr='#d8a83a', w=.55):
    """five petals each, wide open, a yellow middle"""
    for p, up in spots:
        up = unit(up); S = unit(np.cross(up, V(.3, .1, .9))); U = np.cross(up, S); A = np.arange(n5) / n5 * 6.2832 + R.uniform(0, 6); D = np.outer(np.cos(A), S) + np.outer(np.sin(A), U) + up * .30; c = hx(cc[R.randint(len(cc))]); L += both(cards(np.tile(p, (n5, 1)) + D * .003, D, np.tile(up, (n5, 1)), size * 1.15, size * R.uniform(.85, 1.1), np.tile(c, (n5, 1)) * R.uniform(.92, 1.08, n5)[:, None], w, .12, 1.10), .86) + [ball(p + up * .006, (.009, .009, .006), 3, hx(ctr), 6, 4, .1, w)]
if want('decoRose'):      # a dog rose: canes that arch out from one foot
    L, R = [], np.random.RandomState(15); tips = []
    for i in range(26):
        a = i * 2.4 + R.uniform(-.3, .3); d = V(math.cos(a), math.sin(a), 0); l = R.uniform(.35, .72); h = R.uniform(.75, 1.30) * (1.05 - .25 * l); P = [d * .05, d * l * .30 + V(0, 0, h * .62), d * l * .72 + V(0, 0, h), d * l * 1.05 + V(0, 0, h * .86), d * l * 1.25 + V(0, 0, h * .62)]; P = np.array(P); t = tube(P, [.013, .010, .007, .0045, .0015], 5, 9, hx('#6d5a3a') * R.uniform(.8, 1.15)); t.w = np.clip(t.p[:, 2] / 1.6, 0, 1) * .5; L.append(t)
        for u in np.linspace(.28, 1, 8): tips.append((spline(P, u), unit(spline(P, min(1, u + .05)) - spline(P, max(0, u - .05)))))
    k = len(tips) * 10; ix = np.arange(k) % len(tips); P = np.array([tips[i][0] for i in ix]) + R.normal(0, .060, (k, 3)); T = np.array([tips[i][1] for i in ix]); low = ix % 8 < 3; P[low] += np.stack([R.normal(0, .16, k), R.normal(0, .16, k), -R.uniform(.05, .35, k)], 1)[low]; P[:, 2] = np.maximum(P[:, 2], .06); C = P - V(0, 0, .55); C /= np.linalg.norm(C, axis=1, keepdims=True); D = T * .5 + rnd(R, k) * .8 + C * .4; q = cards(P, D, C + rnd(R, k) * .30 + V(0, 0, .45), .046, R.uniform(.058, .092, k), pickc(R, k, ('#6f8f45', '#7f9f52', '#5f7f3c', '#8fab5c')) * (.76 + .34 * np.clip(P[:, 2] / 1.0, 0, 1))[:, None], .5, .22, 1.12); L += both(q)
    top = [(P[i] + C[i] * .035, C[i] * .8 + V(0, 0, .5)) for i in R.permutation(k) if P[i, 2] > .42 and np.linalg.norm(P[i] - V(0, 0, .5)) > .48][:70]; roses(L, R, top, 5, .052); out('decoRose', L, .04, .55, 0.0, sway=True)
def trellis(R, H, x0=.60, n=3):
    """hazel rods before the wall for it to climb, tied with bast"""
    L = [log((x, -.075, -.10), (x + R.uniform(-.02, .02), -.070, H - R.uniform(0, .12)), .014, .011, HAZEL, None, 6, 10, .06, end=ENDW, knots=1) for x in np.linspace(-x0, x0, n)]; Z = np.arange(.45, H - .1, .52); L += [log((-x0 - .07, -.092, z + R.uniform(-.03, .03)), (x0 + .07, -.092, z + R.uniform(-.03, .03)), .011, .009, HAZEL, None, 6, 7, .06, end=ENDW, knots=1) for z in Z]
    return L + [cord([V(x + math.cos(a) * .017, -.083 + math.sin(a) * .022, z + .008 * math.sin(a / 2)) for a in np.linspace(0, 12.6, 14)], .0045, '#b09a6c') for x in np.linspace(-x0, x0, n) for z in Z]
def climb(R, H, stems, wide, n=9):
    """stems that wind their way up, forking: gives the skins and where leaves can sit [(where, along)]"""
    L, at_ = [], []
    for j in range(stems):
        x = lerp(-wide * .6, wide * .6, j / max(1, stems - 1)) + R.uniform(-.06, .06); ph = R.uniform(0, 6); h = H * R.uniform(.86, 1.0); dx = R.uniform(-.25, .25); P = np.array([V(np.clip(x + dx * u + .085 * math.sin(u * 13 + ph), -wide, wide), -.090 - .022 * math.cos(u * 13 + ph) * (u > .04), u * h) for u in np.linspace(0, 1, 26)]); L.append(tube(P, np.linspace(.0135, .003, 26), 5, 34, hx('#7a6a44') * R.uniform(.8, 1.1)))
        for u in np.linspace(.05, 1, int(h / .075)): at_.append((spline(P, u), unit(spline(P, min(1, u + .03)) - spline(P, max(0, u - .03)))))
        for _ in range(n): u = R.uniform(.2, .92); p = spline(P, u); s = R.choice([-1, 1]); l = R.uniform(.16, .42); Q = np.array([p, p + V(s * l * .5, -.02, l * .35), p + V(s * l * .9, -.03, l * .30), p + V(s * l * 1.1, -.05, l * .05)]); Q[:, 0] = np.clip(Q[:, 0], -wide - .08, wide + .08); Q[:, 2] = np.minimum(Q[:, 2], H + .02); L.append(tube(Q, [.006, .0045, .003, .001], 4, 8, hx('#7f8a48'))); at_ += [(spline(Q, w), unit(Q[-1] - Q[0])) for w in np.linspace(.25, 1, 5)]
    return L, at_
def onwall(R, at_, per, spread, wd, l, cc, fn):
    k = len(at_) * per; ix = np.arange(k) % len(at_); P = np.array([at_[i][0] for i in ix]) + np.stack([R.normal(0, spread, k), -np.abs(R.normal(0, .035, k)), R.normal(0, spread, k)], 1); P[:, 1] = np.minimum(P[:, 1], -.055); P[:, 2] = np.maximum(P[:, 2], .05); D = np.stack([R.normal(0, .8, k), -R.uniform(.1, .5, k), -R.uniform(.2, 1.0, k)], 1); N = np.stack([R.normal(0, .28, k), -np.ones(k), R.uniform(.1, .7, k)], 1)
    q = fn(P, D, N, wd * R.uniform(.8, 1.15, k), l * R.uniform(.75, 1.2, k), pickc(R, k, cc), .40, tip=1.12); return both(q), P
if want('decoHops'):      # hops: broad lobed leaves and pale cones in bunches
    R = np.random.RandomState(23); H = 2.50; T = dull(trellis(R, H)); L, at_ = climb(R, H - .03, 5, .60); q, P = onwall(R, at_, 2, .070, .125, .135, ('#6f8f42', '#5f7f3a', '#83a04e', '#557335'), lobed); L += q
    for i in [i for i in R.permutation(len(P)) if P[i, 2] > .8][:60]:
        c = P[i] + V(0, -.040, -.03); g = hx(['#b9c67a', '#a9b968', '#c9d08a'][i % 3])
        for j in range(3): o = c + V(R.normal(0, .022), R.normal(0, .010), -.018 * j); b = ball(o, (.0135, .0135, .0215), int(i + j), g * R.uniform(.88, 1.1), 6, 4, .16, .4); L.append(b)
    for s in L: s.w = np.minimum(np.broadcast_to(s.w, (len(s.p),)), np.clip(s.p[:, 2] / 2, 0, 1) * .4)
    out('decoHops', T + L, .035, .50, 0.0, sway=True)
if want('decoWoodbine'):      # honeysuckle: small round leaves in pairs, pale yellow and rose trumpets in crowns
    R = np.random.RandomState(29); H = 2.42; T = dull(trellis(R, H)); L, at_ = climb(R, H - .03, 6, .60, 12); q, P = onwall(R, at_, 4, .060, .054, .076, ('#5f8048', '#507040', '#74945a', '#6a8a4a'), cards); L += q
    for i in [i for i in R.permutation(len(P)) if P[i, 2] > .55][:78]:
        c = P[i] + V(0, -.045, 0); up = unit(V(R.normal(0, .35), -1, R.uniform(-.1, .6))); S = unit(np.cross(up, V(.2, .1, 1))); U = np.cross(up, S); k = 8; A = np.arange(k) / k * 6.2832 + R.uniform(0, 1); D = np.outer(np.cos(A), S) + np.outer(np.sin(A), U) + up * 1.35; L += both(cards(np.tile(c, (k, 1)), D, np.tile(up, (k, 1)) - D * .3, .016, R.uniform(.034, .046, k), pickc(R, k, ('#ecdca0', '#e8cf86', '#dc9a8e', '#f0e6c4'), .92, 1.08), .4, .3, 1.1), .86)
    for s in L: s.w = np.minimum(np.broadcast_to(s.w, (len(s.p),)), np.clip(s.p[:, 2] / 2, 0, 1) * .4)
    out('decoWoodbine', T + L, .035, .50, 0.0, sway=True)
def wattled(R):
    """2.24 by 1.12 of dug earth inside a wattle edge"""
    X0, Y0 = 1.12, .56; u, v = np.meshgrid(np.linspace(-1, 1, 40), np.linspace(-1, 1, 20), indexing='ij'); x, y = u * X0 * .97, v * Y0 * .97; P = np.stack([x, y, .165 + .045 * (noise(x * 8, y * 8) - .5) + .02 * (1 - u ** 4)], -1); T = [sheet(P, lerp(np.broadcast_to(hx('#4b3a2b'), P.shape), hx('#6a543d'), noise(x * 6, y * 6)[..., None]) * (.75 + .5 * noise(x * 14, y * 14))[..., None], .02)]
    for s in (-1, 1):
        for a, b in ((V(-X0, s * Y0, 0), V(X0, s * Y0, 0)), (V(s * X0, -Y0, 0), V(s * X0, Y0, 0))):
            l = np.linalg.norm(b - a); n = int(l / .19) + 1; S = [lerp(a, b, i / (n - 1)) for i in range(n)]; q = unit(V(-(b - a)[1], (b - a)[0], 0)); T += [log(p - V(0, 0, .1), p + V(0, 0, R.uniform(.25, .32)), .014, .011, HAZEL, None, 6, 2, .06, end=ENDW) for p in S]
            for j in range(7): z = .025 + j * .031; T.append(tube([p + q * (.016 if (i + j) % 2 else -.016) + V(0, 0, z) for i, p in enumerate(S)], [.0150], 5, n * 2, hx(HAZEL[j % 3]) * R.uniform(1, 1.35), cap=True))
    return dull(T)
if want('decoHerbs'):      # a bed 2.3 by 1.2 with a wattle edge: chives, sage, thyme, a few young kale, angelica at the end
    L, R = [], np.random.RandomState(33); T = wattled(R); z0 = .175
    for i in range(7):      # chives, their purple heads
        c = V(-.90 + R.uniform(-.04, .04), -.42 + i * .14, z0); k = 26; L.append(straws(np.stack([c[0] + R.normal(0, .018, k), c[1] + R.normal(0, .018, k), np.full(k, z0 - .01)], 1), np.stack([R.normal(0, .22, k), R.normal(0, .22, k), np.ones(k)], 1), np.tile(V(0, -1, 0), (k, 1)), .24, .007, 40 + i, ['#6f8f4a', '#5f7f42', '#83a058']))
        for _ in range(4): p = c + V(R.normal(0, .035), R.normal(0, .035), R.uniform(.20, .27)); L += [tube([c, (c + p) / 2, p], [.003], 3, 3, hx('#6f8f4a')), ball(p, (.017, .017, .015), i, hx(['#9a6f9a', '#a880a4'][i % 2]), 7, 5, .25, .3)]
    for i, (cx, cc, l, w_, n) in enumerate(((-.52, ('#8f9c7a', '#a3ae8c', '#7f8c6a'), (.09, .15), .040, 6), (-.12, ('#5f7540', '#6f854a', '#516636'), (.05, .09), .022, 8))):      # sage, thyme: cushions of it
        for j in range(n): c = V(cx + R.uniform(-.09, .09), -.44 + (j + .5) * .88 / n, z0); k = 58 if i == 0 else 80; d = rnd(R, k); d[:, 2] = np.abs(d[:, 2]) * .9 + .15; L += both(cards(c + d * V(.075, .075, .07) * R.uniform(.3, 1, k)[:, None], d + V(0, 0, .3), d, w_, R.uniform(*l, k), pickc(R, k, cc), .3, .2, 1.12))
        if i == 1:
            for _ in range(46): p = V(cx + R.uniform(-.15, .15), R.uniform(-.46, .46), z0 + R.uniform(.09, .14)); L.append(ball(p, .008, 3, hx(['#b58ab0', '#c7a2c0'][_ % 2]), 5, 4, .1, .3))
    for j in range(4):      # kale, curled
        c = V(.36 + .02 * (j % 2), -.40 + j * .265, z0)
        for i in range(11): a = i * 2.4; e = lerp(.35, 1.5, i / 11); d = V(math.cos(a), math.sin(a), 0); s = V(-d[1], d[0], 0); l = lerp(.24, .15, i / 11); uu, vv = np.meshgrid(np.linspace(0, 1, 6), np.linspace(-1, 1, 5), indexing='ij'); wd = l * .30 * np.interp(uu, [0, .3, .7, 1], [.15, .55, 1, .6]); P = c + d * (l * uu * .9)[..., None] + s * (vv * wd)[..., None] + V(0, 0, 1) * (l * e * uu * (1 - .35 * uu) + .018 * np.sin(vv * 7 + uu * 9) * uu)[..., None]; L.append(leaf2(P, lerp(hx('#5f7a4a'), hx('#8fa468'), (np.abs(vv) < .1)[..., None] * .8) * (R.uniform(.85, 1.1) * (.78 + .32 * uu))[..., None]))
    for j, y_ in enumerate((-.30, .02, .32)):      # angelica: a stout stalk, a ball of pale green
        c = V(.86 + R.uniform(-.05, .05), y_, z0); h = R.uniform(.72, .95); L += [tube([c, c + V(.01, .0, h * .5), c + V(.0, .01, h)], [.013, .011, .007], 6, 5, hx('#7d8a4a')), plant(c, R, 9, .30, .10, GREENS, 1.1)]
        for a in range(16): d = rnd(R, 1)[0]; d[2] = abs(d[2]) * .8 + .1; p = c + V(0, 0, h) + d * .085; L += [tube([c + V(0, 0, h - .01), p], [.0022], 3, 2, hx('#8f9c5a')), ball(p, (.021, .021, .015), a, hx(['#c9cf98', '#d9dcae', '#b7c084'][a % 3]), 6, 4, .3, .4)]
    for s in L: s.w = np.minimum(np.broadcast_to(s.w, (len(s.p),)), np.clip((s.p[:, 2] - z0) * .9, 0, .5))
    out('decoHerbs', T + L, .03, .5, 0.0, sway=True)

# ---------------------------------------------------------------- carved boards round a door, round a window
def beasthead(q, s, red, pale):
    """cut out of a board, looking away from the door: long jaw, a round eye, an ear laid back. q(a, b, out)"""
    prof = [(-.04, -.09), (.10, -.085), (.215, -.040), (.262, .010), (.250, .040), (.205, .042), (.165, .060), (.120, .118), (.070, .175), (.050, .215), (.020, .170), (-.04, .095)]
    P = np.array([q(a, b) for a, b in prof]); m = len(P); R_ = np.stack([P + V(0, .026, 0), P + V(0, -.020, 0), (P - P.mean(0)) * .86 + P.mean(0) + V(0, -.030, 0)]); C = np.tile(hx(red), (3, m, 1)) * np.array([.72, .95, 1.10])[:, None, None] * (.86 + .28 * noise(R_[..., 0] * 30, R_[..., 2] * 18))[..., None]
    S_ = Skin(R_.reshape(-1, 3), [t for i in range(2) for k in range(m) for t in ((i * m + k, i * m + (k + 1) % m, (i + 1) * m + (k + 1) % m), (i * m + k, (i + 1) * m + (k + 1) % m, (i + 1) * m + k))] + [(2 * m + t[0], 2 * m + t[1], 2 * m + t[2]) for t in tessellate_polygon([[Vector((a, b, 0)) for a, b in prof]])]); S_.c = np.clip(C.reshape(-1, 3), 0, 1); S_.normals()
    cap = S_.f.min(1) >= 2 * m; side = ~cap; fn = np.cross(S_.p[S_.f[:, 1]] - S_.p[S_.f[:, 0]], S_.p[S_.f[:, 2]] - S_.p[S_.f[:, 0]]); cen = S_.p[S_.f].mean(1) - S_.p.mean(0)
    if fn[cap][:, 1].mean() > 0: S_.f[cap] = S_.f[cap][:, ::-1]
    if (cen[side] * fn[side] * V(1, 0, 1)).sum(1).mean() < 0: S_.f[side] = S_.f[side][:, ::-1]
    S_.normals(); S_.w = np.zeros(len(S_.p)); L = [S_]
    L += [ribbon([q(*p, .031) for p in pts], .013, np.full(len(pts), .006), pale, FROMWALL) for pts in ([(.045, -.055), (.13, -.048), (.20, -.020), (.238, .010)], [(.0, .145), (.05, .115), (.10, .065), (.16, .035), (.215, .025)], [(.02, .02), (.045, .06), (.085, .055), (.095, .015), (.06, -.005), (.045, .02)])]; L.append(stud(q(.115, .055, .030), FROMWALL, .013, .010, '#2f2621')); return L
def frame_(win, low=False):
    """two broad boards and a lintel, plaited, painted as the wind boards are, two beasts' heads that look out from the lintel's ends. The wall's face is at .085.
    low: under a round beam, whose underside is 2.32 up"""
    L = []; y = -.112; x0 = .655; zb, zt = (.90, 2.22) if win else (.03, 2.34); w = .155; hl = .185
    if low: zt, hl = 2.19, .118
    red = ['#94754d']; pale = '#d0ad76'
    for s in (-1, 1):
        L.append(timber(V(s * x0, y, zb), V(s * x0, y, zt), w, .045, FROMWALL, c=red, ch=.010, seg=8)); L += knot((s * x0, y - .0225, zb + (.05 if win else .30)), (s * x0, y - .0225, zt - .03), .088, FROMWALL, pale, .24, 9)
        if not win: L += [timber((s * x0, y - .008, zb - .01), (s * x0, y - .008, zb + .24), w + .040, .070, FROMWALL, c=DARKW, ch=.014, seg=2)]
        L += [nail((s * (x0 + d * .058), y - .023, z), r=.009) for z in (zb + (.03 if win else .27), zt - .02) for d in (-1, 1)]
    hz = zt + hl * .46; W = x0 + w / 2 + .05; L.append(timber((-W, y - .010, hz), (W, y - .010, hz), hl, .058, FROMWALL, c=red, ch=.012, seg=8)); L += knot((-W + .12, y - .0390, hz), (W - .12, y - .0390, hz), hl * .57, FROMWALL, pale, .27, 10)
    if win: L.append(timber((-W + .03, y - .004, zb - .015), (W - .03, y - .004, zb - .015), .075, .052, FROMWALL, c=red, ch=.010, seg=6))
    for s in (-1, 1): L += beasthead(lambda a, b, d=0., s=s, q=.72 if low else 1.: V(s * (W - .03 + a * q), y - .012 - d, hz + b * q), s, red[0], pale)
    return L
if want('decoFrame0'): out('decoFrame0', frame_(False), .022, .42)
if want('decoFrame1'): out('decoFrame1', frame_(True), .022, .42)
if want('decoFrame2'): out('decoFrame2', frame_(False, True), .022, .42)
if want('decoFrame3'): out('decoFrame3', frame_(True, True), .022, .42)

# ---------------------------------------------------------------- firewood along a wall
def stack(high, seed):
    """split birch and pine between four stakes on two sleepers, the ends outward, a few sheets of bark and stones over it"""
    R = np.random.RandomState(seed); L = []; X0 = .86; y0, y1 = -.06, -.44
    L += [log((-X0, y, .035), (X0, y, .035), .040, .038, DARKW, None, 8, 6, .06, end=ENDW) for y in (-.14, -.36)]
    for s in (-1, 1): L += [log((s * (X0 + .025), y, -.05), (s * (X0 + .010), y, high + .10), .024, .020, HAZEL, None, 8, 6, .06, end=ENDW, knots=1) for y in (-.13, -.38)]
    X = np.linspace(-X0 + .02, X0 - .02, 90); top = np.full(90, .072)
    for go in range(700):      # each falls into the lowest place there is for it
        r = R.uniform(.044, .070); xs = X[(X > -X0 + r + .01) & (X < X0 - r - .01)]; H = np.array([np.max(top[np.abs(X - x) < r * .80]) for x in xs]) + R.uniform(0, .008, len(xs)); i = int(np.argmin(H)); x, z = xs[i], H[i] + r * .80
        if z + r > high + .02 * math.sin(x * 4): break
        d = R.uniform(-.025, .025); p0, p1 = V(x + R.uniform(-.01, .01), y1 + d, z), V(x + R.uniform(-.01, .01), y0 + d, z)
        if R.rand() < .30: s = log(p0, p1, r * .84, r * .84, ['#d9d3c4', '#c9c2b1'] if R.rand() < .6 else ['#7a604a', '#6d5542'], None, 9, 2, .05, end='#d2b083')
        else: s = split(p0, p1, r * 1.22, R.uniform(0, 6.2832), R.uniform(1.4, 2.5)); s.p[:, 0] += x - s.p[:, 0].mean(); s.p[:, 2] += z - s.p[:, 2].mean()
        L.append(s); k = np.abs(X - x) < r * .86; top[k] = np.maximum(top[k], z + np.sqrt(np.maximum(0, r * r - (X[k] - x) ** 2)) * .86)
    for i in range(6):      # bark laid on it against the rain
        x = -X0 + .16 + i * (2 * X0 - .32) / 5; u, v = np.meshgrid(np.linspace(-1, 1, 6), np.linspace(-1, 1, 5), indexing='ij'); zz = np.interp(x, X, top); P = np.stack([x + u * .19, -.25 + v * .235, np.maximum(np.interp(x + u * .19, X, top), zz - .02) + .012 + .010 * (i % 2) + .016 * u * u - .03 * np.abs(v) ** 3 + .008 * noise(u * 4 + i, v * 4)], -1); L.append(sheet(P, lerp(np.broadcast_to(hx('#a8957a'), P.shape), hx('#76614a'), noise(u * 6 + i * 3, v * 2)[..., None]) * (.85 + .2 * noise(u * 20, v * 20 + i))[..., None], .010))
    return L + [cobble((x, -.27 + R.uniform(-.06, .06), np.interp(x, X, top) + .052), (.075, .062, .042), None, ROCK, 10, 7, 3.6, moss=.3) for x in (-.62, -.05, .55)]
if want('decoStack0'): out('decoStack0', stack(1.10, 4), .03, .52, 0.0)
if want('decoStack1'): out('decoStack1', stack(.70, 5), .03, .52, 0.0)

# ---------------------------------------------------------------- on the ground
def mat():
    """a round mat of plaited rushes, coiled from its middle out"""
    r, w = .84, .062; n = int(r / w); L = []; cc = ['#b79a5e', '#a88b50', '#c4a86c', '#8f7a48', '#b08f55']
    A = np.linspace(0, 6.2832 * n, n * 60); rad = .02 + w * A / 6.2832; P = np.stack([np.cos(A) * rad, np.sin(A) * rad, np.full(A.shape, .011)], 1); S = np.stack([np.cos(A), np.sin(A), A * 0], 1); lens = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); per = .17
    for k in range(3):      # three strands
        ph = lens / per * 6.2832 + k * 2.0944; Q = P + S * (np.sin(ph) * w * .27)[:, None] + V(0, 0, 1) * (np.cos(2 * ph) * .0045)[:, None]; tone = np.array([hx(cc[int(i) % 5]) for i in (rad / w * .5).astype(int) * 2 + (k == 0)]); m = len(Q); ring_ = np.array([(-1, 0), (-.5, .8), (.5, .8), (1, 0)]); R_ = Q[:, None] + S[:, None] * (ring_[:, 0] * w * .26)[None, :, None] + V(0, 0, 1) * (ring_[:, 1] * .0135 - .009)[None, :, None]
        f = [t for i in range(m - 1) for j in range(3) for t in ((i * 4 + j, i * 4 + j + 1, i * 4 + j + 5), (i * 4 + j, i * 4 + j + 5, i * 4 + j + 4))]; s = Skin(R_.reshape(-1, 3), f); s.normals()
        if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
        s.c = np.clip(np.repeat(tone, 4, 0) * np.tile([.62, 1.08, 1.08, .62], m)[:, None] * (.84 + .3 * noise(s.p[:, 0] * 50, s.p[:, 1] * 50))[:, None], 0, 1); s.w = np.zeros(len(s.p)); L.append(s)
    k = 90; a = np.random.RandomState(3).uniform(0, 6.28, k); C = np.stack([np.cos(a), np.sin(a), a * 0], 1); L.append(straws(C * (rad[-1] + .01) + V(0, 0, .010), C + np.stack([-C[:, 1], C[:, 0], a * 0], 1) * .8, np.tile(V(0, 0, 1), (k, 1)), .06, .011, 5, ['#b79a5e', '#a88b50', '#c4a86c'])); s = join(L); s.p[:, 2] = np.maximum(s.p[:, 2], .001); return [s]
if want('decoMat'): out('decoMat', mat(), .02, .25)

def horsepost():
    """a gatepost of oak: bands cut round it, a plait down its front, its head a horse's with an arched neck, as on the gables of the west"""
    L = [timber((0, 0, -.40), (0, 0, 1.52), .185, .165, FROMWALL, c=['#8a6d4b'], ch=.022, seg=10, rough=1.2)]; L += knot((0, -.0825, .28), (0, -.0825, 1.18), .105, FROMWALL, '#c39c64', .27, 11)
    for z in (.16, 1.30): L += [timber((0, 0, z - .032), (0, 0, z + .032), .215, .195, FROMWALL, c=['#7a5a3c'], ch=.014, seg=1)]
    f = Field((-.13, -.50, 1.34), (.13, .17, 2.32), .0105)      # it looks out along -y
    neck = [V(0, .010, 1.44), V(0, .030, 1.62), V(0, .020, 1.80), V(0, -.030, 1.97), V(0, -.095, 2.060)]; f.chain(neck, [.098, .100, .090, .076, .066], .03); f.ell((0, -.140, 2.045), (.062, .090, .078), .04); f.chain([V(0, -.150, 2.035), V(0, -.270, 1.955), V(0, -.375, 1.880), V(0, -.415, 1.852)], [.064, .050, .042, .043], .03)
    for s in (-1, 1): f.limb((s * .034, -.055, 2.105), (s * .044, -.040, 2.215), .024, .006, .012); f.ell((s * .058, -.165, 2.062), (.018, .026, .022), .010); f.ell((s * .034, -.440, 1.868), (.012, .014, .012), .004, cut=True); f.ell((s * .052, -.205, 1.975), (.026, .060, .046), .03)
    f.limb((0, -.462, 1.838), (0, -.330, 1.880), .010, .006, .004, flat=5.0, up=(0, 0, 1), cut=True)
    s = f.mesh(2600); s.normals(); q = s.p; g = noise(q[:, 0] * 30, q[:, 1] * 9, q[:, 2] * 9); s.c = np.clip(hx('#8a6d4b') * (.80 + .34 * g)[:, None], 0, 1); s.shade(f, .05); s.w = np.zeros(len(s.p)); L.append(s); sf = Surf(s)
    mane = np.array([V(0, .118, 1.58), V(0, .132, 1.72), V(0, .112, 1.88), V(0, .058, 2.02), V(0, -.010, 2.115)])      # its mane: a row of cut locks down the back of the neck
    for i in range(9): p = spline(mane, i / 8); d = unit(spline(mane, min(1, i / 8 + .05)) - spline(mane, max(0, i / 8 - .05))); o = unit(np.cross(V(1, 0, 0), d)); o = o if o[1] > 0 or o[2] > .3 else -o; L.append(tube([p - o * .030, p + o * .020 - d * .010, p + o * .040 - d * .045, p + o * .026 - d * .080], [.030, .027, .019, .004], 8, 7, lambda t, A, p_: np.array([hx('#6b4a2f')]) * (.78 + .45 * noise(np.cos(A) * 3 + i, np.sin(A) * 3, t * 6))[:, None], cap=True))
    pale = '#caa56c'
    for k in (-1, 1):
        X_k = V(-k, 0, 0); L += [mark(sf, [(k * .5, y, z) for y, z in pts], w_, pale, X_k, .0030, .018) for pts, w_ in (([(-.085, 2.070), (-.155, 1.985), (-.200, 1.900)], .012), ([(-.290, 1.985), (-.310, 1.900), (-.330, 1.842)], .012), ([(-.155, 1.985), (-.310, 1.900)], .010), ([(-.085, 2.070), (-.030, 1.920)], .010))]
        L += [ball((k * .070, -.168, 2.064), (.010, .014, .013), 3, hx('#1f1915'), 9, 6, 0, 0), mark(sf, [(k * .5, .020 + .050 * (1 - .8 * t) * math.cos(t * 9), 1.690 + .050 * (1 - .8 * t) * math.sin(t * 9)) for t in np.linspace(0, 1, 22)], .010, pale, X_k, .0030, .016)]
    return L + [cobble((math.cos(a) * .20, math.sin(a) * .19, .035), (.085, .075, .060), None, ROCK, 10, 7, 3.4, moss=.4) for a in (.4, 1.5, 2.7, 3.9, 5.2)]
if want('decoPostH'): out('decoPostH', horsepost(), .025, .45, 0.0)

for v in range(2):      # whitewashed stones, a row two metres long that goes on in the next
    if want('decoWhites%d' % v):
        R = np.random.RandomState(71 + v); L = []
        for a, b in widths(-1, 1, 7, 71 + v, .22):
            r = (b - a) / 2 * .90; h = R.uniform(.115, .165); s = cobble(((a + b) / 2, R.uniform(-.02, .02), h * .36), (r, r * R.uniform(.78, .95), h), None, '#ffffff', 13, 9, 2.7); g = noise(s.p[:, 0] * 12, s.p[:, 1] * 12, s.p[:, 2] * 12); lime = ss(.06, .13, s.p[:, 2] + .05 * (g - .5)); s.c = np.clip(lerp(np.broadcast_to(hx('#8c867e'), s.p.shape), hx('#e9e3d4'), (lime * (.80 + .25 * g))[:, None]) * (.88 + .16 * noise(s.p[:, 0] * 40, s.p[:, 1] * 40, s.p[:, 2] * 40))[:, None], 0, 1); L.append(s)
        out('decoWhites%d' % v, L, .03, .40, 0.0)

# ---------------------------------------------------------------- after the three judges (docs/testing/builds-judged.md): what they missed, and what read wrong
def fuller(x0, x1, y0, y1, z, drop, bulge=.03, seed=0, m=26, n=22):
    """a net of points for what lies over the bench from y0 at the wall to y1 at its front, and hangs drop down before it"""
    u, v = np.meshgrid(np.linspace(0, 1, m), np.linspace(0, 1, n), indexing='ij'); l = (y0 - y1) + drop; s = v * l; flat = np.minimum(s, y0 - y1); down = np.maximum(0, s - (y0 - y1)); q = ss(0, .05, down)
    x = x0 + u * (x1 - x0) + .035 * (noise(u * 5 + seed, v * 5) - .5) * (np.abs(u - .5) > .3); e = np.minimum(np.minimum(u, 1 - u) * (x1 - x0), np.minimum(v, 1 - v) * l)
    return np.stack([x, y0 - flat - .018 * q - .012 * noise(x * 6, down * 9 + seed), z + .006 + bulge * ss(0, .10, e) * (1 - q) + .018 * noise(x * 5 + seed, s * 5) * (1 - q) - down], -1)
def wallbench(v):
    """two metres of the raised bench along a hall's wall: a front of upright boards under a carved rail, a seat of three planks. v 0: a grey pelt and a white, v 1: a striped blanket and a brown pelt.
    He lies on it with his head at -x (game/src/rest.gd): the flat pillow is where that comes, the other stands behind it against the wall"""
    F_, B_, T = -.33, .33, .44; R = np.random.RandomState(61 + v); L = [plank((-1, y, T - .02), (1, y, T - .02), .212, .040, (0, 0, 1), c=PALE, knots=1, seg=8) for y in (-.236, -.012, .212)]
    for a, b in widths(-1, 1, 7, 61, .22): x = (a + b) / 2; L.append(plank((x, F_ + .045, 0), (x, F_ + .045, T - .10), b - a - .006, .030, FROMWALL, c=['#7d6549', '#6f583f'], knots=1, seg=4))
    L += [timber((-1, F_ + .030, T - .100), (1, F_ + .030, T - .100), .125, .052, FROMWALL, c=DARKW, ch=.010, seg=8), timber((-1, F_ + .030, .040), (1, F_ + .030, .040), .080, .048, FROMWALL, c=DARKW, ch=.010, seg=8)]
    for a, b in ((-.96, -.04), (.04, .96)): L += knot((a, F_ + .002, T - .100), (b, F_ + .002, T - .100), .078, FROMWALL, '#b08a58', .155, 11)
    for x in (-.985, 0, .985): L.append(timber((x, F_ + .024, 0), (x, F_ + .024, T - .035), .050 if x else .070, .062, FROMWALL, c=DARKW, ch=.008, seg=3)); L.append(nail((x * .985, F_ - .009, T - .10), r=.011))
    if v == 0:
        L += [pelt(fuller(-.93, -.02, .30, F_, T, .17, .035, 3), WOLF, 1700, .062, lambda a, b: (np.zeros_like(a) + .15, np.ones_like(b)), 5, wid=.018, lift=.004, out_=.16), pelt(fuller(.06, .90, .28, F_, T, .13, .035, 8), SHEEP, 1500, .055, lambda a, b: (np.zeros_like(a) - .15, np.ones_like(b)), 9, wid=.020, lift=.004, out_=.20)]
        L += [pillow((-.77, -.03, T + .080), (.17, .21, .055), '#8e3f30', 2), pillow((-.70, .265, T + .165), (.21, .062, .130), '#4a6072', 5)]
    else:
        P = fuller(-.36, .92, .29, F_, T, .20, .016, 4, 40, 26); d = np.linspace(0, 1, 40)[:, None] * np.ones((1, 26)); C = np.broadcast_to(hx('#c9b893'), P.shape).copy()      # undyed wool, woven bands of madder and woad across it
        for a, b, c in ((.06, .12, RED), (.14, .16, BLUE), (.30, .33, BLUE), (.35, .43, RED), (.45, .48, BLUE), (.62, .64, RED), (.68, .76, BLUE), (.80, .82, RED), (.90, .95, RED)): C = np.where(((d > a) & (d < b))[..., None], hx(c), C)
        L.append(sheet(P, C * (.80 + .26 * noise(P[..., 0] * 60, P[..., 1] * 20 + P[..., 2] * 20))[..., None], .012)); L += fringe(lambda t: V(-.34 + t * 1.24, F_ - .030, T - .195), 34, .065, BONE, (0, -.05, -1), 4, .0055)
        L += [pelt(fuller(-.94, -.24, .30, F_, T, .12, .035, 6), BEAR, 1500, .062, lambda a, b: (np.zeros_like(a) + .1, np.ones_like(b)), 7, wid=.018, lift=.006, out_=.18), pillow((-.77, -.03, T + .085), (.17, .21, .055), '#a5803f', 7), pillow((-.70, .265, T + .165), (.21, .062, .130), '#8e3f30', 8)]
    s = join(L); s.p[:, 0] = np.clip(s.p[:, 0], -1.0, 1.0); return [s]
for v_ in range(2):
    if want('decoBench%d' % v_): out('decoBench%d' % v_, wallbench(v_), .03, .50, 0.0)

def person(pen, x, y, s, c, c2, up=False):
    """a figure as the weavers of the north made them: a coat like a bell, two legs, a round head, the arms out or raised"""
    pen([(x + a * s, y + b * s) for a, b in ((-.10, -.70), (.10, -.70), (.24, -.20), (-.24, -.20))], c)
    for k in (-1, 1): pen([(x + (k * .11 + a) * s, y + b * s) for a, b in ((-.045, -.21), (.045, -.21), (.045, .0), (.045 + .05 * (k > 0), .03), (-.045 - .05 * (k < 0), .03), (-.045, .0))], c2); pen(strokepoly([(x + k * .08 * s, y - .64 * s), (x + k * .26 * s, y - (.72 if up else .50) * s), (x + k * .33 * s, y - (.96 if up else .42) * s)], .075 * s), c)
    pen([(x + .105 * math.cos(t) * s, y + (-.82 + .115 * math.sin(t)) * s) for t in np.linspace(0, 6.283, 10)[:-1]], c2, 1); pen([(x - .17 * s, y - .42 * s), (x + .17 * s, y - .42 * s), (x + .185 * s, y - .36 * s), (x - .185 * s, y - .36 * s)], c2, 1)
def lozenges(pen, x0, x1, y, h, n, c1, c2, top=1):
    w = (x1 - x0) / n
    for i in range(n): x = x0 + (i + .5) * w; pen([(x - w * .42, y), (x, y - h / 2), (x + w * .42, y), (x, y + h / 2)], c1 if i % 2 else c2, top); pen([(x - w * .16, y), (x, y - h * .20), (x + w * .16, y), (x, y + h * .20)], c2 if i % 2 else c1, top + 1)
def weave(pen, W=2.86, H=.66):      # undyed wool; two ships in madder and woad, folk between them, riders at the ends, a tree in the middle
    WO, MD, DK = '#3f5870', '#96392c', '#4a3526'
    for a, b in ((.0, .075), (H - .075, H)): band(pen, -W / 2, W / 2, a, b, MD); lozenges(pen, -W / 2, W / 2, (a + b) / 2, .056, 40, BONE, OCHRE)
    for a in (.085, H - .100): band(pen, -W / 2, W / 2, a, a + .014, WO)
    shipmotif(pen, -.62, .555, .50, DK, BONE, MD); shipmotif(pen, .64, .555, .50, DK, BONE, WO); treemotif(pen, 0, .565, .44, '#5f6f45', MD)
    for x, s, c, c2, up in ((-.265, .30, WO, DK, True), (.265, .30, MD, DK, True), (-.99, .34, MD, DK, False), (1.00, .34, WO, DK, False)): person(pen, x, .550, s, c, c2, up)
    horsemotif(pen, -1.24, .500, .34, WO, 1, MD); horsemotif(pen, 1.25, .500, .34, MD, -1, WO)
    for x, d in ((-.93, 1), (.93, -1), (-.30, 1), (.31, -1)): birdmotif(pen, x, .165, .13, DK, WO if d > 0 else MD, d)
if want('decoWeave'):
    W, H = 2.86, .66; L = cloth(W, H, '#cdbd98', weave, 5) + rod(W) + fringe(lambda t: V((t - .5) * W, -.046, -.030 - H), 96, .070, BONE, (0, -.05, -1), 5, .0055)
    for s_ in (-1, 1): L += [cord([(s_ * W * .5, -.024, .0), (s_ * W * .42, -.014, .050), (s_ * W * .36, -.008, .080), (s_ * W * .30, -.014, .050), (s_ * W * .22, -.024, .0)], .0055, '#8a7450'), nail((s_ * W * .36, 0, .082), r=.014)]
    s = join(L); s.p[:, 1] = np.minimum(s.p[:, 1], -.002); s.p[:, 2] += H / 2; out('decoWeave', [s], .025, .28)

if want('decoHams'):      # two smoked hams and a string of sausages tied end to end, its ends up at the beam
    L = []
    for x, h, sd in ((-.40, .34, 1), (-.08, .42, 2)):
        f = Field((x - .17, -.15, -h - .28), (x + .17, .15, -.10), .016); f.ell((x, 0, -h), (.112, .085, .165)); f.limb((x, 0, -h + .12), (x + .01, 0, -h + .24), .050, .026, .06); s = f.mesh(900); s.normals(); g = noise(s.p[:, 0] * 9 + sd, s.p[:, 1] * 9, s.p[:, 2] * 7)
        s.c = np.clip(lerp(hx('#8d4a30'), hx('#cfa878'), ss(.42, .60, g)[:, None]) * (.80 + .34 * noise(s.p[:, 0] * 40, s.p[:, 1] * 40, s.p[:, 2] * 40))[:, None] * (.78 + .22 * ss(-h - .16, -h + .02, s.p[:, 2]))[:, None], 0, 1); L += [s, cord([V(x, 0, 0), V(x + .01, 0, -h + .23)], .0075, '#a98a5c'), ring((x + .008, 0, -h + .215), .028, .0075, '#a98a5c', (0, 0, 1), 5, 10)]
    P = [V(.32 - .19 * math.cos(t * math.pi), .012 * (-1) ** i, -.10 - .36 * math.sin(t * math.pi) ** .8) for i, t in enumerate(np.linspace(0, 1, 7))]
    L += [cord([P[0] + V(0, 0, .10), *P, P[-1] + V(0, 0, .10)], .0060, '#a98a5c')]
    for i in range(6): a_, b_ = P[i], P[i + 1]; m = (a_ + b_) / 2 + (V(.32, 0, -.22) - (a_ + b_) / 2) * -.10; L.append(tube([lerp(a_, b_, .03), lerp(a_, m, .55), m, lerp(b_, m, .55), lerp(a_, b_, .97)], [.009, .024, .028, .024, .009], 9, 9, lambda t, a, p: lerp(hx('#8f4532'), hx('#b8694a'), noise(p[:, 0] * 50, p[:, 1] * 50, p[:, 2] * 50)[:, None]), cap=True))
    out('decoHams', dull(L), .018, .42)
if want('decoPot'):      # under a beam: a hook, a chain, a pot of soapstone in its iron band; its foot .80 down
    A = [iron([(0, 0, .02), (0, 0, -.050), (0, -.018, -.075), (0, 0, -.095), (0, .016, -.078)], .0085)] + [ring((0, 0, -.108 - i * .029), .0185, .0050, '#55585c', (1, 0, 0) if i % 2 else (0, 1, 0), 5, 10) for i in range(9)]
    r = .165; c = V(0, 0, -.80); L = [lathe([(.001, 0), (r * .55, .004), (r * .90, .040), (r * 1.02, .100), (r, .165), (r * .90, .205), (r * .96, .222), (r * .92, .228), (r * .80, .205), (r * .84, .150), (.001, .120)], 26, lambda A_, z, i: hx('#76716a') * (.74 + .34 * noise(np.cos(A_) * 4, np.sin(A_) * 4, z * 34))[:, None] * (.70 + .30 * ss(-.80, -.70, z))[:, None], c)]
    A += [ring(c + V(0, 0, .196), r * .925, .0085, '#3f4144', (0, 0, 1), 5, 26)] + [ring(c + V(k * r * .97, 0, .206), .020, .0060, '#3f4144', (0, 1, 0), 5, 10) for k in (-1, 1)] + [iron([(-r * .97, 0, -.578), (-r * .92, 0, -.500), (-r * .55, 0, -.420), (0, 0, -.388), (r * .55, 0, -.420), (r * .92, 0, -.500), (r * .97, 0, -.578)], .0080)]
    L += [tube([c + V(.04, .02, .15), c + V(.10, .05, .25), c + V(.16, .08, .345)], [.011, .009, .011], 7, 5, hx('#a98456'))]; out('decoPot', dull(L + A), .020, .42)

def garment(pen, x, y, w, h, c, trim, sleeves=True):
    """a tunic hung by its shoulders: y its top"""
    k = w / 2; pts = [(-k * .28, 0), (-k * .62, .012), (-k * 1.02, .05)] + ([(-k * 1.62, .27), (-k * 1.38, .345), (-k * .80, .185)] if sleeves else [(-k * .84, .20)]) + [(-k * .80, h * .55), (-k * 1.10, h)]; P = pts + [(-a, b) for a, b in reversed(pts)]
    P = P[:len(pts)] + P[len(pts):] + [(k * .12, .055), (-k * .12, .055)]; pen([(x + a, y + b) for a, b in P], c); pen([(x + a, y + b) for a, b in ((-k * 1.085, h - .060), (k * 1.085, h - .060), (k * 1.10, h - .022), (-k * 1.10, h - .022))], trim, 1)
    pen(strokepoly([(x - k * .27, y + .012), (x - k * .11, y + .070), (x + k * .11, y + .070), (x + k * .27, y + .012)], .022), trim, 1); pen(strokepoly([(x, y + .07), (x, y + .17)], .018), trim, 1)
    if sleeves: [pen(strokepoly([(x + s * k * 1.60, y + .262), (x + s * k * 1.37, y + .336)], .030), trim, 1) for s in (-1, 1)]
if want('decoWash'):      # a line between two forked posts: a blue tunic, a shirt, a striped cloth, a child's red one
    X0 = 1.12; L = []; z = lambda x: 1.60 - .085 * (1 - (np.asarray(x) / X0) ** 2); f_ = lambda u, v: np.stack([(u - .5) * 2.1, -.004 + .030 * np.sin(u * 19) * v + .018 * np.sin(u * 41 + 1) * v, z((u - .5) * 2.1) - v * .85], -1)
    for s in (-1, 1): L += [log((s * X0, .0, -.30), (s * (X0 + .03), 0, 1.62), .036, .029, HAZEL, None, 9, 9, .07, end=ENDW, knots=2), log((s * (X0 + .03), 0, 1.58), (s * (X0 - .045), 0, 1.76), .020, .014, HAZEL, None, 7, 3, .05, end=ENDW), log((s * (X0 + .03), 0, 1.58), (s * (X0 + .11), 0, 1.77), .020, .014, HAZEL, None, 7, 3, .05, end=ENDW), log((s * (X0 + .52), .06, -.05), (s * (X0 + .03), 0, 1.30), .022, .018, HAZEL, None, 7, 6, .06, end=ENDW)]
    L += [cobble((s * X0 + x, y, .03), (.09, .08, .06), None, ROCK, 10, 7, 3.4, moss=.3) for s in (-1, 1) for x, y in ((.09, .06), (-.08, .05), (.0, -.10))]; L.append(cord([V(x, 0, float(z(x)) + .004) for x in np.linspace(-X0 - .02, X0 + .02, 22)] + [V(X0 + .04, 0, 1.56)], .0085, '#a98a5c'))
    for q in L: q.w[:] = 0
    at_ = surface(f_, 0, 0); C = []
    for side in (-1, 1):
        def pen(poly, c, top=0, side=side):
            def flat(x, y): p, n = at_(np.asarray(x) / 2.1 + .5, np.asarray(y) / .85, 0.0); n = np.where((n[:, 1] * side < 0)[:, None], -n, n); return p + n * (.0012 + .0026 * top), n
            C.append(patch(poly, flat, c, .055, .16, 7 + len(C)))
        garment(pen, -.62, 0, .50, .74, '#3f5870', BONE); garment(pen, .92, 0, .27, .46, '#96392c', OCHRE); garment(pen, .06, 0, .46, .70, '#d8ccb0', '#96392c')
        band(pen, .40, .70, .0, .62, '#cbb98f'); [band(pen, .40, .70, a, a + b, c, 1) for a, b, c in ((.10, .035, RED), (.155, .015, BLUE), (.40, .035, RED), (.455, .015, BLUE))]
    C += [timber((x, -.016, float(z(x)) + .030), (x, -.016, float(z(x)) - .045), .016, .030, FROMWALL, c=['#b59a6e'], ch=.003, seg=1) for x in (-.72, -.52, -.05, .17, .43, .67, .86, .98)]
    for q in C: q.w = np.clip((1.62 - q.p[:, 2]) / .85, 0, 1) ** 1.3 * .55
    out('decoWash', L + C, .03, .30, 0.0, sway=True)

if want('decoKale'):      # a bed 2.3 by 1.2 with a wattle edge: onions in rows, kale, and flax in flower
    R = np.random.RandomState(43); T = wattled(R); z0 = .175; L = []
    for i in range(3):      # onions: stiff blue-green pipes out of a pale bulb
        for j in range(7):
            c = V(-.94 + i * .20 + R.uniform(-.02, .02), -.42 + j * .14, z0); L.append(ball(c + V(0, 0, .004), (.026, .026, .024), i * 7 + j, hx('#b98a4c'), 9, 6, .06, 0))
            for q in range(5): a = q * 1.2566 + R.uniform(-.3, .3); h = R.uniform(.24, .36); L.append(tube([c + V(0, 0, .01), c + V(math.cos(a) * .03, math.sin(a) * .03, h * .5), c + V(math.cos(a) * R.uniform(.05, .11), math.sin(a) * R.uniform(.05, .11), h)], [.0085, .0095, .002], 6, 5, hx(['#6d8f6a', '#5f8260', '#7f9f74'][q % 3]) * R.uniform(.9, 1.1), sway=.4))
    for i in range(2):      # kale, curled
        for j in range(4):
            c = V(-.24 + i * .30, -.38 + j * .255 + .06 * i, z0)
            for k_ in range(13): a = k_ * 2.4; e = lerp(.35, 1.6, k_ / 13); d = V(math.cos(a), math.sin(a), 0); s = V(-d[1], d[0], 0); l = lerp(.27, .16, k_ / 13); uu, vv = np.meshgrid(np.linspace(0, 1, 6), np.linspace(-1, 1, 5), indexing='ij'); wd = l * .32 * np.interp(uu, [0, .3, .7, 1], [.15, .55, 1, .6]); P = c + d * (l * uu * .9)[..., None] + s * (vv * wd)[..., None] + V(0, 0, 1) * (l * e * uu * (1 - .35 * uu) + .020 * np.sin(vv * 7 + uu * 9) * uu)[..., None]; L.append(leaf2(P, lerp(hx('#54704a'), hx('#8fa468'), (np.abs(vv) < .1)[..., None] * .8) * (R.uniform(.85, 1.1) * (.78 + .32 * uu))[..., None]))
    k = 460; x, y = R.uniform(.40, .96, k), R.uniform(-.44, .44, k); d = np.stack([R.normal(0, .10, k), R.normal(0, .10, k), np.ones(k)], 1); h = R.uniform(.42, .62, k); P0 = np.stack([x, y, np.full(k, z0 - .01)], 1); L.append(straws(P0, d, np.tile(V(0, -1, 0), (k, 1)), .52, .0065, 47, ['#7f9a58', '#6f8c4c', '#93a868']))      # flax: thin stalks, sky-blue flowers
    for i in range(170):
        p = P0[i] + unit(d[i]) * R.uniform(.44, .54); m = 5; A = np.arange(m) / m * 6.2832 + R.uniform(0, 1); D = np.stack([np.cos(A), np.sin(A), np.full(m, .45)], 1); L += both(cards(np.tile(p, (m, 1)), D, np.stack([-np.cos(A) * .4, -np.sin(A) * .4, np.ones(m)], 1), .017, np.full(m, .024), pickc(R, m, ('#7f9fc4', '#8fb0d4', '#6f8fb8'), .92, 1.08), .4, .1, 1.1), .9)
    for s in L: s.w = np.minimum(np.broadcast_to(s.w, (len(s.p),)), np.clip((s.p[:, 2] - z0) * .9, 0, .5))
    out('decoKale', T + L, .03, .5, 0.0, sway=True)

def rug():
    """woven in diamond twill, madder on madder, a tablet-woven band at each end in woad and undyed wool: after the cloths of Birka and Oseberg. It lies along y"""
    W, D_ = .72, 1.05; MA, ML, WO = '#8a3a2e', '#a85a48', '#3c5468'; f_ = lambda u, v: np.stack([(u - .5) * 2 * W, (v - .5) * 2 * D_, .012 + .010 * noise(u * 4 + 2, v * 5) + .010 * np.exp(-((v - .72 - .06 * u) / .03) ** 2)], -1); at = surface(f_, 0, 0); u, v = np.meshgrid(np.linspace(0, 1, 15), np.linspace(0, 1, 34), indexing='ij'); L = [sheet(f_(u, v), hx(MA) * (.80 + .28 * noise(u * 40, v * 12) + .10 * noise(u * 5, v * 60))[..., None], .014)]
    def pen(poly, c, top=0): L.append(patch(poly, lambda x, y: at(np.asarray(x) / (2 * W) + .5, np.asarray(y) / (2 * D_) + .5, .0095 + .0010 * top), c, .07, .12, len(L)))
    e = .79; p = .29      # the twill: lozenges within lozenges, .29 by .32
    for i in range(5):
        for j in range(5):
            x, y = -W + p * (i + .5), -e + (j + .5) * 2 * e / 5
            for k_, w in ((.47, .013), (.30, .011)): q = [(x - p * k_, y), (x, y - e / 5 * 2 * k_), (x + p * k_, y), (x, y + e / 5 * 2 * k_), (x - p * k_, y)]; [pen(strokepoly([q[m], q[m + 1]], w), ML) for m in range(4)]
            pen([(x - .030, y), (x, y - .034), (x + .030, y), (x, y + .034)], ML)
    for s in (-1, 1):
        for a, b, c in ((e, e + .022, OCHRE), (e + .022, e + .150, WO), (e + .150, e + .172, OCHRE), (e + .195, e + .215, BONE)): band(pen, -W, W, min(s * a, s * b), max(s * a, s * b), c)
        n = 12
        for i in range(n):      # the band's own figure: a running row of lozenges, each with a hook to the next
            x = -W + (i + .5) * 2 * W / n; y = s * (e + .086); w = W / n; pen(strokepoly([(x - w, y - .036), (x - w * .45, y - .036), (x, y), (x + w * .45, y + .036), (x + w, y + .036)], .013), BONE, 1); pen(strokepoly([(x - w * .55, y + .034), (x - w * .1, y + .034)], .012), OCHRE, 1); pen(strokepoly([(x + w * .1, y - .034), (x + w * .55, y - .034)], .012), OCHRE, 1)
        L.extend(fringe(lambda t, s=s: V((t - .5) * 2 * W * .985, s * D_, .012), 46, .085, BONE, (0, s, 0), 3 + s))
    return L
for n_ in ('rug', 'piece.rug.0'):
    if want(n_): out(n_, rug(), .02, .30)

if want('copperLamp'):      # Skuggaby's gift: a hanging bowl of copper, three plates at its rim, three chains; the flame at (0, -.25, -.236)
    Y = -.25; CU = hx('#b06a3c'); cu = lambda A, z, i: CU * (.70 + .50 * noise(np.cos(A) * 5, np.sin(A) * 5, z * 60))[:, None]; L = [timber((0, -.006, -.085), (0, -.006, .085), .046, .010, FROMWALL, c=['#4b4d50'], ch=.004, seg=2, rough=0)] + [nail((0, -.012, z), r=.008) for z in (-.06, .06)]
    L += [iron([(0, -.008, .010), (0, -.060, .036), (0, -.140, .056), (0, -.215, .050), (0, -.250, .020), (0, -.268, .014), (0, -.284, .036), (0, -.278, .056)], .0082), ring((0, Y, .004), .017, .0045, '#55585c', (1, 0, 0), 5, 12), ball((0, Y, -.020), .0105, 3, CU * .8, 9, 6, .04, 0)]
    L += [lathe([(.001, -.352), (.018, -.350), (.052, -.338), (.082, -.312), (.097, -.280), (.100, -.262), (.108, -.258), (.108, -.250), (.098, -.248), (.092, -.262), (.086, -.284), (.001, -.296)], 34, cu, (0, Y, 0)), ring((0, Y, -.286), .0965, .0036, '#d29a62', (0, 0, 1), 5, 30), lathe([(.088, -.272), (.001, -.271)], 18, lambda A, z, i: np.tile(hx('#8a5a24'), (len(A), 1)), (0, Y, 0)), ball((0, Y, -.356), (.012, .012, .010), 4, CU * .9, 9, 6, 0, 0)]
    for i in range(3):
        a = i * 2.0944 + 1.5708; e = V(math.cos(a), math.sin(a), 0); p, q = V(0, Y, -.028), V(0, Y, -.246) + e * .100; n = 11; L += [ring(lerp(p, q, (j + .5) / n), .0125, .0030, '#5b5e62', np.cross(unit(q - p), V(-e[1], e[0], 0)) if j % 2 else V(-e[1], e[0], 0), 4, 8) for j in range(n)]
        L += [ball(V(0, Y, -.268) + e * .104, (.021 * abs(e[1]) + .006, .021 * abs(e[0]) + .006, .023), i, CU * 1.15, 12, 8, 0, 0), ball(V(0, Y, -.268) + e * .110, (.010 * abs(e[1]) + .004, .010 * abs(e[0]) + .004, .011), i, hx('#7a2f25'), 9, 6, 0, 0)]      # round plates with a drop of red enamel
    L.append(tube([V(.0, Y, -.272), V(.004, Y - .006, -.252)], [.0075, .0060], 6, 3, hx('#d8c9a4'), cap=True)); L = dull(L); fl = lathe([(.001, -.256), (.011, -.248), (.0150, -.235), (.0110, -.214), (.0045, -.196), (.001, -.184)], 12, lambda A, z, i: lerp(hx('#ffe6a0'), hx('#ff9a34'), ss(-.245, -.195, z)[:, None]) if np.ndim(z) else np.tile(lerp(hx('#ffe6a0'), hx('#ff9a34'), float(ss(-.245, -.195, z))), (len(A), 1)), (.004, Y - .006, 0)); fl.w = np.ones(len(fl.p)); out('copperLamp', L + [fl], .010, .40, glow=True)
O.save()
