"""What can be gathered keeps its number when a water is laid anew: a save knows a felled tree by its number alone (Gather, Play.S.gone), and one thing more or less on an island gave every one after it another's.
    python tools/world/keep.py south C:/home.json.gz-as-it-was      (the last step of water.sh)
What stands where a thing of its kind stood has that one's number; what is new gets one that nothing had."""
import gzip, json, os, sys
from base import TO, write

water, was = sys.argv[1:3]
old, new = (json.loads(gzip.open(f).read()) for f in (was, os.path.join(TO, water, 'home.json.gz')))
at = lambda q: (q['q'][0], round(q['x'], 2), round(q['z'], 2))
spot = lambda q: (q['k'], round(q['x'], 2), round(q['z'], 2))          # another bush in a bush's place, another elm in an elm's: a save means what stands there
had, there = {}, {}
for q in old['grow']: had.setdefault(at(q), []).append(q['id'])      # (up a hop pole three bushes stand in one spot)
for q in old['grow']: there.setdefault(spot(q), []).append(q['id'])
same = {}
for n, q in enumerate(new['grow']):
    if had.get(at(q)): same[n] = had[at(q)].pop(0)
given = set(same.values())
for n, q in enumerate(new['grow']):
    if n in same: continue
    i = next((i for i in there.get(spot(q), []) if i not in given), None)
    if i is not None: same[n] = i; given.add(i)
used, top, kept = {int(q['id']) for q in old['grow']}, {}, 0
for n, q in enumerate(new['grow']):
    i, l = same.get(n), int(q['l'])
    if i is not None: kept += 1
    else:
        top[l] = top.get(l, l * 100000 + 80000) + 1
        while top[l] in used: top[l] += 1
        i = float(top[l])
    q['id'] = i
assert len({q['id'] for q in new['grow']}) == len(new['grow']) and max(top.values(), default=0) % 100000 < 99999
write(f'{water}/home.json', json.dumps(new, separators=(',', ':'), ensure_ascii=False).encode())
print(f'{water}: {kept} things to gather keep their number, {len(new["grow"]) - kept} are new, {len(old["grow"]) - kept} are gone')
