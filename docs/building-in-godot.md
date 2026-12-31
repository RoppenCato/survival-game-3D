# Building in Godot: the rules everybody keeps

For whoever works on the game, agents and me alike (Angus, GD, 2026-12-28). Read `CLAUDE.md` first, then this, then your brief.

## Where you work

- You have a **git worktree** of your own, `C:/dev/SG 3D/.claude/worktrees/<you>`, on a branch of your own. Work only there, with full
  paths (a shell call forgets where the last one stood: `cd` in each). Never edit the main folder `C:/dev/SG 3D/game` or another worktree.
- **Edit only the files your brief gives you.** What you need changed in another's file: do without, or leave a note at the end of your report.
  New files of your own are free. `game/data/` is made by `tools/export/`; never edited by hand.
- **`trunk` only goes forward.** Nobody moves it by hand: `sh tools/land.sh` in a worktree, `sh tools/bring.sh` in the main folder (Angus, GD: brings `trunk` to `main` and pushes; a round in which houses were baked goes as one commit: `sh tools/bring_one.sh <file with the message>`). Tests come after the
  landing, never between the merge and the move: what others land in those minutes would fall off.
- Commit often. **`sh tools/land.sh` brings your committed work onto `trunk`**, the branch everybody shares (it merges trunk into yours, reads
  every script, and moves trunk on). Land as soon as a part works, at least at each milestone: the others wait for it. Never land what does
  not run. Never push, never touch `main`, never force anything.
