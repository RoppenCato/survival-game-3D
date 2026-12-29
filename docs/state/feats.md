# Achievements: how they stand

Walter, 2026-12-29 (the night). **Robin:** "I want an achievement system. Here we can add some QoL stuff and other things to work for. It goes in the book instead of the Runes page. Achievements should be divided in cathegories,
but we can have just one cathegory for now until we expand it." "Achievement should show once you have butchererd the first of its kind." **Built, not Checked.**

| File | What |
| --- | --- |
| `game/text/feats.json` | What there are: category, name, what is asked, the line in the book, what it gives. Its `about` says how one is written. The words are mine until Lorne, LD has been over them (`LORE?`) |
| `game/src/feats.gd` (`Feats`) | Counts, wins, the home's ticks, old saves |
| `game/src/ui/feat.gd` (`UiFeat`) | The sign when one has begun; the plaque when one is won, a carved board with the medal let into it; the medal: bronze when won, dark oak while under way |
| `game/ui/feat/<id>.png` | What each is known by, and `gift_<piece>.png` what it gives, drawn after the game's own models: `python tools/art/plates.py <folder> signs to=game`. A new achievement wants a line in its table `SIGNS` |
| `game/src/ui/lore.gd`, `tile.gd` | The page in the book, and its line in the list |
| `game/src/belt_lamp.gd` (`BeltLamp`) | The horn lantern at his belt |
| `tools/sculpt/feats.py` | The carved bed, the horn lantern, the cloak pin, the lantern post |

## How it works

- **One call counts: `Feats.count("butchered", "boar")`**, one line where the thing happens. It is `Play.did`, so what is counted is `S.did`, and whatever an old save did before there were achievements counts.
- **What is asked** is a count (`count`: one moment, `x:*` all that begin so, `kinds x:*` how many different ones), or one of `Feats.ASKS` (things kept in chests, people helped), or a list of `ticks`.
- **None is shown before he has done the first of it** (Robin; `first` says from how much on where one is too little: rowing, meals, things in a chest). Then a small sign low at the left; each step further a word on the glass where there are twelve or fewer.
- **What it gives** is done by `gives` (a skill of the knife, a thing), or a `piece` on the building board (`Ch1.may_build`), or by whoever the reward is about asking `Feats.won("fish")` in one line.
- **In the save:** `S.feats` = begun, won (with the day), the lantern lit or not, the last season seen, what there is of a home.
- **A new category** is a line in `groups` and `group` on its achievements: the book puts a heading over each.

## Which there are (Robin's: the beasts and the home; the rest, all numbers and what they give: mine)

| | What is asked | What it gives |
| --- | --- | --- |
| Afraid of the pig | 5 boars butchered at a table | he butchers a boar where it fell |
| More holes than hide | 5 deer | the same for deer |
| All coat | 5 wolves | the same for wolves |
| Hollow hairs | 4 reindeer | the same for reindeer |
| A roof of your own | nine ticks: walls all round, a roof over the bed, a door, a floor, a bed, a hearth, a light, a workbench, a chest | the carved bed, and a better rest in it: +20 health and +30 breath for 20 minutes |
| Nobody leaves hungry | 25 meals cooked | two get done at once over every fire |
| The long sitting | 12 fish | they bite in half the time |
| Hands like bark | 2.5 km rowed | he rows a quarter faster |
| The long view | 3 high places | the map opens half as far again round him |
| Other people's beaches | 6 islands set foot on | a carved ship's post to build |
| Not today | 10 felled within 3.5 s of a parry | a parry gives 22 breath back |
| The year goes round | 2 seasons turned | a high seat to build |
| A place for everything | 200 things kept in his chests | Z at one chest fills all of his within 30 m with what they hold already |
| No stranger to the dark | 10 minutes in the dark with a light | the horn lantern: T lights it, both hands free, about half a torch's light; it frightens no wolf |
| Dry feet | 4 lengths of pier | a lantern on a post to build: its horn shines of an evening and lights the ground 12 m about |
| Good neighbour | 6 small quests | a silver cloak pin, +12 breath |

- **No bear and no seal:** neither is ever cut up at a table (the Old Man is skinned where he falls, there is no seal to hunt).
- **Cut up where it fell gives half** (`Butchery.FIELD`), and all of it with the rune of the clean cut (`Runes.on("cleanCut")`; `runes.md`).
- **The home** is counted from what truly stands within 14 m of the bed he has it round, not from pieces strewn about: walls are shut when 47 of 48 ways out from the bed end at one (a chink is a home, a length left open is not). It is looked through
  anew only when something was built or taken down. A home on another island counts as the one that has most.
- **The three quests that taught the knife are gone from the small quests** ("Five to the table" and the others; Robin). Whoever had them open finds them no more in the log; what was cut up counts. Whoever had learnt it has the achievement.
- **An old save:** what it has reached already is won at the first load, told of once in one sign ("7 reached already"), without a heap of plaques.

## Tests

`sh tools/run.sh bot=feats_test only=words,count,cut,home,gives,lantern,old` (rules, old saves); `only=look` with a window at full size for pictures. The book's page: `book_test` (`only=look at=feats,feat.base`), `ui_test only=book`.
