# Home water: the things, the ground, the houses, the villages, their people, the light by night and the cave

Bruce (builder), for Angus, GD, 2026-12-28. After the browser version's `things.js`, `lands.js`, `land.js`, `houses.js`, `indoors.js`, `village.js`,
`folk.js`, `light.js`, `cave.js`. Where everything stands was laid out there and is exported (`docs/building-in-godot.md`, "The data of home water"), except the big island's
mountain and the starter island, which are shaped here ("How the land is made"); here is what draws it and what lives. Robin has not judged any of it yet; every number is a first setting.
**The other waters** (the south, the north, the trial) are made and read as `docs/state/waters.md` tells; the same scripts below draw them and give them life.

## Who is who

| Script | What |
| --- | --- |
| `things.gd` (Things) | the 48,000 things of the eleven islands, seven thousand trees among them; what stops a man; floors; what can be gathered |
| `land.gd` (Land) | the ground of every island: height, shore, lakes, trodden paths, the player's own painting of it |
| `houses.gd` (Houses) | the steading: Arnor's five gaps, and the other houses whole again (X1); the rooms and roofs of all houses |
| `indoors.gd` (Indoors) | what the exported insides lacked: the smithy, the byres, the stores (`HOLDS`, `SMITHY`), the two boathouses, the hangings in the one house of logs |
| `village.gd` (Village) | the six places: doors, hearths, smoke, light through the smoke hole, lanterns, boats at the jetties |
| `aslaks_yard.gd` (AslaksYard) | Old Aslak's yard by the shore below Brynjasmark: the ship on the slip, what stands about, his day, its sign on the maps |
| `flame.gd` | a flame |
| `folk.gd` (Folk) | the people and their day |
| `lights.gd` (Lights) | which few fires, lamps and lit windows are real lights just now |
| `cave.gd` (Cave), `cave_life.gd`, `cave_deep.gd`, `cave_dress.gd`, `cave_small.gd`, `cave_vermin.gd` | the cave under the mountain; its water, mist, bats, drops; the rope bridge, the black water, what draws back; what lies, hangs and grows in it; its small beasts |

| `heights.gd` (Heights), `sights.gd` (Sights) | the high place of every island; what is seen from there |
| `cap.gd` (Cap) | the cloud that some mornings lies round the big mountain's top |

## How the land is made (2026-12-28)

**The first world is Robin's and stays** (2027-01-01): `world.sh` goes only with `FIRST=yes` before it, for what it makes is no longer quite what stands (Gordon, 2027-01-01: 97 rows on the big island differ).
`sh tools/world/world.sh` (half a minute) makes the whole of home water anew out of `assets/world/` (the lands as they were taken over; since 2026-12-28 the source of every island, changed only by these scripts) and lays it in `game/data/`; then `settle.sh` (it wants the gate: `LIGHT=1 GODOT="--headless" sh tools/world/world.sh` goes while somebody plays), `heights.py` and last `keep.py`, by which whatever can be gathered keeps its number.
**To change a land, change its script and run that;** nothing of the land in `game/data/` is edited, and what `pack.js` and `pack_home.js` write there is no longer what the game has.

