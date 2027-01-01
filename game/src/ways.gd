class_name Ways
extends RefCounted
## How the other people stand, strike and work: the tables src/man.gd goes by, written as in src/strokes.gd (x to his left, y up, z before him; metres and degrees).
## First the men with weapons, then the village's people.

const FL := [0.15, 0.27, 6, 0]
const FR := [-0.17, -0.24, -38, 0]
## Three places for his shield, so far from each other that he who fights him sees at once which it is (Robin, 2026-12-28: he "wait til his shield is down"): it hangs by his thigh and leaves his breast bare,
static var _shield := Strokes._with(Strokes.board(0.38, 0.86, 0.13, 64), [0.75, -0.3, -0.6])
## it is thrown wide as he draws back and strikes, for then he can be struck,
static var WIDE := led(Strokes._with(Strokes.board(0.54, 1.10, -0.02, 84, 8), [0.6, -0.7, -0.4]), 15.0)
static var AWAY := led(Strokes._with(Strokes.board(0.52, 1.00, -0.16, 104), [0.6, -0.5, -0.7]), 26.0)

static func _stand(p: Dictionary, k := 13.0, kh := 16.0) -> Body.Pose:
	return Strokes._still(p, {"k": k, "kh": kh, "kin": 11.0, "sway": 1})

## On his feet before an enemy, by what he carries.
static var STAND := {
	"sword": _stand({"h": [0, -0.085, 0], "hr": [-20, 4, 0], "c": [-18, 10, 0], "fL": FL, "fR": FR, "R": {"p": [-0.37, 1.20, 0.10], "y": [0.12, 0.80, 0.58], "x": [0, -0.58, 0.8], "e": [-0.75, -0.6, -0.4]}, "L": _shield}),
	"axe": _stand({"h": [0, -0.085, 0], "hr": [-20, 4, 0], "c": [-18, 10, 0], "fL": FL, "fR": FR, "R": {"p": [-0.38, 1.24, 0.02], "y": [-0.10, 0.92, -0.10], "x": [0, 0.1, 0.99], "e": [-0.8, -0.5, -0.3]}, "L": _shield}),
	"spear": _stand({"h": [0, -0.085, 0], "hr": [-20, 4, 0], "c": [-18, 10, 0], "fL": FL, "fR": FR, "R": {"p": [-0.31, 1.12, -0.02], "y": [0.13, 0.10, 0.98], "x": [0, -0.98, 0.1], "e": [-0.6, -0.4, -0.8]}, "L": _shield}),
	"club": _stand({"h": [0, -0.06, -0.03], "hr": [-16, 1, 0], "c": [-20, 4, 0], "fL": FL, "fR": FR, "R": {"p": [-0.36, 1.33, 0.00], "y": [-0.10, 0.86, -0.45], "x": [0, 0.45, 0.88], "e": [-0.8, -0.5, -0.2]}, "L": {"p": [0.26, 1.16, 0.38], "y": [-0.3, 0.7, 0.6], "x": [-0.2, 0.7, -0.7], "e": [0.5, -0.85, -0.2]}}),
	"twin": _stand({"h": [0, -0.13, 0.03], "hr": [-14, 10, 0], "c": [-10, 24, 0], "fL": [0.19, 0.27, 12, 0], "fR": [-0.21, -0.24, -34, 0], "R": {"p": [-0.46, 1.02, 0.24], "y": [-0.25, 0.62, 0.74], "x": [0, -0.74, 0.62], "e": [-0.85, -0.3, -0.4]}, "L": {"p": [0.44, 0.98, 0.34], "y": [0.15, 0.62, 0.77], "x": [0, -0.77, 0.62], "e": [0.85, -0.3, -0.4]}}),
	"bow": _stand({"h": [0, -0.04, 0], "hr": [-24, 2, 0], "c": [-26, 4, 0], "fL": FL, "fR": FR, "L": {"p": [0.27, 1.00, 0.30], "y": [-0.25, 0.92, 0.30], "x": [0.2, -0.2, 0.95], "e": [0.7, -0.7, -0.2]}, "R": {"p": [-0.06, 1.02, 0.30], "y": [0.6, 0.4, 0.7], "x": [0, -0.8, 0.5], "e": [-0.7, -0.7, -0.2]}}),
	## Spent: what comes after a blow that has not ended it: the weapon low, the shield fallen away, the mouth open. This is when to strike
	"spent": _stand({"h": [0, -0.12, 0.05], "hr": [8, 8, 0], "c": [14, 24, 2], "hd": [0, -8], "fL": [0.15, 0.34, 6, 0], "fR": [-0.17, -0.24, -36, 10], "R": {"p": [-0.02, 0.82, 0.44], "y": [0.12, -0.62, 0.77], "x": [0, -0.77, -0.62], "e": [-0.7, -0.6, 0]}, "L": Strokes._with(Strokes.board(0.42, 0.96, 0.10, 66), [0.6, -0.2, -0.8])}, 9.0, 9.0),
}
## The same with nothing on his left arm: that hand is up before him too, or hangs bent when he is spent, and is not dead at his side
static var _bares := {}
static func bare(p: Body.Pose) -> Body.Pose:
	if _bares.has(p): return _bares[p]
	var q := Strokes.without(p, "L")
	var o := Body.Pose.new()
	for k in ["k", "kh", "kin", "chest", "body", "head", "has_r", "haft", "sway"]: o.set(k, q.get(k))
	o.v = p.v.duplicate()
	var l := Body.vec({"L": {"p": [0.29, 0.96, 0.27], "e": [0.55, -0.75, -0.4]} if p == STAND.spent else {"p": [0.23, 1.12, 0.35], "e": [0.50, -0.85, -0.2]}})
	for j in 3: o.v[Body.LP + j] = l[Body.LP + j]
	o.has_l = true
	_bares[p] = o
	return o
