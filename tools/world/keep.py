"""What can be gathered keeps its number when a water is laid anew: a save knows a felled tree by its number alone (Gather, Play.S.gone), and one thing more or less on an island gave every one after it another's.
    python tools/world/keep.py south C:/home.json.gz-as-it-was      (the last step of water.sh)
What stands where a thing of its kind stood has that one's number; what is new gets one that nothing had."""
import gzip, json, os, sys
from base import TO, write

water, was = sys.argv[1:3]
old, new = (json.loads(gzip.open(f).read()) for f in (was, os.path.join(TO, water, 'home.json.gz')))
at = lambda q: (q['q'][0], round(q['x'], 2), round(q['z'], 2))
had = {}
for q in old['grow']: had.setdefault(at(q), []).append(q['id'])      # (up a hop pole three bushes stand in one spot)
used, top, kept = {int(q['id']) for q in old['grow']}, {}, 0
for q in new['grow']:
    i, l = had.get(at(q)), int(q['l'])
    if i:
        i = i.pop(0)
        kept += 1
    else:
        top[l] = top.get(l, l * 100000 + 80000) + 1
        while top[l] in used: top[l] += 1
        i = float(top[l])
    q['id'] = i
assert len({q['id'] for q in new['grow']}) == len(new['grow']) and max(top.values(), default=0) % 100000 < 99999
write(f'{water}/home.json', json.dumps(new, separators=(',', ':'), ensure_ascii=False).encode())
print(f'{water}: {kept} things to gather keep their number, {len(new["grow"]) - kept} are new, {len(old["grow"]) - kept} are gone')
