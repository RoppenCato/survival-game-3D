"""blender -b --factory-startup -P tools/sculpt/rite.py -- <work>/rite [names] : the place of the blot and what is used at it (Robin, 2026-12-29: "Take special care of the ritual";
"The stones that got raised looked bad, the scene doesnt look very epic"). Metres, z up, the front toward -y, the origin on the ground. With names only those are made again.
The great flat stone has its basin and channel (CHANNEL: the same way the blood runs in game/src/rite.gd), two gods stand behind it, a ring of standing stones round it. The rune stones are tall
rough slabs with one worked face, at y = -FACE: what is cut in it is not here but in the shader (game/shaders/rite_stone.gdshader), so that it can fill with blood. Each stone is also there in six pieces."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
from stones import paint as stonepaint, smax
FACE = .150
CHANNEL = [V(-.05, .06, .90), V(.10, -.16, .888), V(.02, -.38, .882), V(.16, -.58, .876), V(.13, -.80, .864), V(.13, -1.02, .84)]
def lump(L, c, r, moss=.3, cc=('#8f8a82', '#827d77', '#9d968a'), seed=None): L.append(cobble(c, r, seed, list(cc), 12, 8, 3.6, moss=moss))
def chop(f, P, k=.02):
    X, Y, Z = f.grid()[1:]
    for nx, ny, nz, h in P: v = np.linalg.norm([nx, ny, nz]); f.d = smax(f.d, (nx * X + ny * Y + nz * Z - h) / v, k).astype(F)
def rough(f, seed, big=.06, small=.02, front=None):
    """the skin of split stone. front: how much of it is left on the worked face"""
    k = (lambda Y: 1) if front is None else (lambda Y: lerp(1, front, ss(-FACE + .10, -FACE + .02, Y)))
    f.push(lambda X, Y, Z: (big * (fbm(X * 2.8 + seed * 3.7, Y * 2.8, Z * 2.2) - .5) + small * (fbm(X * 8 + seed, Y * 8, Z * 8) - .5)) * k(Y) + .012 * k(Y) * (np.abs(np.mod(X * 2.1 + Z * 3.3 + seed + noise(X * 4, Y * 4, Z * 4), 1) - .5) - .25))
# ================================================================ the great flat stone
def slab(seed=8, wide=1.36, deep=.86, posts=True):
    L = []; R = np.random.RandomState(seed); vx = .021; f = Field((-1.62, -1.18, .46), (1.62, 1.12, 1.02), vx); f.box((0, 0, .745), (wide + .06, deep + .06, .165), rd=.06)
    chop(f, [(.86, .5, .10, wide * .98), (-.9, .5, -.1, wide * 1.02), (-.72, -.75, .12, wide * .93), (.80, -.66, -.15, wide * .97), (.12, -1, .4, deep + .34), (-.3, -1, -.6, deep - .38), (1, .06, -.5, wide * 1.02 - .42), (-1, .1, -.4, wide * 1.02 - .34), (.1, 1, .1, deep * 1.02)], .03)
    f.push(lambda X, Y, Z: .060 * (fbm(X * 2.6, Y * 2.6, Z * 6) - .5) * ss(.90, .84, Z) + .008 * (noise(X * 9, Y * 9, 3) - .5) + .016 * (np.abs(np.mod(Z * 9 + .6 * noise(X * 2, Y * 2, 5), 1) - .5) - .25) * ss(.88, .80, Z))
    f.d = np.maximum(f.d, f.ax[2][None, None, :] - .905).astype(F)
    f.ell((-.10, .16, .935), (.46, .30, .105), .03, cut=True); f.chain([c + V(0, 0, .030) for c in CHANNEL], [.052, .050, .050, .052, .058, .066], .015, cut=True)      # the basin, and the channel out over the front edge
    s = f.mesh(9000); stonepaint(s, f, 31, 1.1, .16, .8, vox=vx); p = s.p
    ch = np.array([spline(np.array(CHANNEL), t) for t in np.linspace(0, 1, 60)]); d = np.sqrt(((p[:, None, :2] - ch[None, :, :2]) ** 2).sum(2)).min(1); bas = np.hypot((p[:, 0] + .10) / .46, (p[:, 1] - .16) / .30)
    old = np.maximum(ss(.085, .045, d), ss(1.02, .80, bas)) * (p[:, 2] > .74); spill = ss(.62, .70, noise(p[:, 0] * 11, 2.2)) * (p[:, 1] < -.62) * (np.abs(p[:, 0] - .13) < .34) * ss(.56, .70, p[:, 2]); k = np.maximum(old * .86, spill * .6)      # what many years have left in it
    s.c = np.clip(lerp(s.c, hx('#3a1a17') * (.75 + .6 * noise(p[:, 0] * 9, p[:, 1] * 9))[:, None], k[:, None]), 0, 1); L.append(s)
    for i, (c, r, tw) in enumerate((((-.92, .02, .27), (.19, .56, .40), .10), ((.94, .06, .27), (.21, .52, .40), -.16), ((.02, .52, .26), (.44, .17, .38), .05))):
        f = Field(V(*c) - V(*r) * 1.4, V(*c) + V(*r) * 1.4, .034); f.box(c, V(*r), rot(.04 * (i - 1), .05 * (1 - i), tw), .06); chop(f, [(math.cos(a), math.sin(a), .1 * (j - 1), math.cos(a) * c[0] + math.sin(a) * c[1] + (abs(math.cos(a)) * r[0] + abs(math.sin(a)) * r[1]) * .96) for j, a in enumerate((.5, 2.4, 4.1, 5.6))], .03); rough(f, 40 + i, .09); q = f.mesh(1500); stonepaint(q, f, 40 + i, .7, .5, .6, vox=.034); L.append(q)
    # the stone the blood falls on, with a hollow and a cut on out of it
    f = Field((-.36, -1.62, -.10), (.60, -.86, .24), .020); f.ell((.13, -1.22, .02), (.40, .33, .14)); chop(f, [(.9, .3, .1, .30), (-.8, -.5, .1, .82), (.2, -1, .15, 1.52)]); f.d = np.maximum(f.d, f.ax[2][None, None, :] - .125).astype(F); f.ell((.13, -1.12, .150), (.19, .15, .075), .02, cut=True); f.chain([V(.13, -1.18, .125), V(.10, -1.36, .12), V(.13, -1.60, .09)], [.040, .038, .045], .01, cut=True); rough(f, 6, .02, .012); q = f.mesh(1900); stonepaint(q, f, 47, .5, .5, .5, vox=.02)
    dd = np.minimum(np.hypot(q.p[:, 0] - .13, q.p[:, 1] + 1.12) - .10, np.abs(q.p[:, 0] - .12) + 9 * (q.p[:, 1] > -1.1)); q.c = lerp(q.c, hx('#3a1a17') * 1.0, (ss(.09, .02, dd) * ss(.02, .08, q.p[:, 2]) * .85)[:, None]); L.append(q)
    for x, y, r in ((-1.18, -.42, .15), (1.22, -.36, .17), (-.50, -.66, .12), (.62, -.70, .14), (-1.26, .52, .13), (1.24, .60, .12), (.42, -1.38, .08), (-.22, -1.30, .07), (-.86, -.72, .09)): lump(L, (x, y, r * .3), (r, r * .85, r * .72), .5)
    return L
def god(x, y, H, seed, s=1.5, paint_=RED, tall=True, facing=0.0):
    """a post with a stern old face cut in the top of it, a carved panel under it, bands and cord round its neck"""
    L = []; b = H - .60 * s * .8; c = V(0, -.02, b); vx = .0155; f = Field((-.34, -.36, -.35), (.34, .36, H + .10), vx); f.limb((0, 0, -.35), (0, 0, b - .20), .205, .175, 0); f.box((0, -.02, b * .5), (.150, .165, b * .36), rd=.035, k=.03); godface(f, c, s, tall); f.box((0, -.01, b - .60), (.196, .196, .036), rd=.014, k=.008); f.box((0, -.01, .22), (.205, .205, .045), rd=.014, k=.008)
    f.push(lambda X, Y, Z: .010 * (fbm(X * 7 + seed, Y * 7, Z * 1.5) - .5) + .006 * ss(.62, .80, noise(X * 40, Y * 40, Z * 2 + seed)) * (Z < b - .3))
    s_ = f.mesh(15000); woodskin(s_, '#7d6b54', '#463729', f, .05, seed); q = (np.abs(s_.p[:, 2] - b * .5) < b * .30) & (np.abs(s_.p[:, 0]) < .118) & (s_.n[:, 1] < -.6); s_.c = np.where(q[:, None], s_.c * .32 + hx(paint_) * .42, s_.c)
    L += knot((0, -.188, b * .20 + .08), (0, -.188, b * .80 - .04), .235, (0, -1, 0), '#a08a66', .28, 12)
    s_.c = np.clip(lerp(s_.c, hx('#5c6636') * .9, (ss(.5, .75, noise(s_.p[:, 0] * 5, s_.p[:, 1] * 5, s_.p[:, 2] * 3)) * ss(.9, .1, s_.p[:, 2]) * .65)[:, None]), 0, 1); s_.c *= (1 - .30 * ss(.1, .9, noise(s_.p[:, 0] * 18, s_.p[:, 1] * 18, s_.p[:, 2] * 1.3)) * (s_.n[:, 2] < .5))[:, None]; L.append(s_)
    for k in (-1, 1): L += [ball(c + V(k * .065, -.074, .022) * s, V(.030, .028, .0165) * s, 3, hx('#8c7855'), 12, 8, 0, 0), ball(c + V(k * .063, -.0965, .021) * s, V(.0095, .006, .0105) * s, 3, hx('#1d1410'), 8, 6, 0, 0)]
    z = b - .50
    for i in range(3): L.append(cord([V(math.cos(a) * .215, -.01 + math.sin(a) * .215, z + .026 * i + .006 * math.sin(a * 3)) for a in np.linspace(0, 6.2832, 24)], .012, '#8d3128' if i != 1 else '#c9b88e'))
    for q in L:
        n = q.n; q.move(rot(0, 0, facing), (x, y, 0)); q.n = n @ rot(0, 0, facing).T if n is not None else None
    return L
def rag(x, y, z, l, w, c, seed, lean=0.0):
    """a strip of cloth hanging from its upper edge: how much the wind takes each part of it grows downward"""
    R = np.random.RandomState(seed); T = np.linspace(0, 1, 11); n = 5; P = np.array([[V(x + (j / (n - 1) - .5) * w * (1 - .12 * t) + lean * t * t * l + .02 * math.sin(t * 5 + seed), y + .025 * math.sin(t * 6 + seed + j * .7), z - t * l * (1 + .06 * math.sin(j * 2.1 + seed) * (t > .9))) for j in range(n)] for t in T]); g = noise(P[..., 0] * 30, P[..., 2] * 9, seed); C = hx(c) * (.74 + .34 * g)[..., None] * (1 - .25 * T[:, None, None]); s = sheet(P, C, .005); s.w = np.clip((z - s.p[:, 2]) / l, 0, 1) ** 1.3 * .95; return s
def rope(a, b, sag, r=.011, c='#8a744f', n=16): a, b = V(*a), V(*b); return cord([lerp(a, b, t) - V(0, 0, sag * 4 * t * (1 - t)) for t in np.linspace(0, 1, n)], r, c)
def skull(kind, p, s=1.0):
    """horse, ram or deer: bare, weathered, its nose down and forward (-y)"""
    p = V(*p); L = []; f = Field(p - V(.22, .42, .42) * s, p + V(.22, .22, .24) * s, .010 * s); q = lambda x, y, z: p + V(x, y, z) * s; long_ = {'horse': 1.25, 'ram': .92, 'deer': 1.0}[kind]
    f.ell(q(0, .02, .02), V(.085, .10, .085) * s, 0); f.chain([q(0, -.03, .02), q(0, -.14, -.05 * long_), q(0, -.26 * long_, -.15 * long_), q(0, -.33 * long_, -.21 * long_)], [.075 * s, .058 * s, .040 * s, .028 * s], .03 * s)
    for k in (-1, 1): f.ell(q(k * .068, -.055, .015), V(.036, .036, .032) * s, .006 * s, cut=True); f.ell(q(k * .085, -.030, .045), V(.024, .040, .018) * s, .012 * s); f.ell(q(k * .022, -.30 * long_, -.165 * long_), V(.013, .035, .016) * s, .004 * s, cut=True); f.chain([q(k * .050, .02, -.05), q(k * .045, -.12, -.11 * long_), q(k * .025, -.27 * long_, -.225 * long_)], [.022 * s, .018 * s, .012 * s], .01 * s)
    m = f.mesh(1500); m.normals(); g = noise(m.p[:, 0] * 14, m.p[:, 1] * 14, m.p[:, 2] * 14); m.c = np.clip(hx('#cfc4a6') * (.72 + .40 * g)[:, None], 0, 1); m.shade(f, .03 * s, (.40, .33, .28)); L.append(m)
    if kind == 'ram':
        for k in (-1, 1): L.append(tube([q(k * (.06 + .055 * a / 4.4 * 1.4), .04 - .115 * math.sin(a - .4) - .02, .08 + .115 * math.cos(a - .4) - .10) for a in np.linspace(0, 4.6, 14)], list(np.linspace(.042, .010, 6) * s), 8, 26, lambda t, a, p_: hx('#6d5a41') * (.65 + .5 * (np.sin(t * 90) * .5 + .5))[:, None], cap=True))
    if kind == 'deer':
        for k in (-1, 1):
            A = [q(k * .045, .03, .09), q(k * .13, .10, .24), q(k * .24, .12, .42), q(k * .27, .04, .62), q(k * .20, -.06, .78)]; bone = lambda t, a, p_: lerp(hx('#7a654a'), hx('#c9b893'), t[:, None]) * (.8 + .3 * noise(a, t * 20))[:, None]; L.append(tube(A, [.021 * s, .017 * s, .014 * s, .004 * s], 7, 16, bone, cap=True))
            for u, d in ((.10, (-.02, -.20, .10)), (.42, (.02, -.20, .12)), (.66, (.12, -.10, .14))): b = spline(np.array(A), u); d = V(k * d[0] if k > 0 else -d[0], d[1], d[2]) * s; L.append(tube([b, b + d * .6, b + d + V(0, 0, .05 * s)], [.013 * s, .009 * s, .002 * s], 6, 7, bone, cap=True))
    return L
if want('altar'):
    L = slab() + god(-1.22, .98, 3.05, 4, 1.52, RED, True, .16) + god(1.24, 1.00, 2.72, 9, 1.42, '#5b6a4a', False, -.18)
    L += [rope((-1.22, .84, 2.02), (1.24, .86, 1.86), .30)] + skull('ram', (.02, .84, 1.62), .72) + [cord([V(.02, .86, 1.65), V(.02, .87, 1.72)], .008)]
    add('altar', L, .04, share=.12)
if want('altarCloth'):
    L = [rag(x, .845, z, l, w, c, i) for i, (x, z, l, w, c) in enumerate(((-.92, 1.90, .52, .10, RED), (-.66, 1.81, .34, .08, BONE), (-.40, 1.75, .46, .09, RED), (.46, 1.72, .40, .09, BONE), (.72, 1.75, .55, .10, RED), (.98, 1.79, .30, .07, OCHRE)))]
    L += [rag(-1.22 + x, .72 + y, 2.36, l, w, c, 9 + i) for i, (x, y, l, w, c) in enumerate(((-.13, .02, .72, .11, RED), (.10, 0, .52, .10, BONE), (.20, .12, .62, .09, RED)))] + [rag(1.24 + x, .73 + y, 2.08, l, w, c, 15 + i) for i, (x, y, l, w, c) in enumerate(((-.17, .06, .50, .09, OCHRE), (.02, 0, .66, .11, RED), (.16, .05, .44, .09, BONE)))]
    add('altarCloth', L, .05, sway=True, shadow=False, share=.5)
# his own: the same stone, a god behind it who looks over his shoulder. It must stay within the piece's own measure (home.json's altarO: 2 m by 1.6, 2.27 high)
if want('altarOwn'):
    q = join(slab(12)); q.p *= V(.70, .70, 1.0); q.normals(); L = [q] + god(0, .76, 2.72, 7, 1.42, RED, True, 0.0); add('altarOwn', L, .04, share=.14)
if want('altarOwnCloth'): add('altarOwnCloth', [rag(x, .50 + y, 2.02, l, w, c, 30 + i) for i, (x, y, l, w, c) in enumerate(((-.17, .06, .56, .10, RED), (.02, 0, .40, .09, BONE), (.17, .05, .64, .10, RED)))], .05, sway=True, shadow=False, share=.5)
# ================================================================ the ring
RING = [(2.75, .50, .23, 0), (2.30, .58, .20, 1), (3.10, .46, .25, 2), (1.95, .55, .26, 3), (2.55, .42, .24, 4), (2.05, .66, .21, 5)]
for i, (H, w, th, kind) in enumerate(RING):
    if not want('riteRing_%d' % (i + 1)): continue
    R = np.random.RandomState(300 + i); vx = .036; f = Field((-w - .25, -th - .25, -.6), (w + .25, th + .25, H + .15), vx); f.box((0, 0, H / 2 - .3), (w, th, H / 2 + .3), rd=.08); l = R.uniform(-.25, .25)
    chop(f, [(.95, .05, .16 + .1 * l, w * .92 + .16 * H * .42), (-.95, .05, .13 - .1 * l, w * .92 + .13 * H * .42), (.55 + l, .1, .8, (H - .12) * .8 + w * .22), (-.62 + l, 0, .75, (H - .05) * .75 + w * .20), (.7, .8, 0, w * .75 + th * .45), (-.75, .7, .05, w * .75 + th * .5), (.7, -.8, .02, w * .8 + th * .45), (-.7, -.8, 0, w * .78 + th * .42), (.1, -1, .10, th * .95 + .1 * H * .4), (-.05, 1, .12, th * .95 + .12 * H * .4)] + ([(.35, .3, 1, H * .82)] if kind in (1, 3) else []), .03)
    if kind == 5: f.limb((.30, -.5, H * .66), (.38, .5, H * .70), .13, .12, .03, cut=True)      # one with a hole worn through it, as the old ones that oaths were sworn through
    rough(f, 60 + i, .13, .035); f.push(lambda X, Y, Z: .022 * (np.abs(np.mod(Z * 2.1 + X * .7 + .8 * noise(X * 1.5, Y * 1.5, Z), 1) - .5) - .25)); s = f.mesh(3200); stonepaint(s, f, 60 + i, 1.3, .55, 1.6, vox=vx); L = [s]
    if kind in (0, 2):      # cups and a boat, cut by people nobody remembers
        sf = Surf(s); L += [q_ for x, z, r in ((-.12, 1.30, .030), (.08, 1.42, .026), (.02, 1.18, .032), (.18, 1.22, .024), (-.05, 1.62, .026)) for q_ in [mark(sf, [V(x - r, -.9, z), V(x + r, -.9, z)], r * 2, '#4c4a48', Y_, .002)]] + [m for P, wd in (([V(-.26, -.9, .86), V(-.20, -.9, .78), V(.16, -.9, .78), V(.26, -.9, .90)], .022), ([V(-.20, -.9, .84), V(.17, -.9, .84)], .018), *[([V(x, -.9, .84), V(x, -.9, .93)], .012) for x in (-.13, -.05, .03, .11)]) for m in cutline(sf, P, wd, Y_, '#55504a', '#aaa390')]
    for j in range(7): a = j / 7 * 6.283 + R.uniform(-.3, .3); r = R.uniform(.08, .16); lump(L, (math.cos(a) * (w + .10), math.sin(a) * (th + .13), r * .25), (r, r * .85, r * .7), .55)
    add('riteRing_%d' % (i + 1), L, .05, share=.13)
# ================================================================ the rune stones, whole and in six pieces each. The root goes 0.75 m down
STONES = [(2.10, .54, .10, ((.62, .1, .80, 1.90), (-.5, 0, .85, 1.98))), (1.84, .59, -.06, ((.30, 0, .95, 1.72), (-.75, 0, .62, 1.62))), (2.22, .51, .04, ((.72, 0, .70, 1.86), (-.72, 0, .70, 1.84))), (1.96, .58, -.10, ((.86, 0, .46, 1.36), (-.18, 0, 1, 1.86))), (1.78, .56, .07, ((.45, .1, .88, 1.70), (-.45, 0, .90, 1.60)))]
B = -.75
def slabstone(i, vx=.024):
    H, hw, lean, top = STONES[i]; f = Field((-.82, -.36, B - .05), (.82, .40, H + .10), vx); f.box((0, .02, (H + B) / 2), (hw + .04, .17, (H - B) / 2), rd=.05)
    chop(f, [(.97, 0, .10 + lean, hw * 1.0 + .09 + lean * .7), (-.97, .02, .07 - lean, hw * 1.0 + .06 - lean * .7), (.8, .7, .05, hw * .8 + .115), (-.78, .72, -.04, hw * .78 + .105), (.80, -.68, .04, hw * .8 + .115), (-.82, -.66, -.03, hw * .82 + .11), (0, 1, .12, .27), (.9, 0, -.55, .70), (-.9, .1, -.50, .66)] + list(top), .016); chop(f, [(.92, .05, .26, hw * .92 + .26 * H * (.62 + .08 * lean * 9)), (-.90, .05, .30, hw * .90 + .30 * H * (.58 - .5 * lean)), (.94, -.1, -.22, hw * .95 - .03), (-.95, -.1, -.20, hw * .95 - .02), (.75, -.5, .45, hw * .75 + .10 + .45 * H * .62), (-.72, -.5, .48, hw * .72 + .09 + .48 * H * .66)], .012)
    f.push(lambda X, Y, Z: (.15 * (noise(Z * 1.7 + i * 9, 3 + 2 * (X > 0), 1) - .5) + .030 * (noise(Z * 7.3 + i * 5, 7 + 2 * (X > 0), 2) - .5)) * ss(hw * .60, hw * .92, np.abs(X))); rough(f, 80 + i, .085, .026, .12); f.d = np.maximum(f.d, -(f.ax[1][None, :, None] + FACE)).astype(F)
    f.push(lambda X, Y, Z: -.055 * np.clip(noise(X * 3.4 + i * 5, 7, Z * 3.4) - .60, 0, 1) * ss(-FACE + .08, -FACE, Y) * ss(hw * .72, hw * .98, np.abs(X)))      # flakes gone from the edge of the face
    return f
def stoneskin(s, f, i, lichen=1.2): stonepaint(s, f, 80 + i, 1.0, .10, lichen, vox=.024); k = ss(.35, -.05, s.p[:, 2]); s.c = lerp(s.c, hx('#4a3a2c') * (.8 + .4 * noise(s.p[:, 0] * 8, s.p[:, 1] * 8, s.p[:, 2] * 8))[:, None], (k * .72)[:, None]); g = (s.n[:, 1] < -.85) & (np.abs(s.p[:, 1] + FACE) < .03); s.c = np.where(g[:, None], lerp(s.c, hx('#94908a') * np.ones(3), .30), s.c); return s
def pieces(i):
    """six ways through it, as it breaks: the foot stays, the rest goes"""
    H = STONES[i][0]; R = np.random.RandomState(90 + i); C = [V(0, 0, -.2), V(-.24, 0, .78 + .1 * R.rand()), V(.26, .02, .92 - .1 * R.rand()), V(-.20, 0, 1.30), V(.18, .02, 1.42), V(0, 0, H - .12)]
    for a, c in enumerate(C):
        f = slabstone(i, .032); X, Y, Z = f.grid()[1:]; wob = .05 * (fbm(X * 5 + i, Y * 5, Z * 5) - .5)
        for b, e in enumerate(C):
            if a == b: continue
            n = unit(e - c + V(0, .10 * (-1) ** (a + b), 0)); m = (c + e) / 2 + V(0, 0, .22 if a == 0 or b == 0 else 0); f.d = np.maximum(f.d, n[0] * (X - m[0]) + n[1] * (Y - m[1]) + n[2] * (Z - m[2]) + (wob if a < b else -wob)).astype(F)
        s = f.mesh(520); stoneskin(s, f, i, 0); q = s.n[:, 1] > -.85; s.c = np.where((q & (np.abs(s.p[:, 1]) < .12) & (np.abs(s.p[:, 0]) < STONES[i][1] * .8))[:, None], s.c * .5 + hx('#a5a19a') * .5, s.c); yield a, s
for i in range(len(STONES)):
    if want('blotStone_%d' % (i + 1)): f = slabstone(i); s = f.mesh(5600); stoneskin(s, f, i); add('blotStone_%d' % (i + 1), [s], .03, ground=None if False else B, share=.16)
    if want('blotStone_%d_p0' % (i + 1), 'runePieces'):
        for a, s in pieces(i): NAMES and NAMES.add('blotStone_%d_p%d' % (i + 1, a)); add('blotStone_%d_p%d' % (i + 1, a), [s], .04, ground=B, share=.3)
# ================================================================ the turf it breaks up through: a sod with its earth and its roots. What is grass has its alpha at 1: it takes the ground's own colour where it lies
for i in range(4):
    if not want('riteSod_%d' % (i + 1)): continue
    R = np.random.RandomState(500 + i); w, d = (.34, .27, .40, .22)[i], (.24, .22, .27, .18)[i]; f = Field((-w - .1, -d - .1, -.24), (w + .1, d + .1, .08), .016); f.box((0, 0, -.06), (w * .92, d * .9, .062), rd=.03); f.ell((0, 0, -.13), (w * .72, d * .7, .075), .06); chop(f, [(math.cos(a), math.sin(a), .2, (abs(math.cos(a)) * w + abs(math.sin(a)) * d) * R.uniform(.80, 1.0)) for a in np.arange(7) * .9 + i], .02); f.push(lambda X, Y, Z: .05 * (fbm(X * 7 + i, Y * 7, Z * 7) - .5) * ss(.02, -.05, Z) + .02 * (fbm(X * 9 + i, Y * 9, 2) - .5)); s = f.mesh(900); s.normals(); g = fbm(s.p[:, 0] * 12, s.p[:, 1] * 12, s.p[:, 2] * 12 + i); s.c = np.clip(lerp(hx('#3b2a1c'), hx('#6a4d33'), ss(.35, .65, g)[:, None]), 0, 1); top = (s.n[:, 2] > .45) & (s.p[:, 2] > -.045); s.w = top * 1.0; L = [s]
    for j in range(16): a = R.uniform(0, 6.28); p = V(math.cos(a) * w * R.uniform(.5, .86), math.sin(a) * d * R.uniform(.5, .86), -.09); o = V(math.cos(a), math.sin(a), 0); t = tube([p, p + o * .05 - Z_ * R.uniform(.03, .07), p + o * R.uniform(.05, .10) - Z_ * R.uniform(.08, .17)], [.0045, .003, .0008], 3, 4, hx('#8a6f4f') * R.uniform(.7, 1.1)); L.append(t)
    n = 260; a = R.uniform(0, 6.28, n); r = np.sqrt(R.uniform(0, 1.0, n)); D = np.stack([R.normal(size=n) * .55, R.normal(size=n) * .55, np.ones(n) * .8], 1); k = cards(np.stack([np.cos(a) * r * w * .9, np.sin(a) * r * d * .9, np.full(n, -.004)], 1), D, np.stack([D[:, 0] * .4, D[:, 1] * .4, np.ones(n)], 1), .013, R.uniform(.07, .19, n), np.tile(hx('#808080'), (n, 1)), 0, .1, 1.0); k.w[:] = 1; L.append(k)
    for j in range(9): a = R.uniform(0, 6.28); L.append(cobble((math.cos(a) * w * R.uniform(.2, .8), math.sin(a) * d * R.uniform(.2, .8), -.115 - .03 * R.rand()), V(1, .8, .7) * R.uniform(.018, .042), None, ['#8b857b', '#6f6a63'], 6, 4))
    add('riteSod_%d' % (i + 1), L, .03, sway=True, shadow=False, share=.3)
# ================================================================ fire bowls, poles, and what the people have in their hands
if want('riteBowl'):      # a cairn to the hip, and on it a boulder somebody has hollowed out, black within
    L = []; R = np.random.RandomState(12); CC = ('#77726b', '#6d6862', '#837c72')
    for z, n, r0, r, h in ((.07, 6, .27, .155, .12), (.26, 5, .205, .150, .105), (.455, 4, .155, .150, .105)):
        for i in range(n): a = (i + R.uniform(-.14, .14) + z * 2.3) / n * 6.283; k = R.uniform(.86, 1.18); lump(L, (math.cos(a) * r0, math.sin(a) * r0, z + R.uniform(-.015, .015)), (r * k, r * k * R.uniform(.72, .95), h * R.uniform(.92, 1.12)), .35 if z < .2 else .12, CC)
    f = Field((-.56, -.54, .44), (.56, .54, .98), .021); f.ell((0, 0, .72), (.43, .39, .185)); chop(f, [(.9, .3, .25, .47), (-.8, .5, .2, .47), (.15, -1, .2, .47), (-.4, -.9, -.1, .33), (.55, .8, -.2, .32)], .03); rough(f, 21, .07, .03); f.d = np.maximum(f.d, f.ax[2][None, None, :] - .855 - .016 * np.sin(f.ax[0] * 5)[:, None, None]).astype(F); f.ell((.01, 0, .93), (.325, .29, .20), .02, cut=True)
    s = f.mesh(2300); stonepaint(s, f, 21, .6, .10, .8, vox=.021); p = s.p; r = np.hypot(p[:, 0] / .34, p[:, 1] / .30); s.c = np.clip(lerp(s.c, hx('#211b19') * (.8 + .5 * noise(p[:, 0] * 11, p[:, 1] * 11, p[:, 2] * 9))[:, None], (np.maximum(ss(1.02, .86, r) * (p[:, 2] > .72), .75 * ss(1.35, 1.0, r + .35 * (noise(p[:, 0] * 7, p[:, 1] * 7, 4) - .5)) * ss(.74, .84, p[:, 2])))[:, None]), 0, 1); L.append(s)
    for i in range(20): a = R.uniform(0, 6.28); r = .22 * math.sqrt(R.rand()); L.append(cobble((math.cos(a) * r, math.sin(a) * r, .755 + .03 * R.rand()), (.055, .045, .035), None, ['#1d1917', '#2a2421', '#3a2019'], 7, 5))
    for i in range(6): a = i / 6 * 6.283 + .3; L.append(log((math.cos(a) * .22, math.sin(a) * .21, .78), (-math.cos(a) * .06, -math.sin(a) * .05, .98 + .03 * (i % 3)), .027, .020, ['#2c241e'], i, 7, 3, .06, char=True))
    add('riteBowl', L, .03, share=.2)
for i, k in enumerate(('horse', 'ram', 'deer')):
    if want('ritePole_%d' % (i + 1)):
        H = (2.85, 2.45, 2.65)[i]; L = [log((0, 0, -.35), (.05 * (i - 1), .02, H), .052, .036, ['#7b6547', '#6a5539'], i, 9, 9, .04, knots=2)] + skull(k, (.05 * (i - 1), -.03, H + .04), 1.0) + [cord([V(math.cos(a) * .052 + .05 * (i - 1) * .93, math.sin(a) * .052, H - .16 - .010 * a) for a in np.linspace(0, 19, 60)], .009, '#8a744f')]
        for j in range(5): a = j * 1.26; r = .09; lump(L, (math.cos(a) * .13, math.sin(a) * .13, r * .3), (r, r * .8, r * .7), .4)
        add('ritePole_%d' % (i + 1), L, .03, share=.22)
        add('ritePole_%dc' % (i + 1), [rag(.05 * (i - 1) * .9 + x, -.055, H - .24, l, w, c, 40 + i * 5 + j) for j, (x, l, w, c) in enumerate(((-.055, .78, .11, RED), (.06, .58, .10, BONE if i != 1 else OCHRE), (.0, .95, .08, RED if i != 2 else BLUE)))], .05, sway=True, shadow=False, share=.5) if NAMES is None else (NAMES.add('ritePole_%dc' % (i + 1)), add('ritePole_%dc' % (i + 1), [rag(.05 * (i - 1) * .9 + x, -.055, H - .24, l, w, c, 40 + i * 5 + j) for j, (x, l, w, c) in enumerate(((-.055, .78, .11, RED), (.06, .58, .10, BONE if i != 1 else OCHRE), (.0, .95, .08, RED if i != 2 else BLUE)))], .05, sway=True, shadow=False, share=.5))
# the lur: a long straight horn of split wood wound with birch bark, as the one in the Oseberg ship. Held: its mouth along +z from the hand
if want('lur'):
    P = [V(0, 0, z) for z in np.linspace(-.34, .74, 9)]; L = [tube(P, [.013, .0145, .017, .020, .024, .029, .035, .042, .052], 14, 40, lambda t, a, p: lerp(hx('#a58a60'), hx('#7d6444'), noise(np.cos(a) * 9, np.sin(a) * 9, t * 5)[:, None]) * (.9 + .2 * noise(np.cos(a) * 30, np.sin(a) * 30, t * 3))[:, None]), tube([V(0, 0, .735), V(0, 0, .70), V(0, 0, .50)], [.048, .040, .020], 14, 4, hx('#2a1e16')), ball((0, 0, -.345), (.020, .020, .012), 3, hx('#c9b68c'), 10, 6, 0, 0)]
    for z in (-.26, -.12, .04, .20, .36, .52, .66): r = float(np.interp(z, np.linspace(-.34, .74, 9), [.013, .0145, .017, .020, .024, .029, .035, .042, .052])); L.append(tube([V(0, 0, z - .017), V(0, 0, z), V(0, 0, z + .017)], [r + .0035] * 3, 14, 4, lambda t, a, p: lerp(hx('#d9cbb0'), hx('#8c6a4c'), (noise(a * 3, t * 30 + z * 9) > .62)[:, None] * 1.0)))
    add('lur', L, .02, shadow=False, share=.3)
if want('riteDrum'):      # a great frame drum hung in a stand of three poles, its skin toward the one who beats it
    c, D = V(0, 0, 1.02), unit(V(0, -.96, .28)); S = X_; U = unit(np.cross(S, D)); at = lambda a, r, d: c + (S * math.cos(a) + U * math.sin(a)) * r + D * d; A = np.linspace(0, 6.2832, 33); L = []
    P = np.array([[at(a, r, d) for a in A] for r, d in ((.40, -.075), (.425, -.07), (.425, .07), (.40, .075))]); L.append(sheet(P, hx('#7d5a3a') * (.8 + .35 * noise(P[..., 0] * 5, P[..., 2] * 22, P[..., 1] * 5))[..., None], .006))
    Q = np.array([[at(a, r, .076 + .006 * (1 - r / .42)) for a in A] for r in np.linspace(.002, .418, 9)]); g = noise(Q[..., 0] * 6, Q[..., 2] * 6, 4); L.append(sheet(Q, (hx('#d8c49a') * (.78 + .30 * g)[..., None]), .004)); sf = Surf(L[-1])
    L += [m for a0 in np.arange(8) * .7854 for m in [mark(sf, [at(a0, .24, .4), at(a0 + .16, .33, .4), at(a0, .39, .4)], .018, '#7d2b22', -D, .003)]] + [mark(sf, [at(a, .19, .4) for a in np.linspace(0, 6.2832, 26)], .014, '#7d2b22', -D, .003), mark(sf, [at(a, .062, .4) for a in np.linspace(0, 6.2832, 14)], .020, '#4a2a20', -D, .003)]
    for a in np.arange(16) * .3927 + .1: L.append(cord([at(a, .428, .070), at(a + .19, .430, -.066)], .0045, '#c0a878')); L.append(cord([at(a + .19, .430, -.066), at(a + .3927, .428, .070)], .0045, '#c0a878'))
    top = V(0, .10, 1.72); L += [log((x, y, -.05), V(*top) + V(x, y - .1, 0) * -.10 + V(0, 0, .10), .032, .024, ['#7b6547', '#6a5539'], i, 9, 7, .04) for i, (x, y) in enumerate(((-.62, -.26), (.62, -.26), (0, .72)))] + [cord([at(a, .43, 0), lerp(at(a, .43, 0), V(*top), .5), V(*top)], .008) for a in (1.05, 2.09)] + [cord([V(*top) + V(math.cos(a) * .055, math.sin(a) * .055, -.03 + .008 * a) for a in np.linspace(0, 12, 30)], .010)]
    add('riteDrum', L, .03, share=.25)
if want('drumClub'): add('drumClub', [log((0, 0, -.10), (0, 0, .34), .012, .011, ['#8b7350'], 1, 8, 5, .02), ball((0, 0, .37), (.045, .045, .052), 4, hx('#b8a27c'), 12, 8, .10, 0), cord([V(math.cos(a) * .030, math.sin(a) * .030, .318 + .002 * a) for a in np.linspace(0, 12, 26)], .004, '#6d5334')], .02, shadow=False, share=.4)
if want('blodTwig'):      # a bundle of birch twigs, their ends red
    R = np.random.RandomState(3); L = [cord([V(math.cos(a) * .017, math.sin(a) * .017, -.02 + .004 * a) for a in np.linspace(0, 16, 40)], .004, '#8d3128')]
    for i in range(17): a = R.uniform(0, 6.28); r = R.uniform(.002, .014); o = V(math.cos(a), math.sin(a), 0); L.append(tube([o * r - Z_ * .11, o * r + Z_ * .06, o * (r + .04) + Z_ * .24, o * (r + R.uniform(.05, .10)) + Z_ * R.uniform(.34, .44)], [.0042, .0036, .0026, .0010], 4, 9, lambda t, a_, p: lerp(hx('#5c4032'), hx('#7c1712'), ss(.50, .62, t)[:, None])))
    add('blodTwig', L, .02, shadow=False, share=.5)
if want('blodBowl'): add('blodBowl', bowl((0, 0, 0), .125, .55, '#5b4330', '#5e0f0d', 22) + [cord([V(math.cos(a) * .122, math.sin(a) * .122, .067) for a in np.linspace(0, 6.2832, 24)], .004, '#a98a5c')], .02, shadow=False, share=.4)
O.save()
