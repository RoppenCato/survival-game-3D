"""blender -b --factory-startup -P tools/sculpt/yard_small.py -- <work>/yard_small [names] : the small things of a farmyard that were missing (Howard, for Angus, GD, 2026-12-31): flat stones before a door and in the grass,
a way of split logs over wet ground, narrow beds at the foot of a wall, tools leaning on it, a washing line, a bench round a tree, posts at the way in. Set out by tools/world/yards.py. Metres, z up, what stands at a wall has it at +y."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_house import *
OAKG = ['#8d7f6c', '#7f7261', '#998b77', '#736757']          # what stands out in a yard is grey with weather; city_house.py's own OAKG is a house's brown
from lined import slab
def part(f, a, b): s = open(os.path.join(HERE, f), encoding='utf8').read().replace('\r\n', '\n'); return s[s.index(a):s.index(b, s.index(a))]          # another script's helpers, without the things it makes
exec(part('city_yard.py', 'RED, YEL', 'def kiln')); exec(part('city_yard.py', 'def hung', 'def cloths'))
STONE = ['#9a958c', '#a49c90', '#8f8b84', '#a39488', '#969084']
flag = lambda x, y, a, b, seed, z=.0, h=.075, moss=.25: slab((x, y, z), a, b, h, seed, moss, STONE, far_())
# --- flat stones before a door, 2.1 by 1.4, the wall at +y; the largest where the foot falls first
def doorstones(seed, kind):
    R = rs(seed); L = []
    if kind == 1:
        for x, y, a, b in ((-.02, .38, .60, .31), (-.78, .30, .24, .27), (.80, .33, .26, .29), (-.52, -.22, .38, .27), (.24, -.25, .35, .26), (.84, -.24, .21, .22), (-.95, -.28, .10, .16)): L.append(flag(x + R.uniform(-.02, .02), y, a, b, seed + int(x * 100) % 97, .012 + .02 * (y > .2)))
    else:
        for x, y, a, b in ((.10, .36, .74, .33), (-.80, .40, .17, .22), (-.42, -.20, .30, .25), (.18, -.26, .28, .23), (.72, -.16, .23, .20), (-.10, -.58, .20, .14)): L.append(flag(x, y, a, b, seed + int(x * 100) % 97, .012 + .025 * (y > .2)))
    return L
both('doorStones_1', lambda: doorstones(2101, 1), .05, None); both('doorStones_2', lambda: doorstones(2111, 2), .05, None)
def steps(seed, n):
    R = rs(seed); return [flag(-1.2 + (i + .5) * 2.4 / n + R.uniform(-.05, .05), (.13 if i % 2 else -.13) + R.uniform(-.05, .05), R.uniform(.23, .30), R.uniform(.18, .24), seed + i * 7, .0, .06, .45) for i in range(n)]
both('stepStones_1', lambda: steps(2121, 4), .05, None); both('stepStones_2', lambda: steps(2131, 4), .05, None)
# --- split logs side by side over the wet, 2 m on along x and a cart's half in breadth
def logway(seed):
    R = rs(seed); n = 11; L = [log((-1.02, y, -.02), (1.02, y, -.02), .06, .06, '#6e5b45', seed + 3, 6, 2) for y in (-.36, .36)]; X = -1. + (np.arange(n) + .5) * 2. / n
    L += [bars([(x + R.uniform(-.02, .02), -.58 - R.uniform(0, .10), .045 + R.uniform(-.008, .012))], [(x + R.uniform(-.02, .02), .58 + R.uniform(0, .10), .045 + R.uniform(-.008, .012))], 2. / n * R.uniform(.88, .99), .06, Z_, OAKG, seed + i, 5, ch=.022, wob=.014) for i, x in enumerate(X)]; return L
both('logWay_1', lambda: logway(2141), .05, None); both('logWay_2', lambda: logway(2147), .05, None)
# --- narrow beds at the foot of a wall, 2.6 by .62
def soil(x0, x1, y0, y1, z, seed): q = net(UP_(z), x0, x1, y0, y1, .08 if not far_() else .5); x, y = q.p[:, 0], q.p[:, 1]; q.p[:, 2] += .04 * noise(x * 6 + seed, y * 6); q.normals(); q.c = hx('#6a5038') * (.7 + .6 * noise(x * 7 + seed, y * 7))[:, None]; return q
def edge_(kind, seed, a=1.3, b=.31):
    R = rs(seed); L = [soil(-a + .02, a - .02, -b + .02, b, .10, seed)]
    if kind == 'wattle':
        way = [(-a, b), (-a, -b), (a, -b), (a, b)]
        for (x0, y0), (x1, y1) in zip(way, way[1:]):
            ln = math.hypot(x1 - x0, y1 - y0); n = max(2, int(round(ln / .26))); L += [log((lerp(x0, x1, i / n), lerp(y0, y1, i / n), -.15), (lerp(x0, x1, i / n), lerp(y0, y1, i / n), .25 + R.uniform(-.01, .05)), .020, .015, ('#7b6448', '#6e5a42')[i % 2], seed + i, 5, 2) for i in range(n + 1)]; rows = 5 if not far_() else 2; nx, ny = (y1 - y0) / ln, -(x1 - x0) / ln
            for j in range(rows): m = n * (3 if not far_() else 1) + 1; t = np.linspace(0, 1, m); y = .024 * np.cos(t * n * math.pi) * (1 if j % 2 else -1); s = tube(np.stack([x0 + (x1 - x0) * t + nx * y, y0 + (y1 - y0) * t + ny * y, .03 + (j + .5) * .19 / rows + R.normal(0, .003, m)], 1), np.full(m, .017 if not far_() else .045), 5 if not far_() else 3); s.normals(); s.c = np.clip(np.tile(hx(('#8d7552', '#9b8460', '#7f6a4b', '#a48c66')[R.randint(4)]), (len(s.p), 1)) * (.8 + .4 * noise(s.p[:, 0] * 3 + j, s.p[:, 2] * 9))[:, None], 0, 1); L.append(s)
    else:
        P = [(-a, y) for y in np.arange(b - .08, -b, -.24)] + [(x, -b) for x in np.arange(-a + .05, a, .25)] + [(a, y) for y in np.arange(-b + .08, b, .24)]; L += [cobble((x + R.uniform(-.02, .02), y + R.uniform(-.02, .02), .06), (R.uniform(.11, .15), R.uniform(.09, .12), R.uniform(.09, .13)), seed + i, STONE, 8 if not far_() else 5, 5 if not far_() else 3, moss=.3) for i, (x, y) in enumerate(P)]
    return L
def bloom(R, x, y, z, h, pet, eye, n=1, r=.055):
    """a stalk with its flower, or a spike of them"""
    e = V(x + R.uniform(-.07, .07), y + R.uniform(-.06, .06), z + h); L = [tube([V(x, y, z), lerp(V(x, y, z), e, .5) + V(.012, 0, 0), e], [.008, .006, .004], 4, 3)]; L[0].normals(); L[0].c = np.tile(hx('#64803a'), (len(L[0].p), 1))
    for j in range(n):
        c = lerp(e, V(x, y, z), j * .11 / max(.2, h) * 1.5); d = unit(V(R.uniform(-.6, .6), R.uniform(-1.0, .1), .7)) if n > 1 else unit(V(R.uniform(-.4, .4), R.uniform(-.6, .1), 1)); u = unit(np.cross(d, V(0, 1, .1))); w = np.cross(d, u); m = 6; t = np.arange(m) / m * 6.283; D = u * np.cos(t)[:, None] + w * np.sin(t)[:, None]; c = c + d * (.03 if n > 1 else 0); L.append(cards(c + D * r * .12, D + d * .35, np.repeat(d[None], m, 0), r * .95, r, np.repeat(hx(pet)[None], m, 0) * R.uniform(.92, 1.06), 1, -.1, 1.04)); L.append(ball(c + d * .006, r * .28, 1, hx(eye), 5, 3))
    return L
def wallbed(seed, kind, edge):
    R = rs(seed); L = edge_(edge, seed); near = not far_()
    if kind == 'kale':
        for x in np.arange(-1.08, .35, .36):       # a stem all the way up and three rings of leaves on it, each a little smaller and lighter: nothing hangs over the plant by itself
            h = R.uniform(.9, 1.1); L.append(log((x, .0, .08), (x + .02, .0, .50 * h), .022, .014, '#8f9a6c', seed, 5, 2))
            for z, r_, up, n, size, c in ((.27, .20, .17, 30, .22, '#7d9a6f'), (.40, .15, .13, 18, .18, '#8cab79'), (.50, .09, .10, 11, .14, '#a3bb84')):
                L.append(leaves(R, n if near else max(4, n // 4), (x + .01, .0, z * h), (r_, r_, up), size if near else size * 1.45, c, slim=.60, droop=.02))
        for x in np.arange(.50, 1.2, .10):
            for y in (-.14, .05): L.append(straws(np.tile((x, y, .1), (5, 1)), np.stack([R.normal(0, .3, 5), R.normal(0, .3, 5), np.ones(5)], 1), R.normal(0, 1, (5, 3)), R.uniform(.30, .46, 5), .024 if near else .04, int(R.randint(999)), ['#7f9b52', '#8ba65c'], (.85, 1.2)))
    if kind == 'flowers':
        for x in np.arange(-1.12, 1.2, .32 if near else .5): L.append(leaves(R, 40 if near else 11, (x + R.uniform(-.05, .05), R.uniform(-.06, .06), .24), (.22, .21, .24), .15 if near else .27, ('#7f9f4f', '#6f9148', '#8aa65a')[R.randint(3)]))
        for i in range(36 if near else 14):
            x, y = R.uniform(-1.18, 1.18), R.uniform(-.18, .20); q = int((x + 1.3) / .66) % 4; pet, eye, h, n = (('#efe8d6', '#dfa42c', .42, 1), ('#b5617a', '#e8d9b0', .85, 5), ('#e6b93a', '#a87a1c', .55, 1), ('#6a66ab', '#d8cbe4', .62, 4))[q]; L += bloom(R, x, y + (.08 if n > 1 else -.04), .1, h * R.uniform(.8, 1.12), pet, eye, n if near else min(n, 2), .055 if near else .08)
    if kind == 'beans':          # up sticks that lean on the wall
        for x in np.arange(-1.1, 1.15, .37):
            a, b = V(x, -.02, .05), V(x + R.uniform(-.05, .05), .26, 1.95 + R.uniform(-.1, .1)); L.append(log(a, b, .014, .010, '#8a7455', seed + int(x * 50) % 90, 5, 2))
            for j in range(6): L.append(leaves(R, 15 if near else 4, lerp(a, b, .12 + j * .155), (.13, .10, .19), .115 if near else .24, ('#7f9f4f', '#739449')[j % 2], inner=.2))
            if near: L += sum((bloom(R, *lerp(a, b, .26 + j * .27), .09, '#efe3d4', '#c9694e', 1, .035) for j in range(3)), [])      # each flower's stalk springs from the stick
        for x in np.arange(-1.1, 1.2, .3): L.append(leaves(R, 14 if near else 5, (x, -.17, .15), (.11, .09, .09), .07 if near else .16, '#92ab66'))
    return L
both('wallBed_1', lambda: wallbed(2201, 'kale', 'wattle'), .05, None); both('wallBed_2', lambda: wallbed(2211, 'flowers', 'stone'), .05, None); both('wallBed_3', lambda: wallbed(2221, 'beans', 'wattle'), .05, None); both('wallBed_4', lambda: wallbed(2231, 'flowers', 'wattle'), .05, None)
# --- tools leaning on a wall
SHAFT = ['#a3875f', '#97794f', '#ad9068']
def pole(x0, x1, h, seed, y0=-.30, y1=.14, r=.017): return log((x0, y0, 0), (x1, y1, h), r, r * .9, SHAFT[seed % 3], seed, 7, 5, bark=0)
def tools(seed, kind):
    L = []; IRON_ = '#5c5f63'
    if kind == 1:
        L += [pole(-.80, -.86, 1.72, seed), bar((-1.16, .15, 1.70), (-.56, .13, 1.73), .055, .045, (0, -1, 0), SHAFT, seed + 1, 3)] + [bar((x, .13, 1.70), (x + .005, .04, 1.60), .018, .018, (0, 0, 1), SHAFT, seed + 2, 1, grain=0) for x in np.linspace(-1.12, -.60, 8)]          # a rake
        L += [pole(-.30, -.27, 1.30, seed + 5, r=.019), bar((-.36, .145, 1.30), (-.18, .145, 1.30), .035, .03, (0, -1, 0), SHAFT, seed + 6, 2)]; L += [bar((-.30, -.305, .0), (-.297, -.19, .34), .20, .025, (0, -1, .35), SHAFT, seed + 7, 3), bar((-.303, -.325, -.03), (-.300, -.285, .09), .215, .032, (0, -1, .35), [IRON_], seed + 8, 2)]          # a spade of wood shod with iron
        L += [pole(.18, .30, 1.62, seed + 9)] + [log((.30, .14, 1.58), (.30 + d, .10, 1.98), .013, .007, SHAFT[0], seed + 11, 6, 4, bark=0, bend=.02) for d in (-.10, .11)]          # a fork cut from the tree
        a = V(.70, -.30, .0); b = V(.86, .14, 1.55); L += [log(a, b, .019, .017, SHAFT[1], seed + 14, 7, 6, bark=0, bend=.03), log(lerp(a, b, .45), lerp(a, b, .45) + V(-.16, -.05, .04), .013, .012, SHAFT[0], seed + 15, 6, 1, bark=0)]; t = np.linspace(0, 1, 9); P = np.stack([.86 + .72 * t, .13 - .03 * t, 1.55 - .06 * t - .26 * t * t], 1); n = len(P); w = .062 * (1 - t ** 3) + .004; q = np.concatenate([P, P - np.stack([t * .02, t * 0, w], 1)]); f = [(i, i + 1, n + i + 1) for i in range(n - 1)] + [(i, n + i + 1, n + i) for i in range(n - 1)]; s = Skin(q, f); s.n = np.tile(V(0, -1, .1), (2 * n, 1)); s.c = np.concatenate([np.tile(hx('#4c4f54'), (n, 1)), np.tile(hx('#a9adb0'), (n, 1))]); L.append(both_ways(s))          # the scythe
    else:
        L += [bar((-.95, .10, 0), (-.95, .20, 1.15), .05, .05, (0, 1, 0), OAKG, seed), bar((-.35, .10, 0), (-.35, .20, 1.15), .05, .05, (0, 1, 0), OAKG, seed + 1), bars([(-.98, .10 + z * .08, z) for z in (.25, .55, .85)], [(-.32, .10 + z * .08, z) for z in (.25, .55, .85)], .04, .035, (0, 1, 0), OAKG, seed + 2)]          # a short ladder on its side of the wall, pails beside
        L += tub(.10, .02, .19, .30, '#dfe0d6', seed + 3, .84, '#a58a60') + tub(.52, -.05, .16, .26, None, seed + 5, .8, '#9b8058') + [log((.10 - .19, .02, .30), (.10 - .19, .02, .44), .018, .016, OAKG[0], seed, 5, 1), log((.10 + .19, .02, .30), (.10 + .19, .02, .44), .018, .016, OAKG[0], seed, 5, 1), log((-.12, .02, .42), (.32, .02, .42), .014, .014, SHAFT[0], seed, 6, 2)]; L.append(pole(.88, .80, 1.25, seed + 9)); m = 40; L.append(straws(np.stack([.88 + np.random.RandomState(3).normal(0, .04, m), np.full(m, -.27), np.full(m, .24)], 1), np.stack([np.random.RandomState(4).normal(0, .28, m), np.random.RandomState(5).normal(-.1, .2, m), -np.ones(m)], 1), np.tile(V(0, -1, .1), (m, 1)), np.full(m, .30), .012, seed, ['#8a7048', '#9c8156'], (.8, 1.1)))          # a besom
    return L
both('toolsWall_1', lambda: tools(2301, 1), .05, None); both('toolsWall_2', lambda: tools(2321, 2), .05, None)
# --- washing: two forked poles and a line, 4 m
def tunic(x, z, c, hem, seed, y=0.0): return [hung(x - .27, x + .27, z, .92, c, seed, y - .02, hem), hung(x - .25, x + .25, z, .86, tuple_dark(c), seed + 1, y + .03, fold=seed), hung(x - .47, x - .27, z - .02, .42, c, seed + 2, y, hem), hung(x + .27, x + .47, z - .02, .42, c, seed + 3, y, hem)]
def tuple_dark(c): return '#%02x%02x%02x' % tuple(int(v * 255 * .82) for v in hx(c))
def washing(seed, kind):
    X = (-2.0, 2.0); L = [log((x, 0, -.35), (x * 1.01, 0, 1.92), .045, .036, '#8a7558', seed + i, 7, 4) for i, x in enumerate(X)] + [log((x * 1.01, 0, 1.84), (x * 1.01 + d, 0, 2.08), .024, .014, '#8a7558', seed + 5, 6, 2) for x in X for d in (-.10, .10)] + [log((x * 1.28, 0, .0), (x * 1.01, 0, 1.70), .024, .02, '#7e6a4e', seed + 7 + i, 6, 3) for i, x in enumerate(X)]
    t = np.linspace(-1, 1, 13); sag = lambda x: 1.92 - .13 * (1 - (x / 2.02) ** 2); r = tube(np.stack([t * 2.02, t * 0, sag(t * 2.02)], 1), np.full(13, .010), 4); r.normals(); r.c = np.tile(hx('#b9a988'), (len(r.p), 1)); L.append(r)
    if kind == 1: L += tunic(-1.25, sag(-1.25), '#c9bd9f', '#a34a35', seed + 20) + [hung(-.55, .45, sag(0), 1.05, '#e6dfcb', seed + 30, -.02), hung(-.55, .45, sag(0), .80, '#d6ceb8', seed + 31, .03, fold=seed + 30)] + tunic(1.22, sag(1.22), '#7d8f9c', '#dcc98f', seed + 40)
    else: L += [hung(-1.75, -.85, sag(-1.3), .95, '#ddd3b8', seed + 30, -.02, '#7a4b3a'), hung(-1.75, -.85, sag(-1.3), .7, '#cfc5aa', seed + 31, .03, fold=seed + 30)] + tunic(-.15, sag(-.15), '#b0874a', '#efe6cd', seed + 40) + [hung(.55, .95, sag(.7), .55, '#8a9a70', seed + 50, -.01), hung(1.05, 1.72, sag(1.4), .72, '#e6dfcb', seed + 51, -.01)]
    return L
both('washLine_1', lambda: washing(2401, 1), .05, None); both('washLine_2', lambda: washing(2421, 2), .05, None)
# --- a bench round a great tree: seven seats of split log on stubs, one side left open to step in
def ringbench(seed, r_=1.32, n=8):
    L = []
    for i in range(n - 1):
        a, b = (i + .04) / n * 6.2832 + .39, (i + .96) / n * 6.2832 + .39; p = [V(math.cos(q) * r_, math.sin(q) * r_, .43) for q in (a, b)]; m = (p[0] + p[1]) / 2; o = unit(m * V(1, 1, 0)); L += [bars([p[0] + o * d for d in (-.10, .11)], [p[1] + o * d for d in (-.10, .11)], .20, .075, Z_, OAKG, seed + i * 3, 4, ch=.02)]; L += [log((q * V(1, 1, 0) + V(0, 0, -.1)), (q * V(1, 1, 0) + V(0, 0, .40)), .085, .08, '#7d6a50', seed + i * 5 + j, 9, 2) for j, q in enumerate((lerp(p[0], p[1], .16), lerp(p[0], p[1], .84)))]
    return L
both('treeBench_1', lambda: ringbench(2501), .06, None)
# --- posts at the way into a village: a man's height and half again, hewn, carved and painted, one on each side
def waypost(seed, kind):
    w = .30; L = [bar((0, 0, -.5), (0, 0, 2.30), w, w, (0, -1, 0), TIMB['brown'], seed, 7, ch=.045, wob=.010)]; R = rs(seed)
    for z, h, c in ((.62, .06, '#5c4a38'), (1.30, .07, '#8e3b2a'), (1.42, .035, '#c4a45c'), (2.06, .10, '#8e3b2a'), (2.18, .045, '#c4a45c')): L.append(bar((0, 0, z), (0, 0, z + h), w + .05, w + .05, (0, -1, 0), [c], seed + int(z * 10), 1, ch=.012, grain=1))
    if not far_():          # a band that winds over and under itself on each side, cut into the wood
        for k in range(4):
            a = k * math.pi / 2; ca, sa = math.cos(a), math.sin(a); t = np.linspace(0, 1, 25)
            for s_ in (1, -1): x = .085 * np.sin(t * math.pi * 4) * s_; d = w / 2 + .010 + .008 * np.cos(t * math.pi * 4) * s_; q = tube(np.stack([x * ca - (-d) * sa, x * sa + (-d) * ca, 1.50 + t * .54], 1), np.full(25, .017), 5); q.normals(); q.c = np.tile(hx('#c4a45c' if s_ > 0 else '#a58a58'), (len(q.p), 1)) * (.8 + .3 * noise(q.p[:, 0] * 30, q.p[:, 2] * 30))[:, None]; L.append(q)
    if kind == 1: L.append(lt([(.16, 2.30), (.20, 2.36), (.17, 2.42), (.11, 2.45), (.165, 2.53), (.175, 2.63), (.12, 2.76), (.04, 2.86), (.004, 2.90)], 14, TIMB['brown'][1], (0, 0, 0), .02, seed, .4))
    else: L += plate(np.array(HORSE) * .78 + np.array([-.14, 2.46]), .15, TIMB['brown'][0], V(0, 0, 0), seed, edge='#8e3b2a')
    return L
both('wayPost_1', lambda: waypost(2601, 1), .06, None); both('wayPost_2', lambda: waypost(2603, 2), .06, None)
O.save()
