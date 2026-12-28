# The light, the sky, the weather, the water, the seasons and the small life

Norm (builder), for Angus, GD, 2026-12-28. After the browser version's `sky.js`, `clouds.js`, `skylife.js`, `wild.js`, `waves.js`, `world.js`; deep shadows, ice and spring after the 2D game. Robin has not judged any of it
yet. Every number is a first setting.

## Who is who

| Script | What | Shader |
| --- | --- | --- |
| `sky.gd` (Sky3) | sun, moon, stars, the light of every hour, the seasons' turn; `Sky3.now` holds what others may read | `sky`, `stars` |
| `clouds.gd` | a sky of its own for each day, closed covers that come from the west and leave to the east | `cloud`, `ceil` |
| `weather.gd` | which weather a day has, what falls, puddles, drips, lightning | `fall`, `bolt` |
| `waves.gd` (Waves), `sea.gd` | the water's height as one sum, and how it is drawn; lakes and rivers | `waves`, `water`, `sea`, `fresh` |
| `ice.gd` (Ice) | the frozen sea and lakes | `ice`, `frost`, `crack` |
| `deep.gd` (Deep) | great shadows under the boat, porpoises, driftwood | `deep` |
| `small.gd` | grass, flowers, leaves, twigs, cones, pebbles | `grass`, `small` |
| `brush.gd` | plants part before him | `thing` ("push") |
| `wild.gd` | finches, waders, hares, fish, butterflies, dragonflies, midges, falling leaves, dust in the light, beams in the wood | `wild`, `mote`, `shaft` |
| `skylife.gd` | the stars' figures, falling stars, the rainbow, gulls, geese, crows, an eagle, swallows | `stars`, `bow`, `bird` |
| `ink.gd` | the drawn line | `ink_*.glsl` |

Every shader takes its light from `common.gdshaderinc`; the globals are declared in `project.godot`.

## What the game calls

- `main.gd`: `sky.start(info)`, `sky.tick(dt)` (it runs clouds, weather, wild, skylife and ice itself), `Sea.time = sky.time`, `Brush.tick`, `Deep.start` and `Deep.tick`, `Ice.start`.
- The hour is `Play.S.day.t`, the day `Play.S.day.n`, the season `Play.S.season`: Sky3 only reads them. `Main.it.gale` 0 to 1 is the storm of a rite.
- `Weather.strike_at(x, z, k)` one bolt; `Weather.sheltered()` whether folk should go in.
- `Waves.level(x, z)`, `depth`, `stream`: anything that floats. `Land.fresh(x, z)` a lake's height or null. `Sea.hull` / `no_hull` keep the water out of a boat.
- `Wild.startle()` for a loud thing: a felled tree, a blow given and a blow taken call it.
- For tests and pictures: `Sky3.set_kind(k)`, `Sky3.set_season(s, true)`, `Sky3.to(hour, day)`.

## The light

- **Night is moonlit and can be fought in** (mine, after Wayne, QA and Ross): the ground, he and beasts are seen without a torch; a moonless night a little darker; a night with snow lighter. Beasts have moon along the back within
  some 12 to 18 m of him and amber eyes (`fur` in `figure.gdshader`, set by `Fig.beast`), less of it on snow. No glow. The numbers are `NIGHT` and the rows of `DAY` in `sky.gd`.
- **Dusk and dawn:** the glow round the low sun lights the slopes that lean its way (`skyLight`), so the ground has form while the sun itself no longer reaches it. The sun's red is kept low, or the roads turn magenta.
- **The flecks of sun under the crowns are drawn, not cast** (`sunIn` lays them where the shadow map says shade). On things they slide at most 1.1 m along for each metre up (`fleckOn`); the sun's own way (`fleck`) is for the beams in the air only. With that on a trunk a low sun pressed them into level stripes, which looked like a fault in the shadow map.
- **Under storm clouds the air is dark** (`Weather`, `fog`): what is far off sinks into grey rain. The ink line drowns in mist and rain with its thing (`Ink.fog`).
- A torch comes round the folds of what is near it, so clothes have no black stripes. A beast within 2.3 m of the eye melts away.
- The moon goes her round in eight days: full on the first, new on the fifth. A falling star falls before the eye.

## The water

