"""blender -b --factory-startup -P tools/sculpt/scabbards.py -- <work>/scabbards : what a blade is worn in (Terry, QA, 2026-12-29: "Sword and long knife hang bare at his hip").
Each lies as the blade it belongs to does (arms.py, arms2.py: the grip at 0,0,0, the blade up z, its edge toward +x), so that game/src/hero.gd lays one over the other at his hip and leaves it there
empty when the blade is in his hand. -y is away from his body. Two straps go up to his belt (`belt`: where that is, by the numbers of "hip" in game/src/fig.gd). ONLY=a,b makes only those.
A core of thin wood and leather sewn round it; the mouth and the end of iron or bronze (the chapes of Birka, Haithabu and Gotland; the seax's sheath riveted along its edge)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
import wood as WD
G = borrow('ch1gear', KIT, ['lathed']); A1 = borrow('arms', KIT, ['aimed']); lathed, aimed = G.lathed, A1.aimed
O = Set(sys.argv[sys.argv.index('--') + 1]); BRONZE, IRON, SILVER, GILT = '#a5813f', '#6a6f75', '#d8dad6', '#c79a45'; N = 26; UA = np.arange(N) / N * 2 * math.pi; CU, SU = np.cos(UA), np.sin(UA)
def add(name, make, far=.26):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(220, int(len(s.f) * far)), k=.45, ground=None)
sg = lambda v, p: np.sign(v) * np.abs(v) ** p
class Case:
    """the shape of a scabbard: lo(z), hi(z) its two edges, th(z) half its thickness"""
    def __init__(s, z0, z1, lo, hi, th): s.z0, s.z1, s.lo, s.hi, s.th = z0, z1, lo, hi, th
    def ring(s, z, out=0.0, k=1.0):
        """its outline at z (a number, or one for each corner), `out` thicker"""
        z = np.broadcast_to(np.asarray(z, float), (N,)); a, b, h = (np.array([f(q) for q in z]) for f in (s.lo, s.hi, s.th)); c, w = (a + b) / 2, (b - a) / 2 * k + out; return np.stack([c + sg(CU, .92) * w, sg(SU, 1.12) * (h * k + out), z], 1)
def leather(c0, c1, seed, lines=(), z0=0):
    """thin leather drawn over wood: dark where it is handled, pale on the ridge; lines: (u, how wide) pressed in along it"""
    c0, c1 = hx(c0), hx(c1)
    def f(p, u, z, front):
        q = fbm(p[:, 0] * 46 + seed, p[:, 1] * 46, p[:, 2] * 15); c = lerp(c0, c1, ss(.30, .68, q)[:, None]) * (.80 + .30 * (1 - np.abs(u)) ** .7)[:, None]
        for a, w in lines: c = c * (1 - .46 * np.exp(-((u - a) / w) ** 2))[:, None]
        return c
    return f
def skin(K, zs, col, out=lambda z: 0.0, open_=True):
    """the body of it, from inside the mouth over its rim and down to the end"""
    P, C = [], []; dark = hx('#120c08')
    if open_:
        for z, k in ((K.z0 + .030, .80), (K.z0 + .0005, .82)): r = K.ring(z, 0, k); P.append(r); C.append(np.tile(dark, (N, 1)))
        r = K.ring(K.z0 - .0006, 0, .92); P.append(r); C.append(np.tile(hx('#3b281b'), (N, 1)))
    for z in zs: r = K.ring(z, out(z)); P.append(r); C.append(col(r, CU, r[:, 2], SU < 0))
    return loft(np.array(P), np.array(C), Z_, Z_, dark if open_ else C[0].mean(0))
def fitting(K, top, end, out, col, n=9, seal=False):
    """metal bent round it: top(u, front), end(u, front) its two borders"""
    fr = SU < 0; a, b = (np.array([f(u, q) for u, q in zip(CU, fr)]) for f in (top, end)); P, C = [], []; T = np.linspace(0, 1, n); Q = [(0, -.0006)] + [(t, out) for t in T] + ([] if seal else [(1, -.0006)])
    for t, o in Q: z = lerp(a, b, t); r = K.ring(z, o); P.append(r); C.append(col(r, CU, z, fr) * (1.0 if 0 < t < 1 else 1.12))
    m = loft(np.array(P), np.array(C), Z_, Z_, C[-1].mean(0), caps=False); return join([m, WD.cap(P[-1], None, Z_, C[-1].mean(0), 1, ((.6, 1), (.2, 1)))]) if seal else m
def metal(c, seed, pat=None, under='#2a211b', lo=.78, hi=1.18):
    c, under = hx(c), hx(under)
    def f(p, u, z, front):
        q = fbm(p[:, 0] * 90 + seed, p[:, 1] * 90, p[:, 2] * 60); r = c * lerp(lo, hi, ss(.32, .66, q))[:, None]
        if pat is not None: r = lerp(under * .9, r, np.clip(np.array([pat(a, b, d) for a, b, d in zip(u, z, front)], float), 0, 1)[:, None])
        return r
    return f
# ---------------------------------------------------------------- how it hangs: his belt as it lies beside the thing, by "hip" in fig.gd
def belt(fwd, up=0.0, off=.0):
    """a point on the outside of his belt: fwd metres forward of his middle, up above its middle, off outward from it"""
    h, f = .035 - up, fwd - .012; x, z = (.42 * h + .91 * f) / 1.0045, (.91 * h - .42 * f) / 1.0045; return V(x, .0245 - .05 * z - off + max(0, abs(fwd) - .03) * .25, z)
def collar(K, z, w, c, metal_=BRONZE, seed=1):
    """a strap drawn round it, with a small plate on its outer side"""
    r = fitting(K, lambda u, f: z - w / 2, lambda u, f: z + w / 2, .0026, leather(c, '#6d4a31', seed), 4); m = K.ring(z, .0030); o = m[int(N * .75)]; q = lock([o + V(-.0085, 0, 0), o, o + V(.0085, 0, 0)], [w * .30, w * .42, w * .30], [.0016, .0024, .0016], -Y_, 6, 0, 6).paint(hx(metal_) * 1.05); return [r, q, peg_(o + V(0, -.0015, 0), metal_)]
def peg_(p, c, r=.0028): return lathed([(r, 0), (r * .92, r * .55), (r * .1, r * .85)], 7, c, aimed(V(0, -1, 0)), tuple(p))
def strap(K, fwd, z, side, w=.0088, c='#4a2f1f', metal_=BRONZE):
    """from over his belt down to a collar's edge"""
    e = K.ring(z, .0030); i = int(np.argmax(e[:, 0] * side)); a = e[i]; t, m, u = belt(fwd, .025, -.0050), belt(fwd, .020, .0062), belt(fwd, -.022, .0062); P = [t, m, u, lerp(u, a, .55) + V(0, .001, 0), a + V(-side * .004, -.0012, 0)]
    s = lock(P, [w, w, w, w * .92, w * .80], [.0022] * 5, lambda p: V(0, -1, 0) if p[2] > u[2] - .035 else V(-.42, -.45, -.91), 14, 0, 6); s.c = hx(c) * (.78 + .40 * fbm(s.p[:, 0] * 60, s.p[:, 1] * 60, s.p[:, 2] * 40))[:, None]; b = lerp(u, a, .22) + V(0, -.0035, 0); d = unit(a - u); return [s, lock([b - d * .006, b + d * .006], [w * 1.12] * 2, [.0026] * 2, -Y_, 2, 0, 6).paint(hx(metal_) * .95)]
