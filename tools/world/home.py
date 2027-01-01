"""Home water out of one number (Robin, 2027-01-01: "the idea of the 3d survival game is also for the world to be generated, so it feels fresh every playthrough"): the starter island, the big island with its mountain, its river and
its three villages, and the islands round them, each with its part to play in chapters 0 and 1. Nothing in it is placed by hand but the steading's own ground; the same number gives the same world.
    python tools/world/home.py 7 [C:/folder/seen from above] [--only=start,big,rest]        ; sh tools/run.sh world=7 go=1
What every world has, which number is which part, and what spots.json says: docs/generated-home.md. Its parts: home_start.py, home_big.py, home_rest.py."""
import os, subprocess, sys, time
from water import *
import grow, home_big, home_judge, home_names, new, spots

START = (-50., -14., 150.)          # the starter island lies where it always has (home_start.py)
AWAY = 150.                         # metres of open water from it to the big island: the first crossing
#      land: (its radius on the whole, how far from Old Aslak's landing its shore lies: at the least, rather, at the most). In the order they find their places
ROUND = {2: (105, 200, 300, 560), 4: (130, 260, 430, 680), 3: (145, 420, 590, 760), 10: (58, 420, 590, 800), 5: (50, 560, 800, 1050), 6: (34, 200, 420, 760), 7: (34, 200, 420, 760), 8: (25, 200, 520, 760), 9: (24, 260, 560, 800)}
PARTS = 'start', 'big', 'rest'
SPAN = 1840.                        # metres the islands may take, so that they and the sea round them lie within one sheet of the map, 2048


class Dice(new.World):
    """Chance of its own, and new.py's ways of making an island with it: two, outline, seats, isle, ease, open_."""
    def __init__(s, seed): s.R, s.lacks = np.random.default_rng(seed), []


