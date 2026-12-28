"""The studio's workbench: reading and writing sound, filters, envelopes, and the measurements every sound is judged by.
Only numpy and soundfile are needed; ffmpeg reads what soundfile cannot. Nothing here plays anything."""
import os, subprocess, json
import numpy as np
import soundfile as sf

SR = 44100
FF = os.environ.get("FF", "C:/dev/ffmpeg/bin/ffmpeg.exe")
HERE = os.path.dirname(os.path.abspath(__file__))
STUDIO = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(STUDIO))
WORK = os.path.join(STUDIO, "work")
GAME = os.path.join(ROOT, "game", "sounds")
SG = "C:/dev/SG/Sound Director"          # the 2D game's studio, read only


# ---------------------------------------------------------------- in and out

def read(path, mono=True, sr=SR):
    """A sound file as floats at our rate; mono, or (n, 2)."""
    p = subprocess.run([FF, "-v", "error", "-i", path, "-f", "f32le", "-ac", "1" if mono else "2", "-ar", str(sr), "-"], capture_output=True)
    if p.returncode: raise RuntimeError(path + ": " + p.stderr.decode(errors="replace")[:300])
    x = np.frombuffer(p.stdout, np.float32).astype(np.float64)
    return x if mono else x.reshape(-1, 2)


