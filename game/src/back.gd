extends RefCounted
## His back as he goes: a chain that bends, laid over the movements by src/body.gd (hero and people alike).
## The movements are whole cosines on one beat: hips one way, chest the other, both furthest in the same instant, the bend the same all through the stride (0.0 to 0.4 degrees), the head nailed fast, and the
## pelvis tipped up over the leg that swings where a living one drops. (Robin, 2026-12-29: "He still looks a bit stiff, like his back is stiff.") Here stands how each part is to go; what the movement itself has is
## read out of it once and taken away, so a new movement needs no new numbers.
## And his weight: as he sets off, stops, turns or changes pace it goes over in time, the hips first and the chest after.

const D := PI / 180.0
enum {HIPS, LOW, MID, CHEST, NECK, HEAD, GIRDLE, ROWS}      ## the girdle: his shoulders against the chest; its bend is how far they are lifted
const BONES := [0, 9, 10, 11, 12, 13]                       ## Body's own numbers for them
const NAMES := ["walk", "jog", "run", "sprint", "sneak_walk"]
const CLIP := {"sprint": "run"}

## Half of how far each part goes, in degrees, and when in the stride it is furthest (0: the left foot is furthest before him, 0.5 the right one): turned to the left, leaning to the left (once a stride),
## bent forward (twice); last how much more or less it is bent all the time than the movement has it. The left foot carries him from 0.10 to 0.36 at a run, from 0.02 to 0.60 as he walks.
const WANT := {
	"walk": [[8.5, 0.53, 7.0, 0.68, 1.8, 0.04, 0.0], [3.2, 0.62, 3.8, 0.76, 1.0, 0.06, 0.0], [3.4, 0.99, 2.4, 0.10, 1.6, 0.08, 0.0], [8.0, 0.07, 5.4, 0.24, 2.9, 0.11, 0.5], [4.2, 0.10, 3.2, 0.28, 2.1, 0.14, 0.0], [2.0, 0.14, 1.7, 0.32, 1.7, 0.18, 0.0], [6.0, 0.10, 0.0, 0.0, 2.5, 0.30, 0.0]],
	"jog": [[9.2, 0.54, 6.6, 0.70, 2.6, 0.38, 0.0], [3.5, 0.64, 3.5, 0.78, 1.5, 0.45, 0.0], [4.6, 0.99, 2.6, 0.08, 2.1, 0.12, 0.0], [11.5, 0.09, 5.8, 0.25, 4.0, 0.18, -0.5], [6.0, 0.11, 3.4, 0.29, 2.8, 0.21, -1.0], [2.4, 0.15, 1.9, 0.33, 2.0, 0.26, -2.0], [6.0, 0.13, 0.0, 0.0, 3.5, 0.45, 0.0]],
	"run": [[11.0, 0.56, 7.2, 0.71, 3.6, 0.38, -1.0], [4.4, 0.66, 3.8, 0.80, 2.0, 0.45, -1.0], [7.0, 0.99, 3.2, 0.08, 2.8, 0.12, -1.0], [15.5, 0.10, 7.0, 0.25, 5.4, 0.20, -1.5], [8.0, 0.12, 4.2, 0.29, 3.7, 0.23, -2.5], [3.0, 0.16, 2.4, 0.33, 2.6, 0.28, -3.5], [8.0, 0.14, 0.0, 0.0, 4.5, 0.46, 0.0]],
	"sprint": [[12.0, 0.56, 7.4, 0.71, 4.0, 0.38, -2.0], [5.0, 0.66, 4.0, 0.80, 2.4, 0.45, -4.0], [8.0, 0.99, 3.4, 0.08, 3.1, 0.12, -6.0], [17.5, 0.11, 7.0, 0.25, 5.8, 0.20, -8.0], [9.0, 0.13, 4.4, 0.29, 4.0, 0.23, -12.0], [3.6, 0.17, 2.6, 0.33, 2.8, 0.28, -15.0], [9.0, 0.14, 0.0, 0.0, 4.5, 0.46, 0.0]],
	"sneak_walk": [[8.0, 0.50, 5.0, 0.70, 1.2, 0.05, 0.0], [4.0, 0.57, 3.0, 0.78, 0.9, 0.08, 0.0], [2.2, 0.90, 1.6, 0.08, 1.4, 0.11, 0.0], [7.0, 0.09, 3.8, 0.27, 2.3, 0.14, 0.0], [3.2, 0.12, 2.1, 0.31, 1.6, 0.18, 0.0], [1.5, 0.16, 1.1, 0.35, 1.3, 0.22, 0.0], [4.0, 0.12, 0.0, 0.0, 1.5, 0.30, 0.0]]}
