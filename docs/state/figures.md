# The figures: people, beasts and the hero

Owner: Keith (builder). How the browser version did it: `reference/browser3d/README.md` ("How he moves", "How the others move").

## How it is built, and why

- **The models** are Murray, AD's `.glb` in `game/models/` (hero, people, arnor, wardrobe, deer, boar, wolf, bear, cow, sheep, goat, hen). Godot brings
  them in through a script of ours, `game/models/import.gd` (named in each `.glb.import`): a changed `.glb` is brought in again by itself with
  `sh tools/check.sh`. It lays the bones in one order (legs first, then the body), turns every movement into finished poses thirty a
  second, keeps the painted colours at their full depth and makes simpler shapes for the distance. All twelve load in about 0.3 s.
- **The mixing is ours, not Godot's `AnimationTree`.** The browser version's life is in what is laid over the movements (the body that aims while the
  legs walk, the feet on the slope, hands led along a stroke); those layers need clean poses in numbers every frame, and reading a pose out of a
  mixer, changing it and giving it back costs more than mixing it here.
- **One material for all** (`game/shaders/figure.gdshader`): the dye of a piece of clothing and the pale blink of a blow are per mesh (`tint`, `flash`).

## Using a figure (`game/src/fig.gd`)

```gdscript
var f := Fig.person({"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"],
	"tint": {"tunicA": Color("7a3b2a")}, "arms": {"R": "ironSword", "arm": "roundShield_3"}, "tall": 1.02})
var w := Fig.beast("wolf")
add_child(w)
w.position = ...; w.rotation.y = yaw       # nose and toes along +z: rotation.y is the yaw everybody uses
w.play("run", 1.2)                         # movement, speed, seconds it takes to go over (0.15)
w.play_at("windup", 0.6)                   # or held at a place in it, 0 to 1
w.tick(dt)                                 # once a frame; nothing moves by itself
w.flash(0.24)                              # the pale blink of a blow; 0 takes it away
w.bone("head")                             # where a bone is in the world, a Transform3D
f.hold("R", "stoneAxe"); f.hold("R", "")   # "R", "L", "arm" (shield), "back", "shieldBack", "hip", "quiverHip"; a name of the world's models or a node of yours
w.clips(); w.has_clip("howl"); w.span("howl")
w.die(from, force)
```

What a figure out of sight costs is almost nothing: its movements go on, its bones do not.

## Looking at them

`sh tools/figs.sh figs="wolf run; bear attack; man walk" out=C:/folder n=8 views=side,front,eye` gives a sheet for each: moments along the
movement's time across, views down. `figs=list` names every figure, movement and piece of clothing; `game/src/lookfig.gd` tells the rest
(`go=1.4` walks him over a striped ground: do the feet slide; `hold=ironSword,roundShield_3`; `man:mail,helm,trousers,boots,fists`).

## The hero (`game/src/hero.gd`)

He reads `Main.it.hands` and does the moving; what he strikes is `src/fight.gd`'s. The files round him: `body.gd` (the body laid over the movements), `strokes.gd`
(stands and strokes as poses), `hang.gd` (braids, capes).

**What others set, before `hero.tick(dt)`, anew each frame** (as `fight.js` did; `src/stance.gd` does it now):

| Field | What |
| --- | --- |
| `facing` | he keeps his face where the player looks (guard, draw, a blow wound up); the browser's `I.face` |
| `at` | the way he turns to instead (a yaw), or `null`; the browser's `I.at` |
| `turn_to` | the way he turns while an act goes on, or `null` |
| `stance` | a pose held: `Strokes.POSE.wall`, `.blade`, `.fists`, `.spear`, `.ready`, `.readyBare`, `.wind`, `.windSpear`, `.crouch`; `Strokes.without(pose, "L")` leaves a hand free; `Strokes.archer(hero.bow_q)`; `null` |
| `reach` | `{"R": null or hand, "L": ...}`: a hand led somewhere: `{p, y, x, e: Vector3, k, m, w: true (they are the world's), haft, bob, sway, cap, out}`, as in `fight.js` but with `Vector3`. y: where the thing in it points, x: its edge, e: where the elbow points. No `p`: it only turns |
| `hold` | `{}` or `{name, rate, at, full, k}`: a movement his body stays in (`carry`, `bow_draw`) |
| `twist`, `pitch` | the chest turned and bent back for a blow, in radians |
| `look`, `alert` | what he looks at (`Vector3` or `null`); something near means him harm |
| `heavy`, `strong` | he carries something big; it does not slow him |

**What others call and read:** `act(name, {track: Strokes.TRACK.cut1, dur, hit, on, done, blow, face, slow, root, kin, ...})` (without `track` the movement of that name plays its stretch `from` to
`to`); `one` (`{}` when he does nothing); `want_dash = true`, `dash` (`{}` when none); `step = {x, z, t}`; `shove = Vector3`; `body.knock(x, z, k)`; `fig.flash(0.24)`; `down`; `fixed = {x, y, z, yaw, clip, tilt,
roll, rate, at, lie}` or `null`; `give(where, model)`, `in_hand`, `held` (the node), `dress(wear)`, `fist` + `fists()`, `torch_on`; `place(p, yaw)` sets him down elsewhere; `floor_at(x, z)`;
`fig.place("R").global_transform` where his fist is; `p, v, yaw, drawn, ground, swim, wet, speed, clip`.

## The other people (`game/src/man.gd`, tables in `game/src/ways.gd`)

Every person but the hero moves through `Man`: feet that stand and step, a chest that turns, a head that looks, hands led to a place, strokes along the hero's own kind of tracks.
The figure is then `top_level`: `Man` sets where it is; the node it hangs on only decides whether it is seen.

| Call | For | What it needs |
| --- | --- | --- |
| `Man.fighter(b, dt, hero, floor)` | `foe.gd`: a man with a weapon | `b.fig, p (or position), yaw, v, sv, d, alive, held, K {arms, shoots}, a, st, t, wt, up, gave, one, calm()`; it picks stand, wind-up, stroke, guard, reel, rest, death, the drawn bow with its string |
| `Man.worker(q, dt, hero, o)` | `folk.gd`, `smith.gd`: one of the village | `q.fig, x, y, z, yaw, role`; `o`: `v`; `work` (`Ways.DO`: weave, haul, hang, fork, weed, mend, grind, cut, split, knock) and `hit` (called as the stroke lands); `hammer`; `sit` with `rate`; `talk` "says" or "hears"; `who` (a place he looks at); `load` "basket", "firewood", "bucket" while he goes, `held` though he stands; `clip` (a movement: "eat", "bless", "tend", "greet") with `rate`; `floor` (a `Callable`, x and z to height); `far` |
| `Man.of(fig)` then `ask()`, fields, `tick(dt)` | anything else | the head of the file says how |
| `Man.way_off(fig.man)` | one put away and brought back | he stands as he should at once |

A foot's pace and the place in the step are read out of the movements once for each file, so feet do not slide at any speed, and walk, jog and run share one clock.
Beyond 38 m he goes by his movements alone; out of sight nothing is worked out. Twelve men near him: 1.5 ms a frame; far off 0.3; out of sight 0.2 (2026-12-28).

Sheets of it: `W=1600 H=460 sh tools/run.sh bot=people_moves out=C:/folder only=fight` (or `folk`, `cost`).
