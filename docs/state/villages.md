# What lies round the houses of a village

**Robin, 2026-12-31:** "Go update all the villages/cities/castles to have much nicer houses and places. So that they can be generated well with new worlds also." The rules to build by: `docs/nicer-places.md`; what real yards teach: `docs/reference-builds.md`, part (b).
The houses are a kit of their own (`tools/world/homes*.py`). This is everything between and round them. **Everything below is mine** (Howard, for Angus, GD): the numbers, and what stands where.

## How it stands

| What | State |
| --- | --- |
| The yards: `tools/world/yards.py` | Built 2026-12-31; laid out in all five villages of home water and in Humleby, Epleton, Sildevik and Tarwick in the south |
| The middle, the way in, the edge | Not built |
| `grow.village` for new worlds | Not built |

## The yards, `tools/world/yards.py`

- **By rule and seed, whatever house it is.** The rules know a house's box, its doors, its craft and how well off its people are (`Lot`), nothing more. The same class (`Yards`) lays out home water (`yards.home`, called by `make.py`) and any made water (`yards.dress(place)`, called when its houses, roads, wells and fields are laid; the south's countryside: at the end of the land in `south.py`).
- **A farm** is a home with the store, byre or smithy nearest it (within 17 m), and all of it has one yard.
- **In this order**, each thing where it is liked best among the places with room for it:
  1. **How people walk** (`ways`): from every door to the middle or the nearest road, and from the home's door to its outhouses, round what stands there and by the ways already trodden. Kept clear for good, so a door can never be shut in by what comes after.
  2. **The yard as a room** (`rooms`): before the door, 7 m deep or so, or behind the house where the street runs by the door. Its outline follows the houses and the ground, never square.
  3. **Its fence** (`rails`) on the two or three sides one does not come from, never a ring; what stands there already will do. Rail or wattle; in the south also dry stone and stakes, for those who are well off.
  4. **Flat stones before the door, a bench beside it; the kitchen garden** (`garden`) where the sun is, best against the house, beds of leeks, cabbage and beans within wattle, its gate where one comes from the door; the poor have a bed at the gable. **Wood** under the eaves with the chopping block by it. A lean-to for those with fewer than two outhouses.
  5. **What the craft leaves** (`CRAFT`): the smith's grindstone, coal and iron by the smithy; the weaver's cloths, vats and skeins; the fisher's racks, nets and tubs, a boat if the sea is within 60 m; the farmer's hay, sty, cart, tools and trough; the merchant's crates, casks and bales.
  6. **One old tree a farm** (`tree`), if none stands there: birch, elm or oak, now and then with a bench round it; a narrow bed at the wall, bee skeps, washing, tools, a rain barrel.
  7. **What grows** at the foot of walls and fences, and **the ground** (below).
- **Things stand against the wall or the fence they belong to** (`by_wall`, `by_fence`, `edge`). In the open only racks, lines and the chopping block.
- **The ground is of three kinds, the fence the line between them:** trodden earth at the doors, along the wall the door is in and where one works (`tread`); grass cropped short in the yard and 17 m about the middle; tall grass outside and along the fence's foot (`grass`; it goes into the land's picture for shade and bareness, which the grass shader reads: `Isle.mow`, `mown`).
- **Never** in a doorway, on a way, on a slope over 0.42, in a field or the hops, by an altar, a fire, a well, a bed already dug, or where somebody sits or works already.

**Home water** keeps all that stood there. Nothing is set down outside the ground its villages used already, so that what the player has built beside them stays clear: that ground was written down once, before there were yards (`assets/world/their_ground.json.gz`, made by `game/tests/ground_kept.gd`; it must not be taken again of a world with yards). From which number on a thing is one of the yards' stands in `home.json` under `yards`: the made waters, which learn from home how things stand (`water.py`, `Stock`), skip them, and `settle.gd` leaves the plants at the walls.
Checked against the data before there were yards: 865 new things, all of them on that ground, none gone, doors, fires and rooms the same. What the game counts as the village's ground (`their_ground.gd`: 1.8 m round each thing, and what is narrow between two) still reaches a little further at its edge: 41 m2 at Brynjasmark, six of them where the player has built (x 300 to 420), each 1 m out; there he cannot set a new piece down, what stands stays.

**In a made water the yards stand last and move nothing else** (`Isle.by_rule`, `Isle._late` in `water.py`). All islands of a water draw from one stream of numbers, so a bench more in Humleby strewed every bush, rock and fence of the south anew, the raided places' cover too.
Now what is laid by rule is set down when all islands have their wild, with numbers of its own; the wild draws as it always did, and only what would stand in a yard is left out. What the old farmyards set out there still draws its numbers and sets nothing (`Isle.ghosts`). Some reeds and flowers along the ponds come out otherwise (`rivers.py` picks them from what stands in the water's lists).
Anything else set out by rule in a made water (a town, a castle's yard) should go the same way: `isle.by_rule(lay, clear)`.

**What can be gathered keeps its number** when a water is laid anew (`tools/world/keep.py`, the last step of `water.sh`): a save knows a felled tree by its number alone. What stands where one of its kind stood has that one's number, what is new gets one nothing had.

**The small things modelled for it** (`tools/sculpt/yard_small.py`, brought in by `sh tools/sculpt/one.sh yard_small <folder>`): `doorStones_1`, `_2`, `stepStones_1`, `_2`, `logWay_1`, `_2` (a way over wet ground), `wallBed_1` to `_4`, `toolsWall_1`, `_2`, `washLine_1`, `_2`, `treeBench_1`, `wayPost_1`, `_2` (for the way in). The posts, the step stones and the log way are not set out yet.

## Looking and testing

- `sh tools/looks.sh home|country C:/folder` the same views each time; `make.py` and `south.py` print for each village how many yards it has and what is in them, and what they could not do.
- `W=2400 H=1350 sh tools/run.sh bot=thing_look out=C:/folder name=sheet of=well,cart` shapes side by side.
- After a change: `sh tools/world/world.sh`, `sh tools/world/water.sh south`, then `bot=footing n=25` in both waters, `bot=their_ground`, and `bot=world` in both. **The south's `bot=world` needs time:** `LIGHT=1 T=900 sh tools/run.sh water=south bot=world most=880`; with the usual minute it is ended in the city, before the villages' turn, without a word of it (no line `BOT:` at the end).
