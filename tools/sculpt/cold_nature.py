"""blender -b --factory-startup -P tools/sculpt/cold_nature.py -- <work>/coldnature [names]      (KEEP=1: the others in the set are kept)
The nature of the cold land (Clarence, 2026-12-29): spruces and birches under snow, what peeps out of it, stones, drifts, ice, and what the sea has left.
A tree is called by its kind first (pine_snow1, birch_snow1): felling, stump, sounds and the chart know it by that word. Its shape for far away (.far) is laid here too, straight into the folder of .glb files."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cold_kit as CK
from cold_kit import *
import pieces_glb as PG
import timber as TM
import out as OUT
from out import tube, sprigs, twigged, cards, spline, combs
from ch1kit import borrow
from far import above
src_ = open(os.path.join(HERE, 'trees.py'), encoding='utf8').read(); exec(src_[src_.index('def bark('):src_.index('# --- spruce')]); exec(src_[src_.index('def white('):src_.index('def birch(')])
split = lambda z: ss(1.15, .45, z)          # where a birch's cracked foot gives way to white, as in trees.py
GLB = os.path.join(os.path.dirname(os.path.abspath(STEM)), 'glb')
FIR = ('#16301f', '#24482c', '#3f6a3a')


def whole(name, near_, far_, farthest_=None):
    """a tree as it is: its corners' alpha is how the wind takes it"""
    if not want(name): return
    O.add(name, near_, far_); print('   ', name, 'corners', len(near_.p), len(far_.p), len(farthest_.p) if farthest_ else 0, flush=True)
    if farthest_:
        s = farthest_; s.n if s.n is not None else s.normals(); os.makedirs(GLB, exist_ok=True); PG.write(os.path.join(GLB, name + '.far.glb'), name, [(s.p, s.n, s.c, s.w, s.f)], ['far'])


