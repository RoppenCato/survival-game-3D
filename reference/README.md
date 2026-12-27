# For looking up only

Nothing in this folder is part of the 3D game, and nothing in `game/` may load from it. It is the code of the two versions before
this one, copied on 2026-12-27 from `C:\dev\SG\Game Developer`, branch `3d-island`, commit `db773de8`.

| Folder | What | Read first |
| --- | --- | --- |
| `2d/` | The 2D game's `src/`, `templates/` (the game page is `templates/game.html`), `tests/` | `docs/state-2d/<system>.md`, then search here for the function |
| `browser3d/` | The browser 3D version (three.js): `src/`, `tools/` (with the Blender builders in `tools/sculpt/`), the small data files | its `README.md` |

**Left out:** the big data (`3d/data/*.bin`, `viewer.out.js`), the models (`3d/models`, `.glb`), the trailer, `node_modules`, the 2D
game's `assets/` and `dist/`. **The running originals are in `C:\dev\SG\Game Developer`**: the 2D game on `main`
(`dist/index.html`), the browser 3D game on `3d-island` (`dist/island3d.html`). A path such as `src/combat.js` or
`templates/game.html` in the docs means the file here under `2d/`; `3d/src/...` means `browser3d/src/...`.

Do not change files here: they are a record.
