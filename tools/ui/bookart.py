"""The book (src/ui/book.gd) and what goes with an achievement, with the tools of carve.py: a height for every point, lit from the upper left; on the vellum ink and thin colour.
    python tools/ui/bookart.py [out dir] [only,these]      (writes game/ui/art/*.png and game/ui/art/book.json; then import once)
book          the cover lying open: tooled leather, a plait along its rim, bronze on its corners, the back with its cords. What the leaves hide is one flat colour
leaves        both leaves on their stack, the fold with its thread, an inked border with a knot in each corner
tab, tab_on   the leather tongues at the side
initial       the field a heading's first letter stands in
frame         round a picture on the vellum (nine pieces); tile, tile_on: round a small one
medal, medal_wait   what an achievement's sign lies in: bronze when it is won, dark oak while it is under way
feat_board    the board that comes when one is won
strap         what shuts the book"""
import json, os
import numpy as np
from carve import *
import carve

BW, BH = 1176, 768                     # as W and H of src/ui/book.gd
PAGE = (536, 684)
RIMX, RIMY = 52.0, 42.0
VEL, VELD, ROOT, OCH, RED, SEA = (rgb(q) for q in ('#e9d8ae', '#c9ab74', '#4a3222', '#c08a34', '#9e3326', '#4c6e68'))

def bronze(shape, seed, base='#b98a45', dark='#6b4a22'):
    t = fbm(shape, 13, 11, seed, 4)
    c = mix(rgb(dark), rgb(base), np.clip(0.62 + 1.1 * (t - 0.5), 0, 1))
    c = mix(c, rgb('#6f7f63'), 0.30 * step(0.64, 0.76, fbm(shape, 8, 8, seed + 5, 3)))
    return c.astype(np.float32), (0.5 * (fbm(shape, 3, 3, seed + 9, 3) - 0.5)).astype(np.float32)

def normals(p, closed=True):
    v = np.gradient(p, axis=0)
    if closed: v[0] = p[1] - p[-1]; v[-1] = p[0] - p[-2]
    v /= np.maximum(1e-6, np.hypot(*v.T))[:, None]
    return np.stack([v[:, 1], -v[:, 0]], 1).astype(np.float32)