| Script | What |
| --- | --- |
| `tools/world/base.py` | reading and writing; `Land` (heights, metres to the shore, paint, shade), noise, `coast`, `along` (a smooth line through points), `Spread` (gives things places by how well they like them, with room round each), `World` (every thing with what stops a man and what is gathered; `twin` makes one more of a kind) |
| `tools/world/mountain.py` | the big island's mountain: 140 m high on a foot of some 270 by 420 m, sheer towards home, on the other side in ledges with a path of 565 m; what stands on it; the cairns |
| `tools/world/start.py` | the starter island: 365 by 310 m. **Within `CORE` (the steading's ground, the knoll) things keep their places**; the wreck and what lies round it turned half round on the west shore; the bog with its four pools, the bay; paths `WAY` (wreck to farm) and `WAYS` |
| `tools/world/tidy.py` | what holds for every island (below): still ponds, paths with a purpose, loose stones |
| `tools/world/rivers.py` | every river, beck and pond with a stream through it, and the lakes that lay in pits (below, "Rivers"): the bed, the valley, the banks, what grows and lies along them, the water's own course |
| `tools/world/make.py` | runs them and writes all, the coarse map of the sea with it |

**The starter island is flat** (Robin, 2026-12-28: "too many hills. It kinda looks like 'hilly island'. It needs to be more flat"): one hill to look out from (the knoll), one crag by the bog, open ground with low swells else.
Its highest point is 13 m (it was 26), and 7 % of the ground is steeper than 15 degrees (46 %). The numbers are `KNOLL`, `SWELL` and `HILLS` in `start.py`. The wood between the wreck and the farm hides the one from the other now, not a ridge.

`home.lands[1].climb` is the mountain's path, `.look` its top (`Ch1.LOOKOUT`); `home.lands[0].way` the way from the wreck, `.wake` where he wakes. `Play.ISLE` counts up when land under a save moves:
`Play._moved` then stands him, his boat and what lies about where there is ground or water. Pieces he had built on ground that is another now are left where they were.

**Lakes lie still** (Robin, 2026-12-28: "That wouldnt happen in a lake"). A hollow that went under the sea's level had the sea's own water in it, waves and foam and all. `ponds()` finds every such hollow
that is cut off from the sea, fills its floor up and gives it a pond of its own (`land.water`, kind `lake`; `fresh.gdshader`: small ripples with the wind, no swell, no foam).
**They are deep enough to swim in** (Robin, the same day: "when going into a lake i dont sem to be swimming, i just walk in it"): the ponds were 0.4 to 0.9 m deep, and in a lake that lies high up he walked on the bottom. `beds()` gives every lake a
shallow edge of half a metre and a floor that falls to 2.4 m; the reeds stand in the shallows. `Sea.over(x, z, ground)` is the water over a place, a lake's, the river's or the sea's. `bot=lakes` measures them all and swims across.

### Rivers (Robin, 2026-12-30: "this looks weird. It shouldnt generate like that", "the river flows weird")

**What was wrong:** the bed was dug at the sea's height straight through a plateau ten metres up, so the pond was a pit and the river a trench; pond and river were two waters, one over the other; and the current's streaks were moved over the ground by their speed,
which differs from place to place, so that they were sheared more the longer the game had gone on. How it is done now is mine but for what Robin asked.

- **A river is a course:** `HOME` and `SOUTH` in `tools/world/rivers.py` are lists of points (x, z, half breadth) from the spring to the sea, with the old beds that are filled up first (`gone`), where the water stands at a height of its own (`pin`), no higher than (`top`), and which piece is a pond (`pond`).
  All the rest is reckoned: the water falls with the land and never rises (`Course._level`), it runs faster where it is narrow or steep and dies away in the pond (`run`), the bed is deepest under the outer bank, a bank is a lip and then a slope the broader the higher it goes, steeper outside a bend (`lay`).
  Trees, stones, reeds, lilies and shelves of rock that stood in the way go where they belong beside it, and some more grow along it (`things`); gravel in the bed, sand by the sea, earth round a pond (`paint`). Nobody's house is dug under, a road keeps its gravel to the water.
- **One water from spring to sea:** a point in `lands[i].water` is `[x, z, height, half breadth, speed]`, and `Land._river` draws one ribbon through beck, pond and river. The pond is also in the list as a lake with `in`, for whoever asks for lakes; it has no surface of its own.
  `Land.fresh` is the height of the water at a place, `Land.stream` which way and how fast it runs there.
- **Home's three:** the river from its spring at 600, 97 through Torstensdal's pond (618, 120; its water at 9.5 m) under the footbridge and in bends to the sea at 657, 397, 337 m; the lake at 729, -14, whose water lies 5 m higher than it did; the beck on the little island in the south (531, 880).
  **The south's three:** Humleby's brook out of a pool at -371, 298; the mill's pond at 373, 99 with the river out of it under the bridge to the sea in the south-east (it was a canal with two dead ends, and the pond a dry hollow); the anchor's eye at 1, -362 (a dry hollow). The north has seven frozen lakes and no river.
- **Torstensdal's footbridge** lies at 9.8 m, with a rowing boat on the pond beside it (it was laid as a jetty with a great boat, far from the sea); **the path goes on from its far end to Dagnysnes** (mine: a bridge to nowhere is no bridge).
- **Outside the strip along a river nothing changes:** the ground, the paint and all things there are the same to the centimetre as without it (measured 2026-12-30; Robin's ground by Brynjasmark, x 300 to 420, is more than 120 m from the nearest change). `Play.ISLE` is 4 since: what an old save has beside a river (`Land.by_new_river`) goes up or down with the ground, each house as a whole.
- **To lay a new one:** a course in the list, then `world.sh` (home) or `water.sh south`; look with `bot=eyes`, measure with `bot=lakes` and `bot=world` (no dry place in it).

**A path has a purpose** (Robin, 2026-12-28: "They should only be in the wild if they lead a village to another village, some spot, some scenic place, a cave"). `paths()` wipes the trodden ground that
led nowhere and lays only these (`LAID`; which ones is mine): the wreck to the farm, the farm to the boat's bay, to the pond and to the top of the knoll; Dagnysnes to the foot of the mountain's path, that path
to the top, and off it to the cave's mouth; and within the villages. A new path goes into `LAID` with its two ends, never as decoration.

**Loose stones** (Robin, 2026-12-28: "so you can pick them before making a pickaxe"): `stones()` lays 76 more by paths, shores and the steading; they are 1.6 times as large as they were, with bare ground round them.

**The wreck stops him** (`hull()`): 44 rounds under her outline at the height of his legs (`HULL`); a new shape of her needs new numbers.

**A picked berry bush** is the very same bush without its berries (`berryBush_1..3_bare`, Murray, AD): `World.bare()` in `base.py`.

**How large it feels, by script at a plain run (4.4 m a second):** from the wreck to the farm 60 s; from the mountain's foot to its top 129 s, never stuck (`bot=climb`, `way=1` for the first).

## How they work

- **Things.** A thing is `[name, number]`; its row in `raw` is sixteen floats. The world lies in squares; what is near the eye gets instances of its own
  (near shape, further shape, shadow), made a few a frame, shapes loaded in threads; far trees and rocks are MultiMeshes by square. Each instance takes one
  place in the card's table for values of its own (`global_shader_variables/buffer_size`, sixteen to an instance): a village has some 17,700, and for a moment after a long jump two places are
  held at once. What finds the table full stays black for the whole session.
  **Nothing waits for another's shape** (Robin, 2026-12-30: "the trees in the background dont load properlly until i walk close"): a shape is sent for when a thing first wants it, what still waits for its own is passed by and
  looked at again when it has come (`_wanted`, `_late`, `_catch_up`). Before, one thing set down after the start whose shape nobody had sent for (the altar's cloth at Brynjasmark) held up all that stood further off than it, and the wood behind the village
  stayed the shape made for 165 m and more. A long jump (over 60 m) makes everything at once and never shows such a fault: test by going there, `bot=trees_come` (how many near things are made, and how many are not).
  **The crowns of far trees** (`CROWN` in `thing.gdshaderinc`) are light and dark as leaves are: one look into the noise, no measurable cost. Denser far birches (36 lumps, 130 sprays for 25 and 80) cost the card 0.7 ms everywhere and were taken back.
- **Nothing hangs over an edge.** `LIGHT=1 GODOT="--headless" sh tools/run.sh [water=south] bot=footing n=25 [kind=juniper] [list=1]` holds the foot of every thing against what is under it on eight sides, the ground, a floor or whatever is drawn there, and raises a fault that names the thing,
  the place and the centimetres: **it floats** (5 cm of air and more on every side; on tables, shelves and counters too) or **it gapes** (30 cm and more on one side). What hangs on a wall, lies in the groove between two others or climbs a pole is let be; a rock that leans out more than 3 m is told and no fault (the numbers mine). `list=1` is the old list by the ground alone: what hangs
  over 5 cm (1117 things, up to 4.3 m, before; 13 after, all of them indoors or on a pile). `sh tools/export/settle.sh` is what sets them, **after every `pack_home.js`**: plants and trees off
  bare rock, rims and house walls (with their solid, stump and what is gathered), stones sunk, what fell or washed up laid along the slope, a cliff's shelves pushed into their wall. It writes
  `things.bin.gz` and `home.json.gz` anew and may be run again. The shader does the rest: a foot follows the slope, a shelf is drawn down to the wall as a rib (`ribAt` in `thing.gdshaderinc`).
- **Daylight at the door** (`lights.gd` `_at_door`): stores, byres and smithies have no window; by day one warm lamp stands inside the door of the one nearest him (within 8 m) and goes out with
  the day. It takes one of the nine lamps.
- **The insides.** `HOLDS` in `indoors.gd` has a list for each store and byre by its owner, with what is worth a second look last in it: a child's den behind the weaver's bales, an axe behind the
  thralls' sacks, a mouse in the barley, a dragon's head nobody speaks of, three small ships of Gamli's, a mould in the smithy that casts cross and hammer alike. Metres from the north-west corner; the
  door is in the south. The pieces Murray, AD's shapes lacked: `tools/sculpt/barn.py`.
- **Wells** have a shaft and dark water a metre down (`well.gdshader`, `Village._down`): a disc within the ring. The cave's mouth darkens by how deep in it a thing lies (`cave_mouth.gdshader`).
- **Ground.** The shaders read one island at a time (`Land.now`, changed out at sea by where the eye is). `height`, `coast`, `worn`, `land_at` remember what
  they found last: **not from a worker thread**, there `high_on(isle, ...)`.
- **Great walls** (a steep side seen from some 20 m and more): buttresses, ledges with their shadow and cracks running down are drawn by `crag` in `ground.gdshader`; near the eye the painted sheet of stone takes over.
- **The mountain's cloud** (`cap.gd`): 64 soft sheets going slowly round it at 84 to 110 m, on about half the mornings until the sun is up, and as long as rain, snow or mist lasts. `cap=1` on any run shows it. Nothing in it leaps (2026-12-31, each frame with it less the same frame without it: at most 3 of 255 from one to the next); each sheet fades out before the edge of its disc, which was seen as an oval line against the sky.
- **Game** (`Ch1._stock`; Robin, 2026-12-28: "more boar and deer on the bigger island, so you can collect more leather"): the big island has 32 boar and 40 deer (it had 9 and 12), Saltvik's and the elm island 5 and 7 each, Ulfar's 7 deer; some two or three
  together, their homes 34 m apart, boars as near a village as 62 m. The nearest of either is some 55 m away wherever he stands. One cut up is followed by another at the same home after 150 s. `bot=game_count` counts them.
- **A butcher's table in every village** (Robin, the same day): four came with the villages, Torstensdal's is set there by `tools/world/tidy.py` (`boards`).
- **Five skerries** stand in `Land.isles` after the eleven islands (11 to 15): made by `Skerry.raise()` as the land is read, not in `game/data/` (`docs/state/sky-and-sea.md`, "The deep"). They have no `home.lands`, so they are no landing.
- **The steading mended (Robin, 2026-11-10).** Once `Play.S.seen.landed` is set, he is over 180 m away and not looking (or over 620 m), and he has built nothing in the
  hall's place, `Houses.mend_all(true)`: walls, thatch, fence, a hall with a hearth, beds and hangings; the scorch marks go. Kept as `Play.S.seen.steading`.
- **People.** Each has spots for each hour (work at the loom, quern, well, rack, stall; the table; the fire; the jetty; bed) out of what stands in his
  village (`WORK`). They come to life within 190 m, walk by a net round walls and things, turn to him when he is near, sit, talk in pairs, go in from
  rain and at night. `Man.worker` (Keith) moves them. Named: Hallveig, Old Aslak, Jorunn, Gamli, Eadric; Vigdis, Mundi and Nanna at Torstensdal (Lorne, LD).
  They go through the middle of a doorway (`Net._through_the_middle`), and a weaver stands just so far from her loom (`AT_THE_LOOM`). On steep streets a wall counts from the floor beside it, not from the ground at its first end
  (`Net._stood`), and a door by a corner opens only its own side of the wall. Two who meet in a narrow way give way to each other (`Folk._give_way`); whoever has come to stand in a wall or a doorway is led off it (`_off_the_wall`).
- **Light.** Under a roof the shaders read a small map of daylight round the hero (`roomAt`): what runs in through doors, windows and gaps, stopped by
  walls, his own houses too. **An open door opens the map's squares (half a metre) along its own way through**, however it is turned: a wall askew had closed them, and in the south 41 of 194 houses were all but dark at the door (`bot=door_look all=1` measures every one). A `Source` (any fire or lamp) costs nothing; the nearest nine become real lamps, the two nearest throw shadows. `lampAt`
  (`common.gdshaderinc`) gives the warm fall-off, no glow. **A lamp with shadows draws every caster in its reach six times:** keep what stands round a hearth small and in several
  meshes; the mended hall as one mesh cost 25 ms, split and with a plain shape for the shadow 8.
- **Arnor's house** once mended: a torch on the wall and a lantern on its post from half past five to nine in the morning (`Village._brand`), daylight in at the open door (`Lights._day`, a source that does not
  flicker), bare earth under its boards (`Land.floored`).
- **A moored boat has a lid** (`Village._lid`, `boat_lid.gdshader`): it writes only depth, before the sea, so no water stands in her. The player's own is
  kept dry by the sea's shader (`Sea.hull`), which knows one boat.
- **He stands on what looks as if one could stand on it** (`tops.gd`; Robin, 2026-12-29: "A lot of things dont seem to be able to jump upon, like big rocks, boats etc. Like theres an invicible wall."): rocks, stumps, tables,
  barrels, boats at the jetties, stone walls, fences, roofs. On a boat he steps in from her rail to her boards when he stands still (`Tops.RAIL`), and gets off over the side at a run or a walk, with a leap where a ship's side is higher than a step. Each shape has a map of its own height at every hand's breadth (`data/home/tops.bin`), so his feet are on its real top and what stops him is its real
  outline; steeper than 55 degrees he slides off. **Beasts and other people go by the round solids as before**, so a man up on a boulder or a roof is out of a wolf's reach (mine: leave it so until it is abused).
  Others ask `Tops.floor_at(x, z, y)` and `Tops.bar(...)`. **After a new or changed shape: `sh tools/world/tops.sh`.** Trees, bushes and what bends have none.
- **The life of the open land** (Robin, 2026-12-29: "some more wildlife to the open world. It needs to be obvious that they cant be killed tho, but like small rats around houses (rare) or mice/insects in the wild. Crabs by
  the ocean, fish. Small birds in trees and around houses. Cats and Dogs that people own"; which, how many and every number are mine). None of it is in the fight: no life, no aim, no word under E but for the pets.
  - `wild.gd`: flocks (finches, tits, waders), hares (**they had never been seen before 2026-12-29:** their rule asked for a kind of ground that is not there), butterflies, dragonflies by lakes, fish that leap, the gulls.
  - `critters.gd`: grasshoppers out of the grass before his feet; bumblebees at the bushes; six or seven fireflies on a summer night, away from houses; a mouse over a path; a rat along a house wall, rare, oftener after
    dark; crabs that go sideways into the sea; shoals of small fish in shallows and lakes that dart off; a red squirrel that is up its tree, always on the far side of him; a hedgehog at dusk that is a ball while he stands
    by; sparrows in the yards; a robin on the fence posts; a wagtail that runs before him along the way. `WHEN` has season, hours, weather and how often of each, `FLEES` how near he comes, `SIZE` how much larger than
    life they are drawn. In winter only rat, squirrel, robin and sparrows. The other waters have them by themselves (`bot=critters_away water=south`); the robin sits only on home water's fences (`bFence_1..3`). The shapes: `tools/sculpt/critters.py` (`sh tools/world/cave_shapes.sh critters [name]`), moved in `critter.gdshaderinc`; the birds are `wild.gd`'s.
  - `pets.gd`: five dogs and six cats in five villages, each somebody's own (`OWN`; in other waters by lot). A dog goes with its owner, lies by the fire at night, barks at a stranger until it has smelt him and comes to
    meet him from then on (kept in the save); a cat sleeps on crates and barrels and by the hearth, looks up and crouches before it leaps, goes where its nose points (it turns 3 radians a second at most) and hops over the log seats, which the net of ways leaves open. E pats them; a cat has enough after two to four strokes. If he swings, they leap aside. They have no names (`LORE?`); nobody on guard has one, nor those who live under a mountain.
    Figures: `sh tools/sculpt/pets.sh [dog|cat]`, then `sh tools/check.sh`.
- **The loom does not thin out** when the eye is near, as other things do (`STAYS` in `thing.gdshaderinc`): from the front the weavers wove the air.
- **The cave** (made anew 2026-12-28, for Robin: "the cave didnt feel big and scary"; the lay-out and the numbers are mine) lies at `Cave.AT` (2700, 42, 0). It is a list of halls, ways, holes and
  things in `assets/world/cave.json`; **`sh tools/world/cave.sh`** carves, lights and packs it into `game/data/cave.res` in half a minute (`cave.js` with `cave_rock.js`, `cave_lay.js` and `cave_dress.js`, then
  `tools/export/cave.gd`; it says how long, narrow and high all came out, and a `!` for a point of the way with no floor).
  - **The way:** 283 m. Robin, 2026-12-29: "There should be shorter tunnels in the caves, maybe one long, but not lots of them." So halls follow on halls: between the great ones lie small ones (`mid..` in `cave.json`,
    dressed as what the way there was) with openings one walks through upright. **One squeeze** of three metres after the first wolf, and **one long crack**, the last, to Hogni; 16 m in all that he goes bent (`Cave.low`:
    a roof under 1.9 m; at the least 1.4 high): 1.7 m/s, no leap, no dash. Elsewhere he runs at 0.78 of his pace (`Cave.PACE`). In order: the way in, the first hall (one wolf), the great hall of
    pillars about the pool (two) with the old bed off it (one), **the deep** (68 by 39 m, 32 high) with the fall and the rope bridge over the abyss (two beyond), the crack, and the oak's hall in full day.
  - **The bridge** (`cave_deep.gd`): 22 m, old, holds always; its boards are a floor in `Cave.height` (`deck`), its ropes are walls he can only leap over. **Over the edge** he falls 25 m into black water
    unhurt (mine: no punishment), the torch goes out, and from the shore a way of 66 m winds up to the ledge he came from (32 s). What leads him there
    (mine): the pale rock of the shore and a thin line where the water laps give back a little more than the rest (`Cave.SHORE`, `ashore` in `cave_rock` and `cave_black`), an old rope lies there, and burnt-out torches and soot mark the way up. The black water lies at the sea's own height, so he swims in
    it as anywhere (`Sea.level` is 0 there). While he is down there the bridge is no floor of his (`_under_it`); others ask `Cave.stands`. Wolves do not go over the lip (`Beasts.keep_off`).
  - **How a beast finds its way in it** (`Cave.way`, for wolves and trolls, here and under Skuggaby): squares of half a metre, open only where there is room for a wolf between the rock and all that stands on the floor (stones, pillars, boulders, ice: `_squares`, made the first time he goes in, about 40 ms
    behind the fade), and it heads for the farthest of the next eight it can go straight to. Until 2026-12-31 the squares knew only the rock, and it ran on the spot against a stone: 3 of 231 hunts along the way never came to him; now none of 1307 all over the cave, nor of 232 under Skuggaby (`bot=hunt_test`). The crawler climbs over the stones and minds only the rock (`climbs`). A brute is broader than those squares: 3 of 232 of his hunts end before a stone (`who=brute`; 5 of 242 before), and trolls do not give him up.
    Ten walks through the cave by script, before and after: fallen in 4 and in 3, 97 and 88 health lost to the wolves.
  - **No holes to the outside but the way out** (Robin, 2026-12-30: "since you are in the mountain you know there are no holes to the outside ... I still think its good that theres an exit in the end, so keep that"). `holes` in `cave.json`
    has four places the scripts know by their number (first hall, pool, deep, oak); three of them are `none`, and what hung on them follows by itself: no shaft of light or dust, no leaves, no day on the pool, the fall and the mist (`Cave.open`), and
    the bats go off into the dark under the roof. **Over the oak** the land stands round the opening at the height `rim`, with grass, ferns and young birches at its edge (`rim` in `cave.res`), and one sees the real sky of the hour: `Cave.FAR` (170 m)
    would cut the dome off, so it is drawn at a fifteenth of its size about the eye (`Cave.SKY`), and is as dark by night as outside. `cave.sh` takes away every piece of rock that is not of one piece with the mountain, fills hollows
    that open only by a notch (black boxes in a roof) and slots in the arch of the mouth, and counts the open edges of the rock: `none elsewhere` is right, `!!` is a gap. To look the roof over with the dark taken away: `bot=cave_roof out=C:/folder`.
  - **Dark:** the torch reaches 15 m (26 before), what the rock gives back without it is a fifth of what it was (`underLight`), but about his feet he always sees. The eye is nearer and lower (`View.UNDER`), and in a crack
    level behind him, swinging round where it turns.
  - **Something draws back:** three times on the way two eyes, 2.6 to 2.9 m over the floor, give his torch back from the edge of the dark, and go when he is within 13 m or after five seconds, with heavy steps.
    They do nothing else (mine, for Robin to judge). Claw marks over his reach, a naked footprint longer than an arm, thighbones as long as he is; a line each for the bed, the bones, the claws and the foot.
  - **What it is dressed with** (Robin, 2026-12-28: it "looks amazing, but needs more details to not make it look so empty and "stoney""; what and where is mine): 3800 things of 57 kinds, laid by rule from a seed
    by `tools/world/cave_lay.js`, thicker at the walls and the feet of the pillars; the way, where a wolf waits and what has a line of its own are kept clear, and the way is as wide as before (1.16 m at the
    least). Each part has its own: roots, fallen leaves, moss and a puddle by the mouth and by the oak, and green only where the day falls; dripstone in crowds, curtains and basins of lime by the pool; gnawed
    bones, antlers, tufts of hair and scratched walls about the den; the bats' droppings under where they hang; driftwood and a cracked bucket where water has come through; Hogni's cold fire and pack in the first
    hall, burnt-out torches and soot; pegs and an old rope by the bridge; a broken pot, a rusted knife and figures drawn in red ochre (a ship, an elk, men, one of them three times as tall) in the west; and in
    the low way and the deep the troll's: a hand pressed into clay, a snapped trunk carried in, a heap of great bones. Single things are named in `cave.json` (`set`, `hands`, `drawn`, `scratches`, `soot`,
    `puddles`, `asleep`); the rest is numbers in the script. A thing is let down to the lowest ground round its foot, or not laid. Large ones stop him (783, `CaveDress.solids`, only while he is inside).
    The models: `sh tools/world/cave_shapes.sh drips|lies|life [names]` (Blender, `tools/sculpt/cave_*.py`). Nothing of it can be taken.
  - **Its small beasts** (Robin, 2026-12-28: "Maybe some critters too"; 2026-12-29: "There should be some small spider etc in the caves to give it more life"; and of the tight places: "it looks a bit artifical when that happens (like
    its programmed). It should be more "lively" and random"; which ones and how is mine). **Nothing sets them off at a distance from him.** `crawler.gd` is one creature: by lot its size (1.35 to 3.8 for a spider), pace, how busy it is,
    how near he must come before it heeds him (0.6 to 3.6 m) and what it then does: 42 of a hundred nothing, 20 stop dead, 18 draw back a hand's breadth, 11 come a little nearer, 9 dart for a crack. Of itself it sits, walks in starts and stops, feels with its forelegs,
    cleans them, turns, goes round others, lets itself down on a thread. It goes on the rock itself, from triangle to triangle (`game/data/cave_ground.res`, 73 pieces, made by `tools/export/cave_ground.gd` at the end of `cave.sh`), and its legs go by
    the ground it has covered (`cave_crawl.gdshaderinc`). `cave_vermin.gd` puts them out within 9.5 m of him (46 spiders, 9 centipedes at the most, others the next time he comes) and lets one take notice at a time, at most one dart in about 7 s; nine hang on threads over the way,
    each with its own times; seldom, where he goes bent, one comes down on his shoulder, goes down his arm (the one without the torch) and lets itself down. Bats sleep in threes and fours, and one or two flit past.
    `cave_small.gd`: a rat now and then at the foot of the wall, that mostly noses about first and leaves when it has had enough of him; beetles about bones, some of which mind the light; moths about his torch near
    the day; spiders in webs, of which two in five never mind him and the rest draw up sooner, later or only a little; the frog; three pale fish; and 26 bats that burst out over him once each time he comes in. No harm, nothing to take, nothing saved.
    Measured on the way through the tight places (`bot=cave_lively`), before and now: about him 4 and 7 to 10; so many of them moving at one time, half the time under 17% and 18 to 29%, a tenth of the time over 67% and 33 to 50%; at the most all of them and two or three in four; pace 0.75 and 0.11 m a second; 0.08 ms a frame. The north's cave has none of the crawling ones.
  - **The rock** (`cave_rock.gdshader`): beds aslant, some of a hundred thin leaves, straight joints two ways, a seldom vein of quartz, dark wet streaks, lichen where the day falls, clay up the foot of the
    walls; the floor is trodden earth, clay, sand, leaves or droppings as `cave_lay.js` says (`kinds`, `lies` in `cave.res`), and each part's rock is paler or darker. Near the eye the painted sheet of stone lies over it.
  - Its light in the shaders is `uCv...`. `Cave.shade` dims the
    sky's for all others while he is inside. Six wolves, one or two at a time (those he killed are there again every morning, none within 30 m of him if he is inside; Robin, 2026-12-30: "Wolves need to respawn inside the cave every morning"; `Cave.BACK`). At 3440 by 1440 120 to 175 frames a second, by the pool 103 to 116, measured on a free card before it was dressed; the dressing and the new rock add about 0.5 to 1 ms (measured on a shared card only; the pool's mirror: 2.2 ms;
    rock far from it is left out by its layer, `Cave.ELSEWHERE`). Both maps show it as he walks it (`Cave.chart`), the abyss as nothing.

## The villages' houses

Robin, 2026-12-31: "Go update all the villages/cities/castles to have much nicer houses and places. So that they can be generated well with new worlds also." How it is done is mine (Earl), nothing Checked. **All 29 houses of home water are new since that day**: Brynjasmark 5, Dagnysnes 14,
Torstensdal 2, Saltvik 6, Tangholm 2, out of 25 different ones. Arnor's steading and Old Aslak's yard are as they were; the villages of the south and six of its raided places got theirs after it; the north has the old lists of parts.

- **They are built of the player's own pieces by the player's own rules**, so that what is bettered in the building is bettered in the villages when the houses are made anew. A plan comes out of a kind, a craft, a rank (0 poor, 1 plain, 2 rich) and a seed;
  it is laid with `Build` on the building ground, furnished by craft and written out.
  - `game/tests/homes_plan.gd`: how masses, aisles, lean-tos, roofs, gables, frames and trusses are laid. `homes_kinds.gd`: the kinds themselves and their colours, which are laid over those of `shades.gd` and never in place of them; a door has a colour of its own, by house. `homes_inside.gd`:
    beds, table, chests, what hangs and what each craft has. `homes_make.gd`: lays, looks, bakes, writes. `homes_bake.gd`: thins the shapes and takes away what nobody can see. `homes_thatch.gd`: the roofs drawn from above, for the shape seen from afar.
  - **Nothing is set where it shuts the way in** (`_leaves_way`): from the door one comes, a man's breadth and half a square of the net to each side (0.52 m), to all of the floor one came to before, and to the side of every bed; else it goes to the next best place, or is left out. Without that a stool, a
    table and a chest between them had closed whole rooms.
  - The hearth, its bed of stones, the smoke hole over it and the soot are the player's own (`hearths.gd`), laid by its rules; the light in the windows and what the thatch does by night too (the marks of `shades.gd`, `THATCH` and `DRY`, in the colour's alpha). A villages' roof has moss besides, most at the ridge and to the north
    (`thing.gdshaderinc`, `MOSSY`): it goes by the place on the house and in the world, never by the piece, so that no roof shows squares.
  - Horns and red carved boards are only on one gable a house, and only if its kind names it (`proud`): the hall and one or two proud houses a village. All other boards, on small roofs and porches always, are plain wood (`Bake.plain`; Angus, after three who judged blind: `docs/testing/builds-judged.md`).