## His hips over the foot that carries him: so many centimetres further that way, when; so much more up and down, twice, and when he is highest; and so far forward all the time (he leans from the ankles, not from the belt).
const SHIFT := {"walk": [2.0, 0.27, 0.8, 0.29, 0.5], "jog": [2.0, 0.22, 0.0, 0.0, 1.5], "run": [2.4, 0.20, 0.0, 0.0, 2.5], "sprint": [2.4, 0.20, 0.0, 0.0, 5.0], "sneak_walk": [0.0, 0.0, 0.6, 0.29, 0.0]}

## His arms (Robin, 2026-12-29: "His arms are moving a little behind his body when running, it looks a bit weird"). In the movements an arm hangs and swings about a line behind his ribs, gets there a tenth of a stride
## after the leg it goes with, and opens as it goes back. Here: how far forward of his chest the upper arm is in the middle of its swing, half of how far it swings, and when it is furthest forward (0: with the other side's
## foot, as a living arm nearly is); then how far the elbow is bent in the middle (180 straight), half of how much that changes, and when it is most open. A gait that is not here keeps its own.
const ARMS := {
	"jog": [0.0, 32.0, 0.05, 90.0, 6.0, 0.58],
	"run": [1.0, 35.0, 0.05, 88.0, 7.0, 0.58],
	"sprint": [4.0, 41.0, 0.04, 86.0, 8.0, 0.56]}

## His weight going over: a spring that a change of pace strikes (metres a second into radians a second), how stiff and how damped it is; how much each part has of it, and his hips' way for it, in metres.
const STRUCK := 0.85
const STIFF := 80.0
const DAMP := 11.5
const HAS := [0.45, 0.65, 0.85, 1.0, 0.70, 0.35]
const GOES_OVER := 0.42

## One gait of one figure: the cosines' parts, ready to be summed. c1 s1 once a stride, c2 s2 twice, c0 always; `h`: what the movement has already.
class Gait:
	var c1: PackedVector3Array
	var s1: PackedVector3Array
	var c2: PackedVector3Array
	var s2: PackedVector3Array
	var c0: PackedVector3Array
	var h1: PackedVector3Array
	var hs: PackedVector3Array
	var ph := 0.0                  ## where in the movement his left foot is furthest before him
	var side := Vector2.ZERO
	var rise := Vector2.ZERO
	var fore := 0.0
	var arms := PackedVector3Array()      ## what is to be added to left and right upper arm and to left and right elbow: always, and the once-a-stride cosine and sine

static var off := false            ## the movements as they are, for the tests that lay before and after side by side
static var _known := {}

var live := false                  ## there is something of it to be seen
var v := PackedVector3Array()      ## this frame: what each part gets, as turnings about x (bent), y (turned) and z (to the right), in radians
var shift := Vector3.ZERO
var _g: Dictionary
var _w := {}                       ## how much of each gait there is
var _th := 0.0
var _own := 1.0
var swing := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])      ## this frame: how much further forward left and right upper arm go, and how much more left and right elbow are bent, in radians
var bears := false                 ## he has a shield on his arm
var _bears := 0.0
var _c := PackedVector3Array()
var _at := Vector3.ZERO            ## where he was, how fast he went,
var _v := Vector3.ZERO
var _met := false
var _x := Vector3.ZERO             ## how far his weight is over (the world's x and z, radians), how fast that goes, and the chest's, which comes after
var _xv := Vector3.ZERO
var _late := Vector3.ZERO

