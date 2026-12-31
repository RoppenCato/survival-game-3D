"""A house that hangs out over lower ground gets a foot of stone down to it, by rule (Floyd, 2026-12-31; Angus, GD: "so that it reads as an undercroft cut into the slope"). Its own row of field stones goes 1.6 m under its floor, and the game bends
that as much again after the ground; where the ground falls farther a house on a slope stood in the air at its back.

    footings.cut(w, isle, lots)          when the ground lies as it will and all houses stand: the lower ground is cut in level to the house's wall, so that no bank of earth climbs it
    footings.lay(w, isle, lots)          after that, before the yards are looked at (south_town.shut)
    footings.hang(w, isle, lots)         when it is known which doors are shut for good: one that looks out over the fall has a gallery of boards

The stones, their courses and their size are those of every terrace's edge (buildings.FACES), the face a hand out from the house's own. Over a man's waist it has something that makes sense of it (tools/sculpt/city_cellar.py): a cellar door, a low
arch with firewood in it, a sloping hatch, a stack of wood, an arch walled up, a buttress, a barred light; here and there none. What stands out from the wall only where the lower ground is free: never before a door, on a street or in what somebody has set down there.
How far, how high and how often are mine."""
import numpy as np
from water import near_line, spun, yaw_row
import buildings
import south_kit as kit

MORE = .3            # so far beyond what the house's own foot reaches the ground may lie before stones come
IN = 1.9            # the lower ground is as high as it lies so far out from the house
SILL = .28           # the uppermost course ends so far under the house's floor: its own stones stand on it
RIDGE = 2.7           # half as broad is the ridge of earth before a door nobody goes by
PROUD, BATTER = .09, .035          # the face out from the house's own, and each course out from the one over it
TELLS = 1.2          # so high over the ground it is not left a blank wall
BLANK = .15          # but for so many of a hundred sides, if they are lower than two men
# what stands before it: (how high the wall must be there, half its breadth, how far out it comes, how often, how uneven the ground may be under it)
KINDS = {'city_cellarDoor_1': (2.45, 1.08, .50, 1.0, .55), 'city_cellarDoor_2': (2.45, 1.08, .50, .5, .55), 'city_cellarWood_1': (1.85, 1.33, .55, 1.3, .55), 'city_cellarHatch_1': (1.15, .96, 1.10, 1.0, .5), 'city_woodStack_1': (1.4, 1.42, .56, .9, .3),
         'city_cellarArch_1': (2.35, 1.28, .20, .9, 1.4), 'city_cellarRib_1': (2.2, .42, .62, .6, 9.)}
LIGHT = 'city_cellarLight_1'
EVEN = ('sack', 'barrel', 'crate', 'basket', 'bucket', 'stool', 'tarPot')          # small things that stand on one spot


def sides(F):
    """A house's four sides in its own measures: from where to where, and which way is out."""
    x0, x1, z0, z1 = F['x0'], F['x1'], F['z0'], F['z1']
    return (('front', (x0, z1), (x1, z1), (0., 1.)), ('right', (x1, z1), (x1, z0), (1., 0.)), ('back', (x1, z0), (x0, z0), (0., -1.)), ('left', (x0, z0), (x0, z1), (-1., 0.)))


def shape(B): return B['things'][0][0] if B.get('things') else ''      # a house's row begins with the house itself


def houses(lots): return [(q, r['foot']) for q in lots for r in [kit.ROWS.get(shape(q[0]))] if r and r.get('foot')]


def ways(isle, lots):
    """Every door of the houses, those that never open among them (a back door is mostly looks): where, which way out, how high its sill lies, and whether there is ground before it. One that looks out over the fall or at a bank is shut for good
    (south_town.shut asks the same)."""
    for q in lots:
        r = kit.ROWS.get(shape(q[0])) or {}
        for d in [dict(x=d['x'], y=d['y'], z=d['z'], a=float(np.radians(d['yaw']))) for d in r.get('doors', []) if d['y'] <= 1.] or q[0].get('doors') or [q[0]['door']]:
            c, o, y = np.array([q[1], q[2]]) + spun(d['x'], d['z'], q[4]), np.array(spun(0, 1, q[4] + d.get('a', 0.))), q[3] + d.get('y', 0.)
            yield q, c, o, y, -1.3 <= isle.y(*(c + o * 1.3)) - y <= .8


