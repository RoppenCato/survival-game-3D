# Runes, the altar and the year, as they stand in 3D

Robin, 2026-12-29, night: "We need to rework the runes so that they are more straightforward and clear to use/see in game." "It can be its own tab as it is on Tab, but it should be the same kind of interface as Gear
and Craft." "Order the Runes by combat, utility, gathering etc instead. And we only limit it by that you can use up to three runes at a time for now. So you activate them there in the menu. We'll expand on that
system later." "Choose some basic runes that work well in 3D and implement them. They shouldnt be overpowered and shouldnt affect increased gathering."

**The thirty-seven runes in eight places, charged by blood and growing by use, that stood before are gone; they stand in commit 86a8c616** (`rune_moves.gd`, `rune_gifts.gd`, `rune_marks.gd`, `rune_road.gd`, their
board, signs and tests). The 2D design is `docs/runes-rework.md`. Marked **Robin** is Robin's own; the rest is **mine**, a first setting measured by script and not felt yet.

## How it works

- **A rune is one plain thing, told in one sentence with its numbers.** At most **three are active** (Robin), put on and off with a click in the menu, wherever he is. No places, no blood, no ages, no marks.
- **What has a wait shows it beside the bar of six** (Robin: "a small icon fading like a clock"): its sign goes dark and is uncovered like a clock's hand going round, with the seconds on it; ready again it has a gold
  rim, a small pop and a quiet sound. One without a wait is a smaller, still sign.
- **A wait is spent only when the rune did something**: a blow out of a leap into the air, a cry with nobody near, keep it. It belongs to the rune: putting it away and on again does not shorten it, and it is kept in the save.
- **A rune newly got is active at once while there is room.** A fourth is not put on; a line says to put one away first.
- **Only what he has is shown**, without question marks or a count.

| | Rune (`id`) | What it does | Wait |
| --- | --- | --- | --- |
| **Combat** | The High Hand (`height`), **Robin** | a blow out of a leap stuns whoever it hits for 1 second | 10 s |
| | The Stone-biter (`stoneBiter`) | the heavy blow breaks a raised shield aside and goes through | 12 s |
| | The Stone Guard (`stoneGuard`) | a parry throws everyone else within 5 m back | 10 s |
| | The War-cry (`cry`) | a bash or a kick comes with a roar: all within 6 m give way for 3 s | 20 s |
| | The Nail (`pin`) | a shot or a throw nails whoever it hits to the spot for 3 s; his arms and his shield are free | 20 s |
| | The Archer's Eye (`archer`) | while he aims he sees where it will come down | |
| | The Raven-feeder (`bloodlust`) | each he brings down gives 5 health | |
| | The Stray (`axeback`), **Robin** | the thrown axe is back in his hand after 2 seconds (`stray.gd`) | |
| **Utility** | The Seal's Way (`seal`), **Robin** | he slides twice as long and twice as fast (Q), for the same breath | |
| | The Hare's Leap (`hare`) | one more leap in the air | |
| | The Raven's Cloak (`raven`) | he glides for as long as Space is held | |
| | The Cat's Hush (`catFoot`) | he creeps twice as fast and is heard half as far | |
| | Ár (`ar`) | what he eats lasts twice as long | |
| **Gathering** | The Clean Cut (`cleanCut`), **Robin** | a beast cut up where it fell gives all of it, not half (`Butchery.clean`) | |
| | Bear strength (`strong`), **Robin** | what he carries does not slow him | |
| | Berry-blood (`sugar`) | berries make him run 15 percent faster for 2 minutes | |
| | The Keen Eye (`keenEye`) | beasts within 40 m show on the small map, red those that are after him or may be | |