def write(path, x, sr=SR, q=6):
    """.ogg (Vorbis, quality q), .mp3 or .wav by the name's ending."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if path.endswith(".wav"):
        sf.write(path, x, sr, subtype="PCM_16")
        return
    ch = 1 if x.ndim == 1 else 2
    code = ["-c:a", "libvorbis", "-q:a", str(q)] if path.endswith(".ogg") else ["-c:a", "libmp3lame", "-b:a", "128k"]
    p = subprocess.run([FF, "-y", "-v", "error", "-f", "f32le", "-ac", str(ch), "-ar", str(sr), "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact", *code, path],
                       input=np.asarray(x, np.float32).tobytes(), capture_output=True)
    if p.returncode: raise RuntimeError(path + ": " + p.stderr.decode(errors="replace")[:300])


# ---------------------------------------------------------------- shaping

def db(v): return 20 * np.log10(np.maximum(1e-9, v))
def lin(d): return 10 ** (d / 20)


def spectrum_filter(x, gain_of_f, sr=SR, pad=None):
    """Any curve of loudness over pitch, laid on in one go (phase kept)."""
    n = len(x)
    pad = int(sr * 0.05) if pad is None else pad
    m = int(2 ** np.ceil(np.log2(n + 2 * pad)))
    y = np.zeros((m,) + x.shape[1:])
    y[pad:pad + n] = x
    g = gain_of_f(np.fft.rfftfreq(m, 1 / sr))
    F = np.fft.rfft(y, axis=0)
    y = np.fft.irfft(F * (g if x.ndim == 1 else g[:, None]), m, axis=0)
    return y[pad:pad + n]


def lowpass(x, f, order=2, sr=SR): return spectrum_filter(x, lambda w: 1 / np.sqrt(1 + (w / f) ** (2 * order)), sr)
def highpass(x, f, order=2, sr=SR): return spectrum_filter(x, lambda w: 1 / np.sqrt(1 + (f / np.maximum(w, 1e-3)) ** (2 * order)), sr)
def band(x, lo, hi, order=2, sr=SR): return lowpass(highpass(x, lo, order, sr), hi, order, sr)


def bell(x, f, gain_db, width=1.0, sr=SR):
    """A hill (or a hollow) in the pitch, width in octaves."""
    return spectrum_filter(x, lambda w: lin(gain_db * np.exp(-0.5 * (np.log2(np.maximum(w, 1) / f) / (width / 2)) ** 2)), sr)


def shelf(x, f, gain_db, sr=SR):
    """Everything above f raised or lowered."""
    return spectrum_filter(x, lambda w: lin(gain_db / (1 + (f / np.maximum(w, 1e-3)) ** 2)), sr)


def biquad(x, kind, f, q=1.0, sr=SR):
    """The browser's own filters (RBJ), as their answer in pitch: for what the browser version made in code."""
    w0 = 2 * np.pi * f / sr
    if kind in ("lowpass", "highpass"): al = np.sin(w0) / (2 * 10 ** (q / 20))
    else: al = np.sin(w0) / (2 * q)
    c = np.cos(w0)
    b = {"lowpass": [(1 - c) / 2, 1 - c, (1 - c) / 2], "highpass": [(1 + c) / 2, -(1 + c), (1 + c) / 2], "bandpass": [al, 0, -al]}[kind]
    a = [1 + al, -2 * c, 1 - al]
    n = len(x)
    m = int(2 ** np.ceil(np.log2(n + sr // 4)))
    z = np.exp(-2j * np.pi * np.arange(m // 2 + 1) / m)
    H = (b[0] + b[1] * z + b[2] * z * z) / (a[0] + a[1] * z + a[2] * z * z)
    return np.fft.irfft(np.fft.rfft(x, m) * H, m)[:n]


def rate(x, r):
    """Played r times as fast (higher and shorter), by a windowed sinc so that nothing folds back."""
    if abs(r - 1) < 1e-6: return x.copy()
    n = int(len(x) / r)
    t = np.arange(n) * r
    c = min(1.0, 1.0 / r)
    H = 16
    i0 = np.floor(t).astype(int)
    y = np.zeros((n,) + x.shape[1:])
    for k in range(-H + 1, H + 1):
        i = i0 + k
        d = t - i
        w = c * np.sinc(c * d) * (0.5 + 0.5 * np.cos(np.pi * np.clip(d / H, -1, 1)))
        ok = (i >= 0) & (i < len(x))
        v = np.where(ok if x.ndim == 1 else ok[:, None], x[np.clip(i, 0, len(x) - 1)], 0)
        y += v * (w if x.ndim == 1 else w[:, None])
    return y


def fade(x, a=0.001, b=0.02, sr=SR):
    y = x.copy()
    na, nb = min(len(x), int(a * sr)), min(len(x), int(b * sr))
    ra = np.sin(np.linspace(0, np.pi / 2, na)) if na else np.zeros(0)
    rb = np.cos(np.linspace(0, np.pi / 2, nb)) if nb else np.zeros(0)
    if x.ndim == 2: ra, rb = ra[:, None], rb[:, None]
    if na: y[:na] *= ra
    if nb: y[-nb:] *= rb
    return y


def trim(x, under=-55, before=0.002, after=0.02, sr=SR):
    """From the first to the last moment that is louder than `under` dB below the peak."""
    e = np.abs(x) if x.ndim == 1 else np.abs(x).max(1)
    on = np.nonzero(e > e.max() * lin(under))[0]
    if not len(on): return x
    return x[max(0, on[0] - int(before * sr)):on[-1] + int(after * sr)]


def lay(n_sec, *parts, sr=SR):
    """Layers on one another: (sound, at which second, how loud in dB)."""
    y = np.zeros(int(n_sec * sr))
    for x, at, g in parts:
        i = int(at * sr)
        m = min(len(x), len(y) - i)
        if m > 0: y[i:i + m] += x[:m] * lin(g)
    return y


def norm(x, peak=-1.0):
    m = np.abs(x).max()
    return x * (lin(peak) / m) if m > 0 else x


def loop(x, cross=0.8, sr=SR):
    """A piece that goes round without a seam: its end laid over its own beginning."""
    c = int(cross * sr)
    n = len(x) - c
    y = x[:n].copy()
    w = np.linspace(0, 1, c)
    if x.ndim == 2: w = w[:, None]
    y[:c] = x[:c] * np.sqrt(w) + x[n:n + c] * np.sqrt(1 - w)
    return y


# ---------------------------------------------------------------- measuring

BANDS = [(20, 125), (125, 250), (250, 500), (500, 1000), (1000, 2000), (2000, 4000), (4000, 8000), (8000, 20000)]


def weighted(x, sr=SR):
    """Roughly what the ear makes of it: the low end counts little, the middle a bit more (the 2D studio's measure)."""
    return spectrum_filter(x, lambda w: (1 / np.sqrt(1 + (100 / np.maximum(w, 1e-3)) ** 4)) * lin(4 / (1 + (1500 / np.maximum(w, 1e-3)) ** 2)), sr)


def frames(x, sec, hop, sr=SR):
    n, h = max(1, int(sec * sr)), max(1, int(hop * sr))
    c = np.concatenate([[0], np.cumsum(x * x)])
    i = np.arange(0, max(1, len(x) - n + 1), h)
    return np.sqrt(np.maximum(0, (c[np.minimum(i + n, len(x))] - c[i]) / n))


def loud50(x, sr=SR):
    """The loudest 50 thousandths of a second, as the ear weighs them, in dB."""
    if x.ndim == 2: x = x.mean(1)
    x = np.concatenate([x, np.zeros(max(0, int(0.05 * sr) - len(x)))])
    return float(db(frames(weighted(x, sr), 0.05, 0.005, sr).max()))


def measure(x, sr=SR):
    """What a sound is in numbers: length, peak, loudness, how quickly it comes and goes, where in pitch it lies."""
    m = x if x.ndim == 1 else x.mean(1)
    e = frames(m, 0.003, 0.0005, sr)
    pk = int(e.argmax())
    first = int(np.nonzero(e > e.max() * lin(-30))[0][0])
    near = int(np.nonzero(e > e.max() * lin(-3))[0][0])
    after = np.nonzero(e > e.max() * lin(-20))[0]
    F = np.abs(np.fft.rfft(m, max(len(m), 8192))) ** 2
    f = np.fft.rfftfreq(max(len(m), 8192), 1 / sr)
    s = F.sum() + 1e-30
    share = [float(F[(f >= a) & (f < b)].sum() / s) for a, b in BANDS]
    ln = np.log(np.maximum(F, 1e-30))[1:]
    return {"sec": round(len(m) / sr, 3), "peak": round(float(db(np.abs(x).max())), 1), "loud": round(loud50(m, sr), 1),
            "rms": round(float(db(np.sqrt((m * m).mean()))), 1),
            "attack_ms": round((near - first) * 0.5, 1), "to20_ms": round((after[-1] - pk) * 0.5, 1),
            "centre": int((F * f).sum() / s), "bands": [round(100 * v) for v in share],
            "flat": round(float(np.exp(ln.mean()) / (F[1:].mean() + 1e-30)), 4)}


def seam(x):
    """A loop's join: the step from the last sample to the first, against the steps the piece makes anyway."""
    m = x if x.ndim == 1 else x.mean(1)
    d = np.abs(np.diff(m))
    return round(float(abs(m[0] - m[-1]) / (np.percentile(d, 99) + 1e-12)), 2)


def row(name, m):
    return "%-26s %6.2fs pk %6.1f loud %6.1f att %5.1f to-20 %6.1f mid %5d | %s" % (name, m["sec"], m["peak"], m["loud"], m["attack_ms"], m["to20_ms"], m["centre"], " ".join("%2d" % b for b in m["bands"]))
