# Chapter 1, walked, rowed and fought

Wayne, QA, 2026-12-28. A bot (`game/tests/wayne1.gd`) took the bag and the clothes the end of chapter 0 leaves him with, and went from the landing to the open sea in
15 legs, each from the save the last one left. No jumping about, no filled health, the clock moved only by sleep and play: **67 minutes, 8.9 km on foot, 7.2 km rowed,
1.1 km sailed, day 2 at seven in the morning to day 4 at night.**

**What this is not.** The bot knows where everything lies and never stands reading, so a player takes longer. It walks, rows, fights, chops, talks and fishes with the keys and
the mouse, a third of a second late; but laying pieces, chests, putting on clothes, throwing things away and the row for the loom's parts it did by the game's own calls, with a pause for the hand.
Nobody has heard it or felt it. **A fault of my own:** through the first run the bot hardly ever saw a foe wind up, so it did not guard. The saves come from that run; the
numbers for the night and the Old Man below are from new fights after I mended it. In the cave he has no shield yet.

## The ten that hurt chapter 1 most, worst first

| | What a player meets | Proposal | Whose |
| --- | --- | --- | --- |
| 1 | **The sea is 27 of the 67 minutes, and long parts of it are empty.** Out to the old pines 309 s (200 s with nothing to do or meet), Tangholm to Saltvik 306 s, Ulfar's island 206 s. It is beautiful, and it is holding W. What did come: porpoises twice, a barrel with salt and smoked fish, a sail far off | Something by the metre rowed, not by chance alone: every 300 m or so a thing afloat, a skerry with seals, a boat that hails him. Or a small sail for the rowing boat from the first flax | Norm, Glenn; Robin for the sail |
| 2 | **"Ground of my own" could not be done.** With blood, stone and the quest in hand the claim stone was not on the building board: it wanted a workbench built first, and nothing says so. **Mended.** Still there: without a bench the six slots at the bottom are empty squares under the word "Workbench" ([picture](pictures/qa4-home.jpg), right) | Fill the six from what he may build: it is just six. Third hint: "By the stone a workbench, then a bed with a roof over it, and a fire." | Glenn (`builder.gd`, `BELT`); Lorne, LD |
| 3 | **Fish could not be landed by doing what Gamli says.** Letting go when he runs did not slacken the line: 32 casts, no fish. By sums outside the game, one in six at a third of a second. **Mended:** ten fish in eight casts, three minutes | Glenn should feel whether it is now too easy | Glenn (`fish.gd`) |
| 4 | **One wolf pack on the heels of another**, as soon as nine seconds after the last fell. He could not get one wolf home: the next pack had it off his back. **Mended:** two minutes of peace after a pack is beaten; he now gets three to six wolves home in a night | Judge the two minutes by play | Angus, GD (`ch1.gd`, `REST`) |
| 5 | **The first trip to Saltvik is for nothing.** Jorunn wants flint, pelts or leather; he comes with none, there is no flint on her island, and "the outer beaches" is no place on the map. Seven minutes with the way back | Her price as the first hint, and a "?" on the nearest flint beach once she has said it | Lorne, LD; Angus, GD |
| 6 | **The danger in the flax is walked past.** All 36 flax lie within 32 m of where he lands: four seconds of work. The Old Man was 138 m off and never seen | Flax only in the old fields round him, or one to a plant instead of two | Angus, GD |
| 7 | **The great works are over in a blink.** The sail, "a lot of patience", is six presses in no time at all. The ship the whole chapter is for: three presses of three seconds | A few seconds at the loom for each cloth; a night between the ship's three stages, Old Aslak come to look | Glenn, Angus, GD; Robin |
| 8 | **Carrying is the dullest thing on land.** A deer to the nearest table is up to 280 m at a walk: 100 s with only "Set it down" on the screen, and eleven leathers are needed for the ship alone. The hunting took 11 minutes | Carry at 4.2 m a second instead of 3.3, or deer nearer the villages | Angus, GD; Robin |
| 9 | **The bag is full on the first evening.** 22 kinds of things in 24 slots, and no chest before he has a home. The pelts and the blood he went out for lay in the dark by the table. He is told so, in one line | A chest he may use in the first village | Bruce, Clark |
| 10 | **A cupboard counts as a home.** Three walls, a door and a lid, two metres square, 26 seconds: "Ground of my own" is done ([picture](pictures/qa4-home.jpg), left) | Ask for four squares of roof, or leave it: Robin's to say | Robin |

## The legs

"Nothing" is the longest time with nothing to do, take or meet.

