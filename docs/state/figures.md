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
(stands and strokes as poses), `hang.gd` (braids, capes), `trial.gd` (the trial piece's fight, which goes when `Fight` stands).

**What others set, before `hero.tick(dt)`, anew each frame** (as `fight.js` did; `trial.gd`, `before`, is a small working example):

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
