"""Asks soundbox for takes of each thing in a list, and measures them. Only through soundbox.sh, which starts the server in its turn and ends it again:
   sh studios/sound/tools/soundbox.sh ask LIST.txt     a line: name | seconds | how many | what is heard
   Takes go to studios/sound/work/gen/<name>_<seed>.wav; one that is there already is not made again."""
import json, os, sys, time, urllib.request, urllib.error
from lab import *
if not os.environ.get("SOUNDBOX_TURN"): sys.exit("a model waits its turn: sh studios/sound/tools/soundbox.sh ask LIST.txt")
URL = "http://127.0.0.1:17555/api/render"
MODEL = os.environ.get("MODEL", "audiocpp-midashenglm-gen")
OUT = os.path.join(WORK, "gen")
os.makedirs(OUT, exist_ok=True)
for line in open(sys.argv[1], encoding="utf8"):
    if line.count("|") < 3 or line.startswith("#"): continue
    name, sec, many, prompt = [s.strip() for s in line.split("|", 3)]
    for seed in range(1, int(many) + 1):
        f = os.path.join(OUT, "%s_%d.wav" % (name, seed))
        if not os.path.exists(f):
            q = urllib.request.Request(URL, json.dumps({"model": MODEL, "prompt": prompt, "duration_s": float(sec), "seed": seed, "keep": False}).encode(), {"Content-Type": "application/json"})
            t = time.time()
            for i in range(20):
                try:
                    b = urllib.request.urlopen(q, timeout=300).read()
                    open(f, "wb").write(b)
                    break
                except urllib.error.HTTPError as e:
                    if e.code == 429: time.sleep(8); continue
                    print(name, seed, e.code, e.read()[:300]); break
        if os.path.exists(f): print(row("%s_%d" % (name, seed), measure(trim(read(f), -45))), flush=True)
