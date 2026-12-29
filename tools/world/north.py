"""The north's water, Trollebotn (Roy, 2026-12-29): Kaldey with its fjord, the mountain Hetta, the snowfield Rimfonn, the ground Skuggaby stands on, and the three small islands. All of it is data and rules with fixed seeds;
every number is mine. The town itself (which house where, the roofs over the lanes) is north_town.py, which this asks for the shape of its terraces; the caves are assets/world/cave_north.json.

    python tools/world/north.py look <folder>      pictures of the plan: from above, and what one sees from a boat (a rough one, of heights and roofs only)
    sh tools/world/water.sh north                  lays it in game/data/north (docs/state/waters.md, docs/state/north.md)

x east, z south, metres; the sea is 0. He comes from the south."""
import sys
import numpy as np
from base import *
import north_town as town

X0, Z0, WIDE, DEEP = -480., -352., 960, 704             # Kaldey's square, a point each metre
TOP = (92., -214., 200.)                                # Hetta, the Hood
# the island's outline, the fjord not yet cut
OUT = [(-400, -215), (-380, -262), (-330, -290), (-262, -284), (-205, -310), (-140, -300), (-70, -322), (0, -312), (60, -330), (130, -318), (200, -326), (262, -300), (330, -292), (385, -250), (428, -205),
       (440, -140), (424, -80), (436, -20), (410, 50), (418, 110), (380, 160), (340, 205), (285, 222), (235, 240), (180, 232), (135, 245), (60, 275), (-10, 300), (-70, 318), (-130, 325), (-185, 305), (-240, 312),
       (-290, 285), (-318, 235), (-352, 190), (-362, 130), (-400, 85), (-418, 20), (-440, -40), (-436, -110), (-418, -165)]
# Skuggafjord: its middle and half its width. The town is hid behind the bend until he is round it
FJORD = [(10, 50, 50), (8, 66, 56), (0, 90, 46), (-3, 114, 34), (22, 146, 33), (54, 178, 37), (63, 215, 43), (49, 255, 47), (52, 300, 62), (66, 350, 88)]
# the low ground at its head, where the town stands
VALLEY = [(-86, 34), (-78, 8), (-72, -24), (-60, -52), (-42, -74), (-20, -86), (10, -90), (34, -92), (62, -90), (84, -78), (100, -52), (106, -22), (100, 6), (92, 34)]
RIDGES = [                                              # the mountain's bones: x, z, height
    [TOP, (62, -207, 176), (18, -206, 134), (-40, -208, 142), (-98, -202, 158), (-150, -208, 134), (-210, -214, 112), (-275, -206, 88), (-335, -192, 58), (-390, -172, 28)],
    [TOP, (124, -230, 178), (168, -248, 142), (215, -264, 122), (275, -264, 108), (335, -242, 88), (390, -206, 50)],
    [TOP, (96, -184, 166), (112, -152, 124), (134, -122, 100), (156, -96, 88)],
    [(-98, -202, 158), (-94, -164, 122), (-90, -124, 90), (-92, -84, 64)],
    [(-210, -214, 112), (-226, -162, 78), (-242, -112, 52)],
    [(18, -206, 134), (14, -176, 110), (4, -150, 74)],
    [(-88, 58, 74), (-104, 90, 118), (-108, 124, 108), (-84, 158, 96), (-66, 200, 84), (-62, 240, 56)],      # Skugge, the shadow mountain over the fjord's western side: it is what keeps the sun from the town
]
FIELD = [(166, -168), (196, -210), (250, -226), (312, -216), (362, -178), (384, -128), (376, -74), (338, -36), (282, -20), (226, -22), (184, -44), (164, -84), (158, -126)]      # Rimfonn's rim
FIELD_Y = 88.
LOW = [(-262, 262, 74), (404, 66, 62), (-392, 40, 46), (300, 196, 54), (-60, 292, 40), (128, 226, 40)]     # where the coast is low and one can land: elsewhere it is cliffs
LAKES = [(-206, 34, 30, 31.), (-316, -34, 21, 34.), (-262, 128, 24, 25.), (246, 96, 26, 40.), (-156, 176, 18, 28.), (330, 60, 17, 34.)]      # x, z, how wide from the middle, how high it lies
# the ways: each is trodden for a purpose (Robin's rule). x, z
UP = [(85, -26), (96, -26.5), (103, -41), (106, -56), (109, -72), (114, -92), (121, -100), (128, -93), (127, -66), (125, -36), (127, -10), (133, -1), (140, -9), (144, -38), (151, -66), (163, -82), (182, -88)]      # from the copper works to Rimfonn
UP_H = (5.2, 88.)
WEST = [(-58, -30), (-82, -14), (-102, 10), (-122, 26), (-148, 34), (-174, 34)]           # to the lake where Eilif fishes
WEST_H = (6.0, 31.8)
POLES = [(182, -88), (214, -96), (246, -104), (276, -120), (306, -140), (330, -160)]      # over Rimfonn, to the hut
HUT = (336., -166.)
HILL = (262., -70.)                                       # where the Wandering Hill lies by day