## and it is up: before him from his eyes to his thighs, he crouched behind it with his chin down. Quicker than the hero's own.
const LIFT := 0.05      ## so much higher than the hero's (Strokes.board_at)
static var WALL := _wall()

static func _wall() -> Body.Pose:
	var p := Strokes._still({"h": [0, -0.14, 0.03], "hr": [-24, 6, 0], "c": [-24, 15, 0], "hd": [0, 2], "fL": [0.16, 0.32, 4, 0], "fR": [-0.18, -0.28, -42, 0],
		"R": {"p": [-0.38, 1.10, 0.02], "y": [-0.05, 0.86, 0.40], "x": [0.1, -0.42, 0.88], "e": [-0.75, -0.6, -0.4]}, "L": Strokes.board(0.02, 1.15 + LIFT, 0.42, 6)}, {})
	p.k = 30.0
	p.kh = 60.0
	return p

# ---------------------------------------------------------------- strokes of theirs

## The spear with one hand, the shield before him: drawn back under the arm, driven straight out with a long step, and home.
static var STAB := _with_bare([
	[0.00, {"h": [-0.02, -0.11, -0.09], "hr": [-44, 2, 0], "c": [-54, 4, 0], "fL": [0.14, 0.30, 0, 0], "fR": [-0.18, -0.28, -58, 0], "R": {"p": [-0.33, 1.16, -0.30], "y": [0.12, 0.05, 0.99], "x": [0, -0.99, 0.05], "e": [-0.4, -0.2, -1]}, "L": Strokes.board(0.06, 1.14, 0.38, 2)}],
	[0.18, {"h": [0, -0.12, 0.02], "hr": [-26, 5, 0], "c": [-30, 8, 0], "fL": [0.14, 0.46, 2, 0], "R": {"p": [-0.29, 1.18, 0.16], "y": [0.10, 0.04, 0.99], "e": [-0.5, -0.4, -0.8]}}],
	[0.33, {"h": [0.01, -0.17, 0.17], "hr": [0, 9, 0], "c": [16, 16, 0], "fL": [0.14, 0.60, 4, 0], "fR": [-0.17, -0.34, -32, 30], "R": {"p": [-0.07, 1.26, 0.74], "y": [0.02, -0.02, 1], "x": [0, -1, 0], "e": [-0.7, -0.6, 0]}, "L": Strokes._with(Strokes.board(0.40, 1.02, 0.02, 74), [0.7, -0.3, -0.8])}],
	[0.46, {"R": {"p": [-0.08, 1.25, 0.72]}}],
	[0.74, {"h": [0, -0.12, 0.06], "hr": [-14, 6, 0], "c": [-10, 11, 0], "fR": [-0.17, -0.30, -38, 8], "R": {"p": [-0.24, 1.16, 0.24], "y": [0.08, 0.02, 1], "e": [-0.6, -0.4, -0.7]}, "L": Strokes.board(0.26, 1.08, 0.26, 40)}],
	[1.00, {"h": [0, -0.10, 0.02], "hr": [-18, 5, 0], "c": [-18, 11, 0], "fL": [0.14, 0.40, 4, 0], "R": {"p": [-0.29, 1.10, 0.06]}, "L": _shield}]],
	{0.0: [[0.20, 1.20, 0.38], [0.6, -0.8, 0]], 0.18: [[0.28, 1.14, 0.30], [0.5, -0.8, -0.3]], 0.33: [[0.42, 1.08, 0.04], [0.3, -0.9, -0.5]], 0.74: [[0.33, 1.04, 0.20], [0.5, -0.85, -0.3]], 1.0: [[0.24, 1.10, 0.33], [0.5, -0.85, -0.2]]})
