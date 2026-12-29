"""A song of ours played anew by the song model in soundbox (ACE-Step 1.5 Turbo, its "cover"), and what came of it, measured.
The model gets our own recording of the song with its last seconds before it and its first after it, so that the answer can be made a circle again.

    sh soundbox.sh cover title LIST.txt     (it waits its turn: a model takes 12.6 GB)  a line: name | which recording (empty: the whole song) | seed | how closely (0 to 1) | how much of the recording stays (0 to 1) | what is to be heard
    python cover.py look title [names]      each answer against the song: the same notes beat by beat, its tune, its loudness, thin places, its balance

Answers go to studios/sound/work/theme/<song>/<name>.wav. Nothing here plays anything."""
import glob, json, subprocess, sys, time
import song_check, songs
from band import *

BIN = os.path.join(WORK, "mirli/bin/audiocpp/v0.9.9/audiocpp_cli.exe")
GGUF = os.path.join(WORK, "mirli/models/audiocpp/ACE-Step1.5-GGUF/turbo/ace-step-1.5-turbo-q8_0.gguf")
KEY = {"title": (76, 40, "G major"), "hall": (66, 44, "G major"), "raid_a": (132, 64, "D minor"), "raid_b": (108, 48, "A minor"), "raid_c": (76, 40, "D minor")}      # beats a minute, bars, key
ROUND = 8                                 # beats of the song laid round it on either side
T48 = 48000


def folder(n): d = os.path.join(WORK, "theme", n.replace("@", "_")); os.makedirs(d, exist_ok=True); return d


def source(name, what=""):
    """The recording the model listens to: a whole song of songs.py, or a group of it that lies there already (_strings.wav; theme.py makes those)."""
    p = os.path.join(folder(name), "_%s.wav" % (what or "source"))
    if not os.path.exists(p):
        x = songs.SONGS[name][0]().out; k = int(round(ROUND * 60 / KEY[name][0] * SR)); write(p, np.concatenate([x[-k:], x, x[:k]]), SR)
    return p


def make(name, L):
    """All that is asked for in one go, so that the model is read in once."""
    bpm, _, key = KEY[name]; D = folder(name); Q = []
    for l in open(L, encoding="utf-8"):
        if l.count("|") < 5 or l.startswith("#"): continue
        n, what, seed, near, stay, words = [q.strip() for q in l.split("|", 5)]; src = source(name, what)
        if os.path.exists(os.path.join(D, n + ".wav")): continue
        Q.append(dict(id=n, text=words, language="en", lyrics="[instrumental]", audio=src.replace("\\", "/"), task_route="cover", duration_seconds=round(sf.info(src).duration, 3), seed=int(seed), num_inference_steps=8,
                      options=dict(bpm=str(bpm), keyscale=key, timesignature="4", audio_cover_strength=near, cover_noise_strength=stay)))
    if not Q: return
    if not os.environ.get("SOUNDBOX_TURN"): sys.exit("a model waits its turn: sh studios/sound/tools/soundbox.sh cover %s LIST.txt" % name)
    j = os.path.join(D, "_ask.json"); json.dump(dict(requests=Q), open(j, "w", encoding="utf-8"), indent=1); t = time.time(); o = os.path.join(D, "_out"); os.makedirs(o, exist_ok=True)
    try: p = subprocess.run([BIN, "--task", "gen", "--family", "ace_step", "--model", GGUF, "--backend", "cuda", "--request-sequence", j, "--out-dir", o, "--out-format", "float32"], capture_output=True, text=True, errors="replace", timeout=720)      # (its place is another's after a quarter of an hour)
    except subprocess.TimeoutExpired: p = None      # what it had time for is kept; ask again for the rest
    for f in glob.glob(o + "/**/*.wav", recursive=True):
        n = next((q["id"] for q in Q if q["id"] in os.path.relpath(f, o)), None)
        if n: os.replace(f, os.path.join(D, n + ".wav"))
    print("%d asked, %.0f s, there: %s" % (len(Q), time.time() - t, " ".join(q["id"] for q in Q if os.path.exists(os.path.join(D, q["id"] + ".wav")))), "out of time" if p is None else "" if p.returncode == 0 else (p.stdout + p.stderr)[-1200:], flush=True)


