"""python tools/sculpt/rite_bands.py <work>/rite : what is cut round the face of each rune stone, a band with runes in it that follows the stone's own edge and ends in a serpent's head, as on the stones of Uppland.
Made from the sculpted stones' own faces (rite.py: blotStone_1 to 5), written as game/ui/art/rite_bands.png, five cells side by side, each CW by CH metres with the ground at Z0:
r how far it is to the nearest cut line (0 on it, 1 at FAR metres), g inside the band, b how far along the band from its tail to its head, which is the way the blood goes (game/shaders/rite_stone.gdshader)."""
import sys, json, math, numpy as np
from PIL import Image, ImageDraw, ImageFilter
CW, CH, Z0, PX, FAR = 1.40, 2.30, -.10, 260, .030; W, H = int(CW * PX), int(CH * PX); S = 2; MID, WIDE = .068, .042      # the band's middle so far in from the edge, and half its breadth
stem = sys.argv[1]; J = json.load(open(stem + '.json')); B = open(stem + '.bin', 'rb').read()
# the later runes, sixteen of them, each on a field 1 wide and 1 high, y up. The words are ones that stand on real stones (Glavendrup, Noleby, Sparlosa): Thor hallow these runes; runes come from the gods; for a good year and peace; read the runes
R = {'f': [[(.35, 0), (.35, 1)], [(.35, .30), (.95, .72)], [(.35, .58), (.95, 1)]], 'u': [[(.15, 0), (.15, 1), (.62, .78), (.85, 0)]], 'þ': [[(.3, 0), (.3, 1)], [(.3, .80), (.85, .52), (.3, .24)]], 'o': [[(.5, 0), (.5, 1)], [(.1, .80), (.9, .58)], [(.1, .56), (.9, .34)]],
     'r': [[(.2, 0), (.2, 1), (.80, .78), (.2, .52), (.88, 0)]], 'k': [[(.3, 0), (.3, 1)], [(.3, .45), (.9, .92)]], 'h': [[(.5, 0), (.5, 1)], [(.08, .70), (.92, .34)], [(.08, .34), (.92, .70)]], 'n': [[(.5, 0), (.5, 1)], [(.10, .66), (.90, .36)]], 'i': [[(.5, 0), (.5, 1)]],
     'a': [[(.5, 0), (.5, 1)], [(.10, .36), (.90, .66)]], 's': [[(.22, 1), (.22, .48), (.78, .62), (.78, 0)]], 't': [[(.5, 0), (.5, 1)], [(.08, .68), (.5, 1), (.92, .68)]], 'b': [[(.2, 0), (.2, 1), (.78, .76), (.2, .51), (.82, .26), (.2, 0)]], 'm': [[(.5, 0), (.5, 1)], [(.06, 1), (.5, .58), (.94, 1)]],
     'l': [[(.5, 0), (.5, 1), (.92, .66)]], 'R': [[(.5, 0), (.5, 1)], [(.06, 0), (.5, .42), (.94, 0)]], ':': [[(.5, .26), (.5, .34)], [(.5, .66), (.5, .74)]]}
SAY = ['þur:uiki:þasi:runaR:til:ars:auk:friþaR:þur:uiki:þasi:runaR:', 'runaR:rakinkutu:raþu:runaR:þur:uiki:þasi:runaR:til:ars:', 'til:ars:auk:friþaR:runaR:rakinkutu:til:ars:auk:friþaR:', 'raþu:runaR:þaR:rakinkutu:þur:uiki:þasi:kuml:auk:runaR:', 'þur:uiki:runaR:til:ars:auk:friþaR:raþu:runaR:þur:uiki:']
def far(m):
    """how far every point is from the nearest one that is set (the nearest one is handed on from neighbour to neighbour, in ever shorter leaps)"""
    h, w = m.shape; Y, X = np.mgrid[0:h, 0:w].astype(np.int32); by, bx = np.where(m, Y, -30000), np.where(m, X, -30000); best = (by - Y).astype(np.int64) ** 2 + (bx - X).astype(np.int64) ** 2; k = 1 << int(math.ceil(math.log2(max(h, w)))) - 1
    while k:
        for dy in (-k, 0, k):
            for dx in (-k, 0, k):
                if not dy and not dx or abs(dy) >= h or abs(dx) >= w: continue
                y0, y1, x0, x1 = max(0, -dy), min(h, h - dy), max(0, -dx), min(w, w - dx); a, b = np.s_[y0:y1, x0:x1], np.s_[y0 + dy:y1 + dy, x0 + dx:x1 + dx]; cy, cx = by[b].copy(), bx[b].copy(); d = (cy - Y[a]).astype(np.int64) ** 2 + (cx - X[a]).astype(np.int64) ** 2; q = d < best[a]; best[a] = np.where(q, d, best[a]); by[a] = np.where(q, cy, by[a]); bx[a] = np.where(q, cx, bx[a])
        k //= 2
    return np.sqrt(best)
