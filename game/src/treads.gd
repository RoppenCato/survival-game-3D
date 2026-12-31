class_name Treads
## A stair goes as far down as there is something for it to stand on: the ground, or a floor of his under it. It is laid by its head or its foot like any other piece and kept as it was, for a rise of one wall; how much longer
## or shorter it is than that is asked of the place, as with the posts under a floor. So it has no foot in the air before a house that stands high, and one a metre up to a porch ends at the ground and does not go on down into it.
## Its steps are as steep and as far apart as ever: there are more or fewer of them. How far it goes (MOST) is mine.

const RISE := 2.8 / 11.0          ## from one tread to the next, and so far along
const RUN := 2.4 / 11.0
const SLOPE := 2.8 / 2.4
const MOST := 2.0                 ## so much farther down than it is made for it goes at the most: from the highest floor on posts to the ground
const LEAST := -2.4               ## and so much less: a step and a half is left
const STEP := 0.05                ## by whole steps of this, so that few shapes are laid out
const TREADS := 11
const KEPT := 80

static var _kinds := {}
static var _made := {}
static var _own := []             ## the shape's own [corners, normals, colours, faces, the first corner of each tread and the end, the same of its faces]

static func knows(k: String) -> bool: return k == "stair"

# ---------------------------------------------------------------- over the wall at its head

const OVER := 1.1                 ## so far under a wall's top he can be, and still be carried over it

## Whether who stands there goes up a stair whose head comes up to a wall's top at that place: the wall is as thick as an arm is long, and its side stopped him two steps under it (a stair up to a walk or a terrace that lies on a wall).
static func leads_over(at: Vector3, x: float, z: float, top: float) -> bool:
	if top - at.y > OVER or top < at.y: return false
	for p in Build.near(at.x, at.z, 2.6):
		if p.k == "stair" and absf(Build._top(p, at, 0.06, 0.1) - at.y) < 0.4 and Build._top(p, Vector3(x, 0, z), 0.06, 0.03) > top - 0.12: return true
	return false

# ---------------------------------------------------------------- how far down it goes

static func settle(p: Build.Piece) -> void:
	p.foot = foot(p)
	p.K = kind(p.foot)
	p.K0 = p.K
	Build._fit_boxes(p)

## What it could stand on under a point of its line, and how far that point is over it: Vector2(over it, that height). but: a floor that is thought away.
static func _under(p: Build.Piece, R: Array[Build.Piece], x: float, z: float, but: Build.Piece) -> Vector2:
	var w := p.X * Vector3(x, SLOPE * (1.2 - z), z)
	var m := maxf(Build.ground_at(w.x, w.z), Things.slab_at(w.x, w.z, w.y - 0.2))
	for q in R:
		if not q.K.deck or q == but or q.K.fam not in ["F", "f"] and q.k != "yardP": continue
		var h := Build._top(q, w, 0.04, 0.03)
		if h > m and h < w.y + 0.3: m = h
	return Vector2(w.y - m, m)

## So much farther down than its own foot (less than nought: not so far) something bears it; nought where nothing does within reach.
static func foot(p: Build.Piece, but: Build.Piece = null) -> float:
	var R := Build.near(p.x, p.z, 4.5)
	var z := 1.2
	var u := _under(p, R, 0.0, z, but)
	if absf(u.x) > 0.03:
		var down := u.x > 0.0
		while true:
			z += 0.1 if down else -0.1
			if z > 1.25 + MOST / SLOPE: return 0.0
			var v := _under(p, R, 0.0, z, but)
			if not down and (v.x > 0.0 or z < 1.2 + LEAST / SLOPE): break
			u = v
			if down and v.x <= 0.0: break
	var f := p.y - u.y
	for x: float in [-0.42, 0.42]:      # on a slope its lower side stands as well
		var v := _under(p, R, x, minf(z, 1.2 + MOST / SLOPE), but)
		if absf(v.y - u.y) < 0.5: f = maxf(f, p.y - v.y)
	return 0.0 if absf(f) < 0.04 or f > MOST + 0.1 else clampf(ceilf(f / STEP - 0.2) * STEP, LEAST, MOST)

## Whether it would stand by itself if that floor were gone.
static func lands(p: Build.Piece, but: Build.Piece) -> bool:
	var f := foot(p, but)
	var w := p.X * Vector3(0, -f, 1.2 + f / SLOPE)
	return w.y < Build.ground_at(w.x, w.z) + p.K.legs

## The kind of one that goes so far down: its foot, what he walks on, its body.
static func kind(f: float) -> Build.Kind:
	var O: Build.Kind = Build.KIND.stair
	if f == 0.0: return O
	var key := roundi(f * 100.0)
	if _kinds.has(key): return _kinds[key]
	var K := Build.Kind.new()
	for q in O.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, O.get(q.name))
	var by := Vector3(0, -f, f / SLOPE)
	K.s = O.s.duplicate()
	for i: int in [0, 1, 4]: K.s[i] += by
	K.dz0 = O.dz0 + by.z
	K.dy0 = O.dy0 - f
	K.line_a = O.line_a + by
	var b := O.box_inv[0].affine_inverse()
	K.box_inv = [Transform3D(b.basis, b.origin + by / 2.0).affine_inverse()]
	K.box_half = PackedVector3Array([O.box_half[0] + Vector3(0, 0, signf(f) * by.length() / 2.0)])
	K.r = maxf(O.r, Vector3(0.5, f, 1.2 + by.z).length())
	_kinds[key] = K
	return K

