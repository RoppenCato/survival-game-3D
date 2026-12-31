class_name Body
extends RefCounted
## A person's body over his movements. The movements give the legs their run and the body its life; what must be exact is laid on top here:
##   the hips go toward the way he walks, the chest stays with what he faces, the head looks at what matters;
##   the hands are led to a place and a direction, never swapped, and the elbow has a side to point to;
##   the feet stand where they are put: on the slope, on the step; when he turns or is shoved they take a step of their own;
##   a stroke is a track of whole poses (src/strokes.gd), played by its own clock.
## All in his own measure (F): x to his LEFT, y up, z the way he faces, as if he were 1.8 m tall. The feet that stand and what he looks at are the world's.
## His owner fills in what is wanted this frame (`clear`, `take`, the fields below) and calls `tick`; the bones' numbers are Fig.q and Fig.at.

## The places in a pose: hips (moved; turned: yaw, pitch, roll), chest (yaw, pitch, roll), head (yaw, pitch); each hand's place, turning and the way its elbow points;
## the feet (x, z, yaw, heel up); and how far each foot is off the ground (x left, y right).
enum {H, HR, C, HD, RP, RQ, RE, LP, LQ, LE, FL, FR, UP, N}
enum {HIPS, L_THIGH, L_SHIN, L_FOOT, L_TOE, R_THIGH, R_SHIN, R_FOOT, R_TOE, SPINE, SPINE1, SPINE2, NECK, HEAD, L_SHOULDER, L_ARM, L_FORE, L_HAND, R_SHOULDER, R_ARM, R_FORE, R_HAND}
const D := PI / 180.0
const ANKLE := 0.083             ## the ankle's height over the sole
const LEG := 0.832               ## how far the ankle reaches from the hip
const UPY := Vector3.UP
const XX := Vector3(1, 0, 0)
const ZZ := Vector3(0, 0, 1)
const Back := preload("res://src/back.gd")
const Footwork := preload("res://src/footwork.gd")

# ---------------------------------------------------------------- poses and tracks

## A pose, or a stroke of poses, and how it is gone into.
class Pose:
	var track: Track
	var u := 0.0                   ## where in the track
	var v: PackedVector4Array      ## the pose itself, when it is a still one
	var k := 20.0                  ## how fast the body goes into it
	var kh := 60.0                 ## and the hands
	var kin := 26.0                ## how fast it takes over
	var chest := 1.0
	var body := 1.0                ## hips and feet
	var head := -1.0               ## 1: the pose says where he looks; 0: the head is left alone; -1: it follows the chest
	var has_r := false             ## whether it leads the right hand
	var has_l := false
	var haft := 0.0                ## the left hand lies on the shaft, so far before the right
	var askew := false             ## what they hold lies across the fists and not in them (the crossbow): the left hand is where the pose has it, seen from the right
	var sway := false
	var free := false              ## off the ground: it moves hips and feet though he does not stand
	var cap := false               ## no hand moves faster than a hand does
	var q := Quaternion()          ## the chest turned as it is in a movement (the archer's)
	var by_q := false
	var rides := false             ## the right hand's place is said from his chest, and goes with it

class Track:
	var t: PackedFloat32Array
	var v: Array[PackedVector4Array] = []
	var two := false               ## both hands on one haft
	var askew := false             ## as in Pose
	var one := false               ## one hand's stroke: the other belongs to the shield, if he has one
	var has_r := false
	var has_l := false
	var has_hd := false
	var rides_r := false           ## the hand's place is said from his chest (SPINE2) and turns with it: the arm is carried by the body, whatever the legs do under it
	var rides_l := false
	var bare: Track                ## the same stroke for one whose left hand is empty
	var free := false              ## it is that stroke: the empty hand has a line of its own (Strokes.whole, B)

const BASE := {"h": [0.0, 0.0, 0.0], "hr": [0.0, 0.0, 0.0], "c": [0.0, 0.0, 0.0], "hd": [0.0, 0.0], "fL": [0.13, 0.10, 8.0, 0.0, 0.0], "fR": [-0.13, -0.06, -14.0, 0.0, 0.0],
	"R": {"p": [-0.3, 1.0, 0.3], "y": [0.0, 0.0, 1.0], "x": [0.0, -1.0, 0.0], "e": [-0.5, -0.8, -0.3]}, "L": {"p": [0.3, 1.0, 0.3], "y": [0.0, 0.0, 1.0], "x": [0.0, -1.0, 0.0], "e": [0.5, -0.8, -0.3]}}