def cover():
    x, y = grid(BW, BH); shape = x.shape
    c, rough = leather(shape, 12, '#6c3825', '#3a1b11')
    d = -rect(x, y, 0, 0, BW, BH, 15.0)
    H = (5.0 * (1 - np.exp(-np.clip(d, 0, 99) / 5.0))).astype(np.float32); line = np.exp(-((d - 0.6) / 0.85) ** 2).astype(np.float32)
    H += rough
    # the band along the rim, sunk, with a plait pressed into it
    B0, B1 = 14.0, 36.0
    band = (d > B0) & (d < B1)
    c = mix(c, c * 0.78, 1 - step(-1.2, 0.2, np.abs(d - (B0 + B1) / 2) - (B1 - B0) / 2))
    H -= 1.9 * (1 - step(-1.4, 0.4, np.abs(d - (B0 + B1) / 2) - (B1 - B0) / 2))
    for at in (B0 - 1.6, B1 + 1.6): H += 1.7 * np.exp(-((d - at) / 1.2) ** 2)
    for at in (B0, B1): line = np.maximum(line, 0.62 * np.exp(-((d - at) / 0.6) ** 2))
    mid = np.abs(x - BW / 2)
    pieces = []
    p = box_path(25, 25, BW - 50, BH - 50, 9); n = normals(p)
    s = np.hypot(*np.diff(p, axis=0).T).sum(); turn = s / round(s / 57.0)
    for q, z in plait(p, n, 6.6, turn, 3): pieces += strand(H, line, q, z, 3.1, 1.0, 2.5, 0.5)
    H = H.astype(np.float32); line = line.astype(np.float32)
    got = carve.carve(H, line, H.copy(), pieces, band & (mid > 33))
    c = mix(c, c * 1.42, np.where(got, 1.0, 0.0).astype(np.float32))
    # the back, over its cords
    back = mid < 29
    round_ = np.sqrt(np.clip(1 - (mid / 29) ** 2, 0, 1))
    c2, r2 = leather(shape, 31, '#58301f', '#30170e')
    c = np.where(back[..., None], c2, c)
    cords = np.zeros(shape, np.float32)
    for at in (11, 31, BH - 31, BH - 11): cords += np.exp(-((y - at) / 3.4) ** 2)
    H = np.where(back, 4.5 + 6.0 * round_ + 4.6 * cords * round_ + r2, H - 2.2 * np.exp(-((mid - 31) / 2.4) ** 2))
    line = np.where(back, 0.35 * np.exp(-((cords - 0.35) / 0.12) ** 2), line); line = np.maximum(line, 0.95 * np.exp(-((mid - 29) / 0.8) ** 2)); line = np.maximum(line, np.exp(-((d - 0.6) / 0.85) ** 2))
    H = H.astype(np.float32); line = line.astype(np.float32)
    p = box_path(7.0, 7.0, BW - 14, BH - 14, 10.0)
    for part in (p[(p[:, 0] < BW / 2 - 34)], p[(p[:, 0] > BW / 2 + 34)]):
        cut = np.where(np.hypot(*np.diff(part, axis=0).T) > 5)[0] + 1
        for bit in np.split(part, cut): seam(H, c, line, bit, THREAD * 0.92, 5.0, 3.4, 0.85)
    # bronze on the corners
    cb, rb = bronze(shape, 4)
    knots = []
    plate = np.full(shape, 99.0, np.float32)
    for cx, sx in ((0, 1), (BW, -1)):
        for cy, sy in ((0, 1), (BH, -1)):
            u, v = (x - cx) * sx, (y - cy) * sy
            q = np.maximum(np.maximum(u, v) - 78, 46 - np.hypot(u - 84, v - 84))
            q = np.maximum(q, -(d + 1.5))
            plate = np.minimum(plate, q)
            knots += strand(H, line, *[(k[0], k[1]) for k in (knot(cx + sx * 24, cy + sy * 22, 15.5, 4, np.pi / 4),)][0], 1.75, 0.8, 1.3, 0.0)
    on = plate < 0
    c = np.where(on[..., None], cb, c)
    H = np.where(on, 7.0 + 2.2 * step(0, 2.6, -plate) - 1.0 * np.exp(-((plate + 5.0) / 0.9) ** 2) + rb, H - 1.4 * np.exp(-(np.clip(plate, 0, 99) / 2.4) ** 2) * (plate > 0)).astype(np.float32)
    line = np.where(on, 0, line); line = np.maximum(line, np.exp(-((plate) / 0.85) ** 2)); line = np.maximum(line, 0.6 * np.exp(-((plate + 5.0) / 0.5) ** 2)).astype(np.float32)
    ground = np.full(shape, 8.0, np.float32)
    carve.carve(H, line, ground, knots, on)
    for cx, sx in ((0, 1), (BW, -1)):
        for cy, sy in ((0, 1), (BH, -1)):
            for px, py in ((62, 14), (14, 62)): nail(H, line, c, x, y, cx + sx * px, cy + sy * py, 3.6, rgb('#d2a65a'), 9.0)
    o = finish(c, H, line, 0.55, 0.74, 0.5)
    # what the leaves lie on is in their shadow, and under them nothing is to be seen
    q = rect(x, y, RIMX, RIMY, PAGE[0] * 2, PAGE[1], 3.0)
    o = o * (1 - 0.50 * np.exp(-np.clip(q, 0, 99) / 5.5) * (q > -1))[..., None]
    o[q < -3] = rgb('#2a150d')
    write('book', o, 1 - step(-0.6, 0.5, -d))

