"""Pictures of a land before it is in the game: from above, and as an eye would see it (columns marched outward over the heights, quick and rough, enough to judge an outline by)."""
import numpy as np
from PIL import Image
from base import bil


def eye(H, C, x0, z0, step, at, to, W=1720, Hh=720, fov=54, far=1500, sky=(176, 206, 226)):
    """at, to: (x, y, z). H: heights with what stands on them; C: colours of the same size (0 to 255), already lit."""
    a, b = np.array(at, float), np.array(to, float)
    f = b - a
    yaw, pitch = np.arctan2(f[0], f[2]), np.arctan2(f[1], np.hypot(f[0], f[2]))
    F = Hh / 2 / np.tan(np.radians(fov) / 2)
    im = np.zeros((Hh, W, 3), np.float32)
    im[:] = np.array(sky, np.float32)
    im *= np.linspace(.86, 1.06, Hh)[:, None, None]
    u = (np.arange(W) - W / 2) / F
    dx, dz = np.sin(yaw) - u * np.cos(yaw), np.cos(yaw) + u * np.sin(yaw)
    low = np.full(W, Hh, int)
    d = 1.0
    rows = np.arange(Hh)[:, None]
    hor = Hh / 2 + np.tan(pitch) * F
    while d < far and (low > 0).any():
        x, z = a[0] + dx * d, a[2] + dz * d
        i, j = (x - x0) / step, (z - z0) / step
        on = (i >= 0) & (j >= 0) & (i < H.shape[1] - 1) & (j < H.shape[0] - 1)
        ii, jj = np.clip(i, 0, H.shape[1] - 1).astype(int), np.clip(j, 0, H.shape[0] - 1).astype(int)
        h = np.where(on, H[jj, ii], -1.)
        c = np.where(on[:, None], C[jj, ii], np.array([70, 122, 150.]))
        sea = h <= 0
        h = np.maximum(h, 0)
        c = np.where(sea[:, None], np.array([72, 128, 156.]), c)
        fog = 1 - np.exp(-d / 2600)
        c = c * (1 - fog) + np.array(sky) * fog
        y = np.clip(hor - (h - a[1]) / d * F, 0, Hh).astype(int)
        m = (rows >= y[None]) & (rows < low[None])
        if m.any(): im[m] = np.broadcast_to(c[None], im.shape)[m]
        low = np.minimum(low, y)
        d += max(.35, d * .0022)
    return Image.fromarray(np.clip(im, 0, 255).astype(np.uint8))


def lit(H, step, C, sun=(.55, .62, .56)):
    gz, gx = np.gradient(np.clip(H, -1, None), step)
    n = np.stack([-gx, np.ones_like(H), -gz], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    s = np.array(sun) / np.linalg.norm(sun)
    k = np.clip((n * s).sum(-1), 0, 1)
    return C * (.50 + .72 * k)[..., None] * np.array([1.03, 1.0, .95])


def ground(H, D, step):
    gz, gx = np.gradient(H, step)
    up = np.hypot(gx, gz)
    C = np.zeros(H.shape + (3,)); C[:] = [122, 156, 78]
    C[(D < 11) & (H < 1.7)] = [226, 205, 160]
    C[up > .95] = [206, 199, 180]
    C[H <= 0] = [84, 148, 176]; C[H < -2] = [58, 116, 156]
    return C
