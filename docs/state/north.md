# The north: Trollebotn, Kaldey and Skuggaby

Chapter 2's northern water, part F of `docs/chapter-2-list.md`. **Nothing here is Checked.** How a water is made at all: `docs/state/waters.md`; the town's pieces: `docs/state/models.md`, "The cold land"; the trolls: Stan's.
Robin's measure (2026-11-30): a "cozy romantic winter village", "a long blue dusk by day, warm windows, snow; never grim", and "Remember is has to be practical to walk around also, and work as a city". Every number is mine.

## How it is made

`sh tools/world/water.sh north` lays it into `game/data/north` (about a minute). Never edit that folder.

| File | What |
| --- | --- |
| `tools/world/north.py` | the land: Kaldey (960 by 704 m, Hetta 200 m high), Skuggafjord, Rimfonn, where the poles, the hut and the hill are |
| `tools/world/north_town.py` | the town: three lanes on terraces, which house stands where, how the terrace walls bend (they lean in 17 cm a metre: the ground is drawn in squares of a metre and stands in teeth through an upright one) |
| `tools/world/north_lay.py` | all that stands on it, the small islands, the marks, the great shade of the fells |
| `tools/world/north_hall.py` | the Warm Hall's things in two sizes, and the copper in the Red Hall |
| `assets/world/cave_north.json` | the cave, the Stair; carved by `tools/world/cave.sh` |

- **No chair stands behind a door** (`chairs(w)`, when all is laid): one did in nearly every small house, and who came in ran against it. A chair has no round solid, so a list of those does not show it; walk a house with `bot=qa_north only=town house="70,-4" times=25`.
- **A house in a row goes along its lane until its door is clear of the roof's posts** (`CLEAR`), and no two houses stand in each other.
- **The sea never freezes there, lakes do** (`sea_ice`). Ice takes twelve seconds to come after the world is set up: pictures with `looks=` are taken before that and show open water. Take them with `play="tp x,z; wait 16; snap name"`.
- **The great shade** (`cold.gd`, `inSun` in the shaders): the engine's own shadows end 120 m from the eye, so where the fells keep the sun away is reckoned beforehand, for forty hours of the day.
- **Lamps burn by day too** (`lamps` in `water.json`), and in the north's cave as at night. Home water's lamps are as they were. The daylight that falls in by a smoke hole is half of home's and bluer (`uDim` in `shaft.gdshader`, set by `village.gd`).
- **The west side of the long jetty is his berth:** nobody's boat lies there and it is dug 1.7 m deep, enough for a knarr. A new thing laid by the landing keeps off it (`bot=qa_north only=berth`).
- **A pole with a red rag** is `pole(isle, x, z, a, high)`: over Rimfonn to the hut, and on Kobbey's beach.
- **In the north's cave every great stone gives copper ore** instead of stone (`gather.gd`, `quarry.gd`).

## Marks (`water.json`, `{key: [x, z, how near, 1 if in the cave]}`)

`vrakey` the wreck, `vardey` the island with the cairn, `kobbey` the sealers' camp: at each he thinks something (`THOUGHTS` in `ch2.gd`); `vardey.cairn` the lone cairn, 1.7 m high; `warmhall` before a man's log by the great fire; `tussar` where the trolls' family is to sit; `oddny.floor` free floor by her stall; `thurs` where the hill lies by day. **`thurs` has a nearness of 0
on purpose:** `ch2.gd` counts `seen:<key>` for every mark he comes near, and `seen:thurs` opens a quest and makes Hervor willing. Only the troll himself, awake, is to give it.

## Kobbey

A sealers' camp on the east shore, by the ribs of a whale (mine; name and line `LORE?`): a boat laid up on trestles, wood stacked, two hides stretched, a burnt-out fire, a sledge, a pole with a red rag to be seen from the water. Its chest stands open to whoever comes next: three javelins,
fur gloves, two ropes, four smoked fish. A chest with something in it is a row of `w.v['chests']` with `'in': {thing: how many}` (`Play.chest`); what he takes out is gone.