def vellum(shape, seed):
    c = mix(VELD, VEL, np.clip(0.78 + 0.9 * (fbm(shape, 130, 110, seed, 4) - 0.5) + 0.22 * (fbm(shape, 5, 5, seed + 4, 3) - 0.5), 0, 1))
    c = mix(c, rgb('#b99b66'), 0.11 * step(0.50, 0.86, fbm(shape, 60, 44, seed + 9, 4)))
    c = mix(c, rgb('#8a6b41'), 0.20 * step(0.90, 0.95, noise(shape, 1.5, 1.4, seed + 13)) * step(0.5, 0.62, fbm(shape, 80, 80, seed + 17, 2)))      # pores of the skin, in patches
    return c

def drawn(c, pieces, col, a, line_a=0.75, where=None):
    """Strands drawn with a pen and washed with thin colour, on a level leaf."""
    H = np.full(c.shape[:2], -9.0, np.float32); l = np.zeros(c.shape[:2], np.float32)
    lay(H, l, pieces)
    on = (H > -8).astype(np.float32)
    if where is not None: on = on * where; l = l * where
    c = mix(c, col, on * np.clip(H, 0, 1) * a)
    return ink(c, l, line_a, ROOT)

def leaves():
    w, h = PAGE[0] * 2 + 28, PAGE[1] + 14
    x, y = grid(w, h); shape = x.shape
    c = vellum(shape, 7)
    wob = 1.6 * (fbm(shape, 60, 60, 41, 3) - 0.5) + 0.7 * (fbm(shape, 9, 9, 44, 2) - 0.5)
    d = rect(x, y, 14, 1.2, PAGE[0] * 2, PAGE[1] - 1.2, 3.0) + wob
    # the stack under the uppermost leaf
    sx = np.maximum(14 - x, x - (w - 14)); sy = y - PAGE[1]
    out = np.maximum(sx, sy)
    k = np.clip(out / 2.55, 0, 5); f = k - np.floor(k)
    tone = np.random.default_rng(3).random(12)[np.floor(k).astype(int)]
    st = mix(rgb('#d8c08c'), rgb('#a5854f'), np.clip(0.12 * np.floor(k) + 0.35 * (tone - 0.5) + 0.25, 0, 1))
    st = st * (1 - 0.42 * step(0.70, 0.98, f))[..., None]
    st = st * (0.93 + 0.14 * noise(shape, 40, 40, 77))[..., None]
    top = 1 - step(-0.4, 0.4, d)
    # the skin is darker and thinner to its edges
    e = np.clip(-d, 0, 999)
    c = mix(c, rgb('#a9854c'), 0.44 * np.exp(-e / 9.0) + 0.17 * np.exp(-e / 46.0))
    # how it bends down to the fold; the light comes from the left
    m = x - w / 2
    c = c * (1 - np.where(m < 0, 0.44 * np.exp(-(np.abs(m) / 30.0) ** 1.1), 0.30 * np.exp(-(np.abs(m) / 15.0) ** 1.1)))[..., None]
    c = np.clip(c * (1 + 0.05 * np.exp(-((m - 58) / 34.0) ** 2) + 0.025 * np.exp(-((m + 190) / 120.0) ** 2))[..., None], 0, 1)
    c = ink(c, np.exp(-(m / 1.0) ** 2), 0.75)
    # the border of either leaf
    for x0 in (14, 14 + PAGE[0]):
        a, b, t, u = x0 + 18, x0 + PAGE[0] - 18, 19.0, PAGE[1] - 18.0
        corners = [(a + 6, t + 6), (b - 6, t + 6), (a + 6, u - 6), (b - 6, u - 6)]
        free = np.ones(shape, np.float32)
        for kx, ky in corners: free *= step(17.0, 18.0, np.hypot(x - kx, y - ky))
        mx = (a + b) / 2
        free *= 1 - (np.abs(x - mx) < 47) * (np.abs(y - u) < 12)
        q = np.abs(rect(x, y, a, t, b - a, u - t, 1.0))
        pen = 0.75 + 0.5 * noise(shape, 26, 26, 91)      # the pen runs dry and is dipped again
        c = ink(c, np.exp(-(q / 0.62) ** 2) * free * pen, 0.60, ROOT)
        q = np.abs(rect(x, y, a + 4.6, t + 4.6, b - a - 9.2, u - t - 9.2, 1.0))
        c = ink(c, np.exp(-(q / 0.40) ** 2) * free * pen, 0.42, ROOT)
        for i, (kx, ky) in enumerate(corners):
            pieces = strand(None, None, *knot(kx, ky, 15.0, 4, np.pi / 4), 2.0, 0.55, 1.0, 0.0)
            c = drawn(c, pieces, [OCH, SEA, SEA, OCH][i], 0.42, 0.72)
        pieces = []
        path, n = along(mx - 44, u, mx + 44, u)
        for p, z in plait(path, n, 5.0, 44.0, 3): pieces += strand(None, None, p, z, 1.9, 0.5, 1.0, 0.0)
        c = drawn(c, pieces, RED, 0.40, 0.72)
    o = np.where(top[..., None] > 0.5, c, st)
    o = ink(o, np.exp(-((d - 0.1) / 0.7) ** 2) * (out < 3), 0.55, ROOT)
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32); o = o.astype(np.float32)
    for i in range(5):
        yy = 70 + i * (PAGE[1] - 140) / 4 - 26
        l2 = np.zeros(shape, np.float32); H2 = np.zeros(shape, np.float32)
        seam(H2, o, l2, along(w / 2, yy, w / 2, yy + 52)[0], rgb('#d9c79c'), 13.0, 4.5, 1.1)
        o = ink(o, l2, 0.7)
    edge = np.maximum(rect(x, y, 0, 1.2, w, h - 1.2, 4.0) + wob * 0.6, 0)
    write('leaves', np.clip(o, 0, 1), 1 - step(0.0, 0.7, edge))

