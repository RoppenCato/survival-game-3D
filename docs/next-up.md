# Next up

The one page to open for "what's next" in the 3D game: what Angus, GD does now, what waits on Robin, what waits on a studio. Detail is
in the chapter checklists, `docs/decisions.md`, `docs/chapters.md` and `docs/idea-bank.md`. Update this page whenever something moves.
The 2D game's own page, as it stood when this project began, is `docs/state-2d/next-up-2d.md`.

Last updated: 2026-12-29.

## Now (Angus, GD), in order

1. **Robin's list of 2026-12-29 is built and waits for Robin's eye:** the seventeen fixes, then all of chapter 2 (`docs/chapter-2-list.md` part by part, `docs/chapter-2-checklist.md` for going through it by playing). The south with its city, the
   north with Skuggaby and its cave, the trolls made anew, raids and their trial on the start screen, the rite and 37 runes, arms and armour, the yard and six ships, twelve fellows, copper and the smithy.
2. **What Robin says after playing comes first**, before anything new.

**What stands today** (`Play.bat`): chapters 0, 1 and 2, each to be begun from the start screen, where also the arena, the raids and the building ground are. How each system stands: `docs/state/`. What the testers found: `docs/testing/`.

**It has been played by scripts and looked at in pictures only.** Of the sounds Robin has heard those of 2026-12-28 ("The new music and sounds are great"); none of chapter 2's. Nobody has said how any of it feels in the hand. So every item is Built and none is Checked.

## Waiting on Robin

- **To play**, in any order, and say what is wrong. Quickest: "The raids" (Skarvik by night), "The building ground", "The arena" (trolls, runes), then "New game" from chapter 2.
- The choices in `docs/decisions.md`, T2 to T51, when there is something to say about them.

## Waiting on a studio

| Who | What | Since |
| --- | --- | --- |
| Murray, AD | Nothing asked for now. Small known faults: the axe's haft passes a centimetre through the shield for a moment after a blow; the pale streak after the blade crumples a little at the end of the great blow and the start of the third cut; a deer's lower hind leg can cut through the table's edge; a two-stemmed birch leaves a stump with one stem; a swimming seal has a hard-edged patch by the neck very close up under water | 2026-12-28 |
| Lorne, LD | The name and tale of the cairn's rune, the closing card's words, the great ships' names; reading the north's and south's lines as they come in play | 2026-12-29 |
| Doug, SD | Sounds of chapter 2 that still are stand-ins: ships and yard, the runes one by one, trolls, raids, the city and Skuggaby (`docs/state/sound-names.md`). None of it heard by Robin. Older: the bat and the rat are the weakest; sharper effects need a licence only Robin can accept (Stable Audio) | 2026-12-29 |

## Known and small

- The byres stand empty: no cow comes home. Home water's villages cannot be raided.
- Brynjasmark has no workbench he can use; at the end of the rite he stands with his weapon or torch in hand again only once the stone is taken.
- **Before the first alpha:** a game built with Godot's own export would be silent, for `game/sounds/.gdignore` keeps the sounds out of it. The cure (Doug, SD): lay `game/sounds/`
  beside the program and change one path.
- No word from Robin yet on: the weight of blows, the new pace, the cave and its sounds, how dark the nights are; and on single sounds, the ones listed in `docs/state/sound.md`, "What waits for Robin's ear".

## After this, when Robin has played

Mine, in this order: what Robin found; wolves on the ice and the thaw (`docs/ice.md`); the clouds and light of autumn gone through once more; pets as companions (`docs/pet.md`, chapter 3); the first thought of chapter 3 (`docs/chapters.md`).
