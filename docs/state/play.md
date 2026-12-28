# The play itself: how it stands

Angus, GD, 2026-12-28. Code: `game/src/play.gd` (`Play`), `smith.gd` (Arnor), `quests.gd`, `text.gd`, `hands.gd`, `main.gd`. Carried over from the browser version's
`play.js`; numbers are its numbers unless marked **mine**.

- **`Play.S` is everything that is saved** (`user://saves/<n>.save`): the bag (24 slots, the first six in reach of 1 to 6), what he wears, the quests, what he has met
  (`did`), the day and its hour, Arnor's chain (`q`), chapter 1's own part (`c1`), chests, what he built. `take_over` reads an old save as far as it can be read.
- **The chain of chapter 0** is `CHAIN`: shore, house, meat, deer, sleep, boat, east, done. It moves only in a talk with Arnor (Robin, 2026-10-28) and what he says is in
  `game/text/lines.json`. The quests in the book read `Play.did(...)` moments and conditions, not the chain.
- **What E does** where he stands is one list, `Play.what()`: every system puts in its own (`add(label, x, y, z, distance, what_it_does)`), the nearest wins, and a lower
  distance is a stronger claim. Chapter 1's own come from `Ch1.what`, the boats' from `Boat.what` and `Ship.what`.
- **Things made** come from `Data.items()` (game/data/home/items.json). A recipe is known when its key thing has been held; by hand, at a bench, at a loom.
- **Falling** costs nothing: he wakes where he last slept, or by the wreck, and his boat, if she lies by another island, has drifted in at the shore there (`boat_to`). **Sleeping** skips the night, and what hangs over
  the fire is roast by morning and berries can be eaten again. **Shutting the window** saves, as F8 does; from the start screen nothing is saved.
- **The first start** (`Main.set_out`): he gets to his feet by the wreck, three bare keys are shown, and the first quest waits until he stands.
- **Chapter 1 from its start** (`Play.chapter_one`): what he has by then is mine.

Played by script: every step of chapter 0 but the rowing (see `testing.md`). Not judged by Robin: all of it.

## What the bag has no room for

`game/src/lying.gd` (`Lying`), 2026-12-28, mine. Nothing he has won is lost: what does not fit lies in a heap at his feet, and so does what he throws out of the bag and what was in a
chest he takes down. A heap is taken up with E, as much of it as there is room for; it floats if it fell in water and lies on the ice in winter. Heaps are kept in the save (`S.lying`).
While a foe is at him within 7 m (`Fight.at_him`; one that only watches or warns does not count) no small thing on the ground asks for E, and news of quests waits until none is within 15 m.

## The meal with Arnor

`game/src/supper.gd` (`Supper`), 2026-12-28. Robin's own design is that the day runs down to night when the roast is handed over. It is a small scene now (mine): the two sit on their logs by
the fire and eat for ten seconds while the sun goes down over them, and the eye goes slowly round. The roast is given and the quest moved on before its first frame, so leaving in the
middle loses nothing. While something raw turns on a spit and he stands by it, the eye goes round so that his back does not hide it (`Play.at_spit`).
