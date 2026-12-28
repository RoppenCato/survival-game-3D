# Home water: the things, the ground, the houses, the villages, their people, the light by night and the cave

Bruce (builder), for Angus, GD, 2026-12-28. After the browser version's `things.js`, `lands.js`, `land.js`, `houses.js`, `indoors.js`, `village.js`,
`folk.js`, `light.js`, `cave.js`. Where everything stands was laid out there and is exported (`docs/building-in-godot.md`, "The data of home water"); here is
what draws it and what lives. Robin has not judged any of it yet; every number is a first setting.

## Who is who

| Script | What |
| --- | --- |
| `things.gd` (Things) | the 48,000 things of the eleven islands, seven thousand trees among them; what stops a man; floors; what can be gathered |
| `land.gd` (Land) | the ground of every island: height, shore, lakes, trodden paths, the player's own painting of it |
| `houses.gd` (Houses) | the steading: Arnor's five gaps, and the other houses whole again (X1); the rooms and roofs of all houses |
| `indoors.gd` (Indoors) | what the exported insides lacked: the two boathouses, the hangings in the one house of logs |
| `village.gd` (Village) | the six places: doors, hearths, smoke, light through the smoke hole, lanterns, boats at the jetties |
| `flame.gd` | a flame |
| `folk.gd` (Folk) | the people and their day |
| `lights.gd` (Lights) | which few fires and lamps are real lights just now |
| `cave.gd` (Cave), `cave_life.gd` | the cave under the mountain; its water, mist, bats, drops |

## How they work

- **Things.** A thing is `[name, number]`; its row in `raw` is sixteen floats. The world lies in squares; what is near the eye gets instances of its own
  (near shape, further shape, shadow), made a few a frame, shapes loaded in threads; far trees and rocks are MultiMeshes by square. At the start stones
  are sunk into steep sides, fallen trees and driftwood laid along the slope (`_lay_down`), three drying racks set beside their jetty.
- **Ground.** The shaders read one island at a time (`Land.now`, changed out at sea by where the eye is). `height`, `coast`, `worn`, `land_at` remember what
  they found last: **not from a worker thread**, there `high_on(isle, ...)`.
- **The steading mended (Robin, 2026-11-10).** Once `Play.S.seen.landed` is set, he is over 180 m away and not looking (or over 620 m), and he has built nothing in the
  hall's place, `Houses.mend_all(true)`: walls, thatch, fence, a hall with a hearth, beds and hangings; the scorch marks go. Kept as `Play.S.seen.steading`.
- **People.** Each has spots for each hour (work at the loom, quern, well, rack, stall; the table; the fire; the jetty; bed) out of what stands in his
  village (`WORK`). They come to life within 190 m, walk by a net round walls and things, turn to him when he is near, sit, talk in pairs, go in from
  rain and at night. `Man.worker` (Keith) moves them. Named: Hallveig, Old Aslak, Jorunn, Gamli, Eadric. Vigdis, Mundi and Nanna at Torstensdal are placeholders (`LORE?`).
- **Light.** Under a roof the shaders read a small map of daylight round the hero (`roomAt`): what runs in through doors, windows and gaps, stopped by
  walls, his own houses too. A `Source` (any fire or lamp) costs nothing; the nearest nine become real lamps, the two nearest throw shadows. `lampAt`
  (`common.gdshaderinc`) gives the warm fall-off, no glow. **A lamp with shadows draws every caster in its reach six times:** keep what stands round a hearth small and in several
  meshes; the mended hall as one mesh cost 25 ms, split and with a plain shape for the shadow 8.
- **A moored boat has a lid** (`Village._lid`, `boat_lid.gdshader`): it writes only depth, before the sea, so no water stands in her. The player's own is
  kept dry by the sea's shader (`Sea.hull`), which knows one boat.
- **The loom does not thin out** when the eye is near, as other things do (`STAYS` in `thing.gdshaderinc`): from the front the weavers wove the air.
- **The cave** lies at `Cave.AT` (2700, 60, 0), carved out of a grid of rock (`tools/export/cave.sh`; holes one to three cells wide are closed there). Its own
  light in the shaders is `uCv...`; `Cave.shade` dims the sky's for all others while he is inside. Six wolves, one or two at a time (a dead one is replaced after four days), Hogni sitting by the oak's roots with the adze,
  a pool, a fall, mushrooms. No minimap of its own.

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
  takes pictures (`game/tests/eyes.gd`); `mended=1` with the steading whole, `pace=1` with what a frame takes.

## Not there yet

- Arnor says nothing of having mended the houses (Lorne, LD). The runes' words in the cave are placeholders (`LORE?`).
- The minimap in the cave shows the island above (Clark).
- Plants on the mountain's cliffs and a few stones hang out over the edge; one stone stands out by the cave's mouth.
- The smithy, the byres and the stores hold little: a forge, a trough, crates.
- Villages have no houses that change, no children, no beasts driven home at night.
