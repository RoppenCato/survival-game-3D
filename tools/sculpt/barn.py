"""blender -b --factory-startup -P tools/sculpt/barn.py -- <work>/barn : what the smithy, the byres and the stores lacked (Bruce, 2026-12-28), with Murray, AD's kit.
Things stand on the ground, z 0. What hangs on a wall has the wall at y 0 and faces minus y; what lies on a bench or a beam has its foot at z 0.
Then:  python tools/sculpt/pieces_glb.py <work>/barn assets/models/pieces ; to_shapes.gd to assets/models/shapes ; python tools/sculpt/new_shapes.py"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ch1kit import *

OUT_ = Set(sys.argv[sys.argv.index('--') + 1])
TAU = 2 * math.pi
IRON_ = hx('#4b4d50')
DULL = hx('#5d5a55')
RUST = hx('#6b4a36')
CORD_ = '#a98a5c'


def add(name, make, k=.5, ground=0, far=.28, vox=None):
    if not want(name): return
    s = join(make())
    if s.n is None: s.normals()
    OUT_.put(name, s, int(len(s.f) * far), vox, k, ground)


def iron(points, radii, sides=6, seg=14, tint=IRON_, hot=0.0):
    """a forged rod: dark scale, worn brighter here and there"""
    def paint(t, a, p):
        n = noise(p[:, 0] * 40, p[:, 1] * 40, p[:, 2] * 40)
        return tint * (.72 + .60 * n)[:, None]
    return tube([V(*p) for p in points], radii, sides, seg, paint, cap=True)


# ---------------------------------------------------------------- the smithy

def tool_rail():
    """a rail of wood on the wall with tongs, hammers, a chisel and a pair of shears hung in a row, each on its nail"""
    L = [board((-.68, -.035, 0), (.68, -.035, 0), .085, .035, up=(0, -1, 0), c=DARK, seed=3)]
    for x in (-.52, .52): L.append(iron([(x, 0, 0), (x, -.075, 0)], [.010, .013], 6, 3))
    def nail(x): L.append(iron([(x, -.04, .012), (x, -.085, .020)], [.006, .006], 5, 3))
    for x, size in ((-.56, 1.0), (-.36, .84), (-.17, .92)):          # tongs: two reins from one rivet, the jaws under it
        nail(x)
        for side in (-1, 1):
            L.append(iron([(x + side * .012, -.068, .030), (x + side * .030 * size, -.068, -.12 * size), (x + side * .012, -.068, -.33 * size), (x - side * .024 * size, -.070, -.42 * size), (x - side * .008, -.070, -.50 * size)], [.0065, .0065, .0085, .010, .007], 6, 18))
        L.append(ball((x, -.074, -.335 * size), (.014, .010, .014), 3, DULL, 8, 5, .05, 0))
    for x, length, head in ((.06, .30, .052), (.24, .36, .070)):      # two hammers, head up
        nail(x - .02)
        L.append(log((x, -.075, .050), (x + .006, -.075, .050 - length), .0125, .0145, c=hx('#9a7348'), seed=int(x * 100), sides=8))
        L.append(board((x - head, -.075, .045), (x + head * .8, -.075, .045), head * .62, head * .58, up=(0, -1, 0), c=['#55575a'], seed=int(x * 90) + 2, end='#77797c', crack=0, taper=.86))
    nail(.42)                                                          # shears, one bow of iron
    for side in (-1, 1): L.append(iron([(.42, -.068, .024), (.42 + side * .030, -.068, -.010), (.42 + side * .024, -.068, -.10), (.42 - side * .004, -.068, -.27)], [.005, .006, .008, .003], 5, 16))
    nail(.57)                                                          # a leather apron on the last nail
    n, m = 12, 9
    P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3))
    for i, u in enumerate(np.linspace(0, 1, m)):
        for j, x in enumerate(np.linspace(-1, 1, n)):
            wide = lerp(.035, .19, ss(0, .45, u))
            P[i, j] = (.58 + x * wide, -.050 - .028 * math.cos(x * 5 + u * 2) * u, .02 - .72 * u)
            C[i, j] = lerp(hx('#6d4a30'), hx('#8b6340'), noise(x * 3, u * 5, 1)) * (1 - .4 * ss(.4, .8, noise(x * 2 + 5, u * 3, 4)))
    return L + [sheet(P, C, .006)]


def iron_bars():
    """currency bars tied in a bundle, and two blooms as they came from the furnace"""
    L = []
    r = np.random.RandomState(4)
    for i in range(9):
        y, z = (i % 5 - 2) * .036 + (i // 5) * .018, .014 + (i // 5) * .025
        a = r.uniform(-.02, .02)
        L.append(iron([(-.34 + r.uniform(-.04, .04), y + a, z), (0, y, z), (.30 + r.uniform(-.04, .04), y - a, z), (.38 + r.uniform(-.03, .03), y - a, z)], [.013, .014, .012, .019], 4, 8, lerp(IRON_, RUST, r.uniform(0, .5))))
    for x in (-.15, .16): L.append(cord([(x + .004 * math.sin(k), math.cos(k / 12 * TAU) * .100, .030 + math.sin(k / 12 * TAU) * .036) for k in range(13)], .006))
    for c, s, k in (((.10, .24, .055), (.105, .085, .058), 5), ((-.12, .26, .045), (.080, .075, .048), 9)):
        b = ball(c, s, k, RUST, 14, 9, .34, 0)
        n = noise(b.p[:, 0] * 30, b.p[:, 1] * 30, b.p[:, 2] * 30)
        b.c = lerp(hx('#33302e'), hx('#7a5239'), n[:, None])
        L.append(b)
    return L


def mould():
    """a soapstone mould such as one was found in Jutland: it casts the hammer and the cross side by side; one of each lies beside it, just out of the stone"""
    stone = hx('#8d9088')
    block = board((-.115, 0, .025), (.115, 0, .025), .105, .050, c=['#8d9088'], seed=5, end='#8d9088', crack=0, wear=.5)
    L = [block]
    dark, silver = hx('#3d3f3c'), hx('#cfd2d2')
    def flat(x0, x1, y0, y1, z, c, high=.004): return board(((x0 + x1) / 2, y0, z), ((x0 + x1) / 2, y1, z), x1 - x0, high, c=['#ffffff'], seed=2, crack=0, wear=0, seg=1), c
    def paint(s, c): s.c = np.broadcast_to(c, s.p.shape).copy() * (.86 + .2 * noise(s.p[:, 0] * 90, s.p[:, 1] * 90, 3))[:, None]; return s
    def hammer(x, y, z, c, k=1.0): return [paint(*flat(x - .006 * k, x + .006 * k, y - .032 * k, y + .012 * k, z, c)), paint(*flat(x - .021 * k, x + .021 * k, y + .010 * k, y + .028 * k, z, c))]
    def cross(x, y, z, c, k=1.0): return [paint(*flat(x - .006 * k, x + .006 * k, y - .032 * k, y + .030 * k, z, c)), paint(*flat(x - .020 * k, x + .020 * k, y - .014 * k, y - .002 * k, z, c))]
    L += cross(-.070, 0, .0495, dark) + hammer(0, 0, .0495, dark) + cross(.070, 0, .0495, dark)
    for x in (-.070, 0, .070): L.append(paint(*flat(x - .003, x + .003, -.052, -.030, .0496, dark)))
    turn = rot(0, 0, .5)
    for s in hammer(0, 0, .003, silver, 1.05): s.p = s.p @ turn.T + V(-.015, -.10, 0); L.append(s)
    turn = rot(0, 0, -.7)
    for s in cross(0, 0, .003, silver, 1.05): s.p = s.p @ turn.T + V(.075, -.095, 0); L.append(s)
    return L


def grindstone():
    """a round of sandstone on an iron pin between two posts, a trough of water under it, a crank"""
    L = []
    for x in (-.17, .17):
        L.append(board((x, -.02, 0), (x, -.02, .62), .10, .05, up=(1, 0, 0), c=PL, seed=int(x * 100) + 40))
        L.append(board((x, -.36, .03), (x, .36, .03), .09, .07, c=DARK, seed=int(x * 100) + 60))
    for y in (-.20, .20): L.append(board((-.15, y, .20), (.15, y, .20), .16, .028, up=(0, 1, 0), c=GREY, seed=int(y * 50) + 30))
    L.append(board((0, -.20, .13), (0, .20, .13), .28, .025, c=GREY, seed=8))
    prof = [(.02, -.042), (.25, -.045), (.268, -.036), (.270, .036), (.25, .045), (.02, .042)]
    wheel = lathe(prof, 30, lambda A, z, i: lerp(hx('#a39a86'), hx('#c0b59c'), noise(np.cos(A) * 6, np.sin(A) * 6, z * 30)[:, None]))
    wheel.p = wheel.p @ rot(0, math.pi / 2, 0).T + V(0, -.02, .52)
    wheel.normals()
    L += [wheel, iron([(-.23, -.02, .52), (.25, -.02, .52)], [.014], 7, 4), iron([(.25, -.02, .52), (.255, .06, .60), (.255, .10, .64)], [.012, .011, .012], 6, 8), log((.25, .10, .64), (.38, .10, .64), .016, .018, c=hx('#9a7348'), seed=3, sides=8)]
    water = disc((0, 0, .245), (0, 0, 1), .13, 1, '#3f5a60')
    water.p[:, 1] = water.p[:, 1] * 1.4
    water.c = np.broadcast_to(hx('#46636a'), water.p.shape).copy()
    return L + [water]


# ---------------------------------------------------------------- the byre

def stall_side():
    """between two cows: a tall post and a low one, three boards that fall away between them, worn pale along the top where necks have rubbed; an iron ring with a tether"""
    L = [log((0, .95, 0), (0, .95, 1.55), .085, .075, c=hx('#7d6246'), seed=5, peel=.5), log((0, -.95, 0), (0, -.95, .92), .080, .078, c=hx('#7d6246'), seed=9, peel=.5)]
    for i, (a, b) in enumerate(((.24, .22), (.58, .50), (.98, .78))):
        s = board((0, .93, a), (0, -.93, b), .30, .042, up=(1, 0, 0), c=PL if i % 2 else GREY, seed=20 + i, dirt=.35)
        if i == 2: s.c = lerp(s.c, hx('#cbb089'), (ss(.10, .16, s.p[:, 2] - lerp(.78, .98, (s.p[:, 1] + .93) / 1.86)) * .6)[:, None])
        L.append(s)
    L.append(tube([V(.09, .90 + math.cos(k / 14 * TAU) * .045, .86 + math.sin(k / 14 * TAU) * .045) for k in range(15)], [.007], 6, 28, IRON_))
    return L + [cord([(.10, .90, .82), (.15, .84, .55), (.13, .70, .22), (.20, .55, .03), (.34, .62, .02), (.30, .80, .02)], .011)]


def hay_heap():
    """hay forked off the load: a loose mound, straws standing out of it"""
    r = np.random.RandomState(6)
    m = ball((0, 0, 0), (1.0, .70, .62), 8, hx('#a8924a'), 26, 14, .30, 0)
    m.p[:, 2] = np.maximum(m.p[:, 2], -.02)
    n = noise(m.p[:, 0] * 14, m.p[:, 1] * 14, m.p[:, 2] * 22)
    m.c = lerp(hx('#75622f'), hx('#b9a354'), n[:, None])
    k = 1500
    i = r.randint(len(m.p), size=k)
    P = m.p[i] + r.normal(0, .05, (k, 3)) * [1, 1, .3]
    P[:, 2] = np.maximum(P[:, 2], .01)
    out = unit_rows(m.p[i] * [1, 1.8, 1.2])
    D = unit_rows(np.cross(out, r.normal(size=(k, 3))) + out * .28)
    return [m, straws(P, D, out, .24, .017, 3, ['#c9b45f', '#b39f4e', '#d8c777', '#9c9a4c'])]


def unit_rows(v): return v / (np.linalg.norm(v, axis=1, keepdims=True) + 1e-9)


def swallow_nest():
    """a cup of mud under a beam, straws in it, and three that wait for their mother"""
    r = np.random.RandomState(2)
    prof = [(.002, -.085), (.035, -.080), (.062, -.055), (.078, -.020), (.080, .004), (.072, .008), (.060, -.008), (.030, -.020), (.002, -.022)]
    cup = lathe(prof, 26, lambda A, z, i: lerp(hx('#6d5a45'), hx('#a08a6c'), noise(np.cos(A) * 9, np.sin(A) * 9, z * 160)[:, None]), bump=lambda A, z: .16 * (noise(np.cos(A) * 11, np.sin(A) * 11, z * 150) - .5))
    L = [cup]
    a = r.uniform(0, TAU, 60)
    P = np.stack([np.cos(a) * .07, np.sin(a) * .07, r.uniform(-.05, .008, 60)], 1)
    L.append(straws(P, unit_rows(np.stack([-np.sin(a), np.cos(a), r.normal(0, .5, 60)], 1)), unit_rows(P + 1e-6), .055, .005, 5))
    for x, y, t in ((-.034, -.012, -.35), (.004, -.030, .05), (.038, -.008, .4)):
        L.append(ball((x, y, .012), (.021, .021, .024), 3, hx('#2f3a52'), 10, 7, .04, 0))
        L.append(ball((x, y - .008, .003), (.017, .017, .017), 4, hx('#c9a183'), 9, 6, .04, 0))
        for lift_ in (-1, 1):      # the beak wide open, yellow at the edge
            tip = V(x + math.sin(t) * .030, y - .030, .026 + lift_ * .011)
            L.append(tube([V(x + math.sin(t) * .010, y - .012, .018 + lift_ * .003), tip], [.011, .0015], 7, 4, hx('#e3b23c')))
        L.append(ball((x + math.sin(t) * .012, y - .018, .019), (.007, .006, .006), 5, hx('#c4573f'), 7, 5, 0, 0))
    return L


def eggs():
    """where a hen lays away: a hollow in straw, four eggs and a brown feather"""
    r = np.random.RandomState(3)
    k = 260
    a = r.uniform(0, TAU, k)
    d = r.uniform(.06, .17, k)
    P = np.stack([np.cos(a) * d, np.sin(a) * d, .012 + .045 * ss(.05, .12, d) * r.uniform(.4, 1, k)], 1)
    L = [straws(P, unit_rows(np.stack([-np.sin(a), np.cos(a), r.normal(0, .15, k)], 1)), np.tile(Z_, (k, 1)), .14, .009, 7)]
    for x, y, t in ((-.030, .012, 0), (.026, .024, 1), (.006, -.030, 2), (.050, -.018, 3)): L.append(ball((x, y, .032), (.022, .029, .021), t, lerp(hx('#e9dcc4'), hx('#c99a72'), t % 2 * .7), 12, 9, .02, 0))
    f = lock([V(.10, .05, .055), V(.135, .085, .066), V(.165, .13, .060)], [.004, .016, .002], [.0010, .0010], Z_, 8, .2, 6)
    f.c = np.broadcast_to(hx('#7a4a2c'), f.p.shape).copy()
    return L + [f]


# ---------------------------------------------------------------- the stores

def cheeses():
    """four round cheeses on a board, one cut into"""
    L = [board((-.44, 0, .014), (.44, 0, .014), .26, .028, c=GREY, seed=4)]
    def rind(A, z, i): return lerp(hx('#b98f45'), hx('#dcb965'), noise(np.cos(A) * 5, np.sin(A) * 5, z * 50)[:, None])
    for x, z, r_, h in ((-.30, .028, .105, .075), (-.30, .103, .095, .065), (-.06, .028, .110, .080)):
        c = lathe([(.001, 0), (r_ * .93, 0), (r_, h * .25), (r_, h * .75), (r_ * .93, h), (.001, h)], 24, rind)
        c.p += V(x, 0, z)
        L.append(c)
    n = 19
    A = np.linspace(.35, TAU - .75, n)                                 # the cut one: a wedge is gone, pale inside
    rim = lambda q, z: np.stack([np.cos(A) * q + .20, np.sin(A) * q, np.full(n, z)], 1)
    P = np.concatenate([rim(.108, .028), rim(.108, .106), [[.20, 0, .028], [.20, 0, .106]]])
    a, b = np.arange(n - 1), np.arange(1, n)
    f = np.concatenate([np.stack([a, b, b + n], 1), np.stack([a, b + n, a + n], 1), np.stack([a + n, b + n, a * 0 + 2 * n + 1], 1), [[2 * n, 0, n], [2 * n, n, 2 * n + 1], [n - 1, 2 * n, 2 * n + 1], [n - 1, 2 * n + 1, 2 * n - 1]]])
    P = P[f].reshape(-1, 3)
    s = Skin(P, np.arange(len(P)).reshape(-1, 3))
    s.normals()
    inside = np.arange(len(P)) >= (n - 1) * 9
    s.c = np.where(inside[:, None], hx('#efdca0'), rind(np.arctan2(P[:, 1], P[:, 0] - .2), P[:, 2], 0))
    s.w[:] = 0
    return L + [s]


def grain_bin():
    """an open bin of barley with a scoop in it"""
    r = np.random.RandomState(9)
    L = []
    for z in (.10, .29, .48):
        for y in (-.27, .27): L.append(board((-.46, y, z), (.46, y, z), .185, .030, up=(0, 1, 0), c=PL, seed=int(z * 100 + y * 10)))
        for x in (-.445, .445): L.append(board((x, -.26, z), (x, .26, z), .185, .030, up=(1, 0, 0), c=PL, seed=int(z * 100 + x * 10) + 7))
    for x in (-.45, .45):
        for y in (-.28, .28): L.append(board((x, y, 0), (x, y, .60), .06, .05, up=(1, 0, 0), c=DARK, seed=int(x * 20 + y * 30) + 50))
    n, m = 22, 14
    P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3))
    for i, y in enumerate(np.linspace(-.255, .255, m)):
        for j, x in enumerate(np.linspace(-.43, .43, n)):
            P[i, j] = (x, y, .455 + .055 * math.exp(-((x + .1) / .25) ** 2 - (y / .2) ** 2) + .012 * noise(x * 22, y * 22, 1))
            C[i, j] = lerp(hx('#a98440'), hx('#dcbc6e'), noise(x * 70, y * 70, 2))
    L.append(sheet(P, C, .01))
    k = 900
    x, y = r.uniform(-.42, .42, k), r.uniform(-.25, .25, k)
    z = .462 + .055 * np.exp(-((x + .1) / .25) ** 2 - (y / .2) ** 2)
    L.append(straws(np.stack([x, y, z], 1), unit_rows(r.normal(0, 1, (k, 3)) * [1, 1, .25]), np.tile(Z_, (k, 1)), .018, .009, 11, ['#e6c977', '#c79f4c', '#b98f45']))
    L += [log((.20, -.10, .53), (.36, -.22, .64), .014, .016, c=hx('#8a653f'), seed=2, sides=8), ball((.15, -.06, .505), (.070, .055, .030), 2, hx('#94703f'), 14, 8, .04, 0)]
    return L


def mouse():
    """it sits up with a grain in its paws"""
    fur, ear, o = hx('#8b7259'), hx('#cf9f8a'), V(0, 0, 0)
    L = [ball(o + V(0, 0, .026), (.022, .026, .032), 3, fur, 12, 9, .05, 0), ball(o + V(0, -.018, .062), (.014, .020, .015), 4, fur, 11, 8, .04, 0), ball(o + V(0, -.039, .058), (.0035, .0035, .003), 1, hx('#4a3430'), 6, 4, 0, 0), ball(o + V(0, -.028, .034), (.006, .005, .008), 1, hx('#e6c977'), 7, 5, 0, 0)]
    for side in (-1, 1):
        L += [ball(o + V(side * .013, -.008, .077), (.011, .004, .012), 2, ear, 9, 6, 0, 0), ball(o + V(side * .0095, -.031, .066), (.0032, .0032, .0032), 2, hx('#141210'), 6, 5, 0, 0), ball(o + V(side * .009, -.027, .036), (.005, .009, .004), 2, ear, 6, 4, 0, 0)]
    return L + [tube([o + V(.01, .02, .008), o + V(.04, .045, .006), o + V(.085, .035, .012), o + V(.115, .055, .006)], [.0035, .003, .002, .001], 6, 14, ear)]


def hide_frame():
    """a deer's hide laced into a frame of poles to dry; it leans on a wall"""
    L = []
    for x in (-.62, .62): L.append(log((x, 0, 0), (x * .97, 0, 1.75), .032, .026, c=hx('#7a5f44'), seed=int(x * 10) + 20, sides=8, peel=.6))
    for z in (.18, 1.60): L.append(log((-.74, -.02, z), (.74, -.02, z + .02), .028, .026, c=hx('#7a5f44'), seed=int(z * 10) + 5, sides=8, peel=.6))
    n, m = 30, 34
    P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3))
    def half(v):      # how wide it is at that height: legs at both ends, the waist between
        return .30 + .16 * math.exp(-((v - .13) / .09) ** 2) + .15 * math.exp(-((v - .86) / .09) ** 2) - .13 * ss(.93, 1, v) - .12 * ss(.06, 0, v)
    for i, v in enumerate(np.linspace(0, 1, m)):
        for j, x in enumerate(np.linspace(-1, 1, n)):
            edge = 1 + .035 * math.sin(v * 40) * (abs(x) > .9)
            P[i, j] = (x * half(v) * edge, -.02 + .012 * noise(x * 3, v * 4, 1), .30 + 1.18 * v)
            spine = math.exp(-(x / .16) ** 2)
            C[i, j] = lerp(hx('#d9c09a'), hx('#b88f63'), noise(x * 4 + 3, v * 6, 2)) * (1 - .22 * spine)
            C[i, j] = lerp(C[i, j], hx('#8a5a40'), ss(.62, .80, noise(x * 5 + 9, v * 5, 7)) * .35)
    L.append(sheet(P, C, .006))
    for v in np.linspace(.03, .97, 9):
        for side in (-1, 1): L.append(cord([(side * half(v), -.02, .30 + 1.18 * v), (side * .60, -.045, .30 + 1.18 * v + .02)], .0035))
    for x in np.linspace(-.34, .34, 6):
        L.append(cord([(x * .8, -.02, 1.47), (x, -.045, 1.60)], .0035))
        L.append(cord([(x * .8, -.02, .31), (x, -.045, .19)], .0035))
    return L