def tab(name, base, dark, thread):
    w, h = 146, 92
    x, y = grid(w, h); shape = x.shape
    c, rough = leather(shape, 17 if name == 'tab' else 23, base, dark)
    d = -rect(x, y, -30, 1, w + 29, h - 4, 13.0)
    H = (3.6 * (1 - np.exp(-np.clip(d, 0, 99) / 3.6)) + rough * 0.8).astype(np.float32); line = np.exp(-((d - 0.7) / 0.85) ** 2).astype(np.float32)
    H -= 1.0 * np.exp(-((d - 9.6) / 0.9) ** 2); line = np.maximum(line, 0.42 * np.exp(-((d - 9.6) / 0.55) ** 2)).astype(np.float32)
    p = box_path(-40, 6.4, w + 34 , h - 14.6, 8.0); p = p[p[:, 0] > 2]
    cut = np.where(np.hypot(*np.diff(p, axis=0).T) > 5)[0] + 1
    for bit in np.split(p, cut):
        if len(bit) > 8: seam(H.astype(np.float32), c, line, bit, thread, 4.4, 3.2, 0.78)
    o = finish(c, H, line, 0.6, 0.72, 0.45)
    o = o * (1 - 0.55 * np.exp(-x / 7.0))[..., None]      # it comes out from under the cover
    a = 1 - step(-0.5, 0.5, -d)
    sh = 0.42 * (1 - step(0, 4.5, rect(x, y, -30, 3.4, w + 28.5, h - 4, 14.0)))
    write(name, mix(np.zeros(shape + (3,)), o, a), np.maximum(a, sh))

