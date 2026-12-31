class_name LogWalls
## Walls of logs as they are built (three judges of whole houses, 2026-12-31: "Logs all butt on one vertical seam per piece"; how, mine). Every piece was its own row of short logs, thick or thin and light or dark as each was made, and all of
## them ended at one line up the wall. Now a log goes on over the joint into the next piece: at the joint every course has the same round (RING) and the same tone (_tones), whichever piece it comes from. A log is not endless either: here and there
## two are butted, and where goes by the place in the world, so that both pieces say the same of it: in a course every fourth joint, no two courses that lie on each other at the same one (AT).
## Where the logs end against anything else, a post, a wall of another kind, the open side of a wall pushed out, a squared upright clasps them, thicker than they are: their round ends stood out there like the teeth of a saw. The ends that nobody
## sees any more are left out, which is more than the uprights cost.

const HIGH := {"logBig": 0.40, "logs": 0.28}      ## how high a course is,
## and the round of a log at a joint: how far to the side and how far up from its middle each corner lies. The same seen from either side.
const RING := {"logBig": [Vector2(0.179, 0), Vector2(0.179, 0.081), Vector2(0.150, 0.150), Vector2(0.081, 0.196), Vector2(0, 0.213), Vector2(-0.081, 0.196), Vector2(-0.150, 0.150), Vector2(-0.179, 0.081),
	Vector2(-0.179, 0), Vector2(-0.179, -0.081), Vector2(-0.150, -0.150), Vector2(-0.081, -0.196), Vector2(0, -0.213), Vector2(0.081, -0.196), Vector2(0.150, -0.150), Vector2(0.179, -0.081)],
	"logs": [Vector2(0.148, 0), Vector2(0.119, 0.087), Vector2(0.046, 0.141), Vector2(-0.046, 0.141), Vector2(-0.119, 0.087), Vector2(-0.148, 0), Vector2(-0.119, -0.087), Vector2(-0.046, -0.141), Vector2(0.046, -0.141), Vector2(0.119, -0.087)]}
const AT := [0, 2, 1, 3, 0, 2, 3, 1, 0, 2, 1, 3]      ## at which of four joints the logs of each course are butted
## How it ends, times Joinery.CLASPS beside what joinery.gd says of it: nought: as it was made; 1 to 4: the logs go on, and which of them are butted; else an upright clasps them, and by what: a wall with a squared post, a round post, nothing that hides their ends.
enum {AS_IT_IS, GOES_ON, SQUARED = 5, ROUND = 6, OPEN = 7, STONE = 8}
const CLASP := {SQUARED: 0.075, ROUND: 0.155, OPEN: 0.0, STONE: -0.04}      ## how far from the end it begins (stone does not end at a line, so there it goes in among the stones),
const OVER := 0.003          ## what goes on reaches so far into the next piece, or the light would come in between
const MOSS := {"logBig": 0.12, "logs": 0.08}      ## how far from the wall's middle the moss lies
const WIDE := 0.115          ## how wide it is,
const PROUD := 0.045         ## how far it stands out from the logs,
const EDGE := 0.016          ## and what is taken off its edges

# ---------------------------------------------------------------- what it meets

## Which joint of the wall this is, of four. Both pieces ask it of the same two ends, so that they never disagree.
static func joint(p: Build.Piece, E: Vector3, q: Build.Piece, F: Vector3) -> int:
	var way := _way(p) + _way(q)
	var at := (E + F) * 0.5
	return posmod(floori(at.dot(way.normalized()) / 2.0 + 0.137) + roundi(at.y * 1.7), 4)

static func _way(p: Build.Piece) -> Vector3:
	var x := p.X.basis.x
	return -x if x.x < -0.01 or absf(x.x) <= 0.01 and x.z < 0.0 else x

# ---------------------------------------------------------------- how it is laid

static var _of := {}      ## a shape's ends, sought out once: for the left and the right the corners of the log's round there, [corner, part, course, which of RING], of the last but one, of the one before that; then what else lies there, and the faces without the logs' ends
static var _hue := {}

