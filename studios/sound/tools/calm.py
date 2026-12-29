"""The quiet pieces, which come and go (Robin, 2026-12-28: "do music a bit like in breath of the wild, where it comes and goes now and then. And we have it be more ambient").
A few notes of the songs' own tunes, slowly, by one or two players, with much air between them and a long hall; each is played once and lets itself out. The songs
themselves are untouched and stay in the menu. When a piece comes and how long it is quiet after it: snd.gd, `rest` in the list.

    python calm.py            all of them, four at a time      python calm.py day 0       one
    python calm.py index      the new set's list of music anew, songs and pieces
Nothing here plays anything."""
import json, subprocess, sys
from band import *

OUT = os.path.join(GAME, "new")
# where each sits: (loudness, from left to right, how much hall)
CHAIR = dict(piano=(-1, .08, -7), harp=(-3, -.28, -6), flute=(-4, -.1, -3), clar=(-4, .16, -4), rec=(-4, -.05, -3), fiddle=(-8, .2, -1), cello=(-5, .14, -4), strings=(-10, 0, -2), low=(-8, 0, -5), horn=(-9, .35, 1), chimes=(-6, .3, -3), high=(-13, -.3, 0), dulc=(-4, -.15, -7), kal=(-8, .35, 0), hand=(-12, 0, -1))
VOICE = dict(piano="pianosoft", harp="harp", flute="flute", clar="clarinet", rec="tenorrec", fiddle="fiddle", cello="cellos", strings="violas", low="bassbow", horn="horn", chimes="chimes", high="glasses", dulc="dulcimer", kal="kalimba")

