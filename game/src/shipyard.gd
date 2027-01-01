class_name Shipyard
extends Node3D
## The yard: a slip on his own shore, or the head of a pier (Robin, 2026-10-30: "the yard is a small head at a pier's end ... the boat being built lies side on in the closest free water").
## He chooses a ship at its board (src/ui/ship.gd), and then she grows under his hands in steps (Keels.steps): keel and stems, the lower strakes, the ribs, her sides, the deck, mast and rig, tar
## and paint, two at a time in the first ship. Each is one E and a few strokes; what it takes comes from the bag or a chest close by, and is paid when the step stands. On the slip she runs down over the rollers into the sea,
## by the pier the wedges are knocked away and she drops into it. Any of his ships comes when she is called to a yard, and none is ever lost.
##
## Everything is free on a building ground (Grounds.gratis()).

const YARDS := ["slip", "yardP"]
const NEAR_CHEST := 14.0                        ## so near a chest's goods are as good as in his bag
const BEAT := 0.44                              ## seconds from stroke to stroke
## Each step's strokes: how many, what they sound like, what flies off, how he swings.
const WORK := [[6, "ship.adze", "chip"], [6, "ship.rivet", "chip"], [5, "ship.adze", "chip"], [6, "ship.rivet", "chip"], [5, "ship.plank", "dust"], [4, "ship.mast", "dust"], [6, "ship.brush", ""]]
const SLIDE := 3.6                              ## seconds down the rollers
const DROP := 1.5

static var it: Shipyard

## A ship that stands at a yard while she is built.
class Stand:
	var r: Dictionary
	var y: Build.Piece
	var body: Vessel
	var under: Node3D                           ## the blocks, shores, rollers or piles
	var T: Transform3D
	var solid: Array = []
	var blocks: Array = []                      ## [the block, where it stands]
	var shores: Array = []                      ## the timbers leaning against her: [the timber, its foot, its head, how thick]
	var laid := 0

var stands: Array[Stand] = []
var _job := {}                                  ## he works on her: {s, n, t, side}
var _going := {}                                ## she is on her way into the water: {body, from, to, t, r, wet}
var _seek := 0.0

static func start() -> void:
	it = Shipyard.new()
	Main.it.add_child(it)

# ---------------------------------------------------------------- the yards and their places

static func yards() -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k in YARDS)
static func first() -> Variant:
	var all := yards()
	return all[0] if all.size() else null

static func by_pier(y: Variant) -> bool: return y != null and y.k == "yardP"

## The way down to the sea from a place on a beach; e: over how wide a stretch of the shore it is felt.
static func down(x: float, z: float, e := 3.0) -> Vector2:
	return -Vector2(Land.coast(x + e, z) - Land.coast(x - e, z), Land.coast(x, z + e) - Land.coast(x, z - e)).normalized()

## The way her bow will point as she goes in: the slip's foot, the pier's end.
static func out(y: Variant) -> Vector2: return Vector2(sin(y.a), cos(y.a))

const NEAR := 2.0               ## so far up from the water's edge the slip's middle lies at the least, in metres (Land.coast counts otherwise, and faster),
const INLAND := 9.0             ## and at the most;
const FINDS := 24.0             ## from no further off than this it goes there by itself
const LEGS := 4.6               ## how long its posts can be
const SEA := 28.0               ## no further out than this, and half her length, is the water she floats in

## Where it is looked for round the place he looks at: [along the shore, further up it, how much turned, how dear that is], the nearest first.
static var _tries: Array = []
static func _round() -> Array:
	if _tries.is_empty():
		for s: float in [0.0, 1.5, -1.5, 3.0, -3.0, 4.5, -4.5, 6.0, -6.0, 8.0, -8.0, 10.0, -10.0]: for d: float in [0.0, -3.0, 3.0, -6.0, 6.0]: for t: float in [0.0, 0.35, -0.35]:
			_tries.append([s, d, t, absf(s) + absf(d) * 0.6 + absf(t) * 5.0])
		_tries = _tries.filter(func(q: Array) -> bool: return q[3] < 10.5)
		_tries.sort_custom(func(p: Array, q: Array) -> bool: return p[3] < q[3])
	return _tries

## A slip in his hand finds its place by itself (Robin, 2026-12-30: "The shipyard was kinda tricky to place on the ground. It needs to adapt and be easier"): it goes to the shore he looks at, turns its foot to
## the sea and lies where there is room for it and depth of water before it, a little to one side if need be; rather there than on long posts, rather by the greater ships' water than the least.
## g: anything with x, y, z, a. turned: the way he has turned it with the wheel. free: it lies where he looks.
static func settle(g: Variant, turned: Variant = null, free := false) -> void:
	if free: return _settle(g, turned, true)
	var on := Vector3i(roundi(g.x * 2.0), roundi(g.z * 2.0), 9999 if turned == null else roundi(float(turned) * 100.0))      # where he looks, to half a metre: it is sought once, not in every frame
	if _known.size() > 300 or _known_with != Build.parts.size(): _known = {}
	_known_with = Build.parts.size()
	if not _known.has(on):
		var n := {"k": "slip", "x": on.x / 2.0, "z": on.y / 2.0, "y": 0.0, "a": 0.0}
		_settle(n, turned)
		_known[on] = n
	for q: String in ["x", "y", "z", "a"]: g[q] = _known[on][q]

static var _known := {}
static var _known_with := 0

static func _settle(g: Variant, turned: Variant = null, free := false) -> void:
	var at := Vector2(g.x, g.z)
	var e := edge(at)
	g.a = turned if turned != null else atan2(e[1].x, e[1].y) if e else 0.0
	g.y = stands_at(g)
	if e.is_empty() or free: return
	var up: float = clampf(e[0].distance_to(at) * signf(Land.height(at.x, at.y)), NEAR, INLAND)
	var side := Vector2(-e[1].y, e[1].x)
	var best: Dictionary = {}
	var dear := INF
	var shores := {}
	for t: Array in _round():
		if t[3] >= dear: break
		if turned != null and t[2] != 0.0: continue
		var far: float = up + t[1]
		if far < NEAR - 0.1 or far > INLAND + 0.1: continue
		if not shores.has(t[0]): shores[t[0]] = e if t[0] == 0.0 else edge(e[0] - e[1] * up + side * t[0])
		var c: Array = shores[t[0]]
		if c.is_empty(): continue
		var q: Vector2 = c[0] - c[1] * far
		var n := {"k": "slip", "x": q.x, "z": q.y, "a": (turned if turned != null else atan2(c[1].x, c[1].y)) + t[2]}
		n.y = stands_at(n)
		var deep := _deepest(n)
		var cost_: float = t[3] + maxf(0.0, deep - 1.2) * 2.0
		if cost_ >= dear or deep > LEGS or _ground(n) != "": continue
		if way_out(n, "karve") != "":
			cost_ += 4.0
			if cost_ >= dear or way_out(n, "faering") != "": continue
		best = n
		dear = cost_
	if best.is_empty():      # nothing will do: it lies there all the same, and says why (refuse)
		var q: Vector2 = e[0] - e[1] * up
		best = {"x": q.x, "z": q.y, "a": g.a}
		best.y = stands_at(best)
	g.x = best.x
	g.z = best.z
	g.a = best.a
	g.y = best.y

## The water's edge nearest a place, and the way out to sea from there: [the edge, the way], or [] where there is none so near.
static func edge(at: Vector2) -> Array:
	var o := down(at.x, at.y, 6.0)
	var L := _to_edge(at, o) if o != Vector2.ZERO else []
	if L: return L
	for r in range(4, int(FINDS), 4):      # so far inland that no way is down, or it leads past the water: the nearest all round
		for i in 12:
			var way := Vector2.from_angle(i * TAU / 12.0)
			if Land.height(at.x + way.x * r, at.y + way.y * r) < 0.0 and Land.height(at.x, at.y) > 0.0:
				L = _to_edge(at, way)
				if L: return L
	return []