class Home:
    """n, turn: the number and how many times it was thrown. where: {land: (x, z, r)}. names: {key: name} of those that spots.json names, called: {land: name} of them all. big: what the big island's plan says (home_big.plan), in the
    water's own measure. at, beasts, skerries: spots.json's. more: what else home.json is to hold. rivers: courses for rivers.py. lacks: what is wrong with it."""
    def __init__(s, number, turn=0):
        s.n, s.turn, s.lacks = number, turn, []
        s.at, s.beasts, s.skerries, s.more = {}, {}, [], {}
        s.where = s.plan()
        s.names, others = home_names.names(s.dice('names'), len(s.where) - 11)
        s.called = {**{i: s.names[k] for i, k in enumerate(('thorgunnastad', 'brynjasmark', 'saltvik', 'ulfarstad', 'almey', 'torsey', 'hvalsey', 'ravnsey', 'selsholm', 'svanesey', 'tangholm'))}, **{11 + i: q for i, q in enumerate(others)}}

    def dice(s, what):
        """Chance of its own for each part, so that a change in one of them changes no other."""
        return np.random.default_rng([s.n * 7919 + 13, s.turn, *what.encode()])

    def dicer(s, what):
        """The same with new.py's ways of making an island."""
        return Dice([s.n * 7919 + 13, s.turn, *what.encode()])

    def plan(s):
        """Where every island lies and how far it is to its shore on the whole: {land: (x, z, r)}. An island's shore is to keep within 1.25 r of its middle (but the big one's, which is drawn here: s.big['P']); then there are at least
        105 m of water between any two, and none lies on the square of ground another has for itself."""
        d = s.dicer('plan')
        q = home_big.plan(s.dicer('big'))
        # the big island to the east, its bay toward whoever comes
        x, z = -q['yard'][0], START[1] - q['yard'][1] + d.two(-110, 110)
        gap = lambda x: np.hypot(q['P'][:, 0] + x - START[0], q['P'][:, 1] + z - START[1]).min() - START[2]
        x = next(x for x in np.arange(0, 2000, 4.) if gap(x) > AWAY + d.two(0, 12) and (q['P'][:, 0] + x).min() > START[0])
        o = np.round(np.array([x, z]) * 2 + q['yard'] * 2) / 2 - q['yard']      # the yard's corner on a half of a metre
        s.big = {k: [p + o for p in v] if k == 'v' else v + o if k in ('P', 'yard', 'top', 'mouth', 'spring', 'sea', 'line', 'second') else v for k, v in q.items()}
        P = s.big['P']
        land = s.big['yard'] + home_big.BERTH * np.array([1, -1])
        want = dict(ROUND)
        for n in range(int(d.R.choice([0, 1, 2, 3], p=[.35, .35, .2, .1]))): want[11 + n] = (d.two(20, 32), 200, 520, 800)
        want = {i: (r * d.two(.9, 1.12), *q) for i, (r, *q) in want.items()}
        best, at = -1e9, None
        for _ in range(140):
            W = s._round(d, P, land, want)
            if W and W[0] > best: best, at = W
        if at is None: raise SystemExit('no room for the islands')
        s.told = best
        c = (P.min(0) + P.max(0)) / 2
        return {0: START, 1: (float(c[0]), float(c[1]), s.big['r']), **{i: at[i] for i in sorted(at)}}

    def _round(s, d, P, land, want):
        """One throw of the islands round the two: (how well they lie, {land: (x, z, r)}), or None."""
        box = lambda x, z, r: (x - 1.25 * r - MARGIN - 15, z - 1.25 * r - MARGIN - 15, x + 1.25 * r + MARGIN + 125, z + 1.25 * r + MARGIN + 125)          # the square of ground it has for itself, which grows by whole ninety-sixes
        A = [(*START, (START[0] - 186 - MARGIN - 15, START[1] - 166 - MARGIN - 15, START[0] + 186 + MARGIN + 125, START[1] + 166 + MARGIN + 125))]
        lo, hi = P.min(0), P.max(0)
        big = (*(lo - MARGIN - 15), *(lo - MARGIN - 1 + np.ceil((hi - lo + 2 * MARGIN + 30) / 96) * 96))
        a, b = np.minimum(lo, (START[0] - 190, START[1] - 190)), np.maximum(hi, (START[0] + 190, START[1] + 190))
        over = lambda x, z, r, q: (x + r > q[0]) & (x - r < q[2]) & (z + r > q[1]) & (z - r < q[3])
        out, like = {}, 0.
        for i, (r, least, rather, most) in want.items():
            R = 1.25 * r
            x, z = d.R.uniform(b[0] - SPAN, a[0] + SPAN, 260), d.R.uniform(b[1] - SPAN, a[1] + SPAN, 260)
            ok = (np.minimum(x - R, a[0]) > np.maximum(x + R, b[0]) - SPAN) & (np.minimum(z - R, a[1]) > np.maximum(z + R, b[1]) - SPAN) & ~over(x, z, R, big)
            by = np.full(len(x), 1e9)                                   # the water to the nearest of the others
            for u, v, q, m in A:
                g = np.hypot(x - u, z - v) - R - 1.25 * q
                by = np.minimum(by, g)
                ok &= (g > new.GAP) & ~over(x, z, R, m)
                mine = (x - R - MARGIN - 15, z - R - MARGIN - 15, x + R + MARGIN + 125, z + R + MARGIN + 125)
                ok &= ~((u + 1.25 * q > mine[0]) & (u - 1.25 * q < mine[2]) & (v + 1.25 * q > mine[1]) & (v - 1.25 * q < mine[3]))
            g = np.hypot(x[:, None] - P[None, ::6, 0], z[:, None] - P[None, ::6, 1]).min(1) - R
            ok &= (g > new.GAP + 8) & ~((hi[0] > x - R - MARGIN - 15) & (lo[0] < x + R + MARGIN + 125) & (hi[1] > z - R - MARGIN - 15) & (lo[1] < z + R + MARGIN + 125) & (g < 260))
            by = np.minimum(by, g)
            ok &= ~((z > -200) & (z < 170) & (x + R > START[0]) & (x < lo[0] + 60) & (np.abs(z - (START[1] + land[1]) / 2) < R + 60))          # nothing in the way of the first crossing
            f = np.hypot(x - land[0], z - land[1]) - R
            ok &= (f > least) & (f < most)
            if not ok.any(): s.why = i; return None
            v = -np.abs(f - rather) / 150 - np.maximum(0, by - 190) / 130 + d.R.uniform(0, 1.2, len(x))
            j = int(np.argmax(np.where(ok, v, -1e9)))
            like += min(0., v[j])
            A.append((x[j], z[j], r, box(x[j], z[j], r)))
            out[i] = (float(x[j]), float(z[j]), float(r))
            a, b = np.minimum(a, (x[j] - R, z[j] - R)), np.maximum(b, (x[j] + R, z[j] + R))
        # the sea between them: no great empty piece of it, and some islands on every side
        g = np.stack(np.meshgrid(np.linspace(a[0], b[0], 24), np.linspace(a[1], b[1], 24)), -1).reshape(-1, 2)
        e = np.minimum(np.min([np.hypot(g[:, 0] - u, g[:, 1] - v) - q for u, v, q, _ in A], 0), np.hypot(g[:, None, 0] - P[None, ::8, 0], g[:, None, 1] - P[None, ::8, 1]).min(1))
        e = np.where(within(g[:, 0], g[:, 1], P), 0, e)
        near = sorted(np.hypot(q[0] - land[0], q[1] - land[1]) - q[2] for i, q in out.items())
        like -= max(0., float(np.percentile(e, 95)) - 260) / 30 + float(e.mean()) / 60 + max(0., near[2] - 330) / 100
        return like, out

    def make(s, show=None, only=PARTS):
        s.w = Water(f'home{s.n}', seed=s.n, name='', region='home', sea_ice=True)
        s.w.firm, s.w.apart, s.w.more, s.rivers = True, True, s.more, []
        s.w.spare = 'flint', 'elm_', 'oldPine', 'mushrooms'           # no mix of the country's brings these: flint lies on the islands round and not on the two first, elms and old pines on their own; each part sows its own (Isle.sow)
        s.at['yard'] = [round(float(v), 2) for v in s.big['yard']]
        for part in PARTS:
            if part in only: __import__('home_' + part).lay(s)
            else: s._instead(part)
        home_names.christen(s)
        s.w.save(show=show)
        if s.rivers: __import__('rivers').there(s.w.id, s.rivers)     # their water is laid into the land when all of it stands
        # the sheet of the map, and how far one may look about on it
        B = np.array([(x - 1.25 * r, z - 1.25 * r, x + 1.25 * r, z + 1.25 * r) for i, (x, z, r) in s.where.items() if i != 1] + [(*s.big['P'].min(0), *s.big['P'].max(0))])
        lo, hi = B[:, :2].min(0), B[:, 2:].max(0)
        c, far = [round(float(v)) for v in (lo + hi) / 2], [round(float(v)) + 160 for v in (hi - lo) / 2]
        wide = max(2048., float(np.ceil((max(hi - lo) + 200) / 256) * 256))
        chart = [c[0] - wide / 2, c[1] - wide / 2, wide]
        about = json.load(open(os.path.join(TO, s.w.id, 'water.json'), encoding='utf-8'))
        about.update(heart=c, reach=far, chart=chart)
        with open(os.path.join(TO, s.w.id, 'water.json'), 'w', encoding='utf-8', newline='\n') as o: json.dump(about, o, indent=1, ensure_ascii=False, default=float)
        # the map of somebody who knows it all (chapter 2's start, the book's pictures) is an oval: so wide that no island's corner lies out on the bare parchment
        out = [(x + r * np.cos(a) - c[0], z + r * np.sin(a) - c[1]) for i, (x, z, r) in s.where.items() for a in np.arange(0, 2 * np.pi, .26)]
        f = max(1., max(float(np.hypot(x / far[0], z / far[1])) for x, z in out) / .85)
        what = {'heart': c, 'reach': far, 'chart': chart, 'seen': chart, 'eye': about['eye'], 'all': c + [round(q * f) for q in far]}
        spots.write(os.path.join(TO, s.w.id), {'names': s.names, 'at': s.at, 'beasts': s.beasts, 'skerries': s.skerries, 'is': what})
        return s

    def _instead(s, part):
        """Bare ground where a part was not asked for, so that every land and village after it has its right number."""
        if part == 'rest': return
        x, z, r = s.where[0]
        P = s.big['P'] if part == 'big' else s.dicer('bare').outline(r, 1.2, 0., .5) + (x, z)
        l = s.w.island(s.called[1 if part == 'big' else 0], 'big' if part == 'big' else 'starter', [tuple(map(float, q)) for q in P], step=1.)
        l.hill(float(P[:, 0].mean()), float(P[:, 1].mean()), 8, 60)
        if part == 'start': return s.w.wake(x, z, 270)
        for k, v in zip(('brynjasmark', 'dagnysnes', 'torstensdal'), s.big['v']): l.place(s.names[k], 'big', float(v[0]), float(v[1])).key = k


