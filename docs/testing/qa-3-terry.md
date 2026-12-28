# Winter, the sea, building, the rite and the whole of chapter 1, looked through for faults

Terry, QA, 2026-12-28. The other half of the code read (runes, heaps, ice, building, boats, fight, beasts, villages, cave, the interface), what looked wrong tried in the game by seven new bots, and
chapter 1 played from landing to end in one game. **Tried** "yes": a bot saw it go wrong, and sees it right now. "Read": found in the code and mended there; no bot has seen it go wrong. The numbers and the feel were not judged.

## Mended (30)

### What cost him the game, or a piece of it

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| **His ship is gone**, and a script error at every start | Leave in the moment she slides into the water | `ship.gd` `_berth`, `_afloat`: her place is written before the save | Yes |
| **The ship lies 230 m out** and he stands on land | Leave after the end's page | `ship.gd` `_far` | Yes |
| **The ship cannot come off the sand**, for good: neither sail nor poling moves her. The browser version has the same rule | Run on a beach where the bow comes to stand on it; so in 3 of 12 tries round the big island, and beside the slip in the whole play | `ship.gd` `_sail`: towards the deep she is let go; at most ten seconds of S | Yes |
| **Stranded without a boat in spring** | Walk over the ice to another island and be there when it goes | `frost.gd`, `play.gd` `boat_to`: his boat comes in where he stands | Yes |
| **He never gets ashore** | Be far out on the ice when it goes: too far out, the water did not know which way land was | `frost.gd` `homeward`: from 27, 92 and 148 m he is by land in 12, 39 and 62 s | Yes |
| **No blót of his own ever again** | Take the altar away with the beast on it: it hung in the air and was "on the altar" still. The same with a table | `builder.gd` `_beast_on`, `runes.gd` `let_go` | Yes |
| **What lay in a chest is gone** | Take away the floor under it, so that it falls | `builder.gd` `_empty` | Yes |
| **The Old Man cannot be skinned**: his body is gone, or after a load he is alive again | Wait some minutes, or leave the game before skinning him | `foe.gd` `keep`; `ch1.gd` `om_fell`: he lies where he fell | Yes |

### Winter

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| He falls through the ice he stood on, and a script error | Load a game saved on the ice | `ice.gd` `settle` | Yes |
| The rowing boat and the ship go on through the ice, and he cannot leave them | Be aboard when it freezes | `hull.gd` `iced`; E is "Step out on the ice" | Yes |
| A boat frozen in far out can never be reached again | Leave her there; spring comes | `hull.gd` `adrift`: she comes in, 1.5 m a second | Yes |
| His boat moves 286 m through solid ice | Fall in winter | `play.gd` `die`: she lies till spring | Yes |
| Arrows sink through the ice | Shoot along it | `fight.gd` `_stops` | Yes |
| What he lays down on the ice lies under it, and in spring out of reach at sea | Throw something down out there | `lying.gd` | Yes |
| "She floats" is said over a ship in the ice | Launch her in winter | `ship.gd` | Read |

### Building, the hand and E

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| A hearth, a bench, a chest or a claim stone is laid on the sea bed under the ice | Build by the shore in winter | `builder.gd` `_drowned`: "Not through the ice", "Not under water" | Yes |
| Two claim stones, both paid | Lay a second before the first is raised | `builder.gd` | Yes |
| The roast is lost with its hearth | Take the hearth away or let it fall | `builder.gd` | Yes |
| Building goes on aboard, abed, in the cave and with a beast on his back | Press E on the boat, the bed or the beast with the mallet out | `main.gd` | Yes |
| A heap hangs in the air | Take away the floor it lies on | `lying.gd` | Yes |
| Things picked up from a heap do not bring their recipes | Pick up something he never held | `lying.gd` | Yes |
| He rows with a deer on his shoulders | Swim to the boat with it | `play.gd` `what` | Yes |
| Fallen at the oars he wakes sitting in the boat, and cannot get up | Fall aboard | `play.gd` `die`, `hull.gd` `bereft` | Yes |
| He goes on cutting up a beast from his bed | Fall between two cuts | `fight.gd` `calm` | Read |

