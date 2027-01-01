# Waters: more than one world, and how a new one is made

The world is several **waters**: home water, the south's, the north's, and grounds to try things on. One of them stands at a time; a ship sails from one to the next. (Robin's chapter 2; how it is done here is mine.)

- `game/src/waters.gd`: which water stands, where its files lie, what it is like in plain data.
- `game/src/crossing.gd`: from one to the next, and what of the save belongs to which.
- **The first voyage to a water is the whole of it; in one he has been in he comes out of the mist 200 to 350 m off the place where he last set out from there** (`Crossing.known`, `S.here.lay`, mine), with deep water all the way in, whatever side he comes from. The south has one landfall for every ship, before the great harbour. `bot=known_way` asks it from every shore of a water.
- `game/src/starts.gd`: the start from chapter 2.
- `tools/world/water.py`: the maker. `tools/world/buildings.py`: its tables. `tools/world/trial.py`: a whole small water in some hundred lines, to copy from.
- Tests, on any water: `bot=world`, `bot=footing`, `bot=lakes`; `bot=walls` goes up every stair and round the walls' walk; `bot=doorways` walks at every doorway up there, and with `houses=1` at the houses' (`south.md`); `bot=waters` sails over (`to=south`), past the end card, saves, falls, wakes and sails home; `bot=charts` the map.

## Making one, step by step

1. **A file of its own**, `tools/world/south.py`: `from water import *`, `w = Water('south', seed=7, ...)`, islands, `w.save(show=...)`. `sh tools/world/water.sh south C:/folder/south` (`south_lay.py` if there is one; the script by itself leaves the brooks dry and gives what can be gathered new numbers) writes `game/data/south/` and a picture of each island from above (contour lines every five metres, roads brown, houses red).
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

The small farm houses (henhouse, privy, sheds, sty) have their roof as a shape of its own; `south_kit.roofs_on` lays it on every one that stands without, whoever set it down (they stood open to the sky in the farmyards until 2026-12-31), last of all, so that nothing's number changes.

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

## Which home water a game has

(Since 2027-01-01; Robin: "the idea of the 3d survival game is also for the world to be generated, so it feels fresh every playthrough". How is mine; what every world has, number by number, is `docs/generated-home.md`.)

- **`Waters.world`** says which home water stands: "" the one that has always stood (`data/`, `data/home/`), "7" the one made out of that number (`data/home7/`, the same files and `spots.json`). `Waters.path` leads every file of home water's there; the cave within (`cave.res`) is the same in all. The south and the north are one each so far. A save keeps its world (`world`; a save without it has ""), over the sea and back as well.
- **No script knows a point of home water's map or the name of a place in it.** It asks `Spots` (`src/spots.gd`, out of `data/spots.json` or the world's own): `at("jetty")`, `"yard"`, `"reeds"`, `"reeds_from"`, `"guest"`, `"second"`; `name_("saltvik")`; `beasts()`, `skerries()`; `key(p)` which of the villages that is. What a script may know is the **part**: village 0 is the first village, land 3 the burnt one, in every world. The steading and its shore lie at the same coordinates everywhere, since chapter 0 is laid out on them.
  Gamli's jetty and Old Aslak's yard are laid out from one point each (`Gamli.PIER`, `AslaksYard.WEST` and `NORTH`) and never turned.
