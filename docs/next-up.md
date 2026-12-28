# Next up

The one page to open for "what's next" in the 3D game: what Angus, GD does now, what waits on Robin, what waits on a studio. Detail is
in the chapter checklists, `docs/decisions.md`, `docs/chapters.md` and `docs/idea-bank.md`. Update this page whenever something moves.
The 2D game's own page, as it stood when this project began, is `docs/state-2d/next-up-2d.md`.

Last updated: 2026-12-28.

## Now (Angus, GD), in order

1. **Robin plays the larger world** (2026-12-28, "yes, build all four"; `docs/scale-3d.md`): slower pace, narrower lens, the living leap, the mountain of 140 m, the cave of 300 m, the starter island of 365 by 310 m. What
   Robin says comes first: above all whether the pace is right now, and whether the cave is frightening or only dark. The big list of 2026-12-28 (`docs/task-list.md`: all of chapters 0 and 1 in Godot, what Robin named, the studios, the tests)
   is done as far as scripts and pictures can take it.

**What stands today** (2026-12-28; `Play.bat`): chapters 0 and 1 from the wreck to the open sea, with everything in them: the steading and Arnor, eleven islands with villages and people,
tools, bag and making, about forty building pieces and painted ground, boar, deer, wolves and the Old Man, the cave, the blót, seven runes, four seasons with a sea that freezes, fishing,
the rowing boat and the karve with her looks, skerries with seals and people who row past, menus, book, map and small map, saves, new sounds and songs beside the old. How each system stands: `docs/state/`. What the testers
found: `docs/testing/`.

**It has been played by scripts and looked at in pictures only.** Nobody has felt it in the hand or heard a sound. So every item is Built and none is Checked.

## Waiting on Robin

- **To play chapter 0, then chapter 1** ("Begin" on the start screen; the chapter is chosen there), and say what is wrong. Nothing else is needed.
- The choices in `docs/decisions.md`, T2 to T32, when there is something to say about them.

## Waiting on a studio

| Who | What | Since |
| --- | --- | --- |
| Murray, AD | Nothing open. Small known faults: a deer's lower hind leg can cut through the table's edge; a two-stemmed birch leaves a stump with one stem; a swimming seal has a hard-edged patch by the neck very close up under water | 2026-12-28 |
| Lorne, LD | To read over what Angus, GD wrote on 2026-12-28: the line for the great footprint in the cave (`line.cave.traces`), and three quest hints that name the new ways on the starter island (`game/text/quests.json`) | 2026-12-28 |
| Doug, SD | Nothing open. The rite's music and a few names have only the old sound; sharper effects need a licence only Robin can accept (Stable Audio) | 2026-12-28 |

## Known and small

- The byres stand empty: no cow comes home. Nothing in the villages' stores can be taken, and dead men give nothing (raiding's own work, chapter 2).
- Brynjasmark has no workbench he can use; at the end of the rite he stands with his weapon or torch in hand again only once the stone is taken.
- **Before the first alpha:** a game built with Godot's own export would be silent, for `game/sounds/.gdignore` keeps the sounds out of it. The cure (Doug, SD): lay `game/sounds/`
  beside the program and change one path.
- Never felt or heard by anyone: the weight of blows, the pace, all sounds and songs, how bright the nights are.

## After this, when Robin has played

Mine, in this order: what Robin found; wolves on the ice, tracks in the snow and the thaw (`docs/ice.md`); the ship's name, tar and fittings (2D has them); the clouds and light of autumn
gone through once more; then chapter 2's first piece (`docs/chapters.md`).
