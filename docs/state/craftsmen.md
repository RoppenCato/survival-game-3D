# The craftsmen at his home

Robin, 2027-01-01: "For example you could have a butcher that can work for you. You would bring an animal and he would work on it, and it would give you a lot more material than normal (but take like a whole day?). You could
then do things that would give better butcher tables, knives, etc etc. Things that help you prepare meat in different ways and open up new recipes." "Same idea with other like blacksmith, boat guy." "They would also have
their own chest by their station." Of their quests: "be its own row in the tracking. But one quest at a time from each hirdman." And: "You can recruit a butcher for me automatically same time with Arnor for now, so we can try things."

They stand in the place of professions: he learns no trade, he has people who know one. How it is done and every number below are mine.

Code: `game/src/crafts.gd` (all rules and numbers, as data at its top), `game/src/ui/craft.gd` (the board), `game/src/crafts_yard.gd` (what one sees of the work), `game/src/butcher.gd` (the man), words `game/text/crafts.json`
(mine until Lorne, LD has been over them; the butcher's name, Styr, is a placeholder, `LORE?`). Save: `S.crafts`, `S.honed`, quests as `S.quests["craft.<who>.<step>"]`.

## How it goes

- **The butcher comes the morning Arnor comes**; where Arnor lives already, at once. Both live at the home like his fellows (`hird_home.gd`, `MEN`), neither sails nor fights.
- **Station and chest:** the butcher's table, Arnor's grindstone (or anvil), on his own land; the nearest chest within 4.5 m is theirs. What is ready goes into it; what finds no room there they keep until there is some. Nothing is lost.
- **E with a beast on his shoulders at the butcher's table:** "Leave it with Styr". Held: lay it up and cut it oneself, as before. It is ready 24 hours of the game later, wherever he is meanwhile, asleep too. Two can wait, five with the meat hooks. One lies on the table, the rest hang, or lie beside it without hooks.
- **E at the station, or a talk when nothing new is to be said:** the board: what he has in hand and when it is ready, and what one can leave with him. Two such orders at a time.
- **One quest at a time from each, the next not before the next morning.** ! and ? stand over them as over anybody. At the side of the screen they have a row of their own, "At home", with a face in the number's place; they never push another quest out. In the log under "Your home". They cannot be given up.

## Styr, the butcher

| Quest | Asks | Opens |
| --- | --- | --- |
| A table for Styr | a butcher's table and a chest beside it | he works: twice what a table gives; meat hooks to build |
| Three to begin with | three beasts left with him | the rare things twice as often |
| A better edge | 4 flint, 1 antler | two and a half times |
| Smoke gets in everywhere | a smoking hut by his table | smoked ham: +50 health, 40 minutes, the longest meal there is |
| Nobody asks what's in it | 3 salt, 4 sinew | sausages (+54, mends a little); over the fire sausage pot (+60, mends more) |
| Iron on the table | iron knives of Arnor's | three times; the feast roast (+65, 25 minutes, a sprint costs less) |

## Arnor, the smith

His own story comes first when he has something to say. Then:

| Quest | Asks | Opens |
| --- | --- | --- |
| Something to grind on | a grindstone and a chest beside it | he whets a weapon or a tool overnight (10 hours, a piece of leather): a tenth harder |
| Try the edge | six felled with something he has whetted | he doubles clothes: a tenth more off a blow |
| Fire and bellows (after his word about copper) | furnace, hearth, anvil | he smelts: a bar for every piece of ore |
| Hot, cold, hot | 3 copper bars, 4 charcoal | he tempers what is of metal: a fifth in all |
| Knives for Styr (when Styr has asked) | 3 iron bars | the iron knives |

What he betters is **the kind of thing, once and for good** (`S.honed`): another flint axe is as good as the first. No wear, nothing to keep up. The bettered numbers are laid over the game's own (`Crafts.edges()`), so a fight, a tree and the card all find them.

## Tests

- `T=110 GODOT="--headless --fixed-fps 60" LIGHT=1 sh tools/run.sh chapter=2 bot=crafts_test most=100` plays the first five of Styr's and Arnor's first by the game's own E; `part=late` the rest.
- `bot=crafts_look out=C:/folder` the yard with everything in it, and him at his table.

## Not done

How one wins a butcher (he comes by himself for now), the shipwright, feasts (with the raids).
