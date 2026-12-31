# The trolls

How the trolls are made, how each kind lives and fights, and how one is set in the world. Robin, 2026-12-29: "Trolls work much better in 3D ... Make some really big trolls, this is perfect in 3D. Make trolls that look scary
and creepy as crazy in the caves." What they are to people is the lore's (`game/text/waters.json`, `trolls`). Built, played by script and looked at in pictures; nothing here is Checked.

## What I took from the old pictures, before the first lump of clay (mine)

**What was wrong with ours.** All the browser version's trolls had one head with another body under it, a kind one, like a glove puppet's. The skin was smooth clay, the hair stood on it in chips, and the proportions were a doll's:
large head, short arms, everything round. Nothing hung, nothing was heavy, and in black they were all the same troll.

**Bauer.** A troll is one mass. The hump of the back, the hair and the head are one outline, and the face is a small part of it, low down and in front of the shoulders, never on top of them. The nose is a root: long, heavy, with its
own weight. The eyes are small, near each other and deep. The forearm is heavier than the upper arm, the hands are knots and rest on the ground. Every stroke of the fur follows the form under it.
**Kittelsen.** A troll is a landscape that turns out to be looking. What frightens is how late one finds the face. Things run downwards on him: roots, water, moss, hair. He is best against the sky, with trees on him, going slowly.
**The old illustrators' animals and old men.** What makes a hand alive is its knuckles and nails, a face its lids and the folds that come from the wing of the nose. No two sides alike: one tusk broken, one ear torn, one brow lifted.
**Dread in a cave.** The nearly human is worse than the monstrous. A thing that stands still is worse than one that comes, if it stood somewhere else before. Sound first, then the eyes that give the torch back, then the shape, last the face.
A mouth a little too wide; skin that never saw the sun; a spine one can count.

**So:** every kind gets a skeleton and an outline of its own and is known in black; one mass, face low; hands and faces sculpted, with lids, lips, nails and wrinkles that follow the form; hair in locks that hang and mat, never a cap;
nothing symmetrical; painted by place (raw where it is thin, dark in the folds, bleached where rain comes, lime where water ran); never a smile, never a doll.

## The kinds

| Kind | Size | Where | What he is |
| --- | --- | --- | --- |
| `brute` | 3.6 m | caves, forest by night | bulk: boulder back, arms to the ground, a tree's root for a club |
| `crawler` | 1.4 m high, 2.5 m long | caves | on all fours over floor, walls and roof; pale, blind-eyed, a mouth from ear to ear |
| `jutul` | 4.5 m | caves | thin, stooping, long fingers; stands as dripstone while one looks; puts out the torch |
| `thurs` | 10.5 m | snowfields | a hill by day, walks by night with a pine for a staff |
| `old` | 32 m | the abyss under the Third Stair; far off against the sky | the very old one, whom folk under Skuggaby call the Neighbour: strata and blocks, a spruce wood on his shoulders, a cairn with a lantern on one of them, one eye grown over with moss |
| the tussar | 1.1 to 2.5 m | the Warm Hall | friendly: `stokk` the father, `mosa` the mother with the least one on her hip, `kvist` the young one, `grastein` the old one with his staff, `harung` the child |

### How each fights

All of them (`game/src/troll.gd`): every blow is shown long before it falls; most strike the ground, with dust, clods and loose stones that jump, and nothing in the picture shakes; one may run between the legs. A shield stops a sweep
or a bite (and what can be parried glows, as everywhere), not a slam, a stamp or a thrown stone. **Hurt legs bring a big one down on a knee and a fist, and then the head is within reach** and worth more. Daylight makes a stone of him, for
good, and he stands there afterwards. A troll whom the day takes in the middle of a fight counts as beaten by the hero. Numbers: `Trolls.KIND`; the times of the blows are seconds into the movement, as in `tools/sculpt/trolls/moves_*.py`.

- **Brute:** 520 life. Slam, sweep and back again, stamp for who stands under him, a grab that ends in a throw, a stone torn out of the ground from 8 m and more.
- **Crawler:** 290 life. Clings to the rock wherever `Cave` has rock. Stalks along walls and roof, stops dead while one looks at it by a light, comes down on whom does not look, or loses patience. Who steps aside has it lying open before him.
  On the floor bite, claw and leap, and it springs back when struck; after a while it goes for the wall again (three times at most). **A lit torch held toward it keeps it off some three to five seconds at a time**, and it does not leap at a
  flame. An arrow or any blow brings it off the roof.
- **Jutul:** 480 life. `still` he looks as much like stone as like himself; unseen he comes nearer, in one long quiet step after the other; looked at he stops as he is, in the middle of a step. Within 4 m behind one's back, or found out near
  by, he wakes, and comes for the flame first. He puts the torch out with two fingers (a dash slips it), goes off laughing into the dark and is a stone somewhere else, three times at most; the torch is not lost, T lights it again. Rakes with
  either hand, stabs down with both, throws small stones, and steps off when he is cut.
