"""The band the songs are played by: recorded instruments (VSCO 2 Community Edition and the Versilian Community Sample Library, both CC0),
laid note by note on a loop that is a circle: a note that rings past the end rings on at the start, and so does the hall. There is therefore
no seam to hide. Written lines use the 2D studio's notation: "F5:q. E5:e r:h |" (w h q e s, a dot for half as long again, C4 = 60).
Nothing here plays anything; songs.py writes the songs."""
import glob, os, re, zlib
from functools import lru_cache
import numpy as np
import soundfile as sf
from lab import *

LIB = os.path.join(WORK, "samples")
V, C = LIB + "/VSCO-2-CE/", LIB + "/VCSL/"
AE, CH, ID, ME = C + "Aerophones/Edge-blown Aerophones/", C + "Chordophones/", C + "Idiophones/", C + "Membranophones/"
STEP = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(s):
    m = re.fullmatch(r"([A-G])([#b]?)(-?\d)", s)
    return 12 * (int(m[3]) + 1) + STEP[m[1]] + {"#": 1, "b": -1, "": 0}[m[2]]


def hz(n): return 440 * 2 ** ((n - 69) / 12)


# ---------------------------------------------------------------- instruments

# name: folder, which files, how it speaks. rel: seconds to die when let go; slow: how much of its slow start is taken ahead of the beat;
# ring: struck or plucked, rings by itself; lo, hi: Hz kept; tone: a tilt above 1800 Hz in dB
KIT = {
    "flute":     dict(d=V + "Woodwinds/Flute/expvib", rel=.22, lo=180, tone=-2),
    "recorder":  dict(d=AE + "Baroque Alto Recorder/SusVib", rel=.16, lo=170, tone=-3),
    "tenorrec":  dict(d=AE + "Baroque Tenor Recorder/SusVib", rel=.18, lo=110, tone=-2),
    "bassrec":   dict(d=AE + "Baroque Bass Recorder/SusVib", rel=.25, lo=70),
    "whistle":   dict(d=AE + "Baroque Soprano Recorder/Sustain", rel=.12, lo=300, tone=-5),
    "ocarina":   dict(d=AE + "Ocarina, Typical/Sustains/SusVib", rel=.2, lo=200),
    "clarinet":  dict(d=V + "Woodwinds/Clarinet/susLong", rel=.18, lo=110, take="_v2_"),
    "oboe":      dict(d=V + "Woodwinds/Oboe/Vib", rel=.18, lo=180, take="_v1_", tone=-3),
    "bassoon":   dict(d=V + "Woodwinds/Bassoon/vib", rel=.2, lo=50, take="_v2_"),
    "horn":      dict(d=V + "Brass/F Horn/sus", rel=.3, lo=60, take="_v2_|sus_[DF]4_v1"),
    "hornloud":  dict(d=V + "Brass/F Horn/sus", rel=.28, lo=60, take="_v3_|sus_[DF]4_v1"),
    "hornstac":  dict(d=V + "Brass/F Horn/stac", rel=.25, lo=60, take="_v3_|_v2_", ring=1),
    "bone":      dict(d=V + "Brass/Tenor Trombone/sus", rel=.25, lo=45, take="_v3_"),
    "bonesoft":  dict(d=V + "Brass/Tenor Trombone/sus", rel=.3, lo=45, take="_v2_"),
    "violins":   dict(d=V + "Strings/Violin Section/susVib", rel=.45, lo=170, take="_v1"),
    "violinsf":  dict(d=V + "Strings/Violin Section/susVib", rel=.35, lo=170, take="_v2"),
    "violas":    dict(d=V + "Strings/Viola Section/susvib", rel=.45, lo=110, take="_v1_"),
    "cellos":    dict(d=V + "Strings/Cello Section/susvib", rel=.5, lo=50, take="_v1_"),
    "cellosf":   dict(d=V + "Strings/Cello Section/susvib", rel=.4, lo=50, take="_v3_"),
    "cellotrem": dict(d=V + "Strings/Cello Section/trem", rel=.5, lo=50, take="_v1_"),
    "spiccato":  dict(d=V + "Strings/Cello Section/spic", rel=.3, lo=60, ring=1, take="_v2_"),
    "vspiccato": dict(d=V + "Strings/Viola Section/spic", rel=.3, lo=110, ring=1, take="_v2_"),
    "pizz":      dict(d=V + "Strings/Violin Section/Pizz", rel=.5, lo=150, ring=1, take="_v1_"),
    "cellopizz": dict(d=V + "Strings/Cello Section/pizzT", rel=.5, lo=55, ring=1, take="_v1_"),
    "fiddle":    dict(d=V + "Strings/Solo Violin/Arco Vib", rel=.2, lo=180, take="_p", tone=-2),
    "fiddlef":   dict(d=V + "Strings/Solo Violin/Arco Vib", rel=.18, lo=180, take="_f", tone=-2),
    "bass":      dict(d=V + "Strings/Solo Contrabass/Pizz", rel=.35, lo=35, ring=1, take="_v1_"),
    "bassbow":   dict(d=V + "Strings/Solo Contrabass/SusVib", rel=.5, lo=33, take="_v1_"),
    "harp":      dict(d=CH + "Composite Chordophones/Folk Harp", rel=1.1, lo=60, ring=1, take="_v2_"),
    "bigharp":   dict(d=V + "Strings/Harp", rel=1.4, lo=45, ring=1),
    "dulcimer":  dict(d=CH + "Composite Chordophones/Strumstick/Finger", rel=.5, lo=70, ring=1, take="_vl2_"),
    "psaltery":  dict(d=CH + "Zithers/Psaltery, Bowed and Plucked/LongBow", rel=.6, lo=180, tone=-3),
    "psalpluck": dict(d=CH + "Zithers/Psaltery, Bowed and Plucked/Pluck", rel=1.2, lo=180, ring=1),
    "piano":     dict(d=CH + "Zithers/Grand Piano, Kawai - Legacy/Sustains", rel=.45, lo=35, ring=1, take="_v2_"),
    "pianosoft": dict(d=CH + "Zithers/Grand Piano, Kawai - Legacy/Sustains", rel=.6, lo=35, ring=1, take="_v1_"),
    "glock":     dict(d=ID + "Struck Idiophones/Glockenspiel", rel=.9, lo=400, ring=1, take="_soft_", tone=-6),
    "chimes":    dict(d=ID + "Struck Idiophones/Hand Chimes", rel=1.6, lo=120, ring=1),
    "kalimba":   dict(d=ID + "Plucked Idiophones/Kalimba, Kenya", rel=.8, lo=100, ring=1),
    "glasses":   dict(d=ID + "Friction Idiophones/Wine Glasses", rel=1.4, lo=150),
}
# struck things without a pitch: name: the files
SKIN = {
    "shake_dn": ID + "Struck Idiophones/Shaker, Small/Mid_ShakerDouble_Down_*", "shake_up": ID + "Struck Idiophones/Shaker, Small/Mid_ShakerDouble_Up_*",
    "shakeh_dn": ID + "Struck Idiophones/Shaker, Small/Mid_ShakerHighFaster_Down_*", "shakeh_up": ID + "Struck Idiophones/Shaker, Small/Mid_ShakerHighFaster_Up_*",
    "claves": V + "VSCO 1 Percussion/varWood/claves_mp*", "block": ID + "Struck Idiophones/Woodblock/*", "tamb": V + "VSCO 1 Percussion/varWood/tambourine_[Dd]own*",
    "frame": ME + "Struck Membranophones/Frame Drum/HDrumL_Hit_v2_*", "framehard": ME + "Struck Membranophones/Frame Drum/HDrumL_Hit_v3_*", "framemute": ME + "Struck Membranophones/Frame Drum/HDrumL_HitMuted_v2_*",
    "frames": ME + "Struck Membranophones/Frame Drum/HDrumS_Hit_v2_*", "framesmute": ME + "Struck Membranophones/Frame Drum/HDrumS_HitMuted_v2_*", "hand": ME + "Struck Membranophones/Frame Drum/HDrum[LS]_Hand*",
    "war": V + "VSCO 1 Percussion/drums/other/ethnic/giant/mallet/*_hit_ff_*", "warsoft": V + "VSCO 1 Percussion/drums/other/ethnic/giant/mallet/*_hit_mf_*", "warstick": V + "VSCO 1 Percussion/drums/other/ethnic/giant/sticks/*_hit_f_*",
    "warhand": V + "VSCO 1 Percussion/drums/other/ethnic/giant/hand/*_hit_f_*", "warhandp": V + "VSCO 1 Percussion/drums/other/ethnic/giant/hand/*_hit_p_*", "rim": V + "VSCO 1 Percussion/drums/other/ethnic/giant/*rimshot*",
    "tomhi": ME + "Struck Membranophones/Tom 1/Mallet/TomH_HitM_v3_*", "tomlo": ME + "Struck Membranophones/Tom 2/Mallet/*_HitM_v3_*", "tomhisoft": ME + "Struck Membranophones/Tom 1/Mallet/TomH_HitM_v2_*",
    "tenor": V + "VSCO 1 Percussion/drums/tenor/tenor_lower/tenor_ff_*", "tenorsoft": V + "VSCO 1 Percussion/drums/tenor/tenor_lower/tenor_mf_*",
    "bdrum": ME + "Struck Membranophones/Bass Drum 2/bassdrum_hit_mf*", "bdrumhard": ME + "Struck Membranophones/Bass Drum 2/bassdrum_hit_f*", "bdrumsoft": ME + "Struck Membranophones/Bass Drum 2/bassdrum_hit_pp*",
    "bdroll": ME + "Struck Membranophones/Bass Drum 2/bassdrum_cresc_med*", "ocean": ME + "Other Membranophones/Ocean Drum/*", "cymroll": ID + "Struck Idiophones/Suspended Cymbal 1/susCymb1_cresc_2s*", "cymsoft": ID + "Struck Idiophones/Suspended Cymbal 1/susCymb1_hit_mp*",
    "cymhit": ID + "Struck Idiophones/Suspended Cymbal 1/susCymb1_hit_f1*", "slit": ID + "Struck Idiophones/Slit Drum/*", "sleigh": ID + "Struck Idiophones/Sleigh Bells/*",
}


