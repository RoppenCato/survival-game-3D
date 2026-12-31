# The light, the sky, the weather, the water, the seasons and the small life

Norm (builder), for Angus, GD, 2026-12-28. After the browser version's `sky.js`, `clouds.js`, `skylife.js`, `wild.js`, `waves.js`, `world.js`; deep shadows, ice and spring after the 2D game. Robin has not judged any of it
yet. Every number is a first setting.

## Who is who

| Script | What | Shader |
| --- | --- | --- |
| `sky.gd` (Sky3) | sun, moon, stars, the light of every hour, the seasons' turn; `Sky3.now` holds what others may read | `sky`, `stars` |
| `clouds.gd` | a sky of its own for each day (below), closed covers that come from the west and leave to the east | `cloud`, `ceil` |
| `weather.gd` | which weather a day has, what falls, puddles, drips, when it thunders | `fall` |
| `bolt.gd` (Bolt) | lightning, near and far, of the weather, the rite and the runes: `Bolt.down(x, z, k)`, `onto(place, k)`, `far(yaw)`, `sheet(yaw)`. A drawing of a stroke hung up as the eye sees it (how: `rite.md`), a leader, one great beat and two or three weaker, sharp light on ground and clouds, dark after, sparks, a scorched mark, thunder after it by the distance. `how`: `from` where in the sky, `wide`, `say`, `burn`, `seed` | `bolt`, `bolt_sparks`, `scorch` |
| `rite.gd` (Rite) | the sky, light, wind and hush of a blót over the weather's own (`shade`, `wet`, `hush`, `Clouds.away`): `rite.md` | `rite_sky`, `rite_air` |
| `waves.gd` (Waves), `sea.gd` | the water's height as one sum, and how it is drawn; lakes and rivers | `waves`, `water`, `sea`, `fresh` |
| `ice.gd` (Ice) | the frozen sea and lakes | `ice`, `frost`, `crack` |
| `deep.gd` (Deep) | what he meets at sea and when: great shadows, porpoises, things adrift | `deep` |
| `skerry.gd` (Skerry), `skerry.gdshader` | five bare rocks out in the empty water, their seals and cormorants | none: new here |
| `rowers.gd` (Rowers) | another boat with two in it, who go by | none: new here |
| `small.gd` | grass, flowers, leaves, twigs, cones, pebbles | `grass`, `small` |
| `brush.gd` | plants part before him | `thing` ("push") |
| `wild.gd` | finches, waders, hares, fish, butterflies, dragonflies, midges, falling leaves, dust in the light, beams in the wood | `wild`, `mote`, `shaft` |
| `skylife.gd` | the stars' figures, falling stars, the rainbow, gulls, geese, crows, an eagle, swallows | `stars`, `bow`, `bird` |
| `lights.gd` (Lights) | fires, lamps, lit windows, the daylight under roofs | `pane`; `lampAt`, `roomAt` in `common` |
| `ink.gd` | the drawn line, dark blue by night | `ink_*.glsl` |

Every shader takes its light from `common.gdshaderinc`; the globals are declared in `project.godot`.

## What the game calls

- `main.gd`: `sky.start(info)`, `sky.tick(dt)` (it runs clouds, weather, wild, skylife and ice itself), `Sea.time = sky.time`, `Brush.tick`, `Deep.start` and `Deep.tick`, `Ice.start`.
- The hour is `Play.S.day.t`, the day `Play.S.day.n`, the season `Play.S.season`: Sky3 only reads them. `Main.it.gale` 0 to 1 is the storm of a rite.
- `Weather.strike_at(x, z, k)` one bolt; `Weather.sheltered()` whether folk should go in.
- `Waves.level(x, z)`, `depth`, `stream`: anything that floats. `Land.fresh(x, z)` a lake's height or null. `Sea.hull` / `no_hull` keep the water out of a boat.
- `Wild.startle()` for a loud thing: a felled tree, a blow given and a blow taken call it.
- For tests and pictures: `Sky3.set_kind(k)`, `Sky3.set_season(s, true)`, `Sky3.to(hour, day)`.

## The sky and its clouds

