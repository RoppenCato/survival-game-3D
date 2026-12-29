class_name Strokes
extends RefCounted
## His strokes and his stands, as whole poses (src/body.gd reads them): x to his left, y up, z before him; metres and degrees; yaw to the left, pitch forward.
## In a pose: h the hips moved, hr turned (yaw, pitch, roll), c the chest, hd the head (yaw, pitch); R and L the hands: p where, y where the thing in it points,
## x its edge, e the way the elbow points; fL and fR the feet: x, z, yaw, heel up, off the ground.
## A stroke runs from 0 to 1; what it strikes is met at `hit` (src/fight.gd). It gathers, meets the mark with the arm nearly out, runs past it and settles.

## The shield before him, its boss a little to the left, the forearm along its back.
static func board(x: float, y: float, z: float, yaw := 14.0, tip := 0.0) -> Dictionary:
	var a := deg_to_rad(yaw)
	var t := deg_to_rad(tip)
	var n := Vector3(sin(a) * cos(t), sin(t), cos(a) * cos(t))
	var f := Vector3(-cos(a), 0, sin(a))
	var u := f.cross(n)
	return {"p": [x, y, z], "y": [u.x, u.y, u.z], "x": [f.x, f.y, f.z], "e": [0.80, -0.35, -0.45]}

static func _with(b: Dictionary, e: Array) -> Dictionary:
	b["e"] = e
	return b

static func _still(p: Dictionary, o: Dictionary) -> Body.Pose:
	var q := Body.Pose.new()
	q.v = Body.vec(p)
	q.has_r = p.has("R")
	q.has_l = p.has("L")
	q.k = o.get("k", 20.0)
	q.kh = o.get("kh", 60.0)
	q.kin = o.get("kin", 26.0)
	q.haft = o.get("haft", 0.0)
	q.askew = o.has("askew")
	q.sway = o.has("sway")
	q.chest = o.get("chest", 1.0)
	q.body = o.get("body", 1.0)
	q.head = o.get("head", -1.0)
	return q

## While he strikes the shield is his shoulder's: one place from his chest, the elbow well bent and behind it, and it goes round as he does (Robin, 2026-12-29: "The left arm is acting weird when fighting with
## a shield"). Turned from the mark it is before him; turned past it, it has gone by itself out of the sword's way.
static func _kept(b: Dictionary) -> Dictionary:
	b["kept"] = true
	return b
static var HELD := _kept(_with(board(0.34, -0.13, 0.10, 82), [0.75, -0.35, -0.75]))
static var DRAWN := _kept(_with(board(0.34, -0.12, 0.03, 79), [0.70, -0.30, -0.85]))    ## and closer, as the blade comes round before it
static var BYHIM := _kept(_with(board(0.37, -0.12, -0.05, 86), [0.70, -0.30, -0.85]))    ## quite by his side: the second cut begins low on the left, where it hung
static var RAISED := _kept(_with(board(0.33, -0.04, 0.15, 80), [0.75, -0.40, -0.65]))   ## in the air
const WIDE := [0.15, 0.30, 4, 0]
const BACKF := [-0.17, -0.26, -42, 0]

## A blow made by all of him. Each part of him has keys of its own, so that one can lead and the next follow: the hips first, then the chest, the hand, and last the blade.
## h, hr, c, hd, fL, fR as in a pose. R: [when, x, y, z of the hand from his chest (the joint between his shoulder blades) and turning with it, the way the blade points in his own measure: degrees to the left
## and up (over 90: back over his head), and the elbow's way from the chest]. L: the shield's places. B: where the left hand goes if it is empty, from the chest. The edge goes the way the blade goes, by itself.
## H: both hands on the haft, the left so far along it from the right (E: its elbow's way, [when, x, y, z]). open: from then on the right hand has let go.
static func whole(o: Dictionary) -> Body.Track:
	if not o.has("B"): return _made(o)
	var T := _made(_armed(o))
	var free: Dictionary = o.duplicate()
	free.erase("L")
	T.bare = _made(free)
	return T

## With a shield on his arm he does not throw himself as far round after the blow: the chest stops sooner, and the blade with it.
static func _armed(o: Dictionary) -> Dictionary:
	var q := o.duplicate()
	for e: Array in [["c", 1, 0.62], ["hr", 1, 0.75], ["R", 4, 0.80]]:
		q[e[0]] = o[e[0]].map(func(k: Array) -> Array:
			var n := k.duplicate()
			if n[e[1]] > 0.0: n[e[1]] *= e[2]
			return n)
	q.erase("B")
	return q

static func _made(o: Dictionary) -> Body.Track:
	var when: Array[float] = []
	for i in 21: when.append(i * 0.035)
	when.append_array([0.78, 0.88, 1.0])
	var rows := []
	var tips: Array[Vector3] = []
	var ways: Array[Vector3] = []
	var chest: Array[Quaternion] = []
	var held: Array = []
	for l: Array in o.get("L", []): held.append([l[0], _by_chest(o, l[0], l[1])])
	for u: float in when:
		var k := {}
		for n: String in ["h", "hr", "c", "hd", "fL", "fR"]: if o.has(n): k[n] = _line(o[n], u)
		var C := Body.ypr(k.c[0], k.c[1], k.c[2])
		var hr := Body.ypr(k.hr[0], k.hr[1], k.hr[2])
		var r := _line(o.R, u)
		var a := deg_to_rad(r[3])
		var b := deg_to_rad(r[4])
		var y := Vector3(sin(a) * cos(b), sin(b), cos(a) * cos(b))
		var at := Vector3(k.h[0], 0.945 + k.h[1], k.h[2]) + hr.slerp(C, 0.5) * Vector3(0, 0.345, 0)
		tips.append(at + C * Vector3(r[0], r[1], r[2]) + y * 0.8)
		ways.append(y)
		chest.append(C)
		k.R = {"p": [r[0], r[1], r[2]], "e": [r[5], r[6], r[7]]}
		rows.append(k)
	var n := when.size()
	var v: Array[Vector3] = []
	var most := 0.0
	for i in n:
		var a := maxi(0, i - 1)
		var b := mini(n - 1, i + 1)
		var d := (tips[b] - tips[a]) / (when[b] - when[a])
		v.append(d - ways[i] * d.dot(ways[i]))
		most = maxf(most, v[i].length())
	var edge: Array[Vector3] = []
	edge.resize(n)
	var fast := range(n).filter(func(i: int) -> bool: return v[i].length() > most * 0.40)
	for i in n:
		if i in fast: edge[i] = v[i].normalized()
	for i: int in range(fast[0] - 1, -1, -1): edge[i] = _with_it(edge[i + 1], ways[i + 1], ways[i])
	for i in range(1, n): if edge[i] == Vector3.ZERO: edge[i] = _with_it(edge[i - 1], ways[i - 1], ways[i])
	var keys := []
	for i in n:
		var u := when[i]
		var y := chest[i].inverse() * ways[i]
		var x := chest[i].inverse() * edge[i]
		rows[i].R.merge({"y": [y.x, y.y, y.z], "x": [x.x, x.y, x.z]})
		var k: Dictionary = rows[i].duplicate()
		if held: k.L = _shield(held, u)
		if o.has("open") and u > o.open: k.R.free = true
		if o.has("H"):
			var p: Vector3 = Body.v3(k.R.p) + y * float(_line(o.H, u)[0])
			k.L = {"p": [p.x, p.y, p.z], "y": k.R.y, "x": k.R.x, "e": _line(o.E, u) if o.has("E") else [0.6, -0.75, 0.0]}
		elif o.has("B"):
			var b := _line(o.B, u)
			k.L = {"p": [b[0], b[1], b[2]], "e": [0.55, -0.7, -0.45]}
		keys.append([u, k])
	var T := Body.track(keys)
	T.rides_r = true
	T.one = not o.has("H")
	T.two = o.has("H")
	T.rides_l = T.two or not held.is_empty() or o.has("B")
	return T

## A place of the shield's said from the ground under him, as it is seen from his chest at that moment of the blow.
static func _by_chest(o: Dictionary, u: float, b: Dictionary) -> Dictionary:
	if b.has("kept"): return b
	var c := _line(o.c, u)
	var hr := _line(o.hr, u)
	var h := _line(o.h, u)
	var C := Body.ypr(c[0], c[1], c[2])
	var at := Vector3(h[0], 0.945 + h[1], h[2]) + Body.ypr(hr[0], hr[1], hr[2]).slerp(C, 0.5) * Vector3(0, 0.345, 0)
	C = C.inverse()
	var q := {}
	for n: String in ["p", "y", "x", "e"]:
		var v: Vector3 = C * (Body.v3(b[n]) - (at if n == "p" else Vector3.ZERO))
		q[n] = [v.x, v.y, v.z]
	return q

