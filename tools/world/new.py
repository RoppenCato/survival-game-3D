"""A whole new water out of one number (Robin, 2026-12-31: the villages, cities and castles made "So that they can be generated well with new worlds also"): its islands, their hills, lakes, woods and beaches, and on them several villages,
a town within its palisade and a castle on an island of its own, or a great town with its castle over it, and wild land between. Nothing in it is placed by hand; the same number gives the same world.
    python tools/world/new.py 7 [name of its folder: new] [C:/folder/seen from above]        ; sh tools/run.sh water=new go=1 ...          (--land: the land alone, half a minute)
It says at its end whether the world is whole, and what it lacks if not (then it begins anew with other dice, at most four times). What a settlement is like is not decided here: grow.py (villages), grow_town.py, grow_castle.py.
This file shapes the land so that each has its ground. How: docs/state/waters.md, "A new world"."""
import os, subprocess, sys, time
from water import *
import grow, grow_town, grow_castle

ABOUT = {'middle': 82., 'great': 112., 'castle': 44., 'large': 70., 'village': 54., 'hamlet': 42., 'farm': 30.}          # metres from its middle that a place is about
SHORE = {'middle': (100., 175.), 'great': (122., 190.), 'castle': (58., 130.), 'large': (44., 80.), 'village': (36., 70.), 'hamlet': (32., 60.), 'farm': (30., 90.)}          # how far from the sea its middle lies: at the least, and rather not more
SLOPE = {'middle': .10, 'great': .12, 'castle': .10}          # how steep its ground may be on the whole, else .11
GAP = 105.                                                    # of open water between two islands, at the least
AHEAD = 6.                                                    # metres between the points an island is planned on