def strap():
    w, h = 74, 58
    x, y = grid(w, h); shape = x.shape
    c, rough = leather(shape, 9, '#5f3521', '#33190f')
    d = -rect(x, y, -20, 9, 70, h - 18, 4.0)
    H = (3.0 * (1 - np.exp(-np.clip(d, 0, 99) / 3.0)) + rough).astype(np.float32); line = np.exp(-((d - 0.6) / 0.8) ** 2).astype(np.float32)
    for yy in (14.4, h - 14.4): seam(H, c, line, along(1, yy, 42, yy)[0], THREAD * 0.9, 4.4, 3.2, 0.8)
    cb, rb = bronze(shape, 8)
    q = np.maximum(rect(x, y, 36, 3, 34, h - 6, 9.0), 7.0 - np.hypot(x - 36, y - h / 2) * 1.0)
    on = q < 0
    c = np.where(on[..., None], cb, c); H = np.where(on, 5.0 + 2.6 * step(0, 3.0, -q) + rb, H).astype(np.float32); line = np.where(on, 0, line); line = np.maximum(line, np.exp(-(q / 0.85) ** 2)).astype(np.float32)
    pieces = strand(None, None, *knot(54, h / 2, 13.0, 4, np.pi / 4), 1.7, 0.7, 1.3, 0.0)
    carve.carve(H, line, np.full(shape, 6.8, np.float32), pieces, on)
    a = np.maximum(1 - step(-0.5, 0.5, -d), 1 - step(-0.5, 0.5, q))
    o = finish(c, H, line, 0.6, 0.74, 0.45); o = o * (1 - 0.5 * np.exp(-x / 6.0))[..., None]
    write('strap', o, a)

def initial():
    w = h = 60
    x, y = grid(w, h); shape = x.shape
    d = -rect(x, y, 1.5, 1.5, w - 3, h - 3, 2.0)
    c = mix(rgb('#8f2f22'), rgb('#74241b'), fbm(shape, 14, 12, 5, 4)).astype(np.float32)
    pieces = []
    for q in ((w / 2, h / 2, 21.5, 4, np.pi / 4),): pieces += strand(None, None, *knot(*q), 1.9, 0.6, 1.0, 0.0)
    H = np.full(shape, -9.0, np.float32); l = np.zeros(shape, np.float32); lay(H, l, pieces)
    c = mix(c, rgb('#c4683f'), (H > -8) * np.clip(H, 0, 1) * 0.42); c = ink(c, l, 0.42)
    band = 1 - step(-0.3, 0.3, np.abs(d - 3.2) - 1.7)
    c = mix(c, mix(rgb('#b27f2f'), rgb('#e3bd68'), fbm(shape, 7, 7, 15, 3)), band)
    for at in (0.7, 5.4): c = ink(c, np.exp(-((d - at) / 0.62) ** 2), 0.9, ROOT)
    write('initial', c, 1 - step(-0.4, 0.4, -d))

def frame(name, w, wide, col, knots, corner, inner=0.30):
    x, y = grid(w, w); shape = x.shape
    d = -rect(x, y, 2, 2, w - 4, w - 4, 1.5)
    c = np.ones(shape + (3,), np.float32) * ROOT; a = np.zeros(shape, np.float32)
    tone = mix(col * 0.86, col * 1.12, fbm(shape, 9, 9, 6, 3))
    band = 1 - step(-0.3, 0.3, np.abs(d - 0.9 - wide / 2) - wide / 2)
    c = mix(c, tone, band); a = np.maximum(a, band * 0.96)
    inside = np.clip(d - wide - 1.8, 0, 99) * (d > wide + 1.8) + 99 * (d <= wide + 1.8)
    a = np.maximum(a, inner * np.exp(-inside / 3.4) * np.clip(1.4 - (x + y) / w, 0.25, 1))      # it lies a little deeper than the frame
    for at, k in ((0.5, 1.0), (wide + 1.4, 1.0)):
        l = np.exp(-((d - at) / 0.72) ** 2) * k
        c = ink(c, l, 1.0, ROOT * 0.8); a = np.maximum(a, l * 0.95)
    if knots:
        m = 2 + wide / 2 + 0.9
        for kx in (m + 3.2, w - m - 3.2):
            for ky in (m + 3.2, w - m - 3.2):
                H = np.full(shape, -9.0, np.float32); l = np.zeros(shape, np.float32)
                q = np.hypot(x - kx, y - ky) - 11.2
                on = 1 - step(-0.4, 0.4, q); c = mix(c, rgb('#ead7a6'), on); a = np.maximum(a, on)
                lay(H, l, strand(None, None, *knot(kx, ky, 9.8, 4, np.pi / 4), 1.5, 0.5, 1.0, 0.0))
                c = mix(c, tone, (H > -8) * np.clip(H, 0, 1) * 0.9); c = ink(c, l, 0.9, ROOT * 0.8)
                c = ink(c, np.exp(-((q + 0.2) / 0.6) ** 2), 0.9, ROOT * 0.8); a = np.maximum(a, np.exp(-((q + 0.2) / 0.6) ** 2))
    write(name, c, np.clip(a, 0, 1), corner=corner)