## The shield's own blow.
static var BASH := Body.track([
	[0, {"h": [0, -0.12, -0.08], "hr": [-6, 4, 0], "c": [26, 8, 0], "fL": FL, "fR": FR, "R": {"p": [-0.38, 1.10, 0.02], "y": [-0.1, 0.7, 0.7], "x": [0, -0.7, 0.7], "e": [-0.7, -0.6, -0.4]}, "L": Strokes.board(0.16, 1.14, 0.24, 26)}],
	[0.35, {"h": [0, -0.10, 0.18], "hr": [-22, 8, 0], "c": [-34, 18, 0], "fL": [0.14, 0.50, 4, 0], "fR": [-0.17, -0.30, -32, 26], "L": Strokes.board(0.02, 1.22, 0.62, 4, 6)}],
	[1, {"h": [0, -0.09, 0.04], "hr": [-20, 5, 0], "c": [-20, 10, 0], "L": _shield}]])
## Thrown off his balance: a parry, a broken guard, a great blow. Back on his heels with his arms wide, then folded over himself until he has his breath.
static var REEL := Body.track([
	[0.00, {"h": [0, -0.06, -0.10], "hr": [6, -10, 4], "c": [18, -22, 8], "hd": [10, -16], "fL": [0.17, 0.26, 10, 0, 0.10], "fR": [-0.18, -0.30, -30, 0], "R": {"p": [-0.62, 1.42, -0.04], "y": [-0.55, 0.75, -0.30], "x": [0.2, 0.3, 0.9], "e": [-0.6, -0.6, -0.5]}, "L": Strokes._with(Strokes.board(0.58, 1.30, 0.02, 82, 24), [0.7, -0.6, -0.4])}],
	[0.16, {"h": [0, -0.12, -0.20], "hr": [10, -12, 6], "c": [24, -26, 10], "fL": [0.17, 0.10, 12, 0], "fR": [-0.20, -0.46, -40, 0], "R": {"p": [-0.66, 1.20, -0.10]}, "L": Strokes._with(Strokes.board(0.60, 1.10, -0.06, 90, 16), [0.7, -0.6, -0.4])}],
	[0.45, {"h": [0, -0.17, -0.06], "hr": [2, 12, 0], "c": [6, 34, 2], "hd": [0, 14], "R": {"p": [-0.28, 0.80, 0.30], "y": [-0.10, -0.66, 0.74], "x": [0, -0.74, -0.66], "e": [-0.8, -0.4, -0.3]}, "L": Strokes._with(Strokes.board(0.42, 0.86, 0.16, 62, -14), [0.7, -0.4, -0.6])}],
	[0.80, {"h": [0, -0.14, -0.02], "hr": [-4, 12, 0], "c": [-4, 30, 0], "hd": [0, 2]}],
	[1.00, {"h": [0, -0.10, 0], "hr": [-14, 6, 0], "c": [-12, 14, 0], "hd": [0, 0], "R": {"p": [-0.34, 1.02, 0.18], "y": [0, 0.3, 0.95], "x": [0, -0.95, 0.3]}, "L": Strokes.board(0.24, 1.04, 0.28, 36)}]])
## A light blow taken: he gives with it, and what he holds drops a hand's breadth.
static var JAR := Body.track([
	[0, {"h": [0, -0.10, -0.09], "hr": [-10, -2, 2], "c": [-4, -12, -8], "hd": [14, 12], "fL": FL, "fR": FR, "R": {"p": [-0.42, 0.98, 0.10], "y": [-0.2, 0.30, 0.93], "x": [0, -0.93, 0.3], "e": [-0.7, -0.6, -0.4]}, "L": Strokes.board(0.32, 0.98, 0.20, 48)}],
	[0.45, {"h": [0, -0.14, -0.07], "hr": [-12, 6, 0], "c": [-14, 18, -4], "hd": [4, 6]}],
	[1, {"h": [0, -0.10, 0], "hr": [-18, 4, 0], "c": [-18, 11, 0], "hd": [0, 0], "R": {"p": [-0.37, 1.12, 0.10], "y": [0, 0.6, 0.8], "x": [0, -0.8, 0.6]}, "L": Strokes.board(0.18, 1.06, 0.32, 28)}]])

