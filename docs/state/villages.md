# What lies round the houses of a village

**Robin, 2026-12-31:** "Go update all the villages/cities/castles to have much nicer houses and places. So that they can be generated well with new worlds also." The rules to build by: `docs/nicer-places.md`; what real yards teach: `docs/reference-builds.md`, part (b).
The houses are a kit of their own (`tools/world/homes*.py`). This is everything between and round them. **Everything below is mine** (Howard, for Angus, GD): the numbers, and what stands where.

## How it stands

| What | State |
| --- | --- |
| The yards: `tools/world/yards.py` | Built 2026-12-31; laid out in all five villages of home water and in Humleby, Epleton, Sildevik and Tarwick in the south |
| The middle, the ways in, paths that fade, fences in straight runs: the same file | Built 2026-12-31, in the same nine villages. The south's data is laid by Floyd for everybody (Angus, GD, the same day): there it stands in the scripts and was tried whole, and is in the game once he has laid it |
| The guarded places of the south but Vesterborg (Skarvey, Skarvik, Alderholt, Kirkholm, Havrestad, Torgnes): `south_raids.yards` | Built 2026-12-31 in the scripts; in the game once Floyd has laid the south |
| A village out of a number for new worlds: `tools/world/grow.py`, `grow.village` | Built 2026-12-31: farm, hamlet, village and large, ten seeds each (`tools/world/grow_try.py`) |

## The yards, `tools/world/yards.py`

