"""Sheets of pictures of a figure in the game's light (tools/art/studio.gd does the drawing).
  python tools/art/sheet.py jobs.json                       jobs written by hand, see studio.gd
  python tools/art/sheet.py turn  hero.glb out.png [key=value ...]            all round it
  python tools/art/sheet.py pieces out.png oak_1,oak_2,well [cols=6 ...]     set pieces out of game/shapes, or a .glb of one
  python tools/art/sheet.py time  hero.glb run out.png [n=10 views=side,eye wear=.. ...]   a movement along its time
wear= a name of WEAR below, or mesh names with commas. Files are looked for in game/models when no folder is given."""
import json, os, subprocess, sys, tempfile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')).replace('\\', '/')
GODOT = 'C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe'
BODY = ['face', 'body', 'looseL', 'looseR']      # what is hidden under what: src/hero.js dress() of the browser version
WEAR = {'rags': BODY + ['bare', 'legs', 'feet', 'shirt', 'shorts', 'wrap'], 'tunic': BODY + ['tunic', 'trousers', 'shoes', 'wrap'],
    'fists': ['face', 'body', 'fistL', 'fistR', 'bare', 'legs', 'feet', 'shirt', 'shorts', 'wrap'], 'tunicfists': ['face', 'body', 'fistL', 'fistR', 'tunic', 'trousers', 'shoes', 'wrap'],
    'wolf': BODY + ['trousers', 'shoes', 'wolfTunic', 'wolfHood', 'wolfCloak'], 'bear': BODY + ['tunic', 'trousers', 'shoes', 'wrap', 'bearCape']}
def model(p): return p if ':' in p or p.startswith('/') else ROOT + '/game/models/' + p
def run(jobs, secs=110):
    for j in jobs:
        if 'pieces' in j or 'scene' in j: continue
        j['glb'] = model(j['glb'])
        if 'also' in j: j['also'] = model(j['also'])
        if isinstance(j.get('wear'), str): j['wear'] = WEAR.get(j['wear']) or j['wear'].split(',')
    f = tempfile.NamedTemporaryFile('w', suffix='.json', delete=False); json.dump(jobs, f); f.close()
    try:
        r = subprocess.run([GODOT, '--path', ROOT + '/game', '--resolution', '64x64', '--position', '60000,60000', '--audio-driver', 'Dummy', '--script', ROOT + '/tools/art/studio.gd', '--', 'quiet=1', 'jobs=' + f.name.replace('\\', '/')], capture_output=True, text=True, timeout=secs)
        o = [l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not any(q in l for q in ('RID', '_free_rids', 'Pages in use', 'PagedAllocator', 'never freed', '~ShaderRD', 'instance_notify', '~Dependency', 'ObjectDB', 'at: cleanup'))]; seen = set(); print('\n'.join(l[:300] for l in o if not (l in seen or seen.add(l)) and not l.startswith(('Godot Engine', 'Vulkan', 'D3D12')))[:4000])
    finally: os.unlink(f.name)
def val(v):
    try: return json.loads(v)
    except ValueError: return v
if __name__ == '__main__':
    A = sys.argv[1:]
    if A[0].endswith('.json'): run(json.load(open(A[0])))
    else:
        kv = dict((a.split('=', 1)[0], val(a.split('=', 1)[1])) for a in A[1:] if '=' in a); P = [a for a in A[1:] if '=' not in a]
        if isinstance(kv.get('views'), str): kv['views'] = kv['views'].split(':') if ':' in kv['views'] else kv['views'].split(',')
        if A[0] == 'pieces': run([{'out': os.path.abspath(P[0]).replace('\\', '/'), 'pieces': P[1].split(','), **kv}])
        elif A[0] == 'turn': run([{'glb': P[0], 'out': os.path.abspath(P[1]).replace('\\', '/'), 'views': ['front', 'three', 'side', 'back', 'threeback', 'eye'], 'cell': [560, 760], **kv}])
        else: run([{'glb': P[0], 'clip': P[1], 'out': os.path.abspath(P[2]).replace('\\', '/'), 'views': ['side', 'eye'], **kv}])
