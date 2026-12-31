"""Gives some shapes another material in the list (assets/models/shapes/new.json), then lays them in the game:   python tools/art/mat.py rock city_crag_1,city_crag_2"""
import json, os, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); f = R + '/assets/models/shapes/new.json'; J = json.load(open(f, encoding='utf8'))
for n in sys.argv[2].split(','): J[n]['mat'] = sys.argv[1]
json.dump(J, open(f, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=0)
subprocess.run([sys.executable, R + '/tools/shapes.py', sys.argv[2]], check=True)