## The edge kept as the blade turns from a to b.
static func _with_it(x: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var q := Quaternion(a, b) if a.dot(b) > -0.999 else Quaternion()
	var e := q * x
	return (e - b * e.dot(b)).normalized()

## A smooth line through keys [when, numbers ...] at u; before the first and after the last it rests.
static func _line(keys: Array, u: float) -> Array:
	var n := keys.size()
	if u <= keys[0][0]: return keys[0].slice(1)
	if u >= keys[n - 1][0]: return keys[n - 1].slice(1)
	var i := 0
	while keys[i + 1][0] < u: i += 1
	var a: Array = keys[maxi(0, i - 1)]
	var b: Array = keys[i]
	var c: Array = keys[i + 1]
	var d: Array = keys[mini(n - 1, i + 2)]
	var w: float = c[0] - b[0]
	var s: float = (u - b[0]) / w
	var s2 := s * s
	var s3 := s2 * s
	var out := []
	for j in range(1, b.size()):
		var m0: float = (c[j] - a[j]) / (c[0] - a[0]) * w if i > 0 else 0.0
		var m1: float = (d[j] - b[j]) / (d[0] - b[0]) * w if i + 2 < n else 0.0
		out.append(b[j] * (2.0 * s3 - 3.0 * s2 + 1.0) + m0 * (s3 - 2.0 * s2 + s) + c[j] * (3.0 * s2 - 2.0 * s3) + m1 * (s3 - s2))
	return out

static func _shield(keys: Array, u: float) -> Dictionary:
	var flat := []
	for k: Array in keys: flat.append([k[0]] + k[1].p + k[1].y + k[1].x + k[1].e)
	var r := _line(flat, u)
	return {"p": r.slice(0, 3), "y": r.slice(3, 6), "x": r.slice(6, 9), "e": r.slice(9, 12)}

static var HEAVY := {
	"h": [[0, -0.05, -0.15, -0.12], [0.05, -0.03, -0.15, -0.07], [0.13, 0.0, -0.13, 0.08], [0.20, 0.03, -0.16, 0.18], [0.30, 0.05, -0.20, 0.23], [0.50, 0.05, -0.21, 0.22], [1, 0.02, -0.11, 0.10]],
	"hr": [[0, -46, 0, 0], [0.03, -42, 1, 0], [0.085, -16, 5, 0], [0.145, 14, 8, 2], [0.23, 32, 11, 4], [0.40, 38, 13, 5], [0.60, 36, 12, 4], [1, 22, 6, 2]],
	"c": [[0, -64, -5, -8], [0.05, -66, -6, -9], [0.11, -46, 1, -6], [0.165, -10, 13, 0], [0.23, 22, 23, 4], [0.33, 52, 30, 9], [0.46, 68, 31, 11], [0.62, 68, 28, 10], [1, 42, 14, 5]],
	"fL": [[0, 0.13, 0.33, 0, 0, 0], [0.07, 0.13, 0.43, 0, 0, 0.05], [0.14, 0.13, 0.56, 4, 0, 0], [1, 0.13, 0.52, 4, 0, 0]],
	"fR": [[0, -0.18, -0.34, -62, 0], [0.08, -0.18, -0.33, -56, 6], [0.20, -0.16, -0.32, -28, 30], [0.36, -0.14, -0.28, -6, 50], [0.60, -0.14, -0.28, -4, 50], [1, -0.16, -0.28, -22, 16]],
	"R": [[0, -0.11, 0.45, 0.27, -194, 47, -0.7, 0.35, 0.40], [0.045, -0.13, 0.46, 0.25, -180, 33, -0.7, 0.35, 0.5], [0.12, -0.22, 0.36, 0.30, -152, 32, -0.6, -0.4, 0.6], [0.18, -0.24, 0.22, 0.42, -98, 36, -0.6, -0.7, 0.3], [0.25, -0.13, 0.03, 0.53, -12, 11, -0.5, -0.8, 0.0],
		[0.325, 0.05, -0.10, 0.47, 48, -8, -0.5, -0.8, 0.0], [0.41, 0.15, -0.19, 0.37, 84, -18, -0.4, -0.8, 0.3], [0.53, 0.20, -0.23, 0.31, 102, -21, -0.35, -0.8, 0.4], [0.66, 0.20, -0.23, 0.30, 106, -20, -0.35, -0.8, 0.4], [1, 0.10, -0.20, 0.34, 88, -4, -0.4, -0.8, 0.3]],
	"L": [[0, HELD], [0.10, HELD], [0.30, DRAWN], [0.70, DRAWN], [1, HELD]],
	"B": [[0, 0.44, 0.02, 0.26], [0.08, 0.42, -0.02, 0.28], [0.24, 0.36, -0.16, 0.18], [0.40, 0.34, -0.23, 0.02], [0.70, 0.34, -0.24, 0.02], [1, 0.30, -0.20, 0.18]]}

static func _gathered(bare := false) -> Body.Pose:
	var q := _still({"R": {}, "L": {}}, {"k": 20, "kh": 30, "kin": 30})
	var T := whole(HEAVY)
	q.v = (T.bare if bare else T).v[0]
	q.rides = true
	return q

static var POSE := {
	## On guard: knees given, the left foot before him; the shield up, or the blade across
	"wall": _still({"h": [0, -0.075, 0.02], "hr": [-22, 4, 0], "c": [-20, 9, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.33, 1.12, 0.16], "y": [0.10, 0.88, 0.46], "x": [0.1, -0.46, 0.88], "e": [-0.7, -0.7, -0.3]}, "L": board(0.03, 1.15, 0.42, 10)},
		{"k": 34, "kh": 80, "kin": 40, "sway": 1}),
	"blade": _still({"h": [0, -0.075, 0.02], "hr": [-24, 4, 0], "c": [-22, 9, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.16, 1.08, 0.44], "y": [0.50, 0.84, 0.22], "x": [0.1, -0.3, 1], "e": [-0.7, -0.7, 0]}, "L": {"p": [0.17, 1.17, 0.36], "e": [0.40, -0.9, -0.1]}},
		{"k": 34, "kh": 80, "kin": 40, "sway": 1}),
	"fists": _still({"h": [0, -0.06, 0.02], "hr": [-22, 4, 0], "c": [-20, 10, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.10, 1.31, 0.28], "y": [0.40, 0.55, -0.62], "x": [0.15, 0.74, 0.66], "e": [-0.55, -0.85, 0.1]}, "L": {"p": [0.12, 1.35, 0.42], "y": [-0.40, 0.55, -0.62], "x": [-0.15, 0.74, 0.66], "e": [0.55, -0.85, 0.1]}},
		{"k": 34, "kh": 70, "kin": 40, "sway": 1}),
	"spear": _still({"h": [0, -0.07, 0.0], "hr": [-34, 3, 0], "c": [-34, 8, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.20, 1.05, -0.02], "y": [0.12, 0.10, 0.99], "x": [0, -1, 0.1], "e": [-0.6, -0.7, -0.5]}, "L": {"p": [-0.145, 1.096, 0.435], "y": [0.12, 0.10, 0.99], "x": [0, -1, 0.1], "e": [0.7, -0.7, 0]}},
		{"haft": 0.46, "k": 34, "kh": 60, "kin": 40, "sway": 1}),
	## Something near that means him harm: awake, not yet on guard
	"ready": _still({"h": [0, -0.045, 0], "hr": [-14, 3, 0], "c": [-12, 6, 0], "fL": [0.14, 0.20, 6, 0], "fR": [-0.16, -0.17, -30, 0], "R": {"p": [-0.31, 0.98, 0.24], "y": [0.08, 0.40, 0.90], "x": [0, -0.9, 0.4], "e": [-0.7, -0.6, -0.4]}, "L": board(0.20, 1.06, 0.30, 34)},
		{"k": 13, "kh": 16, "kin": 10, "sway": 1}),
	"readyBare": _still({"h": [0, -0.045, 0], "hr": [-14, 3, 0], "c": [-12, 6, 0], "fL": [0.14, 0.20, 6, 0], "fR": [-0.16, -0.17, -30, 0], "R": {"p": [-0.31, 0.98, 0.24], "y": [0.08, 0.40, 0.90], "x": [0, -0.9, 0.4], "e": [-0.7, -0.6, -0.4]}, "L": {"p": [0.27, 1.00, 0.30], "e": [0.45, -0.85, -0.4]}},
		{"k": 13, "kh": 16, "kin": 10, "sway": 1}),
	## Low in the grass, still
	"crouch": _still({"h": [0, -0.30, -0.06], "hr": [-10, 20, 0], "c": [-6, 34, 0], "fL": [0.14, 0.24, 4, 0], "fR": [-0.15, -0.24, -22, 34]},
		{"k": 14, "kin": 14, "body": 1, "chest": 0.9, "sway": 1, "head": 0}),
	## Under a roof lower than he is: bent at the hips and the knees, his face up to see where he goes
	"stoop": _still({"h": [0, -0.24, -0.16], "hr": [-6, 30, 0], "c": [-4, 62, 0], "fL": [0.14, 0.26, 4, 0], "fR": [-0.15, -0.22, -20, 30]},
		{"k": 12, "kin": 12, "body": 1, "chest": 1.0, "sway": 1, "head": 0}),
	## The great blow gathered: turned from the hips, his hand beside his brow and the elbow out from the shoulder, the blade back over it, the weight on the back leg
	"wind": _gathered(),
	"windBare": _gathered(true),
	"windSpear": _still({"h": [-0.02, -0.12, -0.10], "hr": [-50, 2, 0], "c": [-60, 4, 0], "fL": [0.13, 0.32, 0, 0], "fR": [-0.18, -0.30, -62, 0], "R": {"p": [-0.31, 1.10, -0.34], "y": [0.10, 0.07, 1], "x": [0, -1, 0.07], "e": [-0.4, -0.1, -1]}, "L": {"p": [-0.25, 1.14, 0.27], "y": [0.10, 0.07, 1], "x": [0, -1, 0], "e": [0.7, -0.7, 0]}},
		{"haft": 0.60, "k": 20, "kh": 30, "kin": 30}),
	"windSpearArm": _still({"h": [-0.02, -0.14, -0.11], "hr": [-46, 3, 0], "c": [-54, 6, 0], "fL": [0.13, 0.34, 0, 0], "fR": [-0.18, -0.32, -62, 0], "R": {"p": [-0.31, 1.10, -0.34], "y": [0.10, 0.07, 1], "x": [0, -1, 0.07], "e": [-0.4, -0.1, -1]}, "L": _with(board(0.12, 1.12, 0.42, 2), [0.5, -0.85, -0.1])},
		{"k": 20, "kh": 30, "kin": 30}),
}