def line(P, every=1.): return along(np.array(P, float), every)


def within(x, z, P):
    m = np.zeros(x.shape, bool)
    for a, b in zip(P, np.roll(np.array(P, float), -1, 0)):
        c = (a[1] > z) != (b[1] > z)
        if a[1] != b[1]: m ^= c & (x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0])
    return m


def far(m, most, step=1.):
    """Metres from each point to the nearest of m, up to most: near ones to the metre, from sixty on by twos (it is only for how steep a wall goes on)."""
    return np.minimum(far_from(m, most / step) * step, most)


def closed(P, every=3.): return along(np.array(list(P) + list(P[:3]), float), every)[:-1]


def bones(x, z, wide=(1.02, 26.), soft=1.42):
    M = np.zeros(x.shape)
    for R in RIDGES:
        for px, pz, ph in along(np.array(R, float), 3.):
            w = wide[0] * ph + wide[1]
            j0, j1 = int(max(0, pz - w - z[0, 0])), int(max(0, pz + w - z[0, 0] + 2))
            i0, i1 = int(max(0, px - w - x[0, 0])), int(max(0, px + w - x[0, 0] + 2))
            a = slice(j0, j1), slice(i0, i1)
            if not x[a].size: continue
            d = np.hypot(x[a] - px, z[a] - pz)
            M[a] = np.maximum(M[a], ph * np.clip(1 - d / w, 0, 1) ** soft)
    return M


def ledges(M, x, z, t, seed, how):
    """Steps in a slope, not everywhere: shelves the snow can lie on, bare rock between them."""
    w = noise(x, z, 62, seed) * .55
    k = M / t + w
    f = k - np.floor(k)
    return M + (((np.floor(k) + .30 * f + .70 * ss(.50, .90, f)) - w) * t - M) * how


def grid(): return np.meshgrid(X0 + np.arange(WIDE + 1.), Z0 + np.arange(DEEP + 1.))