func _init(S: Fig.Src) -> void:
	_g = _of(S)
	v.resize(ROWS)
	_c.resize(ROWS)

## Read out of the movements once for each file.
static func _of(S: Fig.Src) -> Dictionary:
	if _known.has(S.name): return _known[S.name]
	var o := {}
	var back: Array[Quaternion] = []
	for i in Fig.OWN: back.append(S.whole[i].basis.get_rotation_quaternion().inverse())
	for n: String in NAMES:
		var c: Fig.Clip = S.clips.get(CLIP.get(n, n))
		if c == null: continue
		var g := Gait.new()
		var N := c.n - 1                       # it ends on its first pose
		var parts: Array[PackedVector3Array] = []
		var held: Array[PackedFloat32Array] = []
		var far := -1e9
		for j in N:
			var G: Array[Quaternion] = []
			var P := PackedVector3Array()
			for i in Fig.OWN:
				var q := c.q[j * S.own + i]
				var r := Quaternion(q.x, q.y, q.z, q.w).normalized()
				P.append(c.p[j] if S.par[i] < 0 else P[S.par[i]] + G[S.par[i]] * S.rest[i].origin)
				G.append(r if S.par[i] < 0 else (G[S.par[i]] * r).normalized())
			if P[3].z > far:
				far = P[3].z
				g.ph = j / float(N)
			var a := PackedVector3Array()
			for b: int in BONES: a.append(_angles(G[b] * back[b]))
			parts.append(a)
			held.append(_arms_of(G, P, back))
		if ARMS.has(n):
			var w: Array = ARMS[n]
			for i in 4:
				var has := Vector3.ZERO
				for j in N:
					var th := TAU * (j / float(N) - g.ph)
					has += Vector3(held[j][i], held[j][i] * cos(th) * 2.0, held[j][i] * sin(th) * 2.0) / N
				var k := 0 if i < 2 else 3
				var when := TAU * (float(w[k + 2]) + (0.5 if i % 2 == 0 else 0.0))      # the right arm goes with the left foot
				var want := Vector3(w[k], w[k + 1] * cos(when), w[k + 1] * sin(when)) * D
				g.arms.append((want - has) * (1.0 if i < 2 else -1.0))
		for i in ROWS:
			var w: Array = WANT[n][i]
			var one := func(k: int, twice: float) -> Vector2: return Vector2.from_angle(TAU * float(w[k + 1]) * twice) * float(w[k]) * D
			var turn: Vector2 = one.call(0, 1.0)
			var lean: Vector2 = one.call(2, 1.0)
			var bend: Vector2 = one.call(4, 2.0)
			g.c1.append(Vector3(0, turn.x, -lean.x))
			g.s1.append(Vector3(0, turn.y, -lean.y))
			g.c2.append(Vector3(bend.x, 0, 0))
			g.s2.append(Vector3(bend.y, 0, 0))
			g.c0.append(Vector3(float(w[6]) * D, 0, 0))
			var hc := Vector3.ZERO
			var hs := Vector3.ZERO
			if i < GIRDLE:
				for j in N:
					var th := TAU * (j / float(N) - g.ph)
					hc += parts[j][i] * cos(th) * 2.0 / N
					hs += parts[j][i] * sin(th) * 2.0 / N
			g.h1.append(Vector3(0, hc.y, hc.z))
			g.hs.append(Vector3(0, hs.y, hs.z))
		g.side = Vector2.from_angle(TAU * float(SHIFT[n][1])) * float(SHIFT[n][0]) * 0.01
		g.rise = Vector2.from_angle(TAU * 2.0 * float(SHIFT[n][3])) * float(SHIFT[n][2]) * 0.01
		g.fore = float(SHIFT[n][4]) * 0.01
		o[n] = g
	_known[S.name] = o
	return o

