"""The trial water: one island half a kilometre across with a little of everything water.py can make, to walk about in and to copy from. Not shown to the player.
    python tools/world/trial.py [C:/folder/seen from above] ; sh tools/run.sh water=trial go=1 ..."""
import sys
from water import *

w = Water('trial', seed=3, name='The Trial', under='Where the maker tries his hand', way=[1, 0], next={'west': 'home'}, beasts={'deer': [[0, 3]], 'boar': [[0, 2]]}, sea_ice=True, wind=1.)
i = w.island('Provey', 'big', [(-60, -235), (70, -240), (165, -190), (225, -95), (235, 20), (195, 120), (120, 190), (40, 205), (-20, 160), (-70, 215), (-165, 190), (-225, 100), (-240, -20), (-205, -130), (-140, -205)], ragged=9)

# the land: a hill with snow on its top, one terrace cut into its foot, rolling ground
i.swell(1.4, 80)
i.hill(-20, -120, 46, 150)
i.ridge([(-120, -150, 10), (-60, -150, 24), (20, -140, 26), (80, -120, 8)], 46, rock=.8, ledge=5)
i.terrace([(-46, -32), (44, -34), (52, 10), (40, 34), (-38, 36), (-54, 6)], 12, face='stone')
i.lake(135, -20, 26)
i.river([(108, -88), (118, -60), (130, -44)], 1.6, .6)
i.snow(40, 10)

# its roads: up from the jetty through the gate, one round to the fields, a ramp to the hill
i.road([(-22, 158), (-18, 128), (-4, 96), (0, 66), (0, 40), (0, 14)], 4, 'cobble', steep=.16)
i.road([(-4, 96), (-40, 100), (-84, 84), (-120, 60), (-150, 20)], 2.6, 'earth')
i.road([(4, 92), (44, 80), (84, 50), (104, 22)], 2.6, 'gravel')
i.path([(-120, 60), (-128, 20), (-110, -30), (-84, -66), (-50, -92), (-24, -116)])

# the village behind its wall
p = i.place('Provestad', 'village', 0, 4, r=80)
p.hearth(0, 2)
p.house('longhouse', -26, -14, 90, what='farmer', name='hall')
p.house('longhouse', 26, -12, 270, what='smith', name='smiths')
p.house('house', -28, 18, 60, what='weaver', name='weaver')
p.house('house', 27, 16, 290, what='merchant', name='merchant')
p.house('store', -8, -24, 10)
p.house('smithy', 9, -23, 350)
p.put('well', 9, 6, 20).put('stall_1', -9, 10, 90).put('choppingBlock', 11, -9).put('woodpile', 13.5, -11, 30).put('butcherTable', -11, -5, 70).put('workbench', 14, -20, 0)
i.wall([(-50, -36), (48, -38), (57, 10), (44, 39), (-42, 41), (-60, 6)], 'stone', closed=True, gates=[(0, 41, 4, 'South gate')], stairs=[(24, 40), (-50, -8)], place=p)

# outside it: farms by the road, the harbour
p.street([(-40, 100), (-84, 84), (-120, 60)], ['house', 'store', 'byre', 'house'], 2.6, lay=False, most=4, back=5, gap=9)
p.house('boathouse', -48, 150, 30)
p.house('house', 6, 132, 280, what='fisher', name='fisher')
p.field(-120, 104, 22, 15, turn=25, fence=True).field(-152, 72, 18, 13, 'hay', turn=40).field(62, 98, 24, 14, turn=-20)
p.jetty(-22, 168, 0, 18, boats=[('small', 1, 9), ('big', -1, 11)])
p.put('dryingRack', -34, 150, 20).put('netRack', -14, 150, 160).put('haystack_1', -142, 98)
i.bridge((111, -76), (121, -80))
i.put('runestone_1', 6, 108, 200).put('varde', -20, -120)
p.sound('harbour', -22, 160, 30).sound('market', -6, 8)

for q in (('Una', 'smith', True, 'smiths'), ('Bjarni', 'farmer', False, 'hall'), ('Tora', 'weaver', True, 'weaver'), ('Leif', 'merchant', False, 'merchant'), ('Ivar', 'fisher', False, 'fisher'), ('Runa', 'fisher', True, 'fisher'),
          ('Odd', 'elder', False, 'hall'), ('Disa', 'farmer', True, 'hall'), ('Skarde', 'farmer', False, 'smiths'), ('Marta', 'merchant', True, 'merchant')): p.folk(q[0], q[1], q[2], home=q[3])

# a corner of the snow town, by the lake: houses of a kit, a roof over the lane between them
i.level([(166, -108), (204, -112), (208, -62), (168, -58)], edge=8)
q = i.place('Kaldvik', 'hamlet', 186, -84, r=40)
q.hearth(174, -70)
for k, n in enumerate(('cold_lane_mouth', 'cold_lane_1', 'cold_lane_2', 'cold_lane_3')): q.house(n, 187, -72.8 - (0 if k == 0 else 3.2 + (k - 1) * 4), 0, y=i.y(187, -82), edge=2)
q.house('cold_home', 194, -78, 270, y=i.y(187, -82), name='north')
q.house('cold_weaver', 180, -80, 90, y=i.y(187, -82), name='loom')
q.house('cold_smithy', 194.5, -88, 270, y=i.y(187, -82))
i.paint('snow', (186, -84, 26), 6).road([(187, -66), (187, -92)], 4, 'planks')
q.folk('Hild', 'weaver', True, home='loom').folk('Grim', 'farmer', home='north')

# what grows
i.wood([(-215, 60), (-190, -60), (-120, -110), (-90, -40), (-120, 10), (-170, 20)], 'mixed', 1.1)
i.wood((165, 85, 42), 'leaf')
i.wild('mixed', .45)
i.clear((0, 0, 78))
w.wake(-22, 184, 180)
w.mark('trialtop', -20, -120, 20)
w.save(show=sys.argv[1] if len(sys.argv) > 1 else None)
