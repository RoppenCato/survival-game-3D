# Chapter 2, as one who has never seen it

Wayne, QA, 2026-12-29. A bot (`game/tests/wayne2.gd`) began a new game in chapter 2 on the start screen and went on by the player's keys and by what the game itself told him: Arnor, the ship, Steinborg, the
jarl, the market, Skarvik by night, three fellows, home, the north, Skuggaby, the Warm Hall, the lodger, the hill, and Arnor again with the copper. Each leg goes on from the save the last one left.
**Some 55 minutes of play, 25 of them at sea in a first pass.**

**What this is not.** The bot does not stand and read, and knows the streets once it has the map's data. Ways it had gone once it jumped the second time; stone, wood and leather for the smithy were given
it, and pieces laid by the game's own calls. It fights a third of a second late and never loses heart. Nobody has heard or felt any of it. What was not played then is in "The second round" below. The hill was found by night and by its mark, not fought (Stan has that fight).

## What hurt most, worst first

| | What he meets | Proposal | Whose |
| --- | --- | --- | --- |
| 1 | **The sea.** Home to the mist 2 min, Steinborg to Skarvik 4.2, Steinborg to the mist 4.6, home to the northern mist 6.3 by night: holding W, nothing met ([picture](pictures/qa5-sea.jpg)). **Partly mended:** eight skerries with seals and cormorants in the south ([picture](pictures/qa5-mended.jpg), right), and his fellows speak | The way north round the big island is still bare for six minutes: let the mist take him on the side he leaves by, 300 m out, and something by the metre sailed (a sail, a wreck, rowers from Skarvik) | Angus, GD |
| 2 | **The first raid gives no silver.** Skarvik alone by night: 4 minutes, two barrels, 14 of 39 worth, all fish and salt. The first iron blade costs 24, a raid axe 30, a sword 40; everything he owns fetches about 20. Alderholt with three men: 6 to 7 minutes, 39 and 48 of 71, 19 and 24 silver | Four or five silver in Skarvik where the eye falls, not only in the eel barrel | Dale |
| 3 | **The city's shops are scattered and shut by dusk.** Estrid 50 s from the castle, Skjalm 82 s on, Bodil 103 s on; none has a sign or a mark on the map, and he comes from the jarl in the evening | A sign over each door and a small mark on the map once he has been there | Vern; Angus, GD |
| 4 | **"Broken peace" is never broken.** He may strike at anybody in Steinborg. I gave them words ("Put that away."), in Skuggaby Lorne, LD's; nothing follows. `c2.broken` is never set, so `line.gate.broken` and `line.onund.broken` are never heard | Decide: the gates shut to him for a day, or the lines go | Angus, GD |
| 5 | **Nine "!" at once.** A start in chapter 2 has all of chapter 1's small quests open: the rim of the small map is a row of "!" before he has met Arnor, who stands two steps off | Small ones of home water call only within 200 m until he has been south | Angus, GD |
| 6 | **The apple.** Mosa in the north wants an apple from the south: about 20 minutes of sailing there and back. **Mended in part:** Epleton had none to give; now three from anybody there, once a day, and a "?" on the map | Oddny in Skuggaby has two apples at a dear price, for who will not sail | Roy; Lorne, LD |
| 7 | **He is sent to Skarvik and woken to Skarvey**, 75 m from it, a hut worth 12: the first landing is the wrong one | Say the hut in the hint, or move it off | Dale; Vern |
| 8 | **The wrong way out of the Warm Hall.** He misses the stair up, goes down, and three crawlers have him in 24 seconds with chapter 1's gear | A lamp at the way up and none at the way down | Roy; Stan |
| 9 | **The end of Skuggaby's jetty is taken** by two moored boats; he runs his ship on the beach beside it | One berth free | Roy |

## The legs

"Nothing" is the longest time with nothing to do, take or meet.