- `C:/dev/SG/...` (the 2D game's folders) and `reference/` are for reading and copying only.
- Commit messages say what changed and why, and end with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Trying it

- `sh tools/check.sh` reads every script (3 s). `sh tools/run.sh ...` runs the game off the screen and silent; the arguments are in the head of
  `game/src/shot.gd`. Pictures go in your scratch folder or `build/` (not in git), as full-size PNG; **look at them** with Read, cropped at full size.
- **Silent and out of the way, always**: Robin sits at this computer and hears and sees what is run. Never start the game without `tools/run.sh`.
- Several games run at once on one graphics card: a frame time you measure is a rough one. Keep each run under a minute.
- Robin's screen is 3440 by 1440: judge pictures at `W=3440 H=1440`.
- Say in your report what was tested and how, and what was not.

## The code

- **One module of the browser version is one Godot script**, the same functions, in snake_case, `static` where the module had no scene of its
  own; the module's state is `static var`; what needs nodes has `static var it`, set in `start`. So everybody knows everybody's functions from
  `reference/browser3d/src/*.js`:

| JS | Godot | JS | Godot | JS | Godot |
| --- | --- | --- | --- | --- | --- |
| play | `Play` | goods | `Goods` | ui | `UI` |
| land, lands | `Land` | things | `Things` | build | `Build` |
| gather | `Gather` | houses | `Houses` | indoors | `Indoors` |
| village | `Village` | folk | `Folk` | ch1 | `Ch1` |
| cave | `Cave` | paint | `Paint` | boat | `Boat` |
| ship | `Ship` | fish | `Fish` | beasts | `Beasts` |
| fight | `Fight` | foes | `Foes` | hero | `Hero` |
| figures, body, strokes, man, paws, fall | `Fig`, `Body`, `Strokes`, `Man`, `Paws`, `Fall` | bits | `Bits` | edge | `Edge` |
| sky, clouds, skylife, wild, waves | `Sky3`, `Clouds`, `SkyLife`, `Wild`, `Waves` | light | `Lights` | sound | `Snd` |

Made here, with no JS of their own: `Fit` (pieces cut to the room there is), `Cooking`, `Pace` (drawn coarser when the card is busy), `UiArena`, `Sling` (the shield on his arm and on his back).

- **The empty frames are there from the start** (`tools/export/frames.js` made them): a function nobody has written yet returns nothing useful, so
  what you write runs before the others are done. Fill in your module; keep the names and the arguments.
- `Main.it` is the scene: `Main.it.hero`, `.cam`, `.view`, `.things`, `.sky`. `Play.S` is everything that is saved, with the same keys as
  the browser version's.
- **Numbers from JSON are floats.** A dictionary's key `1` and `1.0` are two keys: use strings. Index an array with `int()`.
- **Write readable code**: whole names where they help, one thing a line, a short `##` line over a function that is not plain. The browser version's
  long dense lines are not to be copied as a style.
- **GDScript is some thirty times slower than the browser's JavaScript.** Nothing walks over every tree in the world each frame; ask the
  grid (`Things.near`). Work that can wait is spread over frames. What must be done for thousands goes in a shader or a MultiMesh.
- Static state must be set anew in `start()`, so a new game in the same run starts clean.
- Yaw everywhere: he looks along (sin yaw, cos yaw). Metres. y is up, the sea is y = 0.
- `Main.step(dt)` calls each module's `tick`; no module has its own `_process`.

## The look and the tone, in short

Bright, lush Scandinavia in daylight; warm light; ink lines and flat painted colour from our own shaders (`game/shaders/`), no glow, no dark
scenes, **no screen shake**. Real Viking age. Nothing square on the ground. Reward, never punish. `CLAUDE.md` has it all.

## The data of home water (made by `tools/export/home.js`, `shapes.gd`, `pack_home.js`)

- **Shapes:** `game/shapes/<name>.0.res` (near), `.1.res` (further off, where there is one), `.far.res` (a tree far away): Godot's own packed meshes,
  loaded when first wanted. The list is `game/data/home/shapes.json`: `{name: {mat, n, far, box}}`; `mat` is `thing`, `rock`, `tree`, `fir`, `plant` or
  `floor`; `box` is `[[x0, -z1, y0], [x1, -z0, y1]]` (the browser version's order: wide, deep, high). Building pieces are `piece.<kind>.<variant>`, the
  steading as the raid left it `steading.burnt.{hall,hut,home,yard}` and whole `steading.{hall,hut,home,yard}`, Arnor's five gaps `mend.<i>.new` and `.old`, the villages' trodden floors `floor.<land>.<n>`. Colour and sway are in `CUSTOM0`.
- **`game/data/home/things.bin.gz`:** sixteen floats for each standing thing: the three axes, the place, its tint (3), and 1 if hidden from the start (a
  stump under its tree). `home.json.gz`, `things: {name: [first, how many]}` says which are whose; a thing is known as `[name, number]`.
- **`home.json.gz`:** `grow` (what can be gathered: `id, l` land, `k` kind, place, `q` the thing, `alt` what stands there after, `sp`, `r`, `hp`), `solids`
  `[x, z, r, top, bottom, name, number]`, `walls` `[ax, az, bx, bz, thick, top, bottom, fence]`, `rooms`, `mends`, `marks`, `benches`, `tables`, `beds`,
  `chests`, `fire`, the villages (`v_doors, v_fires, v_seats, v_beds, v_places, v_boats, v_wells, v_plots, v_things`), `slabs` (floors to stand on),
  `lamps, shafts, smokes`, `lands`, `pieces` (the rules of the building pieces), `mouth` (the cave's). Read it with `Data.home()`.
- **`items.json.gz`:** ITEM, RECIPES, CHAIN, SWAPS, LESSONS, KARVE, CUTS as they were. The menus' pictures: `game/ui/icon/<item>.png`, `game/ui/frame/*.png`.
- To look again into the browser version: `sh tools/export/browser.sh` once (5 s; it takes it from the 2D project's branch `3d-island` into `C:/dev/SG 3D/build/browser3d`, where all the scripts
  here read it; the 2D project's own folder is on `main` since 2026-12-28, and nobody switches it), `node tools/export/build.js build/x3.html` (4 s), then
  `PAGE="C:/dev/SG 3D/build/x3.html" T=60 node tools/export/page.js <out dir> <your script.js> "at=0,0&clock=11"` runs your script in its page with every
  module under `X3.<module>`; `await SAVE(name, data)` writes a file, `await SNAP(name)` a picture. More data for your own module: an exporter of your own beside these.

## Who calls whom (settled 2026-12-28, mine; keep to these names)

- **The start screen:** `Main` opens it with `UI.open("title")`; "go on" calls `Main.it.set_out()`, another place `load_game(slot)`, a new one `new_game(slot, name, chapter)`.
  The last two set the scene up anew and go straight into play. `set_out()` also does the first waking by the wreck and calls `UI.keys` once.
- **`Main.it`** (`main.gd`, Angus, GD): `hero, view, cam, things, sky, sea, bits, edge, snd, smith` (Arnor), **`hands`**: what the player's hands do, the
  browser version's `I`: `hands.k` (`{"w","s","a","d","shift"}`: 0.0 or 1.0), `lmb`, `rmb`, `jump` (set by the key, cleared by the hero), `sneak_on`,
  `walk_on`, `auto`, `aim` (the bow is up), `build` (building is on), `wind` (he has breath to run). **The hero and the fight read `hands`, never the
  keyboard itself**; `Main` fills it, and tests do. `Main.busy()` is true while a panel or a fade is over the picture.
- **`Hero`** (Keith): `p, v, yaw, drawn, ground, swim, speed, shove`, `fixed` (null, or `{x, y, z, yaw, tilt, clip, lie}` when he sits, lies or rows), `down`,
  `heavy` (he carries something big), `one` (the act under way, `{}` if none), `dash`; `act(clip, o)` with the browser version's keys (`from, to, dur, hit, on: Callable, root, soft,
  track, k, slow, body, chest, stay`); `give(where, model)` for "R", "L", "arm", "back", "hip", "shieldBack", "quiverHip" (`null` empties), `in_hand` (what is where), `dress(wear)` with
  `{tunic, trousers, shoes, hood, cloak}` item ids, `wear`, `torch_on`. His health and breath are `Play.S.hp`, `Play.S.st`.
- **`Fight`** (Ross): as `fight.js`, with `pause`, `press(on)`, `guard(on)`, `dash()`, `let_go()`, `struck(d, b, a)`, `carrying()`, `body()`, `take_up(b)`, `set_down()`, `on_table()`, `lay(t)`, `butcher(t)`,
  `hand_over()`, `hunted()`, `calm(all)`. What the axe and the pick strike is `Gather.before(hero, yaw, tool)` and `Gather.strike(o, tool, hero, k)`: he turns and steps to what `before` gives, and
  **holding the button goes on chopping**. `Gather.strike` sets `Fight.hold(seconds)` itself.
- **`Play`** (Angus, GD): as `play.js`, snake_case; `Play.later(seconds, callable)` instead of a timer of your own; `Play.tire(n)`, `Play.hurt()`, `Play.die()`, `Play.did(what)` marks a moment for the quests.
- Data dictionaries keep the browser version's keys (`S.slots[i] = {it, n}`, `ITEM[it].food`, `KIND[k].c`). A function that found nothing returns `null`.
