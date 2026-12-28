"""Makes game/sounds/old: everything the browser version sounded like, as files.
   - its recorded sounds, byte for byte (3d/data/sounds.bin), its day's and night's music likewise;
   - its rain, turned into the seamless loops its `bed` made of it as it ran;
   - what src/ambient.js made in code (wind, leaves, sea, birds, crickets, fire, cave, footsteps), made here with the same numbers;
   - for the places it had no music for, the 2D studio's pieces that Robin liked.
   python studios/sound/tools/old_set.py              made beside the set, which is changed for it only when all of it is there
   python studios/sound/tools/old_set.py C:/folder    into a new folder of its own; the game's set is left alone
   It reads the browser version laid out by `sh tools/export/browser.sh`, and the 2D studio's songs; if one of them is not there it says so and touches nothing."""
import json, os, shutil, sys
import numpy as np
from lab import *

SRC = "C:/dev/SG 3D/build/browser3d/3d/data/"
SET = os.path.join(GAME, "old")
SONGS = (("sea", "sea-crossing", "The crossing (2D)"), ("village", "village-day", "The village (2D)"), ("cave", "cave-troll-v2", "The troll's cave (2D)"), ("title", "title-calm-v2", "The title, calm (2D)"),
         ("deep", "sea-serpent", "The serpent passes (2D)"), ("mountain", "mountain-view-v2", "The mountains (2D)"), ("rite", "rite_b", "The rite (2D)"))
FREE = "C:/dev/SG/Game Developer/assets/sfx/free/"      # the free recordings the 2D game plays, Robin's picks
BOARDS, STRAPS = ["raise_e_%d.ogg" % i for i in range(1, 6)], ["raise_f_1.ogg", "raise_f_2.ogg"]
gone = [f for f in [SRC + n for n in ("sounds.json", "sounds.bin", "day.mp3", "night.mp3")] + [FREE + n for n in BOARDS + STRAPS] + ["%s/out/music/%s/full.wav" % (SG, d) for _, d, _ in SONGS] if not os.path.isfile(f)]
if gone: sys.exit("nothing done, these are not there (the browser version: sh tools/export/browser.sh):\n  " + "\n  ".join(gone))
OUT = sys.argv[1] if len(sys.argv) > 1 else SET + "_making"
if len(sys.argv) > 1 and os.path.exists(OUT): sys.exit("nothing done, there is something at %s already" % OUT)
if len(sys.argv) == 1: shutil.rmtree(OUT, ignore_errors=True)      # what a run that was broken off left
os.makedirs(OUT)
R = np.random.default_rng(1003)
S = {}
r = lambda: float(R.random())

# ---- the recorded ones
J = json.load(open(SRC + "sounds.json"))
B = open(SRC + "sounds.bin", "rb").read()
RAIN = {"rainL", "rainM", "rainH", "rainW"}
for n, v in J.items():
    fs = []
    for i, (o, l) in enumerate(v["f"]):
        f = "%s_%d.mp3" % (n, i)
        open(os.path.join(OUT, f), "wb").write(B[o:o + l])
        fs.append(f)
    S[n] = {"g": v["g"], "f": fs}
    if n in RAIN:      # as `bed` laid it: a tenth of a second off each end, 0.8 s of its end over its beginning
        x = read(os.path.join(OUT, fs[0]))
        a = int(0.12 * SR)
        f = n + ".ogg"
        write(os.path.join(OUT, f), loop(x[a:len(x) - a], 0.8), q=5)
        S[n] = {"g": v["g"], "f": [f], "loop": 1}
        os.remove(os.path.join(OUT, fs[0]))
for n in ("thunder", "gust", "snow", "mud", "puddle"): S[n]["bus"] = "World"

# ---- src/ambient.js: its noises, its tones
def white(sec): return R.random(int(sec * SR)) * 2 - 1
def brown(sec):
    w = white(sec); y = np.empty_like(w); last = 0.0
    for i, v in enumerate(w): last = (last + 0.02 * v) / 1.02; y[i] = last * 3.5
    return y
def pink(sec):
    w = white(sec); y = np.empty_like(w); a = b = 0.0
    for i, v in enumerate(w): a = 0.97 * a + 0.03 * v; b = 0.7 * b + 0.3 * v; y[i] = a * 2.2 + b * 0.35
    return y
def shape(n, a, peak, d):
    t = np.arange(n) / SR
    up = 1e-4 * (max(2e-4, peak) / 1e-4) ** np.clip(t / a, 0, 1)
    dn = max(2e-4, peak) * (1e-4 / max(2e-4, peak)) ** np.clip((t - a) / d, 0, 1)
    return np.where(t < a, up, dn)
