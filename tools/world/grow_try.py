"""grow.village tried on many numbers (Howard, for Angus, GD): one made water a number, on it a farm, a hamlet, a village and a large village, each on an island of its own, and one line on how it came out.
    python tools/world/grow_try.py 1 10 [C:/folder/seen from above] [size,size]        ; sh tools/run.sh water=new_try1 go=1 ...        (game/data/new*/ is not in git)
Every door has to be reached on foot from the middle: grow.reached() walks there as a man goes, 0.7 m broad, round walls, fences, trunks and all that stands in the way. Ends with 1 if one of them cannot be."""
import os, sys, time, contextlib, io
from water import *
import grow

A, B = (int(v) for v in sys.argv[1:3])
SHOW = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] != '-' else None
SIZES = sys.argv[4].split(',') if len(sys.argv) > 4 else ['farm', 'hamlet', 'village', 'large']
WIDE = {'farm': 70, 'hamlet': 98, 'village': 128, 'large': 165}


def isle(w, r, size, x, z, sd):
    """An island with bays, a back of land on one side and a hill or two."""
    two = lambda a, b: float(r.uniform(a, b))
    R, t = WIDE[size], np.linspace(0, 2 * np.pi, 100, endpoint=False)
    k = 1 + sum(a * np.cos(n * t + two(0, 6.28)) for n, a in ((1, .08), (2, .15), (3, .12), (4, .08), (5, .06)))
    for _ in range(2): k -= two(.15, .35) * np.exp(-(((t - two(0, 6.28) + np.pi) % (2 * np.pi) - np.pi) / two(.2, .34)) ** 2)
    i = w.island(size.capitalize(), 'village', [(x + R * v * np.cos(a), z + R * v * np.sin(a)) for v, a in zip(np.clip(k, .45, 1.6), t)], step=1. if R > 100 else .5, beach=two(.9, 1.5), ragged=8.)
    i.swell(two(.8, 1.7), two(60, 100))
    a = two(0, 6.28)
    u, v = np.cos(a), np.sin(a)
    i.ridge([(x + u * R * .55 - v * R * q, z + v * R * .55 + u * R * q, h) for q, h in zip(np.linspace(-.5, .5, 5), np.array([.3, .8, 1., .7, .3]) * two(5, 18))], R * .3, rock=.4)
    b = two(0, 6.28)
    i.hill(x + np.cos(b) * R * .4, z + np.sin(b) * R * .4, two(2, 7), R * two(.25, .4))
    return i


def ground(i, size):
    """Where on it a village would lie: level, 26 to 50 m from the water."""
    n = max(1, int(4 / i.step))
    gz, gx = np.gradient(blur(i.H, 4 / i.step), i.step)
    k = grow.SIZES[size]['out'] * .7
    f = lambda F: blur(F, k / i.step)[::n, ::n]
    s = -f(np.hypot(gx, gz)) * 9 - f((i.C < 6) * 1.) * 4 - np.abs(i.C[::n, ::n] - 38) / 30
    j = np.unravel_index(np.argmax(np.where(i.C[::n, ::n] > 22, s, -99)), s.shape)
    return float(i.x[::n, ::n][j]), float(i.z[::n, ::n][j])


if SHOW: os.makedirs(SHOW, exist_ok=True)
bad = 0
for seed in range(A, A + B):
    t, r, quiet = time.time(), np.random.default_rng(seed * 131 + 7), io.StringIO()
    with contextlib.redirect_stdout(quiet):
        w = Water(f'new_try{seed}', seed=seed, name='', way=[0, -1], warm=float(r.uniform(.15, .6)), next={'south': 'home'})
        at, P = 0., []
        for n, size in enumerate(SIZES):
            at += WIDE[size] * 1.5
            i = isle(w, r, size, at, float(r.uniform(-60, 60)), seed)
            at += WIDE[size] * 1.5 + 40
            P.append((size, grow.village(i, *ground(i, size), seed * 100 + n, size)))
            i.wild(str(r.choice(['mixed', 'leaf', 'birch', 'mixed'])), .6)
        w.wake(*P[-1][1].focus, 180)
        w.save(show=SHOW and f'{SHOW}/try{seed}')
    if SHOW: open(f'{SHOW}/try{seed}.log', 'w', encoding='utf-8').write(quiet.getvalue())
    out = []
    for size, p in P:
        n, shut = grow.reached(p)
        bad += len(shut)
        out.append(f"{size} {p.name} {p.farms} farms {len(p.lots)} houses, doors {n - len(shut)}/{n}" + (f' SHUT IN: {", ".join(f"{q[0]} {q[1]:.0f},{q[2]:.0f}" for q in shut)}' if shut else ''))
    print(f'{seed}: ' + ' | '.join(out) + f' | {time.time() - t:.0f} s', flush=True)
sys.exit(1 if bad else 0)