- **The texts are written for the world that has always stood** (Saltvik, Brynjasmark, Furuholm) and are read with this world's names in their places (`Spots.told`, out of `Text.file`). A way is a slot: `{way:saltvik}` is "north-west" here, reckoned from the first village's green when the world is made. **A new line that says a way must have the slot**, never the word; "east" from the starter island to the big one always holds.
- **A new game begins in the world of the game he had last** (Robin, 2027-01-01: "i think we should keep this world im playing at (even when i restart) ... New worlds should be a choice"). With "A new world" on the page where a game is begun (shown once the stock holds one) it draws (`src/worlds.gd`, mine): out of `data/stock.json`, the numbers of the worlds that have been made and played through, and the one that has always stood; never one that another of the three games has, first those never had, then the one longest ago (`[worlds] had` in the settings). A game whose world is no longer there is not opened ("Its world is not here"), so a world never leaves the stock. **Or he takes one by its seed** (Robin, the same day: "Arent worlds usually created with seeds?"): with "A new world" pressed a row stands under the board, "Any", "The first" and the seeds of the stock, so that one can be gone back to or shared; on the card of a game stands "Day 3, seed 10". `bot=begin_look` looks at it, `bot=worlds_save` keeps two games in two worlds and goes between them.
- **A new world in the stock:** `python tools/world/home.py 13 C:/folder/13` makes it (two to three minutes); `python tools/world/stock.py small 13` packs it a quarter smaller (heights in steps of 4 mm) and lets spruces that stand too thick change places with birches nearby (never more than 38 within 22 m of one: where there were 52 to 69 the picture fell to 64 a second); `sh tools/world/try.sh 13 C:/folder` plays it, and somebody looks at it from above and on the ground, by day, in winter and at night; `sh tools/ui/places.sh world=13`; then `python tools/world/stock.py list` with all the numbers, old and new, and the folder into git (`.gitignore` leaves out every `home<n>` but those of the stock; 13 MB each). **One that is in the stock is never made again.**
- **Copies of the saved games** (Robin, the same day: "do some safe backup of the game so no choices ruin the world"; how is mine): `user://saves_kept/`, 60 for each of the three places, one whenever a game is opened and one before it is thrown away or makes room for another (`Play.keep_copy`). No button brings one back yet: it is copied over `user://saves/<n>.save` by hand, with the game closed. The first world itself: git's tag `first-world`, and `C:\dev\Skargard backups\2027-01-01`.
- **Trying one:** `sh tools/run.sh world=7 go=1`; `sh tools/world/try.sh 7 C:/folder` plays chapters 0 and 1 through in it with the checks of its land, doors, beds and ways (0: the one that has always stood); `bot=worlds_test` the draw, the names and the words. The book's pictures of its places: `sh tools/ui/places.sh world=7`.

## Home water out of a number: the starter island

(`tools/world/home_start.py`, since 2027-01-01; how is mine.) Land 0. What chapter 0's scripts are laid out on is kept to the inch and at its coordinates, taken out of the world that has always stood (`Old`): the farm, the knoll, the houses, the forge, the graves, the shore where the boat is mended. All round it is the number's.

- **`python tools/world/home.py 7 --only=start`** makes it alone (30 to 60 s), with a picture from above if a path is given. It writes a line of what it measured; what is lacking goes into `s.lacks`, and the dice are thrown again.
- **How they come to differ:** the outline (one to three bays besides the one before the farm, up to two spits; 57,000 to 70,000 m2), five to ten islets, which tree has the upper hand (`KIN`: mixed, spruce, birch, oak), a bog with two to five pools in most, a pond in about half, one or two crags of bare rock with ledges, three to five low hills, lanes through the woods. **It is flat:** nothing outside the kept ground is higher than about 9.5 m, the knoll (13 m) is the one hill to look out from.
- **The wreck** lies on a shore that looks west, 168 to 232 m from the farm, and she, what lies round her and where the start screen looks on from are turned together as the shore runs there (`here`, `there`). `eye` in the water's data is `[x, z, turn]`; `ui/title.gd` adds the turn. The land round her is raised or lowered to meet the heights of her old shore.
- **The way to the farm** goes in bends through a wood, 183 to 249 m; at least five trees stand in the straight line between, so that the farm is not seen from her.
- **What must be there** (`lack`): the farm and the beasts' homes, and all the land but for 60 m2 at most, are reached on foot from where he wakes; the boat's place by the game's own rule with open water before it; near the way 20 branches, 24 loose stones and 14 berry bushes; 620 trees and 55 berry bushes in all; homes for 8 boar and 8 deer. No flint, no elm and no mushrooms.
- **Nothing of it is drawn from the same dice as another island** (`Water.apart`), so that a change here leaves the others as they are.

## Home water out of a number: the islands round

