"""Where the parts of home water lie in the world that has always stood, and what its places are called (docs/generated-home.md): game/data/spots.json.      python tools/world/spots.py
The scripts of the game ask there (game/src/spots.gd) and know no point of the map of their own. A world out of a number has such a file from home.py."""
import gzip, json, math, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
THERE = {
    'names': {'thorgunnastad': 'Thorgunnastad', 'brynjasmark': 'Brynjasmark', 'dagnysnes': 'Dagnysnes', 'torstensdal': 'Torstensdal', 'saltvik': 'Saltvik', 'ulfarstad': 'Ulfarstad', 'tangholm': 'Tangholm',
              'almey': 'Almey', 'torsey': 'Furuholm', 'hvalsey': 'Hvalsey', 'ravnsey': 'Ravnsey', 'selsholm': 'Selsholm', 'svanesey': 'Svanesey'},
    'at': {'jetty': [857.25, 736.75], 'yard': [341.0, 56.5], 'reeds': [663.0, 401.2], 'reeds_from': [647.0, 397.5], 'guest': [385.15, 109.10, -2.073], 'second': [564.0, 243.0]},
    'beasts': {'boar': [[-20, -52], [26, 40], [32, -34], [-62, 68], [64, 52], [-150, 58], [-72, -96], [62, -92]],
               'deer': [[36, -20], [8, -50], [46, 34], [-84, 92], [-46, -104], [-134, -100], [-176, 58], [84, 82], [-6, -96]]},      # none on the way from the wreck to the farm: he comes there with nothing in his hands
    # where, what it is drawn from by chance, how large, and which way it lies: the ice went the same way over them all, a little west of north
    'skerries': [[-16.0, -258.0, 11, 1.0, .30], [1108.0, -57.0, 23, 1.12, .12], [366.0, -419.0, 37, .9, .42], [668.0, 522.0, 58, .95, .05], [1124.0, 492.0, 71, 1.05, .22]],
    'is': {'heart': [470, -45], 'reach': [980, 1110], 'chart': [-550, -960, 2048], 'seen': [-520, -920, 2080], 'eye': [-195.5, 0.0], 'all': [470, 90, 910, 975]},
}


# which way each part lies in the words of whoever tells of it, seen from the first village's green ({way:saltvik} in game/text: Text.file)
WAYS = {'almey': 4, 'torsey': 5, 'hvalsey': 6, 'ravnsey': 7, 'selsholm': 8, 'svanesey': 9}
ROUND = ['north', 'north-east', 'east', 'south-east', 'south', 'south-west', 'west', 'north-west']


def way(a, b): return ROUND[round(math.degrees(math.atan2(b[0] - a[0], a[1] - b[1])) / 45) % 8]


def ways(home):
    "Out of a home.json: {part: way}."
    V, L = home['v_places'], {l['id']: l for l in home['lands']}
    o = V[0]['focus']
    w = {k: way(o, [L[n]['cx'], L[n]['cz']]) for k, n in WAYS.items() if n in L}
    for k, n in (('saltvik', 2), ('ulfarstad', 3), ('tangholm', 10)):
        if n in L: w[k] = way(o, [L[n]['cx'], L[n]['cz']])
    for i, k in ((1, 'dagnysnes'), (2, 'torstensdal')):
        if i < len(V): w[k] = way(o, V[i]['focus'])
    if home.get('mouth'): w['cave'] = way(o, [home['mouth']['x'], home['mouth']['z']])
    return w


def write(folder, what):
    f = os.path.join(folder, 'home.json.gz')
    if not os.path.exists(f): f = os.path.join(folder, 'home', 'home.json.gz')
    if os.path.exists(f): what = dict(what, way=ways(json.loads(gzip.open(f).read())))
    with open(os.path.join(folder, 'spots.json'), 'w', encoding='utf-8', newline='\n') as f: json.dump(what, f, separators=(',', ':'), ensure_ascii=False)


if __name__ == '__main__': write(os.path.join(ROOT, 'game/data'), THERE)