## The Stair (`game/src/stair.gd`, a `Cave`)

Warm Hall, Red Hall, Ice Hall, the lodger's hall, the crawlers' lair, the gallery, the Third Stair with its ledge over the abyss (who lives down there: `docs/state/trolls.md`, "The very old one"), and the trolls' own stair back up to a door barred from the hall. In the Ice Hall one may call out and is answered. No hall there is open to the sky (Robin, 2026-12-30, of the caves: inside a mountain one knows there are no holes to the outside): the hole over the Ice Hall is closed, and the hall is seen by the light the ice gives back, which falls on the bare rock, the floor and the dripstone beside it (mine; `ice` in `cave_rock.gdshader` and `cave_prop.gdshaderinc`, `Stair.ice()`).
Who holds it stands in `HELD`: one brute, the lodger, in his hall (he comes only once); three crawlers, **one at a time** (Wayne, QA: three at once had him in 24 seconds): in the lair, at the way out of it, and beyond the gallery (back after four days; `bot=qa_stair only=one` counts who comes); one jutul in the gallery. Nobody waits above the lodger's hall: the first 87 m
from the mouth are safe, and the first dangers are heard long before (mine). **A lamp hangs by every way that goes up and none by a way down** (`UP` in `north_hall.py`): in the mouth of the stair in the Red Hall, the Ice Hall and the lodger's; in the Warm Hall by the dragon posts, where one goes out.
**The wrong way down, fought:** in the gear a start in chapter 2 gives, as Wayne fights (`bot=lair`, 48 rounds, 2026-12-29): down into the lair with the lodger in his hall, 17 of 24 stood, the crawler dead after 29 to 48 s with 22 to 100 health left and a drink at the most, or he after 29 to 45 s; run past the lodger, who follows to the mouth of the crack and no further, 15 of 24. With the shield up 14 of 16; with a lit torch, which takes the shield's hand, 18 of 32.

**The tussar live in the Warm Hall** (`Trolls.person`): Grastein in the old one's seat, Stokk on his log, Mosa at her pot, Kvist to and fro. They are rows in the place's people like anybody (`p.folk('stokk', troll='stokk', at=..., sits=True)` in
`north_lay.py`). Whoever's `at` or `beat` lies under the rock, or whose row says `apart: true`, is made a place of his own in `folk.gd` (`_alone`): there is no net of ways there, so he keeps to his place, or walks straight between the places of his `beat`, which must have nothing between them. **Hrafn** sits so by the wreck on Vrakey until he joins (`Hird.STANDS`). Skuli and Hervor live in the town; Skuli asks what noon is like before he asks to come along (`ch2.gd`).

## The hill of Rimfonn

`thurs` in `water.json`: first where he lies by day, then his round by night over open snow (`Cold._thurs`). Dead, he does not come back.

## The cold, and the light of its nights

- **Seen, never a loss** (`game/src/rime.gd`, only where `snow` in `water.json` is over a half; every number mine): breath out of every mouth near him, his, the folk's and the beasts', quicker when he runs, none in a house or by the tussar's
  fire; tracks of whoever goes in the snow, the thurs's longer than an arm, that lie four minutes and fill four times as fast while it snows; out on the open snow, where nobody has trodden (`Rime.deep`), he sinks to the ankle and the marks
  become a furrow, and it slows him not at all; snow on head and shoulders and in his beard after half a minute out in falling snow, gone soon indoors. A mark or a breath is set down once and its shader does the rest.
- **The gift for warm clothes is the gear's** (`Garb.eased`): dressed for it he gets his breath back up to a quarter sooner. Nothing is taken from him who is not. Hot food gives there what it gives everywhere.
- **At night the snow gives light back** (`SNOWLIT` in `sky.gd`; Angus, GD: by about a third): the ground is half as light again as it was, so that he and the thurs stand as shapes against it; the sky keeps its dark. Only in the north.
- **The northern lights** (`aurora.gd`) hang behind the fells, not before them, and colour the snow faintly. Not every hearth smokes at the same time (`thin` in `north_lay.py`). No moss there: snow lies on the ledges of the rock instead.