(`tools/world/home_rest.py`, since 2027-01-01; how is mine.) Lands 2 to 10 and the nameless ones from 11 on, villages 3, 4 and 5, and the skerries. The plan of the water says where each lies and how large (`home.py`, `s.where`); here each gets a shore, hills, woods and what its part asks for (`docs/generated-home.md`).

- **`python tools/world/home.py 7 --only=rest`** makes these alone, with bare ground for the two first (a minute). `told()` counts at the end what each must have and whether one gets to it on foot from a beach a boat lands on, and says what is lacking: then the whole is drawn again with other dice. Eighteen numbers made so far (1 to 5, 7, 11, 12, 20, 33, 50 to 57) were whole at the first go; nine of them have been looked at on the ground.
- **How they come to differ:** the outline (round, a tongue, a waist, a crescent, with bays), one or two of the three large ones with a back of rock 15 to 34 m high (`crag`; the others stay low), the kind of country, one pond or two, and for the small ones seven kinds dealt so that no two in a water are alike as long as they last (bare rock, birches, a beach with what the sea has left, a pond, a spit, two hills with low ground between, spruce; `KINDS`), by the island's name where it says something (Lomholm has its pond).
- **The hamlet** is a village of `grow.py` (`SIZES['salt']`) with its jetty in a bay, its houses filled for Jorunn, Asa, Hakon, Eadric and the households; the two salt pans with tub, baskets, woodshed and the hut behind stand on the beach 15 to 85 m from the jetty (marks `saltPan_crust`, `saltPan_boil`).
- **The ruin**: four or five houses burnt down board by board from one side (`burnt`; walls and boxes as the map and the game read them), the well, a runestone, the landing's black posts, old strips within what is left of their fences with 192 flax. **The elms**: 226 and a lake. **The pines**: 63, and the charcoal burner's clamp (`at.clamp`); the fishing camp lies on island 6 (`at.camp`).
- **The fisherman's set** is laid from the jetty's end by `HIS`, in the measures of the contract, never turned; the island is shaped to it (sloped from the house to the boards, dug out before them).
- **Skerries:** five, 64 to 100 m beside a way a man rows and 47 m or more from the middle of every straight way there is (`tests/sealife.gd only=ways`).
- **By exact number** instead of by the country's mix: `Isle.sow(names, many, where)`; what the whole water leaves to that stands in `Water.spare` (flint, elms, old pines). An island's `r` is how far it reaches, as the game goes by it (over 110 m it has deer and boar).
- **High places, sights, people in the wild:** `heights.py home7` and `wayside.py home7` take them from the made world (`of_number`): the same marks by the same parts, the two fishing boats where several islands see them.

## Home water out of a number: the whole and the big island

(`tools/world/home.py`, `home_big.py`, `home_peak.py`, `home_names.py`, `home_judge.py`, since 2027-01-01; how is mine, Ross.)

