"""blender -b --factory-startup -P tools/sculpt/shipyard.py -- <work>/shipyard [names] : what a yard is made of (Glen, 2026-12-29).

piece.slip2 the slip itself with its rollers and the lean-to at its landward end (tools, timber, tar), piece.yardP the yard on a pier's end (shear-legs, a tool chest, a net to climb by),
yardBlock and yardShore and yardLog under and beside a ship while she grows, yardPile what she stands on in the water by a pier, tarPot and rivets for the bag.
(across, up, along) as the game has them; W() turns it into Blender's own way."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
WOOD, PALE, DARKW, BARKED = ['#a5855c', '#98784f', '#ad8e65'], ['#b3946a', '#a88760', '#bd9d73'], ['#7d6145', '#6f553c', '#866a4c'], ['#6d5a47', '#5f4e3e', '#776350']
IRONC, ROPE, HEMP = '#46464a', '#a58f68', '#b29a6e'
def G(x, y, z): return V(x, -z, y)                       # the game's own way (across, up, along) to Blender's
def beam_(a, b, w, t, up, c, R):
    a, b, u = G(*a), G(*b), G(*up); d = unit(b - a); s = unit(np.cross(d, u)); u = np.cross(s, d); e = min(.012, t * .3, w * .15); base = col(c, R) * (R.uniform(.88, 1.10) if R is not None else 1)
    ring_ = [(-w / 2 + e, t / 2), (w / 2 - e, t / 2), (w / 2, t / 2 - e), (w / 2, -t / 2 + e), (w / 2 - e, -t / 2), (-w / 2 + e, -t / 2), (-w / 2, -t / 2 + e), (-w / 2, t / 2 - e)]
    P = np.concatenate([[q + s * x + u * y for x, y in ring_] for q in (a, b)]); F = [(i, (i + 1) % 8, 8 + (i + 1) % 8) for i in range(8)] + [(i, 8 + (i + 1) % 8, 8 + i) for i in range(8)] + [(0, i + 1, i) for i in range(1, 7)] + [(8, 8 + i, 9 + i) for i in range(1, 7)]
    # hard edges: every face its own corners
    P = np.array([P[i] for f in F for i in f]); n = np.repeat(unit(np.cross(P[1::3] - P[0::3], P[2::3] - P[0::3])), 3, 0); mid = (a + b) / 2; out = ((P - mid) * n).sum(1).reshape(-1, 3).mean(1) < 0
    f = np.arange(len(P)).reshape(-1, 3); f[out] = f[out][:, ::-1]; n[np.repeat(out, 3)] *= -1; q = Skin(P, f); q.n = n; q.c = np.tile(base, (len(P), 1)) * (.90 + .16 * np.clip(n @ u, -1, 1))[:, None]; return q
def log(a, b, r, c=BARKED, R=None, sides=10, seg=8):
    a, b = G(*a), G(*b); k = col(c, R) if not isinstance(c, str) else hx(c); return tube([a, lerp(a, b, .33) + V(0, 0, r * .10), lerp(a, b, .7), b], [r, r * 1.03, r * .97, r * .92], sides, seg, lambda t, A, p: k * (.86 + .3 * noise(np.cos(A) * 3, np.sin(A) * 3, t * 5))[:, None])
def ends(a, b, r, sides=10):
    a, b = G(*a), G(*b); L = []
    for p, d in ((a, unit(a - b)), (b, unit(b - a))):
        s = unit(np.cross(d, V(.2, .1, 1))); u = np.cross(d, s); g = np.arange(sides) / sides * TAU_; P = np.concatenate([[p + d * .004], p + d * .002 + (s[None] * np.cos(g)[:, None] + u[None] * np.sin(g)[:, None]) * r * .96]); f = np.array([(0, 1 + i, 1 + (i + 1) % sides) for i in range(sides)])
        if np.cross(P[f[0, 1]] - P[0], P[f[0, 2]] - P[0]) @ d < 0: f = f[:, ::-1]
        q = Skin(P, f); q.n = np.tile(d, (len(P), 1)); q.c = np.concatenate([[hx('#8d6d48')], np.tile(hx('#c3a273'), (sides, 1))]); L.append(q)
    return L
TAU_ = 2 * math.pi
def pole(a, b, r, c=BARKED, R=None, sides=9): return [log(a, b, r, c, R, sides, 6)] + ends(a, b, r * .95, sides)

def slip(near, part=''):
    """two long ways of squared timber from the grass to the water, sleepers under them, rollers across; at the landward end a lean-to over the tools"""
    R = np.random.RandomState(4); L = []
    for i, z in enumerate(np.linspace(-4.5, 4.5, 8)): L += pole((-1.75 + R.uniform(-.12, .1), .03, z), (1.75 + R.uniform(-.1, .12), .03, z + R.uniform(-.08, .08)), .11, BARKED, R)
    for s in (-1, 1):
        L.append(beam_((s * .62, .19, -4.75), (s * .62, .19, 4.75), .20, .16, (0, 1, 0), WOOD, R)); L.append(beam_((s * .62, .285, -4.6), (s * .62, .285, 4.6), .10, .03, (0, 1, 0), PALE, R))
    for z in (-3.4, -1.9, -.4, 1.1, 2.6, 4.0): L += pole((-1.35 + R.uniform(-.1, .1), .37, z), (1.35 + R.uniform(-.1, .1), .37, z + R.uniform(-.10, .10)), .085, PALE, R, 10 if near else 6)
    if part == 'ways': return L                # these follow the slope of the shore, the rest stands upright
    if part == 'shed': L = []
    # the lean-to stands beside the way, not over it: its open side to the ship
    x0, x1, z0, z1, hf, hb = 2.35, 4.15, -4.9, -1.7, 2.35, 1.75
    for x, h in ((x0, hf), (x1, hb)):
        for z in (z0, z1): L += pole((x, -.5, z), (x, h, z), .075, BARKED, R)
        L += pole((x, h + .03, z0 - .25), (x, h + .03, z1 + .25), .06, BARKED, R)
    n = 9 if near else 5
    for i in range(n): z = lerp(z0 - .28, z1 + .28, (i + .5) / n); w = (z1 - z0 + .56) / n; L.append(beam_((x0 - .42, hf + .20 + .02 * (i % 2), z), (x1 + .32, hb + .02 + .02 * (i % 2), z), w + .05, .028, (0, 1, 0), DARKW, R))
    for i in range(5): y = .20 + i * .30; L.append(beam_((x1 + .06, y, z0 - .02), (x1 + .06, y, z1 + .02), .31, .025, (1, 0, 0), WOOD, R))
    # the bench: a split log on four legs, and what lies on it
    L.append(beam_((x1 - .38, .82, z0 + .25), (x1 - .38, .82, z1 - .30), .46, .09, (0, 1, 0), PALE, R)); [L.extend(pole((x1 - .38 + dx, -.3, z), (x1 - .38 + dx * .7, .79, z), .045, BARKED, R, 7)) for dx in (-.17, .17) for z in (z0 + .45, z1 - .5)]
    if near:
        def adze(p, a): c, s_ = math.cos(a), math.sin(a); q = V(*p); L.append(log(tuple(q), tuple(q + V(.62 * s_, .02, .62 * c)), .017, '#8a6845', None, 7, 4)); L.append(beam_(tuple(q + V(-.02 * c, .03, .02 * s_)), tuple(q + V(.15 * c, -.0, -.15 * s_)), .075, .016, (0, 1, 0), [IRONC], None))
        adze((x1 - .45, .89, z0 + .75), .3); adze((x1 - .30, .89, z0 + 1.55), -.5)
        L.append(log((x1 - .52, .90, z1 - 1.0), (x1 - .30, .90, z1 - .66), .016, '#8a6845', None, 7, 3)); L.append(beam_((x1 - .56, .905, z1 - .95), (x1 - .44, .905, z1 - 1.06), .055, .055, (0, 1, 0), [IRONC], None))
        for i, z in enumerate((z0 + .5, z0 + .95, z0 + 1.4, z1 - .7)):      # axes and a saw on the back wall
            L.append(log((x1 + .01, .98 + .05 * (i % 2), z), (x1 + .01, 1.48, z + .03), .016, '#8a6845', None, 7, 3)); L.append(beam_((x1 - .01, 1.44, z - .03), (x1 - .01, 1.42, z + .17), .13, .018, (1, 0, 0), [IRONC], None))
        for k in range(40): p = V(R.uniform(1.7, 3.9), .02, R.uniform(z0, z1 + .4)); a = R.uniform(0, 6.3); L.append(beam_(tuple(p), tuple(p + V(.09 * math.cos(a), R.uniform(.0, .03), .09 * math.sin(a))), .035, .006, (0, 1, 0), PALE, R))
    # timber laid up to dry, on two bearers
    for z in (z1 + .55, z1 + 2.6): L += pole((x0 + .1, .05, z), (x1 + .1, .05, z), .07, BARKED, R)
    for j in range(3):
        for i in range(4 - (j == 2)): L.append(beam_((x0 + .28 + i * .42 + .1 * (j == 2), .17 + j * .12, z1 + .30), (x0 + .28 + i * .42 + R.uniform(-.03, .03) + .1 * (j == 2), .17 + j * .12, z1 + 3.0 + R.uniform(-.3, .3)), .34, .07, (0, 1, 0), PALE if (i + j) % 3 else WOOD, R))
    L += [q for q in tar_pot(V(x0 + .25, .0, z0 + .35), 1.5, near)]
    return L
def lathe(c, prof, col_, sides=14, k=1.0):
    A = np.arange(sides) / sides * TAU_; c = np.array(c, float); P = np.array([[G(*(c + V(r * math.cos(a), y, r * math.sin(a)) * k)) for a in A] for r, y in prof]); m = len(prof); f = [(i * sides + j, i * sides + (j + 1) % sides, (i + 1) * sides + (j + 1) % sides) for i in range(m - 1) for j in range(sides)] + [(i * sides + j, (i + 1) * sides + (j + 1) % sides, (i + 1) * sides + j) for i in range(m - 1) for j in range(sides)]
    s = Skin(P.reshape(-1, 3), f); s.normals(); s.c = np.tile(hx(col_), (len(s.p), 1)); q = P[1].mean(0)
    # the first ring is the outer foot: its normals look out
    if ((s.p[sides:2 * sides] - q) * s.n[sides:2 * sides]).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    return s
def tar_pot(c, k, near):
    """a riveted pot of tar, its brush standing in it"""
    c = np.array(c, float); n = 16 if near else 9; L = [lathe(c, [(.02, .0), (.085, .008), (.118, .05), (.125, .11), (.118, .165), (.124, .185), (.112, .186), (.104, .16)], '#4b4642', n, k), lathe(c, [(.106, .150), (.05, .153), (.002, .155)], '#1f1a18', n, k)]
    L.append(tube([G(*(c + V(x, y, 0) * k)) for x, y in ((-.120, .175), (-.108, .27), (0, .325), (.108, .27), (.120, .175))], [.006 * k], 5, 12, hx(IRONC)))
    L.append(tube([G(*(c + V(*q) * k)) for q in ((.03, .12, .02), (.075, .30, .045), (.10, .42, .06))], [.011 * k, .010 * k, .012 * k], 7, 5, hx('#8a6845'))); return L
def rivets(near):
    """a leather bag lying open and the rivets out of it, with their square roves"""
    R = np.random.RandomState(8); L = [lathe((0, 0, -.03), [(.03, 0), (.10, .006), (.125, .05), (.10, .10), (.075, .115), (.085, .13), (.07, .128), (.06, .10)], '#7a5638', 12 if near else 8)]
    L.append(lathe((0, 0, -.03), [(.075, .098), (.03, .11), (.002, .112)], '#6b655f', 10))
    for i in range(26 if near else 9):
        a, r = R.uniform(-.2, math.pi + .2), R.uniform(.13, .22) if i % 3 else R.uniform(0, .06); p = V(r * math.cos(a), .008 if i % 3 else .115, -.03 + r * math.sin(a)); b = R.uniform(0, 6.3); d = V(math.cos(b), R.uniform(-.05, .15), math.sin(b)); c = ['#77706a', '#8a6a4a', '#5f5a56'][i % 3]
        L.append(tube([G(*p), G(*(p + d * .055))], [.0045], 5, 1, hx(c))); L.append(beam_(tuple(p - d * .003), tuple(p + d * .004), .020, .020, (0, 1, 0), [c], None))
    return L
def block(near):
    """what her keel rests on: two short logs crosswise and a wedge; its top is 0"""
    R = np.random.RandomState(3); L = pole((-.42, -.32, .13), (.42, -.33, .12), .10, BARKED, R) + pole((-.40, -.33, -.13), (.43, -.32, -.12), .10, BARKED, R) + pole((-.02, -.13, -.34), (.03, -.13, .33), .10, PALE, R); L.append(beam_((-.02, -.02, -.16), (.02, -.02, .16), .16, .045, (0, 1, 0), PALE, R)); return L
def shore(near): return [tube([V(0, 0, 0), V(0, -.5, .0), V(0, -1, 0)], [.9, 1.0, .95], 8 if near else 5, 4, lambda t, A, p: hx('#8b7458') * (.85 + .3 * noise(np.cos(A) * 2, np.sin(A) * 2, t * 9))[:, None])]
def roller(near): R = np.random.RandomState(6); return pole((-1.5, 0, 0), (1.5, 0, .02), .10, PALE, R, 10 if near else 6)
def pile(near):
    """a pair of posts driven into the bottom and the timber across them: she stands on it by the pier till she is launched; its top is 0, it goes 4.5 m down"""
    R = np.random.RandomState(9); L = []
    for s in (-1, 1): L += pole((s * 1.28, -4.5, 0), (s * 1.02, .16, 0), .095, BARKED, R); L += [ring(G(s * 1.05, -.13 + .035 * i, .0), .115, .014, HEMP, unit(V(-s * .05, 0, 1)), 5, 14) for i in range(3)] if near else []
    L.append(beam_((-1.45, -.10, .13), (1.45, -.10, .13), .17, .19, (0, 1, 0), DARKW, R)); L += pole((-1.0, -2.2, -.05), (1.05, -.4, -.05), .05, BARKED, R); return L
def yard_pier(near):
    """a pier's end that is a yard: boards on legs, shear-legs with their tackle, a chest of tools, posts to make fast to, a net down its side"""
    R = np.random.RandomState(7); L = []; n = 8 if near else 5
    for i in range(n): z = lerp(-1, 1, (i + .5) / n); L.append(beam_((-1.02 + R.uniform(-.02, .02), -.02, z), (1.02 + R.uniform(-.02, .02), -.02, z), 2 / n - .012, .05, (0, 1, 0), WOOD, R))
    for x in (-.8, .8): L.append(beam_((x, -.12, -1), (x, -.12, 1), .16, .15, (0, 1, 0), DARKW, R)); [L.extend(pole((x, -3.2, z), (x, .0 if z < 0 or x < 0 else .0, z), .09, BARKED, R)) for z in (-.8, .8)]
    for x in (-.86, .86): L += pole((x, -.2, .88), (x, .62, .88), .085, BARKED, R); L += [ring(G(x, .40 + .032 * i, .88), .095, .015, HEMP, Z_, 5, 14) for i in range(3)] if near else []
    # shear-legs leaning out over the water
    top = (0.0, 3.35, 1.55); L += pole((-.78, -.02, .30), (.05, 3.5, 1.60), .062, BARKED, R); L += pole((.78, -.02, .30), (-.05, 3.5, 1.60), .062, BARKED, R); L += [ring(G(0, 3.28 + .035 * i, 1.53), .085, .015, HEMP, unit(V(0, .3, 1)), 5, 14) for i in range(4)] if near else []
    L.append(cord([G(*top), G(0, 2.2, .15), G(0, .55, -.80)], .015, HEMP, sides=5)); L.append(cord([G(*top), G(.02, 2.6, 1.57), G(.0, 1.62, 1.58)], .013, HEMP, sides=5)); L.append(ball(G(0, 3.10, 1.55), (.055, .04, .09), 3, hx('#7a5a3b'), 10, 7, 0, 0)); L.append(tube([G(0, 1.64, 1.58), G(.05, 1.52, 1.58), G(0, 1.45, 1.58), G(-.05, 1.50, 1.58)], [.013], 6, 8, hx(IRONC)))
    # the chest, a coil, the pot
    b = (-.62, -.02, -.52); L.append(beam_((b[0], .20, b[2] - .32), (b[0], .20, b[2] + .32), .34, .38, (0, 1, 0), WOOD, R)); L.append(beam_((b[0], .415, b[2] - .35), (b[0], .415, b[2] + .35), .39, .05, (0, 1, 0), DARKW, R)); L += tar_pot(V(.72, .005, -.70), 1.2, near)
    if near:
        L.append(log((b[0] - .05, .455, b[2] - .25), (b[0] + .10, .455, b[2] + .22), .016, '#8a6845', None, 7, 4)); L.append(beam_((b[0] - .11, .46, b[2] - .24), (b[0] + .02, .46, b[2] - .27), .06, .05, (0, 1, 0), [IRONC], None)); L += [ring(G(.62, .015 + .026 * k, -.10), .17 - .012 * (k % 2), .016, HEMP, Z_, 5, 18) for k in range(4)]
        # the net: ropes down the side, and across
        for i in range(6): x = 1.05; z = lerp(-.62, .42, i / 5); L.append(cord([G(1.0, .02, z), G(x + .03, -.10, z), G(x + .05, -.95, z + .03 * (i % 2)), G(x + .06, -1.9, z)], .011, HEMP, sides=4))
        for j in range(6): y = -.22 - j * .30; L.append(cord([G(1.075, y, -.64), G(1.095, y - .05, -.1), G(1.075, y, .44)], .012, HEMP, sides=4))
    return L

for name, f in (('yardSlip', slip), ('yardWays', lambda k: slip(k, 'ways')), ('yardShed', lambda k: slip(k, 'shed')), ('yardHead', yard_pier), ('yardBlock', block), ('yardShore', shore), ('yardLog', roller), ('yardPile', pile), ('tarPot', lambda k: tar_pot(V(0, 0, 0), 1.0, k)), ('rivets', rivets)):
    if want(name):
        q = [join(f(k)) for k in (True, False)]
        for s in q: s.w[:] = 0; ao(s, .06, .5, 0.0 if name in ('yardSlip', 'yardWays', 'yardShed', 'tarPot', 'rivets') else None)
        O.add(name, *q)
O.save()
