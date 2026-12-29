"""Every name of a sound the game asks for, and whether there is one: python asked.py [-v]. Doug, SD's.
Looks through game/src for the calls that go to Snd (also those that go round by a function of the caller's own), and says what is missing, what stands in, and what nobody asks for."""
import glob, json, os, re, sys
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../game/")
I = {s: json.load(open(R + "sounds/%s/index.json" % s, encoding="utf8"))["sounds"] for s in ("new", "old")}
src = {os.path.basename(f): open(f, encoding="utf8").read() for f in glob.glob(R + "src/**/*.gd", recursive=True)}
ALSO = dict(re.findall(r'"([\w.]+)": "([\w.]+)"', src["snd.gd"].split("const ALSO")[1].split("}")[0]))
asked = {}
for f, t in src.items():
    if f == "snd.gd": continue
    for m in re.finditer(r'\b(?:Snd\.(?:say|at|bed|cut|echo)|(?:\w+\.)?(?:say|_say|_snd|sound|_sound|hear|_hear|noise|_noise|call|_call|cry|_cry|voice|_voice|_either))\(\s*"([a-z][\w.]*)"', t): asked.setdefault(m.group(1), set()).add(f)
have = lambda n: n in I["new"] or n in I["old"] or n in ALSO
if __name__ == "__main__":
    sure = {n for f, t in src.items() if f != "snd.gd" for n in re.findall(r'\bSnd\.(?:say|at|bed|cut|echo)\(\s*"([a-z][\w.]*)"', t)}
    print("asked of Snd and missing:", sorted((n, *asked[n]) for n in sure if not have(n)))
    print("asked some other way, no such sound (may be something else):", sorted((n, *asked[n]) for n in asked if n not in sure and not have(n))[: 400 if "-v" in sys.argv else 60])
    lit = "\n".join(t for f, t in src.items() if f != "snd.gd")
    print("made and named nowhere in the game:", sorted(n for n in I["new"] if "@" not in n and '"%s"' % n not in lit))
