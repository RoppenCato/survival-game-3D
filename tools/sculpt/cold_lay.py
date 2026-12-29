"""Lays the cold set's shapes in assets/models/shapes and game/shapes, their rows in the lists, and the houses' plain data in assets/models/cold_buildings.json (called by cold.sh)."""
import json, os, shutil, sys
if sys.argv[1] == 'names':          # which of the set's pieces were asked for, each house with its inside
    some = [n for n in sys.argv[3].split(',') if n]; print(' '.join(n for n in json.load(open(sys.argv[2])) if not some or n in some or n.endswith('_in') and n[:-3] in some)); sys.exit()
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); W, kind, some = sys.argv[1], sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else '')
J = json.load(open('%s/cold%s.json' % (W, kind))); names = [n for n in some.split(',') if n in J] if some else list(J); src, dst = R + '/assets/models/shapes', R + '/game/shapes'
how = json.load(open(R + '/tools/sculpt/cold_kinds.json')); new = json.load(open(src + '/new.json', encoding='utf8')); lst = R + '/game/data/home/shapes.json'; raw = open(lst, encoding='utf8').read(); old = json.loads(raw)
for n in names:
    d = J[n]; row = {'box': d['box'], 'mat': 'lit', 'n': len(d['lods'])}
    for k in sorted((k for k in how if n.startswith(k) or k[0] == '*' and n.endswith(k[1:])), key=lambda k: (k[0] == '*', len(k))): row.update(how[k])          # by how its name begins, the longest last; then by how it ends (*_in)
    new[n] = old[n] = row
    for f in os.listdir(W + '/res'):
        if f.startswith(n + '.'): shutil.copyfile(W + '/res/' + f, src + '/' + f); shutil.copyfile(W + '/res/' + f, dst + '/' + f)
json.dump(new, open(src + '/new.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=0)
json.dump(old, open(lst, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, separators=(',', ':') if '\n' not in raw.strip() else None, indent=None if '\n' not in raw.strip() else 0)
f = '%s/cold%s_data.json' % (W, kind)
if os.path.exists(f):
    D = {n: q for n, q in json.load(open(f)).items() if n in names or not some}; out = R + '/assets/models/cold_buildings.json'; o = json.load(open(out)) if os.path.exists(out) else {}; o.update(D)
    for n in o:          # a thing that names no size of its own has its shape's
        b = (new.get(n) or {}).get('box'); 'size' in o[n] or not b or o[n].update(size=[round(b[1][0] - b[0][0], 2), round(b[1][2] - b[0][2], 2)])
    open(out, 'w', newline='\n').write('{\n' + ',\n'.join('%s: %s' % (json.dumps(k), json.dumps(o[k], separators=(', ', ': '))) for k in sorted(o)) + '\n}\n')
if some == '-': sys.exit()
print('LAID', len(names), sum(os.path.getsize(src + '/' + f) for f in os.listdir(src) if f.startswith('cold_')) // 1024, 'KB of cold shapes in all')
