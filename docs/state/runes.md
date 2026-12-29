# Runes, the altar and the year, as they stand in 3D

Robin, 2026-12-29: "Have a look through the runes. Rework them so that they work well in 3D and maybe change /add ones that work better in 3D. Implement the runes and the rune system. Make it work well in
3D and have a good clear menu that is easy to understand and looks nice." The 2D design is `docs/runes-rework.md`. **What is here is mine** unless marked; nothing of it has been felt by Robin yet, and every
number is a first setting, measured by script.

| File | What |
| --- | --- |
| `game/src/runes.gd` (`Runes`) | the list of all runes with their numbers (`DEF`), the altar of his own, the year, the stones round it |
| `rune_moves.gd` (`RuneMoves`) | the runes of the four moves, and the blood they drink |
| `rune_gifts.gd` (`RuneGifts`) | the gifts of the body |
| `rune_marks.gd` (`RuneMarks`) | what runes lay on a foe |
| `rune_fx.gd` (`RuneFx`), `shaders/rune_*.gdshader` | what is seen and heard of them |
| `ui/runes.gd`, `ui/rune_tales.gd`, `ui/charge.gd` | the board, the small moving drawings, the stones beside the toolbar |

`fight.gd`, `foe.gd`, `beasts.gd` and `hero.gd` ask in one line each (`RuneMoves.heavy()`, `guard()`, `dash()`, `shot()`, `strikes()`; `RuneGifts.landed()` and so on). Nothing here has a `_process`.

## The shape: eight places in him, one rune in each

- **Four moves:** the heavy blow (left mouse held), the guard's blow (right, then left: the bash, or the kick without a shield), the dash (Q), the shot and the throw (bow, crossbow, spear, throwing axe).
  A move's rune **drinks the blood he draws**: so many landed blows fill it (`fill`), the dash's also by the way he runs (`RUNS_FULL` 70 m). Full, the next such move is the rune's. **What cannot be done
  where he stands is not done** (nobody in reach, nothing steep, no shield to throw): he does the common move and the blood is kept.
- **Four gifts of the body:** hand (how he strikes), foot (how he moves), eye (what he sees and finds), heart (what he can bear). Always with him.
- **A rune grows by use**, twice (Robin, 2026-10-23), and is newly cut, blooded or deep; it is told in words, never in numbers. There is no upgrading (Robin, 2026-11-10).
- Ár and Bear strength are gifts beside them, always with him; with Bear strength he runs and sprints with a beast on his back as without.
- **Marks** (seen on the body and as a small painted sign over the head); what bites on a mark does half as much again, or what stands below:

| Mark | What it does | Laid by | Bitten on by |
| --- | --- | --- | --- |
| dazed | goes slowly, comes late to his blows, no shield | Thor's blow, the Ram, the Seal's way, the Heavy landing | the Stone-biter, the Hook, the High hand |
| bleeding | loses life, leaves blood on the ground | the Reaper's wind, the Pin, the Running blade, the Wolf's tooth | the Shadow, the Rain, the Homecoming, the Raven-feeder |
| afraid | gives way, strikes at nobody, no shield | the Hawk's stoop, the War-cry, the Unfallen | the Ram, the Shield-cast, the Shadow |
| burning | burns, as from the torch | Thor's blow, the Fire-bringer | the Whirl (throws the fire on), the Reaper's wind |

## The thirty-six

*After the colon what it does; then what it does more when it is blooded; and when it is deep.* The names of 2026-12-29 are working names (`LORE?`, Lorne, LD). The Cat's Hush and the Blood-debt are Robin's
(2026-10-24); Berry-blood and the Raven-feeder Robin chose from the Lore Director's (2026-12-28); the Keen Eye is the canon's.

<!-- list -->
**The heavy blow**

- **The Stone-biter** (`stoneBiter`, gentle): The ground breaks up in a line of rock before you. *The rock runs further. And it throws the dazed into the air.*
- **The Whirl** (`whirl`, gentle): You turn a full turn and throw back all who stand round you. *You reach further. And you turn twice.*
- **The Reaper's wind** (`reaper`, strong): The blow leaves your blade and goes on through all in its way. *It goes further. And it comes back.*
- **Thor's blow** (`thor`, wild): Lightning falls on the one you strike. *It leaps on to one beside him and sets them alight. It leaps to three.*
- **The Hawk's stoop** (`hawk`, wild): You spring high and come down on the one you look at. *You spring further. And all round him are thrown down.*