- **One command makes them all anew**, after any change in the building or its colours: `sh tools/world/homes.sh` (a quarter of an hour for all, three bakers side by side; `sh tools/world/homes.sh long1,house1` for some). It lays and bakes, puts the shapes among the game's and sets the world down.
  Three at once: `bake=sheets` first draws every roof from above, in one order for all; then each bakes its own houses without the card (`part=a only=...`), and `bake=join` makes their lists one. A new house has to be put in one of the three lists in `homes.sh`; the join says which is lacking.
  They do not follow a change by themselves. **Seldom, and last of all**: the shapes are 235 MB (129 before straw and sod were left whole, 206 before the clay was), and every whole run that is committed adds as much to the repository.
  Looking at one before that: `GODOT="--fixed-fps 60" W=3440 H=1440 T=170 L=400 sh tools/run.sh ground=build bot=homes_make out=C:/folder most=160 only=long1 view=round,near,in,top`, with `bake=near cull=1` as it is baked, `bake=far` as it is seen from afar.
- **What is written:** `assets/models/home_buildings.json`, a row a house in the kits' format (`tools/world/buildings.py`, `of_kit`), and `home_shapes.json` with the shapes. For whoever sets things round a house:
  `size` (its box), `reach` (with the eaves and its top: x0, z0, x1, z1, top), `doors` (`at`, `yaw`; the main one first), `what` (the craft), `kind`, `rank`, `south`, `foot` (stones along its walls), `covers` (low roofs one goes under), and `free`: the lengths of wall that something may stand against from outside,
  [x0, z0, x1, z1, the way it looks, how high it is free over the floor]. All in the house's own axes, its door to the south (+z).