def medal(name, won):
    w = 132
    x, y = grid(w, w); shape = x.shape
    r = np.hypot(x - w / 2, y - w / 2); a = np.arctan2(y - w / 2, x - w / 2)
    c, rough = bronze(shape, 21, '#c79a50', '#7a5626') if won else oak(shape, 6, '#6e4c2e', '#3f2817')
    R = w / 2 - 5
    d = R - r
    H = (3.2 * step(0, 4.0, d) + rough * (1.0 if won else 0.8)).astype(np.float32); line = np.exp(-((d - 0.6) / 0.85) ** 2).astype(np.float32)
    # a plait round it
    band = (d > 5.5) & (d < 19.5)
    H -= 1.8 * (1 - step(-1.0, 0.3, np.abs(d - 12.5) - 7.0))
    for at in (4.6, 20.4): H += 1.5 * np.exp(-((d - at) / 1.1) ** 2)
    for at in (5.9, 19.1): line = np.maximum(line, 0.66 * np.exp(-((d - at) / 0.55) ** 2)).astype(np.float32)
    t = np.linspace(0, TAU, 1500); n = np.stack([np.cos(t), np.sin(t)], 1).astype(np.float32); p = (n * (R - 12.5) + w / 2).astype(np.float32)
    s = TAU * (R - 12.5); pieces = []
    for q, z in plait(p, n, 4.3, s / 7.0, 3): pieces += strand(H, line, q, z, 2.1, 0.8, 1.9, 0.0)
    H = H.astype(np.float32); carve.carve(H, line, H.copy(), pieces, band)
    # where the sign lies: a round of vellum let in, dull while it is under way
    q = d - 23.5
    cl = mix(rgb('#dcdcb6'), rgb('#c3c79c'), fbm(shape, 11, 11, 33, 4)) if won else mix(rgb('#ab9871'), rgb('#94825f'), fbm(shape, 11, 11, 33, 4))
    rl = 0
    inn = step(0.0, 0.7, q)
    c = mix(c, cl, inn); H = np.where(q > 0, H * 0 - 2.6 * step(0, 3.0, q) + 1.6 * step(6, 30, q) + rl * 0.7, H); line = np.maximum(np.where(q > 1.2, 0, line), np.exp(-((q) / 0.7) ** 2))
    H = H.astype(np.float32); line = line.astype(np.float32)
    if won:
        for i in range(4):
            b = i * np.pi / 2 + np.pi / 4; nail(H, line, c, x, y, w / 2 + np.cos(b) * (R - 12.5), w / 2 + np.sin(b) * (R - 12.5), 4.4, rgb('#e2bd70'), 3.0)
    o = finish(c, H, line, 0.62, 0.78, 0.45)
    al = 1 - step(-0.5, 0.5, -d)
    sh = 0.40 * (1 - step(0, 5.0, np.hypot(x - w / 2 - 1.0, y - w / 2 - 2.4) - R + 1.0))
    write(name, mix(np.zeros(shape + (3,)), o, al), np.maximum(al, sh))

