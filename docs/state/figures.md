# The figures: people, beasts and the hero

Owner: Keith (builder). How the browser version did it: `reference/browser3d/README.md` ("How he moves", "How the others move").

## How it is built, and why

- **The models** are Murray, AD's `.glb` in `game/models/` (hero, people, arnor, wardrobe, armoury, deer, boar, wolf, bear, cow, sheep, goat, hen). Godot brings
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
w.die(from, force, going)                  # where the blow came from, how hard (1: a common one), how fast it went over the ground
```

What a figure out of sight costs is almost nothing: its movements go on, its bones do not.

## Looking at them

`sh tools/figs.sh figs="wolf run; bear attack; man walk" out=C:/folder n=8 views=side,front,eye` gives a sheet for each: moments along the
movement's time across, views down. `figs=list` names every figure, movement and piece of clothing; `game/src/lookfig.gd` tells the rest
(`go=1.4` walks him over a striped ground: do the feet slide; `hold=ironSword,roundShield_3`; `man:mail,helm,trousers,boots,fists`).

## The hero (`game/src/hero.gd`)

He reads `Main.it.hands` and does the moving; what he strikes is `src/fight.gd`'s. The files round him: `body.gd` (the body laid over the movements), `strokes.gd`
(stands and strokes as poses), `hang.gd` (braids, capes; a hood that is up tucks his hair away).

**A cloak of wool** (`cloak`, `cloak_trim`: Hallveig, Old Aslak, Eadric, a ship's captain) hangs on the same nine bones as the hero's capes, `capeL1` to `capeR3`. `Man._cloak` lets `Hang.swing_cape`
carry it within `CLOAK`, 25 m of the eye; further off it stands as it was made. What `Man` sets for it: `weight` 0.6 (it goes with him and falls straight, the hero's fur, 0, flies after), `between`
(also the cloth half way to the next chain, and its edge 6 cm beyond the last, is held off his limbs, and there is a post from knee to knee for the skirt), `sleeve` 0.045 (thicker arms). His arms swing 0.3
of the usual as he walks (`_quiet_arms`). As he sits, `seat` is the very log he is on (`Village.seats`) and the cloth falls over its back edge. In bed the cloak is taken off (mine).
It costs 0.2 ms each time, so above 90 frames a second it is reckoned every other frame: about 0.1 ms for each cloaked person near the eye.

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
| `heavy` | he carries something big and goes at 5.2 m/s at the most; with the rune Bear strength, and with a beast of a kind he has cut up twenty-five of (`Fight.light`), it does not slow him |

**What others call and read:** `act(name, {track: Strokes.TRACK.cut1, dur, hit, on, done, blow, face, slow, root, kin, ...})` (without `track` the movement of that name plays its stretch `from` to
`to`); `one` (`{}` when he does nothing); `want_dash = true`, `dash` (`{}` when none); `step = {x, z, t}`; `shove = Vector3`; `body.knock(x, z, k)`; `fig.flash(0.24)`; `down`; `fixed = {x, y, z, yaw, clip, tilt,
roll, rate, at, lie}` or `null`; `give(where, model)`, `in_hand`, `held` (the node), `dress(wear)`, `fist` + `fists()`, `torch_on`; `place(p, yaw)` sets him down elsewhere; `floor_at(x, z)`;
`fig.place("R").global_transform` where his fist is; `p, v, yaw, drawn, ground, swim, wet, speed, clip`.

- **The blows with a blade are made with the whole body** (Robin, 2026-12-28: "shouldnt he be swinging more with his body and doing it more naturallyt? Now it kinda looks like he is waving a wand").
  `Strokes.whole(o)` makes a track out of lines of its own for each part of him (`h` hips, `hr` their turn, `c` chest, `fL fR` feet, `R` the hand **from his chest**, turning with it, and the blade's way,
  `L` the shield, `B` the left hand when it is empty and the way of its elbow), so that they need not come at the same time. The order, measured: hips quickest 50 ms before the mark (the third 107), chest 18 to 57, hand 20 to 57, the point
  last, 2 to 40. The blade trails the hand by 30 to 70 degrees, then whips past it. Before this all of it peaked in one frame, and the arm was out straight.
  The three light ones: `CUT1` from over the right shoulder down to low left; `CUT2` begins there and rises across the breast to high right; `CUT3` begins there, goes over his head with a long step and ends low
  right. `HEAVY` goes from back over his right shoulder down through the mark and out low on the left, `CLUB` (axe, cudgel) comes short from beside the ear. They land when they did (`hit` and the lengths in `fight.gd` are untouched).
  **With a shield on his arm** (Robin, 2026-12-29: "The left arm is acting weird when fighting with a shield") the shield is his shoulder's: one place from his chest (`HELD`; `DRAWN` as the blade comes round before
  it), the elbow bent and behind it, and it goes round as he does: before him while he winds up, by his left side when the blow has gone by. `_armed` stops his chest sooner after the blow (0.62 of the turn), and the
  blade with it. In every stroke the elbow is between 66 and 113 degrees, and the shield moves 4 to 10 cm in a sixtieth by his chest at the quickest (13 as the second cut comes after a pause); the blade comes no
  further in over its rim than 4 cm, for two sixtieths of that cut. Before this the arm was sent behind him, all but straight (168), 37 cm in one sixtieth.
- **The free arm fights too** (Robin, 2026-12-29: "His left arm is just hanging dead when attacking. That also looks weird"; Built, not Checked). Its lines were there and never played: the track without a shield said it was one hand's, and the body let the left hand go. Now (`Track.bare`, `free`):
  - **each blow has its own** (mine): as he winds up for a cut the hand is up before his breast, and it is thrown back and out to his left as the blade comes round; over the head it is high before him and is pulled down to his side; at a stab it reaches at the mark and is drawn in; axe and club the same, shorter; the heavy blow
    wider; in a throw it points at the mark. It comes down without a jump into the stand or the run.
  - **Its place is said from his chest and goes with it** (`A.rode`, `loose` in `Body._arm`), as does the torch when he has one there: that arm goes 0.55 as far, the flame up (`Stance._brand_aside`). An elbow's way must lie well across the arm (50 degrees or more), or the elbow flips from one side to the other; bent forward as he is, "back" from his chest is up.
  - Measured (`bot=free_hand`, all light and heavy blows, leaps and throws, standing, running, sprinting): the hand goes 0.16 m or more about his chest in each (it hung at his thigh), is never nearer the middle of his trunk than 0.15 m, the elbow between 35 and 150 degrees, the quickest sixtieth 7 cm, 9 with a torch.
  - **The other men who have no shield** (the farmer with his cudgel, and whoever has lost his) have it too, and stand with that hand before them (`Ways.bare`); their thrust has one of its own.
- **On the move** the legs run on, and he still turns his hips (72 in a hundred), sinks (55) and takes a step a third longer (`Body.wr`). At something low he bends, less into a blow that comes down by itself
  (`BENDS` in `stance.gd`), or the point went into the ground.
- **The other men strike with the same tracks** (`ways.gd`; the berserk's left hand is the right one turned round). Their blade meets his chest on the frame that counts in 20 of 22 blows; in the two others, begun far off, one frame before.
- **What he carries over his shoulders** he holds by the shanks (`_by_the_legs`); where his hands are is said by the beast (`Borne.hands()`), see "The beast on his shoulders" below.
- **The torch** burns in the hand that has it: the right by itself, the shield's hand beside a weapon, with the shield on his back (Robin, 2026-10-29). On guard with bare hands it is held out from
  his face, and the bash is a thrust of the torch (`Strokes.TRACK.brand`; `act()` puts it in place of the shoulder). Its light on a body has a soft ceiling and goes further round than on
  a wall (`light()` in `figure.gdshader`), or he would burn white on one side and be black on the other.
- **The shield is carried by a strong bent arm** (Robin, 2026-12-29: the arm is "moving too much when walking/running. Makes the arm look like jelly"; and the day before: "The shield looks weird when you run, cause its
  completely still while the character moves"). Its places (`Stance.SIDE`, `SIDEW`, `SIDERUN`, `SIDELOW`, with `c` in the reach) are said from his chest and go with it, bobbing and turning; the arm itself hardly moves:
  the elbow 78 to 85 degrees at a run and in the sprint (it was 64 to 104), 93 to 95 as he walks, the hand within 5 cm of its place by his chest. `Body._weigh` gives the rest: a fifth of his bobbing is not followed
  (`HEFT`), a tenth of a free arm's swing is left (`SHARE`), it gives a little as he starts, stops and lands, and its spring never swings past. `laden` says how much: 1 as he goes about, 1.15 in the sprint, 0.55 on
  guard or with a foe near; 0.7 for the other men before a foe. A blow that gets through draws it in before his breast (`SIDEHURT`). The numbers are mine. `bot=postures only=arm` measures it.
- **The shield snaps into place when the right button is pressed** (Robin, 2026-12-28: "it would feel nice if the shield kinda snaps in place when pressing mouse2, like at the last 0.3 sec"). `Body._snap`: it is on its way at
  once, but two thirds of the way are kept for the last 0.05 s; home after 0.15 s (`LOCK`) it stops dead, goes 5 cm on past its place the way it came and is still after 0.17 more (`RINGS`), and his knees feel it.
  By the rules it is up from the button on, and a blow that comes meanwhile is met where it is met. Before this it was there in three frames and eased to a stop. As it locks `Snd.say("shieldup")` is asked for (Robin, the same day: "Yes, a sound"), not on a
  tap too short for it and not when a blow is caught on the way; the sound is Doug, SD's (`sound.md`). The numbers are mine.
- **The hand sits on the end of the forearm as a hand can** (Robin, 2026-12-28: "it looks weird with his hand when holding a weapon/tool. It bends weird"). Until then the thing he held was turned as asked and the hand with it:
  87 degrees askew at a run, right round (178) in a cut. Now `Body._arm` asks `_elbow` for the elbow at which the hand sits best (thirteen places round the line from shoulder to wrist, weighed together, so it never jumps),
  and `_wrist` bends the hand no further than 50 degrees over or under, 28 to the thumb, 40 to the little finger; the forearm turns 80. A haft keeps the way it points and may roll in the hand, a shield keeps its face and may turn in its
  own plane, and up to 18 degrees a haft slips in the fist (`slip`, laid on by `Fig.hang`). **An empty hand with nothing said of how it is turned lies as its forearm does**: leave `y` and `x` out of the pose.
- **What he holds lies in the hollow of the fist** (`Fig._hands`), and slants across the palm: with a straight wrist it stands 70 degrees to the forearm. It lay 1.6 cm out at the finger ends, and the left hand's 20 degrees off.
- **Carried at a run** (`Stance.HIGH`, `UPRUN`, `Ways.RUN`): the hand is before the hip with the thing forward, its place said from his chest (`cp` in a reach), and has 0.6 of the arm's swing, a spear 0.35 (`with`), the elbow beside him and not behind. Walking (`LOW`) the arm swings and only the wrist is told. Sneaking, the shield
  is low before him (`SIDELOW`).
- **The blow gathered while the button is held** (Robin, 2026-12-28: "It looks weird when charging an attack with a sword"; and again the day after, with a picture: "Looks really weird"): the swordsman's guard over the right
  shoulder. His hand is beside his brow, the elbow out from the shoulder at its height, the blade back over the shoulder and up behind him, so the wrist is all but straight (the haft 64 degrees to the forearm; it was 22, folded
  back); the chest is turned from the mark, the weight on the back foot, the shield or the empty hand toward the foe. It reads from behind whether he looks up or down, and is held so whichever way he goes (the hand 2 cm up and
  down). The great weapons the same with both hands (`Greats._great_heavy`). The blow flows out of it, the elbow first. The spear is drawn back beside the ribs, the left hand round the shaft, or the shield before him
  (`windSpearArm`).
- **Bent under the cave's low roofs** (Robin, 2026-12-29: "The left arm/shield acts weird in caves when crawling"): the shield goes on his back once he has gone bent for 0.18 s (`Hero.CREEPS`) and lies along it, so both hands are free;
  the torch is held forth in the left. With a foe near or the right button down it comes to his arm at once, tight by his side with the forearm level (`Stance.SIDESTOOP`). Spear and great weapons are carried level and low. What he
  does standing elsewhere (guard, wind up, strike, aim) he does from his knees there, 0.24 m lower (`_ducks`), so his head stays under the rock. `bot=postures only=stoop` finds such a place and looks. Pictures of all this: `docs/pictures/2026-12-29/`
  (`charge`, `shield-arm-going`, `shield-arm-striking`, `bow-drawn`, `bent-in-the-cave`, the last lit up for the eye).
- **With the shield on his arm the axe and the pick are one hand's** (Robin, 2026-12-28: "When wielding axe with shield it should be in one hand. Now it seems like its twohanded until you attack in combat"): `chop_one`, `mine_one`,
  put in by `Hero.act`; they land when the two-handed ones do, and the shield stays by his side. **This replaces the shield on his back while he fells** (the same day, earlier). Without a shield he fells with both hands and
  fights with one (mine: a tree is work, a foe is not).
- **While he hammers the shield is on his back**, for he needs both hands, **and as he goes bent under the cave's low roofs** (Robin, 2026-12-29: "The left arm/shield acts weird in caves when crawling"): over his left shoulder in 0.24 s (`Sling`, `Hero._stow`), home in 0.13 s when he guards or a foe is near, else 0.30, half a second after the last blow. The quiver
  goes to his hip meanwhile. The rules do not know of it: `in_hand.arm` stays, a blow is caught as ever; `bears()` asks whether it is on his arm to look at. Under it his braids lie still, a cloak only swings below the rim, and
  his elbows swing less. What is in `SLUNG` is a child of the figure, moved by the sling, and not in `held`.
- **The blows out of a leap** (`game/src/blows.gd`; Robin, 2026-12-28: "Axe and club should do some slam. Sword should do a cool stabbing from the air animation (like in Troy with Brad Pitt)"): `leapStab`, `leapSpear`, `leapSlam`, `leapGreat`,
  taken by name in `Fight._from_above`. Each is up in its pose at 0.35 of its length and held there while he falls, however long that is; it lands at 0.50, with his feet; then he stands up out of a deep lunge. The sword goes up beside his
  head with the point at whom he comes down on, elbow high, and is driven in with the arm straight. The axe, club and pick hang behind his neck, his back arched, and the head comes down on the ground 1.15 m before him, where the dust is.
  While he is in the air, and until 0.72, his legs are the blow's (`P.free`), running too.
- **The throws** (`throwSpear`, `throwAxe`): the same stroke is the aim (`Strokes.AIM` holds its first moment while the right button is down, the shield before him or the empty hand out toward the mark) and the throw. The spear lies beside his ear and leaves
  over the shoulder; the axe he throws squarer to the mark, the elbow pointing at it. The hand opens at 0.42 (`open` in `whole`) and is empty (`Hero._empty`) until 0.86, when he has the next one from his belt. He tilts up and down with the eye.
- **The great weapons, in both hands** (`game/src/greats.gd`; Robin, 2026-12-28; the arena's only): the Dane axe and the maul strike `great1`, `great2`, `greatLast`, `greatHeavy`, the long sword `long1`, `long2`, `longLast`, `longHeavy`;
  its stab out of a leap is `leapLong`, put in by `Hero.act` where a sword has `leapStab`. The hips go first and what is heavy at the end comes last and carries him round; the second blow begins where the first left it. A great blow gathered is
  the first moment of the heavy one (`Greats.wind`), so nothing jumps when it is let go. Going about he has it over his right shoulder in one hand, running and sneaking across him in both; on guard the haft or the blade is across before him, both hands wide on it.
- **The left hand lies on the haft exactly** (`shared` in `Body._arm`): its fist closes round the haft as its own forearm comes, tried five times over a frame because hand and forearm hang on each other. Before that it came up to 16 cm off while
  the hands went over the shoulder; now 2.3 cm at the most, in the leap. The spear and the felling axe have it too.
- **The bow drawn on the move** (Robin, 2026-12-29: "it should have the same animation as standing still, just leaning slightly. Right now it bends weird"): his hips had turned 45 degrees under his chest as he set off, and the waist took the
  twist. Now the hips stay side on (`Hero.SIDE_ON`, 72 degrees; standing 91) and the legs go every way from there: the stride turns by up to 72 degrees under them, the feet and knees by less than half of that (`Body.toes`), one foot passing before the
  other (`apart`), the hips gliding (`level`). He leans 5 degrees the way he goes (`tip`), the lower back most.
  **Whatever he wears and carries** (2026-12-30; Robin: "he's now changing weird when moving and aiming, he should be pulling the same when moving"): the shield that hangs on his back while the bow is out quiets his arms as he walks (`Man.quiet`, his elbows would go through it), and it
  quieted the drawn bow with them: both hands sank 27 to 33 cm at the first step and sprang back at the last. Only arms that swing with his steps are quieted now (`_hush`). The same day: while the bow is up his hips keep one height (`Hero.bow_high`, `Body.sits`), sneaking a hand lower,
  standing as going (`CREPT`), and do not lag after his planted feet as he sets off (`bides`); in a leap only his legs leap; by Arnor he looks along his arrow and not at him.
  Chest, head and bow are within 4 degrees of the standing draw, hands and elbows exactly where they were against his chest, the bow's height within 5 cm (sneaking 6, on a slope 7): `bot=draw_test` lays every move beside its standing twin, frame by frame.
- **The crossbow** (`game/src/crossbow.gd`, poses in `greats.gd`): `aimCross` is the first moment of `looseCross` with the eye's tilt, `loadCross` the loading: nose down, the left foot in the stirrup, both hands on the string, up with it
  until the nut holds, a bolt from the belt. String and bolt are pieces of their own on it: the string follows his hands, the bolt lies there when it is loaded. **It lies across his right fist** (`LIES`), which stands nearly upright under the stock
  about the long iron: along the fist, as a haft lies, no arm can hold a stock at the shoulder (the forearm would be turned right round). `askew` in a pose says so, and then the left hand is where the pose has it, seen from the right.
  In one hand, as he goes, it lies like any haft. **He has to stand still while he loads**, for his foot is in the stirrup.
- **A stroke in words** (`Strokes.whole`): `H` is the left hand on the same haft, so far along it from the right, `E` its elbow's way, keyed as the rest is ([when, x, y, z]); `open` is when the right hand has let go.
- **He looks at the one he talks with** (`mate`, set by the eye), turns to them if they stand well to his side, and does not look about him meanwhile.
- **Pushed while he looks about him** he steps after once his feet are 0.22 m behind.

### His pace and his leap (Robin, 2026-12-28)

- **Pace** (`Hero.MOVE`): walk 1.6, run 4.4, sprint 6.8, back 3.0, sneak 1.6, with a load 3.3, swimming 2.9 m a second; the dodge as it was. "It felt like i was running way too fast overall": it was 6.1 and 8.4.
  Beasts and men are slowed by as much, so no chase changed. What asks whether he runs or sprints asks `Hero.RUNS` (3.6) and `Hero.SPRINTS` (5.8), not a number of its own.
- **The leap** (`Strokes.leap`, `LEAP_RUN`, `LEAP_STAND`): arc, height and time are untouched (Robin likes them); the body is what lives now. Out of a run the push leg trails, the other knee comes up, the arms go
  against the legs, bent as in his run, each hand by its own side (Robin, the same day: they "move around spiraling in an odd way"), he gathers at the top, reaches down with the feet and gives in the knees as he lands; from standing he goes up long and comes down gathered.

### His back (`game/src/back.gd`, Robin, 2026-12-29: "He still looks a bit stiff, like his back is stiff")

- **What held it still was the movements themselves:** hips and chest turned against each other in the same instant, nothing bent over a stride (0.0 degrees), the head was nailed fast, and the hips tipped the wrong way,
  up on the side of the leg in the air. In the sprint he was one stiff hunch, his head 28 degrees forward.
- **`Back` says what each part does instead, for each gait** (`WANT`: how far it turns, leans and bends, and when in the stride; `SHIFT`: his hips over the foot that carries him). What the movement has of its own is read out of it once
  and taken away, so the numbers in the table are what is seen. The hips turn with the forward leg and drop on the side of the leg in the air, the spine follows bone after bone, the chest goes against them a little later, the head last and
  least; he gives as he lands; the shoulders go with the arms. He leans from the ankles. All the numbers are mine.
- **His weight goes over** (`_weight`): he leans into a start and a turn, back as he stops, and comes to rest on a spring, the chest after the hips. Not in a dodge.
- **His arms go beside and before him** (Robin, 2026-12-29: "His arms are moving a little behind his body when running, it looks a bit weird"; Built, not Checked). Two causes: the movements' own arms swing about a point behind his shoulder (their middle 13 to 15 degrees back) and an eighth of a stride late, and what he
  carried was placed from the ground, so that he leant forward and left it behind. `Back.arms` turns the upper arms and elbows after the shoulders, so that jog, run and sprint have the middle, the width and the moment a runner has (`Back.ARMS`: numbers mine, after how men run: the hand from the hip to the breast, the elbow at a right angle);
  walking and sneaking keep their own. `Body.arms` says how much, anew each frame: 1, 0.58 with the shield on his back, 0.3 in a wool cloak. It costs 0.009 ms for twelve men.
  Before and after (`bot=swing`; the upper arm's middle against his trunk, + forward; the hand before the middle of his trunk, its middle, in cm):

  | | run | sprint |
  | --- | --- | --- |
  | an empty hand | -13 to -2 degrees, 17 to 26 cm | -15 to -1, 14 to 24 |
  | sword or axe | -34 to -11, 14 to 24 | -37 to -12 |
  | spear | -43 to -15, 6 to 19 | |
  | the shield's arm | -30 to -14, 17 to 22 | |
  | torch | -15 to 9 | -24 to -8 |

  Uphill, backwards and aside give the same. Never are both hands behind him.
- **What stays as it was:** the feet (`_leg` puts them back where the movement has them), the archer (`Body.alive` 0 while he aims), blows and guard (a posed chest keeps 0.3, the hips step more tightly), half of it under a load or a low roof.
  With a shield on the arm his chest leans and bends 0.3 less and the arm takes up 0.42 of the rest (`steady`). The eye follows where he stands, not his bones. Standing he breathes and shifts his weight as before.
- **People have it too**, by `Man`, at no cost that can be measured.
- `Body.step`, `step_u` (the gait, where in it), `step_up`, `alive`, `share`, `felt` are asked anew each frame like the rest. `Back.off`, or `old=1` with any test, gives him his old back.

Measured over one stride, in degrees from one end to the other, before and after (`bot=backs only=go`); in brackets how far forward he is bent on the whole:

| | walk 1.6 m/s | run 4.4 | sprint 6.8 |
| --- | --- | --- | --- |
| hips turn | 10 to 17 | 18 to 21 | 19 to 22 |
| hips lean | 5 (the wrong way) to 14 | 6 (the wrong way) to 15 | 7 (the wrong way) to 15 |
| hips bend | 0 to 4 | 0 to 6 | 0 to 7 |
| lowest of the spine, turn / bend / lean | 2/0/3 to 6/2/8 | 3/0/3 to 7/4/8 | 3/0/4 to 8/5/9 |
| middle of the spine | 6/0/0 to 7/3/5 | 12/0/1 to 13/6/6 | 14/0/4 to 14/6/6 |
| chest turns | 14 to 15 | 28 to 29 | 33 to 30 |
| chest leans | 2 to 11 | 3 to 15 | 13 to 16 |
| chest bends | 0 (4) to 6 (4) | 0 (16) to 12 (15) | 1 (35) to 13 (27) |
| head, turn / bend / lean | 0/0/0 to 4/3/3 | 0/0/0 (8) to 6/4/5 (4) | 0/1/0 (28) to 3/5/7 (12) |
| hips aside, cm | 3.6 to 7.6 | 1.2 to 5.8 | 1.2 to 5.8 |
| hips up and down, cm | 2.8 to 1.9 | 8.4 to 8.0 | 12.2 to 11.4 |
| the foot that stands goes over the ground, m/s | 0.41, the same | 0.71, the same | 3.06, the same |

The hips are furthest round at 0.54 of the stride in a run, the lowest spine at 0.63, the chest at 0.10 (it was all at 0.56 and 0.06), the head at 0.17. The shield at a run: 5 cm up and down (it was 3), rolls 9 degrees as before.
The biggest jump in a sixtieth as he begins to sprint, hips to head: 1.5 to 4.1 degrees (it was 8 to 10); as he stops out of it 2 to 6 (it was 10 to 17). Pictures, before over after: `docs/pictures/2026-12-29/back-walk.jpg`, `back-run.jpg`, `back-sprint.jpg`.

### His first step, his stop, his turning about (`game/src/footwork.gd`, 2026-12-31; Robin: "Its best if its snappy"; Built, not Checked)

- **Only drawn.** Where he is, how fast he goes, which way he faces and when he may strike, leap or dodge are `Hero`'s and `Fight`'s and ask nothing here. `bot=steps_same` plays the same keys, out of a number, without it, without it again and with it, and lays everything `Hero` and `Fight` hold, his health and breath, the eye and every living foe
  side by side in each frame; not one may differ. Any other deed (a blow, a leap, a dodge, the guard, the drawn bow, the sneak) lets go of all of it within 0.07 s. All numbers are mine.
  **What that comparison leaves out:** what is only drawn (`DRAWN` in the test), where one who has fallen lies (0.001 mm beside), and the drawn hand, which the test puts where a rule has it: `Fight` asks it which way a blade goes (a man struck is thrown a little that way) and where a thrown thing leaves it.
  Asked as it is drawn (`real=1`), a thrown axe may leave it some cm beside and a foe land a hair beside, and he who turns to that foe with him; it is so between two runs without the steps as well, since the hand goes with the stride.
- **By rule, no movements:** none for it lay among Mixamo's here or in Baldr's library, and by rule it begins from whatever foot he stands on.
- **Setting off:** the foot he stands on stays on the ground and pushes until it is 40 to 52 cm behind his hip, the heel rising over the ball; the other goes forth; his body is thrown along the pushing leg (14 degrees at a run, 18 in the sprint).
- **Turning about** (more than 100 degrees at a run): both feet stay where they are in the world and he goes round over them. The stride begins anew where it fits them best (`_about`), what every bone was turned to runs over into it (`over`), the chest comes after the hips, the head looks at once.
  He dips as he goes round, and never squats (Angus, GD): his hips come down 17 cm at the most at a run and 16 in a sprint, 12 in the middle of sixteen places in the stride (6 and 9 without the steps). Most of it is his legs reaching for the foot he leaves behind; `GIVES` says how far the hips may follow it, `SINKS` what he sinks of his own.
- **Stopping, out of a run or a sprint:** the foot that comes next is planted 30 to 37 cm before him in 0.085 s, his knees give, the other comes up in 0.21 s; so he stands, one foot before the other, until he goes on. (Before, with empty hands, he came to rest leaning back with his toes in the air in three strides of four; with a shield on the arm he stood well already.) Out of a walk (`STROLLS`) he stops as he always has: planting the foot there slid more and looked no better.
- **Turning on the spot has nothing new:** his feet already step round after him (`Body._steps`), so none was made.
- What he holds before him goes with him as he leans (`Body._arm`, `goes`). `Footwork.off` gives the old way, for the tests.
- **Mended for all who stand and stop:** a foot kicked up behind him pointed backward and down, and was turned right round as he stopped (`wyaw`, now read by the line across the foot).

How far a foot goes over the ground while it is on it, in cm, and the most any bone turns in a sixtieth, in degrees; without and with (`bot=steps_look`; setting off from a stand, the others the middle, and in brackets the worst, of sixteen places in the stride). The feet are quieter; some legs are quicker:

| | over | slides | quickest bone |
| --- | --- | --- | --- |
| sets off, walk | 0.25 s | 22 to 2 | 7 to 9 |
| sets off, run | 0.25 s | 6 to 1 | 21 to 26 |
| sets off, sprint | 0.25 s | 4 to 5 | 17 to 33 |
| sets off backward; aside | 0.25 s | 43 to 1; 23 to 3 | 24 to 29; 18 to 31 |
| turns about, run | 0.25 s | 15 (50) to 4 (20) | 24 to 48 |
| turns about, sprint | 0.25 s | 6 (26) to 4 (12) | 73 to 58 |
| stops, run | 0.67 s | 5 (17) to 3 (16) | 44 to 43 |
| stops, sprint | 0.67 s | 4 (14) to 3 (12) | 68 to 41 |
| to and fro, a key every 0.18 s | 0.25 s | 22 (68) to 4 (16) | 24 to 52 |

At a walk he turns about as before (48 (71)): that slide is still there; so is a corner of less than 100 degrees at a run (9 (28)). It costs 0.02 ms a frame as he runs and 0.05 while he turns to and fro (`ms=1`; other games beside it).

### Up and down hills (Robin, 2026-12-28: "The hero has troubles walking up/down hill sometimes")

- **What stopped him** was a look at 15 cm ahead: any ledge or dent there was a wall. Now a ledge up to 45 cm is stepped over and the slope is judged over the next 80 cm of his way (`Hero._too_steep`, `STEEP` 1.45: 55 degrees).
  Between 40 and 55 degrees he goes up to 38% slower uphill instead of stopping at once.
- **Measured** (`bot=hills n=60 isle=0`): 60 slopes drawn by lot, up, down and across. No stop on the starter island, one on the big one, at a real cliff.
- **Legs** (Murray, AD): a foot in the air goes as on the flat and takes to the ground's height as it comes down; uphill it is lifted with the hill.

## The eye (`game/src/view.gd`)

**The lens is 54 degrees up and down, the eye 5.9 m behind him** (62 and 5.2 before): a mountain far off is 1.18 times as large. The slider in the settings goes from 46 to 80 (`UI.choices.lens`).


`Main.it.view`: `yaw`, `pitch`, `want` (how far off the player has set it), `look(d)` from the mouse, `tick(dt, hero, foe)` once a frame after he has moved. The mouse always wins.
**It never turns by itself while he works or fights** (Robin, 2026-12-28: "I also dont like how the camera takes a life on its own when chopping and mining. Its weird and immersion breaking"): at a tree or a rock it does nothing
at all, and in a fight it only steps aside, its direction untouched. Only a talk, a small scene and something shown to him may turn it, and it goes home again after.

| When | What it does |
| --- | --- |
| something in the way | comes in at once, goes out slowly: walls, roofs, hills, the sea, what is built, the cave (`Cave.reach`) |
| the bow up | over his shoulder, 2.9 m off, a narrower lens |
| something after him within 7 m | a step of 1.15 m to the side and a little up, slowly, till none is within 9 m: a man straight before him stood hidden behind his back. It looks the same way all the while (mine) |
| a wall or a tree close behind him (`_squeeze`) | beside him by up to 0.8 m, never further than he is off (0.10 + 0.80 of it: further, and he was out of the picture altogether), on the side that has room, and a little higher, so that he does not hide whom he meets; the lens 8 degrees wider the closer it is (`CLOSE`); with his back right against a wall he melts and one sees with his eyes; it waits 0.3 s before it goes out again, or it would leap at every gap |
| steeply up, or the eye within him | to his own eyes; he melts away in 0.16 s and back (`Fig.melt`). What of a figure is nearer to the eye than 0.3 m melts by itself |
| he talks with somebody (`Play.talk`) | nearer (3.5 m) and round to the side with most room, so that the other's face is free and he is seen over his shoulder. With a wall at his back it goes further, till they are seen square from the side; posts and barrels before the face count against a place. Settled once, as the talk begins (1.7 ms, that once); numbers in `TALK` |

**How near a wall** (`_clear`): 0.14 m from its face, however thick it is, also from one it only comes near; and where it steps beside him it asks for room where it stands as well as by his neck (`_both`). Until 2026-12-29 every wall
was held for a thin one, and in the log houses and the city's towers he saw out through it. **What melts before the eye** (`FADE` in `thing.gdshaderinc`; what is slender, a post, a lantern, a roofed lane, goes whole and early: `SLIM`, the kinds `slim` and `slender` in `things.gd`): whatever is within half a metre, and what stands between the eye and him,
but of the latter only faces he stands behind, reckoned level: a wall that runs beside them both stays whole. In a tower room 3 m wide he is close before the eye, and with his back to the wall seen by the shoulder only.

Leaves and needles between the eye and him open as wide as he is. 0.08 to 0.22 ms a frame, at most 0.44.

A picture taken with `pic(name, {"pitch": ...})` right after a jump shows none of this: it steps a thousandth of a second. Set `view.pitch` and `view.want`, let half a second pass, then take it.

## The other people (`game/src/man.gd`, tables in `game/src/ways.gd`)

Every person but the hero moves through `Man`: feet that stand and step, a chest that turns, a head that looks, hands led to a place, strokes along the hero's own kind of tracks.
The figure is then `top_level`: `Man` sets where it is; the node it hangs on only decides whether it is seen.

| Call | For | What it needs |
| --- | --- | --- |
| `Man.fighter(b, dt, hero, floor)` | `foe.gd`: a man with a weapon | `b.fig, p (or position), yaw, v, sv, d, alive, held, K {arms, shoots}, a, st, t, wt, up, gave, one, calm()`; it picks stand, wind-up, stroke, guard, reel, rest, death, the drawn bow with its string |
| `Man.worker(q, dt, hero, o)` | `folk.gd`, `smith.gd`: one of the village | `q.fig, x, y, z, yaw, role`; `o`: `v`; `work` (`Ways.DO`: weave, haul, hang, fork, weed, mend, grind, cut, split, knock; and the ninety-odd of "What people do" below) and `hit` (called as the stroke lands); `hammer`; `sit` with `rate`; `talk` "says" or "hears"; `who` (a place he looks at); `load` "basket", "firewood", "bucket" while he goes, `held` though he stands; `clip` (a movement: "eat", "bless", "tend", "greet") with `rate`; `floor` (a `Callable`, x and z to height); `far` |
| `Man.of(fig)` then `ask()`, fields, `tick(dt)` | anything else | the head of the file says how |
| `Man.way_off(fig.man)` | one put away and brought back | he stands as he should at once |

**His shield has three places, far from each other, for it decides whether he can be struck** (2026-12-28, `Ways`; the rule is Angus, GD's, `combat.md`): **up** (`WALL`, `Foe.up` over 0) it stands before him from his eyes to his thighs and he crouches
behind it; **hanging** (`_shield`) it is down by his left thigh and his breast is bare; **as he draws back and strikes** (`WIDE`, `AWAY`) it is thrown out to his left, but for the captain's bash, where it is what he strikes with. Until then hanging and up were
3 to 5 cm apart, and drawing back looked like either. `bot=their_shields` lays them out in one sheet from the player's eye.

A foot's pace and the place in the step are read out of the movements once for each file, so feet do not slide at any speed, and walk, jog and run share one clock.
Beyond 38 m he goes by his movements alone (how smoothly: "Those further off"); out of sight nothing is worked out. A spear or a staff then stands upright beside him by itself (`_plants`): it pointed at the ground, for no hand is led there.

**Where the hands lie when folk stand about** (`Ways.STANDS`, by calling in `HANDS`): on the hips, one at the belt, folded, clasped, hanging. The places are measured on the clothes, the palms flat on the hips and going with them; a woman's waist is narrower and has places of her own (`beltF`, `thumbF`).
**The south's watch** wear an iron cap or a hood drawn up while they stand or walk their post (`Folk._on_watch`), the jarl's men off duty go bare-headed.

## What people do (`game/src/doings.gd`, tables in `doings_of.gd` and `doings_more.gd`, 2026-12-31; Built, not Checked)

Robin, 2026-12-31: people in villages and cities are to do things, "So that the world feels more lived in. That they walk around the village and do things." What a body does at each thing is here (which, and every number, mine; after `docs/reference-life.md`, table B);
who goes where and when is `acts.gd` and `errand.gd`. Rod and line are `angler.gd`'s.

**How it is asked for:** `Man.worker(q, dt, hero, {"work": name, ...})`, as the older ones of `Ways.DO`. More that may be said: `with` (the `Fig` he does it with; of two one has the clock), `up` (what he is at stands so much higher than the table says), `what` (what he lifts or sets down), `hit` (called as a blow
lands or a pail is emptied), `use` (a bellows already there). He begins at a place of his own in the round and goes at a pace of his own (0.92 to 1.08 of what it says); of each doing two to five parts come in an order and number that is new every time, with rests in it.
A doing marked "once" ends standing and stays so: whoever sent him takes it from him after so many seconds.

**Where he stands** decides whether his hands are at the thing: the thing's middle is so far before him as the table says (he faces it), its height as it says or `up` says how much more. Measures are for one of 1.80 m; children and women are smaller and their numbers go with them.

| Name | What there must be | Its middle before him, m | Hands at, m | A round, s | Besides |
| --- | --- | --- | --- | --- | --- |
| **Water, fire and food** | | | | | |
| `draw` | a well, its middle 1.10 before him, its rim 0.80 high | 1.1 | 1.2 | 38 | once, from yoke_empty to yoke: his own pails and rope; `hit` as each comes up |
| `dip` | the water's edge, the water 0.1 below his feet | 0.75 | 0.1 | 7 | once, then he stands with it |
| `pour` | a trough or a tub, its rim 0.4 to 0.6 high | 0.85 | 0.75 | 7 | once, then he stands with it empty |
| `pour_yoke` | a trough or a tub, its rim 0.4 to 0.6 high | 0.85 | 0.75 | 21 | once, from the load yoke to yoke_empty: lets it down, empties one pail and the other, takes it up; `hit` as each is poured |
| `stir` | a pot over a fire, its rim 0.62 high | 0.72 | 0.6 | 24 | up: so much higher the rim |
| `stir_low` | a pot, its rim 0.45 high | 0.72 | 0.45 | 18 | on one knee; up |
| `feed_fire` | a fire on the ground, 0.6 from its middle to its stones | 0.98 | 0.42 | 22 | kneels |
| `poke_fire` | a fire on the ground | 1.05 | 0.6 | 14 | on its heels, a stick in the embers |
| `knead` | a board 0.80 high, its middle | 0.5 | 0.86 | 20 | brings the dough; up: the board's height over 0.80 |
| `grind` | the quern, its middle 0.70 before him and its handle on his side of it (he kneels where the quern's own x points) | 0.7 | 0.5 | 16 | on both knees; feeds it now and then |
| `take_up_yoke`, `set_down_yoke` | his pails by him, the yoke before him | 0.45 | 0.1 | 4.5 | once: to `yoke_empty` and from it, at one's own door |
| `bake` | a fire on the ground | 0.98 | 0.45 | 16 | on her heels, a flat loaf in a pan on a long haft, held beside the flames; up |
| `milk` | a cow across before her, its udder 0.55 high | 0.65 | 0.6 | 14 | sits on a stool 0.45 high; brings the pail |
| `gut` | a board 0.80 high, its middle | 0.5 | 0.86 | 16 | brings the fish; up |
| `hang_fish` | a rail | 0.4 | 1.62 | 24 | up: the rail's height over 1.62; six pairs |
| `pour_drink` |  |  | 1.1 | 16 | a jug and a cup: pours for himself and drinks |
| `drink` |  |  | 1.1 | 22 | a horn in his hand, now and then a mouthful |
| `toast` | another, or a ring of them | 1.2 | 1.6 | 16 | up with the horn, and drinks |
| `eat_bowl` | a seat 0.45 high |  | 0.9 | 20 | sits, bowl and spoon |
| `eat_stand` |  |  | 1.06 | 20 | the same on his feet |
| **Cloth and wool** | | | | | |
| `wash` | the water's edge, his knees half a metre from it | 1 | 0.15 | 40 | kneels; brings his stone |
| `wring` |  | 0.42 | 1.02 | 7 |  |
| `scrub` | a tub, its rim 0.56 high (life_tub), its middle | 0.62 | 0.56 | 22 | washes in it, standing; brings the cloth; up |
| `hang` | a line | 0.36 | 1.8 | 26 | once: three cloths, 1.4 m of the line; up: the line's height over 1.80 |
| `take_in` | a line with cloths of its own | 0.36 | 1.8 | 18 | once: three cloths |
| `spin` |  |  | 1.2 | 9 | stands or walks (up to 1.2 m/s) |
| `wool` | a seat 0.45 high |  | 0.86 | 24 | sits; brings two combs and a basket of wool |
| `vat` | a vat, its rim 0.80 to 0.95 high | 0.8 | 1.1 | 16 |  |
| **The field and the yard** | | | | | |
| `mow` | standing grass | 1.2 | 0.05 | 40 | whets now and then; 2.2 m wide before him is his |
| `whet` |  |  | 1.35 | 9 |  |
| `rake` | mown hay | 1.1 | 0.05 | 30 |  |
| `dig` | earth | 0.6 | 0.1 | 13 |  |
| `scatter` | hens | 1.4 | 1 | 12 | a bowl on her arm; `hit` when she throws |
| `sweep` |  | 0.75 | 0.02 | 14 | 1 m wide before him |
| `stack` | a pile, 0.55 high where he lays it | 0.62 | 0.62 | 8 | once; up: the pile's height over 0.55 |
| `pick` | flowers, herbs, berries on the ground | 0.6 | 0.18 | 24 | on one knee, brings the basket |
| `pick_bend` | a bush, a plant half a metre high | 0.7 | 0.55 | 16 | stands, the basket on the arm; up |
| **Craft** | | | | | |
| `bellows` | the hearth's back | 1.25 | 0.8 | 1.7 | brings the bellows, or `use` |
| `forge_iron` | an anvil, 0.77 high | 0.6 | 0.8 | 18 |  |
| `quench` | a tub or trough, its rim 0.4 to 0.6 high | 0.75 | 0.75 | 7 | once, then he looks at it |
| `sight` |  |  | 1.5 | 14 | a blade he looks along |
| `tar` | a hull or a wall, 0.62 before him | 0.62 | 0.95 | 16 | brings the pot; up |
| `net` | a seat 0.45 high |  | 0.7 | 30 | sits; brings the net |
| `whittle` | a seat 0.45 high |  | 0.78 | 30 | sits |
| `twine` | a seat 0.45 high |  | 0.8 | 18 | sits; brings the rope |
| `twine_stand` |  |  | 1.05 | 18 | twists a cord on his feet |
| `hone` |  |  | 1.1 | 18 | a knife on a hone, tries its edge |
| **Buying, laying down, taking up** | | | | | |
| `look_wares` | a stall, its board 0.95 high | 0.62 | 0.98 | 18 | stands 0.4 from its edge |
| `show_wares` | the same from behind | 0.62 | 0.98 | 20 |  |
| `bargain` | another, 1.05 before him, who does it with him | 1.05 | 1.05 | 22 | with |
| `set_down` |  | 0.5 | 0.1 | 1.6 | once; `what`: basket, washing, fish_basket, firewood, hay, sack, bucket (full), bucket_empty |
| `take_up` |  | 0.5 | 0.1 | 1.6 | once; `what` |
| **At rest** | | | | | |
| `bench` | a seat 0.45 high |  | 0.6 | 24 | his legs out before him, hands behind his head now and then |
| `doze` | a seat 0.45 high |  | 0.9 | 40 | sits, arms crossed, asleep |
| `sun` | a seat 0.45 high |  | 0.8 | 60 | sits, a stick before him |
| `lean` |  | 0.4 | 1.2 | 24 | on a long staff, looks out over what he herds |
| `lean_rail` | a fence's rail or a low wall, 1.05 high | 0.42 | 1.08 | 24 | up |
| `lean_wall` | a wall behind him, 0.20 from his heels | 0.3 behind him | 1.15 | 24 | his back to it, arms crossed |
| `warm` | a fire | 0.9 | 1 | 18 | stands |
| `warm_sit` | a fire, and a seat 0.45 high | 0.9 | 0.8 | 24 | sits |
| `comb` | a seat 0.45 high |  | 1.45 | 20 | sits |
| `braid` | one who sits, her back to him | 0.42 | 1.22 | 16 | stands |
| **With others** | | | | | |
| `tafl` | the other across a table 0.77 high; both on seats 0.45 high | 0.55 | 0.8 | 40 | 1.10 m from seat to seat; brings board and men; the other does `tafl_other`; with |
| `tafl_other` | the same | 0.55 | 0.8 | 40 | with |
| `dice` | flat ground, and the other 0.96 before him | 0.48 | 0.05 | 22 | with; on their heels; brings the hide and the dice |
| `dice_other` | the same | 0.48 | 0.05 | 22 | with |
| `lyre` | a seat 0.45 high |  | 0.9 | 20 | sits; brings the lyre |
| `flute` | a seat 0.45 high |  | 1.1 | 16 | sits |
| `tell` | those who listen, before him | 1.6 | 1.1 | 30 | sits; `listen` for the others |
| `listen` | he who tells | 1.6 | 0.9 | 30 | sits; `with` him who tells: they laugh when he is done |
| `dance` | a ring of them, 0.84 from one to the next, all facing in | 1.6 | 1.02 | 3.6 | with: each has the one on his right, so that all go by one clock |
| `glima` | the other, 0.86 before him | 0.86 | 1 | 16 | with |
| `ball` | the other, 2.5 to 6 before him | 4 | 1.2 | 3.6 | with; the one who does not have it does the same |
| `skim` | water, 2 m off or more | 3 | 0.9 | 9 | `hit` when the stone leaves his hand |
| `hug` | another, 0.42 before him, who does it too | 0.42 | 1.3 | 5 | once; with |
| `shoulder` | another, 0.62 before him | 0.62 | 1.42 | 6 | once: a hand on the other's shoulder |
| `whisper` | another beside him, 0.50 to his left | 0.1, 0.5 to his left | 1.55 | 7 | once |
| **Small gestures** | | | | | |
| `waits` |  |  | 1 | 12 | shifts his weight, looks about, stretches: for one who is on his way |
| `shelters` |  |  | 1 | 14 | out of the rain: looks up at it, wipes his brow; no arm goes over his head |
| `stretch` |  |  | 1.95 | 5 | once |
| `yawn` |  |  | 1.6 | 4 | once |
| `scratch` |  |  | 1.55 | 4 | once |
| `brow` |  |  | 1.65 | 3 | once |
| `sky` |  |  | 1 | 5 | once: looks up at the weather |
| `lookout` |  |  | 1.72 | 8 | a hand over his eyes; goes on |
| `point` |  | 5 | 1.45 | 4 | once: shows the way straight before him |
| `wave` |  | 5 | 1.85 | 3 | once |
| `clap` |  | 2 | 1.25 | 5 | goes on |
| `laugh` |  | 1 | 1.1 | 5 | once |
| `shrug` |  | 1 | 1.1 | 3 | once |
| `nod` |  | 1.2 | 1 | 3 | once: a bow of the head to one he meets |
| **Children** | | | | | |
| `tag` |  | 2 | 1.2 |  | as they run: he who chases |
| `flee` |  |  | 1.1 |  | as they run: he who is chased |
| `hop` |  |  | 1 | 4 | a child on one leg, then the other |
| `swing_legs` | a seat 0.45 high, for a child |  | 0.6 | 12 | its legs hang |
| `tug` | a grown one's hand, 0.40 before it | 0.4 | 1.25 | 8 | a child: draws at it |
| `peek` | a grown one's back, 0.35 before it | 0.35 | 1.1 | 12 | a child: hides there and looks out on the one side and the other |
| `stick` |  | 1.5 | 1.1 | 8 | a child: a stick for a sword |
| `play_ground` |  | 0.5 | 0.06 | 20 | a child on its heels; brings its sticks and cones |

**A new one is a row** in `doings_more.gd`, or in a table of one's own: `Doings.books.append([ROWS, LOADS])`. The head of `doings.gd` says what a row may hold. A pose there says only what changes from the one before.
**A hand of which nothing is said keeps the turning it had**: let it hang with `HANGS_R` and `HANGS_L`, which say how a hanging hand is turned, or it goes home with its palm still to his nape and the arm snaps over on the way.

### What he goes with

`{"load": name}` in `Man.worker`, while he walks; beside `basket`, `firewood` and `bucket` of `Ways.LOAD`.

| Where | Names |
| --- | --- |
| Across the shoulders | `yoke` (two full pails that hang straight and swing), `yoke_empty` (the pails empty), `yoke_bare` |
| On the right shoulder | `sack`, `net`, `oar`, `spade`, `broom`, `rake`, `scythe` (a haft lies from his fist back over the shoulder, clear of the neck; the scythe's blade hangs behind) |
| On the back | `pack` (and a staff in his hand), `pack_only`, `sticks` |
| On the arm or the hip | `basket_arm`, `bowl_arm`, `goose`, `baby` |
| Before him | `washing`, `fish_basket`, `hay`, `chest` with `chest_other` for the one at the other end |
| In the hand | `stick` (an old one's: it is set down before him with every other step and stands there while he goes past it), `lantern`, `fish` (on a string) |
| Drawn | `cart` (laden with sacks; its two wheels go round as he goes), `sledge` |
| Hand in hand | `by_hand` (the grown one), `led` (the child, at his left) |

`spin` is done as she walks, `tag` and `flee` as they run.

### Children and what folk have on their heads

- **Children** are figures of their own: `Fig.person({"file": "child", "wear": [...]})` is five to seven and some 1.15 m, `"youth"` nine to eleven and some 1.4 m (`young.gd`: a grown one's bones made to a child's measure, with a larger head and shorter legs; every movement and every doing holds for them, their clothes too).
  Heads: `head_girl_1`, `head_girl_2`, `head_boy_1`, `head_boy_2` with `_hair`. `KID` in `game/tests/life_moves.gd` has four dressed.
- **Hats:** `Fig.person({"hat": name})`: `life_kerchief_1` to `_4`, `life_straw`, and four soft caps: `life_cap_1` of felt, its top fallen over to his left, `_2` looped of thick yarn with a red stripe, `_3` sewn of four pieces, `_4` a sheepskin with the wool out. The hair under one is cut away as under a helm.
  The first caps were half balls with a rim and read as iron: a soft thing needs a crown that sags, no two sides alike, and cloth that is wider than its band, never a band wider than its cloth.

### Seen from further off

From 11 m on he is posed only now and then and glides between (next section). What he holds between his hands, a haft, what hangs from a yoke and the cords go the same way (`Doings.from_here`, `to_here`, `on`): until that was so the washing went by jerks in hands that glided (`bot=life_moves glides=1`: hanging it out 5.0 cm from its way in one picture
in a hundred, now 0.8; posed in every picture 0.4). Beyond 38 m he stands or sits by his movement alone.

### What it costs, and what is measured

- **Ten at it cost 1.3 to 1.4 thousandths of a second a frame, ten who only stand 1.0, ten at the older work 1.3** (`cost=1`, 2026-12-31, all of them near). So a doing is a third to two fifths dearer than standing and as dear as the older work: both arms are led, and that is the body's dearest part. Whoever is further off is posed more seldom and costs less.
- `count=1`: how far each hand is from where the work wants it (mostly 0 to 7 cm), how far a standing foot slides (0.0 to 0.3 cm), how deep a hand goes into his own body.
- `snaps=1`: whether a hand snaps over in one picture. That is seen in no sheet of still pictures and was so in a dozen doings: it comes when a hand is to turn half round between two keys, or when a haft points along the forearm. The cure is a key between that says which way round.
- `joins=1`: the same where one part follows another. There a hand that had far to go was there in a tenth of a second (the rake 23 cm in one picture); now it sets off gently for half a second (`Doings._sets_off`).
- `loads=1`, `hats=1`, `kids=1`, `far=1` (twelve metres off), `right=1` (from his right), `things=life_rake,...`: sheets.

## Asleep (`game/src/bedclothes.gd`, 2027-01-01; Built, not Checked)

They lay on their beds in coat and boots with nothing over them, their eyes open, and in a bed with a fur a patch of tunic came up through it. Now:

- **What lies over one who sleeps is a garment of his own**, `coverWool` or `coverFell` in `armoury.glb` (`tools/sculpt/armoury.py`, "what lies over one who sleeps"): cut as a cloth falls over a man who lies (`drape.arms_down(clip='lie')`), from his breast over his feet and down over the sides of the bed, then taken back to the pose
  the figures are kept in and skinned to his hips and back. So it is as long as he is (a child's for a child, `Young`), and lifts as he breathes. No thing in the world, nothing kept in a save.
- **It comes where he lies and is gone where he rises**: 0.45 s after he has lain down it melts in within 0.35 s, and it is away in the moment he is anything but asleep (`Bedclothes.off`; killed in his bed as well: `Fig.die`). It never goes through the air with him. More than 30 m off it is there at once.
- **What he wears under it is pressed flat** by the figures' shader (`abed`, an instance's own: how far up from his soles, in the model's metres; 0 for whoever is awake): everything below the hem of the cover lies at most a hand's breadth high, so no coat, knee or boot comes through, neither through this nor through the fur of a bed.
- **His eyes are shut** (`Fig.shut`): a copy of his head whose eyeballs are drawn over with a lid in his cheek's colour and a line of lashes along its lower edge, and the dark rim of the open eye, with its upper lashes, is skin as well (with it they looked out through half shut lids); made once a head. The hero shuts his own as he did.
- **What he holds or has hanging on him is laid by until he rises** (`Bedclothes.lays_by` for what hangs in his hands and on him, `Man.empties` for what he has in his arms and was at): a basket, a torch he had come home by, Old Aslak's staff, the hero's shield and quiver lay on top of the blanket.
- **The rim of light round a bed** he may use keeps to the outside of its whole shape (`Glow._by`, the mask without a depth test); before, it ran in ragged lines over the bedclothes of whoever slept in it.
- **Which cover** goes by where the bed stands, so it is the bed's and the same every night (all mine): on straw and benches two in five a fell, on a hide on the floor four in five, in a bed with a fur and in Skuggaby's always; wool in linen, walnut, slate, madder, woad and moss (the dyes of `garb.gd`: `shades.gd` has only what one builds with),
  fells of sheep, wolf, bear and deer. A dyed blanket has two bands woven in, one undyed is without.
- **How he lies** is one table for all, `Bedclothes.place`: the people of the villages (`Folk._in_bed`), the men asleep at a raid (`raid_men.gd`), the hero in a bed of a village or in the carved bed he built (`Rest.laid`) and his own hird (`home_life.gd`).
  In a bed with a fur he is half sunk in it, his head up on the pillow (raised more where two share it, and for a child, whose face lay in the fur), and the fur is drawn up over him; two in one bed have one cover's colour between them and keep their arms to themselves (`CLOSE`).
- `GODOT="--fixed-fps 60" T=280 W=1100 H=900 sh tools/run.sh bot=covers most=270 out=C:/folder` : eight people and he himself in six kinds of bed, from the foot and from the side (`side=in,face` closer, `who=`, `bed=`). In their own houses: `bot=sleepers`.

## Those further off (`game/src/glide.gd`, 2026-12-31)

Robin, 2026-12-31: "I notice when you look at people walking further away, their frame rate seem to be a lot lower ( i guess to save graphics), but its making me a bit nauseous to look at. Is there another solution for that? Look online for best practice."
Until then a figure off the hero was moved whole, his place and his limbs, 33, 20 and 8 times a second by the distance: at 240 pictures a second he stood still in seven to twenty-eight of them and then leapt.

**What others do** (read that day):

- Animate far figures more seldom, but **never freeze them between**: Unreal's update rate optimisation asks of every skipped frame whether it is "interpolated or frozen" ([FAnimUpdateRateParameters](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Runtime/Engine/FAnimUpdateRateParameters)); skipped and not blended it is noticed as a drop in frame rate, and blending two poses cost there 21 millionths of a second against 800 for making one ([forum](https://forums.unrealengine.com/t/animationbudgetallocator-doesnt-utilize-interpolation-on-registered-components-and-it-feels-like-framerate-drop-what-is-a-proper-way-to-address-it/2663219)).
- 15 poses a second and fewer are enough for most at their distance ([Epic on optimising animation](https://dev.epicgames.com/documentation/unreal-engine/animation-optimization-in-unreal-engine)). Who gets how many goes by how large he is on the screen, not by metres; those out of the picture get fewest.
- Their newer [Animation Budget Allocator](https://dev.epicgames.com/documentation/unreal-engine/animation-budget-allocator-in-unreal-engine) shares out a fixed time in each frame, the nearest first, blending the rest.
- Fewer bones far off: fingers and face first, then the twists, at the last only the great joints ([a guide](https://mocaponline.com/blogs/mocap-news/animation-lod-performance-guide)). Ours have 22 bones and neither fingers nor face; what they leave out far off is the body over the movement (feet on the ground, hands led), six sevenths of the cost (73 millionths of a second against 10).
- Crowds of ten thousand have every frame of their movements baked in a texture and are posed on the card ([GPU Gems 3](https://developer.nvidia.com/gpugems/GPUGems3/gpugems3_ch02.html)): not worth it for fifty. Godot has none of this built in.

**What ours do** (how, mine):

- **Where he is and which way he faces is new in every picture, at any distance.** Who thinks or picks his steps more seldom (men in a raid, beasts at peace beyond 60 m) goes on between as he went and turned (`Foe._coast`), and what the true step was otherwise is made good in a tenth of a second (`_settle`).
- **His limbs are posed ten to fifty times a second and glide between.** A pose is made for the moment the next is due: his feet where they will be, his blow as far on as it will be; until then each bone is that much further on its way there. So nothing stands still, and nothing comes later than it did.
- **How seldom goes by how large he is in the picture** (`Glide.every`): in every picture within 11 m of the eye, then 0.009 s times the root of the distance: 0.045 s at 25 m, 0.06 at 45, 0.1 at the most, beyond 120; a narrow lens and a large figure count as nearer. A walker's limb is then never a third of a pixel off its curve at 3440 by 1440. It changes little by little (`eased`), so nobody jerks as he comes nearer. In a raid with its fifty men it is sparser, and by metres (`Foe._show_man`): 0.046 to 0.1 s, 0.032 in a blow, 0.016 for those at the hero's side and at blows with him.
- Bones that hardly turn are left alone (`least`: a tenth of a pixel), so that one who stands about costs next to nothing. Out of the picture he is posed eight times a second and nothing glides; brought back into it he is posed at once.
- **A man who begins something else** (draws back, strikes, is struck) has a new pose in that very picture. Outside the great raids whoever is at blows with the hero is posed in every one, as ever.
- Pets the same (`Pets._show`); trolls are posed in every picture while they are seen. Far ice floes rode the swell four times a second: now so often that no step is a fifth of a pixel (`floes.gd`).

`man.paces(every, dt, place, yaw)` before `Man.worker` or `Man.fighter`, and `man.glide(dt, place, yaw)` in the pictures between; for one without a `Man` `Glide.from_here()` before the new pose and `to_here(every, dt)` after it, then `on(dt)`. **`bot=far_walk`** proves it in numbers.

**How evenly** (`far_walk`; the longest step from one picture to the next over the middle one, at 120 and 240 pictures a second; 1 is a glide, at 10 m hands and feet have 2.9 by nature):

| | He himself, before | Now | Hands and feet, before | Now |
| --- | --- | --- | --- | --- |
| a villager 25 m off | 4.0, 8.0 | 1.0, 1.0 | 12, 23 | 2.8, 2.8 |
| 45 m | 6.9, 13 | 1.0, 1.0 | 20, 37 | 2.8, 2.8 |
| 70 m | 7.0, 13 | 1.0, 1.0 | 20, 37 | 2.7, 2.9 |
| 110 m | 15, 29 | 1.0, 1.0 | 39, 79 | 2.7, 4.3 |
| cow, deer, wolf 70 m off | 6.9, 4 to 11 | 1.0 to 1.1, 1.0 to 1.2 | 16 to 20, 15 to 30 | 3.2 to 4.0, 3.4 to 4.4 (near: 3.7 to 5.0) |
| theirs in a raid, 24 to 44 m, the middle of all | 9.0, 17 | 1.0, 1.2 | 9.9, 20 | 1.3, 1.6 |
| theirs, 44 to 85 m | 12, 24 | 1.0, 1.0 | 13, 28 | 1.3, 1.2 |
| his own in a raid, 12 to 24 m | 7.2, 13 | 1.2, 1.9 (they fight) | 9.9, 17 | 2.0, 3.2 |

How much one step differs from the next went from 2.0 (he stands still, then leaps) to 0.00 to 0.03 for himself and 0.02 to 0.2 for hands and feet, everywhere.

**What it costs the processor** (`far_walk only=cost`; the whole step of the game, milliseconds, at 120 and 240 pictures a second, old and new in turn three times or more, the computer shared: the mean of the quickest quarters): the village 3.5 and 3.3, now 3.3 and 3.3;
the great city by day 5.2 and 4.7, now 4.9 and 4.6; Skuggaby's market 3.7 and 3.7, now 3.7 and 3.4; Vesterborg with twelve fellows, at 80 and 120 a second, 7.2 and 6.1, now 6.8 and 5.6. The poses that are no longer made pay for the gliding: a picture between two costs a walker 4 millionths of a second,
a pose 10 far off and 70 to 200 near. **These were measured `--headless`, with no renderer behind them.** With a window, in real time (`raid_frames`, six rounds, the mean of our own code): the fight 9.8, now 9.0; later in it 9.2, now 8.4; the first four seconds of the alarm 9.2, now 10.2.
That alarm by itself (`only=cost wait=0 long=3 hz=55`, seeded, with a window): 9.0, now 9.8 in one run of four rounds; 9.9, now 9.2 in another of two. So whether the alarm has grown is **not settled**; the villages and the card have not been measured by themselves with nobody else on the computer.

## The beasts (`game/src/paws.gd`)

Over a beast's movements lies `Paws`: a paw on the ground stays where it was put and is set anew when the beast turns or is shoved, the spine bends into a turn, the head looks, the weight goes with
its starts and stops, a blow goes through chest and neck, and tail, ears and breath go by themselves.

| Call | For |
| --- | --- |
| `Paws.of(fig).gait("walk", speed, dt)` | its steps: walk, trot and run on one clock, so that no paw slides |
| `Paws.beast(b, dt, hero, floor)` | all of it for one of `foe.gd` |
| `Paws.of(fig)`, then `ask()`, its fields, `after(dt)` | anything else |
| `knock(x, z, k)`; `loose()` | a blow felt; brought back after it was put away |

**The boar before it runs at him** (`st` "warn", 0.75 s, the time is `beasts.gd`'s): head low and thrown from side to side, its fore end down, the right forefoot tearing the ground twice with a cloud of
dust to either side, the bristles up; at the last it stands still and aims. The fields are `swing`, `bow`, `scrape`, `hackles`. The bristles: `models/import.gd` writes into the boar's colours (the fourth
part) how far out on its tuft each corner is, and `figure.gdshader` raises it by `bristle`. A new boar from the studio gets it by itself as long as its coat is loose tufts.

**`Dust.puff(at, way, size)`** (`src/dust.gd`): a soft cloud of earth for anybody; it needs no looking after.

Beyond 42 m a beast goes by its movements alone. **`foe.gd` calls `Man` and `Paws` itself** (`_show_man`, `_show_beast`, `_gait`, `_pose`, `struck`, `_fall`): whoever makes a new foe has it all by itself.

## How they die (`game/src/fall.gd`)

`fig.die(from, force, going)` makes a `Fall` for men, wolf, deer, reindeer, boar and bear that are seen and within 60 m: they go on the way they ran and the way the blow
threw them, meet the ground and the walls, roll, and come to rest, no two alike. What a man held falls out of his hands. The others (cow, sheep, goat, hen; far off; out of sight) die by the movement.

- Whoever owns the figure calls `fig.fall.tick(dt)` until `fig.fall.asleep` (five seconds at most); one that is carried or laid on a table is ticked on by `foe.gd` (`Borne`); `fig.fall.place()` is where it lies.
- `Fall.HOW` has the measures of each kind, `Fall.ROLL` how hard a beast rolls over on its side. The ground is `Land.height` (`Paws.stage` in the tests).

**A beast is a body with legs on it, not a string of balls** (2026-12-30; Robin: "The wolfs legs acted weird when it died. It also looks weird lying dead with its limbs all over"). Until then every joint was a ball held to its neighbours by distances alone, as a man's are:
nothing said which way a knee goes, and the body came to rest on whichever balls lay lowest. Now (`_beast_step`):
- **The trunk is one body with weight** (`_c`, `_q`, `_v`, `_w`), with a chest and haunches that give a little against each other (`_spine`, 12 degrees at the most). It rolls on the ovals of its chest and its belly (`_ovals`), so it lies on its flank because that is flat, and the soft flank takes the roll out of it.
  How deep and broad it is comes from the skin of the model itself (`_deep`).
- **Legs, neck and head hang on it by angles**, each with how far that joint goes and which way (`LIMBS`, `BACK`): shoulder or hip, elbow or knee, wrist or hock. They bear nothing; they go where the trunk goes, by their own weight, and no faster than `QUICK`. The ground lifts a leg, it does not throw it.
  For the first tenths a leg under the body still bears (`_prop`), so that it goes down through its knees.
- **Lying still it goes stiff** (`_stiff`) and sleeps. The tail is laid along the ground (`_tail_down`). The bristles go down when it is struck dead (`Paws.flat`): a boar's stood up for good, and were drawn a metre long.
- **On its end it topples** (`carcass only=ends` sets each kind upright): the ovals are round at their ends too. While they were flat discs a bear came to rest standing on its rump like a barrel. A leg does not push up what already rises. A leg that lies on the ground pushes nothing: it shot the body along, 60 m once.
- **Under the mountain its middle stays where the cave has room** (`_in_the_cave`): one thrown hard went through the wall, and was borne up by the rock's own height.
- **The joints `p` and their order are as they were**: saves, the table and his shoulders read them (`_read`, `loosened`).

Counted by `bot=carcass only=falls n=3`, 36 falls of each kind (struck from all sides, standing and running, on the flat and on a slope), before and now:

| | wolf | deer | boar | bear | reindeer (now only) |
| --- | --- | --- | --- | --- | --- |
| falls in which a joint bent wrong; at rest | 36, 36; 0, 0 | 36, 36; 7 (by a degree), 0 | 36, 36; 0, 0 | 36, 36; 0, 0 | 9 (by a degree), 0 |
| a foot behind its back | 17; 0 | 13; 0 | 30; 0 | 34; 0 | 0 |
| chest against haunches at the most, degrees | 42; 11 | 48; 12 | 17; 12 | 21; 12 | 12 |
| the quickest hoof in the middle, m a second | 8.8; 4.8 | 14.9; 8.1 | 11.0; 4.2 | 12.3; 6.8 | 7.2 |
| a pair of hooves apart, m | 0.49; 0.12 | 0.54; 0.16 | 0.21 (now) | 0.23 (now) | 0.14 |
| still after, s | 2.2; 1.7 | 1.7 (now) | 4.9; 1.3 | 3.1; 1.4 | 1.6 |

The ground holds them: from a light blow a wolf lies 1.1 m off (1.5 before), a deer 1.0 (0.5), a boar 1.6 (1.9), none further than 2.7.

For men nothing changed (42 falls with the same seeds are the same to a tenth of a millimetre). Of them:

A chest and haunches are held in shape by distances alone, and a hard crash could turn one inside out, left for right, and then it lay twisted: `right_way_out()` stops it.
- **Walls stop a body** (2026-12-30): what of its way goes into a wall of rock or of a house is taken from it and it slides down (`_walled`, `_off_walls`; a town's thick wall is left out, men die on top of one); a weapon that is dropped falls back from it.
  In the cave the height at the foot of the rock goes up ten metres within a stride: that is no floor, and a leg over a sudden edge is lifted, not thrown (`_bedded`, `_beds`). Before, 78 of 269 struck down at the foot of the cave's walls went into the rock; now none or one of 641 in a run (it is chance: one run in five before the beasts' new fall, a man twice in eight since; the beasts none since their middle is held in the open). The hero was sent at 1,170 places along them, at a run and in leaps: none lets him through (`cave_leaks`).
- **No step goes over the middle of a wall higher than 1.2 m over his feet** (`Things.through`, asked by the hero and by every foe): a stone at its foot could shove him past the middle, and the wall itself pushed him on out into the black.

## The beast on his shoulders (`game/src/borne.gd`)

A wolf, a boar or a deer he takes up goes on as the joints it was when it fell (`Borne`, on its `Fall`), so there is no jump between the ground, his shoulders and the table.

- **Taking it up** (track `heave`, 1.15 s): he steps in to it (1.3 m at most), takes it by the shanks, swings it up before him and over his head onto his nape.
- **On him, one:** the back bent over his nape, belly to it, the forelegs' shanks in one fist and the hind legs' in the other; neck, head, hooves and tail hang. The neck is stiff and slow (`STIFF`), the nose hangs and the crown is out from him (`_head_hangs`).
  Its head hangs on the side it lay (`side`). No leg goes through his head, and antlers keep off his thigh and the ground. A fist is asked for no nearer his own shoulder than an arm folds (`FOLDS`; the boar's was, and jumped). `HOW` has the numbers of each kind.
- **It hangs still when he stands still** (2026-12-30; Robin: "Legs of animals move around weirdly when hanging on the shoulders, even when standing still"). Two things moved them. It was reckoned in the world, with the pull of his back once a picture and the ties between the joints once a step:
  at 190 uneven pictures a second each had another balance, and the legs trembled at up to 2.4 m a second. And his own standing about, which turns his shoulders 9 degrees and leans them 5 every four seconds, went into it whole. Now it is reckoned **from his shoulders** (`_rim`, `_p`, `_o`), in even steps, drawn between two of them;
  it takes 0.04 of what his shoulders do while he stands (`RESTS`), half as he goes (`GOES`), and his setting off, stopping and turning reach it as soft pushes (`_felt`). A shank has a finger's breadth of room in the fist.

  | `bot=carcass only=carry`, at 190 uneven pictures a second | wolf | deer | boar |
  | --- | --- | --- | --- |
  | standing: a hoof's quickest, m a second, before and now | 0.88; 0.04 | 2.42; 0.03 | 2.07; 0.04 |
  | standing five seconds: how far a hoof goes from his nape, cm, now | 0.2 to 0.8 | 0.6 to 2.5 (the hind ones most) | 0.4 to 1.2 |
  | going, at an even 60: the biggest jump of its speed from one picture to the next, m a second, before and now | not noted; 0.19 | 8; 0.11 | 6.4; 0.05 |
- **Two of a kind** (Robin, 2026-12-30: at a hundred cut up "You can carry two of that animal on your shoulders"; how they hang is mine): one over each shoulder (`place`, `OVER`), head and forelegs down his back, the shanks of the hind legs in the fist before it, his head free between them.
  As he bends for the second the first goes from his nape over to the left (`put`, 0.5 s), and the second is swung over his head onto the right. One that is left alone stays over the left while his right hand is busy at the table and goes back across his nape as he walks off (`Fight._over_which`).
  What hangs goes clear of his thighs and shins, which push it out to its own side (`_off_his_legs`), of his hips and of the shield on his back. Stooping in the cave, swimming, with shield, quiver, sword and cloak, and with a torch (held farther out, `BRAND_OUT`) they hang the same.

  | `bot=two_haul`, a hoof, paw or nose, at 190 uneven pictures a second | deer | boar | wolf |
  | --- | --- | --- | --- |
  | standing five seconds: how far, cm; how quick, m a second | 1.7; 0.05 | 2.0 to 2.4; 0.12 | 1.9 to 2.8; 0.08 |
  | going: the biggest jump of its speed from one picture to the next, m a second | 0.18 to 0.28 | 0.34 to 0.37 | 0.16 to 0.21 |
  | how deep any skin of theirs goes into him, the other or the ground, cm: standing and going; at a sprint; in a sharp turn on the spot | 1.2; 0.8; 3.1 | 0; 2.6 (a hoof against his shorts, not in every run); 1.9 | 1.2; 1.2; 5.2 (a paw against his thigh) |
- **With a torch** (one he had lit, in either hand) it burns in his left, held out from him, and the right has all four shanks; the boar's legs are too short for that, so it has the pair on that side and the other two hang.
  Under a low roof it goes down before him as it does without a beast (`Stance.BRAND_L_LOW`; until 2026-12-30 the flame was in the rock). T puts it away and takes it out. When he sets the beast down it goes back to the hand it was in.
- **What he wears:** the shield hangs low on his back (`shieldLow`), the quiver at his hip.
- **Setting it down** (track `shed`): he throws it off behind him and `Fall` takes over; of two one after the other, 0.3 s between, each to its own side. **On a table or an altar's slab** (`Fight.lay_on`, `Borne.board`, `Borne.slab`; track `lay`, 0.8 s) it goes back over his head and lies on its side
  with legs and head over the edge, the legs on his side (`Fall.legs_out`); a hoof that hangs beside the boards is never lifted onto them (`_board`), or a dead leg would kick. E is heard meanwhile: "Butcher it" begins when his hands are free.
- **Out of a save** it hangs or lies there at once (`Borne.take(b, true)`, `Borne.on_table`).
- **A table is taken only by the beast that lies on it.** If he lays another on another table, the forgotten one is set down on the ground beside its own (`Fight.lay`).

## What it costs (2026-12-28, milliseconds a frame, other work going on beside it)

| What | Cost |
| --- | --- |
| twelve men near him | 1.3 to 2.0, mostly 1.5 |
| twelve men far off; out of sight | 0.4; 0.25 |
| twelve beasts near him | 0.8 to 0.9 |
| one body falling | a man 0.14, at most 0.30; a wolf 0.15 to 0.21, at most 0.31 (2026-12-30, another game beside it) |
| two on his shoulders, both together | 0.95 to 1.00, at most 2.4 (2026-12-30, another game beside it) |
| the beast on his shoulders | 0.33 to 0.47, at most 0.63 going; 2.8 once as he has it (2026-12-30, another game beside it) |
| the hero, all of him | 0.19 to 0.27 since his hands sit as hands do (it was 0.14 to 0.21); his living back about 0.05 more |

## The tests that look at it

All with `sh tools/run.sh bot=... out=C:/folder [only=...]`; each gives sheets of pictures along time.

| `bot=` | `only=` |
| --- | --- |
| `hero_moves` (`W=900 H=900`) | `moves`, `load`, `eye`, `fight`, `guarded`, `rest`, `swim`, `sneak`, `slope`, `acts`, `torch`, `gear`, `wear`, `cost`; `light` (the light blows, `W=3440 H=1440`) |
| `backs` (`W=480 H=270`; `pic=1 W=640 H=640 ground=build eyes=back,side,quarter` for pictures; `old=1` his back as it was, with any test) | `go` (the table above), `over` (setting off, stopping, turning about, ...: the biggest jump; `way=stops`), `raw` (what the movements have), `look` (the game's own eye); `gaits=walk,run,...`, `wear=rags,leather,wolf,bear`, `with=ironSword shield=1` |
| `steps_look` (`W=900 H=1440`; `eyes=behind,side with=daneAxe shield=1 load=wolf at=0.25 gap=2`; `pic=0 phases=16` only the numbers; `every=1 why=1` frame by frame; `ms=1` what it costs; `both=old` old over old) | `start_run`, `start_sprint`, `stop_run`, `stop_sprint`, `about_run`, `about_sprint`, `taps`, `to_and_fro`, `strike`, `leap`, `dodge`, ...: his steps, old over new, ten pictures along time; how far a foot slides, the quickest bone |
| `steps_same` (`W=480 H=270`; `n=3 secs=40 seed=1`; some ten minutes) | the name of a kit: the same keys with his drawn steps and without, every frame the same; `why=1` what parted first, `fallen=1` the dead as well, `real=1` the hand as it is drawn |
| `cuts` (`W=480 H=270`; `pic=1 W=1600 H=1200` for pictures, `eye=game,side,back,front`, `gap=1`) | `stands`, `runs`, `steps`, `heavy`, `runheavy`, `club`, `men`: when hips, chest, hand and point are quickest, how the elbow bends, how the blade trails, what it goes through, how high it is at the blow; `men`: how near the other men's blades come, frame by frame. `rows` (`arms=woodSword,daneAxe rows=4`): a whole row hammered, when each lands, how long the blade stands still, what it goes through. `bare=1` no shield, `torch=1` a torch in that hand, `at=wolf` one to strike at |
| `shield_moves` (`pic=1` for pictures) | `gaits`, `ways`, `snap` (the right button), `work` (the pick and the hammer, pictures only; the numbers are in `ways`): measures how the shield swings beside the free hand, whether head, shoulder, thigh or knee goes through it, its biggest jump in a sixtieth, and when it is on his back and home |
| `wrists` (`W=480 H=270`; `pic=1` for pictures, `eye=side,left,front,back,game,R1,R2,R3,L1,L2,L3`, `cells=8`) | `go`, `blows`, `wind`: the angle between forearm and hand, frame by frame, with every kind in hand; `with=woodSword,stoneAxe,...`, `arm=shield,bare`, `gaits=run,sprint,...`; `<<` marks what no wrist does |
| `feats` (`W=600 H=600`; `eye=wside,wfront,wback,game,...`, `cells=18 gap=2`) | `leap`, `throw`, `hold`, `blows`, `work` (felling, breaking stone, hammering), `cross` (the crossbow aimed, loosed and loaded; `walk=1` while he goes): pictures of what goes beyond the common blows; `measure=1 all=1` how far his wrists bend in them instead, `frames=1` each sixtieth with elbow and hand |
| `their_shields` (`W=1290 H=720`; `with=axeman,sword,spearman,captain`, `blow=1`) | each man's shield from the player's eye: hanging, up, struck on, drawing back twice, the stroke, the rest |
| `people_moves` (`W=1600 H=460`) | `fight`, `folk`, `cost` |
| `life_moves` (`W=640 H=700`; `n=12` pictures along each part, `parts=`, `far=1`, `right=1`) | the name of a doing or several: each part from before and from the side; `loads=1`, `hats=1`, `kids=1`, `things=...`; in numbers `count=1`, `snaps=1`, `joins=1`, `glides=1`, `cost=1` or `cost=each` |
| `far_walk` (`LIGHT=1 GODOT="--headless"`, `ground=build`) | `folk`, `beasts`, `pets`; `raid` (`ground=raid place=vesterborg crew=8 hour=13`), `place` (`at_=x,z,fx,fz`), `sheet` (with a window), `cost`: whether those far off go evenly, in numbers |
| `hands` (`W=1900 H=700`) | `easy`, `fold`, `belt`, `clasp`, `thumb`: five people standing about, from before and from the side |
| `scabbards` (`W=1300 H=1300`) | `worn`, `drawn`, `wear`, `run`, `two`, `rules`; `arms=plainSword,seax`, `in=jarl` |
| `herd` (`water=north W=2580 H=1080`; `at=240,-100`) | the reindeer near one another; each has the antlers of its kind |
| `lamp_eye` (`water=north W=1720 H=720`; `n=5`) | lanterns and posts right before the eye |
| `beasts_moves` (`W=1600 H=460`) | the name of a beast, `warn` (the boar's), `cost` |
| `fall_moves` (`W=1600 H=460`) | `beasts`, `men`, `run`, `boars`, `deers`, `rest`, `cost` |
| `carcass` (`W=3440 H=1440` for pictures; `kinds=wolf,deer,reindeer,boar,bear n=3 say=1`) | `falls`: twelve deaths of each kind, its faults counted; `ends`: set upright, none may stay so; `look` how they lie, from above and from his eye; `film` the fall along time; `carry` how much each hoof moves on his shoulders (`hz=190 uneven=1`); `worn` him standing and running with it |
| `haul` (`W=1200 H=900`; `kinds=deer,boar,wolf`; `at=x,z` another place, `water=north` the reindeer) | the beast on his shoulders: `stand`, `jog`, `gear`, `run` (with the Old Man's rune), `stop`, `slope`, `wade`, `take`, `down`, `table`, `altar`, `torch`, `cave`, `cost` |
| `two_haul` (`kinds=`; how each is run stands at its top) | two on him, and the one that slows him no more: `rules` (what may be, by E; the table, the altar, a blow, the water, death, the ice), `still`, `through`, `cost` (counted); `stand`, `take`, `jog`, `down`, `table`, `cut`, `gear`, `torch`, `swim`, `cave`, `eye` (pictures) |
| `eye_moves`, `talk_eye` (`W=3440 H=1440`) | the eye: `spruce`, `chop`, `first` (the first blow), `back` (a wall behind him), `up`, `cost`; in a talk (a villager's name, or `inside`) |

A cost is only worth something if the figures are seen: the tests set the eye anew before each frame and tell how many it saw.

## Not good yet

- On a table the deer's lower hind leg may cut a little through the edge of the boards: only joints meet the boards, not what is between them. With a torch the boar's forelegs hang free.
- Men always end on belly or back, never on the side. Bodies do not lie on each other. A deer's or a bear's lower leg may go a hand's breadth into the ground for a few frames as it lands.
- Cow, sheep, goat and hen die by the movement only.
- Hogni's cloak in the cave stands out behind him: `Cave._dead_man` poses him once and never calls `Hang`. A skirt or an elbow may still show a corner through a cloak for a moment in a sharp turn (6 cm at the most, measured).
- In thick wood a trunk between the eye and him melts only from his chest up (`thing.gdshaderinc`); at a tree it stays where Robin has it.
- In the great blows a wrist or forearm still goes past its bounds for a few sixtieths in passing: the long sword's stab out of a leap and `great2`, `greatHeavy` and `longHeavy` as they are gathered (`feats measure=1` marks them).
- An elbow comes through the bear's cape from behind as he runs, on the left most of the time: `Hang` holds the ends of its chains off his arms, not the cloth between them.
- What people do: she who milks has her knees together and the pail before them, not between (nobody milks in a village yet). A doing costs a third to two fifths more than standing (a tenth was asked for). The sledge has 2426 triangles, more than twice what it should.
  Not made: two at one saw (no two-handed saw is known here from that age: boards were split and hewn), casting a net, a child's skipping gait.
- Nothing of it is judged in the hand by Robin yet.
