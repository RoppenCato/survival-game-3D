"""blender -b --factory-startup -P tools/sculpt/dishes.py -- <work>/dishes : the two dishes a quest teaches him (Robin, 2026-12-29: "Reward: New cooking recipe"): a cut of venison roasted in angelica leaves on a slice
of a birch, and a reindeer stew in a carved bowl. They stand on the ground, their face toward -y. ONLY=a,b makes only those."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
G = borrow('ch1gear', KIT, ['H', 'nz', 'lathed', 'bagged', 'iron'])
O = Set(sys.argv[sys.argv.index('--') + 1])
def add(name, make, far=.24):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(160, int(len(s.f) * far)), k=.55, ground=None)
def ball(c, r, col, sq=1., n=14): return lathe([(.0005, -r * sq)] + [(r * math.sin(a), -r * sq * math.cos(a)) for a in np.linspace(.35, 2.79, 7)] + [(.0005, r * sq)], n, col, c)
def lump(c, r, col, dark, seed, sq=(1, 1, 1), yaw=0., n=16, m=26, rough=.12):
    """a piece of meat, a mushroom's cap: a round thing pressed and uneven"""
    P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); A = np.arange(m) / m * 6.283185; cs, sn = math.cos(yaw), math.sin(yaw)
    for i, t in enumerate(np.linspace(.02, math.pi - .02, n)):
        d = np.stack([math.sin(t) * np.cos(A), math.sin(t) * np.sin(A), np.full(m, -math.cos(t))], 1); k = noise(d[:, 0] * 2.1 + seed, d[:, 1] * 2.1, d[:, 2] * 2.1 + seed) - .5; q = d * (r * (1 + rough * 2 * k))[:, None] * sq
        P[i] = np.stack([q[:, 0] * cs - q[:, 1] * sn + c[0], q[:, 0] * sn + q[:, 1] * cs + c[1], q[:, 2] + c[2]], 1); g = noise(d[:, 0] * 7 + seed, d[:, 1] * 7, d[:, 2] * 7)
        C[i] = lerp(hx(dark), hx(col), np.clip(.25 + .75 * g + .22 * d[:, 2], 0, 1)[:, None])
    return loft(P, C, -Z_, Z_, hx(dark))
def leaf(a, b, wide, lift_, col, seed):
    """from a to b, bent over what it lies on"""
    a, b = np.array(a, float), np.array(b, float); w = b - a; L = np.linalg.norm(w); w /= L; side = np.cross(w, [0, 0, 1.]); n, m = 13, 7; rows = []
    for v in np.linspace(-1, 1, m):
        row = []
        for u in np.linspace(0, 1, n):
            b_ = wide * math.sin(min(1., u * 1.04) ** .75 * math.pi) ** .85 * (1 + .10 * math.sin(u * 42) * abs(v)); row.append(V(*(a + w * L * u + side * v * b_ + [0, 0, lift_ * math.sin(u * math.pi) + .006 * abs(v) + .0015 * math.sin(u * 30 + seed)])))
        rows.append(row)
    C = np.array([[lerp(hx(col), hx('#a9c06a'), np.clip(.75 * (1 - abs(v)) ** 6 + .30 * noise(np.array([u * 6.]), np.array([v * 3. + seed]), np.array([0.]))[0], 0, 1)) for u in np.linspace(0, 1, n)] for v in np.linspace(-1, 1, m)])
    return sheet(np.array(rows), C)
def bowl(R, h, wood, dark):
    k = lathe([(.0005, 0), (R * .52, .000), (R * .56, .006), (R * .84, h * .42), (R * .99, h * .86), (R, h), (R * .97, h * 1.02), (R * .90, h * .98), (R * .74, h * .46), (R * .40, h * .16), (.0005, h * .13)], 44, wood, (0, 0, 0))
    g = noise(k.p[:, 0] * 14, k.p[:, 1] * 14, k.p[:, 2] * 110); k.c[:] = lerp(hx(dark), hx(wood), np.clip(.20 + .95 * g, 0, 1)[:, None]); return k