- **Rime-thurs:** 1500 life, and may well be left alone: he notices only who comes within 17 m. From dawn he goes down on his knees, his brow to the ground, and is a snow hill with breath in it: no blade bites then. At dusk he gets up and the snow
  goes off him in sheets. Pine staff straight down (it strikes along 6 m), sweep of 11 m (stand close under him and it goes over), stamp, his heel for who stands behind, a flat hand, a boulder from 13 m and more. Whoever holds him in a fight
  for six seconds of daylight has a stone.
- **The very old one:** 560 life in his two hands, and nobody kills him. Only hands and face come up over an edge. He brings a hand down where one stands (the last sixth of a second he follows no more), draws the edge of it along the stone
  (dash through it), and breathes out, which puts out the torch and pushes one back. A hand that has come down lies there three seconds: that is when it is struck. After 150 he takes that hand back and looks at it; at nothing left he goes down, and what was
  stuck in it stays: hide and silver (`Play.did("drove:old")`). His face can be reached with an arrow; the eye counts three times.
  Whoever goes off 24 m and more is left alone, and after six seconds of that he goes. A blow of his takes more than a third of a full life.

### How hard they are

Thirty rounds of each in the arena, fought by script (`troll_fight only=gear`, 2026-12-29), with a man who sees seven blows of ten coming and dashes. No hand has felt it, and in the arena the crawler has no roof to go to and the lean one no dark.

| | Chapter 1: flint axe, wolf-skin. Won | How long | What killed him | Chapter 2: iron sword, mail. Won | How long | What killed him |
| --- | --- | --- | --- | --- | --- | --- |
| Crawler | 29 of 30 | 25 s (16 to 32) | coil 1 | 30 of 30 | 14 s (9 to 21) | nothing |
| Lean one | 30 of 30 | 43 s (33 to 52) | nothing | 30 of 30 | 24 s (17 to 35) | nothing |
| Brute | 28 of 30 | 42 s (31 to 57) | sweep 1, grab 1 | 30 of 30 | 31 s (20 to 40) | nothing |
| Rime-thurs | 24 of 30 | 136 s (53 to 155) | heel 4, stamp 2 | 30 of 30 | 81 s (70 to 93) | nothing |
| The very old one | 17 of 30 | 67 s (52 to 76) | slam 13 | 30 of 30 | 49 s (43 to 59) | nothing |

With the swords' slower, heavier blows (2026-12-31, `combat.md`) the brute stands an iron sword 27 s and a flint axe 42 (twelve each); the others were not measured again.

One who sees three of ten coming, with flint and leather, fell to the brute ten times of ten, to the lean one five of ten, to the crawler one of ten. Changed after the first thirty: the crawler from 230 to 290 life (iron had it down in nine
seconds), the very old one from 660 to 560 and his blows from 50 to 46 (flint and wolf-skin had won one of twenty). With iron and mail and that much care nobody falls: that is chapter 2's reward, and a mean one can be made with `dm` and `wk`.

### What they leave

