class_name Footing
## The stone footing, laid as the walls of stone are (three judges of whole houses, 2026-12-31: a dark band at every height of a piece, "the side is near white and the front grey with no reason at the corner"; how, mine). It was a block of round stones
## a metre high with another under it down to the ground, and each block showed. Now its sides are one face from the top to the ground, in the courses of the stone walls (masonry.gd): stone goes between stone from one footing to the next, larger stones
## bond its corners, and beside a wall that stands as high the courses are the same. Only the sides that can be seen are drawn, so that a terrace costs less than half of what it did. On top lie the cobbles it always had, in the walls' shade.

const FACE := 1.01           ## so far from its middle its side stands; a piece is 2 m
const IN := 0.27             ## half as thick as the walls its stones are from: so far within the face lies the line the corners turn on
const TOP := -0.045          ## the highest its sides go: the cobbles lie over them,
const BED := -0.112          ## and in this
const SHADE := Vector3(0.83, 0.77, 0.70)      ## the cobbles, so that they are of one stone with the walls: half their own colour, half grey in this shade
const STEP := 0.25           ## its sides go down by so much at a time,
const INTO := 0.30           ## and so far into the ground at the least
enum {ENDS, GOES_ON, TURNS, SHOWS, TURNS_TO, TURNS_OVER}      ## how a side ends: against another that hides its end, on into the next one, round a corner with the corner's stones, or so that the end is seen, or at a corner whose stones are the other's (or whose are the other's and the other is laid as its reflection: masonry.gd)
const OUT := [0.0, 0.15, 0.18, 0.26]      ## it goes out to carry what stands on its edge: logs, big logs, a wall of stone, which had hung over it
const COVERED := -1
const KEPT := 160

static var _made := {}
static var _sides := {}
static var _tops := {}

## Cut askew (a round tower) it is the old block, cut by the card, with more of them under it.
static func old(p: Build.Piece) -> bool: return p.K.cut != null and p.K.cut.askew()

# ---------------------------------------------------------------- what stands round it

## The footings beside it at its own height, each as a box in its own measure.
static func _boxes(p: Build.Piece, R: Array[Build.Piece]) -> Array[Rect2]:
	var o: Array[Rect2] = []
	for q in R:
		if q == p or q.k != "found" or absf(q.y - p.y) > 0.02 or absf(sin(2.0 * (q.a - p.a))) > 0.02 or old(q): continue
		var b := _box(q.K.cut)
		var u := p.inv * (q.X * Vector3(b.position.x, 0, b.position.y))
		var w := p.inv * (q.X * Vector3(b.end.x, 0, b.end.y))
		o.append(Rect2(minf(u.x, w.x), minf(u.z, w.z), absf(u.x - w.x), absf(u.z - w.z)))
	return o

static func _box(c: Fit.Cut) -> Rect2:
	if c == null: return Rect2(-1, -1, 2, 2)
	var x := maxf(-1.0, c.x0)
	var z := maxf(-1.0, c.z0)
	return Rect2(x, z, minf(1.0, c.x1) - x, minf(1.0, c.z1) - z)

## The side of it a number stands for: 0 toward its z, then on toward its x, and so round. Turned so, a side's own z goes outward and its x to the next one.
static func _turn(e: int) -> Basis: return Basis(Vector3.UP, e * PI / 2.0)
## [how far out that side lies, from where to where it goes in its own measure].
static func _reach(b: Rect2, e: int) -> Vector3:
	match e:
		0: return Vector3(b.end.y, b.position.x, b.end.x)
		1: return Vector3(b.end.x, -b.end.y, -b.position.y)
		2: return Vector3(-b.position.y, -b.end.x, -b.position.x)
	return Vector3(-b.position.x, b.position.y, b.end.y)

## Which of OUT a wall over that place on its edge asks for; COVERED: a wall of stone stands before it there, up to its top. The wall goes along x or z of the footing, whichever that edge does.
static func _bears(W: Array, at: Vector3) -> int:
	var most := 0
	for q: Array in W: if (q[0] > most or q[0] == COVERED) and most != COVERED and Geometry2D.get_closest_point_to_segment(Vector2(at.x, at.z), q[1], q[2]).distance_squared_to(Vector2(at.x, at.z)) < 0.0036: most = q[0]
	return most

