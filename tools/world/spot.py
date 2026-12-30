"""A place's middle and so many metres off it, as eyes.gd reads it: python tools/world/spot.py <water> <name or number> dx dz high"""
import gzip, json, sys
w, n, dx, dz, up = sys.argv[1:6]
P = json.loads(gzip.open(f'game/data/{w}/home.json.gz').read())['v_places']
p = next((q for q in P if q['name'] == n), None) or P[int(n)]
print(f"up,{p['x'] + float(dx):.1f},{p['z'] + float(dz):.1f},{up}" if len(sys.argv) < 7 else (p['x'], p['z']))