- **The list of kinds** (width by depth in metres, the door to the south; `reach` in the file says how far the eaves go, 0.6 to 1.9 m further):

| Name | Size | Top | What it is | Beds |
| --- | --- | --- | --- | --- |
| `homes_long1` | 18 by 8 | 7.0 | longhouse, weaver's, rich: clay walls, a porch gable by the door, a low aisle behind | 4 |
| `homes_long2` | 22 by 8 | 7.0 | longhouse, farmer's, rich: grey boards, leaning posts, a carved gable with horns, a storehouse of logs under sod at one end (a door of its own) | 4 |
| `homes_long3` | 18 by 8 | 7.0 | longhouse, plain, of logs: hipped at one end, a wing with a porch | 3 |
| `homes_long4` | 14 by 8 | 7.0 | longhouse, smith's: low walls of stone under sod, a gable of boards before | 5 |
| `homes_house1` | 18 by 8 | 8.2 | house of logs with a wing, fisher's: a red gable, two doors | 4 |
| `homes_house2` | 8 by 10 | 7.0 | house of logs, fisher's: gable to the south, a low roof along one side | 3 |
| `homes_veranda1` | 6 by 8 | 8.0 | small house, fisher's: a veranda under its own roof | 2 |
| `homes_veranda2` | 8 by 10 | 8.0 | house of boards, fisher's: a veranda along the whole front | 3 |
| `homes_veranda3` | 16 by 8 | 8.0 | longhouse, fisher's: clay, a veranda along the whole front | 4 |
| `homes_loft1` | 10 by 10 | 8.4 | house, merchant's, rich: clay, a loft on posts over a place to sit | 3 |
| `homes_cross1` | 10 by 14 | 7.0 | house, merchant's, rich: clay, a red gable and a porch, a wing across | 3 |
| `homes_turf1` | 8 by 10 | 7.0 | poor man's house: logs, stone aisles both sides, sod nearly to the ground | 3 |
| `homes_store1` | 4 by 4 | 5.9 | store on short posts, boards |  |
| `homes_store2` | 4 by 4 | 5.6 | store, clay, hipped at the back |  |
| `homes_store3` | 4 by 4 | 5.7 | store, logs under sod |  |
| `homes_store4` | 4 by 4 | 8.7 | store of two storeys on short posts, logs below, boards above, pushed out over them |  |
| `homes_store5` | 4 by 4 | 5.6 | store, boards, a low roof for firewood to the east |  |
| `homes_store6` | 4 by 4 | 5.8 | store, boards, its ridge along, hipped to the west, on low posts |  |
| `homes_byre1` | 6 by 8 | 6.6 | byre, logs, gable to the south |  |
| `homes_byre2` | 6 by 6 | 6.6 | byre, its ridge along, a low roof over hay to the west |  |
| `homes_byre2t` | 6 by 6 | 6.7 | the same of logs under sod, the low roof to the east |  |
| `homes_smithy1` | 6 by 6 | 7.6 | smithy: stone to the west, an open front under a low roof |  |
| `homes_boathouse1` | 10 by 6 | 6.6 | boathouse, open at its east end |  |
| `homes_boathouse1t` | 10 by 6 | 6.7 | the same, tarred, under sod |  |
| `homes_lean1` | 4 by 4 | 4.7 | lean-to, boards |  |
| `homes_hall1` | 26 by 12 | 8.2 | a jarl's hall: boards, a porch, carved gables with horns, leaning posts on both long sides | 6 |
| `homes_inn1` | 18 by 10 | 9.5 | inn, merchant's: two storeys at one end, a long room with two hearths | 6 |
| `homes_farm1` | 22 by 8 | 7.0 | farmer's, rich: clay, low aisles to the south, a carved gable | 4 |
| `homes_farm2` | 22 by 8 | 8.2 | farmer's, rich: grey boards, one broad roof, leaning posts | 4 |
| `homes_farm3` | 18 by 10 | 8.0 | farmer's, rich: an angle with a veranda in its corner | 4 |
| `homes_broad1` | 12 by 6 | 7.0 | house, white clay, a small gable over the door, a back door | 2 |
| `homes_broad2` | 12 by 6 | 7.0 | the same size and doors: tarred boards under sod | 2 |
| `homes_broad3` | 12 by 8 | 8.0 | weaver's: a veranda along the front | 3 |
| `homes_gable1` | 6 by 10 | 7.0 | weaver's, gable to the lane: clay, a back door | 2 |
| `homes_gable2` | 6 by 10 | 7.0 | the same of logs under sod, no back door | 2 |
| `homes_gable3` | 6 by 10 | 9.4 | weaver's, rich: two storeys to the lane | 2 |
| `homes_gable4` | 6 by 10 | 7.0 | gable to the lane: tarred boards, a back door | 2 |
| `homes_cot1` | 6 by 6 | 7.0 | cot: clay, hipped | 1 |
| `homes_cot2` | 6 by 6 | 7.0 | cot: logs under sod | 1 |
| `homes_cot3` | 6 by 6 | 6.0 | cot: a low roof for firewood along one side | 1 |
| `homes_hut1` | 6 by 8 | 7.0 | fisher's hut under sod | 2 |
| `homes_fish1`, `homes_fish2` | 8 by 10 | 8.2, 7.0 | fishers' houses, gable to the south | 3 |
  The last eighteen are the south's and the raided places'. `hall1` stands nowhere yet but in large grown villages (`grow.py`, the first farm). **Its long walls were tried bowed and are straight:** in steps of a tenth of a metre, all the pieces allow without gaps, it looked like a bay with a shelf, not like a bow.
  In a plan: `fixed` are beds with a place of their own ([x, z, yaw]), `keep` floor that stays bare ([x, z, r]), `roomy` gives a long room a second round of goods, `crown` lays a crest where two ridges as high meet.