- **No rune gives more of what he gathers** (Robin), but the Clean Cut, which is Robin's own: it only takes away the loss.
- **Trolls** are not nailed, frightened or thrown; a leap's blow stuns only those small enough to reel. His own men, tame beasts and people at peace are never touched.
- **The stun is counted from where the recoil of the blow ends**: any blow out of a leap makes a man reel for 0.7 s, with the rune he stands dazed for 1.75.
- **Names** are Lorne, LD's (`game/text/runes.json`). The Clean Cut's name and tale are Ron's (`LORE?`).
- **Left out, for later:** the Blood-debt and the Unfallen (Robin's words of 2026-10-24 about health struck back), the great spectacles (lightning, the rain of arrows, the North Road).

## How he gets them

- **The village's blót** gives Ár. **The cairn on Vardey** the Raven's Cloak (or another, if he has it). **The Old Man** Bear strength. **The smith** the Stray, for ten felled with a thrown axe.
- **At his own altar a better beast gives more to choose from** (mine): boar and deer 2 stones, wolf 3, bear and troll 4, as far as the rite has places (`Rite.SPOTS`, three today). No two of one kind while it can be helped;
  the first storm of his own offers Robin's own ones first; the Clean Cut only once he has learnt to cut a beast up where it fell. If he has them all the season turns all the same.
- **The stones behind his altar** are the runes he has; E at one opens the menu at it.

## The files, and how to add one

| File | What |
| --- | --- |
| `runes.gd` (`Runes`) | the list `DEF` (name, kind, sentence, keys, wait, numbers); `on`, `ready`, `left`, `spend`, `learn`, `put_on`, `put_off`, `known`, `offer`, `called`, `tale`, `does`; the altar, the year, `take_over` for old saves |
| `rune_combat.gd`, `rune_utility.gd`, `rune_gathering.gd` | what those of each kind do |
| `rune_cairn.gd`, `stray.gd` | the scene on Vardey; the axe that comes back |
| `rune_fx.gd`, `shaders/rune_wind`, `rune_wing`, `rune_lights` | what is seen of them: a ring along the ground, dust, his wings, the lights at the cairn |
| `ui/rune_flap.gd` (`UiRuneFlap`), `ui/rune_try.gd`, `ui/charge.gd` | the flap "Runes" of the Tab screen; the arena's board, the same leaf; the signs beside the bar |

**A new rune:** a line in `DEF`; a function in the file of its kind that asks `Runes.on(id)` or `Runes.ready(id)` and, when it has done something, `Runes.spend(id)`; one line where it happens (`fight.gd`, `hero.gd`); a sign in
`tools/sculpt/runesigns.json` (then `python tools/ui/signs.py`, and `python tools/sculpt/village.py` for its stone); its name and tale in `game/text/runes.json`; a part in `runes_test.gd` and in `runes_look.gd`. **A new kind:** a word in `KINDS`.

- **Saved:** `runes` {id: 1}, `rune_on` [three at most], `rune_wait` {id: seconds}.
- **Old saves** (`Runes.take_over`, `NEAREST`): each old rune becomes the one nearest to it, those that were awake first; he has as many as before, as far as there are so many. Nothing else of the old ones is kept.

## The altar, the rite and the year

- **The year:** `Play.S.season` and `Play.S.turned` (the day it began). The village's blót turns the first summer. After that a season is due once `LONG` 6 days have gone, and it waits for him: nothing is lost by waiting
  (Robin, 2026-10-23). `Runes.turn()` turns it the morning after a rite. **Winter** gives no berries, grass, flax, angelica or roseroot by hand.
- **The altar of his own** (Robin): 12 stone, buildable once Hallveig has spoken of it. A beast is carried there and laid (E), if the season is due and a fire burns within 9 m; if not, a line says which is missing. E "Hold the
  blót": the scene is `rite.gd`'s (`rite.md`). It waits by its altar until he takes a stone; the storm and the hush fade between 35 and 70 m from it (`Runes.at_rite`).
- **A bear and a troll cannot be carried: their heart is laid there in their stead** (`Runes.HEART`). The Old Man gives his when he is skinned. It goes back into the bag if the stones are taken from under it.
- **The cairn on Vardey** (for Lorne, LD's `quest.cairn`: "A rune that nobody else has") stands wherever the mark `vardey.cairn` is, as high as a man. E "Lift the top stone", E "Give it your blood" (5 health): a gust, the
  northern lights come down to it and go into him; E "Lay the stone back". It waits for him at each step. No snow lies on it (`Rite._bare`).

## What each is worth, measured

Twenty-four fights each to the end, iron sword, leather and a shield, by a script that parries every second blow and opens as the rune wants it, with and without:

| Rune | Against | won | seconds | health lost |
| --- | --- | --- | --- | --- |
| The High Hand | 1 axeman; 1 boar; 2 axemen and a spear | all, all, all, as without | 5 to 4; 6; 12 | 6 to 4; 8 to 9; 28 to 29 |
| The Stone-biter | 1 axeman; 2 swords | all | 5; 9 | 13 to 11; 27 to 25 |
| The Stone Guard | 3 axemen; 3 wolves | 23 to 24; 24 | 11; 8 to 9 | 42 to 30; 32 to 33 |
| The War-cry (with a wait of 30 s) | 3 axemen; 3 wolves | 24 to 23; 24 | 11; 9 to 11 | 28 to 29; 31 to 39 |
| The Raven-feeder | 3 axemen; 3 wolves | 23 to 24 both | 10 to 11; 9 | 33 to 26; 40 to 36 |
| The Nail, by the bow from 14 m (12 each) | wolf; boar; axeman | | arrows 3; 2; 7 to 3 | 21 to 0; 0; 56 to 0 |

The first number is without, the second with. **None decides a fight**; differences under about 8 health are chance. The War-cry gives room to get away or draw breath, not a won fight. The Nail is the strongest, against one man who
comes at an archer; hence its wait of 20 s. The rest: a slide of 5.2 m against 2.7, a leap of 2.3 m against 1.3, a glide of 34 m from 12 m up against 3, a creep of 3.2 m a second against 1.6, 4.4 against 3.3 with a boar.

## Tests

`runes_test`, `runes_afield`, `runes_look`, `runes_board`, `runes_cairn`, `runes_saves`, `learnt only=axe`, `qa_rite`: `testing.md`, "The runes". In the ring by hand: `play="ring farmer:2; rune height,seal,1; snap a"` (1: no waiting).