static func _ends(name_: String, k: String, a: Array, P: PackedFloat32Array) -> Array:
	if _of.has(name_): return _of[name_]
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var h: float = HIGH[k]
	var o := []
	for i in 2: o.append({"last": [], "near": [], "in": [], "moss": []})
	var cap := PackedByteArray()
	cap.resize(V.size())
	for i in P.size() / 10:
		var role := int(P[i * 10 + 2])
		if role != Joinery.SPAN and role != Joinery.LONG: continue
		var stub := _stub(a, int(P[i * 10]), int(P[i * 10 + 1])) if role == Joinery.LONG else {}
		var log_ := P[i * 10 + 5] - P[i * 10 + 4] > 1.9 and P[i * 10 + 8] < 0.0 and P[i * 10 + 9] > 0.0
		for j in range(int(P[i * 10]), int(P[i * 10 + 1])):
			var v := V[j]
			var x := absf(v.x)
			if stub.has(j):
				cap[j] = 1 if v.x < 0.0 else 2
				continue
			var q: Dictionary = o[0 if v.x < 0.0 else 1]
			if not log_:
				if x > 0.99 and P[i * 10 + 5] - P[i * 10 + 4] > 1.9: q.moss.append([j, i])
				continue
			var g := clampi(floori(v.y / h), 0, 9)
			if x > 0.995:
				if absf(N[j].x) > 0.95: cap[j] = 1 if v.x < 0.0 else 2
				else: q.last.append([j, i, _course(k, g, v), _which(k, _course(k, g, v), v)])
			elif x > 0.985: q.near.append([j, i, _course(k, g, v), _which(k, _course(k, g, v), v)])
			elif x > 0.65 and x < 0.73: q["in"].append([j, i])
	# the faces but for the ends of the logs: on the left, on the right, on both
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var F := [I]
	for less in [1, 2, 3]:
		var f := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var c := cap[I[t]] | cap[I[t + 1]] | cap[I[t + 2]]
			if c & less == 0: f.append_array([I[t], I[t + 1], I[t + 2]])
		F.append(f)
	_of[name_] = [o, F]
	return _of[name_]

## A log that was made in one with its end over the corner (a few were): the corners of that end. They go when it has none.
static func _stub(a: Array, from: int, to: int) -> Dictionary:
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var F := []
	for t in range(0, I.size(), 3): if I[t] >= from and I[t] < to: F.append([I[t], I[t + 1], I[t + 2]])
	var o := {}
	for j in range(from, to): if absf(V[j].x) > 1.02: o[j] = true
	var was := -1
	while was != o.size():
		was = o.size()
		for f: Array in F: if o.has(f[0]) or o.has(f[1]) or o.has(f[2]): for j: int in f: o[j] = true
	return o

## The course a corner of a log belongs to: two overlap a little, and the one is chosen whose round it lies on.
static func _course(k: String, g: int, v: Vector3) -> int:
	var best := g
	var least := 9.0
	for c: int in [g - 1, g, g + 1]:
		if c < 0 or c * HIGH[k] > 2.7: continue
		var u: float = v.y - (c + 0.5) * float(HIGH[k])
		var far: float = absf(sqrt(pow(u / RING[k][RING[k].size() / 4].y, 2) + pow(v.z / RING[k][0].x, 2)) - 1.0)
		if far < least - 0.02:
			least = far
			best = c
	return best

static func _which(k: String, c: int, v: Vector3) -> int:
	var at := Vector2(v.z, v.y - (c + 0.5) * HIGH[k])
	var best := 0
	var least := 9.0
	for i in RING[k].size():
		var d := absf((RING[k][i] as Vector2).angle_to(at))
		if d < least:
			least = d
			best = i
	return best

## The tone of each course where two pieces meet: midway between the two looks a wall of logs has.
static func _tones(k: String) -> Array:
	if _hue.has(k): return _hue[k]
	var sum := {}
	for v in 2:
		var name_ := "joined.%s.%d" % [k, v]
		var src := Shades.mesh(name_)
		var a := src.surface_get_arrays(0)
		var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for q: Dictionary in _ends(name_, k, a, Joinery.parts(src, name_))[0]: for w: Array in q["in"]:
			var c := clampi(floori(V[w[0]].y / HIGH[k]), 0, 9)
			sum[c] = sum.get(c, Vector4.ZERO) + Vector4(C[w[0] * 4], C[w[0] * 4 + 1], C[w[0] * 4 + 2], 1)
	var o := []
	for c in 10: o.append((sum[c] as Vector4) / sum[c].w if sum.has(c) else Vector4(110, 86, 66, 1))
	_hue[k] = o
	return o

