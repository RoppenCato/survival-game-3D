# Handover: for a new chat in this folder

Written 2026-12-27, brought up to date 2026-12-28 by Clive, GD, from the chat in `C:\dev\SG\Game Developer`. You are Clive, GD here too.

## Read, in this order

1. `CLAUDE.md`: the design, Robin's decisions, how to work.
2. `docs/next-up.md`: where things stand now, and what waits.
3. `docs/chapters.md`, its end first ("Where each item stands in 3D").
4. `docs/decisions.md`: those marked T are this project's.
5. Before a system: its file in `docs/state-2d/`, then `reference/browser3d/README.md` for how 3D did it.

## How it came to this

- **The 2D game** was built from October to the end of November 2026: chapter 0 done, chapter 1 played through, raids and towns in
  test scenes, the south's town and the north begun.
- **2026-12-26 and 27, a 3D version in the browser** (three.js, branch `3d-island`): chapters 0 and 1, an arena, trolls, the cave, sky and weather. Robin finds
  it "amazing. But a lot needs fixing".
- **It was "so laggy nothing even happens" for Robin once:** Chrome, open for 16 days, had lost the graphics card and drew with the
  processor. A fresh window ran at 107 to 141 frames a second. A start screen warning was added.
- **2026-12-27: Robin asked to split 3D off, then whether Godot would be better.** My advice was yes, tried on one small piece first,
  and Robin said go. Reasons for Godot: a real program, ready-made physics, directional sound, animation blending and way-finding,
  text files I can read and write, no royalties. Costs: the code is written again, the look matched again, very big worlds need loading in
  pieces.
- **2026-12-28: the piece was built and Robin chose Godot** ("Lets continue with Godot"). At 3440 by 1440 it runs at 104 to 146
  frames a second with no frame over 11 ms. How it is built and tested: `CLAUDE.md`, "Commands and how it is built".

## Where things are

| What | Where |
| --- | --- |
| The 2D game | `C:\dev\SG\Game Developer`, branch `main` |
| The browser 3D game, whole, with models and data | the branch `3d-island` of the same project, no longer in the folder itself (since 2026-12-28); `sh tools/export/browser.sh` lays it ready in `build/browser3d` here |
| Colin, AD | `C:\dev\SG\Art Director` (the Blender sources of the people and beasts are in its `work\`) |
| Alistair, LD | `C:\dev\SG\Lore Director` |
| Derek, SD | `C:\dev\SG\Sound Director` |
| ffmpeg | `C:\dev\ffmpeg` |
| Blender | started as `blender -b --factory-startup -P <script>` (see the browser version's README) |

The studios serve both games. They are reached with SendMessage; their sessions are named after their role. They have not been
told of the move yet.

## What carries over

The design, the lore, the sounds, the Blender models and their builders (`reference/browser3d/tools/sculpt/`), the numbers for
movement, building, fighting, trees and water (the browser README). The code does not.

## The old chat's memory

Its memory files are copied to `C:\Users\Robin\.claude\projects\C--dev-SG-3D\memory\`, so a chat opened in `C:\dev\SG 3D` has them.
Those about the 2D canvas say so.