Made anew by Murray, AD, 2026-12-29, after Robin: "work a lot on the sky to make it look more beautiful and natural. I kind of like the cartoony look but it also maybe looks a bit too cartoony. It needs to be beautiful. I like the water." The water was left as it was. All below is mine; Robin has not seen it.

- **The large clouds are bodies of mist** (`tools/sky/clouds.py` -> `game/sky/clouds_a.png`, `clouds_b.png`, `clouds.json`): sixteen, heads upon heads in three dimensions, and how much light falls into each from right, left, above, below, behind and before, worked out once.
  `cloud.gdshader` weighs the six by where the sun stands, so one picture is right with the sun before the cloud, behind it (below) and down at the sea; the hour's colours are `HUE` in `clouds.gd` as before: what the light strikes, the body, the hollows. They roll over slowly in themselves. By number: 0 to 3 great, 4 to 7 small, 8 to 10 banks, 11, 12, 15 flat, 13, 14 rags.
  `python tools/sky/clouds.py` makes all in some two minutes (`N=5` at a time, 2.5 GB of memory each); `python tools/sky/clouds.py C:/folder 0,3,8 0.5` a few at half size in seconds; `- 8,9` makes those two anew among the others. A large cloud has two small ones for company (`WITH`).
- **Against the light** a cloud keeps its billows, and the light bleeds in from the sun's side over a broad soft way, next to nothing at the foot and the far side: from each spot the shader looks three steps towards the sun over the card and sees how much cloud lies there. (The worked-out light from behind alone gave an even bright line all round, foot and all, like a sticker: Angus, GD.)
- **No card's edge is to be seen:** the banks run out to both sides, the closed cover's rolls end and hang down in rags, the far banks' feet stand in the haze.
- **High up behind them** (`tools/sky/high.py` -> `game/sky/high.png`, drawn by `sky.gdshader`): mares' tails and flocks of small clouds, in patches with open blue between. The tails lie on a flatter arch than the flocks, bent, and combed two ways in patches of their own, or they run together to one point like spokes. Few of them by night, for the stars; none in mist, rain, snow and storm.
- After changing a sheet or a `.png` run `sh tools/check.sh` before looking: the engine must take it in, or the old picture stands in the new boxes. `bot=skies` takes nineteen views: hours and weathers, a cover that comes and one that goes, the pitch he plays at, looking up.
- **Seven skies, one a day, then over again** (`DAYS`): 1 great heaps, 2 many small, 3 mares' tails, 4 banks round the horizon, 5 heaps, tails and some flocks, 6 flocks, 7 nearly clear. `hi` is how much of tails, `ma` of flocks; where they lie is each day's own (`uHo`). Fewer over the north, whose blue dusk is to be seen. In a rite they step aside with the others (`Clouds.away`).
- **The hours:** a pale haze at the horizon and deep blue overhead by day; with a low sun bands instead of one wash: gold, peach, a pale clear strip, blue; after sunset a clear strip between the red and the night. More small stars than there were.
- **The middle of each cloud is fixed in the sky, whichever way he looks** (Gordon, sky maker, 2026-12-31, after Robin: "The clouds are flickering and moving weirdly"; how, mine). Its card stood by the eye's own right and up, so that every cloud slid over the sky and over its neighbours as he turned. They lie behind all there is; they were drawn before any hill farther off than 1175 m.
  **What gives is its form round that middle** (Angus, GD: a slanting foot looks wrong whatever the reason). Nailed fast altogether, a cloud high up at the side of a wide picture leans by 20 to 40 degrees and is drawn out like a smear. So `cloud.gdshader` leaves of the lean what it is up to five degrees and no more (`LEAN`; 0.10 and 0.11 of a radian for high ones and the cover's rolls), and takes back about half of the stretch at the sides (`DRAWN`), nothing in the middle of the picture.
  Measured with every foot painted red, all round, at three pitches: none slants more than 5.6 degrees, but for four of some 1700 at the picture's rim when he looks up (10.9). In return a cloud rolls round its middle as he turns: at the pitch he plays at 0.03 to 0.11 degrees for each degree of turn, 0.24 to 0.47 for what stands 22 to 40 degrees up (reckoned; the ones of before 0.13 to 0.29 and 0.34 to 0.58).
- **A flat foot belongs low in the sky** (`_high`, from 18 to 34 degrees up): as a cloud climbs it becomes narrower and rounder, its rim ragged, and the great ones thin out from 30 degrees on. Most of the day's clouds stand low and far off, more than there were; few are high.
- **One wind has them all**, at one speed (5 m a second on a fair day), nothing else moves them: the day's own, the cover's rolls, its rags and the heads along its edge. What is higher goes slower on the picture (`uDr` in `sky.gdshader`: 0.13 of the wind for the high ones, a half for the cover's tone); the tails ran past the low clouds before them. The far banks go the same way, very slowly.
- **A cover closes and opens where it is:** heads swell along the edge as it comes to them and sink into it behind (`FRONT`, 64 places on the deck, ten to twenty seen), rolls follow, the dome's tone closes in rags that go with the wind. Before, a row of heads ran over the sky with the edge at four to nine times the wind (reckoned), and only in every fourth frame: that was the flicker.
  The edge itself (`Weather.F1`, `F2`) begins out of sight at `RIM`, is over him after some 90 seconds and goes on hardly faster.
- **Nothing ticks:** the clouds are laid out anew every fourth frame, and between those the shader carries them on (`uGo`) and lets them swell and thin out (`uTo`; how fast stands with the card's side, `_lay`). A cloud grows out of nothing and goes the same way, and changes its kind, size and height only while it is not seen: with a new day one after the other, over 45 seconds (`CHANGE`). The day's own wind and cover glide as well.
- **Which hides which passes over softly** (`_order`): when one has drifted nearer than its neighbour and the two overlap, it is drawn twice for five seconds, behind the other and before it, in shares that make the whole.
- **Tests:** `W=860 H=360 T=175 sh tools/run.sh bot=clouds_test most=165` (two minutes): does any spot leap, does one frame in four differ, does every cloud go with the wind, does its middle stay where it is when he turns, looks up or runs, how much does it roll; `out=` keeps the two frames of a leap. The clouds of before fail it: leaps of 44 to 57 of 255 while a cover comes or goes (now 1).
  Of what is drawn on the sky 101 of a hundred was elsewhere after a turn of 62 degrees under a closed sky, 69 on a fair day; nailed fast it is 21 (the picture's own grain), as they are now 58 to 68 and 44 to 46. The limits (74 and 52) are mine.
  `sh tools/run.sh bot=sky_moves` is the older one, over the hours, in rain and as one day's sky gives way to the next's.
- **What it costs** (3440 by 1440, `bot=sky_moves only=cost`, 2026-12-31, old and new in turn, twice, others at work on the computer): sky and clouds 0.31 to 0.35 ms, 0.43 in storm; the ones before 0.30 to 0.34 and 0.40. The code for it takes 0.45 ms a frame, 0.43 before.
- `tex_clouds.bin` and `tex_strokes.bin` in `game/data/` are no longer read.
- Not good yet: a great cloud right overhead is still seen from its side, somewhat soft at that size.

## The light

- **The nights are dark** (Robin, 2026-12-28: "It needs to be darker at night, to encourage using light sources"). Without a light he sees the sky, the water, the trees as shapes and the ground before him; it falls off softly with the
  distance (`nearNight`, no edge to it). A full moon is a little lighter, no moon, clouds and storm darker, snow on the ground lighter. All blue: what is green by day keeps half its colour (`byNight`) until a light falls on it. How much is left is `DARK` in
  `sky.gd` (`_darken`, after the weather has had its say); the numbers are mine. Beasts keep the moon along the back within some 12 to 18 m of him and their amber eyes (`fur` in `figure.gdshader`), so a wolf six metres off is just seen.
- **"Nights: darker ... lighter"** is `UI.choices.nights`, 0 to 1, 0.5 where it is not set: half as light to twice as light. What burns is the same at every setting.
- **What burns** (mine): the torch reaches 22 m, the great fires 29, lanterns 11. Fourteen real lamps at most (`Lights.LAMPS`), the nearest ones; one that gives nothing by day is put out. At the edge of what a light reaches its colour goes too, or brown earth was blood red there (`lampAt`).
  Of an evening a skin hangs in the windows of the houses folk live in and the hearth shines through (`pane.gdshader`, `Lights._panes`), each with its own light on the ground; about a third of a village by half past seven, the others one by one until it is dark (`Lights._when`; mine).
  A pane broader than 1.2 m (a shop's opening) is closed with a lattice, an upright every 40 cm and a rail across, a skin in each square; it was one glowing cloth (Angus, GD, 2026-12-31; the numbers mine, Floyd).
  A hearth's flame begins on its logs and stays under the kettle that hangs there (`village.gd` `_logs`); a fire right before the eye thins out as the post it hangs on does (`flame.gdshader`).
- **The north's night is lighter over its snow** (`SNOWLIT` in `_darken`; Angus, GD, 2026-12-29), only there; grass, flowers and moss are nearly none there (`small.gd`, `ground.gdshader`): `docs/state/north.md`.
- **What the night does not touch:** the cave (its own light, `Cave.shade`; the ink's line too), the minimap and the boards, and he himself on the board of what he wears, who stands in daylight at all hours (`onBoard`).
- **The shadows glide** (Robin, 2026-12-28: "Shadows need to move smoothly, not tick graphically"): the light turns in every frame (`Sky3._turn_sun`). It turned a fifth of a degree at a time before. The engine lays the squares of its shadow picture out from the middle of the
  world, so that every edge crawls as the light turns; therefore the light is rolled about its own way and the squares scaled a hair with each turn, and the square he stands in stays the same. They go back to their size while he moves; if he stands quite still, after a minute or more, in one frame.
- **Nothing in the grass goes with him** but the blades his own legs push aside, half a metre round (Robin, 2026-12-28, on the "invisible circle"). It was where the near, dense grass passed into the far, sparse one, 12 to 18 m before him, all blades alike. Now each blade has a distance of its own at which it
  thins to nothing, spread over some 40 m, and so have flowers, leaves and pebbles (`THINS`, `GONE`, `WAY` in `grass.gdshaderinc`).
- **The grass is dealt out in tiles** (2026-12-31; `small.gd`, `Row`; how, mine). Each of its rows was one shape right round the eye with no bounds, so that the card reckoned five million triangles in every frame, though he looked straight up.
  Now a row is 4 to 25 tiles (124 in all). Each has bounds: where it stands in the world, as low and as high as the land is there (`lie`), and as far out as a blade leans in the hardest wind; what is outside the picture the engine leaves out. In a tile they lie in order, those seen from farthest off first,
  and of a tile some way off only the first so many are drawn (`left`). Where nothing can grow, in the sea and under the mountain, nothing is drawn at all. The bounds change only when the eye goes over a tile's line, the counts each 0.6 m; 0.013 ms a frame at a run, 0.003 standing.
  The four numbers of each blade are reckoned while the game loads, on threads beside, the same as the shader made (`seed.gdshaderinc`), and lie in `INSTANCE_CUSTOM`. **Whoever makes a blade larger, or lets it lean further, widens the bounds in `_grass` and `_small`**; `bot=grass_tiles each=30` reckons every blade after, without it the pictures.
- **Dusk and dawn:** the glow round the low sun lights the slopes that lean its way (`skyLight`), so the ground has form while the sun itself no longer reaches it. The sun's red is kept low, or the roads turn magenta.
- **The flecks of sun under the crowns are drawn, not cast** (`sunIn` lays them where the shadow map says shade). On things they slide at most 1.1 m along for each metre up (`fleckOn`); the sun's own way (`fleck`) is for the beams in the air only. With that on a trunk a low sun pressed them into level stripes, which looked like a fault in the shadow map.
- **Under storm clouds the air is dark** (`Weather`, `fog`): what is far off sinks into grey rain. The ink line drowns in mist and rain with its thing (`Ink.fog`), and in a great cloud of dust before it (`Dust.veil`).
- A torch comes round the folds of what is near it, so clothes have no black stripes. A beast within 2.3 m of the eye melts away.
- The moon goes her round in eight days: full on the first, new on the fifth. A falling star falls before the eye.

## The water

- **How deep it is** is found along the sight as water bends it, in the height map (`sea.gdshader`; `deepOf` in `water.gdshaderinc` for lakes): along a straight sight the crest of a shelf drew an edge on the surface.
- **The sky lies lightly on it near the eye** (0.46 at 8 m, all of it from 85 m), or the mirrored clouds are grey patches with edges. The mirrored shore too, a little more.
- **All white is lace** (`lace`), on the shore and on the swell's crests, and no whiter than the hour. A white sheet became a pale plate lying on the sea: very likely the "hexagon" that was reported; not caught in the act.
- Rings from a swimmer, oars and drops are low waves, light outside and dark behind.
- **A river's current is drawn in the river's own measure** (Robin, 2026-12-30: "the river flows weird"; how, mine): every point of its surface knows how many seconds the water has been on its way there and how far it is from the middle (`CUSTOM0`, laid by `Land._river`), and the clock is taken off the first of them. So the streaks
  follow every bend, are drawn out where it hurries, stand still in the pond, and look the same after an hour as after a minute. Moved over the ground by its speed, as it was, a pattern shears for ever. Threads of foam where it runs, broken water only where it falls (`fresh.gdshader`).
- In winter the pond's ice is a lake's, the river's thinner, one into the other (`Ice.at` and `ice.gdshaderinc`, the same sum), and the banks' snow lies out over a river's ice.

## The seasons

The world turns over 8 seconds when `Play.S.season` changes; the snow lies down over about a minute, the ice grows in 12 seconds.

- **Winter:** snow on ground, firs, roofs and stones; birches, oaks, elms and every bush bare, with frost on the twigs; what sticks up is straw; no flowers, berries, geese, butterflies or jumping fish; the hare is white.
  What climbs a wall, the flowers in a box on a sill and in a bed by a door go to their twigs as a bush's leaves do, the meadow's flowers root and all under the snow (`tools/export/twigs.gd`, `DRESS`, `MEADOW`; the material `sprout`). They were white with snow and looked like blossom. The ivy that is one piece with a stone wall keeps its withered leaves (2026-12-31, Floyd).
- **Neither snow nor rain under a roof without walls** (Angus, GD, 2026-12-31; how, mine, Floyd): under stalls, awnings, lean-tos, wood sheds, the quay's roof and the wells' the goods and the ground are dry, with a ragged edge where it drives in; the light there is as before. How high such a roof is over each quarter metre stands in `data/home/covers.json`, made from the shapes by
  `tools/export/covers.gd` (run it again when one is made or changed, or a new kind comes: `KINDS`); `Lights._under` lays it into the fourth place of the map of the roofs (`uRoom`), `openTo` in `common.gdshaderinc` reads it, `under` in `fall.gdshaderinc` for what falls. It reaches as far as that map, 28 m round him.
- **No snow and no wet on the inner side of a wall** (`openBy` in `common.gdshaderinc`, 2026-12-31): a face asks a step before itself whether it is under a roof, for the map of the rooms has squares of half a metre and the wall stands between two of them. It lay on every log within the villages' new houses. Look: `bot=eyes season=winter at="c:23:@Hallveig:0.5:2"`.
- **No snow on an upright wall** (`weatherOn`): it ran down the boards and the plaster in white streaks, in every water.
- **Spring:** small new leaves, green coming up through last year's straw, the last snow in patches for three days, meltwater dripping, wood anemones and liverwort in the woods, coltsfoot in the open.
- **The bare trees:** `tools/export/twigs.gd` gives every leaf of those trees the twig it hangs on (CUSTOM1 of the shapes; bushes CUSTOM2, `-- bush` and `-- dwarfbirch` for them alone). It must be run again after `shapes.gd`; without it the leaves stay on. `leaves.gd` does the same service for `Brush`.

## The ice (`docs/ice.md` has the rules)

- `Ice.at(x, z)` 0 to 1, 0 is water. The card draws the same sum: a number changed in `DEF` must be changed in `ice.gdshaderinc` too.
- Thick and white within about 8 m of a shore, 0.3 from 57 m out, open past 168 m from any land. White ridges are thick enough to walk. Ice of 0.3 or more joins all eleven islands (`ice ways`).
- `Ice.step`, `swim_to`, `cut`, `y`, `DEF.cold`: for whoever moves the hero. He walks on it (`frost.gd`, `ice.md`). On ice of 0.25, moving at 2 m a second, it breaks after 5 seconds; at 8, after half a second, the creaks at least 0.45 s apart. The pieces in a hole drift aside for one who is in it.

## Swallows

Five, over open grass near him in spring and summer, by day, in fair weather. They skim the ground, tip over in the turns, and keep 3 m clear of him and of the eye. None in the wood.

## The deep: what he meets at sea

**By the metre, not by the clock** (Angus, GD, 2026-12-28; the numbers are mine). `Deep._meet` counts the open water since there was last anything to look at; after 200 to 255 m (`MEET`) the next sets out, one at a time, never the
same twice running, and it takes some more metres until it is met: 250 to 270 m from one to the next in the middle. Under sail a second counts as 4.1 m (`SAIL`), so that a minute or so lies between. What is near stops the count, a skerry too (100 m, before him).
Where there is no water for what was chosen, the others are tried at once, and again 12 m on.
How often each comes is in `COMES`; what cannot be (porpoises by night, the boat in rain) is left out of the draw.

- **The great shadows** (Robin, 2026-11-24): a fish, a whale, a great whale, the longest (115 m). Not more often than before: at least 130 to 380 s apart (`EVERY`); five in 29 minutes of rowing before, four or five in 39 now. For the largest the gulls leave,
  the music sinks and the eye draws back (`View.back`). Never named, never an attack. On the ice they go by the clock.
- **Porpoises** run beside her bow for half a minute.
- **A boat with two in it** (`rowers.gd`): on their way (two times of three), or lying still with a line out; four to seven in 39 minutes of rowing. **By night they lie still and fish by a fire in an iron basket in the bow** (as was done; mine), a light seen from afar over black water. They set out 330 m off, so they are a speck first; go by at 7 to 13 m, look at him, one lifts a hand, and on they go. They steer clear of land and
  of him, and are as solid as his boat. By day and in fair weather only. The one with the raised hand calls a word (`docs/state/quests.md`), without a sound. The four people are made while the game loads and dyed anew each time.
- **A seal** comes up before the boat two or three times, looks and is gone (`Skerry.visitor`).
- **Adrift** (`DRIFT`): driftwood, a beam, a barrel, a net on its floats with two fish in it, a chest with a little of something. His when he rows over it.
- **In winter** the same things lie frozen into the ice, one for each 170 to 260 m he walks (`_frozen`), only on ice of 0.4 or more, so not far out where it is thin; his when he walks over them.

**The skerries** (`Skerry.AT`: x, z, seed, size, which way it lies): 0 off Saltvik, 1 east of the big island on the way from Ulfar's to the old pines, 2 between Saltvik and Ulfar's, 3 between the big island and Tangholm, 4 between Tangholm and the old pines. Between the rock and any straight way over open water from one island or jetty to another lie 24 m or more (`bot=sealife only=ways` holds to it: run it when one is moved). Each is an island of its own to
the game (`Land.isles` 11 to 15, made in `Skerry.raise` before the land is laid out), so height, shore, waves, map and landing work by themselves. It is on the map once he has been within 110 m. Two seals to five and as many cormorants, there while he is within 230 m, gone when the sea has frozen. A
seal lifts its head at 75 m, slides in at 17 to 30 and looks at him from the water. Driftwood and flint ashore (ids from 2,000,000), nothing he needs. A ring of solids that only a hull feels (`_rim`: they begin at nine metres, over his head) keeps her bow off the rock.

**Measured** with `sh tools/run.sh bot=legs only=saltvik,pines,ulfar seed=7` (rows them as a man with a map would; prints the longest time with nothing; `sail=1` in the ship). Three seeds each, seconds:

| Stretch | before | now | under sail |
| --- | --- | --- | --- |
| Tangholm to Saltvik, 1521 m | 94, 106, 72 | 61, 55, 72 | 58, 59, 69 |
| Ulfar's to the old pines, 1393 m | 108, 164, 77 | 53, 52, 52 | 56, 62, 64 |
| the big island to Ulfar's, 985 m | 53, 100, 56, 121 | 43, 68, 41 | 56, 51, 49 |

`sh tools/run.sh bot=sealife only=ways,rock,beasts,rower,adrift,chart,ice,card,load out=<folder> [i=0..4] [clock=20.6]` lands on a skerry, looks at every beast, meets the boats, gathers what drifts and measures it.
**Cost** at 3440 by 1440: nothing near no more than can be measured (6.62 ms with and without), a skerry 34 m off 0.10, the boat 23 m off 0.02; the processor 0.04, 0.04 and 0.17 ms. Loading takes a quarter of a second more.

## Looking at it

`looks="a:x,y,z,yaw,pitch"` with `clock= day= season= kind= since=`; `+` before the height means over the ground. In `play=`: `kind`, `comes <kind> <seconds>`, `season` (at once), `turns` (as the rite turns it), `gale`, `strike`,
`from x,height,z,yaw,pitch` (the eye alone), `boat x,z,yaw`, `deep fish|whale|great|serpent`, `pod`, `drift`, `ice at|hole|crack|walk x,z`, `ice ways`, `took` (what the sky's code takes),
`birds geese|crows|eagle|star|swallows`, `what <metres>` (names all that is drawn at the sea's height near him).

## What it costs

3440 by 1440, summer, 11 in the morning, 2026-12-28 (`cost=62,4`, the card quiet when it began): the wood's edge takes 10.7 ms of the card, 91 a second. Of it: grass and small plants 2.3, sky and clouds 2.2, the ink pass 1.1, the sea 0.2 there.
The sky's own code takes 0.3 ms of the processor's 1.5. At the shore (`cost=-50,-93`) others ran on the card at the same time: the lowest figures were 7.5 ms in all and 0.7 for the sea, and the sea as it was before the bent sight came no lower.
Winter, a storm and the open sea were not measured on a quiet card.
**The grass in tiles** (`bot=grass_tiles ms=5`, 3440 by 1440, summer, 11 in the morning, 2026-12-31; others ran on the card, old and new in turn in one run, the quietest tenth, the middle of four ways he looks), the card's ms with the one shape, with tiles, with no grass at all:

| | level | down | up | more things drawn, level |
| --- | --- | --- | --- | --- |
| The steading | 10.93, 9.80, 8.43 | 6.73, 5.67, 4.17 | 4.04, 2.41, 1.88 | 68 |
| The thickest wood | 11.45, 10.50, 9.07 | 7.63, 6.76, 5.26 | 5.81, 4.30, 3.67 | 72 |
| Brynjasmark | 8.39, 7.80, 6.03 | 5.78, 4.88, 3.55 | 3.41, 1.87, 1.25 | 88 |
| The great city's market | 8.10, 7.10, 5.88 | 6.00, 5.06, 3.79 | 3.89, 2.29, 1.71 | 71 |
| Its great street | 8.32, 7.17, 5.92 | 6.15, 5.08, 3.88 | 5.37, 3.98, 3.10 | 73 |
| Humleby | 8.04, 7.20, 5.71 | 5.52, 4.62, 3.29 | 3.54, 1.96, 1.36 | 71 |

Drawing the more things takes 0.03 to 0.06 ms of the processor. **What else goes with the eye and has no bounds** (`bot=unbound ms=5`, him looking at his feet): the sea 0.11 to 0.20 ms, the ice 0.03, and rain, snow, leaves, motes, birds, insects, stars and clouds nothing that can be measured; left as they are.
The grass without its ring, the lit windows and the further fires were measured on a busy card only, new and old in turn in one run: 0.3 ms more each of some 18; the gliding shadows nothing that can be told from the noise.

## Not good yet

- Berry bushes have ripe berries in spring, as they can be picked then. Lily pads lie white on the ice.
- Trees far off are ragged grey-brown lumps in winter; from about 165 m on.
- Fir sprays near the eye are coarse (the models).
- Beside the browser version (same eye, noon and evening, shore, wood, hill): its open water halfway out has stronger dark and light. All else is better here.
- The two in the other boat say nothing: no line in `lines.json` fits a greeting at sea. A seal's body under water has a hard-edged patch by the neck when the eye is within a metre or two.
- From about 170 m on some of the old pines' trunks have a gap in the middle, seen against the sky (the far shapes, `oldPine_*.far.res`).
- The shadow of the great ones was not looked at from the karve, nor by night.
- Windows he builds himself have no skin in them; one sees straight in.
