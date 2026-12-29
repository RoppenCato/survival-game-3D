"""KEEP=1 blender -b --factory-startup -P tools/sculpt/feats.py -- <work>/feats [names] : what the achievements give him that has a shape of its own (Robin, the night of 2026-12-29: "reward, a nicer bed"):
bedC, a bed under a tent's frame as in the Oseberg ship, its crossed end boards carved to beasts' heads, a striped cloth over its back, furs in it; cloakPin, a ring pin of silver; hornLantern, a lantern of horn plates
for his belt; lampPost, a larger one of the same on a carved post to build, seen from far out. Metres, z up, the front toward -y; the bed lies along x with its head at -x, as the straw bed does, and is open toward the front."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *; from village_kit import _head
exec(_head('village_in.py', 'BEAR, WOLF', "if want('bedV')"))
def endboard(y, s, seed):
    """one of the two boards that cross at an end: from the floor on side s over the crossing, and out into a beast's head"""
    a, d = V(s * .68, y, 0), unit(V(-s * .68, 0, 1.70)); top = a + d * 2.12; k = .78
    f = Field((min(a[0], top[0]) - .34, y - .20, -.02), (max(a[0], top[0]) + .34, y + .20, 2.52), .0125); R = np.stack([np.cross(V(0, 1, 0), d), V(0, 1, 0), d], 1); f.box(a + d * .93, (.105, .026, .95), R, rd=.010)
    f.chain([a + d * 1.72, a + d * 1.90, top, top + V(-s * .075, 0, .075)], [.098, .086, .078, .074], .05, flat=.58, up=(0, 1, 0)); q = beasthead(f, top + V(-s * .03, 0, .06), k * .86, (-s, 0, -.10), mouth=.34)
    m = f.mesh(5600, keep=lambda p: ss(1.70, 1.95, p[:, 2]) * .8); woodskin(m, '#8f6d47', '#5a4029', f, .04, seed); L = [m] + cutteeth(q, k * .86)
    for o in (-1, 1): L += knot(a + d * .30 + V(0, o * .0275, 0), a + d * 1.62 + V(0, o * .0275, 0), .150, (0, o, 0), '#b58c56', .27, 12)
    return L
