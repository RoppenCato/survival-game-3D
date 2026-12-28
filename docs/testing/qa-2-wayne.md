# Chapters 0 and 1, played and looked at

Wayne, QA, 2026-12-28. A bot (`game/tests/wayne.gd`) went the whole of chapter 0 and the first evening of chapter 1 from a new game: nothing given, nowhere jumped to, wrong turns, walls, bushes, water.
The later parts of chapter 1 are `play1`'s. I looked at the pictures at 3440 by 1440, at the fights and the felling frame by frame, and at the menus at 3440 by 1440 and 1920 by 1080.

**What this is not:** no hand has held the mouse. I saw pictures and frames in a row; how it feels, how it sounds and how fast it runs I cannot say.

## The ten that hurt a first hour most, worst first

| | What a player meets | How to see it | Whose |
| --- | --- | --- | --- |
| 1 | **Spruce near the eye is big flat saw-toothed shards**, like holly cut from plastic. On a walk in the wood they fill up to two fifths of the picture, and the walk is what the game is to be loved for. [Picture](pictures/qa2-spruce.jpg) | `play="clock 12; tp 20,2,1.2; key w; key shift; wait 340; snap a"` | Murray, AD (the spray); Norm (when it melts away) |
| 2 | **The light blow has no weight after it lands.** Frames 1 to 5 are good: the arm, the white man, the star. From frame 7 the sword is hidden behind his own body, and the struck man has moved half a step and stands as before. The sweep is a hair-thin pale line on the grass. The heavy blow has all of this right. [Picture](pictures/qa2-light-blow.jpg) | `play="arm woodSword; ring sword; wait 60; at 1.7 rest; aim; press; wait 1; release; film swing 15,2,640"` | Ross; Keith for the body |
| 3 | **At night without a torch he, the wolves and the ground are all nearly black.** Only the stars of the blows are seen. With a torch it is one of the best pictures in the game. [Picture](pictures/qa2-pack.jpg) | `play1 pack` | Norm, Ross |
| 4 | **The boar gives no warning worth the name.** Before it charges it stands about a second with its head a little lower, at 8 m a change of a few pixels. It is the first fight in the game | `play="arm woodSword; shield 0; ring boar; wait 30; at 8 rest; aim 0.5; wait 60; film boar0 20,10,800"`, frames 14 to 19 | Ross, Keith |
| 5 | **Prompts stand on people and on him.** "Lay the roof" and "Mend the wall" on Arnor's chest just after the talk; "Set it down" over his head the whole way with the boar; "Pick up" on his own back | `wayne house`, `wayne boar` | Clark |
| 6 | **Noon turns to sunset in about four seconds** when the roast is handed over. In the script's play that was at ten to twelve on the first day; it looks like a fault, not like an evening | `wayne night`, the first two pictures | Angus, GD |
| 7 | **Islands over the water wear toy trees**: smooth lollipops and cones from about 100 m, standing next to real trees that have just changed. It is what he looks at during the whole first crossing. [Picture](pictures/qa2-far-trees.jpg) | `play="clock 15; boat 120,120,1.2; wait 60; snap a; turn 1.5; wait 60; snap b"` | Murray, AD; Norm |
| 8 | **With something at his back the eye sits right behind his head** and hides whom he meets. Talks are mended, but not the moment before: when Arnor comes, only the hero's hair is seen | `play1 arnor` | Keith |
| 9 | **The first blow on a tree is seen from behind**, so the cut and the chips are hidden by his back; the eye has come round by the second. In thick wood another trunk between them melts only from his chest up | `play="tp -52,10,0; take stoneAxe; tree pine; wait 40; press; release; strip a 15,3"` | Keith |
| 10 | **Roasting is fourteen seconds of his back.** Spit, meat and its colour are hidden; only the words tell that it is done | `wayne bow` | Keith, Angus, GD |

## The rest

**Light and weather (Norm)**
- In a storm the mountain is far lighter than the sky behind it, a white paper triangle. [Picture](pictures/qa2-storm-mountain.jpg)
- Dusk and dawn (20:30, 05:00): the ground is one flat dark green under a bright sky.
- Sunset turns the village's roads magenta.
- In mist the ink lines keep their full strength, so far houses are grey cut-outs with black edges.
- A small pond by the shore shines white at dusk. The rings of the oars and of rain on the sea are hard white circles.
- Torchlight draws hard black stripes on his own legs.
- A beast right by the eye does not fade: a deer filled a quarter of the picture.

