# Home water: the things, the ground, the houses, the villages, their people, the light by night and the cave

Bruce (builder), for Angus, GD, 2026-12-28. After the browser version's `things.js`, `lands.js`, `land.js`, `houses.js`, `indoors.js`, `village.js`,
`folk.js`, `light.js`, `cave.js`. Where everything stands was laid out there and is exported (`docs/building-in-godot.md`, "The data of home water"), except the big island's
mountain and the starter island, which are shaped here ("How the land is made"); here is what draws it and what lives. Robin has not judged any of it yet; every number is a first setting.

## Who is who

| Script | What |
| --- | --- |
| `things.gd` (Things) | the 48,000 things of the eleven islands, seven thousand trees among them; what stops a man; floors; what can be gathered |
| `land.gd` (Land) | the ground of every island: height, shore, lakes, trodden paths, the player's own painting of it |
| `houses.gd` (Houses) | the steading: Arnor's five gaps, and the other houses whole again (X1); the rooms and roofs of all houses |
| `indoors.gd` (Indoors) | what the exported insides lacked: the smithy, the byres, the stores (`HOLDS`, `SMITHY`), the two boathouses, the hangings in the one house of logs |
| `village.gd` (Village) | the six places: doors, hearths, smoke, light through the smoke hole, lanterns, boats at the jetties |
| `flame.gd` | a flame |
| `folk.gd` (Folk) | the people and their day |
| `lights.gd` (Lights) | which few fires, lamps and lit windows are real lights just now |
| `cave.gd` (Cave), `cave_life.gd`, `cave_deep.gd` | the cave under the mountain; its water, mist, bats, drops; the rope bridge, the black water, what draws back |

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
| `tools/world/make.py` | runs them and writes all, the coarse map of the sea with it |

**The starter island is flat** (Robin, 2026-12-28: "too many hills. It kinda looks like 'hilly island'. It needs to be more flat"): one hill to look out from (the knoll), one crag by the bog, open ground with low swells else.
Its highest point is 13 m (it was 26), and 7 % of the ground is steeper than 15 degrees (46 %). The numbers are `KNOLL`, `SWELL` and `HILLS` in `start.py`. The wood between the wreck and the farm hides the one from the other now, not a ridge.

`home.lands[1].climb` is the mountain's path, `.look` its top (`Ch1.LOOKOUT`); `home.lands[0].way` the way from the wreck, `.wake` where he wakes. `Play.ISLE` counts up when land under a save moves:
`Play._moved` then stands him, his boat and what lies about where there is ground or water. Pieces he had built on ground that is another now are left where they were.

**Lakes lie still** (Robin, 2026-12-28: "That wouldnt happen in a lake"). A hollow that went under the sea's level had the sea's own water in it, waves and foam and all. `ponds()` finds every such hollow
that is cut off from the sea, fills its floor up and gives it a pond of its own (`land.water`, kind `lake`; `fresh.gdshader`: small ripples with the wind, no swell, no foam).
**They are deep enough to swim in** (Robin, the same day: "when going into a lake i dont sem to be swimming, i just walk in it"): the ponds were 0.4 to 0.9 m deep, and in a lake that lies high up he walked on the bottom. `beds()` gives every lake a
shallow edge of half a metre and a floor that falls to 2.4 m; the reeds stand in the shallows. `Sea.over(x, z, ground)` is the water over a place, a lake's, the river's or the sea's. `bot=lakes` measures them all and swims across.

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
  They go through the middle of a doorway (`Net._through_the_middle`), and a weaver stands just so far from her loom (`AT_THE_LOOM`).
- **Light.** Under a roof the shaders read a small map of daylight round the hero (`roomAt`): what runs in through doors, windows and gaps, stopped by
  walls, his own houses too. A `Source` (any fire or lamp) costs nothing; the nearest nine become real lamps, the two nearest throw shadows. `lampAt`
  (`common.gdshaderinc`) gives the warm fall-off, no glow. **A lamp with shadows draws every caster in its reach six times:** keep what stands round a hearth small and in several
  meshes; the mended hall as one mesh cost 25 ms, split and with a plain shape for the shadow 8.
- **Arnor's house** once mended: a torch on the wall and a lantern on its post from half past five to nine in the morning (`Village._brand`), daylight in at the open door (`Lights._day`, a source that does not
  flicker), bare earth under its boards (`Land.floored`).