static func v3(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

## Degrees to the left, forward and over.
static func ypr(y: float, p: float, r: float) -> Quaternion:
	return Quaternion.from_euler(Vector3(p * D, y * D, r * D))

## The fist's turning from where the thing in it points (y) and its edge (x).
static func aimed(y: Vector3, x := XX) -> Quaternion:
	y = y.normalized()
	x -= y * x.dot(y)
	if x.length_squared() < 1e-6: x = ZZ - y * y.z
	x = x.normalized()
	return Basis(x, y, x.cross(y)).get_rotation_quaternion()

## A pose out of its words (src/strokes.gd): what is not said is as he stands.
static func vec(k: Dictionary) -> PackedVector4Array:
	var o := PackedVector4Array()
	o.resize(N)
	var part := func(n: String) -> Array:
		var a: Array = BASE[n].duplicate()
		var b: Array = k.get(n, [])
		for i in b.size(): a[i] = float(b[i])
		while a.size() < 5: a.append(0.0)
		return a
	for e in [["h", H], ["hr", HR], ["c", C], ["hd", HD], ["fL", FL], ["fR", FR]]:
		var a: Array = part.call(e[0])
		o[e[1]] = Vector4(a[0], a[1], a[2], a[3])
	o[UP] = Vector4(part.call("fL")[4], part.call("fR")[4], 0, 0)
	for s in [["R", RP], ["L", LP]]:
		var d: Dictionary = BASE[s[0]].merged(k.get(s[0], {}), true)
		if k.has(s[0]) and not k[s[0]].has("y"): d.erase("y")
		var p := v3(d.p)
		var q := aimed(v3(d.get("y", [0, 0, 1])), v3(d.x))
		var e := v3(d.e)
		o[s[1]] = Vector4(p.x, p.y, p.z, 0.0 if d.has("y") and not d.has("free") else 1.0)      # w: nothing said of how it is turned: an empty hand lies as its forearm does
		o[s[1] + 1] = Vector4(q.x, q.y, q.z, q.w)
		o[s[1] + 2] = Vector4(e.x, e.y, e.z, 0)
	return o

## A stroke out of its keys [when, pose]: a key says only what changes. two: both hands on one haft, the left so far below the right.
static func track(keys: Array, two := 0.0) -> Track:
	var T := Track.new()
	T.two = two > 0.0
	var was := {}
	var right := {}
	for key: Array in keys:
		var k: Dictionary = key[1].duplicate()
		if two > 0.0:
			right = right.merged(k.get("R", {}), true)
			var y := v3(right.y)
			var p := v3(right.p) - y.normalized() * two
			k["L"] = {"p": [p.x, p.y, p.z], "y": right.y, "x": right.x, "e": k.get("L", {}).get("e", [0.55, -0.85, 0.1])}
		var m: Dictionary = was.merged(k, true)
		for s in ["R", "L"]:
			if k.has(s) or was.has(s): m[s] = (was.get(s, {}) as Dictionary).merged(k.get(s, {}), true)
		was = m
		T.has_r = T.has_r or k.has("R")
		T.has_l = T.has_l or k.has("L")
		T.has_hd = T.has_hd or k.has("hd")
		var v := vec(m)
		if T.v.size(): twin(T.v[-1], v)
		T.t.append(key[0])
		T.v.append(v)
	return T

## The same turning said the way round that lies nearer to `a`.
static func twin(a: PackedVector4Array, b: PackedVector4Array) -> void:
	if a[RQ].dot(b[RQ]) < 0.0: b[RQ] = -b[RQ]
	if a[LQ].dot(b[LQ]) < 0.0: b[LQ] = -b[LQ]

## Where a track is at u, on a smooth line through its keys.
static func at(T: Track, u: float, o: PackedVector4Array) -> void:
	var n := T.t.size()
	if u <= T.t[0] or u >= T.t[n - 1]:
		var e := T.v[0 if u <= T.t[0] else n - 1]
		for j in N: o[j] = e[j]
		return
	var i := 0
	while T.t[i + 1] < u: i += 1
	var ia := maxi(0, i - 1)
	var id := mini(n - 1, i + 2)
	var a := T.v[ia]
	var b := T.v[i]
	var c := T.v[i + 1]
	var d := T.v[id]
	var w := T.t[i + 1] - T.t[i]
	var s := (u - T.t[i]) / w
	var s2 := s * s
	var s3 := s2 * s
	var h0 := 2.0 * s3 - 3.0 * s2 + 1.0
	var h1 := (s3 - 2.0 * s2 + s) * w / (T.t[i + 1] - T.t[ia]) if i > 0 else 0.0
	var h2 := 3.0 * s2 - 2.0 * s3
	var h3 := (s3 - s2) * w / (T.t[id] - T.t[i]) if i + 2 < n else 0.0
	for j in N: o[j] = b[j] * h0 + (c[j] - a[j]) * h1 + c[j] * h2 + (d[j] - b[j]) * h3
	o[RQ] = o[RQ].normalized()
	o[LQ] = o[LQ].normalized()

# ---------------------------------------------------------------- what is wanted of him this frame

var pose: Pose                   ## the pose over his movements, or none
var k := 20.0                    ## and how it is gone into, taken from it by `take`
var kh := 60.0
var kin := 26.0
var cap := false
var chest := 1.0
var hips := 1.0
var real := 0.0                  ## the time that went by outside, when his own is held still by a blow
var stand := false               ## his feet stay where they are
var yaw := 0.0                   ## the way he faces, and how far his legs' way is off it, by the hips (off) and by the legs alone (leg)
var off := 0.0
var leg := 0.0
var toes := 1.0                  ## so much of the legs' turning (leg) his feet and knees take: an archer goes sideways, and his feet point only half that way
var apart := 0.0                 ## and so far his feet are kept from one another across his way then, one before the other
var level := 0.0                 ## his hips glide instead of rising and falling with each step, 0 to 1
var bides := 0.0                 ## his hips stay where he is and do not wait for his feet as he sets off, 0 to 1: the arrow stays on its mark
var sits := 0.0                  ## his hips are as high as this (sits_at) and not where his steps have them, 0 to 1
var sits_at := 0.0
var tip := Vector3.ZERO          ## he leans that way (x left, z forward), so far in radians: from the hips, the chest a part of it and the eye along the arrow none
var rigid := false               ## he lies, swims or sits: his measure is the figure's own, tilt and all
var rigid2 := false              ## his measure turns with his hips
var stride := 1.0
var glance := 0.0
var wing := 0.0
var poise := 0.0
var least := 0.0
var numb := false
var calm := false
var still := false
var quick := 0.0
var lean := 0.0
var pelvis := 0.0
var twist := 0.0                 ## the chest turned (to the left) and bent back, in radians, for a blow at what is not straight before him
var pitch := 0.0
var look: Variant = null         ## what he looks at, in the world
var out := 11.0
var puff := 1.0
var nod := 0.0
var dy := 0.0
var feet := Vector3.ZERO         ## his feet set further out and up than his movement has them: sitting on what is lower than a bench
var floor_at := Callable()       ## the ground's height at (x, z), when his feet are to follow it
var earth := Callable()          ## and when they are only to stay above it
var gait := 0.0                  ## where in his step he is, for hands that bob
var one_hand := false            ## no shield: a one-handed stroke leaves the left hand alone
var empty_l := false             ## and there is nothing in it: it goes back as the right goes forth
var reach_r := {}                ## a hand led to somewhere: {p, y, x, e: Vector3; w: true if they are the world's; k, m, out, haft; bob, sway, cap; with: so much of the free arm's swing it has; c: said from his chest; cp: its place only; by: carried along as his chest turns}
var reach_l := {}
var kneels := 0.0                  ## so far down on his knees he does what he does standing elsewhere (a low roof): his hands are that much lower too
var laden := 0.0                 ## he has a shield on his arm: how freely it goes with him (1 as he goes about, less before a foe; 0: he has none)
var snap := -1.0                 ## seconds since he raised the shield; it snaps into its place (_snap). -1: it has long been there, or is not up
var step := ""                   ## the gait his legs are in, for the life of his back (src/back.gd): walk, jog, run, sprint, sneak_walk; "" none
var step_u := 0.0                ## where in its movement
var step_up := true              ## his body goes by the same movement
var alive := 1.0                 ## how much of that life there is: 0 for the archer, half under a load
var arms := 1.0                  ## how much of their swing his arms have, where his movement has been quieted (Man.quiet)
var share := 0.3                 ## and how much of it a chest keeps that a pose holds (on guard)
var felt := true                 ## his weight goes over as he changes his pace; not in a dash
var busy_l := false              ## his left hand is about something else than the pose says: it goes where reach_l has it

func clear() -> void:
	pose = null
	stand = false
	rigid = false
	rigid2 = false
	numb = false
	calm = false
	still = false
	off = 0.0
	leg = 0.0
	toes = 1.0
	apart = 0.0
	level = 0.0
	bides = 0.0
	sits = 0.0
	tip = Vector3.ZERO
	stride = 1.0
	glance = 0.0
	wing = 0.0
	poise = 0.0
	least = 0.0
	quick = 0.0
	lean = 0.0
	pelvis = 0.0
	twist = 0.0
	pitch = 0.0
	nod = 0.0
	dy = 0.0
	feet = Vector3.ZERO
	out = 11.0
	puff = 1.0
	look = null
	floor_at = Callable()
	earth = Callable()
	laden = 0.0
	step = ""
	step_up = true
	alive = 1.0
	arms = 1.0
	share = 0.3
	felt = true
	busy_l = false
	snap = -1.0

func take(p: Pose) -> void:
	pose = p
	if p == null: return
	k = p.k
	kh = p.kh
	kin = p.kin
	cap = p.cap
	chest = p.chest
	hips = p.body

# ---------------------------------------------------------------- his state

class Hand:
	var up := 0                  ## his upper arm's bone; shoulder before it, forearm and hand after it
	var side := 1.0
	var gq := Quaternion()       ## the grip in the hand
	var gp := Vector3.ZERO
	var w := 0.0                 ## how far it is led: its turning,
	var wp := 0.0                ## its place,
	var sh := 0.0                ## the shoulder's part in it
	var hs := 0.0                ## the haft
	var ew := 0.0                ## and the elbow
	var p := Vector3.ZERO
	var q := Quaternion()
	var e := Vector3.ZERO
	var out := 0.0
	var known := false           ## where the grip was last, as shown
	var lp := Vector3.ZERO
	var lq := Quaternion()
	var p0 := Vector3.ZERO      ## where it set out from as the shield went up (Body._snap)
	var q0 := Quaternion()
	var off := false
	var holds := 0               ## what is in it, for how a wrist may go: EMPTY, HAFT or BOARD
	var with := Vector3.ZERO
	var slip := 0.0              ## how far a haft is turned in the fist (Fig.hang turns the thing itself so)
	var rode := false            ## it was his chest's the last time (its place said from there), and where that was
	var chest := Transform3D.IDENTITY
	var strays := 0.0            ## how far the thing points from where it was wanted, because no wrist goes there (for the tests)

## The shield on his arm: a weight that is carried along by his chest and his arm's swing, comes a little after them and tips as it goes (_weigh).
class Weight:
	var known := false
	var hand := Vector3.ZERO     ## the middle of the free arm's swing, from the shoulder; of the chest's way; and of its turning
	var mid := Vector3.ZERO
	var yaw := 0.0
	var at := Vector3.ZERO       ## where he was,
	var v := Vector3.ZERO        ## and how fast he has gone of late
	var p := Vector3.ZERO        ## how far it is from where it would hang, and how fast that goes
	var pv := Vector3.ZERO
	var r := Vector3.ZERO        ## how far it is tipped: in its own plane as the arm goes, toward the front, out at the foot
	var rv := Vector3.ZERO
	var k := 0.0                 ## how much of it is seen

class Foot:
	var thigh := 0               ## his thigh's bone; shin, foot and toes after it
	var side := 1.0
	var x := 0.0                 ## where it stands, in the world
	var z := 0.0
	var yaw := 0.0
	var t := -1.0                ## the step it takes, if it does
	var dur := 0.2
	var fx := 0.0
	var fz := 0.0
	var fy := 0.0
	var lift := 0.0
	var away := true
	var d := 0.0                 ## how far before the hips it was last
	var sw := 0.0
	# of this frame
	var ank := Vector3.ZERO      ## where the movements have the ankle, and its turning
	var fq := Quaternion()
	var toe := 0.0
	var wx := 0.0                ## where it ought to stand
	var wz := 0.0
	var wyaw := 0.0
	var wheel := 0.0
	var wlift := 0.0
	var to := Vector3.ZERO       ## where it goes
	# what Footwork asks of it
	var hold := 0.0              ## how firmly it is kept at (hx, hz) in the world,
	var hx := 0.0
	var hz := 0.0
	var hyaw := 0.0
	var flat := 0.0              ## with its sole on the ground there and the heel so far up, in degrees,
	var heel := 0.0
	var rise := 0.0              ## or so far above it
	var knee := 0.0              ## his knee goes the way he faces, whatever the movement says: while one runs over into another the leg may be straight for an instant, and the knee would whirl round
	var clear := 0.0             ## and it is lifted so much more on its way to a place
	var sent := false            ## the step it takes as he stands goes to (tx, tz), from the height h0
	var tx := 0.0
	var tz := 0.0
	var tyaw := 0.0
	var h0 := 0.0
	var rest := Vector2.ZERO     ## he stands with it so far from where the movement has it, in his own measure
	var gy := 0.0

var f: Fig
var S: Fig.Src
var G: Array[Quaternion] = []        ## every bone's turning and place in his own measure
var P := PackedVector3Array()
var rest: Array[Quaternion] = []     ## how each is turned as he stands with his arms out,
var back: Array[Quaternion] = []     ## and that turned round
var offs := PackedVector3Array()
var par := PackedInt32Array()
var own: Array[Quaternion] = []      ## the toes' own rest
var cur := vec({})
var goal := vec({})
var wb := 0.0                        ## how much of the pose is on him: hips and feet, chest, head
var wc := 0.0
var wh := 0.0
var wr := 0.0                        ## and of a blow's hips, while his legs run on under them
var right := Hand.new()
var left := Hand.new()
var swings := 0.0                    ## the side whose foot the pose swings through the air (1 left, -1 right): it is not planted, and takes no step of its own
var weight := Weight.new()
var spine: Back
var steps: Footwork             ## src/footwork.gd, if he has it (the hero)
var foot_l := Foot.new()
var foot_r := Foot.new()
var planted := 0.0
var lag := Vector3.ZERO
var lagged := false
var stood := Vector3.ZERO        ## where he was in the last picture
var mean := Vector3.ZERO
var meant := false
var dip := 0.0
var sunk := 0.0
var t := 0.0
var breath := 0.0
var jolt := Vector3.ZERO
var jolt_v := Vector3.ZERO
var looked := Vector3.ZERO
var look_w := 0.0
var was_look := false
var chest_q := Quaternion()
var faces := 0.0
var glide := Vector3.ZERO        ## where his hips are when they glide (level)
var levelled := false
var by_q := false
var bent_tw := 0.0
var bent_pi := 0.0
var Fq := Quaternion()
var Fp := Vector3.ZERO
var K := Quaternion()                ## from the figure's measure to his own
var Ki := Quaternion()
var _r2 := false

func _init(fig: Fig) -> void:
	f = fig
	S = f.S
	spine = Back.new(S)
	for i in Fig.OWN:
		G.append(S.whole[i].basis.get_rotation_quaternion())
		rest.append(G[i])
		back.append(G[i].inverse())
		P.append(S.whole[i].origin)
		offs.append(S.rest[i].origin)
		par.append(S.par[i])
		own.append(S.rest[i].basis.get_rotation_quaternion())
	for e in [[right, "R", R_ARM, -1.0], [left, "L", L_ARM, 1.0]]:
		var A: Hand = e[0]
		var g: Transform3D = S.grips[e[1]][1]
		A.gq = g.basis.get_rotation_quaternion()
		A.gp = g.origin
		A.up = e[2]
		A.side = e[3]
	foot_l.thigh = L_THIGH
	foot_r.thigh = R_THIGH
	foot_r.side = -1.0

static func ez(a: float, to: float, k: float, dt: float) -> float:
	return to + (a - to) * exp(-k * dt)

## A blow that he feels: chest and head give away from it and spring back. (x, z) the way it pushes him, in the world; much: 1 a light blow
func knock(x: float, z: float, much := 1.0) -> void:
	var d := Fq.inverse() * Vector3(x, 0, z).normalized()
	jolt = Vector3(d.z * 0.16, -d.x * 0.30 + (randf() - 0.5) * 0.1, -d.x * 0.13) * much
	jolt_v = Vector3(d.z * 2.2, -d.x * 3.2, -d.x * 1.6) * much

## Where a bone is in the world.
func world(i: int) -> Vector3:
	return Fp + Fq * (P[i] * f.size)

func from_world(v: Vector3) -> Vector3:
	return Fq.inverse() * (v - Fp) / f.size

func _fk(a: int, b: int) -> void:
	var q := f.q
	for i in range(a, b):
		var p := par[i]
		P[i] = P[p] + G[p] * offs[i]
		G[i] = G[p] * q[i]

## Two bones and their end: the end put at `to`, the joint between them toward `pole`. The first is bone i, the others follow it.
func _limb(i: int, to: Vector3, pole: Vector3, pw: float) -> void:
	var a := P[i]
	var u := P[i + 1] - a
	var v := P[i + 2] - P[i + 1]
	var c := u + v
	var l1 := u.length()
	var l2 := v.length()
	var n := to - a
	var far := n.length()
	if far < 1e-5: return
	n /= far
	var d := clampf(far, 0.10, l1 + l2 - 0.003)
	var ax := c.cross(u)
	if ax.length_squared() < 1e-6:
		ax = c.cross(pole)
		if ax.length_squared() < 1e-8: ax = XX
	ax = ax.normalized()
	var e := acos(clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)) - c.angle_to(u)
	var g := acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0)) - (-u).angle_to(v)
	var A := Quaternion(ax, e)
	var B := Quaternion(ax, g) * A
	u = A * u
	v = B * v
	var s := Quaternion((u + v).normalized(), n)
	u = s * u
	if pw > 0.001:
		var x := u - n * u.dot(n)
		var y := pole - n * pole.dot(n)
		if x.length_squared() > 1e-6 and y.length_squared() > 1e-6: 
			var w := Quaternion(n, atan2(x.cross(y).dot(n), x.dot(y)) * pw)
			s = w * s
			u = w * u
	G[i] = (s * A * G[i]).normalized()
	G[i + 1] = (s * B * G[i + 1]).normalized()
	P[i + 1] = a + u
	P[i + 2] = P[i + 1] + s * v