## The other way about: what the right did the left does.
static func _flip(v: PackedVector4Array) -> PackedVector4Array:
	var o := v.duplicate()
	o[Body.H].x *= -1.0
	for i: int in [Body.HR, Body.C]:
		o[i].x *= -1.0
		o[i].z *= -1.0
	o[Body.HD].x *= -1.0
	for e: Array in [[Body.FL, Body.FR], [Body.FR, Body.FL]]:
		var a := v[e[1]]
		o[e[0]] = Vector4(-a.x, a.y, -a.z, a.w)
	o[Body.UP] = Vector4(v[Body.UP].y, v[Body.UP].x, 0, 0)
	for e: Array in [[Body.RP, Body.LP], [Body.LP, Body.RP]]:
		var p := v[e[1]]
		var q := Quaternion(v[e[1] + 1].x, v[e[1] + 1].y, v[e[1] + 1].z, v[e[1] + 1].w).normalized()
		var el := v[e[1] + 2]
		var y := q * Vector3.UP
		var x := q * Vector3.RIGHT
		var r := Body.aimed(Vector3(-y.x, y.y, y.z), Vector3(-x.x, x.y, x.z))
		o[e[0]] = Vector4(-p.x, p.y, p.z, p.w)
		o[e[0] + 1] = Vector4(r.x, r.y, r.z, r.w)
		o[e[0] + 2] = Vector4(-el.x, el.y, el.z, 0)
	return o

static func _track(t: PackedFloat32Array, v: Array[PackedVector4Array], from: Body.Track) -> Body.Track:
	var o := Body.Track.new()
	o.t = t
	o.v = v
	for i in range(1, v.size()): Body.twin(v[i - 1], v[i])
	o.has_r = true
	o.has_l = true
	o.has_hd = from.has_hd
	o.rides_r = from.rides_r
	o.rides_l = from.rides_l
	return o

static func _mirror(T: Body.Track) -> Body.Track:
	var v: Array[PackedVector4Array] = []
	for k in T.v: v.append(_flip(k))
	var o := _track(T.t, v, T)
	o.rides_r = T.rides_l
	o.rides_l = T.rides_r
	return o

## A stroke, and the same for one who has no shield: when, where his empty hand is and the way of its elbow.
static func _with_bare(keys: Array, hand: Dictionary) -> Body.Track:
	var T := Body.track(keys)
	var other := keys.map(func(k: Array) -> Array:
		var q: Dictionary = k[1].duplicate()
		q.erase("L")
		if hand.has(k[0]): q["L"] = {"p": hand[k[0]][0], "e": hand[k[0]][1]}
		return [k[0], q])
	T.bare = Body.track(other)
	return T

## With an axe in each hand: the left held back while the right strikes, the same the other way about, and both at once from over his head.
static func _twin_blows() -> Dictionary:
	var held := Body.vec({"L": {"p": [0.36, -0.14, 0.14], "y": [0.10, 0.60, 0.80], "x": [0, -0.80, 0.60], "e": [0.8, -0.4, -0.5]}})      # from his chest, as the right hand is
	var one: Array[PackedVector4Array] = []
	for k: PackedVector4Array in Strokes.TRACK.cut1.v:
		var c := k.duplicate()
		for j in 3: c[Body.LP + j] = held[Body.LP + j]
		one.append(c)
	var both: Array[PackedVector4Array] = []
	for k: PackedVector4Array in Strokes.TRACK.cut3.v:
		var c := k.duplicate()
		var m := _flip(k)
		for j in 3: c[Body.LP + j] = m[Body.LP + j]
		c[Body.RP].x -= 0.12
		c[Body.LP].x += 0.12
		both.append(c)
	var right := _track(Strokes.TRACK.cut1.t, one, Strokes.TRACK.cut1)
	right.rides_l = true
	var two := _track(Strokes.TRACK.cut3.t, both, Strokes.TRACK.cut3)
	two.rides_l = true
	return {"right": right, "left": _mirror(right), "both": two}
static var TWIN := {}      ## made when it is first wanted: Strokes may be read in after this script, and has no TRACK until then

## The stroke a blow of src/foes.gd is made with. w: what he carries.
static func stroke(A: Dictionary, w: String) -> Body.Track:
	if A.get("bash"): return BASH
	if A.get("thrust"): return STAB
	var c: String = A.clip.c
	if w == "twin" and TWIN.is_empty(): TWIN = _twin_blows()
	if w == "twin": return TWIN.both if c == "overhead" else TWIN.left if c == "attack2" else TWIN.right
	if c == "overhead": return Strokes.TRACK.club if w == "club" else Strokes.TRACK.cut3
	return Strokes.TRACK.cut2 if c == "attack2" else Strokes.TRACK.cut1

# ---------------------------------------------------------------- what is carried as he goes

static func _slab(n: Vector3, f: Vector3, p: Vector3, k: float, more: Dictionary) -> Dictionary:
	return {"p": p, "x": f, "y": f.cross(n), "e": Vector3(0.45, -0.55, -0.7), "k": k}.merged(more)

