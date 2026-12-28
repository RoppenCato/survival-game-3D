# Quests, hints and what people say: how it stands

Written by Lorne, LD, 2026-12-28. **The words stand (`game/text/`); the engine that reads them is Angus, GD's and is not written here.**
Nothing below has been seen in the game yet: it is played through on paper by `node studios/lore/check.js`.

**Robin, 2026-12-28:** "The quest system should be made more basic, and there should be less text. Generally the progression should be
slightly guided by quests, but more that you get overarching quests, like craft a bow and so on. There should be given hints on the
quests."

## The idea (mine)

- **A quest is a goal of several steps that the player works out**: a title of two to four words and one short line in the hero's own
  plain words. No steps are listed and nothing is counted.
- **Hints are asked for**, one at a time: a nudge, then a push, then nearly the answer. A hint about a step already behind him is
  stepped over.
- **When it is done, one line more.** In the book: open ones first, main before side, the done ones small below.
- **Never more than three main ones open at once** (three, only when he does everything at once; else two).
- **Two kinds.** Main: the thread to the chapter's end. Side: opened by a villager's clue or by coming upon the thing itself.

## The quests in order

Conditions are explained in `studios/lore/conditions.md`. "After" is `needs`.

| # | Quest | Opens | Ends | After |
| --- | --- | --- | --- | --- |
| | **Chapter 0, main** | | | |
| 1 | **Who lives here** `quest.shore` | a new game | the first talk with Arnor | |
| 2 | **A roof for tonight** `quest.arnor.house` | that same talk | the house mended, and Arnor told | 1 |
| 3 | **Make a bow** `quest.bow` | the talk when the house stands | a bow and a quiver made | 2 |
| 4 | **Meat for two** `quest.arnor.deer` | the talk after a boar was cut up | roast venison handed to Arnor | 2 |
| 5 | **Sail east** `quest.sail-east` | the roast handed over | the night slept, the boat given in a talk, Brynjasmark reached | 4 |
| | **Chapter 1, main** | | | |
| 6 | **Find my brother** `quest.aslak.brother` | Old Aslak's story, or the adze found | the adze handed to Aslak | 5 |
| 7 | **A wolf for Hallveig** `quest.village.blot` | Hallveig's first talk | the wolf laid, the rite held, the rune taken up | 5 |
| 8 | **Ground of my own** `quest.home` | a wolf's blood in the bag, or Hallveig's words after the rite, or Aslak's about land | a stone raised, and by it a bed under a roof and a fire | 5 |
| 9 | **Build a ship** `quest.aslak.boat` | the adze handed over | the craft learnt and the karve afloat | 6 |
| 10 | **Make a sail** `quest.sail` | Aslak's "I'll show you the sail" (craft learnt, rite held, a home) | the sail learnt and six bolts woven (or the karve afloat, should the cloth be spent first) | 7, 8 |
| 11 | **Past the last island** `quest.sail-out` | the karve afloat | sailed out; the chapter's end | 9 |
| | **Chapter 1, side** | | | |
| 12 | **The best bow** `quest.elm-bow` | the clue, Almey, or elm wood | an elm bow made | |
| 13 | **Learn to fish** `quest.fish` | the clue, or Gamli | a rod, his lesson, a fish | |
| 14 | **Salt from Saltvik** `quest.saltvik` | the clue, or Jorunn | salt got in a swap | |
| 15 | **The Old Man** `quest.old-man` | the clue, or the bear himself | he is dead | |
| 16 | **A pot worth stirring** `quest.pot` | a village's pot tasted | one good dish cooked by himself | |

**What the way out needs that no main quest asks for by name:** flint (the axe for the old pines), salt (Jorunn) and fish (Gamli). The
hints of "Build a ship" name all three, and 13 and 14 lead there.

## What the order keeps

- Arnor's quests move only in a talk with him (Robin, 2026-10-30). "Make a bow" ends by the deed, as nobody waits for it.
- The adze before the shipwright's craft; the rite before the altar and the sail; a stone and a home before the sail (Robin, 2026-11-15 and 24).
- Nothing is a gate that was not one before. Done out of order, a quest is passed over in silence: the cave before Aslak was ever
  spoken to, elm wood before the clue, the bow before the roof. `check.js` walks four such roads.

## The words

| File | What |
| --- | --- |
| `game/text/quests.json` | The sixteen quests |
| `game/text/lines.json` | Every spoken line, by the browser version's ids. Each is under 80 letters; a talk that gives or ends a quest has at most three |
| `game/text/book.json` | Twenty pages of the Lore Book: people, places, beasts; at most 40 words each |
| `game/text/ui.json` | A line for each of the 62 things; the places' names; seasons, runes, the cards |

**Less text, counted:** a quest's page went from 60 words on average to 18, and 32 more in hints that only show when asked. All lines
together went from 2990 words to 2040.

## What changed from the browser version, and why

- **Nine quests became sixteen, but bigger and shorter.** Arnor's boar and deer are now "Make a bow" and "Meat for two"; "Arnor's boat"
  and "East" are one, "Sail east"; "A boat for deep water" is three: a ship, a sail, the way out. New: a home, and the five side ones.
- **"Sail east" ends in Brynjasmark, not at the landing**, so the book is never empty between the shore and Old Aslak. (The played run
  of 2026-11-14 found nothing that pointed to his village.)
- **The home is a quest of its own.** It used to be learnt only from Aslak's refusal to teach the sail.
- **The lines are cut**, few are new. **Arnor's are Robin's own words** (2026-11-13), so what I touched there, all of it: the meeting's third
  line is shorter ("The house by the well still has its bones" is now the quest's line); "I've salvaged what I could, but I am alone" is gone, and "He
  always leaves one alive" is said by the fire of an evening; the thanks for the roof is one line and names the boar and the sinew; two words went out
  of the line about the bow; "Roast me one, and I'll see to my boat" and "Boards in the gaps first" are mine. The graves are told in three
  breaths, not five.
- **Left out until something needs them:** lines for raids (wary, raided, cower, homeless, mourn, fire), for the year's other feasts,
  for your own altar and for shadows in the deep. They wait in `assets/lore/lore.json`.

## For Robin to judge

1. **Titles he approved on 2026-10-29 to 31 are changed:** "The shore", "Arnor's house", "A boar for Arnor", "A roast for Arnor",
   "Arnor's boat", "East", "A wolf for the table"; "Find my brother" stays. The book's paragraphs he approved are one line each now.
2. **Names I gave the five nameless islands:** Torsey (the old pines), Hvalsey, Ravnsey, Selsholm, Svanesey.
3. The humour of the things' lines ("A sword, if you ask nobody who owns one.").
4. Hints give directions (south-west, far out east) that are true of the home water as it is now. If the islands are ever rolled anew, they
   must follow.
