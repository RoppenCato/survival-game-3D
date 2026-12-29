# Chapter 2 seen with Robin's eyes: every place, every weapon, every ship and board, from behind him

Terry, QA, 2026-12-29. The south (the city, both villages, the harbours, the smaller islands, Vesterborg), the north (Skuggaby lane by lane, homes, the hall, the hut on the fell, Vardey, Kobbey, Vrakey, the Stair
hall by hall), by day, at dusk, by night, in rain (the south) and snowfall (the north); at home the cave and its beasts, the small animals, the village's rite, his own altar and the smithy; twenty weapons and seven sets of clothes on him as he
runs, strikes, creeps and swims; six ships from the deck and under sail; every board at 3440 by 1440 and at 1920 by 1080. Several hundred pictures, taken where a script set him down, the doubtful ones looked at full size.
**Tried** "yes": seen wrong in a picture and right in a new one of the same place. Nobody has played it by hand, and I judged no numbers, no sound and no movement beyond what single pictures show. Not looked at: the wolves at home, and the south and north in other seasons.

## Mended (22)

### Holes, and things in each other

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| **He sees out through the wall, or at loose shards of stone**: the eye stood inside thick walls, and between the logs where a wall runs askew | A tower in the city, `water=south play="tp -4,352.8,1.57,11.4; wait 60; snap a"`; the weaver's house in Skuggaby, `water=north play="tp -26.9,-50.9,0.12; wait 300; snap a"` | `view.gd` `_clear`, `_feel`, `_both`. [Before and after](pictures/qa6-wall.jpg) | Yes |
| **A wall that runs beside him melts, and the meadow stands in the room** | The hall in the first village: `tp 382,76.3,1.57` | `thing.gdshaderinc` `FADE`: only what he stands behind melts | Yes |
| **The fire burns in the kettle** | Any house with a kettle: 18 at home, some 280 in the south | `village.gd` `_logs` | Yes |
| **A new weapon is not seen in his hand**, and he strikes a two-handed blow with the shield on his arm | Throw the last axe, then be given a weapon: it lands in the empty place of the hand | `play.gd` `stow` | Yes |
| **A cloak over mail breaks into lumps**, stripes torn, the coat through it | Any cloak over mail, a padded or a thick coat | `figure.gdshader`, `hang.gd`, `hero.gd` | Yes |
| Sacks stand in the back door of nineteen houses | The broad house, from behind | `south_kit.py` | Counted: 19, now 0 |
| Eaves and drifts inside the neighbour's house | Lane B in Skuggaby, two pairs | `north_town.py` | Yes |
| The tower's stair goes across both doors of the Bell Church; a table stands in its font | Go in | `city_church.py`, `south_kit.py` | Yes |

### The ground and the sea

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| **A straight line across the whole southern sea** | Look out from any height: the bed ended at three metres, forty metres off every shore | `water.py` `_finish` | Yes |
| **Cobbles, ice and foam torn into threads** | Far from the middle of a water: numbers too large for the pattern | `common.gdshaderinc` `lots` | Yes |
| **Teeth of snow a man high through the terraces' walls** | Skuggaby, below every lane | `north_lay.py` | Yes |
| Houses hang over the slope | 25 in the city; now on dry stone | `water.py` `_underpin` | Yes |
| Stairs stand out of the steep lanes as blades | The street goat: `water=south play="tp 41.6,152.6,-2.09; wait 60; snap a"` | `south_town.py`: they lie with the slope | Yes |
| A heap of cobbles against a house's front | `tp -57.4,221.9,-0.31` | `south_city.py` `lay` | Yes |
| Dark strokes in a row on a steep bank: seaweed, drawn out | Vesterborg's basin, `tp -1236,30,0` | `ground.gdshader` | Yes |
| The quay's harbour bed stands up through the water | The Long Quay | `south_town.py` | Yes |
| A sty hangs three metres over a steep yard, its pen in the next house | `looks="a:-1,17.5,268,-2.2,0.6"` | `south.py`: a hen house where the pen would run out over the slope | Yes |
| Tarwick burns tar on green grass, the kettle beside the fire | `tp 204,193,0.6` | `south_country.py` | Yes |