## What can be seen of it: for each side, seven bits each, nought where another lies against it, else 1 + how its left ends + 4 * its right + 32 * how far it goes out; and for each, five bits, how many steps down it goes.
static func meets(p: Build.Piece, R: Array[Build.Piece]) -> Vector2i:
	if old(p): return Vector2i.ZERO
	var B := _boxes(p, R)
	var W := []
	for q in R:
		var before := q.K.fam == "W" and Masonry.is_(q) and absf(q.y + Masonry.HIGH[3] - p.y) < 0.06
		if q.K.fam != "W" and q.K.fam != "E" or not before and absf(q.y - p.y) > 0.06 or absf(sin(2.0 * (q.a - p.a))) > 0.02 or q.out: continue
		var k := Opening.like(q)
		var much := COVERED if before else 3 if Masonry.is_(q) else 2 if k == "logBig" else 1 if k == "logs" else 0
		if much == 0: continue
		var E := Joinery.ends(q)
		var u := p.inv * E[0]
		var w := p.inv * E[1]
		W.append([much, Vector2(u.x, u.z), Vector2(w.x, w.z)])
	var own := _box(p.K.cut)
	var o := Vector2i.ZERO
	var out := []
	for e in 4: out.append(_bears(W, _turn(e) * Vector3((_reach(own, e).y + _reach(own, e).z) / 2.0, 0, _reach(own, e).x)))
	for e in 4:
		var s := _reach(own, e)
		var X := _turn(e)
		var there := func(x: float, z: float) -> bool:
			var w := X * Vector3(x, 0, z)
			return B.any(func(b: Rect2) -> bool: return b.has_point(Vector2(w.x, w.z)))
		if there.call(s.y + 0.1, s.x + 0.1) and there.call((s.y + s.z) / 2.0, s.x + 0.1) and there.call(s.z - 0.1, s.x + 0.1): continue
		var ends := [ENDS, ENDS]
		for i in 2:
			var x := s.z + 0.1 if i else s.y - 0.1
			if there.call(x, s.x + 0.1): continue
			ends[i] = TURNS
			if there.call(x, s.x - 0.1):
				var next := _bears(W, X * Vector3(s.z + 1.0 if i else s.y - 1.0, 0, s.x))
				ends[i] = GOES_ON if next == out[e] else SHOWS if next < out[e] else ENDS
		var deep := 1.0
		if p.deep.size() == 4: deep = maxf(p.deep[[3, 1, 0, 0][e]], p.deep[[2, 2, 1, 3][e]])      # Build.POSTS
		if out[e] == COVERED:
			if deep < Masonry.HIGH[3] + 0.2: continue      # all of it is behind that wall
			out[e] = 0
		o.x |= (1 + ends[0] + 4 * ends[1] + 32 * int(out[e])) << (e * 7)
		o.y |= clampi(ceili((deep + INTO) / STEP), 1, 18) << (e * 5)
	return o

const ALONE := Vector2i(11 | 11 << 7 | 11 << 14 | 11 << 21, 5 | 5 << 5 | 5 << 10 | 5 << 15)      ## all four sides to be seen, a metre and a little high: for the board and for what he is about to lay

# ---------------------------------------------------------------- how it is put together

## A block of it for the board and for his hand: without what goes on down into the ground behind its corner stones.
static func by_itself(v: int) -> ArrayMesh:
	var key := "alone %d" % (v % 3)
	if _made.has(key): return _made[key]
	var a := shape(v).surface_get_arrays(0)
	a[Mesh.ARRAY_VERTEX] = no_lower(a[Mesh.ARRAY_VERTEX], -1.30)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

static func no_lower(V: PackedVector3Array, low: float) -> PackedVector3Array:
	var o := V.duplicate()
	for i in o.size(): if o[i].y < low: o[i].y = low
	return o

static func mesh_of(p: Build.Piece) -> ArrayMesh: return rubble(p.v) if old(p) else shape(p.v, p.K.cut, p.ends)

