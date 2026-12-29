"""The rite's music (chapter 2, 2026-12-29), Doug, SD's: eight layers of one round of forty seconds, which the game brings in and holds (Snd.rite), and a whole song of them for where nothing brings them in.
Twelve bars, 72 beats a minute, on D: a low bow and hands on skins, men's voices, a bronze horn, women's voices high over them, drums that thicken, strings that press, the storm. Nothing of a tune to whistle.
The voices are reckoned (choir.py): the song model in soundbox was asked first (six covers) and fell silent in the long notes.

    python rite.py    the layers -> game/sounds/new/rite_<layer>.ogg, song_rite.ogg and their place in index.json
Nothing here plays anything."""
import json, sys
from band import *
from choir import sing

BPM, BARS = 72, 12
OUT = os.path.join(GAME, "new")
W = "r:w | "
MEN = "D3:w | D3:h. r:q | D3:h F3:h | E3:h. r:q | D3:w | C3:h. r:q | D3:h A3:h | G3:h. r:q | F3:h E3:h | D3:h. r:q | C3:h E3:h | D3:h. r:q | "
MEN2 = "A2:w | A2:h. r:q | A2:h C3:h | A2:h. r:q | A2:w | G2:h. r:q | A2:h D3:h | D3:h. r:q | C3:h A2:h | A2:h. r:q | G2:h A2:h | A2:h. r:q | "
WOMEN = "r:w | A4:w | A4:h Bb4:h | A4:h. r:q | D5:w | C5:h Bb4:h | A4:w | r:h G4:h | A4:h C5:h | D5:h. r:q | E5:h D5:h | A4:h. r:q | "
WOMEN2 = "r:w | A4:w | F4:h G4:h | E4:h. r:q | A4:w | G4:h G4:h | F4:w | r:h D4:h | F4:h G4:h | A4:h. r:q | G4:h G4:h | D4:h. r:q | "


