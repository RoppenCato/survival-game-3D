# Food, drink and Rested: how it stands

Angus, GD, 2026-12-30. **Built, not Checked.** Code: `game/src/meals.gd` (every number stands there and nowhere else), the board `cooking.gd` and `ui/making.gd`, the pictures `tools/ui/drinks.js`. Test: `bot=meals_test`, `bot=learnt`.

**Robin, 2026-12-30:** "The food shouldnt stack, it should use the buff of the latest food you eat." "I think we divide the food system to two different buffs, food and drink." "Better meat = More hp. Better drink = More stamina."
"Recipes then add more ingredients to also give extra boosts ... These need to be VERY BALANCED. They can not be overpowered. They should be small buffs." "it should be hard to survive without eating and drinking."
"Roast boar and venison should both require berries as well. 4 berries 1 meat." "Reduce the amount of berries you get from bushes."

- **One meal and one drink at a time.** The latest takes the other's place. They stand always in the same two places by his bars. Raw things are a mouthful: they heal a little and take no place, nor does the healing drink.
- **Without either he has 60 health and 80 breath** (80 of each until 2027-01-01; every dish has given 20 more since, so fed he is what he was). A plain roast and a berry drink give the 100 the beasts and men were weighed against; the best dish gives 125, the best drink 122.
  **Who was whole without a meal is whole with it**: a dish gives at least the health it adds. A dish eaten in an older save is counted anew when it is opened.
- **Health comes back by itself**, 1 in five seconds in the wild, 1 a second by a burning fire when nothing hunts him; both Robin's wish, the second number mine.
- **A leap costs 6 breath** (Robin: "If you jump while running you dont spend stamina. Thats not right"). Without breath he still hops.
- **Bushes give two berries**, not three.

| Dish | Made of | Health | Besides | Learnt |
| --- | --- | --- | --- | --- |
| Grilled fish | 1 fish | +32 | | a fish held |
| Roast boar | 1 meat, 4 berries | +40 | | the meat held |
| Roast venison | 1 venison, 4 berries | +44 | | the meat held |
| Smoked fish | 3 fish, 2 wood, 1 salt | +40, 25 minutes | 1 health in 5 s | the pot at Saltvik |
| Fish soup | 2 fish, 2 berries | +46 | 1 health in 5 s | the fisherman |
| Venison in leaves | 1 venison, 2 angelica | +50 | a sprint takes 10% less | a small quest |
| Venison skewers | 1 venison, 4 berries, 1 salt | +52 | runs 3% faster | the pot at Havrestad, in the south |
| Boar stew | 1 boar, 1 mushroom, 2 berries, 1 salt | +54 | 2 health in 5 s | the pots of the big island |
| Reindeer stew | 1 venison, 2 mushrooms | +60 | 1 health in 5 s, against the cold | a small quest in the north |
| Boar with apples | 1 boar, 2 apples, 1 salt | +64 | a sprint takes 8% less | a small quest in the south |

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

- **Not verified:** how it feels to play for an hour, whether the berries are too few.

## Rested

Ross, 2027-01-01. **Built, not Checked.** Robin: "Rested buff is a great idea ... one for each cathegory. Maybe just decorations? Also we need to balance it with food." Robin's: it is faster recovery, never more health or breath; only decorations count; it is balanced with food. The rest is mine. Code: `game/src/rested.gd`, given by `rest.gd`, `play.gd` (`sleep`) and `keeps.gd`. Test: `ground=build bot=rested_test` (`part=arnor` without the ground, `part=look out=` pictures).