if want('bedC'):
    L, hy, X0 = [], 1.02, .60
    for y, sd in ((hy, 3), (-hy, 11)):
        L += endboard(y + .030, 1, sd) + endboard(y - .030, -1, sd + 4) + [stud((0, y + o * .062, 1.70), (0, o, 0), .024, .020, '#c9a878') for o in (-1, 1)]
    L += [log((0, -hy - .10, 1.80), (0, hy + .10, 1.80), .036, .034, PL, None, 11, 6, .03)] + [ball((0, o * (hy + .12), 1.80), (.046, .046, .046), 3, hx('#8f6d47'), 12, 8, .05, 0) for o in (-1, 1)]
    for sx in (-1, 1):          # the bed itself between them: its long boards carved, their ends through the end boards
        L += [timber((sx * X0, -hy, .36), (sx * X0, hy, .36), .27, .045, (sx, 0, 0), OAK, .010, seg=6)] + knot((sx * (X0 + .0240), -hy + .16, .37), (sx * (X0 + .0240), hy - .16, .37), .19, (sx, 0, 0), '#b58c56', .34, 12) + [stud((sx * (X0 + .0235), y, .27), (sx, 0, 0), .014, .012, '#c9a878') for y in (-hy + .09, hy - .09)]
        L += [timber((sx * X0, y, 0), (sx * X0, y, .50), .085, .070, (0, -1, 0), OAK, .012) for y in (-hy + .07, hy - .07)]
    for y, zs in ((-hy + .02, (.37, .60)), (hy - .02, (.37, .62, .87))): L += [timber((-X0, y, z), (X0, y, z), .24, .036, (0, -1, 0), OAK, .010, seg=4) for z in zs]
    L += knot((-X0 + .10, hy - .0405, .87), (X0 - .10, hy - .0405, .87), .16, (0, -1, 0), '#b58c56', .30, 12) + knot((-X0 + .08, -hy + .0005, .60), (X0 - .08, -hy + .0005, .60), .16, (0, -1, 0), '#b58c56', .30, 12)
    # straw tick, linen, two pillows, a striped blanket, a bear's fur over the feet
    top = lambda y, x: .53 + .07 * np.clip(1 - np.abs(x / .58) ** 5, 0, 1) + .012 * (noise(x * 6, y * 5) - .5) + .035 * np.exp(-((y - .1) / .6) ** 2 - (x / .34) ** 2)
    m, n = 30, 18; u, v = np.meshgrid(np.linspace(-1, 1, m), np.linspace(-1, 1, n), indexing='ij'); Y, X = u * (hy - .06), v * .585; L.append(sheet(np.stack([X, Y, top(Y, X) - .02], 2), hx('#d8cbab') * (.86 + .20 * noise(X * 40, Y * 40))[..., None], .02)); L.append(board((0, -hy + .05, .46), (0, hy - .05, .46), 1.17, .12, c=['#b8a888'], seg=6, crack=0, wear=0))
    L += [pillow((-.28, hy - .28, .672), (.27, .18, .095), '#d8ccb0', 4), pillow((.29, hy - .27, .668), (.26, .17, .090), '#8d4a38', 6)]
    yb = np.unique(np.concatenate([[-hy + .06, .45], np.linspace(-.98, .43, 10)] + [[k * .165 - hy - .0015, k * .165 - hy + .0015] for k in range(1, 9)])); xb = np.linspace(-.69, .69, 23)
    def bl(a, b): x, y = b, a; over = np.clip(np.abs(x) - .585, 0, 1); return np.stack([np.sign(x) * np.minimum(np.abs(x), .600) + np.sign(x) * .052 * ss(0, .03, over), y, np.where(np.abs(x) > .585, top(y, np.sign(x) * .57) + .03 - over * 1.9 - .02 * np.abs(np.sin(y * 9)) * (over > .05), top(y, x) + .014) + .010 * (noise(x * 7, y * 7) - .5)], -1)
    XB, YB = np.meshgrid(xb, yb, indexing='xy'); P = bl(YB, XB); C = np.array([[hx(c) for c in r] for r in np.array([[[RED, WOOL, RED, OCHRE, BLUE][int((y + hy) / .165) % 5]] * 23 for y in yb])]) * (.80 + .30 * noise(XB * 30, YB * 70))[..., None]; L.append(sheet(P, C, .012))
    u, v = np.meshgrid(np.linspace(0, 1, 20), np.linspace(0, 1, 15), indexing='ij'); W_ = np.interp(u, [0, .1, .3, .6, .85, 1], [.36, .53, .50, .53, .58, .44]); X = (v - .5) * 2 * W_; Y = .10 - u * 1.10; P = np.stack([X, Y, top(Y, np.clip(X, -.57, .57)) + .035 + .012 * noise(X * 7, Y * 7)], 2); L.append(pelt(P, BEAR, 1600, .075, lambda a, b: (np.ones_like(a), (b - .5) * .5), 7, wid=.018, lift=.004, out_=.14))
    u, v = np.meshgrid(np.linspace(0, 1, 9), np.linspace(0, 1, 15), indexing='ij'); X = (v - .5) * 1.12; Y = .50 - u * .22 + .03 * np.sin(v * 9); P = np.stack([X, Y, top(Y, X) + .050 + .025 * np.sin(u * math.pi)], 2); L.append(pelt(P, WOLF, 460, .05, lambda a, b: (np.ones_like(a), 0 * a), 8, wid=.018, lift=.004, out_=.16))
    # the cloth: over the ridge, down the back in folds, and a short edge of it to the front, cut in tongues
    yc = np.unique(np.concatenate([np.linspace(-hy + .02, hy - .02, 45), np.array([[k * .20 - hy + .02 - .002, k * .20 - hy + .02 + .002] for k in range(1, 11)]).ravel()])); stripe = lambda y: hx([RED, WOOL, RED, WOOL, BLUE, WOOL][int((y + hy - .02) / .20) % 6])
    def cloth(ts, at, fold):
        P = np.zeros((len(ts), len(yc), 3)); C = np.zeros_like(P)
        for i, t in enumerate(ts):
            for j, y in enumerate(yc): x, z = at(t, y); w = fold * t * math.sin(y * 16 + 1.2 * math.sin(y * 5)); P[i, j] = (x + w, y, z); C[i, j] = stripe(y) * (.80 + .16 * math.sin(y * 16 + 1.2 * math.sin(y * 5) + .8) * t + .16 * float(noise(y * 40, t * 30)))
        return sheet(P, C, .012)
    L.append(cloth(np.linspace(0, 1, 16), lambda t, y: (.034 + .56 * t + .050 * math.sin(t * 3.1416), 1.838 - 1.32 * t + .012 * math.sin(y * 3)), .020))
    L.append(cloth(np.linspace(0, 1, 7), lambda t, y: (-.030 - .135 * t, 1.838 - (.285 + .085 * abs(math.sin((y + hy) / .20 * 1.5708))) * t), .010))
    L += [cord([(.618, y, .512 + .01 * math.sin(y * 16)) for y in np.linspace(-hy + .02, hy - .02, 40)], .010, '#c9a866')]
    s = join(L); s.normals() if s.n is None else 0; s.p = np.stack([-s.p[:, 1], s.p[:, 0], s.p[:, 2]], 1); s.n = np.stack([-s.n[:, 1], s.n[:, 0], s.n[:, 2]], 1); add('bedC', s, .035)          # turned as the straw bed lies: its head at -x, open to the front