- **Setting them down:** at home `tools/world/homes.py`, last in `make.py`: `LOTS` says which old house gives way to which new one. The old one's parts, walls and furniture go, the lot's number stays, for people, beds, quests and `indoors.gd` know it by that (stores, byres, the smithy, the boathouses and the
  lean-to are as large within as the old ones and are filled by `indoors.gd`). Under its floors the ground is bare and grows no grass, before them half a metre is trodden, and where the old house reached further there is grass again. What stood across a door goes along the wall to the freer side
  (`ways_clear`; five stores had a rack of fish across theirs since the world was made). In a made water: `p.house('homes_long1', x, z)`; there the stores, byres, smithies, boathouses and lean-tos are filled with what stands in home water's old ones as large with the same door (`buildings.py`, `FILLED`, `filled`), in turn, or they stood empty.
- **In the south** (`south_country.py`, `south_raids.py`): Humleby 10 new houses, Epleton 9, Sildevik 5, Tarwick 5, and in the raided places 32: Skarvey 2, Skarvik 8, Alderholt 7, Kirkholm 2, Havrestad 9, Torgnes 4. **The old house is still what the place is reckoned by**, and the new one is set down so that its door is
  where the old one's was (`water.py`, `Place.instead`; `new` in a row of either script): so roads, gardens, neighbours, chests, guards and bars stand where they stood. In the raided places only the sleepers moved, with their beds, by 1.2 m at the most,
  and what there is to take where a bed or a table now stands: it lies at the nearest free spot of the floor, 0.1 to 1.5 m off (`Guarded.spot`). No house covers ground that was free to build on; before their doors the four villages use 214 m² they did not (22 of them further than 1.5 m from what they used), and they have given back a thousand.
  Left as they were, for they carry a raid or have no like among the kinds: Torgnes' two merchants' houses and its cellar, Havrestad's house of the tribute (a merchant's), Kirkholm's church and dug-in cellar. The great city and the castle are not of these houses; Vesterborg is in part (`south.md`, "Vesterborg's looks").