def ivory():
    """a walrus' tusks still in the bone of the snout, as they came south from the far north to be sold"""
    f = Field((-.16, -.14, -.02), (.16, .16, .20), .0075)
    f.ell((0, .02, .10), (.095, .090, .065), .02)
    f.ell((0, -.05, .085), (.085, .060, .055), .03)
    for side in (-1, 1): f.ell((side * .052, -.075, .070), (.034, .034, .045), .02)
    f.push(lambda X, Y, Z: .010 * (noise(X * 30, Y * 30, Z * 30) - .5))
    s = f.mesh(2600)
    s.normals()
    n = noise(s.p[:, 0] * 40, s.p[:, 1] * 40, s.p[:, 2] * 40)
    s.c = lerp(hx('#a8977a'), hx('#d8cbae'), n[:, None])
    L = [s]
    for side in (-1, 1):
        def tone(t, a, p): return lerp(hx('#d9c69c'), hx('#f1e8d2'), ss(.1, .8, t)[:, None]) * (.9 + .16 * noise(a * 2, t * 6, side))[:, None]
        L.append(tube([V(side * .052, -.075, .085), V(side * .062, -.135, .050), V(side * .070, -.26, .030), V(side * .062, -.40, .034), V(side * .046, -.50, .050)], [.024, .024, .021, .015, .003], 10, 20, tone, cap=True))
    return L