### Time, saves and memory

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| Each load costs 5 to 6 MB and leaves a whole village behind | Load again and again; now 548 MB after seven loads as after two | `folk.gd` `_exit_tree` | Yes |
| Folk walk round trees that are felled, and the list of what stops them grows | Fell trees by a village; go in and out of the cave | `things.gd` `drop_solid` | The list yes, the folk read |
| A night changes nothing for the roast over the fire or the wait for the next berry | Sleep | `play.gd` `sleep` | Yes |
| The last seconds are lost (up to ten) | Shut the window with its cross or Alt and F4 | `main.gd` `_save_and_go` | Yes |
| A game without a name stands in the first place | F8 on the start screen where nothing is saved yet | `main.gd` `_save_and_go` | Closing the window yes, the key read |
| The ice of the last game cracks in the next | Begin another game without closing the program | `ice.gd` `start` | Read |

## Rules I made on the way, for Angus, GD to judge

- A boat is never lost: frozen in she lies till spring, and then comes to land by herself, or to the island he stands on if he walked there.
- The sea turns him homeward from anywhere when the ice goes. Swimming in from 148 m he had 79 health left of 100, from 92 m 69.
- The ship poled astern (S) comes off the sand slowly, and at once under sail if the deep is before her.

## For others (2)

| What a player meets | How to get it | Where | For |
| --- | --- | --- | --- |
| The beast is gone after a load | Leave the game with it on his shoulders or on the table | `Play.fresh()` has no key for it: `fight.gd` `_load`, `_table` | Ross, Angus, GD |
| After a load the Old Man lies on his belly with his legs under him, not thrown as he fell | Load before skinning him | `ch1.gd` gives him the last picture of the old death movement; `fall.gd` could begin lying | Ross |

## Looked at and right

- **Chapter 1 in one game**, 17 parts, twice in a row without a fault once the bot was right: the errand, the cave, five wolves, the blót, flint and salt, the stone, a home, Old Aslak's two crafts, Arnor coming, the ruin, the
  Old Man and his rune, flax, pines, loom, ten fish, the ship, out past the last island. Every price can be paid with what he gathers, and the bag and two chests are room enough. With the rite left out the sail is rightly held back.
- **Coming and going**: cave, village, boat, building, every panel, beasts, heaps, days, fires, talk, up to 80 times over; eight whole years; seven loads. Nothing grows but the ice's marks (32 small things in eight years).
- **The rite** broken off by a fall, a night, a blow, a load; walked away from; with every rune his; too early; four in a year.
- **Fallen with a panel open**: bag, chest, map, book, counter, board of pieces, the ship's looks, a talk. The cave with a full bag. The kinds of all things in a save.
- After it all, again: `play0` and `play1` (21 parts), `saved`, `qa_odd`, `qa_chain`, `qa_ch1`, `build_test` (360 rules), `ui_test`, `fight_test`.

## What the whole play did not try

He is set down at each place instead of walking there; the wolves and the Old Man fall at a word, so no fight was fought; the clock is moved on to evening, and his health filled when it is low in the
morning. He begins with what the start from chapter 1 gives, not with a bag carried over from chapter 0. **Whether the fights and the ways between can be managed with what he has by then, this does not say.**
Nothing was played with a hand on the mouse. `cave_life.gd`, `ui/look.gd`, `ui/figure.gd`, `ui/pieces.gd`, `stance.gd`, `snap.gd` and `net.gd` were only skimmed.

## The bots

All by `sh tools/play.sh <bot> <part,part> C:/folder`; the parts are named at the top of each.

| Bot | What |
| --- | --- |
| `qa_whole` | Chapter 1 in one game. All 17 parts take three minutes: `T=570 MOST=560 N=400`. Each part leaves its save in the folder, and the next can be run alone from there |
| `qa_winter`, `qa_sea` | The ice; the boats, the sand, the end, the Old Man |
| `qa_build`, `qa_rite`, `qa_mid` | Building; the rite; things broken off in the middle |
| `qa_round` | Coming and going, `rounds=80`, with nodes and memory counted |

**Look for `!!`, not only at the last line:** the count in "BOT: no faults" begins again at every load. Several times this round the bot was wrong and not the game (a key pressed too soon after a talk, a boar that had fallen a step
further off than he reaches, an old rule about the frozen boat); those are mended.
