# Arms, armour, metals and merchants (chapter 2)

Robin, 2026-12-29: "Make new armor and weapons." The tone is real Viking-age Scandinavia: no horned helmets, no fantasy blades. Every number and name here is mine (Earl's) unless it says otherwise, and none has been felt by Robin.
Data: `game/src/goods.gd` (`Goods`: things, recipes, paints), laid over the browser version's by `Arms.lay_over`. Models: `tools/sculpt/arms2.py`, `shields2.py`, `smithy.py`, `armoury.py`; pictures `tools/art/icon.py`, then `tools/ui/lit.py`.

**Tried by script** (`sh tools/run.sh bot=...`): `trade_test` (buying, selling, odd presses, the shelves, the smithy, the quiver; `only=forge,look` pictures), `wear_test` (every piece on and off, numbers, helm, dyes, cold, ears, men, what a save keeps),
`armour_test` (armour: every set against what it kept off before, the men, `only=card` pictures), `tusk_test` (the rare things and what is made of them; `only=pace arms=...` every weapon at its own pace; `only=held,side,ground,cards` pictures), `arms_test only=all` (every weapon's strokes), `play_arena` (its board), `saved all` through `tools/play.sh`; pictures `arms_look only=side,gear,carry,arms`. **In the arena** everything lies on three leaves: the others and what they wear, weapons with shields and paint, clothes with dyes and himself beside them.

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
| Tusk dagger | tuskDagger | chapter 0's quick blade: a boar's tusk ground to an edge, 30 cm, **two blows to the wooden sword's one, the pace a sword had until 2026-12-31** (Robin), and a little lighter on the breath, but it reaches no further than a hand and a forearm (1.1 m), and mail turns more of it; twice as hard from behind and on one who stands open | a workbench: one tusk, leather, sinew, wood; known once he has held a tusk |
| Copper axe, copper pickaxe | copperAxe, copperPick | tools, between flint and iron | the anvil |
| Iron pickaxe | ironPick | breaks stone soonest | the anvil; Eadric |
| Forged sword | plainSword | as the raiders' iron sword, a little better: slow and heavy, as every sword is since 2026-12-31 (Robin), the first blow as quick as ever (`combat.md`) | the anvil |
| Wave-forged sword | waveSword | quicker, lighter on the breath | the anvil, once he has forged a sword; rarely Skjalm |
| The jarl's sword | jarlSword | longest and hardest of the one-handed | the jarl's hall |
| Seax, short seax | seax, shortSeax | quick as the tusk dagger, very short; from behind and on one who stands open two to three times as hard, weak against mail otherwise | the anvil; Skjalm |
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

What he wears gives something and takes nothing: armour, warmth, a helm that turns a blow. No weight, no breath, no speed (Robin's rule: reward, don't punish). The one thing that can be told against mail: it is
heard further when he **sneaks** (a shirt 1.25 times, long mail 1.35).

**Armour is points** (Robin, 2026-12-30: "Change the armor values to whats used in Zite (or was it surivval game 2D?). It should be armor numbers"). Every piece has a whole number, its card says "Armour 49" beside that of what he wears there, and his sheet has the sum, with what it does about a blow small beneath it.
Both games count the same way, a blow is felt K / (K + armour); it is taken from the 2D game (Robin, 2026-10-31), since Zite's K goes by the level of who strikes and there are no levels here (mine). **K is 100** (`Garb.HARD`; the 2D game's was 10, mine), so that one point is worth one more health in a hundred,
the first as much as the last: with 100 he stands twice as many blows as in rags. There is no most. `Garb.armour()` the sum, `Garb.off(points)` what it keeps off, `Garb.worn()` that of what he has on.
**It is another way of counting, not another balance:** the points were set so that every whole set keeps off what it did when each piece took a share of a blow (`armour_test`: within one in a hundred, and he stands as many blows). What is mixed otherwise differs a little: a leather tunic alone keeps off 15 where it was 12,
the bear cape over a mail shirt 60 (it was 64), the best of everything 67 (it was 72), because points added to many are felt less than shares were.

| Where | Things, and their armour |
| --- | --- |
| On his head | wool hood 6, wolf hood 8, reindeer hood 8, iron cap 11, nasal helm 16, spectacle helm 24, old kings' helm 25, the jarl's helm 28. **Every helm turns one blow in ten**: it rings, a third of it is felt and he is not staggered |
| On his body | leather tunic 17, wolf tunic 33, padded coat 36, plated hide coat 42, mail shirt 49, long mail 72, the jarl's mail 97; the north: reindeer coat 34, **troll-hide coat 71, in which a light blow (under 14) does not stop him in what he does** |
| Legs, feet | leather trousers 10, bound trousers 19; leather shoes 6, high boots 10, fur boots 10 |
| **Hands (a new place in the bag's board)** | arm guards 6, fur gloves 2 |
| Shoulders | wool cloak 13, wolf cloak 21, the jarl's cloak 24 (the bear cape is still the best, 47) |
| Round his neck | no armour: the amber necklace, 10 more health; **the fang necklace, 10 more breath** (three wolf's fangs and a sinew, by hand, known once he has held a fang); the cloak pin, breath. One at a time |

- **Whole sets, and what they keep off a blow in 100:** leather 33 (25), wolf-skin 78 (44), **wolf-skin and the bear cape, chapter 1's best, 104 (51)**, a padded coat with a cap and all that goes with it 82 (45), plated hide 96 (49), the north's furs 73 (42), a mail shirt with a nasal helm 100 (50),
  troll hide 131 (57), long mail with a spectacle helm 144 (59), the jarl's 178 (64), the best of everything 207 (67).
- **Warmth** (`Garb.warmth()`, 0 to some 4.5): in winter, and where snow always lies, his breath comes back quicker by it, a quarter at the most (`Garb.eased()`); what the winter water takes is less by it, to a third at the least (`Garb.cold(n)`: whoever builds the north's cold sends what it takes through it).
- **Dyes and paint are free, chosen at a bench, a loom or an anvil** on the crafting board: under what is dyed or painted lie ten colours or ten patterns; what he has takes it at once. `Play.S.dye {thing: colour}`, `Play.S.paint`.
  Dyed are the wool hood, padded coat, plated hide coat, both kinds of mail (the wool under it), bound trousers, wool cloak.
- **Whence:** the clothes of linen, leather and hide are sewn at the bench, iron at the anvil. New things to make them of: `cloth` (Estrid; raids), `reindeerHide` (the north; Oddny), `trollHide` (off a troll: whoever makes the trolls gives it).
  The jarl's helm, mail and cloak are the south's prize and the old kings' helm a find or a rare thing at Skjalm's: not made.

**Men are dressed by a name:** `Garb.look(name, i, head := "")` gives what `Fig.person` and `Beasts.make`'s `"look"` take: guard, spearguard, housecarl, jarl, raider, reaver, captain, bowman, northman, trollvin, fellow, fellow2, fellow3 (his own men, better
armed as he is); `i` picks which of them. Three tenths of the points he would have count for them (`Garb.THEIRS`; it was half the share, and each is as hard to fell as he was, within one part in twenty): `look.mail` is what that keeps off, which a bodkin and a mace feel little of. **The fighting men of the south and the north are dressed so by themselves** (`Garb.BY`, through `Beasts.clothes`), with the shields of the place; home water's are as they were. Hair is cut at a helm's rim while the game runs (`Fig.helmed`).

**How they are made:** `tools/sculpt/armoury.py` (each piece a function; `PEOPLE_CACHE` as for the wardrobe: `rig`, `part <names>`, `join game/models/armoury.glb`; one piece alone: `join <work>/one.glb <name>`, then `mend.py graft`), skinned to the one body all share, so that anybody can put them on:
`Fig.put_on(name)` finds a piece in any of the clothes' files. What is dyed is its own mesh, its edges and fittings another (`_trim`). A fourth colour part says what stuff a corner is: 1 paint, .92 quilting, .80 mail, .62 iron, .44 gilt;
`figure.gdshader` draws rings and seams from where a corner lies at rest (`CUSTOM1`), so they are as small as they should be and cost no triangles, and gives metal the sky and the ground back in soft fields.
**One cloth over another** is held apart by `swell` (metres along the normals, an instance's own; set in `Hero.dress` and `Fig.person`): above nothing only at his back, more below the belt where a coat flares under a cloak; below nothing on his breast as well (a hood over a cloak). Below the belt it goes straight out from him, not along the normals (they blew the pleats full and the fringe into lumps); a cloak's `_trim` gets it too. `Hang.coat` and `Hang.sleeve` hold the chains further off his body and arms for a thick coat.
**A blade is worn in its scabbard** (2026-12-29, `tools/sculpt/scabbards.py`; pieces of the world's models): `scabbard` (iron mouth and chape), `scabbardBronze`, `scabbardJarl`, `sheathSeax`, `sheathSmall`, named for each blade in `Hero.SHEATH`. It hangs at his left as long as the blade is his,
full or empty. An axe beside it goes to his right hip in a ring (`hipR`, `ringR` in `fig.gd`). `Hero.OUT` says how far a thick coat holds it out. `bot=scabbards only=worn,drawn,wear,run,two,rules`.
`Fig.sleeve` says how thick his sleeve is, and the shield lies so far further out. Judge a new piece with `arms_look only=gear,carry,seat sets=<name>`: standing, running, sneaking, striking, on guard, sitting, rowing, lying.
**The wool hood lies down on his shoulders** (Robin, 2026-12-29: "more discreet and basic. And be down so you can see his head/hair"; Built, not Checked): two soft folds round the neck, the hood fallen open behind, a cape of a hand's breadth; walnut brown until it is dyed (it was madder red with a leather edge), no trimming.
His hair and braid are free and swing over it. `woolHood_cape` is a mesh of its own (`also` in `Garb.PIECE`): under a cloak it is not drawn and the folds lie on the cloak's collar; under the jarl's cloak, with its collar of fur, none of it is seen. In the armoury's file the one drawn up is `woolHoodUp` (`Garb.UP`), no thing of its own:
so the watch on their posts and the people of the north wear theirs (mine); guards and archers who fight have it down as he does. The wolf's and the reindeer's hoods are up as before. `bot=hood_look`: over every coat, under every cloak, running, striking, sitting, rowing.
**The hood drawn up is cut as it is worn** (2026-12-31, `gugel` in `tools/sculpt/armoury.py`; Built, not Checked): over a body whose arms hang (`drape.arms_down`), then taken back by `drape.unposed` to where the bones expect it, each corner going with what lies under it (`leans`). Cut over arms held straight out, as the clothes' figure stands, its cape stood off the shoulders like a board with its corners out.
Whatever lies over both shoulders and arms is to be cut so. Three cuts, `Garb.up(wear)` chooses: `woolHoodUp` over a man's coat (`Garb.ROOM` swells it over reindeer, troll fur and the jarl's coat), `woolHoodUpF` closer, for a woman, over her brooches, and for a gown, `woolHoodUpC` short, under a cloak, which is pinned over it with its band and ring to be seen. Children wear the same. The shoulders do not follow the head, only what stands within a hand's breadth of the neck does.
`bot=hoods_up` looks at eleven people from four sides, standing, walking and under the yoke. To make them: `blender -b --factory-startup -P tools/sculpt/armoury.py -- part woolHoodUp ..`, `-- join one.glb woolHoodUp ..`, `python tools/sculpt/mend.py graft game/models/armoury.glb one.glb`.
Pictures for the bag come out of the game itself: `sh tools/figs.sh icons=1 [only=woolHood] out=C:/folder`, `python tools/art/worn.py C:/folder`, `python tools/ui/lit.py`. Dressed men side by side: `line=` and `plan=` (`game/src/lookfig.gd`).

## The rare things, and what is made of them

Robin, 2026-12-30. `rare` in `Goods.ITEM`; what gives them is butchering (`butchery.gd`). Models and the dagger's sheath: `tools/sculpt/trophies.py` (with `PIC=1` the necklace laid out for its picture), `sheathTusk` in `scabbards.py`, bent as the blade is.

| Thing | Of | What for |
| --- | --- | --- |
| Boar's tusk (`tusk`) | a boar | the tusk dagger, one tusk |
| Wolf's fang (`wolfFang`) | a wolf | the fang necklace, three |
| Stag's heart bone (`heartBone`), the small cross of bone out of an old stag's heart, a real thing kept against fear | a deer | nothing yet but silver |

Skjalm buys all three (worth 9, 5 and 14 silver; mine).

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
| The most there is | 35 | 20 | 13 | 11 | 8 |

So chapter 1's best holds its own at the beginning of chapter 2, and the first new pieces are laid beside it, not under it: a helm on the wolf-skin, the bear cape over the mail.

**How many blows of his it takes,** each weapon at its own pace, a minute of pressing as fast as it goes (`tusk_test only=pace`, measured 2026-12-31 after the paces were changed; the mean of all its blows, the hard third one among them; in brackets what it was before, where it changed):

| Weapon | A blow | Blows a second | Harm a second | Breath a second | An axeman, 70 | the same in a guard's coat | A housecarl in mail, 80 | A captain in mail, 170 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Stone axe | 9 (7) | 2.2 (2.9) | 20 | 14 | 8 | 10 | 12 | 27 |
| Stone spear | 9 | 2.8 | 26 | 14 | 8 | 10 | 12 | 26 |
| **Wooden sword** | 20 (10.5) | **1.4 (2.9)** | 28 (30) | 14 | 4 | 5 | 6 | 12 |
| Flint axe | 14 (10.5) | 2.2 (2.9) | 30 | 14 | 6 | 7 | 8 | 18 |
| **Tusk dagger** (from behind twice that) | 10.5 (8) | **2.9 (4.1)** | 31 (32) | 12 | 7 | 10 | 14 | 31 |
| Flint spear | 12 | 2.8 | 32 | 14 | 7 | 8 | 10 | 21 |
| Copper axe | 16 (12) | 2.2 (2.9) | 35 | 14 | 5 | 6 | 7 | 15 |
| Short seax, seax (from behind two to three times that) | 12, 13 (10, 12) | 2.9 (3.2) | 34, 39 | 9, 12 | 6, 6 | 9, 8 | 11, 10 | 25, 22 |
| Iron mace (mail helps two fifths of what it should: not counted here) | 18 (14) | 2.1 (2.9) | 39 | 17 | 4 | 5 | 6 | 14 |
| Bearded axe (drags shields down) | 19 (15) | 2.2 (2.9) | 42 | 14 | 4 | 5 | 6 | 13 |
| Long spear (reach) | 16 | 2.8 | 43 | 17 | 5 | 6 | 8 | 16 |
| The raiders' iron sword (chapter 1) | 34 (18) | 1.4 (2.9) | 48 (51) | 14 | 3 | 3 | 4 | 8 |
| Great mace (both hands) | 45 (27) | 1.1 (2.0) | 52 (53) | 19 | 2 | 2 | 3 | 6 |
| Broad spear | 20 | 2.6 | 53 | 16 | 4 | 5 | 6 | 12 |
| Forged sword | 38 (20) | 1.4 (2.9) | 53 (56) | 14 | 2 | 3 | 3 | 7 |
| Two-handed sword | 43 (24) | 1.3 (2.5) | 55 (60) | 17 | 2 | 2 | 3 | 6 |
| Dane axe (both hands) | 50 (30) | 1.2 (2.0) | 58 (59) | 19 | 2 | 2 | 3 | 5 |
| Wave-forged sword | 43 (22) | 1.5 (3.0) | 64 (65) | 13 | 2 | 3 | 3 | 6 |
| The jarl's sword | 48 (25) | 1.4 (2.9) | 67 (73) | 14 | 2 | 2 | 3 | 5 |

**Robin, 2026-12-31:** "Dagger is waaaay to fast. Maybe dagger should be the speeed of the sword, and the sword be slowed down by half?" So it is; every number is mine. The order, quickest first: knives (2.9), spears (2.8), axes, picks and clubs (2.2), swords (1.4), what takes both hands (1.1 to 1.3). Robin spoke of dagger and sword only: spears stand as they were;
the two-handed ones had to follow, or a Dane axe would have been quicker than a sword, and axes and clubs were set between spear and sword.
**The tusk dagger against the wooden sword:** over time a tenth more harm, for less breath, to a man in his shirt; from behind or on one who stands open far more; in mail less, and it has to stand 40 cm nearer. There is no flint knife in this version; the flint axe and the flint spear are what it is held against. How a slow blow is built and what breaks out of it: `combat.md`, "What a blow is".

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