def leafroast():
    s = []; b = lathe([(.0005, 0), (.150, 0), (.156, .006), (.156, .020), (.150, .026), (.0005, .027)], 48, '#c79a61', (0, 0, 0)); r = np.hypot(b.p[:, 0], b.p[:, 1])
    ring = .5 + .5 * np.sin(r * 300 + 2.4 * noise(b.p[:, 0] * 9, b.p[:, 1] * 9, b.p[:, 2] * 0)); b.c[:] = np.where((r > .1505)[:, None], lerp(hx('#4b3d31'), hx('#cfc6b4'), np.clip(noise(b.p[:, 0] * 40, b.p[:, 1] * 40, b.p[:, 2] * 260) * 1.3 - .1, 0, 1)[:, None]), lerp(hx('#b98a52'), hx('#dcb77f'), ring[:, None])); s.append(b)
    s += [leaf((.03, .02, .030), (math.cos(a) * .150, math.sin(a) * .128, .033), .030, .012, c, i) for i, (a, c) in enumerate([(.3, '#4d7a35'), (1.2, '#5b8a3c'), (2.2, '#41692e'), (3.2, '#5b8a3c'), (4.1, '#4d7a35'), (5.2, '#62913f')])]
    s.append(lump((-.012, .004, .068), .062, '#8a4a22', '#4a2210', 3., (1.36, .98, .70), .18, 20, 34, .07))
    s += [cord([(x + .012 * math.sin(k * .9), math.cos(k / 11 * 3.1416) * .064, .066 + math.sin(k / 11 * 3.1416) * (.047 - abs(x) * .16)) for k in range(12)], .0030, '#d9c38c') for x in (-.046, .000, .044)]
    s += [leaf((-.076, -.006, .086), (.004, .012, .116), .026, .010, '#5b8a3c', 7), leaf((.012, -.022, .112), (.080, .010, .080), .024, .010, '#4d7a35', 9), leaf((-.030, .040, .102), (.040, .050, .098), .020, .008, '#6a9a45', 11)]
    s += [log((.064, -.004, .070), (.130, -.018, .082), .0105, .0095, '#e9dcc0', 10, 6, 4, .02), ball((.134, -.026, .087), .0145, '#efe5cd', .9), ball((.135, -.010, .084), .0135, '#efe5cd', .9)]
    s += [ball((x, y, .030 + r * .7), r, '#b3292d') for x, y, r in ((-.098, -.082, .0105), (-.078, -.096, .0095), (-.112, -.060, .0090), (-.088, -.070, .0085))]
    return s
def reindeerstew():
    R, h = .150, .098; s = [bowl(R, h, '#b0793f', '#6f4420')]; sx = 1
    for sx in (-1, 1): s += [cord([(sx * (R - .006), -.034, h * .90), (sx * (R + .026), -.026, h * .97), (sx * (R + .034), 0, h * .99), (sx * (R + .026), .026, h * .97), (sx * (R - .006), .034, h * .90)], .0085, '#96622f')]
    top = lathe([(R * .895, h * .800), (R * .60, h * .812), (.0005, h * .815)], 40, '#6b3a1c', (0, 0, 0)); g = noise(top.p[:, 0] * 26, top.p[:, 1] * 26, top.p[:, 2] * 0); top.c[:] = lerp(hx('#5c2f16'), hx('#96602c'), np.clip(g * 1.2 - .1, 0, 1)[:, None]); s.append(top)
    z = h * .82; meat = [(-.062, -.036, .029, .4), (.022, -.068, .027, 1.3), (.070, .002, .030, 2.2), (-.012, .026, .031, .1), (-.074, .040, .024, 2.8), (.036, .068, .026, .9)]
    s += [lump((x, y, z + .004), r, '#7d4122', '#43200f', i * 1.7, (1.16, .92, .70), a, 12, 20, .10) for i, (x, y, r, a) in enumerate(meat)]
    for x, y, a in ((-.022, -.040, .5), (.036, .018, 2.6), (-.046, .078, 1.4), (.078, -.050, 3.6)):      # mushrooms, cut through
        c, d = math.cos(a), math.sin(a); s += [lump((x, y, z + .013), .0185, '#eadcc0', '#b79c74', a, (1.15, .86, .46), a, 10, 18, .05), log((x, y, z + .010), (x + c * .030, y + d * .030, z + .007), .0066, .0078, '#efe4cb', 8, 5, 4, .02)]
    s += [leaf((x, y, z + .016), (x + math.cos(a) * .034, y + math.sin(a) * .034, z + .020), .0075, .004, '#5f8f3c', i) for i, (x, y, a) in enumerate([(-.004, -.006, .5), (-.086, .000, 1.9), (.050, -.034, 5.4), (.000, .092, 3.4)])]
    s += [log((.030, .030, z + .010), (.150, .118, h + .078), .0062, .0088, '#c79a5f', 8, 8, 4, .02), lump((.024, .025, z + .006), .020, '#c79a5f', '#8f6532', 5., (1.3, .9, .35), .65, 10, 18, .03)]      # a spoon stands in it
    return s
add('leafRoast', leafroast); add('reindeerStew', reindeerstew)
O.save()
