# Models made here, on their way into the game

Figures (people and beasts) live in `game/models/` and are taken by the game as they are. Set pieces (trees, furniture, tools) reach the game as Godot's own packed meshes in `game/shapes/`;
what was changed after `tools/export` made those lies here.

| Folder | What |
| --- | --- |
| `pieces/` | a `.glb` a piece, named after it, to open in Blender; mesh `<name>.0` near, `<name>.1` far; the vertex colour's alpha is how much the wind takes a corner |
| `shapes/` | the same pieces, and the trees, as the game takes them: `<name>.<lod>.res` |

**To put them in the game:** `python tools/shapes.py`. It copies `shapes/*.res` over `game/shapes/` and merges `shapes/new.json` into `game/data/home/shapes.json`. Run it after every change here and
after each run of `tools/export`.

**Trees** (`oak`, `elm`, `birch`, `pine`, three of each, near and far, the far made from the near by `tools/sculpt/far.py`) have no `.glb` here, they would weigh 45 MB. They are made again in a minute:

```
blender --background --factory-startup --python tools/sculpt/trees.py -- <work>/trees
ONLY='elm_.*' blender --background --factory-startup --python tools/sculpt/ch1nature.py -- <work>/elm
python tools/sculpt/pieces_glb.py <work>/trees <work>/glb        (and <work>/elm)
engine/Godot_v4.8-stable_win64_console.exe --path game --headless --audio-driver Dummy --script "<root>/tools/art/to_shapes.gd" -- <work>/glb <folder for the .res>
```

**What is new in them (2026-12-28):** bole, limbs and roots are one skin with rounded joints and bark in ridges (`tools/sculpt/timber.py`). The roots run out over the ground and go into it: an oak's end 0.42 m
under it 1.4 m from the bole, so they stay in the earth on a slope of up to about 17 degrees even without the shader's bending (reckoned); before they ended 0.2 m down. The bole's bark is no longer painted pipes. Corners a tree: oak 117,000 (was 122,000),
elm 146,000 (137,000), birch 32,000 (31,000), spruce 46,000 to 68,000 (77,000; its needles are cut by the shader, `docs/state/models.md`);
far: oak 20,000 (20,000), elm 25,000 to 26,000 (23,000 to 30,000), birch 10,800 and 20,700 (7,600 and 15,200), spruce 14,000 (14,000 to 17,000).
`<name>.far`, from 165 m on: `blender .. --python tools/sculpt/farthest.py -- <glb folder> <work>/trees <work>/elm <work>/oldpine` (the last two `ch1nature.py` with `ONLY='elm_.*'` and `ONLY='oldPine_.*'`), then `to_shapes.gd`; 300 to 650 faces. `rug`: rows of horses and stags after the northern weaves; `scarecrow`: a worn felt cap; `bowlStew`: parsnip and purple carrot, no orange ones.

**The small karve's looks (2026-12-28):** `stemCurl`, `stemSnake`, `stemBear`, `railShields` with `railPaintA` and `B`, `sailRopes` with `sailStripesA` and `B` (and Checks, Border, Lozenge), `furlRopes` with `furlA`
and `B`: `tools/sculpt/karve_looks.py`, then `pieces_glb.py` and `to_shapes.gd` as above. What ends in A or B is white: the game gives it its colour. `karveHull`, `stemDragon`, `karveKeel`, `karveRibs`, `karvePole`,
`karveYard`, `karveBrace1` and `-1` are cut out of the browser version's `karve`, `karve_keel`, `karve_ribs` and `karveMast` by `tools/art/karve_parts.gd`, and have no `.glb`.

**For the smithy, the byres and the stores (`tools/sculpt/barn.py`, Bruce, with the same kit and steps as `goods.py`):** `toolRail`, `ironBars`, `mould`, `grindstone`, `stallSide`, `hayHeap`, `swallowNest`, `eggs`, `cheeses`, `grainBin`,
`mouse`, `hideFrame`, `ivory`, `toyShip`. Where they stand: `HOLDS` and `SMITHY` in `game/src/indoors.gd`.

**New pieces (2026-12-28, `tools/sculpt/goods.py`), named after the thing in the bag**, so whatever shows a thing can ask for the shape of its own name first and fall back on `grassSheaf`:
`leather sinew antler berries venison roastVenison boarMeat roastBoar elmWood loomParts wolfBlood` lie on the ground, their middle over 0. For eating: `spoon` and `cup` go in the right fist as they
are (`fig.hold("R", "spoon")`); `bowl`, full of stew, stands on the open left palm: held in "L", moved 0.025 along z and turned 90 degrees about x. Movements for them: `eat`, `drink`, and `sit_eat`,
`sit_drink` on a seat 0.45 m high.

```
blender --background --factory-startup --python tools/sculpt/goods.py -- <work>/goods        (ONLY=spoon,cup for some)
```

**Tried in the running game (2026-12-28):** the trees at 3440 by 1440, near, bent to the slope and faded before the eye as the old ones are; frame time the same as with the old ones (97 and 95 a second in the wood).