# ---------------------------------------------------------------- one frame

func tick(dt: float) -> void:
	t += dt
	var q := f.q
	var size := f.size
	var root := f.quaternion
	Fp = f.position
	var y0 := Fp.y
	var was := Fq
	var fyaw := f.rotation.y if rigid2 else yaw
	Fq = root if rigid else Quaternion(UPY, fyaw)
	if rigid2 != _r2:   # his measure turned under his hands: they stay where they are
		_r2 = rigid2
		var d := Fq.inverse() * was
		for A: Hand in [right, left]:
			A.p = d * A.p
			A.lp = d * A.lp
			A.e = d * A.e
			A.q = d * A.q
			A.lq = d * A.lq
	K = (Fq.inverse() * root).normalized()
	Ki = K.inverse()
	var going := wrapf(yaw + off + leg - fyaw, -PI, PI)      # the way his legs go, in his own measure,
	faces = wrapf(yaw + off + leg * toes - fyaw, -PI, PI)    # and the way his feet point

	# 1. the pose asked for, eased from what it was
	var on := pose != null
	var pd := maxf(dt, real) if numb else dt
	if on:
		var to := goal
		if pose.track: at(_which(), pose.u, goal)
		else: to = pose.v
		var e := 1.0 if wc < 0.02 and wb < 0.02 else 1.0 - exp(-k * pd)
		var fr := to[RQ]
		var fl := to[LQ]
		if cur[RQ].dot(fr) < 0.0: fr = -fr
		if cur[LQ].dot(fl) < 0.0: fl = -fl
		for j in N: cur[j] += (to[j] - cur[j]) * e
		cur[RQ] = fr
		cur[LQ] = fl
		cur[RP] = to[RP]      # the hands have an easing of their own
		cur[RE] = to[RE]
		cur[LP] = to[LP]
		cur[LE] = to[LE]
	wc = ez(wc, chest if on else 0.0, kin if on else out, pd)
	wb = ez(wb, hips if on and (stand or pose.free) else 0.0, kin if on else out, pd)
	wr = ez(wr, hips if on and pose.track and pose.track.rides_r and not stand and not pose.free else 0.0, kin if on else out, pd)
	if wr < 0.004: wr = 0.0
	wh = ez(wh, 1.0 if on and pose.head > 0.0 else 0.0, 14.0, dt)
	if wc < 0.004: wc = 0.0
	if wb < 0.004: wb = 0.0
	if wh < 0.004: wh = 0.0

	# 2. where the movements have his feet, and the legs turned toward the way he goes
	var gl := 0.0 if wc > 0.05 else glance
	var look_round := gl > 0.01
	G[0] = K * q[0]
	P[0] = K * f.at
	_fk(1, 9)
	var g_chest := Quaternion()
	var g_head := Quaternion()
	if look_round:
		_fk(9, 14)
		g_chest = G[SPINE2] * back[SPINE2]
		g_head = G[HEAD] * back[HEAD]
	var legs_turn := absf(leg) > 0.002
	var turn := Quaternion(UPY, leg)
	var turn_foot := Quaternion(UPY, leg * toes)
	for o: Foot in [foot_l, foot_r]:
		var i := o.thigh
		o.ank = P[i + 2]
		o.fq = G[i + 2]
		o.toe = P[i + 3].y - o.ank.y
		if legs_turn:
			o.ank = P[i] + turn * (o.ank - P[i])
			o.fq = turn_foot * o.fq
			if apart > 0.0:      # going sideways one foot passes before the other, not through it
				var n := turn * XX
				var d := (P[i] - P[0]).dot(n)
				o.ank += n * (o.side * maxf(absf(d), apart) - d)
	var fly := 0.0
	var longer := stride > 1.001
	if longer or stride < 0.999:   # a longer stride: the feet reach further before and behind the hips; a shorter one, going back
		var sx := sin(going)
		var sz := cos(going)
		for o: Foot in [foot_l, foot_r]:
			var j := P[o.thigh]
			var d := (o.ank.x - j.x) * sx + (o.ank.z - j.z) * sz
			o.ank.x += sx * d * (stride - 1.0)
			o.ank.z += sz * d * (stride - 1.0)
			if longer: o.ank.y += maxf(0.0, o.ank.y - 0.15) * (stride - 1.0) * 0.6
			else:   # backwards the foot that swings is lifted over the grass
				o.sw = ez(o.sw, 1.0 if d < o.d - 0.002 else 0.0, 22.0, dt)
				o.ank.y += (1.0 - stride) / 0.2 * 0.075 * o.sw * maxf(0.0, cos(clampf(d / 0.40, -1.0, 1.0) * 1.57))
			o.d = d
		if longer:   # and he flies between two steps
			var lo := minf(foot_l.ank.y, foot_r.ank.y) - ANKLE
			var m := (stride - 1.0) / 0.19
			fly = smoothstep(0.0, 1.0, (lo + 0.015) / 0.06) * m
			for o: Foot in [foot_l, foot_r]: o.ank.y += 0.045 * fly + 0.12 * m * clampf(-o.d / 0.45, 0.0, 1.0) * clampf((o.ank.y - ANKLE) / 0.12, 0.0, 1.0)
	if wr > 0.0:      # he steps out into a blow
		var sx := sin(going)
		var sz := cos(going)
		for o: Foot in [foot_l, foot_r]:
			var d := ((o.ank.x - P[o.thigh].x) * sx + (o.ank.z - P[o.thigh].z) * sz) * 0.35 * wr
			o.ank.x += sx * d
			o.ank.z += sz * d

	# 3. the hips
	var hp := P[0]
	var hq := G[0] * back[0]
	if calm:   # at rest: less sway, one leg straight, the chest up
		if not meant:
			mean = hp
			meant = true
		if not look_round: mean = mean.lerp(hp, 1.0 - exp(-0.5 * dt))
		hp.x += (mean.x * 0.6 - hp.x) * 0.66
		hp.z += (mean.z - hp.z) * 0.66
	if wb > 0.0:
		var h := cur[H]
		hp = hp.lerp(Vector3(h.x, 0.945 + h.y, h.z), wb)
		hq = hq.slerp(ypr(cur[HR].x, cur[HR].y, cur[HR].z), wb)
	if wr > 0.0:      # a blow on the move: his legs run on, and the hips turn and sink into it over them
		var h := cur[H]
		hp += Vector3(h.x, h.y * 0.55, h.z * 0.45) * wr
		hq = ypr(cur[HR].x * 0.72 * wr, cur[HR].y * wr, cur[HR].z * wr) * hq
	if pelvis != 0.0: hq = ypr(0, pelvis, 0) * hq
	spine.bears = laden > 0.0
	spine.tick(dt, Fp, Fq, "" if rigid else step, step_u, alive, step_up, wc, share, felt and not rigid, wrapf(yaw + off - fyaw, -PI, PI))
	if steps: steps.weigh(dt, self)
	var lives := spine.live and not rigid
	if lives:
		hq = Quaternion.from_euler(spine.v[0] * (1.0 - wb)) * hq
		hp += spine.shift * (1.0 - wb)
	if look_round:
		if meant: hp = hp.lerp(mean, 0.75 * gl)
		hq = hq.slerp(Quaternion(), 0.75 * gl)
	if level > 0.0:
		if not levelled: glide = hp
		glide = glide.lerp(hp, 1.0 - exp(-1.6 * dt))
		hp = hp.lerp(glide, level)
	levelled = level > 0.0
	if sits > 0.0: hp.y = lerpf(hp.y, sits_at, sits)
	if tip != Vector3.ZERO: hp += tip * 0.42
	if poise > 0.0: hp.x += sin(t * 2.42) * 0.0125 * poise
	if least > 0.0 and hp.y < least + 0.10: hp.y = least + 0.10 * exp((hp.y - least - 0.10) / 0.10)
	hp.y += 0.035 * fly + dy
	if planted > 0.02 and lagged:      # his feet stand where they stood in the last picture, and he has gone on since: without that he set off with a jerk, forth and back in two pictures
		var on_ := Fq.inverse() * (stood - Fp) / size
		var by := lag + on_ if on_.length_squared() < 0.09 else lag
		hp.x += clampf(by.x, -0.12, 0.12) * planted * (1.0 - bides)
		hp.z += clampf(by.z, -0.12, 0.12) * planted * (1.0 - bides)
	stood = Fp
	if legs_turn or wb > 0.0 or wr > 0.0 or pelvis != 0.0 or look_round or lives: G[0] = (hq * rest[0]).normalized()

	# 4. the feet: planted where he stands, following the ground where he goes
	var ground := floor_at.is_valid()
	var standing := stand and ground
	planted = ez(planted, 1.0 if standing else 0.0, 30.0 if standing else 22.0, dt)
	if planted < 0.01: planted = 0.0
	var by_foot := planted > 0.0 or wb > 0.0 or standing
	var cs := cos(fyaw) * size
	var sn := sin(fyaw) * size
	for o: Foot in [foot_l, foot_r]:
		var p := o.ank
		o.wyaw = fyaw + faces
		o.wheel = 0.0
		o.wlift = o.ank.y - ANKLE
		if by_foot:
			var over := (o.fq * back[o.thigh + 2]) * XX      # by the line across it: a foot that is kicked up behind him points backward and down, and was turned right round as he stopped
			o.wyaw = fyaw + atan2(-over.z, over.x)
			if Footwork.off:
				var fwd := (o.fq * back[o.thigh + 2]) * ZZ
				o.wyaw = fyaw + atan2(fwd.x, fwd.z)
		if wb > 0.0:
			var c := cur[FL if o.side > 0.0 else FR]
			var up := cur[UP].x if o.side > 0.0 else cur[UP].y
			p.x += (c.x - p.x) * wb
			p.z += (c.y - p.z) * wb
			o.wyaw += wrapf(yaw + c.z * D - o.wyaw, -PI, PI) * wb
			o.wheel = c.w * wb
			o.wlift = o.wlift * (1.0 - wb) + (up + sin(clampf(c.w, 0.0, 70.0) * D) * 0.115) * wb
		o.wlift = maxf(0.0, o.wlift)
		o.wx = Fp.x + p.x * cs + p.z * sn
		o.wz = Fp.z + p.z * cs - p.x * sn
		if standing and o.rest != Vector2.ZERO:
			var by := o.rest * (1.0 - wb)
			o.wx += by.x * cs + by.y * sn
			o.wz += by.y * cs - by.x * sn
		if o.side == swings:
			o.x = o.wx
			o.z = o.wz
			o.yaw = o.wyaw
			o.t = -1.0
		if look_round and planted > 0.5 and not o.away and o.t < 0.0 and Vector2(o.wx - o.x, o.wz - o.z).length() < 0.22:   # further: somebody has pushed him, and he steps after
			o.wx = o.x
			o.wz = o.z
			o.wyaw = o.yaw
			o.wheel = 0.0
			o.wlift = 0.0
	if standing: _steps(dt)
	else:
		foot_l.away = true
		foot_r.away = true
	var mx := 0.0
	var mz := 0.0
	var low := 0.0
	var led := maxf(planted, wb)
	if steps: steps.feet(dt, self, hp)
	for o: Foot in [foot_l, foot_r]:
		var lift := (cur[UP].x if o.side > 0.0 else cur[UP].y) * wb
		var px := o.wx
		var pz := o.wz
		if planted > 0.0:
			if o.t >= 0.0:
				o.t += dt
				var u := minf(1.0, o.t / o.dur)
				var e := u * u * (3.0 - 2.0 * u)
				o.x = o.fx + ((o.tx if o.sent else o.wx) - o.fx) * e
				o.z = o.fz + ((o.tz if o.sent else o.wz) - o.fz) * e
				o.yaw = o.fy + wrapf((o.tyaw if o.sent else o.wyaw) - o.fy, -PI, PI) * e
				lift += sin(PI * u) * o.lift + (o.h0 * (1.0 - u) * (1.0 - u) if o.sent else 0.0)
				if u >= 1.0: o.t = -1.0
			mx += (o.x - o.wx) * 0.5
			mz += (o.z - o.wz) * 0.5
			px += (o.x - px) * planted
			pz += (o.z - pz) * planted
		if o.hold > 0.0:
			px += (o.hx - px) * o.hold
			pz += (o.hz - pz) * o.hold
		o.gy = clampf((floor_at.call(px, pz) - y0) / size, -0.42, 0.42) if ground else 0.0
		var yc := maxf(ANKLE + o.wlift if wb > 0.0 else o.ank.y, 0.04 if longer else -9.0)
		var yp := ANKLE + lift + sin(minf(1.2, o.wheel * D)) * 0.115
		# a foot in the air goes as on the flat, and takes to the ground's height only as it comes down to it; else he kneels uphill and kicks his heel up downhill
		var near := lerpf(1.0 - smoothstep(0.04, 0.28, o.ank.y - ANKLE), 1.0, led)
		if o.gy > 0.0: near = maxf(near, smoothstep(0.0, 0.25, o.ank.x * sin(going) + o.ank.z * cos(going)))      # but one that goes forward uphill is lifted with the hill
		var y1 := o.gy * near + yc + (yp - yc) * planted
		if o.hold > 0.0: y1 = lerpf(y1, o.gy + ANKLE + o.rise + sin(o.heel * D) * 0.115 * o.flat, o.hold) + o.clear
		# no toe goes into the ground
		if ground or earth.is_valid():
			var gr: float = o.gy if ground else (earth.call(px, pz) - y0) / size
			y1 += clampf(gr + 0.012 - (y1 + o.toe * (1.0 - led) - (ANKLE - 0.012) * led), 0.0, 0.35)
		px -= Fp.x
		pz -= Fp.z
		o.to = Vector3((px * cs - pz * sn) / (size * size), y1, (px * sn + pz * cs) / (size * size))
		if feet != Vector3.ZERO: o.to += feet / size
		low = minf(low, o.gy * near)
	if planted > 0.0:
		lag = Vector3((mx * cs - mz * sn) / (size * size), 0, (mx * sn + mz * cs) / (size * size))
		lagged = true
	dip = ez(dip, low * lerpf(0.30 + 0.70 * planted, 0.80, bides) if ground else 0.0, 14.0, dt)
	hp.y += dip
	# a leg is no longer than it is: the hips come down to a foot set far out
	var short := 0.0
	if ground or wb > 0.0:
		for o: Foot in [foot_l, foot_r]:
			var j := hp + G[0] * offs[o.thigh]
			var hz := minf(LEG * 0.96, Vector2(o.to.x - j.x, o.to.z - j.z).length())
			short = maxf(short, j.y - o.to.y - sqrt(LEG * LEG - hz * hz))
	sunk = ez(sunk, clampf(short, 0.0, maxf(lerpf(0.07, 0.4, led), (steps.gives if steps else 0.20) * maxf(foot_l.flat, foot_r.flat))), 40.0, dt)      # on the move hardly: the foot meets the ground a little later instead of him squatting at every step
	hp.y -= sunk
	P[0] = hp
	_fk(1, 9)
	if ground or planted > 0.0 or legs_turn or wb > 0.0 or wr > 0.0 or longer or look_round or lives or least > 0.0 or feet != Vector3.ZERO:
		for o: Foot in [foot_l, foot_r]: _leg(o, maxf(led, o.flat), going, fyaw, y0, ground, size)

	# 5. the chest: where the pose or the aim wants it, whatever the hips do under it
	var st := minf(0.033, real if real > 0.0 else dt)
	var shaken := jolt.length_squared() + jolt_v.length_squared() > 1e-7
	if shaken:
		jolt_v = (jolt_v + jolt * -260.0 * st) * exp(-15.0 * st)
		jolt += jolt_v * st
	breath += dt * puff
	var br := sin(breath * 2.2) * (1.0 if still else 0.4)
	hq = G[0] * back[0]
	if look_round:
		g_chest = g_chest.slerp(Quaternion(), 0.55 * gl)
		var i := SPINE
		for part: float in [0.34, 0.68, 1.0]:
			_put(i, hq.slerp(g_chest, part), 1.0)
			i += 1
		var a := g_chest.angle_to(g_head)   # no further round than a neck goes
		if a > 1.15: g_head = g_chest.slerp(g_head, 1.15 / a)
		_put(NECK, g_chest.slerp(g_head, 0.5), 1.0)
		_put(HEAD, g_head, 1.0)
	elif wc > 0.0:
		var cq := Quaternion()
		if on and pose.by_q or by_q and not on:
			if on: chest_q = pose.q
			by_q = true
			cq = ypr(0, -br * 0.8, 0) * chest_q
		else:
			by_q = false
			cq = ypr(cur[C].x, cur[C].y - br * 0.8, cur[C].z)
		if on:
			bent_tw = twist
			bent_pi = pitch
		if bent_tw != 0.0 or bent_pi != 0.0: cq = Quaternion(UPY, bent_tw) * Quaternion(XX, -bent_pi) * cq
		var over := Quaternion()
		if tip != Vector3.ZERO:
			over = Quaternion(Vector3(tip.z, 0, -tip.x).normalized(), tip.length())
			cq = Quaternion().slerp(over, 0.5) * cq
		var i := SPINE
		for part: float in [0.34, 0.68, 1.0]:
			_put(i, Quaternion().slerp(over, 1.0 - part) * hq.slerp(cq, part), wc)
			i += 1
		_fk(NECK, L_SHOULDER)
	else: _fk(SPINE, L_SHOULDER)
	if shaken or lean != 0.0 or still:
		var third := Quaternion.from_euler(Vector3((jolt.x + lean) / 3.0, jolt.y / 3.0, jolt.z / 3.0))
		if shaken or lean != 0.0:
			_turn(SPINE, third)
			_turn(SPINE1, third)
		_turn(SPINE2, third * Quaternion(XX, -br * 0.012 * (1.0 - wc) - (0.045 if calm else 0.0)))
		_fk(NECK, L_SHOULDER)
		if shaken: _turn(HEAD, Quaternion.from_euler(Vector3(jolt.x * 0.6, jolt.y * 0.4, 0)))

	if lives: spine.bend(self, wc)

	# 6. the head: at what matters, no further round than a neck goes
	if look != null:
		looked = (look as Vector3) if not was_look else looked.lerp(look, 1.0 - exp(-9.0 * dt))
		was_look = true
	look_w = ez(look_w, 1.0 if look != null else 0.0, 6.0, dt)
	if look_w < 0.004: 
		look_w = 0.0
		was_look = look != null
	var hw := maxf(maxf(look_w, wh), wc * (0.0 if on and pose.head == 0.0 else 0.85))
	if hw > 0.01:
		var c := G[SPINE2] * back[SPINE2]
		var e := c * ZZ
		var cy := atan2(e.x, e.z)
		var y := cur[HD].x * D * wh
		var p := cur[HD].y * D * wh - bent_pi * 0.45 * wc
		if look_w > 0.01:
			var to := from_world(looked) - Vector3(0, 1.6, 0)
			y += (atan2(to.x, to.z) - y) * look_w
			p += (clampf(-atan2(to.y, Vector2(to.x, to.z).length()), -0.5, 0.6) - p) * look_w
		y = cy + clampf(wrapf(y - cy, -PI, PI), -1.05, 1.05)
		var h := Quaternion.from_euler(Vector3(p, y, 0))
		_put(NECK, c.slerp(h, 0.5), hw)
		_put(HEAD, h, hw)
	if nod != 0.0:
		_turn(NECK, Quaternion(XX, nod * 0.5))
		_fk(HEAD, L_SHOULDER)
		_turn(HEAD, Quaternion(XX, nod * 0.5))

	# 7. the arms
	if lives: spine.shoulders(self, 0.4 if laden > 0.0 else 1.0, 1.0)
	_fk(L_SHOULDER, Fig.OWN)
	if lives: spine.arms(self, arms)
	var T := _which() if on else null
	right.holds = HAFT if f.held.has("R") else EMPTY
	left.holds = BOARD if laden > 0.0 else HAFT if f.held.has("L") or left.hs > 0.5 else EMPTY
	_arm(right, reach_r, on and (T.has_r if T else pose.has_r), RP, dt, T.rides_r if T else on and pose.rides)
	_arm(left, reach_l, on and not busy_l and (T.has_l and not (T.one and one_hand) if T else pose.has_l), LP, dt, T.rides_l if T else on and pose.rides)
	q[0] = (Ki * G[0]).normalized()
	f.at = Ki * P[0]

