# Arms, armour, metals and merchants (chapter 2)

Robin, 2026-12-29: "Make new armor and weapons." The tone is real Viking-age Scandinavia: no horned helmets, no fantasy blades. Every number and name here is mine (Earl's) unless it says otherwise, and none has been felt by Robin.
Data: `game/src/goods.gd` (`Goods`: things, recipes, paints), laid over the browser version's by `Arms.lay_over`. Models: `tools/sculpt/arms2.py`, `shields2.py`, `smithy.py`, `armoury.py`; pictures `tools/art/icon.py`, then `tools/ui/lit.py`.

**Tried by script** (`sh tools/run.sh bot=...`): `trade_test` (buying, selling, odd presses, the shelves, the smithy, the quiver; `only=forge,look` pictures), `wear_test` (every piece on and off, numbers, helm, dyes, cold, ears, men, what a save keeps),
`arms_test only=all` (every weapon's strokes), `play_arena` (its board), `saved all` through `tools/play.sh`; pictures `arms_look only=side,gear,carry,arms`. **In the arena** everything lies on three leaves: the others and what they wear, weapons with shields and paint, clothes with dyes and himself beside them.

## How it is called

| What | How |
| --- | --- |
| A merchant's board | `Trade.open(id)`: skjalm arms, estrid cloth, bodil food, eadric smith, palne ship, oddny in Skuggaby. The greeting is said before it by whoever opens it; `line.trade.buy/sell/poor/full` are said on it (`bye` is for whoever opened it). Told to the quests: `bought:<thing>`, `sold:<thing>`, and `traded:<id>` when he leaves having dealt. `dear` in `WHO` is what one of them asks above a thing's worth: Oddny has two apples at 8 silver each, for whoever will not sail south for Mosa's (mine) |
| Silver | `Play.give("silver", n)`, `Play.count("silver")`, `Play.spend("silver", n)` |
| What a thing is worth | `Trade.WORTH` (in silver); a merchant gives half for what he wants |
| What he was sold today | lies at the end of his board for what he gave, until the day turns: the last four kinds of what he does not deal in himself (`Trade._back`, `price_of`, `lot_of`), so that a slip of the finger does not cost a man his axe |
| Forged | `Play.did("forged")` each time something is finished at an anvil |
| A shield with the paint he chose | `Goods.shape("paintShield")`; on others by name: `paint_whirl`, `paint_spokes`, `paint_halves`, `paint_waves`, `paint_cross`, `paint_star`, `paint_raven`, `paint_knot`, `paint_serpents`, `paint_rays`; with iron round it `paint_raven+shieldIron`; the north's `hideShield` |
| In the hand of a man | `arms: {"R": "beardedAxe", "arm": "paint_cross"}` as before: any model below |
| How the men of a place are dressed | `Garb.look("guard", i)` as `"look"`; in the south and the north `Beasts.clothes` gives it by itself |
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
- **Warmth** (`Garb.warmth()`, 0 to some 4.5): in winter, and where snow always lies, his breath comes back quicker by it, a quarter at the most (`Garb.eased()`); what the winter water takes is less by it, to a third at the least (`Garb.cold(n)`: whoever builds the north's cold sends what it takes through it).
- **Dyes and paint are free, chosen at a bench, a loom or an anvil** on the crafting board: under what is dyed or painted lie ten colours or ten patterns; what he has takes it at once. `Play.S.dye {thing: colour}`, `Play.S.paint`.
  Dyed are the wool hood, padded coat, plated hide coat, both kinds of mail (the wool under it), bound trousers, wool cloak.
- **Whence:** the clothes of linen, leather and hide are sewn at the bench, iron at the anvil. New things to make them of: `cloth` (Estrid; raids), `reindeerHide` (the north; Oddny), `trollHide` (off a troll: whoever makes the trolls gives it).
  The jarl's helm, mail and cloak are the south's prize and the old kings' helm a find or a rare thing at Skjalm's: not made.

**Men are dressed by a name:** `Garb.look(name, i, head := "")` gives what `Fig.person` and `Beasts.make`'s `"look"` take: guard, spearguard, housecarl, jarl, raider, reaver, captain, bowman, northman, trollvin, fellow, fellow2, fellow3 (his own men, better
armed as he is); `i` picks which of them. Their clothes keep off half of what they would for him (`look.mail`), which a bodkin and a mace feel little of. **The fighting men of the south and the north are dressed so by themselves** (`Garb.BY`, through `Beasts.clothes`), with the shields of the place; home water's are as they were. Hair is cut at a helm's rim while the game runs (`Fig.helmed`).

**How they are made:** `tools/sculpt/armoury.py` (each piece a function; `PEOPLE_CACHE` as for the wardrobe: `rig`, `part <names>`, `join game/models/armoury.glb`; one piece alone: `join <work>/one.glb <name>`, then `mend.py graft`), skinned to the one body all share, so that anybody can put them on:
`Fig.put_on(name)` finds a piece in any of the clothes' files. What is dyed is its own mesh, its edges and fittings another (`_trim`). A fourth colour part says what stuff a corner is: 1 paint, .92 quilting, .80 mail, .62 iron, .44 gilt;
`figure.gdshader` draws rings and seams from where a corner lies at rest (`CUSTOM1`), so they are as small as they should be and cost no triangles, and gives metal the sky and the ground back in soft fields.
**One cloth over another** is held apart by `swell` (metres along the normals, an instance's own; set in `Hero.dress` and `Fig.person`): above nothing only at his back, more below the belt where a coat flares under a cloak; below nothing on his breast as well (a hood over a cloak). Below the belt it goes straight out from him, not along the normals (they blew the pleats full and the fringe into lumps); a cloak's `_trim` gets it too. `Hang.coat` and `Hang.sleeve` hold the chains further off his body and arms for a thick coat.
**A blade is worn in its scabbard** (2026-12-29, `tools/sculpt/scabbards.py`; pieces of the world's models): `scabbard` (iron mouth and chape), `scabbardBronze`, `scabbardJarl`, `sheathSeax`, `sheathSmall`, named for each blade in `Hero.SHEATH`. It hangs at his left as long as the blade is his,
full or empty. An axe beside it goes to his right hip in a ring (`hipR`, `ringR` in `fig.gd`). `Hero.OUT` says how far a thick coat holds it out. `bot=scabbards only=worn,drawn,wear,run,two,rules`.
`Fig.sleeve` says how thick his sleeve is, and the shield lies so far further out. Judge a new piece with `arms_look only=gear,carry,seat sets=<name>`: standing, running, sneaking, striking, on guard, sitting, rowing, lying.
**The wool hood lies down on his shoulders** (Robin, 2026-12-29: "more discreet and basic. And be down so you can see his head/hair"; Built, not Checked): two soft folds round the neck, the hood fallen open behind, a cape of a hand's breadth; walnut brown until it is dyed (it was madder red with a leather edge), no trimming.
His hair and braid are free and swing over it. `woolHood_cape` is a mesh of its own (`also` in `Garb.PIECE`): under a cloak it is not drawn and the folds lie on the cloak's collar; under the jarl's cloak, with its collar of fur, none of it is seen. In the armoury's file the old one is `woolHoodUp` (`Garb.UP`), no thing of its own:
so the watch on their posts and the people of the north wear theirs (mine); guards and archers who fight have it down as he does. The wolf's and the reindeer's hoods are up as before. `bot=hood_look`: over every coat, under every cloak, running, striking, sitting, rowing.
Pictures for the bag come out of the game itself: `sh tools/figs.sh icons=1 [only=woolHood] out=C:/folder`, `python tools/art/worn.py C:/folder`, `python tools/ui/lit.py`. Dressed men side by side: `line=` and `plan=` (`game/src/lookfig.gd`).

## The metals and the smithy (`smithy.gd`)

Copper is the first metal, for tools and fittings; iron comes from the south, by silver or by raiding, and makes weapons and mail.
He may build the four once Arnor has told him (`talk:arnor:copper`) or he has held an iron bar: `charClamp` (wood to charcoal), `furnace` (two lumps of ore and one of charcoal to a bar), `anvil` with a `smithHearth` within 6 m.
**What quickens the work, never demanded:** a roof over it, three quarters of the time; a smith who lives by (Arnor at home) 0.6 of it, and one bar saved of anything that takes four or more.

**At the anvil** he turns to it with the smith's hammer and strikes a glowing piece of iron as long as the work takes, sparks at each blow, in time with `smith.strike`; it cools and is drawn out as he goes (`Smithy.work`).

## What each step is worth (H6; mine, by numbers and scripts, not felt)

**How many blows of theirs he stands**, from a hundred of life, with no shield up and no helm turning any:

| What he wears | A farmer, 9 | An axeman, 16 | his heavy blow, 24 | A captain's, 28 | The Old Man, 40 |
| --- | --- | --- | --- | --- | --- |
| Rags | 12 | 7 | 5 | 4 | 3 |
| Leather | 15 | 9 | 6 | 5 | 4 |
| Wolf-skin and the bear cape (chapter 1's best) | 23 | 13 | 9 | 8 | 6 |
| Padded coat, iron cap | 21 | 12 | 8 | 7 | 5 |
| Mail shirt, nasal helm | 23 | 13 | 9 | 8 | 5 |
| Long mail, spectacle helm, cloak | 28 | 16 | 11 | 9 | 7 |
| The jarl's | 31 | 18 | 12 | 10 | 7 |
| The most there is | 40 | 23 | 15 | 13 | 9 |

So chapter 1's best holds its own at the beginning of chapter 2, and the first new pieces are laid beside it, not under it: a helm on the wolf-skin, the bear cape over the mail.

**How many blows of his it takes** (the middle of his first four, `arms_test only=all`):

| Weapon | A second | An axeman, 70 | the same in a guard's coat | A housecarl in mail, 80 | A captain in mail, 170 |
| --- | --- | --- | --- | --- | --- |
| Wooden sword | 13 | 7 | 9 | 12 | 24 |
| Flint axe | 14 | 7 | 9 | 11 | 23 |
| Copper axe | 16 | 6 | 8 | 9 | 19 |
| The raiders' iron sword (chapter 1) | 22 | 5 | 6 | 7 | 14 |
| Forged sword | 24 | 4 | 5 | 7 | 13 |
| Wave-forged sword | 28 | 4 | 5 | 6 | 11 |
| The jarl's sword | 33 | 3 | 4 | 5 | 10 |
| Bearded axe (drags shields down) | 18 | 5 | 7 | 8 | 17 |
| Iron mace (mail helps two fifths of what it should) | 18 | 5 | 6 | 7 | 14 |
| Broad spear | 25 | 4 | 5 | 6 | 13 |
| Long spear (reach) | 21 | 5 | 6 | 7 | 15 |
| Dane axe (both hands) | 38 | 3 | 4 | 4 | 9 |
| Short seax, seax (from behind two to three times that) | 13, 15 | 8, 6 | 10, 8 | 12, 10 | 25, 21 |

**What it costs:** a sword 4 bars of iron, a cap 2, a mail shirt 7, long mail 11: a man from head to foot some 25 bars, 250 of silver at Eadric's, or what two or three raids bring besides the silver. What is made costs a good deal more to buy than what it is made of,
and nothing made of bought things sells for more than they cost. **The trolls' and the great raids' numbers are not in the table:** they were being built the same days; a troll's blow should lie between the captain's and the Old Man's (28 to 40) for the table to hold.

## What is left

- **Two prizes have no source yet:** `trollHide` (the troll coat is made of it) has to come from a dead troll, and the jarl's four (`jarlHelm`, `jarlCoat`, `jarlCloak`, `jarlSword`) from his hall when it is raided (`raid_loot.gd`). In the arena all of it can be worn. Everything else is made, bought or both.
- The merchants stand nowhere by themselves until the south's city has its people: `Trade.open(id)` is all they need.
- No number here has been felt by a player: they are worked out and measured by script.

## Sounds (Doug, SD)

All of them are made (2026-12-29); this is what each is for.

| Name | When |
| --- | --- |
| `arms.mace`, `arms.axe`, `arms.knife` | an iron mace, a bearded or copper axe, a seax bites |
| `trade.silver` | bought or sold: weighed silver laid in a pan |
| `smith.strike` | once for each thing begun at the anvil, over about 4 s of hammering: a heavy blow every 0.62 s, the first after a tenth (he strikes in time with it) |
| `smith.furnace`, `smith.clamp` | the same at the furnace (bellows, a low roar) and the clamp (earth, a slow crackle) |
| `arms.helm` | a blow glances off his helm |
| `arms.mail` | mail as he walks and runs, once a step, very soft: a shift of rings |