const _ELBOW_R := Vector3(-0.7, -0.6, -0.4)
const _ELBOW_L := Vector3(0.7, -0.6, -0.4)
## Running: the shield up by his ribs, the weapon forward
static var RUN := {
	"arm": _slab(Vector3(0.80, 0.10, 0.60), Vector3(-0.60, 0.02, 0.80), Vector3(0.26, 1.14, 0.34), 14.0, {"swing": 1.0}),
	"sword": {"p": Vector3(-0.27, -0.20, 0.27), "y": Vector3(-0.14, 0.26, 0.96), "x": Vector3(0, -0.96, 0.26), "k": 16.0, "m": 0.80, "e": Vector3(-0.45, -0.75, -0.45), "with": 0.6, "cp": true},      # by the hip, with a share of the arm's swing, as the hero's (Stance.HIGH)
	"axe": {"p": Vector3(-0.27, -0.20, 0.27), "y": Vector3(-0.16, 0.40, 0.90), "x": Vector3(0, -0.90, 0.40), "k": 16.0, "m": 0.80, "e": Vector3(-0.45, -0.75, -0.45), "with": 0.6, "cp": true},
	"axeL": {"p": Vector3(0.27, -0.20, 0.27), "y": Vector3(0.16, 0.40, 0.90), "x": Vector3(0, -0.90, 0.40), "k": 16.0, "m": 0.80, "e": Vector3(0.45, -0.75, -0.45), "with": 0.6, "cp": true},
	"club": {"p": Vector3(-0.27, -0.20, 0.27), "y": Vector3(-0.16, 0.40, 0.90), "x": Vector3(0, -0.90, 0.40), "k": 16.0, "m": 0.80, "e": Vector3(-0.45, -0.75, -0.45), "with": 0.6, "cp": true},
	"spear": {"p": Vector3(-0.30, -0.33, 0.21), "y": Vector3(0.04, 0.18, 0.98), "x": Vector3(0, -0.98, 0.18), "k": 16.0, "e": Vector3(-0.5, -0.7, -0.5), "with": 0.35, "cp": true},
	"bow": {"p": Vector3(0.32, 0.98, 0.16), "y": Vector3(-0.1, 0.45, 0.88), "x": Vector3(0.1, -0.88, 0.45), "k": 12.0, "e": _ELBOW_L, "bob": 1.0},
}
## At ease with it
static var EASY_WITH := {
	"arm": _slab(Vector3(0.96, 0.10, 0.26), Vector3(-0.22, -0.55, 0.80), Vector3(0.36, 0.95, 0.20), 12.0, {"sway": 1.0, "swing": 1.0}),
	"sword": {"y": Vector3(-0.12, -0.42, 0.90), "x": Vector3(0, -0.90, -0.42), "k": 10.0, "m": 0.85},
	"axe": {"y": Vector3(-0.12, -0.30, 0.95), "x": Vector3(0, -0.95, -0.3), "k": 10.0, "m": 0.85},
	"club": {"y": Vector3(-0.12, -0.42, 0.90), "x": Vector3(0, -0.90, -0.42), "k": 10.0, "m": 0.85},
	"spear": {"p": Vector3(-0.36, 1.06, 0.20), "y": Vector3(-0.04, 0.98, 0.18), "x": Vector3(0, -0.18, 0.98), "k": 10.0, "e": _ELBOW_R, "bob": 0.4, "sway": 1.0},
	"bow": {"p": Vector3(0.36, 0.84, 0.10), "y": Vector3(0, 0.35, 0.94), "x": Vector3(0.1, -0.94, 0.35), "k": 10.0, "e": _ELBOW_L, "bob": 0.4},
}

# ---------------------------------------------------------------- the village's people

## A hand reaching out: thumb up, or palm down, or palm up
const UPT := {"y": [0, 1, 0], "x": [0, 0, 1]}

static func _down(s: String) -> Dictionary:
	return {"y": [1 if s == "R" else -1, 0.1, 0], "x": [0, -0.1, 1]}

static func _palm(s: String) -> Dictionary:
	return {"y": [-0.85 if s == "R" else 0.85, 0.5, 0.1], "x": [0.25 if s == "R" else -0.25, 0.1, 1]}

static func _to(s: String, x: float, y: float, z: float, o: Variant = null, e: Variant = null) -> Dictionary:
	var d := {"p": [x, y, z], "e": e if e != null else [-0.7 if s == "R" else 0.7, -0.75, -0.2]}
	d.merge(o if o != null else _down(s))
	return d

## The same as a hand led (Body.reach_r, reach_l).
static func led(d: Dictionary, k := 14.0) -> Dictionary:
	return {"p": Body.v3(d.p), "y": Body.v3(d.y), "x": Body.v3(d.x), "e": Body.v3(d.e), "k": k}

static func _round(n: int, f: Callable) -> Body.Track:
	var L := []
	for i in n + 1: L.append([i / float(n), f.call(i)])
	return Body.track(L)

## One of them; where a stroke of his own is meant it is named, and looked up the first time (see TWIN).
static func does(work: String) -> Array:
	var W: Array = DO[work]
	if W[1] is String: W[1] = Strokes.TRACK[W[1]]
	return W