## How far left and right upper arm are forward of the chest, and the angles in the elbows.
static func _arms_of(G: Array[Quaternion], P: PackedVector3Array, back: Array[Quaternion]) -> PackedFloat32Array:
	var o := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	var chest := (G[11] * back[11]).inverse()
	for i in 2:
		var up := 15 + 4 * i
		var u := chest * (P[up + 1] - P[up])
		o[i] = atan2(u.z, -u.y)
		o[i + 2] = (P[up] - P[up + 1]).angle_to(P[up + 2] - P[up + 1])
	return o

static func _angles(q: Quaternion) -> Vector3:
	return Basis(q).get_euler(EULER_ORDER_YXZ)

## at: where he stands in the world; way: his measure's turning; step: the gait his legs are in ("" none), u: where in its movement; much: how alive; own: his body goes by the same movement, else by one of
## its own; posed: so much of a pose lies on his chest; share: what of it a posed chest keeps; heavy: his weight is felt (not in a dash).
func tick(dt: float, at: Vector3, way: Quaternion, step: String, u: float, much: float, own: bool, posed: float, share: float, felt: bool, going: float) -> void:
	_weight(dt, at, felt)
	var any := false
	if step != "" and _g.has(step):
		if not _w.has(step): _w[step] = 0.0
		_th = TAU * (u - (_g[step] as Gait).ph)
	for n: String in _w:
		_w[n] = Body.ez(_w[n], much if n == step else 0.0, 9.0, dt)
		if _w[n] < 0.004 and n != step: _w[n] = 0.0
		any = any or _w[n] > 0.004
	if off: any = false
	_bears = Body.ez(_bears, 1.0 if bears else 0.0, 7.0, dt)
	_own = Body.ez(_own, 1.0 if own else 0.0, 11.0, dt)      # his body crosses over to another movement in time too: at once his head fell ten degrees in the picture he stopped in
	live = not off and (any or _late.length_squared() > 1e-6 or _x.length_squared() > 1e-6)
	if not live: return
	for i in ROWS: v[i] = Vector3.ZERO
	for i in 4: swing[i] = 0.0
	shift = Vector3.ZERO
	if any:
		var c := cos(_th)
		var s := sin(_th)
		var cc := c * c - s * s
		var ss := 2.0 * s * c
		var free := 1.0 - posed
		var k := lerpf(lerpf(0.5, 1.0, _own), share, posed)      # his body busy with something else goes along with half of it
		var less := free * _own
		for n: String in _w:
			var w: float = _w[n]
			if w == 0.0: continue
			var g: Gait = _g[n]
			v[0] += (g.c1[0] - g.h1[0]) * (c * w) + (g.s1[0] - g.hs[0]) * (s * w) + g.c2[0] * (cc * w) + g.s2[0] * (ss * w) + g.c0[0] * w
			for i in range(1, ROWS):
				v[i] += (g.c1[i] * c + g.s1[i] * s + g.c2[i] * cc + g.s2[i] * ss) * (w * k) + (g.c0[i] * w - (g.h1[i] * c + g.hs[i] * s) * w) * less
			for i in g.arms.size(): swing[i] += (g.arms[i].x + g.arms[i].y * c + g.arms[i].z * s) * w * _own
			shift += Vector3((g.side.x * c + g.side.y * s) * w, (g.rise.x * cc + g.rise.y * ss) * w, g.fore * w)
		if _bears > 0.01:      # a shield on the arm keeps his chest quieter
			for i in range(LOW, GIRDLE): v[i] *= Vector3(1.0 - 0.3 * _bears, 1.0, 1.0 - 0.3 * _bears)
		v[0] *= 1.0 - 0.4 * posed      # on guard he steps more tightly
		shift *= 1.0 - 0.4 * posed
		if absf(going) > 0.02:      # he goes aside of the way he faces: he leans and bends about his legs' way
			for i in GIRDLE: v[i] = v[i].rotated(Vector3.UP, going)
			shift = shift.rotated(Vector3.UP, going)
	var a := way.inverse() * _x
	var b := way.inverse() * _late
	for i in GIRDLE:
		var l := a.lerp(b, i / 3.0) if i < 3 else b
		var h: float = HAS[i] * (1.0 if i == 0 else 1.0 - posed * 0.7)
		v[i] += Vector3(l.z, 0, -l.x) * h
	shift += a * GOES_OVER

