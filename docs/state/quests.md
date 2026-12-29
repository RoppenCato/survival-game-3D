# Quests, hints and what people say: how it stands

Lorne, LD, 2026-12-28. The words are in `game/text/`; `quests.gd` (Angus, GD) reads the quests, `ch1.gd` and `play.gd` say the lines. **Built, not Checked.**
`node studios/lore/check.js` reads every file and plays the quests through on paper; `sh tools/play.sh lore_words all C:/folder` asks every villager in every season.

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

## What a quest gives (Robin, 2026-12-29)

"Quests should give some reward. It could be as simple as moving the story forward, but could also be opening up new recipes, giving items etc. But there should always be some sort of reward." Each quest has a `gift`
in `quests.json`: `it` what comes into the bag, `what` a line for what it opens or makes his (which, mine). The log's page shows it from the start under "What you get", the plaque at the end; the small quests' pay too.
A quest done before it was ever asked gives its things without the plaque. A game begun at a later chapter gets nothing for the ones before. Test: `bot=gifts_test` (no quest without a gift, nothing given twice).

## The small quests (Robin, 2026-12-28)

"We should add some basic quests like 'hunt 3 boars' etc with appropriate rewards to encourage engaging in the systems ... distributed randomly to islands. Random within reason of course." Code: `game/src/tasks.gd` (Angus, GD);
words: `game/text/tasks.json` (Lorne, LD); test: `bot=tasks_test`.

- **Twenty-four in home water:** three of Arnor's in chapter 0 (beams, the boars by the graves, five boars cut up; one at a time, and only once the story has nothing to ask), the rest in chapter 1.
- **Who asks is dealt anew in each game** among those whose calling it is (`by`), nobody more than two (the one smith up to three), spread over the villages: about seven in Brynjasmark, five in Dagnysnes, three in Torstensdal, two in Saltvik.
  What needs the cave, the mountain or the big island's beasts is asked there only (`HERE`). The deal is in the save (`S.tasks`).
- **When** (`WHEN`, `PAST`): each once the thing it leads to is within reach (mushrooms when he has seen the cave, a stew when he knows the dish), never when it is already done. In the first village nobody asks before Old Aslak or Hallveig has spoken. Angelica and roseroot are not asked for in winter.
- **At most two call (!) in a village at once, and he has at most five open.** A `?` stands over whoever waits to be told. What is brought is counted in the bag and handed over; a hunt or a making counts from when it was asked.
- **What it pays** (Robin, 2026-12-29: "Quests shouldnt reward things like "10 arrows" etc. It should make more sense."): each teaches him something (`TEACHES`), or gives one thing worth having out of the hands of whoever asks: what they make, wear or
  have on their table (`PAYS`; which, mine): Arnor a belt pouch for the beams and a wool hood for the boars, a sack for the boars in the field, a wool cloak for wolves, bracers for leather, the smith three throwing axes for a flint axe shown to him; the south pays silver,
  the north copper and warm things. Never arrows, never a heap of what he picks up himself. `bot=tasks_test` counts any arrow as a fault.