# place: seconds of quiet after a piece (least, most), how loud its loudest second is; then the pieces: (beats a minute, [(who, bar, a line)...]); "piano+" and "strings+" lay a chord: bar, notes
P = {
"day": ((80, 200), -21, [
  (56, [("piano+", 1, "F2 C3 A3"), ("piano+", 3, "D3 A3 C4"), ("piano+", 5, "Bb2 F3 D4"), ("piano+", 7, "C3 G3 C4"), ("piano+", 9, "F2 C3 A3"), ("piano+", 11, "Bb2 F3 A3"), ("piano+", 12, "F2 C3"),
        ("piano", 1, "r:h F5:q. E5:e | D5:q C5:h. | r:h D5:q. C5:e | A4:w | r:q Bb4:e C5:e D5:q F5:q | D5:h. r:q | C5:h. r:q"), ("flute", 8, "r:q A4:q C5:h"), ("piano", 9, "r:h F5:q. E5:e | C5:h A4:h | r:q D5:q. C5:e A4:q | F4:w"),
        ("strings+", 5, "F3 D4"), ("strings+", 9, "C4 A4"), ("strings+", 11, "F3 D4")]),
  (60, [("harp", 1, "F3:q C4:q A4:h"), ("harp", 3, "D3:q A3:q F4:h"), ("harp", 5, "Bb2:q F3:q D4:h"), ("harp", 7, "C3:q G3:q E4:h"), ("harp", 9, "F3:q C4:q A4:h"), ("harp", 11, "Bb2:q F3:q D4:h | F2:q C3:q F3:h"),
        ("flute", 2, "r:q A4:e C5:e F5:h | E5:q D5:h."), ("flute", 6, "r:q D5:q. C5:e A4:q | G4:h. r:q"), ("flute", 10, "r:q A4:e C5:e F5:q G5:q | F5:h D5:h | C5:w"), ("high", 4, "A5:h. r:q"), ("high", 8, "G5:h. r:q")]),
  (54, [("strings+", 1, "F3 C4 A4"), ("strings+", 3, "G3 D4 Bb4"), ("strings+", 5, "E3 C4 G4"), ("strings+", 7, "D3 A3 F4"), ("strings+", 9, "Bb2 F3 D4"), ("strings+", 11, "F3 C4"),
        ("chimes", 2, "r:h C5:h"), ("chimes", 4, "r:h D5:h"), ("chimes", 6, "r:q C5:q E5:h"), ("clar", 8, "r:q F4:q. E4:e D4:q | D4:h. r:q"), ("chimes", 10, "r:h F5:h"), ("chimes", 12, "C5:w")]),
  (58, [("piano+", 1, "D3 A3 F4"), ("piano+", 3, "G2 D3 Bb3"), ("piano+", 5, "C3 G3 E4"), ("piano+", 7, "A2 E3 C4"), ("piano+", 9, "Bb2 F3 D4"), ("piano+", 11, "F2 C3 A3"),
        ("piano", 1, "r:h A4:q C5:q | F5:h. r:q | r:h D5:q Bb4:q | G4:h. r:q"), ("clar", 5, "r:q G3:q C4:q E4:q | D4:q C4:h. | r:q A3:q C4:h | E4:h. r:q"), ("piano", 9, "r:h F5:q. D5:e | C5:h. r:q"), ("clar", 11, "r:h A3:h | C4:w")])]),
"dusk": ((60, 150), -21.5, [
  (56, [("piano+", 1, "Bb2 F3 D4"), ("piano+", 3, "G2 D3 Bb3"), ("piano+", 5, "Eb3 Bb3 G4"), ("piano+", 7, "F2 C3 Bb3"), ("piano+", 9, "G2 D3 Bb3"), ("piano+", 10, "Eb3 Bb3"), ("piano+", 11, "Bb2 F3 D4"),
        ("clar", 1, "r:q F4:q Bb4:h | D5:h. r:q | C5:q. Bb4:e G4:h"), ("piano", 4, "r:h D5:q F5:q"), ("clar", 5, "r:q G4:q Bb4:q Eb5:q | D5:q C5:h."), ("piano", 8, "r:q F5:q C5:h"), ("clar", 9, "r:q D5:q. C5:e Bb4:q | G4:h. r:q | F4:w")]),
  (54, [("harp", 1, "Eb3:q Bb3:q G4:h"), ("harp", 3, "D3:q A3:q F4:h"), ("harp", 5, "C3:q G3:q Eb4:h"), ("harp", 7, "F3:q C4:q Eb4:h"), ("harp", 9, "Eb3:q Bb3:q G4:h"), ("harp", 11, "Bb2:q F3:q D4:h"),
        ("cello", 2, "r:q G3:h F3:q | A3:h. r:q"), ("chimes", 4, "r:h A4:h"), ("cello", 5, "r:q Eb3:q G3:h | C4:h Bb3:h | A3:h. r:q"), ("chimes", 8, "r:h C5:h"), ("cello", 9, "r:h G3:q Bb3:q | Eb4:h D4:h | D4:h C4:h | Bb3:w"), ("chimes", 12, "r:h F5:h")])]),
"night": ((110, 260), -23, [
  (52, [("piano+", 1, "D3 A3"), ("piano+", 3, "Bb2 F3"), ("piano+", 5, "D3 A3"), ("piano+", 7, "G2 D3 Bb3"), ("piano+", 9, "A2 E3"), ("piano+", 11, "D2 A2 D3"),
        ("piano", 1, "r:h A4:q. Bb4:e | A4:q F4:h. | r:h D4:h"), ("high", 4, "A5:h. r:q"), ("piano", 5, "r:h A4:q. Bb4:e | C5:q D5:h. | r:q Bb4:q. C5:e Bb4:q | G4:h. r:q | A4:h. r:q | E4:h. r:q | r:h F4:h | D4:w")]),
  (54, [("harp", 1, "D3:q A3:q F4:h"), ("harp", 3, "Bb2:q F3:q D4:h"), ("harp", 5, "G3:q D4:q Bb4:h"), ("harp", 7, "A2:q E3:q A3:h"), ("harp", 9, "Bb2:q F3:q D4:h"), ("harp", 11, "D3:q A3:q D4:h"),
        ("rec", 2, "r:q A4:q. Bb4:e A4:q | F4:h D4:h"), ("rec", 6, "r:q Bb4:q. A4:e G4:q | A4:h. r:q"), ("rec", 10, "r:q D5:q C5:q A4:q | F4:h E4:h | D4:w")]),
  (50, [("strings+", 1, "D3 A3"), ("strings+", 4, "Bb2 F3"), ("strings+", 7, "G2 D3"), ("strings+", 9, "D3 A3"),
        ("chimes", 1, "r:h A4:h | r:h F5:h | D5:w | r:w | r:q F4:q D5:h | r:h A4:h | r:h Bb4:h | G4:w | r:h A4:h | D5:w")])]),
"mountain": ((70, 180), -21, [
  (52, [("strings+", 1, "D3 A3"), ("strings+", 3, "D3 A3 F#4"), ("strings+", 5, "G2 D3 B3"), ("strings+", 7, "D3 A3"), ("strings+", 9, "B2 F#3 D4"), ("strings+", 11, "A2 E3"), ("strings+", 12, "D3 A3"),
        ("horn", 2, "r:h D4:h | A4:h. r:q"), ("horn", 6, "r:h B4:q. A4:e | F#4:h. r:q"), ("flute", 8, "r:h F#5:q E5:q | D5:h. r:q"), ("horn", 10, "r:h D4:h | A3:h. r:q | D4:w")]),
  (56, [("harp", 1, "D3:q A3:q F#4:h"), ("harp", 4, "G3:q D4:q B4:h"), ("harp", 7, "B2:q F#3:q D4:h"), ("harp", 10, "A2:q E3:q A3:h"), ("harp", 12, "D3:q A3:q D4:h"),
        ("rec", 2, "r:h D4:h | A4:h D5:h"), ("rec", 5, "r:q B4:q A4:h | F#4:h. r:q"), ("flute", 8, "r:h D5:h | F#5:h E5:h"), ("rec", 11, "r:q A4:q G4:q E4:q | D4:w")]),
  (50, [("strings+", 1, "D3 A3"), ("strings+", 4, "A2 E3"), ("strings+", 6, "B2 F#3"), ("strings+", 9, "G2 D3"), ("strings+", 11, "D3 A3"),
        ("fiddle", 1, "r:h A4:h | F#4:h. r:q"), ("chimes", 3, "r:h D5:h"), ("fiddle", 4, "r:h E4:h | C#5:h. r:q"), ("fiddle", 7, "r:h D5:q F#5:q | A5:h. r:q"), ("chimes", 9, "r:h B4:h | A4:w | D5:w")])]),
"sea": ((70, 180), -20.5, [
  (58, [("harp", 1, "A2:q E3:q C4:h"), ("harp", 3, "D3:q A3:q F#4:h"), ("harp", 5, "A2:q E3:q C4:h"), ("harp", 7, "C3:q G3:q E4:h"), ("harp", 9, "G2:q D3:q B3:h"), ("harp", 11, "A2:q E3:q A3:h"),
        ("flute", 2, "r:q E5:h D5:q | C5:q A4:h."), ("strings+", 5, "C4 E4"), ("flute", 6, "r:h E5:q G5:q | E5:h. r:q"), ("strings+", 9, "B3 D4"), ("flute", 10, "r:h B4:q C5:q | A4:h. r:q")]),
  (54, [("low", 1, "A1:h. r:q"), ("cello", 1, "r:q A3:h C4:q | E4:h. r:q"), ("chimes", 3, "r:q E5:q A4:h"), ("low", 4, "D2:h. r:q"), ("cello", 4, "r:h D4:q C4:q | A3:h. r:q"), ("chimes", 6, "r:q D5:q G4:h"),
        ("low", 7, "C2:h. r:q"), ("cello", 7, "r:h C4:q D4:q | E4:h. r:q"), ("chimes", 9, "r:q E5:q B4:h"), ("low", 10, "A1:h. r:q"), ("cello", 10, "r:h C4:h | A3:w"), ("chimes", 12, "r:h E5:h")]),
  (56, [("piano+", 1, "A2 E3 B3"), ("piano+", 3, "D3 A3 F#4"), ("piano+", 5, "F2 C3 A3"), ("piano+", 7, "G2 D3 B3"), ("piano+", 9, "A2 E3 C4"), ("piano+", 11, "A2 E3"),
        ("piano", 2, "r:h E5:h"), ("piano", 4, "r:h D5:q A4:q"), ("fiddle", 5, "r:h A4:q C5:q | E5:h. r:q | D5:q B4:h."), ("piano", 8, "r:q D5:q B4:h"), ("fiddle", 9, "r:q C5:q B4:q A4:q | A4:h. r:q"), ("piano", 10, "r:h E5:h | A4:w")])]),
"village": ((45, 110), -21.5, [
  (66, [("harp", 1, "G3:q D4:q B4:h"), ("harp", 3, "C3:q G3:q E4:h"), ("harp", 5, "D3:q A3:q D4:h"), ("harp", 7, "E3:q B3:q G4:h"), ("harp", 9, "C3:q G3:q E4:h"), ("harp", 11, "G2:q D3:q B3:h"),
        ("clar", 2, "r:q D4:q G4:q B4:q | A4:q G4:h. | r:h E4:q D4:q | D4:h. r:q"), ("clar", 8, "r:q B4:q D5:h | C5:q B4:e A4:e G4:h | E4:h. r:q | r:q D4:q G4:h")]),
  (70, [("dulc", 1, "G3:q D4:q G4:q B4:q | A4:h G4:h"), ("fiddle", 3, "r:q B4:q D5:h"), ("dulc", 4, "G3:q C4:q E4:h | D4:w"), ("fiddle", 6, "r:q E5:q D5:q B4:q"), ("dulc", 7, "G3:q B3:q D4:q G4:q | E4:h. r:q"), ("fiddle", 9, "r:q G4:q A4:q B4:q"),
        ("dulc", 10, "G3:q C4:q E4:q G4:q | A4:h B4:h | G4:w"), ("fiddle", 12, "r:h B4:h")]),
  (60, [("piano+", 1, "C3 G3 E4"), ("piano+", 3, "G2 D3 B3"), ("piano+", 5, "A2 E3 C4"), ("piano+", 7, "D3 A3"), ("piano+", 9, "C3 G3 E4"), ("piano+", 11, "G2 D3 G3"),
        ("piano", 1, "r:h G5:q F#5:e E5:e | D5:q B4:h."), ("rec", 4, "r:h B4:q D5:q"), ("piano", 5, "r:h C5:q D5:q | E5:h. r:q | r:h D5:q C5:e B4:e | A4:h. r:q | r:h G4:q B4:q | D5:h. r:q | r:h B4:h | G4:w")])]),
"cave": ((60, 160), -25, [
  (50, [("low", 1, "D2:h. r:q"), ("low", 3, "D2:h. r:q"), ("low", 5, "Bb1:h. r:q"), ("low", 7, "D2:h. r:q"), ("low", 9, "D2:h. r:q"), ("kal", 2, "r:h A4:h"), ("kal", 4, "r:q D5:e F5:e r:h"), ("kal", 6, "r:h E5:q r:q"), ("kal", 8, "r:q A4:e D5:e r:h"),
        ("clar", 3, "r:h A3:h | F3:h. r:q"), ("clar", 7, "r:h D4:h | Bb3:h A3:h")]),
  (48, [("hand", 1, "x"), ("high", 1, "r:h D5:h"), ("cello", 2, "D3:h. r:q"), ("high", 3, "A4:h. r:q"), ("hand", 4, "x"), ("cello", 5, "Bb2:h. r:q"), ("high", 5, "r:h F5:h"), ("cello", 7, "A2:h. r:q"), ("high", 7, "E5:h. r:q"), ("hand", 7, "x"), ("cello", 8, "D3:h. r:q"), ("high", 9, "D5:h. r:q")]),
  (50, [("harp", 1, "D3:h A3:h"), ("rec", 2, "r:h F4:h | E4:h D4:h"), ("harp", 4, "Bb2:h F3:h"), ("harp", 6, "G2:h D3:h"), ("rec", 6, "r:h A4:q Bb4:q | A4:h. r:q"), ("harp", 8, "D3:h A3:h"), ("low", 1, "D2:h. r:q"), ("low", 8, "D2:h. r:q"), ("kal", 9, "r:h D5:h")])]),
}