def doors(isle):
    """What lies before every door that has ground before it."""
    return np.array([c + o * t for q, c, o, y, live in ways(isle, isle.lots) if live for t in (0., .4, .8, 1.2, 1.6)]).reshape(-1, 2)


def floor(w, px, pz, y):
    """Whether that stands on a house's floor: the ground is taken a step in under the wall, and a table by the back door went down two metres with it."""
    for s in w.slabs:
        u, v = spun(px - (s['x0'] + s['x1']) / 2, pz - (s['z0'] + s['z1']) / 2, -s.get('a', 0.))
        if abs(u) < (s['x1'] - s['x0']) / 2 + .1 and abs(v) < (s['z1'] - s['z0']) / 2 + .1 and -.3 < y - s['y'] < 1.6: return True
    return False


def paving(w, isle):
    """A patch of paving that would hang out over an edge is not laid: every corner of it has the ground or a floor under it."""
    n = 0
    for k in [k for k in w.rows if k.startswith('city_cobble')]:
        b, keep = w.stock.box(k), []
        for r in w.rows[k]:
            m = np.asarray(r[:9], float).reshape(3, 3)
            C = [np.array([u, 0., v]) @ m + r[9:12] for u in (b[0] * .8, b[1] * .8) for v in (b[2] * .8, b[3] * .8)]
            if not (isle.x0 + 2 < r[9] < isle.x1 - 2 and isle.z0 + 2 < r[11] < isle.z1 - 2) or all(isle.y(c[0], c[2]) - c[1] > -.3 or floor(w, c[0], c[2], c[1] + .1) for c in C): keep.append(r)
        n += len(w.rows[k]) - len(keep)
        w.rows[k][:] = keep
    return n