- **A moored boat has a lid** (`Village._lid`, `boat_lid.gdshader`): it writes only depth, before the sea, so no water stands in her. The player's own is
  kept dry by the sea's shader (`Sea.hull`), which knows one boat.
- **The loom does not thin out** when the eye is near, as other things do (`STAYS` in `thing.gdshaderinc`): from the front the weavers wove the air.
- **The cave** (made anew 2026-12-28, for Robin: "the cave didnt feel big and scary"; the lay-out and the numbers are mine) lies at `Cave.AT` (2700, 42, 0). It is a list of halls, ways, holes and
  things in `assets/world/cave.json`; **`sh tools/world/cave.sh`** carves, lights and packs it into `game/data/cave.res` in half a minute (`cave.js` with `cave_rock.js` and `cave_dress.js`, then
  `tools/export/cave.gd`; it says how long, narrow and high all came out, and a `!` for a point of the way with no floor).
  - **The way:** 299 m, 103 s at a run (131 m before): the way in, a crack, a hall under a hole in the roof (one wolf), a second crack, the great hall of pillars about the pool (two) with the old bed off
    it (one), a low way, **the deep** (68 by 39 m, 32 high) with the fall and the rope bridge over the abyss (two beyond), a last long crack, and the oak's hall in full day with Hogni against its wall.
    41 m of it he goes bent (`Cave.low`: a roof under 1.9 m; at the least 1.4 high, 1.16 wide): 1.7 m/s, no leap, no dash. Elsewhere he runs at 0.78 of his pace (`Cave.PACE`).
  - **The bridge** (`cave_deep.gd`): 22 m, old, holds always; its boards are a floor in `Cave.height` (`deck`), its ropes are walls he can only leap over. **Over the edge** he falls 25 m into black water
    unhurt (mine: no punishment), the torch goes out, and from the shore under the shaft of day a way of 66 m winds up to the ledge he came from (32 s). The black water lies at the sea's own height, so he swims in
    it as anywhere (`Sea.level` is 0 there). While he is down there the bridge is no floor of his (`_under_it`); others ask `Cave.stands`. Wolves do not go over the lip (`Beasts.keep_off`).
  - **Dark:** the torch reaches 15 m (26 before), what the rock gives back without it is a fifth of what it was (`underLight`), but about his feet he always sees. The eye is nearer and lower (`View.UNDER`), and in a crack
    level behind him, swinging round where it turns.
  - **Something draws back:** three times on the way two eyes, 2.6 to 2.9 m over the floor, give his torch back from the edge of the dark, and go when he is within 13 m or after five seconds, with heavy steps.
    They do nothing else (mine, for Robin to judge). Claw marks over his reach, a naked footprint longer than an arm, thighbones as long as he is; a line each for the bed, the bones, the claws and the foot.
  - Its light in the shaders is `uCv...`; `cave_rock.gdshader`: the painted sheet of stone laid on near the eye, long stretches cool and grey, cracks as wide as they are meant to be in centimetres. `Cave.shade` dims the
    sky's for all others while he is inside. Six wolves, one or two at a time (a dead one is replaced after four days). At 3440 by 1440 120 to 175 frames a second, by the pool 103 to 116 (its mirror: 2.2 ms;
    rock far from it is left out by its layer, `Cave.ELSEWHERE`). Both maps show it as he walks it (`Cave.chart`), the abyss as nothing.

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
- `sh tools/run.sh bot=eyes out=<folder> at="name:hour:x,z[,eye]:look x,look z[,height]; name:hour:@Dagny/weave:0.5; name:hour:isle,3,220; name:hour:cave,x,z,height:x,z,height"`
  takes pictures (`game/tests/eyes.gd`); `mended=1` with Arnor's house and the steading whole (`mended=house` only his), `pace=1` with what a frame takes. Further forms: `name:hour:his,x,z:look x,look z[:torch]`
  as the player sees it (in the cave `his,cave,x,z`), `name:hour:beside,cliff_1,19[,metres]` a thing from below, `name:hour:air,x,y,z:x,y,z` from any point.
- `sh tools/run.sh bot=footing n=25` what hangs over the ground.

## Not there yet

- Those who fork hay (at a trough or a haystack) do it with empty hands: there is no hayfork to hold (Murray, AD the fork, Keith its hold).
- The byres stand empty: no cow comes home to her stall. What lies in the stores cannot be taken or looked into.
- The bedposts in the halls have living yellow eyes (Murray, AD).
- Villages have no houses that change, no children, no beasts driven home at night.
