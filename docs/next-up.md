# Next up

The one page to open for "what's next" in the 3D game: what Angus, GD does now, what waits on Robin, what waits on a studio. Detail is
in the chapter checklists, `docs/decisions.md`, `docs/chapters.md` and `docs/idea-bank.md`. Update this page whenever something moves.
The 2D game's own page, as it stood when this project began, is `docs/state-2d/next-up-2d.md`.

Last updated: 2026-12-28.

## Now (Angus, GD), in order

1. **Robin's third list, the evening of 2026-12-28: built, waiting for Robin's eye** (`docs/task-list.md`, K). The camera by houses; raised shields that hold; throwing; blows out of a leap; seven more weapons in the arena, with their own shapes and movements;
   small quests; the quest log; crafting; the bag and character boards; the minimap; the cave dressed and with small life; dark nights with lit windows; gliding shadows; no ring in the grass; the rules for building.
   **Not measured:** the frame rate on a free card (World of Warcraft ran all evening): `W=3440 H=1440 L=200 T=60 sh tools/run.sh bot=frames most=55 only=steading,pine out=...`, and `bot=cave_cost`.
1. **Robin's second list of 2026-12-28: built, waiting for Robin's eye.** The starter island flat; roofs that close by themselves, pieces that fit the gap, the floor on posts (measure for the feel: Windrose); the eye left alone at work; the shield
   that swings and hangs on his back at work (Murray, AD) and its sound (Doug, SD); the cooking board; the arena on the start screen; swimming in lakes; the prompt that goes with whoever walks. The lag was World of Warcraft's share of the card.
   From Murray, AD also: sword swings from the whole body ("Now it kinda looks like he is waving a wand"; judged best in the arena), and all 24 portraits made anew from the people themselves.
1. **What Robin found on 2026-12-28, first time in it: built, waiting for Robin's eye.** Still lakes, calmer grass, paths only where they lead somewhere, a faint glow round what can be used, the same berry bush after picking, loose stones,
   hills he gets up, the kick, the Tab screen at the sides with him walking about; from Murray, AD: arms in the leap, legs on slopes, the hero's light, the fire, the wreck (which stops him now), the fallen tree, a face for each villager, a new stag; from Doug, SD: music that comes and goes, new parries (nobody has heard them yet).
1. **Robin plays the larger world** (2026-12-28, "yes, build all four"; `docs/scale-3d.md`): slower pace, narrower lens, the living leap, the mountain of 140 m, the cave of 300 m, the starter island of 365 by 310 m. What
   Robin says comes first: above all whether the pace is right now, and whether the cave is frightening or only dark. The big list of 2026-12-28 (`docs/task-list.md`: all of chapters 0 and 1 in Godot, what Robin named, the studios, the tests)
   is done as far as scripts and pictures can take it.

**What stands today** (2026-12-28; `Play.bat`): chapters 0 and 1 from the wreck to the open sea, with everything in them: the steading and Arnor, eleven islands with villages and people,
tools, bag and making, about forty building pieces and painted ground, boar, deer, wolves and the Old Man, the cave, the blót, seven runes, four seasons with a sea that freezes, fishing,
the rowing boat and the karve with her looks, skerries with seals and people who row past, menus, book, map and small map, saves, new sounds and songs beside the old. How each system stands: `docs/state/`. What the testers
found: `docs/testing/`.

**It has been played by scripts and looked at in pictures only.** The new sounds and songs Robin has heard: "The new music and sounds are great" (2026-12-28), said of the whole, so they stay as what plays. Nobody else has said how it feels in the hand. So every item is Built and none is Checked.

## Waiting on Robin

- **To play chapter 0, then chapter 1** ("Begin" on the start screen; the chapter is chosen there), and say what is wrong. Nothing else is needed.
- The choices in `docs/decisions.md`, T2 to T36, when there is something to say about them.

## Waiting on a studio

| Who | What | Since |
| --- | --- | --- |
| Murray, AD | Nothing asked for now. Small known faults: the axe's haft passes a centimetre through the shield for a moment after a blow; the pale streak after the blade crumples a little at the end of the great blow and the start of the third cut; a deer's lower hind leg can cut through the table's edge; a two-stemmed birch leaves a stump with one stem; a swimming seal has a hard-edged patch by the neck very close up under water | 2026-12-28 |
| Lorne, LD | Nothing open. New this evening: the small quests, the altar, a line for each new weapon, the red figures in the cave; not yet read in play | 2026-12-28 |
| Doug, SD | Nothing open. New this evening and heard by nobody: 28 sounds for the new weapons, throwing, making things and the cave's small beasts (the bat and the rat are the weakest: no recording of either). The rite's music and a few names have only the old sound; sharper effects need a licence only Robin can accept (Stable Audio) | 2026-12-28 |

## Known and small

- The byres stand empty: no cow comes home. Nothing in the villages' stores can be taken, and dead men give nothing (raiding's own work, chapter 2).
- Brynjasmark has no workbench he can use; at the end of the rite he stands with his weapon or torch in hand again only once the stone is taken.
- **Before the first alpha:** a game built with Godot's own export would be silent, for `game/sounds/.gdignore` keeps the sounds out of it. The cure (Doug, SD): lay `game/sounds/`
  beside the program and change one path.
- No word from Robin yet on: the weight of blows, the new pace, the cave and its sounds, how dark the nights are; and on single sounds, the ones listed in `docs/state/sound.md`, "What waits for Robin's ear".

## After this, when Robin has played

Mine, in this order: what Robin found; wolves on the ice, tracks in the snow and the thaw (`docs/ice.md`); the ship's name, tar and fittings (2D has them); the clouds and light of autumn
gone through once more; then chapter 2's first piece (`docs/chapters.md`).
