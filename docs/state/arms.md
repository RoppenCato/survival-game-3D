# Arms, armour, metals and merchants (chapter 2)

Robin, 2026-12-29: "Make new armor and weapons." The tone is real Viking-age Scandinavia: no horned helmets, no fantasy blades. Every number and name here is mine (Earl's) unless it says otherwise, and none has been felt by Robin.
Data: `game/src/goods.gd` (`Goods`: things, recipes, paints), laid over the browser version's by `Arms.lay_over`. Models: `tools/sculpt/arms2.py`, `shields2.py`, `smithy.py`; pictures `tools/art/icon.py`, then `tools/ui/lit.py`.

## How it is called

| What | How |
| --- | --- |
| A merchant's board | `Trade.open(id)`: skjalm arms, estrid cloth, bodil food, eadric smith, palne ship, oddny in Skuggaby. The greeting is said before it by whoever opens it; `line.trade.buy/sell/poor/full` are said on it. Told to the quests: `bought:<thing>`, `sold:<thing>`, and `traded:<id>` when he leaves having dealt |
| Silver | `Play.give("silver", n)`, `Play.count("silver")`, `Play.spend("silver", n)` |
| What a thing is worth | `Trade.WORTH` (in silver); a merchant gives half for what he wants |
| Forged | `Play.did("forged")` each time something is finished at an anvil |
| A shield with the paint he chose | `Goods.shape("paintShield")`; on others by name: `paint_whirl`, `paint_spokes`, `paint_halves`, `paint_waves`, `paint_cross`, `paint_star`, `paint_raven`, `paint_knot`, `paint_serpents`, `paint_rays`; with iron round it `paint_raven+shieldIron`; the north's `hideShield` |
| In the hand of a man | `arms: {"R": "beardedAxe", "arm": "paint_cross"}` as before: any model below |
| What a man's mail takes off a blow | `K.mail` (0 to 1) in his row of `Foes.MEN`; bodkins and maces feel little of it |

## Weapons

Each is to be used differently. `hook`: the second blow in a row a raised shield stops drags it down. `crush`: what it stops wears the guard down. Nothing of a blow comes through a raised shield (Robin, 2026-12-28).

| Thing | Model | What sets it apart | How one gets it |
| --- | --- | --- | --- |
| Copper axe, copper pickaxe | copperAxe, copperPick | tools, between flint and iron | the anvil |
| Iron pickaxe | ironPick | breaks stone soonest | the anvil; Eadric |
| Forged sword | plainSword | as the raiders' iron sword, a little better | the anvil |
| Wave-forged sword | waveSword | quicker, lighter on the breath | the anvil, once he has forged a sword; rarely Skjalm |
| The jarl's sword | jarlSword | longest and hardest of the one-handed | the jarl's hall |
| Seax, short seax | seax, shortSeax | very quick, very short; from behind and on one who stands open two to three times as hard | the anvil; Skjalm |
| Bearded axe | beardedAxe | drags a shield down; fells trees | the anvil; Eadric |
| Dane axe | daneAxe | both hands, wide, drags a shield down | the anvil; Skjalm |
| Broad spear | broadSpear | sweeps wide for a spear, heavier | the anvil |
| Long spear | longSpear | the longest reach, slow | the anvil |
| Javelins | javelin | thrown, straight and far; six in a place | the anvil, three at a time; Skjalm |
| Iron mace | ironMace | wears a guard down in three blows; mail helps little | the anvil |
| Great mace | maul | both hands; two blows for a guard | the anvil, once he has forged a mace |
| Morning star, two-handed sword, crossbow | as before | from the south | Skjalm, by turns; loot |
| Horn-tipped bow | hornBow | 1.65 of the wooden one | a workbench: elm, antler, sinew |
| Iron arrows, bodkin arrows | ironArrow, bodkinArrow | half as hard again; through mail | the anvil, ten at a time |

**Arrows:** he draws the best he has; V with the bow in hand turns to the next kind (mine).

## Shields

| Thing | Of a caught blow comes through | |
| --- | --- | --- |
| Wooden shield | 20 in 100 | chapter 0 |
| Painted shield | 16 | ten patterns, his choice (`Play.S.paint`) |
| Iron-bound shield | 10 | the same patterns under the iron |
| Reindeer-hide shield | 17 | a caught blow and a bash cost 0.6 of the breath |

## The metals and the smithy (`smithy.gd`)

Copper is the first metal, for tools and fittings; iron comes from the south, by silver or by raiding, and makes weapons and mail.
He may build the four once Arnor has told him (`talk:arnor:copper`) or he has held an iron bar: `charClamp` (wood to charcoal), `furnace` (two lumps of ore and one of charcoal to a bar), `anvil` with a `smithHearth` within 6 m.
**What quickens the work, never demanded:** a roof over it, three quarters of the time; a smith who lives by (Arnor at home) 0.6 of it, and one bar saved of anything that takes four or more.

## Sounds wanted (Doug, SD)

Until they are there an older one, or none, is heard.

| Name | When |
| --- | --- |
| `arms.mace`, `arms.axe`, `arms.knife` | an iron mace, a bearded or copper axe, a seax bites |
| `trade.silver` | bought or sold: weighed silver laid in a pan |
| `smith.strike` | once for each thing begun at the anvil, over about 4 s of hammering |
| `smith.furnace`, `smith.clamp` | the same at the furnace (bellows, a low roar) and the clamp (earth, a slow crackle) |
| `arms.helm` | a blow glances off his helm |
| `arms.mail` | mail as he walks, a soft shift of rings |
