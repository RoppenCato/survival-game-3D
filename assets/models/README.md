# Models made here, on their way into the game

Figures (people and beasts) live in `game/models/` and are taken by the game as they are. Set pieces (trees, furniture, tools) reach the game as Godot's own packed meshes in `game/shapes/`;
what was changed after `tools/export` made those lies here.

| Folder | What |
| --- | --- |
| `pieces/` | a `.glb` a piece, named after it, to open in Blender; mesh `<name>.0` near, `<name>.1` far; the vertex colour's alpha is how much the wind takes a corner |
| `shapes/` | the same pieces, and the trees, as the game takes them: `<name>.<lod>.res` |

**To put them in the game:** copy `shapes/*.res` over `game/shapes/`. Nothing else changes: names, sizes, places, materials and `shapes.json` stay. Do it again after each run of `tools/export`.

**Trees** (`oak`, `elm`, `birch`, `pine`, three of each, near shape only; the far ones are as they were) have no `.glb` here, they would weigh 45 MB. They are made again in a minute:

```
blender --background --factory-startup --python tools/sculpt/trees.py -- <work>/trees
ONLY='elm_.*' blender --background --factory-startup --python tools/sculpt/ch1nature.py -- <work>/elm
python tools/sculpt/pieces_glb.py <work>/trees <work>/glb        (and <work>/elm)
engine/Godot_v4.8-stable_win64_console.exe --path game --headless --audio-driver Dummy --script "<root>/tools/art/to_shapes.gd" -- <work>/glb <folder for the .res>
```

**What is new in them (2026-12-28):** bole, limbs and roots are one skin with rounded joints and bark in ridges (`tools/sculpt/timber.py`). The roots run out over the ground and go into it: an oak's end 0.42 m
under it 1.4 m from the bole, so they stay in the earth on a slope of up to about 17 degrees without help (reckoned, not tried in the game); before they ended 0.2 m down. The bole's bark is no longer painted pipes. Corners a tree: oak 117,000 (was 122,000),
elm 146,000 (137,000), birch 32,000 (31,000), spruce 80,000 (77,000). `rug`: rows of horses and stags after the northern weaves; `scarecrow`: a worn felt cap; `bowlStew`: parsnip and purple carrot, no orange ones.

**The small karve's looks (2026-12-28):** `stemCurl`, `stemSnake`, `stemBear`, `railShields` with `railPaintA` and `B`, `sailRopes` with `sailStripesA` and `B` (and Checks, Border, Lozenge), `furlRopes` with `furlA`
and `B`: `tools/sculpt/karve_looks.py`, then `pieces_glb.py` and `to_shapes.gd` as above. What ends in A or B is white: the game gives it its colour. `karveHull`, `stemDragon`, `karveKeel`, `karveRibs`, `karvePole`,
`karveYard`, `karveBrace1` and `-1` are cut out of the browser version's `karve`, `karve_keel`, `karve_ribs` and `karveMast` by `tools/art/karve_parts.gd`, and have no `.glb`.
