"""The clouds high up, one sheet that joins at its edges (1024 by 1024): python tools/sky/high.py [out folder], some forty seconds; needs numpy and Pillow. Our own, nothing taken from anywhere.
  -> game/sky/high.png  red: mares' tails, combed out by the wind and bent; green: flocks of small clouds in ranks; blue: broad soft patches, that say where there is anything; alpha: a thin veil"""
import sys, os
import numpy as np
from PIL import Image
N = 1024; F = np.float32
R = np.random.default_rng(8)
fx, fy = np.fft.fftfreq(N)[None, :] * N, np.fft.fftfreq(N)[:, None] * N

def cloudy(lo, hi, fall=1.6, sx=1., sy=1.):
    """Smooth noise of the sizes from one hi-th to one lo-th of the sheet, spread evenly over 0 to 1."""
    f = np.sqrt((fx * sx) ** 2 + (fy * sy) ** 2); g = np.where((f >= lo) & (f <= hi), np.maximum(f, 1) ** -fall, 0)
    v = np.fft.ifft2(np.fft.fft2(R.normal(size=(N, N))) * g).real; v = (v - v.mean()) / v.std()
    return (1 / (1 + np.exp(-1.7 * v))).astype(F)

def at(g, x, y):
    x = np.mod(x, N); y = np.mod(y, N); i = np.floor(x).astype(np.int32); j = np.floor(y).astype(np.int32); a = (x - i).astype(F); b = (y - j).astype(F); i %= N; j %= N; i2 = (i + 1) % N; j2 = (j + 1) % N
    return (g[j, i] * (1 - a) + g[j, i2] * a) * (1 - b) + (g[j2, i] * (1 - a) + g[j2, i2] * a) * b

ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
Y, X = np.mgrid[0:N, 0:N].astype(F)
# the wind up there: mostly one way, in long bends
turn = (cloudy(1, 3, 1.4) - .5) * 1.7 + (cloudy(3, 6, 1.8) - .5) * .55
ux, uy = np.cos(turn), np.sin(turn)
def comb(g, long, k):
    """Each bit drawn out down the wind, thinning as it goes; its end sinks and lags behind, so that it hooks."""
    o = np.zeros((N, N), F); w = 0.; x, y = X.copy(), Y.copy(); q = 1.
    for i in range(long):
        o += at(g, x, y) * q; w += q; q *= k
        a, b = at(ux, x, y), at(uy, x, y); x -= a * 2.4; y -= b * 2.4 + 1.1 * (i / long) ** 2.5
    return o / w
seed = ss(.60, .92, cloudy(18, 120, .9)) * ss(.62, .86, cloudy(4, 13, 1.))
tails = .6 * comb(seed, 70, .97) + .4 * comb(ss(.55, .95, cloudy(9, 50, 1.)) * ss(.62, .88, cloudy(4, 12, 1.)), 85, .975); fine = comb(cloudy(40, 220, .5), 50, .98)
fine = (fine - fine.mean()) / fine.std()
tails = tails / np.percentile(tails, 99.3)
tails = np.clip(tails * (1 + .20 * fine), 0, 1) ** 1.15
# flocks: each a round flake, larger and smaller, in ranks across the wind
n = 72; p = R.random((n, n, 2)).astype(F); big = R.uniform(.60, 1.15, (n, n)).astype(F)
bx, by = X + (cloudy(1, 4) - .5) * 60 + (cloudy(14, 60) - .5) * 9, Y + (cloudy(1, 4) - .5) * 60 + (cloudy(14, 60) - .5) * 9
cx, cy = bx / N * n, by / N * n; i, j = np.floor(cx).astype(int), np.floor(cy).astype(int); flakes = np.zeros((N, N), F)
for a in (-1, 0, 1):
    for b in (-1, 0, 1):
        q = p[(j + b) % n, (i + a) % n]; d = np.sqrt((i + a + .18 + .64 * q[..., 0] - cx) ** 2 + (j + b + .18 + .64 * q[..., 1] - cy) ** 2) / big[(j + b) % n, (i + a) % n]
        flakes = 1 - (1 - flakes) * (1 - ss(.80, .05, d))
rank = .5 + .5 * np.sin(2 * np.pi * (bx * 3 + by * 11) / N + (cloudy(2, 6) - .5) * 5)
crumb = cloudy(40, 260, .7); thick = cloudy(3, 12, 1.2)
flakes = np.clip((flakes * (.50 + .60 * rank) + (crumb - .5) * .45) * (.55 + .75 * thick), 0, 1) * ss(.12, .60, flakes)
patch = cloudy(1, 5, 1.3) * .75 + cloudy(5, 16, 1.2) * .25; patch = np.argsort(np.argsort(patch.ravel())).reshape(N, N).astype(F) / N / N
veil = comb(cloudy(2, 40, 1.5), 60, .985); veil = (veil - veil.min()) / (veil.max() - veil.min())
o = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'sky')
Image.fromarray((np.clip(np.stack([tails, flakes, patch, veil], -1), 0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(o, 'high.png'))