**Fights (Ross)**
- Held button: he strikes a light blow first, then winds up, and the wound-up pose is quite still with nothing that says "now".
- The foe's blade goes on through the shield that caught it.
- Dead men, and he himself when he falls, vanish in the high grass. (In `docs/state/combat.md` already.)
- One arrow kills a deer at 15 m. Perhaps right; nobody has decided it that I found.

**Villages, houses, the cave (Bruce)**
- The bedposts in the hall have living yellow eyes and red gums; they look like beasts in the room. The weaver's hands are not on her loom. [Picture](pictures/qa2-bedposts.jpg) (Murray, AD too)
- Cave rock near the eye is blurred blotches with thick wandering lines, one brown-orange everywhere. [Picture](pictures/qa2-cave.jpg)
- Arnor's house is very dark brown at night and in the morning; grass comes up through a corner of the floor; light shows between wall and gable.
- At the village's rite the altar's post hides Hallveig for the last lines, and he stands there with his sword drawn. The new eye there is good.

**Panels and words (Clark; words Lorne, LD)**
- Arnor has a portrait when he talks. Old Aslak, Hallveig and the others have none. (Murray, AD)
- After Aslak's last line one more E begins the next talk at once.
- Arnor's last words hang over the first ten seconds of rowing.
- "Stone axe and 11 more" as new to make says nothing; six things taken at the workbench are a tall column.
- With no quest open the book shows the oldest finished one.
- Settings: "What is done" is the loudness of effects, and nobody will guess it; "Middling" reads oddly beside Small and Large.
- E shuts the bag and the trade but not the map or the book.
- The small line under a place's name is hard to read on leaves.

## Mended by me

| What | Where |
| --- | --- |
| Looking steeply up, the eye was between his legs; the first quest makes everybody do it. It now goes to his own eyes. He goes out at a blow and does not fade: Keith should look | `view.gd` |
| A hole of sky opened in the roof or the crown over an eye close to his head | `thing.gdshaderinc` |
| Evening sun in the wood was hard orange stripes over the whole picture. Softer now, and gone before the sun is that low: Norm should look | `shaft.gdshaderinc`, `wild.gd` |
| Indoors the eye went out by the open door and saw him through a dotted hole in the wall | `view.gd`, `thing.gdshaderinc` |
| News of recipes and quests passed unseen behind an open board; in a fight a quest's sound was asked for every frame | `ui.gd`, `hud.gd`, `ui_test` |
| A caught blow showed nothing: now a star at the shield's rim | `fight.gd` |
| A boar's charge carried him along inside the boar | `fight.gd` |
| Flames were cut off straight at the top | `flame.gdshader` |
| "Lay the roof" in the neighbour's house | `play.gd` |
| "!" on the map for people he has not met; the book opened on a finished quest | `quests.gd`, `book.gd` |
| The last card said that Old Aslak will teach him; the Old Man's bar said "bear" | `end.gd`, `hud.gd` |
| Things taken were told over the arrows; the eye left the tree before it had fallen | `hud.gd`, `gather.gd` |

## Good; leave it alone

The first picture at the wreck and the view over the sound. The sea, its colour, the foam and the clear shallows. The crossing at dawn, evening on the steading, autumn, and winter as it is now. Night with a torch.
The heavy blow, the ring of the parry, the star. The birch falling, seen from the side. The boar on his shoulders. The village's fire in the morning, the hall's inside. The bag, the book, the map in summer and winter, the board of pieces.
One hint at a time. The wolf-skin and the bear's cape. The karve under sail. The ring of people at the rite.

## Not looked at

- Sound, the frame rate, and how anything feels in the hand.
- The ice underfoot, ice fishing and spring; the board for the karve's looks; the steading's houses when Arnor has mended them. They came while I worked.
- The great shapes under the boat: I called two of them up and saw nothing in three pictures. Too few to say that anything is wrong.
- His own altar's rite after the new eye.
- The cave, the hall, roasting and the prompts were looked at before the last merges from trunk; 1 to 4 and 7 to 9 above were seen again after the sky and the talk had been mended there.
- Falling asleep, saving and loading in the middle of things: Terry, QA has them.

The parts are run with `sh tools/play.sh wayne <part> C:/folder` (`wake up house roof boar bow deer night cross eve`, each going on from the one before) and `sh tools/play.sh play1 <part> C:/folder`; the lines above with
`GODOT="--fixed-fps 60" W=3440 H=1440 sh tools/run.sh play="..." out=C:/folder`.