def hung(K, z1, z2, c='#4a2f1f', metal_=BRONZE, w=.017, f1=.045, f2=-.062, sw=.0088): return collar(K, z1, w, c, metal_, 3) + collar(K, z2, w, c, metal_, 8) + strap(K, f1, z1, 1, sw, c, metal_) + strap(K, f2, z2, -1, sw, c, metal_)

# ---------------------------------------------------------------- for swords
def sword_case(z0, z1, w0=.0350, w1=.0262, h0=.0118, h1=.0088):
    """as wide as the blade and its wood, drawing in, round at the end"""
    def hw(z): t = np.clip((z - z0) / (z1 - z0), 0, 1); e = .955; return lerp(w0, w1, t) * (math.sqrt(max(.03, 1 - ((t - e) / (1.002 - e)) ** 2)) if t > e else 1)
    return Case(z0, z1, lambda z: -hw(z), hw, lambda z: lerp(h0, h1, np.clip((z - z0) / (z1 - z0), 0, 1)) * (.45 + .55 * hw(z) / lerp(w0, w1, np.clip((z - z0) / (z1 - z0), 0, 1))))
def along(K, bands=(), n=26): return sorted(set(np.round(np.concatenate([np.linspace(K.z0 + .001, K.z1 - .045, n), np.linspace(K.z1 - .042, K.z1, 8)] + [[b - .0045, b - .002, b + .002, b + .0045] for b in bands]), 5)))
def plain():
    """a smith's: brown leather over wood, two cords under it for ribs, the mouth and the end of bare iron"""
    K = sword_case(.0610, .8720); B = (.300, .314, .560, .574); out = lambda z: .0022 * max(math.exp(-((z - b) / .0032) ** 2) for b in B)
    s = skin(K, along(K, B), leather('#4a2f1f', '#7a5236', 4, ((.0, .05), (.62, .07), (-.62, .07))), out); m = metal(IRON, 5, None, lo=.72, hi=1.25)
    return [s, fitting(K, lambda u, f: .0600, lambda u, f: .0800 + (.012 * (1 - abs(u)) ** 1.5), .0022, m, 5), fitting(K, lambda u, f: .8160 - .016 * abs(u) ** 2.2, lambda u, f: K.z1 + .0004, .0024, m, 11, True), lathed([(.0062, -.004), (.0075, .001), (.0060, .006), (.001, .0085)], 10, IRON, None, (0, 0, K.z1))] + hung(K, .1220, .2150, '#3d2719', IRON)