def cut(w, isle, lots):
    """Where a house stands over a lower plot the ground between the two is no bank any more: the lower ground goes in level under the house's edge. The ridge of earth that every door has before it goes where nobody could walk down it. A road,
    another house's foot and what lies before the doors one goes by stay as they are. What stood on the bank comes down with it. No dice."""
    boxes, was, moved = houses(lots), isle.H.copy(), 0
    D = doors(isle)

    def ours(q, X, Z, floor, m):
        """What of the ground may be taken away."""
        for R in isle.roads:
            if m.any(): m = m & (near_line(X, Z, R[0][::2], R[1] / 2 + 2)[0] > R[1] / 2 + .7)
        for b, E in boxes:
            if b is q or np.hypot(b[1] - q[1], b[2] - q[2]) > 30: continue
            uu, vv = spun(X - b[1], Z - b[2], -b[4])
            m = m & ~((uu > E['x0'] - 1.) & (uu < E['x1'] + 1.) & (vv > E['z0'] - 1.) & (vv < E['z1'] + 1.) & (floor < b[3] - 1.2))
        if not m.any(): return m
        near = D[(np.abs(D[:, 0] - X.mean()) < 14) & (np.abs(D[:, 1] - Z.mean()) < 14)]
        return m & (np.min(np.hypot(X[..., None] - near[:, 0], Z[..., None] - near[:, 1]), -1) > 1.5) if len(near) else m

    for q, c, o, y, live in list(ways(isle, lots)):                     # the ridges: as low as the bank to either side of them
        if live or isle.y(*(c + o * 1.3)) > y: continue
        e, i = np.array([o[1], -o[0]]), isle._win(*(c + o * 2.), 6.5)
        X, Z = isle.x[i], isle.z[i]
        t, d = (X - c[0]) * e[0] + (Z - c[1]) * e[1], (X - c[0]) * o[0] + (Z - c[1]) * o[1]
        g = [isle._at(isle.H, c[0] + o[0] * d + e[0] * s, c[1] + o[1] * d + e[1] * s) for s in (-RIDGE, RIDGE)]
        g = g[0] + (g[1] - g[0]) * np.clip(t / RIDGE / 2 + .5, 0, 1)
        m = ours(q, X, Z, g, (np.abs(t) < RIDGE) & (d > -.8) & (d < 5.) & (g < isle.H[i]))
        new = np.where(m, isle.H[i] + (g - isle.H[i]) * np.clip((5. - d) / 2, 0, 1), isle.H[i])
        moved += int((new < isle.H[i] - .1).sum())
        isle.H[i] = new
    now = isle.H.copy()
    for q, F in boxes:
        x, z, y, a = q[1:5]
        low = -w.stock.box(shape(q[0]))[4]
        if low < .5: continue
        for side, p, r, o in sides(F):
            p, r, o = np.array(p, float), np.array(r, float), np.array(o)
            L = float(np.hypot(*(r - p)))
            e = (r - p) / L
            at = lambda t, d: np.array([x, z]) + np.array(spun(*(p + e * t + o * d), a))
            T = np.arange(0., L + .01, .25)
            if max(y - float(isle._at(now, *[np.array([v]) for v in at(t, .15)])[0]) for t in T[1:-1]) < low + MORE: continue          # it stands on its own foot there
            G = np.array([[float(isle._at(now, *[np.array([v]) for v in at(t, d)])[0]) for d in (1.5, IN, 2.6)] for t in T])
            good = (y - G[:, 1] > low + MORE + .2) & (np.abs(G[:, 2] - G[:, 1]) < .5) & (np.abs(G[:, 0] - G[:, 1]) < 2.)
            if good.sum() < 7: continue
            g = np.interp(T, T[good], G[good, 1])                       # a short uneven piece between two level ones goes as they do: no peak of earth is left there
            on = np.flatnonzero(good)
            for m, n in zip(on[:-1], on[1:]):
                if (n - m) * .25 < 3.6: good[m:n] = True
            i = isle._win(*at(L / 2, 0.), L / 2 + 4.)
            X, Z = isle.x[i], isle.z[i]
            c = at(0., 0.)
            u, v = spun(*(np.stack([X - c[0], Z - c[1]])), -a)
            t, d = u * e[0] + v * e[1], u * o[0] + v * o[1]
            k = np.clip(np.round(t / .25), 0, len(T) - 1).astype(int)
            m = ours(q, X, Z, g[k], good[k] & (t > -.6) & (t < L + .6) & (d > -1.1) & (d < IN))
            new = np.where(m, np.minimum(isle.H[i], g[k]), isle.H[i])
            moved += int((new < isle.H[i] - .1).sum())
            isle.H[i] = new
    if not moved: return 0
    def down(px, pz):
        """How far the ground went down there."""
        if not (isle.x0 + 1 < px < isle.x1 - 1 and isle.z0 + 1 < pz < isle.z1 - 1): return 0.
        j, i = int((pz - isle.z0) / isle.step), int((px - isle.x0) / isle.step)
        return isle.y(px, pz) - float(isle._at(was, np.array([px]), np.array([pz]))[0]) if (isle.H[j:j + 2, i:i + 2] != was[j:j + 2, i:i + 2]).any() else 0.
    gone = {}
    for n, L in w.rows.items():                                        # what stood there goes down with it
        if n.startswith(('bStoneW', 'city_crag')): continue
        for i, r in enumerate(L):
            g = down(r[9], r[11])
            if g and abs(r[10] - isle.y(r[9], r[11]) + g) < .35 and not floor(w, r[9], r[11], r[10]):
                r[10] += g
                gone[n, i] = g, 0., 0.
                if n.startswith(EVEN):                                 # a small thing at the edge of the cut stands no more half over it: a step down to where the ground is even
                    ring = lambda x, z: [float(isle.y(x + .35 * c, z + .35 * s)) for c, s in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                    x, z = float(r[9]), float(r[11])
                    for _ in range(8):
                        e = ring(x, z)
                        if max(e) - min(e) < .2: break
                        f = np.array([e[0] - e[1], e[2] - e[3]])
                        x, z = np.array([x, z]) - f / np.hypot(*f) * .2
                    else: continue
                    y = float(isle.y(x, z))
                    gone[n, i] = g + y - r[10], float(x - r[9]), float(z - r[11])
                    r[9], r[10], r[11] = x, y, z
    for q in w.solids:
        if len(q) > 6 and (q[5], int(q[6])) in gone:
            g, x, z = gone[q[5], int(q[6])]
            q[0], q[1], q[3] = round(q[0] + x, 3), round(q[1] + z, 3), round(q[3] + g, 3)
    print(f'{isle.name}: the lower ground cut in level to the houses over it, {moved * isle.step ** 2:.0f} square metres')
    return moved


def lay(w, isle, lots):
    own = np.random.default_rng([int(isle.i), 1963])                   # dice of its own: nothing else in the town moves for it
    K = buildings.FACES['stone']
    done, told, laid, said = 0, {}, 0, []
    boxes, D = houses(lots), doors(isle)
    last, D = '', doors(isle)
    for q, F in boxes:
        B, x, z, y, a = q[:5]
        low = -w.stock.box(shape(B))[4]                                  # how far down its own foot goes
        if low < .5: continue
        at = lambda u, v: np.array([x, z]) + np.array(spun(u, v, a))
        mark = len(w.walls)
        for side, p, r, o in sides(F):
            p, r, o = np.array(p, float), np.array(r, float), np.array(o)
            L = float(np.hypot(*(r - p)))
            e = (r - p) / L
            under = lambda t, d: y - float(isle.y(*at(*(p + e * t + o * d))))
            if max(under(t, .15) for t in np.linspace(.1, L - .1, 15)) < low + MORE: continue
            p, r = p - e * PROUD, r + e * PROUD
            n = max(1, int(round((L + 2 * PROUD) / K['long'])))
            k = (L + 2 * PROUD) / n
            U, V = np.array(spun(*e, a)), np.array(spun(*o, a))
            high = np.zeros(n)
            for i in range(n):
                m = p + e * (i + .5) * k
                if behind(boxes, q, at(*(m + o * .45)), y): continue
                deep = max(under((i + t) * k - PROUD, d) for t in (.05, .5, .95) for d in (.1, .4))
                top = y - SILL
                if deep < SILL + .25: continue
                j, h = 0, top
                while h > y - deep - .35:
                    c = at(*(m + o * (PROUD - .27 * K['size'][2] + BATTER * j)))
                    h -= K['step']
                    f = 1. if own.random() < .5 else -1.
                    w.row(K['shape'][int(own.integers(len(K['shape'])))], (U[0] * f * k / K['long'], 0, U[1] * f * k / K['long'], 0, K['size'][1], 0, V[0] * K['size'][2] * f, 0, V[1] * K['size'][2] * f), (c[0], h, c[1]), [.84 + .16 * own.random()] * 3)
                    j += 1
                    laid += 1
                s, t = at(*(p + e * i * k - o * .16)), at(*(p + e * (i + 1) * k - o * .16))
                w.walls.append([*np.round((*s, *t), 3), .27, round(top - .05, 3), round(y - deep - 1., 3), 0.])
                high[i] = deep - SILL
            if not high.any(): continue
            done += 1
            if high.max() < TELLS: continue
            here = tell(w, isle, own, q, at, p, e, o, k, high, y, a, mark, last, D)
            if here: last = here[0]
            for h in here: told[h] = told.get(h, 0) + 1
            said.append((round(float(high.max()), 1), side, shape(B), round(float(x), 1), round(float(z), 1), here))
    if done: print(f'{isle.name}: {done} sides of houses that hung over lower ground stand on stone ({laid} stones), before them ' + (', '.join(f'{v} {k[5:]}' for k, v in sorted(told.items())) or 'nothing'))
    for s in sorted(said, key=lambda s: -s[0]): print('  ', *s)
    return done


def behind(boxes, q, c, y):
    """Whether that place is under another house's roof at about the same height: nobody sees the wall there."""
    for o, F in boxes:
        if o is q or o[3] < y - 1.4: continue
        u, v = spun(c[0] - o[1], c[1] - o[2], -o[4])
        if F['x0'] < u < F['x1'] and F['z0'] < v < F['z1']: return True
    return False


def tell(w, isle, own, q, at, p, e, o, k, high, y, a, mark, last, D):
    """What makes sense of the wall on this side. Gives their names."""
    n, out, taken = len(high), [], []
    L = n * k
    sill = [float((spun(*(c - at(*p)), -a) * e).sum()) for q_, c, f, y_, live in ways(isle, [q]) if not live and abs(np.dot(spun(*f, -a), o)) > .9 and abs((spun(*(c - at(*p)), -a) * o).sum()) < .6]          # doors over the fall: a gallery comes there
    yaw = float(a + np.arctan2(o[0], o[1]))
    walls = np.array([r[:7] for r in w.walls[:mark]], float).reshape(-1, 7)
    solids = np.array([r[:3] for r in w.solids], float).reshape(-1, 3)
    near = lambda c: np.hypot(*(walls[:, :2] + walls[:, 2:4] - 2 * c).T) / 2 < 12
    c0 = at(*(p + e * L / 2))
    walls, solids = walls[near(c0)], solids[np.hypot(*(solids[:, :2] - c0).T) < 12]
    ground = lambda t, d: float(isle.y(*at(*(p + e * t + o * d))))
    shown = lambda t: high[min(n - 1, max(0, int(t / k)))]

    def free(t, half, deep, rough):
        """Level, in front of nobody's door, on no street, and a stride of room left before it."""
        g = [ground(t + u * half, d) for u in (-1, -.5, 0, .5, 1) for d in (.15, deep)]
        if max(g) - min(g) > rough: return None
        M = np.array([at(*(p + e * (t + u) + o * d)) for u in np.linspace(-half, half, 7) for d in (0., deep)])
        if len(D) and np.min(np.hypot(D[:, 0, None] - M[:, 0], D[:, 1, None] - M[:, 1])) < 1.: return None
        floor = float(np.mean(g))
        for u in np.linspace(-half, half, 7):
            for d, room in ((.35, .1), (deep, .15), (deep + .75, .25)):
                c = at(*(p + e * (t + u) + o * d))
                if len(solids) and np.min(np.hypot(*(solids[:, :2] - c).T) - solids[:, 2]) < room: return None
                for R in isle.roads:
                    if d <= deep and np.min(np.hypot(R[0][:, 0] - c[0], R[0][:, 1] - c[1])) < R[1] / 2 + .1: return None
                b = walls[:, 2:4] - walls[:, :2]
                s_ = np.clip(((c - walls[:, :2]) * b).sum(1) / np.maximum(1e-9, (b * b).sum(1)), 0, 1)[:, None]
                if ((np.hypot(*(walls[:, :2] + b * s_ - c).T) < walls[:, 4] + room) & (walls[:, 5] > floor + .3) & (walls[:, 6] < floor + 1.6)).any(): return None
        return min(g) + max(.06, (max(g) - min(g)) * .55)

    want = 0 if high.max() < 3.4 and own.random() < BLANK else 2 if (high > TELLS).sum() * k > 6.5 else 1
    if not want: return out
    names = list(KINDS)
    for name in own.choice(names, len(names), replace=False, p=np.array([KINDS[m][3] for m in names]) / sum(KINDS[m][3] for m in names)):
        name = str(name)
        up, half, deep, _, rough = KINDS[name]
        if len(out) >= want or name[:15] == last[:15] or any(name[:15] == m[:15] for m in out): continue
        for t in own.permutation(np.arange(half + .1, L - half - .05, .3)):
            if min(shown(t - half * .9), shown(t), shown(t + half * .9)) < up or any(abs(t - s) < half + r + .3 for s, r in taken) or (name == 'city_cellarRib_1' and any(abs(t - s) < 1.6 for s in sill)): continue
            g = free(t, half, deep, rough)
            if g is None: continue
            c = at(*(p + e * t + o * (PROUD + (.27 if name == 'city_woodStack_1' else -.02))))
            kit.piece(w, isle, name, float(c[0]), float(c[1]), round(g if name != 'city_cellarRib_1' else y - SILL, 3), yaw, None)
            taken.append((t, half))
            out.append(name)
            break
    if high.max() > 3.4 and own.random() < .4:                          # ivy down from the uppermost course of a high one
        t = float(own.uniform(1.4, max(1.5, L - 1.4)))
        c = at(*(p + e * t + o * (PROUD - .22)))
        if shown(t) > 3. and all(abs(t - s) > 1.8 for s in sill): w.__dict__.setdefault('_held', set()).add((float(c[0]), float(c[1]))) or w.row(f'city_cragGreen_{own.integers(1, 3)}', yaw_row(yaw, own.uniform(.7, 1.), own.uniform(.7, 1.1), .8), (c[0], y - SILL + .05, c[1]), [.92 + .16 * own.random()] * 3)
    lone = own.random() < .45
    # a barred light for air where nothing else found room, and high in a wall of two men's height as well
    for t in own.permutation(np.arange(.8, L - .75, .3)):
        v = shown(t)
        if v < TELLS + .1 or min(shown(t - .5), shown(t + .5)) < TELLS or (out and (v < 3.2 or lone)) or any(abs(t - s) < r + .75 for s, r in taken) or any(abs(t - s) < 1.7 for s in sill): continue
        c = at(*(p + e * t + o * (PROUD + BATTER * .5)))
        kit.piece(w, isle, LIGHT, float(c[0]), float(c[1]), round(float(y - SILL - (1.0 if v < 2.2 else own.uniform(1.0, 1.5))), 3), yaw, None)
        out.append(LIGHT)
        break
    return out


def hang(w, isle, lots):
    """A door that looks out over the fall is shut for good and was no more than a way to fall: before it hangs a gallery of boards, clear of the ground, of the neighbour's wall and of his roof."""
    going, n = np.array([(d['x'], d['z']) for d in w.v['v_doors']], float).reshape(-1, 2), 0
    walls = np.array([r[:7] for r in w.walls], float).reshape(-1, 7)
    b = walls[:, 2:4] - walls[:, :2]
    for q, c, o, y, live in ways(isle, lots):
        if live or np.min(np.hypot(*(going - c).T), initial=9.) < .3: continue
        e = np.array([o[1], -o[0]])
        P = np.array([c + o * d + e * t for d in (.3, .75, 1.2) for t in (-1.05, -.5, 0., .5, 1.05)])
        if max(isle.y(*p) for p in P) > y - .5: continue
        off = lambda p: np.hypot(*(walls[:, :2] + b * np.clip(((p - walls[:, :2]) * b).sum(1) / np.maximum(1e-9, (b * b).sum(1)), 0, 1)[:, None] - p).T)
        if any(((off(p) < walls[:, 4] + .1) & (walls[:, 5] > y - .9) & (walls[:, 6] < y + 1.2)).any() for p in P[5:]): continue          # a neighbour's wall, or his roof
        s, t = c + o * .5 - e * .55, c + o * .5 + e * .55
        w.row(f'city_backGallery_{1 + int(abs(c[0]) * 7) % 2}', yaw_row(float(np.arctan2(*o))), (float(c[0]), y + .02, float(c[1])), (1, 1, 1))
        g = min(isle.y(*p) for p in P)          # who cannot walk upright under it goes round: then it stops him from the ground up
        w.walls.append([*np.round((*s, *t), 3), .5, round(y + 1.05, 3), round(y - .2 if g < y - 2.4 else g - .3, 3), 0.])
        n += 1
    out = paving(w, isle)
    print(f'{isle.name}: {n} galleries of boards before doors over the fall; {out} patches of paving left out that hung over an edge')
    return n
