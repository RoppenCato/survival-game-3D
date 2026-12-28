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
| `skylife.gd` | the stars' figures, falling stars, the rainbow, gulls, geese, crows, an eagle | `stars`, `bow`, `bird` |
| `ink.gd` | the drawn line | `ink_*.glsl` |

Every shader takes its light from `common.gdshaderinc`; the globals are declared in `project.godot`.

## What the game calls

- `main.gd`: `sky.start(info)`, `sky.tick(dt)` (it runs clouds, weather, wild, skylife and ice itself), `Sea.time = sky.time`, `Brush.tick`, `Deep.start` and `Deep.tick`, `Ice.start`.
- The hour is `Play.S.day.t`, the day `Play.S.day.n`, the season `Play.S.season`: Sky3 only reads them. `Main.it.gale` 0 to 1 is the storm of a rite.
- `Weather.strike_at(x, z, k)` one bolt; `Weather.sheltered()` whether folk should go in.
- `Waves.level(x, z)`, `depth`, `stream`: anything that floats. `Land.fresh(x, z)` a lake's height or null. `Sea.hull` / `no_hull` keep the water out of a boat.
- `Wild.startle()` for a loud thing: felling and fights should call it, neither does yet.
- For tests and pictures: `Sky3.set_kind(k)`, `Sky3.set_season(s, true)`, `Sky3.to(hour, day)`.

## The seasons

The world turns over 8 seconds when `Play.S.season` changes; the snow lies down over about a minute, the ice grows in 12 seconds.

- **Winter:** snow on ground, firs, roofs and stones; birches, oaks and elms bare, with frost on the twigs; what sticks up is straw; no flowers, berries, geese, butterflies or jumping fish; the hare is white.
- **Spring:** small new leaves, green coming up through last year's straw, the last snow in patches for three days, meltwater dripping, wood anemones and liverwort in the woods, coltsfoot in the open.
- **The bare trees:** `tools/export/twigs.gd` gives every leaf of those trees the twig it hangs on (CUSTOM1 of the shapes). It must be run again after `shapes.gd`; without it the leaves stay on. `leaves.gd` does the same service for `Brush`.

## The ice (`docs/ice.md` has the rules)

- `Ice.at(x, z)` 0 to 1, 0 is water. The card draws the same sum: a number changed in `DEF` must be changed in `ice.gdshaderinc` too.
- Thick and white within about 8 m of a shore, 0.3 from 57 m out, open past 168 m from any land. White ridges are thick enough to walk. Ice of 0.3 or more joins all eleven islands (`ice ways`).
- `Ice.step`, `swim_to`, `cut`, `y`, `DEF.cold`: for whoever moves the hero. **The hero does not walk on it yet.** On ice of 0.25, moving at 2 m a second, it breaks after 5 seconds; at 8, after half a second, the creaks 0.1 s apart.

## The deep

A fish, a whale, a great whale and the longest (115 m) pass only under a boat that is out, at rare times. For the largest the gulls leave, the music sinks and the eye draws back (`View.back`). Never named, never an attack.

## Looking at it

`looks="a:x,y,z,yaw,pitch"` with `clock= day= season= kind= since=`; `+` before the height means over the ground. In `play=`: `kind`, `comes <kind> <seconds>`, `season` (at once), `turns` (as the rite turns it), `gale`, `strike`,
`from x,height,z,yaw,pitch` (the eye alone), `boat x,z,yaw`, `deep fish|whale|great|serpent`, `pod`, `drift`, `ice at|hole|crack|walk x,z`, `ice ways`, `took` (what the sky's code takes).

## What it costs

At 3440 by 1440 with the card otherwise quiet, one run in summer: 98 a second running from the shore to the wood, 96 in the wood (card about 10 ms). The sky's own code takes 0.25 to 0.3 ms, 0.65 at worst. Winter was not measured
on a quiet card; at the shore it cost no more than summer in the same noisy run.

## Not good yet

- Bushes keep withered leaves in winter, and berry bushes have ripe berries in spring, as they can be picked then. Lily pads lie white on the ice.
- Trees far off are ragged grey-brown lumps in winter; from about 165 m on.
- Fir sprays near the eye are coarse, and the tops of the oak's roots are blunt (the models).
- The serpent has a low thunder for a sound; creaking and breaking ice have none.
- Not looked at: moon phases day by day, a falling star, puddles close up, the shadows of the deep from the karve and by night. Swallows are drawn but nobody lets them fly.
