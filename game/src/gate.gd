class_name Gate
## The gate (Robin, 2026-12-31: "Do a big update on castle looks and castle towns"): the one new piece among the walls. Four metres wide, room for a cart, its two leaves open inward with one press of E as a door does. In a wall of stone it is of stone by itself, an arch
## of cut stones or two beams of oak over it, as he turns the wheel; else it is of timber, posts and a lintel; and the wheel gives him the other wherever it stands. It is as high as a wall, so that what is built over the walls goes on over it; where nothing does
## its head rises half a metre more. The shapes are tools/sculpt/masonry.py's, the stone is laid out by masonry.gd.

const HALF := 2.0
const WIDE := 1.46             ## half as wide is the way through
const HIGH := 2.46
const HINGE := Vector3(-WIDE, 0, -0.075)
const OF := {"like": "door", "n": "Gate", "loss": 12.0, "s": [[-2, 0, 0], [2, 0, 0], [-2, 2.8, 0], [2, 2.8, 0], [0, 2.8, 0]], "m": [[0, 0, 0], [-1, 0, 0], [1, 0, 0], [-1, 2.8, 0], [1, 2.8, 0]],
	"b": [[-1.73, 1.4, 0, 0.27, 1.4, 0.16], [1.73, 1.4, 0, 0.27, 1.4, 0.16], [0, 2.63, 0, 2.0, 0.17, 0.16]], "w": [[-2, -WIDE, 0, 2.8, 0.16], [WIDE, 2, 0, 2.8, 0.16], [-WIDE, WIDE, HIGH, 2.8, 0.16]], "c": {"wood": 18}, "vars": 2, "after": "door", "r": 3.45}

static var _kinds := {}

## What it can be made of there besides what it is by itself, as numbers of Opening.TAKEN: timber, stone, stone limewashed.
static func choices(p: Build.Piece) -> Array[int]:
	var own := _own(p)
	var o: Array[int] = []
	for i: int in [1, 6, 7]: if ("" if i == 1 else Opening.TAKEN[i]) != own: o.append(i)
	return o

## By itself it is as the walls on both sides of it, or as the one there is.
static func _own(p: Build.Piece) -> String:
	var L := Opening.round_(p)
	if L.is_empty() or L.any(func(q: String) -> bool: return not q in ["stone", "lime"]): return ""
	return L[0]

static func skin(p: Build.Piece) -> String:
	var want := p.v / 10 if p.v > 0 else 0
	return _own(p) if want == 0 else "" if want == 1 else Opening.TAKEN[want]

## Whether its head rises: nothing stands or lies on it, nor beside it at that height.
static func rises(p: Build.Piece) -> bool:
	for q in Build.near(p.x, p.z, 4.4):
		if q == p or q.K.thing != "" or q.K.fam in ["U", "N"] or q.y > p.y + 4.0 or q.y + 3.2 < p.y + Build.WALL: continue
		for s in q.K.s:
			var l := p.inv * (q.X * s)
			if absf(l.z) < 0.4 and absf(l.x) < HALF + 0.1 and absf(l.y - Build.WALL) < 0.35 and (q.y > p.y + 1.0): return false
	return true

static func kind(to: String, high: bool) -> Build.Kind:
	var key := [to, high]
	if _kinds.has(key): return _kinds[key]
	var K0: Build.Kind = Build.KIND.gate
	var K := Build.Kind.new()
	for q in K0.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, K0.get(q.name))
	var thick := 0.26 if to != "" else 0.16
	K.box_half = K0.box_half.duplicate()
	K.box_inv = K0.box_inv.duplicate()
	K.w = K0.w.map(func(w: Array) -> Array: return w.duplicate())
	for i in K.box_half.size(): K.box_half[i].z = thick
	for w: Array in K.w: w[4] = thick
	if high:
		K.box_inv.append(Transform3D(Basis.IDENTITY, Vector3(0, 3.05, 0)).affine_inverse())
		K.box_half.append(Vector3(1.3 if to != "" else 2.0, 0.27, thick))
		K.w[2][3] = 3.36
	_kinds[key] = K
	return K

## Sees what it is to be; true: something else than it was.
static func settle(p: Build.Piece) -> bool:
	var to := skin(p)
	var K := kind(to, rises(p))
	if to == p.skin and K == p.K0: return false
	p.skin = to
	p.K0 = K
	return true

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	var gone := -1 if p.K0.box_half.size() > 3 else Masonry.HEAD
	return shape(p.skin, Opening.look(p.v), Vector2i(p.ends.x & ~Masonry.CAP, p.ends.y), Masonry.turned(p), gone)

static func shape(to: String, v: int, ends := Vector2i.ZERO, back := false, gone := -1) -> ArrayMesh:
	if to == "": return Masonry.shape("masonry.gateW%d" % v, false, null, 0, 0, false, [], HALF, gone)
	return Masonry.shape("masonry.gate%d" % v, to == "lime", null, ends.x, ends.y, back, [], HALF, gone)

# ---------------------------------------------------------------- where it goes, and its leaves

## Whether there is room for all of it: it is made to one width.
static func room(K: Build.Kind, X: Transform3D, R: Array[Build.Piece]) -> bool:
	var inv := X.affine_inverse()
	for q in R:
		if q.K.fam != "W" or q.y > X.origin.y + Build.WALL - 0.3 or q.y + Fit._high(q.K) < X.origin.y + 0.3: continue
		var A := inv * (q.X * q.K.s[0])
		var B := inv * (q.X * q.K.s[1])
		if absf(A.z) < 0.12 and absf(B.z) < 0.12:
			if maxf(A.x, B.x) > -HALF + 0.05 and minf(A.x, B.x) < HALF - 0.05: return false
		elif A.z * B.z < 0.0 and minf(absf(A.z), absf(B.z)) > 0.15 or minf(absf(A.z), absf(B.z)) < 0.12:      # another goes across it
			var u := A.x + (B.x - A.x) * clampf(A.z / (A.z - B.z), 0.0, 1.0) if absf(A.z - B.z) > 0.01 else A.x
			if absf(u) < HALF - 0.15: return false
	return true

static func leaf(right: bool) -> ArrayMesh: return Shades.mesh("masonry.leafR" if right else "masonry.leafL")

static func leaf_at(p: Build.Piece, right: bool) -> Transform3D:
	var s := -1.0 if right else 1.0
	return Transform3D(Basis(Vector3.UP, p.a + s * p.swung * 1.50), p.X * Vector3(HINGE.x * s, 0, HINGE.z))

## From where to where its leaves stop him: [from, to] for the left one and the right, in its own place.
static func stops(p: Build.Piece) -> Array:
	return [-1.0, 1.0].map(func(s: float) -> Array:
		var h := Vector3(WIDE * s, 0, HINGE.z)
		return [h, h + (Vector3(-0.10 * s, 0, -1.42) if p.open else Vector3(-WIDE * s, 0, 0))])

## How far he is from it: from the middle of its way through, whose breadth counts for nothing.
static func far(p: Build.Piece, at: Vector3) -> float:
	var l := p.inv * at
	return Vector3(maxf(0.0, absf(l.x) - 1.3), l.y, l.z).length()