- **`python tools/world/home.py 7 [C:/folder/seen from above]`** makes the whole in 130 to 180 s: `plan()` (where each island lies and how large it is), the three parts (`home_start`, `home_big`, `home_rest`), the names, `game/data/home7/`, `spots.json`, the river, the high places, who is met in the wild, and then the judge. `--only=big` makes one part alone, with bare ground for the others.
- **The judge** (`python tools/world/home_judge.py 7`, 0 for the world that has always stood) walks over the heights from the first village's green to everything that has to be reached, and asks for the names, spots, altar, tables, jetties and beds, the numbers of what can be gathered (and no flint, elm or old pine on the big island), 90 m of water between islands, landable shores, doorways with nothing before them, the second home's ground, beach and deep water, and **level ground in twelve places** sixty metres apart (the standing world has 28). What is lacking is said, and the whole is thrown again, four times at the most.
- **The plan:** the starter island where it has always been, the big one 150 m east of it, the hamlet the nearest of the others, then the ruin, the elms, the pines and the fisherman's; up to three small ones more. No two closer than 105 m, none on another's square of ground.
- **The big island** is planned on its outline alone before there is any land (`plan`, 400 tries at the most, the best kept): long or broad, three to six bays, some of them narrow and deep, and points; Aslak's yard on a shore in the west that looks north, the first village behind it, the mountain at the far side, the cave's mouth on its south with the second village below, the river from its foot to a shore nobody else has, the third village on its bank, and the second home with the sea to the south of it. Then `land`: a rise inward, four to six hills, one or two walls of rock over the sea, the valley, **fourteen to eighteen meadows that are level for certain** (`_leas`), holms off the shore (`_holms`).
- **The mountain** (`home_peak.py`): 120 to 135 m, bald and rocky at the top, with a winding path of gravel nowhere steeper than he can run, small cairns at its bends; the wall over the cave leans back. The cave inside is the one that has always been there: its mouth looks south in every world.
- **The villages** are `grow.py`'s with what each must have (`VILLAGES`: 8, 7 and 4 farms, their crafts, a smithy, looms, a stall), the altar and the butcher's table by the first green, a workbench at the second. **Old Aslak's yard** is `aslak.py` moved (`aslak.moved`); not moved, it gives the standing world to the byte.
- **The river** is drawn before the villages, so that nobody builds in it, with a pond by the third village, a footbridge where the way crosses, and a hollow among reeds where the old pike stands (`at.reeds`). `rivers.there` lays it on the saved water; `then` in a course is called when its bed is dug.
- **The names come last** (`home_names.christen`), when all the land is laid (Robin: "by combining words, also with the help of whats around or how the place looks"): `lies` measures what is about a place (bay, headland, a jetty in shelter, the river, a hill, a wood of which kind, another shore near), `LAST` says which endings belong to that, and the first part is whose it was, the beasts, the trees, the ground or how it lies. About a hundred names of people, none of whom lives in the game. Islands by size and by what the small ones are like. While it is made a place goes by its key in brackets.
- **Nothing here is drawn from the same dice as another part** (`s.dice('big')`, `s.dicer('land')`): a change in one leaves the others as they are, a new version of `plan` moves everything. **A world made with an older version is another world under the same number:** the stock a game draws from has to be kept as made, not made again.
- **The ways up to the high places** know the cliffs' faces and the steps between the metres in a made world (`heights.py`, `made`, `SHEER`); the waters that stand keep the ways they have. No beast has its bed within 45 m of a made mountain's varde (`Ch1._let_live`): a boar hunted him there and the view was never found.
- **Tried on the numbers 1 to 12 (2027-01-01):** all whole, eleven at the first throw and 5 at the second; 11 to 13 islands, 6 villages, 13 to 28 level places on the big island (the standing world has 28). Played by script: 4, 7 and 10 from the first shore to the ship (`sh tools/world/try.sh 7 C:/folder`), the land, the lakes, the mountain and the walk to every high place in all twelve. `footing` tells of 2 to 5 things in each: what stands in Arnor's room before he has mended it, and a rope 7 cm over a barrel.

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

## A new world