import regions                                                          # the pieces of chapter 2, written the same way
P.update(regions.P); CHAIR.update(regions.CHAIR); VOICE.update(regions.VOICE)


def make(place, i):
    rest, _, L = P[place]; bpm, score = L[i]; last = max(b + (0 if who in ("hand",) or who.endswith("+") else int(np.ceil(beats(t) / 4)) - 1) for who, b, t in score); s = Song("%s %d" % (place, i), bpm, last + 3, seed=700 + 10 * len(place) + i)
    for who, bar, t in score:
        w = who.rstrip("+"); d, pan, hall = CHAIR[w]; s.part(w, d, pan, hall); at = (bar - 1) * 4 + .5
        if who in regions.SING:
            import choir; g, many, vowel = regions.SING[who]; L_ = [((bar - 1) * 4 + .5 + a, d_, n) for a, d_, n in line(t) if n is not None]
            y = choir.sing(s.n, bpm, L_, who=g, many=many, vowel=vowel, seed=900 + bar + i, straight=.75, air=-20, slide=.22, wide=.7); e = frames(y.mean(1), .2, .05); y *= .1 / np.sqrt((e[e > e.max() * .1] ** 2).mean()); s.parts[w] += y; continue
        if who == "hand": s.hit("hand", "warhandp", at, .74); continue
        if who == "piano+":
            nx = min([b for q, b, _ in score if q == who and b > bar] or [bar + 2]); hold = min(7.5, (nx - bar) * 4 - .1)      # the pedal is lifted where the chord changes
            for j, n in enumerate(t.split()): s.note(w, "pianosoft", at + j * .16, hold - j * .16, midi(n), .72 - .015 * j, .02)
        elif who == "strings+":
            for j, n in enumerate(t.split()): m = midi(n); inst = "cellos" if m < 53 else "violas" if m < 67 else "violins"; s.note(w, inst, at + j * .3, min(6, 5.4 / s.beat), m, .72, .03, (.75, .5), .1, quick=False)
        else:
            ring = KIT[VOICE[w]].get("ring")
            for a, d_, n in line(t):
                beside = any(m is not None and a < b < a + 5 and 0 < abs(m - n) <= 2 for b, _, m in line(t)) if n is not None else False      # a step away: the finger leaves the one before
                if n is not None: s.note(w, VOICE[w], at + a, min([b - a + .1 for b, _, m in line(t) if b > a and m is not None and 0 < abs(m - n) <= 2]) if ring and beside else max(d_, 5) if ring else min(d_ * .97, 5.2 / s.beat), n, (.76 if w == "piano" else .74) + (.03 if d_ >= 2 else 0), .022, None if ring else (.35, .42), .06)
    s.mix(hall=3.8, dark=3300, loud=-26, top=-3, glue=1.5, report="-v" in sys.argv, pre=.03, air=1.0); x = s.out
    e = frames(x.mean(1), .1, .02); on = np.nonzero(e > e.max() * lin(-58))[0]; x = fade(x[:min(len(x), int((on[-1] * .02 + .3) * SR))], .01, 2.0)
    W = frames(weighted(x.mean(1)), 1.0, .1); x = x * lin(-20 - float(db(W.max()))); p = float(db(np.abs(x).max()))
    if p > -1.5: x = tops(x, -1.5)
    f = "calm_%s_%d.ogg" % (place, i); write(os.path.join(OUT, f), x, SR, 4); q = float((W > W.max() * lin(-18)).mean())
    print("%-12s %4.0f s, %2d notes, peak %.1f, sounding %.0f%%, wide %.2f, bands %s, last second %.0f dB, %.2f MB" % (f, len(x) / SR, len(s.score), p, 100 * q, facts(x)["wide"], facts(x)["bands"], db(np.abs(x[-SR // 4:]).max()), os.path.getsize(os.path.join(OUT, f)) / 1e6), flush=True)


def index():
    """The new set's music: for each place its quiet pieces under its own name, and its songs from end to end as @whole (and what else they are called)."""
    import songs; p = os.path.join(OUT, "index.json"); kept = {k: e for k, e in json.load(open(p, encoding="utf-8"))["music"].items() if k == "rite"}; songs.index(); I = json.load(open(p, encoding="utf-8")); M = I["music"]; N = {}
    for place, (rest, loud, L) in P.items():
        f = [n for n in ("calm_%s_%d.ogg" % (place, i) for i in range(len(L))) if os.path.exists(os.path.join(OUT, n))]
        if f: N[place] = {"f": f, "name": "Comes and goes", "g": round(float(lin(loud + 20)), 3), "rest": list(rest)}
    for k, f, words, more in (("title", "song_title_hall.ogg", "Skargard, calmer, with a choir", {}), ("title@band", "song_title_band.ogg", "Skargard, calmer, our players alone", {"apart": 1})):      # the theme made anew (theme.py); the others only when they are chosen
        if not os.path.exists(os.path.join(OUT, f)): continue
        if k == "title": M["title@first"] = dict(M.pop("title"), name="Skargard, the first", apart=1)
        W = weighted(sf.read(os.path.join(OUT, f), always_2d=True)[0].mean(1)); N[k] = {"f": f, "name": words, "g": round(float(lin(-23.5 - db(np.sqrt((W ** 2).mean())))), 3), **more}
    for k, e in M.items(): N[k + "@whole" if k in N and "rest" in N[k] else k] = e
    N.update(kept); I["music"] = N; json.dump(I, open(p, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1); print(list(N))


if __name__ == "__main__":
    A = [a for a in sys.argv[1:] if a != "-v"]
    if A == ["index"]: index()
    elif len(A) == 2 and A[1].isdigit(): make(A[0], int(A[1]))
    else:
        T = [(p, str(i)) for p in P if (not A or p in A) for i in range(len(P[p][2]))]; R = []
        while T or R:
            while T and len(R) < 4: R.append(subprocess.Popen([sys.executable, __file__, *T.pop(0)]))
            R[0].wait(); R = [q for q in R if q.poll() is None]
        index()