def pad(Q, wide, high, seed, nu, sway=.35, fine=False):
    """snow lying along a bough: round above, flat below, its edge in lobes, thickest a little before the tip where the bough hangs"""
    Q = np.array(Q, float); T = np.linspace(0, 1, nu + 1); P = np.array([spline(Q, u) for u in T]); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); S = np.cross(D, V(0, 0, 1)); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; N = np.cross(S, D)
    ring = [(-1, -.10), (-1.0, .16), (-.86, .52), (-.55, .84), (-.18, .99), (.18, .99), (.55, .84), (.86, .52), (1.0, .16), (1, -.10), (.4, -.28), (-.4, -.28)] if fine else [(-1, -.14), (-.96, .22), (-.66, .74), (0, 1.0), (.66, .74), (.96, .22), (1, -.14), (0, -.30)] if not far() else [(-1, -.1), (-.62, .74), (.62, .74), (1, -.1)]; rows = []
    for i, u in enumerate(T):
        end = np.clip(np.sin(np.pi * min(1.0, (u * .94 + .03))) ** .52, .04, 1); w = wide * end * (.62 + .55 * u) ; h = high * end * (.75 + .5 * u)
        rows.append([P[i] + S[i] * w * x * (1 + .55 * (noise(u * nu * .55 + seed, x * 1.3 + 5) - .5) * 2 * (abs(x) > .5)) + (V(0, 0, 1) * .72 + N[i] * .28) * h * z * (1 + .5 * (noise(u * nu * .5 + seed * 1.7, x + 9) - .5)) - V(0, 0, 1) * abs(x) ** 2 * w * .30 for x, z in ring])
    s = net(np.array(rows), V(1, 1, 1), loop=True); s.normals()
    if ((s.p - P.mean(0)) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.clip(snowcol(s.p, s.n, seed), 0, 1); s.w[:] = sway; return s


def laden(seed, H, W, z0=.12, heavy=1.0, drop0=.95, drop1=.10, gap=(.60, .30), lean=(0, 0), broken=False, thin=1.0):
    """a spruce as the winter leaves it: each bough bent under its own pad of snow, the needles dark beneath"""
    R = np.random.RandomState(seed); f = far(); L = []; B = bark(hx('#6d594a'), hx('#483b33'), hx('#93806f'), 11, .12, seed, .2); rb = .020 * H; top = V(lean[0], lean[1], H - .2); ax = [V(0, 0, -.15), V(lean[0] * .05, 0, H * .3), V(lean[0] * .4, lean[1] * .5, H * .65), top]
    if f: L.append(tube(ax, [rb * 1.15, rb * .72, rb * .42, .02], 6, 8, **B))
    else: L += [above(tube(ax, [rb * .66, rb * .72, rb * .42, .012], 9, 22, **B), 2.7), TM.tree('pine', [spline(ax, 1.35 / (H * .3) / 3)] + ax[1:], [TM.KIND['pine']['r'] * 1.02, rb * .80, rb * .46, .02], top=3.3), TM.butt('pine')]
    G0, G1, G2 = (hx(c) for c in FIR); z = max(.9, z0 * H); k = 0; tw = []; skirt = []
    while z < H - .30:
        t = (z - z0 * H) / (H - z0 * H); LL = W * (1 - t) ** .80 * (.70 + .30 * min(1, t * 6 + .3)) + .14; n = max(4, int(round(lerp(7.4, 4, t)))); c0 = spline(np.array(ax), min(1, max(0, z / (H - .2)))); LL *= R.uniform(.86, 1.12); skirt.append((z, LL, c0))
        for i in range(n):
            a = (i + (k % 2) * .5) / n * 6.283 + R.uniform(-.25, .25); l = LL * R.uniform(.78, 1.16) * thin; d = V(math.cos(a), math.sin(a), 0); dr = lerp(drop0, drop1, t ** .8) * R.uniform(.8, 1.2); c1 = c0 + V(0, 0, R.uniform(-.12, .12) * (1 - t))
            dr = min(dr, max(.05, (c1[2] - .10) / (.86 * l)))       # a low bough lies down on the snow, not under it
            Q = [c1, c1 + d * l * .34 + V(0, 0, .02 - .10 * l * dr), c1 + d * l * .70 + V(0, 0, -.42 * l * dr), c1 + d * l * .98 + V(0, 0, -.86 * l * dr)]; hv = heavy * R.uniform(.75, 1.25); low_ = c0[2] < 5.4
            if not f or t < .4: L.append(tube(Q, [.018 * l + .008, .009 * l + .006, .003], pick(6 if low_ else 4, 3), pick(4 if low_ else 3, 2), col=hx('#4b3d35'), sway=.35))
            u0 = .16 if l > .7 else .0; qq = [spline(np.array(Q), u) + V(0, 0, .035 + .02 * l) for u in np.linspace(u0, 1.02, 5)]; sd = R.randint(1000)
            big = low_ and l > 1.0; wide = (.13 + .185 * l) * (.8 + .2 * hv) * (.66 if big else 1); lay = R.rand() < .94
            if lay: L.append(pad(qq, wide, (.075 + .095 * l ** .7) * hv, sd, pick(10 if big else 5 if l > .6 else 4, 3), fine=big and not f))
            if lay and big:             # and on the side stems, one after another down both sides
                for h_ in range(2 if l < 1.6 else 3):
                    for sg in (-1, 1):
                        u = .30 + .24 * h_ + R.uniform(-.05, .05); o = spline(np.array(Q), u); e = spline(np.array(Q), u + .08) - spline(np.array(Q), u - .06); e /= np.linalg.norm(e); s0 = np.cross(e, V(0, 0, 1)); s0 /= np.linalg.norm(s0); w_ = l * (.40 - .07 * h_) * R.uniform(.8, 1.15); dd = e * .62 + s0 * sg * .80 + V(0, 0, -.14)
                        L.append(pad([o + s0 * sg * .04, o + dd * w_ * .55 + V(0, 0, .02), o + dd * w_ - V(0, 0, .10 * w_)], w_ * .34, .055 + .07 * w_, sd + h_ * 7 + sg, pick(6, 2)))
            m = max(3, int(round(l / (.20 if low_ else .27)))) if not f else max(2, int(round(l / .55)))         # the twigs that hang out from under the snow, to both sides and ahead
            for j in range(m):
                u = lerp(.12, 1.0, (j + .5) / m); q = spline(np.array(Q), u); e = spline(np.array(Q), min(1, u + .08)) - spline(np.array(Q), u - .06); e /= np.linalg.norm(e); s0 = np.cross(e, V(0, 0, 1)); s0 /= np.linalg.norm(s0) + 1e-9; w = (.13 + .185 * l) * (.62 + .55 * u)
                for s in (-1, 1):
                    for r_ in range(1 if f else 3 if low_ else 2):
                        o = q + s0 * s * w * R.uniform(.15, .72) + e * R.uniform(-.1, .1); dd = e * R.uniform(.35, .75) + s0 * s * R.uniform(.45, .95) + V(0, 0, -R.uniform(.25, .95)); ln = (R.uniform(.24, .40) if low_ else R.uniform(.34, .52)) * min(1, .55 + l * .5) * (1.55 if f else 1); tw.append((o - V(0, 0, .03), dd, V(0, 0, 1) + d * .7 + s0 * s * .5, ln, lerp(G0, lerp(G1, G2, R.rand() ** 2), .25 + .75 * u) * R.uniform(.8, 1.2)))
            q = np.array(Q[3]); [tw.append((q - V(0, 0, .02), d + V(0, 0, -R.uniform(.3, 1.0)) + V(-d[1], d[0], 0) * R.uniform(-.5, .5), V(0, 0, 1) + d, R.uniform(.26, .42) * min(1, .5 + l * .6), lerp(G1, G2, R.rand()) * 1.05)) for _ in range(1 if f else 3)]
        z += lerp(gap[0], gap[1], t) * R.uniform(.82, 1.2); k += 1
    P, D, Nn, Ln, C = (np.array(q) for q in zip(*tw)); L.append(sprigs(P, D, Nn, Ln, Ln * .46 + .02, np.clip(C, 0, 1), .30, .5))
    if not broken:        # the leader stands up out of its cap
        L.append(tube([top - V(0, 0, .5), top + V(0, 0, .5)], [.022, .005], 4, 2, col=lerp(G1, G2, .4), sway=.5)); L.append(pad([top + V(-.04, 0, -.42), top + V(.03, .02, -.12), top + V(.02, 0, .20)], .13 * heavy, .10, seed, 3))
    s = join(L); inn = np.hypot(s.p[:, 0], s.p[:, 1]) / (W * np.clip(1 - s.p[:, 2] / H, .06, 1) + .2); s.c = np.clip(s.c * (.60 + .40 * ss(.05, .75, inn))[:, None], 0, 1); return s, skirt, rb


def spruce_far(skirt, H, W, seed, rb):
    """from 165 m on: ragged skirts, white above and dark beneath their edge"""
    R = np.random.RandomState(seed); L = [tube([V(0, 0, -.4), V(0, 0, H * .5)], [rb, rb * .5], 4, 1, col=hx('#4b3d35'))]; n = 9; step = max(1, int(round(len(skirt) / 9)))
    for j, (z, LL, c) in enumerate(skirt[::step]):
        a = np.arange(n) / n * 6.283 + R.uniform(0, 1); r = LL * R.uniform(.80, 1.14, n); up = step * .62; drop = LL * .48; e = np.stack([c[0] + np.cos(a) * r, c[1] + np.sin(a) * r, z - drop * R.uniform(.7, 1.2, n)], 1); m = np.stack([c[0] + np.cos(a) * r * .52, c[1] + np.sin(a) * r * .52, np.full(n, z + .12)], 1); t = np.stack([c[0] + np.cos(a) * r * .10, c[1] + np.sin(a) * r * .10, np.full(n, z + up)], 1)
        cc = lambda x: np.broadcast_to(np.array(x, float), (n, 3)); g = lerp(hx(FIR[0]), hx(FIR[1]), .5); P = np.stack([e * V(.80, .80, 1) - V(0, 0, .16), e, m, t]); C = np.stack([cc(g), cc(lerp(hx(SNOW2), g, .30)), cc(hx(SNOW)), cc(hx(SNOW2) * .92)]); s = net(P, C, loop=True); s.normals(); s.f = s.f if (s.n[n:n * 2] * np.stack([np.cos(a), np.sin(a), a * 0], 1)).sum() > 0 else s.f[:, ::-1]; s.normals(); L.append(s)
    return join(L)


def tree(name, **q):
    if not want(name): return
    CK._far[0] = 0; a, sk, rb = laden(**q); CK._far[0] = 1; b, _, _ = laden(**q); CK._far[0] = 0; whole(name, a, b, spruce_far(sk, q['H'], q['W'], q['seed'], rb))


tree('pine_snow1', seed=701, H=12.4, W=2.35, lean=(.1, .05))
tree('pine_snow2', seed=702, H=10.4, W=2.75, z0=.08, heavy=1.25, drop0=1.05, gap=(.66, .34), lean=(-.1, .1))
tree('pine_snow3', seed=703, H=14.2, W=1.70, z0=.10, heavy=1.30, drop0=1.35, drop1=.45, gap=(.58, .34), lean=(.15, -.1))
def sapling(name, seed, H, W):
    """a young spruce, more snow than tree: it is not felled"""
    if not want(name): return
    LL = []
    for i in (0, 1):
        CK._far[0] = i; R = np.random.RandomState(seed); L = [tube([V(0, 0, -.1), V(.03, 0, H * .5), V(0, .02, H)], [.05 * H / 3, .03, .006], pick(6, 3), 4, col=hx('#4b3d35'), sway=.1)]; z = .16; tw = []; k = 0
        while z < H * .93:
            t = z / H; n = max(3, int(lerp(6, 3, t))); l0 = W * (1 - t) ** .85 + .08
            for j in range(n):
                a = (j + (k % 2) * .5) / n * 6.283 + R.uniform(-.25, .25); l = l0 * R.uniform(.8, 1.15); d = V(math.cos(a), math.sin(a), 0); dr = min(.62, max(.05, (z - .05) / l)); Q = [V(0, 0, z), d * l * .5 + V(0, 0, z - .2 * l * dr), d * l + V(0, 0, z - .8 * l * dr)]; L.append(pad([q + V(0, 0, .03) for q in Q], .07 + .22 * l, .06 + .11 * l, R.randint(999), pick(5, 3)))
                for g in range(pick(7, 2)): u = R.uniform(.3, 1); q = spline(np.array(Q), u); s0 = V(-d[1], d[0], 0) * R.choice([-1, 1]); tw.append((q + s0 * .1 * l - V(0, 0, .02), d * .7 + s0 * R.uniform(.2, 1) - V(0, 0, R.uniform(.2, .8)), V(0, 0, 1) + d, R.uniform(.18, .30) * pick(1, 1.6), lerp(hx(FIR[0]), hx(FIR[2]), R.rand()) * R.uniform(.8, 1.2)))
            z += lerp(.30, .20, t) * R.uniform(.85, 1.15) * (H / 3) ** .4; k += 1
        P, D, Nn, Ln, C = (np.array(q) for q in zip(*tw)); L.append(sprigs(P, D, Nn, Ln, Ln * .46 + .02, np.clip(C, 0, 1), .30, .4)); L.append(pad([V(0, 0, H * .90), V(.02, 0, H * .97), V(.01, 0, H * 1.03)], .07, .06, seed, 3)); s = join(L); s.c = np.clip(s.c * (.66 + .34 * ss(.0, .6, np.hypot(s.p[:, 0], s.p[:, 1]) / W))[:, None], 0, 1); LL.append(s)
    CK._far[0] = 0; O.add(name, *LL)


sapling('cold_sapling_1', 711, 1.7, .62)
sapling('cold_sapling_2', 712, 3.1, .95)
tree('pine_snow4', seed=704, H=8.2, W=1.95, z0=.07, heavy=1.35, drop0=1.15, drop1=.2, gap=(.52, .30), lean=(.25, .15))


# ---------------------------------------------------------------- birches, bare, the snow along their limbs

def snowline(Q, rr, seed, high=.05, sway=.2, step=.16):
    """snow along the upper side of a limb, broken here and there where it has slid off"""
    Q = np.array(Q, float); ln = np.linalg.norm(np.diff(Q, axis=0), axis=1).sum(); n = max(3, int(ln / (step * pick(1, 2.6)))); T = np.linspace(0, 1, n + 1); P = np.array([spline(Q, u) for u in T]); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); S = np.cross(D, V(0, 0, 1)); m = np.linalg.norm(S, axis=1, keepdims=True); S = S / (m + 1e-9); r_ = np.interp(T, np.linspace(0, 1, len(rr)), rr); lie = ss(.35, .62, m[:, 0]) * ss(.30, .42, noise(T * ln * .8 + seed, 2.2)) * np.minimum(1, np.minimum(T, 1 - T) * 9 + .02)
    N = np.cross(S, D); row = [(-1.0, .15, .0), (-.95, .60, .55), (0, .9, 1.0), (.95, .60, .55), (1.0, .15, .0)] if not far() else [(-1.0, .2, .1), (0, .8, 1.0), (1.0, .2, .1)]
    G = np.stack([P + S * (x * (r_ * 1.06 + .012 * lie))[:, None] + N * (z * r_)[:, None] + V(0, 0, 1) * (h * lie * high * (.7 + .6 * noise(T * ln * 2 + seed, 7.7)) - (1 - lie) * r_ * .7)[:, None] for x, z, h in row], 1)
    s = up_net(G, V(1, 1, 1)); s.normals(); s.c = np.clip(snowcol(s.p, s.n, seed), 0, 1); s.w[:] = sway; return s