static func _to_edge(at: Vector2, o: Vector2) -> Array:
	var dry := Land.height(at.x, at.y) > 0.0
	var q := at
	for i in int(FINDS):
		var n := q + o * (1.0 if dry else -1.0)
		if (Land.height(n.x, n.y) > 0.0) != dry:
			var m := (n + q) / 2.0
			return [m, down(m.x, m.y, 6.0)] if absf(Land.coast(m.x, m.y)) < 20.0 else []      # a pond has no way out
		q = n
	return []

## So high that nothing of the ground comes up through it: where the shore falls away under it, it stands on posts (legs).
static func stands_at(g: Variant) -> float:
	var W := _slope(g)
	var top := -1e9
	for i in 9:
		var z := lerpf(-WAYS, WAYS, i / 8.0)
		for x: float in [-1.7, 0.0, 1.7]:
			var q := W * Vector3(x, 0.0, z)
			top = maxf(top, Land.height(g.x + q.x, g.z + q.z) - q.y)
	return top + 0.02

## So high that it lies on the ground as it is turned.
static func lie(g: Variant) -> void:
	var o := out(g)
	const E := 4.0
	g.y = maxf(Land.height(g.x, g.z), (Land.height(g.x + o.x * E, g.z + o.y * E) + Land.height(g.x - o.x * E, g.z - o.y * E)) / 2.0) + 0.02

const WAYS := 4.75              ## half the length of the slipway,
const TOP := 0.455              ## and how high its rollers are over the ground it lies on

## The slipway as it lies: it follows the slope of the shore, so far as one can roll a ship on it, while the lean-to beside it stands upright on the ground.
static func ways(y: Variant) -> Transform3D: return Transform3D(_slope(y), Vector3(y.x, y.y, y.z))

static func _slope(y: Variant) -> Basis:
	var o := out(y)
	var a := Land.height(y.x - o.x * 4.5, y.z - o.y * 4.5)
	var b := maxf(Land.height(y.x + o.x * 4.5, y.z + o.y * 4.5), -0.45)
	return Basis.from_euler(Vector3(clampf(atan2(a - b, 9.0), 0.0, 0.24), y.a, 0.0))

const SHED := Rect2(2.2, -5.1, 2.1, 6.3)      ## the ground the lean-to and its timber stand on, from the slip's middle: across and along
const SHED_POSTS := [Vector2(2.35, -4.9), Vector2(4.15, -4.9), Vector2(2.35, -1.7), Vector2(4.15, -1.7)]
const PILE := [Vector2(2.6, -1.15), Vector2(4.1, -1.15), Vector2(2.6, 0.9), Vector2(4.1, 0.9)]      ## the bearers' ends under the timber laid up beside it

## The lean-to over his tools: upright, on the ground beside the slipway however high that stands.
static func shed(y: Variant) -> Transform3D:
	var X := Transform3D(Basis(Vector3.UP, y.a), Vector3(y.x, 0.0, y.z))
	var top := -1e9
	for q: Vector2 in SHED_POSTS:
		var w := X * Vector3(q.x, 0.0, q.y)
		top = maxf(top, Land.height(w.x, w.z))
	X.origin.y = top + 0.02
	return X

# ---------------------------------------------------------------- what it stands on, and how it is drawn

const POSTS := [-4.5, -1.93, 0.64, 3.21, 4.5]      ## under which of its sleepers there are posts

## Its posts and their braces, where the ground is lower than it: [[foot, head, how thick]].
static func legs(y: Variant) -> Array:
	var o := []
	var W := ways(y)
	var was := []
	for z: float in POSTS:
		var now := []
		for s: float in [-1.0, 1.0]:
			var head := W * Vector3(s * 1.45, 0.0, z)
			var deep := head.y - Land.height(head.x, head.z)
			var foot := head - W.basis.x * -s * 0.07 * deep
			foot.y = Land.height(foot.x, foot.z) - 0.3
			if deep > 0.10: o.append([foot, head, 0.085])
			now.append([foot, head, deep])
		if minf(now[0][2], now[1][2]) > 0.85:      # crosswise under it
			var up := Vector3(0, 0.45, 0)
			o.append([now[0][0] + up, now[1][1] - Vector3(0, 0.12, 0), 0.05])
			o.append([now[1][0] + up, now[0][1] - Vector3(0, 0.12, 0), 0.05])
		if was: for i in 2: if now[i][2] > 1.0: o.append([now[i][0] + Vector3(0, 0.4, 0), was[i][1] - Vector3(0, 0.12, 0), 0.05])      # and along it
		was = now
	var S := shed(y)
	for q: Vector2 in SHED_POSTS:
		var w := S * Vector3(q.x, -0.4, q.y)
		var g := Land.height(w.x, w.z)
		if w.y > g - 0.05: o.append([Vector3(w.x, g - 0.3, w.z), w + Vector3(0, 0.1, 0), 0.075])
	var K := skids(y)      # and from its end down to the water, where that lies lower
	if K:
		var side: Vector3 = K.o.cross(Vector3.UP)
		for i: float in [-0.62, 0.62]: o.append([K.a + (K.o - Vector3(0, K.slope, 0)) * float(K.long) + side * i - Vector3(0, 0.10, 0), K.a - K.o * 0.25 + side * i, 0.10])
		var n := int(K.long / 1.6)
		for i in range(1, n + 1):
			var c: Vector3 = K.a + (K.o - Vector3(0, K.slope, 0)) * (i * 1.6) + Vector3(0, 0.055, 0)
			o.append([c - side * 1.1, c + side * 1.1, 0.07])
	for q: Vector2 in PILE:
		var w := S * Vector3(q.x, 0.0, q.y)
		var g := Land.height(w.x, w.z)
		if w.y > g + 0.08: o.append([Vector3(w.x, g - 0.3, w.z), w, 0.065])
	return o

## The two long poles she goes down on from a slipway that ends high over the shore: {a: where they begin, o: the way they go, slope: how much they fall to the metre, long}, or {} where none are needed.
static func skids(y: Variant) -> Dictionary:
	var W := ways(y)
	var a := W * Vector3(0, 0.30, WAYS)
	var o := Vector3(sin(y.a), 0, cos(y.a))
	if a.y - maxf(Land.height(a.x, a.z), 0.0) < 0.9: return {}
	for slope: float in [0.20, 0.26, 0.32, 0.38, 0.44]:
		var x := 0.5
		while x < 10.0:
			x += 0.25
			var g := maxf(Land.height(a.x + o.x * x, a.z + o.z * x), -0.45)
			if a.y - slope * x <= g + 0.10: return {"a": a, "o": o, "slope": slope, "long": x} if x > 1.5 else {}
	return {"a": a, "o": o, "slope": 0.44, "long": 10.0}

## How high her keel goes over them there; -9 where there are none.
static func _on_skids(K: Dictionary, q: Vector2) -> float:
	if K.is_empty(): return -9.0
	var d := Vector2(q.x - K.a.x, q.y - K.a.z)
	var x := d.dot(Vector2(K.o.x, K.o.z))
	return K.a.y - K.slope * x + 0.17 if x > -0.2 and x < K.long and absf(d.cross(Vector2(K.o.x, K.o.z))) < 1.2 else -9.0

## A pole as it is modelled is open at both ends: here with its sawn faces, for those of which one sees the end.
static func _closed(a: Array) -> Array:
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var size := C.size() / P.size()
	var n := P.size()
	for end: float in [0.0, 1.0]:
		var ring := range(n).filter(func(i: int) -> bool: return absf(P[i].z - end) < 0.02)
		if ring.size() < 3: continue
		ring.sort_custom(func(i: int, j: int) -> bool: return atan2(P[i].y, P[i].x) < atan2(P[j].y, P[j].x))
		var first_ := P.size()
		for i: int in ring:
			P.append(P[i])
			N.append(Vector3(0, 0, end * 2.0 - 1.0))
			C.append_array(C.slice(i * size, (i + 1) * size))
		for i in range(1, ring.size() - 1): I.append_array([first_, first_ + i + int(end), first_ + i + 1 - int(end)] as Array)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_CUSTOM0] = C
	a[Mesh.ARRAY_INDEX] = I
	return a