## What they do, each as a round: [seconds, track, seconds of it he rests at the end, how often it goes in the rest]
static var DO := {
	"weave": [3.4, Body.track([
		[0, {"h": [0, -0.02, 0], "hr": [0, 3, 0], "c": [-9, 6, 0], "fL": [0.15, 0.10, 12, 0], "fR": [-0.17, -0.08, -22, 0], "R": _to("R", -0.34, 1.22, 0.40), "L": _to("L", 0.24, 1.18, 0.42)}],
		[0.28, {"c": [6, 9, 0], "h": [0.02, -0.03, 0.02], "R": _to("R", -0.02, 1.22, 0.46), "L": _to("L", 0.13, 1.18, 0.46)}],
		[0.45, {"c": [12, 7, 0], "R": _to("R", -0.20, 1.34, 0.42), "L": _to("L", 0.40, 1.22, 0.38)}],
		[0.62, {"c": [0, 2, 0], "h": [0, 0, 0], "R": _to("R", -0.20, 1.40, 0.46), "L": _to("L", 0.20, 1.40, 0.46)}],
		[0.72, {"c": [0, -2, 0], "R": _to("R", -0.20, 1.60, 0.46), "L": _to("L", 0.20, 1.60, 0.46)}],
		[0.80, {"R": _to("R", -0.20, 1.46, 0.46), "L": _to("L", 0.20, 1.46, 0.46)}],
		[0.86, {"R": _to("R", -0.20, 1.60, 0.46), "L": _to("L", 0.20, 1.60, 0.46)}],
		[1, {"h": [0, -0.02, 0], "c": [-9, 6, 0], "R": _to("R", -0.34, 1.22, 0.40), "L": _to("L", 0.24, 1.18, 0.42)}]]), 0.0, 1],
	"haul": [2.0, Body.track([
		[0, {"h": [0, -0.03, 0], "hr": [4, 4, 0], "c": [14, 2, 0], "fL": [0.15, 0.10, 12, 0], "fR": [-0.17, -0.08, -22, 0], "R": _to("R", -0.05, 1.56, 0.42, UPT), "L": _to("L", 0.04, 0.98, 0.34, UPT)}],
		[0.42, {"h": [0, -0.10, -0.03], "c": [-12, 14, 0], "hr": [-4, 6, 0], "R": _to("R", -0.05, 0.98, 0.34, UPT)}],
		[0.5, {"L": _to("L", 0.04, 1.56, 0.42, UPT), "h": [0, -0.03, 0], "c": [-14, 2, 0]}],
		[0.92, {"h": [0, -0.10, -0.03], "c": [12, 14, 0], "hr": [4, 6, 0], "L": _to("L", 0.04, 0.98, 0.34, UPT)}],
		[1, {"h": [0, -0.03, 0], "hr": [4, 4, 0], "c": [14, 2, 0], "R": _to("R", -0.05, 1.56, 0.42, UPT)}]]), 0.0, 1],
	"hang": [4.6, Body.track([
		[0, {"h": [0, -0.22, -0.14], "hr": [0, 18, 0], "c": [0, 50, 0], "fL": [0.20, 0.17, 14, 0], "fR": [-0.21, -0.13, -26, 0], "R": _to("R", -0.14, 0.50, 0.46, _palm("R")), "L": _to("L", 0.14, 0.50, 0.46, _palm("L"))}],
		[0.10, {}],
		[0.34, {"h": [0, 0.00, 0.03], "hr": [0, 0, 0], "c": [0, -4, 0], "R": _to("R", -0.12, 1.60, 0.38, UPT), "L": _to("L", 0.12, 1.60, 0.38, UPT)}],
		[0.46, {"R": _to("R", -0.05, 1.66, 0.40, UPT)}],
		[0.55, {"L": _to("L", 0.06, 1.66, 0.38, UPT), "R": _to("R", -0.14, 1.60, 0.40, UPT)}],
		[0.66, {"R": _to("R", -0.06, 1.66, 0.40, UPT)}],
		[0.80, {"h": [0, -0.05, 0], "c": [0, 10, 0], "R": _to("R", -0.22, 1.06, 0.34), "L": _to("L", 0.22, 1.06, 0.34)}],
		[1, {"h": [0, -0.22, -0.14], "hr": [0, 18, 0], "c": [0, 50, 0], "R": _to("R", -0.14, 0.50, 0.46, _palm("R")), "L": _to("L", 0.14, 0.50, 0.46, _palm("L"))}]]), 0.0, 1],
	"fork": [3.2, Body.track([
		[0, {"h": [0, -0.20, -0.12], "hr": [-6, 16, 0], "c": [-14, 46, 0], "fL": [0.20, 0.17, 14, 0], "fR": [-0.21, -0.13, -26, 0], "R": _to("R", -0.24, 0.52, 0.50, _palm("R")), "L": _to("L", 0.16, 0.52, 0.52, _palm("L"))}],
		[0.18, {"R": _to("R", -0.18, 0.48, 0.58, _palm("R")), "L": _to("L", 0.10, 0.48, 0.58, _palm("L"))}],
		[0.42, {"h": [0.03, -0.05, 0], "hr": [10, 4, 0], "c": [24, 8, 0], "R": _to("R", -0.02, 1.04, 0.42, _palm("R")), "L": _to("L", 0.30, 1.04, 0.38, _palm("L"))}],
		[0.58, {"h": [0.05, -0.04, 0.03], "hr": [16, 6, 0], "c": [46, 14, 0], "R": _to("R", 0.14, 1.12, 0.52, _palm("R")), "L": _to("L", 0.48, 1.12, 0.36, _palm("L"))}],
		[0.70, {"R": _to("R", 0.10, 0.98, 0.46), "L": _to("L", 0.46, 1.00, 0.30)}],
		[1, {"h": [0, -0.20, -0.12], "hr": [-6, 16, 0], "c": [-14, 46, 0], "R": _to("R", -0.24, 0.52, 0.50, _palm("R")), "L": _to("L", 0.16, 0.52, 0.52, _palm("L"))}]]), 0.0, 1],
	"weed": [2.6, Body.track([
		[0, {"h": [0, -0.40, -0.12], "hr": [0, 16, 0], "c": [4, 48, 0], "fL": [0.20, 0.20, 14, 0], "fR": [-0.20, -0.16, -24, 34], "R": _to("R", -0.05, 0.24, 0.52), "L": _to("L", 0.24, 0.54, 0.30, null, [0.9, 0.1, -0.2])}],
		[0.22, {"R": _to("R", -0.02, 0.18, 0.56), "c": [8, 51, 0]}],
		[0.40, {"R": _to("R", -0.06, 0.20, 0.52)}],
		[0.54, {"c": [-6, 40, 0], "R": _to("R", -0.16, 0.48, 0.42)}],
		[0.72, {"c": [-20, 40, 0], "R": _to("R", -0.50, 0.40, 0.28)}],
		[1, {"c": [4, 48, 0], "R": _to("R", -0.05, 0.24, 0.52)}]]), 0.0, 1],
	"mend": [2.8, Body.track([
		[0, {"h": [0.03, -0.01, 0], "hr": [0, 2, 0], "c": [0, 10, 0], "fL": [0.15, 0.10, 12, 0], "fR": [-0.17, -0.08, -22, 0], "R": _to("R", -0.10, 1.05, 0.34), "L": _to("L", 0.12, 1.02, 0.34)}],
		[0.25, {"R": _to("R", 0.03, 1.02, 0.36)}],
		[0.5, {"R": _to("R", -0.24, 1.18, 0.34), "c": [-5, 8, 0]}],
		[0.75, {"R": _to("R", -0.02, 1.06, 0.36), "c": [2, 11, 0]}],
		[1, {"c": [0, 10, 0], "R": _to("R", -0.10, 1.05, 0.34)}]]), 0.0, 1],
	"grind": [1.5, _round(4, func(i: int) -> Dictionary:
		var s := sin(i / 4.0 * TAU)
		var c := cos(i / 4.0 * TAU)
		return {"h": [0.02 * s, -0.27, -0.15 + 0.03 * c], "hr": [0, 20, 0], "c": [6 - 7 * s, 44 + 4 * c, 0], "fL": [0.20, 0.17, 14, 0], "fR": [-0.21, -0.13, -26, 0],
			"R": _to("R", -0.05 + 0.13 * s, 0.70, 0.52 + 0.12 * c), "L": _to("L", 0.26, 0.66, 0.20, null, [0.9, 0.1, -0.3])}), 0.0, 1],
	"cut": [2.4, _round(6, func(i: int) -> Dictionary:
		return {"h": [0, -0.04, -0.04], "hr": [0, 8, 0], "c": [2 - 5 * (i % 2), 22, 0], "fL": [0.15, 0.10, 12, 0], "fR": [-0.17, -0.08, -22, 0],
			"R": _to("R", -0.10 + 0.012 * i, 1.03, 0.50 if i % 2 else 0.34), "L": _to("L", 0.16, 1.02, 0.42)}), 0.0, 1],
	"split": [2.7, "mine", 1.5, 1],
	"knock": [3.4, "knock", 1.2, 4],
	"duel": [2.1, "cut1", 1.1, 1],      # at a man of straw
}

