"""Measures every file under the folders or files given: one line each.   python survey.py FOLDER [part of a name ...]"""
import glob, os, sys
from concurrent.futures import ThreadPoolExecutor
from lab import *
def one(f):
    try: return row(os.path.basename(f)[:26], measure(trim(read(f))))
    except Exception as e: return os.path.basename(f) + " ? " + str(e)[:60]
L = []
for a in sys.argv[1:]:
    L += sorted(p for p in (glob.glob(a, recursive=True) if "*" in a else [os.path.join(d, f) for d, _, fs in os.walk(a) for f in fs]) if p.lower().endswith((".wav", ".flac", ".ogg", ".mp3")))
with ThreadPoolExecutor(8) as ex:
    for r in ex.map(one, L): print(r)