func _which() -> Track:
	return pose.track.bare if empty_l and pose.track and pose.track.bare else pose.track

## A bone turned so from its rest, whatever its parent does; by the part w.
func _put(i: int, to: Quaternion, w: float) -> void:
	var p := par[i]
	var l := (G[p].inverse() * to * rest[i]).normalized()
	if w < 0.999: l = f.q[i].slerp(l, w)
	f.q[i] = l
	P[i] = P[p] + G[p] * offs[i]
	G[i] = G[p] * l

## A bone turned further, in his measure, from how it hangs on its parent.
func _turn(i: int, by: Quaternion) -> void:
	var p := par[i]
	P[i] = P[p] + G[p] * offs[i]
	G[i] = (by * (G[p] * f.q[i])).normalized()
	f.q[i] = (G[p].inverse() * G[i]).normalized()

## Which foot steps after him, when he has turned or was moved where he stands.
func _steps(dt: float) -> void:
	var worst: Foot = null
	var we := 0.0
	for o: Foot in [foot_l, foot_r]:
		if planted < 0.06 or o.away:
			o.x = o.wx
			o.z = o.wz
			o.yaw = o.wyaw
			o.t = -1.0
			o.away = false
		var er := Vector2(o.wx - o.x, o.wz - o.z).length()
		if er > 0.95:
			o.x = o.wx
			o.z = o.wz
			o.yaw = o.wyaw
			o.t = -1.0
		var e := er + absf(wrapf(o.wyaw - o.yaw, -PI, PI)) * 0.16
		if o.t < 0.0 and e > we:
			we = e
			worst = o
	if steps and steps.halt(dt, self): return
	var busy := foot_l.t >= 0.0 or foot_r.t >= 0.0
	var late := foot_l.t > 0.5 * foot_l.dur or foot_r.t > 0.5 * foot_r.dur
	if worst and we > 0.085 + 0.05 * quick and (not busy or late and we > 0.26):
		worst.t = 0.0
		worst.fx = worst.x
		worst.fz = worst.z
		worst.fy = worst.yaw
		worst.dur = clampf(0.24 - we * 0.14, 0.13, 0.24) * (0.67 if quick > 0.0 else 1.0)
		worst.lift = clampf(0.035 + we * 0.16, 0.04, 0.13)