def kaldey(x, z):
    """The island's heights (H), metres to the shore (C), and what else the rest wants to know, on a grid of a point each metre."""
    wx, wz = x + fbm(x, z, 60, 401) * 13 + noise(x, z, 14, 402) * 2, z + fbm(x, z, 60, 411) * 13 + noise(x, z, 14, 412) * 2
    F = line(FJORD, 1.)
    D, K = to_line(x, z, F, 130)
    calm = ss(150, 90, z) * ss(16, 60, np.minimum(np.abs(D), 99))          # by the town its shore is as it is drawn
    D2, K2 = to_line(x + (wx - x) * .55, z + (wz - z) * .55, F, 130)
    fj = np.where(np.isfinite(D2), D2 - F[K2, 2], 99.)
    fj = np.where(z < 40, np.where(np.isfinite(D), D - F[K, 2], 99.) + noise(x, z, 15, 421) * 1.6, fj)
    m = within(wx, wz, closed(OUT)) & (fj > 0)
    V = within(x, z, closed(VALLEY)) & m
    # what the mountain, the heath and the snowfield would be if nothing had cut into them
    sx, sz = x + noise(x, z, 130, 7) * 22 + fbm(x, z, 80, 11, 2) * 9 + noise(x, z, 24, 21) * 2.2, z + noise(x, z, 130, 31) * 14 + fbm(x, z, 80, 32, 2) * 9 + noise(x, z, 24, 41) * 2.2
    M = bones(sx, sz)
    M += np.clip(M / 40, 0, 1) * (fbm(x, z, 60, 51, 2) * 6 + (1 - np.abs(noise(x, z, 38, 61))) ** 2 * 5 - 2.5)
    M = ledges(M, x, z, 17., 71, ss(-.35, .3, noise(x, z, 48, 81)) * ss(20, 50, M) * .6)
    heath = 33 + fbm(x, z, 150, 101) * 9 + fbm(x, z, 48, 111) * 4.2 + ss(120, 330, x) * 8 + ss(60, -160, z) * 14
    fd = np.where(within(sx, sz, closed(FIELD)), 1., -1.)
    d = np.where(fd > 0, far(fd < 0, 60), -far(fd > 0, 60))
    field = FIELD_Y + fbm(x, z, 90, 121) * 3.4 + noise(x, z, 34, 122) * 1.1 + ss(-10, 60, d) * 2
    base = heath + (field - heath) * ss(-34, 4, d + noise(x, z, 70, 124) * 16 + noise(x, z, 24, 123) * 6)
    M = base + np.maximum(0, M - base) * ss(0, 14, M - base)
    # the sea, the fjord and the valley have cut into it: how steep it goes up from each place on their rim
    open_ = ~m | V
    d = far(open_, 150)
    sea = far(~m, 150)
    val = far(V, 150)
    s = 1.5 + noise(x, z, 190, 131) * .35 + .75 * ss(210, 90, np.hypot(x - TOP[0], (z - TOP[1]) * 1.3))                                                        # how steep, changing slowly; gullies and buttresses move the wall in and out instead
    gut = 1 - np.abs(noise(x, z, 34, 133)) * 2.2
    push = noise(x, z, 62, 134) * 7 + noise(x, z, 21, 132) * 3 - np.clip(gut, 0, 1) ** 1.6 * 9
    low = np.zeros(x.shape)
    for lx, lz, r in LOW: low = np.maximum(low, ss(r * 1.25, r * .5, np.hypot(x - lx, z - lz)))
    east = ss(86, 100, x) * ss(196, 176, x) * ss(-124, -104, z) * ss(26, 8, z)                  # where the way goes up the valley's side
    s = s + (1.02 + noise(x, z, 30, 134) * .12 - s) * east
    push = push * (1 - east) * (1 - low)
    s = s * (1 - low) + low * (.16 + .05 * noise(x, z, 30, 135))
    strip = 3.5 + noise(x, z, 34, 136) * 2.6 + 6 * low                                          # shingle under the walls
    cap = lambda q, at0: at0 + np.interp(q, (0, 3, 6, 10), (.12, .55, 1.15, 1.9)) * np.minimum(1, q / 3) + np.maximum(0, q - strip + push * ss(strip, strip + 22, q)) * s
    T, Tm = town.ground(x, z)                                                                   # the town's terraces
    away = town.polar(x, z)[0]
    T2 = T + (np.interp(away, (52, 134), (17.6, 1.2)) - T) * ss(1, 14, val)                     # past the town's own ground its terraces are forgotten, or they went on as creases up the mountain
    H = np.minimum(M, cap(sea, 0.))
    H = np.where(val < 149, np.minimum(H, np.maximum(0, T2) + np.maximum(0, val - 2 - noise(x, z, 21, 137) * 2 + push * ss(4, 26, val)) * (s * .92 + .1)), H)
    H = ledges(H, x, z, 11., 141, ss(-.3, .3, noise(x, z, 40, 142)) * ss(8, 18, H) * ss(80, 60, H) * ss(.7, 1.2, s) * (1 - east) * .6)
    H = np.where(V, T, H)
    # the lakes lie in hollows of the heath
    lakes = []
    for lx, lz, r, y in LAKES:
        q = np.hypot(x - lx, z - lz) - r * (1 + .28 * noise(x, z, 21, 151) + .12 * noise(x, z, 9, 152))
        H = np.where(q < 26, H + (np.maximum(y + .5 + np.maximum(q, 0) * .16, y + .5) - H) * ss(26, 5, q), H)
        H = np.where(q < 4, np.minimum(H, y + .55 * ss(0, 4, q) + np.interp(q, (-14, -5, -1, 0), (-2.5, -2.0, -.45, 0))), H)
        lakes.append((lx, lz, r, y))
    H = np.where(m, np.maximum(H, .06), H)
    # under water
    C = coast(H * m - (~m) * 1., 1., 19.5, 90)
    under = np.interp(-C, (0, 1.5, 4, 9, 19), (-.05, -.7, -2.2, -5., -8.5))
    H = np.where(m, H, under)
    # the ways
    ways = {}
    for n, P, (h0, h1) in (('up', UP, UP_H), ('west', WEST, WEST_H)):
        L = line(P, 1.)
        H, D = carve(H, x, z, L, np.linspace(h0, h1, len(L)))
        ways[n] = L
    return dict(x=x, z=z, H=H, C=coast(H, 1., 19.5, 60), m=m, V=V, ways=ways, lakes=lakes, town=Tm, field=field, low=low)


