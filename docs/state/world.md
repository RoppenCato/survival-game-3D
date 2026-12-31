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

`sh tools/world/world.sh` (half a minute) makes the whole of home water anew out of `assets/world/` (the lands as they were taken over; since 2026-12-28 the source of every island, changed only by these scripts) and lays it in `game/data/`; its last step is `settle.sh`.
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
- **Nothing hangs over an edge.** `sh tools/run.sh bot=footing n=25 [kind=juniper]` holds the foot of every thing out of doors against the ground on eight sides and lists what hangs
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
- **The mountain's cloud** (`cap.gd`): 64 soft sheets going slowly round it at 84 to 110 m, on about half the mornings until the sun is up, and as long as rain, snow or mist lasts. `cap=1` on any run shows it.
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

Robin, 2026-12-31: "Go update all the villages/cities/castles to have much nicer houses and places. So that they can be generated well with new worlds also." How it is done is mine (Earl), nothing Checked. **So far two of them stand, both in Brynjasmark**: a weaver's
longhouse at 352, 79 and a fisher's log house with a wing at 382, 73. All other houses are still the old lists of parts (`assets/world/houses.json.gz`).

- **They are built of the player's own pieces by the player's own rules**, so that what is bettered in the building is bettered in the villages when the houses are made anew. A plan comes out of a kind, a craft, a rank (0 poor, 1 plain, 2 rich) and a seed;
  it is laid with `Build` on the building ground, furnished by craft and written out.
  - `game/tests/homes_plan.gd`: how masses, aisles, lean-tos, roofs, gables, frames and trusses are laid. `homes_kinds.gd`: the kinds themselves and their colours, which are laid over those of `shades.gd` and never in place of them. `homes_inside.gd`: hearth,
    beds, table, chests, what hangs and what each craft has. `homes_make.gd`: lays, looks, bakes, writes. `homes_bake.gd`: thins the shapes and takes away what nobody can see.
  - Horns and red carved boards are only on one gable a house, and only if its kind names it (`proud`): the hall and one or two proud houses a village. All other boards, on small roofs and porches always, are plain wood (`Bake.plain`; Angus, after three who judged blind: `docs/testing/builds-judged.md`).
- **What is written:** `assets/models/home_buildings.json`, a row a house in the kits' format (`tools/world/buildings.py`, `of_kit`), and `home_shapes.json` with the shapes. For whoever sets things round a house:
  `size` (its box), `reach` (with the eaves and its top: x0, z0, x1, z1, top), `doors` (`at`, `yaw`; the main one first), `what` (the craft), `kind`, `rank`, `south`, `foot` (stones along its walls), and `free`: the lengths of wall that something may stand against from outside,
  [x0, z0, x1, z1, the way it looks, how high it is free over the floor]. All in the house's own axes, its door to the south (+z).
- **Setting them down:** at home `tools/world/homes.py`, last in `make.py`: `LOTS` says which old house gives way to which new one. The old one's parts, walls and furniture go, the lot's number stays, for people, beds, quests and `indoors.gd` know it by that;
  under its floors the ground is bare and grows no grass, before them half a metre is trodden. In a made water: `p.house('homes_long1', x, z)`.
- **How they are drawn: near as the pieces, far as one shape.** Within 38 m of its middle a house is rows of baked pieces (`home_<hash>`: thinned, already cut and leant, one for each colour a piece has, shared by all houses); over the last 5 m it melts into one shape for afar (`homes_<id>`), which
  throws its shadow at every distance. All pieces of a house melt by the distance to the house's middle, not their own: a row's last number under nought holds where that lies (`Things.heart_of`).

| | near, triangles | far | rows |
| --- | --- | --- | --- |
| The old longhouse, its parts alone | 645,000 to 657,000 | 106,000 | |
| The old house | 422,000 to 517,000 | | |
| The player's own pieces for the new longhouse | about 1,000,000 | | |
| The new longhouse | 280,000 | 34,000 | 262 |
| The new house | 246,000 | 33,000 | 238 |

  The other way, each house one merged shape near too, was reckoned and not made: about 3 MB more a house, against 4.0 MB for these two together with all their pieces (105 shapes for the first, 56 more for the second, so each further one adds less). `game/shapes` is about 310 MB in all.

  **What they cost** (3440 by 1440, the card shared with other builders' games, old and new data in turn): running and looking round by the two houses (`bot=frames`, the tenth of the frames that took the card least, four turns) 7.9 to 8.1 ms with the old, 8.4 to 8.7 with the
  new by the longhouse; 8.5 to 8.9 and 9.1 by the log house: **6 and 8% more, though there are less than half the triangles**. Standing still it is 0.2 to 0.4 ms. What it goes to is not found: the pieces, the far shapes, the smoke, the light through the smoke holes and the windows, each taken
  away by itself, gave nothing one can measure. It wants to be found before every house is one of these. Ready to play in 3.9 to 4.0 s; with the old 3.4 to 4.5.
- **Making them:** `GODOT="--fixed-fps 60" T=280 L=400 sh tools/run.sh ground=build bot=homes_make out=C:/folder most=260 view=none bake=write [only=long1,house1]` (about 45 seconds a house, most of it the far shape), then `python tools/world/homes.py shapes`, then
  `sh tools/world/world.sh`. Looking at one before that: the same with `W=3440 H=1440 view=round,near,in,top`, `bake=far` for how it is seen from afar.
- **Tests:** `bot=world`, `bot=footing`, `bot=door_look all=1 only=none`, the parts `village back blot old` of `play1`. `bot=world` counts the fires at home and looks for the floor a metre inside each door: where the houses change, so may the count.
- **Known:** clay walls still have slanting timbers inside and on the gables, as the player's own piece has them, and are to have upright ones and rails only. The houses in the world do not follow a change in `shades.gd` or in a piece until they are made anew.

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
- `sh tools/run.sh bot=footing n=25` what hangs over the ground.
- `bot=tops_test` what he can stand on; `bot=critters_test [only=crab,walk,winter,cost]` the small beasts, each in its place and hour, what he meets in 90 seconds and what they cost; `bot=pets_test [only=stranger,pat,follow,cats,swing,night,cost] [place=0]`.

## Not there yet

- Those who fork hay (at a trough or a haystack) do it with empty hands: there is no hayfork to hold (Murray, AD the fork, Keith its hold).
- The byres stand empty: no cow comes home to her stall. What lies in the stores cannot be taken or looked into.
- The bedposts in the halls have living yellow eyes (Murray, AD).
- Villages have no houses that change, no children, no beasts driven home at night.
