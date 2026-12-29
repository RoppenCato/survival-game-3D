# Chapter 2: the whole list

Robin, 2026-12-29: "Make a detailed list of everything you need to implement for Chapter 2 ... Its important you make a great list with different cathegorised implementations so that you can work in parallell,
efficient and also do lots of testing to find bugs." Design: `docs/chapters.md`, "Chapter 2". What is marked **R** is Robin's, the rest is **mine** (Angus, GD), so that Robin can judge it.
State: `[ ]` not begun, `[~]` under way, `[x]` built and tested by script and in pictures (never "Checked": that is Robin's word). Who: the builder's name.

## 0. How the parts fit together (read this before building any of them)

1. **The world is waters.** Home water, the south's water, the north's water: each is a world of its own with the same kinds of files (`game/data/<water>/`: `info.json`, `land<n>_*.bin`, `far.bin`, `squares.json`, `home.json`, `things.bin`,
   `cave.res`), made by `tools/world/`. `Waters.now` says which one stands; everything reads it through `Data`. Items, shapes, sounds, texts are shared. Only one water is loaded at a time.
2. **Between them one sails.** Past a water's edge in a direction where another lies, the picture fades through sea mist, the map's lettering names the water, and he stands at the helm at the other's edge. The way costs hours of the day, nothing else.
3. **The save** keeps what is his (bag, health, runes, quests, ship, hird) once, and what belongs to a place (felled trees, houses, the dead, chests, painted ground) for each water by its name.
4. **Places have a peace.** Home water and Skuggaby: always at peace. The great city: at peace unless he breaks it. The small places of the south: guarded, may be raided. `Village`/`Folk` carry who lives there; `Raid` adds the men, the alarm and the loot.
5. **One kind of fighter.** Beasts, men, trolls and his own fellows are all `Foe` with a kind out of a table and a side; no second fight system.
6. **Silver** is a thing in the bag (`silver`, counted in pieces). Merchants buy and sell for it; barter stays in home water.
7. **Test grounds** on the start screen: the arena, the building ground, the raid simulator; and "chapter 2" as a place to start (Robin, 2026-11-14: a start from each chapter).

## A. The seventeen fixes (Robin, 2026-12-29), before all else

| # | What | Who | State |
| --- | --- | --- | --- |
| A1 | Every quest gives something: the story, a recipe, a thing (R) | Angus, Lorne | [x] |
| A2 | The shield arm steady, in a fight and at a run (R) | Ross | [x] |
| A3 | Arm and shield while going bent in a cave (R) | Ross | [x] |
| A4 | Shorter tunnels, one long at most (R) | Bruce | [x] |
| A5 | Small spiders and life in the caves (R) | Bruce | [x] |
| A6 | Small wildlife that plainly cannot be hunted; cats and dogs with owners (R) | Bruce | [x] |
| A7 | Arrows fly straighter (R) | Ross | [x] |
| A8 | The drawn bow is held the same standing and walking (R) | Ross | [x] |
| A9 | Worse aim while moving (R) | Ross | [x] |
| A10 | The thrown axe that flew across the map (R) | Ross | [x] |
| A11 | Big rocks can be broken (R) | Bruce | [x] |
| A12 | Pieces are set on rocks, not in them; Ctrl and the wheel (R) | Gordon | [x] |
| A13 | One can stand on rocks and boats (R) | Bruce | [x] |
| A14 | Snapping points, Q for the next (R) | Gordon | [x] |
| A15 | A flat island to build on, on the start screen (R) | Gordon | [x] |
| A16 | The charged sword blow (R) | Ross | [x] |
| A17 | Beefier wolves (R) | Murray, AD | [x] |

## B. The rite (Robin: "it needs A LOT OF UPDATES. The lightning looked horrible. The stones that got raised looked bad, the scene doesnt look very epic")

| # | What | Who | State |
| --- | --- | --- | --- |
| B1 | Lightning anew: forked, thick to thin, several strokes in one flash, light thrown on ground, faces and clouds, thunder after it by distance | Walter | [x] |
| B2 | The sky of the rite: dusk drawn in, clouds turning round over the altar, wind in grass, cloaks and trees, leaves and embers in the air, first rain | Walter | [x] |
| B3 | The altar as a place: a great flat stone with a channel for the blood, a ring of standing stones, fire bowls, poles with skulls and cloth | Walter | [x] |
| B4 | The blood: runs along the channel and out into the ground to where the stones will come | Walter | [x] |
| B5 | The rune stones: grown rock with lichen and earth on it, shoulder high and more, that break up through the turf, soil running off them, each with a rune cut deep that fills with red | Walter | [x] |
| B6 | The choice: he walks up to them; the one he looks at wakes; name and what it does are easy to read; E takes it | Walter | [x] |
| B7 | The end: lightning breaks the others, pieces fly and lie there; the chosen one's rune goes into him; silence, stars, first snow, leaves or blossom of the new season | Walter | [x] |
| B8 | The village's blót with the whole village: a procession with torches, drums and horn, a ring of people, Hallveig's words, the meal after (chapter 1 updated as well, R) | Walter | [x] |
| B9 | His own altar: the same scene for a man alone, or with his hird (alone; the hird only looks on) | Walter | [x] |
| B10 | Music and sounds of the rite | Doug, SD | [x] |

## C. The runes (Robin: "Rework them so that they work well in 3D and maybe change /add ones that work better in 3D ... a good clear menu that is easy to understand and looks nice")

| # | What | Who | State |
| --- | --- | --- | --- |
| C1 | Eight places, each a thing he does: four **moves** (the heavy blow, the guard's blow, the dash, the shot and throw) and four **gifts of the body** (hand, foot, eye, heart); one rune in each | Norm | [x] |
| C2 | Moves are charged by blood he draws: a small mark by the bar fills red; ready, the next such move is the rune's | Norm | [x] |
| C3 | Runes that use height, room and movement: leaps, slams with a ring on the ground, a throw that comes back, a second leap in the air, climbing steep rock, swimming as a seal, lightning on the struck; at least four for each move and three for each gift | Norm | [x] |
| C4 | Marks that work together (dazed, bleeding, afraid, burning): a few runes lay them, a few read them | Norm | [x] |
| C5 | Strength: gentle, strong, wild, by the beast laid down; a rune grows by use in three steps | Norm | [x] |
| C6 | Effects for each in our ink and paint; every one felt at once | Norm | [x] |
| C7 | The rune board: the hero in the middle, his eight places round him, the stones that fit the chosen one, what it does in one line and one small moving picture or drawing; at the altar it can be changed, elsewhere read | Norm | [x] |
| C8 | Runes in the arena: any of them, at any strength, to try | Norm | [x] |
| C9 | Names and tales | Lorne, LD | [x] |
| C10 | The world's own rune, which no altar offers: the North Road, under the top stone of the cairn on Vardey (played through there) | Norm | [x] |

## D. The waters (what the islands need to exist)

| # | What | Who | State |
| --- | --- | --- | --- |
| D1 | `Waters`: which one stands, its files, start and crossing, the save by water, death and waking in another water | Keith | [x] |
| D2 | The maker: a new water from nothing in Python (land from shapes, coast, hills, terraces, roads, woods, fields, villages with doors, fires, beds, seats and people), with home water untouched | Keith | [x] |
| D3 | The map: the water he is in; the chart of all waters he has seen, zoomed out | Keith | [x] |
| D4 | The way there: mist, lettering, the hours that pass, the ship and who is aboard come along | Keith | [x] |
| D5 | "Chapter 2" on the start screen: the ship, a home, the runes, tools and clothes of chapter 1's end | Keith | [x] |

## E. The south (Robin: "Make the southern islands with roads and the massive city. Surrounding islands and cities, villages. Remember you need high thick stone walls for big cities")

| # | What | Who | State |
| --- | --- | --- | --- |
| E1 | The great island: anchor-shaped, some 1100 by 850 m, the hill in its middle, a bay on each side; oak and beech, hedgerows, fields, orchards, meadows; warm light | Vern | [x] |
| E2 | The kit of the city: curved stone walls 8 m high and 3 m thick with a walk on top, stairs, towers, gatehouses with gates; the castle's keep and hall; town houses in many kinds; streets of planks and cobble; stairs; market stalls; the quay, cranes, warehouses | Murray, AD | [x] |
| E3 | The city from the shore to the top: harbour, lower town, upper town with the church, the castle highest; entered from the south; streets that wind, no two plots alike | Vern | [x] |
| E4 | Its life: a market crowd, craftsmen at work outdoors, carts, beasts, guards on the walls, smoke, bells of the church; a day and a night. **No children yet**: whoever draws a blade in the town could strike them, so whether to have them is Robin's | Vern | [x] |
| E5 | Insides to walk into: the jarl's hall, the church, the inn, the smithy, merchants' shops, some homes | Vern | [x] |
| E6 | The trading post, villages and harbour hamlets on both sides of the city, roads to all of them | Vern | [x] |
| E7 | Four smaller islands with guarded places: a fishing hamlet, a farm, a village, a church by the sea; and a walled town of its own to the west | Vern | [x] |
| E8 | The jarl, who does not mind (R): the small places stopped paying him; what he says and offers | Lorne, Vern | [x] |
| E9 | Merchants: weapons, cloth, food, a smith's gear, ship's fittings; what they buy | Earl | [x] |

## F. The north (Robin: "Make the northern islands with Skuggaby, the trolls and trollvinir")

| # | What | Who | State |
| --- | --- | --- | --- |
| F1 | The long cold island: a spine of mountains, a fjord cut into its south, heath, a snowfield on the plateau, frozen lakes, dwarf birch and dark spruce under snow; a blue dusk by day, stars and northern lights on some clear nights | Roy | [x] |
| F2 | The kit of Skuggaby: great low turf roofs under snow, lanes roofed over, lamps in windows, carved posts, stairs in the rock, bridges, a hall in the cave's mouth | Clarence | [x] |
| F3 | Skuggaby at the fjord's head round the cave's mouth: a cozy winter town, practical to walk in, that works as a town; warm windows, snow on every edge, never grim (R) | Roy | [x] |
| F4 | The Trollvinir: the people, their work, clothes for the cold, what they trade and say | Roy, Lorne | [x] |
| F5 | The tussar, the friendly troll family: father, mother with the young one, the old one; met as people, they pay in copper | Stan, Roy | [x] |
| F6 | The caves of the north: copper, halls of ice, the stairs down, the brute's hall, the crawler's ways, and an abyss with something huge walking in it | Roy | [x] |
| F7 | Two or three smaller islands: a seal skerry, a wreck in the ice, a lone cairn with a world rune | Roy | [x] |
| F8 | Cold that is felt, not punished: breath, snow on shoulders, footprints; warm clothes and hot food give a gift, never a loss without them | Roy | [x] |

## G. The trolls (Robin: "remake the trolls ... look much better than they did in 2D ... some really big trolls ... look scary and creepy as crazy in the caves")

| # | What | Who | State |
| --- | --- | --- | --- |
| G1 | Studies: Bauer, Kittelsen, Egerkrans and real bodies; what makes a troll frightening, kind, stupid, old | Stan | [x] |
| G2 | The brute of the caves: twice a man and wide | Stan | [x] |
| G3 | The crawler: long arms, too many joints it seems, walks on walls and roofs, eyes that give the light back | Stan | [x] |
| G4 | The lean one: tall, thin, clever, stands quite still in the dark, puts out the torch | Stan | [x] |
| G5 | The rime-thurs: huge, walks the snow by night, a hill by day | Stan | [x] |
| G6 | The very old one: 20 m and more, seen against the sky or walking in the abyss | Stan | [x] |
| G7 | The tussar family | Stan | [x] |
| G8 | How they move, fight and die: weight, reach, the ground answering; stone in daylight; light as a weapon; the big ones fought by legs and hands | Stan | [x] |
| G9 | Voices | Doug, SD | [x] |

## H. Armour and weapons (Robin: "Make new armor and weapons")

| # | What | Who | State |
| --- | --- | --- | --- |
| H1 | Weapons of copper and iron: swords in three kinds, bearded axe, Dane axe, spears with broad and long heads, seax, mace, better bows; those of the arena into the game | Earl | [x] |
| H2 | Shields: painted round shields in patterns, one bound with iron | Earl | [x] |
| H3 | Armour in sets with helms: padded coat, lamellar of hide, mail short and long, spectacle helm and nasal helm, the jarl's own, the north's furs, one of troll hide | Earl | [x] |
| H4 | Each seen on him and on others, moving with the body, with an icon | Earl | [x] |
| H5 | The metals: copper ore, bars, furnace, anvil, the smithy as building pieces; iron by raid and trade | Earl | [x] |
| H6 | Balance: what each step is worth against what stands in chapter 2 | Earl | [x] |

## I. Raiding (Robin: "Implement raiding, and create a raiding simulator in the main menu where I can try out different raids. Think through how it will work and whats good gameplay. Do lots of testing")

| # | What | Who | State |
| --- | --- | --- | --- |
| I1 | Sides: his fellows fight beside him, follow, carry, go down; orders on G | Dale | [x] |
| I2 | A place's men: guards with posts and rounds, sleep by night, what they see and hear, how the alarm spreads | Dale | [x] |
| I3 | The people of the place: flee, hide, bar the door, take up a fork | Dale | [x] |
| I4 | Ways in: quietly by night, over the wall, through the gate with an axe or a ram, fire | Dale | [x] |
| I5 | Loot: small things into the bag, great things carried by one or two to the ship; every place its own; what is taken wakes more | Dale | [x] |
| I6 | The way out: the ship, the men who follow, how it is reckoned up after | Dale | [x] |
| I7 | Places of many sizes and defences: hamlet, farm, village, church, trading post, walled town | Dale, Vern | [x] |
| I8 | The simulator on the start screen: place, hour, his fellows, arms, defence, the weather; again at once | Dale | [x] |
| I9 | In the game: a guarded place in the south raided from his own ship; the place remembers; word goes round | Dale | [x] |
| I10 | Men who join him: found in the south and the north, each with a name, a face, arms and a temper | Dale | [x] |

## J. The shipyard and the boats (Robin: "You also need to work on the shipyard and making boats")

| # | What | Who | State |
| --- | --- | --- | --- |
| J1 | The shipyard as a building piece on a shore of his: shed, slip, a ship in it that grows as it is built, stage by stage, by his own hands | Glen | [x] |
| J2 | Models: rowing boat, faering, the karve in two sizes, the longship in two sizes, the broad knarr for cargo; all fine to look at and to walk on | Glen | [x] |
| J3 | The panel by the water: model, size, colours, sail, shields, stem, name, fittings, with the ship changing before his eyes | Glen | [x] |
| J4 | Several ships; each lies where he left her; called to any yard of his; never lost | Glen | [x] |
| J5 | A crew that rows and sits in its places; more hands, more speed | Glen | [x] |
| J6 | Sailing that feels right for each size: weight, turn, wind, heel, wake, spray | Glen | [x] |

## K. Chapter 2's thread

| # | What | Who | State |
| --- | --- | --- | --- |
| K1 | The story in quests, few and overarching, each with a gift: the crossing, the jarl, the first raid, copper and the blacksmith, Skuggaby, the troll family's need, the brute in the cave, the thurs | Lorne, Angus | [x] |
| K2 | Small quests for the south and the north | Lorne, Angus | [x] |
| K3 | Names: waters, islands, towns, villages, people, what they say | Lorne, LD | [x] |
| K4 | Arnor brings in the blacksmith (R) once there is copper: with it he opens the smithy's pieces, and stands at the hero's own anvil by day | Angus | [x] |
| K5 | The end of the chapter: everything that carries it done, he comes home, and a card says so once; play goes on (mine) | Angus | [x] |

## L. Sounds and music (Doug, SD)

The rite and its thunder; trolls near and far; the raid (shouts, doors, fire, no music of its own in a fight, R); the city by day and night; Skuggaby; the cold; ships of each size; small beasts; new weapons and armour; music for the south's and the north's sea and land.

## M. Testing

| # | What | State |
| --- | --- | --- |
| M1 | A test for each rule (`game/tests/`), run by `qaall.sh` | [x] |
| M2 | Chapters 0 and 1 played through again by script after every landing of weight | [x] |
| M3 | Chapter 2 played through by script: over the sea, the city, a raid of every kind, the north, the caves, the altar, the yard | [x] |
| M4 | Raids in hundreds by script: who wins, how long, what is carried home, where men get stuck | [x] |
| M5 | Testers who play as a stranger would and look at every place in pictures (Terry, QA and Wayne, QA). Played by scripts and by keys, 65 minutes the last time (`docs/testing/qa-5-wayne.md`); no person has played it yet | [x] |
| M6 | Frame time at 3440 by 1440 in the city (97 to 144), a raid (76 to 83), Skuggaby (91 to 101), the rite (83 to 99, the longest single frame 27 ms) | [x] |
| M7 | Old saves still load | [x] |