- **With what stands round them** (`tools/world/yards.py`, `docs/state/villages.md`): for the yards a house's door is where the floor of its porch ends, never the leaf within it, and the porch counts as house: a door stone lay hidden under six porches, and a fence was drawn over one. A low roof without a floor stays open ground.
  The city's own small buildings (sheds, privies, henhouses, sties) have their roof as a shape of its own, and `south_kit.roofs_on` lays one on each that stands bare when a water is written, since 2026-12-31 (thatch, shingle, turf or boards by where it stands): 37 of them stood open to the sky.
  `homes.py`, `MOVED`: two things of the old villages that a new house's roof came down over (a haystack at Dagnysnes, a woodshed at Tangholm) stand somewhat aside.
- **Clay is laid whole near by** (`CLAY`, `_clay`; windows and doors in a clay wall too): the strokes of the hand lie loose on its skin, slivers a few millimetres wide, and the simplifier threw half of them away near by and drew the rest out into long scratches from afar. From afar they are left out (`Bake._strokes`): at 38 m one is a third of a pixel.
- **Panels behind stones and boards** (`homes_make.gd`, `_backed`) are laid in after what nobody sees is taken away, never before: they were taken away with it, and daylight stood in the smithy's gable. They are cut by the roof's slope as the wall before them is; only their corners were let down once, and half a metre of board stood out through the thatch, a dark slit by the gable (house1, hall1 and fish1 had it, twelve panels; `homes_holes made=1` tells of any). **The log at the foot of a piece of sod** goes 30 cm down where more sod lies below it (`_bury`); what hangs together with green is ground and stays (`_ground`), or bare earth went down with the logs and left black holes by the eaves of the ten houses under sod.
- **How they are drawn:** a house is one shape near (`homes_<id>.0`) and one for afar and for its shadow (`.1`); within 38 m of its middle the first, over the last 5 m one melts into the other. The near one has what its pieces hide of each other taken away. The one for afar lies 12 cm lower in its roof, or its shadow falls in blots on the fine one; where it is seen the shader lifts it back (`thing.gdshaderinc`, `farOff`), so that row melts into row and the change does not show; its boards are as light behind as before, or they show in broad stripes.
  **From afar a village's house looks as the player's own does from there** (since 2026-12-31; Robin, of the houses beside the one built by hand: "the houses to the right looks like a smudged mess compared to mine"). The engine's simplifier keeps the form and lets every corner keep its colour: over straw, sod, rods and ties that ran together
  into smears. So **no simplifier goes over near thatch and sod at all**, and the one for afar is as light in form as before but has its roof's drawing from a picture: each shape of roof is drawn once from above, straight down on the piece (`homes_thatch.gd`; 256 by 256, in the colour's difference from its middle), all of them in one
  file (`shapes/thatch_sheets.res`, written with a full bake, gone on with by `only=`), and `thing.gdshaderinc` lays it on under `MOSSY` where a corner's UV says which. The ties, rods and ridge are kept as shapes, the stones of a wall and at its foot all but whole. The player's own pieces are always drawn whole (`build.gd`), never in their `.1` shapes.
  To see it: `GODOT="--fixed-fps 60" W=3440 H=1440 T=170 L=300 sh tools/run.sh ground=build bot=homes_far only=long1 dist=28,45 turn=35 out=C:/folder most=160` takes the house as pieces, near and far from one eye (`ways=near,far`, `clock=19.5`).
  **What they cost** (`bot=frames`, 3440 by 1440, old and new in turns twice, 2026-12-31, other builders' games on the same card): Brynjasmark 102 and 103 a second with the old houses, 109 and 105 with the new; Dagnysnes 91 and 67 (something else ran then) against 96 and 93. A house had 47,000 to 323,000 triangles then
  near and 9,000 to 45,000 far; the old longhouse had 650,000 and 106,000. Ready to play in 3.0 and 3.2 s with the old, 3.2 and 4.5 with the new. Home water as last laid that day (43 houses baked anew), the same way: the middle frame in Brynjasmark 9.2 and 9.5 ms before, 9.7 and 10.0 after; Dagnysnes 11.2 and 12.0, 11.8 and 11.6; the steading the same.
  **With straw and sod whole** (the same day, old and new shapes swapped in one game before the same still eye, twelve turns): Saltvik 9.8 and 10.1 ms on the card, Brynjasmark no difference that shows; 18.1 and 18.2, 18.4 and 19.1 million triangles in the picture; 628 and 733 MB of shapes on the card; the time until home water is ready no longer than before.
  The files are packed by the engine in pieces of 4 kB. Corners shared and coarser colours would save a tenth on disk, short numbers for place and normal (`ARRAY_FLAG_COMPRESS_ATTRIBUTES`) a fifth on the card; half would need a loader of our own. None is taken.
- **One sees into a house by its doors, its windows and its smoke hole alone** (since 2026-12-31, when Robin saw a hole beside a red door): `LIGHT=1 GODOT="--headless" T=600 sh tools/run.sh ground=build bot=homes_holes most=550` looks from rings of eyes round each house (a crouching man's height, a man's, 4, 9 and 14 m up, near the walls and in the porch) at places in every room, through the shape as it is baked, and raises a fault for any other way in wider than 10 cm (mine; narrower ones it tells with `chinks=1`; `out=` two pictures of each hole). **`made=1` lays and bakes each out of its plan first and writes nothing: before a bake of them all.** What it found is mended by rule in `homes_plan.gd`: the point of a gable six metres wide goes up under its ridge, and over a hip a small gable stands on the hip's edge (`_ends`, `_closes`); an aisle's end is closed where a porch stands before it; no aisle and no lean-to goes on to a whole hip, where its straw stood out over it like a board (`_past_a_hip` raises an error for a plan that would; `view=gables` shows every house from its four corners above).
- **Tests:** **`bot=homes_ways`** walks from each village's middle to every bed and door and counts how much of each floor is walked on (`all=1` draws every house in letters, `water=south`); `plans=1` with `homes_make` says which houses would stand otherwise within than they are written, so that no more than those are built again (`plans=floor` draws where one comes); `rows=1` writes the rows alone (doors, walls, what stops one, what stands within) and leaves the shapes, where nothing one sees has changed. `bot=world`, `bot=footing`, `bot=door_look all=1 only=none`, the parts `village back blot old` of `play1`. **`footing` and `door_look` raise faults since 2026-12-31** (before, "no faults" from them meant nothing, and the wares in every store, byre, smithy and boathouse hung 8 to 10 cm over the new boards without a word): `door_look opens=1` swings every leaf in the shapes as they are drawn and says which one meets something, which doorway is barred and which has no ground before it; a leaf that cuts a hand's breadth into its own frame is only told. Without `opens=1` it measures the light within as well (`all=1`; the 54 new doors of the south have 0.18 to 1 of the day a metre within, the middle one 0.31, as the older ones have). `bot=world` counts the fires at home and looks for the floor a metre inside each door: where the houses change, so may the count.
- **Lines of others this asks for:** `village.gd` (`_floors`: the old islands' earth under the houses is drawn at Old Aslak's yard only), `net.gd` (what is overhead, the wall over a door or a gable, is no wall to who finds his way: the way in ended a step inside the door; a bridge may lie 3.4 m over its water: Humleby's lies 2.75 m, and those across the brook never came home), `thing.gdshaderinc` (`MOSSY`), `buildings.py` (`of_kit`).
- **What the raids taught** (`raid_plays`, the same 42 raids before and after): a truss over a door has its post in the doorway (`cot2`); and a shelf as high as a screen was taken for one by whoever finds his way (`net.gd`, `_gaps`), so that he went out through the wall beside it: shelves are written 1.85 m high.
- **They burn in a raid** (`raid_fire.gd`, `_of_one_shape`; `raid_town only=fire`): a house in one shape has no pieces of thatch to take away, so the shapes' list says where the middle of each piece of its straw is (`straw`, written by `homes_make`, `rows=1` as well), the fire creeps from one to the next as before,
  and what has burnt is written in a small map of the place (512 points over 230 m) that the houses' material reads (`burnt`, `burnAt` in `thing.gdshaderinc`, `MOSSY`): the straw blackens, opens, and the house's own rafters and laths stand there black, the walls black under the eaves. Turf does not burn (`broad2`, `gable2`, `cot2`, `hut1`, `turf1`, `long4`, `store3`, the turfed byre and boathouse).
  The map is wiped as the next raid begins; from the first fire on the houses' shadow reads it too (`homeburnt`, put in the place of `homeshadow` by `raid_fire.gd`), so that the light falls in where the straw is gone.
- **Measured in the south, 2026-12-31** (3440 by 1440, the card shared, old and new in turn): Humleby 118 and 123 a second, Epleton 110 and 114, Tarwick 104 to 110 and 95 to 109, Havrestad 115 and 121, Alderholt 110 and 122. Every bed and door of the four villages reached (`homes_ways only=`), 42 raids (seed 7) with nobody held longer than two seconds,
  what is brought home as before.
- **Known:**
  - Eyvind and the seat log (for Howard, who mends the middles): once in seven runs of `bot=world` Eyvind brushed the log to sit on by the great fire of Brynjasmark, from (373.9, 105.6) to (375.8, 105.3), by two centimetres.
  - The bark under the sod and the far shapes were judged on seven kinds, the others only as they stand in their villages.

## Old Aslak's yard

Robin, 2026-12-30: "its better that guy lives around a house that is obvious 'Ship builder person'". How it looks and where it lies is mine (Stuart), nothing Checked.

- **Where:** on the little point at 351, 50, nine metres from where he comes ashore for Brynjasmark; the path from the landing goes through it, past the shed's corner and up the bank to the village's way.
- **Made twice over.** The ground, the house (14 by 6 m at 348, 59.5: his room in the west, an open shed in the east), the path, the hearth, the bed and the tar's fire are the world's: `tools/world/aslak.py`, called by `tidy.py`, so
  after a change there `sh tools/world/world.sh`. The rest is set in code at the start (`aslaks_yard.gd`): a small karve on a slip (`Vessel`, laid to 3.30: keel, ribs, her sides half up), shores and blocks, the pine on trestles, boards laid up to dry,
  the tar pot, a sail out in the wind, nets, his table with sailcloth, rope and rivets, a boat in for mending, tools, the things of his room.
- **His day** (`AslaksYard.picks`, asked by `Folk._pick`): by day at one of four places of it (`ROUNDS`: behind his table, at the log with the adze, at her side and at his bench with the mallet), under the roof when it rains; every
  other evening by the tar, the other by the village's fire; at night in his own bed. Posts, feasts and the rite go before it as for all. His staff is away while he works.
- **A house for one alone:** a lot with `only` is given to nobody but him whose `home` in `Folk.WHO` is its name; nobody else sits, sleeps or stands about in it. A lot with `earth` has a trodden floor at home too.
- **`AslaksYard.at()`** where he stands to deal, **`near(p)`** whether a place is at the yard, `seen()`, `signs()` for the maps: a ship in a disc, as the shops of chapter 2, once he has been within 26 m (`S.seen.aslaks_yard`).
- **Trying it:** `GODOT="--headless --fixed-fps 60" T=300 sh tools/run.sh bot=aslaks_yard most=280`.

## The high places, and what is seen from them

Robin, 2026-12-29: "for every island, that there is a "highest spot" where you can look from (not always gonna be a mountain). But it should only discover the island, not everything around. There should also be points of interests you
see from those places ... Dont overdo it tho." Everything else here is mine.

- **Which islands:** every one with land of its own in the data (`home.lands`): eleven at home, six in the south, four in the north. Skerries and the trial water have none.
- **Where:** `python tools/world/heights.py home|south|north|all` (20 seconds a water; `world.sh` and `water.sh` run it last) reckons it from the land: a spot he can walk to from a shore, level enough to stand on, outside houses, yards, fields and
  village greens, by height, by how much of the round lies open and by how much is seen from there. Up to six trees that stood in the way were felled long ago (stumps stand there; never an elm or an old pine). It writes `heights.json` beside
  each water's data: `high` (the places, with the way up) and `sights`. `PLACES` in the tool says what marks each and may hold a place to one spot; `EXTRA` the sights that are no village.
- **What marks them** (`heights.gd`, `_mark`): a cairn, a flat stone, a raised stone, a pole wedged up for those at sea, poles leant together as a beacon never lit, a low wall against the wind with a log behind it, a bench below the castle; the great
  cairns on the mountain and on Kirkey stood there already; on Kaldey a tall one, with seven small ones that show the way up over the snow. A faint path leads up only where one is trodden close by.
- **He comes up there** (within 4 m, on his feet, nobody hunting him, no raid awake; no key): `UiChart.reveal` lays that island whole on his map and the small map, and nothing of any other. The map's lettering says its name if it has not been
  said, with a line of two or three things one sees and which way; else the line alone. `Snd.say("vista")`. The camera does nothing. `Play.S.high["home.3"]`, once an island; the mountain sets `c1.look` as before, which the small
  quest asks for, and a game from before with `c1.look` has the mountain in it.
- **What he rests his eyes on** for 1.3 seconds from up there gets a question mark on the map, as a villager's word leaves one: two from a place at the most, never a boat or a mountain, gone when he has been there.
- **The mountain no longer shows the islands round** nor sets their clues. Tangholm, Saltvik and the elm island are found as before by what people say (`Ch1.CLUES`), and now by the smoke one sees.
- **No two smokes are alike** (Robin, 2026-12-31: "They all look the same coming from the houses"; "there needs to be some variation"). `Flame.smoke` gives each fire one chance, and `smoke.gdshaderinc` makes all of it out of that: 17 to 42 m high, how fast it rises, how broad, how it leans and winds, blue
  and thin of dry wood, pale of damp, brown of turf, let out evenly or in clouds, stoked and dying down over minutes; what a puff is like is settled as it leaves the roof and goes up with it. How fast it rises never goes by the wind (after an hour of play a gust would throw every puff elsewhere). `Flame._busy`: more hearths are
  kept up about half past seven and from five to nine of an evening, the least of them never under half. The column of a village from another island (`plume.gdshader`) is made in the same way. `bot=smoke_look`.
- **What is seen** (`sights.gd`), all of it there when he comes to it: the smoke of every village as one column 74 m tall (`plume.gdshader`, melts into the smoke of its hearths between 430 and 230 m), its fires and lamps as points of light by
  night (`afar.gdshader`; in the north `cold.gd` has them already), the castle's towers from every island of the south (`Things`, drawn to 1700 m), the mountain, the burnt house on Ulfarstad, the fire on Vrakey; and made for this: a charcoal burner's clamp on Furuholm
  (the old pines' island), a fishing camp with a fire on Hvalsey, and four small boats with two men each, that fish in a ring with a slack sail by day and lie with a fire in the bow by night, wait when he comes alongside, and are gone when the sea freezes.
- **What it costs:** nothing one can measure on the card (3440 by 1440, with and without turn about: 7.4 ms and 7.4), 0.06 ms of our own code.
- **Trying it:** `T=110 sh tools/run.sh [water=south] bot=heights_test most=105 out=C:/folder [l=0,3] [only=walk|once|saved|cost] [pic=1]`.

## What the game calls

- `Things.thing(n, i)`, `show_thing`, `move_thing`, `hide(q)`, `shift(q, x, z)`, `put(n, x, z, {y, ry, s, r, top, c})`, `one(n)` (a node of its own), `near(x, z)` (what is solid),
  `walls_near`, `slab_at(x, z, y)`, `grow_near(x, z, r)`, `add_grow`, `box(n)`, `cover(pieces)`; lists `grow, benches, tables, beds, chests, fire, marks, movers`.
- `Land.height, coast, normal, fresh` (a lake's height or null), `worn, kind_at, land_at, paint(x, z, r, kind), tread, painted, paint_back`.
- `Houses.mended(i, on)`, `roofed(on)`, `mend_all(on)`, `room_at`, `roof_over(x, z, y)`, `between` (a wall between two places).
- `Village.places, place_at(x, z, m), free_spot(x, z), is_free, fires, beds, seats, doors`; `Folk.list, by_name, near(p), of(place), put(name, x, z, yaw), send, release`.
- Small things in a room with a whole roof are drawn no farther than 52 m off (`Things.INDOORS`, 2026-12-31; mine): in the city the furniture behind the walls had cost half a millisecond.
- `Lights.source(at, strength, reach, colour, by day)` and `drop`; `Lights.at(x, z)` how lit a place is.
- `Cave.MOUTH, inside(), enter(), leave(), what(add, p), path(), hogni(), oak(), rock(x, y, z), reach`.

## What it costs (3440 by 1440, other builders' games on the same card)

A village 144 frames a second, the river 133, the wood 117, the cave 136 to 149, the steading 8.2 to 9 ms a frame mended and 8.1 to 8.5 burnt. The people 0.85 ms
of the processor at Brynjasmark, half or less elsewhere. Ready to play in 1.2 to 2.1 s.

## Trying it

- `sh tools/run.sh bot=world only=things|ground|houses|village|light|folk|steading` checks by numbers; `sh tools/play.sh play1 village|cave|isles <folder>` plays it.
- The cave: `sh tools/run.sh bot=cave_beasts out=<folder> [only=stands,frog,rat,beetles,moths,fish,bats,webs]` (does all that is laid stand on its floor; each small beast brought out and watched); `bot=cave_vermin_test` the spiders, centipedes and bats;
  `bot=cave_walk [from=14 to=22] [wolves=1] [pics=1]` the way from point to point and where he is held up;
  `W=3440 H=1440 T=90 sh tools/run.sh bot=cave_cost most=85 dress=1 only=fore,pool,oak` (the card, with and without what is laid, turn about so that it holds on a busy card).
- `sh tools/run.sh bot=eyes out=<folder> at="name:hour:x,z[,eye]:look x,look z[,height]; name:hour:@Dagny/weave:0.5; name:hour:isle,3,220; name:hour:cave,x,z,height:x,z,height"`
  takes pictures (`game/tests/eyes.gd`); `mended=1` with Arnor's house and the steading whole (`mended=house` only his), `pace=1` with what a frame takes. Further forms: `name:hour:his,x,z:look x,look z[:torch]`
  as the player sees it (in the cave `his,cave,x,z`), `name:hour:beside,cliff_1,19[,metres]` a thing from below, `name:hour:air,x,y,z:x,y,z` from any point.
- `LIGHT=1 GODOT="--headless" sh tools/run.sh bot=footing n=25` what hangs over the ground; `bot=door_look opens=1` what a door opens into.
- `bot=tops_test` what he can stand on; `bot=critters_test [only=crab,walk,winter,cost]` the small beasts, each in its place and hour, what he meets in 90 seconds and what they cost; `bot=pets_test [only=stranger,pat,follow,cats,swing,night,cost] [place=0]`.

## Not there yet

- Those who fork hay (at a trough or a haystack) do it with empty hands: there is no hayfork to hold (Murray, AD the fork, Keith its hold).
- The byres stand empty: no cow comes home to her stall. What lies in the stores cannot be taken or looked into.
- The bedposts in the halls have living yellow eyes (Murray, AD).
- Villages have no houses that change, no children, no beasts driven home at night.