- **By rule and seed, whatever house it is.** The rules know a house's box, its doors, its craft and how well off its people are (`Lot`), nothing more. A house of the villages' kit (`homes_*`) tells beside that which lengths of its walls something may stand against and how high (`free`), so nothing stands before a window or under a low roof, and the crook of a house that goes round a corner is ground like any other (`Lot.sides`, `Lot.off`). The same class (`Yards`) lays out home water (`yards.home`, called by `make.py`) and any made water (`yards.dress(place)`, called when its houses, roads, wells and fields are laid; the south's countryside: at the end of the land in `south.py`).
- **A farm** is a home with the store, byre or smithy nearest it (within 17 m), and all of it has one yard.
- **In this order**, each thing where it is liked best among the places with room for it:
  1. **How people walk** (`ways`): from every door to the middle or the nearest road, and from the home's door to its outhouses, round what stands there and by the ways already trodden. Kept clear for good, so a door can never be shut in by what comes after.
  2. **The middle** (`middle`), about the fire: trodden earth 8 to 12 m across, from it to each thing that is shared. A well if none is within 26 m, one old tree with a bench round it, a carved stone or post if none is near, a bench, a trough and a bucket by the well; a stall if asked for (`stall`). What the place has already counts, so nothing comes twice and it stays open.
  3. **The ways in** (`entries`, `lanes`): where a trodden way or a road comes in from outside, up to three have a short fence on both sides or none at all, 4 to 5 m apart and 6 to 10 m long, a carved post at one, the earth worn between them. A pair has at least two lengths on each side and four in all, six where only one home stands (so Torstensdal has none), and keeps 2 m from what the middle has. The village stays open round them.
  4. **The yard as a room** (`rooms`): before the door, 7 m deep or so, or behind the house where the street runs by the door. Four or five straight sides in the house's own directions, a side drawn in until it lies on the village's own ground.
  5. **Its fence** (`rails`, `fence`) in straight runs with the corners cut a little (`bent`), on the sides one does not come from: the side to the lane is open, with a short return where it is wide. None a step behind a wall, none across a door's sight, no single length left standing; what fences and walls a place has already count as its own, so nothing crosses them or runs along beside them, and none goes over steep or bare rock. Rail or wattle; in the south also dry stone and stakes, for those who are well off.
  6. **Flat stones before the door, a bench beside it; the kitchen garden** (`garden`) where the sun is, best against the house, beds of leeks, cabbage and beans within wattle, its gate where one comes from the door; the poor have a bed at the gable. Beds lie as the ground slopes. **Wood** under the eaves with the chopping block by it. A lean-to for those with fewer than two outhouses.
  7. **What the craft leaves** (`CRAFT`): the smith's grindstone, coal and iron by the smithy; the weaver's cloths, vats and skeins; the fisher's racks, nets and tubs, a boat if the sea is within 60 m; the farmer's hay, sty, cart, tools and trough; the merchant's crates, casks and bales.
  8. **One old tree a farm** (`tree`), if none stands there: birch, elm or oak, now and then with a bench round it; a narrow bed at the wall, bee skeps, washing, tools, a rain barrel.
  9. **Stepping stones or a log way** (`steps`) on some of the ways, two to five and never two runs on the same; **what grows** at the foot of walls and fences, and **the ground** (below).
- **Things stand against the wall or the fence they belong to** (`by_wall`, `by_fence`, `edge`). In the open only racks, lines and the chopping block.
- **The ground is of three kinds, the fence the line between them:** trodden earth at the doors, on the ways, along the wall the door is in and where one works (`tread`: a bare middle within a wide thin skirt, so that it goes over into worn grass; home water's old ways are softened the same, `fade`); grass cropped short in the yard and 17 m about the middle; tall grass outside, along the foot of walls and along both sides of a fence, with flowers in it (`grass`; it goes into the land's picture for shade and bareness, which the grass shader reads: `Isle.mow`, `mown`).
- **Never** in a doorway, on a way, on a slope over 0.42, in a field or the hops, by an altar, a fire, a well, a bed already dug, or where somebody sits or works already.

**The village's ground does not grow** (Angus, GD, 2026-12-31: not one square metre is taken where Robin builds). It was written down once, as the game counted it before there were yards: `assets/world/their_ground.json.gz` (home) and `their_ground_south.json.gz`, made by `game/tests/ground_kept.gd`; they must not be taken again of a world with yards. Two things hold it:
- The rules set nothing down outside it, nor within a foot of its edge (`kept`, `only_there`).
- What was free then stays free, whatever stands by it now: `yards.py` writes those squares to `ground.json` beside the water's data, and `their_ground.gd` (`_keep`) reads them (`game/data/ground.json`, `game/data/south/ground.json`: they go into git with the rest of the data). A place without such a file, a new world's, is counted from what stands there, as before.
Checked square by square with `bot=ground_kept` (2026-12-31): nought square metres more in all of home water. **In the south the back yards are taken once** (Angus, GD, the same day: nothing is built there and no save has been there): Humleby, Epleton, Sildevik and Tarwick have 3,248 m2 more than the game counted before, and `their_ground_south.json.gz` holds the wider ground, which is fixed from now on. **The guarded places keep to the square metre what they had** (`south_raids.yards` is given the same file): with yards as wide as their houses would like they would take 1,988 m2 more (Skarvey 240, Skarvik 479, Alderholt 407, Kirkholm 88, Havrestad 774), and Skarvik would have its lanes between stone walls again. Angus, GD's to say.
- **Brynjasmark's lawn** between the houses and the field is the player's ground, so nothing is set down on it: three worn tracks (paint only) and grazing beasts (`OPEN` in `yards.py`: cows, sheep, goats, hens).

**Home water** keeps all that stood there. From which number on a thing is one of the yards' stands in `home.json` under `yards` (in the made waters too): the made waters, which learn from home how things stand (`water.py`, `Stock`), skip them, `rivers.py` picks no reeds by them, and `settle.gd` leaves the plants at the walls.

**In a made water the yards stand last and move nothing else** (`Isle.by_rule`, `Isle._late` in `water.py`). All islands of a water draw from one stream of numbers, so a bench more in Humleby strewed every bush, rock and fence of the south anew, the raided places' cover too.
Now what is laid by rule is set down when all islands have their wild, with numbers of its own; the wild draws as it always did, and only what would stand in a yard is left out. What the old farmyards set out there still draws its numbers and sets nothing (`Isle.ghosts`). `rivers.py` copies the pond's flowers from what the wild set, no longer from the yards: about 190 reeds and flowers along the southern ponds came out otherwise by it, once.
Anything else set out by rule in a made water (a town, a castle's yard) should go the same way: `isle.by_rule(lay, clear)`. What was set down by hand and has to move (Humleby's stall, Epleton's fire, well and stall) goes through `moved` in `south_country.py`: the wild grows as if it stood where it did.

**What can be gathered keeps its number** when a water is laid anew (`tools/world/keep.py`, the last step of `water.sh`): a save knows a felled tree by its number alone. What stands where one of its kind stood has that one's number, what is new gets one nothing had.

**The small things modelled for it** (`tools/sculpt/yard_small.py`, brought in by `sh tools/sculpt/one.sh yard_small <folder>`): `doorStones_1`, `_2`, `stepStones_1`, `_2`, `logWay_1`, `_2` (a way over wet ground), `wallBed_1` to `_4`, `toolsWall_1`, `_2`, `washLine_1`, `_2`, `treeBench_1`, `wayPost_1`, `_2`.

## The guarded places

`south_raids.between` lays the same yards at the places one raids, after all else of the place is said: hay, wood, casks, gardens and racks are cover to go from to. **Nothing stands** where one of its men or people stands, sleeps or goes his round, where one lands, where they gather and hold their line, where they run to, before a barred door or a chest, or within 2.3 m of a palisade; the middle stays open for a fight between two.
Within Torgnes' palisade there are no fences at all (`Within`). Vesterborg is a town and not laid by this. Tried 2026-12-31 on the whole south laid anew: `raid_ways` (twelve men, ten ways each) and `raid_reach` at each of the six, nobody sticks and nothing is out of reach. What the old farmyards there drew from the water's numbers is drawn still (`gone`), so the wild stands as it stood.

## A village out of a number, `tools/world/grow.py`

`grow.village(isle, x, z, seed, size, place)` sets a whole place on any even ground of a made water: `farm` (one farm), `hamlet` (3), `village` (5 or 6), `large` (8 or 9). `tools/world/new.py` calls it for new worlds. One number gives one village, always the same.
- **Farms, not scattered houses.** Two to five houses 1 to 3 m apart round a yard (`farm`): wings before the dwelling's corners, a row, or the byre across from it; a great farm has the old folk's house beside, set back where a wing stands before it. No house stands within 3 m before another's door (`before`). From one farm's walls to the next's 22 to 30 m, less where the island is small.
- **The middle and the lane** come first: the lane from the shore or the land's edge to the fire (`lane`), the first three farms about the middle with their fronts to it, the richest highest; the rest along the lane (`farms`). A dwelling looks south, or towards the middle or the lane, but never further round than 78 degrees from the south (`looks`). A jetty and boathouses in a row where the sea is near (`shore_front`).
- **Fields near the farm they belong to** (`land`): ploughed 13 to 18 by 9 to 13 m with a scarecrow, hay 17 to 23 by 11 to 15 m with racks and stacks. The fence of a field runs straight with its corners cut, never an oval, and has a gate towards its farm with a way to it.
- **Everything between the houses** is `yards.py`'s, with a little more (`Grown`): a pen for the beasts against the byre with rails on three sides, trough and hay; the yard's fence tied to the wings; short grass in the yards.
- **The houses** are whatever kinds there are of a role: the villages' kit (`homes_*`) comes in by itself as it grows, by rank (`kinds`, `pick`).
- **Who lives there and what grazes there** is said to the game as in the south: names, crafts, beasts in the pens.
- **The check** (`reached`): a man of 0.36 m to each side walks from the middle to every door, every fence counted as shut. `python tools/world/grow_try.py <first seed> <how many> [C:/folder] [farm,hamlet,village,large]` makes one water a seed with every size in it and prints one line each; it fails if a door is shut in.

## Looking and testing

- `sh tools/looks.sh home|country C:/folder` the same views each time; `make.py` and `south.py` print for each village how many yards it has and what is in them, and what they could not do.
- `W=2400 H=1350 sh tools/run.sh bot=thing_look out=C:/folder name=sheet of=well,cart` shapes side by side.
- After a change: `sh tools/world/world.sh`, `sh tools/world/water.sh south`, then `bot=footing n=25` in both waters, `bot=their_ground`, and `bot=world` in both. **The south's `bot=world` needs time:** `LIGHT=1 T=900 sh tools/run.sh water=south bot=world most=880`; with the usual minute it is ended in the city, before the villages' turn, without a word of it (no line `BOT:` at the end).
- A made water from above, as a plan: `grow_try.py` writes its log to the folder; look with `sh tools/run.sh water=new_try1 bot=eyes at=... out=C:/folder` (`game/data/new*/` is not in git).
- On 2026-12-31, after the middles and the ways in: `bot=world` without faults in both waters, `their_ground` too, nothing of the yards hangs over its ground (`footing`). In one run of two somebody in the city brushed a hearth by 5 cm in passing (none of ours). Frame time is not measured with the card free.
