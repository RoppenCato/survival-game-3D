# Building in Godot: the rules everybody keeps

For whoever works on the game, agents and me alike (Angus, GD, 2026-12-28). Read `CLAUDE.md` first, then this, then your brief.

## Where you work

- You have a **git worktree** of your own, `C:/dev/SG 3D/.claude/worktrees/<you>`, on a branch of your own. Work only there, with full
  paths (a shell call forgets where the last one stood: `cd` in each). Never edit the main folder `C:/dev/SG 3D/game` or another worktree.
- **Edit only the files your brief gives you.** What you need changed in another's file: do without, or leave a note at the end of your report.
  New files of your own are free. `game/data/` is made by `tools/export/`; never edited by hand.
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