- **What it does:** breath comes back 30% faster (24 > 31.2 a second) and 3 health in five seconds, in a fight too, where none comes back otherwise. One such buff; a longer rest already in him is never cut short by a poorer one.
- **How he gets it:** sleeping till morning, waiting till night, or 8 seconds of Rest, in a bed under a roof with a burning fire in the same house. Arnor's bed gives it in chapter 0, and so does a camp (shelter of boughs, straw bed, a fire before it). A village's bed does where a fire burns within 9 m with no wall between: 41 of 42 at home, 57 of 70 in the north, **219 of 567 in the south** (the city's houses have few fires).
- **How long:** 12 minutes, and 2 more for each kind of thing by the bed, one of each counting: a light, a rug, a hanging, something on the wall, a shelf, something under a beam, a wall bench, flowers, a trophy. All nine give 30. Same house, same storey, within 9 m; what stands beyond a wall or in the loft does not count.
  All nine can be made of home water's things (by my reading of what they cost). The carved bed and Thorgunna's keys by the door each count as one thing more; the seat in the Warm Hall gives 15 minutes, 25 the better one. Their own buffs are gone, and in an old save they become Rested.
- **What he sees:** under the bed's choices how long it would be; resting, a card with what is there and what would make it longer, the same over its sign beside food and drink; the first thing of a kind laid by a bed he sleeps in says "Rested lasts longer here: a rug", once.

## What food and rest are worth in a fight

**The aim:** with neither, who answers half of what he sees coming loses more often than he wins and who answers nearly all still mostly wins; with both, who answers half mostly wins but is hurt, and who only hammers mostly loses.

`beast_test only=states n=24`, headless; won of 24 by who only hammers / answers half / answers nearly all. Food is a roast and a berry drink at home, a boar stew and angelica broth in the south and the north. Of fights won, some five more or less are chance.

| Fight | with | before: neither | both | now: neither | food | rested | both | health lost now, neither > both |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A boar of the first island | wooden sword, rags | 0 / 22 / 23 | 0 / 20 / 24 | 0 / 22 / 23 | 24 / 24 / 24 | 0 / 22 / 23 | 24 / 24 / 24 | 63 / 32 / 10 > 84 / 33 / 7 |
|  | wooden sword, leather, shield | 0 / 24 / 24 | 24 / 24 / 24 | 0 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 63 / 14 / 3 > 63 / 17 / 3 |
| A wolf of the cave | wooden sword, rags | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 18 / 6 / 5 > 18 / 10 / 3 |
| Two wolves of the cave | wooden sword, rags | 10 / 20 / 24 | 17 / 20 / 24 | 13 / 23 / 24 | 18 / 23 / 24 | 10 / 23 / 24 | 21 / 24 / 24 | 49 / 35 / 6 > 69 / 26 / 8 |
|  | wooden sword, leather, shield | 13 / 21 / 24 | 17 / 24 / 24 | 18 / 23 / 24 | 24 / 24 / 24 | 20 / 24 / 24 | 24 / 24 / 24 | 44 / 26 / 6 > 44 / 23 / 1 |
| A boar | wooden sword, rags | 0 / 22 / 24 | 0 / 22 / 24 | 0 / 5 / 19 | 0 / 11 / 22 | 0 / 6 / 20 | 0 / 9 / 23 | 81 / 71 / 34 > 135 / 95 / 30 |
|  | wooden sword, leather, shield | 0 / 24 / 24 | 24 / 24 / 24 | 0 / 12 / 24 | 0 / 17 / 24 | 0 / 15 / 20 | 0 / 17 / 23 | 61 / 37 / 4 > 122 / 47 / 9 |
|  | flint spear, leather, shield | 24 / 24 / 24 | 24 / 24 / 24 | 0 / 16 / 22 | 0 / 16 / 24 | 0 / 16 / 24 | 0 / 24 / 23 | 61 / 33 / 9 > 122 / 30 / 14 |
| A wolf alone | flint axe, leather, shield | 24 / 24 / 24 | 24 / 24 / 24 | 14 / 23 / 24 | 24 / 24 / 24 | 13 / 23 / 24 | 24 / 24 / 24 | 54 / 21 / 4 > 55 / 24 / 2 |
|  | flint spear, wolf-skin, shield | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 10 / 9 / 2 > 10 / 12 / 4 |
| Three wolves | flint axe, leather, no shield | 0 / 6 / 23 | 0 / 12 / 24 | 0 / 8 / 23 | 0 / 8 / 24 | 0 / 4 / 24 | 0 / 11 / 24 | 65 / 69 / 26 > 109 / 104 / 32 |
|  | flint axe, leather, shield | 0 / 7 / 23 | 1 / 12 / 24 | 0 / 6 / 23 | 0 / 14 / 24 | 0 / 8 / 21 | 0 / 18 / 24 | 66 / 72 / 23 > 111 / 95 / 20 |
|  | flint spear, wolf-skin, shield | 2 / 12 / 24 | 9 / 20 / 24 | 0 / 9 / 24 | 7 / 23 / 24 | 4 / 13 / 22 | 8 / 19 / 24 | 64 / 67 / 19 > 99 / 70 / 17 |
| The Old Man | flint spear, wolf-skin, shield | 0 / 1 / 20 | 0 / 14 / 24 | 0 / 3 / 15 | 0 / 5 / 21 | 0 / 1 / 18 | 0 / 9 / 24 | 74 / 78 / 54 > 149 / 143 / 39 |
| A boar of the south | flint spear, wolf-skin, shield | 18 / 24 / 24 | 24 / 24 / 24 | 0 / 13 / 22 | 0 / 20 / 24 | 0 / 16 / 24 | 0 / 20 / 24 | 78 / 50 / 9 > 129 / 37 / 8 |
|  | forged sword, mail, shield | 10 / 23 / 24 | 24 / 24 / 24 | 0 / 16 / 22 | 0 / 20 / 24 | 0 / 13 / 22 | 0 / 22 / 23 | 72 / 26 / 9 > 139 / 38 / 15 |
| Three wolves of the north | forged sword, north's furs, shield | 1 / 15 / 24 | 9 / 23 / 24 | 3 / 17 / 23 | 9 / 21 / 24 | 0 / 12 / 23 | 6 / 20 / 24 | 62 / 58 / 23 > 116 / 82 / 15 |
|  | bearded axe, long mail, shield | 0 / 16 / 24 | 0 / 21 / 24 | 0 / 12 / 24 | 1 / 24 / 24 | 0 / 12 / 24 | 2 / 22 / 24 | 64 / 66 / 22 > 126 / 87 / 13 |
| A swordsman | forged sword, mail, shield | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 7 / 5 / 2 > 7 / 7 / 1 |
| An axeman and a spearman | forged sword, mail, shield | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 21 / 11 / 1 > 20 / 9 / 2 |
| A swordsman, an axeman and a spearman | forged sword, mail, shield | 23 / 24 / 24 | 24 / 24 / 24 | 13 / 23 / 24 | 24 / 24 / 24 | 22 / 24 / 24 | 24 / 24 / 24 | 52 / 18 / 4 > 35 / 25 / 7 |
| A ship's captain | forged sword, mail, shield | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 24 | 24 / 24 / 23 | 24 / 24 / 24 | 23 / 19 / 2 > 26 / 18 / 4 |

**What was moved (2027-01-01, mine):** health without a meal 80 > 60; the home boar 84 health and 30 a blow > 110 and 54; the south's boar 132 and 46 > 170 and 92; on Arnor's island the deer's blow > 17, the cave's wolf 24 > 18 (the boar there keeps its 28, Angus, GD: at 21, which the table's first two lines show, who had eaten won by only hammering; at 28 it is 0 / 17 / 24 with neither and 0 / 23 / 24 with both), so that the first hour is no harder with the 60 he has there. The arena and the raid trials set him down fed, as before.

**Where the aim is met:** three wolves at home for one with a shield. **Nearly:** the north's wolves and the boars against one in armour: with neither, who answers half still wins about half or a little more (12 to 17 of 24), with both 17 to 24. Harder than the aim: three wolves without a shield, the home boar in rags and the Old Man, where he loses more often than he wins even with both (9 to 11 of 24).
**Where it is not:**
- **Men.** One in mail beats one, two or three of them in any state, and a captain. They are not touched, since each number of theirs is every raid's as well. Tried with their blows doubled (16 fights): three at once 5 / 13 / 16 with neither, 12 / 16 / 16 with both.
- **A wolf alone** is a warning and easy in any state; made heavier, three of them would be too much.
- **Rested by itself is hardly seen in who wins**: most of these fights are over before 3 health in five seconds counts. What it gives is between fights and in long ones, and it was not measured there.

- **Not verified:** how any of it feels in Robin's hands.