**The guard's blow**

- **The Ram** (`ram`, gentle): You rush behind your shield and carry a man with you into whatever stands behind him. *You take two. And you rush further.*
- **The Hook** (`hook`, gentle): A line drags the one you look at to your feet, and his shield is torn aside. *It reaches further. It takes two.*
- **The Shield-cast** (`cast`, strong): Your shield flies, bounds off two and comes back to your arm. *It bounds off three. It bounds off five.*
- **The War-cry** (`cry`, wild): All who hear you are afraid, and their shields sink. *It is heard further off. And your breath comes back.*

**The dash**

- **The Hare's leap** (`hare`, gentle): Your dash is a leap, from the ground or in the air. *Higher. And you may leap once more before you land.*
- **The Goat's foot** (`goat`, gentle): You run straight up rock too steep to climb. *Higher. Higher still.*
- **The Seal's way** (`seal`, strong): In water you shoot forward, and out of it. On land you slide and take their legs. *Further. And they lie dazed.*
- **The Shadow** (`shadow`, strong): You are gone from their eyes a moment. Your first blow then strikes as from behind. *For longer. And it kills the one who bleeds.*
- **The Raven's cloak** (`raven`, wild): You spring up and glide on your cloak, wherever you look. *Further. As far as the wind holds.*

**The shot and the throw**

- **The Pin** (`pin`, gentle): Your shot nails him to the ground, or to the tree behind him. *He stays longer. Longer still.*
- **The Rain** (`rain`, strong): Where your shot falls, arrows fall after it from the sky. *More of them. As thick as hail.*
- **The Homecoming** (`homing`, strong): What you throw comes back to your hand through whoever stands between. An arrow turns and finds one more. *Two more. All who bleed.*
- **The Fire-bringer** (`fire`, strong): Your shot bursts into flame where it strikes. *Wider. And the ground burns on.*
- **The Spider's line** (`line`, wild): Your shot draws you after it to where it strikes. *From further off. And you land on him like a stone.*

**Hand**

- **The Raven-feeder** (`bloodlust`, gentle): Each beast or man you bring down closes your wounds a little. *More, if he bled. And your breath comes back.*
- **The Running blade** (`running`, gentle): A blow struck out of a sprint bites deeper and throws him back. *He bleeds. And it opens his guard.*
- **The High hand** (`height`, strong): Struck from above, from a height or out of a leap, they go down. *Harder, the higher you came from. And the dazed do not get up.*
- **The Wolf's tooth** (`tooth`, strong): Your third blow on the same one leaves him bleeding. *Your second does. And he bleeds for longer.*

**Foot**

- **The Cat's Hush** (`catFoot`, gentle): You creep nearly as fast as you walk, and ears must be close to hear you. *Closer still. And you creep as fast as you run.*
- **The Heavy landing** (`landing`, gentle): Leap from a height, and the ground throws back whoever stands where you land. *They lie dazed. And from higher, further.*
- **The Hunter's stride** (`hunterStride`, strong): No wild beast goes for you unless you struck it first. Only the Old Man does. *Deer do not run from you until you strike. And the Old Man lets you be.*
- **Ull's shoes** (`ull`, strong): Snow, ice and steep ground do not slow you. Downhill you fly. *On snow you are quicker than on grass. And you run on without breath, downhill.*

**Eye**

- **Berry-blood** (`sugar`, gentle): Berries you pick quicken your step a while, or until a blow lands on you. *For longer. And no blow ends it.*
- **The Tracker** (`tracker`, gentle): You see the tracks of beasts, and where they lead. *From further off. Of wolves and bears too.*
- **The Archer's eye** (`archer`, gentle): As you aim, you see where it will fall. *Your hand is steadier. And you draw quicker.*
- **The Keen Eye** (`keenEye`, strong): Beasts close by show on the small map before you see them. *From further off. Men too.*
- **The Raven's sight** (`sight`, strong): Stand still, and you see who is there and what lies there, through wall and rock. *Further. And it stays with you as you walk.*

**Heart**