def feat_board():
    w, h = 580, 164
    x, y = grid(w, h); shape = x.shape
    x0, y0, bw, bh = 62.0, 20.0, w - 78.0, h - 40.0
    c, rough = oak(shape, 15, '#835a35', '#4c301b')
    H = np.zeros(shape, np.float32); line = np.zeros(shape, np.float32)
    d = -rect(x, y, x0, y0, bw, bh, 9.0)
    H += 3.0 * step(0, 4.0, d); line = np.maximum(line, np.exp(-((d - 0.7) / 0.85) ** 2))
    # its rim: a strip of bronze
    cb, rb = bronze(shape, 3)
    rim = 1 - step(-0.3, 0.3, np.abs(d - 7.0) - 2.6)
    c = mix(c, cb, rim); H += 1.6 * rim * np.sqrt(np.clip(1 - ((d - 7.0) / 2.8) ** 2, 0, 1)); line = np.maximum(line, 0.9 * np.exp(-((np.abs(d - 7.0) - 2.9) / 0.6) ** 2))
    # where the words stand it is hollowed out a little and darker
    q = rect(x, y, x0 + 14, y0 + 13, bw - 27, bh - 26, 4.0)
    H -= 1.5 * (1 - step(-1.8, 0.2, q)); c = mix(c, c * 0.52, 1 - step(-1.6, -0.2, q)); line = np.maximum(line, 0.6 * np.exp(-((q + 0.2) / 0.55) ** 2))
    H = (H + rough * 0.8).astype(np.float32); line = line.astype(np.float32)
    # a knot at its far end, cut in
    kx, ky = x0 + bw - 40.0, h / 2
    pieces = strand(None, None, *knot(kx, ky, 25.0, 4, np.pi / 4), 2.5, 0.9, 2.2, 0.0)
    carve.carve(H, line, H - 0.6, pieces)
    for px, py in ((x0 + bw - 7, y0 + 7), (x0 + bw - 7, y0 + bh - 7)): nail(H, line, c, x, y, px, py, 4.0, rgb('#d9b063'), 5.0)
    o = finish(c, H, line, 0.55, 0.72, 0.45)
    a = 1 - step(-0.5, 0.5, -d)
    sh = 0.50 * (1 - step(-6.0, 13.0, rect(x, y, x0, y0 + 4, bw, bh, 14.0)))
    write('feat_board', mix(np.zeros(shape + (3,)), o, a), np.maximum(a, sh))

def sign(name, col, w, r, th):
    """The sign of the achievements' leaf: a medal with a knot in it, drawn with one line."""
    x, y = grid(w, w); shape = x.shape
    m = w / 2
    a = np.exp(-(np.clip(np.abs(np.hypot(x - m, y - m) - r) - th / 2, 0, 9) / 0.35) ** 2)
    p, _ = knot(m, m, r * 0.66, 4, np.pi / 4)
    d = np.full(shape, 99.0, np.float32)
    for q in p[::4]: d = np.minimum(d, np.hypot(x - q[0], y - q[1]))
    a = np.maximum(a, np.exp(-(np.clip(d - th * 0.40, 0, 9) / 0.35) ** 2))
    write(name, np.ones(shape + (3,), np.float32) * col, np.clip(a, 0, 1))

if __name__ == '__main__':
    def want(*n): return not ONLY or any(q in ONLY for q in n)
    if want('book'): cover()
    if want('leaves'): leaves()
    if want('tab', 'tab_on'): tab('tab', '#7a5231', '#4a2f1a', THREAD * 0.85); tab('tab_on', '#a03a29', '#6a2018', rgb('#e0c78d'))
    if want('strap'): strap()
    if want('initial'): initial()
    if want('frame'): frame('frame', 96, 5.0, OCH, True, 28)
    if want('tile', 'tile_on'): frame('tile', 48, 2.4, rgb('#b99555'), False, 10, 0.22); frame('tile_on', 48, 4.4, RED, False, 14, 0.22)
    if want('medal', 'medal_wait'): medal('medal', True); medal('medal_wait', False)
    if want('feat_board'): feat_board()
    if want('tab_feats', 'page_feats'): sign('tab_feats', rgb('#f0e3c4'), 34, 13.0, 1.9); sign('page_feats', rgb('#8a7048'), 48, 19.0, 2.0)
    old = os.path.join(OUT, 'book.json')
    if os.path.exists(old): SPEC.update({k: v for k, v in json.load(open(old)).items() if k not in SPEC})
    json.dump(SPEC, open(old, 'w', newline='\n'), indent=1)