## Food to the mouth.
static func _bite(S: String, q: float) -> Body.Track:
	var k := func(p: Array, y: Array, x: Array, hd: Array) -> Dictionary:
		return {S: {"p": [p[0] * -q, p[1], p[2]], "y": [y[0] * -q, y[1], y[2]], "x": [x[0] * -q, x[1], x[2]], "e": [q * 0.75, -0.8, 0.2]}, "c": [0, 2, 0], "hd": hd}
	return Body.track([
		[0, k.call([-0.20, 1.12, 0.28], [0.6, 0.5, 0.4], [0.2, -0.6, 0.7], [0, 6])],
		[0.22, k.call([-0.035, 1.515, 0.185], [0.92, 0.25, -0.1], [0, 0.3, -0.9], [0, 12])],
		[0.42, k.call([-0.045, 1.50, 0.21], [0.92, 0.25, -0.1], [0, 0.3, -0.9], [0, 6])],
		[0.58, k.call([-0.035, 1.52, 0.185], [0.92, 0.25, -0.1], [0, 0.3, -0.9], [0, 13])],
		[0.74, k.call([-0.05, 1.49, 0.215], [0.92, 0.25, -0.1], [0, 0.3, -0.9], [0, 4])],
		[1, k.call([-0.22, 1.10, 0.26], [0.5, 0.5, 0.6], [0.2, -0.6, 0.7], [0, 0])]])

static var CUT1 := {
	"h": [[0, -0.05, -0.06, -0.08], [0.08, -0.05, -0.09, -0.08], [0.18, 0.0, -0.09, 0.05], [0.27, 0.03, -0.13, 0.17], [0.36, 0.05, -0.17, 0.23], [0.52, 0.05, -0.18, 0.26], [1, 0.04, -0.13, 0.20]],
	"hr": [[0, -34, 0, 0], [0.07, -38, 0, 0], [0.15, -18, 3, 0], [0.22, 10, 6, 2], [0.30, 27, 8, 4], [0.44, 36, 9, 5], [0.62, 35, 9, 5], [1, 27, 6, 3]],
	"c": [[0, -62, -5, -10], [0.09, -70, -6, -12], [0.17, -48, 1, -10], [0.24, -14, 10, -4], [0.31, 20, 18, 4], [0.40, 50, 24, 10], [0.52, 70, 25, 13], [0.66, 75, 23, 13], [1, 64, 15, 9]],
	"fL": [[0, 0.14, 0.18, 4, 0, 0], [0.10, 0.14, 0.32, 4, 0, 0.04], [0.20, 0.14, 0.46, 4, 0, 0], [1, 0.14, 0.46, 4, 0, 0]],
	"fR": [[0, -0.17, -0.26, -46, 0], [0.12, -0.17, -0.27, -44, 4], [0.28, -0.16, -0.30, -26, 30], [0.44, -0.15, -0.28, -10, 48], [1, -0.15, -0.28, -14, 38]],
	"R": [[0, -0.40, 0.31, -0.02, -160, 52, -0.8, -0.5, 0.0], [0.09, -0.42, 0.30, -0.03, -164, 38, -0.8, -0.5, 0.0], [0.17, -0.40, 0.25, 0.14, -136, 32, -0.6, -0.6, 0.5], [0.24, -0.29, 0.18, 0.35, -86, 27, -0.6, -0.7, 0.3], [0.33, -0.14, 0.03, 0.52, -10, 12, -0.6, -0.75, 0.0],
		[0.41, 0.05, -0.11, 0.47, 48, -5, -0.5, -0.8, 0.0], [0.49, 0.15, -0.19, 0.36, 82, -15, -0.4, -0.8, 0.3], [0.62, 0.19, -0.23, 0.30, 98, -19, -0.35, -0.8, 0.4], [1, 0.17, -0.20, 0.31, 92, -12, -0.4, -0.8, 0.3]],
	"L": [[0, HELD], [0.17, HELD], [0.36, DRAWN], [1, DRAWN]],
	"B": [[0, 0.16, 0.02, 0.44], [0.14, 0.20, 0.0, 0.42], [0.36, 0.37, -0.24, 0.10], [0.54, 0.40, -0.33, -0.12], [1, 0.36, -0.30, 0.00]]}      # behind him and low, all but straight: a counterweight, no wing (2026-12-28)
static var CUT2 := {
	"h": [[0, 0.05, -0.17, 0.22], [0.09, 0.05, -0.20, 0.17], [0.19, 0.02, -0.17, 0.16], [0.28, -0.01, -0.11, 0.20], [0.38, -0.03, -0.06, 0.24], [0.52, -0.04, -0.05, 0.24], [1, -0.03, -0.06, 0.18]],
	"hr": [[0, 32, 9, 5], [0.06, 36, 10, 5], [0.15, 16, 7, 2], [0.22, -10, 4, 0], [0.30, -27, 1, -2], [0.44, -37, -1, -3], [0.62, -36, -1, -3], [1, -28, 1, -2]],
	"c": [[0, 72, 24, 12], [0.09, 78, 28, 13], [0.17, 54, 22, 9], [0.24, 16, 13, 2], [0.31, -20, 4, -5], [0.40, -46, -3, -10], [0.52, -64, -8, -12], [0.66, -70, -8, -12], [1, -58, -3, -8]],
	"fL": [[0, 0.14, 0.44, 8, 0, 0], [1, 0.14, 0.44, 8, 0, 0]],
	"fR": [[0, -0.15, -0.28, -12, 44], [0.12, -0.15, -0.26, -16, 34], [0.30, -0.16, -0.20, -34, 8], [0.46, -0.17, -0.20, -48, 0], [1, -0.17, -0.20, -48, 0]],
	"R": [[0, 0.18, -0.21, 0.32, 96, -16, -0.4, -0.8, 0.3], [0.09, 0.20, -0.25, 0.30, 120, -30, -0.4, -0.8, 0.3], [0.17, 0.18, -0.22, 0.36, 116, -34, -0.5, -0.8, 0.1], [0.24, 0.17, -0.09, 0.45, 78, -16, -0.6, -0.8, 0.0], [0.33, 0.10, 0.07, 0.47, 8, 12, -0.7, -0.7, 0.0],
		[0.41, -0.10, 0.20, 0.50, -48, 30, -0.7, -0.7, -0.1], [0.50, -0.29, 0.29, 0.42, -88, 41, -0.7, -0.7, -0.2], [0.64, -0.40, 0.33, 0.30, -112, 46, -0.7, -0.7, -0.2], [1, -0.37, 0.28, 0.32, -104, 50, -0.7, -0.7, -0.2]],
	"L": [[0, BYHIM], [0.16, BYHIM], [0.40, HELD], [1, HELD]],
	"B": [[0, 0.37, -0.30, -0.02], [0.18, 0.36, -0.24, 0.06], [0.40, 0.20, 0.0, 0.40], [0.56, 0.12, 0.02, 0.44], [1, 0.16, 0.0, 0.42]]}
