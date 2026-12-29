"""blender -b --factory-startup -P tools/sculpt/city_walls.py -- <work>/city_walls [names] : the city's stone walls (Angus, GD's order E2, 2026-12-29; Robin: "you need high thick stone walls for big cities").
Every length of wall is 6 m along its middle line, 3 m thick on top and wider at its foot, the walk at 7 m, merlons to 9 m, and it goes 3 m into the ground. The courses come again every
1.5 m and the ends are toothed, so that any length meets any other, also one set 1.5 m higher. x along, out of the city toward -y; the middle of the length over 0,0."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_stone import *
KINDS = [('city_wall_1', 0, 3, 'plain', ()), ('city_wall_2', 0, 22, 'moss', ()), ('city_wall_3', 0, 41, 'ivy', ()), ('city_wall_4', 0, 67, 'patch', (2,)), ('city_wall_5', 0, 85, 'slits', ())]
KINDS += [('city_wallOut15_1', 15, 103, 'plain', ()), ('city_wallOut15_2', 15, 121, 'patch', ()), ('city_wallOut30_1', 30, 142, 'plain', (0,)), ('city_wallIn15_1', -15, 163, 'plain', ()), ('city_wallIn15_2', -15, 181, 'ivy', ()), ('city_wallIn30_1', -30, 202, 'patch', ())]
for n, b, s, v, br in KINDS: both(n, lambda: length(b, s, v, br), .11, None)
# a length whose walk goes up 1.5 m, by a stair in its middle: R up toward +x, L up toward -x
both('city_wallStepR_1', lambda: stepped(222, 1), .11, None); both('city_wallStepL_1', lambda: stepped(236, -1), .11, None)
# where a wall ends: a dressed face, the breastwork carried round it
both('city_wallEnd_1', lambda: end(251), .11, None)
# the way up from the city's side: 10 m long, set against a wall's inner face, its top on the walk; it goes on 1.5 m under the ground
both('city_wallStairs_1', lambda: stairs_(262), .11, None)
both('city_gateGreat_1', lambda: gate(411), .14, None)
for i, (st, nm) in enumerate(((0, ''), (1, '_cracked'), (2, '_broken'))): both('city_gateLeafL' + nm, lambda: leaf(431, st), .06, None); both('city_gateLeafR' + nm, lambda: leaf(437, st, flip=True), .06, None)
both('city_gateGrate_1', lambda: grate(4.2, 5.5, 451), .07, None)
both('city_banner_1', lambda: banner(461), .06, None)
# smaller ways through: a postern in a common length, and one 3 m wide under a tower that rides on the wall
both('city_gateSmall_1', lambda: postern(471, 2.0, 1.9), .11, None)
both('city_gateSmall_2', lambda: postern(487, 3.0, 2.3, over=True) + rider(487), .13, None)
both('city_gateWater_1', lambda: postern(503, 5.0, 1.3, ln=12, z0=-4.0), .13, None)
both('city_gateWaterGrate_1', lambda: grate(5.0, 5.2, 517, .5), .08, None)
both('city_towerDrum_1', lambda: tower(4.3, 1.3, FL, [(180, 0, 1.3, 1.75), (90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)], 311, 'open', [(0, 1.6), (52, 4.4), (-52, 4.4), (0, 8.0), (45, 10.2), (-45, 10.2), (135, 10.2), (-135, 10.2)], ivy_=(-28, 6.5, 3.4)), .13, None)
both('city_towerDrum_2', lambda: tower(4.3, 1.3, FL, [(180, 0, 1.3, 1.75), (90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)], 337, 'cone', [(20, 1.6), (-60, 1.6), (52, 4.4), (-20, 4.4), (0, 8.0), (45, 10.2), (-45, 10.2), (135, 10.2), (-135, 10.2)]), .13, None)
both('city_towerHalf_1', lambda: tower(3.9, 1.15, [0, 7.0, 9.7, 12.0], [(78, 7, 1.15, 1.6), (-78, 7, 1.15, 1.6)], 359, 'open', [(0, 1.6), (40, 4.4), (-40, 4.4), (0, 8.0), (40, 10.2), (-40, 10.2)], back=104) + back_(3.9, 1.15, 104, [0, 7.0, 9.7, 12.0]), .13, None)
both('city_towerHalf_2', lambda: tower(3.9, 1.15, [0, 7.0, 9.7, 12.0], [(78, 7, 1.15, 1.6), (-78, 7, 1.15, 1.6)], 377, 'open', [(-22, 1.6), (22, 4.4), (0, 8.0), (30, 10.2), (-30, 10.2)], back=104, ivy_=(25, 7, 3)) + back_(3.9, 1.15, 104, [0, 7.0, 9.7, 12.0], 5) + saddle(3.9, 14.05, 377), .13, None)
# --- what the game is told of them: `walls` stop a man, on `stands` he can stand; both in the game's axes (z out of the city)
for n, b, s_, v, br in KINDS: told(n, lambda r: run(r, b), len=6.0, bend=float(b), walk=WALK)
for n, up in (('city_wallStepR_1', 1), ('city_wallStepL_1', -1)):
    told(n, lambda r: step_row(r, up), len=6.0, bend=0.0, walk=WALK, rise=PER * up)
told('city_wallEnd_1', lambda r: (run(r, 0, -3, 0), r.wall(-.2, -1.7, -.2, 1.5, .3, WALK, WALK + 1.92)), len=3.0, bend=0.0, walk=WALK)
told('city_wallStairs_1', stairs_row, len=10.8)
SIDE = [(180, 0, 1.3, 1.75), (90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)]
for n in ('city_towerDrum_1', 'city_towerDrum_2'): told(n, lambda r: turret(r, 4.3, 1.3, FL, SIDE), radius=4.3, walk=WALK, top=12.4)
for n in ('city_towerHalf_1', 'city_towerHalf_2'): told(n, lambda r: (turret(r, 3.9, 1.15, [0, 7.0, 9.7, 12.0], [(90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)], back=104), [r.wall(-2.7, .74, 2.7, .74, .06, z, z + 1.05) for z in (7.0, 9.7, 12.0)]), radius=3.9, walk=WALK, top=12.0)
told('city_gateGreat_1', gate_row, len=18.0, bend=0.0, walk=WALK, top=13.6)
told('city_gateSmall_1', small(2.0, 1.9), len=6.0, bend=0.0, walk=WALK); told('city_gateSmall_2', small(3.0, 2.3, over=True), len=6.0, bend=0.0, walk=WALK, top=14.6); told('city_gateWater_1', small(5.0, 1.3, 12.0, -4.0), len=12.0, bend=0.0, walk=WALK, grate=dict(shape='city_gateWaterGrate_1', x=0.0, z=0.0, down=-1.2, up=2.6, w=5.0))
O.save()