def carve(H, x, z, P, hp, wide=2.2, soft=4.2):
    """A level way along P, hp high: cut into the slope above it, banked up below."""
    n = 9
    hp = np.convolve(np.pad(hp, n, mode='edge'), np.ones(2 * n + 1) / (2 * n + 1), 'valid')
    D, K = to_line(x, z, P, wide + soft + 2)
    e = wide + noise(x, z, 9, 5) * .4
    t = ss(0, 1, (D - e) / (soft * (1 + .25 * noise(x, z, 13, 6))))
    return np.where(np.isfinite(D), hp[K] * (1 - t) + H * t, H), D


# ---------------------------------------------------------------- the plan in pictures

BLUE = dict(snow=(97, 116, 171), rock=(59, 70, 107), sea=(44, 64, 98), ice=(96, 126, 178), wall=(46, 44, 59), warm=(238, 154, 60), sun=(236, 200, 178), sunrock=(159, 137, 126))


def from_above(k, path, scale=2, box=None, lines=10):
    H, x, z = k['H'], k['x'], k['z']
    gz, gx = np.gradient(H, 1.)
    n = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    lit = np.clip((gx * .5 + gz * .5 + .75) * n / .95, .2, 1.2)
    c = np.zeros(H.shape + (3,)); c[:] = (214, 222, 236)
    c[n < .72] = (120, 116, 118)
    c[H < 0] = (70, 104, 146); c[H < -4] = (44, 74, 116)
    c *= np.where(H > 0, lit, 1)[..., None]
    q = np.floor(H / lines)
    e = ((q != np.roll(q, 1, 0)) | (q != np.roll(q, 1, 1))) & (H > 0)
    c[e] *= .75
    from PIL import Image, ImageDraw
    a = slice(None), slice(None)
    ox, oz = x[0, 0], z[0, 0]
    if box: a = slice(int(box[1] - oz), int(box[3] - oz)), slice(int(box[0] - ox), int(box[2] - ox)); ox, oz = box[0], box[1]
    im = Image.fromarray(np.clip(c[a], 0, 255).astype(np.uint8)); im = im.resize((im.width * scale, im.height * scale), Image.BICUBIC)
    d = ImageDraw.Draw(im)
    to = lambda p: ((p[0] - ox + .5) * scale, (p[1] - oz + .5) * scale)
    for w in k['ways'].values(): d.line([to(p) for p in w], fill=(190, 60, 40), width=2)
    d.line([to(p) for p in line(POLES)], fill=(200, 120, 40), width=2)
    for lx, lz, r, y in k['lakes']: d.ellipse([*to((lx - r, lz - r)), *to((lx + r, lz + r))], outline=(60, 110, 190), width=2)
    for n, p in (('Hetta', TOP), ('the hut', HUT), ('the Hill', HILL)): d.ellipse([to(p)[0] - 4, to(p)[1] - 4, to(p)[0] + 4, to(p)[1] + 4], fill=(180, 30, 30)); d.text((to(p)[0] + 6, to(p)[1] - 6), n, fill=(20, 20, 20))
    town.draw(d, to, scale)
    im.save(path)


