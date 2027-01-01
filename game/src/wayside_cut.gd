class_name WaysideCut
extends RefCounted
## A cut in a trunk that still stands (the woodcutter's oak, src/wayside_more.gd): what the axe has taken is taken out of the shape itself, and the fresh wood laid in. Reckoned beside the game, once for the place.
##   cuts: [which way it looks (Vector2 x, z in the shape's own measure), how high its floor is, how high its mouth is at the bark, how far from the heart it ends, whether its floor is above (a cut from below)]

const RIM := Color("7a5f40")
const SAP := Color("ecd6a6")
const HEART := Color("cda06a")
const DEEP := Color("8f6a42")

var V: PackedVector3Array
var N: PackedVector3Array
var T: PackedFloat32Array
var C: PackedByteArray
var E: PackedByteArray      ## what a leaf hangs by: nothing on a trunk, but it is in the shape
var I: PackedInt32Array
var form := 0

static func make(shape: ArrayMesh, cuts: Array) -> ArrayMesh:
	var o := WaysideCut.new()
	var A := shape.surface_get_arrays(0)
	o.V = A[Mesh.ARRAY_VERTEX]
	o.N = A[Mesh.ARRAY_NORMAL]
	if A[Mesh.ARRAY_TANGENT] != null: o.T = A[Mesh.ARRAY_TANGENT]
	o.C = A[Mesh.ARRAY_CUSTOM0]
	if A[Mesh.ARRAY_CUSTOM1] != null: o.E = A[Mesh.ARRAY_CUSTOM1]
	o.I = A[Mesh.ARRAY_INDEX]
	for q: Array in cuts: o._cut(q[0], q[1], q[2], q[3])
	A[Mesh.ARRAY_VERTEX] = o.V
	A[Mesh.ARRAY_NORMAL] = o.N
	if o.T: A[Mesh.ARRAY_TANGENT] = o.T
	A[Mesh.ARRAY_CUSTOM0] = o.C
	if o.E: A[Mesh.ARRAY_CUSTOM1] = o.E
	A[Mesh.ARRAY_INDEX] = o.I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, shape.surface_get_format(0) & ~(Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
	return m

var _u: Vector2
var _y := 0.0
var _d := 0.0
var _k := 0.0

func _floor_(p: Vector3) -> float: return p.y - _y
func _slope(p: Vector3) -> float: return p.y - _y - (Vector2(p.x, p.z).dot(_u) - _d) * _k

func _cut(u: Vector2, y: float, mouth: float, d: float) -> void:
	_u = u.normalized()
	_y = y
	_d = d
	_k = mouth / 0.30      # so high where the bark is, some 0.3 out from where it ends
	var left := PackedInt32Array()
	var low := PackedInt32Array()      # points of the bark's edge round the floor, and round the slope
	var high := PackedInt32Array()
	var turns := 0.0
	var some := -1
	for i in range(0, I.size(), 3):
		var a := V[I[i]]
		var b := V[I[i + 1]]
		var c := V[I[i + 2]]
		var top := maxf(a.y, maxf(b.y, c.y))
		var out := top < y or minf(a.y, minf(b.y, c.y)) > y + mouth * 1.8
		if not out:
			out = maxf(Vector2(a.x, a.z).dot(_u), maxf(Vector2(b.x, b.z).dot(_u), Vector2(c.x, c.z).dot(_u))) < d or _slope(a) >= 0.0 and _slope(b) >= 0.0 and _slope(c) >= 0.0
		if out:
			left.append(I[i])
			left.append(I[i + 1])
			left.append(I[i + 2])
			continue
		if some < 0: some = I[i]
		turns += signf((b - a).cross(c - a).dot(N[I[i]]))
		var P := PackedInt32Array([I[i], I[i + 1], I[i + 2]])
		_fan(left, _clip(P, _floor_, -1.0))
		var up := _clip(P, _floor_, 1.0)
		_fan(left, _clip(up, _slope, 1.0))
		for j in _clip(up, _slope, -1.0):
			if absf(_floor_(V[j])) < 1e-4: low.append(j)
			if absf(_slope(V[j])) < 1e-4: high.append(j)
	I = left
	if some < 0: return
	_face(low, some, Vector3.UP, turns)
	_face(high, some, Vector3(_u.x * _k, -1.0, _u.y * _k).normalized(), turns)

func _fan(L: PackedInt32Array, P: PackedInt32Array) -> void:
	for i in range(2, P.size()):
		L.append(P[0])
		L.append(P[i - 1])
		L.append(P[i])

func _clip(P: PackedInt32Array, f: Callable, side: float) -> PackedInt32Array:
	var o := PackedInt32Array()
	for i in P.size():
		var a := P[i]
		var b := P[(i + 1) % P.size()]
		var fa: float = f.call(V[a]) * side
		var fb: float = f.call(V[b]) * side
		if fa >= -1e-6: o.append(a)
		if fa > 1e-6 and fb < -1e-6 or fa < -1e-6 and fb > 1e-6: o.append(_mid(a, b, fa / (fa - fb)))
	return o

func _mid(a: int, b: int, t: float) -> int:
	return _point(V[a].lerp(V[b], t), N[a].lerp(N[b], t).normalized(), a if t < 0.5 else b)

func _point(p: Vector3, n: Vector3, like: int, col := Color(0, 0, 0, 0)) -> int:
	V.append(p)
	N.append(n)
	if T: T.append_array(T.slice(like * 4, like * 4 + 4))
	if col.a > 0.0: C.append_array([col.r8, col.g8, col.b8, C[like * 4 + 3]])
	else: C.append_array(C.slice(like * 4, like * 4 + 4))
	if E: E.append_array(E.slice(like * 8, like * 8 + 8))
	return V.size() - 1

## The wood laid bare, from the bark in to the line where the cut ends: dark at the rim, pale, then redder toward the heart, and a shade in the depth of it.
func _face(edge: PackedInt32Array, like: int, n: Vector3, turns: float) -> void:
	var side := Vector2(-_u.y, _u.x)
	var at := {}
	for i in edge:      # one point for every centimetre across, the outermost
		var p := V[i]
		var k := roundi(Vector2(p.x, p.z).dot(side) / 0.012)
		if not at.has(k) or Vector2(p.x, p.z).dot(_u) > Vector2(at[k].x, at[k].z).dot(_u): at[k] = p
	var K := at.keys()
	K.sort()
	var rows := []
	for k: int in K:
		var p: Vector3 = at[k]
		var deep := maxf(0.0, Vector2(p.x, p.z).dot(_u) - _d)
		var to := p - Vector3(_u.x, 0, _u.y) * deep
		to.y = _y
		var row := PackedInt32Array()
		var chip := 0.90 + 0.14 * absf(sin(k * 1.7) * cos(k * 0.61))      # each blow has left its own face
		for e: Array in [[0.0, RIM], [0.010, RIM], [0.013, SAP], [0.07, SAP.lerp(HEART, 0.25)], [0.15, HEART], [9.0, DEEP]]:
			var t := clampf(e[0] / maxf(1e-3, deep), 0.0, 1.0)
			var c: Color = e[1] * chip
			c.a = 1.0
			row.append(_point(p.lerp(to, t), n, like, c))
		rows.append(row)
	for i in range(1, rows.size()):
		if absf(K[i] - K[i - 1]) > 14: continue
		for j in range(1, 6):
			_tri(rows[i - 1][j - 1], rows[i][j - 1], rows[i][j], n, turns)
			_tri(rows[i - 1][j - 1], rows[i][j], rows[i - 1][j], n, turns)

func _tri(a: int, b: int, c: int, n: Vector3, turns: float) -> void:
	var s := (V[b] - V[a]).cross(V[c] - V[a]).dot(n)
	if absf(s) < 1e-9: return
	I.append(a)
	if s * turns > 0.0:
		I.append(b)
		I.append(c)
	else:
		I.append(c)
		I.append(b)