static var CUT3 := {
	"h": [[0, -0.02, -0.03, -0.06], [0.10, -0.02, 0.0, -0.08], [0.20, 0.0, -0.06, 0.06], [0.28, 0.01, -0.14, 0.19], [0.36, 0.01, -0.22, 0.28], [0.50, 0.0, -0.28, 0.32], [0.70, 0.0, -0.28, 0.31], [1, 0.0, -0.20, 0.23]],
	"hr": [[0, -22, -5, 0], [0.09, -26, -8, 0], [0.17, -8, 2, 0], [0.24, 6, 13, 0], [0.33, 4, 21, 0], [0.50, -12, 22, -2], [0.70, -18, 20, -3], [1, -16, 13, -2]],
	"c": [[0, -36, -14, -8], [0.11, -42, -20, -10], [0.19, -22, -6, -5], [0.26, 0, 16, 2], [0.325, 10, 38, 5], [0.40, 4, 52, 2], [0.52, -22, 56, -7], [0.68, -34, 50, -10], [1, -32, 30, -7]],
	"fL": [[0, 0.13, 0.24, 2, 0, 0], [0.12, 0.13, 0.42, 2, 0, 0.07], [0.24, 0.13, 0.64, 2, 0, 0], [1, 0.13, 0.64, 2, 0, 0]],
	"fR": [[0, -0.17, -0.26, -42, 6], [0.12, -0.17, -0.27, -42, 14], [0.30, -0.16, -0.34, -28, 30], [0.46, -0.15, -0.34, -26, 46], [1, -0.16, -0.32, -34, 28]],
	"R": [[0, -0.18, 0.54, 0.0, -14, 138, -0.8, 0.1, 0.5], [0.11, -0.18, 0.55, -0.05, -10, 180, -0.8, 0.2, 0.6], [0.19, -0.16, 0.56, 0.12, -6, 160, -0.7, 0.0, 0.7], [0.26, -0.12, 0.45, 0.38, -2, 92, -0.7, -0.4, 0.4], [0.335, -0.08, 0.20, 0.54, 0, 20, -0.7, -0.7, 0.0],
		[0.41, -0.15, -0.02, 0.54, -14, -20, -0.7, -0.6, 0.0], [0.51, -0.32, -0.12, 0.44, -50, -32, -0.8, -0.5, -0.2], [0.65, -0.42, -0.13, 0.30, -84, -28, -0.8, -0.4, -0.3], [1, -0.38, -0.12, 0.28, -76, -18, -0.8, -0.5, -0.3]],
	"L": [[0, HELD], [1, HELD]],
	"B": [[0, 0.16, 0.10, 0.44], [0.14, 0.16, 0.08, 0.46], [0.36, 0.38, -0.22, 0.12], [0.54, 0.42, -0.27, -0.18], [0.75, 0.41, -0.29, -0.14], [1, 0.31, -0.24, 0.14]]}
static var CLUB := {
	"h": [[0, -0.04, -0.05, -0.06], [0.10, -0.04, -0.06, -0.08], [0.20, 0.0, -0.08, 0.04], [0.29, 0.02, -0.13, 0.14], [0.40, 0.03, -0.18, 0.19], [0.60, 0.03, -0.19, 0.19], [1, 0.01, -0.10, 0.08]],
	"hr": [[0, -28, -2, 0], [0.08, -32, -3, 0], [0.19, -14, 3, 0], [0.28, 6, 9, 1], [0.40, 18, 13, 3], [0.60, 20, 13, 3], [1, 8, 7, 1]],
	"c": [[0, -48, -8, -8], [0.12, -56, -11, -10], [0.21, -34, 0, -6], [0.29, -4, 16, 0], [0.37, 22, 30, 5], [0.48, 36, 38, 8], [0.62, 38, 37, 8], [1, 20, 19, 3]],
	"fL": [[0, 0.14, 0.20, 4, 0, 0], [0.11, 0.14, 0.32, 4, 0, 0.05], [0.22, 0.14, 0.46, 4, 0, 0], [1, 0.14, 0.44, 4, 0, 0]],
	"fR": [[0, -0.17, -0.26, -44, 0], [0.14, -0.17, -0.27, -42, 5], [0.32, -0.16, -0.30, -26, 28], [0.50, -0.16, -0.29, -20, 38], [1, -0.17, -0.26, -34, 10]],
	"R": [[0, -0.36, 0.36, 0.03, -150, 62, -0.85, -0.3, 0.1], [0.12, -0.38, 0.36, 0.0, -162, 34, -0.85, -0.3, 0.2], [0.21, -0.35, 0.35, 0.16, -150, 44, -0.6, -0.4, 0.6], [0.28, -0.24, 0.27, 0.38, -80, 66, -0.6, -0.6, 0.3], [0.355, -0.10, 0.08, 0.54, -6, 16, -0.7, -0.7, 0.0],
		[0.43, 0.02, -0.08, 0.50, 20, -24, -0.6, -0.7, 0.0], [0.55, 0.05, -0.17, 0.42, 37, -37, -0.5, -0.7, 0.1], [0.69, 0.05, -0.19, 0.39, 40, -37, -0.5, -0.7, 0.1], [1, -0.04, -0.18, 0.39, 26, -4, -0.6, -0.7, 0.0]],
	"L": [[0, HELD], [1, HELD]],      # by his chest it is out of his face as he bends over it (Robin, 2026-12-28: "The shield is buggy when attacking with a cudgel")
	"B": [[0, 0.16, 0.04, 0.44], [0.16, 0.18, 0.02, 0.44], [0.38, 0.37, -0.24, 0.12], [0.56, 0.40, -0.30, -0.08], [0.75, 0.39, -0.30, -0.04], [1, 0.30, -0.22, 0.18]]}

## With the shield on his arm the axe and the pick are one hand's, at a tree and a stone as in a fight (Robin, 2026-12-28: "When wielding axe with shield it should be in one hand"). They land when
## the two-handed ones do, and stay a moment where they bit.
static var CHOP_ONE := {
	"h": [[0, -0.03, -0.05, -0.05], [0.16, -0.05, -0.06, -0.08], [0.34, 0.0, -0.08, 0.02], [0.44, 0.02, -0.11, 0.10], [0.56, 0.03, -0.14, 0.13], [0.75, 0.03, -0.13, 0.12], [1, 0, -0.06, 0.02]],
	"hr": [[0, -22, 2, 0], [0.16, -36, 0, 0], [0.32, -18, 4, 0], [0.43, 4, 7, 1], [0.56, 16, 9, 3], [0.75, 18, 9, 3], [1, -4, 5, 0]],
	"c": [[0, -40, 2, -4], [0.18, -62, -4, -8], [0.34, -44, 2, -6], [0.44, -12, 10, 0], [0.52, 10, 17, 3], [0.66, 26, 20, 5], [0.80, 25, 17, 4], [1, -4, 8, 0]],
	"fL": [[0, 0.17, 0.18, 8, 0, 0], [1, 0.17, 0.18, 8, 0, 0]], "fR": [[0, -0.20, -0.18, -44, 0], [0.36, -0.20, -0.18, -42, 2], [0.56, -0.19, -0.18, -30, 18], [0.8, -0.19, -0.18, -32, 14], [1, -0.20, -0.18, -44, 0]],
	"R": [[0, -0.36, 0.26, 0.04, -140, 60, -0.8, -0.5, 0.0], [0.18, -0.42, 0.28, -0.02, -160, 40, -0.8, -0.5, 0.0], [0.33, -0.42, 0.22, 0.13, -140, 28, -0.6, -0.6, 0.5], [0.42, -0.33, 0.08, 0.35, -82, 16, -0.6, -0.7, 0.3], [0.50, -0.15, -0.13, 0.50, -8, -4, -0.6, -0.75, 0.0],
		[0.57, -0.06, -0.18, 0.47, 12, -9, -0.5, -0.8, 0.0], [0.72, -0.03, -0.18, 0.44, 18, -8, -0.5, -0.8, 0.1], [1, -0.20, -0.15, 0.34, -10, 30, -0.6, -0.7, 0.0]],
	"L": [[0, HELD], [1, HELD]]}
static var MINE_ONE := {
	"h": [[0, -0.03, -0.05, -0.04], [0.20, -0.03, -0.03, -0.08], [0.36, 0.0, -0.06, 0.02], [0.46, 0.01, -0.15, 0.05], [0.54, 0.02, -0.20, 0.05], [0.72, 0.02, -0.20, 0.04], [1, 0, -0.07, 0.0]],
	"hr": [[0, -18, 0, 0], [0.20, -24, -4, 0], [0.36, -12, 4, 0], [0.46, 0, 16, 1], [0.56, 8, 24, 2], [0.75, 8, 23, 2], [1, -6, 6, 0]],
	"c": [[0, -34, -2, -5], [0.22, -44, -13, -8], [0.36, -28, -2, -5], [0.45, -6, 26, 0], [0.54, 12, 46, 3], [0.70, 16, 48, 4], [1, -4, 12, 0]],
	"fL": [[0, 0.17, 0.20, 8, 0, 0], [1, 0.17, 0.20, 8, 0, 0]], "fR": [[0, -0.19, -0.16, -34, 0], [0.40, -0.19, -0.16, -34, 2], [0.56, -0.19, -0.16, -28, 16], [0.8, -0.19, -0.16, -30, 12], [1, -0.19, -0.16, -34, 0]],
	"R": [[0, -0.34, 0.30, 0.06, -150, 66, -0.85, -0.3, 0.1], [0.22, -0.34, 0.42, 0.0, -168, 40, -0.85, -0.2, 0.2], [0.35, -0.32, 0.40, 0.17, -155, 56, -0.6, -0.3, 0.6], [0.43, -0.22, 0.30, 0.38, -60, 72, -0.6, -0.6, 0.3], [0.52, -0.08, 0.12, 0.49, -2, -8, -0.7, -0.7, 0.0],
		[0.60, -0.04, 0.05, 0.47, 6, -24, -0.6, -0.7, 0.0], [0.74, -0.04, 0.05, 0.45, 6, -22, -0.6, -0.7, 0.0], [1, -0.16, -0.06, 0.34, -6, 30, -0.6, -0.7, 0.0]],
	"L": [[0, HELD], [1, HELD]]}

