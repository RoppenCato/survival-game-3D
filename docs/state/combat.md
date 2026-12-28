# Fighting and beasts: how it stands

Ross, 2026-12-28. Everything here is **Built**; nothing is Checked. The numbers are measured by script; how it feels in the hand is Robin's to judge.

**Robin, 2026-12-28:** "Work on the combat so it feels snappy and thrilling. When hitting or get hit you should 'feel the impact'. Its important it feels good." No shake of the picture, ever.

| File | What |
| --- | --- |
| `game/src/fight.gd` (`Fight`) | His blows, guard, parry, dash, bash, bow; what a blow weighs (`FEEL`); carrying, the table, butchering |
| `game/src/stance.gd` (`Stance`) | Poses laid over the figure's movement: spear, fist, bash, torch |
| `game/src/foes.gd` (`Foes`) | Wolves, the Old Man, men: tables `FOE`, `MEN`, `WAYS`, and how they think |
| `game/src/foe.gd` (`Foe`) | One creature: where it is, being struck, thrown, falling. Its figure is Keith's |
| `game/src/beasts.gd` (`Beasts`) | Who lives where, coming back; boar, deer and livestock |
| `game/src/edge.gd`, `bits.gd` | The blade's sweep, the marks, the parry's ring; blood, splinters, sparks |
| `game/src/arena.gd` (`Arena`) | The ring for trying fights |

## What a blow is

- **The same frame:** a press starts the stroke in the frame it comes. A press up to 0.32 s too early is kept and answered. A dash breaks out of any blow after one frame; the guard after 0.1 s once the blow has landed.
- **The blow lands where the blade is:** the edge is followed through its sweep, and the mark is put where it met them. He steps in up to 1.05 m by himself, so a light blow finds a foe 2.9 m off.
- **The held breath** (`FEEL.stop`): 0.055 s for a light blow, 0.095 the last of three, 0.12 a heavy, 0.13 a killing one. It begins 0.018 s after the blow (0.040 when he is struck), so what is held is a body already giving.
- **Along with it:** the struck one blinks pale, bends, shivers and is thrown about half a metre; blood or splinters; a sound; the eye goes 5 to 34 cm nearer, once, and glides back.
- **The chain:** sword and spear have three blows, the third stronger. Held left is the heavy blow (sword and spear). Axe and pick chop on what is in front (`Gather.strike`).
- **The guard:** raised 0.24 s or less before a blow it throws the blow back (0.19 against the Old Man): a ring, slow time, the foe opened. Earlier it is taken on the shield, or on the blade for more.
- **The dash:** no blow finds him while it lasts; begun 0.20 s or less before one it is a perfect one, and time goes slow.
- **Being hit:** he is knocked the way the blow went, blinks, and the edge of the picture on that side goes red for a moment. For 5 s after it he wins health back by striking one who stands open: 35% of what he deals, up to half of what he lost.
- **The bash** (left while guarding): the shield; without one the shoulder; **with a torch lit the fire is thrust at them** and a beast burns and runs.
- **The bow:** right draws (1.5 s), left looses.

## Those he fights

- **Every blow is told:** a drawing back of 0.34 to 0.98 s, seen and heard; it falls where it was aimed, and leaves them open after. (Second blows of a chain come after 0.20 to 0.24 s.)
- **They wait their turn:** two at once, men's blows at least 0.55 s apart, the others circle.
- **A player who only hammers is answered:** after three quick blows one more of them comes, sooner; a man stands the next light blow and answers it; shields go up more often; a cut wolf leaps back out of reach.
- **Wolves** keep 7.5 m from a held torch. **The Old Man:** a paw, a slam that shakes the ground round him, a rush from 5 to 9.5 m; a light blow does not stop him.
- **The boar** stands its ground, lowers its head for most of a second and comes straight; stepping aside of it leaves it open for 1.15 s, a parry for 1.9. **The deer** hears him at 4 m standing, 5 sneaking, 9 walking, 16 running, 20 sprinting; the wind counts for a third.
- **The hunt's end:** take up, carry, lay on the table with E, butcher with a second E.

## Measured

Health lost is of 100. **Skill** is the script player: how often he sees a blow coming and answers it (0: he only hammers). He answers about 0.15 s before it lands, give or take 0.05. 24 fights a row. He is not a person: he never panics, never misjudges a distance, and does not use the heavy blow.

| Weapon | lands after (s) | light | last of three | heavy | blows for a farmer (45) | a wolf (40) | a boar (58) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| bare hands | 0.12 | 3.0 | 3.1 | - | 15 | 14 | 20 |
| stone axe | 0.15 | 7.1 | 6.8 | - | 7 | 6 | 9 |
| wooden sword | 0.12 | 9.3 | 12.5 | 22.5 | 5 | 5 | 7 |
| cudgel | 0.15 | 7.5 | 6.8 | - | 6 | 6 | 8 |
| torch | 0.12 | 3.6 | 4.3 | - | 13 | 12 | 17 |
| stone spear | 0.13 | 8.5 | 13.2 | 14.1 | 6 | 5 | 7 |
| flint axe | 0.15 | 9.8 | 10.6 | - | 5 | 5 | 6 |
| flint spear | 0.13 | 10.8 | 13.8 | 14.9 | 5 | 4 | 6 |
| iron sword | 0.12 | 15.9 | 23.2 | 36.0 | 3 | 3 | 4 |
| raider's axe | 0.15 | 12.9 | 14.1 | - | 4 | 4 | 5 |
| raider's spear | 0.13 | 13.8 | 21.8 | 23.2 | 4 | 3 | 5 |

Hammering eight times a second, blows land at 0.12, 0.42, 0.77, 1.10, 1.40, 1.75, 2.08, 2.47, 2.82 s, with 55 of 100 breath left.

