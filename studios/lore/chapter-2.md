# Chapter 2's words: which are said when (Lorne, LD, 2026-12-29)

All of it is in `game/text/` and none of it is asked for by the code yet. `node studios/lore/check.js idle` lists what still waits for somebody to say it.
Names, places and callings: `waters.json`. What makes each quest open and end: `conditions.md`, "Chapter 2".

## What stands in brackets before a line

One line fits when every word in its bracket is true, as in chapter 1 (`Ch1._fits`). New ones:

| In | The bracket is |
| --- | --- |
| `line.south.roles`, `line.skuggaby.roles` | the speaker's `calling` in `waters.json` (`merchant` in Skuggaby is Oddny) |
| `line.trade.greet` | the merchant's id: skjalm, estrid, bodil, eadric, palne, oddny |
| `line.raid.peace`, `line.raid.chief` | the place's chief: tyge, wulfrun, cenred, asser, frode, hemming. `peace` before anything has happened, `chief` when the fighting has begun |
| `line.onund.before`, `line.onund.of` | the place's id: before it has been raided, and the first talk after (`skarvey` is the lone hut there: only `of`) |
| `line.gate.city` | `night`, `men` (he has fellows along), `armed` (a drawn blade), `peace` |
| `line.hird.carry` | `thing`, `man`, `two` (needs another), `full`, `done` |
| `line.hird.wall` | `line` (two or more), `one` |
| `line.raid.home` | aboard, when the ship is away: `good`, `poor`, or `hard` (somebody was lost) |

Slots: `{place}` in `line.south.raids`, `line.south.known`, `line.raid.wary` is the last place he raided. `{dead}` is the one who fell. Nothing else has a slot.

## Talks, in order

| Who | Lines |
| --- | --- |
| Onund | `terms`, then `before` or `wait` until the first raid; `after` once, then `of` for each new place, `again` for one he has raided before; `hemming` with three fellows, `hemming-done`; `night` when Arnor has asked (he gives the keys); `talk` between; `broken` if the peace of the city is broken |
| Grima | `pact`, `wait` until Mosa has been spoken to, `bell`, `hill`, `hill-done`, `talk` |
| Mosa | `need`, `wait`, `apple`, `lodger`, `lodger-wait`, `paid`, `talk` |
| Alfric, Osric, Rane | `ships`, `wait`, `told`; `greet`, `bell`, `bell-done`, `talk`; `yard`, `launched` |
| Arnor | `copper`, `copper-wait`, `copper-done`; `onund`, `keys` |
| Skuli | `noon`, `sun`; when he has seen it, `line.skuli.after` along with `line.fellow.skuli` |
| Grastein | `hungry` until Mosa has the apple, then `talk` |
| Stokk, Kvist | `talk` only. `line.tussar.dark`: any troll met out in the caves |

A raid, from the first dog to the walk home: `guard`, `hear`, `look`, `gone`, `seen`, `alarm`, `body`, `thief`, `fight`, `afraid`, `yield`, `spared`, `beg`, `inside`, `flee`, `fire`, `chest`, `thrall`, `priest`; on a later visit `after`, `mourn`, and elsewhere `wary`.

His fellows: what all of them say is `line.hird.*`; what only one of them would say is `line.fellow.<id>`, for quiet times; their first words are in `waters.json`: `lines` as he joins, `wait` as long as he will not come yet (the seven who want something first).

In passing: `line.south.greeting` and `line.skuggaby.greeting` as in home water; `line.south.night` after dark. A drawn blade in the city: `line.gate.drawn` first, then `line.gate.broken`. In Skuggaby: `line.skuggaby.struck` when he has struck a troll of the town, `line.skuggaby.crawlers` when he comes back from having killed one, `line.skuggaby.lodger-dead` and `line.skuggaby.hill-dead` for a few days after. Trade: `line.trade.greet`, `line.trade.buy` (he buys), `line.trade.sell` (he sells), `line.trade.poor`, `line.trade.full`, `line.trade.bye`.

**Rumours, told in the city and the peaceful villages:** `rumour.skarvik`, `rumour.alderholt`, `rumour.kirkholm`, `rumour.havrestad`, `rumour.torgnes`, `rumour.vesterborg` (two each: what there is, and how one gets in; each puts the place on the map), `rumour.ormr.south`. **In Skuggaby:** `rumour.hill`, `rumour.crawlers`, `rumour.vardey.cairn` (makes `heard:cairn` true). If a place is built otherwise than its rumour says (the dogs, the smokehouse, the water gate, the gap in the fence, the cellar), tell me and I change the words.

**His own thoughts** (over the picture, once): `line.cave.north` (four places on the way down), `line.cave.neighbour`, `line.vrakey.seen`, `line.vardey.seen`, `line.hill.seen` (the first by day, the second when it gets up).

**Whispers.** `rumour.wends`, `rumour.king` and `rumour.jutul` are for later: seldom, one at a time, and nothing in the game answers them yet.

## Gifts that wait for things not made yet

`gift` in `quests.json` holds only things there are, so that nothing breaks. When they exist I would add, and the numbers are yours:

| Quest | And also |
| --- | --- |
| Somebody else's silver | a little silver from Onund ("For your fishing") |
| Something red and sweet | a few lumps of copper ore |
| He doesn't pay | a good heap of it: this is the copper that starts the smithy, if he hasn't raided for it |
| A bell for Skuggaby | the lamp as a piece to hang at home |
| The cairn on Vardey | the rune itself |

`gift.line` is at most sixty letters; `gift.by` says who speaks it. Without `by` nobody stands there, and it is his own thought.

## What the code must know for the log and the marks

Chapter 2's quests stand under "My own" and without a giver until `Quests.NAMES` and `UiLog.PLACE` know onund, grima, mosa, alfric, osric, skuli and rane. Both can be read out of `waters.json`: `people`, `trolls` and `fellows` have `id`, `name` and mostly `at`, and `places[at].name` is the heading.
What is asked on each page is `goal.<condition>` in `ui.json`; `check.js` now says when one is missing.