- **Folk are dressed for it** (`_warm` in `folk.gd`; who wears what is mine): coats of reindeer, cloaks of heavy wool, hoods, bound legs, boots with the fur inside. Every third goes bare-headed, and whoever stands by a fire, so that there are
  faces to see. `bot=north_folk` sets them all in a row.
- **The sea bites whoever swims in it**, as on home water in winter (Robin, 2026-11-10: "the winter water keeps biting"), less the warmer he is dressed.

## Drift ice (`game/src/floes.gd`)

A hundred and sixty loose plates (`floes` in `water.json`, laid by `floes(w)` in `north_lay.py`): thick by the wreck and in the fjord's mouth, a few far up it, none within 80 m of the landing. They ride the very swell that is drawn, go round a little by
themselves, and **give way to a hull**: no ship is stopped or hurt. He swims up to one and hauls himself out on it; it dips under him, and holds him however far out it lies (otherwise the water carries home whoever is more than eleven metres out).

## What lives there

Sixteen reindeer (a body of their own since 2026-12-29, `reindeer.glb`, `Beasts._reindeer`: two of five are bulls, larger and with the great antlers, the cows with small ones; for the rules they are deer); wolves in packs by night on Kaldey, not near the town and not where the thurs goes his round (`Cold.walked`), as on home water's big island (`packs`); white hares; grouse in small coveys and
ravens two by two instead of finches and waders (`KIND` in `wild.gd`); seals and cormorants on five skerries, three of them by Kobbey.

## Tests

`water=north` with `bot=qa_north` (`town`: in and out of every house by the ways the folk use; `ways`: the paths up to Rimfonn and to the west; `fellows`, `hrafn`; `berth`: a karve and a knarr by the jetty; `isles`: the map's names round the small islands, and Kobbey's chest), `bot=qa_stair` (`in`: mouth to the Red Hall unhurt; `who`: the tussar spoken with, those below have room; `down`: the whole way on foot; `one`: how many crawlers come at once, and pictures of the ways up and down), `bot=lair` (the wrong way down fought by hand, round after round), `bot=play2 only=north|hill|cairn` (the story),
`bot=north_sail only=fjord` (from home over the sea and up the fjord), `bot=north_beasts`, `bot=north_look` (`noon,night,thurs,lights,tracks,snow`: pictures), `bot=thurs_look`, `bot=stair_look` (pictures of every hall), `bot=door_look all=1` (daylight inside every door), `bot=north_frames` (`crowd`: everybody before his eyes), `bot=north_floes`, `bot=north_folk`, `bot=north_saved` (saved and opened again on Rimfonn and in the cave, the bag open, in and out of the cave twice, a fall by night), `bot=world`, `bot=footing`, `bot=lakes`.

## Frames

3440 by 1440 on Robin's card, two or three other games running beside it, noon unless said (`bot=north_frames`; frames a second): the lowest lane 92, the upper 99, the market 83 to 96, the landing with the town before him 136; by night the
market 86, the landing 121, Rimfonn 197. **With all twenty who live there packed before him** the lane 88 and the market 72 (it was 64 and 65): what it costs then is code (7 ms), the card has 11. What was done: nearly no grass there; smoke from less than half the
hearths; in a throng (`_throng` in `folk.gd`, more than eight within 18 m) those beyond 6 m move every other time and only the near cloaks swing (`Man.cloaks`). **With the card free (the same day):** the lowest lane 93, the upper 94, the market 101 (101 by night too), the landing by night 91, Rimfonn by night 195.

Pictures: `docs/pictures/2026-12-29/north-*.jpg` (fjord-noon, lights, lane, lane-night, tracks, ice).

## Not there yet, or doubtful

- `bot=world` is not clean every time: in some runs one of the folk brushes a doorpost or a house's corner by a few centimetres (Oddny, Ketil, Bard so far).
- Everything here was played by script and looked at in pictures; how the cold, the thurs and the very old one feel to play, nobody knows yet.
