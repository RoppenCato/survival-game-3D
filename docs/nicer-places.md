# Nicer builds, villages, towns and castles

**Robin, 2026-12-31**, after the houses with depth ("Yeah this looks so much better"):

- "Do some builds in building mode and have agents look at it and come with feedback to improve thee building system and to make nicer builds." "Add/change things."
- "Add some more decorations (i saw the shields and supportbeams etc)", "Give those things a "decoration" cathegory in the menu"
- "Go update all the villages/cities/castles to have much nicer houses and places. So that they can be generated well with new worlds also."
- "Do a big update on castle looks and castle towns, like you did with the village/base building. Try to think what would improve castle builds and castle cities. Look at reference pictures, look online for "great builds" in survival games."
- "Try building diffrerent builds and find bugs to fix." "When you are done the villages and castles in the world should look much nicer!"

How it is done is mine (Angus, GD). References and what they teach: `docs/reference-builds.md`.

## What is wrong today (looked at 2026-12-31, 3440 by 1440; `sh tools/looks.sh` takes the same pictures again)

- **Villages:** every house is one bare box under one straw roof of one colour, all alike, on an open lawn. No yard, no garden, no annexe, nothing against a wall, no shade of colour between roof, frame, wall and foot. From the way in one sees grass, then barns in a row.
- **The south's countryside and the raided places:** the same, set down here and there on a green field; the clay is greenish, the thatch looks like cloth.
- **The city:** good streets and a good line from the sea. But clay walls muddy green, big empty wall faces beside the street, the ground before the great gate a bare lawn, every roof edge sharp and thin, few things that are alive (plants, washing, light, colour).
- **The castle:** good stone. But all towers are as high as each other, the keep does not rise over them, there is no wood, no colour, no banner on it; its rock is a smooth cone with grass smeared on it; its yard is a meadow with six houses along the wall.

## What makes it good (the rules everybody builds by)

1. **A silhouette first.** One thing is highest, then a few steps down to the lowest. No two neighbours have the same height and roof. Read it from 200 m as a black shape against the sky.
2. **No box.** Every house of more than one room is two or three volumes: a main one, and a porch, an aisle, a cross gable, a lean-to, an outer stair or a store grown on to it.
3. **Roof, frame, wall and foot each have a shade of their own** (`shades.gd` has the measured ones). Darker frames, warm walls, calm straw, one hot accent, red ochre or a painted door. Shade under every edge: roofs lean out.
4. **Three sizes of detail:** volumes; then posts, braces, dormers, galleries; then what people have left there. A bare face wider than 4 m has something on it or before it.
5. **It stands on something** and **somebody lives there:** a foot of stone, worn earth at the door, a yard with a fence, a kitchen garden, wood stacked under the eaves, a bench in the sun, a tree that was kept. It says whose house it is.
6. **Places have a middle, a way in, an edge, and something seen from afar.** One comes in between things, not over a lawn. Something hides, then shows.
7. **History, not chance:** the oldest house is the lowest and most crooked, the rich one the newest. A thing stands where it is for a cause one can say.
8. **Clear ground stays.** Robin wants open, lush, sunny places with room (not crowded; doors from the south in home's villages; paths where people walk). Dense against the houses, open between them.
9. **Real Viking-age Scandinavia, and in the south a richer, "England in the south" land of stone.** Nothing Tudor, no fantasy spikes, no skulls. The bright, happy light stays. Never dark, never grim.
10. **By rule and seed, never by hand for one spot.** Whatever is made here is a function that gives a good result anywhere, for new worlds too.

## Who does what

| Who | Worktree | Owns |
| --- | --- | --- |
| Ross | none | `docs/reference-builds.md`: references online, what they teach us |
| Neil | `qa`, `w/qa` | tries: ten different builds made as a player makes them, their pictures, faults and friction; `game/tests/tries_*.gd`, `docs/testing/builds.md` |
| Walter | `build`, `w/build` | the decorations and their category; what the building system gets after the judges (`game/src/builder.gd`, `build.gd`, `faces.gd`, new files, `src/ui/build.gd`) |
| Earl | `world`, `w/world` | the houses of villages: a kit made of the player's own pieces by rule and seed (`tools/world/homes*.py`, `game/tests/homes_*.gd`, `assets/models/home_buildings.json`), in home water and on the south's countryside |
| Howard | `waters`, `w/waters` | the places: yards, gardens, fences, greens, paths, trees, clutter (`tools/world/yards.py`), and `grow.village` for new worlds |
| Floyd | `south`, `w/south` | the town: its houses, streets, squares, what stands before the gate; Vesterborg; `grow.town` |
| Lloyd | `figures`, `w/figures` | the castle: walls, towers, keep, hall, rock, yard; `grow.castle` |
| Angus, GD | `fight`, `w/fight` | the whole: judging, joining, `tools/world/new.py` (a new world out of a number), what is written |

**How it is joined.** Files under `game/data/` and `game/shapes/` are made: on a clash the one who joins makes them again, nobody mends them by hand. A clash in `assets/models/shapes/new.json` or `game/data/home/shapes.json`: keep both sides' names, then `python tools/shapes.py`.