def soft1(a, s): k = np.exp(-.5 * (np.arange(-int(3 * s), int(3 * s) + 1) / s) ** 2); k /= k.sum(); r = len(k) // 2; return np.stack([np.convolve(np.pad(a[:, c], r, mode='edge'), k, 'valid') for c in range(a.shape[1])], 1)
def soft(a, s): return soft1(soft1(a, s).T, s).T
def curve(P, k=14):
    P = np.array(P, float); Q = np.r_[[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]; o = []
    for i in range(1, len(Q) - 2):
        for t in np.linspace(0, 1, k, endpoint=i == len(Q) - 3): a, b, c, d = Q[i - 1:i + 3]; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return o
def face(i):
    q = J['blotStone_%d' % (i + 1)]['lods'][0]; v = np.frombuffer(B, np.uint8, q['v'] * 16, q['vo']).reshape(-1, 16); p = v[:, :6].copy().view('<i2').astype(float) * q['q']; f = np.frombuffer(B, '<u4', q['t'] * 3, q['io']).reshape(-1, 3)
    im = Image.new('L', (W * S, H * S)); d = ImageDraw.Draw(im); P = lambda a: ((a[0] + CW / 2) * PX * S, (CH + Z0 - a[2]) * PX * S)
    for t in f:
        if (np.abs(p[t, 1] + .150) < .012).all(): d.polygon([P(a) for a in p[t]], fill=255)
    return np.asarray(im.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))) > 0
