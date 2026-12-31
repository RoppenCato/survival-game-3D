"""The wild of a made water, sown once and kept: assets/world/<water>_wild.json.gz.
Every tree is drawn against the whole island (Spread.place), so one house more or a step in the ground moved the entire wood, and with it what a save knows as felled and the cover of the raided places.
With this file a water's wild stands where it stood, however its towns are built anew; only what would stand in a house, a street, a yard or a clearing is left out, and the hedges and rows of houses begin at the number they began at. Without it (a new water, a trial) it is sown as ever.
    python tools/world/wild.py south [out.json.gz]      sows it anew and keeps that: only when the land itself is another"""
import functools, gzip, json, os, runpy, sys
import numpy as np
from base import FROM

ANEW, DREW = False, {}
UNDER = ('tree', 'edge', 'needle', 'leaf', 'big')      # what keeps off where trees are not to stand


class Tape:
    """Gives again what was drawn when a thing was sown."""
    def __init__(s, q): s.q = iter(q)
    def uniform(s, *_): return next(s.q) / 1e4
    def integers(s, n): return next(s.q) % n


class Heard:
    """Draws, and remembers."""
    def __init__(s, rng): s.rng, s.q = rng, []
    def uniform(s, a, b):
        v = round(float(s.rng.uniform(a, b)) * 1e4)
        s.q.append(v)
        return v / 1e4
    def integers(s, n):
        s.q.append(int(s.rng.integers(n)))
        return s.q[-1]


def path(water): return os.path.join(FROM, water + '_wild.json.gz')


@functools.lru_cache
def read(water): return None if ANEW or not os.path.exists(path(water)) else json.loads(gzip.open(path(water)).read())


def kept(isle):
    """What stood on this island, or None if nothing is kept of this water."""
    K = read(isle.w.id)
    return None if K is None else K.get(str(isle.i), {})


def again(water, rngs, what, at):
    """Puts a script's own rows of numbers where they stood when this hedge, orchard or row of houses was laid the first time, so that a broader house does not shift every hedge after it."""
    key = f'{what} {at[0]:.1f} {at[1]:.1f}'
    if ANEW: DREW[key] = [{**r.bit_generator.state, 'state': {k: str(v) for k, v in r.bit_generator.state['state'].items()}} for r in rngs]
    else:
        for r, q in zip(rngs, ((read(water) or {}).get('drew') or {}).get(key, ())): r.bit_generator.state = {**q, 'state': {k: int(v) for k, v in q['state'].items()}}


def sow(isle, K, shut, trees):
    w, was, out = isle.w, isle.w.rng, 0
    for key, rows in K.items():
        n, where = key.split(' ')
        src = w.stock.kinds.get(n)
        can = [i for i, o in enumerate(src or []) if 'grow' in o]
        for x, z, get, ground, *draws in rows:
            x, z = x / 1000, z / 1000
            j, i = int(round((z - isle.z0) / isle.step)), int(round((x - isle.x0) / isle.step))
            y = float(isle.y(x, z))
            new = abs(y - ground / 100) > .35 and (isle.up[j, i] < .82 or y < .3)      # where a slope or a shore is made that was not there (Lloyd)
            if shut[j, i] or where in UNDER and trees[j, i] <= 0 or new and where != 'wall':
                out += 1
                continue
            if src and can and bool(get) != ((draws[-1] % len(src)) in can):      # home's own things change, and with them which of a kind can be gathered; a save goes by what could be gathered here
                L = can if get else [i for i in range(len(src)) if i not in can]
                if L: draws[-1] = L[draws[-1] % len(L)]
            w.rng = Tape(draws)
            isle._sow(n, x, z, where)
    w.rng = was
    print(f'wild: island {isle.i}, {sum(map(len, K.values())) - out} stand where they stood, {out} gave way')


if __name__ == '__main__':
    import water, wild as own            # (the scripts know this file by its name, not as the one that runs)
    own.ANEW = True
    name, to = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else path(sys.argv[1])
    K, sow_ = {}, water.Isle._sow
    def heard(s, n, x, z, where):
        x, z, was, k, g = round(float(x), 3), round(float(z), 3), s.w.rng, len(s.put_), len(s.w.grow)
        s.w.rng = h = Heard(was)
        sow_(s, n, x, z, where)
        s.w.rng = was
        if len(s.put_) > k: K.setdefault(str(s.i), {}).setdefault(f'{n} {where}', []).append([round(x * 1000), round(z * 1000), int(len(s.w.grow) > g), round(float(s.y(x, z)) * 100), *h.q])
    water.Isle._sow = heard
    sys.argv = [name + '.py']
    f = os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    runpy.run_path(f + ('_lay.py' if os.path.exists(f + '_lay.py') else '.py'), run_name='__main__')
    K['drew'] = own.DREW
    with open(to, 'wb') as o: o.write(gzip.compress(json.dumps(K, separators=(',', ':')).encode(), 9, mtime=0))
    print(f'{to}: {sum(len(r) for k, q in K.items() if k != 'drew' for r in q.values())} things of the wild kept, {os.path.getsize(to) // 1024} kB')