## Its ends put to what stands there. a: the shape laid out for its width, L: how (joinery.gd); x0, x1: where it ends; how: the two of them; c: what is cut off it, low: it stands on stones.
static func lay(a: Array, name_: String, k: String, P: PackedFloat32Array, L: PackedVector3Array, x0: float, x1: float, how: Array, c: Fit.Cut, low: bool) -> void:
	var E := _ends(name_, k, Joinery._arrays[name_], P)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL].duplicate()
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0].duplicate()
	var I: PackedInt32Array = E[1][(1 if how[0] else 0) + (2 if how[1] else 0)].duplicate()
	var ring: Array = RING[k]
	var h: float = HIGH[k]
	var r2 := Vector2(ring[0].x, ring[ring.size() / 4].y)
	for i in 2:
		var is_: int = how[i]
		if is_ == AS_IT_IS: continue
		var x := x1 if i else x0
		if is_ >= SQUARED:
			var from := minf(CLASP[is_], maxf(0.0, (x1 - x0) / 2.0 - WIDE))
			var to := x + (from + WIDE / 2.0) * (1.0 if i == 0 else -1.0)      # within it the logs end, or they would be seen again between it and the post
			for w: Array in E[0][i].last + E[0][i].near: V[w[0]].x = to
			for j in V.size(): if V[j].x < to if i == 0 else V[j].x > to: V[j].x = to
			_upright(V, N, C, I, x + from if i == 0 else x - from - WIDE, r2.x + PROUD, c, -0.09 if low else 0.0)
			continue
		var tones := _tones(k)
		_moss(V, E[0][i].moss, k, x)
		for last in 2: for w: Array in E[0][i].last if last else E[0][i].near:
			var j: int = w[0]
			var r: Vector2 = ring[w[3]]
			var butt: bool = AT[w[2]] == is_ - GOES_ON
			if butt and last: r *= 1.0 - 0.012 / r.length()
			V[j].y = ((w[2] + 0.5) * h + r.y) * L[w[1] * 3].y + L[w[1] * 3 + 1].y
			V[j].z = r.x
			V[j].x = x + (0.0 if butt else OVER if i else -OVER) if last else x + (0.01 if i == 0 else -0.01)
			if butt: for n in 3: C[j * 4 + n] = roundi(C[j * 4 + n] * (0.40 if last else 0.92))
			else:
				N[j] = Vector3(0, r.y / (r2.y * r2.y), r.x / (r2.x * r2.x)).normalized()
				for n in 3: C[j * 4 + n] = roundi(tones[w[2]][n])
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_CUSTOM0] = C
	a[Mesh.ARRAY_INDEX] = I
	a[Mesh.ARRAY_TANGENT] = null

## The moss between the logs goes on over the joint with them: every strip ends in one place there.
static func _moss(V: PackedVector3Array, M: Array, k: String, x: float) -> void:
	var mid := {}
	for w: Array in M:
		var q: Vector4 = mid.get(w[1], Vector4.ZERO)
		mid[w[1]] = q + Vector4(0, V[w[0]].y, V[w[0]].z, 1)
	for w: Array in M:
		var q: Vector4 = mid[w[1]] / mid[w[1]].w
		V[w[0]] += Vector3(0, roundf(q.y / HIGH[k]) * HIGH[k] - q.y, signf(q.z) * MOSS[k] - q.z)
		V[w[0]].x = x + (OVER if x > 0.0 else -OVER)

## A squared upright with its edges taken off, from x on, as high as the wall is there.
static func _upright(V: PackedVector3Array, N: PackedVector3Array, C: PackedByteArray, I: PackedInt32Array, x: float, deep: float, c: Fit.Cut, foot: float) -> void:
	var tone := Color(Shades.IS.frame)
	var round_ := PackedVector2Array()
	for q in [Vector2(0, -1), Vector2(1, -1), Vector2(1, 1), Vector2(0, 1)]:
		var at := Vector2(x + WIDE * q.x, deep * q.y)
		var a := Vector2(EDGE if q.x == 0.0 else -EDGE, 0)
		var b := Vector2(0, -EDGE * q.y)
		if q.x == 0.0 and q.y < 0.0 or q.x == 1.0 and q.y > 0.0: round_.append_array([at + b, at + a])
		else: round_.append_array([at + a, at + b])
	var top := func(u: float) -> float: return minf(2.80, c.high(u)) if c else 2.80
	var put := func(P: Array, n: Vector3, light: float) -> void:
		var from := V.size()
		for p: Vector3 in P:
			V.append(p)
			N.append(n)
			var l := light * (0.72 if p.y < 0.05 else 1.0)
			C.append_array([roundi(tone.r8 * l), roundi(tone.g8 * l), roundi(tone.b8 * l), 255])
		for t in range(2, P.size()): I.append_array([from, from + t, from + t - 1])
	for i in 8:
		var u := round_[i]
		var w := round_[(i + 1) % 8]
		var n := Vector3(w.y - u.y, 0, u.x - w.x).normalized()
		put.call([Vector3(u.x, foot, u.y), Vector3(u.x, top.call(u.x), u.y), Vector3(w.x, top.call(w.x), w.y), Vector3(w.x, foot, w.y)], n, 1.25 if i % 2 else 1.0)
	var lid := []
	for u in round_: lid.append(Vector3(u.x, top.call(u.x), u.y))
	put.call(lid, Vector3.UP, 1.1)
