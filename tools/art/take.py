"""New shapes into assets/models/shapes and its list, and on into the game:   python tools/art/take.py <set's stem> <folder of .res> [name,name]
The box of each comes out of the set's own .json (z up there, y up in the game). Then tools/shapes.py lays them in the game."""
import json, os, shutil, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); D = R + '/assets/models/shapes'; L = D + '/new.json'
J = json.load(open(sys.argv[1] + '.json')); new = json.load(open(L, encoding='utf8')); some = sys.argv[3].split(',') if len(sys.argv) > 3 and sys.argv[3] else list(J)
for n in some:
    lo, hi = J[n]['box']; k = 0
    for i in (0, 1):
        f = '%s/%s.%d.res' % (sys.argv[2], n, i)
        if os.path.exists(f): shutil.copyfile(f, '%s/%s.%d.res' % (D, n, i)); k += 1
    assert k, n; new[n] = {'box': [[lo[0], lo[2], -hi[1]], [hi[0], hi[2], -lo[1]]], 'mat': 'thing', 'n': k}
json.dump(dict(sorted(new.items())), open(L, 'w', encoding='utf8', newline='\n'), indent=0, ensure_ascii=False)
subprocess.run([sys.executable, R + '/tools/shapes.py', ','.join(some)], check=True)