static var TRACK := {
	## The blows are made for the eye behind his right shoulder. In each the front foot and the hips go first, the chest is wound up against them and let go, the elbow comes before the hand and the blade hangs
	## behind it, until it whips through the mark; its weight then pulls shoulder and chest on, and he catches it. Each begins where the one before it ends.
	## 1, from over his right shoulder down through the mark to the left
	"cut1": whole(CUT1),
	## 2, from low on the left up across the breast, and high out on the right
	"cut2": whole(CUT2),
	## 3, up over his head, a long step, down with the whole back in it, and out low on the right
	"cut3": whole(CUT3),
	"chop_one": whole(CHOP_ONE), "mine_one": whole(MINE_ONE),
	## The great blow: from back over his right shoulder, the elbow first, down through the mark and out low on the left (Robin, 2026-12-29, of the blade gathered low behind him: "Looks really weird")
	"heavy": whole(HEAVY),
	## The cudgel, and an axe at a man or a beast: short, from beside the ear
	"club": whole(CLUB),
	## Felling: both hands on the haft, level into the bark from the right
	"chop": Body.track([
		[0.00, {"h": [-0.02, -0.06, -0.02], "hr": [-22, 5, 0], "c": [-40, 8, 0], "fL": [0.18, 0.18, 8, 0], "fR": [-0.20, -0.14, -44, 0], "R": {"p": [-0.34, 1.22, 0.24], "y": [-0.62, 0.52, 0.20], "x": [0.55, 0.1, 0.8], "e": [-0.7, -0.6, -0.4]}, "L": {"p": [-0.18, 1.10, 0.28], "y": [-0.62, 0.52, 0.20], "x": [0.55, 0.1, 0.8], "e": [0.3, -0.9, 0.3]}}],
		[0.26, {"h": [-0.05, -0.07, -0.06], "hr": [-34, 3, 0], "c": [-64, 4, -6], "fL": [0.18, 0.18, 8, 6], "R": {"p": [-0.42, 1.44, -0.06], "y": [-0.52, 0.62, -0.58], "x": [0.3, 0.75, 0.6], "e": [-0.6, -0.3, -0.7]}, "L": {"p": [-0.33, 1.33, 0.04], "y": [-0.52, 0.62, -0.58], "x": [0.3, 0.75, 0.6], "e": [0.4, -0.85, 0.3]}}],
		[0.40, {"h": [-0.01, -0.09, 0.02], "hr": [-16, 6, 0], "c": [-34, 12, -2], "fL": [0.18, 0.18, 8, 0], "R": {"p": [-0.42, 1.28, 0.32], "y": [-0.86, 0.22, 0.45], "x": [0.5, 0, 0.86], "e": [-0.7, -0.6, -0.2]}, "L": {"p": [-0.29, 1.24, 0.25], "y": [-0.86, 0.22, 0.45], "x": [0.5, 0, 0.86]}}],
		[0.50, {"h": [0.02, -0.10, 0.06], "hr": [2, 8, 0], "c": [4, 18, 0], "fR": [-0.20, -0.14, -36, 12], "R": {"p": [-0.10, 1.03, 0.52], "y": [-0.16, -0.10, 0.98], "x": [0.98, -0.16, 0.14], "e": [-0.6, -0.8, 0]}, "L": {"p": [-0.075, 1.045, 0.39], "y": [-0.16, -0.10, 0.98], "x": [0.98, -0.16, 0.14], "e": [0.6, -0.8, 0]}}],
		[0.64, {"h": [0.03, -0.09, 0.05], "hr": [10, 8, 0], "c": [20, 18, 2], "R": {"p": [0.14, 0.98, 0.46], "y": [0.52, -0.10, 0.85], "x": [0.85, -0.1, -0.5]}, "L": {"p": [0.07, 1.00, 0.35], "y": [0.52, -0.10, 0.85], "x": [0.85, -0.1, -0.5]}}],
		[1.00, {"h": [0, -0.06, 0.01], "hr": [-6, 6, 0], "c": [-8, 10, 0], "fR": [-0.20, -0.14, -44, 0], "R": {"p": [-0.12, 1.04, 0.36], "y": [-0.10, 0.40, 0.90], "x": [0.7, -0.3, 0.2]}, "L": {"p": [-0.09, 0.99, 0.25], "y": [-0.10, 0.40, 0.90], "x": [0.7, -0.3, 0.2]}}]], 0.13),
	## The pick, over the head and down into the stone before his feet
	"mine": Body.track([
		[0.00, {"h": [0, -0.05, -0.02], "hr": [-8, 5, 0], "c": [-12, 8, 0], "fL": [0.17, 0.20, 8, 0], "fR": [-0.19, -0.16, -34, 0], "R": {"p": [-0.16, 1.28, 0.36], "y": [0, 0.86, 0.50], "x": [0, -0.5, 0.86], "e": [-0.8, -0.5, 0]}, "L": {"p": [0.02, 1.12, 0.34], "y": [0, 0.86, 0.50], "x": [0, -0.5, 0.86], "e": [0.8, -0.6, 0]}}],
		[0.28, {"h": [0, -0.03, -0.08], "hr": [-12, -6, 0], "c": [-20, -14, 0], "fL": [0.17, 0.20, 8, 8], "R": {"p": [-0.13, 1.84, 0.02], "y": [0.02, 0.42, -0.90], "x": [0, 0.9, 0.42], "e": [-0.85, 0.1, 0.4]}, "L": {"p": [0.02, 1.76, 0.16], "y": [0.02, 0.42, -0.90], "x": [0, 0.9, 0.42], "e": [0.85, 0, 0.5]}}],
		[0.42, {"h": [0, -0.08, 0.02], "hr": [-6, 8, 0], "c": [-8, 14, 0], "fL": [0.17, 0.20, 8, 0], "R": {"p": [-0.10, 1.56, 0.50], "y": [0, 0.75, 0.66], "x": [0, -0.66, 0.75], "e": [-0.8, -0.4, 0.2]}, "L": {"p": [0.02, 1.42, 0.38], "y": [0, 0.75, 0.66], "x": [0, -0.66, 0.75], "e": [0.8, -0.5, 0.2]}}],
		[0.52, {"h": [0, -0.20, 0.02], "hr": [0, 26, 0], "c": [2, 52, 0], "fR": [-0.19, -0.16, -30, 14], "R": {"p": [-0.06, 0.80, 0.60], "y": [0, -0.18, 0.98], "x": [0, -0.98, -0.18], "e": [-0.8, -0.3, 0]}, "L": {"p": [0.02, 0.84, 0.44], "y": [0, -0.18, 0.98], "x": [0, -0.98, -0.18], "e": [0.8, -0.3, 0]}}],
		[0.66, {"h": [0, -0.20, 0.01], "hr": [0, 26, 0], "c": [2, 52, 0], "R": {"p": [-0.06, 0.78, 0.58]}, "L": {"p": [0.02, 0.82, 0.42]}}],
		[1.00, {"h": [0, -0.09, -0.01], "hr": [-4, 10, 0], "c": [-6, 18, 0], "fR": [-0.19, -0.16, -34, 0], "R": {"p": [-0.12, 1.02, 0.42], "y": [0, 0.45, 0.89], "x": [0, -0.89, 0.45]}, "L": {"p": [0.02, 0.94, 0.30], "y": [0, 0.45, 0.89], "x": [0, -0.89, 0.45]}}]], 0.13),
	## The torch in the shield's hand: thrust out into its face, the weapon kept back
	"brand": Body.track([
		[0.00, {"h": [0, -0.09, -0.06], "hr": [-14, 5, 0], "c": [-2, 5, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.36, 1.06, 0.00], "y": [0.06, 0.70, 0.60], "x": [0.1, -0.6, 0.7], "e": [-0.7, -0.5, -0.5]}, "L": {"p": [0.30, 1.12, 0.14], "y": [0.05, 0.80, 0.60], "x": [0, 0.60, -0.80], "e": [0.75, -0.6, -0.4]}}],
		[0.30, {"h": [0.02, -0.15, 0.20], "hr": [-42, 12, -2], "c": [-56, 18, -4], "fL": [0.10, 0.54, 0, 0], "fR": [-0.17, -0.36, -48, 26], "R": {"p": [-0.44, 1.00, -0.12]}, "L": {"p": [0.08, 1.05, 0.67], "y": [-0.08, -0.30, 0.95], "x": [0, 0.95, 0.30], "e": [0.7, -0.7, 0]}}],
		[0.52, {"h": [0.02, -0.14, 0.18], "hr": [-40, 10, -2], "c": [-52, 16, -4], "L": {"p": [0.10, 1.04, 0.65]}}],
		[1.00, {"h": [0, -0.08, 0.04], "hr": [-24, 5, 0], "c": [-24, 10, 0], "fL": WIDE, "fR": BACKF, "R": {"p": [-0.24, 1.08, 0.34], "y": [0.40, 0.84, 0.32]}, "L": {"p": [0.24, 1.12, 0.36], "y": [0, 0.92, 0.38], "x": [0, 0.38, -0.92]}}]]),
	## A knife's work, a mallet's, a hand's: down on something on a table or the ground before him
	"knock": Body.track([
		[0.00, {"h": [0, -0.05, 0], "hr": [-6, 6, 0], "c": [-12, 12, 0], "fL": [0.16, 0.14, 8, 0], "fR": [-0.17, -0.12, -30, 0], "R": {"p": [-0.24, 1.20, 0.34], "y": [-0.05, 0.92, 0.38], "x": [0, -0.4, 0.9], "e": [-0.8, -0.5, 0]}, "L": {"p": [0.12, 0.98, 0.42], "y": [-0.7, 0.1, 0.7], "x": [0, -1, 0], "e": [0.8, -0.5, 0]}}],
		[0.32, {"c": [-22, 2, 0], "R": {"p": [-0.26, 1.50, 0.18], "y": [-0.08, 0.80, -0.55], "x": [0, 0.6, 0.8]}}],
		[0.68, {"h": [0, -0.09, 0.03], "hr": [0, 12, 0], "c": [4, 28, 0], "R": {"p": [-0.08, 1.00, 0.52], "y": [0.02, 0.05, 1], "x": [0, -1, 0.05]}}],
		[1.00, {"h": [0, -0.06, 0], "hr": [-6, 7, 0], "c": [-6, 16, 0], "R": {"p": [-0.20, 1.12, 0.40], "y": [0, 0.60, 0.80], "x": [0, -0.8, 0.6]}}]]),
	## The butcher's cut at a table: the knife reached out over the beast, the left hand on it, and drawn back through to him with the shoulder and the back
	"slice": Body.track([
		[0.00, {"h": [0, -0.05, 0], "hr": [-4, 6, 0], "c": [-10, 14, 0], "hd": [4, 16], "fL": [0.17, 0.16, 8, 0], "fR": [-0.17, -0.12, -28, 0], "R": {"p": [-0.16, 1.30, 0.44], "y": [0.12, -0.22, 0.96], "x": [0.05, -0.96, -0.22], "e": [-0.85, -0.3, -0.2]}, "L": {"p": [0.17, 1.17, 0.50], "y": [-0.45, -0.25, 0.85], "x": [0, -1, 0], "e": [0.8, -0.5, 0]}}],
		[0.30, {"h": [0.01, -0.08, 0.05], "hr": [4, 11, 0], "c": [8, 28, 2], "R": {"p": [-0.02, 1.22, 0.62], "y": [0.22, -0.34, 0.90], "x": [0.05, -0.92, -0.34]}, "L": {"p": [0.19, 1.14, 0.54]}}],
		[0.62, {"h": [-0.01, -0.09, -0.02], "hr": [-10, 9, 0], "c": [-20, 20, -3], "R": {"p": [-0.25, 1.17, 0.36], "y": [0.10, -0.30, 0.94], "x": [0.05, -0.94, -0.30], "e": [-0.8, -0.2, -0.5]}, "L": {"p": [0.17, 1.15, 0.50]}}],
		[1.00, {"h": [0, -0.05, 0], "hr": [-5, 6, 0], "c": [-12, 14, 0], "R": {"p": [-0.20, 1.30, 0.40], "y": [0.10, -0.10, 0.98], "x": [0.05, -0.98, -0.1], "e": [-0.85, -0.3, -0.2]}, "L": {"p": [0.17, 1.17, 0.49]}}]]),
	## The same out in the field, down on his heels by a beast on the ground
	"skin": Body.track([
		[0.00, {"h": [0, -0.46, -0.10], "hr": [-6, 26, 0], "c": [-10, 50, 0], "hd": [2, 6], "fL": [0.20, 0.26, 10, 0], "fR": [-0.19, -0.26, -18, 46], "R": {"p": [-0.18, 0.52, 0.46], "y": [0.14, -0.38, 0.90], "x": [0.05, -0.90, -0.38], "e": [-0.85, 0.1, -0.3]}, "L": {"p": [0.17, 0.38, 0.52], "y": [-0.4, -0.4, 0.85], "x": [0, -1, 0], "e": [0.85, 0.1, -0.2]}}],
		[0.30, {"h": [0.01, -0.50, -0.06], "hr": [2, 32, 0], "c": [4, 62, 2], "R": {"p": [-0.04, 0.40, 0.62], "y": [0.22, -0.52, 0.82], "x": [0.05, -0.84, -0.52]}, "L": {"p": [0.19, 0.34, 0.55]}}],
		[0.62, {"h": [-0.01, -0.48, -0.12], "hr": [-12, 26, 0], "c": [-22, 48, -3], "R": {"p": [-0.27, 0.40, 0.34], "y": [0.12, -0.42, 0.90], "x": [0.05, -0.90, -0.42], "e": [-0.8, 0.2, -0.5]}, "L": {"p": [0.17, 0.36, 0.52]}}],
		[1.00, {"h": [0, -0.46, -0.10], "hr": [-6, 26, 0], "c": [-10, 50, 0], "R": {"p": [-0.20, 0.52, 0.42], "y": [0.12, -0.30, 0.94], "x": [0.05, -0.94, -0.30], "e": [-0.85, 0.1, -0.3]}}]]),
	## Food to the mouth, with the hand that holds nothing
	"eat": _bite("R", -1.0),
	"eatL": _bite("L", 1.0),
	## To the hip for what hangs there, and up with it; or down with it and away
	"draw": Body.track([
		[0.00, {"h": [0, -0.02, 0], "hr": [2, 1, 0], "c": [12, 4, 0], "hd": [8, 14], "R": {"p": [0.10, 1.02, 0.22], "y": [0.25, -0.85, -0.35], "x": [0, -0.3, 0.9], "e": [-0.8, -0.4, 0.2]}}],
		[0.36, {"c": [16, 5, 0], "R": {"p": [0.17, 0.98, 0.12], "y": [0.20, -0.85, -0.45]}}],
		[0.70, {"c": [-6, 2, 0], "hd": [0, 2], "R": {"p": [-0.18, 1.14, 0.42], "y": [0.30, 0.60, 0.72], "x": [0, -0.7, 0.6]}}],
		[1.00, {"c": [-6, 2, 0], "hd": [0, 0], "R": {"p": [-0.29, 0.98, 0.28], "y": [-0.10, -0.10, 0.98], "x": [0, -0.98, -0.1]}}]]),
	## Down on one knee's bend to something on the ground, the back kept, and up with it
	"pick": Body.track([
		[0.00, {"h": [0, -0.06, 0], "hr": [-4, 8, 0], "c": [-6, 14, 0], "fL": [0.15, 0.20, 6, 0], "fR": [-0.15, -0.16, -24, 6], "R": {"p": [-0.20, 0.96, 0.32], "y": [0.2, -0.4, 0.9], "x": [0.9, 0, -0.2], "e": [-0.7, -0.4, -0.5]}, "L": {"p": [0.19, 0.84, 0.30], "y": [-0.5, 0, 0.85], "x": [0, -1, 0], "e": [0.45, -0.8, -0.4]}}],
		[0.42, {"h": [0, -0.53, -0.08], "hr": [-8, 38, 0], "c": [-14, 74, 0], "hd": [0, 40], "fL": [0.15, 0.26, 6, 0], "fR": [-0.15, -0.28, -18, 50], "R": {"p": [-0.05, 0.10, 0.50], "y": [0.3, -0.75, 0.6], "x": [0.9, 0.2, -0.2]}, "L": {"p": [0.17, 0.50, 0.32], "y": [-0.6, 0, 0.8], "x": [0, -1, 0]}}],
		[0.60, {"h": [0, -0.38, -0.05], "hr": [-6, 26, 0], "c": [-10, 46, 0], "R": {"p": [-0.10, 0.34, 0.44], "y": [0.4, -0.5, 0.75]}}],
		[1.00, {"h": [0, -0.04, 0], "hr": [-2, 5, 0], "c": [-3, 9, 0], "fR": [-0.14, -0.14, -20, 0], "R": {"p": [-0.20, 1.04, 0.32], "y": [0.3, 0.2, 0.9], "x": [0.8, -0.4, -0.2]}, "L": {"p": [0.24, 0.92, 0.18], "y": [-0.3, -0.2, 0.9], "x": [0, -1, 0]}}]]),
	## A dead beast taken by the shanks and swung up onto his shoulders; his hands go with it (src/borne.gd)
	"heave": Body.track([
		[0.00, {"h": [0, -0.06, 0], "hr": [0, 8, 0], "c": [0, 12, 0], "fL": [0.18, 0.16, 12, 0], "fR": [-0.18, -0.08, -16, 0]}],
		[0.28, {"h": [0, -0.50, -0.12], "hr": [0, 36, 0], "c": [0, 62, 0], "hd": [0, -14], "fL": [0.19, 0.20, 14, 0], "fR": [-0.19, -0.18, -18, 40]}],
		[0.38, {"h": [0, -0.50, -0.12], "hr": [0, 34, 0], "c": [0, 56, 0], "hd": [0, -10], "fR": [-0.19, -0.18, -18, 36]}],
		[0.62, {"h": [0, -0.20, 0.04], "hr": [0, 0, 0], "c": [0, -4, 0], "hd": [0, 10], "fR": [-0.19, -0.18, -18, 10]}],
		[0.82, {"h": [0, -0.19, 0], "hr": [0, 10, 0], "c": [0, 24, 0], "hd": [0, -6], "fR": [-0.19, -0.16, -18, 4]}],
		[1.00, {"h": [0, -0.07, 0], "hr": [0, 6, 0], "c": [0, 10, 0], "fR": [-0.18, -0.10, -16, 0]}]]),
	## Thrown off again, back over his shoulders
	"shed": Body.track([
		[0.00, {"h": [0, -0.08, 0], "hr": [0, 6, 0], "c": [0, 12, 0]}],
		[0.30, {"h": [0, -0.12, 0.05], "hr": [0, -2, 0], "c": [0, -8, 0], "hd": [0, 14], "R": {"p": [-0.36, 1.50, 0.12], "y": [-0.3, 0.4, 0.8], "x": [0, -1, 0.3], "e": [-0.8, -0.5, -0.3]}, "L": {"p": [0.36, 1.50, 0.12], "y": [0.3, 0.4, 0.8], "x": [0, -1, 0.3], "e": [0.8, -0.5, -0.3]}}],
		[1.00, {"h": [0, -0.02, 0], "c": [0, 2, 0], "R": {"p": [-0.28, 0.92, 0.12], "y": [-0.1, 0.0, 1.0]}, "L": {"p": [0.28, 0.92, 0.12], "y": [0.1, 0.0, 1.0]}}]]),
	## And laid from there on a table
	"lay": Body.track([
		[0.00, {"h": [0, -0.08, 0], "hr": [0, 6, 0], "c": [0, 12, 0], "fL": [0.18, 0.16, 12, 0], "fR": [-0.18, -0.10, -16, 0]}],
		[0.28, {"h": [0, -0.16, 0], "hr": [0, 2, 0], "c": [0, 2, 0], "hd": [0, 8]}],
		[0.70, {"h": [0, -0.16, -0.06], "hr": [0, 18, 0], "c": [0, 38, 0], "hd": [0, -8]}],
		[1.00, {"h": [0, -0.02, 0], "hr": [0, 1, 0], "c": [0, 3, 0]}]]),
	## Pulled from a bush or a wreck, at the height of the belt
	"pull": Body.track([
		[0.00, {"h": [0, -0.04, 0], "c": [0, 8, 0], "fL": [0.15, 0.18, 6, 0], "fR": [-0.15, -0.14, -24, 0], "R": {"p": [-0.18, 1.02, 0.36], "y": [0.5, 0.1, 0.8], "x": [0, -1, 0.1], "e": [-0.7, -0.7, 0]}, "L": {"p": [0.18, 1.00, 0.36], "y": [-0.5, 0.1, 0.8], "x": [0, -1, 0.1], "e": [0.7, -0.7, 0]}}],
		[0.36, {"h": [0, -0.10, 0.06], "hr": [0, 10, 0], "c": [-4, 28, 0], "R": {"p": [-0.10, 0.94, 0.62]}, "L": {"p": [0.10, 0.92, 0.58]}}],
		[0.62, {"h": [0, -0.09, -0.08], "hr": [0, 0, 0], "c": [-10, -2, 0], "fL": [0.15, 0.18, 6, 0], "R": {"p": [-0.20, 1.08, 0.28], "y": [0.4, 0.5, 0.75]}, "L": {"p": [0.16, 1.04, 0.30], "y": [-0.4, 0.5, 0.75]}}],
		[1.00, {"h": [0, -0.02, 0], "hr": [0, 1, 0], "c": [0, 3, 0], "R": {"p": [-0.24, 0.98, 0.24], "y": [0.2, 0.1, 0.95]}, "L": {"p": [0.24, 0.96, 0.20], "y": [-0.2, 0.1, 0.95]}}]]),
	## A light blow taken: turned from it, the arms drawn in, and the eyes back on it
	"flinch": Body.track([
		[0.00, {"h": [0, -0.10, -0.10], "hr": [-10, -3, 0], "c": [-14, -14, -8], "fL": [0.15, 0.20, 6, 0], "fR": [-0.17, -0.24, -34, 0], "hd": [10, 14]}],
		[0.40, {"h": [0, -0.13, -0.09], "hr": [-10, 6, 0], "c": [-10, 18, -5], "hd": [2, 8]}],
		[1.00, {"h": [0, -0.05, 0], "hr": [-12, 4, 0], "c": [-12, 8, 0], "hd": [0, 0]}]]),
}.merged(Blows.tracks()).merged(Greats.tracks())

