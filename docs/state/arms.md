# Arms, armour, metals and merchants (chapter 2)

Robin, 2026-12-29: "Make new armor and weapons." The tone is real Viking-age Scandinavia: no horned helmets, no fantasy blades. Every number and name here is mine (Earl's) unless it says otherwise, and none has been felt by Robin.
Data: `game/src/goods.gd` (`Goods`: things, recipes, paints), laid over the browser version's by `Arms.lay_over`. Models: `tools/sculpt/arms2.py`, `shields2.py`, `smithy.py`, `armoury.py`; pictures `tools/art/icon.py`, then `tools/ui/lit.py`.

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

## What is worn (`garb.gd`, the things in `goods.gd`)

What he wears gives something and takes nothing: softer blows, warmth, a helm that turns a blow. No weight, no breath, no speed (Robin's rule: reward, don't punish). The one thing that can be told against mail: it is
heard further when he **sneaks** (a shirt 1.25 times, long mail 1.35). All of it together takes 72 in 100 off a blow at the most.

| Where | Things, and what they keep off in 100 |
| --- | --- |
| On his head | wool hood 4, reindeer hood 6, iron cap 7, nasal helm 8, spectacle helm 9, old kings' helm 10, the jarl's helm 11. **Every helm turns one blow in ten**: it rings, a third of it is felt and he is not staggered |
| On his body | padded coat 20, plated hide coat 22, mail shirt 24, long mail 27, the jarl's mail 29; the north: reindeer coat 19, **troll-hide coat 28, in which a light blow (under 14) does not stop him in what he does** |
| Legs, feet | bound trousers 9; high boots 6, fur boots 6 |
| **Hands (a new place in the bag's board)** | arm guards 3, fur gloves 2 |
| Shoulders | wool cloak 5, the jarl's cloak 9 (the bear cape is still the best, 14) |

- **Chapter 1's best is 51 in 100** (wolf-skin and the bear cape), leather 25; a padded coat with a cap and all that goes with it 45, a mail shirt with a nasal helm 50 (64 with the bear cape), long mail with a spectacle helm 59, everything the best 72.
- **Warmth** (`Garb.warmth()`, 0 to some 4.5): what the winter water takes is less by it, to a third at the least (`Garb.cold(n)`: whoever builds the north's cold sends what it takes through it).
- **Dyes and paint are free, chosen at a bench, a loom or an anvil** on the crafting board: under what is dyed or painted lie ten colours or ten patterns; what he has takes it at once. `Play.S.dye {thing: colour}`, `Play.S.paint`.
  Dyed are the wool hood, padded coat, plated hide coat, both kinds of mail (the wool under it), bound trousers, wool cloak.
- **Whence:** the clothes of linen, leather and hide are sewn at the bench, iron at the anvil. New things to make them of: `cloth` (Estrid; raids), `reindeerHide` (the north; Oddny), `trollHide` (off a troll: whoever makes the trolls gives it).
  The jarl's helm, mail and cloak are the south's prize and the old kings' helm a find or a rare thing at Skjalm's: not made.

**Men are dressed by a name:** `Garb.look(name, i, head := "")` gives what `Fig.person` and `Beasts.make`'s `"look"` take: guard, spearguard, housecarl, jarl, raider, reaver, captain, bowman, northman, trollvin, fellow, fellow2, fellow3 (his own men, better
armed as he is); `i` picks which of them. Their clothes keep off half of what they would for him (`look.mail`), which a bodkin and a mace feel little of. Hair is cut at a helm's rim while the game runs (`Fig.helmed`).

**How they are made:** `tools/sculpt/armoury.py` (each piece a function; `PEOPLE_CACHE` as for the wardrobe: `rig`, `part <names>`, `join game/models/armoury.glb`), skinned to the one body all share, so that anybody can put them on:
`Fig.put_on(name)` finds a piece in any of the clothes' files. What is dyed is its own mesh, its edges and fittings another (`_trim`). A fourth colour part says what stuff a corner is: 1 paint, .92 quilting, .80 mail, .62 iron, .44 gilt;
`figure.gdshader` draws rings and seams from where a corner lies at rest (`CUSTOM1`), so they are as small as they should be and cost no triangles, and gives metal the sky and the ground back in soft fields.
Pictures for the bag come out of the game itself: `sh tools/figs.sh icons=1 out=C:/folder`, `python tools/art/worn.py C:/folder`, `python tools/ui/lit.py`. Dressed men side by side: `line=` and `plan=` (`game/src/lookfig.gd`).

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
| `smith.strike` | once for each thing begun at the anvil, over about 4 s of hammering: a heavy blow every 0.62 s, the first after a tenth (he strikes in time with it) |
| `smith.furnace`, `smith.clamp` | the same at the furnace (bellows, a low roar) and the clamp (earth, a slow crackle) |
| `arms.helm` | a blow glances off his helm |
| `arms.mail` | mail as he walks and runs, once a step, very soft: a shift of rings |