def got(name, n):
    """An answer at our rate."""
    return read(os.path.join(folder(name), n + ".wav"), mono=False)


TUNE = {"title": lambda: [(5, "T"), (13, "T-"), (21, "B4:h. G4:q | C5:h E5:h | D5:q. C5:e B4:h | A4:h C5:h | B4:h. G4:q | E5:h G5:h | F5:q. E5:e D5:q C5:q | D5:w | "), (29, "T")]}
T = "G4:q B4:q D5:h | E5:q D5:q B4:h | A4:q B4:q G4:q E4:q | D4:w | G4:q B4:q D5:h | E5:q D5:q G5:h | F5:q E5:q D5:q B4:q | G4:w | "


def tune(y, name, verses=None):
    """Of the tune's notes: how many stand out at their own pitch (over the half tones and steps beside them), how far off pitch they lie on the whole (cents, and how unlike each other), verse by verse."""
    bpm = KEY[name][0]; w = 60 / bpm; m = y.mean(1); N = 65536; f = np.fft.rfftfreq(N, 1 / SR); out = []; off = []
    for bar, t in verses or TUNE[name]():
        L = line(T if t == "T" else up(T, -1) if t == "T-" else t); ok = 0; k = 0
        for at, d, n in L:
            if n is None: continue
            a = ((bar - 1) * 4 + at) * w; z = m[int((a + .06) * SR):int((a + d * w * .95) * SR)]; F = np.abs(np.fft.rfft(z * np.hanning(len(z)), N))
            def at_(q): h = hz(q); return sum(F[(f > h * j * 2 ** (-.35 / 12)) & (f < h * j * 2 ** (.35 / 12))].max() for j in (1, 2))
            v = at_(n); beside = max(at_(n + j) for j in (-2, -1, 1, 2)); ok += v > beside; k += 1
            h = hz(n); i = (f > h * 2 ** (-.6 / 12)) & (f < h * 2 ** (.6 / 12)); off.append(1200 * np.log2(f[i][F[i].argmax()] / h))
        out.append(ok / k)
    return out, float(np.median(off)), float(np.percentile(np.abs(np.array(off) - np.median(off)), 75))


def attack(y):
    """How clearly things begin: the rise from one hundredth of a second to the next in the upper half of the sound, the strongest twentieth of them, in dB."""
    e = db(frames(highpass(y.mean(1), 1500), .012, .006) + 1e-5); return float(np.percentile(np.diff(e), 98))


def look(name, names):
    bpm, bars, _ = KEY[name]; k = int(round(ROUND * 60 / bpm * SR)); n = int(round(bars * 4 * 60 / bpm * SR)); S = got(name, "_source"); A = song_check.chroma(S[k:k + n], bpm, bars)
    names = names or sorted(os.path.basename(p)[:-4] for p in glob.glob(folder(name) + "/*.wav"))
    for q in names:
        x = got(name, q); y = np.concatenate([x[k:k + n], np.zeros((max(0, k + n - len(x)), 2))]); B = song_check.chroma(y, bpm, bars); c = (A * B).sum(1).reshape(-1, 16).mean(1)
        w = np.array([(A * np.roll(B, j, 0)).sum(1).mean() for j in range(5, 60, 6)]).mean(); F = facts(y)
        t, off, un = tune(y, name); print("%-10s tune %s off %+.0f+-%.0f c, starts %.1f |" % (q, " ".join("%.2f" % v for v in t), off, un, attack(y)), end=" ")
        print("%.1f s  same %.2f (elsewhere %.2f) by fours %s | loud %.1f crest %.1f thin %.1f wide %.2f bands %s" % (len(x) / SR, c.mean(), w, " ".join("%.2f" % v for v in c), F["loud"], F["crest"], F["quietest"], F["wide"], F["bands"]), flush=True)


if __name__ == "__main__":
    if sys.argv[1] == "make": make(sys.argv[2], sys.argv[3])
    else: look(sys.argv[2], sys.argv[3:])
