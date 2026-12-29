"""The words for the menu's list of sounds: rows `name|section|words` from a file into game/sounds/names.json, behind the last of the same section, or at the end. Doug, SD's."""
import json, sys, os
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../game/sounds/names.json"); N = json.load(open(p, encoding="utf8")); L = list(N.items())
for l in open(sys.argv[1], encoding="utf8"):
    if l.count("|") != 2: continue
    n, s, w = l.rstrip("\n").split("|"); L = [q for q in L if q[0] != n]; at = max([i for i, q in enumerate(L) if q[1][0] == s] or [len(L) - 1]) + 1; L.insert(at, (n, [s, w]))
open(p, "w", encoding="utf8", newline="\n").write("{\n" + ",\n".join('\t%s: %s' % (json.dumps(k, ensure_ascii=False), json.dumps(v, ensure_ascii=False)) for k, v in L) + "\n}\n"); print(len(L), "rows")