def chirp(f0, f1, dur, vol, kind="sine"):
    n = int((dur + 0.06) * SR); t = np.arange(n) / SR; f1 = f1 or f0
    f = f0 * (max(30, f1) / f0) ** np.clip(t / dur, 0, 1)
    p = np.cumsum(f) / SR
    q = p % 1
    o = {"sine": np.sin(2 * np.pi * p), "sawtooth": 2 * ((q + 0.5) % 1) - 1, "triangle": 4 * np.abs((q + 0.75) % 1 - 0.5) - 1}[kind]
    return o * shape(n, min(0.014, dur * 0.3), vol, dur)
def burst(dur, vol, kind, fc, q=1.0, attack=None):
    n = int((dur + (attack or 0) + 0.1) * SR)
    x = white(n / SR + 0.001)[:n]
    a = attack or min(0.01, dur * 0.3)
    return biquad(x * shape(n, a, vol, dur), kind, fc, q)
class Mix:
    def __init__(s): s.p = []
    def __call__(s, x, at=0.0): s.p.append((at, x)); return s
    def out(s):
        y = np.zeros(int((max(a + len(x) / SR for a, x in s.p)) * SR) + 2)
        for a, x in s.p: i = int(a * SR); y[i:i + len(x)] += x
        return y

GAIN = 1.9
def single(name, make, count, v=1.0, **more):
    """`count` takes of one sound at the loudness the code gave it; the file is made full, the index holds how loud."""
    L = [trim(make(), -60, 0.001, 0.01) for _ in range(count)]
    top = max(np.abs(x).max() for x in L)
    fs = []
    for i, x in enumerate(L):
        f = "%s_%d.ogg" % (name, i)
        write(os.path.join(OUT, f), x * (0.8 / top)); fs.append(f)
    S[name] = dict({"g": round(float(top / 0.8 * GAIN), 4), "f": fs, "bus": "World", "made": 1}, **more)
