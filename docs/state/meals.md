# Food and drink: how it stands

Angus, GD, 2026-12-30. **Built, not Checked.** Code: `game/src/meals.gd` (every number stands there and nowhere else), the board `cooking.gd` and `ui/making.gd`, the pictures `tools/ui/drinks.js`. Test: `bot=meals_test`, `bot=learnt`.

**Robin, 2026-12-30:** "The food shouldnt stack, it should use the buff of the latest food you eat." "I think we divide the food system to two different buffs, food and drink." "Better meat = More hp. Better drink = More stamina."
"Recipes then add more ingredients to also give extra boosts ... These need to be VERY BALANCED. They can not be overpowered. They should be small buffs." "it should be hard to survive without eating and drinking."
"Roast boar and venison should both require berries as well. 4 berries 1 meat." "Reduce the amount of berries you get from bushes."

- **One meal and one drink at a time.** The latest takes the other's place. They stand always in the same two places by his bars. Raw things are a mouthful: they heal a little and take no place, nor does the healing drink.
- **Without either he has 80 health and 80 breath** (it was 100 of each). A plain roast and a berry drink give the 100 the beasts and men were weighed against; the best dish of chapter 2 gives 124, the best drink 122.
- **Health comes back by itself**, 1 in five seconds in the wild, 1 a second by a burning fire when nothing hunts him; both Robin's wish, the second number mine.
- **A leap costs 6 breath** (Robin: "If you jump while running you dont spend stamina. Thats not right"). Without breath he still hops.
- **Bushes give two berries**, not three.

| Dish | Made of | Health | Besides | Learnt |
| --- | --- | --- | --- | --- |
| Grilled fish | 1 fish | +12 | | a fish held |
| Roast boar | 1 meat, 4 berries | +20 | | the meat held |
| Roast venison | 1 venison, 4 berries | +24 | | the meat held |
| Smoked fish | 3 fish, 2 wood, 1 salt | +20, 25 minutes | 1 health in 5 s | Saltvik's pot |
| Fish soup | 2 fish, 2 berries | +26 | 1 health in 5 s | the fisherman |
| Venison in leaves | 1 venison, 2 angelica | +30 | a sprint takes 10% less | a small quest |
| Venison skewers | 1 venison, 4 berries, 1 salt | +32 | runs 3% faster | Dagnysnes' pot |
| Boar stew | 1 boar, 1 mushroom, 2 berries, 1 salt | +34 | 2 health in 5 s | Brynjasmark's pot |
| Reindeer stew | 1 venison, 2 mushrooms | +40 | 1 health in 5 s, against the cold | a small quest in the north |
| Boar with apples | 1 boar, 2 apples, 1 salt | +44 | a sprint takes 8% less | a pot in the south |

| Drink | Made of | Breath | Besides | Learnt |
| --- | --- | --- | --- | --- |
| Berry drink | 4 berries | +20 | | berries held |
| Angelica broth | 2 angelica, 1 mushroom | +28 | breath back 10% faster | Brynjasmark's pot |
| Roseroot tea | 1 roseroot, 3 berries | +34 | jumps 6% higher | a small quest |
| Hot berry drink | 4 berries, 1 angelica | +36 | 1 health in 5 s, against the cold | Skuggaby's pot |
| Cider | 4 apples | +42 | runs 3% faster | Epleton's pot |

- **What it is worth in a fight** (by script, `beast_test only=duels who=start`): the starter island's boar has 84 health and 28 in a blow. In rags, unfed, who only hammers at it wins one of six, who answers half of what he sees four of six, who answers nearly all six of six. With a roast in him the second wins six of six; hammering alone wins one of six still, and six of six in leather with a shield (without the roast none).
- **Not verified:** how it feels to play for an hour, whether the berries are too few.