## Standing about: the weight on one leg and then the other, the hands where hands go.
static var STANDS := _stands()

static func _stands() -> Dictionary:
	var legs := [{"h": [0.040, -0.010, 0], "hr": [6, 0, -3], "c": [2, 1, 2], "fL": [0.11, 0.00, 14, 0], "fR": [-0.17, 0.07, -28, 0]},
		{"h": [-0.040, -0.010, 0], "hr": [-6, 0, 3], "c": [-2, 1, -2], "fL": [0.17, 0.07, 28, 0], "fR": [-0.11, 0.00, -14, 0]}]
	var hands := {"easy": {},
		"fold": {"R": _to("R", 0.15, 1.17, 0.135, {"y": [0.1, 1, 0.1], "x": [1, 0, -0.10]}, [-0.8, -0.6, 0.1]), "L": _to("L", -0.13, 1.23, 0.24, {"y": [-0.1, 1, 0.1], "x": [-1, 0, 0.15]}, [0.8, -0.6, 0.1])},
		# the palms on the hips, the fingers forward along them; a woman's waist is narrower (measured on the clothes: test `hands`)
		"belt": _hips(0.214, 1.02, 0.050), "beltF": _hips(0.158, 1.03, 0.045),
		"clasp": {"R": _to("R", -0.02, 0.97, 0.20, {"y": [0.3, 0.9, 0.3], "x": [0.9, -0.4, 0.2]}), "L": _to("L", 0.03, 0.99, 0.23, {"y": [-0.3, 0.9, 0.3], "x": [-0.9, -0.4, 0.2]})},
		"thumb": {"R": _to("R", -0.190, 1.005, 0.085, {"y": [0.2, 0.8, 0.5], "x": [0.62, -0.55, 0.56]}, [-1, -0.2, -0.4])}, "thumbF": {"R": _to("R", -0.140, 1.015, 0.075, {"y": [0.2, 0.8, 0.5], "x": [0.62, -0.55, 0.56]}, [-1, -0.2, -0.4])}}
	var o := {}
	for n: String in hands:
		o[n] = []
		for l: Dictionary in legs:
			var w: Dictionary = hands[n].duplicate(true)
			if n.begins_with("belt") or n.begins_with("thumb"): for s: String in w: w[s].p[0] += l.h[0] * 0.9      # the hands go with the hips they lie on
			o[n].append(Strokes._still(l.merged(w), {"k": 3.2, "kh": 7.0, "kin": 5.0, "head": 0.0}))
	return o

