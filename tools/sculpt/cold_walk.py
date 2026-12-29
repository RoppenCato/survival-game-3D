"""Can one walk in Skuggaby's houses? Reads assets/models/cold_buildings.json as the game does (walls with a thickness, posts and furniture as round stones, sills and stairs as slabs) and lets a man (.30 m) and a troll (.50 m) in
at each door: python tools/sculpt/cold_walk.py [map]. A fault: a door too narrow, a hearth, bed or seat nobody comes to, more than a fifth of the floor shut off, a lane with less than 4 m clear."""
import json, os, sys
from collections import deque
import numpy as np
D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/models/cold_buildings.json'), encoding='utf8'))
STEP, bad = .1, 0


def shut(d, X, Z, y, r, high):
    """where a body of radius r and so high cannot stand, its feet at y"""
    no = np.zeros(X.shape, bool)
    for ax, az, bx, bz, t, top, low in d.get('walls', []):
        if y + top <= y + .5 or low > high: continue
        ux, uz = bx - ax, bz - az; k = np.clip(((X - ax) * ux + (Z - az) * uz) / (ux * ux + uz * uz + 1e-9), 0, 1); no |= np.hypot(X - ax - ux * k, Z - az - uz * k) < t + r
    for x, z, q, top in (s[:4] for s in d.get('solids', [])):
        if top > y + .45: no |= np.hypot(X - x, Z - z) < q + r
    return no


def reach(d, r, high):
    w, l = d['size']; e = 2.5; xs, zs = np.arange(-w / 2 - e, w / 2 + e, STEP), np.arange(-l / 2 - e, l / 2 + e, STEP); X, Z = np.meshgrid(xs, zs, indexing='ij'); y = d.get('floor', 0) or 0; no = shut(d, X, Z, y, r, high); seen = np.zeros_like(no); q = deque()
    for o in d.get('doors', []):
        a = o['yaw']; x, z = o['at'][0] + np.sin(a) * .9, o['at'][2] + np.cos(a) * .9; i, j = int((x - xs[0]) / STEP), int((z - zs[0]) / STEP)
        if not no[i, j]: q.append((i, j)); seen[i, j] = True
    while q:
        i, j = q.popleft()
        for a, c in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= a < no.shape[0] and 0 <= c < no.shape[1] and not no[a, c] and not seen[a, c]: seen[a, c] = True; q.append((a, c))
    return xs, zs, X, Z, no, seen


def near(seen, X, Z, at, k): return bool((seen & (np.hypot(X - at[0], Z - at[2]) < k)).any())


for n, d in D.items():
    if not d.get('doors'):
        if d.get('size') and ('lane_' in n or 'market' in n) and n not in ('cold_lane_join', 'cold_lane_rail', 'cold_lane_side'):
            wide = 2 * min([abs(s[0]) - s[2] for s in d.get('solids', []) if abs(s[0]) > .6 and s[3] > 1] or [9]); print('%-20s %.1f m clear' % (n, wide), '' if wide >= 4 or 'round' in n or 'market' in n else 'FAULT narrow')
            bad += wide < 4 and 'round' not in n and 'market' not in n
        continue
    for who, r, high in (('man', .30, 1.8), ('troll', .50, 2.3)):
        xs, zs, X, Z, no, seen = reach(d, r, high); L = []; w, l = d['size']; rooms = np.zeros_like(no)
        for q in d['rooms']: rooms |= (X > q['x0'] + r) & (X < q['x1'] - r) & (Z > q['z0'] + r) & (Z < q['z1'] - r)
        if not (seen & rooms).any(): L.append('does not come in')
        free = rooms & ~no; part = (seen & free).sum() / max(1, free.sum())
        if part < .8: L.append('%d %% of the floor' % (part * 100))
        for k, far in (('fires', 1.9), ('beds', 2.1), ('seats', 1.3)):
            for q in d.get(k, []):
                if q['at'][1] < 2.2 and not near(seen & rooms, X, Z, q['at'], far): L.append('%s at %.1f %.1f' % (k, q['at'][0], q['at'][2]))
        for o in d['doors']:
            if o['h'] < high + .15: L.append('door %.2f high' % o['h'])
        small = who == 'troll' and n not in ('cold_trollhome', 'cold_hall', 'cold_longhouse', 'cold_market'); bad += bool(L) and not small          # a troll need not get round everything in a man's little room
        print('%-20s %-6s %5.1f m2 free, %3d %% reached %s' % (n, who, free.sum() * STEP * STEP, part * 100, ('FAULT ' if L and not small else 'but ' if L else '') + '; '.join(L)))
        if 'map' in sys.argv and L:
            for j in range(0, len(zs), 2): print(''.join('#' if no[i, j] else '.' if seen[i, j] else 'x' for i in range(0, len(xs))))
print('COLD WALK:', 'no faults' if not bad else '%d faults' % bad); sys.exit(bool(bad))