func _leg(o: Foot, led: float, going: float, fyaw: float, y0: float, ground: bool, size: float) -> void:
	var q := f.q
	var i := o.thigh
	var fy := o.hyaw if o.flat > 0.0 else o.yaw if planted > 0.5 else o.wyaw
	var heel := maxf(o.wheel, o.heel if o.flat > 0.0 else 0.0)
	var ky := faces + wrapf(fy - fyaw - faces, -PI, PI) * led * 0.75
	var s := sin(ky)
	var c := cos(ky)
	var wide := o.side * 0.12 * led
	var high := clampf((o.to.y - o.gy - ANKLE - 0.15) / 0.35, 0.0, 1.0) * 1.8 if o.side == swings else 0.0      # in a kick the knee leads, and points up
	_limb(i, o.to, Vector3(s + wide * c, high, c - wide * s).normalized() if high > 0.0 else Vector3(s + wide * c, 0, c - wide * s), 0.35 + 0.65 * maxf(led, o.knee))
	q[i] = (G[0].inverse() * G[i]).normalized()
	q[i + 1] = (G[i].inverse() * G[i + 1]).normalized()
	# the sole on the slope it stands on
	var sole := o.fq
	if led > 0.0: sole = sole.slerp(Quaternion(UPY, fy - fyaw) * Quaternion(XX, heel * D) * rest[i + 2], led)
	if ground:
		var down := 1.0 - clampf((o.to.y - o.gy - ANKLE) / 0.12, 0.0, 1.0)
		if down > 0.0:
			var a := (o.yaw if planted > 0.0 else fyaw + faces)
			var sx := sin(a)
			var sz := cos(a)
			var x := Fp.x + (o.to.x * cos(fyaw) + o.to.z * sin(fyaw)) * size
			var z := Fp.z + (o.to.z * cos(fyaw) - o.to.x * sin(fyaw)) * size
			var fore: float = atan2(floor_at.call(x + sx * 0.12, z + sz * 0.12) - floor_at.call(x - sx * 0.12, z - sz * 0.12), 0.24)
			var over: float = atan2(floor_at.call(x + sz * 0.12, z - sx * 0.12) - floor_at.call(x - sz * 0.12, z + sx * 0.12), 0.24)
			a -= fyaw
			sx = sin(a)
			sz = cos(a)
			sole = Quaternion(Vector3(sx, 0, sz), clampf(over, -0.45, 0.45) * down) * Quaternion(Vector3(sz, 0, -sx), -clampf(fore, -0.6, 0.6) * down) * sole
	G[i + 2] = sole.normalized()
	q[i + 2] = (G[i + 1].inverse() * G[i + 2]).normalized()
	if led > 0.0:   # the toes stay on the ground as the heel comes up
		var toe := q[i + 3].slerp(own[i + 3], led)
		if heel > 1.0: toe = G[i + 2].inverse() * Quaternion(Vector3(c, 0, -s), -heel * D * 0.8 * led) * G[i + 2] * toe
		q[i + 3] = toe.normalized()