def toy_ship():
    """a child's ship: a piece of bark, a twig for a mast and a birch leaf for a sail; four beechnuts for a crew"""
    n, m = 17, 9
    P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3))
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, x in enumerate(np.linspace(-1, 1, m)):
            w = .042 * (1 - abs(u) ** 2.6) + .002
            P[i, j] = (u * .15, x * w, .010 + .030 * x * x + .045 * abs(u) ** 3)
            C[i, j] = lerp(hx('#6d4d36'), hx('#a5754e'), noise(u * 5, x * 5, 1))
    L = [sheet(P, C, .008), log((0, 0, .010), (.004, 0, .185), .0040, .0028, c=hx('#6a5038'), seed=2, sides=6)]
    k = 9
    P, C = np.zeros((k, k, 3)), np.zeros((k, k, 3))
    for i, v in enumerate(np.linspace(0, 1, k)):
        for j, x in enumerate(np.linspace(-1, 1, k)):
            w = .052 * math.sin(math.pi * min(1, .12 + v * .95)) ** .8 + .001
            P[i, j] = (.012 + .020 * math.sin(v * math.pi), x * w, .060 + .105 * v)
            C[i, j] = lerp(hx('#c9b23f'), hx('#8fa345'), noise(x * 2, v * 3, 3)) * (.8 if abs(x) < .12 or (v * 6 + abs(x) * 2) % 1 < .16 else 1)
    L.append(sheet(P, C, .002))
    for x in (-.085, -.045, .045, .085): L.append(ball((x, 0, .024), (.009, .009, .012), int(x * 100), hx('#7a4a2a'), 7, 5, .1, 0))
    return L


add('toolRail', tool_rail, ground=None)
add('ironBars', iron_bars)
add('mould', mould, k=.3, far=.6)
add('grindstone', grindstone)
add('stallSide', stall_side)
add('hayHeap', hay_heap, far=.35)
add('swallowNest', swallow_nest, ground=None, k=.4)
add('eggs', eggs, k=.4)
add('cheeses', cheeses)
add('grainBin', grain_bin)
add('mouse', mouse, k=.3, far=.4)
add('hideFrame', hide_frame)
add('ivory', ivory, far=.4)
add('toyShip', toy_ship, k=.3, far=.5)
OUT_.save()
