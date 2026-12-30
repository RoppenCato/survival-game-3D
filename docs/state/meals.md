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
| Smoked fish | 3 fish, 2 wood, 1 salt | +20, 25 minutes | 1 health in 5 s | the pot at Saltvik |
| Fish soup | 2 fish, 2 berries | +26 | 1 health in 5 s | the fisherman |
| Venison in leaves | 1 venison, 2 angelica | +30 | a sprint takes 10% less | a small quest |
| Venison skewers | 1 venison, 4 berries, 1 salt | +32 | runs 3% faster | the pot at Havrestad, in the south |
| Boar stew | 1 boar, 1 mushroom, 2 berries, 1 salt | +34 | 2 health in 5 s | the pots of the big island |
| Reindeer stew | 1 venison, 2 mushrooms | +40 | 1 health in 5 s, against the cold | a small quest in the north |
| Boar with apples | 1 boar, 2 apples, 1 salt | +44 | a sprint takes 8% less | a small quest in the south |

| Drink | Made of | Breath | Besides | Learnt |
| --- | --- | --- | --- | --- |
| Berry drink | 4 berries | +20 | | berries held |
| Angelica broth | 2 angelica, 1 mushroom | +28 | breath back 10% faster | a small quest at Saltvik |
| Roseroot tea | 1 roseroot, 3 berries | +34 | jumps 6% higher | the pot at Alderholt, in the south |
| Hot berry drink | 4 berries, 1 angelica | +36 | 1 health in 5 s, against the cold | the pot at Skuggaby |
| Cider | 4 apples | +42 | runs 3% faster | the pots of the apple island, in the south |

- **One dish to an island's pots and one by a quest there** (Robin, 2026-12-30: "You also get too many cooking recipes too fast. There should be max one recipe to learn from a cooking pot on an island", "You can get one recipe from a pot, and one for a quest on the island"): `Meals.POTS`, `Tasks.TEACHES`. The big island: boar stew and venison in leaves;
  Saltvik: smoked fish and the broth; Tangholm: the fisherman's soup; the south's islands: cider, skewers, tea, and boar with apples by a quest; the north: the hot drink and the stew. Which where, mine. What an old save knows it keeps.
- **Over the fire** the board has two buttons, **Food** and **Drink**, each sorted by name (Robin, the same day); a gold point on the other where something new waits. `UiMaking.course`.

- **What it is worth in a fight** (by script, `beast_test only=duels who=start`): the starter island's boar has 84 health and 28 in a blow. In rags, unfed, who only hammers at it wins one of six, who answers half of what he sees four of six, who answers nearly all six of six. With a roast in him the second wins six of six; hammering alone wins one of six still, and six of six in leather with a shield (without the roast none).
- **Not verified:** how it feels to play for an hour, whether the berries are too few.