| Leg | Minutes | What happened |
| --- | --- | --- |
| Start, Arnor, the ship | 2 | The corner showed a title and no key: he did not know E, M or H. Mended. A boar on the way to the shore |
| Over to Steinborg | 2.5 | 28 s from the landfall to the quay with the castle before him: the best sight of the south |
| Up to the jarl | 1.5 | 543 m, always uphill leads to Onund. His lines and the hints say enough |
| The market | 4 | See 3. What he sold by mistake was gone. Mended |
| Skarvik by night, alone | 4.2, and 4.2 at sea | One farmer felled, roused after 98 s, 175 s ashore. See 2. Aground once going off |
| Onund, three fellows | 4 | At four in the morning Onund sleeps with a "?" over him and E did nothing. Mended. Sven 15 s, Eskil 69 s, Dunstan 64 s on: well found |
| Alderholt with three | 6.9 | G and a number, and they come. They do the fighting: he lost 9 health in two raids. He slept in the farm's bed in the middle of it (mended, by Dale too) |
| Home | 6 | 1.9 km round the island; the crew goes up the hill by itself at dusk |
| The north | 8.2 | Fjord, snow, the lamps of Skuggaby: the best landfall of all ([picture](pictures/qa5-north.jpg)) |
| Grima, Mosa, the lodger | 6 | The lodger with chapter 1's gear: fell once with 178 of his 520 left, beat him in 50 s with two healing drinks. Hard and fair |
| The hill | 2 | 44 s from the town; found by its mark after dark |
| The copper home | 3 | See "Mended". Charcoal 4 s, a bar 2 s; from the ore to the anvil under two minutes when he has stone and wood |

**He fell** at the lodger, before the crawlers, and once on purpose. Nothing is lost by it, and his ship now comes after him.

## What was lovely

- Skuggaby from the water; the Warm Hall; Mosa's lines.
- The castle over the roofs when he first comes in; the map that draws the city's streets as he walks them.
- Three men going up a dark beach with him, quiet because he is quiet.

## Mended by me

| What | Where |
| --- | --- |
| First keys at a start in chapters 1 and 2; G told when he has a fellow; G and V in the settings | `main.gd`, `hird.gd`, `ui/settings.gd` |
| "?" on the map for what he has been told of; Mosa's apple opens at Grima's word and the hint says where Mosa is; the hill has its name | `ch2.gd`, `quests.json` |
| Apples in Epleton, two lines (**for Lorne, LD to judge**) | `ch2.gd`, `lines.json` |
| The smithy: no prompt at clamp, furnace and anvil; the hint and Arnor sent him to Eadric for what he does not need; "No furnace" said beside a furnace (**Lorne, LD: one line is mine**) | `ch1.gd`, `smithy.gd`, `glow.gd` |
| Arnor has a "?" when there is something to show him, and comes before the grass at his feet | `quests.gd`, `play.gd` |
| A merchant sells back for the same silver, the same day | `trade.gd` |
| Loot comes ashore by Steinborg's quay and Skuggaby's, not at home only | `raid_loot.gd` |
| Saved at the helm, he is at the helm again; fallen on a raid, his ship comes to his bed; how she comes off the sand is said | `play.gd`, `raid_site.gd`, `ship.gd` |
| No chest and no bed through a wall; "Asleep. Come back by day" for who has a mark | `raid_loot.gd`, `play.gd`, `folk.gd` |
| The fellows speak at sea (lines that were written and never used) | `hird.gd` |
| Skerries in the south; the city's streets on the map | `water.json`, `tools/world/south.py`, the map's shaders |

## Small things

- The skerries north of Akkerey push the mist some 150 m out, a quarter of a minute. Angus, GD
- G's orders come up as one lone "Ashore" while they sit in the ship: right, but the first time it looks like a button gone wrong. Dale
- "Sven sits on the Long Quay": I changed his hint, he was not where it said. Lorne, LD

## The second round: what stands beside the story

The same day, `game/tests/wayne3.gd`, some 65 minutes of play: each leg from a save that could be his then. [Four pictures](pictures/qa5-second.jpg).

