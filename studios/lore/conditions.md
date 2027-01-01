# The conditions the quests and the book use

For Angus, GD. `game/text/quests.json` (`opens`, `done`, `past`) and `game/text/book.json` (`opens`) say **when** with short strings:
`kind`, `kind:value` or `kind:value:more`. This page lists every one in use, what makes it true, and what it is in the browser version's
code. `node studios/lore/check.js` fails when a condition is used that is not on this page. All of this page is mine (Lorne, LD).

## How they are read

- A condition is a string, or `{"all": [...]}`, or `{"any": [...]}`; lists may hold lists.
- **What happened stays true** from the start of the game, whether its quest was open or not: keep a set of strings in the save
  (`S.did`, say) and add the string where it happens: `Play.did("made:bow")`.
- **What is, is asked now**: `has`, `home`, `house`, `claimed`, `stage`.
- **The quests are looked at each time something is added** (and once a second for what is asked now), until nothing moves: first those
  open whose `done` holds are ended, then those opened whose `needs` are all done and whose `opens` holds. **A quest whose `done` holds
  already when it would open goes straight among the done, without a word.** The whole engine is thirty lines in `check.js` (`Engine`).
- **Hints:** the player asks, one is shown; asks again, the next. `past` (mine, may be left out) runs beside `hints`: a hint whose `past`
  is true is stepped over, so he is told of the step he is at. When all are past, the last is shown.
- **The marks** follow from the same strings. `mark` says over whom. A condition done *with somebody* (`talk`, `gave`, `offered`, `rite`,
  `learnt`, `swapped`) is **ready** when everything before it in its `all` list is true and he has what it takes (the column "Ready when").
  **`!`** a quest is not open, its `needs` are done, and its `opens` waits on such a one alone. **`?`** a quest is open and its `done` waits
  on such a one that is ready; but over somebody he has never spoken with it is always `!`. `?` goes before `!`. Two marks of the browser version belong to no quest and stay as they are in `ch1.js`: Arnor come over
  (`c.arnor === 1`) and Hallveig after the rite (`c.blot === 3`).

## The kinds

