# People who live: what they do all day, and how good games show it

Keith, researcher for Angus, GD, 2026-12-31. Research only, nothing in the project changed.

**How sure a thing is.** A link means I read the page (or, where it says "second hand", only a search engine's summary of it).
**(mine)** means my own judgement, to be tried and measured. In table B every row carries a letter for its evidence: **F** a find or a text of the
time, **T** later Nordic farm custom carried back, **K** general knowledge I did not look up tonight. What I looked for and did not find stands at the end.

**Three facts from our own code that the rest builds on** (`game/src/folk.gd`, `hird_home.gd`, `play.gd`):
- An hour by day lasts **95 real seconds**; from dawn to bed is about 27 minutes. A stay at a work is 18 to 50 s, so half an hour of their day. He seldom sees more than 5 minutes of a village at a time: **what must hold is five minutes, not a day.**
- What people carry (`basket`, `bucket`, `firewood`) is **drawn at random** as they set out and is gone when they arrive. It comes from nowhere and goes nowhere. This is the cheapest great gain there is (rule 1).
- The villages (`Folk`) and the player's own fellows (`HirdHome`) are **two systems** with their own spots; the fellows know only sit, work, stand and talk. One shared list of spots and errands would serve both (rule 4).

---

## 1. The twenty rules that matter most

**1. An errand, not a spot: fetch, carry, use, put away.** She takes the bucket at her door, goes to the well, hauls, carries it home full, pours it in the trough, sets it down.
Every leg explains the next, and whoever crosses his path is on the way somewhere.
Source: Gothic's smith works in steps at several things of his forge ([Inside Gothic](https://ataulien.github.io/Inside-Gothic/DailyRoutine), the steps second hand); the chain through several legs is drawn out of that (mine). *Why:* three legs of one errand look like three activities and cost one.

**2. The thing knows how it is used, not the person.** Bench, well, loom and cooking pot each carry their own places, movement, tool, how many may use it and what it leaves behind. A new thing set down in the world is then used at once by all.
Source: "smart objects" and "smart areas" of the Kingdom Come team; with ready parts one man furnished a village with about 60 areas and 200 objects in two days ([paper](https://ar5iv.labs.arxiv.org/html/1508.00377)). *Why:* our worlds are made by rule; people must fit places nobody has seen before.

**3. Places coordinate, people do not haggle.** The fire decides who sits where, the hayfield how many rake; people only ask "is there something for me here?".
Source: same paper: seats, queues and card games were moved from the people into the place, because messages between many people were slow and hard to find faults in. *Why:* two on one stool and queues at a door are the commonest visible faults.

**4. One system for villages, city and his own home.** What he builds (bench, loom, chopping block, rack, fire, table) offers the same errands as in a village.
Source: players of Medieval Dynasty ask for just this: villagers who use the decorations one sets out, cook and wash after work; those who only sit or stand make the village feel shallow ([Steam](https://steamcommunity.com/app/1129580/discussions/0/4416424806096895732)). *Why:* he sees his building **answered**. It is the best reward for decorating there is.

**5. Two to four times as many places as people.** Second hand, and I could not open the page that says it: The Witcher 3 had about 200 places for 50 sailors in one harbour, so that everyone always had a choice (a talk with its designer in the magazine Edge, 2026, [retold here among others](https://www.gamesradar.com/games/the-witcher/the-witcher-3-lead-says-designing-for-player-curiosity-really-came-to-haunt-us-when-making-sure-it-felt-like-people-truly-exist-in-the-rpgs-villages/)).
*For us (mine):* 6 to 9 grown people want 20 to 30 places by day, 10 to 14 of an evening. If a place is taken, do something else and never wait (so does Gothic).

**6. Spread the clock.** Give each person their own shift of 10 to 40 minutes on every change of the day, and each place a highest number.
Source: in Shenmue a whole district once stood empty: all had gone to breakfast in one shop at the same minute and were stuck in it; the cure was a limit on how many went in ([Suzuki](https://www.gamedeveloper.com/design/yu-suzuki-recounts-the-making-of-i-shenmue-i-)). *Why:* when all rise from the fire at once one sees the machine.

**7. Four or five beats make a life.** One followed man in Red Dead Redemption 2: chops wood in the morning, feeds the beasts on a farm and eats there, a drink in the evening, plays mouth harp at the fire by his tent ([mein-mmo](https://mein-mmo.de/en/3-npcs-red-dead-redemption-2-einen-tag,286499)).
That was all, and it was written about round the world. *For us:* each named person gets one habit of an hour that is theirs alone (rule 8).

**8. Give each a habit nobody else has.** Ketil mends the same net on the same stone at sunset; Bera feeds the hens before anything else; Gorm walks his fence at noon.
Source: Shenmue's cosy feeling comes from small fixed habits, a prayer at the house altar each night, the same lunch place ([PC Gamer](https://pcgamer.com/the-secret-lives-of-shenmues-npcs)). *Why:* a habit one can predict is a friend; random is a crowd.

**9. The world goes on for itself, not round the player.** Do not start scenes because he came; let him walk into the middle of them, and let some end as he arrives.
Source: the sharpest criticism of Red Dead 2 is that its townsfolk are like puppets turning round the player, and that this breaks an otherwise perfect world ([Kotaku](https://kotaku.com/red-dead-redemption-2s-puppet-like-npcs-make-its-world-1830081078)). *How:* when a village wakes, set everyone somewhere **within** an errand (half of them walking), never at its start.

**10. But they notice him, a little.** Head and eyes first, the hands go on working; a nod; the body turns only if he stops within 2.5 m. No two at the same moment: 0.2 to 0.4 s of delay, each their own ([Game Developer](https://gamedeveloper.com/design/you-had-me-at-aaaahhh-on-the-importance-of-reactions-in-game-ai)).
*And scaled to the cause:* in early Witcher 3 every drawn blade sent the peasants running and mothers threw their babies down ([goha](https://www.goha.ru/kak-razrabotchiki-the-witcher-3-edva-ne-zashli-v-tupik-iz-za-realistichnogo-raspisaniya-npc-ljjYe3)). A drawn sword: they stop and look; a blow: they step back; blood: they run.

**11. They notice each other more than him.** They stop for a passing friend, watch a quarrel, look up when the smith drops something.
Source: Kingdom Come 2 lets people break off for a street brawl, a friend or a punishment on the square ([wccftech](https://wccftech.com/kingdom-come-deliverance-2-dev-talks-about-dynamic-npc-routines-and-emergent-storytelling-for-side-quests/)). *Cheap form (mine):* two who pass within 2 m both turn the head and one lifts a hand.

**12. Weather and season change WHAT, not only WHERE.** Rain: under the eaves with handwork, children in the doorway, someone runs to take in the washing. Not everyone gone.
Source: Stardew Valley gives people a wholly other day when it rains and other days each season ([wiki](https://stardewvalleywiki.com/NPCs), [Destructoid](https://vip-develop.destructoid.com/?p=641145), second hand). The trap: a Skyrim mod warned that with its weather part on, nobody ever seemed to leave home in a rainy region ([Nexus](https://www.nexusmods.com/skyrimspecialedition/mods/12811), second hand).
**Ours sends everyone but the priestess and the elder to a hearth today** (`Folk._pick`): the village dies in the rain. Keep a third of them out or under a roof edge (mine).

**13. Never the same thing twice in one view,** but for work done together (haymaking, rowing, a feast), where being alike is the point. Two people chopping in time is worse than nobody chopping.
Source: people find repeated movements out, and a copied movement is not hidden by putting it on another body; copied **looks** are found faster still, but colour, facing and movement hide them ([Clone attack](https://research.gold.ac.uk/id/eprint/15203)). *How:* start each loop at a random place, speed 0.92 to 1.08, mirrored where the tool allows.

**14. Spend variety on heads and shoulders.** That is where eyes land first, whatever the age, size or clothing ([Eye-catching crowds](https://www.tara.tcd.ie/items/9ffa2d7e-2a7a-4da5-8082-071b60ca0471), second hand). Hats, head cloths, hair, shawls, a child on the shoulders, a yoke: before new trousers.

**15. The thing in the hand tells the story.** A rake, a full bucket, a child on the hip, a goose under the arm. If only one thing can be afforded, a new prop in an old movement beats a new movement with empty hands (mine).
Source: Ubisoft's rule for the many: they tell their story by what they do, not by what they say ([Ubisoft](https://news.ubisoft.com/en-us/article/1fBJdvSr4f7pMNH3EQ8Z2Y/assassins-creed-origins-building-living-worlds-through-artificial-intelligence)).

**16. Work leaves a trace, and the trace is there when nobody is.** Chips round the block, wet stones by the well, a half-mown meadow, smoke, washing that is out at noon and in at dusk. *Why (mine):* one arrives between two errands more often than during one. A trace tells of people for nothing, at any distance, and in the wild it is the invitation.

**17. Talk is seen first, heard second.** Two standing turned a little to each other, weight on one leg, one speaks with the hands and the other nods. Written lines rarely: 12 to 20 s between any two in earshot, 25 to 40 s for idle remarks on the way, remember each speaker's last 3 to 5 lines ([bark timing](https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/)).
Write them as the middle or end of a talk one happened upon ([Game Developer](https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks)). **A plain line can come ten times; a witty one is spent after two** ([Game Developer](https://gamedeveloper.com/design/you-had-me-at-aaaahhh-on-the-importance-of-reactions-in-game-ai)).

**18. Rest is an activity.** Sitting on the step in the sun, leaning on a fence, looking at the sea, stretching the back after digging. About 6 parts work and carrying, 2 parts rest, 2 parts being with others (mine). RimWorld's people ask for a seat to eat on and time to look at clouds and stars ([Wikipedia](https://en.wikipedia.org/wiki/RimWorld), second hand).
Villages where all always work feel like machines, where all stand about like a stage.

**19. Pay by distance.** Origins has three states: within 80 m whole and every frame; seen farther off, every second frame (once a second if out of sight); beyond sight, only a note of where he is, renewed every 5 to 15 s ([Ubisoft](https://news.ubisoft.com/en-us/article/1fBJdvSr4f7pMNH3EQ8Z2Y/assassins-creed-origins-building-living-worlds-through-artificial-intelligence)).
Kingdom Come 2 does the same for 2,400 people, half of them in one city, and hides it from those who write the days ([GDC, the talk's description](https://gdcvault.com/play/1035718/Supporting-Thousands-of-NPCs-in)). Thinking is cheap (under 1 ms for 30 full people in the first one, same paper as rule 2); **drawing and finding the way are what cost.** Let one person a frame choose, as ours does already.

**20. Good is not noticed; only faults are.** Skyrim's people are more cleverly made than Oblivion's, yet people remember Oblivion's, for their oddities ([Nesmith](https://frvr.com/blog/news/elder-scrolls-designer-explains-that-radiant-ai-is-an-enormous-investment-for-bethesda-but-every-improvement-actually-makes-it-less-noticeable-to-players/)).
*So:* thirty activities that never go wrong beat eighty of which one walks into a wall. Each new one goes through `bot=folk_days` before the next is begun.

### What is seen from where (mine, out of rules 13, 14, 19)

| Distance | He sees | Worth making | Not worth making |
| --- | --- | --- | --- |
| 50 m | That somebody moves, the outline, smoke, light in a door, colour of cloth, sound of an axe | Walking people, big movements (scythe, axe, washing hung up), smoke, groups | Hands, faces, small tools |
| 15 m | What they do and with what, whether two are alike, whether feet slide | Tool, load, whole-body rhythm, different starts, heads turning | Fingers, thread, what is in the bowl |
| 3 m | The hands at the thing, the eyes, the name | Hands meet the thing, a glance, a nod, the thing changes (bucket fills, log splits) | More than two such changes for each activity |

### How many activities are enough

No maker gives a number that I could find. Reckoned from rule 13 and five minutes in a village of 6 to 9 people (mine): **5 errands of its own for each trade, 12 shared by all, 6 for the evening, 5 for rain, 4 for each season,
2 for each age (child, old).** That is about 45, of which one visit shows 10 to 14. A first rung of **18** (marked **1** in table B) already changes every village.
The number of new **movements** is far less: most of the table is made of twelve: haul, carry, pour, chop, stir, sit with small handwork, kneel and pick, rake and sweep, hammer, scrub, hang up, throw.

---

## 2. What people truly did (B)

**Stay** is in real seconds in our game (95 s is an hour of theirs). **1** in the first column: first rung. **Weather:** dry, any, or wet (done because it rains). Seasons: Sp Su Au Wi, or all. "Home": good for his own fellows as well.
**Sources** (a, b, c, d, e, h, q read; the others second hand): a [farm](https://www.hurstwic.com/history/articles/daily_living/text/Villages.htm), b [games](https://hurstwic.com/history/articles/daily_living/text/games_and_sports.htm), c [towns](https://hurstwic.org/history/articles/daily_living/text/Towns.htm), d [food](https://hurstwic.org/history/articles/daily_living/text/food_and_diet.htm), e [women, National Museum of Denmark](https://en.natmus.dk/historical-knowledge/denmark/prehistoric-period-until-1050-ad/the-viking-age/the-people/women/), f [fruit and berries, the same](https://en.natmus.dk/historical-knowledge/denmark/prehistoric-period-until-1050-ad/the-viking-age/food/fruit-and-berries), g [washing and combs](https://www.worldhistory.org/article/1840/viking-hygiene-clothing--jewelry/), h [music, National Museum](https://en.natmus.dk/historical-knowledge/denmark/prehistoric-period-until-1050-ad/the-viking-age/the-people/music), i [bone skates, Swedish History Museum](https://historiska.se/en/explore-history/history-hub/viking-age-ice-skates/), j [runes on everyday things](https://emidsvikings.ac.uk/blog/everyday-writing-in-runes-in-lincoln), k [toy boat](https://www.livescience.com/58456-1000-year-old-toy-viking-boat.html), l [children's swords](https://sciencenorway.no/archaeology-history-iron-age/viking-children-practiced-with-swords-and-quickly-grew-up-to-become-adults/1756610), m [tar](https://www.cambridge.org/core/product/F5FBC37E7F0124DBD30D550E98C42AEB), n [iron](https://www.oocities.org/darrellmarkewitz/ironnote.html), o [leaf fodder](https://link.springer.com/article/10.1007/s10457-024-00994-9), p [stockfish](https://www.cam.ac.uk/research/news/dna-from-viking-cod-bones-suggests-1000-years-of-european-fish-trade), q [daily life](https://norse-mythology.org/daily-life-viking-age/), r [women herders](https://research.ucc.ie/en/publications/temporary-freedoms-ethnoarchaeology-of-female-herders-at-seasonal/), s [textile work](https://www.sciencenews.org/article/textile-archaeologists-use-ancient-tools-weave-tapestry-past), t [glass beads](https://www.exarc.net/sites/default/files/2026-02/Kicking%20Ash%2C%20Viking%20Glass%20Bead%20Making%20_%20The%20EXARC%20Journal.pdf).

| # | Activity | Who | In the hand | Where | Stay | Season | Weather | With | Trace | Ev. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | **Water, fire, food** | | | | | | | | | |
| 1 **1** | Haul water, carry it home, pour it out (Home) | women, children, anyone | bucket, or two on a yoke | well, brook, then trough or door | 12 + walk + 5 | all | any | alone, talks at the well | wet stones, full trough | K |
| 2 **1** | Split wood, then stack it under the eaves (Home) | men, big boys | axe, then an armful | chopping block, woodpile | 40 + 15 | all, most Au | dry | alone | chips, a growing pile | K |
| 3 **1** | Fetch wood from the pile to the fire | children, old | armful | pile to hearth or yard fire | 8 | all | any | alone | fire flares, smoke | K |
| 4 **1** | Stir the pot, taste, add something (Home) | women; men when away | ladle | cauldron over the fire | 35 | all | any | others come and look | steam, smell of smoke | F d |
| 5 | Bake flat bread on a pan | women | long pan, dough board | embers | 45 | all | dry or inside | child beside | stack of bread on a cloth | F d |
| 6 | Grind grain | women, thralls | handle of the quern | by the door or indoors | 40 | all | any | two take turns | flour on the ground | F a |
| 7 | Brew ale | women | paddle, bucket | big tub in the yard | 40 | Au, before Yule | dry | two | steam, barrel | F d |
| 8 | Churn butter | women, girls | plunger churn | door step, shade | 45 | Su | any | alone, sings | tub, a cat near | F a (butter), K (tool) |
| 9 | Gut and split fish | fishers, women | knife | board by the shore | 40 | Sp Su Au | any | two or three | gulls, scales, basket | K |
| 10 **1** | Hang fish on the rack | fishers | fish in pairs | drying rack | 30 | Sp best | dry, cold wind | two | full rack, gulls | F p d |
| 11 | Smoke meat, tend the smokehouse | old man, woman | alder wood, hook | small smokehouse | 25 | Au Wi | any | alone | blue smoke from the roof | F d |
| 12 | Pick leeks, cabbage, herbs | women, children | knife, basket | kitchen garden | 30 | Su Au | dry | alone | gaps in the bed | K |
| 13 | Weed or water the beds | children, old | short hoe, scoop | garden | 35 | Sp Su | dry | two | dark wet earth | K |
| 14 | Feed hens, gather eggs | children, old | bowl of grain, basket | yard | 20 | all | any | hens come running | hens in a cluster | K |
| | **Beasts** | | | | | | | | | |
| 15 | Milk cow, ewe or goat | women, girls | wooden pail, stool | byre, fold, yard | 40 | Sp to Au | any | beast stands still | full pail carried in | F a q |
| 16 | Lead a cow or goat out, home at dusk | children, shepherd | stick, rope | byre to pasture | walk | Sp to Au | any | dog with | droppings, trodden way | F q |
| 17 | Fork hay to the beasts | men, boys | wooden fork | byre, rack | 30 | Wi most | any | alone | hay on the snow | F a |
| 18 | Muck out, cart the dung to the field | thralls, young men | fork, hand barrow | byre to field | 40 | Sp | any | two with the barrow | heaps on the field | F a q |
| 19 | Pluck or cut wool | women and men | hands, shears | fold | 50 | early Su | dry | one holds, one plucks | sacks and tufts of wool | K |
| 20 | Groom or saddle a horse, look at a hoof | young men | brush of twigs, bridle | by the rail | 35 | all | dry | alone | horse at the rail | K |
| 21 | Slaughter and hang meat | men, women | knife, tub | behind the byre | 45 | Au (Oct, Nov) | cold | three or four | hides on frames, ravens | F a |
| | **Field and meadow** | | | | | | | | | |
| 22 | Plough: one steers, one leads the oxen | two men | ard, goad | field | long, seen from afar | Sp | dry | two and oxen | dark furrows, birds | F a |
| 23 | Sow by hand | the farmer | seed cloth on the hip | field | 60 | Sp | dry, still | child with a clapper keeps birds off | even strokes | K |
| 24 **1** | Mow hay with a short scythe, whet it | men | scythe, whetstone | meadow | 60 | Su (mid Jul to Aug) | dry | row of two to four | mown strips | F a |
| 25 **1** | Rake, turn and stack hay | women, children, all | wooden rake, fork | meadow | 60 | Su | dry | many, singing | rows, ricks, racks | F a |
| 26 | Carry hay home | all | rope bundle, pack horse, sledge | meadow to barn | walk | Su | dry | two | wisps along the way | F a |
| 27 | Reap barley, bind sheaves | all | sickle | field | 60 | Au (Aug, Sep) | dry | the whole house | stooks on stubble | F a q |
| 28 | Thresh and winnow | men thresh, women winnow | flail, tray | barn door | 50 | Au Wi | any, winnow in wind | two in turn | chaff in the wind | F a q (thresh), K (winnow) |
| 29 | Cut leafy twigs, bind and dry | men cut, children bind | sickle knife, billhook | elm, ash, birch by the farm | 45 | late Su | dry | two | knotted trees, bundles | T o |
| 30 | Build up the stone wall or fence | men | stone, mallet, wattle | field edge | 45 | Sp Su | dry | two | new bright wood | F a |
| 31 | Dig a ditch | men, thralls | iron-shod spade | field | 45 | Sp Au | any | two | brown water, turf heap | F a |
| | **Cloth and hide** | | | | | | | | | |
| 32 **1** | Spin while standing, walking, watching a child | women, girls | distaff and spindle | anywhere: door, path, pasture | any | all | any | **with every talk** | none | F s (spinning), K (on foot) |
| 33 | Comb wool | women, old | two combs | bench by the wall | 40 | all | any | two | basket of rolls | K |
| 34 | Weave at the upright loom | women | sword beater | indoors, under a roof | 50 | all | any | two at a wide one | cloth grows | F s |
| 35 | Dye: lift cloth from the pot | women | stick, apron | pot in the yard | 35 | Su | dry | two wring it | coloured lengths on a line | K |
| 36 **1** | Wash clothes: beat, rinse, wring | women, girls | wooden bat | flat stone by brook or shore | 45 | Sp to Au, Saturday | dry | two or three | wet stones | K (Saturday: F g) |
| 37 **1** | Hang washing, take it in before rain | anyone | cloth, basket | line, fence, bush | 20 | all | dry | alone, runs at rain | **cloth moving in the wind** | K |
| 38 | Sew, mend, needle-bind mittens | women, old, sailors | needle, cloth | bench, step, boat | 45 | all, most Wi | any | in company | none | F e |
| 39 | Scrape a hide on a frame | men, women | curved knife | behind the house | 45 | Au Wi | any | alone | frames with hides, dog | K |
| 40 | Twist or lay rope | old men, boys | bast, hemp, hook | long yard, boathouse | 50 | Wi Sp | any | three | long rope stretched out | K |
| | **Wood, iron, craft** | | | | | | | | | |
| 41 **1** | Hammer at the anvil, back to the fire, quench | smith, boy at the bellows | hammer, tongs | smithy | 50 | all | any | two | sound at 60 m, sparks, steam | F a c |
| 42 | Whet a scythe, axe or knife | anyone | tool | grindstone | 25 | all, most Su | any | one turns, one holds | wet grey slurry | F a (whetstones) |
| 43 | Shape a plank with an axe | carpenter | broad axe, adze | beam on trestles | 50 | all | dry | two | long chips, timber on trestles | K |
| 44 | Mend a roof: turf, bark, straw | men | ladder, turf | roof edge | 50 | Su Au | dry | one up, one hands | ladder left standing | K |
| 45 | Tar a boat or a door | fishers, builder | pot and brush | beach, boathouse | 45 | Sp | dry | two | black shine, smoke | F m (tar), K |
| 46 **1** | Mend nets | fishers, old | netting needle | hung net, bench | 50 | all | any | two talk | nets on poles | K |
| 47 **1** | Whittle a spoon, peg or toy (Home) | men, old, boys | knife | bench, log by the fire | 45 | all | any | in company | shavings | K |
| 48 | Weave a basket or wattle | old, children | withies | bench, shade | 45 | Wi Sp | any | two | soaking bundle | K |
| 49 | Carve a post or a rune, step back and look | craftsman | chisel, mallet | post, stone | 45 | Su | dry | a child looks on | fresh pale cuts | F j (runes) |
| 50 | Comb-making, saw antler | comb-maker (town) | small saw, file | stall, workshop door | 50 | all | any | alone | antler ends, dust | F c (bone work) |
| 51 | Make glass beads | bead-maker (town) | rod, small furnace | open workshop | 50 | all | dry | buyers watch | glow, coloured rods | F t |
| 52 | Cast bronze, break the mould | bronze smith (town) | tongs, clay mould | workshop | 40 | all | any | two | broken moulds outside | F c |
| 53 | Sew shoes | shoemaker (town) | awl, leather | open door | 50 | all | any | customer barefoot | scraps | F c (leather) |
| 54 | Turn bowls on a pole lathe | turner (town) | hook iron | yard | 50 | all | dry | alone | ribbons of wood | K |
| | **Trade, harbour, town** | | | | | | | | | |
| 55 **1** | Look at wares, lift one, bargain, shake hands | buyer and seller | cloth, pot, knife | stall | 40 | Su most | dry | two, onlookers | none | F c |
| 56 | Weigh silver | merchant | small folding scales | stall, ship's side | 30 | all | dry | two watch closely | none | K |
| 57 **1** | Carry goods up from the ship | sailors, porters | sack, barrel, chest between two | jetty to storehouse | walk | Sp to Au | any | in a line | crates on the jetty | F c |
| 58 | Load a cart, lead ox or horse through | carter | whip, halter | street, gate | walk | all | any | people step aside | ruts | F c |
| 59 | Lay new planks in the street | men | mallet, plank | wooden street | 45 | Su | dry | two | pale new planks | F c (streets) |
| 60 | Throw out rubbish, sweep the step | women, boys | broom, basket | door to midden | 20 | all | any | alone | heap outside the shop | F c |
| 61 | Fetch bread or ale from a neighbour | child | covered basket | street | walk | all | any | runs, stops to look | none | K |
| 62 | Call out wares, or news from a ship | seller, sailor | horn, ware | square, jetty | 20 | Su | dry | a ring gathers | none | K |
| 63 | Stand watch, change the watch, walk with a torch | armed men | spear, torch | gate, wall, lane | beat | all | any | two at a change | moving light at night | K |
| 64 | Beg by the gate, get a crust | poor, old | bowl, stick | gate, church | 60 | all | any | someone stops | none | K |
| | **Children** | | | | | | | | | |
| 65 **1** | Chase: run, hide, laugh, change who chases | 3 to 5 children | none | green, between houses | 40 | all | any | together | hens scatter | K |
| 66 | Sail toy boats | children | carved boat, stick | pool, brook, shore | 45 | Sp to Au | any | two | a small boat left lying | F k |
| 67 | Fight with wooden swords | boys, girls | wooden sword, lid | yard | 30 | all | dry | two, one referees | stick left in the grass | F l |
| 68 | Follow at a grown one's heels, copy the work | small child | tiny tool | wherever mother is | as she | all | any | with one | none | K |
| 69 | Slide and skate on bone skates with a pole | children, grown | pole with a spike | frozen bay | 60 | Wi | dry | several | lines in the ice | F i |
| 70 | Skip stones | children, the hero? | flat stone | still water | 20 | Sp to Au | calm | two | rings | K |
| 71 | Throw snow, build a snow man | children | snow | yard | 40 | Wi | dry | several | the snow man stays | K |
| | **Old people** | | | | | | | | | |
| 72 **1** | Sit in the sun by the wall, look, nod | old | stick | bench on the south side | 90 | Sp to Au | dry | a second one joins | none | K |
| 73 | Tell a story with the hands | old, skald | horn, stick | fire, step | 90 | all, evening | any | children in a ring | none | F b (poetry), K (tales) |
| 74 | Rock or carry a small child | old, girls | child, cradle | door, bench | 60 | all | any | with | cradle by the door | F e |
| | **Body and leisure** | | | | | | | | | |
| 75 **1** | Comb hair or beard; plait another's | all | comb | step, bench | 25 | all, morning | any | often two | none | F g |
| 76 | Wash face and hands, throw the water out | all | bowl | by the door | 12 | all, dawn | any | alone | wet patch | F g |
| 77 | Bath day: steam house, run to the water | men, women apart | bucket, birch twigs | bath house by the shore | 40 | Saturday | any | several | steam, laughter | F g (Saturday), T (steam house) |
| 78 | Board game (hnefatafl) | men, women, children | pieces | barrel, bench, hall | 90 | all, evening | dry or inside | two and a looker-on | board left mid-game | F b |
| 79 | Dice and small stakes | sailors, guards | dice | upturned cask | 60 | all | dry or inside | three | none | F b (a die), K |
| 80 | Wrestle on the grass | young men | none | green | 35 | Su, feasts | dry | two and a ring | trodden circle | F b |
| 81 | Ball and bat | two sides of men, boys | bat, ball | level field, shore | 60 | Su Au, ice | dry | six or more | bats in a heap | F b, **rules unknown** |
| 82 | Lift the heavy stone, tug of war | men | stone, rope | green | 25 | feasts | dry | several | the stone lies there | F b |
| 83 | Play lyre, bone flute, pan pipe; others hum | player | instrument | fire, step, ship | 90 | all, evening | dry or inside | listeners | sound at 40 m | F h (lyre, flute) |
| 84 | Drink, fill the horn, laugh | all grown | horn, cup, jug | fire, ale house | 60 | all, evening | any | together | barrel, cups | F b d |
| 85 | Look out over the sea for a sail | all | hand over the eyes | jetty, hill | 15 | Sp to Au | any | alone | none | K |

**Not in this world** (K): knitting (needle-binding instead), spinning wheel, round hay bales, potatoes, maize, tomatoes, forks at table, playing cards, tobacco, horned helmets. Chess came only at the very end of the age (b).

### The day, the weather, the year

| Hour | What most do | Who breaks the rule |
| --- | --- | --- |
| 5 to 7 | Doors open one by one, wash, comb, water, first smoke, beasts out | The fisher is at sea already; the old one is up first |
| 7 to 9 | Work begins. **Morning meal in the middle of the morning** | The smith eats standing |
| 9 to 12 | The day's own work; washing and market in the best light | |
| 12 to 13 | A rest: bench, shade, a drink of water | Children play on |
| 13 to 18 | Work, errands between houses, boats come in | Bakers and cooks begin at 16 |
| 18 to 20 | Beasts home, washing in, pot on, **the evening meal** | The watch goes out |
| 20 to 22 | Fire, handwork, game, music, story; one by one home | Two stay last and talk low |
| 22 to 5 | Asleep; one window lit; the watch, a dog | Some nights somebody goes out to a sick cow with a torch |

**Two meals a day, not three:** one in the middle of the morning, one in the evening ([Hurstwic](https://hurstwic.org/history/articles/daily_living/text/food_and_diet.htm)). Ours eat at dawn and at noon (`Folk._meal`), and sit by the evening fire without a bowl. Moving the two to about nine and to about seven in the evening costs only numbers, and the evening fire, which he sees most, becomes a supper.

- **Light rain:** a third stay out with a hood up; two or three sit under a roof edge with handwork (38, 46, 47, 48); washing is taken in at a run; the smith, the loom and the byre go on.
- **Storm:** boats pulled up, one ties something down, all in; light under the doors, voices from inside. **Snow:** clear the door step, wood in, tracks between houses, children out **because** of it. **Heat:** shade, wading, sleeping dog.
- **Spring** dung, plough, tar the boats, lambs. **Summer** hay above all, wool, washing, trade, beasts to the summer pasture. **Autumn** harvest, leaf bundles, berries and nuts, slaughter in October and November ([names of the months](https://vestansaervikings.com/Viking_Calendar.shtm)), brewing.
  **Winter** thresh, handwork, ice fishing, wood by sledge, skates, long evenings.

### Errands ready to build (each a chain, with where it starts and ends)

1. **Water:** bucket at the door, well (wait if taken, talk), carry, trough or cauldron, bucket back.
2. **Wood:** block, split three, armful, woodpile; or woodpile, armful, fire, a poke with a stick, sit a moment.
3. **Washing:** basket at the door, shore, beat and rinse, basket heavy, line, hang four cloths. At dusk or rain the same backwards.
4. **Fish:** boat, basket, gutting board, rack in pairs, wash the hands in the sea.
5. **Smith:** charcoal from the heap, bellows, anvil, quench, look along the blade, lay it down, out for air.
6. **A thing mended:** farmer carries a broken rake to the smith, they talk, he goes without it; later that day he fetches it. (Two people, one story, no words.)
7. **Dinner carried out:** woman or child with a covered basket to the man in the field; he sits; empty basket home.
8. **Bread to the neighbour:** out of one door, in by another, back with something else.
9. **Beasts:** out at dawn, home at dusk, with a child, a stick and a dog.
10. **Market:** from home with a basket, stall, look, bargain, another stall, talk at the well, home with a full one.
11. **Ship:** up the jetty with a sack, two with a chest, set down by the storehouse, back empty, a drink at the cask.
12. **Kitchen:** garden, leeks into the basket, chop at the bench, into the pot, stir, call the others.
13. **The guard:** relieved at the gate, walks to the fire, sets down the spear, sits, eats, home.
14. **The child:** sent for something, stopped by a cat, by the pool, by friends, called home by mother's voice.
15. **At his own home:** a fellow takes a log from **his** woodpile to **his** fire, another sweeps **his** step, a third sits on the bench he set out yesterday. New things first: whoever is free goes to look at what was built today.

---

## 3. People outside the villages (C)

**The measure.** The Witcher 3's team aimed at something to see about every 40 seconds, deer or wanderers or foes ([TweakTown](https://www.tweaktown.com/news/59420/witcher-3s-40-second-rule-kept-players-engaged/index.html), second hand). At our run of 4.4 m/s that is 176 m. **But "something" is mostly beasts, views, ruins and traces; people are the rare part.**
Two warnings: a Witcher 3 designer regrets having filled a sea with marks in a hurry ([Nintendo Life](https://www.nintendolife.com/news/2022/07/witcher-3-dev-admits-he-overcrowded-one-map-with-too-many-points-of-interest)); and players of Red Dead 2 tire of its road meetings because **the very same** man is snake-bitten again and always pays with the same gift ([Steam](https://steamcommunity.com/app/1174180/discussions/0/601895327555927593)).

**How often (mine, to be tried):** the starter island in chapter 0: **nobody** (Robin's rule: no glimpses there); later one. A small island: one. The big island (600 m): three or four at a time, 150 m or more apart and as far from a village. By time: one meeting in 6 to 8 minutes of walking. Never two in sight of each other.
**Half of them live in a fixed place** (camp, weir, charcoal pit) and can be found again; half go along a way. None appears or goes away within sight. (The links in this table are second hand.) Moved to a new place each season, the same people, who then know him.

| Who | Seen or heard from afar | When he comes near | Why it adds | How often, where | Ev. |
| --- | --- | --- | --- | --- | --- |
| **A poor family's camp** (Robin's) | Thin smoke over the wood, a sail over poles, a cough, a child's voice | The child sees him first and runs to the mother; the man stands up, sees no threat, sits; the pot is nearly empty. He may leave food: next time they greet him, a new thing stands there | Says the world is hard without a dark scene; a kindness nobody asked for | one on the big island; from chapter 1 | K |
| **Fishermen in a boat** (Robin's) | Small boat lying still 60 to 150 m out, two backs, gulls, a line hauled in | One lifts a hand, they fish on; if his boat comes close they hold up the catch; they row home at dusk to **their own village's** jetty | Gives the sea a size; seen every day, asks nothing | one or two waters a day, at dawn and evening, never in storm | K |
| Man at a fish weir or with basket traps | Row of stakes in the shallows, a man wading | Lifts a trap, empties it, sets it back; talks of the water | A calm trade one can watch to its end | one, by a river mouth | F ([traps](https://wiki.vikingsonline.org.uk/Baskets), hobby source; old wooden weirs well known) |
| **Women and girls picking flowers, herbs, berries** (Robin's) | Bright cloth on a green slope, song or laughter | They straighten their backs, look, go on; a full basket; one gives him a handful of berries **once** | The brightest sight in the hills; ties to the season | Su flowers and herbs, Au berries and nuts; two or three together, dry days, morning, within 300 m of a village | F for bilberry, raspberry, hazelnut (f); K for the rest |
| Summer pasture: goat girl, small hut | Bells, a lure call over the valley, goats on a ledge | Goats come to him before she does; she churns or milks; a cup of milk | A second small "village" of one; the best place for evening light | one on the mountain's side, Su only; the hut stands empty in winter | F that such places were, T that girls kept them ([study](https://research.ucc.ie/en/publications/temporary-freedoms-ethnoarchaeology-of-female-herders-at-seasonal/)) |
| Charcoal burner | Heavy white smoke for days, black ground, a small bough hut | Sooty man sleeps badly, listens to the heap, throws a turf on a glowing hole; warns him off it | A strong picture, and tells where the smith's coal comes from | one, moves each season | K |
| Tar burners | Dark smoke, smell, stumps of pine, barrels | Two men split roots, one watches the pipe drip; may trade tar for food | Tar is wanted for ships: use and story in one | one, in the pine wood, far out: such pits lay up to 8 km from the farms and gave 200 to 300 litres a firing | F ([Hennius](https://www.cambridge.org/core/product/F5FBC37E7F0124DBD30D550E98C42AEB)) |
| Hunter with traps | A lone figure along the wood's edge at dawn, a snare, a pit with stakes round it | He lays a finger to his lips; shows which way the deer went; three hares on his belt | A man who does what the hero does | one, dawn and dusk; leaves snares as trace | F for pits and snares ([Norway](https://books.openedition.org/artehis/6682)) |
| Woodcutter with horse or sledge | Axe strokes, a pause, a tree falls; hoofs | The horse is loaded, he walks beside it all the way to the village's woodpile | A long errand one can follow; sound leads the ear | one near each village; sledge on snow | K |
| Pedlar on his way | Man with a pack frame, a bell on it, on the road between villages | Sets the pack down, opens it: needles, combs, beads, whetstones; news from where he was | Ties villages together; a moving stall | one in the whole water, another village each day | F that craftsmen travelled ([Mästermyr chest](https://en.wikipedia.org/wiki/M%C3%A4stermyr_chest), argued about), K for the pedlar |
| Wandering skald or pilgrim | One walker with a staff, singing or silent, at a grave or a cairn | A verse about the place, or about something the hero has done | Lets the world speak of his deeds | rare, one in a season; at a village fire the same evening | K |
| Bee-keeper | Row of straw hives by a hedge, smoke from a pot | Asks him to stand still; slow movements | Tiny, sweet, summer | Su, at the edge of a village | K (straw hives [likely](https://skjalden.com/viking-mead/), evidence thin) |
| Bog iron diggers | Two bent backs in a red-brown bog, a turf spade, heaps to dry | Show a red lump in the hand | Prepares the iron of chapter 2 without a word of teaching | one bog, Su Au | F for the ore ([Markewitz](https://www.oocities.org/darrellmarkewitz/ironnote.html)) |
| Funeral on its way | Slow line, a cart, no talk, a drum or a low song | Nobody greets; they let him pass or follow; he may stand still | The deepest quiet moment; must be rare to work | once or twice in a whole game | F for processions with wagons ([Oseberg](https://en.wikipedia.org/wiki/Oseberg_tapestry_fragments)), whose meaning is argued about |
| Wedding on its way | Music, bright clothes, horses with ribbons, children in front | They call him in; that evening there is a feast in the village they went to | Joy; the feast shows it was real | once a year, late Su or Au, dry day | K |

**What makes a meeting good (mine, from the two complaints above):**
- **Seen in three steps:** a sign (smoke, song, axe) at 100 m or more, a picture at 40 m, people at 10 m. Whoever does not care runs on and has still had something.
- **They were busy before he came and are when he goes.** No mark over them, no "help me!". Most want nothing at all; one in four may have something, and never the same thing twice.
- **They remember.** The second meeting is worth more than the first: the family has a roof now, the pedlar knows his name.
- **They belong somewhere.** The fisherman's boat lies at Saltvik in the evening. Whoever follows finds a home, not a man who vanishes.
- **A place with nobody there counts too:** the camp's cold ashes, the hut in winter, baskets forgotten on a stone.

---

## 4. Names over people (D)

**What I found.** Players dislike names that always hang in the air and like names that come for the one they look at, near.
- A World of Warcraft player calls a name over the target distracting and wants it gone ([forum](https://us.forums.blizzard.com/en/wow/t/how-to-remove-floating-name-over-current-target/1142496)); others complain of a flood of plates ([forum](https://us.forums.blizzard.com/en/wow/t/quest-mob-nameplates-always-on-now/2249360)) (both second hand).
- Where players themselves change it, they make one of three rules: **only what the crosshair is on, only within a cone before the eye, only within a distance** ([Dynamic Nameplates](https://www.curseforge.com/minecraft/mc-mods/dynamicnameplates)); another shows a name only when one looks at somebody up close ([Better Nameplates](https://www.modpackindex.com/mod/270466/miyos-better-nameplates)) (both second hand).
- **Unknown until told** is a wish among players of old-school role-playing games: show a question mark until he has said his name ([Obsidian forum](https://forums.obsidian.net/topic/75159-some-nags-with-the-realism), second hand).
- A player of Dragon's Dogma 2 wants marks over people gone during talks and scenes ([Nexus](https://www.nexusmods.com/dragonsdogma2/mods/433?tab=posts), second hand).
- **Not found on any page, from my knowledge of the games only:** Skyrim shows the name at the crosshair within reach; Red Dead 2 a small label low in the corner for the one he has turned to, "Stranger" until known; Kingdom Come a name or a trade by the use key; The Witcher 3 floats names or "Villager" over heads near by. Look at them before relying on this.

**What I would build (mine):**

| Question | Answer |
| --- | --- |
| Who | **One at a time:** the one nearest the middle of the view within 25 degrees, and in reach. In a crowd never more than two |
| When | Comes at **6 m**, goes at **7.5 m** (two numbers, or it flickers at the edge). Waits 0.25 s so that running past shows nothing |
| How | Fades in over 0.25 s, out over 0.5 s; half strength at 6 m, full at 3.5 m |
| Where | Over the head, a hand's breadth, following it softly; for one who sits, over **his** head, not at standing height. Never over the face, never through a wall |
| Look | The map's lettering in bone white with a thin dark edge. No box, no colour code, no bar. The same size on the glass whatever the distance |
| Second line | Smaller and fainter: the calling ("weaver"), **only until he has spoken with them once** |
| Unknown | In villages the **name at once** (Robin's wish). For wanderers outside the calling alone ("Charcoal burner", "Goat girl") until they have talked; then the name for good. It makes the first talk worth something |
| With the ! or ? | The mark stands above the name, never beside; where there is a mark the name comes at the same distance |
| Not | In a fight, on a raid, while he hides, in the rite and other scenes, while a board is open, for one asleep, when talking (the talk shows it already) |
| His own fellows | Name at 6 m as well. **Under it what he is doing** ("mending nets") the first days at home could be charming: try it, take it away if it clutters |
| Settings | The one I look at (as given), all near, off |

---

## 5. What goes wrong most often, and how to avoid it

| Fault | Seen in | How to avoid it |
| --- | --- | --- |
| Everybody moves at the same moment | Shenmue | Each person their own shift; a highest number for each place (rules 3, 6) |
| The village is empty in rain | Skyrim mod; **ours today** | Work under the eaves; a third stay out (rule 12) |
| Things in the hand come from nowhere and vanish | **ours today** | Errands with a place to take and a place to leave (rule 1) |
| Standing and staring | Medieval Dynasty | No empty standing over 8 s: lean, sit, spin, look at something named |
| Two alike side by side | crowds everywhere | Shifted starts, own speed, check the view before giving an activity (rule 13) |
| Hands beside the thing, tool through the cloth | our `AT_THE_LOOM` was mended for it | Each thing gives the exact spot **and** height; look at it at 3 m with `bot=eyes` before it counts as built |
| Waiting for a taken place, queue at a door | Kingdom Come's lag, Shenmue's shop | Never wait more than 6 s; choose again; places outside the door |
| All turn to the player | Red Dead's puppets | At most two look, one greets, then not again for 3 minutes; work goes on (rule 10) |
| Panic too great or none | Witcher 3's mothers | Three steps, by how near and how grave; hands with a child in them never let go |
| The same line again | every game | 12 to 20 s between lines, last 3 to 5 remembered, plain rather than witty (rule 17) |
| The same meeting on the road again | Red Dead 2 | Each has a home and a memory; one of a kind for a season |
| A trade that never finishes | smiths who hammer for ever | The thing changes: iron bends, the pile grows, cloth is taken off the loom |
| Work at the wrong time | hay in snow, washing in rain | Season and weather are fields of each activity from the start, not an afterthought |
| Work far out holds someone for ever | Bellwright's people wander off ([Steam](https://steamcommunity.com/app/1812450/discussions/0/4348864737705506541), second hand) | Highest distance from home, home by dusk, set right when nobody looks |
| It breaks a quest | all | The person's own head decides: talk, quest and danger always win over daily life, and the thing in hand is put down properly (Kingdom Come paper) |
| Too much, too soon | Oblivion | The first rung alone at first, watched for five days by script and five minutes by eye, then more (rule 20) |

**A ladder for building it (mine):** 1. Errands with real loads, on what stands today: water, wood, washing. 2. The eighteen of the first rung, two meals, rain under the eaves, traces. 3. The same list on what the player has built, for his fellows. 4. The name.
5. Outside: the boat with fishermen (Robin's, and the easiest), the pickers, the poor camp. 6. Seasons, children's games, evening life. 7. The city's own: porters, watch, street trades.

## 6. What I looked for and did not find

- **Any maker's number for how many activities are enough,** or how often Red Dead's road meetings come. My numbers are reckoned, not sourced.
- **Rockstar on how the camp was made to feel alive.** Only critics on it: Kotaku's praises the camp and its feasts above the towns.
- **Bellwright, Manor Lords, Valhalla:** only guides, patch notes and early interviews. Valhalla's maker wanted everyone in the settlement to have a name, a face, a purpose and a life of their own ([Kotaku](https://kotaku.com/the-many-things-we-ve-learned-about-assassin-s-creed-va-1843522310)). Nothing on what works.
- **The GDC talk on The Witcher 3's living world** (Matthew Steinke, 2016) exists ([vault](https://gdcvault.com/play/1023867/The-Living-World-of-The)), free as a film; I could not read it. It is the one thing worth an hour of somebody's time.
- **Kingdom Come 2's reactions to weather;** the 200 places for 50 sailors at its source (the magazine Edge); how charcoal was burnt in the Viking age and for how long; angelica, birds' eggs and down; weddings and burials on the road; children as herders.
- **Who kept the summer pastures** in the Viking age itself: that it was girls and women is known from later centuries. **Ball and bat:** its rules are guesswork, and newer research is said to give quite another game than the old description.
- **The slave market of Hedeby** is attested ([World History](https://www.worldhistory.org/Hedeby), second hand). I left it out of the tables: whether it is shown is Robin's and the lore's to decide.