const SHARE := 0.11              ## how much of the free arm's swing is left to the arm with the shield on it
const GIVES := 0.012             ## how far it stays behind for each metre a second he gains
const HEFT := 0.22               ## and how much of his chest's way up and down it does not follow
const PLACE := Vector2(340.0, 37.0)     ## its spring and its damping: it comes a little after him and is there, and never swings past (Robin, 2026-12-29: "Makes the arm look like jelly")
const TIP := Vector2(260.0, 32.0)

## The shield goes with him: a strong arm, bent, carries it by his chest and has no more than a tenth of a free arm's swing. It weighs: it follows his bobbing by three parts in four, and gives a
## little as he starts, stops, springs and lands. Robin, 2026-12-28: "The shield looks weird when you run, cause its completely still while the character moves"; and the day after, of what that
## became: "Its also moving too much when walking/running." So it lies between the two, and nearer to still.
## much: how much of it is seen now. hand: where the movements have the hand.
## rides: its place is said from his chest, so it has his chest's way already.
func _weigh(A: Hand, hand: Vector3, much: float, dt: float, rides := false) -> void:
	var W := weight
	if dt < 1e-4: return
	var c := P[SPINE2]
	var h := hand - P[A.up]
	var e := (G[SPINE2] * back[SPINE2]) * ZZ
	var cy := atan2(e.x, e.z)
	var v := (Fp - W.at) / dt
	W.at = Fp
	if not W.known or v.length_squared() > 400.0:      # new on his arm, or he was set down somewhere else
		W.known = v.length_squared() <= 400.0
		W.hand = h
		W.mid = c
		W.yaw = cy
		W.v = v if W.known else Vector3.ZERO
		W.p = Vector3.ZERO
		W.pv = Vector3.ZERO
		W.r = Vector3.ZERO
		W.rv = Vector3.ZERO
		return
	var u := 1.0 - exp(-2.5 * dt)
	W.hand = W.hand.lerp(h, u)
	W.mid = W.mid.lerp(c, u)
	W.yaw = lerp_angle(W.yaw, cy, u)
	W.v = W.v.lerp(v, 1.0 - exp(-8.0 * dt))
	W.k = ez(W.k, much, 9.0 if much > W.k else 24.0, dt)
	var arm := h - W.hand
	var to := ((c - W.mid) * (-HEFT if rides else 0.9 - HEFT) + arm * SHARE + (Fq.inverse() * (W.v - v) * GIVES).limit_length(0.05)).limit_length(0.12)
	var s := minf(dt, 1.0 / 30.0)
	W.pv += ((to - W.p) * PLACE.x - W.pv * PLACE.y) * s
	W.p += W.pv * s
	var tip := Vector3(-0.20 * arm.z, (0.0 if rides else wrapf(cy - W.yaw, -PI, PI)) - 0.10 * arm.z, -0.12 * W.pv.y).clampf(-0.3, 0.3)
	W.rv += ((tip - W.r) * TIP.x - W.rv * TIP.y) * s
	W.r += W.rv * s

const LOCK := 0.15               ## so long after the button the shield is home, and stops dead
const RINGS := 0.17              ## and so long it quivers after that

## The shield raised (Robin, 2026-12-28: "it would feel nice if the shield kinda snaps in place when pressing mouse2"): it is on its way at once, is flung the last half of it, faster and faster,
## stops dead, and gives a short jerk on past its place, the way it came, so that it is seen from behind him too. By the rules it has been up since the button.
func _snap(A: Hand, tp: Vector3, tq: Quaternion) -> void:
	if not A.off:
		A.off = true
		var W := weight
		var tip := Quaternion(UPY, W.r.y * W.k) * Quaternion(XX, W.r.x * W.k) * Quaternion(ZZ, W.r.z * W.k)
		A.p0 = (A.lp - W.p * W.k) if A.known else A.p
		A.q0 = (tip.inverse() * A.lq).normalized() if A.known else A.q
	A.w = 1.0
	A.wp = 1.0
	var u := minf(1.0, snap / LOCK)
	var e := 0.34 * smoothstep(0.0, 0.6, u) + 0.66 * pow(u, 5.0)
	var s := maxf(0.0, snap - LOCK)
	var j := sin(s * TAU * 7.0) * exp(-s * 15.0)
	A.p = A.p0.lerp(tp, e) + ((tp - A.p0).limit_length(0.5) * 0.16 + Vector3(0, 0.03, 0.04)) * j
	A.q = (Quaternion(XX, 0.12 * j) * A.q0.slerp(tq, e)).normalized()
	if s > 0.0:
		var by := tq * A.q0.inverse()
		if by.w < 0.0: by = -by
		var an := minf(by.get_angle(), 1.5)
		if an > 0.05: A.q = (Quaternion(by.get_axis().normalized(), an * 0.16 * j) * A.q).normalized()

enum {EMPTY, HAFT, BOARD}
const BENT := 50.0 * D           ## as far as a wrist bends to the palm or the back of the hand,
const TO_THUMB := 28.0 * D       ## to the thumb,
const TO_LITTLE := -40.0 * D     ## to the little finger,
const SLIPS := 18.0 * D          ## and a haft turns in the fist besides
const TURNS := 80.0 * D          ## so far the forearm turns either way

## How a hand can be at the end of a forearm that points along n, when what it holds is to be turned as Q: gives back the turning the thing gets, and sets A.slip. (Robin, 2026-12-28, of his hand: "It bends weird".)
## A haft is to point as it is told, but may be turned about itself; a shield is to face as it is told, but may be turned in its own plane; so the hand always lies along the forearm as near as it can.
func _wrist(A: Hand, Q: Quaternion, n: Vector3) -> Quaternion:
	A.slip = 0.0
	A.strays = 0.0
	if A.holds == HAFT:
		var y := Q * UPY
		var x := Q * XX
		var th := y.angle_to(n)
		var easy := 70.0 * D      # the haft across the palm, the hand straight (Fig._hands)
		var over := th - easy
		A.slip = clampf(over * 0.32, -SLIPS, SLIPS)
		var to := _soften(over - A.slip, TO_LITTLE, TO_THUMB) + A.slip + easy
		var m := y - n * y.dot(n)
		if m.length_squared() < 1e-6: m = x - n * x.dot(n)
		m = m.normalized()
		if absf(to - th) > 0.001:
			y = (n * cos(to) + m * sin(to)).normalized()
			A.strays = absf(to - th)
		var flat := n - y * n.dot(y)      # the edge along the forearm: the hand not bent
		var much := flat.length()
		if much < 0.02: return aimed(y, x)
		flat /= much
		x = (x - y * x.dot(y)).normalized()
		var a := flat.signed_angle_to(x, y)
		var b := BENT * sin(a)      # turned the wrong way about it comes round of itself, and never jumps
		return aimed(y, flat.rotated(y, lerpf(a, b, smoothstep(0.05, 0.35, much))))
	if A.holds == BOARD:
		var z := Q * ZZ
		var lie := n.dot(z)
		var a := asin(clampf(lie, -1.0, 1.0))
		var b := _soften(a, -34.0 * D, 34.0 * D)
		var flat := n - z * lie
		if flat.length_squared() < 1e-6: return Q
		flat = flat.normalized()
		var x := Q * XX
		if absf(a - b) > 0.001:
			z = (n * sin(b) + (z - n * lie).normalized() * cos(b)).normalized()
			flat = (n - z * n.dot(z)).normalized()
			A.strays = absf(a - b)
			x = (x - z * x.dot(z)).normalized()
		x = flat.rotated(z, 0.35 * sin(flat.signed_angle_to(x, z)))
		return Basis(x, z.cross(x), z).get_rotation_quaternion()
	var h := Q * Vector3(0.940, 0.342, 0)
	var a := h.angle_to(n)
	if a < 0.02: return Q
	var ax := h.cross(n)
	if ax.length_squared() < 1e-8: ax = Q * UPY
	Q = (Quaternion(ax.normalized(), a - BENT * sin(a)) * Q).normalized()
	# and the forearm is turned no further round than it goes: the thumb lies to the side the elbow bends to, or so far from it
	var to := P[A.up] - P[A.up + 1]
	to -= n * to.dot(n)
	var th := Q * Vector3(-0.342, 0.940, 0)
	th -= n * th.dot(n)
	if to.length() < 0.03 or th.length() < 0.2: return Q
	var ro := to.normalized().signed_angle_to(th.normalized(), n)
	if absf(ro) < TURNS: return Q
	var no := signf(ro) * TURNS * (PI - absf(ro)) / (PI - TURNS)
	return (Quaternion(n, (no - ro) * smoothstep(0.03, 0.10, to.length())) * Q).normalized()

