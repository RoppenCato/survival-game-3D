# Models and movements: from Blender to Godot

Owner: Murray, AD. The game's side of it (mixing, hands, clothes) is `docs/state/figures.md`; how each thing was judged is `docs/reviews-3d/models-2026-12-28.md`.
Blender is `C:/Program Files/Blender Foundation/Blender 5.2/blender.exe`, always `--background --factory-startup`. No model is drawn by hand: every one is a
Python script, so a change is a number changed and the script run again. Paths below are from the root of the project; `<work>` is a folder outside it.

## The two kinds

| Kind | Made by | Goes to | The game takes it by |
| --- | --- | --- | --- |
| **Figures** (people, beasts): one skin or more on bones, with movements | Blender (body), then numpy (movements) | `game/models/<name>.glb` | an import (`sh tools/check.sh`, or the console Godot with `--import`): `game/models/import.gd` brings the changed file in. **`Play.bat` does not import: without it he sees the old figure** |
| **Pieces** (trees, furniture, tools, goods): meshes only, near and far | Blender | `assets/models/` | `python tools/shapes.py` copies `assets/models/shapes/*.res` to `game/shapes/` and merges the list; run it after every change (`shapes.py name,name` for some: a moment, where all with their twigs take minutes) |

## How a body is sculpted

1. **A shape is a sum of round forms** (a distance field: `Field` in `out.py`, `kit.py`): ellipsoids and chains of spheres melted together, pushed about by noise, then a skin is
   drawn over it and thinned to a number of faces. Hard things (boards, blades, bowls) are swept or turned: `board`, `log`, `tube`, `lathe`, `sheet`, `loft` in `wood.py`, `logs.py`, `out.py`.
2. **The paint is a colour on each corner**, no pictures: `hx('#..')`, mixed by place, by the way the surface faces and by noise. `ao` lays soft dark where things meet. A pattern
   needs corners along its lines (`weave` in `people_kit.py` cuts the faces along the pattern; painted across them it goes jagged).
3. **Weights are reckoned, not painted:** near which bone's line a corner lies, then smoothed. Where that is wrong it is said outright in the script: the tunic's hem goes by height and side
   (`skirt` in `hero.py`, the same in `wardrobe.py`), antlers by the skull alone, an udder by the hips.
4. In Blender z is up and he faces minus y; in the file and the game y is up and he faces plus z, x is to his left. Metres. A man is 1.8 m.

## Changing a figure