## He aims a throw: as the throw begins, held there
static var AIM := {"spear": _aim(TRACK.throwSpear), "throw": _aim(TRACK.throwAxe)}
static func _aim(T: Body.Track) -> Body.Pose:
	var q := Body.Pose.new()
	q.track = T
	q.k = 26.0
	q.kh = 40.0
	q.kin = 30.0
	q.has_r = true
	q.has_l = true
	return q
static var _less := {}
## The same stand without a hand's part in it: "L", "R" or "RL". That hand is led by itself, or goes with his movements.
static func without(p: Body.Pose, hands: String) -> Body.Pose:
	var key := [p, hands]
	if _less.has(key): return _less[key]
	var q := Body.Pose.new()
	for k in ["v", "k", "kh", "kin", "chest", "body", "head", "has_r", "has_l", "haft", "askew", "sway", "rides"]: q.set(k, p.get(k))
	if hands.contains("R"): q.has_r = false
	if hands.contains("L"): q.has_l = false
	_less[key] = q
	return q

## The archer's stand: the chest turned as he draws, his hands the movement's own (Hero.bow_q).
static func archer(chest: Quaternion, kin := 13.0) -> Body.Pose:
	var q := Body.Pose.new()
	q.v = POSE.ready.v
	q.q = chest
	q.by_q = true
	q.body = 0.0
	q.head = 0.0
	q.kin = kin
	q.k = 30.0
	return q

