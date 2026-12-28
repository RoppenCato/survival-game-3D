# The play of chapters 0 and 1, looked through for faults

Terry, QA, 2026-12-28. The seven scripts of the play (`play`, `ch1`, `gather`, `fish`, `quests`, `smith`, `main`) read beside the browser version, and what looked wrong tried in the game by three bots.
**Tried** says whether it was seen to happen; "read" means it was only found in the code. The numbers and the feel were not judged.

## Mended (20)

| What a player meets | How to get it | Where | Tried |
| --- | --- | --- | --- |
| **He is stranded for good.** He falls on another island, wakes in Arnor's house, and his boat lies across the sea; nobody can swim it | Fall on the big island before sleeping there | `play.gd` `die`: his boat drifts in at the shore where he wakes, the flat game's rule | Yes, from a bed in each village and the wreck |
| **"Make a sail" never comes**, and the book has nothing on it | Learn both of Aslak's crafts at one visit, with the rite and a home behind him | `ch1.gd` `_learn` | Yes |
| **The loom's parts are gone and cannot be had again**: no sail, no ship | Lose them after the swap | `ch1.gd` `_swaps` | Read |
| The wolf's blood is spent and the runes are empty | Be struck while pouring it | `ch1.gd` `_pour` | Yes |
| The roast is gone and Arnor still asks for it | Leave the game in the half second it grows dark at the supper | `play.gd` `_supper` | Yes |
| A tree cannot be cut (script errors), gives less wood, or is walked through; a stone likewise | Cut or break it, then load or begin another game without closing the program | `gather.gd` `start` | Yes |
| The village's whole rite begins again | Speak with Hallveig before taking up the stone | `ch1.gd` `_hallveig` | Yes |
| A landed fish is lost | Fish with a full bag | `fish.gd` `_land` | Yes |
| Half of what a thing is made of is lost | Take it apart with a full bag | `play.gd` `apart` | Yes |
| One of two torches is lost | Make them with room for one | `play.gd` `room`, `make` | Read |
| Arnor never speaks of the graves until the boat is given | Stand by the graves, then talk to him | `play.gd` `_words` | Yes |
| The quest he follows is forgotten | Load a game | `play.gd` `fresh`; Angus, GD mended the same at the same time | Yes |
| The Old Man is dead and his quest stays open | Let a tree of his strike the last blow | `gather.gd` `_sweep` | Read |
| He may get up on the wrong side of a wall | Sleep in a bed by a wall, or fall far from it (only walls near the eye were looked at) | `play.gd` `_beside`, `main.gd` `clear` | In part: the beds there are were right afterwards |
| A roast hangs in the air | Take the hearth away under it | `play.gd` `_cook` | Yes |
| He goes on striking with no button held | Let the button go while the picture is dark | `main.gd` `_button` | Yes |
| The rod does nothing | Be struck in the middle of a cast | `fish.gd` `tick` | Yes |
| The mallet stays in his hand | Be struck while carving the stone | `ch1.gd` `_carve` | Yes |
| Tab, M and L open other panels over the last page | Press them there | `main.gd` `_pressed` | Yes |
| Hallveig's last line writes over the talk about the rune | Take the stone up before the storm is quite gone | `ch1.gd` `_rite_tick` | Read |

Full bag: what he has won lies at his feet (`lying.gd`, Angus, GD). Only what has not been paid for yet waits for room: making, a swap at the counter, the roast on its spit.

## For others (5), all still so on `trunk` today

| What a player meets | How to get it | Where | For |
| --- | --- | --- | --- |
| **No beast can be cut up any more until the game is loaded**, and the one on the table is lost | Be struck, or fall, between the cuts | `fight.gd`: `_cutting` stays true when the act is broken off; clear it when no cut is under way | Ross |
| **What lay in a chest is gone** (six sailcloth in the test) | Take the chest away | `builder.gd` `take_away`: refuse while it holds something, or lay the things down with `Lying.add` | Glenn |
| **The wood for a stage of the ship is gone and the stage is not there** | Leave in the three seconds of knocking | `ship.gd` `_build` pays first; pay in `_done` | Glenn |
| What he throws down in the water cannot be taken up again | Throw something down while he swims | `play.gd` `what` gives a swimmer only the boats; or lay it on the nearest shore in `lying.gd` | Angus, GD |
| The torch's recipe does not come with the fibre out of Arnor's chest | Empty the chest before pulling any grass | `ui/bag.gd` `_done`: what comes out of a chest is not marked in `S.held` | Clark |

## Looked at and right

Saving and loading at eleven steps of chapter 0 and ten of chapter 1 (also while carrying, aboard, at the helm, in the rite); falling on open ground, carrying, talking, building, with the bag open, in the cave and in
his own rite; a word with Arnor at every step at seven hours of the day; boar, deer, roast and bow before anybody asked; talking twice; every recipe made and every thing used; 2,100 talks with the villagers in every state.

## Not tried

Chapter 1 from end to end in one go; the ice and the winter; a night slept in a village bed while the rite goes on; leaving far out at sea on the ship; how any of it feels with the real mouse and keyboard.

## The bots

`sh tools/run.sh bot=qa_odd only=... out=C:/folder` (single odd cases), `bot=qa_chain` (chapter 0 saved and gone on with, hours, falls, wrong order), `bot=qa_ch1` (the same for chapter 1, the boat, the cave).
The parts are named at the top of each. `struck` and `others` in `qa_odd`, the last line of `fall` in `qa_chain` and the slip in `qa_ch1` keep saying `!!` until the five above are mended.