## Kept between two bounds, and slowed as it comes near them.
static func _soften(a: float, lo: float, hi: float) -> float:
	const NEAR := 10.0 * D
	if a > hi - NEAR: return hi - NEAR * exp(-(a - hi + NEAR) / NEAR)
	if a < lo + NEAR: return lo + NEAR * exp((a - lo - NEAR) / NEAR)
	return a

## How ill a hand sits that holds the thing turned as Q, with the elbow at e and the wrist at w; 0: as it likes.
func _ill(A: Hand, Q: Quaternion, a: Vector3, e: Vector3, w: Vector3) -> float:
	var n := (w - e).normalized()
	var o := 0.0
	var thumb: Vector3
	if A.holds == HAFT:
		var y := Q * UPY
		var s := y.angle_to(n) - 70.0 * D
		s = maxf(0.0, maxf(s - 26.0 * D, -44.0 * D - s)) / (16.0 * D)
		o = s * s
		thumb = y - n * y.dot(n)
	else:
		var z := Q * ZZ
		var s := maxf(0.0, absf(asin(clampf(n.dot(z), -1.0, 1.0))) - 14.0 * D) / (16.0 * D)
		o = s * s
		thumb = z.cross(n)
	var to := a - e
	to -= n * to.dot(n)
	var k := to.length()
	var b := thumb.length()
	if k > 0.02 and b > 0.1:
		var r := maxf(0.0, acos(clampf(to.dot(thumb) / (k * b), -1.0, 1.0)) - TURNS * 0.85) / (24.0 * D)
		o += r * r * smoothstep(0.02, 0.12, k) * smoothstep(0.1, 0.45, b)
	return o

## The elbow's way, `pole`, turned round the line from shoulder to wrist to where the hand sits well, if it does not: a mean of all it could have, each weighed by how well the hand would sit and how near
## it is to the way that was asked for; so it never jumps.
func _elbow(A: Hand, Q: Quaternion, w: Vector3, pole: Vector3) -> Vector3:
	if A.holds == EMPTY: return pole
	var a := P[A.up]
	var l1 := offs[A.up + 1].length()
	var l2 := offs[A.up + 2].length()
	var n := w - a
	var d := clampf(n.length(), 0.10, l1 + l2 - 0.003)
	n = n.normalized()
	var x := pole - n * pole.dot(n)
	if x.length_squared() < 1e-4: return pole
	x = x.normalized()
	var c := (l1 * l1 + d * d - l2 * l2) / (2.0 * d)
	var h := sqrt(maxf(0.0, l1 * l1 - c * c))
	var m := a + n * c
	var ill := _ill(A, Q, a, m + x * h, w)
	if ill < 0.004: return x
	var high := 0.06 + 0.18 * smoothstep(0.08, 0.26, w.y - a.y)      # with his hand over his head the elbow goes up beside it
	var z := n.cross(x)
	var sum := Vector3.ZERO
	for j in range(-6, 7):
		var f := j * 18.0 * D
		var to := x * cos(f) + z * sin(f)
		var e := m + to * h
		# never up past his ear, nor into his ribs
		var no := maxf(0.0, e.y - a.y - high) * 14.0 + maxf(0.0, 0.10 - A.side * (e.x - P[SPINE2].x)) * (1.0 - smoothstep(0.10, 0.22, e.z - P[SPINE2].z)) * 14.0
		sum += to * exp(-(minf(_ill(A, Q, a, e, w), 30.0) + 1.3 * (1.0 - cos(f)) + no) * 1.6)
	if sum.length_squared() < 1e-12: return x
	return x.lerp(sum.normalized(), smoothstep(0.0, 0.35, ill))

