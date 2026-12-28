"""A villager's portrait, second half: the maps of pose.py drawn over. Flat colour in patches, three planes of light with cool shadows, a warm ink line that swells on the shadow side, black where it lies
deep, grain.  python tools/art/portraits/paint.py <folder of maps> <out folder> [name ..]"""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
INK = np.array([.150, .098, .075])
def box(a, r):
    """the mean of (2r+1) squared about each point"""
    if r < 1: return a
    for ax in (0, 1):
        p = np.pad(a, [(r + 1, r) if i == ax else (0, 0) for i in range(a.ndim)], mode='edge'); c = np.cumsum(p, ax, dtype=np.float64); n = a.shape[ax]
        a = (np.take(c, range(2 * r + 1, 2 * r + 1 + n), ax) - np.take(c, range(0, n), ax)) / (2 * r + 1)
    return a
def soft(a, s):
    """a gaussian, near enough"""
    r = max(1, int(round(s * .87)))
    return box(box(box(a, r), r), r) if s >= .6 else a
def step(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def cloud(shape, cell, seed):
    """soft noise, -1 to 1"""
    R = np.random.RandomState(seed); h, w = shape; g = R.uniform(-1, 1, (int(h / cell) + 3, int(w / cell) + 3)).astype(np.float32); im = Image.fromarray(g).resize((int(g.shape[1] * cell), int(g.shape[0] * cell)), Image.BICUBIC); return np.asarray(im)[:h, :w]
def patches(c, r, A):
    """Kuwahara: each point takes the calmest of the four squares it is a corner of, so that colour lies in patches as a brush leaves it; never from outside the figure (A)"""
    n = 2 * r; c = np.pad(c, ((n, n), (n, n), (0, 0)), mode='edge'); A = np.pad(A, n, mode='edge'); m = box(c, r); q = box((c ** 2).sum(2), r) - (m ** 2).sum(2) + 9 * (box(A, r) < .999); best, out = q + .0, m
    for dy in (-r, r):
        for dx in (-r, r): v = np.roll(q, (dy, dx), (0, 1)); s = v < best; best = np.where(s, v, best); out = np.where(s[..., None], np.roll(m, (dy, dx), (0, 1)), out)
    out = np.where((best > 5)[..., None], c, out); return out[n:-n, n:-n]
def shift(a, dx, dy):
    """the picture led astray by so much at each point, as a hand does"""
    h, w = a.shape[:2]; Y, X = np.mgrid[0:h, 0:w]; x = np.clip(X + dx, 0, w - 1.001); y = np.clip(Y + dy, 0, h - 1.001); x0, y0 = x.astype(int), y.astype(int); u, v = x - x0, y - y0
    if a.ndim == 3: u, v = u[..., None], v[..., None]
    return (a[y0, x0] * (1 - u) + a[y0, x0 + 1] * u) * (1 - v) + (a[y0 + 1, x0] * (1 - u) + a[y0 + 1, x0 + 1] * u) * v
def edge(a, tol):
    """where the value jumps to the right or below, wrap left out"""
    e = np.zeros(a.shape, bool); e[:, :-1] |= np.abs(a[:, 1:] - a[:, :-1]) > tol; e[:-1] |= np.abs(a[1:] - a[:-1]) > tol; return e
def stroke(e, width, k):
    """a line of so many (finished) pixels along the marks e; width may differ from place to place"""
    r = int(np.ceil(np.max(width) * k / 2 + 1)); D = np.full(e.shape, 99., np.float32); p = np.pad(e, r); h, w = e.shape
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            d = (dx * dx + dy * dy) ** .5
            if d <= r: D = np.where(p[r + dy:r + dy + h, r + dx:r + dx + w], np.minimum(D, d), D)
    return 1 - step(-.6, .6, D - width * k / 2)
def paint(folder, name, out, o=None):
    o = o or {}; z = np.load('%s/%s.npz' % (folder, name)); col, nor, lit, ao, ID = (z[k].astype(np.float32) for k in ('col', 'nor', 'lit', 'ao', 'id')); H, W = col.shape[:2]; k = W / 480; seed = sum(map(ord, name))
    A = col[..., 3]; a = np.maximum(A, 1e-3)[..., None]; c = np.clip(col[..., :3] / a, 0, 1) ** (1 / 2.2); L = np.clip(lit[..., 0] / a[..., 0], 0, 1); O = np.clip(ao[..., 0] / a[..., 0], 0, 1); N = nor[..., :3] / a * 2 - 1; N[A < .02] = (0, 0, 1)
    mesh, isle, deep = np.round(ID[..., 0]), ID[..., 1], np.where(ID[..., 3] > 0, ID[..., 2], 9.)
    # colour in patches
    c = patches(c, max(1, int(1.3 * k)), A); g = c.mean(2, keepdims=True); c = np.clip(g + (c - g) * o.get('sat', .92), 0, 1); red = step(1.75, 2.6, c[..., 0] / (c[..., 1] + .02)) * (c[..., 0] > .35); c[..., 1:] += (.10 * red * (not o.get('woman')))[..., None]
    # what is skin, and which loose pieces of the head are his eyes
    skin = np.zeros((H, W), bool); eyes = skin.copy(); pupils = []; wear = [str(q) for q in z['wear']]; first = mesh == 1 + next((i for i, q in enumerate(wear) if q.startswith('head') and 'hair' not in q), 0); F = col[..., :3] / a
    key = np.where(first, np.round(isle, 4), -1.); u, inv, cnt = np.unique(key, return_inverse=True, return_counts=True); inv = inv.reshape(H, W)
    for i in range(len(u)):
        if u[i] < 0 or cnt[i] < 45 * k * k: continue
        q = inv == i; f = F[q]; v = f.mean(0); white = ((f[:, 0] > .30) & (f[:, 2] > .72 * f[:, 0])).mean(); black = (f.max(1) < .03).mean()
        if cnt[i] > 1200 * k * k and v[0] > .2 and v[0] > 1.6 * v[2]: skin |= q
        elif white > .08 and black > .02: eyes |= q; b = np.argwhere(q & (F.max(2) < .03)); pupils.append((np.median(b[:, 0]), np.median(b[:, 1])))
    sk = soft(skin.astype(float), 1.0 * k)
    if o.get('woman'):      # no freckles in the shadow under her nose: there they make a moustache
        x, y, u = z['nose']; Y, X = np.mgrid[0:H, 0:W]; q = (1 - step(.8, 1.25, np.hypot((X - x) / (2.7 * u), (Y - y) / (1.6 * u)))) * skin; b = soft(c * skin[..., None], 4 * k) / np.maximum(soft(skin.astype(float), 4 * k), .05)[..., None]; q = q * step(.97, .90, c.mean(2) / np.maximum(b.mean(2), .02)); c = c * (1 - q[..., None]) + b * 1.04 * q[..., None]
    # the model's own dark hollows taken half out of his skin: the light here is drawn, not baked
    if skin.any(): g = c.mean(2); g = soft(g * skin, 4 * k) / np.maximum(soft(skin.astype(float), 4 * k), .05); f = np.clip(np.median(g[skin]) / np.maximum(g, .05), 1, 1.9) ** .75; c = np.where(skin[..., None], np.clip(c * f[..., None], 0, 1), c)
    # three planes of light, their edges cut by a hand
    wob = (cloud((H, W), 26 * k, seed) * .055 + cloud((H, W), 7 * k, seed + 1) * .03) * (1 - .55 * sk); coat = np.isin(mesh, [i + 1 for i, q in enumerate(wear) if q.startswith(('tunic', 'dress', 'robe', 'cloak', 'apron')) and 'trim' not in q]); L2 = soft(L, 2.2 * k); l = np.where(coat, L2, soft(L, 1.3 * k)) * (1 - sk) + soft(L, (3.4 if o.get('young') else 2.2) * k) * sk + wob; w_ = .03 + .03 * sk
    half, light = step(.20 - w_, .20 + w_, l), step(.58 - w_ - .13 * coat, .58 + w_ + .13 * coat, l + (.12 if o.get('young') else 0) * sk); high = step(.93, .97, soft(L, 1.0 * k) + wob * .4) * (1 - sk); half = np.maximum(half, eyes); light = np.maximum(light, eyes * .55)
    K = sk[..., None]; shade = np.array([.63, .56, .62]) * (1 - K) + np.array([.74, .55, .54]) * K; mid = np.array([.87, .82, .85]) * (1 - K) + np.array([.93, .83, .80]) * K; sun = np.array([1.13, 1.10, 1.02])
    m = shade + (mid - shade) * half[..., None] + (sun - mid) * light[..., None] * half[..., None]; c = c ** .94
    p = c * m * (1 + .10 * high[..., None]); p += (1 - half[..., None]) * (1 - K) * np.array([.010, .008, .032])
    p *= (1 - .30 * (1 - step(.30, .62, soft(O, 1.2 * k) + wob * .8)))[..., None]
    # a thin warm light along the far side, in the shadow
    d = A - shift(np.pad(A, 0), np.full((H, W), 5.0 * k), np.full((H, W), -1.5 * k)); rim = step(.35, .75, soft(np.clip(d, 0, 1), .8 * k)) * step(.35, .7, N[..., 0]) * (1 - light); p = p * (1 - rim[..., None] * .55) + np.array(o.get('rim', [.93, .66, .38])) * (.45 + .55 * c) * rim[..., None] * .55
    # the line
    tuft = np.isin(mesh, [i + 1 for i, q in enumerate(wear) if 'hair' in q or 'trim' in q or q.startswith('head') or q == 'body'])
    inside = A > .5; dark = soft(1 - half, 6 * k); swell = 1 + .28 * cloud((H, W), 18 * k, seed + 2)
    e_mesh = edge(mesh, .5) & inside; jump = edge(deep, .022) & inside; e_isle = edge(isle, 1e-4) & inside & ~e_mesh & tuft; sk1 = skin.copy(); sk1[:, :-1] &= skin[:, 1:]; sk1[:-1] &= skin[1:]; e_isle &= ~sk1
    n1 = soft(N, .8 * k); r = max(1, int(1.2 * k)); bend = np.zeros((H, W)); bend[r:-r, r:-r] = (n1[r:-r, 2 * r:, 0] - n1[r:-r, :-2 * r, 0]) + (n1[:-2 * r, r:-r, 1] - n1[2 * r:, r:-r, 1])      # below 0: a furrow
    furrow = step(.42, .95, -bend)
    outer = stroke(edge(inside.astype(float), .5), (3.4 + 2.2 * step(-.2, .8, N[..., 0] - .5 * N[..., 1])) * swell, k)
    body = stroke(e_mesh | jump, (1.25 + 1.3 * dark) * swell, k); thin = stroke(e_isle, (.55 + 1.0 * dark) * swell, k); ink = np.maximum(np.maximum(body * .95, thin * .72), furrow * (.45 + .35 * dark))
    lid = np.zeros((H, W), bool); lid[1:] = eyes[1:] & ~eyes[:-1]; ink = np.maximum(ink * (1 - .8 * soft(eyes.astype(float), .5 * k)), stroke(lid, np.full((H, W), 2.1), k))      # the lashes above
    for i in range(0, len(z['pen']), 24):      # what the pen puts into the face
        q = z['pen'][i:i + 24]; x0, y0, x1, y1 = int(max(0, q[:, 0].min() - 6 * k)), int(max(0, q[:, 1].min() - 6 * k)), int(min(W, q[:, 0].max() + 6 * k)), int(min(H, q[:, 1].max() + 6 * k))
        if x1 <= x0 or y1 <= y0: continue
        Y, X = np.mgrid[y0:y1, x0:x1]; best = np.zeros(X.shape)
        for a_, b_ in zip(q[:-1], q[1:]):
            ix, iy = int(np.clip(a_[0], 0, W - 1)), int(np.clip(a_[1], 0, H - 1))
            if deep[iy, ix] < a_[2] - .02 or not (skin[iy, ix] if q[0, 5] < 1000 else mesh[iy, ix] == q[0, 5] - 999): continue      # behind his nose, or under his hair
            v = b_[:2] - a_[:2]; t = np.clip(((X - a_[0]) * v[0] + (Y - a_[1]) * v[1]) / max(1e-6, v @ v), 0, 1); d = np.hypot(X - a_[0] - t * v[0], Y - a_[1] - t * v[1]); best = np.maximum(best, 1 - step(-.6, .6, d - (a_[3] + (b_[3] - a_[3]) * t) * k / 2))
        ink[y0:y1, x0:x1] = np.maximum(ink[y0:y1, x0:x1], best * q[0, 4])
    ink = np.maximum(ink, .9 * (1 - step(.10, .24, soft(O, 1.0 * k) + wob * .5)) * (1 - light))      # black where it lies deep
    dx, dy = cloud((H, W), 15 * k, seed + 3) * .7 * k, cloud((H, W), 15 * k, seed + 4) * .7 * k; ink = shift(ink, dx, dy)
    p = p * (1 - ink[..., None]) + INK * ink[..., None]
    for y, x in pupils: Y, X = np.mgrid[0:H, 0:W]; q = (1 - step(-.6, .6, np.hypot(X - x + 1.25 * k, Y - y + 1.35 * k) - .82 * k)) * eyes; p = p * (1 - q[..., None]) + np.array([1., .98, .92]) * q[..., None]      # the sky in his eye
    # grain
    R = np.random.RandomState(seed); gr = soft(R.normal(0, 1, (H, W)), .7 * k) * 1.6 * k ** .5 + cloud((H, W), 3 * k, seed + 5) * .5; p *= (1 + .028 * gr)[..., None]
    al = A; rgb = p * al[..., None] ; oa = np.maximum(al, outer); rgb = rgb * (1 - outer[..., None]) + INK * outer[..., None]; rgb = np.where(oa[..., None] > .003, rgb / np.maximum(np.maximum(al * (1 - outer) + outer, .003), .003)[..., None], INK); oa = al * (1 - outer) + outer
    im = np.clip(np.dstack([rgb * oa[..., None], oa]), 0, 1); f = Image.fromarray((im * 255 + .5).astype('uint8'), 'RGBA' if False else None)
    q = np.asarray(Image.fromarray((im[..., :3] * 255 + .5).astype('uint8')).resize((480, 576), Image.LANCZOS), float) / 255; al = np.asarray(Image.fromarray((oa * 255 + .5).astype('uint8')).resize((480, 576), Image.LANCZOS), float) / 255
    q = np.where(al[..., None] > .01, q / np.maximum(al, .01)[..., None], INK); Image.fromarray((np.clip(np.dstack([q, al]), 0, 1) * 255 + .5).astype('uint8')).save('%s/%s.png' % (out, name)); print('PAINTED', name)

if __name__ == '__main__':
    d, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True)
    for n in sys.argv[3:] or sorted(f[:-4] for f in os.listdir(d) if f.endswith('.npz')): paint(d, n, out)