out = np.zeros((H, W * 5, 3), np.uint8)
for i in range(5):
    m = face(i); low = np.zeros_like(m); low[int((CH + Z0 - .06) * PX * S):] = 1      # the part of the band that would be under the turf is left out
    e = soft(far(~np.pad(m, 1))[1:-1, 1:-1] / (PX * S), 5 * S); e = np.where(m, e, 0); cz = .82; cy, cx = (CH + Z0 - cz) * PX * S, W * S / 2
    im = Image.new('L', (W * S, H * S)); d = ImageDraw.Draw(im); wd = 2
    # where the band goes: outward from the middle to MID from the edge at every angle, then smoothed, and its two lines laid off to either side of it
    n = 1400; T = np.radians(np.linspace(-168, 168, n)); M = []
    for a in T:
        r = np.arange(4, 1.5 * PX * S); X = cx + np.sin(a) * r; Y = cy - np.cos(a) * r; k = (X > 0) & (X < W * S - 1) & (Y > 0) & (Y < H * S - 1); hit = np.nonzero(e[Y[k].astype(int), X[k].astype(int)] > MID)[0]; j = hit[-1] if len(hit) else 0; M.append((X[j], Y[j]))
    M = soft1(np.array(M), 26); z = CH + Z0 - M[:, 1] / (PX * S); top = np.argmax(z); k0 = np.nonzero(z[:top] < .24)[0]; k1 = np.nonzero(z[top:] < .40)[0]; k0 = k0[-1] if len(k0) else 0; k1 = top + k1[0] if len(k1) else n - 1; ang = T[k0:k1]; M = M[k0:k1]
    seg = np.r_[0, np.cumsum(np.hypot(*np.diff(M, axis=0).T))]; q = np.linspace(0, seg[-1], n); M = np.stack([np.interp(q, seg, M[:, c]) for c in (0, 1)], 1); ang = np.interp(q, seg, ang); M = soft1(M, 14); D = np.gradient(M, axis=0); D /= np.hypot(*D.T)[:, None]; N = np.stack([D[:, 1], -D[:, 0]], 1); O, I = M + N * WIDE * PX * S, M - N * WIDE * PX * S; seg = np.r_[0, np.cumsum(np.hypot(*np.diff(M, axis=0).T))]; long = seg[-1]
    tail = np.clip(seg / (.20 * PX * S), 0, 1)[:, None]; O2, I2 = (M + (O - M) * tail, M + (I - M) * tail); d.line([tuple(q) for q in O2], fill=255, width=wd); d.line([tuple(q) for q in I2], fill=255, width=wd)
    # the head: it turns in under the band and bites, with an almond eye and a lip that curls
    e0 = M[-1]; t = M[-1] - M[-30]; t /= np.hypot(*t); s = np.array([t[1], -t[0]]); s = s if np.dot(I[-1] - O[-1], s) > 0 else -s; w = np.hypot(*(O[-1] - I[-1])) / 2 * 1.3; h = lambda a, b: tuple(e0 + t * w * a + s * w * b); up = lambda L: [h(a, b) for a, b in L]
    crv = lambda L: [tuple(q) for q in curve(up(L))]
    d.line(crv([(0, -1), (.7, -1.25), (1.5, -1.1), (2.4, -.35), (3.1, .35), (3.3, 1.0), (2.8, 1.25)]), fill=255, width=wd); d.line(crv([(0, 1), (.6, 1.3), (1.2, 1.15), (1.7, .75), (2.2, .75), (2.6, .95)]), fill=255, width=wd); d.line(crv([(1.0, -.35), (1.35, -.62), (1.85, -.38), (1.5, -.12), (1.0, -.35)]), fill=255, width=wd); d.line(up([(0, -1), (.12, 0), (0, 1)]), fill=255, width=wd); d.line(crv([(.5, -1.15), (.1, -1.9), (-.7, -2.0), (-1.1, -1.55)]), fill=255, width=wd)
    # the runes, standing on the band's inner line and reaching to the outer
    adv = .050 * PX * S; x = .15 * PX * S; j = 0; say = SAY[i]
    while x < long - .05 * PX * S:
        for L in R[say[j % len(say)]]:
            q = []
            for a, b in L:
                u = np.interp(x + (a - .5) * adv * .78, seg, np.arange(n)); k0 = int(min(u, n - 2)); fr = u - k0; o_ = O[k0] * (1 - fr) + O[k0 + 1] * fr; i_ = I[k0] * (1 - fr) + I[k0 + 1] * fr; q.append(tuple(i_ + (o_ - i_) * (.10 + .80 * b)))
            d.line(q, fill=255, width=wd)
        x += adv * (.62 if say[j % len(say)] in ':i' else 1); j += 1
    line = np.asarray(im) > 100; line &= ~low; dist = far(line) / (PX * S); ig = Image.new('L', (W * S, H * S)); ImageDraw.Draw(ig).polygon([tuple(q) for q in O2] + [tuple(q) for q in I2[::-1]], fill=255); g = (np.asarray(ig) > 0) & ~low; yy, xx = np.mgrid[0:H * S, 0:W * S]; an = np.arctan2(xx - cx, cy - yy); along = np.clip(np.interp(an, ang, seg / long), 0, 1); hd = np.hypot(xx - h(1.6, 0)[0], yy - h(1.6, 0)[1]) < w * 2.4; along = np.where(hd, 1, along)
    dn = lambda a: a.reshape(H, S, W, S).mean((1, 3)); out[:, i * W:(i + 1) * W] = np.stack([np.clip(dn(np.minimum(dist, FAR) / FAR), 0, 1), dn(g * 1.0), dn(along)], 2) * 255
Image.fromarray(out).save('game/ui/art/rite_bands.png', optimize=True); print(out.shape)