## A blow taken on the shield: it gives a hand's breadth and tips, and comes back; the parry drives it out. [when, how far before him, tip]
const BLOCK := [[0.0, 0.42, 0.0], [0.16, 0.30, -15.0], [0.45, 0.34, -7.0], [1.0, 0.42, 0.0]]
const PARRY := [[0.0, 0.42, 0.0], [0.12, 0.64, 8.0], [0.45, 0.60, 6.0], [1.0, 0.42, 0.0]]

## Where the shield is at u of it, as a hand led (Body.reach_l).
static func board_at(K: Array, u: float, yaw := 10.0) -> Dictionary:
	var i := 0
	while i < K.size() - 2 and K[i + 1][0] < u: i += 1
	var a: Array = K[i]
	var b: Array = K[i + 1]
	var s := clampf((u - a[0]) / (b[0] - a[0]), 0.0, 1.0)
	var e := s * s * (3.0 - 2.0 * s) if i > 0 else 1.0 - (1.0 - s) * (1.0 - s)
	var d := board(0.03, 1.15, lerpf(a[1], b[1], e), yaw, lerpf(a[2], b[2], e))
	for k in d: d[k] = Body.v3(d[k])
	return d

## Off the ground, along the whole way of the leap (u: 0 as he leaves it, 0.5 at the top, 1 as he meets it). From a run he pushes off, drives the knee, changes legs at the top and reaches for the
## ground with the foot that was behind; from a stand he stretches, draws his legs up and lets them down before him. The arms go against the legs, bent as in his run: each hand by his side forward or
## back and never round him, a little out at the top (Robin, 2026-12-28: they "move around spiraling in an odd way").
## F: the leg before, B: the one behind; A: the arm on the side of the leg before, O: the other. All as if the left leg were before; for the right one it is turned about (`_other`).
const LEAP_RUN := [
	[0.00, {"h": [0, 0.03, 0.05], "hr": [-10, 2, -3], "c": [12, -3, 2], "fL": [0.12, 0.34, 2, -4, 0.36], "fR": [-0.12, -0.50, -8, 66, 0.02],
		"L": [[0.30, 1.03, 0.00], [-0.15, 0.6, 0.8], [-0.1, -0.8, 0.6], [0.35, 0.1, -1]], "R": [[-0.20, 1.27, 0.38], [0.2, 0.95, -0.2], [0.25, 0.3, 0.9], [-0.45, -1, -0.1]]}],
	[0.20, {"h": [0, 0.05, 0.05], "hr": [-8, 4, -4], "c": [12, -2, 4], "fL": [0.12, 0.48, 0, -10, 0.44], "fR": [-0.13, -0.46, -12, 58, 0.16],
		"L": [[0.33, 1.07, 0.02], [-0.15, 0.65, 0.75], [-0.05, -0.7, 0.7], [0.45, 0.0, -1]], "R": [[-0.23, 1.32, 0.39], [0.2, 0.95, -0.2], [0.2, 0.35, 0.9], [-0.5, -1, -0.1]]}],
	[0.48, {"h": [0, 0.02, 0.0], "hr": [0, 8, 0], "c": [2, 8, 1], "fL": [0.13, 0.26, 2, 10, 0.30], "fR": [-0.14, -0.20, -8, 46, 0.40],
		"L": [[0.36, 1.12, 0.14], [-0.15, 0.8, 0.55], [0.0, -0.45, 0.9], [0.6, -0.4, -0.8]], "R": [[-0.32, 1.22, 0.30], [0.2, 0.95, 0.0], [0.05, 0.1, 1], [-0.6, -0.8, -0.4]]}],
	[0.74, {"h": [0, -0.01, -0.02], "hr": [7, 6, 3], "c": [-9, 13, -2], "fL": [0.13, -0.10, 6, 34, 0.18], "fR": [-0.12, 0.32, -2, -2, 0.30],
		"L": [[0.29, 1.17, 0.27], [-0.2, 0.95, 0.1], [-0.1, 0.05, 1], [0.5, -0.9, -0.4]], "R": [[-0.34, 1.10, 0.14], [0.15, 0.8, 0.5], [0.0, -0.4, 0.9], [-0.55, -0.4, -0.8]]}],
	[1.00, {"h": [0, -0.05, -0.03], "hr": [9, 5, 2], "c": [-11, 13, -2], "fL": [0.13, -0.32, 8, 46, 0.22], "fR": [-0.12, 0.34, -2, -14, 0.05],
		"L": [[0.22, 1.18, 0.35], [-0.2, 0.95, -0.1], [-0.2, 0.15, 0.95], [0.45, -1, -0.1]], "R": [[-0.30, 1.01, 0.03], [0.15, 0.65, 0.75], [0.05, -0.7, 0.7], [-0.4, 0.0, -1]]}]]
