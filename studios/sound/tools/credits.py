"""Which recordings each sound is cut from: the recipes are run and every file they read is noted, then its row in CREDITS.md is written anew. Doug, SD's.
    python credits.py chapter2 [name ...]"""
import sys, os, re, json, importlib
import new_effects as E
import band
SEEN = set(); raw = E._raw
MARK = (("/work/gen/", "M"), ("/work/theme/", "E"), ("VSCO", "S"), ("VCSL", "S"), ("bsb", "B"), ("weather/ref/cut", "B"), ("oga_creature", "R"), ("oga_wood_cracks", "I"), ("squish", "I"), ("lowpunch", "B"), ("meat_", "P"), ("slap_", "B"), ("splat_", "I"), ("bark_", "B"), ("/ships/ref/cut", "B"), ("/ships/ref/", "B"), ("qubodup_punch", "P"), ("oga_punch", "P"), ("male_grunts", "H"), ("tree_creak", "A"), ("ocean", "J"), ("beach_waves", "J"), ("sounds/new/drip_", "B, K"), ("oga_medieval", "N"), ("sse", "U"), ("melee", "Q"), ("swing_", "Q"), ("kenney", "K"), ("rubberduck", "R"), ("wood_chop", "W"), ("yuralria", "W"))
CUT = {"arrowhit": "N", "axe": "N", "seax": "N", "spear": "N", "dagger": "N", "xshot": "N", "whet": "N", "draw": "N"}         # runes/ref/cut: the medieval textures; the rest there is Sardin's
def mark(p):
    q = p.replace("\\", "/"); b = re.sub(r"_?\d*\.\w+$", "", os.path.basename(q))
    if "/runes/ref/cut/" in q: return CUT.get(b, "B")
    if "/bow/ref/cut/" in q: return "U" if b == "pass" else "N"      # longbow and recurve: Still North Media's; the arrows passing stand under U
    for k, m in MARK:
        if k in q: return m
    return "?" + q[-70:]
def noted(p, *a, **k): SEEN.add(mark(str(p))); return raw(p, *a, **k)


if __name__ == "__main__":
    M = importlib.import_module(sys.argv[1]); names = sys.argv[2:] or [n for n in M.RECIPES if n not in M.MINE or M.RECIPES[n].__module__ == M.__name__]
    for m in set(sys.modules.values()):
        if getattr(m, "_raw", None) is raw: m._raw = noted
    words = json.load(open(os.path.join(E.GAME, "names.json"), encoding="utf8")); p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "CREDITS.md"); hit = band.Song.hit; note = band.Song.note
    def h(*a, **k): SEEN.add("S"); return hit(*a, **k)
    def n_(*a, **k): SEEN.add("S"); return note(*a, **k)
    band.Song.hit, band.Song.note = h, n_
    for n in names:
        SEEN.clear()
        for f in vars(E).values():
            if hasattr(f, "cache_clear"): f.cache_clear()
        try: M.RECIPES[n]()
        except Exception as e: print("WRONG", n, e); continue
        row = "| `%s` | %s | %s |" % (n, words.get(n.split("@")[0], ["", ""])[1], ", ".join(sorted(SEEN)) or "reckoned"); s = open(p, encoding="utf8").read(); i = s.find("| `%s` |" % n, s.index("## The new effects"), s.index("## The old set"))
        if i >= 0: s = s[:i] + row + s[s.index("\n", i):]
        else: j = s.index("\n\n(The table is traced"); s = s[:j] + "\n" + row + s[j:]
        open(p, "w", encoding="utf8", newline="\n").write(s); print(row, flush=True)