add('scabbard', plain)

def on_(K, a, z, out):
    """the point of its outline at the angle a, `out` above it"""
    lo, hi, h = K.lo(z), K.hi(z), K.th(z); c, s_ = math.cos(a), math.sin(a); return V((lo + hi) / 2 + sg(c, .92) * ((hi - lo) / 2 + out), sg(s_, 1.12) * (h + out), z)
def wound(K, z0, z1, pitch, r, c, per=12):
    """a thong wound about it under the leather, or over it"""
    n = int((z1 - z0) / pitch * per); return tube([on_(K, i / per * 6.2832, lerp(z0, z1, i / n), r * .25) for i in range(n + 1)], [r], 4, n, lambda t, a, p: hx(c) * (.84 + .30 * noise(p[..., 2] * 60, p[..., 0] * 50))[..., None])
def braid(K, z0, z1, half, wide, r, c, front=True, per=8, strands=2, out=0.0):
    """cords that cross and cross again down its outer side; half: metres from one crossing to the next"""
    L = []; n = int((z1 - z0) / half * per)
    for s in range(strands):
        P = []
        for i in range(n + 1):
            z = lerp(z0, z1, i / n); f = min(1, (z - z0) / half * 2, (z1 - z) / half * 2); u = wide * f * math.sin(math.pi * (z - z0) / half + s * math.pi * 2 / strands); P.append(on_(K, (-1 if front else 1) * math.acos(max(-1, min(1, u))), z, out + r * .45 + r * .45 * math.sin(math.pi * 2 * (z - z0) / half * .5 + s * math.pi)))
        L.append(tube(P, [r], 5, n, lambda t, a, p: hx(c) * (.78 + .42 * (np.sin(t * n * 2.1 + a) > 0))[..., None]))
    return L
def twined(u, z, front, p=.0125, a=.80):
    """two bands that cross and cross again, as on the bronze chapes"""
    q = math.sin(z / p); r = -q; d = min(abs(u / a - q), abs(u / a - r)); return 1.0 if d < .30 or abs(u) > .88 else 0.0
def bronzed():
    """for the wave-forged sword: near black leather, a thong wound about it under the skin, bronze at mouth and end, the end pierced"""
    K = sword_case(.0660, .9020)
    b = metal(BRONZE, 3, lo=.80, hi=1.2)
    return [skin(K, along(K), leather('#2e2320', '#5a453d', 9)), wound(K, .250, .832, .0300, .0017, '#4d3a33'), fitting(K, lambda u, f: .0650, lambda u, f: .0850 + .020 * max(0, 1 - 2.2 * abs(u)) + .006 * (abs(u) > .8), .0024, b, 6), fitting(K, lambda u, f: .8380 - .024 * max(0, 1 - 2.2 * abs(u)) - .010 * abs(u) ** 6, lambda u, f: K.z1 + .0004, .0026, b, 12, True), lathed([(.0066, -.004), (.0082, .001), (.0066, .007), (.0030, .010), (.0042, .013), (.001, .0165)], 10, BRONZE, None, (0, 0, K.z1))] + braid(K, .835, .893, .0193, .48, .0017, '#d2ac62', out=.0024) + hung(K, .1300, .2250, '#33221a', BRONZE)
add('scabbardBronze', bronzed)

