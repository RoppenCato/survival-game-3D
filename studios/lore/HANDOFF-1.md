# Handoff 1: quests, lines, the book and the world's words

From Lorne, LD, to Angus, GD, 2026-12-28. The words are in `game/text/`; how the quests hang together is `docs/state/quests.md`; what each
condition is in the browser version's code is `studios/lore/conditions.md`. **After any change: `node studios/lore/check.js`** (`-v` shows
each quest open and close along four roads). Its `Engine`, `holds` and `ready` are the whole quest engine, thirty lines to carry over.

## What the game must do

1. **Keep what has happened** in the save as a set of strings (`S.did`), added where it happens. The list with the place in the old code
   for each is in `conditions.md`.
2. **Look at the quests** when something is added, and once a second. Open, done and passed over as `Engine.turn` does it. The calls
   `quest(id)` and `done(id)` in `play.js` and `ch1.js` then go away; `S.q` and `setQ` stay for what Arnor does, where he stands and his house.
3. **Hints on asking**, one more each time, stepping over those whose `past` is true. Wait a little between two (mine: ten seconds).
4. **The marks** `!` and `?` from `mark`, by the rule in `conditions.md`; plus Arnor come over and Hallveig after the rite, as they were.
5. **The end of chapter 1** (`UI.ending`) shows `quest.sail-out`'s title and `more`, not `quest.aslak.boat`'s.
6. **The claim stone is on the building board once `quest.home` is open** (it was: a wolf's blood held, or Aslak past the adze).
7. **At most two side quests open at a time** (mine): while two are, a villager keeps the clues `salt`, `gamli`, `elm` and `oldman` to himself and says
   something else. Else the first village opens four in five minutes. The others (cave, flint, pines, flax, ruin, name, root) are always free.

## The lines, where they differ from the old code's use

- Old ids and their order are kept, so `line('line.aslak.sail-land')[1]` and the like still work. Read `(role) ` off the front as before.
- **`line.arnor.deer.bow`** is new: say it in place of `line.arnor.deer` when he has already made the bow (`made:bow`). Pass over
  `line.arnor.wait.deer[0]` then too.
- **`line.folk.greeting`**: say any of them; the filter (`i < 13 || i > 16`) is not needed. **`line.folk.roles`**: the filter on iron, silver and barley
  is not needed; merchants now have words of their own.
- **`line.rune.strong-back`**: say both lines (it was the second only).
- **Not asked for by the old code**, for more variety among the big island's grown villagers: `line.folk.ormr`, `rumour.trolls.north`,
  `rumour.south.town`, one line a talk, now and then. They are the glimpses of chapter 2.
- `{place}` in the clues of pines, flax, oldman and ruin becomes `where.<clue>` in `ui.json`.
- The people's own rule: a story is told a line a press; a remark is one a talk; none says the same twice running.

## The rest

- **`ui.json`**: `item.<id>` for the line under a thing's name (62). `place.<id>` for the lettering on arrival: villages 0 to 5 are brynjasmark, dagnysnes,
  torstensdal, saltvik, ulfarstad, tangholm; islands with no village: 4 almey, 5 torsey (its name is Furuholm; the id is kept), 6 hvalsey, 7 ravnsey, 8 selsholm, 9 svanesey. The starter
  island has no name until a stone stands at the farm: `place.thorgunnastad`. `rune.<key>` with the keys of `S.runes`; `card.<what>` and `.line` for the big cards.
  The season's line is still `line.year.opens`.
- **`book.json`**: a page opens by its condition, silently; a small mark on the book is enough. Tabs: people, places, beasts.
- Interface words (notes, prompts, keys) are not mine and not here.
- The names of the wreck's shore and the burnt farm are never shown as places on arrival; he wakes there knowing nothing.

## Not sure

- Not seen in the game, so not judged: how long a line stands, whether two lines fit the talk window, whether the hints come at the right time.
- `has:sailcloth:6` follows `KARVE[2].c.sailcloth`. Change the one, change the other.
- The hints' directions are read off the island data as it is today.
- The Old Man counts as killed when he dies; the old code counted from the skinning. Either will do.