| Kind | True when | Ready when |
| --- | --- | --- |
| `talk:who:what` | that talk is over, its last line read (where the browser version runs its `then`) | always |
| `gave:item:who` | it was handed over in a talk | the item is in the bag |
| `offered:beast` | it was laid on the village's stones | it is on his shoulders |
| `rite` | the village's rite is over and the rune taken up | the wolf lies on the stones |
| `learnt:thing` | the lesson is paid, or the dish tasted | he can pay for it and it is not held back |
| `swapped:item` | he got it in a swap at Saltvik | he can pay for it |
| `held:item` | it has ever been in his bag (`S.held`) | |
| `has:item:n` | so many are in the bag now | |
| `made:item` | he made one himself (`Play.make`); not given or found | |
| `butchered:beast` | cut up at a table, any table | |
| `killed:beast` | it died by his hand | |
| `mended:what` | Arnor's house, or his boat | |
| `seen:place` | he stood there once (a village: its name shown; the cave: gone in; the Old Man: he turned on him) | |
| `landed:island` | he stood on that island's ground | |
| `heard:clue` | a villager told him it, and the map got its `?` | |
| `claimed` | a stone of his stands raised; since 2026-12-30 only after `rite` | |
| `house:part` | on that stone's ground he has laid a floor, or raised walls with a door in them | |
| `home` | on that stone's ground a bed under a roof, and a fire | |
| `met:beast`, `spoke:who` | he has seen that beast near enough to know it; he has had a first word with that one (Angus, GD's, for the book) | |
| `yard` | he has laid a slip, or has a ship already | |
| `stage:ship:n` | so many of the first ship's three stages are built, whichever kind she is (it was `stage:karve:n`) | |
| `sailed` | past the last island with the ship | |
| `raided:place`, `raided:any` | **NEW.** he has sailed from it with something taken there; `any`: from the first such place | |
| `hird:n` | **NEW.** so many fellows are his now (asked now, as `has`) | |
| `forged` | **NEW.** he has made his first thing at an anvil | |
| `launched:great` | **NEW.** one of the greater ships from a yard of his own floats; the first ship does not count | |
| `showed:who:what` | **NEW.** he has shown somebody something (Skuli the sun at noon) | |
| `rune:world` | **NEW.** he has taken the rune of the cairn on Vardey | |
| `start` | always: a new game | |

`seen:shadow` belongs to no quest: something great has gone under him (`deep.gd`; not the fish), and folk may speak of it (`Ch1._topics`).

`talk:arnor:steading` neither: he has told that the farm's other houses stand whole (`seen.steading`).

Not used, so not needed yet: `slept`, `built`, `season`, `at`.

## Every one in use

| Condition | In the browser version |
| --- | --- |
| `start` | `fresh()`, `S.q === 'shore'` |
| `talk:arnor:meet` | `words()`: `S.q === 'shore'`, then `setQ('house')`. Lines `line.arnor.meet` |
| `gave:wood:arnor` | his eight lengths of wood handed over in a talk (`his_wall.gd`, Robin, 2026-12-30); with it `talk:arnor:mended` |
| `has:wood:8` | so much wood is in the bag now |
| `mended:house` | Arnor has closed the last hole in his wall, a moment later |
| `talk:arnor:mended` | `words()`: `house` and `mendedAll()`, then `setQ('meat')`. Lines `line.arnor.teach[0]`, `line.arnor.wait.meat[0]` |
| `talk:arnor:deer` | `words()`: `meat` and `S.seen.boar`, then `setQ('deer')`. Lines `line.arnor.deer` |
| `gave:roastVenison:arnor` | `words()`: `deer` and a roast in the bag, then `supper()`, `setQ('sleep')`. Lines `line.arnor.supper` |
| `mended:boat` | `sleep()`: `S.q === 'sleep'`, `setQ('boat')`, `Boat.ready()` |
| `talk:arnor:boat` | `words()`: `boat`, then `S.seen.mine = 1`, `setQ('east')`. Lines `line.arnor.teach[1..2]` |
| `talk:arnor:graves` | `S.seen.graves` from 1 to 2. Lines `line.arnor.graves` |
| `butchered:boar` | `S.seen.boar`, set in `Fight.butcher` |
| `held:stoneAxe` | `S.held.stoneAxe` |
| `held:sinew` | `S.held.sinew` |
| `held:venison` | `S.held.venison` |
| `made:bow` | `make(r)` with `r.it === 'bow'` |
| `made:quiver` | the same, `quiver` |
| `seen:brynjasmark` | `S.c1.v0` (Old Aslak's and Hallveig's village; `S.q` still turns `done` at the landing, for what hangs on it) |
| `seen:saltvik` | `S.c1.v3` |
| `seen:ulfarstad` | `S.c1.v4` |
| `seen:tangholm` | `S.c1.v5` |
| `seen:cave` | `Cave.enter()` once |
| `seen:oldman` | `S.c1.omSeen` |
| `landed:almey` | `S.seen.l4` |
| `talk:aslak:brother` | `aslak()`: `s === 0`, then `c.aslak = 1` |
| `held:adze` | `S.held.adze`; `Cave.found()`, `c.aslak = 2` (also when he never spoke with Aslak: then the quest opens by the adze) |
| `gave:adze:aslak` | `aslak()`: `s === 2`, then `c.aslak = 3`. Lines `line.aslak.found` |
| `learnt:ship` | `S.held.l_ship`; held back until `c.aslak === 3` |
| `talk:aslak:sail-land` | `aslak()`: `sailWhy() === 'land'`, `c.sl` |
| `talk:aslak:sail-open` | `aslak()`: `sailWhy() === null`, `c.so`; it may first be said when `learnt:ship`, `rite` and `home` are true |
| `learnt:sail` | `S.held.l_sail`: Old Aslak shows it for nothing, once `Ch1.sail_why()` has nothing against it |
| `talk:hallveig:wait` | `hallveig()`: `s === 0`, then `c.blot = 1` |
| `offered:wolf` | `offer()`, `c.blot = 2` |
| `rite` | `takeRune()`, `c.blot = 3` |
| `talk:hallveig:altar` | `hallveig()`: `s === 3`, then `c.blot = 4` |
| `killed:boar` | `Beasts`, a boar dead by him |
| `killed:deer` | the same, a deer |
| `killed:wolf` | the same, a wolf |
| `held:wolfBlood` | `S.held.wolfBlood` (a wolf cut up at a table) |
| `claimed` | `Ch1.land()` |
| `house:floor` | none: `Ch1.house("floor")` (Angus, GD, 2026-12-30) |
| `house:walls` | none: `Ch1.house("walls")`, a door among them |
| `home` | `Ch1.home()` |
| `heard:elm` | `S.c1.clues.elm` told by a villager (not the 0 that the lookout sets) |
| `heard:gamli` | `S.c1.clues.gamli` |
| `heard:salt` | `S.c1.clues.salt` |
| `heard:oldman` | `S.c1.clues.oldman` |
| `held:timber` | `S.held.timber` |
| `held:flax` | `S.held.flax` |
| `held:flint` | none: `Play.S.held.has("flint")`, the hint of the flint beaches is behind him (Angus, GD, 2026-12-28) |
| `held:elmWood` | `S.held.elmWood` |
| `made:elmBow` | `make`, `elmBow` |
| `talk:jorunn:greet` | `jorunn()`: `c.jor = 1` |
| `swapped:salt` | `swaps()`, a row that gives salt |
| `swapped:loomParts` | `S.c1.loom` |
| `made:sailcloth` | `make`, `sailcloth`: woven at a loom, not bought of Old Aslak |
| `yard` | `Shipyard.first()`, or `Ship.stage() > 0` |
| `stage:ship:3` | `Ship.stage() >= 3` |
| `sailed` | `S.c1.sailed` |
| `talk:gamli:meet` | `gamli()`: `c.gamli = 1` |
| `made:rod` | `make`, `rod` |
| `talk:gamli:lesson` | `gamli()`: `s === 1` with a rod, then `c.gamli = 2` |
| `held:fish` | `S.held.fish` |
| `killed:oldman` | `S.c1.oldman >= 1` (the browser version sets it when he is skinned) |
| `learnt:dish` | any `S.held.d_*`: he tasted a village's pot |
| `made:boarStew` | `make`, `boarStew` |
| `made:venisonBerries` | `make`, `venisonBerries` |
| `made:angelicaBroth` | `make`, `angelicaBroth` |
| `made:fishSoup` | `make`, `fishSoup` |
| `made:smokedFish` | `make`, `smokedFish` |
| `talk:eadric:talk` | the first word with Eadric |
| `spoke:eadric` | none: any word with him, `Ch2` |
| `met:boar`, `met:deer`, `met:wolf`, `met:reindeer` | none: `Pages.meet` |
| `butchered:reindeer` | none: a reindeer cut up at a table |

## Fishing and Long Gudrun (2026-12-31; in the game, Norman)

| Condition | What makes it true |
| --- | --- |
| `caught:pike` | a pike, however small, has been landed |
| `talk:gamli:soup` | he has eaten with Gamli after it |
| `kinds:3` | three kinds of fish have been in his hand |
| `talk:gamli:gudrun` | he has seen three kinds of fish in one's hand, and tells of her. Lines `line.gamli.gudrun` |
| `talk:nanna:gudrun` | Nanna of Torstensdal has told when. Lines `line.nanna.gudrun` |
| `talk:ketil:gudrun` | Ketil of Brynjasmark has told with what. Lines `line.ketil.gudrun` |
| `caught:gudrun` | she has been out of the water, whether let go or kept |
| `talk:gamli:hook` | he has his own hook back. Lines `line.gamli.hook` |
| `talk:ketil:hook` | the same. Lines `line.ketil.hook` |

## Chapter 2, all of them NEW (2026-12-29)

None of these is made yet. Which lines belong to which talk: `studios/lore/chapter-2.md`. `end` in a quest says over whom the `?` stands when it ends with somebody else than `mark` (the bell).

| Condition | What makes it true |
| --- | --- |
| `landed:akkerey` | he stands on the south's great island |
| `seen:steinborg` | the city's name has been shown |
| `talk:onund:terms` | the first talk with Onund. Lines `line.onund.terms` |
| `raided:any` | the first raid is reckoned up: he sailed with something |
| `talk:onund:after` | the first talk with him after a raid. Lines `line.onund.after` |
| `hird:3` | three fellows |
| `talk:onund:hemming` | `talk:onund:after` and three fellows, then the next talk. Lines `line.onund.hemming` |
| `raided:vesterborg` | as above, from the walled town |
| `held:copperOre` | the first ore in the bag (Earl's key; if it is named otherwise, tell me) |
| `held:copperBar` | the first bar |
| `talk:arnor:copper` | Arnor at the hero's home, with ore or a bar in the bag; the smithy's pieces can be built from then on. Lines `line.arnor.copper` |
| `forged` | the first thing made at an anvil |
| `landed:kaldey` | he stands on the north's long island |
| `seen:skuggaby` | the town's name has been shown |
| `talk:grima:pact` | the first talk with Grima. Lines `line.grima.pact` |
| `talk:mosa:need` | the first talk with Mosa in the Warm Hall, after Grima's. Lines `line.mosa.need` |
| `held:apple` | the first apple in the bag (NEW thing: bought or picked at Epleton) |
| `gave:apple:mosa` | Mosa, with an apple in the bag. Lines `line.mosa.apple` |
| `talk:mosa:lodger` | the next talk after the apple. Lines `line.mosa.lodger` |
| `killed:brute` | the brute of the caves dead by him |
| `talk:mosa:paid` | Mosa, when the brute is dead: she pays. Lines `line.mosa.paid` |
| `talk:grima:hill` | Grima, after Mosa has paid. Lines `line.grima.hill` |
| `seen:thurs` | the thurs has been seen up and walking |
| `killed:thurs` | dead by him |
| `talk:arnor:onund` | Arnor, once he has met Onund. Lines `line.arnor.onund` |
| `held:thorgunnaKeys` | Onund gives them when asked about that night (NEW thing). Lines `line.onund.night` |
| `gave:thorgunnaKeys:arnor` | Arnor, with the keys in the bag. Lines `line.arnor.keys` |
| `talk:alfric:ships` | the first talk with Alfric on the quay. Lines `line.alfric.ships` |
| `seen:vrakey` | he has come up to the wreck in the ice |
| `talk:alfric:told` | Alfric, after that. Lines `line.alfric.told` |
| `talk:osric:bell` | Father Osric, the second talk; the bell is his to carry (NEW thing). Lines `line.osric.bell` |
| `gave:bell:grima` | Grima, with the bell. Lines `line.grima.bell` |
| `talk:skuli:noon` | Skuli, once he has joined. Lines `line.skuli.noon` |
| `showed:skuli:noon` | Skuli beside him ashore in the south or at home, between eleven and one, the sky clear. Lines `line.skuli.sun` |
| `talk:rane:yard` | Rane in Tarwick, the first talk. Lines `line.rane.yard` |
| `launched:great` | one of the greater ships from a yard of his own floats (`Shipyard.great`); the first ship does not count |
| `talk:rane:launched` | Rane in Tarwick, once she floats. Lines `line.rane.launched` |
| `heard:cairn` | a clue told in Skuggaby, as in home water. Lines `rumour.vardey.cairn` |
| `seen:vardey` | he has come up to the cairn |
| `rune:world` | he has taken its rune |

## A game begun at chapter 1

`chapterOne()` lays the book open at quest `quest.sail-east`: add `start`, `held:stoneAxe`, `talk:arnor:meet`, `mended:house`, `talk:arnor:mended`, `killed:boar`,
`butchered:boar`, `held:sinew`, `talk:arnor:deer`, `made:bow`, `made:quiver`, `killed:deer`, `held:venison`, `gave:roastVenison:arnor`,
`mended:boat`, `talk:arnor:boat`, without the plaques. Then the four quests of chapter 0 are done and "Sail east" is open.
