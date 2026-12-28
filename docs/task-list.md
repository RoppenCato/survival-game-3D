# The task list: chapters 0 and 1, whole, in Godot

Robin, 2026-12-28: go through all of chapter 0 and chapter 1, build all of it in Godot, fix what was named, test every thing added, split
the work between agents, "then work through your list ... without stopping or asking me anything on the way". This is that list, in order.
It is kept current: `[ ]` not done, `[~]` begun, `[x]` built **and tested by a script or an agent** (never "Checked": that is Robin's word).
What a test showed, and what no test could show, stands on the line.

**Where it is taken from.** The 2D game's `docs/state-2d/`, the chapters' checklists, and the browser version, which already has both
chapters playable: its `src/*.js` is carried over module by module, with Robin's points of 2026-12-28 built in on the way.

## Who does what (Robin, 2026-12-28: "Split up your work in different agents ... classic Canadian male names")

| Name | Does | Owns |
| --- | --- | --- |
| **Angus, GD** | Game Developer: the plan, the core of play, gathering and chopping, putting everything together, the docs | everything not named below |
| **Murray, AD** | Art Director: models, movements, the look; Blender | `studios/art/`, `assets/models/` |
| **Doug, SD** | Sound Director: effects, places, music; soundbox | `studios/sound/`, `game/src/snd.gd`, `game/sounds/` |
| **Lorne, LD** | Lore Director: quests, hints, what people say | `studios/lore/`, `game/text/` |
| Bruce, Keith, Norm, Glenn, Ross, Clark | Builders, one system each, each in a worktree of its own | the files in their brief |
| Terry and Wayne, QA | Play it, look at it, report faults | `docs/testing/` |

## How things run side by side

| While this runs | these go on beside it |
| --- | --- |
| A. foundation (Angus, GD) | Murray, AD looks over every model and movement; Doug, SD tries soundbox; Lorne, LD rewrites the quests |
| B, C, D by the builders | Angus, GD builds the core of play; the studios deliver into it |
| E and F | Terry and Wayne, QA test what B to D gave; their faults go back to whoever built it |
| G, H | the studios' second round on what QA and Angus, GD saw |

## A. Foundation

- [x] A1 Robin's new decisions written into `CLAUDE.md`; the studios' briefs
- [x] A2 The exporter takes the **whole of home water** out of the browser version: all eleven islands' things, houses, villages, building
      pieces, gear, the cave, figures, icons, words, sounds
- [x] A3 The modules' frame: one empty `.gd` for each module of the browser version with its functions named, so builders can work at once
- [x] A4 The test tools run from any worktree, silent, and off the screen; a check that every script parses
- [x] A5 How models and movements are best made in Blender and played in Godot, decided and written down (`docs/state/figures.md`)

## B. The faults Robin named

- [x] B1 Tree roots stick out of the ground on hills
- [x] B2 The "scaling animation" when walking through a bush
- [x] B3 Looting a bush, a branch, a stone: at once, no waiting
- [x] B4 Chopping has impact: the notch, chips, the tree's shiver, a short stop, sound; the axe finds the tree when he stands about right
- [x] B5 The wood comes from the felled tree itself, no hunting for logs with the axe
- [x] B6 Common traps of Godot and of going from 2D to 3D looked through, and what applies here fixed (`docs/godot-traps.md`)

## C. The world: entrancing to walk in

- [x] C1 All eleven islands with their woods, stones, houses, fields, cliffs; none of them slow
- [x] C2 Water: colour by depth, foam at the edge, waves that run up the beach, wet sand, swimming, rings and splashes
- [x] C3 The sky by the hour, the moon and stars, clouds, dawn and dusk
- [x] C4 Weather: the eight kinds, rain, storm, mist, snow; wind in trees and grass
- [x] C5 Life: gulls, geese, butterflies, hares, fish, smoke, falling leaves
- [x] C6 Light by night: fires, torches, windows; insides of houses
- [x] C7 Summer, then autumn after the blót

## D. The systems

- [x] D1 Hero: movements that blend, swimming, wading, sneaking, sitting, carrying, all his gear seen on him
- [x] D2 Combat: snappy; hit and being hit are felt; light, heavy, combo, parry, guard, bash, dash; bow; every weapon
- [x] D3 Beasts: boar, deer, wolves, the Old Man, livestock; how they hunt, flee, die
- [x] D4 Gathering, tools, quarrying, stumps, growing back
- [x] D5 Items, recipes, the bag, chests, worn things, food, a made thing taken apart
- [x] D6 **Menus as good as the 2D's:** bar, bag and making, chest, shop, book, main menu, start screen, choosing a name
- [x] D7 **Map and minimap** from the 2D, made better
- [x] D8 **Quests:** few, short, overarching, with hints; the book; the marks
- [x] D9 Building: about forty pieces, snapping, roofs, doors, painted ground
- [x] D10 Boats: rowing, the karve, wind and sail; fishing
- [x] D11 Saving and loading; waking after a fall; sleeping
- [x] D12 Villages: houses to enter, people with a day of their own, talk
- [x] D13 Sound: old and new sets, chosen in the menu; music by place and hour

## E. Chapter 0, played through

- [x] E1 The wreck and the start, the name, the shore, Arnor
- [x] E2 Arnor's house mended, roof and all
- [x] E3 The boar: hunted, carried, butchered
- [x] E4 The bow; the deer; roasted and given
- [x] E5 The night; the straw bed; the morning
- [x] E6 The boat; the crossing east
- [x] E7 A script plays all of it from the first minute to the landing without cheating
- [x] E8 QA plays it, reports; faults fixed; played again (every part and every longer test without faults, 2026-12-28)

## F. Chapter 1, played through

- [x] F1 The village, Old Aslak, Hallveig; wolves by night, the torch
- [x] F2 The mountain, the wolves' cave, Hogni and the adze
- [x] F3 The blót, the first rune, autumn
- [x] F4 Flint, elm, Saltvik's swaps, Gamli and the rod, flax and the loom, old pines, salt fish
- [x] F5 The claim stone, a home, Arnor coming over
- [x] F6 The Old Man
- [x] F7 The karve in its stages, the sail out
- [x] F8 The dishes, roseroot, the lookout, the rumours and the `?` on the map
- [x] F9 A script plays all of it to the open sea
- [x] F10 QA plays it, reports; faults fixed; played again (every part and every longer test without faults, 2026-12-28)

## F2. What the 2D game has in these chapters and the browser version never had

- [x] X1 The steading's other houses stand mended once he has landed on another island ("Arnor fixed them") (Bruce)
- [x] X2 The deep: great shadows passing under the boat, porpoises at the bow, skeins of geese, things adrift (Norm)
- [x] X3 The karve's looks: sail colours and patterns, shields, stems, chosen at Old Aslak's or the slip (Glenn)
- [x] X4 An altar of his own: a beast laid, the rite, a stone chosen, the season turned (Angus, GD)
- [x] X5 Winter: snow, the sea frozen and carrying, thin ice that gives way, a hole cut to fish through; then spring (Norm, Angus, GD)

## G. Looked at and polished

- [x] G1 Murray, AD and QA go through every model and every movement in the game at Robin's screen size (pictures and sheets along time, not films)
- [x] G2 The frame rate at 3440 by 1440 on the big island, in a village, in a storm: 83 to 123 a second, no hitch (`bot=frames`, `CLAUDE.md`)
- [x] G3 Doug, SD goes through every sound in play (`docs/state/sound.md`, "Heard in play"; no one has listened yet)
- [x] G4 A code review of the whole: Terry, QA's in passing; Gord read the chain and the saves for dead ends (five faults, all mended, the fifth by Keith); Angus, GD the paths, the snapping,
      the stance, the cave's life. Not read by a second pair of eyes: the shaders, the karve's looks

## H. Handed over

- [x] H1 `docs/state/*.md`, the checklists (Built, never Checked), `docs/chapters.md`, `CLAUDE.md`, `docs/next-up.md`, `docs/decisions.md`
- [x] H2 Committed and pushed; a short report to Robin

## I. What Robin found playing it, 2026-12-28 (Robin's words are in the commits and in `docs/state/`)

Built, looked at in pictures and tested by script; none of it Checked by Robin yet.

- [x] I1 No waves in the lakes: every hollow under the sea's level is a pond of its own (Angus, GD)
- [x] I2 Calmer grass: half the change from one picture to the next (Angus, GD)
- [x] I3 Paths in the wild only where they lead somewhere (Angus, GD)
- [x] I4 A faint glow round what can be used, when he stands by it (Angus, GD)
- [x] I5 The same berry bush after picking, without its berries (Murray, AD; Angus, GD)
- [x] I6 Hills and ledges he gets up and down (Angus, GD); legs on slopes (Murray, AD)
- [x] I7 Loose stones about, before the first pickaxe (Angus, GD)
- [x] I8 Right held and left: a kick, when no shield is on the arm (Angus, GD)
- [x] I9 The Tab screen with its boards at the sides, and he walks about while it is open (Angus, GD)
- [x] I10 The arms in the leap, the hero's light, the fire, the wreck, the fallen tree, a face for each villager (Murray, AD)

## J. Robin's second list, 2026-12-28

- [x] J1 The lag: measured beside World of Warcraft, which takes most of the card; the picture gives way by itself (`pace.gd`) (Angus, GD)
- [x] J2 The shield swings as he runs, hangs on his back at work, snaps up (Murray, AD), with a sound (Doug, SD)
- [x] J3 The cooking board, several at once, the count over the fire (Angus, GD)
- [x] J4 The starter island flat (Angus, GD)
- [x] J5 Roofs that close by themselves, pieces that fit the gap, the floor on posts (Angus, GD)
- [x] J6 The arena on the start screen, men to fight (Angus, GD)
- [x] J7 The eye does nothing by itself while he chops and mines (Angus, GD)
- [x] J8 Lakes deep enough to swim in (Angus, GD)
- [x] J9 The prompt goes with whoever walks (Angus, GD)
- [x] J10 Sword swings from the whole body (Murray, AD)
- [x] J11 Better portraits (Murray, AD)

## K. Robin's third list, the evening of 2026-12-28

`[~]` begun; `[x]` built and tested by script, seen in pictures where there is something to see. None of it Checked.

- [x] K1 The eye by houses and under roofs goes softly in and out instead of leaping (`bot=spin`) (Angus, GD)
- [x] K2 His wrist as he runs with a weapon; the sword blow's hand and left arm; the pose of a charged blow; the axe in one hand beside a shield; the shield with a cudgel (Murray, AD)
- [x] K3 Arrows seen in the air: a streak behind them, and drawn a third larger (Angus, GD)
- [x] K4 The throwing axe; the spear thrown with right held and left; both taken up again by walking by, and marked where they lie (Angus, GD)
- [x] K5 A butcher's table in every village (Angus, GD)
- [x] K6 32 boar and 40 deer on the big island (it had 9 and 12) (Angus, GD)
- [x] K7 Wolves: 64 health, a bite of 21 (Angus, GD)
- [x] K8 Crafting: time, numbers of a thing beside those of what he has now, a tick for what can be made now (Gordon, UI)
- [x] K9 More in the cave: 3200 things laid by rule, each hall its own, and small life: rats, bats, moths, spiders, a frog, pale fish (Duncan)
- [x] K10 The quest log as in classic World of Warcraft (Gordon, UI)
- [x] K11 Twenty small quests with rewards, dealt out anew in each game (Angus, GD; words Lorne, LD)
- [x] K12 He runs with a beast on his shoulders, at twice the breath (Angus, GD)
- [x] K13 Shadows glide instead of ticking (Stewart)
- [x] K14 No music of its own in a fight; softer warnings (Doug, SD)
- [x] K15 The pointer on a buff says what it does (Gordon, UI)
- [x] K16 Darker nights, torches and fires that reach farther, lit windows; how dark is a slider in the settings (Stewart)
- [x] K17 The wolf's quest says the altar, the mark stands over it (Angus, GD; words Lorne, LD)
- [x] K18 The floor on posts raised and lowered with Ctrl and the wheel (Angus, GD)
- [x] K19 No ring in the grass round him (Stewart)
- [x] K20 The minimap turns or stands still, by choice; nearer and farther works (Gordon, UI)
- [x] K21 Nobody builds in a village that is not his (Angus, GD)
- [x] K22 The bag and the character board look better (Gordon, UI)
- [x] K23 The pause at a killing blow is half as long (Angus, GD)
- [x] K24 A blow out of a leap: three times the breath, from above (Angus, GD), with its own movements (Murray, AD)
- [x] K25 A soft glow on what strikes when a guard would parry it (Angus, GD)
- [x] K26 A raised shield stops every blow from the front (Angus, GD)
- [x] K27 Dane axe, great mace, long sword, morning star, seax, crossbow in the arena (Angus, GD); their shapes and movements (Murray, AD)
- [x] K28 A man's blade is there when his blow counts, from far off too (Angus, GD, found on the way)
