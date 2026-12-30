# Waters: more than one world, and how a new one is made

The world is several **waters**: home water, the south's, the north's, and grounds to try things on. One of them stands at a time; a ship sails from one to the next. (Robin's chapter 2; how it is done here is mine.)

- `game/src/waters.gd`: which water stands, where its files lie, what it is like in plain data.
- `game/src/crossing.gd`: from one to the next, and what of the save belongs to which.
- **The first voyage to a water is the whole of it; in one he has been in he comes out of the mist 200 to 350 m off the place where he last set out from there** (`Crossing.known`, `S.here.lay`, mine), with deep water all the way in, whatever side he comes from. The south has one landfall for every ship, before the great harbour. `bot=known_way` asks it from every shore of a water.
- `game/src/starts.gd`: the start from chapter 2.
- `tools/world/water.py`: the maker. `tools/world/buildings.py`: its tables. `tools/world/trial.py`: a whole small water in some hundred lines, to copy from.
- Tests, on any water: `bot=world`, `bot=footing`, `bot=lakes`; `bot=walls` goes up every stair and round the walls' walk; `bot=waters` sails over (`to=south`), past the end card, saves, falls, wakes and sails home; `bot=charts` the map.

## Making one, step by step

1. **A file of its own**, `tools/world/south.py`: `from water import *`, `w = Water('south', seed=7, ...)`, islands, `w.save(show=...)`. `sh tools/world/water.sh south C:/folder/south` (or `python tools/world/south.py ...`; `south_lay.py` if there is one) writes `game/data/south/` and a picture of each island from above (contour lines every five metres, roads brown, houses red).
   It takes 15 to 60 seconds, and gives the same again from the same seed. Never edit what it writes.
2. **Look at it in the game**: `sh tools/run.sh water=south looks="a:x,y,z,yaw,pitch;b:..." clock=11 out=C:/folder` (yaw and pitch in radians here: 0 looks south, 1.57 east, 3.14 north).
3. **Shape the land first**, without houses, and look; then roads, then places, then what grows. All that shapes the ground is done at once in the order it is written; `i.y(x, z)` tells how high it is there now. Ground that a road or a house has taken is *kept*: nothing after changes it.
4. **Test**: `sh tools/run.sh water=south bot=world` (every door can be walked through; everybody has a bed, gets where he is going, walks through nothing, sleeps at night), `bot=footing` (what hangs in the air), `bot=lakes`.
5. **Commit** the script and `game/data/south/`.

Metres; x east, z south, y up, the sea at 0. **A turn is in degrees and says which way a thing looks: 0 south, 90 east, 180 north, 270 west**; a house's door is on the side it looks to. **Where** something is, `where`: `(x, z, r)` a circle; `[(x, z), ...]` an outline (three points or more), rounded at its corners; `Box(x, z, wide, deep, turn)`; `Line([(x, z), ...], wide)`; or a function of x and z that gives 0 to 1.

### The water

`Water(id, seed, **about)`: about is written to `water.json` in the words of `Waters.IS` (`waters.gd`); what is not said is as there.

| Word | What |
| --- | --- |
| `way`, `next` | which way it lies from home water (`[0, 1]` south); what one comes to past its edge, by the way one sails: `{'north': 'home'}` |
| `season`, `weather` | the one season it always has (`'winter'`), or none said: the year goes round; `{season: [[kind, share], ...]}` where the weather is another |
| `sun`, `blue`, `warm` | how high the sun climbs (under 1: long shadows); a blue dusk by day, the south's gold, 0 to 1 |
| `snow`, `sea_ice`, `wind`, `fells` | snow that always lies, 0 to 1; whether its sea freezes in winter; how hard it blows; so high it sounds like the fells |
| `region` | whose music it has (its id if not said) |
| `beasts`, `packs` | `{'deer': [[island, how many]]}`; the islands where wolves hunt by night |
| `haze`, `smoke` | how thick the air is far off, 0 to 1 (the south .55, so that the castle stands out from the sea); how bright the smoke is by night |
| `skerries` | low rocks at sea, as `skerry.gd` has them |
| `chart`, `seen`, `heart`, `reach`, `eye` | the map's sheet, its middle and reach, where the start screen looks from: reckoned from the islands if not said |

`w.island(name, role, outline, ...)`, `w.wake(x, z, turn)` where one stands without bed or ship, `w.cave(x, z, turn, name)` where `cave.res` opens (one to a water, laid in its folder by `cave.sh`'s way), `w.save(show=)`.

**The bed goes down to the deep from twenty metres out by itself** (`_finish`, by the table `SEA`): the coarse map of the water has the deep from forty metres on, and a flat shelf that ended there was a line drawn across the sea.

**The names of chapter 2 are in `game/text/waters.json`.** `w.island('akkerey', ...)` and `i.place('humleby', ...)` take a key of its `places`: the name comes from there, and `key` is written with it in `home.json` (`lands[]`, `v_places[]`), which `ch2.gd` reads. **Whoever stands there under `people` with that place as `at` lives in it by himself**; `p.folk('gyda', home='smiths', look={...})` with the id alone says where and how, `people=False` keeps them away. A spot that is no village (`vrakey`, `rimfonn`, `redhall`) is `w.mark('vrakey', x, z, near=14)`, with `cave=True` for one in the cave (x and z are the cave's own): `marks` in `water.json`, `{key: [x, z, how near, 1 if in the cave]}`.

### An island (`i = w.island(...)`)

`step` metres between its heights: 1, or .5 for a small island seen close; 2 for one over 900 m. `beach`, `rough`, `ragged`, `rise`: how broad its shores, how uneven its ground, how far the shore wanders off the outline, how it climbs from the shore. The outline is the shore itself.

| Call | What |
| --- | --- |
| `hill(x, z, high, r, top)` | a hill, flat for `top` metres |
| `ridge([(x, z, height)...], wide, rock, ledge)` | a back of land, a mountain; `rock` 0 to 1 how much of it is walls with ledges between |
| `swell(high, size, where)`, `bluff(where, high, back)` | rolling ground; the shore as a wall of rock |
| `level(where, y, edge)`, `terrace(where, y, edge, face='stone')` | level ground that runs out into the land; one that ends at once, its edge faced with stone |
| `slope(a, b, wide, ya, yb)` | an even ramp |
| `lake(x, z, r, y, deep)`, `river(points, wide, deep)`, `dig(where, y)` | still and running water; the bottom of a harbour. **A river as it is to look** is a course in `tools/world/rivers.py` (`SOUTH`), laid over what `river()` dug when the water is done (`water.sh` does it); `docs/state/world.md`, "Rivers" |
| `road(points, wide, kind, steep, ya, yb)`, `path(points)` | level across, never steeper than `steep` (.17 is 17 in a hundred), cut in and banked up; `earth, gravel, cobble, flags, planks`. **Roads before houses; a road ends at a river's bank and a `bridge` goes over** |
| `paint(kind, where, edge)`, `snow(over)` | the ground: `earth, gravel, ash, moss, snow, heath, cobble, flags`; snow for good above a height |
| `wood(where, mix, thick)`, `wild(mix, thick, where)`, `clear(where, all_)` | a wood of its own; all land nothing else has taken; where none grows. Mixes: `mixed, leaf, needle, birch, meadow, heath, north, bare, ground` |
| `put(shape, x, z, turn, size)` | one thing. Who works at a loom, a stall, a chopping block finds his way there by himself (`WORK`); a `campfire_base` burns, an `altar`, `butcherTable`, `well`, `workbench` is one |
| `field(x, z, wide, deep, 'plough' or 'hay', turn, fence)`, `fence(points, gaps)` | fields and rail fences |
| `wall(points, kind, closed, gates, stairs, towers)` | a wall that follows a line, with a walk on top one can go on; gates `(x, z, wide, name)`, stairs `(x, z)` on the inner side, towers `(x, z, a building)`. Its top follows the ground; lay the ground first |
| `jetty(x, z, turn, long, boats)`, `bridge(a, b, wide, up, y)` | on posts into the water, `boats=[('small' or 'big', side -1 or 1, metres out)]`; boards over a gap |

### A place (`p = i.place(key or name, role, x, z, r)`)

Where people live round a fire of their own: a village, a farm, **a quarter of a town** (a great city is several places beside each other: each wakes when he comes near, so that only those about him cost anything). Roles, whose music it has: `big, village, hamlet, farm, town, city, post, ruin`. `pic` and `rank`: how it is drawn on the map.

- `p.hearth(x, z)`: the fire they sit round of an evening. `p.put, p.road, p.field, p.fence, p.jetty` as the island's, but the place's own.
- `p.house(kind, x, z, turn, y, edge, like, what, name, open)`: its plot is levelled, trodden and kept; gives its height. `what`: whose craft (`smith, weaver, fisher, farmer, merchant`); `name`: so that somebody can have it as his `home`; `y`: to stand a row of houses on one level.
- `p.street(points, [kinds], wide, ground)`: a street with houses along both sides, their doors to it, wherever there is room; gives how many. `p.free(kind, x, z, turn)`: whether there is room for one.
- `p.folk(name, calling, woman, home, look)`: who lives there.
- In `p.folk`: `at` where he keeps by day (a seller behind his stall), `post` where he stands day and night, `beat` a round he goes, `holds` what he has on him, `torch=1` a torch he lights on his round after dark (`src/watch.gd`).
- `p.market`: the spots before the stalls; who has nothing else to do goes there by day, and a place that has them does not go home at noon.
- `p.sound('market', x, z, wide)`: a sound of its own (`Ears.SPOTS`: harbour, market, street, inn, church, castle, smithy, field, orchard, pond, skuggaby, warm, snowfield, fjord, trollcave).

### The buildings

A `kind` is looked for in three places, in this order:

1. **`BUILDINGS` in `buildings.py`**: a new house is a new row, shape and measures; the words are explained at the top of the file. `inside`, `beds`, `hearths`, `doors`, `windows` make it one people live in; its four walls stand by themselves with gaps at the doors.
2. **The kits**, `assets/models/*_buildings.json`: houses modelled whole, inside and out, that come with their own plain data (`cold_home, cold_longhouse, cold_hall, cold_smithy, cold_weaver, cold_store, cold_bath, cold_trollhome, cold_rockhouse, cold_rowhouse_1..3`, and the roofs over the lanes, `cold_lane_1..3, _bend, _corner, _tee, _cross, _round, _mouth`, `cold_market`). A new kit's file is read by itself.
3. **Home water's own houses**, piece by piece (`assets/world/houses.json.gz`, written by `bot=houses_out`): `longhouse, house, smithy, byre, store, boathouse, lean`; one after the other, those of the craft asked for first; `like=` picks one by number.

`WALLS`: `stone` (five metres, a walk on top with a breastwork outwards) and `low` (field walls); a new kind is a row: pieces, courses, height, thickness. `FACES`: what a terrace's edge is faced with. `MIX`: what grows, how many to a hectare and where it likes it. Under 6 m apart or on a slope steeper than 1 in 2.4 across its plot, `free` says no.

## How the game reads it

`game/data/<water>/`: `info.json` and `land<n>_*.bin` (`h` heights and shore, `s` the painted ground, `t` the second painted picture: snow, heath, cobble, flagstones, only where there is any; `a` shade), `far.bin`, `squares.json`, `things.bin`, `home.json` (all the plain data: `v_*`, `rooms`, `slabs`, `walls`, `solids`, `grow`, `lamps`, `panes`, `gates`, `spots`), `water.json`, and `cave.res` if there is a cave. Home water's lie where they always lay (`data/`, `data/home/`). **`Waters.path` is the one place that knows.** Shapes, items, sounds and words are shared.

- `Waters.stand(w)` is called before anything of the world is made (`Main._choose`). `Waters.now`, `Waters.it` (the plain data), `Waters.at_home()`. **Whoever has to do with one place asks: its data, or it keeps still** (Arnor, the cloud round the mountain, chapter 1's thread, home's skerries).
- A house may stand turned to any side: rooms, slabs, lots and doors carry `a`; `Houses.into` and `Houses.box` reckon with it. `Village._is_of`: what carries `p` belongs to that place.
- A slab (`slabs`) may carry `high`: only he goes there, those who live there do not; and `stone`: his feet sound on it as on stone, not boards (a wall's walk, a stair).
- **Lamps** (`lamps`): `e` how strong, `reach`, `warm`; `night` 1 for what burns from dusk to morning only (it goes before the windows when the fourteen real lights are given out, and takes none by day), `size` over .4 makes it a fire (an iron basket), `seen` from how far its flame shows.
- A bridge is ground to those who live there when it lies less than 2.6 m over the bottom **or over the water** (`Net._aloft`): over a deep river a bridge was nothing to walk on, and whole houses beyond it stood empty.
- **Whatever is asked of all doors, beds or fires each frame costs in a city** (393, 500 and 200): doors are asked eight times a second and only those that swing go on in between; who stands near a place is asked of `Folk.about()`, squares of four metres. People behind the eye have eight turns a second.
- He who finds no way to where he meant to go thinks of something else when the hero is near, and is set down there when nobody sees it.
- Loading a water takes 1.5 to 3 s on Robin's computer; the south, with its city (625 rooms, 499 beds, 87 people), about a tenth longer than home. Whatever goes through all rooms for each of many places shows there at once: `Houses.around(x, z, r)` gives those near by.

## Sailing over, and the save

- Past a water's edge (230 m from the last land), where another lies within 62 degrees of that way **or, out at the side of it all, where she is steered within 40 degrees of it** (nobody has to sail the whole length of the big island first to come north), the mist closes about the ship; 24 m further on she is across. The lettering says where he is coming to, four hours go, and he stands at the helm 200 m off the other water's shore in open water, wind in the sail (`landfall: [x, z, yaw]` in the water's data: always there, as the south's before its quay). The first time out of home water chapter 1's end card stands before it, and sails on if he says so.
- **A new thing kept in `Play.S` must stand in `Play.fresh()`**: what does not, falls away when a save is opened (`bot=saved` tells of it).
- **What is his is one** (bag, health, runes, quests, chapter 2's state `c2`, ship, hird). **What belongs to a place is laid by under its water's name** (`Crossing.OF_PLACE`: felled trees, fires, chests, bed, the small boat, the map's fog and pins, houses, painted ground, what lies about, bodies, `here` for whoever needs it) in `S.places`, and taken up again when he comes back. An old save opens as home water.
- He who falls wakes in the bed he had in that water, or on the shore by his ship.

## The map

- M shows the water he is in (`Waters.it.chart, seen, heart, reach`), its villages, its cave and the spots of `marks` that have a name in `game/text/waters.json`. The island it names is the one whose shore is nearest (`UiChart.isle_at`), and the lettering names the one whose ground he stands on.
- **Drawn out once more than it goes, it shows all the waters he knows of** (`src/ui/realm.gd`, `ui/shader/realm.gdshader`): those he has been in as far as he has seen them, from their `far.bin` and the fog laid by in the save;
  those he has only heard of as a name where folk point. `Waters.known()`: heard of are south and north once the ship is built, or by `Waters.hear("south")`. Drawn in again, or a press, and it is his own water. `bot=charts out=C:/folder [all=1]` takes its pictures.

## The start from chapter 2

`Starts.chapter_two` and, when the world stands, `Starts.home` (`src/starts.gd`): the spring after, day 26. His home stands on the big island's south bay (bed, fire, chest with goods, bench, loom, claim stone, his altar with two runes woken, a fence), Arnor by the bench, his faering in the bay; flint arms, the elm bow, wolf clothes.
What chapters 0 and 1 asked of him is done and the way south is followed. The numbers are mine.

## Not done

- `settle.gd` still sets only home water's things; the maker sets its own as it lays them, and `bot=footing` says what hangs.
- Nobody walks on the walls; the walk is his alone.