class World:
    def __init__(s, seed, turn):
        s.seed, s.R = seed, np.random.default_rng([seed * 7919 + 13, turn])
        s.lacks = []

    def two(s, a, b): return float(s.R.uniform(a, b))

    # ---------------------------------------------------------------- what the world is to have, and how large its islands are for it

    def plan(s):
        """Each island: (role, what stands on it, how far to its shore on the whole). A great town has its castle over it; a town within a palisade leaves the castle to an island of its own."""
        two, great = s.two, s.R.random() < .5
        P = [('big', ['great' if great else 'middle', 'village', 'farm'], two(245, 285)),
             ('village', ['large', 'farm'], two(135, 170)),
             ('village', ['village'] if great else ['castle', 'village'], two(120, 150)),
             ('farm', ['hamlet'], two(88, 112))]
        P += [('wild', [], two(*q)) for q in ((64, 92), (56, 78), (34, 52))[:int(s.R.integers(1, 4))]]
        return P

    def outline(s, r, long=1., turn=0., bays=1.):
        """An island's shore about 0, 0, r metres off on the whole: longer than broad, with bays and tongues of land, never a disc."""
        two, R = s.two, s.R
        t = np.linspace(0, 2 * np.pi, 120, endpoint=False)
        k = 1 + sum(a * bays * two(.5, 1.) * np.cos(n * t + two(0, 6.28)) for n, a in ((1, .10), (2, .16), (3, .13), (4, .08), (5, .07), (7, .035)))
        b0 = two(0, 6.28)
        for b in range(int(R.integers(2, 4))):                         # bays cut deep into it, and beside each a tongue of land that shelters it
            a, wide = b0 + b * 6.28 / 3 + two(-.5, .5), two(.20, .34)
            off = lambda q: (t - q + np.pi) % (2 * np.pi) - np.pi
            side = 1 if R.random() < .5 else -1
            k -= two(.26, .46) * np.exp(-(off(a) / wide) ** 2)
            k += two(.12, .30) * np.exp(-(off(a + side * wide * 1.9) / (wide * .7)) ** 2)
        k = np.clip(k, .38, 1.7)
        u, v = r * k * np.cos(t) * long ** .5, r * k * np.sin(t) / long ** .5
        c, n = np.cos(turn), np.sin(turn)
        return np.stack([u * c - v * n, u * n + v * c], 1)

    def seats(s, P, wants):
        """Where on that land each of them has its ground, the one that needs most first: so far from the shore as it asks (SHORE), away from the others. [(what, x, z)], or None if there is no room for them all."""
        a, b = P.min(0) - 12, P.max(0) + 12
        x, z = np.meshgrid(np.arange(a[0], b[0], AHEAD), np.arange(a[1], b[1], AHEAD))
        D = far_from(~within(x, z, P), 220 / AHEAD) * AHEAD - 8        # (its shore wanders by some metres yet)
        out = []
        for k in sorted(wants, key=lambda k: -ABOUT[k]):
            low, high = SHORE[k]
            v = -np.maximum(0, D - high) / 30 + 1.1 * noise(x, z, 90, int(s.R.integers(1, 9999)))
            ok = D > low
            for q, u, w in out:
                d = np.hypot(x - u, z - w)
                ok &= d > ABOUT[q] + ABOUT[k] + 26
                v -= .004 * d                                          # a village near the town rather than at the other end
            if not ok.any(): return None
            j = np.unravel_index(np.argmax(np.where(ok, v, -1e9)), v.shape)
            out.append((k, float(x[j]), float(z[j])))
        return out

    def isle(s, n, wants, r):
        """An island large enough for what is to stand on it: if there is no room, the land is grown until there is."""
        long, turn = s.two(1.05, 1.5 if n == 0 else 1.7), s.two(0, 3.14)
        P = s.outline(r, long, turn, .8 if n == 0 else 1.)
        for _ in range(30):
            Q = s.seats(P, wants)
            if Q is not None: return P, Q
            P = P * 1.035
        raise SystemExit(f'no room for {wants}')

    def spread(s, L):
        """Where the islands lie: the largest in the middle, the others round it, no two the same way off, GAP metres of open water between their shores, and none on the square of another's own ground (Isle.x0 ...)."""
        def square(P):
            a, b = P.min(0) - MARGIN - 15, P.max(0) + MARGIN + 15
            return a, a + np.ceil((b - a) / 96) * 96
        def on(P, p, Q, q):
            a, b = square(Q)
            return bool(((P + p > a + q - 14) & (P + p < b + q + 14)).all(1).any())
        at = [np.zeros(2)]
        turn = s.two(0, 6.28)
        for n, P in enumerate(L[1:]):
            gap = GAP * s.two(1., 1.4)
            for far in np.arange(150, 4000, 15):
                a = [turn + (n + s.two(-.25, .25)) * 6.2832 / (len(L) - 1) + k * .2 for k in (0, 1, -1)]
                ok = [p for p in (np.array([np.cos(b), np.sin(b)]) * far for b in a) if all(np.hypot(*((P + p)[:, None] - (Q + q)[None]).reshape(-1, 2).T).min() > gap and not on(P, p, Q, q) and not on(Q, q, P, p) for q, Q in zip(at, L))]
                if ok:
                    at.append(ok[0])
                    break
        return at

    # ---------------------------------------------------------------- the land

    def relief(s, i, n, Q):
        """What makes an island one of its own: a high back of rock at one side, a hill or two, a bluff over the sea, a lake. It keeps off the ground of those who are to live there (Q), or runs out at its edge."""
        two, R = s.two, s.R
        (x, z), r = i.at, i.r0
        far = lambda px, pz: min([float(np.hypot(px - q[1], pz - q[2]) - ABOUT[q[0]]) for q in Q] or [999.])
        was = i.H.copy()
        if n == 0 or R.random() < .6:                                  # a back of land across one side of it: that which lies farthest from the houses
            a = max((two(0, 6.28) for _ in range(5)), key=lambda a: far(x + np.cos(a) * r * .45, z + np.sin(a) * r * .45))
            u, v = np.cos(a), np.sin(a)
            P = [(x + u * r * .45 - v * r * t, z + v * r * .45 + u * r * t, h) for t, h in zip(np.linspace(-.62, .62, 6), np.array([.25, .7, 1., .85, .6, .2]) * (two(26, 46) if n == 0 else two(10, 24)))]
            i.ridge(P, r * two(.24, .34), rock=two(.45, .9), ledge=two(4, 7))
        for _ in range(int(R.integers(1, 4))):
            b, d = two(0, 6.28), two(.2, .7) * r
            i.hill(x + np.cos(b) * d, z + np.sin(b) * d, two(5, 13), r * two(.24, .4))
        if Q:                                                          # all this gently, where somebody is to live
            m = np.min([ss(ABOUT[k] * .8, ABOUT[k] + 60, np.hypot(i.x - u, i.z - v)) for k, u, v in Q], 0)
            i.H = was + (i.H - was) * (.22 + .78 * m)
        if R.random() < .8:                                            # a wall of rock over the sea, where no jetty is to be
            b = two(0, 6.28)
            q = max(((x + np.cos(b + k) * r, z + np.sin(b + k) * r) for k in np.linspace(0, 6, 9)), key=lambda p: min(far(*p), 160.) - abs(p[1] - z - r * .2) * .3)
            if far(*q) > r * .3: i.bluff((*q, r * two(.22, .4)), two(8, 17))
        for k, u, v in Q:
            if k == 'castle' and R.random() < .65: i.hill(u, v, two(5, 9.5), 92, top=36, rough=.1)          # a castle rather on a height; on flat ground it raises a bank of its own
            if k == 'great':                                           # the land rises behind a town, and there its castle comes to stand (grow_town.ground finds it)
                a = np.arctan2(v - z, u - x) + np.pi if np.hypot(u - x, v - z) > 20 else two(0, 6.28)
                i.hill(u + np.cos(a) * 78, v + np.sin(a) * 78, two(7, 12), 96, top=34, rough=.1)
        for k, u, v in Q: s.ease(i, u, v, ABOUT[k], SLOPE.get(k, .11))
        if n < 4 and R.random() < .85:
            q = s.open_(i, Q, 40, 56)
            if q: Q.append(('lake', *q)) or i.lake(*q, two(20, 34))

    def ease(s, i, x, z, r, steep):
        """The ground of those who are to live there: the slope it has, no steeper than `steep`, half of its humps gone; it runs out into the land round it, and leaves the shore as it was."""
        d = np.hypot(i.x - x, i.z - z)
        m = (d < r) & (i.C > 2)
        A = np.stack([np.ones(m.sum()), i.x[m] - x, i.z[m] - z], 1)
        c, *_ = np.linalg.lstsq(A, i.H[m], rcond=None)
        g = c[1:] * min(1., steep / max(1e-6, np.hypot(*c[1:])))
        H = c[0] + g[0] * (i.x - x) + g[1] * (i.z - z)
        H = np.maximum(H + .5 * (blur(i.H, 6 / i.step) - H), 1.6)
        i.H = i.H + (H - i.H) * ss(r + 34, r * .8, d) * ss(5, 30, i.C)

    def open_(s, i, Q, r, shore):
        """Open ground r metres about that nobody has, so far from the shore: (x, z), or None. A lake comes there, or a wood."""
        n = max(2, int(6 / i.step))
        x, z = i.x[::n, ::n], i.z[::n, ::n]
        ok = i.far[::n, ::n] > shore
        for k, u, v in Q: ok &= np.hypot(x - u, z - v) > ABOUT.get(k, 34.) + r
        if not ok.any(): return None
        j = np.unravel_index(np.argmax(np.where(ok, noise(x, z, 80, int(s.R.integers(1, 9999))), -9)), x.shape)
        return float(x[j]), float(z[j])

    # ---------------------------------------------------------------- all of it

    def make(s, id, show=None, plain=False):
        two, R = s.two, s.R
        w = s.w = Water(id, seed=s.seed, name='', way=[0, -1], next={'south': 'home'}, warm=two(.1, .6), haze=two(.2, .6), wind=two(.7, 1.2), sea_ice=True)
        w.firm = True
        plan = s.plan()
        L = [s.isle(n, wants, r) for n, (_, wants, r) in enumerate(plan)]
        isles = []
        for n, ((role, _, r), (P, Q), at) in enumerate(zip(plan, L, s.spread([P for P, _ in L]))):
            r = float(np.hypot(*P.T).mean())
            i = w.island(f'Isle {n + 1}', role, [tuple(map(float, q)) for q in P + at], step=.5 if r < 60 else 1., beach=two(.9, 1.7), ragged=two(8, 13) if r > 100 else 6.)
            i.r0, i.at, i.seats = r, (float(at[0]), float(at[1])), [(k, x + float(at[0]), z + float(at[1])) for k, x, z in Q]
            i.far = np.repeat(np.repeat(far_from(i.C[::3, ::3] < 0, 200 / 3 / i.step) * 3 * i.step, 3, 0), 3, 1)[:i.C.shape[0], :i.C.shape[1]]          # (Isle.C counts no further than 45 m)
            i.swell(two(1., 1.8), two(60, 110))
            s.relief(i, n, i.seats)
            isles.append(i)
        n, T = 0, []
        for i in isles:
            for k, x, z in i.seats:
                if k == 'lake': continue
                n += 1
                print(f'{i.name}: {k} at {x:.0f}, {z:.0f}, {i.y(x, z):.0f} m up')
                if plain: continue
                if k in ('middle', 'great'):
                    p = grow_town.town(i, x, z, s.seed * 100 + n, k)
                    s.lacks += [f'{p.name}: {q}' for q in p.told]
                elif k == 'castle':
                    if not grow_castle.castle(i, x, z, s.seed * 100 + n, str(R.choice(('small', 'middle', 'middle')))).get('keep'): s.lacks.append('the castle has no keep')
                else:
                    p = grow.village(i, x, z, s.seed * 100 + n, k)
                    if p.farms < grow.SIZES[k]['farms'][0]: s.lacks.append(f'{p.name}: {p.farms} farms of {grow.SIZES[k]["farms"][0]}')
                    T.append(p)
        for n, i in enumerate(isles):                                  # what grows
            i.wild(str(R.choice(['mixed', 'leaf', 'birch', 'mixed'] if n < 4 else ['heath', 'birch', 'needle'])), two(.4, .7))
            Q = list(i.seats)
            for _ in range(int(R.integers(2, 5)) if n < 4 else 0):
                q = s.open_(i, Q, 30, 26)
                if q:
                    i.wood((*q, two(34, 64)), str(R.choice(['mixed', 'leaf', 'needle', 'birch'])), two(.9, 1.2))
                    Q.append(('wood', *q))
            for k, x, z in i.seats:
                if k not in ('middle', 'great', 'castle'): i.clear((x, z, ABOUT.get(k, 34.) * .9))          # (a town and a castle say themselves what they keep bare)
        w.wake(*isles[0].at, 180)
        s.T = T
        if s.lacks and not plain: return s
        w.save(show=show)
        for p in T:
            n, out = grow.reached(p)
            if out: s.lacks.append(f'{p.name}: {len(out)} doors of {n} cannot be walked to')
        return s


def main(seed, id='new', show=None, plain=False, tries=4):
    for turn in range(tries):
        t = time.time()
        s = World(seed, turn).make(id, show, plain)
        what = [k for i in s.w.isles for k, *_ in i.seats if k != 'lake']
        print(f'WORLD {seed}' + (f', dice {turn + 1}' if turn else '') + f': {"the land alone" if plain else "whole" if not s.lacks else "NOT WHOLE: " + "; ".join(s.lacks)}. {len(s.w.isles)} islands, {what.count("great") + what.count("middle")} town'
              f'{" with its castle" if "great" in what else ""}, {what.count("castle")} castle of its own, {sum(k in ("large", "village", "hamlet") for k in what)} villages, {what.count("farm")} farms; {time.time() - t:.0f} s')
        if not s.lacks: break
    if not plain: subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'wayside.py'), id])      # who is met in the wild
    return not s.lacks


if __name__ == '__main__':
    a = [q for q in sys.argv[1:] if not q.startswith('--')]
    sys.exit(0 if main(int(a[0]) if a else 1, a[1] if len(a) > 1 else 'new', a[2] if len(a) > 2 else None, '--land' in sys.argv) else 1)