static func shape(v: int, c: Fit.Cut = null, ends := ALONE) -> ArrayMesh:
	var b := _box(c)
	var key := "%d %d %d %.2f %.2f %.2f %.2f" % [v % 3, ends.x, ends.y, b.position.x, b.position.y, b.end.x, b.end.y]
	if _made.has(key): return _made[key]
	var T := _cobbles(v % 3)
	var L := [T[0].duplicate(), T[1].duplicate(), T[2].duplicate(), T[3].duplicate()]
	var V: PackedVector3Array = L[0]
	var at := Vector4(b.position.x, b.end.x, b.position.y, b.end.y)      # the cobbles end a little within a side of its own
	for e in 4: if ends.x >> (e * 7) & 127: at[[3, 1, 2, 0][e]] += [-0.03, -0.03, 0.03, 0.03][e]
	for i in V.size(): V[i] = Vector3(clampf(V[i].x, at.x, at.y), V[i].y, clampf(V[i].z, at.z, at.w))
	L[0] = V
	for e in 4:
		var how := ends.x >> (e * 7) & 127
		if how == 0: continue
		var s := _reach(b, e)
		var l := ((how & 31) - 1) % 4
		var r := ((how & 31) - 1) / 4
		var x0 := s.y
		var x1 := s.z
		if s.z - s.y < 1.0:      # no room for a corner's stones: its last stone goes round
			if l == TURNS: l = SHOWS
			if r == TURNS: r = SHOWS
		if l == TURNS:      # round the corner it may go out farther, or less far
			x0 -= FACE - 1.0 - IN + OUT[ends.x >> ((e + 3) % 4 * 7 + 5) & 3]
			l = TURNS_TO
		if r == TURNS: x1 += FACE - 1.0 - IN + OUT[ends.x >> ((e + 1) % 4 * 7 + 5) & 3]
		var S := face((v + e) % 3, x0, x1, l, r, ends.y >> (e * 5) & 31)
		var X := Transform3D(_turn(e), Vector3.ZERO).translated_local(Vector3(0, 0, s.x + FACE - 1.0 - IN + OUT[how >> 5]))
		var n: int = L[0].size()
		L[0].append_array(X * (S[0] as PackedVector3Array))
		L[1].append_array(Transform3D(X.basis, Vector3.ZERO) * (S[1] as PackedVector3Array))
		L[2].append_array(S[2])
		var I: PackedInt32Array = S[3].duplicate()
		for j in I.size(): I[j] += n
		L[3].append_array(I)
		if how >> 5:      # what lies under the joints of its top stones, out where no cobbles are
			n = L[0].size()
			for q: Vector2 in [Vector2(x0, -0.30), Vector2(x1, -0.30), Vector2(x1, 0.21), Vector2(x0, 0.21)]:
				L[0].append(X * Vector3(q.x, BED, q.y))
				L[1].append(Vector3.UP)
				L[2].append_array([84, 75, 66, 255])
			L[3].append_array([n, n + 1, n + 2, n, n + 2, n + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = L[0]
	a[Mesh.ARRAY_NORMAL] = L[1]
	a[Mesh.ARRAY_CUSTOM0] = L[2]
	a[Mesh.ARRAY_INDEX] = L[3]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	_made[key] = m
	return m

## The front of a wall of stone from x0 to x1, no more of it than can be seen, or both its sides: its top at nought, down as many steps as asked.
static func face(v: int, x0: float, x1: float, l: int, r: int, down: int, both := false) -> Array:
	var key := "%d %.2f %.2f %d %d %d %s" % [v, x0, x1, l, r, down, both]
	if _sides.has(key): return _sides[key]
	var c := Fit.Cut.new()
	c.x0 = x0
	c.x1 = x1
	var ends := [l, r]
	var code := [0, 0]
	for i in 2:
		if ends[i] == GOES_ON: code[i] = 3
		elif ends[i] == TURNS or ends[i] >= TURNS_TO: code[i] = 3 * 4 + 32 + 12 * 128 + (16 if ends[i] == TURNS else Masonry.SWAPPED if ends[i] == TURNS_OVER else 0)
	var a := Masonry.shape("masonry.wall%d" % v, false, c, code[0], code[1]).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var o := [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()]
	var high: float = Masonry.HIGH[3]
	var right: float = c.x1 + 0.10 if ends[1] == TURNS else c.x1 - 0.12 if ends[1] == SHOWS else 9.0      # beyond it what looks the other way is seen as well
	var left: float = c.x0 + 0.12 if ends[0] == SHOWS else -9.0
	for i in V.size():      # against another side it goes on a little into that one, or one sees between the two
		if ends[1] == ENDS and V[i].x > c.x1 - 0.05: V[i].x += 0.07
		elif ends[0] == ENDS and V[i].x < c.x0 + 0.05: V[i].x -= 0.07
	for storey in 2:
		var low := -down * STEP + high * (storey + 1)      # of this storey's own measure: what lies lower is in the ground
		if low > high - 0.05: break
		var new := {}
		for t in range(0, I.size(), 3):
			var p := V[I[t]]
			var q := V[I[t + 1]]
			var w := V[I[t + 2]]
			if maxf(p.y, maxf(q.y, w.y)) < low or not both and p.z + q.z + w.z < 0.3 and p.x + q.x + w.x < right * 3.0 and p.x + q.x + w.x > left * 3.0: continue
			for j: int in [I[t], I[t + 1], I[t + 2]]:
				if not new.has(j):
					new[j] = o[0].size()
					o[0].append(Vector3(V[j].x, minf(V[j].y - high * (storey + 1), TOP), V[j].z))
					o[1].append(N[j])
					o[2].append_array([C[j * 4], C[j * 4 + 1], C[j * 4 + 2], C[j * 4 + 3]])
				o[3].append(new[j])
	if _sides.size() > KEPT: _sides.erase(_sides.keys()[0])
	_sides[key] = o
	return o

## The cobbles on top of it, as much of each as stands out of the dark they lie in.
static func _cobbles(v: int) -> Array:
	if _tops.has(v): return _tops[v]
	var a := Shades.mesh("piece.found.%d" % v).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var o := [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()]
	var new := {}
	for t in range(0, I.size(), 3):
		var A := [I[t], I[t + 1], I[t + 2]]
		if maxf(V[A[0]].y, maxf(V[A[1]].y, V[A[2]].y)) < BED or N[A[0]].y + N[A[1]].y + N[A[2]].y < -0.3: continue
		for j: int in A:
			if not new.has(j):
				new[j] = o[0].size()
				o[0].append(V[j])
				o[1].append(N[j])
				var grey := (C[j * 4] + C[j * 4 + 1] + C[j * 4 + 2]) / 6.0
				o[2].append_array([roundi((C[j * 4] * 0.5 + grey) * SHADE.x), roundi((C[j * 4 + 1] * 0.5 + grey) * SHADE.y), roundi((C[j * 4 + 2] * 0.5 + grey) * SHADE.z), C[j * 4 + 3]])
			o[3].append(new[j])
	for q: Vector2 in [Vector2(-1.02, -1.02), Vector2(1.02, -1.02), Vector2(1.02, 1.02), Vector2(-1.02, 1.02)]:
		o[0].append(Vector3(q.x, BED, q.y))
		o[1].append(Vector3.UP)
		o[2].append_array([48, 43, 40, 255])
	var n: int = o[0].size() - 4
	o[3].append_array([n, n + 1, n + 2, n, n + 2, n + 3])
	_tops[v] = o
	return o

static var _rubble := {}

## The block it was made as, in the walls' shade.
static func rubble(v: int) -> ArrayMesh:
	v = v % 3
	if _rubble.has(v): return _rubble[v]
	var a := Shades.mesh("piece.found.%d" % v).surface_get_arrays(0)
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	for i in range(0, C.size(), 4):
		var grey := (C[i] + C[i + 1] + C[i + 2]) / 6.0
		for j in 3: C[i + j] = roundi((C[i + j] * 0.5 + grey) * SHADE[j])
	a[Mesh.ARRAY_CUSTOM0] = C
	a[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_rubble[v] = m
	return m