def frosted(seed, H, W, arch=False, two=False):
    """a birch in deep winter: white bole, limbs with snow along them, twigs in fans; arch: bent over by its load until its crown freezes to the ground, as they stand along every northern path"""
    R = np.random.RandomState(seed); L = []; f = far(); TW = hx('#5d4a45')
    for st in range(2 if two else 1):
        h = H * (1 if not st else .86); r = .0135 * h; b0 = V(.22 * (1 if st else -1), 0, 0) if two else V(0, 0, 0); lean = V(R.uniform(-.4, .4), R.uniform(-.3, .3), 0) + (V(.7, .3, 0) * (1 if st else -1) if two else 0)
        ax = [V(0, 0, -.15), V(.10, 0, H * .30), V(.9, .05, H * .52), V(2.5, .12, H * .56), V(4.0, .2, H * .40), V(4.9, .3, .9)] if arch else [b0 + V(0, 0, -.15), b0 + lean * .16 + V(0, 0, h * .3), b0 + lean * .55 + V(R.uniform(-.2, .2), R.uniform(-.2, .2), h * .65), b0 + lean + V(0, 0, h * .97)]
        rr = [r * 1.13, r * .96, r * .80, r * .58, r * .34, .012] if arch else [r * 1.13, r * .86, r * .52, .014]; ax = np.array(ax)
        if f: s = tube(ax, rr, 6, 9 if arch else 7, col=lambda t, a, p: white(p, np.broadcast_to(hx('#5b4c42'), p.shape), seed, h)); L.append(s)
        else:
            L.append(TM.tree('birch', [spline(ax, .10 if arch else .13)] + list(ax[1:]), [rr[0]] + rr[1:], at=b0[:2], k=r * 1.13 / .177 if two else 1, reach=.60 if two else None, top=99, rough=split, over=lambda p, c: lerp(white(p, c, TM.KIND['birch']['bark'], h), white(p, c, seed, h), ss(.45, .85, p[:, 2])[:, None]))); L += [] if st else [TM.butt('birch')]
        L.append(snowline([spline(ax, u) for u in np.linspace(.12, .96, 12)], np.interp(np.linspace(.12, .96, 12), np.linspace(0, 1, len(rr)), rr), seed, .10 if arch else .05, .0))
        M = np.random.RandomState(seed + st); us = np.linspace(0, 1, len(rr))
        for i in range(pick(46, 9)):       # the dark marks across the bark
            t = M.uniform(.06, .72) ** 1.1; c = spline(ax, t); d0 = spline(ax, t + .02) - spline(ax, max(0, t - .02)); d0 /= np.linalg.norm(d0); S = np.cross(d0, V(.3, 1, .1)); S /= np.linalg.norm(S); U_ = np.cross(d0, S); q_ = np.interp(t, us, rr) * 1.035 + .004; a0 = M.uniform(0, 6.28); w = M.uniform(.4, 1.3); hh = M.uniform(.05, .10) if i % 6 == 0 or f else M.uniform(.010, .024); T = np.linspace(-.5, .5, pick(6, 3)); B_ = np.sin(np.linspace(.12, .88, len(T)) * np.pi); P = np.array([[c + (S * math.cos(a0 + x * w) + U_ * math.sin(a0 + x * w)) * q_ + d0 * hh * b_ * g for g in (-.8, 1)] for x, b_ in zip(T, B_)]); m_ = net(P, hx('#2e2824') if i % 3 else hx('#5a4a3e')); m_.normals(); o_ = (m_.p - c); o_ = o_ - np.outer(o_ @ d0, d0)
            if (m_.n * o_).sum() < 0: m_.f = m_.f[:, ::-1]; m_.normals()
            L.append(m_)
        n = 26 if arch else 19
        for i in range(n):
            t = lerp(.34 if arch else .28, .985, (i + .5) / n); c = spline(ax, t); d0 = spline(ax, min(1, t + .03)) - spline(ax, t - .03); d0 /= np.linalg.norm(d0); a = i * 2.4 + R.uniform(-.3, .3); u = 1 - (t - .3) / .7
            if arch: l = R.uniform(.9, 1.9) * (1 - .45 * abs(t - .55)); d = V(math.cos(a) * .55, math.sin(a) * .75, 0) + d0 * .5; d /= np.linalg.norm(d); e = c + d * l * .55 - V(0, 0, .25 * l); g = max(.10, c[2] - 2.5 * l); Q = [c, c + d * l * .35 + V(0, 0, .05), e, V(e[0] + d[0] * .12, e[1] + d[1] * .12, max(g, e[2] - l * 1.1))]
            else: l = W * (.42 + .75 * math.sin(min(1, u * 1.15) * 1.9)) * .64; d = V(math.cos(a), math.sin(a), .80); d /= np.linalg.norm(d); e = c + d * l; Q = [c, c + d * l * .55 + V(0, 0, .10 * l), e, e + V(d[0] * .26, d[1] * .26, -.52) * l]          # the ends bow down under what they bear
            rl = [.030 * u + .012, .018, .011, .003]; L.append(tube(Q, rl, pick(5, 3), pick(7, 3), col=TW, sway=.3)); L.append(snowline(Q, rl, seed + i * 7, .045 + .03 * u, .3)); K = np.random.RandomState(seed * 100 + i + 50 * st); tips = []
            for v in np.linspace(.35, .98, pick(6, 3)):
                q = spline(np.array(Q), v); dd = spline(np.array(Q), min(1, v + .05)) - spline(np.array(Q), v - .05); dd /= np.linalg.norm(dd); s0 = np.cross(dd, V(0, 0, 1)); s0 /= np.linalg.norm(s0) + 1e-9
                for sg in (-1, 1):
                    ln = l * .34 * K.uniform(.7, 1.2) + .12; b = dd * .6 + s0 * sg * .8 + V(0, 0, .15); q1 = q + b * ln * .55; q2 = q + b * ln - V(0, 0, .22 * ln); 
                    if not f: L.append(tube([q, q1, q2], [.0085, .006, .002], 3, 3, col=TW, sway=.5)); L.append(snowline([q, q1, q2], [.0085, .006, .002], int(K.randint(999)), .026, .5, .12))
                    tips += [(q1, b, ln), (q2, b, ln)]
            P = []; C = []; m = pick(9, 3)                 # the finest: long thin blades, dark with rime on their upper side
            for q, b, ln in tips:
                for j in range(m): g = b * K.uniform(.2, .9) + rnd3(K) * .55 + V(0, 0, -.35); k = K.uniform(.22, .46) * (1.5 if f else 1); w = np.cross(g, rnd3(K)); w = w / (np.linalg.norm(w) + 1e-9) * (.012 if f else .0055); P += [q - w, q + w, q + g * k]; C += [TW * 1.1, TW * 1.1, hx('#c9d4ea')]
            s = Skin(np.array(P), np.arange(len(P)).reshape(-1, 3)); s.c = np.array(C); s.w = np.full(len(P), .6); s.n = np.repeat((np.array(P)[::3] - c) * V(1, 1, .4) + V(0, 0, .8), 3, 0); s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); L.append(s)
    return join(L)