| Pressed before the blow | guard, shield | guard, blade | dash |
| --- | --- | --- | --- |
| 0.30 to 0.24 s | taken on it (2 lost) | taken on it (5 lost) | passed by |
| 0.20 to 0.04 s | thrown back | thrown back | slipped |

| Drawn | speed (m/s) | drop at 10 m | 20 m | 30 m | 40 m | harm, wooden bow | elm bow, flint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 25% | 28 | 0.45 | 1.81 | 4.07 | 7.23 | 8 | 14 |
| 50% | 33 | 0.33 | 1.32 | 2.97 | 5.29 | 12 | 21 |
| 75% | 37 | 0.25 | 1.01 | 2.27 | 4.03 | 20 | 33 |
| 100% | 42 | 0.20 | 0.79 | 1.79 | 3.17 | 30 | 51 |

| Fight | with | seconds | won, of 24, at skill 0 / .35 / .70 / 1 | health lost at the same |
| --- | --- | --- | --- | --- |
| A boar | wooden sword, rags | 5 to 7 | 24 / 24 / 24 / 24 | 14 / 9 / 6 / 0 |
| Three wolves | flint axe, leather, shield | 8 to 10 | 24 / 24 / 24 / 24 | 68 / 44 / 21 / 8 |
| Three wolves | flint spear, leather, shield | 8 to 9 | 24 / 24 / 24 / 24 | 68 / 50 / 21 / 2 |
| Four wolves | flint spear, leather, shield | 10 to 14 | 24 / 23 / 24 / 24 | 76 / 62 / 26 / 5 |
| A farmer | flint axe, leather, shield | 4 | 24 / 24 / 24 / 24 | 7 / 5 / 4 / 1 |
| A swordsman | flint axe, leather, shield | 6 | 24 / 24 / 24 / 24 | 21 / 18 / 7 / 7 |
| An axeman and a spearman | flint spear, wolf-skin, shield | 11 to 12 | 24 / 24 / 24 / 24 | 41 / 22 / 10 / 2 |
| Sword, axe and a bow | flint spear, wolf-skin, shield | 16 to 18 | 20 / 22 / 23 / see below | 76 / 71 / 46 / see below |
| The Old Man | flint spear, wolf-skin, shield | 22 to 38 | 0 / 7 / 18 / 23 | 152 / 124 / 91 / 42 |

- Health lost can pass 100 because some is won back during the fight.
- The last row for three men, and the axe against the Old Man above .35, were cut off by the clock in this run. The run before (16 fights a row, the same numbers): three men at skill 1 won 16 of 16 and lost 37; the Old Man over both weapons and two seeds, 64 fights a row, won 0 / 18 / 44 / 63.
- A row at skill 0 is one fight told 24 times: there is no chance in it.
- **Standing still among three wolves:** dead after 14 s in rags, 12 in leather, 15 in wolf-skin. With a torch held: no bite in 20 s, the nearest 7.6 m off.

**What it costs a frame** (all the game's own code, not the card's work; `cost_test.gd`): the empty ring 1.0 ms, one swordsman 1.3, four wolves 1.7, three men 1.5, twelve men 3.3 (worst 4.8).

## Trying it and testing it

- **The ring:** `sh tools/run.sh arena=wolf:3 arms=flintAxe,flintSpear,torch wear=leather shield=1 hard=game`. `hard`: still, mild, game, fierce. From a menu: `Arena.start()`, then `Arena.begin({"wolf": 3})` or `Arena.rounds()`; Enter fights again. Nothing in it is saved (`Play.keep` is false there).
- **In a played piece** (`play="..."`): `ring wolf:2`, `arm flintAxe` or `arm none`, `shield 0`, `wear wolf`, `torch 1`, `at 1.8 wind0` (the first foe so far off, drawing back blow 0), `all charge`, `aim`, `weak 3`, `film name 5,4,900` (moments side by side), `tell name`.
- **The tables:** `L=200 T=170 sh tools/run.sh bot=fight_test only=pack n=24 most=150 out=C:/folder`; the parts are blows, parry, bow, boar, pack, still, men, bear, four. **The cost:** `bot=cost_test`.
- **In the game itself:** `sh tools/play.sh play0 boar C:/folder`, `play0 deer`, `play1 pack`, `play1 old`.
- **Faults of the measuring, found and mended:** the script player saw a blow only while it was drawn back, not on its way, so his skill meant nothing; and a death left "wake at home" waiting, which went off in the next fight. All tables from before that were thrown away.

## Seen at 3440 by 1440, and not seen

- **Seen, in strips of pictures:** light, last and heavy blows of the sword; axe, cudgel, spear, fists; block, parry, a killing blow, being hit; the bash with shield and torch; wolf, bear, boar, farmer, swordsman, spearman, berserker, archer; chopping a birch; a body lying on a slope. At 1600 by 900: boar and deer carried and on the table.
- **Not seen:** the perfect dash's slow moment, the captain, a burning wolf for longer than the first blow, fighting in shallow water, hens and cattle struck.

## Not good yet

- The shoulder and shield bash still lunge very deep, one leg stretched far behind.
- A spearman's point stops about a hand short of the chest when it counts.
- The ink's lines are drawn over the white ring of a parry.
- Tall grass stands up through one who lies dead (the grass does not know of him).
- A beast on fire has sparks, no flames.
- By night, away from a fire, wolves are almost black on dark grass: the marks show where they are, the beasts hardly do.
- The "E Pick up" prompt and the quest plaque show in the middle of a fight.

**An idea, not built:** a boar that charges into a tree or a wall stuns itself. Now it is only turned aside by it; the browser version did the same.