@lru_cache(None)
def raw(path):
    x, sr = sf.read(path, dtype="float64", always_2d=True)
    if x.shape[1] == 1: x = np.repeat(x, 2, 1)
    x = x[:int(sr * 14)]
    if sr != SR: x = stretch(x, sr / SR)
    return x


def stretch(x, r):
    """Resampled so that it is r times as fast, exactly, through its spectrum."""
    n = len(x); m = int(round(n / r))
    good = lambda k: next(q for q in range(k, k + 40000) if _smooth(q))
    N = good(n + 2000); M = int(round(N / r))
    F = np.fft.rfft(x, N, axis=0); k = min(F.shape[0], M // 2 + 1)
    G = np.zeros((M // 2 + 1, x.shape[1]), complex); G[:k] = F[:k]
    return np.fft.irfft(G, M, axis=0)[:m] * (M / N)


def _smooth(q):
    for p in (2, 3, 5, 7):
        while q % p == 0: q //= p
    return q == 1


def pitch_of(x, near):
    """The pitch really played, as a midi number with cents, looked for at the named note and an octave on either side (the libraries name octaves in two ways)."""
    m = x.mean(1); e = frames(m, 0.05, 0.01); p = int(e.argmax()) * 0.01
    a = int((p + 0.08) * SR); y = m[a:a + 16384]
    if len(y) < 6000: y = m[-16384:] if len(m) > 16384 else m
    y = y * np.hanning(len(y)); n = 65536
    P = np.abs(np.fft.rfft(y, n)) ** 2; f = np.fft.rfftfreq(n, 1 / SR); P[f < 30] = 0
    A = np.fft.irfft(P); w = np.fft.irfft(np.abs(np.fft.rfft(np.hanning(len(y)), n)) ** 2); A = A / A[0] / np.maximum(w / w[0], .1)
    best = []
    for o in (12, 0, -12):
        c = SR / hz(near + o); lo, hi = int(c / 1.05), int(c * 1.05) + 2
        if hi >= n // 4: continue
        i = lo + int(A[lo:hi].argmax()); d = A[i - 1] - 2 * A[i] + A[i + 1]; q = i + (0.5 * (A[i - 1] - A[i + 1]) / d if d else 0); best.append((A[i], near + o, 69 + 12 * np.log2(SR / q / 440)))
    top = max(b[0] for b in best)
    v, name, got = next(b for b in best if b[0] > 0.86 * top)
    return name, got


@lru_cache(None)
def zones(name):
    k = KIT[name]; L = sorted(glob.glob(glob.escape(k["d"]) + "/**/*.wav", recursive=True))
    if k.get("take"): L = [p for p in L if re.search(k["take"], os.path.basename(p))]
    Z = []
    for p in L:
        m = re.findall(r"(?<![A-Za-z])([A-G]#?)(-?\d)(?![\d])", os.path.basename(p))
        if not m: continue
        x = raw(p); n0 = midi(m[-1][0] + m[-1][1]) if name != "kalimba" else midi(m[0][0] + m[0][1])
        _, got = pitch_of(x, n0)
        Z.append([p, got])
    # the octave most of them say
    off = [round((g - midi_named(p)) / 12) for p, g in Z]; o = max(set(off), key=off.count) * 12
    out = []
    for p, g in Z:
        n = midi_named(p) + o
        if abs(g - n) > 0.7: g = min((g + d for d in (-12, 0, 12)), key=lambda q: abs(q - n))
        if abs(g - n) > 0.7: g = n
        out.append((p, float(g)))
    if not out: raise SystemExit("no notes for " + name)
    return out


def midi_named(p):
    m = re.findall(r"(?<![A-Za-z])([A-G]#?)(-?\d)(?![\d])", os.path.basename(p)); m = m[0] if "Mbira" in p else m[-1]
    return midi(m[0] + m[1])


def onset(x, ring):
    """Where it begins, and how long it takes to be really there."""
    m = x.mean(1); e = frames(m, 0.006, 0.002); top = e[:int(1.2 / 0.002)].max()
    a = int(np.nonzero(e > top * lin(-32 if ring else -26))[0][0]); b = int(np.nonzero(e > top * lin(-4 if ring else -7))[0][0])
    return a * 0.002, max(0, b - a) * 0.002


@lru_cache(None)
def tuned(path, cents, name, quick=True):
    """A sample brought to a pitch, its silence cut, shaped as the instrument is, and as loud as every other note of every other instrument."""
    k = KIT[name]; x = raw(path)
    a, rise = onset(x, k.get("ring"))
    x = x[max(0, int((a - 0.004) * SR)):]
    x = stretch(x, 2 ** (cents / 1200)) if abs(cents) > 2 else x.copy()
    t = k.get("tone", 0)
    x = spectrum_filter(x, lambda w: lin(t / (1 + (1800 / np.maximum(w, 1e-3)) ** 2)) / np.sqrt(1 + (k["lo"] / np.maximum(w, 1e-3)) ** 6))
    m = x.mean(1); W = weighted(m)
    v = db(frames(W, 0.05, 0.01)[:80].max()) if k.get("ring") else db(np.sqrt(np.mean(W[int((rise + 0.05) * SR):int((rise + 1.4) * SR)] ** 2)))
    x = x * lin(-20 - v)
    if quick and not k.get("ring") and rise > 0.05:
        # a player leans into a quick note: the slow start of the recording is cut short and lifted to the level the note settles at
        e = db(frames(weighted(np.concatenate([x[:int(1.6 * SR)].mean(1), np.zeros(SR // 10)])), 0.04, 0.005)) + 20
        a = int(np.nonzero(e > -13)[0][0]) if (e > -13).any() else 0; e = e[a:]; n = int(np.nonzero(e > -1.5)[0][0]) if (e > -1.5).any() else len(e)
        up = np.zeros(len(e)); up[:n] = np.clip(-1.0 - e[:n], 0, 11); w = np.hanning(9) / np.hanning(9).sum(); up = np.convolve(np.concatenate([[up[0]] * 4, up, [0] * 4]), w, "valid")
        x = x[int(a * 0.005 * SR):]; t = np.arange(len(x)) / SR; x = fade(x * lin(np.interp(t, np.arange(len(up)) * 0.005, up, right=0))[:, None], 0.018); rise = 0.05
    return x, rise


@lru_cache(None)
def skin(name):
    L = sorted(p for p in glob.glob(SKIN[name]) if p.lower().endswith(".wav"))
    if not L: raise SystemExit("no files for " + name)
    out = []
    for p in L:
        x = raw(p); a, _ = onset(x, True); x = x[max(0, int((a - 0.003) * SR)):]; v = db(frames(weighted(x.mean(1)), 0.05, 0.01).max()); out.append(fade(x * lin(-20 - v), 0.001, 0.05))
    return out


# ---------------------------------------------------------------- the notation

LEN = {"w": 4.0, "h": 2.0, "q": 1.0, "e": 0.5, "s": 0.25}


def line(s):
    """[(beat, beats, midi or None)]"""
    t, L = 0.0, []
    for w in s.replace("|", " ").split():
        n, d = w.split(":"); v = LEN[d[0]] * (1.5 if d.endswith(".") else 1); L.append((t, v, None if n == "r" else midi(n))); t += v
    return L


def beats(s): return sum(v for _, v, _ in line(s))
def up(s, n=1): return re.sub(r"([A-G][#b]?)(\d)", lambda m: m[1] + str(int(m[2]) + n), s)


def shift(s, semis):
    """A line moved by so many half tones."""
    N = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    def f(m): k = midi(m[0]) + semis; return N[k % 12] + str(k // 12 - 1)
    return re.sub(r"[A-G][#b]?\d", f, s)


def chord(s):
    """The notes from the fourth octave up, and the bass in the third."""
    m = re.fullmatch(r"([A-G][#b]?)(maj7|m7|m9|m|7sus|7|sus2|sus|add9|dim|6|5)?(?:/([A-G][#b]?))?", s)
    r = midi(m[1] + "4"); q = m[2] or ""
    iv = {"": [0, 4, 7], "m": [0, 3, 7], "m7": [0, 3, 7, 10], "m9": [0, 3, 7, 14], "maj7": [0, 4, 7, 11], "7": [0, 4, 7, 10], "7sus": [0, 5, 7, 10], "sus": [0, 5, 7], "sus2": [0, 2, 7], "add9": [0, 4, 7, 14], "dim": [0, 3, 6], "6": [0, 4, 7, 9], "5": [0, 7, 12]}[q]
    b = midi(m[3] + "3") if m[3] else r - 12
    return dict(root=r, notes=[r + i for i in iv], bass=b)


# ---------------------------------------------------------------- the song

class Song:
    def __init__(s, name, bpm, bars, per=4, seed=1):
        s.name, s.bpm, s.bars, s.per = name, bpm, bars, per
        s.beat = 60.0 / bpm; s.n = int(round(bars * per * s.beat * SR)); s.parts = {}; s.how = {}; s.plan = ""; s.score = []
        s.r = np.random.default_rng(seed)

    def part(s, name, db_=0.0, pan=0.0, room=-9.0, eq=None, wide=0.5):
        """A chair in the band: how loud, where from left (-1) to right (1), how much of the hall it gets."""
        if name not in s.parts: s.parts[name] = np.zeros((s.n, 2)); s.how[name] = dict(db=db_, pan=pan, room=room, eq=eq, wide=wide)
        return s.parts[name]

    def _add(s, buf, x, sec):
        i = int(round(sec * SR)) % s.n; k = 0
        while k < len(x):
            m = min(len(x) - k, s.n - i); buf[i:i + m] += x[k:k + m]; k += m; i = 0

    def note(s, part, inst, at, long, n, v=0.8, tj=0.007, shape=None, legato=0.03, quick=True):
        """One note: at and long in beats, v how hard (0.8 is ordinary). shape: (how much it swells, where)."""
        if n is None: return
        long = s.held(part, at, long); s.score.append((part, at, long, n)); Z = zones(inst); k = KIT[inst]; j = float(s.r.normal(0, 1))
        near = min(abs(g - n) for _, g in Z); P = [z for z in Z if abs(z[1] - n) < near + 0.6]; p, g = P[int(s.r.integers(len(P)))]
        if abs(g - n) > 9: raise SystemExit("%s: %s has no note near %d (nearest %.1f)" % (s.name, inst, n, g))
        x, rise = tuned(p, round((n - g) * 100), inst, quick)
        sec = long * s.beat; ring = k.get("ring"); early = 0 if ring else min(rise * 0.75, 0.13)
        need = sec + early + legato + k["rel"]
        m = min(len(x), int(need * SR)); y = x[:m].copy(); t = np.arange(m) / SR
        off = sec + early + (legato if not ring else 0.0)
        env = np.where(t < off, 1.0, np.exp(-np.maximum(0, t - off) / k["rel"] * 4.6))
        if not ring:
            env = env * np.minimum(1, t / 0.012)
            a, w = shape or (0.12, 0.45); u = np.clip((t - early) / max(sec, 0.05), 0, 1); q = np.where(u < w, u / w, 1 - (u - w) / (1 - w))
            env = env * (1 - a + a * np.sin(np.clip(q, 0, 1) * np.pi / 2))                 # a long note breathes: it grows and gives
        tail = min(m, int(0.02 * SR)); env[-tail:] *= np.linspace(1, 0, tail)
        w = lin((v - 0.8) * 26 + j * 0.5)
        if v < 0.75: y = _softer(y, v)
        s._add(s.parts[part], y * (env * w)[:, None], at * s.beat - early + s.r.normal(0, tj))

    def held(s, part, at, long):
        """The harper lays his hand on the strings where the chord changes, so that no old note rings into a new chord."""
        return min(long, s.per - at % s.per + 0.12) if part == "harp" else long

    def play(s, part, inst, text, bar, v=0.8, tj=0.008, arc=0.10, shape=None, legato=0.03, want=None):
        """A written line from a bar (1 is the first), louder toward its high notes and its middle, as a player would."""
        L = line(text); T = L[-1][0] + L[-1][1]; P = [n for _, _, n in L if n is not None]
        if want and abs(T - want * s.per) > 1e-6: raise SystemExit("%s bar %s: %s beats, not %s: %s" % (s.name, bar, T, want * s.per, text[:50]))
        if not P: return
        lo, hi = min(P), max(P)
        for t, d, n in L:
            if n is None: continue
            h = (n - lo) / (hi - lo) if hi > lo else 0.5; on = (t % s.per) == 0
            s.note(part, inst, (bar - 1) * s.per + t, d, n, v + arc * (h - 0.5) + (0.02 if on else 0) + 0.02 * np.sin(np.pi * ((t % (4 * s.per)) / (4 * s.per))), tj, shape, legato)

    def hit(s, part, what, at, v=0.8, tj=0.004, cut=None, rate_=1.0):
        L = skin(what); i = int(s.r.integers(len(L))); x = L[i] if rate_ == 1.0 else _rated(what, i, rate_)
        if cut: x = fade(x[:int(cut * SR)], 0, min(cut * 0.6, 0.25))
        s._add(s.parts[part], x * lin((v - 0.8) * 26 + s.r.normal(0, 0.7)), at * s.beat + s.r.normal(0, tj))

    # ------------------------------------------------------------ the mix

    def mix(s, hall=2.2, dark=4200, loud=-20.0, top=-1.6, glue=2.0, report=True, pre=0.022, air=2.5):
        """All chairs together, in one hall, on the circle."""
        dry = np.zeros((s.n, 2)); send = np.zeros((s.n, 2)); s.levels = {}
        for p, x in s.parts.items():
            h = s.how[p]
            if h["eq"]: x = circ(x, h["eq"])
            m = x.mean(1, keepdims=True); x = m + (x - m) * h["wide"]
            a = (h["pan"] + 1) * np.pi / 4; x = x * np.array([np.cos(a), np.sin(a)]) * np.sqrt(2) * lin(h["db"])
            dry += x; send += x * lin(h["room"])
            W = weighted(x.mean(1)); e = frames(W, 0.4, 0.1); s.levels[p] = float(db(np.sqrt((e[e > e.max() * .05] ** 2).mean())))
        y = dry + circ_conv(send, room(hall, dark, pre))
        y = circ(y, lambda w: 1 / np.sqrt(1 + (28 / np.maximum(w, 1e-3)) ** 6))
        y = y * lin(loud - float(db(np.sqrt((weighted(y.mean(1)) ** 2).mean()))))
        m = y.mean(1, keepdims=True); y = m + (y - m) * 0.72; y = circ(y, tilt(0, air, 220, 3500)); y = squeeze(y, -13, glue); y = tops(y, top)
        s.out = y
        if report:
            e = weighted(y.mean(1)); w = s.per * s.beat * SR; t = 0; all_ = db(np.sqrt((e ** 2).mean())); q = s.plan.split(); L = []
            loud_ = {p: weighted(x.mean(1)) * lin(s.how[p]["db"]) for p, x in s.parts.items()}
            for n, k in zip(q[::2], q[1::2]):
                a, b = int(t * w), int((t + int(k)) * w); t += int(k); T = sorted(((float(db(np.sqrt((x[a:b] ** 2).mean()))), p) for p, x in loud_.items()), reverse=True)
                L.append("%s %+.0f (%s)" % (n, db(np.sqrt((e[a:b] ** 2).mean())) - all_, " ".join("%s%.0f" % (p, v - T[0][0]) for v, p in T[:5])))
            print("   sections:", "; ".join(L))
            print(s.name, "%.1f s" % (s.n / SR), " ".join("%s %.0f" % (p, v - max(s.levels.values())) for p, v in sorted(s.levels.items(), key=lambda q: -q[1])))
        return y


@lru_cache(4096)
def _rated(what, i, r): return stretch(skin(what)[i], r)


def _softer(x, v):
    """Played softly a thing is also darker."""
    f = 9000 * (v / 0.75) ** 2.2 + 900; a = np.exp(-2 * np.pi * f / SR); n = len(x); m = int(2 ** np.ceil(np.log2(n + 256)))
    H = (1 - a) / np.sqrt(1 + a * a - 2 * a * np.cos(2 * np.pi * np.arange(m // 2 + 1) / m)); return np.fft.irfft(np.fft.rfft(x, m, axis=0) * H[:, None], m, axis=0)[:n]


def circ(x, g):
    """A tone control on a circle (gain by pitch)."""
    return np.fft.irfft(np.fft.rfft(x, axis=0) * g(np.fft.rfftfreq(len(x), 1 / SR))[:, None], len(x), axis=0)


def tilt(low=0, high=0, lf=220, hf=3000): return lambda w: lin(low / (1 + (w / lf) ** 2)) * lin(high / (1 + (hf / np.maximum(w, 1e-3)) ** 2))


@lru_cache(None)
def room(sec, dark, pre):
    """A timber hall: a handful of early answers off the walls, then a tail that dies faster the higher it is, each ear its own."""
    r = np.random.default_rng(77); n = int((sec * 1.25 + pre) * SR); y = np.zeros((n, 2)); t = np.arange(n) / SR
    for f0, f1, k in ((60, 250, 1.0), (250, 700, 1.0), (700, 1800, 0.85), (1800, 4500, 0.6), (4500, 11000, 0.33)):
        g = r.standard_normal((n, 2)) * np.exp(-6.9 * t / (sec * k))[:, None]; lv = 1 / np.sqrt(1 + (f0 / dark) ** 2)
        y += np.stack([band(g[:, i], f0, f1, 3) for i in (0, 1)], 1) * lv
    y *= np.minimum(1, t / 0.035)[:, None] ** 1.5
    d = int(pre * SR); y = np.concatenate([np.zeros((d, 2)), y[:-d]])
    y /= np.sqrt((y ** 2).sum(0)).mean()
    for i in range(9):
        a = int((0.007 + 0.0055 * i + r.uniform(0, 0.004)) * SR); g = 0.23 * 0.83 ** i; y[a, i % 2] += g; y[a + int(r.integers(5, 40)), 1 - i % 2] += g * 0.6
    return y


def circ_conv(x, ir):
    n = len(x); h = np.zeros((n, 2)); k = 0
    while k < len(ir): m = min(n, len(ir) - k); h[:m] += ir[k:k + m]; k += m
    return np.fft.irfft(np.fft.rfft(x, axis=0) * np.fft.rfft(h, axis=0), n, axis=0)


def squeeze(x, over, ratio):
    """The whole band held together a little: over `over` dB (0.1 s) it gives way by `ratio` to one, softly, all round the circle."""
    m = np.abs(weighted(x.mean(1))); n = len(m); w = int(0.1 * SR); c = np.cumsum(np.concatenate([m[-w:], m, m[:w]]) ** 2); e = np.sqrt(np.maximum(1e-12, (c[2 * w - 1:2 * w - 1 + n] - np.concatenate([[0], c])[w - 1:w - 1 + n]) / w))
    q = db(e) - over; g = -np.log1p(np.exp(q / 2.5)) * 2.5 * (1 - 1 / ratio)
    k = int(0.06 * SR); g = np.convolve(np.concatenate([g[-k:], g, g[:k]]), np.hanning(2 * k + 1) / np.hanning(2 * k + 1).sum(), "valid")
    return x * lin(g)[:, None]


def tops(x, top):
    """No sample over `top` dB: the gain dips smoothly round a peak."""
    lim = lin(top); m = np.abs(x).max(1); need = np.minimum(1, lim / np.maximum(m, 1e-9)); w = int(0.003 * SR); n = len(x)
    if need.min() >= 1: return x
    q = np.concatenate([need[-2 * w:], need, need[:2 * w]])
    v = np.lib.stride_tricks.sliding_window_view(q, 2 * w + 1).min(1)                       # the least within 3 ms on either side
    k = np.hanning(2 * w + 3)[1:-1]; g = np.convolve(v, k / k.sum(), "valid")
    return np.clip(x * g[:n, None], -lim, lim)


def facts(x):
    """What a finished loop measures: length, top, loudness, its thinnest second, how much of a seam."""
    m = x.mean(1); W = weighted(m); e = db(frames(np.concatenate([W, W[:SR]]), 1.0, 0.1)); r = float(db(np.sqrt((W ** 2).mean())))
    B = np.abs(np.fft.rfft(m)) ** 2; f = np.fft.rfftfreq(len(m), 1 / SR); s = B.sum(); sh = [round(100 * float(B[(f >= a) & (f < b)].sum() / s)) for a, b in BANDS]
    wide = float(np.sqrt((((x[:, 0] - x[:, 1]) / 2) ** 2).mean() / (m ** 2).mean()))
    return dict(sec=round(len(x) / SR, 2), peak=round(float(db(np.abs(x).max())), 1), loud=round(r, 1), quietest=round(float(e.min()) - r, 1), loudest=round(float(e.max()) - r, 1), seam=seam(x), wide=round(wide, 2), bands=sh, crest=round(float(db(np.abs(x).max())) - r, 1))