## How far past the middle of a common stair its foot is: where else it is looked for by those who walk (Build.built).
static func far(p: Build.Piece) -> float: return maxf(0.0, p.foot / SLOPE)

static func foot_at(p: Build.Piece) -> Vector3: return p.X * Vector3(0, -p.foot, 1.2 + p.foot / SLOPE)

## The line his look is measured to, of one not yet laid: what will be over the ground of it.
static func line(at: Vector3, a: float) -> Vector3:
	var in_ := Build.ground_at(at.x + sin(a) * 0.6, at.z + cos(a) * 0.6) - at.y
	return Vector3(0, 0.1, 1.1) + Vector3(0, 1, -1.0 / SLOPE) * clampf(in_, 0.0, -LEAST)

## Whether one can go up it: not with a floor low over its steps, which is what a stair is that lies in under the floor it comes to; best with a floor before him where he comes up.
static func room(p: Build.Piece, R: Array[Build.Piece]) -> float:
	var good := 0.0
	for q in R:
		if not q.K.deck or q.K.fam not in ["F", "f"]: continue
		for x: float in [-0.35, 0.35]: for z: float in [-0.8, -0.3, 0.2]:
			var w := p.X * Vector3(x, SLOPE * (1.2 - z), z)
			var h := Build._top(q, w, -0.05, -0.02) - w.y
			if h > 0.25 and h < 1.75: return 0.7
		if absf(Build._top(q, p.X * Vector3(0, 2.8, -1.6), 0.0, 0.0) - p.y - 2.8) < 0.1: good = -0.25
	return good

# ---------------------------------------------------------------- how it is laid out

static func mesh_of(p: Build.Piece) -> ArrayMesh: return mesh(p.foot)

## The two sides are drawn out or in along their length from the head down; below the lowest tread come others like those above.
static func mesh(f: float) -> ArrayMesh:
	if f == 0.0: return Shades.mesh("piece.stair.0")
	var key := roundi(f * 100.0)
	if _made.has(key): return _made[key]
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	if _own.is_empty(): _read()
	var V: PackedVector3Array = _own[0]
	var N: PackedVector3Array = _own[1]
	var C: PackedByteArray = _own[2]
	var I: PackedInt32Array = _own[3]
	var at: PackedInt32Array = _own[4]
	var of: PackedInt32Array = _own[5]
	var v := V.slice(0, at[0])
	var n := N.slice(0, at[0])
	var c := C.slice(0, at[0] * 4)
	var x := I.slice(0, of[0])
	var way := Vector3(0, -2.8, 2.4).normalized()
	var long := Vector2(2.8, 2.4).length()
	var by := Vector2(f, f / SLOPE).length() * signf(f) / long
	for i in v.size():
		var t := (v[i] - Vector3(v[i].x, 2.8, -1.2)).dot(way)
		if t > 0.0: v[i] += way * (t * by)
	var i := TREADS
	while i * RISE > -f + 0.09:
		var j := posmod(i - 1, TREADS)
		var off := Vector3(0, RISE, -RUN) * (i - 1 - j)
		var first := v.size() - at[j]
		for q in range(at[j], at[j + 1]): v.append(V[q] + off)
		n.append_array(N.slice(at[j], at[j + 1]))
		c.append_array(C.slice(at[j] * 4, at[j + 1] * 4))
		for q in range(of[j], of[j + 1]): x.append(I[q] + first)
		i -= 1
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_CUSTOM0] = c
	a[Mesh.ARRAY_INDEX] = x
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

## Where each tread begins in the shape: tools/sculpt/build.py lays the two sides first and then one tread after the other from below, each with its pegs.
static func _read() -> void:
	var a := Shades.mesh("piece.stair.0").surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var at := PackedInt32Array()
	var of := PackedInt32Array()
	var i := 0
	while i < V.size():      # the middle of a tread is the first that lies between the two sides
		if absf(V[i].x) < 0.40:
			while i > 0 and absf(V[i - 1].y - V[i].y) < 0.08 and absf(V[i - 1].z - V[i].z) < 0.28 and absf(V[i - 1].x) < 0.475: i -= 1
			break
		i += 1
	for j in TREADS:
		at.append(i)
		var next := (j + 1) * RISE + 0.07
		while i < V.size() and (V[i].y < next or j == TREADS - 1): i += 1
	at.append(V.size())
	var t := 0
	for j in TREADS + 1:
		while t < I.size() and maxi(I[t], maxi(I[t + 1], I[t + 2])) < at[j]: t += 3
		of.append(t)
	_own = [V, a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_CUSTOM0], I, at, of]
