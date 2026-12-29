# The north: Trollebotn, Kaldey and Skuggaby

Chapter 2's northern water, part F of `docs/chapter-2-list.md`. **Nothing here is Checked.** How a water is made at all: `docs/state/waters.md`; the town's pieces: `docs/state/models.md`, "The cold land"; the trolls: Stan's.
Robin's measure (2026-11-30): a "cozy romantic winter village", "a long blue dusk by day, warm windows, snow; never grim", and "Remember is has to be practical to walk around also, and work as a city". Every number is mine.

## How it is made

`sh tools/world/water.sh north` lays it into `game/data/north` (about a minute). Never edit that folder.

| File | What |
| --- | --- |
| `tools/world/north.py` | the land: Kaldey (960 by 704 m, Hetta 200 m high), Skuggafjord, Rimfonn, where the poles, the hut and the hill are |
| `tools/world/north_town.py` | the town: three lanes on terraces, which house stands where, how the terrace walls bend |
| `tools/world/north_lay.py` | all that stands on it, the small islands, the marks, the great shade of the fells |
| `tools/world/north_hall.py` | the Warm Hall's things in two sizes, and the copper in the Red Hall |
| `assets/world/cave_north.json` | the cave, the Stair; carved by `tools/world/cave.sh` |

- **A house in a row goes along its lane until its door is clear of the roof's posts** (`CLEAR`), and no two houses stand in each other.
- **The sea never freezes there, lakes do** (`sea_ice`). Ice takes twelve seconds to come after the world is set up: pictures with `looks=` are taken before that and show open water. Take them with `play="tp x,z; wait 16; snap name"`.
- **The great shade** (`cold.gd`, `inSun` in the shaders): the engine's own shadows end 120 m from the eye, so where the fells keep the sun away is reckoned beforehand, for forty hours of the day.
- **Lamps burn by day too** (`lamps` in `water.json`), and in the north's cave as at night. Home water's lamps are as they were.
- **In the north's cave every great stone gives copper ore** instead of stone (`gather.gd`, `quarry.gd`).

## Marks (`water.json`, `{key: [x, z, how near, 1 if in the cave]}`)

`vardey.cairn` the lone cairn, 1.7 m high; `warmhall` before a man's log by the great fire; `tussar` where the trolls' family is to sit; `oddny.floor` free floor by her stall; `thurs` where the hill lies by day. **`thurs` has a nearness of 0
on purpose:** `ch2.gd` counts `seen:<key>` for every mark he comes near, and `seen:thurs` opens a quest and makes Hervor willing. Only the troll himself, awake, is to give it.

## The Stair (`game/src/stair.gd`, a `Cave`)

Warm Hall, Red Hall, Ice Hall, the lodger's hall, the crawlers' lair, the gallery, the Third Stair with its ledge over the abyss, and the trolls' own stair back up to a door barred from the hall. In the Ice Hall one may call out and is answered.
Who holds it is set out by `HELD` as soon as `Beasts` knows the kinds.

## Not there yet

- The trolls: nobody lives in the Warm Hall, nothing waits further down, nothing walks in the abyss, the hill does not get up.
- Hrafn by the wreck; the seals, hares, reindeer; breath, rime and tracks in the snow.
- Never looked at: the northern lights, snowfall. Never measured: how many frames a second. Never played: the way there by ship, and all the lanes on foot.
