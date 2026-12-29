# Traps on the way from 2D and from the browser to Godot, and how this game stands

Looked through on 2026-12-28 (task B6). First what is known to go wrong, then what we do about it. All mine. **To do** marks what is not in place yet.

## Seen by the player

| Trap | What we do |
| --- | --- |
| **A hitch the first time something is drawn** (its pipeline is made then). Godot 4.8 makes a general one ahead for what stands in the scene, not for what code makes later | Every material is made at the start, and Godot 4.8 makes the general pipelines as shapes are loaded. Measured in real time at 3440 by 1440 on 2026-12-28: the first blow at a tree 8 ms, the first fall 9 ms, the first foe 18 ms at worst, so nothing is drawn ahead. Measure again with `hands=1` when a new kind of material comes |
| **Reach and distance are hard to read in 3D**: a blow that would land in 2D misses by a hand | He turns and glides in to what he strikes (`Gather.before` picks 2 m beyond his arm; `Fight` does the same with foes). Attackers show the wind-up. Shadows under everything |
| **The eye goes through walls, trees and the ground** | `view.gd` draws in and looks for the ground; what stands between thins out (`FADE`). In houses and the cave it comes close |
| **The eye shakes when it follows a body moved by the physics clock** | The hero is moved in `_process`, like the eye, with no physics body at all; physics interpolation is off. Mouse look uses `screen_relative`, so it is the same at every window size |
| **Time slowed for a hit slows the menus, the sound and the eye too** (`Engine.time_scale`) | Never used. `Main` gives the deeds a small step and the eye, the panels and the sparks the real one |
| **A prompt over a thing behind him shows up before him** | `Camera3D.is_position_behind` before anything is placed over a thing in the world |
| **Things blink in and out at the edge of a distance** | The near and far shape swap where they look alike; leaves and grass thin out softly (shader), not by Godot's fade, which costs a second drawing |
| **Everything stands level on a slope** (roots in the air, half a stone hanging) | The foot of every tree, stump, stone and plant follows the ground in the shader (`foot`, Norm, 2026-12-28) |
| **A plant pushed corner by corner looks as if it is scaled** | Each leaf moves whole and the plant bends from its foot (`Brush`, Norm, 2026-12-28) |
| **Letters made for 1080 are tiny at 3440 by 1440** | The interface is laid out by the window's height; tried at 1600 by 900 and 3440 by 1440 |
| **One sound for every blow** is heard as a machine | Each blow a few takes, pitch and loudness a little different each time (Doug, SD) |

## In the code

| Trap | What we do |
| --- | --- |
| **GDScript is some thirty times slower than the browser's JavaScript** | Nothing goes through all 48,000 things each frame: grids of 4 or 5 m (`Things.near`, `Gather.around`), and the picture's work in shaders |
| **A `static var` made out of another script's `static var` is empty when the two know each other in a ring** (`Ways.TWIN` out of `Strokes.TRACK`, 2026-12-29): which is read first changes when somebody adds a script, so it can break after a change in quite another file | Looked up at first use (`Ways.does`, or in its `get`), never at load; or make the table as the game begins (`Fight.table()`, called first in `Main._ready`) |
| **`static var` lives on when the scene is set up anew** (a new game, another save) | Every module sets its own back in `start()` |
| **Numbers read from JSON are all floats**: `{4.0: ...}` is not `{4: ...}`, and an index of 3.0 faults | `int()` where a number is a name or an index; saves are written with `var_to_str`, which keeps the kinds |
| **A lambda takes a copy of a plain number** and cannot change it outside | What a lambda changes is in a dictionary |
| **`Callable` on something that was freed** faults a second later | Waiting is done by `Play.later`, in the game's own time, and is dropped with the game |
| **`queue_free` in the middle of going through a list** | Lists are gone through backwards, or over a copy |
| **Things made straight on the RenderingServer are never freed** | `Things` frees its own when it leaves the tree |
| **`PROJECTION_MATRIX[1][1]` is negative in a shader** (the picture is upside down on Vulkan): a least thickness "so many points of the picture" reckoned with it is a negative number, and `max()` never takes it. The lightning was a wire for a day | `abs(PROJECTION_MATRIX[1][1])` (`bolt.gdshader`; `trail.gdshader` still has it without) |
| **See-through materials are neither sorted well nor drawn many at once** | Leaves are cut out, never see-through; see-through are only the sea, rings, mist and marks |
| **A save written while the game falls over is half a save** | Written beside and moved over (`Play.save`) |
| **`Input` keeps a key down when the window loses the keyboard** | `Hands.drop()` when it does |
| **`fract(sin(dot(i, ...)) * 43758.5)` gives another number for the same square from its neighbour's side** once `i` is some hundreds (the card adds and multiplies in another order): cobbles, ice and foam that look at the squares round them were torn along straight lines | `lots(i)` in `common.gdshaderinc`, in whole numbers |
| **Line ends and import files differ between worktrees** | `.gitattributes`; the import settings are committed, `.godot/` is not |

## What was read

- [Reducing stutter from pipeline compilations](https://docs.godotengine.org/en/4.8/tutorials/performance/pipeline_compilations.html) and [Optimizing 3D performance](https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html), Godot's own pages
- [Advanced physics interpolation](https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/advanced_physics_interpolation.html): the eye of a third-person game is better moved by hand
- [2D vs 3D](https://cxong.github.io/2022/12/2d-vs-3d): what each view hides