| What | Minutes | What happened |
| --- | --- | --- |
| The yard and the great karve | 18 | Rane's errands 4.4, the stock carried 4.0, old pines on another island 3.5 (a wolf took 61 health), the slip and the launch 0.3, a trial sail; south in her, Signe joins, home, north and south again with four: 12.1 m a second at best |
| His own altar | 5 | A deer carried for 25 s, laid; the rite 36 s; the Hook taken, bound at his stones, loosed on a boar next morning, and it was summer |
| Thorgunna's keys | 3 | Onund 91 s from Tarwick, then Arnor: the best line of the round |
| Osric's bell | 10 | Grima, the copper lamp for his own house, Osric's last word |
| Skuli's noon | 9 | Joins, sails with him, stands in the sun at home, gives four torches |
| The cairn on Vardey | 3 | 104 s sail, 62 m on foot, the stone, blood, the North Road: lovely |
| The chapter's end card | 8 | Comes after the last of what carries it; nothing left hanging |
| Kirkholm by night, four fellows | 5.4 | 87 of 87 taken in 4.2 minutes ashore: 29 silver in his bag, a chest and a cross with 34 more under the deck. Nobody hurt, he lost 9 health. Roused by the altar's silver |
| Havrestad by night, four fellows, twice | 9.7 and 6.1 | 76 of 116 both times; the tribute chest (22 silver) unseen, then a fight: he at 71 and at 52, Eskil down once and up again. Carrying alone he was 8.4 minutes ashore; with "Carry" given under G 4.8 |
| Left and opened again | | Beast on his shoulders, beast on the altar, in the storm, the stones up, the rune just taken, on the wall, in the mist, just out of it, in the Warm Hall (he stands at its mouth), at home with his fellows, in a raid: hour, bag, health, crew, place and season compared |

### What broke, and is mended

| What | Where |
| --- | --- |
| **What a place remembers of a raid was gone each time the game was opened** (`guarded` was not among what a save gives back): whole and unsuspecting again. The same for his fellows being at home. Every bot now ends with a look at that | `play.gd`, `bot.gd` |
| **Saved in the middle of a raid,** the silver was his and lay there again, a stowed barrel too; who then sailed had raided nobody. The raid goes on now | `raid_site.gd`, `raid_half.gd` |
| **Nobody could go up on the walls of the south,** and "Up on the wall" could not be finished: every stair, every tower's door and every step in the walk was shut by the round ends of walls, the bends had holes, and nothing was marked as stone, so that the test had nothing to test | `south_kit.py`, `ch2.gd`, `walls.gd` |
| A ship went in under a jetty or the quay and stuck there; one that lay where he built a jetty was held for good | `hull.gd`, `boats.gd`, `boat.gd` |
| "A longer keel" was fulfilled by the karve he had; another kind could not be pressed on the yard's board while a ship was shown | `quests.json`, `shipyard.gd` |
| From the ship he stepped onto the very edge of a jetty and fell in; "Pat 's dog"; a fellow's head filled the rite's picture; snow on the cairn of which Snaefrid says there is none | `ship.gd`, `pets.gd`, `rite.gd`, `rune_cairn.gd` |

### Left, for somebody to decide

| | What | Whose |
| --- | --- | --- |
| 1 | **The sea to the north again:** home to Skuggaby 330 s, back 256 s, five minutes of it with nothing to do; the noon and the bell send him there and back. **Answered** the same day (2da7b608: out of the mist a short sail off where he last lay); not sailed again by me | Angus, GD |
| 2 | **A guard's rune with a spear in his hand can never be loosed:** right and left together is the throw, and the stone glows all the same. His usual weapon in chapter 2 is the spear. **Answered** (920b148b) | Angus, GD; Stan |
| 3 | **"Carry" is worth half the time** in a big place, and nothing tells him but the fifth sign under G. A fellow who has nobody to fight might ask: "Shall we carry?" **Answered** (920b148b) | Dale; Lorne, LD |
| 4 | Kirkholm gives some 60 silver for 9 health with four: more than both raids before it. Right for a church; it makes the smithy's prices small early | Dale |
| 5 | The walk on the walls has no inner rail: a step back and he is down 7 m, unhurt. A low stone he must leap would do | Vern |

**Not verified:** nobody has heard or felt any of it. The pieces for the yard were partly given (timber, sailcloth), ways once gone were jumped the second time. A save with a fellow down, with a great thing in his arms, or in the middle of Vesterborg's
raid was not tried by me; Angus, GD did the same day (`raid_saved`): Kirkholm's one guard stood there again, and what he bore was back where he had found it, both mended. `gates_test` put him down in a corner by the gate at -23, 185; mended too.

## To run it again

`sh tools/play.sh wayne2 title C:/folder` (the second round: `wayne3`), then the legs in `docs/state/testing.md`, each from the save before it. Legs that sail wait for `T=570 MOST=540 GODOT="--fixed-fps 60"`.