def score():
    s = Song("rite", BPM, BARS, seed=211); P = lambda p, i, t, b, v, **k: s.play(p, i, t, b, v, **k); s.plan = "a 12"
    # who sits where: (loudness, from left to right, how much hall)
    for p, d, pan, hall in (("drone", 0, 0, -6), ("men", 0, 0, -5), ("drum", 0, 0, -6), ("lur", 0, .25, 0), ("women", 0, 0, -2), ("drums", 0, 0, -7), ("strings", 0, 0, -6), ("storm", 0, 0, -6)): s.part(p, d, pan, hall)
    for b in range(1, 13, 2):      # one bow leaves where the next has come
        s.note("drone", "bassbow", (b - 1) * 4, 9.0, midi("D2"), .8, shape=(.4, .5)); s.note("drone", "cellos", (b - 1) * 4 + 4, 9.0, midi("D2" if b % 4 == 1 else "A2"), .72, shape=(.6, .5), quick=False)
        s.note("drone", "glasses", (b - 1) * 4 + 2, 5.0, midi(("D5", "A5", "D5", "E5", "A5", "D5")[b // 2]), .5, shape=(.8, .5))

    for t in range(48):      # one slow heart under it: the great skin on one, a hand on three
        if t % 4 == 0: s.hit("drum", "frame", t, .82, rate_=.72); s.hit("drum", "bdrumsoft", t, .7)
        if t % 4 == 2: s.hit("drum", "warhandp", t, .66, rate_=.85)
        if t % 16 == 15: s.hit("drum", "warhandp", t + .5, .6, rate_=.85)
    P("lur", "bonesoft", "r:q D3:h. | A3:w | r:h D4:h | A3:h. r:q | " + W * 2 + "r:q D3:h. | A3:h D4:h | E4:h. r:q | D4:w | r:h A3:h | D3:h. r:q | ", 1, .78, shape=(.5, .5))
    P("lur", "horn", W + "r:q A3:h. | r:h A3:h | E3:h. r:q | " + W * 3 + "r:q A3:h. | A3:h. r:q | A3:w | r:w | r:w | ", 1, .72, shape=(.5, .5))
    # the drums that thicken: a walking figure on hides, never even
    pat = {0: ("war", .72), 1.5: ("warhand", .66), 2: ("warhand", .72), 3: ("war", .66), 3.5: ("warhand", .62)}
    for b in range(12):
        for q, (what, v) in pat.items(): s.hit("drums", what, b * 4 + q, v + (.05 if b % 4 == 3 else 0), rate_=.9)
        for q in (.5, 1, 2.5): s.hit("drums", "frames", b * 4 + q, .56)
        if b % 4 == 3:
            for q in (2.25, 2.5, 2.75, 3.25, 3.75): s.hit("drums", "warhand", b * 4 + q, .6 + .03 * q, rate_=.9)
    # strings that press: a trembling low D with its half tone, short bows in eighths under it
    for b in range(0, 12, 2):
        s.note("strings", "cellotrem", b * 4, 8.2, midi(("D3", "D3", "Eb3", "D3", "F3", "E3")[b // 2]), .78, shape=(.6, .7)); s.note("strings", "cellotrem", b * 4, 8.2, midi("A2"), .72, shape=(.5, .7))
    for t in range(96): s.note("strings", "spiccato", t / 2, .5, midi("D3" if t % 8 not in (3, 6) else ("Eb3" if (t // 32) == 1 else "F3")), .66 + (.12 if t % 8 in (0, 3, 6) else 0) + .04 * (t % 32) / 32)
    # the storm: all the skins, low brass that swells, a roll at the end of every four bars
    for b in range(12):
        for q in (0, 1.5, 3): s.hit("storm", "bdrumhard", b * 4 + q, .8 if q == 0 else .7); s.hit("storm", "war", b * 4 + q, .84)
        for q in np.arange(0, 4, .5): s.hit("storm", "warstick", b * 4 + q, .56 + (.12 if q in (0, 1.5, 3) else 0) + .01 * (b % 4))
        if b % 4 == 3: s.hit("storm", "bdroll", b * 4 + 0.6, .74); s.hit("storm", "cymroll", b * 4 + 1.5, .64)
        if b % 2 == 0:
            for n in (("D2", "A2", "D3") if b % 4 == 0 else ("C2", "G2", "C3") if b != 6 else ("Bb1", "F2", "Bb2")): s.note("storm", "bone", b * 4, 7.0, midi(n), .72, shape=(.8, .8))
    return s


def voices(s):
    """The men and the women, each line with its own singers (choir.py); kept in work/, for it takes a minute."""
    f = os.path.join(WORK, "theme", "rite", "voices.npz"); os.makedirs(os.path.dirname(f), exist_ok=True); n = s.n; key = MEN + MEN2 + WOMEN + WOMEN2 + str(n)
    if os.path.exists(f):
        z = np.load(f)
        if str(z["key"]) == key: return z["men"].astype(float), z["women"].astype(float)
    g = lambda t, who, many, v, seed, dB, **k: sing(n, BPM, t, who, many, v, seed, **k) * lin(dB)
    low = " | ".join(("D2:w", "D2:h. r:q", "D2:w", "A1:h. r:q", "D2:w", "C2:h. r:q", "D2:w", "G1:h. r:q", "F2:h E2:h", "D2:h. r:q", "C2:h A1:h", "D2:h. r:q")) + " | "
    men = g(MEN, "men", 5, ("o", "a"), 31, 0) + g(MEN2, "men", 4, ("u", "o"), 32, -2) + g(low, "men", 3, ("m", "u"), 33, -3); women = g(WOMEN, "women", 5, ("a", "o"), 41, 0, straight=.8) + g(WOMEN2, "women", 4, ("o", "a"), 42, -3, straight=.8)
    np.savez(f, men=men.astype(np.float32), women=women.astype(np.float32), key=key); return men, women


# how loud each layer is within the whole (its loudest four seconds, dB), and its colour
LEVEL = dict(drone=-25, men=-24, drum=-25, lur=-24.5, women=-23, drums=-23.5, strings=-25, storm=-20.5)


def mix():
    s = score(); X = {}
    for p, y in zip(("men", "women"), voices(s)): s.parts[p][:] = y; s.how[p]["wide"] = 1
    ir = room(3.4, 3200, .03); L = {}
    for p in LEVEL:
        x = s.parts[p]; h = s.how[p]; m = x.mean(1, keepdims=True); x = m + (x - m) * h["wide"]; a = (h["pan"] + 1) * np.pi / 4; x = x * np.array([np.cos(a), np.sin(a)]) * np.sqrt(2)
        y = x + circ_conv(x, ir) * lin(h["room"]); y = circ(y, lambda w: 1 / np.sqrt(1 + (30 / np.maximum(w, 1e-3)) ** 6))
        if p in ("lur",): y = circ(y, tilt(0, -7, 220, 1500))      # far off over the hills
        if p in ("storm", "drums"): y = circ(y, tilt(-2.5, 0, 90, 3000))
        e = frames(weighted(y.mean(1)), 4.0, .5); y = y * lin(LEVEL[p] - float(db(e.max()))); y = tops(y, -2); X[p] = y; L[p] = facts(y)
        write(os.path.join(OUT, "rite_%s.ogg" % p), y, SR, 4); print("%-8s peak %.1f thin %.1f crest %.1f bands %s  %.2f MB" % (p, L[p]["peak"], L[p]["quietest"], L[p]["crest"], L[p]["bands"], os.path.getsize(os.path.join(OUT, "rite_%s.ogg" % p)) / 1e6))
    all_ = sum(X.values()); print("all together: peak %.1f, loudness %.1f" % (db(np.abs(all_).max()), db(np.sqrt((weighted(all_.mean(1)) ** 2).mean()))))
    # the whole song, for where nothing brings the layers in: three rounds, up to the storm and down again, so that it can go round
    n = s.n; T = np.arange(3 * n) / (3 * n); k = np.interp(T, [0, .18, .62, .84, .94, 1], [.12, .3, .8, 1, .25, .12]); RISE = dict(drone=(0, .25), men=(.12, .45), drum=(.18, .4), lur=(.3, .5), women=(.4, .7), drums=(.5, .75), strings=(.62, .95), storm=(.78, 1))
    y = np.zeros((3 * n, 2))
    for p, x in X.items(): a, b = RISE[p]; u = np.clip((k - a) / (b - a), 0, 1); u = u * u * (3 - 2 * u); u = np.maximum(u, .5) if p == "drone" else u; y += np.tile(x, (3, 1)) * u[:, None]
    y = squeeze(y, -15, 1.8); y = tops(y * lin(-20.5 - float(db(np.sqrt((weighted(y.mean(1)) ** 2).mean())))), -1.6); write(os.path.join(OUT, "song_rite.ogg"), y, SR, 4); print("song", facts(y))


def index():
    p = os.path.join(OUT, "index.json"); I = json.load(open(p, encoding="utf-8")); I["layers"] = {"rite": {n: {"f": "rite_%s.ogg" % n, "g": .64} for n in LEVEL}}
    I["music"]["rite"] = {"f": "song_rite.ogg", "name": "The offering: skins, horn and voices", "g": .72}; json.dump(I, open(p, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    mix(); index()