def rnd3(R): v = R.normal(size=3); return v / np.linalg.norm(v)


def birch_far(s, seed, n=150):
    """few and wide blades in rime grey where the crown is, and the bole"""
    R = np.random.RandomState(seed); w = s.w > .25; P = s.p[w]; b = s.p[~w]; hi = b[:, 2].max(); L = []; Q = [b[np.abs(b[:, 2] - z) < .5].mean(0) * V(1, 1, 0) + V(0, 0, z) for z in np.linspace(.3, hi * .92, 6)]; L.append(tube([Q[0] - V(0, 0, .7)] + Q, [.17, .16, .13, .10, .07, .05, .02], 4, 6, col=lambda t, a, p: white(p, np.broadcast_to(hx('#5b4c42'), p.shape), seed, hi)))
    p = P[R.permutation(len(P))[:n]]; g = np.stack([rnd3(R) for _ in p]) * V(1, 1, .8) + V(0, 0, .3); x = np.cross(g, np.stack([rnd3(R) for _ in p])); x /= np.linalg.norm(x, axis=1, keepdims=True); k = R.uniform(.5, 1.0, (n, 1)); q = np.stack([p - x * .16 - g * k * .4, p + x * .16 - g * k * .2, p + g * k * .7], 1).reshape(-1, 3); t = Skin(q, np.arange(n * 3).reshape(-1, 3)); t.c = np.repeat(lerp(hx('#8c93ab'), hx('#c3cde2'), R.rand(n)[:, None]), 3, 0); t.w = np.full(n * 3, .5); t.n = np.repeat(np.c_[p[:, :2] - p[:, :2].mean(0), np.full(n, 1.2)], 3, 0); t.n /= np.linalg.norm(t.n, axis=1, keepdims=True); L.append(t); return join(L)


def birch_(name, **q):
    if not want(name): return
    CK._far[0] = 0; a = frosted(**q); CK._far[0] = 1; b = frosted(**q); CK._far[0] = 0; whole(name, a, b, birch_far(a, q['seed']))


birch_('birch_snow1', seed=751, H=10.8, W=2.3)
birch_('birch_snow2', seed=752, H=11.6, W=2.2, two=True)
birch_('birch_snow3', seed=753, H=8.6, W=2.3, arch=True)
exec(open(os.path.join(HERE, 'cold_ground.py'), encoding='utf8').read())
O.save()
