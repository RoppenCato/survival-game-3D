"""Castles to look at: one island with a castle of every size on ground of different kinds, out of grow_castle.py. Not shown to the player, and its data is not kept in git.
    python tools/world/castles.py [seed: 1] [C:/folder/seen from above] ; sh tools/run.sh water=castles go=1 ..."""
import sys
from water import *
import grow_castle

SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 1
w = Water('castles', seed=SEED, name='The Castles', under='Where the masons try their hand', way=[1, 0], next={'west': 'home'}, sea_ice=True, wind=1.)
i = w.island('Borgey', 'big', [(-230, -260), (-60, -300), (120, -290), (260, -230), (310, -80), (290, 90), (220, 230), (60, 290), (-110, 280), (-240, 210), (-310, 70), (-300, -120)], ragged=12)
i.swell(1.4, 90)
i.hill(-130, -130, 17, 62, top=22)                                      # a low hill by itself
i.ridge([(60, -220, 10), (130, -170, 24), (190, -110, 26), (230, -40, 12)], 74, rock=.5, ledge=5)          # a back of rock
i.hill(120, 130, 13, 110, top=52)
AT = [('small', -160, 120), ('small', -130, -130), ('middle', 160, -140), ('great', 110, 130)]
got = [grow_castle.castle(i, x, z, SEED * 10 + n, size) for n, (size, x, z) in enumerate(AT)]
i.wild('mixed', .4)
w.wake(-40, 0, 180)
w.save(sys.argv[2] if len(sys.argv) > 2 else None)
json.dump([[f'castle {n} {k[7:]}', L] for n, q in enumerate(got) for k, L in q['ways']], open(os.path.join(TO, 'castles', 'ways.json'), 'w'), separators=(',', ':'))          # for him who walks them all: sh tools/play.sh qa_south all C:/folder water=castles