## What a change of pace does to him: he leans into it, and comes back.
func _weight(dt: float, at: Vector3, felt: bool) -> void:
	if dt < 1e-4: return
	var now := (at - _at) / dt
	now.y = 0.0
	_at = at
	if not _met or now.length_squared() > 400.0:
		_met = now.length_squared() <= 400.0
		_v = now if _met else Vector3.ZERO
		_x = Vector3.ZERO
		_xv = Vector3.ZERO
		_late = Vector3.ZERO
		return
	var was := _v
	_v = _v.lerp(now, 1.0 - exp(-18.0 * dt))
	if felt: _xv += (_v - was).limit_length(1.2) * STRUCK
	var left := dt
	while left > 1e-5:      # in even small steps: a slow picture must not throw it out of itself
		var s := minf(left, 1.0 / 60.0)
		_xv += (-_x * STIFF - _xv * DAMP) * s
		_x += _xv * s
		left -= s
	_x = _x.limit_length(0.19)
	_late = _late.lerp(_x, 1.0 - exp(-13.0 * dt))

## His back bent, bone after bone; called when the hips are set and the chest is where the movement or the pose has it.
func bend(B: Body, posed: float) -> void:
	var was := v[0] * (1.0 - posed)
	for i in range(1, GIRDLE):
		B._turn(BONES[i], Quaternion.from_euler(v[i] - was))
		was = v[i]

## The shield is carried by a strong arm: it is not thrown up and down by all that his chest bends and leans (Robin: never "like jelly"); so much of that is taken up between them.
const TAKEN_UP := 0.42
func steady() -> Quaternion:
	return Quaternion.from_euler(Vector3(-v[CHEST].x, 0, -v[CHEST].z) * TAKEN_UP)

## His shoulders go with his arms, are left behind as he lands and as he springs: much: 1, less with a shield on the arm.
func shoulders(B: Body, left: float, right: float) -> void:
	var g := v[GIRDLE]
	B._turn(Body.L_SHOULDER, Quaternion.from_euler(Vector3(0, g.y, g.x) * left))
	B._turn(Body.R_SHOULDER, Quaternion.from_euler(Vector3(0, g.y, -g.x) * right))

## His arms go where ARMS has them; much: how much of their swing they have at all (less under a cloak, or beside a shield on his back). Called when the shoulders are set; what a hand holds or is led to comes after.
func arms(B: Body, much: float) -> void:
	var left := (B.G[Body.SPINE2] * B.back[Body.SPINE2]) * Vector3(1, 0, 0)
	for i in 2:
		var on := swing[i] * much
		var more := swing[i + 2] * much
		if absf(on) + absf(more) < 0.002: continue
		var up := Body.L_ARM if i == 0 else Body.R_ARM
		B._turn(up, Quaternion(left, -on))
		var u := B.G[up] * B.offs[up + 1]
		var ax := u.cross(B.G[up] * (B.f.q[up + 1] * B.offs[up + 2]))
		B._turn(up + 1, Quaternion(ax.normalized(), more) if ax.length_squared() > 1e-8 else Quaternion())
		B._fk(up + 2, up + 3)
