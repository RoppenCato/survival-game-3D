# Next up

The one page to open for "what's next" in the 3D game: what Angus, GD does now, what waits on Robin, what waits on a studio. Detail is
in the chapter checklists, `docs/decisions.md`, `docs/chapters.md` and `docs/idea-bank.md`. Update this page whenever something moves.
The 2D game's own page, as it stood when this project began, is `docs/state-2d/next-up-2d.md`.

Last updated: 2026-12-29.

## Now (Angus, GD)

**Robin's thirteen reports of 2026-12-29 and what was added in the chat are built** (`docs/list-2026-12-29.md`, with the words): the faults told of with N, bags as in World of Warcraft, his back alive as he runs, quests that teach,
a highest spot on every island, a new map, a new sky. Before that, the same day: seventeen fixes and the whole of chapter 2 (`docs/chapter-2-list.md`, `docs/chapter-2-checklist.md`).
Nothing in chapters 0, 1 or 2 is Checked: it has been played by scripts and looked at in pictures. What Robin says when playing comes before everything below.

**What stands today** (`Play.bat`): chapters 0, 1 and 2, each with a start of its own on the start screen. Beside them there: the arena, **the raids** (seven places to try, with men, arms and hour to choose) and **the building ground**
(an empty flat island, every piece free). How each system stands: `docs/state/`. What the testers found: `docs/testing/` (the newest: `qa-5-wayne.md`, `qa-6-terry.md`).

## Waiting on Robin

- **N in the game** (`docs/state/reports.md`): "read my reports" in the chat, and I begin. Mended ones are cleared out of their folder.
- **To play**, in whatever order: B to build and F while building to take down; Track in the quest log, and the map with its new signs; the bags (Tab) and the making board beside them, the way it was before (settings, "The bag"); a small quest that teaches; a high place and what is seen from it; the run and its back; the map and the sky.
  Then the building ground, the raids from the start screen, chapter 2 from its start.
- The choices in `docs/decisions.md`, T2 to T63, when there is something to say about them.
- **By ear:** every sound of chapter 2 (trolls, raids, ships, the rite's thunder, the city): made after references, measured, heard by nobody (`docs/state/sound.md`, "What waits for Robin's ear").

## Waiting on a studio

| Who | What | Since |
| --- | --- | --- |
| Murray, AD | Nothing open. | 2026-12-29 |
| Lorne, LD | Nothing open. | 2026-12-29 |
| Doug, SD | Nothing open. | 2026-12-29 |

## Known and small

- **The other beasts walk as the cat did** (found 2026-12-29 while the cat was mended, cured in Baldr's Godot starter): their legs go round 1.25 to 3.6 times too fast for the way they cover, worst the dog, the wolf and the hen,
  and the four-legged ones put their feet crosswise (hind left, fore right) where a walk goes hind, fore on one side, then the other. The cure is ready: the finer reading in `paws.gd` for all, and `tread.py mend` (Baldr, `library/tools/sculpt/`) as the last
  step after the scripts that make the beasts; `foe.gd` lets a boar and a deer run from 2.0 m/s, not 3.2. It changes how every beast moves, so Robin is to see it.
- **Two more that Baldr's copy found and cured:** a swimmer can stick over a steep bottom (`hero.gd`, `_go`), and a dead boar's bristles stretch.
- **Before the first alpha:** a game built with Godot's own export would be silent, for `game/sounds/.gdignore` keeps the sounds out of it. The cure (Doug, SD): lay `game/sounds/` beside the program and change one path.
- Swimming in the winter water costs health for as long as he is in it, in the north as at home (Robin, 2026-11-10); if the north feels harsh for it, that is where to look.
- No children in the towns yet (T52).
- His fellows follow him over a low place in a fence, not up the rope: over a high wall he goes alone and opens a gate for them.
- The lair under Skuggaby is hard in chapter 1's gear: a player of script stood in 17 of 24 tries. If it is too hard, the first crawler's `dm` is the number to lower.
- The byres at home stand empty: no cow comes home.

## After this, when Robin has played

Mine, in this order: what Robin found; what the raids' numbers and the first hours of chapter 2 want after that; wolves on the ice, tracks in the snow and the thaw (`docs/ice.md`); the clouds and light of autumn gone through once more;
raids that home can have (closed until it is raided itself: `docs/world-shape.md`); then chapter 3's first piece (`docs/chapters.md`).
