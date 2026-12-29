"""A choir of our own: men and women who sing without words (2026-12-29), Doug, SD's. No recording and no model: each singer is reckoned, a throat's pulses through a mouth, with an own pitch that wanders, an own size of mouth, an own moment to begin.
    sing(n, bpm, "D3:w | A3:h ...", who="men", many=8, vowel=("o", "a"), seed=1) -> stereo, n samples long, circular (what hangs over the end is laid under the beginning)
Resonances: the well known tables of sung vowels (bass, tenor, alto, soprano)."""
from band import *

# (Hz, dB, width) of five resonances
MOUTH = {"men": {"u": ((350, 0, 45), (620, -17, 80), (2400, -31, 110), (2675, -28, 130), (2950, -36, 130)), "o": ((400, 0, 50), (770, -10, 85), (2400, -20, 110), (2600, -20, 130), (2900, -34, 130)), "a": ((620, 0, 70), (1060, -6, 85), (2350, -11, 120), (2600, -12, 130), (2900, -22, 140)), "m": ((250, 0, 60), (900, -30, 200), (1300, -32, 200), (2300, -40, 250), (2900, -48, 250))},
         "women": {"u": ((345, 0, 60), (720, -13, 80), (2700, -32, 170), (3300, -36, 180), (4500, -55, 200)), "o": ((450, 0, 75), (820, -9, 90), (2800, -22, 130), (3600, -26, 150), (4950, -48, 170)), "a": ((800, 0, 85), (1170, -5, 100), (2850, -20, 130), (3600, -24, 150), (4950, -46, 170)), "m": ((280, 0, 70), (1000, -28, 200), (1500, -32, 200), (2600, -40, 250), (3300, -48, 250))}}


def mouth(who, v, size):
    f = np.arange(0, 9000, 5.0); g = np.zeros(len(f))
    for hz, d, w in MOUTH[who][v]: hz = hz * size; w = w * 1.6; g += lin(d) / np.sqrt(1 + ((f - hz) / w) ** 2)
    return f, g * 1 / np.sqrt(1 + (f / 4200) ** 6)


def one(n, bpm, notes, who, vowel, r, straight, air, slide, rise=(.22, .4), fall=(.25, .5)):
    """A singer's line."""
    q = 100; m = int(n / SR * q); T = np.arange(m) / q; beat = 60 / bpm; late = r.normal(.03, .035); L = [(at * beat + late + r.normal(0, .012), d * beat, midi_) for at, d, midi_ in notes]
    if not L: return np.zeros(n)
    cents = r.normal(0, 7); own = r.uniform(.94, 1.07); pitch = np.full(m, np.nan); amp = np.zeros(m)
    for k, (a, d, p) in enumerate(L):
        i, j = int(a * q), int((a + d) * q); nxt = L[(k + 1) % len(L)][0] + (n / SR if k + 1 == len(L) else 0); joined = nxt - (a + d) < .12; idx = np.arange(i, j) % m; pitch[idx] = p; u = np.linspace(0, 1, len(idx)); t = np.arange(len(idx)) / q
        prev = L[k - 1]; tied = (a - (prev[0] + prev[1])) % (n / SR) < .12 if len(L) > 1 else False
        e = np.minimum(1, t / r.uniform(*rise)) ** 1.3 if not tied else .8 + .2 * np.minimum(1, t / .15); tail = r.uniform(*fall) if not joined else .08; e = e * (np.minimum(1, (d - t) / tail).clip(0, 1) ** 1.2 if not joined else 1); e = e * (.82 + .18 * np.sin(np.pi * u)); amp[idx] = np.maximum(amp[idx], e)
    ok = np.flatnonzero(~np.isnan(pitch)); pitch = np.interp(np.arange(m), np.concatenate([ok - m, ok, ok + m]), np.tile(pitch[ok], 3))
    k = np.hanning(max(3, int(slide * q))); k /= k.sum(); w = len(k); pitch = np.convolve(np.concatenate([pitch[-w:], pitch, pitch[:w]]), k, "same")[w:-w]
    def drift(sec, size): c = int(n / SR / sec) + 1; v = r.normal(0, size, c); return np.interp(T, np.linspace(0, n / SR, c + 1), np.append(v, v[0]))
    vib = r.uniform(4.9, 5.9); deep_ = r.uniform(.5, 1.2) * (1 - straight); turn_ = round(vib * n / SR) / (n / SR)
    pitch = pitch + (cents + drift(.5, 6) + drift(.09, 2.5) + 22 * deep_ * np.sin(2 * np.pi * turn_ * T + r.uniform(0, 6)) * np.clip(drift(1.7, .5) + .8, 0, 1.5)) / 100
    f = 440 * 2 ** ((pitch - 69) / 12); f = f * (round(float(f.mean()) * n / SR) / (float(f.mean()) * n / SR)); t = np.arange(n) / SR; F = np.interp(t, np.append(T, n / SR), np.append(f, f[0])); A = np.interp(t, np.append(T, n / SR), np.append(amp, amp[0])); phase = np.cumsum(F) / SR
    fa, ga = mouth(who, vowel[0], own); _, gb = mouth(who, vowel[1], own); mix_ = np.clip(.5 + drift(3.1, .5), 0, 1); mix_ = np.interp(t, np.append(T, n / SR), np.append(mix_, mix_[0])).astype(np.float32); y = np.zeros(n, np.float32); phase = phase % 1.0 if False else phase
    for h in range(1, int(min(46, 7500 / f.min())) + 1):
        hz = np.minimum(F * h, 8900); g = (np.interp(hz, fa, ga) * (1 - mix_) + np.interp(hz, fa, gb) * mix_) * h ** -.85
        if g.max() < 2e-4: continue
        s = drift(.35, .13); y += (np.sin(2 * np.pi * ((phase * h + r.random()) % 1.0)) * g * (1 + np.interp(t, np.append(T, n / SR), np.append(s, s[0])))).astype(np.float32)
    z = r.standard_normal(n); X = np.fft.rfft(z); w = np.fft.rfftfreq(n, 1 / SR); z = np.fft.irfft(X * np.interp(w, fa, (ga + gb) / 2) * np.minimum(1, w / 900), n); y = y / (np.sqrt((y ** 2).mean()) + 1e-9); z = z / np.sqrt((z ** 2).mean()); return (y + z * lin(air)) * A


def sing(n, bpm, text, who="men", many=8, vowel=("o", "a"), seed=1, straight=.6, air=-24, slide=.16, bar=1, wide=.8, **how):
    """That many singers on one line; `text` may be a list of notes [(beat, beats, midi)]. rise, fall: seconds a note takes to come and to go (a slow choir; men who chant are quicker)."""
    r = np.random.default_rng(seed); notes = [((bar - 1) * 4 + at, d, p) for at, d, p in (line(text) if isinstance(text, str) else text) if p is not None]; out = np.zeros((n, 2))
    for k in range(many):
        y = one(n, bpm, notes, who, vowel, r, straight, air, slide, **how); pan = (k / max(1, many - 1) * 2 - 1) * wide * .9 + r.normal(0, .05); a = (np.clip(pan, -1, 1) + 1) * np.pi / 4; out += np.stack([y * np.cos(a), np.roll(y, int(r.uniform(0, .004) * SR)) * np.sin(a)], 1) * lin(r.uniform(-4, 0))
    return out / (np.abs(out).max() + 1e-9)
