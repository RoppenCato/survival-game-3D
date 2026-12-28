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