- **How deep it is** is found along the sight as water bends it, in the height map (`sea.gdshader`; `deepOf` in `water.gdshaderinc` for lakes): along a straight sight the crest of a shelf drew an edge on the surface.
- **The sky lies lightly on it near the eye** (0.46 at 8 m, all of it from 85 m), or the mirrored clouds are grey patches with edges. The mirrored shore too, a little more.
- **All white is lace** (`lace`), on the shore and on the swell's crests, and no whiter than the hour. A white sheet became a pale plate lying on the sea: very likely the "hexagon" that was reported; not caught in the act.
- Rings from a swimmer, oars and drops are low waves, light outside and dark behind.

## The seasons

The world turns over 8 seconds when `Play.S.season` changes; the snow lies down over about a minute, the ice grows in 12 seconds.

- **Winter:** snow on ground, firs, roofs and stones; birches, oaks, elms and every bush bare, with frost on the twigs; what sticks up is straw; no flowers, berries, geese, butterflies or jumping fish; the hare is white.
- **Spring:** small new leaves, green coming up through last year's straw, the last snow in patches for three days, meltwater dripping, wood anemones and liverwort in the woods, coltsfoot in the open.
- **The bare trees:** `tools/export/twigs.gd` gives every leaf of those trees the twig it hangs on (CUSTOM1 of the shapes; bushes CUSTOM2, `-- bush` and `-- dwarfbirch` for them alone). It must be run again after `shapes.gd`; without it the leaves stay on. `leaves.gd` does the same service for `Brush`.

## The ice (`docs/ice.md` has the rules)

- `Ice.at(x, z)` 0 to 1, 0 is water. The card draws the same sum: a number changed in `DEF` must be changed in `ice.gdshaderinc` too.
- Thick and white within about 8 m of a shore, 0.3 from 57 m out, open past 168 m from any land. White ridges are thick enough to walk. Ice of 0.3 or more joins all eleven islands (`ice ways`).
- `Ice.step`, `swim_to`, `cut`, `y`, `DEF.cold`: for whoever moves the hero. He walks on it (`frost.gd`, `ice.md`). On ice of 0.25, moving at 2 m a second, it breaks after 5 seconds; at 8, after half a second, the creaks at least 0.45 s apart. The pieces in a hole drift aside for one who is in it.

## Swallows

Five, over open grass near him in spring and summer, by day, in fair weather. They skim the ground, tip over in the turns, and keep 3 m clear of him and of the eye. None in the wood.

## The deep

A fish, a whale, a great whale and the longest (115 m) pass only under a boat that is out, at rare times. For the largest the gulls leave, the music sinks and the eye draws back (`View.back`). Never named, never an attack.

## Looking at it

`looks="a:x,y,z,yaw,pitch"` with `clock= day= season= kind= since=`; `+` before the height means over the ground. In `play=`: `kind`, `comes <kind> <seconds>`, `season` (at once), `turns` (as the rite turns it), `gale`, `strike`,
`from x,height,z,yaw,pitch` (the eye alone), `boat x,z,yaw`, `deep fish|whale|great|serpent`, `pod`, `drift`, `ice at|hole|crack|walk x,z`, `ice ways`, `took` (what the sky's code takes),
`birds geese|crows|eagle|star|swallows`, `what <metres>` (names all that is drawn at the sea's height near him).

## What it costs

3440 by 1440, summer, 11 in the morning, 2026-12-28 (`cost=62,4`, the card quiet when it began): the wood's edge takes 10.7 ms of the card, 91 a second. Of it: grass and small plants 2.3, sky and clouds 2.2, the ink pass 1.1, the sea 0.2 there.
The sky's own code takes 0.3 ms of the processor's 1.5. At the shore (`cost=-50,-93`) others ran on the card at the same time: the lowest figures were 7.5 ms in all and 0.7 for the sea, and the sea as it was before the bent sight came no lower.
Winter, a storm and the open sea were not measured on a quiet card.

## Not good yet

- Berry bushes have ripe berries in spring, as they can be picked then. Lily pads lie white on the ice.
- Trees far off are ragged grey-brown lumps in winter; from about 165 m on.
- Fir sprays near the eye are coarse, and the tops of the oak's roots are blunt (the models).
- Beside the browser version (same eye, noon and evening, shore, wood, hill): its open water halfway out has stronger dark and light. All else is better here.
- The shadow of the great ones was not looked at from the karve, nor by night.