static func _hips(x: float, y: float, z: float) -> Dictionary:
	return {"R": _to("R", -x, y, z, {"y": [0.12, 0.88, 0.45], "x": [0.42, -0.45, 0.79]}, [-1, -0.05, -0.55]), "L": _to("L", x, y, z, {"y": [-0.12, 0.88, 0.45], "x": [-0.42, -0.45, 0.79]}, [1, -0.05, -0.55])}

## Which of them each calling has.
const HANDS := {"merchant": ["belt", "fold", "clasp"], "smith": ["fold", "belt", "thumb"], "elder": ["easy", "thumb"], "godi": ["clasp", "clasp", "easy"],
	"farmer": ["thumb", "belt", "easy", "fold"], "fisher": ["fold", "thumb", "easy"], "weaver": ["clasp", "easy", "belt"]}

## Carried in the arms from one place to another: where it is before him, how big, how many, and the hands under it.
static var LOAD := {
	"torch": {"at": Vector3(-0.42, 1.12, 0.27), "tip": Vector3(0.14, 0, 0.26), "R": led(_to("R", -0.41, 1.08, 0.265, {"y": [-0.25, 0.95, 0.14], "x": [0, -0.14, 1]}, [-0.9, -0.6, -0.3]))},      # by night (watch.gd, home_life.gd): out to the side and a little forward, or the flame is before his face
	"basket": {"at": Vector3(0, 0.90, 0.36), "R": led(_to("R", -0.23, 1.03, 0.34, UPT)), "L": led(_to("L", 0.23, 1.03, 0.34, UPT))},
	"firewood": {"at": Vector3(0, 1.06, 0.34), "k": 1.5, "n": 3, "R": led(_to("R", -0.17, 0.99, 0.36, _palm("R"))), "L": led(_to("L", 0.17, 0.99, 0.36, _palm("L")))},
	"bucket": {"at": Vector3(-0.31, 0.36, 0.06), "R": led(_to("R", -0.31, 0.80, 0.06, {"y": [0, 0.1, 1], "x": [0, -1, 0.1]}, [-0.8, 0, -0.6]))},
}
## Where the flame of that torch burns, from his feet.
static func burns_at() -> Vector3: return LOAD.torch.at + Basis.from_euler(LOAD.torch.tip) * Vector3(0, 0.40, 0)

static var PALM_R := {"y": Body.v3(_palm("R").y), "x": Body.v3(_palm("R").x)}
static var PALM_L := {"y": Body.v3(_palm("L").y), "x": Body.v3(_palm("L").x)}