`python tools/world/new.py <number> [its folder: new] [C:/folder/seen from above]` (Angus, GD, then Floyd, 2026-12-31; all numbers mine) makes a whole water out of one number, always the same one, in two to four minutes, and says at its end `WORLD 21: whole` or what it lacks. Then `sh tools/run.sh water=new go=1`. `--land`: the land alone, half a minute, to look at from above. `game/data/new*/` is not in git.
- **What it has** (`plan`): five to seven islands. On the large one **a town**, a village and a farm; on the second a large village and a farm; on the third a village, and **a castle of its own if the town has none** (about half the worlds have a great town with its castle over it, the others a town within a palisade); on the fourth a hamlet; one to three small ones are wild. Between them on every island woods, lakes, hills, a back of rock, a wall of rock over the sea.
- **Each has its ground first, and the land is shaped round it** (`seats`, `isle`): on the outline of an island, before it has any heights, each place gets its circle (`ABOUT`), so far from the sea as it asks (`SHORE`), away from the others. If there is no room for them all, the island is grown by 3.5 % at a time until there is. So no number is without a town or a castle, as two of twelve were while the ground was only searched for.
- **Then the relief** (`relief`): the high back of rock lies where nobody lives, everything else runs out gently before the houses; behind a great town the land rises 7 to 12 m for its castle, a castle of its own stands two times of three on a low hill. Last the ground of each is eased (`ease`): the slope it has, no steeper than 10 or 12 in 100, half of its humps gone, the shore as it was.
- **Islands lie at least 105 m apart** (`GAP`), and none on another's square of ground (`bot=world` finds an island's top on that square, and the game must not ask which of two it is on).
- **If something does not come out whole** (the town's own check, `grow_town.whole`; a castle without a keep; a village with a farm too few or a door nobody comes to, `grow.reached`), it begins anew with other dice from the same number, at most four times, and tells so. If all four fail it ends with an error.
- **Tried 2026-12-31 on the numbers 21 to 30, and again that day (with 3) on the joined scripts, with the villages' new houses and the footings:** all eleven whole at the first throw (seven with a great town and its castle, four with a town and a castle of its own). `bot=village_ways` without a fault in ten; in 22 (Hestnes) one way of theirs cuts the corner of a heap of crates. `bot=footing n=400` names 2 to 10 things a world: in ten of them a comber's ivory and antlers lie 6 cm over their shelf and floor (`city_trades.py`), in eight a coil of rope 7 cm over its barrel (the porch of `homes_veranda3`); in 21 and 23 one thing by the shore hangs by 36 to 45 cm. **Nothing hangs out over a steep edge any more** (`Water.firm`, `Isle._sheer`, new worlds only, so that the waters that stand keep their numbers: a tree whose root, or a felled tree or anything else that lies, would stand out over falling ground is left out; `south_kit.on_wheels`: a wagon stands along the slope on its four wheels). 24, 25 and 27 to 30 grown anew with it: all whole, no pine, tree or wagon named; what `footing` had called a pine 2.7 m in the air was a bough beside its root, and it looks at the root alone now. `bot=world`: the smithy in the castle of 22 opened on the wall between the yards, 1.1 m off: a house in a castle now asks for a metre and a half free before each door (`grow_castle.set_`); in 27 and 30 the house nearest the first village's middle seemed as light within its door as out of doors: the house was right and the test wrong, it asked a metre within, which in a longhouse with a porch is the wall between porch and hall (`tests/world.gd` asks at three depths now); `bot=world` without a fault in 24, 25 and 27 to 30.
- **What it was not tried for:** how it plays (nobody has walked through one but the scripts) or how fast; no other numbers than these eleven since it was written anew.
- What a new world does not have yet: names of its own for all its places and people (the lore's lists are used over again, `LORE?`), shops, quests, a watch by night, a way to sail there from home water (`next` says only the way back), ruins and the places one raids.

## A castle by rule

`grow_castle.castle(isle, x, z, seed, size, place)` (Lloyd, 2026-12-31; all numbers his): **small** (three or four towers, a keep, stable, barracks), **middle** (five or six, a hall and a smithy too, sometimes two yards) or **great** (six to eight, two yards, chapel), from the same pieces and rules as Steinborg's.
- **Every middle and great one has its hall** (32 seeds of 32, and those over the great towns of `new.py` 1 and 5): it is placed right after the keep; a great one takes the jarl's hall (`city_hall_1`) where that finds room and else the lesser (`city_hall_2`), a middle one the lesser. The log says `no room for its hall` if it ever fails. Houses stand by what they really cover (`foot`), not by twice their longer end.
- **The ground it needs** (`NEEDS`): 68, 78 or 104 m across, dry some 40 m further out, and 50 m on one side for the way up. **Flat ground is enough**: where the land falls less than 4.5 m round it, it raises a bank of earth under itself, with a dry ditch; where it falls more it stands on a rock with cliffs (`crag.py`). A low hill or the end of a back of land, 8 to 20 m over what is round it, looks best.
- Its gate and its yard are lit by night: "A town by rule".
- Its gate looks to where the land falls least, rather toward `place` (its town) or the south; the road goes out of it with a bend and ends where the ground is again as it was: the answer's `road` is that point, for whoever makes roads.
- The ring is laid over and over with other measures until it closes (no tower turned more than some 3 degrees); no two towers alike side by side, at most two of them under pointed roofs (the smaller keep has the third), one saddle roof, the rest open. The keep stands farthest from the gate; every house has its door to the open middle; sheds, stores and a stair to the walk come by rule along the walls (none before a stair's foot), a rail on the walk's inner edge, and along the higher yard's wall what a yard is used for. The ramp is entered half way between the wall's end and a tower that stands near it (`mouth`).
- The guard's names come from the lore's for the south (`south_town.POOL`) as long as there are any; the place has no name of its own yet (`LORE?`).
- To look: `python tools/world/castles.py [seed] [C:/folder/picture]`, then `water=castles`; `sh tools/play.sh qa_south all C:/folder water=castles` walks from each road's end to every door.

## A town by rule

`grow_town.town(isle, x, z, seed, size, place)` (Floyd, 2026-12-31; all numbers mine): **middle**, some 45 houses within a palisade, or **great**, some 60 to 80 within a stone wall with towers and a middle castle over it (`grow_castle.py`). `new.py` calls it; the same number gives the same town.
- **The ground it needs:** a circle of 82 m (middle) or 112 m (great), dry; the castle goes uphill of it, on the driest and gentlest of 24 headings. Within the ring the ground becomes the slope it was, no steeper than 15 in 100, a third of its humps left.
- **What it is like:** the great gate looks down the slope, toward the water if that is near; the great street bends up to the market and on to the upper gate (the castle's road begins there); a side gate; lanes across the slope; one along the wall for whoever defends it. Two houses of three on the market and the great street have an upper floor, the lanes are low. Inn and church on the market, a well, a cross, five or eight stalls. Before the gate low houses along the road, a jetty with boathouses if the shore is near; under a stone wall a dry ditch.
- **The land round it is its own** (`country`, `gardens`): two to four gardens side by side in several places, each within hurdles with its beds and a way in; four to six groups of fields with a hedge or a rail along them; single trees and bushes out over the pasture, and the wood comes toward it in bays and thins out (`isle.sparse`). Only what the town uses is cleared, no longer the whole circle, which lay bare to a straight edge of wood.
- **A house that hangs over lower ground stands on stone** as in Steinborg (`footings.py`; `south.md`): on gentle ground as a town by rule has it, few or none need it. A castle's rock goes a metre into the ground (`crag.rooted`).
- **A yard fenced all round, with somebody's only door in it, gets an opening** in its hurdle, 1.6 m wide (`south_town.let_out`, after `shut`, for Steinborg and every town by rule): a workshop with its door at the back was a house nobody could come to. The laying says how many it opened, and names any door that no opening helps.
- **Light by night, and only with a cause:** two fires in iron before the great gate of a stone wall, beyond the ditch, one before a palisade's; a castle's gate has two lanterns without and one within, its yard a fire in iron (not the small ones), the doors of hall and keep a lamp (`grow_castle.py`, `south_wall.py`). Both the castle's gate and its yard were quite dark.
- Houses by `suburb.houses`, small ones where the rows left room (`between`), yards by `yards.dress` (`off=`: nothing on the market or by the wall), signs, washing, flowers and dusk by `dressing.py`, the wall by `south_wall.py` laid over and over until it closes.
- **It looks itself over** (`whole`): the ring closes, houses enough, and on a grid half a metre fine one comes from the market to every door and out of every gate. A house nobody comes to is taken away before anybody lives there. What is wrong stands in `place.told` and is printed ("whole" or "NOT WHOLE").
- **Few of its houses smoke at once, and thinly** (`dressing.smokes`): one of nine, none within 16 m of another; `much` in a smoke's row says how thick it is. Of an evening its folk stand under the lanterns as in Steinborg.
- To look: "A new world" above.
- Names of its people come from the lore's list for the region; a large world uses them more than once (`LORE?`). Nobody has shops, quests or a watch by night there.

## Not done

- `settle.gd` still sets only home water's things; the maker sets its own as it lays them, and `bot=footing` says what hangs.
- Nobody walks on the walls; the walk is his alone.