- **What they teach** (Robin's, the same day; test `bot=learnt`):
  - **Five boars cut up at a butcher's table** (Arnor), five deer, five wolves: from then on he cuts that beast up where it fell, with what he has in hand, for half (`butchery.gd`). What he cut up before he was asked counts, but for the last two (mine).
  - **Ten felled with a thrown axe** (the smith, once he has held one): the rune **the Stray**, `docs/state/runes.md`.
  - **Two things brought for one dish** (`too` in `tasks.json`): four angelica and two venison for **venison in leaves** (long breath), in the north mushrooms and venison for **reindeer stew** (health, and the cold bites less for twenty minutes). He gets one to taste and knows the dish.
  - **The lost necklace** in the wolves' cave: on the shore of the black water under the rope bridge (`Cave.BEADS`), off every way that leads through; it gleams now and then when his light is near. It may be found before anybody asks. He keeps it: round his neck, +10 health.
- They stand in the log with their count, can be given up, and are then asked again from nothing.
- **In the south and the north** (chapter 2) people with a name ask them, each only after the first word of their own is said (`Ch2.words`); nobody who has enough of the story to say (`Tasks.NOT`: Onund, Eadgyth, Grima) and nobody
  at a place that has been raided (`_raided`). All twenty-one are asked, given and ended by talk (`bot=small_test`). On the maps: `menus.md`, "Who asks" and "Tracked quests".
- **The wolf's quest:** once a wolf is on his shoulders the `?` stands over the stone altar and no longer over Hallveig; at the altar without one the prompt says "Lay a wolf on the altar" and tells him how (Robin: "That wasnt obvious to me"). Coming to her with the wolf on his back he cannot talk to her, so she calls to him where it goes (`Ch1._not_to_me`).
- **While a rite is held no sign stands over anybody** (`Rite.quiet()`; Robin, 2026-12-29: "The one holding the ritual had a questionmark during"); after it "?" stands over the written stone, never over Hallveig.
- **The red figures in the cave** and Hogni's cold fire say a line each, once (`traces` in `cave.gd`), and Old Aslak has a word about the figures when he has nothing of his own to ask (`Ch1._craft`; words Lorne, LD).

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

## Chapter 2, where he looks (Wayne, QA, 2026-12-29)

- **Ravens on the maps** (`Ch2.clues`; a "?" until 2026-12-29): what he has been told of and has not come to: the places Onund and the folk name for a raid (Skarvik first), the Warm Hall's mouth, Epleton while he wants an apple, the hill on Rimfonn, Vardey's cairn.
- **"Mosa's apple" opens at Grima's word** (`talk:grima:pact`), so that the corner does not send him back south from the middle of the north; the first hint says where Mosa is.
- **Apples in Epleton** (`Ch2._apples`): three from anyone there, once a day. Bodil on the market sells them for silver he may not have.
- **Asleep, with a mark over the head:** the prompt says so and to come back by day (`Folk.asleep`), else E did nothing at four in the morning.
- **A blow at one of the town's own** is answered in words (`Ch2.struck`) and with nothing else.

## The words

| File | What |
| --- | --- |
| `game/text/quests.json` | The sixteen quests |
| `game/text/lines.json` | Every spoken line, by the browser version's ids. Each is under 80 letters; a talk that gives or ends a quest has at most three |
| `game/text/book.json` | Twenty pages of the Lore Book: people, places, beasts; at most 40 words each |
| `game/text/ui.json` | A line for each of the 62 things; the places' names; seasons, runes, the cards |

**Whose a line is, and when** (`Ch1._fits`): in brackets before it stand a calling, a name or the seasons it belongs to, `(fisher winter)`; without brackets it is anybody's, always.

**What a villager says**, in this order: who he is (`line.folk.own`, the three of Torstensdal), a clue, that the Old Man is dead, then one thing of what there is to talk of
(`Ch1._topics`, the commonest several times over): a greeting, his own work; now and then Ormr, the trolls, the south; winter and spring; the ice in winter; the stars on a clear night;
the shadows under the boats, once something great has gone under the hero, never named. When a season is at its end some say that the feast is owed, Hallveig and Arnor each once.
- **Called from a boat that passes** (`Rowers.words`, `line.rowers.hail` and `.fishing`, by turns, under 60 letters): one line as the hand goes up, over the caller's head, no board, no sound, gone by itself after
  four seconds or so. The caller is a man or a woman, so no line says which. The third one he meets speaks of Ulfar's (`line.rowers.ulfar`), once, never after he has seen the Old Man; it is a whisper and opens no quest.
- **The ice is taught by hearsay:** the white bears, the dark does not, stand still when it groans, crawl out where it is white. Gamli tells of the hole.
- **A ship ready in winter lies fast:** Old Aslak says so once, and what opens the sea.
- **The farm whole again** (`seen.steading`): Arnor says so once, at the boat or at the hero's home; after that he no longer talks as one who only keeps graves.
- **At his own altar:** Arnor speaks of it once if it stands on home ground, and says a word at the blót itself.

**Less text, counted** (before winter's lines): a quest's page went from 60 words on average to 18, and 32 more in hints that only show when asked. All lines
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
- **Left out until something needs them:** lines for raids (wary, raided, cower, homeless, mourn, fire), and what a hirdman or a villager
  would say at the hero's altar. They wait in `assets/lore/lore.json`.

## For Robin to judge

**Answered (Robin, 2026-12-28):** the sixteen titles stay as they are; the pine island is Furuholm (it was Torsey), the other four islands keep their names; the runes are Berry-blood (it was Sugar rush) and the Raven-feeder.

1. The humour of the things' lines ("A sword, if you ask nobody who owns one.").
2. Vigdis, Mundi and Nanna of Torstensdal: she clears her grandfather's stones, he fishes a bay that is not his, and Nanna sees more than she says.
3. Hints give directions (south-west, far out east) that are true of the home water as it is now. If the islands are ever rolled anew, they
   must follow.