if want('cloakPin'):          # a ring pin, face toward -y, standing 11 cm
    SV, DK = '#d9dbd6', '#8d9094'; at = lambda a, r=.034: V(math.sin(a) * r, 0, .064 + math.cos(a) * r); T = np.linspace(.42 + 3.1416, 2 * 3.1416 - .42 + 3.1416, 60)
    L = [tube([at(a) for a in T], [.0048], 10, 60, lambda t, A, p: hx(SV) * (.72 + .28 * (np.sin(t * 60 * 2.2 + A * 1.0) > -.1))[:, None])]
    for a in (T[0], T[-1]): c = at(a); L += [ball(c, (.0092, .0070, .0092), 3, hx(SV), 14, 10, 0, 0), ring(c + V(0, -.0062, 0), .0056, .0012, DK, (0, 1, 0), 5, 16), ball(c + V(0, -.0066, 0), (.0030, .0022, .0030), 3, hx('#c99a45'), 10, 7, 0, 0)]
    L += [tube([(0, -.0075, .108), (.0006, -.0080, .085), (.0002, -.0070, .050), (0, -.0050, .012), (0, -.0045, -.006)], [.0030, .0030, .0028, .0020, .0004], 8, 26, hx(SV)), ring((0, -.0020, .0985), .0072, .0026, SV, (1, 0, 0), 8, 18), ball((0, -.0078, .1105), (.0050, .0045, .0050), 3, hx(SV), 12, 8, 0, 0)]
    add('cloakPin', L, None, shadow=False, far=500)
def hornlamp():          # it hangs from its ring: the ring's top at nought, 21 cm down; plates of horn in a frame of oak and bronze
    BZ, HN = '#a5793c', '#e9b566'; L = [ring((0, 0, -.014), .014, .0028, BZ, (0, 1, 0), 7, 18), lathe([(.004, -.028), (.020, -.034), (.040, -.052), (.047, -.060), (.047, -.066), (.004, -.066)], 18, hx(BZ) * .92, (0, 0, 0)), lathe([(.004, -.176), (.046, -.176), (.050, -.180), (.050, -.192), (.044, -.197), (.004, -.197)], 18, hx('#6b4a2c'), (0, 0, 0))]
    pane = lathe([(.0385, -.176), (.0398, -.150), (.0400, -.120), (.0396, -.092), (.0385, -.066)], 18, hx(HN), (0, 0, 0)); g = np.clip(1.15 - np.abs(pane.p[:, 2] + .128) / .055, 0, 1)[:, None]; pane.c = lerp(np.broadcast_to(hx('#e0953a'), pane.p.shape), hx('#fff0b4'), g); pane.w[:] = .8; L.append(pane)          # w: how much it shines by itself (vLit in thing.gdshaderinc)
    for i in range(6): a = i * math.pi / 3 + .3; L += [tube([(math.cos(a) * .0425, math.sin(a) * .0425, z) for z in (-.180, -.120, -.062)], [.0036], 6, 5, hx('#7a5732'))]
    L += [ring((0, 0, z), .0435, .0022, BZ, (0, 0, 1), 6, 22) for z in (-.070, -.121, -.172)]
    return L
if want('hornLantern'): add('hornLantern', hornlamp(), None, shadow=False, far=500, sway=True)
if want('lampPost'):          # two metres and a quarter, its arm toward the front and the lantern under it, 40 cm; knots cut down the post
    L = hornlamp(); K = 1.95
    for m in L: m.p = m.p * K + V(0, -.40, 1.93)
    L += [timber((0, 0, -.35), (0, 0, 2.18), .135, .135, (0, -1, 0), OAK, .016, seg=9), timber((0, .13, 2.02), (0, -.52, 2.02), .085, .075, (0, 0, 1), OAK, .012, seg=5), timber((0, -.05, 1.62), (0, -.33, 1.99), .060, .055, (1, 0, 0), OAK, .010, seg=4)]
    L += [q for sd in ((0, -1, 0), (1, 0, 0), (-1, 0, 0)) for q in knot(V(sd[0] * .0700, sd[1] * .0700, .42), V(sd[0] * .0700, sd[1] * .0700, 1.52), .105, sd, '#b58c56', .30, 12)]
    L += [lathe([(.004, 2.30), (.030, 2.285), (.052, 2.255), (.060, 2.225), (.050, 2.195), (.092, 2.185), (.096, 2.165), (.004, 2.160)], 20, hx('#8f6d47'), (0, 0, 0)), ball((0, -.545, 2.02), (.040, .034, .046), 3, hx('#8f6d47'), 12, 8, .05, 0)]
    L += [ring((0, -.40, 1.945), .022, .0055, '#5a5148', (1, 0, 0), 7, 18), stud((0, -.40, 1.982), (0, 0, -1), .020, .016, '#5a5148')]
    L += [stud((sg * .0690, 0, z), (sg, 0, 0), .014, .012, '#c9a878') for sg in (-1, 1) for z in (1.62, 2.02)]
    L += [ball((math.cos(t) * .13, math.sin(t) * .13, -.01), (.085, .080, .055), 5 + i, hx('#8d8c84') * (.86 + .22 * (i % 3) / 2), 10, 7, .10, 0) for i, t in enumerate(np.linspace(0, 6.2832, 8)[:-1])]
    add('lampPost', L, .03, sway=True)
O.save()