### Before the eye, and the boards

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| A fire close before the eye fills the picture | Stand with a brazier behind him | `flame.gdshader`: it thins out as its post does | Yes |
| The small map and its quest peep out behind the board of pieces | Build at 1920 by 1080 | `mini.gd` | Yes |
| A rune's saying runs in under the buttons | Trying runes from the arena | `ui/runes.gd` | Yes |
| The hut on the fell is announced as "hut" | Walk up to it | `north_lay.py`: "The fell hut", `LORE?` | Yes |

## Left, the worst first (12)

| What a player meets | How to get it | What I would do | For |
| --- | --- | --- | --- |
| **He is out of the picture with a wall right behind his back** in small rooms (3 to 4 m): the eye stands 0.8 m beside him and no further back ([picture](pictures/qa6-hidden.jpg)) | `water=south play="tp 24,309,1.2; wait 60; snap a"`, the tower facing south | Turn a little towards him, or let the lens go wider there; it is a matter of feel, so tried by hand first | Angus, GD |
| **The city's shops are alike inside and bare**: a table, a barrel, some shelves | `tp 30.9,275.4,3.14`; `tp 9.5,182,3.14` | Three sets of wares (cloth, pots, food), as the smithy has its own | Vern |
| **Turf roofs are one flat bright green** from some 20 m on; near they are good | The market, `tp 2,300,3.0` | Straw and yellow in the far shape's colour | Vern; Murray, AD |
| **Kobbey is bare**: an island of snow and stone with little to go to | The north, sail west | One thing to find on it | Roy |
| Shafts of light under the smoke holes are strong for the blue dusk, like lamps | Skuggaby's lanes A and B by day | Half as strong | Roy, or Robin's eye |
| People walk through stalls or walls now and then, and six or so are still on their way home at half past eleven (seven faults) | `water=south bot=world` | Known: `docs/state/south.md` tells of it. The test stops by the clock after 500 s before it is through | Vern |
| Sword and long knife hang bare at his hip | Any sword worn, from behind | A scabbard | Murray, AD |
| Fish on the stall look like blue sausages | `tp -8,297,1.2` | A tail and an eye | Murray, AD |
| A lantern close before the eye is a big orange block, half melted | Skuggaby, lane A, walking past the first post | Melt it earlier | Murray, AD |
| A thin line of light over the panes in the weaver's house | As above | The pane a hand higher | Roy |
| Place names stand in a queue: he reads of the place before when he moves fast | Seen only when set down by a script | Only the newest | Angus, GD |
| Headings on the arena's pages of weapons and clothes are small, grey and slanted, elsewhere gold | The arena, second and third leaf | As elsewhere | Angus, GD |

## Tried by script, no faults

The eye (`eye_moves`, 92 pictures), clothes (`wear_test`), postures, the forge (`trade_test only=forge`), runes, the beasts of the cave, the small animals, the north by day (`world`), what hangs in the air (`footing`, home, north, south).
**Not finished:** what one can stand on in the south's houses (`tops_test`): stopped by the clock, no answer. **The forge failed once** (the hammer) when run after two other parts of the same test, and not by itself: he had been moved from his work.

## Looked at and right

The village's rite and his own; the Stair hall by hall; six ships from the deck, under sail and by lantern; the raids' and arena's boards in both sizes; Skuggaby by night and in snowfall, ten homes from inside; the head's hall; Vardey, Vrakey; Vesterborg, both villages, the castle, the churches.

## Rules I made on the way, for Angus, GD to judge

- The eye keeps 0.14 m from a wall's face, whatever its thickness; it comes nearer to him for it in log houses.
- A throwing axe gone, the next thing that lands in that place is in his hand at once.
- Houses in the city that hang over a slope stand on dry stone, not on fill or posts.
- Seaweed lies only where the shore is flat.