| Leg | Minutes | On foot, at sea | Nothing | What happened |
| --- | --- | --- | --- | --- |
| Landing and village | 1.6 | 260 m | 21 s | No "!" over anybody as he lands. With raw meat in the bag the pot offers only "Roast". No workbench here; the nearest is in Dagnysnes, 126 m east |
| The errand | 0.6 | 223 m | 14 s | Both hints and the "?" lead right. Sheep, cows, the mountain ahead: a lovely walk |
| Cave, wolf, blót | 4.0 | 646 m | 103 s | Five wolves in three fights with the wooden sword; over four runs he lost 43 to 85 health and never fell. Taking up the wolf puts the torch out: the way out is nearly black. The rite is 40 s and good |
| Salt | 3.3 | 327 m, 600 m | 70 s | For nothing, see 5 |
| Flint, back to Saltvik | 3.4 | 339 m, 692 m | 91 s | 27 flint in 28 s; axe, spear and arrows made on the spot; nine salt |
| Hunting | 11.0 | 2172 m, 680 m | 148 s | Three deer and two boars; ten leather. See 8 |
| Evening and night | 12.9 | 3315 m | 142 s | Shield, tunic and trousers at the bench. In three new nights a pack of three or four took 14 to 78 health; he never fell |
| The claim stone | 1.1 | 399 m | 32 s | See 2. Carving, blood and raising: ten seconds, and it looks right |
| Home, Aslak's sail | 2.5 | 474 m | 102 s | See 10. The old man slept indoors till seven; his "!" shows through the roof, which helped |
| Flax | 3.7 | 111 m, 1083 m | 209 s | See 6 |
| Old pines | 5.8 | 70 m, 1565 m | 200 s | The island is known by its trees from half a minute off. 18 timber in 33 s |
| Fishing | 5.6 | 130 m, 565 m | 123 s | See 3 |
| The loom | 7.8 | 336 m, 2026 m | 327 s | Into the sunset to Saltvik, home at dusk under the mountain |
| The ship | 0.7 | 68 m | 5 s | See 7. One birch would not fall in 20 s of blows, once; not found again |
| Out to sea | 3.3 | 19 m, 1143 m sailed | 191 s | Never aground. A shadow longer than the ship went under her in the dark |

**The Old Man**, tried apart (not needed for the ship): shield, flint spear, four roasts, no arrows first. Three fights of 41 to 46 seconds: he fell once with 41 of the bear's
480 left, and won twice with 5 and 39 health left. Very hard and fair. He wakes in the last bed he slept in, his boat with him, nothing lost.

**He fell nowhere else.** Apart from the bear only wolves hurt him.

## What was lovely

- **The sea at evening** and the row home under the mountain; **the shadow under the ship** ([picture](pictures/qa4-sea.jpg)).
- The first flint: one beach, and axe, spear and arrows are his within a minute.
- A pack by night with shield and spear: the best fight in the chapter.

## Small things

- The hint under the small map is thin white on a bright sky; at sunset it cannot be read (`qa4-sea.jpg`, right). Clark
- A beast on his shoulders is still gone after a save and a load (Terry, QA has it). Ross, Angus, GD
- He stands at the rite with sword and torch in hand; "Now we eat", and nobody eats. Bruce

## My ten from the first round, on today's game

| | | |
| --- | --- | --- |
| 1 | Spruce near the eye | Gone: fine sprays now |
| 2 | The light blow | Better: a broad sweep, and the sword is seen to its end; the struck man still gives little |
| 3 | Night without a torch | Gone: wolves and ground can be told apart |
| 4 | The boar's warning | Better: head down, and it scrapes up dust |
| 5 | Prompts on people and on him | Gone: "Set it down" stands low by the slots |
| 6 | Noon to sunset at the supper | Gone: they sit and eat, and the evening comes |
| 7 | Toy trees over the water | Gone |
| 8 | The eye behind his head | Gone when Arnor comes, the one place I looked |
| 9 | First blow on a tree | Gone: the eye is round before it lands |
| 10 | Roasting | Gone: spit and meat are seen from the side |

## Mended by me

| What | Where |
| --- | --- |
| E speaks to the one he looks at, and first to whoever has a word for him | `folk.gd`, `ch1.gd` |
| The dark in the cave's mouth reaches its lintel | `cave.gd` |
| Two minutes of peace after a pack | `ch1.gd` |
| The claim stone needs no workbench; after 4.4 a bed says "It is morning already", not "It is not dark yet" | `play.gd` |
| A line let go slackens | `fish.gd` |
| A new game, or another save, no longer begins in the last game's season and turns over eight seconds | `sky.gd` |

Again: `sh tools/play.sh wayne1 <leg> C:/folder` with `seed=3 react=0.33`; it begins from my trial saves 79 and 101 to 118, in order, so on another machine play from `village`.