func _arm(A: Hand, r: Dictionary, posed: bool, at_: int, dt: float, rides := false) -> void:
	var up := A.up
	var hand := up + 2
	if wing > 0.01:
		_turn(up, Quaternion(ZZ, A.side * wing * 0.44))
		_fk(up + 1, hand + 1)
	# where the movements have it, to start from and to go home to
	var cq := G[hand] * A.gq
	var cp := P[hand] + G[hand] * A.gp
	var led := posed or not r.is_empty()
	if not led: A.hs = A.hs * exp(-13.0 * dt) if A.hs > 0.02 else 0.0      # and it has let go of the haft
	var heavy := A.side > 0.0 and laden > 0.0
	var chest := Transform3D(Basis((G[SPINE2] * back[SPINE2]).normalized()), P[SPINE2])
	if heavy and spine.live: chest.basis = Basis(spine.steady()) * chest.basis
	var on_chest: bool = rides if posed else r.has("c")
	var loose: bool = A.side > 0.0 and not heavy and (rides and (_which().free if pose.track else pose.haft == 0.0) if posed else r.has("by"))      # empty, or with a torch in it, and with a part in the blow
	if A.side > 0.0:
		if A.rode and (loose or on_chest and heavy):      # it has gone with his chest since the last picture; what is left to do is seen from there
			var by := chest * A.chest.affine_inverse()
			var turn := by.basis.get_rotation_quaternion()
			var all := 1.0 if loose else minf(1.0, 0.24 * dt * 60.0 / maxf(1e-4, turn.get_angle()))      # as he throws himself into a blow it is not flung round in one picture
			turn = Quaternion().slerp(turn, all)
			A.p = A.p.lerp(by * A.p, all)
			A.e = turn * A.e
			A.q = (turn * A.q).normalized()
		A.rode = on_chest or loose or posed and pose.sway      # on guard it stands still before him, and goes with his chest from the blow's first moment
		A.chest = chest
	if heavy: _weigh(A, cp, laden * (0.75 if posed and pose.sway and not pose.track else 1.0 if not posed and r.has("swing") else 0.0), dt, on_chest)
	elif A.side > 0.0:
		weight.known = false
		weight.k = 0.0
	if not led and A.w * exp(-13.0 * dt) < 0.012:
		A.w = 0.0
		A.wp = 0.0
		A.ew = 0.0
		A.sh = 0.0
		A.slip = 0.0
		A.known = true
		A.lp = cp
		A.lq = cq
		return
	var kk := 14.0
	var m := 1.0
	var tp := Vector3.ZERO
	var tq := Quaternion()
	var te := Vector3.ZERO
	var by_p := false
	var by_e := false
	var haft := 0.0
	var slow := false
	var outward := 0.0
	var easy := 0.0
	var goes := false              # what he holds before him goes with him as he throws himself forward (Footwork)
	var swung := Vector3.ZERO      # and what it has of the free arm's own swing
	if posed:
		kk = minf(kh, 22.0) if heavy and rides else minf(kh, 20.0) if loose else kh      # the shield is no blade: it comes to its place by his chest at its own pace, and so does an empty hand
		slow = cap
		var v := cur[at_]
		tp = Vector3(v.x, v.y, v.z)
		if A.holds == EMPTY: easy = v.w
		v = cur[at_ + 1]
		tq = Quaternion(v.x, v.y, v.z, v.w)
		v = cur[at_ + 2]
		te = Vector3(v.x, v.y, v.z)
		if rides:
			var b := (G[SPINE2] * back[SPINE2]).normalized()
			tp = P[SPINE2] + b * tp
			tq = b * tq
			te = b * te
		elif pitch != 0.0 or twist != 0.0:
			var b := Quaternion(UPY, twist) * Quaternion(XX, -pitch)
			tp = b * (tp - Vector3(0, 0.95, 0)) + Vector3(0, 0.95, 0)
			tq = b * tq
			te = b * te
		if steps and not rides and steps.leans: goes = true
		by_p = true
		by_e = true
		if pose.sway: tp.y += sin(breath * 2.2) * 0.008
		if A.side > 0.0: haft = pose.haft
		if A.side > 0.0 and pose.track and pose.track.two:      # both hands on the one haft, as it lies now
			var a := cur[RP]
			var b := cur[LP]
			var c := cur[RQ]
			haft = (Quaternion(c.x, c.y, c.z, c.w).normalized() * UPY).dot(Vector3(b.x - a.x, b.y - a.y, b.z - a.z))
	elif led:
		var worldly: bool = r.has("w")
		var Fi := Fq.inverse()
		kk = r.get("k", 14.0)
		m = r.get("m", 1.0)
		slow = r.has("cap")
		outward = r.get("out", 0.0)
		if not r.has("y"): easy = 1.0      # nothing said of how the hand is turned (his shield struck aside while a hand is led): it stays as it is
		if A.side > 0.0: haft = r.get("haft", 0.0)
		# no edge given: the least turning from how the hand is
		if easy > 0.0: tq = cq
		else: tq = aimed(r.y, r.x) if r.has("x") else aimed(r.y, (Fq if worldly else Quaternion()) * cq * XX)
		if worldly and easy == 0.0: tq = Fi * tq
		if r.has("p"):
			by_p = true
			tp = from_world(r.p) if worldly else r.p
			goes = steps and steps.leans and not worldly and not on_chest and not r.has("cp")
			if r.has("bob"):
				var g := gait * TAU
				tp.z -= cos(g) * 0.055 * r.bob * A.side
				tp.y += cos(g * 2.0) * 0.016 * r.bob
			if r.has("sway"): tp.y += sin(breath * 2.2) * 0.008
		if r.has("e"):
			by_e = true
			te = Fi * (r.e as Vector3) if worldly else r.e
		if on_chest:
			tp = chest * tp
			tq = (chest.basis.get_rotation_quaternion() * tq).normalized()
			te = chest.basis * te
		elif r.has("cp"):      # only its place is his chest's, and the thing itself is held as steady as before
			tp = chest * tp
			te = chest.basis * te
		if r.has("with"): swung = (cp - tp) * float(r["with"])
	if goes:
		tp = steps.thrown * (tp - Vector3(0, 0.95, 0)) + Vector3(0, 0.95 - steps.sunk, 0)
		tq = steps.thrown * tq
		te = steps.thrown * te
		if A.known:      # and at once: it is not drawn after his chest
			A.p = steps.more * (A.p - Vector3(0, 0.95, 0)) + Vector3(0, 0.95 - steps.deeper, 0)
			A.q = (steps.more * A.q).normalized()
			A.e = steps.more * A.e
	if by_p and not on_chest and not r.has("cp") and not r.has("w"): tp.y -= kneels
	if led and A.w < 0.02:   # it starts from where the hand is, and is led from there
		A.q = A.lq if A.known else cq
		A.p = A.lp if A.known else cp
		A.w = m
		A.wp = 0.0
		A.sh = 0.0
		if by_e: A.e = te
	A.w = ez(A.w, m if led else 0.0, maxf(kk, 24.0) if led else 13.0, dt)
	if led:
		var e := 1.0 - exp(-kk * (maxf(dt, real) if numb else dt))
		var span := dt * 60.0
		var an := A.q.angle_to(tq)
		A.q = A.q.slerp(tq, minf(e, 0.61 * span / an) if slow and an > 0.01 else e).normalized()
		if by_p:
			if A.wp < 0.03:
				A.p = A.lp if A.known else cp
				A.wp = 1.0
			var d := A.p.distance_to(tp)
			A.p = A.p.lerp(tp, minf(e, 0.18 * span / d) if slow and d > 0.01 else e)
		if A.side > 0.0 and heavy and posed and snap >= 0.0 and snap < LOCK + RINGS: _snap(A, tp, tq)
		elif A.side > 0.0: A.off = false
		if haft != 0.0 and by_p:   # the left hand lies on the shaft, wherever the right has it
			A.hs += (1.0 - A.hs) * (1.0 - exp(-22.0 * dt))
			var rq := right.lq
			var on_it := right.lp + rq * Vector3(0, haft, 0)
			if posed and (pose.askew or pose.track and pose.track.askew):
				var a := cur[RP]
				var b := cur[LP]
				var c := cur[RQ]
				var d := cur[LQ]
				var ci := Quaternion(c.x, c.y, c.z, c.w).normalized().inverse()
				on_it = right.lp + rq * (ci * Vector3(b.x - a.x, b.y - a.y, b.z - a.z))
				rq = (rq * ci * Quaternion(d.x, d.y, d.z, d.w).normalized()).normalized()
			A.p = A.p.lerp(on_it, A.hs)
			A.q = A.q.slerp(rq, A.hs).normalized()
			if A.known and A.hs < 0.97:
				var d := A.p.distance_to(A.lp)
				if d > 0.20 * span: A.p = A.lp.lerp(A.p, 0.20 * span / d)
		else: A.hs = 0.0
		if by_e: A.e = te if A.ew < 0.03 else A.e.lerp(te, e)
		A.out = outward
	A.wp = ez(A.wp, 1.0 if led and by_p else 0.0, maxf(kk, 24.0) if led and by_p else 14.0, dt)
	A.sh = ez(A.sh, 1.0 if led and by_p else 0.0, 20.0, dt)
	A.ew = ez(A.ew, 1.0 if led and by_e else 0.0, 24.0, dt)
	var q := f.q
	var Q := cq.normalized().slerp(A.q, minf(1.0, A.w))      # how what he holds is to be turned
	if heavy: Q = (Quaternion(UPY, weight.r.y * weight.k) * Quaternion(XX, weight.r.x * weight.k) * Quaternion(ZZ, weight.r.z * weight.k) * Q).normalized()
	var Gi := A.gq.inverse()
	var HQ := (Q * Gi).normalized()
	var wp := A.w * A.wp
	var shared := false
	if wp > 0.004:
		A.with = A.with.lerp(swung, 1.0 - exp(-24.0 * dt))
		var p := cp.lerp(A.p + A.with, wp)
		if heavy: p += weight.p * weight.k
		var wrist := p - HQ * A.gp
		if wp > 0.3:   # the shoulder goes a little with the hand
			var a := P[up] - P[up - 1]
			var b := wrist - P[up - 1]
			var ax := a.cross(b)
			var much := minf(0.30, maxf(0.0, a.angle_to(b) - 0.9) * 0.30 + maxf(0.0, p.distance_to(P[up]) - 0.55) * 0.9) * wp * A.sh
			if much > 0.001 and ax.length_squared() > 1e-9:
				_turn(up - 1, Quaternion(ax.normalized(), much))
				_fk(up, hand + 1)
		var pole := A.e if A.ew > 0.01 else UPY
		var pw := A.ew * wp if A.ew > 0.01 else 0.0
		_limb(up, wrist, pole, pw)
		if easy > 0.0:
			A.q = A.q.slerp((G[up + 1] * q[hand] * A.gq).normalized(), minf(1.0, easy)).normalized()
			Q = cq.normalized().slerp(A.q, minf(1.0, A.w))
		var n := (P[hand] - P[up + 1]).normalized()
		shared = A.side > 0.0 and A.hs > 0.0      # his left hand on a haft the right one holds: its fist is closed round it as its own forearm comes, and it lies on it exactly
		if shared: Q = Q.slerp(aimed(Q * UPY, n), A.hs).normalized()
		if pw > 0.0: pole = _elbow(A, Q, wrist, pole)
		HQ = (_wrist(A, Q, n) * Quaternion(ZZ, -A.slip) * Gi).normalized()
		wrist = p - HQ * A.gp
		_limb(up, wrist, pole, pw)
		for i in (5 if shared else 0):
			n = (P[hand] - P[up + 1]).normalized()
			Q = Q.slerp(aimed(Q * UPY, n), A.hs).normalized()
			HQ = HQ.slerp((_wrist(A, Q, n) * Quaternion(ZZ, -A.slip) * Gi).normalized(), 0.55).normalized()
			wrist = p - HQ * A.gp
			_limb(up, wrist, pole, pw)
		if A.out != 0.0 and A.ew <= 0.5:
			var far := wrist - P[up]
			if far.length_squared() > 1e-6:
				var b := Quaternion(far.normalized(), A.out * wp)
				G[up] = b * G[up]
				G[up + 1] = b * G[up + 1]
				P[up + 1] = P[up] + b * (P[up + 1] - P[up])
		q[up] = (G[up - 1].inverse() * G[up]).normalized()
	# the turning of the wrist shared with the forearm
	var ax := (P[hand] - P[up + 1]).normalized()
	var held := _wrist(A, Q, ax)
	if shared: held = (HQ * A.gq * Quaternion(ZZ, A.slip)).normalized()
	else: HQ = (held * Quaternion(ZZ, -A.slip) * Gi).normalized()
	G[hand] = G[up + 1] * q[hand]
	var d := HQ * G[hand].inverse()
	if d.w < 0.0: d = -d
	var tw := 2.0 * atan2(d.x * ax.x + d.y * ax.y + d.z * ax.z, d.w)
	G[up + 1] = (Quaternion(ax, clampf(tw, -1.9, 1.9) * 0.45) * G[up + 1]).normalized()
	q[up + 1] = (G[up].inverse() * G[up + 1]).normalized()
	G[hand] = HQ
	q[hand] = (G[up + 1].inverse() * HQ).normalized()
	A.known = true
	A.lp = P[hand] + HQ * A.gp
	A.lq = held
