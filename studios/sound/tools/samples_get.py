"""Fetches the recorded instruments the songs are played on: VSCO 2 Community Edition and the Versilian Community Sample Library, both CC0
(github.com/sgossner). Only the folders named here, into studios/sound/work/samples (not in git).   python studios/sound/tools/samples_get.py"""
import json, os, sys, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "work", "samples")
WANT = {"VSCO-2-CE": """Brass/F Horn/sus|Brass/F Horn/stac|Brass/Tenor Trombone/sus|Strings/Cello Section/susvib|Strings/Cello Section/spic|Strings/Cello Section/pizzT|Strings/Viola Section/susvib|Strings/Viola Section/spic
Strings/Violin Section/susVib|Strings/Violin Section/Spic|Strings/Violin Section/Trem|Strings/Violin Section/Pizz|Strings/Cello Section/trem|Strings/Solo Violin/Arco Vib|Strings/Solo Violin/spic|Strings/Solo Contrabass/SusVib|Strings/Solo Contrabass/Pizz|Strings/Harp
Woodwinds/Clarinet/susLong|Woodwinds/Flute/susvib|Woodwinds/Flute/expvib|Woodwinds/Oboe/Vib|Woodwinds/Bassoon/vib|Percussion/Timpani|Percussion/Timpani/Rolls
VSCO 1 Percussion/drums/other/ethnic/giant|VSCO 1 Percussion/drums/other/ethnic/giant/hand|VSCO 1 Percussion/drums/other/ethnic/giant/mallet|VSCO 1 Percussion/drums/other/ethnic/giant/sticks|VSCO 1 Percussion/varWood|VSCO 1 Percussion/varWood/Camo's Shaker|VSCO 1 Percussion/drums/tenor/tenor_lower""",
"VCSL": """Aerophones/Edge-blown Aerophones/Baroque Alto Recorder/SusVib|Aerophones/Edge-blown Aerophones/Baroque Alto Recorder/Sustain|Aerophones/Edge-blown Aerophones/Baroque Tenor Recorder/SusVib|Aerophones/Edge-blown Aerophones/Baroque Soprano Recorder/Sustain|Aerophones/Edge-blown Aerophones/Baroque Bass Recorder/SusVib
Aerophones/Edge-blown Aerophones/Ocarina, Typical/Sustains/SusVib|Chordophones/Composite Chordophones/Folk Harp|Chordophones/Zithers/Psaltery, Bowed and Plucked/LongBow|Chordophones/Zithers/Psaltery, Bowed and Plucked/Pluck|Chordophones/Zithers/Grand Piano, Kawai - Legacy/Sustains|Chordophones/Composite Chordophones/Strumstick/Finger
Idiophones/Struck Idiophones/Glockenspiel|Idiophones/Struck Idiophones/Hand Chimes|Idiophones/Plucked Idiophones/Kalimba, Kenya|Idiophones/Friction Idiophones/Wine Glasses/Sustains/Slow|Idiophones/Struck Idiophones/Shaker, Small|Idiophones/Struck Idiophones/Shaker, Large|Idiophones/Struck Idiophones/Woodblock|Idiophones/Struck Idiophones/Claves|Idiophones/Struck Idiophones/Slit Drum|Idiophones/Struck Idiophones/Tambourine 1|Idiophones/Struck Idiophones/Suspended Cymbal 1|Idiophones/Struck Idiophones/Cajon|Idiophones/Struck Idiophones/Sleigh Bells
Membranophones/Struck Membranophones/Frame Drum|Membranophones/Struck Membranophones/Bass Drum 2|Membranophones/Struck Membranophones/Tom 1/Mallet|Membranophones/Struck Membranophones/Tom 2/Mallet|Membranophones/Struck Membranophones/Conga|Membranophones/Struck Membranophones/Darbuka|Membranophones/Other Membranophones/Ocean Drum"""}
jobs = []
for repo, tree in (("VSCO-2-CE", "vsco_tree.json"), ("VCSL", "vcsl_tree.json")):
    want = set(w.strip() for w in WANT[repo].replace("\n", "|").split("|"))
    got = set()
    for x in json.load(open(os.path.join(OUT, tree)))["tree"]:
        d = x["path"].rsplit("/", 1)[0]
        if x["type"] == "blob" and d in want and x["path"].lower().endswith(".wav"):
            jobs.append((repo, x["path"], x["size"])); got.add(d)
    print(repo, "not there:", want - got)
print(len(jobs), "files,", sum(j[2] for j in jobs) // 10 ** 6, "MB")
def get(j):
    repo, p, size = j
    to = os.path.join(OUT, repo, p)
    if os.path.exists(to) and os.path.getsize(to) == size: return 0
    os.makedirs(os.path.dirname(to), exist_ok=True)
    for i in range(4):
        try:
            b = urllib.request.urlopen("https://raw.githubusercontent.com/sgossner/%s/master/%s" % (repo, urllib.parse.quote(p)), timeout=60).read()
            if len(b) == size: open(to, "wb").write(b); return 1
        except Exception as e: err = e
    print("failed", p, err); return 0
with ThreadPoolExecutor(12) as ex: print("fetched", sum(ex.map(get, jobs)))