- **The Blood-debt** (`bloodDebt`, gentle): More of what a blow took can be struck back, and you have longer to do it. *Longer. All of it.*
- **The Grudge** (`grudge`, gentle): A blow that lands on you fills your moves with blood, as your own blows do. *Twice as much. Even one you caught on the shield.*
- **The Stone guard** (`stoneGuard`, strong): Your shield stops more of every blow. *And costs you less breath. And who strikes it is thrown back.*
- **The Unfallen** (`einherjar`, wild): Once a day the blow that should have felled you does not, and those round you give way. *You rise with more of your health. And your moves are full.*
<!-- /list -->

## The altar, the rite and the year

- **The year:** `Play.S.season` (spring, summer, autumn, winter) and `Play.S.turned` (the day it began). The village's blót turns the first summer. After that a season is due
  once `LONG` 6 days have gone (the 2D's number), and it waits for him: nothing is lost by waiting (Robin, 2026-10-23). `Runes.turn()` turns it the morning after a rite.
- **The altar of his own** (Robin): 12 stone, buildable once Hallveig has spoken of it. A beast is carried there and laid (E), if the season is due and a fire burns
  within 9 m; if not, a line says which is missing. E "Hold the blót": the scene is `rite.gd`'s (`rite.md`); up to three stones rise, he takes one (E), lightning
  breaks the others. If he owns every rune the season turns all the same.
- **The beast decides how strong the offer is** (Robin): boar and deer call up gentle ones, a wolf strong ones, a bear and any troll wild ones; when there are too few of that strength left, weaker ones. The three
  are for three different places if it can be, first for places where he has nothing yet. A man's blood is not built.
- **The first of a place is awake at once.** The others sleep until he wakes them at his altar for 5 health, and nowhere else (Robin). A rune newly woken has no blood in it.
- **The library stands behind the altar as small stones** (Robin), the woken ones red: eleven in a bow, fourteen behind them, seventeen behind those, none in a fire, a wall, a tree or the water (`Runes._stands`). They are cut like the great
  ones (`Rite.stand`). E at a sleeping one wakes it; E at the altar opens the board.
- **`Runes.give(id)`** gives a rune from anywhere (a stone in a troll's hall, a chest): no other place in the world does it yet.
- **Arnor speaks at the blót** if he lives within 30 m of it. **Winter** gives no berries, grass, flax, angelica or roseroot by hand.
- **His own rite waits by its altar** until he takes a stone; the storm, the music and the hush fade between 35 and 70 m from it (`Runes.at_rite`).
- **Each rune has its own sign,** out of `tools/sculpt/runesigns.json`: `Runes.strokes(id)` as lines (the stones' shader cuts them), `Runes.sign(id)` as a picture.
- **An older save:** its runes come over into the new places by themselves, for their names (ids) and places are the same.

## The board (`ui/runes.gd`)

- **A picture stone with himself in its doorway**, his eight places round him: the four moves to the left, the four gifts to the right, each with its name and its stone, red if awake, an empty hollow if he has none. Beside
  it a sheet: the runes he has for the place he points at as carved stones, and for the one he points at its name, one line, **a small moving ink drawing of what it does**, its age, how far it is on its way,
  and the marks it lays and bites on. A place where he has nothing says so in a word; runes he does not have are not shown.
- **At his altar** (E) he changes: "Wake it with your blood", the blood runs into the sign for a little over a second and it is red. **Anywhere else it only shows**: a flap of the Tab screen and a thumb of the
  book, once he has a rune. A rune he has not looked at yet carries the red mark.
- **Mouse and keys:** 1 to 8 the places, up and down from place to place, left and right from stone to stone, Enter wakes.
- **Beside the toolbar** the stones of his moves, which fill with red; a full one stands forward in a rim of gold.
- **In the arena** any rune at any of its three ages can be tried (the button "Runes").

## Tests

- `sh tools/run.sh bot=runes_test [only=rules,heavies,guards,dashes,shots,gifts,marks,odd,kinds] most=300`: each rune at each age, with the weapons it can be used with, does what it says; the moves in the air, in
  the water, twice at once, as he dies, with those they were meant for gone, and in the cave; every move on every kind there is.
- `bot=runes_board [only=none,few,all,wake,try,ring,bar]`: the board in pictures and by presses. `bot=rune_tales at=0.30,0.44`: a sheet of all the small drawings at those moments.
- In the ring by hand: `play="ring farmer:2; rune hook:2,1; guard; snap a"` (`arena.gd` has the words).