def main(number, show=None, only=PARTS, tries=4):
    for turn in range(tries):
        t = time.time()
        s = Home(number, turn).make(show, only)
        for p in s.w.places:
            if p.lots and p.role != 'ruin': s.lacks += [f'{p.name}: nobody comes to the door of {q[0]} at {q[1]:.0f}, {q[2]:.0f}' for q in grow.reached(p)[1]]
        s.lacks += home_judge.judge(s.w.id)
        print(f'HOME {number}' + (f', dice {turn + 1}' if turn else '') + (': whole' if not s.lacks else ': NOT WHOLE: ' + '; '.join(s.lacks)) + f'. {len(s.w.isles)} islands, {len(s.w.places)} villages, level ground in {home_judge.judge.told["sites"]} places; {time.time() - t:.0f} s')
        if not s.lacks: break
    if set(only) == set(PARTS):                                       # the high places and who is met in the wild ask for every island and village
        for f in ('heights.py', 'wayside.py'): subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), f), s.w.id])
    return not s.lacks


if __name__ == '__main__':
    a = [q for q in sys.argv[1:] if not q.startswith('--')]
    f = os.path.join(TO, 'stock.json')
    if a and os.path.exists(f) and int(a[0]) in json.load(open(f, encoding='utf-8')): sys.exit(f'HOME {a[0]}: this one is given to players (game/data/stock.json) and somebody may live in it; it is never made again. Take a number nobody has had.')
    o = next((tuple(q[7:].split(',')) for q in sys.argv if q.startswith('--only=')), PARTS)
    sys.exit(0 if main(int(a[0]) if a else 1, a[1] if len(a) > 1 else None, o) else 1)