def bed(name, x, chain, boost=1.0):
    for k, f, q in chain: x = biquad(np.concatenate([x, x[:SR]]), k, f, q)[SR // 2:SR // 2 + len(x)]
    x = loop(np.tile(x, 1), 0.3); top = np.abs(x).max()
    f = name + ".ogg"; write(os.path.join(OUT, f), x * (0.8 / top), q=4)
    S[name] = {"g": round(float(top / 0.8 * GAIN * boost), 4), "f": [f], "loop": 1, "bus": "World", "made": 1}

bed("wind", brown(8), [("bandpass", 450, 0.5)])
bed("whistle", pink(6), [("bandpass", 1700, 7)])
bed("leaves", white(6), [("highpass", 3200, 0.5), ("lowpass", 9000, 0.5)])
bed("wash", pink(8), [("lowpass", 700, 0.4)])
bed("hull", pink(6), [("bandpass", 760, 0.7)])
bed("brook", white(6), [("bandpass", 1500, 0.9)])
bed("fire", brown(6), [("lowpass", 420, 0.5)])
bed("cave", brown(8), [("lowpass", 150, 0.6)])
w = white(6)
p = np.empty_like(w); a = 0.0
for i, v in enumerate(w): a = a * 0.93 + v * 0.07; p[i] = a * 3
bed("fallwater", p + white(6) * 0.10, [("lowpass", 1500, 1.0)], 1 / GAIN)

V = lambda: (0.03 + r() * 0.033)
def gull():
    m = Mix(); v = V(); n = 2 + int(r() * 4); t = 0
    for i in range(n): t = i * (0.32 + r() * 0.08); m(chirp(980 + r() * 120, 1460 + r() * 160, 0.12, v * 0.8, "sawtooth"), t); m(chirp(1460, 820, 0.2, v * 0.7, "sawtooth"), t + 0.11)
    return m.out()
def raven():
    m = Mix(); v = V()
    for i in range(1 + int(r() * 3)): m(chirp(300 + r() * 30, 250, 0.26, v * 0.9, "sawtooth"), i * 0.42); m(burst(0.24, v * 0.5, "bandpass", 1300, 1.5, 0.03), i * 0.42)
    return m.out()
def crow():
    m = Mix(); v = V()
    for i in range(2 + int(r() * 2)): m(chirp(470 + r() * 40, 400, 0.24, v * 0.85, "sawtooth"), i * 0.36); m(burst(0.22, v * 0.55, "bandpass", 1800, 1.2, 0.02), i * 0.36)
    return m.out()
def pecker():
    m = Mix(); v = V(); n = 9 + int(r() * 7)
    for i in range(n): m(burst(0.03, v * 1.3 * (1 - i / n * 0.5), "bandpass", 1150, 4), i * 0.047)
    return m.out()
def tit():
    m = Mix(); v = V(); n = 2 + int(r() * 3); hi = 4000 + r() * 600
    for i in range(n * 2): m(chirp(hi * 0.8 if i % 2 else hi, None, 0.09, v), i * 0.16)
    return m.out()
def warbler():
    m = Mix(); v = V(); t = 0
    for i in range(5 + int(r() * 6)): f = 2600 + r() * 2600; m(chirp(f, f * (0.8 + r() * 0.5), 0.06, v * 0.8), i * (0.07 + r() * 0.03))
    return m.out()
def blackbird():
    m = Mix(); v = V(); t = 0
    for i in range(3 + int(r() * 3)):
        f = 1700 + r() * 1200; d = 0.16 + r() * 0.16; m(chirp(f, f * (0.86 + r() * 0.34), d, v * 1.1), t); m(chirp(f * 2.01, f * 2.01 * (0.86 + r() * 0.3), d, v * 0.18), t); t += d + 0.05 + r() * 0.1
    return m.out()
def finch():
    m = Mix(); v = V(); n = 7 + int(r() * 4)
    for i in range(n): m(chirp(5000 - i * 190, 4700 - i * 200, 0.06, v * 0.8), i * 0.085)
    m(chirp(3300, 4300, 0.1, v), n * 0.085); return m.out()
def sparrow():
    m = Mix(); v = V()
    for i in range(2 + int(r() * 2)): m(chirp(3300 + r() * 300, 2900, 0.12, v, "triangle"), i * 0.2)
    return m.out()
def cuckoo():
    m = Mix()
    for i in range(2 + int(r() * 3)): m(chirp(664, 660, 0.2, 0.02), i * 1.05); m(chirp(524, 520, 0.3, 0.022), i * 1.05 + 0.3)
    return m.out()
def owl():
    f = 360 + r() * 50; return Mix()(chirp(f, f * 0.95, 0.42, 0.03))(chirp(f, f, 0.14, 0.022), 0.75)(chirp(f, f * 0.93, 0.5, 0.03), 0.95).out()
def cricket():
    n = 10 + int(r() * 26); f = 4300 + r() * 900; v = 0.016 + r() * 0.012; t = np.arange(int(n * 0.036 * SR)) / SR; u = t % 0.036
    return np.sin(2 * np.pi * f * t) * v * np.interp(u, [0, 0.006, 0.030, 0.036], [0, 1, 0, 0])
for n, f, c in [("gull", gull, 4), ("raven", raven, 3), ("crow", crow, 3), ("pecker", pecker, 3), ("tit", tit, 4), ("warbler", warbler, 5), ("blackbird", blackbird, 5), ("finch", finch, 3),
                ("sparrow", sparrow, 3), ("cuckoo", cuckoo, 2), ("owl", owl, 2), ("cricket", cricket, 6)]: single(n, f, c)
def wave():      # the swell, then the wash drawing back over the shingle
    n = int(5 * SR); t = np.arange(n) / SR
    up = lambda t0, tc, a, b: np.where(t < t0, a, b + (a - b) * np.exp(-np.maximum(0, t - t0) / tc))
    pk = 0.085 * (0.7 + r() * 0.6); e = np.where(t < 1.3, pk * (1 - np.exp(-t / 0.45)), pk * (1 - np.exp(-1.3 / 0.45)) * np.exp(-np.maximum(0, t - 1.3) / 1.1))
    x = pink(5.01)[:n]; lo, hi = biquad(x, "lowpass", 480, 0.4), biquad(x, "lowpass", 1500, 0.4); k = np.where(t < 1.3, 1 - np.exp(-t / 0.5), np.exp(-np.maximum(0, t - 1.3) / 1.2))
    return fade(Mix()((lo * (1 - k) + hi * k) * e)(burst(2.0, 0.022, "highpass", 2600, 0.5, 0.8), 1.2).out()[:n], 0.01, 0.5)
single("wave", wave, 3)
single("slap", lambda: burst(0.13, 0.04, "lowpass", 380, 0.7), 3)
single("lap", lambda: burst(0.2, 0.021, "bandpass", 900 + r() * 500, 0.8, 0.07), 3)
single("boom", lambda: biquad(brown(6), "lowpass", 260, 0.5) * np.interp(np.arange(6 * SR) / SR, [0, 0.9, 2.2, 6], [0, 0.07, 0.10, 0.001]), 2)
single("crackle", lambda: burst(0.008 + r() * 0.014, 0.04 + r() * 0.06, "bandpass", 1800 + r() * 3600, 2 + r() * 4), 8)
single("pop", lambda: burst(0.03, 0.13, "bandpass", 900 + r() * 600, 2 + r() * 4), 4)
def drop(): f = 1000 + r() * 1500; v = 0.022; return Mix()(chirp(f, f * 0.55, 0.07, v))(chirp(f * 0.98, f * 0.5, 0.09, v * 0.3), 0.16 + r() * 0.06).out()
single("drop", drop, 4)
k = lambda: 0.7 + r() * 0.25
single("step_sand", lambda: burst(0.11, 0.03 * 1.5 * k(), "bandpass", 1700 + r() * 400, 0.5, 0.02), 4)
def st_rock(): q = k(); return Mix()(burst(0.035, 0.045 * q, "bandpass", 2300 + r() * 600, 1.5))(chirp(170, 110, 0.05, 0.03 * q)).out()
single("step_rock", st_rock, 4)
def st_gravel(): q = k() * 1.5; return Mix()(burst(0.05, 0.035 * q, "bandpass", 3000 + r() * 800, 1.2))(burst(0.05, 0.025 * q, "bandpass", 3600 + r() * 800, 1.2), 0.045).out()
single("step_gravel", st_gravel, 4)
def st_wood(): q = k(); return Mix()(chirp(150 + r() * 30, 92, 0.07, 0.05 * q, "triangle"))(burst(0.025, 0.03 * q, "bandpass", 1100, 1.2)).out()
single("step_wood", st_wood, 4)
def st_water(): q = k(); return Mix()(burst(0.17, 0.05 * q, "bandpass", 1200 + r() * 500, 0.7, 0.035))(chirp(500 + r() * 300, 900, 0.05, 0.012 * q), 0.05).out()
single("step_water", st_water, 4)
def st_grass(): q = k(); return Mix()(burst(0.06, 0.03 * q, "lowpass", 850 + r() * 200, 0.5))(chirp(95, 60, 0.05, 0.035 * q)).out()
single("step_grass", st_grass, 4)
for n in ("snow", "mud"): S["step_" + n] = dict(S[n], bus="Effects")
S["step_wetsand"] = S["mud"]
for n in list(S):
    if n.startswith("step_"): S[n] = dict(S[n], bus="Effects")

# ---- what stood in for a sound that was wanted: the longest shadow was a low thunder, thin ice a slow door
S["passes"] = {"g": round(S["thunder"]["g"] * 0.5, 4), "f": S["thunder"]["f"], "bus": "World", "pitch": 0.42}
S["icecreak"] = {"g": S["creak"]["g"], "f": S["creak"]["f"], "pitch": 0.75}

# ---- the shield going up, which the browser version never sounded: as the 2D game played what Robin picked there (H: the boards and the straps together, 2026-10-20), its own levels and trims
L = []
for i, n in enumerate(BOARDS):
    a = read(FREE + n) * 0.44 * 0.7; b = read(FREE + STRAPS[i % 2])[int((0.035, 0.055)[i % 2] * SR):] * 2.0 * 0.7; x = np.zeros(max(len(a), len(b))); x[:len(a)] += a; x[:len(b)] += b; L.append(trim(x, -60, 0.0005, 0.01))
top = max(np.abs(x).max() for x in L)
for i, x in enumerate(L): write(os.path.join(OUT, "shieldup_%d.ogg" % i), x * (0.8 / top))
S["shieldup"] = {"g": round(float(top / 0.8), 4), "f": ["shieldup_%d.ogg" % i for i in range(len(L))], "spread": 0.02}

# ---- the music: what played there, untouched; and the 2D studio's liked pieces for the places that had none
M = {}
for n, title in (("day", "The meadow (2D)"), ("night", "The meadow by night (2D)")):
    shutil.copyfile(SRC + n + ".mp3", os.path.join(OUT, "song_%s.mp3" % n))
    M[n] = {"f": "song_%s.mp3" % n, "name": title, "g": 1.0}
for n, d, title in SONGS:
    x = read("%s/out/music/%s/full.wav" % (SG, d), mono=False)
    write(os.path.join(OUT, "song_%s.ogg" % n), x, q=4)
    M[n] = {"f": "song_%s.ogg" % n, "name": title, "g": 1.0}
json.dump({"name": "As it was", "sounds": S, "music": M}, open(os.path.join(OUT, "index.json"), "w", newline="\n"), indent="\t")
print(len(S), "sounds,", len(M), "songs,", sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT)) // 1000, "kB")
if len(sys.argv) == 1:      # all of it is there: now it takes the old one's place
    shutil.rmtree(SET, ignore_errors=True)
    os.replace(OUT, SET)