E by the dead, at once, as with beasts and men: `Trolls.GIVES` (hide: brute 2, thurs 4, jutul 1, crawler 1; a tooth or two; one `trollHeart` for the altar). E by one the day has made a stone of, with a pick: he falls to pieces and there is
silver in him (`Trolls.IN_STONE`). The very old one leaves 3 hides and 40 silver on the ledge and **no heart: he does not die.** There is no troll bone among the goods, so I made `trollTooth` (mine; the tusk itself is `tools/sculpt/troll_tooth.py`; the hide lies on the ground as a bear's pelt). Skjalm in the great town buys both, Estrid the hide; three hides make the troll-hide coat; the heart lies on an altar and calls up the wild runes (`troll_ways only=use`, `qa_rite only=beasts`). A new kind needs a row in both.

### The friendly ones

`Trolls.person(who)` gives a figure for `Folk`'s list: a row `{"troll": "stokk"}` in a place's people makes him one of them, who works, sits, talks and turns his head like anybody (`TrollFolk`, `troll_folk.gd`). A flame held close makes him shy away.
The Warm Hall has the four grown ones (`docs/state/north.md`). **The child** is no row but a thing of its own (`TrollChild`, `troll_child.gd`): plays, runs and hides when somebody comes within 6.5 m, looks out, and comes nearer to whoever stands quite
still without a flame, three times; the third time he lays down a milk tooth, once, if he was given a name to remember it by. He is set out in the Warm Hall by the toy ships (`Neighbour._young`; mine): four places to hide, one of them behind the great bed.

## Setting one in the world

```gdscript
Trolls.spawn("brute", x, z)                                    # he stands on the ground there, wanders about his place and turns to stone by day
Trolls.spawn("brute", x, z, {"home": 5.0, "leash": 30.0})      # how far he strolls, how far he follows
Trolls.spawn("crawler", x, z, {"roof": true})                  # in a cave: up under the roof there, or on the nearest wall
Trolls.spawn("jutul", x, z)                                    # in a cave; best where dripstone stands, some metres off the way
Trolls.spawn("thurs", x, z, {"walks": [[x1, z1], [x2, z2]]})   # his round by night; "asleep": true and he stays a hill
TrollOld.goes(from, to)                                        # he walks from one place to the other, 1.25 m a second, looks at whoever he passes, and is gone at the end
TrollOld.rises(at_edge, way, {"rail": [-8.0, 12.0]})           # his hands come up over an edge; way: where he looks; rail: how far along it he follows, to his right and left
TrollChild.make(at, [hide1, hide2, hide3], {"gift": "harung"}) # at least two places to hide, three metres and more from where he plays
```

- In a cave (`x > Land.UNDER`) they stand on `Cave`'s floor by themselves. In a hall of your own say `"under": func(x, z): return height`.
- Room: a brute wants 2 m of free floor round him and 3 m of roof, a jutul 4 m of roof, a crawler goes anywhere a man can creep. They do not follow where the roof is too low: a tight crack is a safe place, save from the crawler.
- `once: true`: he does not come back. `dm`, `wk`: how hard he hits, how long he rests between blows. `see`: metres.
- A thurs takes a ring of 15 m without trees; lay his round over open snow. He wades 3 m deep.
- The very old one afoot wants 70 m and more between him and the eye, and sky behind him; by an edge 16 m of drop, 12 m of free air before it and 25 m along it. `trod` is called with every place he sets a foot or a hand.
- They call what the others call: `Play.did("killed:brute")` and so on, when one dies by the hero or is caught by the day while they fight; `Play.did("seen:thurs")` the first time he walks before his eyes; `seen:old`, `drove:old`.

**He is set out already** in the abyss under the Third Stair (`game/src/neighbour.gd`, called by one line in `stair.gd`): when the hero comes out on the ledge he goes by below with his lantern and looks up; half way along the ledge his hands come up,
one before the hero and one behind, and his face between them. Once driven off he does not come again (`Stair.mem()["old"]`).

## How they are made

`tools/sculpt/trolls/`: `clay.py` (clay in fields, meshes, hair, the file), `parts.py` (hands, feet, eyes, ears, teeth), one file a kind, `rigged.py` (poses, movements), `moves_<kind>.py`. A kind is sculpted by script in Blender 5.2:

```
. tools/gate.sh; gate 5
blender -b --factory-startup -P tools/sculpt/trolls/brute.py -- game/models/troll_brute.glb      # "quick" after it: half as fine, in a third of the time
python tools/sculpt/trolls/moves_brute.py game/models/troll_brute.glb                            # writes the movements into the same file
```

Then Godot's import. Not mirrored, not reused: a new kind is a new file. **Skin** (`game/shaders/troll.gdshader`): the colour is in the corners, the fine grain comes from one tiling sheet (`troll_hide.png`, `hide_sheet.py`) laid by the place as
modelled, so it never swims. **Hair** (`troll_hair.gdshader`): cards cut into locks by the shader; `clump` in `hang_hair` mats them into tufts. **Eyes** (`troll_eye.gdshader`): wet, and with a mirror behind: they give the torch back, and have no light of their own.
`TrollBody` (`troll_body.gd`) plants the soles, bends the legs to the ground, turns the head, lets hair and flesh lag; for the crawler on whatever way is up for it.

**Looking at them:** `sh tools/run.sh bot=troll_look who=troll_brute place=day|cave|sky views="front;side;head,0,-0.2,3" poses="slam@side:1.4/1.6" out=C:/folder`. **Tests:** `bot=troll_fight who=<kind> [only=men,gear,knees,stone,rock,held,loot] [n=30] [seed=1]`,
`bot=troll_crawl`, `bot=troll_ways only=<part>` (what they do outside a fight: `use`, `hill`, `dawn`, `still`, `snuff`, `folk`, `child`, `old`, `afoot`, `cost`), `water=north bot=neighbour_look only=by,up`.
**In the arena** they have a row of their own; the ring is wide enough for them, and it is night. The tussar sit there by a fire to be looked at (`TrollGuests`).

**What each costs the card** (3440 by 1440, he fills half the picture, `troll_ways only=cost`, 2026-12-29 with other work on the machine): brute 160 thousand triangles, 0.6 ms; crawler 118, 0.1; lean one 124, 0.9; thurs 229, 0.2; the very old one 211, 0.8;
one of the tussar 112, 0.8. Two or three times his height off: 0.1 to 0.5. There is one shape for all distances.

Pictures: `docs/pictures/2026-12-29/troll-*.jpg`.

**What of him stands between the eye and the hero melts** (`veil` in `troll.gdshaderinc`: so many metres to each side of the line), so that a hand five metres across hides nobody.