def jarls():
    """the jarl's: red leather with a plait of gold cord down its middle, gilt mouth and end with silver let in"""
    K = sword_case(.0720, .9420, .0362, .0270, .0122, .0092); base = leather('#6b211d', '#93342a', 6, ((.86, .05), (-.86, .05)))
    top, end, L = metal(GILT, 3, lo=.80, hi=1.15), metal(GILT, 4, lo=.80, hi=1.15), []
    for z in (.160, .8450): L.append(fitting(K, lambda u, f, z=z: z - .0055, lambda u, f, z=z: z + .0055, .0030, metal(SILVER, 7, lambda u, q, f: 0.0 if abs(math.sin(u * 9)) < .22 else 1.0, '#24201f'), 4))
    return [skin(K, along(K), base), fitting(K, lambda u, f: .0710 - .004 * (1 - u * u), lambda u, f: .1080 + .010 * (1 - abs(u)), .0026, top, 8), fitting(K, lambda u, f: .8560 - .020 * max(0, 1 - 1.8 * abs(u)), lambda u, f: K.z1 + .0004, .0028, end, 13, True), lathed([(.0070, -.004), (.0090, .001), (.0072, .007), (.0032, .011), (.0050, .015), (.001, .020)], 12, GILT, None, (0, 0, K.z1))] + L + braid(K, .252, .836, .0365, .40, .00125, '#d3ab58') + braid(K, .850, .932, .0205, .52, .0019, SILVER, out=.0026, strands=3) + braid(K, .0750, .1060, .0155, .55, .0017, SILVER, out=.0024) + hung(K, .1330, .2300, '#4a1b17', GILT, .018)
add('scabbardJarl', jarls)

# ---------------------------------------------------------------- for knives: one piece of leather folded round the back, riveted or sewn along the edge; it takes some of the handle too
def lin_(P): X, Y = zip(*P); return lambda z: float(np.interp(z, X, Y))
def seaxed():
    """for the long knife: thick tan leather with a border pressed in and a plait of darker thong, a strip of bronze riveted along the edge, bronze at mouth and point"""
    K = Case(.0180, .5520, lin_([(.018, -.0262), (.055, -.0262), (.085, -.0245), (.380, -.0240), (.470, -.0120), (.535, .0060), (.548, .0110), (.552, .0150)]), lin_([(.018, .0275), (.060, .0300), (.100, .0350), (.480, .0350), (.530, .0320), (.547, .0270), (.552, .0215)]), lin_([(.018, .0192), (.060, .0178), (.100, .0112), (.400, .0098), (.535, .0082), (.552, .0040)]))
    b = metal(BRONZE, 3, lo=.82, hi=1.2); zs = np.linspace(.150, .500, 30); L = []
    for s in (-1, 1): q = lock([V(K.hi(z) - .0035, s * .0050, z) for z in zs], [.0052] * 30, [.0016] * 30, V(0, s, 0), 34, 0, 6); q.c = hx(BRONZE) * (.84 + .34 * noise(q.p[:, 2] * 90, q.p[:, 0] * 80))[:, None]; L.append(q)
    q = lock([V(K.hi(z) + .0016, 0, z) for z in zs], [.0064] * 30, [.0014] * 30, X_, 34, 0, 6); q.c = hx(BRONZE) * (.90 + .30 * noise(q.p[:, 2] * 90, 3.3))[:, None]; L.append(q); L += [peg_(V(K.hi(z) - .0040, -.0062, z), '#e0bb70', .0026) for z in np.arange(.160, .500, .0245)]
    return [skin(K, sorted(set(np.round(np.concatenate([np.linspace(.019, .11, 9), np.linspace(.12, .43, 14), np.linspace(.44, .552, 12)]), 5))), leather('#6e4426', '#a36d40', 3, ((-.78, .06), (.52, .06)))), fitting(K, lambda u, f: .0170, lambda u, f: .0400 + .010 * max(0, 1 - 2 * abs(u)), .0020, b, 5), fitting(K, lambda u, f: .5080 - .012 * (1 - abs(u)), lambda u, f: K.z1 + .0003, .0020, b, 8, True), lathed([(.0050, -.003), (.0062, .001), (.001, .0065)], 9, BRONZE, None, (.0180, 0, K.z1))] + L + braid(K, .214, .470, .032, .30, .0011, '#5a3620') + hung(K, .0950, .1900, '#4a2f1f', BRONZE, .015, .036, -.060, .0080)
add('sheathSeax', seaxed)