const LEAP_STAND := [
	[0.00, {"h": [0, 0.04, 0.02], "hr": [0, -2, 0], "c": [0, -6, 0], "fL": [0.11, -0.06, 6, 60, -0.13], "fR": [-0.11, -0.12, -8, 62, -0.12],
		"L": [[0.29, 1.12, 0.30], [-0.15, 0.95, -0.1], [-0.1, 0.15, 1], [0.5, -0.9, -0.3]], "R": [[-0.29, 1.10, 0.29], [0.15, 0.95, -0.1], [0.1, 0.15, 1], [-0.5, -0.9, -0.3]]}],
	[0.20, {"h": [0, 0.05, 0.0], "hr": [0, 0, 0], "c": [3, -4, 0], "fL": [0.12, -0.02, 8, 54, -0.02], "fR": [-0.12, -0.20, -10, 62, 0.00],
		"L": [[0.34, 1.24, 0.32], [-0.15, 0.95, -0.1], [0.05, 0.3, 0.95], [0.6, -0.9, -0.2]], "R": [[-0.34, 1.26, 0.33], [0.15, 0.95, -0.1], [-0.05, 0.3, 0.95], [-0.6, -0.9, -0.2]]}],
	[0.50, {"h": [0, 0.0, -0.01], "hr": [3, 4, 0], "c": [-3, 11, 0], "fL": [0.15, 0.20, 10, 14, 0.28], "fR": [-0.14, -0.22, -12, 50, 0.34],
		"L": [[0.40, 1.20, 0.27], [-0.15, 0.9, 0.2], [0.2, 0.05, 0.98], [0.7, -0.8, -0.3]], "R": [[-0.41, 1.18, 0.25], [0.15, 0.9, 0.2], [-0.2, 0.05, 0.98], [-0.7, -0.8, -0.3]]}],
	[0.76, {"h": [0, 0.0, -0.02], "hr": [2, 6, 0], "c": [0, 12, 0], "fL": [0.15, 0.16, 8, 6, 0.08], "fR": [-0.15, -0.10, -12, 32, 0.12],
		"L": [[0.41, 1.16, 0.25], [-0.15, 0.9, 0.25], [0.2, 0.0, 0.98], [0.7, -0.75, -0.35]], "R": [[-0.42, 1.14, 0.23], [0.15, 0.9, 0.25], [-0.2, 0.0, 0.98], [-0.7, -0.75, -0.35]]}],
	[1.00, {"h": [0, -0.04, -0.03], "hr": [0, 8, 0], "c": [0, 17, 0], "fL": [0.15, 0.12, 8, 12, -0.02], "fR": [-0.15, -0.06, -12, 24, 0.00],
		"L": [[0.37, 1.02, 0.24], [-0.15, 0.85, 0.4], [0.1, -0.35, 0.93], [0.6, -0.6, -0.6]], "R": [[-0.37, 1.00, 0.22], [0.15, 0.85, 0.4], [-0.1, -0.35, 0.93], [-0.6, -0.6, -0.6]]}]]
static var _leaps := {}
static var _leapt := [PackedVector4Array(), PackedVector4Array()]

## The same pose with left and right changed about.
static func _other(k: Dictionary) -> Dictionary:
	var o := {}
	for n: String in k:
		var a: Array = k[n]
		match n:
			"h": o[n] = [-a[0], a[1], a[2]]
			"hr", "c": o[n] = [-a[0], a[1], -a[2]]
			"fL", "fR": o["fR" if n == "fL" else "fL"] = [-a[0], a[1], -a[2], a[3], a[4]]
			"L", "R": o["R" if n == "L" else "L"] = a.map(func(v: Array) -> Array: return [-v[0], v[1], v[2]])
	return o

static func _leap_track(name_: String, lead: float) -> Body.Track:
	var id := name_ + ("L" if lead > 0.0 else "R")
	if not _leaps.has(id):
		var keys := []
		for q: Array in LEAP_RUN if name_ == "run" else LEAP_STAND:
			var k: Dictionary = (q[1] if lead > 0.0 else _other(q[1])).duplicate()
			for s in ["L", "R"]: k[s] = {"p": k[s][0], "y": k[s][1], "x": k[s][2], "e": k[s][3]}
			keys.append([q[0], k])
		_leaps[id] = Body.track(keys)
	return _leaps[id]

## run: 0 from a stand, 1 from a run, more from a sprint: the longer his stride in the air. lead: the leg before as he leaves the ground, 1 left, -1 right. fall: how far past a leap's own fall
## he is (0 to 1): then his arms go out to keep him upright and give a little up and down; t: seconds in the air.
static func leap(u: float, run: float, lead: float, fall := 0.0, t := 0.0) -> PackedVector4Array:
	var a: PackedVector4Array = _leapt[0]
	var b: PackedVector4Array = _leapt[1]
	if a.is_empty():
		a.resize(Body.N)
		b.resize(Body.N)
	Body.at(_leap_track("stand", lead), u, a)
	Body.at(_leap_track("run", lead), u, b)
	Body.twin(a, b)
	var o := PackedVector4Array()
	o.resize(Body.N)
	var k := minf(1.0, run)
	for i in Body.N: o[i] = a[i].lerp(b[i], k)
	for i in [Body.FL, Body.FR]: o[i].y *= maxf(1.0, run)
	if fall > 0.0:
		var w := t * 6.0
		o[Body.RP] += Vector4(-0.16, 0.12 + 0.05 * sin(w), -0.04, 0.0) * fall
		o[Body.LP] += Vector4(0.16, 0.12 - 0.05 * sin(w), -0.04, 0.0) * fall
		o[Body.FL].y += 0.12 * sin(w * 0.8) * fall
		o[Body.FR].y -= 0.12 * sin(w * 0.8) * fall
	for i in [Body.RQ, Body.LQ]: o[i] = o[i].normalized()
	return o

## Up a ladder or a rope, hand over hand: q from -1 to 1.
static func climb(q: float, rope := false) -> PackedVector4Array:
	var g := func(s: float, k: float) -> Dictionary:
		if rope: return {"p": [s * 0.025, 1.50 + 0.17 * k, 0.31], "y": [-s * 0.25, 0.95, 0.1], "x": [0, -0.1, -1], "e": [s * 0.7, -0.7, 0]}      # one over the other on it
		return {"p": [s * 0.17, 1.42 + 0.20 * k, 0.40 + 0.03 * k], "y": [-s, 0.05, 0.1], "x": [0, -0.2, -1], "e": [s * 0.6, -0.8, 0]}
	return Body.vec({"h": [0.03 * q, -0.03, -0.02], "hr": [0, 6, 2.0 * q], "c": [4.0 * q, 10, 0], "hd": [0, -14], "R": g.call(-1.0, q), "L": g.call(1.0, -q), "fL": [0.12, 0.17, 4, 10, 0.16 + 0.15 * q], "fR": [-0.12, 0.17, -4, 10, 0.16 - 0.15 * q]})

## The hop back or aside, along (x, z) in his own measure; u from 0 to 1.
static func hop(u: float, x: float, z: float) -> PackedVector4Array:
	var e := sin(PI * minf(1.0, u))
	var a := u / 0.22 if u < 0.22 else 1.0
	var b := maxf(0.0, (u - 0.62) / 0.38)
	var r := 0.34 * a * (1.0 - b * 0.4)
	var by_left := x > 0.3 or absf(x) <= 0.3 and z < 0.0
	var k := 1.0 if by_left else -1.0
	var near := [0.13 * k + x * r, z * r]
	var far := [-0.13 * k - x * r * 1.05, -z * r * 0.8]
	var l: Array = near if by_left else far
	var g: Array = far if by_left else near
	return Body.vec({"h": [-x * 0.05 * a, -0.10 - 0.05 * (1.0 - e) - 0.09 * b, -z * 0.05 * a], "hr": [0, z * 5.0, -x * 8.0 * a], "c": [0, 10.0 + z * 4.0 + 10.0 * b, x * 6.0 * a],
		"fL": [l[0], l[1], 6, 6.0 * a if by_left else 30.0 * a * (1.0 - b)], "fR": [g[0], g[1], -14, 30.0 * a * (1.0 - b) if by_left else 6.0 * a]})
