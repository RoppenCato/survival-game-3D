# Achievements: how they stand

Walter, 2026-12-29; the list, the categories and the page anew by Glenn, 2027-01-01. **Robin:** "I want an achievement system. Here we can add some QoL stuff and other things to work for." (2026-12-29) Of what they ask, 2027-01-01: they "should make
sense and be something active. 'Sailing X distance' is not an interactive achievement. Killing X enemies is. Doing X quests is. Discovering X islands is. Cooking X different dishes is. Cooking 100 dishes is not", and "put them into cathegories so its easy to
see" as World of Warcraft's are: **all are shown, the done ones lit, the others grey with what they ask and give.** **Built, not Checked.**

| File | What |
| --- | --- |
| `game/text/feats.json` | What there are: category, name, what is asked, the line in the book, what it gives. Its `about` says how one is written. The words are mine until Lorne, LD has been over them (`LORE?`) |
| `game/src/feats.gd` (`Feats`) | Counts, wins, the home's and the harbour's ticks, old saves |
| `game/src/ui/book.gd`, `tile.gd`, `lore.gd` | The page: categories, rows, the right leaf |
| `game/src/ui/feat.gd` (`UiFeat`) | The sign when one has begun; the plaque when one is won; the medal: bronze when won or a step of it is, dark oak until then |
| `game/ui/feat/<id>.png` | What each is known by, and `gift_<piece>.png` what it gives, drawn after the game's own models: `python tools/art/plates.py <folder> signs to=game`, then import. A new one wants a line in its table `SIGNS` |
| `tools/sculpt/feats.py`, `karve_looks.py` (the sun's wheel), `cold_ground.py` (`cold_horn_post`) | The models of their own |

## How it works

- **The rule for a new one** (after Robin's words): kinds, firsts and feats; a plain count only where each one is a meeting (a beast, a parry). Nothing on distance, time or luck, nothing that can be missed for ever, and what it gives changes the thing done or is a look for home or ship. No reward does what a rune or Rested does.
- **One call counts: `Feats.count("butchered", "boar")`**, one line where the thing happens. It is `Play.did`, so what is counted is `S.did`, and what an old save did counts.
- **What is asked** is a count (`count`), one of `Feats.ASKS`, or `ticks`: each waits for a moment of `S.did`, or is told by one of `Feats.SETS` (the home, the harbour, the runes). `steps` is one that goes on (the beasts, the islands).
- **How a foe fell:** `Foe.hurt` tells `Feats.struck` how his last blow met it (had it noticed him, out of a leap, with what), and `Feats.fell` reads it. Shots and throws say so in `o.with`.
- **What it gives** is a `piece` on the building board (`Feats.gave`, asked by `Ch1.may_build`), a thing (`gives`), or whoever the reward is about asks `Feats.won("fish")` in one line.
- **In the save:** `S.feats` = `v` 2, begun, won (with the day), steps, the lantern lit or not, the last season seen, what there is of a home and a harbour.

## The page

Five categories stand at once over the left leaf, each with how many are done ("3 of 7"); a press opens one, at what is new in it, else at what is nearest to done. Under them its rows, always in the same order, without a scroll bar: medal, name, what it asks, and a bar
with the count for what is under way. Pale: not begun. No points, no percentage, no total. **A red point only for what was won or moved a step on**, on the row, its category and the book's tongue. The right leaf shows what it asks and gives, for one not begun as well.

## Which there are (Robin's: the beasts and the home; the rest, all numbers and what they give: mine)

| | What is asked | What it gives |
| --- | --- | --- |
| **Hunting and fishing** | | |
| Afraid of the pig, More holes than hide, All coat, Hollow hairs | boars, deer, wolves, reindeer (in the north) butchered, in four steps | see "The steps" |
| Never heard a thing | 5 beasts whose last blow found them unaware | antlers on a post to build |
| Sitting still | 6 kinds of fish | they bite in half the time |
| A hole in the sea | a fish through the winter ice | thin ice bears him twice as long |
| **Home and food** | | |
| Worth coming back to | nine ticks: walls, roof over the bed, door, floor, bed, hearth, light, workbench, chest | the carved bed, which makes Rested last two minutes more |
| Nobody leaves hungry | 8 different dishes and drinks | two get done at once over every fire |
| A place for everything | 40 different things in his chests | Z at one chest fills all of his within 30 m with what they hold already |
| Dry feet | a harbour: four lengths of pier, and within 10 m a boat of his, a light, a chest | a lantern on a post to build |
| Nicer than it has to be | 12 different decorations built | a tafl board to build (for a chest or a table with nothing on it: the plain table has its supper in its shape) |
| **Exploring** | | |
| Other people's beaches | islands set foot on, in any water: 6, then 10 | he rows a quarter faster; then a carved ship's post |
| The long view | 3 high places | the map opens half as far again round him |
| No stranger to the dark | the far end of the cave, by Hogni, with a torch or lantern lit | the horn lantern: T lights it, both hands free |
| Off the edge of the map | the south and the north | the sun's wheel for a sail, and madder red for it |
| Three keels | 3 kinds of ship launched | every ship takes a quarter less timber and wood (rounded up) |
| **Fighting** | | |
| Not today | 10 felled within 3.5 s of a parry | a parry gives 22 breath back |
| Out of a clear sky | 10 felled by a blow out of a leap | that blow costs twice the breath, not three times |
| Whatever is at hand | one felled with each: sword or knife, axe, club, spear, bow or crossbow, something thrown | the first blow at somebody after changing weapon costs no breath, once in 6 s |
| Three ways in | in the south's raids: up by the rope, through a broken gate, away with loot unheard | he climbs a rope twice as fast |
| **Folk and seasons** | | |
| The year goes round | 2 seasons turned | a high seat to build |
| Good neighbour | small quests done for 6 different people | a silver cloak pin, +12 breath |
| Cut in stone | a rune of each kind held | a tall rune stone to build |

- **The steps** (Robin, 2026-12-30; since the butcher among his hirdmen takes over the table, 2027-01-01, only the field's). They count by the kind, wherever it was cut up (`Butchery.count`):

  | Butchered | What it gives |
  | --- | --- |
  | 5 | he butchers one where it fell, for half |
  | 25 | one on his shoulders slows him no longer |
  | 50 | where it fell it gives as much as at a table |
  | 100 | he carries two of them |

  The double yields (75 and 250) are gone; `Butchery.gives(kind, true)` is what a table gives. Mine: the knife goes quicker (85, 70 and 55% of the time from 25, 50 and 100). All a table gives where it fell also with the rune of the clean cut.
- **The home** is counted from what truly stands within 14 m of the bed he has it round: walls are shut when 47 of 48 ways out from the bed end at one. It is looked through anew only when something was built or taken down.
- **No bear and no seal:** neither is ever cut up at a table.
- **Dropped:** rowing, which was distance. Whoever had won it keeps it (`learnt:row`).
- **An old save** (`Feats.take_over`, `_anew`): what is won stays won with what it gives; whoever had the ship's post at six islands keeps it; the beasts' steps are counted anew; what was begun of the ones that ask for something else now is counted from what he has done; whoever has Hogni's adze has been at the cave's end.
  What it has reached already is won in silence and told of once in one sign. How a foe fell, and the ways into a raid, were not kept before and begin at nought.

## Tests

`LIGHT=1 GODOT="--headless --fixed-fps 60" T=400 sh tools/run.sh bot=feats_test most=100` (rules, a harbour, blows, the cave, old saves); `only=look` with a window for the pieces. The page: `book_test only=feats`, and `only=medals out=...` every category in an early game and a late one. The sail on the yard's board: `ui_test only=ship all=1 pic=1`.
