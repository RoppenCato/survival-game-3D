# Chapter 2 seen with Robin's eyes: every place, every weapon, every ship and board, from behind him

Terry, QA, 2026-12-29. The south (the city, both villages, the harbours, the smaller islands, Vesterborg), the north (Skuggaby lane by lane, homes, the hall, the hut on the fell, Vardey, Kobbey, Vrakey, the Stair
hall by hall), by day, at dusk, by night, in rain and snow; at home the cave, the small beasts, the village's rite, his own altar, the yard and the smithy; twenty weapons and seven sets of clothes on him as he
runs, strikes, creeps and swims; six ships from the deck and under sail; every board at 3440 by 1440 and at 1920 by 1080. Some 900 pictures, taken where a script set him down, the doubtful ones looked at full size.
**Tried** "yes": seen wrong in a picture and right in a new one of the same place. Nobody has played it by hand, and I judged no numbers, no sound and no movement beyond what single pictures show.

## Mended (24)

### Holes, and things in each other

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| **He sees out through the wall, or at loose shards of stone**: the eye stood inside a thick wall | A log house in Skuggaby, a gate tower in the city: `water=south play="tp -4,352.8,3.14,11.4; wait 60; snap a"` | `view.gd` `_clear`, `_feel`: a wall counts as thick as it is, also one the eye only comes near | Yes |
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
| Tarwick burns tar on green grass, the kettle beside the fire | `tp 204,193,0.6` | `south_country.py` | Yes |

### Before the eye, and the boards

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| A fire close before the eye fills the picture | Stand with a brazier behind him | `flame.gdshader`: it thins out as its post does | Yes |
| The small map and its quest peep out behind the board of pieces | Build at 1920 by 1080 | `mini.gd` | Yes |
| A rune's saying runs in under the buttons | Trying runes from the arena | `ui/runes.gd` | Yes |
| The hut on the fell is announced as "hut" | Walk up to it | `north_lay.py`: "The fell hut", `LORE?` | Yes |