| Figure | Body | Then |
| --- | --- | --- |
| hero | `hero.py -- <work>/hero.glb` | `moves_people.py hero` |
| his better clothes | `wardrobe.py` (its own `PEOPLE_CACHE`: `rig` once, `part`, `join`; the head of the file says how) | nothing, it has no movements |
| armour, helms and what else came with chapter 2, for him and for all men | `armoury.py` (the same way; `docs/state/arms.md`) | nothing |
| people | `people.py` with `PEOPLE_CACHE=<work>/parts`: `rig` once, `part <mesh ..>` (several Blenders at once), `join <out.glb> [mesh ..]` | graft, below |
| children (2026-12-31): no figure of their own but people's, its bones made to a child's measure in the game (`game/src/young.gd`) | their heads as people's: `people.py part head_girl_1 head_girl_1_hair` ... (`child_` in `people_faces.py`: `girl_1`, `girl_2`, `boy_1`, `boy_2`) | graft; then `python tools/sculpt/young_wear.py`: a girl's plain gown, bare feet and shins |
| Arnor | `arnor.py -- <work>/arnor.glb` | `moves_people.py arnor` (after `people`: his gaits are theirs) |
| deer, boar (`beasts.py -- deer ..`), wolf, bear (`beasts1.py -- wolf ..`) | starts from the 2D studio's `.blend` for deer and boar: `C:/dev/SG/Art Director/work/`, only read | `moves_beasts.py <beast> from=<work> out=game/models` |
| cow, sheep, goat, hen | `beasts2.py -- cow <work>/cow.glb` | the same |
| reindeer | `beasts.py -- reindeer <work>/reindeer.glb` (its part is `reindeer.py`; the stag's bones, bent) | `moves_beasts.py reindeer from=<work>/reindeer.glb out=<work>`, then to `game/models/` |

- **One mesh of many:** sculpt it, join only it (`NOCLIPS=1`), and put it in place of its namesake without touching the rest:
  `python tools/sculpt/mend.py graft game/models/people.glb <work>/parts.glb`. A new tunic is two minutes, not an hour. Bones the new mesh has and the old file lacks are brought in too.
  **After a graft of a coat to the knees (`COATS` in `mend.py`: the tunics, gambeson, mail, the men's apron): `python tools/sculpt/mend.py lap game/models/people.glb`.** Such a skirt goes with the thighs, and on a bench it stood
  out over the knees like an open bucket (Robin, 2026-12-28: "Fix the tunic"). Four bones, `lapL`, `lapR`, `tailL`, `tailR`, lie on the thighs and do nothing until both thighs are raised; then `Fig._lap` (the same rule stands in
  `tools/art/studio.gd`) lets the cloth between his legs sink 0.28 of the way back and draws what he sits on up flat under him, 0.6 as deep. Tried first and dropped: giving that cloth to the hips by weights alone; the legs came
  through it as he ran and dodged. Dress and robe are long and sit well without it. On the ground (`sit_ground`, nobody does it in the game yet) the knee cuts through the cloth a little.
- **Bones come from outside this project:** the hero, the people and Arnor from `C:/dev/SG/Art Director/work/rags/source/kit_fish_rags.blend`, deer and boar from `work/deer` and `work/boar` there. Only read;
  without that folder a body cannot be built from nothing, though `mend.py` and the movements still work.
- **The stag (made anew 2026-12-28, Robin: "Continue with the deer"; Built, not Checked):** after photographs of red deer. Deep chest with the blade on it, flank drawn up, round haunch, sharp hock, lean cannons, cloven hooves;
  red back, grey-brown neck and legs, a straw-coloured rump with a dark edge. 80,000 triangles (it was 56,000); twelve beasts near cost 0.96 ms. Learnt: **a leg is one smooth line** (`limb` in the deer's part of `beasts.py`), since pieces laid end to end
  with soft seams swell at every joint; **hair only where it reads as hair**, single tufts on a smooth side look like chips; the neck's bend is spread over 37 cm and the ham goes with the thigh (`W`), or the skin folds through itself at
  grazing and hangs behind the leg in a run. He stands with no two feet side by side (`ST` in `moves_beasts.py`): `idle`, `alert` and `hit` all start from it. Looked at in the game
  on a slope of 30 degrees (standing, up and down it), in snow and at night: the legs hold. Not measured: frame time in the thick woods with this model.
- **The wolf (made anew 2026-12-29, Robin: "The wolves need to look a bit beefier"; Built, not Checked):** a big old northern wolf in its winter coat. Against the one before: the chest half as deep again, neck and ruff thicker, the loin 5.5 cm shorter, legs a third and paws
  half as thick again, the head 17 parts in a hundred larger and broader, and all of it 9 in a hundred larger (`SIZE`, by `mend.py grow`, which makes a whole figure larger, bones and movements with it). 54,000 triangles (it was 45,000). It carries its head lower, rolls in its walk, and goes in longer,
  slower steps at the same speeds (`pace` in `foes.gd` holds). With it went its measures: `r`, `len`, `tall` (`foes.gd`), how it falls (`HOW` in `fall.gd`), lies on his shoulders (`borne.gd`) and presses the grass (`beasts.gd`). The first of a night's pack is 1.16 as large (`Ch1.pack`).
  Learnt: **the neck's end must be thinner than the head it goes into**, or its hair hangs over the eyes; bare legs look like a man's skin until fur stands off them; a mane that stands makes a lion. `bot=beside` shows a beast beside him, `lead=1.16` the leader.
- **The reindeer (2026-12-29; Built, not Checked):** the stag's bones bent in edit mode (neck 23 degrees down, the head carried low before him), so all its movements hold, for they are written from the rest. Deep barrel, short legs, pale mane under the throat, white socks,
  hooves as broad as a hand; `antlersBull` and `antlersCow` are meshes of their own, and `Beasts._reindeer` frees the one it is not. 124,000 triangles near, the most of any beast. Learnt: **a tuft goes whole with its root** (`rooted` in `beasts.py`), or it is torn to shards when the head goes down;
  long pale hair needs the skin's own light (`soft` in `fur`), or it glints like needles; a beast's size is `b.size`, not `fig.scale`, which falling and carrying set anew. `bot=herd`.
- **Names are a promise:** the game shows meshes, plays movements and finds bones by name. A name may be added, never changed.
- `tools/sculpt/__pycache__` is Blender's own and ignored by git.

## Movements

**They are written as poses, in numbers, straight into the `.glb`, without Blender** (`moves.py` is the machine and its head explains a pose; `moves_people.py` and
`moves_beasts.py` hold the poses). `python tools/sculpt/moves_people.py hero people arnor only=sit,idle out=<work>` takes a few seconds, so a movement is tried ten times in a quarter of an hour.

- **A person's pose** says where things are, not how joints bend: the hips, the chest's and the head's turn against the world, each foot's ball on the ground, each hand's grip with the way its
  fingers point and its palm looks. Knees and elbows follow. A key says only what changes. `more=` adds what goes on all the time (breath, a step's round), `lag=` lets a part come after.
- **A thing in the right fist** points out past the thumb: `fist(tip, t, f, reach, e)` puts the point `reach` along it at `tip`. So the spoon is led to the mouth, not the hand.
- **A beast's pose** gives the muzzle, the chest, the hips and the four hooves; the back and the neck bend evenly between.
- **What makes one good, each learnt from a fault:** the weight stands over one foot and moves before the foot does; the eyes and the head go first, the chest after; no two sides alike; a
  long loop (6 to 12 s) with one or two small things in it, never a short one; a warning is a clear shape held still, then the blow goes through its mark.

**A movement that goes round has no closing frame:** it is `secs * 30` poses, the last one step before the first. `import.gd` closes those named in its `LOOPS`; **a new one must be added there**, or he
halts for a moment at each round.
### What the numbers in the game count on

| Movement | What it is made for |
| --- | --- |
| `walk`, `jog`, `run`, `sneak_walk` | 1.41, 2.86, 4.50 and 1.43 m/s at their own rate |
| `sit`, `sit_eat`, `sit_drink` | a seat 0.45 m high, the hips at 0.52; `sit_ground` and `tend` on the ground |
| `eat`, `drink` | standing: he who sits plays `sit_eat`, `sit_drink` |
| `swim`, `lie`, `sleep` | written upright; the game tips him: `swim` 77 degrees forward; `lie` on his back, the bed at z -0.11; `sleep` on his right side, the bed at x -0.20 |
| `row` | the hips 0.10 over the thwart, the feet on the ribs 0.50 below |
| `pickup`, `interact` | the hand is there at 0.27 and 0.57 of them; played from .07 to .46 and .43 to .80 |
| `laydown`, `greet` | once through, 1.6 and 1.9 s; the thing is down at half |
| wolf `attack` | the teeth meet at 0.53 of it |
| boar `windup` | the whole of it is the warning, at whatever length the game gives |

## Pieces

`tools/sculpt/<set>.py -- <work>/<set>` writes `<set>.bin` and `.json`, near and far (`ONLY=oak_1,spoon` for some); `pieces_glb.py <work>/<set> <work>/glb` makes a `.glb` a piece;
`tools/art/to_shapes.gd` turns those into the game's packed meshes. The sets: `trees` `plants` `ch1nature` `cliffs` `stones` (nature), `home` `build` `village*` (houses, furniture), `hand`
`ch1gear` `goods` `arms` (what is held and carried), `ships` (the six ships, near and far, their fittings; writes `game/data/ships.json` too, the measures the game steers and walks by), `shipyard` (the slip, the pier's yard, blocks, shores, tar and rivets), `karve` (the ship before 2026-12-29), `shore` (the wreck he wakes by, the fallen tree, the berry bushes, the campfire).

- **What he builds in stone, the gate and its leaves, the hatch** (Murdoch, 2026-12-31): `sh tools/sculpt/masonry.sh <work folder>`, one minute, in one script (`masonry.py`) that writes, beside the shape, where each stone lies in it (`parts`) and a second coat of colour (limewash). The game lays a wall out of those parts for each width and end (`game/src/masonry.gd`),
  so a new course height or colour is a number there (`BANDS`, which `masonry.gd` has as well, and `STONES`), never a change to a `.res`. Beside `joined.*` these too are laid by code and stand in no list.
- **After any new or changed shape he could stand on or be stopped by: `sh tools/world/tops.sh`** (`docs/state/world.md`, "He stands on what looks as if one could stand on it").
- **The small beasts:** `tools/sculpt/critters.py` (mouse, hedgehog, the same rolled up, squirrel running and sitting, crab, grasshopper, bumblebee) and `cave_life.py` (spider, centipede, rat, frog and others) are single
  meshes at their true size; legs, tails and wings are moved in the shader by the number painted in the vertex colour's alpha. `sh tools/world/cave_shapes.sh critters|life [name]`.
- **Dogs and cats** (`sh tools/sculpt/pets.sh [dog|cat]`): figures with bones like the wolf's, three coats each, eyelids of their own, and their movements in the same script: the dog in `tools/sculpt/pets.py`, the cat in `cat.py`.
- **The cat** (made anew 2026-12-29, for Robin: "The cat looks a bit weird. It also walks weird"; Built, not Checked): the long-haired one of the north, 27 cm at the shoulder, 35,000 triangles a coat (`cat_tabby`, `cat_red`, `cat_pied`).
  Besides the wolf's bones it has `bladeL`, `bladeR` (the shoulder blades, that rise in turn), forelegs that glide along the ribs, and a tail of five joints. Clips: idle, walk, run, sit, sleep, pat, `leap` and `drop` (put at the place the leap has come to).
  `ONE=tabby` makes one coat; `REACH` in what it prints: millimetres a leg is too short in a pose, which is to be nothing.
  - **Its steps:** left hind, left fore, right hind, right fore, the hind foot in the mark of the fore, 0.60 m/s in 19 poses; the run is made for 1.85 m/s in 20 poses and played twice as fast. In play a standing paw slides 3 mm in the middle of its stand (`bot=pets_moves only=slide`).
  - Why the old one walked oddly: "How a beast treads", below.
- **How a beast treads** (mended for all of them 2026-12-29, after the cat; Robin: "Fix them all"; Built, not Checked). Two faults, both in every animal but the new cat:
  - **The order of the feet.** Blender's walks set the feet down crosswise (left hind with right fore), a monkey's way. A beast at a walk goes left hind, left fore, right hind, right fore, a quarter of a round apart; at a trot the crosswise pair together. `tools/sculpt/tread.py` tells it
    (`python tools/sculpt/tread.py game/models/wolf.glb`: order, the speed a gait is made for, how long a paw stands, how deep it sinks) and mends it in the file (`tread.py in.glb out.glb mend`), and lifts soles that went under the ground (wolf 22 mm, cow 18). `moves_beasts.py` and `pets.sh` do it last by themselves.
  - **The pace.** `Paws._read` took a gait at its nearest pose, so that one of few poses seemed 1.1 to 4 times quicker than it is (the wolf's run, made for 7.3 m/s, was read as 22.5), and the legs went round too slowly for the ground: paws dragged and set anew in haste. It reads between the poses now and takes the middle speed.
  - **What it gave** (`bot=gaits`, both games with the same ruler, steps taken of those due in six seconds): walking, the wolf 53 of 29, now 30; the dog 71 of 33, now 35; the reindeer 43 of 32, now 32; the cow 34 of 20, now 23. Running, the dog 50 of 68, now 68; the boar 55 of 89, now 85.
    A paw stands half as long again in a run (wolf 18 parts in a hundred of the round, now 28) and slides less (the bear's 179 mm a step, now 51). The cat is as it was.
  - Without a trot of its own (boar, deer, bear) a beast goes over to a slow run at 2.0 m/s, the bear at 2.4 (it was 3.2 and 4.4); nothing gallops backwards.
  - **No foot goes into the ground in a run** (Robin, the same day: "fix the boar's stride and the dipping feet too"; Built, not Checked). The runs had 11 to 16 poses, and between two of them a foot swung lower than in either: the deer's 33 mm under the ground, the reindeer's 30,
    the wolf's 17. `lay` in `tread.py` lays a run out in 39 to 48 poses along smooth curves, sets each sole on the ground for as long as it stands and moves the trunk up or down a little so that every standing leg reaches; a leg is never quite straight (97 parts in a hundred, 94 as it
    lifts), else the hock snaps. The deepest now, in the game: 3 mm. The trunk bobs a quarter less than it did. The hen's and the cat's were good and are as they were.
  - **The boar charges at a gallop of its own** (`gallop` in `tread.py`; `foe.gd` from 4.4 m/s): the same run with a stride of 2.5 m where it was 1.6, the feet a shorter time on the ground, the back bending more. At full speed (8 m/s) its legs go round 3.3 times a second; it was 5.
  - **How many poses a run has says nothing about its speed:** `Paws.gait` goes by the length of a stride, six rounds a second at the most in a run. A clip is posed by its share (`set_part`), never by seconds.
- **Held things** have the grip at 0,0,0, the haft up, the edge toward +x. **What lies on the ground** has it at height 0 and its middle over 0.
- **The arms to be tried in the arena** (Robin, 2026-12-28; `tools/sculpt/arms.py`; Built, not Checked): `throwAxe` (Robin: "Simple Throwing Axe ... With stone and wood ... a small axe"), a small stone head lashed on a short haft; `daneAxe`, a broad thin
  blade on a long ash haft; `maul`, an iron head with knobs on a haft for two hands; `longSword`; `morningStar`, a spiked head on a short haft, no chain; `seax` with its broken back; `crossbow`, an elm bow on an ash stock with an antler nut, a long
  iron under it and a stirrup; `bolt`. Those later than the Viking age (long sword, morning star, crossbow) are in the same wood, iron, hide and red lashing as the rest. The crossbow is without its string: `bowstring` is a metre of it, drawn out in
  the game to where it goes. `crossbowPic`, with the string, is for the bag's picture alone and not in the game. **`turned` lays the crossbow as a fist holds it**; its tips, nut and string's rest are written in `crossbow.gd` too: change both.
- **The first shield is a plain one** (Robin, 2026-12-28: "the starting shield looks too good. It needs to be smaller and wooden. Like a basic shield"; Built, not Checked; `plain` in `tools/sculpt/hand.py`): five riven
  planks with their ends cut round by an axe, two battens pegged across behind, a hewn wooden boss; no paint, no rim, no iron. 61 by 64 cm (it was 88), 35,000 faces, the grip where it was, so his hand, his back and the guard fit
  as before. Only its looks: the rules of the guard and what it is made of are as they were.
- **The painted one is kept for a better shield** (Robin, the same day: "Save that shield for a better version"): red ochre and chalk, rawhide round the rim, 88 cm. It is the shape `shieldPainted` with its picture `shieldPainted.png`, in
  the game and worn by nobody; an item of its own with `"model": "shieldPainted"` takes both. When he gets it is open. The guard and the sling were tried with a shield of that size, so it fits.
- **A tree** is one skin over bole, limbs and roots (`grown` in `timber.py`), its bark ridges of the form itself; the roots run out and down 0.3 to 0.4 m under the ground, and the
  shader bends them to the slope. The colour's alpha is how much the wind takes a corner. An oak is about 117,000 corners near; the far one 20,000 (elm 26,000, birch 11,000 to 21,000, spruce 14,000).
- **A tree's foot** (2026-12-28; `KIND`, `foot`, `tree` in `timber.py`): all trees of a kind stand on one and the same foot, up to about 0.6 m; above it each is its own. Between the roots the bole widens
  into the ground as a web (`WEB`; an oak's outline at the ground is 0.70 m out between its roots, not 0.52), and goes on 0.4 m under it, so that no tree stands on its roots as on legs down a slope. The roots grow thin
  along the ground and are under it before they end. None may go beyond `bark` * 1.15 * 4.5 of `gather.gd` (oak, elm, spruce 1.40 m, birch 0.88): the felling shader leaves with the stump only what lies nearer.
- **A stump is that foot, cut** (`stump` in `timber.py`; `stump_oak`, `_elm`, `_pine`, `_birch`): same width, roots, bark and turn as what stood there. The game lays a stump out 1.10 times as large as its tree (birch 0.85) and
  0.05 m higher; both are taken off in the model, so whoever changes them in the layout changes the 1.10 and 0.85 at the end of `trees.py` too. The old pine is made in `ch1nature.py`: both share roots, bark and outline up to 0.7 m (`pinebole`), and its stump is that bole, cut (`bigstump`; 1.02 and 0.08 m there). A birch of two stems leaves the
  one stump of a single birch. In every near tree a cut face lies under the ground (`butt`): the felling shader lifts it to the cut, and the trunk shows pale wood from below.
- **A tree's far shape (shown from 28 to 40 m on) is made from its near one** (`tools/sculpt/far.py`), so little changes at the switch: the same limbs with the thin twigs left out and the bark's
  colours kept, and of the leaves those that are seen, fewer and larger. A changed near tree brings its far one with it; both come from the same run.
- **One shape melts into the next, none leaps** (2026-12-28; `things.gd` `Kind.melt`, `melt_end`; `melt` and `heart` in `thing.gdshaderinc`; the thatch in `houses.gd`): both are drawn over the same few metres (6 at the near switch,
  16 into the far trees, 12 where small things end), and each leaves out just the points the other fills. All shapes of a thing measure from one point, the middle of its near shape (`heart`), and the near shape, the dear one, reaches no
  further than before: without those two it cost 0.7 ms in thick wood, with them 0.3. What jumps is counted by `sh tools/pops.sh`.
- **From 165 m on** (and on every island over the water) a tree is `<name>.far`, 300 to 650 faces, made from the far one by `tools/sculpt/farthest.py`: the leaves gathered into lumps where they lie, the
  limbs as tubes along the wood's own skeleton, a spruce as ragged skirts, and on the outside of both some 75 to 125 of the leaves themselves, grown large, so that nothing changes at the switch. `to_shapes.gd` gives each lump the wide twig it closes on in winter. Only the first of each kind is used so far off (`far_name` in `things.gd`).
  **It does not come by itself: after any change to a tree run `farthest.py` too.** The bole is one strip from 0.45 m under the ground to its top, and a limb is tied to what it grows from (2026-12-28; before that lengths were tied to
  the nearest piece, and old pines, birches, spruces and an elm had holes in the trunk). No lump reaches outside the tree's own leaves (`within`), and `LIGHT` makes each crown as light as the nearer one (measured at 165 m, noon, summer).
- **The set `shore`** (2026-12-28, after Robin had played; `tools/sculpt/shore.py`; Built, nothing Checked). A piece has no picture laid on it, only a colour in every corner, so bark, moss and grain are there only if the
  net is dense enough to hold them: the old fallen tree looked "Like it has no textures" (Robin) because it was one smooth skin of 9,700 faces.
  - `wreckedBoat` ("a new model that looks like a crashed broken boat", Robin): broken in two on a rock, the bow half on the sand leaning toward where he wakes, the stern in the surf, the mast down with its striped sail. 121,000 faces near, 13,800 far.
  - `fallenTree_1`: a pine with bark in plates, bare grey wood, moss, fungi, a splintered end and a torn-up root. 63,000 and 5,800.
  - `berryBush_1` to `_3`, red currant, and **a twin of each, `berryBush_n_bare`: the same bush to the last leaf without its berries** ("the berries should just go from the bush when picked", Robin). 13,000 to 15,000 and 2,000. The
    twin is only seen once the world is made with it (`bare` in `tools/world/base.py`, a patch given to Angus, GD).
  - **Cost** at 3440 by 1440, old and new pieces measured in turn: the same within what the machine swings by itself (steading 94 to 101 a second against 98 to 101, wreck 115 to 131 against 121 to 132, fallen tree 93 to 105 against 95 to 107,
    a thicket of 28 berry bushes, then still 17,000 faces each, 54 to 82 against 73 to 83).
  - `campfire_base`: a ring of stones, ash, coals and burnt sticks. 19,600 and 4,700. The flame over it is the game's own (`flame.gdshader`, in since 2026-12-28). Looked at that day: the villages' fires at noon and by night, his own hearth in snow by day and night. On a burning beast it stood like three candles; six uneven flames burn along the back now (`ALIGHT` and `BACK` in `foe.gd`: a new beast that can burn wants its height there).
- **Portraits** (Robin, 2026-12-28: "update the portraits of npcs so they look better"): everyone with a name has one, `game/ui/portrait/<name>.png`, 480 by 576. **It is the very figure that walks in the game**, posed, lit and drawn over, so
  that face, hair, clothes and colours are the same person: `python tools/art/portraits/make.py <folder> [name ..]` (about a quarter of a minute each, three at a time; `paint=1` only draws anew), then copy the pictures in and import once.
  `make.py` holds the table: how each turns, looks, nods, smiles, lifts the brows, and the age that says which wrinkles the pen draws. `looks.gd` asks `folk.gd` what each wears (so after a change there: make them again). `pose.py` (Blender without a
  window) gives five maps of the figure: colour, which way it faces, light, hollows, pieces. `paint.py` draws: colour in patches, three planes of light with cool shadows, a warm line heavier on the shadow side, a glint in the eye, grain.
  **Framed by itself:** the crown at y 44 and the head's middle at x 214, which the talk board (x 38 to 385) and the book (y 35 to 408) both show whole. `sheet.py` lays them out, `cut=talk` or `cut=book` as those two cut them.
  The first ones, drawn in code from one shared head, are in git before this change. **Each villager has a head of their own since 2026-12-28** (Robin: "Start with faces"): `head_<name>` and `head_<name>_hair`, one row a person in `tools/sculpt/people_faces.py`; a changed head needs its portrait made again. `python tools/art/faces.py <file.glb> <out.png> gorm,dagny` lays head and portrait side by side. `folk.gd` picks them by a table (`FACE`) after its draw, so the clothes stay as drawn. Hallveig, Old Aslak and Gamli keep `head_f3`, `head_m3`, `head_m4`; `head_m1`, `m2`, `f1`, `f2` are for raiders, Hogni and strangers.
  Since the night of 2026-12-29 everybody in the south and the north who has a page in the book has one as well (59 in all); `looks.gd` goes through their folk too.
- **The book's beasts and the achievements' signs** (the night of 2026-12-29; Robin: "Beasts should have pictures"): `python tools/art/plates.py <folder> [names|signs] [paint=1] [to=game]`. `plates.gd` sets the game's own model in a stance out of one of its movements before an eye of its own, on black and on white;
  `plates.py` cuts it out, paints the country behind it (wood, glade, dusk, flax, fell, snow, cave), the line and the grain. `game/ui/beast/<kind>.png` (960 by 600), `game/ui/feat/<id>.png`. A new beast in the book wants a line in `BEASTS` and in `Pages.BEAST`. Mipmaps are on in their `.import`.
- **What the achievements give** (`tools/sculpt/feats.py`): `bedC`, `lampPost`, `hornLantern`, `cloakPin`. A pane that shines carries how much in `w` (`add(..., sway=True)` keeps it) and wants the material `lit`.
- **The runes' signs** (2026-12-28) are in one file, `tools/sculpt/runesigns.json`, read by both `tools/ui/art.js` (the book's pictures) and `tools/sculpt/village.py` (the stones `rune_<id>`, painted red, and
  `rune_<id>_off`, bare, for a rune that sleeps). The five of the canon's table are followed. **Mine:** Ár was drawn mirrored, as nauðr, and is turned right; the Stone guard looked just like Bear strength's new
  sign and has ᛦ until the lore gives it one (`LORE?`). The 30 of the rework have theirs from the same file (`LORE?`). **The heart** that is laid on the altar for a bear or a troll is `tools/sculpt/heart.py` (`bearHeart`). Only the stone the Old Man leaves is one of these any more; those of his library are cut like the great ones. **The great stones of a rite** (`blotStone_1..5`, by `tools/sculpt/rite.py`, 2026-12-29) are blank slabs with a band; the sign is cut into them by their shader from `Runes.strokes(id)`. What else that script makes, both altars, the ring, the fire bowls, the poles, drum and lur: `rite.md`.
- **Every branch ends in nothing** (2026-12-28; `tail` and `twigged` in `tools/sculpt/out.py`): a limb tapers to 3 mm from where its bark leaves off, and its last joints fork twice into thin twigs; an oak
  has a leaf on each tip. Measured by `python tools/art/branch_ends.py <folder of .glb>`: free ends of oak, elm, birch and old pine are at most 0.4 cm wide (they were 1.6 to 14). What it still counts over the
  limit are rims of the bark's own net at 5.8 m (oak) and 6.6 m (elm), beside which the limb goes on. The elm's stem goes on above that height (it stopped there as an open pipe). The old pine's dead stubs
  are snapped off on purpose; a spruce's very top is 2.4 cm wide, inside its needles. The near shapes cost 4 to 10 % more faces for it; the far ones are as they were.
- **A spruce's needles are cut by the shader** (2026-12-28; part `NEEDLE` in `thing.gdshaderinc`): a twig is a narrow card of 6 corners (`sprigs` in `tools/sculpt/out.py`), 24 to 37 cm long on the lower boughs,
  which carries in CUSTOM1 how far along and across it a point lies; the far shape's twigs too. Close by it is thirteen needles a side, further off they close and only the tufts and the point are left. The edges
  are smoothed by the MSAA (`alpha_to_coverage` in the material's modes; without it they twinkle as he walks past).
  - **Cost:** 46,000 to 68,000 corners a tree near by (was 80,000), 14,000 far. The card's time is not settled: 11 to 22 ms against 10 to 29 before, at 20,2 with the machine shared, and before the edges were
    smoothed. It cuts pixels away, so it costs most when the picture is full of boughs.
  - **To turn it off:** take the word `NEEDLE` (and `alpha_to_coverage`) out of `"fir"` in `_materials()`, `things.gd`. The twigs are then whole flat cards: for measuring, not for play.
  - **Too dear?** The first thing to give is how far off the full spruce begins (40 m, `full` in `things.gd`), not the needles near the eye (Angus, GD).
- **An apron or a cloak needs 13 mm over the gown**, whose pleats are 10 mm deep: at 4 mm they cut through.
- **What lies over the shoulders is shaped with the arms down** (`tools/sculpt/drape.py`): the bodies are built with their arms out, and a cloak cut over them stood up in ears when they fell. `cloak()` lets its
  net hang over a body with the arms down until it is still, then puts each point back to where its bones expect it. The chains of the people's cloak are `WOOL` in `man.py`, those of the hero's capes `CAPE`.

- **What people have in their hands, on their heads and on their backs (`life_*`, 2026-12-31; `tools/sculpt/life_things.py`):** sixty-odd plain things, most of 100 to 900 triangles, for `docs/state/figures.md`, "What people do". One or several anew: `sh tools/sculpt/one.sh life_things <work> life_cap_1,life_cap_2`, then `--import` once.
  Each is made as it is held: nought in the fist, the haft along y, the working end up; a hat has nought where the head begins (1.575 m up on one of 1.80 m) and is laid on the hair by `skull(t, v, grow)`.

### The butcher and his things (Bruce, 2027-01-01)

`butcher.py` makes `hookBeam`, `smokeHut`, two boards of knives and four dishes; `carcass.py` hangs the game's own beasts (`game/models/<beast>.glb`, each bone turned) as `hangBoar`, `hangDeer` (at nine tenths, or it would touch the ground) and `hangWolf`, 0,0,0 where the hook bears them.
In the beam's own metres the hooks are at x -0.81, -0.27, 0.27 and 0.81, y 2.20, z 0. In the hut the smoke comes out at (0, 2.05, 0.80) and the embers lie at (0.02, 0.15, 0.06). `people_butcher.py` makes the man; `bot=butcher_look` shows any of it.
Two traps: `mend.py lap` run again on `people.glb` alters the coats already in it, so a new coat is lapped alone; `shapes.py` without names writes the snow birches, bushes and flowers anew.

## The town of stone and timber (`city_*`)

For the south's great town (chapter 2; `docs/chapter-2-list.md`, E2). Built, looked at in the studio and in the laid town in the running game, both at 3440 by 1440, and walked by script; **nothing Checked.** Tools that build side by side share the file of rows through a lock (`keep` in `city_house.py`). Robin's words on the
2D castle were the measure: "Still too square. But maybe the walls look better if they are much larger, thicker and has more texture."

- **Made by** nine sets in `tools/sculpt/`: `city_walls.py`, `city_castle.py` (its walls and the keep), `city_hall.py` (the jarl's hall, barracks, stable, well), `city_church.py`, `city_houses.py` (houses, doors), `city_trades.py` (workshops, inn, warehouses, sheds), `city_yard.py` (what stands in yards), `city_street.py` (streets, stairs, terraces, bridges, quays, the crane, the cross) and `city_market.py` (stalls, signs, awnings, carts, goods). They stand on `city.py` (stones, arches, windows, shingles, tiles, thatch, ivy), `city_stone.py` (whole walls and towers) and `city_house.py` (a whole house, its frame, roofs and data). As every set: `.bin`, then
  `pieces_glb.py`, `to_shapes.gd`, `python tools/shapes.py <names>`. The same run writes each building's row in **`assets/models/city_buildings.json`**: shape and data never part, so never change that file by hand.
- **The look (mine):** the houses are after Hedeby, Novgorod and the Norwegian loft houses: standing planks, logs, daub between plain posts, raking posts, galleries, carved gable heads. Not black and white half-timber, which is Tudor.
- **`python tools/art/city_walk.py [name ..] [out=<folder>]`** walks a man by script over every building's data and tells the floors he cannot reach; `out` draws it from above. Run it after every change, and with it
  **`python tools/art/city_holds.py <folder of the .glb>`**, which holds the data against the shapes: an open door must be a hole, a wall must be seen, a lamp must have its dish. (The first alone passed seven houses whose data were turned half round from their shape: broad 1 and 2, barracks, stable, inn, its wing, shed 2.)
- **The houses were made anew 2026-12-31** (Floyd): roofs that lean out with a thick bent eave, lined from the lowest shingle's tip; feet of stone; upright posts and one rail halfway, **nothing aslant** (Angus, GD: three who judged blind took slanting braces for later and German); the merchants' alone have small arches under the plate. Shutters, carved verges and rows of joists' ends under what juts out.
- **A roof is a shape of its own:** `city_<house>_shake`, `_thatch`, `_tile`, `_turf`, `_board`, each named in its house's row under `roofs`; `south_kit.clad` chooses the cover, its shade and the walls' tint by quarter. A building of the town set down by hand goes through it too, or it stands without a roof.
- **What hangs on a house** is `tools/sculpt/city_dress.py`: `city_flowerBox_1` to `_3`, `city_climb_rose`, `_vine`, `_hop`, `city_pent_1` `_2`, `city_lantern_1`, `city_herbs_1`, `city_tubs_1`; `tools/world/dressing.py` says where.
- **A far shape begins at 22 m** (`things.gd`; a broad house's or tower's at up to 46 m), where at 3440 by 1440 a shingle is still seen for itself, and a plank too. So the far ones keep every row of shingles and tiles, the courses of the thatch, **every plank, log and stone in the shade it has near by** (since 2026-12-31: until then a plank wall was one field of one colour, `docs/testing/flat-shapes.md`), round arches and the inner side of an open tower; what they leave out is what stands out of a wall by less than a hand. Doors and windows are dark from there, a dark box within the house, or one sees the sky through it.
- **What makes a shape look as if it lacked its pattern** (Neil, 2026-12-31): a face broader than a hand, of one colour, without a line. Our shapes carry colour in their corners and no pictures, so the lines are laid on: `tools/sculpt/lines.py` has `slivers` (thin strokes that follow the skin: bark, grain, weave, folds), `barked`, `grained`, `staved` (a cask's or tub's wall, stave by stave) and `headboards`; `tools/sculpt/lined.py` lays lines on what is already made, by its name, as the last thing before it is written (`Out.add`): grain along every board and log, the joints of a turned cask, the straws of a ridge. A flat stone to tread on is `lined.slab` (broken outline, worn rim, cracks, moss in flecks), a clay wall of the south `city_house.trowelled`. Strokes are cheap one by one and dear by the thousand: 800 flecks a square metre look as good as 1500. **What is made of many strands (thatch) is not cured by strokes:** its own skin must be cut in slips, each with its own shade and sharp edges (`city_parts.wisps`, `strip(..., every=2)`), for the same number of triangles. Neighbouring slips share their edge everywhere but at the cut end, else one sees sky between them; and the farther shape needs the same pattern, broader and quieter, or the thing changes its look where the one gives way to the other. A new thing of plain wood needs only its name in `WOODEN` there. Things to know:
  - The drawn line round a thing is a shell pushed out along its normals. Where two faces meet at a seam without sharing corner and normal, the line breaks up in dots there: let them share both, and lay the dark joint on top as a thin strip.
  - Of two pieces that only touch along a line, one goes on a little behind the other, or the sky shines through in dots.
  - The soft dark (`ao`) is laid in the corners: a long slab with corners only at its dark ends goes dark all along; give it some in the middle.
- **To see a shape as Robin sees it:** `W=3440 H=1440 T=280 sh tools/run.sh bot=flat_look out=<folder> only=<names> see=three,ten,near,far [turn=3.14] [season=winter]`: alone in daylight, at the size it has at 3 and 10 m and where its levels change place. `bot=flat_dump` with `tools/art/flat.py` puts all of them in order, the barest first.
- **After a set is made again** `python tools/art/same.py [far] [keep=names] [back=ends of names]` puts back every shape that came out the same, or a rebuild shows as hundreds of changed files; `python tools/art/mat.py rock city_crag_1,...` gives a shape its material again (the crag's is `rock`; a rebuild sets it to `thing`).
- **A light is never only a place in the data:** `walllamp` in `city_house.py` hangs an iron dish under every one in `lamps`.

### The pieces

| Names | What |
| --- | --- |
| `city_wall_1` to `_5` | 6 m of wall, 3 m thick, walk at 7.0 m, breastwork to 8.9; 2 has ivy, 3 buttresses, the others worn and patched each in its own way |
| `city_wallOut15_1` `_2`, `Out30_1`, `In15_1` `_2`, `In30_1` | the same, bending out of or into the city by so many degrees |
| `city_wallStepR_1`, `city_wallStepL_1` | the walk rises 1.5 m to the right, to the left (seen from without): for slopes. `rise` in the row |
| `city_wallEnd_1` | 3 m that stop in a finished end |
| `city_wallStairs_1` | stairs to the walk, set against the inner side |
| `city_towerDrum_1` `_2` | round, open and with a shingled cone; five floors, stairs, doors to the walk on both sides and to the ground within |
| `city_towerHalf_1` `_2` | round to without, open at the back above the walk; 2 has a saddle roof |
| `city_gateGreat_1` | 18 m: two towers, a passage 4.2 m wide, rooms over it. Hung in it: `city_gateLeafL`, `R` (whole, `_cracked`, `_broken`), `city_gateGrate_1`, `city_banner_1` |
| `city_gateSmall_1` `_2` | a postern 2 m wide; a way 3 m wide under a tower with a tiled roof |
| `city_gateWater_1` | 12 m with an arch of 5 m over water, its feet at -4 m; `city_gateWaterGrate_1` |
| `city_narrow_1` to `_4` | gable to the street, one storey; all can be entered |
| `city_tall_1` to `_3` | two storeys, the upper one jutting out on joists; 1 has a gallery and can be entered; 3 stands on stone, with a balcony under its gable |
| `city_broad_1` `_2` | the long side to the street; both can be entered |
| `city_merchant_1` `_2` | stone below, jutting out above, red tiles; 1 has a shop front and can be entered |
| `city_poor_1` `_2` | small, clay, thatch or turf; both can be entered. **Turf** (`city_house.turf`, `SOD`) is green sod with straw in streaks, the same colours near and far |
| `city_castleWall_1` to `_3`, `Out30_1` `_2`, `In30_1`, `StepR_1`, `StepL_1`, `Stairs_1`, `city_castleTower_1` `_2`, `city_castleGate_1` | the castle's own: the walk at 10 m, the breastwork to 11.9; laid as the town's |
| `city_keep_1` | the stone keep: 17 by 19 m on the ground, floors at 4.5, 9.5 and 14.5, the roof walk at 19.5 m, a stair in the wall all the way up |
| `city_keepGreat_1` | **the great keep since 2026-12-31** (Lloyd; `city_keeps.py`, after Orford; Angus, GD chose the form): twelve-sided, 18.8 m across, limed cream and worn bare at the foot, floors at 4.5, 11.4, 17, 22.5, an open walk at 28, three square turrets 4.6 to 6.8 m higher, in by a stone stair and a porch tower with a storey of boards, a store with a door of its own on the ground. `city_keep_1` is kept for a lesser castle |
| `city_castleTower_3` to `_6` | `city_towers.py`: a broad drum with a boarded gallery round it and a wide slate roof (walk 13.6), a tall thin watch tower (20.8), a square one with a jutting storey of boards under a saddle roof (18), a stout open one with a flag (18) |
| `city_castleWallHoard_1` `_2`, `HoardOut30_1`, `HoardIn30_1`, `HoardL_1`, `HoardR_1` | `city_hoard.py`: the boarded gallery and its roof, hung on a length of wall that stands (origin at the walk); L and R shut its ends. Placed by `south_wall.timber`; no walls of their own, nothing in them stops anybody |
| `city_towerVest_1` to `_3`, `city_towerVestHalf_1` `_2`, `city_gateSmallVest_1`, `city_wallVest_1` `_2` | `city_vest.py`: Vesterborg's own towers, gatehouse and lengths of wall, each on the foot and with the walk and doorways of the town's piece it is laid over (`south_wall.shown`): the high one with a turret, a gallery all round, a pointed roof with ivy, an open half tower, one with a boarded storey, a gatehouse with a jutting one, shutters between merlons, a mended breach |
| `city_vestStakes_1`, `city_vestPiles_1` `_2`, `city_vestStones_1`, `city_vestShut_1` | the same: a log with stakes through it, stakes in the shallows (0 is the water), a wattle bin of stones, two shutters and a bar over a window (one metre by one, laid to the window's size) |
| `city_keepBanner_1`, `city_castleWallBanner_1` `_2` | long banners, woad blue with ochre, sewn of clean fields (`city_stone.fields`: every field has corners of its own, so that no colour runs into the next; pennants and the town's banner too) |
| `city_wardWall_1` to `_3`, `city_wardWalk_1`, `city_wardPier_1`, `city_wardStair_1` | `city_ward.py`, `city_street.py`: the wall that holds up a higher yard in lengths of 4 m (plain, buttress, ivy; origin at the higher yard's edge), its flags alone, a pier for ends and corners, a stone stair 5 m down |
| `city_wardShed_1` to `_3`, `ShedOut30_1` `_2`, `ShedIn30_1`, `city_wardStairWood_1`, `StairWoodIn30_1` | `city_ward.py`: what leans on a castle wall's inner side, set at the wall's own spot: an open shed, a boarded store, a workshop, for straight and bent lengths; two flights of wood up to the walk |
| `city_saddleRail_1`, `city_spearRack_1`, `city_butt_1` | `city_ward.py`: what stands in a castle's yard: two saddles and their bridles, spears in a rack with shields before it, a butt of straw on three legs |
| `city_walkRail_1` `_2`, `RailOut30_1`, `RailIn30_1`, `RailUp_1`, `RailUpIn30_1`, `RailStepR_1`, `RailStepL_1`, `RailEnd_1` | `city_ward.py`: the rail on a castle walk's inner edge, its nought the walk; `Up`: for a length with a wooden stair, open where its head comes out; `Step`: where the walk climbs; `End`: the bit of walk beside a gate. Placed by `south_wall.rails`, which lays their walls |
| `city_cellarDoor_1` `_2`, `city_cellarWood_1`, `city_cellarHatch_1`, `city_cellarArch_1`, `city_cellarRib_1`, `city_cellarLight_1`, `city_backGallery_1` `_2` | `city_cellar.py`: what stands before the high stone foot of a house on a slope, laid by `footings.py`: the wall's face at 0, the open side to the street's side, the ground at 0 (the light its sill, the buttress the wall's top, the gallery its floor) |
| `city_crag_5` `_6`, `city_scree_1` `_2` | `city_crag.py`: broad smooth faces, 13 by 12 m and 9 by 9; fans of small stones, laid to the slope |
| `city_cragSod_1` `_2`, `city_cragGreen_1` `_2` | `city_ward.py`: turf that leans out over a ledge, ivy that hangs from it (turned, not mirrored: a mirrored leaf shows its back) |
| `city_crag_1` to `_4` | `city_crag.py`: faces of split rock, 5.6 to 10 m broad and 7 to 12.5 high, origin at the upper edge, no back; set by `tools/world/crag.py`. Never mirrored: their light turns inside out |
| `city_hall_1` | the jarl's hall, 30 by 11 m on its foot of stone: carved painted posts, three long hearths, benches, high seat, hangings and shields. Its doors `city_doorHall_1` |
| `city_hall_2` | a lesser castle's hall (Lloyd, 2026-12-31), 9 by 16 m under one steep roof of shingles: painted staves with shields between, a porch on two carved posts, dragon heads; within a long fire, tables, a step with the high seat |
| `city_barracks_1`, `city_stable_1`, `city_chapel_1`, `city_well_1` | what stands in the castle's court |
| `city_church_1`, `city_bell_1` | nave, choir and round end, a west tower one can climb to its bell (its stairs run along the sides, clear of both doors); painted within |
| `city_oldChurch_1` | the old village church on Kirkey, by the same script (`old=`): field stones, shingles, a bell in a cot, a porch; within a carved screen, painting half gone, an altar 0.91 m high with no cross of its own, for the one that is raided stands on it. 179,000 and 18,000 |
| `city_smithy_1` `_potter_1` `_dyer_1` `_cooper_1` `_shoemaker_1` `_comber_1` `_baker_1` `_weaver_1` | workshops open to the street under a hinged flap, a room behind; all can be entered |
| `city_inn_1`, `city_innWing_1`, `city_yardGate_1` | the inn along the street, its wing along the yard, the gate into the yard |
| `city_warehouse_1` to `_3`, `city_bath_1` | 1 of the warehouses and the bath house can be entered |
| `city_shed_1` `_2`, `city_privy_1`, `city_henhouse_1`, `city_sty_1` | what stands behind the houses |
| `city_plot_1` to `_3`, `city_wattle_1` `_2`, `city_wattleHalf_1`, `city_palings_1` `_2`, `city_palingsHalf_1` | kitchen plots; fences, 3 m and 1.5 m from middle to end |
| `city_kiln_1` `_oven_1` `_vats_1` `_tub_1` `_wheel_1` `_pots_1` `_2` `_staves_1` `_shoes_1` `_combs_1` `_loaves_1` `_skeins_1` `_cloths_1` `_2` `_woodStack_1` | the marks of each craft |
| `city_plank_1` `_2` (3 m wide), `_3` (4.4 m), `city_plankBend_1` | 4 m of plank street along z; thirty degrees of a bend |
| `city_cobble_1` to `_3`, `city_flags_1` `_2` | 4.6 m patches of stones with ragged edges: **lay them here and there on ground painted `cobble` or `flags`**, not edge to edge |
| `city_streetStairs_1` `_2` `_3` | 4.4 m wide down 2.0 m; down 4.0 m with a landing; 3 m wide down 2.0 m. The top step at 0, down toward +z: `rise`, `run`, `wide` in the row |
| `city_terrace5_1` `_2`, `Out30_1`, `In30_1`; `city_terrace10_...`; `city_terracePier_1` | 10 m of terrace wall, its top at 0, 5.5 or 10.5 m down (sink what is not needed), a breast wall of 1 m on it, spouts; the pier covers a joint or an end |
| `city_drain_1` `_2` | 4 m of gutter along z, open and partly covered |
| `city_bridge_1`, `city_footbridge_1` | 11 m of stone over 5 m of water; 6 m of plank. Both along z |
| `city_quay_1` `_2`, `Out30_1`, `In30_1`, `city_quayStairs_1`, `city_quayWood_1`, `city_bollard_1` `_2`, `city_crane_1` | 10 m of quay, top at 0, 5 m down into the water, 3.2 m of flags behind the edge; a stair to the boats; a timber quay on piles; the crane reaches 4.5 m out over +z |
| `city_marketCross_1`, `city_trough_1`, `city_benchStone_1`, `city_lampPost_1`, `city_rail_1` | the market's |
| `city_fireBasket_1` | the iron basket a fire burns in by a gate at night (`tools/sculpt/city_fire.py`, Vern); its flame and light are the game's (`lamps`, `size`) |
| `city_stall_1` to `_8` | under cloths of eight colourings: greens, fish (22 herring and three cod, `fish_` in `city_market.py`: a tail, an eye, dark back and silver side), cloth, pots, furs, bread, amber and beads, honey (`goods` in the row). The seller stands behind, at -z |
| `city_awning_1` to `_5`; `city_sign_shoe` `_jug` `_comb` `_hammer` `_fish` `_bread` `_horn` `_barrel` `_skein` `_anchor` `_key` | hang them at the row's `awnings` and `signs`: their fastening is at 0 |
| `city_shopsign_arms` `_cloth` `_pot` `_anvil` `_ship` | the merchants' great signs: a beam with a little roof 1.4 m out from the wall, a painted board 0.9 m wide (Vern; `city_market.py`); fastened at 0 as the others |
| `city_laundry_1` `_2` | washing on a line, 4.6 and 6.2 m between its ends along x, hung at 0 (4 m over a lane) |
| `city_wagon_1`, `city_handcart_1`, `city_bales_1` `_2`, `city_casks_1` `_2`, `city_cages_1`, `city_jars_1`, `city_crates_1` | carts and goods |
| `city_door_red` `_blue` `_green` `_ochre` `_white` `_bare` `city_doorRound_1` | leaves, 1.10 by 2.05 m and 1.25 by 2.37, hinge at x 0: **stretched to the opening (`w`, `h`) by whoever hangs them** |

**Painted ground and shapes:** plank streets are shapes, whole. Cobbles and flags are painted ground (`cobble`, `flags`) with the patches laid on it. Streets on a slope get the stairs or a terrace, never a tilted patch.

**How the wall is put together.** The middle of a length lies at 0,0, its outside toward +z, its two ends at x -3 and 3 (a bend's along its curve: `bend` in the row, in degrees, plus is outward). Lay them end to end; each laps the next by 12 mm.
A tower stands **over the joint** of two lengths, not in place of one. The great gate takes the place of three lengths, the water gate of two. All feet go 3 m under the ground.

### What a row holds

In metres and degrees, in the game's axes about the piece's middle: x to the right, z toward the street (or out of the city), y up; `yaw` as everywhere, 0 looks along +z. What a building does not have is left out.

| Field | What |
| --- | --- |
| `kind`, `cover`, `foot`, `over`, `eave`, `ridge`, `floor` | what it is; what its roof is laid with; its outline on the ground; what juts over it; heights |
| `enter` | whether one can go in. If not, its doors are shut for good |
| `doors` | `x,y,z,yaw,w,h`, `open` (it can be), `round`, `leaf` (which shape), `hinge` (which side) |
| `rooms` | `x0,x1,z0,z1,y`, `ceil`, `top`: for the light within and for "he is under a roof" |
| `windows` | `x,y,z,yaw,w,h`, `open`, `shop`: warm of an evening |
| `hearth`, `smoke`, `lamps`, `beds`, `seats`, `things` | where they are; `things` are shapes of the game to be set there (`n,x,y,z,yaw`). `hearths`: all of them where there are several (the hall). `high` on a seat: the high seat |
| `signs`, `awnings` | where one may hang on the street's side: `x,y,z,yaw` |
| `altar`, `stand_priest`, `bell` | the church's |
| `walls` | what stops a man: `[x0, z0, x1, z1, half its thickness, bottom, top]` |
| `stands` | what he can stand on: `q` its corners `[x, z]`, `y` the height at each corner (a ramp has two) |
| `len`, `bend`, `walk`, `rise`, `radius`, `top` | walls and towers: length, bend, the walk's height, how much it rises, how wide, the uppermost floor |
| `gates`, `grate`, `pass` | gates: the leaves with where they hang, how far they `open` and their `broken` shapes; the grate `down` and `up`; the way through |

### Faces

A length of wall 28,000 to 72,000 near and 2,500 to 4,900 far; a tower 83,000 to 163,000 and 5,900 to 15,500; the great gate 352,000 and 25,000; a house 36,000 to 161,000 and 2,300 to 16,000, a workshop or the inn 42,000 to 206,000 and 2,600 to 21,000; the keep 486,000 and 51,000, the hall 375,000 and 42,000, the church 367,000 and 41,000, the chapel 118,000 and 12,800; a small thing a few thousand. `things.gd` shows the near one up to 22 to 46 m by its size.

**Frame time in the town** (`bot=frames` on `water=south`, 3440 by 1440, 2026-12-29, five other games on the same card, so only to be compared in turn): Undergate and Overgate 90 to 111 a second while the card was half free, 48 to 84 when it was busy; old and new far shapes in turn gave no difference that could be told from that. To be measured again with the card free.

## The cold land: Skuggaby and its nature (`cold_*`, `pine_snow*`, `birch_snow*`)

For the north of chapter 2 (`docs/chapter-2-list.md`, F1 and F2). Built, looked at in the game itself by dusk at 3440 by 1440, walked by script and lived in by villagers in a made water; **nothing Checked.** Robin's words were the
measure: a "cozy romantic winter village", every lane roofed over, "practical to walk around also, and work as a city". The look of it (moons, roots, knotwork, kind troll faces, warm horn panes) is mine.

- **Made by** `sh tools/sculpt/cold.sh <town | nature> <work> [name,name ..]`, all the way from Blender to `assets/models/shapes`, `game/shapes`, both lists and **`assets/models/cold_buildings.json`** (never change that file by hand).
  `cold_kit.py` the tools (logs, stone, snow, icicles, panes, plaits), `cold_town.py` a house (where the rows of logs leave a gap over or under a window, `chink` lays a split log in it; under a gable's beam `gable` does), a bowed house as five `rooms` that run into each other: what hangs outside every room lies in the snow, `cold_houses.py` with `cold_inside.py` (cloths on a wall with `hang`, which keeps them inside the logs; look that they clear the windows), `cold_lanes.py` the roofs over the lanes, `cold_things.py` what stands about, `cold_nature.py` with `cold_ground.py`.
  How far each is seen: `cold_kinds.json`. `COUNT=1` tells which parts are dear.
- **Two materials of its own** (`things.gd`, `thing.gdshaderinc`): `lit`, where the colour's alpha says pane (over .12 it shines), indoors (about .034: the season lays no snow there) or out of doors; `laden`, needles that carry their snow in the shape
  itself, so the season adds little.
- **`python tools/sculpt/cold_walk.py`** goes through every house by its data, as a man (.30 m) and as a troll (.50 m), to every hearth, bed and seat. No faults; a troll does not get into the bath house and the store.
- **Looking:** `sh tools/run.sh bot=cold_stage plan=street folk=1 at="name:x,y,z:x,y,z" out=<folder>`; `plan=hall`, `plan=nature`, or `one=name,name@height`; its `LIGHT.dusk` holds the blue dusk these were judged in. Pictures: `docs/pictures/2026-12-29/cold-*.jpg`.

### How the lanes go together

A length is 4 m along z, its middle at 0; it is 4.1 m clear between the posts (x -2.45 and 2.45, **in the middle of each length: a door in the row lies between two lengths, not at a middle**) and 4 m high under the beams. Under each lies a `cold_way`.

| Names | What |
| --- | --- |
| `cold_lane_1` `_2` `_3`, `_bend` | 4 m; 2 has a hole for the smoke, 3 a light the blue day falls through; the bend turns 22.5 degrees |
| `cold_lane_cross`, `_tee`, `_corner` | 8 by 8 m; a length begins 4 m from their middle; their snow rounds off at each open side, for the next roof may lie lower |
| `cold_lane_join` | closes the gap where a roof runs in under another, 3.3 m from the other's middle line; for the round and the market `joins_at` in their row says how far out |
| `cold_lane_round`, `cold_market` | eight sides, 11 and 21 m across, each side open to a lane; the market has its fire and four benches with it |
| `cold_lane_mouth`, `_side`, `_rail` | the way in from outside; a wall, and a rail, for a side with no house |
| `cold_way_1` `_2` `_bend` `_round` `_market` | what one treads on |
| `cold_stairs`, `cold_ramp` | up 1.08 m over 2.4 and over 4.0 m; they stand one on the next |

### The houses and the rest

`cold_rowhouse_1` to `_3`, `cold_home`, `cold_weaver`, `cold_rockhouse` (its chamber goes 7 m back: `takes` in the row says what ground it needs), `cold_longhouse`, `cold_trollhome` (its door 2.1 by 3.5 m), `cold_smithy`, `cold_bath`, `cold_store`, `cold_boathouse`,
`cold_hall` with `cold_hall_rock` (the same middle and turn; the way goes on in behind the hall, to z -26). Each house has its inside in a shape of its own, `<name>_in`, drawn to 46 m only.
Things: `cold_well`, `_quay_1` `_2`, `_bridge`, `_stall_1` to `_3`, `_kettle`, `_firebowl`, `_lamppost`, `_snowlamp`, `_garland_1` to `_3` (hung 4 m wide, the ends at 0), `_fishrack`, `_hiderack`, `_sledge_1` to `_3`, `_skis_1` `_2`, `_woodstack`, `_fence` (3 m), `_hay`, `_boat`,
`_bench`, `_trolltable`, `_trollchair`, `_toys`, `_snowtroll`. What burns, shines, stops a man or can be sat on is in their rows too, so they are laid as houses are (`p.house(..)` in `tools/world/water.py`), not as loose things.

The row's words are those `of_kit` in `tools/world/buildings.py` reads. `beds`: `yaw` is the way his feet point; one row a sleeper, two in a wide bed.

**`copperLamp`** (made anew by `tools/sculpt/decor.py` since 2026-12-31: a round copper bowl with an open flame, on a hook; the one with the moons read as eastern; the woven `rug` as well): Skuggaby's lamp as a thing of the player's own, for the quest's gift. Its origin is the hook's plate on the wall, it hangs 0.25 m out toward +z and goes from 0.08 above to 0.35 below; **the flame at (0, -0.236, 0.25)**. 8,900 faces near, 960 far, seen to 60 m.

**Nature:** `pine_snow1` to `4` (12.7, 10.7, 14.5, 8.5 m) and `birch_snow1` to `3` (3 bent into an arch by its snow) are named as trees so that they are felled, heard and drawn on the map as trees. `cold_sapling_1` `_2`, `cold_boulder_1` to `4`, `cold_rock_1` to `3`, `cold_drift_1` to `3`,
`cold_edge_1` `_2` (4 m of a snow edge over a drop), `cold_ice_1` to `3`, `cold_floe_1` to `3` (0 is the water), `cold_hummock_1` `_2`, `cold_icicles_1` to `3` (0 is their upper edge), `cold_icefall_1` (9.7 m) `_2`, `cold_dwarfBirch`, `cold_heather`, `cold_lingon` (1, 2 of each),
`cold_fallen_1` `_2`, `cold_cairn_1` `_2`, `cold_runestone_1` `_2`, `cold_whale_1`, `cold_whale_gate`, `cold_antlers_1` `_2`, `cold_skull_post`, `cold_wreck`.

### Faces and cost

A lane's length 22,000 to 26,000 near and about 3,100 far; crossings 60,000 and 3,600; the market 142,000 and 8,800; a house 69,000 to 107,000 and 7,300 to 10,700; the longhouse 159,000 and 16,200; the hall 218,000 and 17,900 with 156,000 within; an inside 4,000 to 34,000 besides.
A spruce 49,000 to 60,000 corners near, 8,100 to 11,300 faces in the middle, 300 to 370 far; a birch 27,000 to 54,000, 2,700 to 5,600, 480. **The whole street with 130 trees, eleven people, lamps and fires costs the card 7.6 to 9.0 ms at 3440 by 1440** (the empty stage 3.4 at half that size),
40 to 55 million corners and 900 to 1,500 draws in a frame. The four of the troll family among them add 0.5 ms. Measured on the stage with other work on the machine (10 to 12 ms when that is heavy), not in the finished town.

## Looking and measuring

| Command | What it gives |
| --- | --- |
| `python tools/art/sheet.py turn deer.glb out.png` | all round, in the game's light, shader and ink line |
| `python tools/art/sheet.py time hero.glb run out.png` | moments along a movement, from the side and from the game's eye |
| `python tools/art/sheet.py pieces out.png oak_1,well` | pieces, each filling its picture; a `.glb` works too |
| `sheet.py` with a job `scene` (from Python) | many pieces set out as in the world, with men among them, from any eye; what `tools/art/studio.gd` `scene_job` reads |
| `python tools/art/icon.py <work>/hand shield game/ui/icon/shield.png` | a thing's picture for the bag, drawn from its sculpt (`cut=0.19` takes so much off a long haft, so that the head is large enough to see); then `python tools/ui/lit.py`, and import once |
| `python tools/art/measure.py game/models/hero.glb` | for each movement: seam, how far feet go under the ground, the greatest jerk, the ground's pace |

A job in Python can put a thing in a hand (`hold`), choose clothes (`wear`), lay him down (`tip`); the head of `tools/art/studio.gd` lists it all. It opens no window you see and makes no sound.

**In this order, each time:** the old one's picture, the change, the new one's picture beside it at full size, `measure.py`, names the same as before, copy to `game/models/`, commit, `sh tools/land.sh`,
then once in the running game (`docs/state/testing.md`).