def small():
    """for the short one: dark leather sewn with a pale thong, a small cap of bronze"""
    K = Case(-.0020, .2850, lin_([(-.002, -.0200), (.045, -.0200), (.075, -.0178), (.170, -.0175), (.262, .0050), (.282, .0110), (.285, .0130)]), lin_([(-.002, .0215), (.050, .0235), (.080, .0255), (.235, .0255), (.270, .0235), (.285, .0185)]), lin_([(-.002, .0158), (.045, .0150), (.080, .0092), (.250, .0078), (.285, .0036)])); s = skin(K, np.concatenate([np.linspace(-.001, .08, 9), np.linspace(.09, .24, 18), np.linspace(.247, .285, 7)]), leather('#4b2d1c', '#805232', 5, ((-.74, .07), (.46, .07)))); L = []
    for z in np.arange(.070, .245, .0115): L.append(tube([on_(K, q, z + d, .0006) for q, d in ((-.86, -.0022), (-.40, -.0008), (0, 0), (.40, .0008), (.86, .0022))], [.0010], 5, 8, hx('#c9ae80'), cap=True))
    return [s, fitting(K, lambda u, f: -.0028, lambda u, f: .0070, .0018, metal(BRONZE, 5), 3), fitting(K, lambda u, f: .2560 - .008 * (1 - abs(u)), lambda u, f: K.z1 + .0003, .0018, metal(BRONZE, 6), 7, True), lathed([(.0040, -.003), (.0050, .001), (.001, .0052)], 8, BRONZE, None, (.0150, 0, K.z1))] + L + hung(K, .0560, .1200, '#3d2719', BRONZE, .012, .034, -.050, .0070)
add('sheathSmall', small, .4)
def tusked():
    """for the dagger made of a tusk (trophies.py, `bow`: the same line): a soft sheath of pale brown hide that bends as the tusk does, sewn along its edge with sinew, no metal but none is missed: a turned rim and a tip bound round"""
    A0, A1_, R_, Z0 = .192, -.576, .254, .048; T = np.linspace(-.10, 1, 24); a = A0 + (A1_ - A0) * T; Z = Z0 + R_ * (math.sin(A0) - np.sin(a)); X = R_ * (np.cos(a) - math.cos(A0)); W = np.interp(T, [-.10, .5, .8, .93, 1], [.0142, .0126, .0092, .0052, .0014]) / np.cos(a)
    z1 = Z[-1] + .0060; lo = lin_([(.0300, -.0205)] + [(z, x - w - .0040) for z, x, w in zip(Z[2:], X[2:], W[2:])] + [(z1, X[-1] - .0030)]); hi = lin_([(.0300, .0215)] + [(z, x + w + .0058) for z, x, w in zip(Z[2:], X[2:], W[2:])] + [(z1, X[-1] + .0030)])
    K = Case(.0300, z1, lo, hi, lin_([(.030, .0168), (.052, .0160), (.080, .0112), (.180, .0088), (z1, .0040)])); s = skin(K, np.concatenate([np.linspace(.031, .08, 7), np.linspace(.09, .20, 14), np.linspace(.206, z1, 9)]), leather('#7a5230', '#b58450', 8, ((.52, .06), (-.80, .06)))); L = []
    for z in np.arange(.082, .222, .0092): L.append(tube([on_(K, q, z + d, .0006) for q, d in ((-.80, -.0020), (-.40, -.0008), (0, 0), (.40, .0008), (.80, .0020))], [.0011], 5, 8, hx('#dccba2'), cap=True))
    rim = [fitting(K, lambda u, f: .0292, lambda u, f: .0390, .0020, leather('#573419', '#7a5030', 4), 4)] + [tube([on_(K, q, z, .0012) for q in np.linspace(0, 6.2832, 21)], [.0012], 5, 20, hx('#dccba2')) for z in (.0420, .0446, .2160, .2184, .2208)]
    return [s] + rim + L + hung(K, .0640, .1220, '#3d2719', IRON, .012, .034, -.050, .0070)
add('sheathTusk', tusked, .4)
def ring():
    """the leather ring at his right hip that an axe hangs in beside a scabbard; it lies in "hipR" of fig.gd, where +y is outward"""
    c = belt(.0, -.034); c = V(c[0], 0, c[2]); L = [tube([c + V(.026 * math.cos(t), .025 * math.sin(t), .005 * math.cos(t)) for t in np.linspace(0, 6.2832, 17)], [.0058], 7, 20, lambda t, a, p: hx('#3a2417') * (.80 + .45 * noise(p[..., 0] * 60, p[..., 2] * 60))[..., None])]
    t, m, u = (belt(.0, q, o) * V(1, -1, 1) for q, o in ((.026, -.004), (.018, .0065), (-.026, .0040))); return L + [lock([t, m, u, c + V(0, -.024, 0)], [.0115] * 4, [.0024] * 4, lambda p: V(0, 1, 0), 9, 0, 6).paint(hx('#4a2f1f'))]
add('beltRing', ring, .4)
O.save()