static var _pole: Array = []
## The whole of it as one shape, in the measure of the piece itself: the lean-to, the slipway as it slopes, the posts under it.
static func shape(y: Variant) -> ArrayMesh:
	var inv := Transform3D(Basis(Vector3.UP, y.a), Vector3(y.x, y.y, y.z)).affine_inverse()
	var m := ArrayMesh.new()
	for q: Array in [["yardShed", shed(y)], ["yardWays", ways(y)]]:
		var a: Array = (Data.mesh(q[0]) as ArrayMesh).surface_get_arrays(0)
		var T: Transform3D = inv * q[1]
		a[Mesh.ARRAY_VERTEX] = T * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		a[Mesh.ARRAY_NORMAL] = Transform3D(T.basis, Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array)
		_onto(m, a)
	var L := legs(y)
	if L.is_empty(): return m
	if _pole.is_empty(): _pole = _closed((Data.mesh("yardShore") as ArrayMesh).surface_get_arrays(0))
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedByteArray()
	var I := PackedInt32Array()
	var n: int = _pole[Mesh.ARRAY_VERTEX].size()
	for q: Array in L:
		var d: Vector3 = inv * (q[1] as Vector3) - inv * (q[0] as Vector3)
		var z := d.normalized()
		var x := Vector3.UP.cross(z)
		x = Vector3.RIGHT if x.length() < 0.01 else x.normalized()
		var up := z.cross(x)
		for i: int in (_pole[Mesh.ARRAY_INDEX] as PackedInt32Array): I.append(i + P.size())
		P.append_array(Transform3D(Basis(x * q[2], up * q[2], d), inv * (q[0] as Vector3)) * (_pole[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		N.append_array(Transform3D(Basis(x, up, z), Vector3.ZERO) * (_pole[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		C.append_array(_pole[Mesh.ARRAY_CUSTOM0])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_CUSTOM0] = C
	a[Mesh.ARRAY_INDEX] = I
	_onto(m, a)
	return m

static func _onto(m: ArrayMesh, a: Array) -> void:
	for i in a.size(): if not i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX]: a[i] = null
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)

## What stops him there, as the kinds of pieces have it (Build.KIND.w: [from, to across, foot, top, how thick, from, to along]): the lean-to and its bench on their ground, and the sides of the slipway where it
## stands too high to step on and too low to go under.
static func stops(y: Variant) -> Array:
	var up: float = shed(y).origin.y - y.y
	var o := [[4.2, 4.2, up, up + 2.0, 0.09, -4.9, -1.7], [3.8, 3.8, up, up + 0.9, 0.22, -4.6, -2.0], [2.9, 2.9, up, up + 0.5, 0.45, -1.0, 0.9], [3.7, 3.7, up, up + 0.5, 0.45, -1.0, 0.9]]
	var W := ways(y)
	for i in POSTS.size() - 1:
		for s: float in [-1.45, 1.45]:
			var q := W * Vector3(s, 0.3, (POSTS[i] + POSTS[i + 1]) / 2.0)
			var deep := q.y - Land.height(q.x, q.z)
			if deep > 0.55 and deep < 2.0: o.append([s, s, q.y - y.y - deep, q.y - y.y, 0.10, POSTS[i], POSTS[i + 1]])
	return o

## The slipway to stand and go on (Perch), from its landward end to its foot.
static func ledge(p: Build.Piece) -> Perch.Ledge:
	var L := p.X.affine_inverse() * ways(p)
	return Perch._ledge(p, L * Vector3(0, 0.33, -WAYS), L * Vector3(0, 0.33, WAYS), 1.3)

## What her keel goes clear of at a place: the rollers of the slipway W, and the ground with so much over it.
static func _bed(W: Transform3D, x: float, z: float, over: float, low := -99.0) -> float:
	var g := maxf(Land.height(x, z), low) + over
	var f := Vector2(W.basis.z.x, W.basis.z.z)
	var d := Vector2(x - W.origin.x, z - W.origin.z)
	var along := d.dot(f) / f.length_squared()
	if absf(along * W.basis.z.length()) > WAYS + 0.05 or absf(d.dot(f.orthogonal())) > 1.6: return g
	return maxf(g, W.origin.y + TOP + 0.02 + along * W.basis.z.y)

## The closest water out from there with her bow that way, where no part of her keel is on the ground, or null.
static func water(x: float, z: float, o: Vector2, kind := "karve", most := 78, past := 0.0) -> Variant:
	var M := Keels.marks(kind)
	for r in range(ceili(WAYS + 0.6 + past + M.L * 0.48), most):      # and clear of the slipway's end, and of the poles beyond it
		var q := Vector2(x, z) + o * r
		if Land.height(q.x, q.y) > -M.draft: continue
		if bears(q, o, M): return q
	return null

## Whether she floats there with her bow that way, and so much water to spare under her keel.
static func bears(q: Vector2, o: Vector2, M: Dictionary, spare := 0.22) -> bool:
	var n := ceili(M.L * 0.48 / 1.3)
	for i in n + 1:
		for s in [1, -1] if i < n else [1]:      # from her ends inwards: they touch first
			var z: float = M.L * 0.48 * (n - i) / n * s
			var k: float = Keels.side(M, z)[4] - spare
			if Land.height(q.x + o.x * z, q.y + o.y * z) > k: return false
			var x: float = Keels.side(M, z)[1] * 0.6
			if Land.height(q.x + o.x * z + o.y * x, q.y + o.y * z - o.x * x) > k + 0.12 or Land.height(q.x + o.x * z - o.y * x, q.y + o.y * z + o.x * x) > k + 0.12: return false
	return true

## Why no yard may stand there, or "", in a few words.
static func refuse(g: Variant) -> String:
	var g_k: Variant = g.k if g is Object else g.get("k", "slip")
	if g_k == "yardP": return _refuse_pier(g)
	var o := out(g)
	if Land.height(g.x, g.z) < -0.4 or not range(2, int(INLAND) + 6).any(func(r: int) -> bool: return Land.height(g.x + o.x * r, g.z + o.y * r) < 0.0): return Why.say("needs", "beach")
	var why := _ground(g)
	return why if why else way_out(g, "faering")

## Why it cannot stand there itself: whose ground it is, the ground under it, and what is on it.
static func _ground(g: Variant) -> String:
	var X := Transform3D(Basis(Vector3.UP, g.a), Vector3(g.x, 0.0, g.z))
	for q: Vector2 in [Vector2(3.4, -3.3), Vector2(0.0, 4.0)]:
		var w := X * Vector3(q.x, 0.0, q.y)
		var theirs := TheirGround.why(w.x, w.z)
		if theirs: return theirs
	var low := stands_at(g)
	if g.y < low - 0.35: return Why.say("way", "ground")
	if _deepest(g) > LEGS: return Why.say("steep") if g.y < low + 0.1 else Why.say("far")
	var W := ways(g)
	var S := shed(g)
	for q: Vector2 in SHED_POSTS:
		var w := S * Vector3(q.x, 0.0, q.y)
		if w.y - Land.height(w.x, w.z) > 3.0: return Why.say("steep")
		if w.y < -0.05: return Why.say("needs", "beach")
	var had := {}
	for z: float in [-4.0, 0.0, 4.0]:      # what stands on that ground: trees, rocks, houses
		var m := X * Vector3(1.2, 0.0, z)
		for t: Array in Things.near(m.x, m.z):
			if had.has(t) or t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"]: continue
			had[t] = 1
			var l := X.affine_inverse() * Vector3(t[0], 0.0, t[1])
			var top: float = t[3] if t.size() > 3 and t[3] is float else 9.0
			var over: float = W.origin.y + W.basis.z.y * clampf(l.z, -WAYS, WAYS)
			if top > over + 0.05 and _off(Rect2(-1.6, -WAYS, 3.2, WAYS * 2.0), l) < t[2] or _off(SHED, l) < t[2]: return Why.way(Why.lump(t))
	for p in Build.near(g.x, g.z, 7.5):
		if p.K.r > 5.0 and p.k == "slip" and Vector2(p.x - g.x, p.z - g.z).length() < 6.5: return Why.say("same", "", [p])
		var l := X.affine_inverse() * p.at
		if p.k != "slip" and minf(_off(Rect2(-1.6, -WAYS, 3.2, WAYS * 2.0), l), _off(SHED, l)) < p.K.r * 0.7 and p.y < W.origin.y + 2.6: return Why.way(p)
	return ""

## The longest of its posts.
static func _deepest(g: Variant) -> float:
	var W := ways(g)
	var o := 0.0
	for z: float in [-4.5, 0.64, 4.5]:
		for s: float in [-1.45, 1.45]:
			var q := W * Vector3(s, 0.0, z)
			o = maxf(o, q.y - Land.height(q.x, q.z))
	return o

## How far a point is from a rectangle on the ground, 0 in it.
static func _off(r: Rect2, l: Vector3) -> float:
	return Vector2(maxf(0.0, maxf(r.position.x - l.x, l.x - r.end.x)), maxf(0.0, maxf(r.position.y - l.z, l.z - r.end.y))).length()

## Why such a ship would not come from there into the water, or "".
static func way_out(g: Variant, kind: String) -> String:
	var o := out(g)
	var M := Keels.marks(kind)
	var w: Variant = water(g.x, g.z, o, kind, int(SEA + M.L * 0.5))
	if w == null: return Why.say("needs", "deep")
	var far: float = Vector2(w.x - g.x, w.y - g.z).length() + M.L * 0.4
	var half: float = M.B * 0.5 + 0.15
	var r := WAYS + 1.0
	while r < far:
		var q := Vector2(g.x, g.z) + o * r
		if Things.slab_at(q.x, q.y, 1.6) > 0.1 or Build.built(q.x, q.y, 1.6) > 0.1: return Why.say("way", "some")
		for t: Array in Things.near(q.x, q.y):
			if t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"] or t.size() > 3 and t[3] is float and t[3] < maxf(-0.3, Land.height(q.x, q.y)): continue
			if Vector2(t[0], t[1]).distance_to(q) < t[2] + half: return Why.way(Why.lump(t))
		r += 2.0
	return ""

static func _refuse_pier(g: Variant) -> String:
	for i in 9:      # beside a jetty of others
		var at := Vector2(g.x, g.z) + (Vector2.from_angle(i * TAU / 8.0) * 6.0 if i else Vector2.ZERO)
		if Things.slab_at(at.x, at.y, 1.6) > 0.1: return Why.theirs("their_pier", "")
	if Land.height(g.x, g.z) > -0.45: return Why.say("needs", "pier")
	var o := Vector2(sin(g.a), cos(g.a))
	var q := Vector2(g.x, g.z) + o * 3.2
	if Land.height(q.x, q.y) > -0.75: return Why.say("needs", "turn")
	return ""

## Why this ship cannot be built at that yard, or "": a long one wants room on the shore, a deep one water.
static func no_room(y: Variant, kind: String) -> String:
	if y == null: return "No yard"
	var M := Keels.marks(kind)
	if by_pier(y):
		var T := pose(y, kind)
		if not bears(Vector2(T.origin.x, T.origin.z), Vector2(T.basis.z.x, T.basis.z.z), M, 0.18): return "Too shallow for her here"
		for u: float in [-0.42, -0.2, 0.0, 0.2, 0.42]:
			var q := T * Vector3(0, 0, M.L * u)
			for t: Array in Things.near(q.x, q.z):
				if t[3] > 0.0 and not (t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"]) and Vector2(t[0], t[1]).distance_to(Vector2(q.x, q.z)) < t[2] + M.B * 0.45: return "Something is in the way"
		return ""
	var w: Variant = water(y.x, y.z, out(y), kind)
	if w == null or Vector2(w.x - y.x, w.y - y.z).length() > SEA + M.L * 0.5: return "Not deep enough for her out there"
	var T := pose(y, kind)
	for u: float in [-0.45, -0.3, 0.3]:
		var q := T * Vector3(0, 0, M.L * u)
		for t: Array in Things.near(q.x, q.z):
			if t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"] or t.size() > 3 and t[3] is float and t[3] < q.y - 0.1: continue
			if Vector2(t[0], t[1]).distance_to(Vector2(q.x, q.z)) < t[2] + M.B * 0.4: return "She is too long for this shore" if M.L > 11.0 else "Something is in the way"
	return ""

## Where she stands while she is built: on the rollers of the slipway, bow to the sea, on blocks where she is longer than it; by a pier side on, over the water on piles.
static func pose(y: Variant, kind: String) -> Transform3D:
	var M := Keels.marks(kind)
	var o := out(y)
	if by_pier(y):
		var c: Vector2 = Vector2(y.x, y.z) + o * (1.25 + M.B * 0.5 + 0.35)
		return Transform3D(Basis(Vector3.UP, atan2(o.x, o.y) + PI / 2.0), Vector3(c.x, float(M.draft) + 0.32, c.y))
	var mid := Vector2(y.x, y.z) + o * maxf(0.0, (M.L - 10.8) * 0.22)
	var W := ways(y)
	var B := W.basis
	var up := -1e9
	for q: Array in M.side:
		if absf(q[0]) > M.L * 0.42: continue
		var k := B * Vector3(0, q[5], q[0])
		up = maxf(up, _bed(W, mid.x + k.x, mid.y + k.z, 0.40, -0.6) - k.y)
	return Transform3D(B, Vector3(mid.x, up, mid.y))

## Where a ship comes to lie by a yard: out from the slip in the closest water deep enough, beside those that lie there already; by a pier side on at its end. y null: where his first yard is, or his boat.
static func berth(y: Variant, kind: String) -> Dictionary:
	if y == null: y = first()
	var M := Keels.marks(kind)
	if y == null and not Waters.at_home():      # no yard of his in this water: off the shore where one comes in to it
		var q := Crossing.landfall(Vector2(0, -1))
		var side: Vector2 = Vector2(cos(q.yaw), -sin(q.yaw)) * (M.B + 3.0)
		for i in 8:
			if _free(Vector2(q.x, q.z), M): break
			q.x += side.x
			q.z += side.y
		return q
	if by_pier(y):
		var T := pose(y, kind)
		var o := out(y)
		for i in range(0 if Fleet.at_yard(y) == null else 1, 6):      # beside the one that is being built
			var q: Vector2 = Vector2(T.origin.x, T.origin.z) + o * i * (M.B + 1.6)
			if _free(q, M) and bears(q, Vector2(T.basis.z.x, T.basis.z.z), M, 0.12): return {"x": q.x, "z": q.y, "yaw": atan2(o.x, o.y) + PI / 2.0}
		return {"x": T.origin.x, "z": T.origin.z, "yaw": atan2(o.x, o.y) + PI / 2.0}
	var p: Variant = y if y != null else Boat.place()
	var o := down(p.x, p.z) if y == null else out(y)
	var w: Variant = null
	var past: float = skids(y).get("long", 0.0) if y != null else 0.0
	for side: float in [0.0, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0]:
		var at: Vector2 = Vector2(p.x, p.z) + Vector2(o.y, -o.x) * side * (M.B * 0.5 + 3.4)
		var way := o if side == 0.0 else down(at.x, at.y)
		var q: Variant = water(at.x, at.y, way, kind, 78, past if side == 0.0 else 0.0)
		if q != null and _free(q, M): return {"x": q.x, "z": q.y, "yaw": atan2(way.x, way.y)}
		if w == null: w = q
	if w == null: w = Vector2(p.x, p.z) + o * 22.0
	return {"x": w.x, "z": w.y, "yaw": atan2(o.x, o.y)}

static func _free(q: Vector2, M: Dictionary) -> bool:
	for c in Ship.all: if Vector2(c.x, c.z).distance_to(q) < (c.M.B + M.B) * 0.5 + 1.2: return false
	var bt = Boat.at()
	return bt == null or Vector2(bt.x, bt.z).distance_to(q) > M.B * 0.5 + 2.0

# ---------------------------------------------------------------- in his hand

static var _where: Node3D              ## she as she will lie in the water before the slip he is about to lay, and the rollers down to her
static var _where_at := ""
static var _hull: Vessel
static var _logs: Array[MeshInstance3D] = []

## Shown with the ghost of a slip (Ghosts): the ship afloat where she will lie, and the way she runs. g null: not now. how: "good", "dear" or "bad".
static func show_where(g: Variant, how: String, mat: Material) -> void:
	if g == null:
		if _where != null and is_instance_valid(_where): _where.visible = false
		_where_at = ""
		return
	var now := "%.2f %.2f %.3f" % [g.x, g.z, g.a]
	if _where == null or not is_instance_valid(_where):
		_where = Node3D.new()
		Main.it.add_child(_where)
		_hull = Vessel.of("faering", Keels.PLAIN)
		_where.add_child(_hull)
		_logs = []
		for i in 9:
			var m := MeshInstance3D.new()
			m.mesh = Data.mesh("yardLog")
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_where.add_child(m)
			_logs.append(m)
		for m: Node in _hull.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).material_override = mat
			(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if m == _hull.parts.sail or m == _hull.parts.get("roll") or str(m.name).begins_with("rope"): (m as MeshInstance3D).visible = false
	if now == _where_at:
		_where.visible = _hull.visible
		return
	_where_at = now
	var o := out(g)
	var w: Variant = water(g.x, g.z, o, "faering", int(SEA) + 13, skids(g).get("long", 0.0))
	_hull.visible = w != null
	_where.visible = w != null
	if w == null: return
	_hull.transform = Transform3D(Basis(Vector3.UP, atan2(o.x, o.y)), Vector3(w.x, 0.0, w.y))
	for i in _logs.size():
		var p: Vector2 = Vector2(g.x, g.z) + o * (WAYS + 0.6 + i * 1.4)
		var h := Land.height(p.x, p.y)
		_logs[i].visible = h > -0.5 and p.distance_to(w) > 3.4
		_logs[i].transform = Transform3D(Basis(Vector3.UP, g.a) * Basis.from_scale(Vector3(0.75, 1, 1)), Vector3(p.x, h + 0.10, p.y))
	for m in _logs: m.material_override = mat

# ---------------------------------------------------------------- what it costs, and where it comes from

## The chests close enough to a yard.
static func _chests(y: Variant) -> Array:
	return Play.pieces("chest").filter(func(q) -> bool: return Vector2(q.x - y.x, q.z - y.z).length() < NEAR_CHEST).map(func(q) -> Array: return Play.chest(Play.chest_id({"x": q.x, "z": q.z})))

static func count(it_: String, y: Variant) -> int:
	var n := Play.count(it_)
	for c: Array in _chests(y): for s in c: if s and s.it == it_: n += int(s.n)
	return n

static func can(c: Dictionary, y: Variant) -> bool: return Grounds.gratis() or c.keys().all(func(k): return count(k, y) >= int(c[k]))

## What he must have in the bag of it, the chests given what they can.
static func rest(c: Dictionary, y: Variant) -> Dictionary:
	var o := {}
	for k: String in c:
		var n := int(c[k]) - (count(k, y) - Play.count(k))
		if n > 0: o[k] = n
	return o

static func pay(c: Dictionary, y: Variant) -> void:
	if Grounds.gratis(): return
	for k: String in c:
		var n := int(c[k])
		var own := mini(n, Play.count(k))
		if own: Play.spend(k, own)
		n -= own
		for box: Array in _chests(y):
			for i in box.size():
				var s = box[i]
				if n <= 0 or s == null or s.it != k: continue
				var m := mini(n, int(s.n))
				s.n -= m
				n -= m
				if s.n <= 0: box[i] = null

## A part of hers: what the woods and the smith give, and with the last one what she is fitted out with.
static func cost(r: Dictionary, part: int) -> Dictionary:
	var o: Dictionary = Keels.cost(r.kind, part).duplicate()
	if Feats.won("ships"): for k: String in ["timber", "wood"]: if o.has(k): o[k] = ceili(int(o[k]) * 0.75)      # he wastes less of it by now
	if part == Keels.DONE - 1 and r.get("fit", "none") != "none" and not r.fit in r.get("fits", []):
		for k: String in Keels.FIT[r.fit].c: o[k] = o.get(k, 0) + int(Keels.FIT[r.fit].c[k])
	return o

## Everything from one part to another: the whole of her, or the next step of hers (Keels.step).
static func whole(r: Dictionary, from := 0, to := Keels.DONE) -> Dictionary:
	var o := {}
	for i in range(from, to):
		var c := cost(r, i)
		for k: String in c: o[k] = o.get(k, 0) + int(c[k])
	return o

static func due(r: Dictionary) -> Dictionary: return whole(r, int(r.get("laid", 0)), int(Keels.step(r.kind, int(r.get("laid", 0)))[0]))

## Whether he knows of such a ship. The faering comes with Old Aslak's craft (Robin, 2026-12-30: "The first ship you can make should be Faering. Karve shouldnt be available yet"); the karve is Rane's in
## Tarwick, in the south, who builds with eight oars as Aslak never did (mine); the greater ones wait for the rivets they are held together with.
static func known(kind: String) -> bool:
	if Grounds.gratis() or Fleet.list().any(func(r): return r.kind == kind and int(r.laid) > 0): return true
	match Keels.KIND[kind].from:
		"rane": return Play.S.did.has("talk:rane:yard") or Play.S.quests.has("quest.yard") or Play.S.held.has("rivet")
		"rivets": return Play.S.held.has("rivet")
	return true

## Whether he has launched a ship greater than his first one.
static func great() -> bool: return Fleet.greater() or Play.S.did.has("launched:great") or Keels.ORDER.any(func(k: String) -> bool: return Keels.KIND[k].from == "rivets" and Play.S.did.has("launched:" + k))

# ---------------------------------------------------------------- choosing and building

## She is to be built at that yard: nothing is paid yet. The one that was only thought of there is forgotten.
static func choose(y: Variant, kind: String, look := {}, name := "", fit := "none") -> Dictionary:
	var had = Fleet.at_yard(y)
	if had and int(had.laid) == 0: Fleet.forget(had)
	elif had: return had
	var r := Fleet.add(kind, look, name, fit)
	r.slip = [y.x, y.z]
	it.show_all()
	return r

## Nothing of her stands but a wish, or she is broken up: what has been laid in her comes back.
static func give_up(y: Variant) -> void:
	var r = Fleet.at_yard(y)
	if r == null or not it._job.is_empty(): return
	if not Grounds.gratis():
		for i in int(r.laid): for k: String in cost(r, i): Play.give(k, int(cost(r, i)[k]), true)
	Fleet.forget(r)
	it.show_all()
	Play.save()

## The next step at that yard, or null: {n, c}.
static func next(y: Variant) -> Variant:
	var r = Fleet.at_yard(y)
	if r == null: return null
	return {"n": Keels.step(r.kind, int(r.laid))[1], "c": due(r), "r": r}

## Why he cannot set about the next step, or "". Old Aslak's sail is for the greater ones too.
static func why_not(r: Dictionary) -> String:
	if int(r.laid) < 6 and int(Keels.step(r.kind, int(r.laid))[0]) == 6 and not Grounds.gratis() and not Play.S.held.has("l_sail"): return "Old Aslak knows how a sail is set"
	return ""

static func build(y: Variant) -> void:
	var q = next(y)
	if q == null or not it._job.is_empty() or not it._going.is_empty(): return
	if not can(q.c, y):
		UI.lack(rest(q.c, y))
		return
	var why := why_not(q.r)
	if why:
		UI.note(why)
		return
	if int(q.r.laid) == 0:
		why = no_room(y, q.r.kind)
		if why:
			UI.note(why)
			return
		_make_way(y, q.r.kind)
	it.show_all()
	var s := it._stand(q.r)
	if s == null: return
	var l: Vector3 = s.T.affine_inverse() * Main.it.hero.p
	Play.work("mallet")
	it._job = {"s": s, "side": -1.0 if l.x < 0.0 else 1.0, "z": clampf(l.z, -s.body.M.L * 0.45, s.body.M.L * 0.45), "n": 0, "t": 0.0}

## Ships that float where a new one is to stand are warped aside.
static func _make_way(y: Variant, kind: String) -> void:
	var T := pose(y, kind)
	var M := Keels.marks(kind)
	for c in Ship.all:
		if Ship.deck_of == c or Play.S.aboard == 3 and Ship.b == c: continue
		var q := T.affine_inverse() * Vector3(c.x, 0.0, c.z)
		if absf(q.x) > (M.B + c.M.B) * 0.5 + 0.4 or absf(q.z) > (M.L + c.M.L) * 0.5: continue
		var to := berth(y, c.rec.kind)
		Ship.set_at(c, to.x, to.z, to.yaw)

func _stand(r: Dictionary) -> Stand:
	for s in stands: if s.r.id == r.id: return s
	return null

## A few strokes, and she grows with each.
func _work(dt: float) -> void:
	if _job.is_empty(): return
	var s: Stand = _job.s
	var step := int(s.r.laid)
	var to: int = Keels.step(s.r.kind, step)[0]
	var n := 0                   # two parts in one step: the strokes of both, a few less
	for i in range(step, to): n += WORK[i][0]
	if to - step > 1: n -= 3
	_job.t -= dt
	var u: float = clampf((_job.n - _job.t / BEAT) / n, 0.0, 1.0)
	s.body.lay(minf(step + u * (to - step), to - 0.03))
	var W: Array = WORK[clampi(int(step + u * (to - step)), step, to - 1)]
	if _job.t > 0.0: return
	var h = Main.it.hero
	if _job.n >= n:
		_job = {}
		Play.work(null)
		var c := due(s.r)
		if not can(c, s.y):      # it went out of the bag meanwhile
			s.body.lay(step)
			return
		pay(c, s.y)              # paid when it stands: who leaves in the middle of the knocking has lost nothing
		done(s.r)
		return
	_job.n += 1
	_job.t = BEAT
	var at := s.T * Vector3(0, 0, _job.z)
	h.turn_to = atan2(at.x - h.p.x, at.z - h.p.z)
	var where: Vector3 = s.T * Vector3(_job.side * Keels.side(s.body.M, _job.z)[1] * 0.8, 0.1, _job.z)
	var big: float = s.body.M.L / 10.8
	h.act("overhead", {"track": Strokes.TRACK.knock, "dur": BEAT, "hit": 0.68, "root": true, "on": func():
		# the last step: tarred wool is driven into her seams first, and then the tar is brushed on (Doug, SD)
		Vessel.say("ship.caulk" if W[1] == "ship.brush" and _job.get("n", n) <= n / 2 else W[1], 0.8, randf_range(0.92, 1.1) / sqrt(sqrt(big)))
		if W[2]: Bits.burst(W[2], where + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.5), randf_range(-0.3, 0.3)), 7, 0.5)})

## A step stands.
static func done(r: Dictionary) -> void:
	var was := Fleet.stage_of(int(r.laid))
	var step := Keels.step(r.kind, int(r.laid))
	r.laid = int(step[0])
	var now := Fleet.stage_of(int(r.laid))
	var s := it._stand(r)
	var at: Vector3 = s.T.origin if s else Main.it.hero.p
	Bits.burst("dust", Vector3(at.x, maxf(0.1, at.y - 0.5), at.z), 26, 4.0)
	Vessel.say("ship.keel" if int(r.laid) in [1, 2, 3] else "ship.mast" if int(r.laid) == 6 else "ship.ready", 0.7, 0.9)
	Fleet._s().at = r.id
	if r.get("first") or not Ch1.c().has("ship"):
		r.first = true
		Ch1.c().ship = {"n": now, "id": r.id}
	if now != was: Play.did("ship:%d" % now)
	if int(r.laid) >= Keels.DONE:
		if r.get("fit", "none") != "none" and not r.fit in r.get("fits", []): r.fits = r.get("fits", []) + [r.fit]
		it._launch(r)
	else:
		UI.note(step[2])
		it.show_all()
	Play.save()

# ---------------------------------------------------------------- what stands there

## Every ship that is being built stands at her yard, as far as she has come.
func show_all() -> void:
	for i in range(stands.size() - 1, -1, -1):
		var s := stands[i]
		var y = _yard(s.r)
		if y != s.y or int(s.r.laid) == 0 and _job.get("s") != s or int(s.r.laid) >= Keels.DONE or Fleet.of(int(s.r.id)) == null or s.body.kind != s.r.kind:
			_gone(s)
			stands.remove_at(i)
	for r: Dictionary in Fleet.list():
		if int(r.laid) >= Keels.DONE or not r.get("slip") or not Fleet.here(r): continue
		var y = _yard(r)
		if y == null: continue
		var s := _stand(r)
		if s == null: s = _set_up(r, y)
		s.body.wear(Ship.look(r))
		if _job.get("s") != s: s.body.lay(float(r.laid))
		if s.laid != int(r.laid): _prop(s)

static func _yard(r: Dictionary) -> Variant:
	if not r.get("slip"): return null
	for y: Build.Piece in yards(): if Vector2(r.slip[0] - y.x, r.slip[1] - y.z).length() < 2.5: return y
	return null

func _gone(s: Stand) -> void:
	s.body.queue_free()
	if s.under: s.under.queue_free()
	for q in s.solid: _take_mover(q)

static func _take_mover(q: Array) -> void:
	for i in range(Things.movers.size() - 1, -1, -1): if is_same(Things.movers[i], q): Things.movers.remove_at(i)

func _set_up(r: Dictionary, y: Build.Piece) -> Stand:
	var s := Stand.new()
	s.r = r
	s.y = y
	s.T = pose(y, r.kind)
	s.body = Vessel.of(r.kind, Ship.look(r))
	s.body.fit(r.get("fit", "none"))
	add_child(s.body)
	s.body.transform = s.T
	s.laid = -1
	stands.append(s)
	return s

## Blocks under her keel, shores against her sides from the lower strakes on, rollers before her; by a pier piles. And she is in his way.
func _prop(s: Stand) -> void:
	s.laid = int(s.r.laid)
	if s.under: s.under.queue_free()
	for q in s.solid: _take_mover(q)
	s.solid = []
	s.shores = []
	s.under = Node3D.new()
	add_child(s.under)
	var M := s.body.M
	var L: float = M.L
	var n := maxi(3, roundi(L / 2.7))
	var pier := by_pier(s.y)
	s.blocks = []
	for i in n:
		var z := lerpf(-L * 0.36, L * 0.36, i / (n - 1.0))
		var at: Vector3 = s.T * Vector3(0, Keels.side(M, z)[4] - 0.01, z)
		var g := maxf(Land.height(at.x, at.z), -4.0)
		if not pier and Vector2(at.x - s.y.x, at.z - s.y.z).length() < WAYS + 0.2:
			g = _bed(ways(s.y), at.x, at.z, 0.0)
			if at.y - g < 0.14: continue      # there she lies on the rollers; a long one on a steep shore is held clear of them, on blocks
		var m := Main.it.things.one("yardPile" if pier else "yardBlock") as MeshInstance3D
		if pier: m.transform = Transform3D(Basis(Vector3.UP, s.y.a + PI / 2.0).scaled_local(Vector3(M.B / 2.9, 1, 1)), at)
		else:
			var tall := maxf(0.2, at.y - g + 0.10)
			m.transform = Transform3D(Basis(Vector3.UP, s.y.a) * Basis.from_scale(Vector3(1, clampf(tall / 0.43, 0.6, 3.2), 1)), at)
		s.under.add_child(m)
		if not pier: s.blocks.append([m, m.position])
	if not pier and s.laid >= 2:
		for q: Array in M.props:
			for side: float in [1.0, -1.0]:
				var a: Vector3 = s.T * Vector3(q[0] * side, q[2], q[1])
				var b: Vector3 = s.T * Vector3(q[0] * side + side * (0.75 + 0.18 * M.D), q[2], q[1])
				b.y = Land.height(b.x, b.z) - 0.10
				if b.y < -1.4 or a.y - b.y < 0.3: continue
				var m := Main.it.things.one("yardShore") as MeshInstance3D
				var thick: float = 0.045 + 0.006 * M.D
				a += (a - b).normalized() * 0.05
				_between(m, b, a, thick)
				s.under.add_child(m)
				s.shores.append([m, b, a, thick])
	var low: bool = s.laid < 2
	for q: Array in Keels.hull(s.r.kind).solid:
		var a: Vector3 = s.T * Vector3(0, 0, q[0])
		var top := a.y + (0.0 if low else float(M.D) - float(M.draft))
		var m := [a.x, a.z, 0.35 if low else q[1] * (0.7 if s.laid < 4 else 1.0), top, a.y - 3.0, "ship", -1]
		s.solid.append(m)
		Things.movers.append(m)

static func _between(m: MeshInstance3D, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var z := d.normalized()
	var x := Vector3.UP.cross(z)
	x = Vector3.RIGHT if x.length() < 0.01 else x.normalized()
	m.transform = Transform3D(Basis(x * r, z.cross(x) * r, d), a)

# ---------------------------------------------------------------- the launch

## Her place in the water is saved with her at once: the game may be left while she runs.
func _launch(r: Dictionary) -> void:
	var s := _stand(r)
	var y: Variant = s.y if s else _yard(r)
	var to := berth(y, r.kind)
	r.merge(to, true)
	r.erase("slip")
	r.water = Fleet.water()
	Play.did("launched")
	Play.did("launched:" + str(r.kind))
	if r.kind != "faering" and not r.get("first"): Play.did("launched:great")
	if s == null:
		_afloat(r)
		return
	stands.erase(s)
	for q in s.solid: _take_mover(q)
	s.body.lay(9.0)
	var logs := Node3D.new()
	add_child(logs)
	var o := Vector2(to.x - s.T.origin.x, to.z - s.T.origin.z)
	if not by_pier(y):
		var past: float = skids(y).get("long", 0.0)
		for i in clampi(int(o.length() / 1.5), 4, 16):
			var p: Vector2 = Vector2(y.x, y.z) + o.normalized() * (WAYS + 0.5 + past + i * 1.5)      # on beyond the slipway's own rollers
			var g := Land.height(p.x, p.y)
			if g < -0.8: break
			var m := Main.it.things.one("yardLog") as MeshInstance3D
			m.transform = Transform3D(Basis(Vector3.UP, atan2(o.x, o.y) + randf_range(-0.05, 0.05)), Vector3(p.x, g + 0.10, p.y))
			logs.add_child(m)
	_going = {"body": s.body, "under": s.under, "logs": logs, "shores": s.shores, "blocks": s.blocks, "ways": Transform3D() if by_pier(y) else ways(y), "skids": {} if by_pier(y) else skids(y), "from": s.T, "to": to, "t": 0.0, "r": r, "wet": false, "ends": [[-99.0, 0.0], [-99.0, 0.0]], "pier": by_pier(y), "yaw0": s.T.basis.get_euler().y}
	Vessel.say("ship.shove", 1.6, 0.8)
	Vessel.say("ship.slide", 1.6, 0.8, s.T.origin)

func _run(dt: float) -> void:
	if _going.is_empty(): return
	var G := _going
	var body: Vessel = G.body
	var M := body.M
	G.t += dt
	var T: Transform3D
	var fast := 0.0
	var A: Transform3D = G.from
	if G.pier:      # the wedges are out: she drops, and rocks
		var u: float = clampf((G.t - 0.35) / 0.55, 0.0, 1.0)
		T = A
		T.origin.y = lerpf(A.origin.y, 0.0, u * u)
		if G.under: G.under.position.y = -1.5 * minf(1.0, u * 1.6)      # the piles' caps are knocked down before her
		T.basis = Basis.from_euler(Vector3(0, G.yaw0, 0.05 * sin(u * PI)))
		if u >= 1.0 and not G.wet: _strikes(T, M, 1.3)
		if G.t > DROP: return _ends()
	else:
		_knock(G.shores, G.t)
		for q: Array in G.blocks: q[0].position = q[1] + Vector3(0, -1.6 * smoothstep(0.1, 0.7, G.t), 0)      # struck out from under her
		var u: float = clampf((G.t - 0.35) / SLIDE, 0.0, 1.0)
		var k := u * u * (3.0 - 2.0 * u) * u + (1.0 - u) * u * u * 0.4       # slowly at first, then with all her weight, and she glides out
		k = clampf(k, 0.0, 1.0)
		var far := Vector2(G.to.x - A.origin.x, G.to.z - A.origin.z)
		var at := Vector2(A.origin.x, A.origin.z) + far * k
		fast = far.length() / SLIDE * 1.4 * sin(PI * minf(1.0, u + 0.12))
		var hd := lerp_angle(G.yaw0, G.to.yaw, smoothstep(0.1, 0.8, u))
		var o := Vector2(sin(hd), cos(hd))
		var e: float = M.L * 0.36
		var y0 := maxf(_rides(at - o * e, M, -e, G.skids), _bed(G.ways, at.x - o.x * e, at.y - o.y * e, 0.2) - Keels.side(M, -e)[4])
		var y1 := maxf(_rides(at + o * e, M, e, G.skids), _bed(G.ways, at.x + o.x * e, at.y + o.y * e, 0.2) - Keels.side(M, e)[4])
		# never through the slipway: her bow stands out over its end, and as her middle passes it she tips and lifts her stern
		var W: Transform3D = G.ways
		var f := Vector2(W.basis.z.x, W.basis.z.z)
		var end := (WAYS * f.length() - (at - Vector2(W.origin.x, W.origin.z)).dot(f.normalized())) / maxf(0.5, o.dot(f.normalized()))
		for i in 32:
			var z: float = M.L * 0.46 * ((i % 16) / 7.0 - 1.0) if i % 16 < 15 else end
			if absf(z) > M.L * 0.46: continue
			var p := at + o * z
			var on := (z + e) / (2.0 * e)
			var d: float = maxf(_bed(W, p.x, p.y, 0.2), _on_skids(G.skids, p)) - Keels.side(M, z)[4] - lerpf(y0, y1, on)
			if d <= 0.0: continue
			var w := smoothstep(0.12, 0.88, on)
			y0 += d * (1.0 - w) / maxf(0.12, 1.0 - on)
			y1 += d * w / maxf(0.12, on)
		y0 = _falls(G, 0, y0, dt)
		y1 = _falls(G, 1, y1, dt)
		var pitch := clampf(atan2(y0 - y1, 2.0 * e), -0.08, 0.46)
		var ease := smoothstep(0.0, 0.18, u)
		T = Transform3D(Basis.from_euler(Vector3(lerpf(A.basis.get_euler().x, pitch, ease), hd, 0.018 * sin(G.t * 5.0) * (1.0 - u))), Vector3(at.x, lerpf(A.origin.y, (y0 + y1) / 2.0, ease), at.y))
		var stem := T * Vector3(0, 0, M.L * 0.44)
		if not G.wet and Land.height(stem.x, stem.z) < -0.35: _strikes(Transform3D(T.basis, stem), M, 1.7)
		for q in G.logs.get_children(): q.rotate_object_local(Vector3.RIGHT, fast * dt * 4.0 * float(u < 0.7))
		if u >= 1.0: return _ends()
	body.transform = T
	body.rig(0.0, 0.0, 0.0, 0.0)
	body.tick(dt, Main.it.cam.global_position.distance_to(T.origin), Sky3.now.get("blow", Vector2.ZERO))
	if G.wet: Sea.hull(T, fast, Keels.hull(body.kind).half, Keels.hull(body.kind).fine)
	# nobody is run over
	var h = Main.it.hero
	var l := T.affine_inverse() * (h.p as Vector3)
	if absf(l.x) < M.B * 0.5 + 0.5 and absf(l.z) < M.L * 0.5 + 0.8 and h.fixed == null:
		h.shove = T.basis.x * (7.0 if l.x >= 0.0 else -7.0)

## The shores are knocked away: they fall outward over their feet, one after the other from her stern.
static func _knock(l: Array, t: float) -> void:
	for i in l.size():
		var u := clampf((t - 0.05 * (i / 2)) / 0.75, 0.0, 1.0)
		if u <= 0.0: continue
		var foot: Vector3 = l[i][1]
		var up: Vector3 = l[i][2] - foot
		var out := Vector3(-up.x, 0.0, -up.z).normalized()
		var at := foot + out * up.length()
		var flat := Vector3(at.x, Land.height(at.x, at.z) + 0.05, at.z) - foot
		var from := up.normalized()
		var way := from.slerp(flat.normalized(), u * u)
		_between(l[i][0], foot + Vector3(0, 0.12 * u, 0), foot + way * up.length() + Vector3(0, 0.06 * u, 0), l[i][3])

## An end of her that has nothing under it falls, it is not there at once.
static func _falls(G: Dictionary, i: int, y: float, dt: float) -> float:
	var was: Array = G.ends[i]
	was[1] = minf(was[1] + 9.0 * dt, (was[0] - y) * 7.0) if y < was[0] else 0.0      # and the water takes it softly
	was[0] = maxf(y, was[0] - was[1] * dt)
	return was[0]

## How high her middle would be with that end of hers resting on the ground there, or borne by the water.
static func _rides(q: Vector2, M: Dictionary, z: float, K := {}) -> float:
	return maxf(_on_skids(K, q) - Keels.side(M, z)[4], maxf(Waves.level(q.x, q.y) if Land.height(q.x, q.y) < 0.3 else -9.0, Land.height(q.x, q.y) + 0.16 - Keels.side(M, z)[4]))

## Her stem goes into the sea: the wave she throws.
func _strikes(T: Transform3D, M: Dictionary, k: float) -> void:
	_going.wet = true
	var big: float = sqrt(M.L / 10.8)
	var p := T.origin
	Vessel.say("ship.launch", 1.5, clampf(1.1 / big, 0.65, 1.2), p)
	for s: float in [1.0, -1.0]:
		var q := T * Vector3(s * M.B * 0.45, 0, 0)
		Bits.burst("drop", Vector3(q.x, 0.2, q.z), int(26 * big), 0.9 * big, 1.1 * k, T.basis.x * s * 2.6 + Vector3(0, 2.2, 0))
	for i in 3: Play.later(0.22 * i, func(): Main.it.bits.ring(p.x, p.z, (2.0 + i * 1.6) * big, 1.0, 2.6))

func _ends() -> void:
	var G := _going
	_going = {}
	G.body.queue_free()
	if G.under: G.under.queue_free()
	G.logs.queue_free()
	_afloat(G.r)

func _afloat(r: Dictionary) -> void:
	if Ship.it == null: return
	var c := Ship.it._out(r)
	Ship.hand(c)
	c.vp = 0.05
	c.vy = -0.35
	UI.card(str(r.name), "The ice holds her. In spring she floats." if Frost.holds(c.x, c.z) else "She floats. The west wind is waiting." if r.get("first") else "She floats.")
	show_all()
	Play.save()

# ---------------------------------------------------------------- his ships, called home

## She comes to that yard, wherever she lay. False: she is there already, or he stands in her.
static func call_ship(r: Dictionary, y: Variant) -> bool:
	if int(r.laid) < Keels.DONE or y == null: return false
	var c := Ship.craft(int(r.id))
	if c and (Ship.deck_of == c or Play.S.aboard == 3 and Ship.b == c): return false
	var had := {}
	if c:
		had = {"x": c.x, "z": c.z}
		c.x += 1e5      # she is not in her own way
	var to := berth(y, r.kind)
	if c: c.x = had.x
	if c and Vector2(to.x - c.x, to.z - c.z).length() < 6.0: return false
	r.water = Fleet.water()
	r.merge(to, true)
	if c: Ship.set_at(c, to.x, to.z, to.yaw)
	else: c = Ship.it._out(r)
	Ship.hand(c)
	Vessel.say("ship.call", 0.8)
	Play.save()
	return true

## She was broken: what is left of her comes home to his nearest yard and waits there with keel, strakes and ribs whole. Whoever sinks one (the raids, a storm) calls this; nothing takes a ship from him for good.
static func wrecked(r: Dictionary) -> void:
	var c := Ship.craft(int(r.id))
	if c:
		Ship.it._away(c)
		Ship.all.erase(c)
		if Ship.b == c: Ship.b = Ship.all[-1] if Ship.all.size() else null
	r.hold = []
	var free := yards().filter(func(y) -> bool: return Fleet.at_yard(y) == null)
	if free.is_empty():      # no room at a yard: she drifts in by herself
		r.merge(berth(null, r.kind), true)
		if Ship.it: Ship.it._out(r)
		return
	r.laid = 4 if Keels.SHORT.has(r.kind) else 3
	for k in ["x", "z", "yaw"]: r.erase(k)
	r.slip = [free[0].x, free[0].z]
	r.water = Fleet.water()
	it.show_all()

# ---------------------------------------------------------------- what he can do there

## Where the yard's board is: by the bench under the lean-to, or the chest on the pier.
static func desk(y: Variant) -> Vector3:
	if by_pier(y): return Transform3D(Basis(Vector3.UP, y.a), Vector3(y.x, y.y, y.z)) * Vector3(-0.35, 0.6, -0.35)
	return shed(y) * Vector3(2.9, 0.9, -3.2)

static func what(add: Callable, p: Vector3) -> void:
	if it == null or not it._job.is_empty() or not it._going.is_empty(): return
	for y: Build.Piece in yards():
		if absf(y.x - p.x) > 22.0 or absf(y.z - p.z) > 22.0: continue
		var q = next(y)
		var d := desk(y)
		var far := Vector2(d.x - p.x, d.z - p.z).length()
		var by := far < 2.3 or q == null and Vector2(y.x - p.x, y.z - p.z).length() < (2.4 if by_pier(y) else 4.8) and absf(p.y - y.y) < (2.0 if by_pier(y) else LEGS + 1.0)
		if q != null and by: by = far < (0.95 if by_pier(y) else 1.7)      # while she grows it is she he has come for, but close by the board
		if by and UI.it and UI.it.panels.has("ship"): add.call("The yard", d.x, d.y + 0.5, d.z, 0.5 if far < 1.7 else 0.9, UI.open.bind("ship", y.id))
		if q == null: continue
		var T := pose(y, q.r.kind)
		var M := Keels.marks(q.r.kind)
		var l := T.affine_inverse() * p
		var z := clampf(l.z, -M.L * 0.47, M.L * 0.47)
		var half: float = Keels.side(M, z)[1]
		var off := Vector2(maxf(0.0, absf(l.x) - half), l.z - z).length()
		if off > (3.0 if by_pier(y) else 2.2): continue
		var at := T * Vector3(half * 0.7 * signf(l.x), 0.55, z)
		add.call(q.n, at.x, maxf(at.y, p.y + 0.9), at.z, 0.7 + off * 0.3 - (2.8 if by_pier(y) else 0.0), build.bind(y), {"c": rest(q.c, y)} if not Grounds.gratis() else {})

static func tick(dt: float) -> void:
	if it == null: return
	it._work(dt)
	it._run(dt)
	it._seek -= dt
	if it._seek < 0.0:
		it._seek = 0.5
		it.show_all()
	if it.stands.size():
		var e: Vector3 = Main.it.cam.global_position
		for s in it.stands: s.body.tick(dt, e.distance_to(s.T.origin), Sky3.now.get("blow", Vector2.ZERO))