def from_the_boat(k, path, eye, look, up=5.2, fov=54., w=1720, h=720, reach=640):
    """What stands before one who looks from here, as heights only: the land lit as the valley is, the town's roofs and walls laid on it."""
    from PIL import Image
    H, x0, z0 = k['H'], k['x'][0, 0], k['z'][0, 0]
    R, W = town.raster(k)                       # roofs (metres over the sea, or -99) and what is seen of them, on a grid of its own four times as fine
    gz, gx = np.gradient(blur(H, 1), 1.)
    n = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    f = h / 2 / np.tan(np.radians(fov / 2))
    a0 = np.arctan2(look[0] - eye[0], look[1] - eye[1])
    pic = np.zeros((h, w, 3)); pic[:] = (62, 72, 118)
    pic += (np.linspace(-1, 1, h)[:, None, None]) * np.array((30, 34, 30))
    bottom = np.full(w, h)
    cx = np.arange(w) - w / 2 + .5
    tilt = -f * np.tan(np.radians(k.get('tilt', 9)))
    ca = np.arctan(-cx / f) + a0
    cosd = np.cos(ca - a0)
    t = 2.
    while t < reach:
        px, pz = eye[0] + np.sin(ca) * t, eye[1] + np.cos(ca) * t
        i, j = px - x0, pz - z0
        ok = (i > 1) & (j > 1) & (i < H.shape[1] - 2) & (j < H.shape[0] - 2)
        g = np.where(ok, bil(H, np.clip(i, 0, H.shape[1] - 2), np.clip(j, 0, H.shape[0] - 2)), -5)
        r, what = town.at_raster(R, W, px, pz)
        top = np.maximum(np.maximum(g, 0), r)
        ii, jj = np.clip(i.astype(int), 0, H.shape[1] - 1), np.clip(j.astype(int), 0, H.shape[0] - 1)
        nn = n[jj, ii]
        lit = np.clip(.75 + .5 * (gx[jj, ii] * .6 + gz[jj, ii] * -.25) * nn, .45, 1.25)
        sun = ss(86, 112, g + gx[jj, ii] * 12) * (g > 0)
        snow = (nn > .70)
        c = np.where(snow[:, None], BLUE['snow'], BLUE['rock']) * lit[:, None]
        c = c * (1 - sun[:, None]) + np.where(snow[:, None], BLUE['sun'], BLUE['sunrock']) * lit[:, None] * sun[:, None]
        c = np.where((g <= 0)[:, None], BLUE['sea'], c)
        c = np.where((r > g)[:, None], what, c)
        haze = 1 - np.exp(-t / 1100); c = c * (1 - haze) + np.array((92, 104, 150)) * haze
        y = (h / 2 - tilt - f * (top - up) / (t * cosd)).astype(int)
        y = np.clip(y, 0, h)
        for q in np.nonzero(y < bottom)[0]:
            pic[y[q]:bottom[q], q] = c[q]; bottom[q] = y[q]
        t += .25 if t < 230 else .8
    Image.fromarray(np.clip(pic, 0, 255).astype(np.uint8)).save(path)


if __name__ == '__main__':
    import os, time
    t = time.time()
    k = kaldey(*grid())
    print('%.0f s; the highest %.0f m; land %.0f m2' % (time.time() - t, k['H'].max(), k['m'].sum()))
    for n, L in k['ways'].items(): print(n, len(L), 'm, steepest %.2f' % np.abs(np.diff(bil(k['H'], L[:, 0] - X0, L[:, 1] - Z0))).max())
    out = sys.argv[2]
    os.makedirs(out, exist_ok=True)
    from_above(k, out + '/above.png')
    from_above(k, out + '/town.png', 7, (-100, -120, 130, 50), 2)
    from_the_boat(k, out + '/bend.png', (16, 138), (8, -40))
    from_the_boat(k, out + '/near.png', (12, 62), (10, -50))
