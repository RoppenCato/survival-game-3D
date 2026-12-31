class_name Masonry
## What he builds in stone (Robin, 2026-12-31: "Do a big update on castle looks and castle towns, like you did with the village/base building. Try to think what would improve castle builds"): walls, the low wall and the breastwork with its gaps,
## and the windows, doors and gates that stand in them. Every piece is laid in the same courses (BANDS), and at its ends each course reaches past it or stops short of it by as much as in all the others (TEETH): the next one along goes on
## stone between stone, and no seam shows. Where it ends by itself a stone to each course closes it, right through; where two walls meet there are larger stones, their long arm along the one and the other by turns. All of it comes by itself.
## The shapes are tools/sculpt/masonry.py's, packed by tools/art/masonry.gd stone by stone; how each is laid out for its width and for what it meets is worked out here and kept.

const BANDS := [0.0, 0.38, 0.64, 1.00, 1.24, 1.56, 1.80, 2.02, 2.28, 2.58, 2.80]      ## as in tools/sculpt/masonry.py
const TEETH := [0.10, -0.09, 0.12, -0.11, 0.09, -0.12, 0.10, -0.08, 0.11, -0.10]
enum {STONE, CORE, LEFT, RIGHT, WOOD, COIN, HEAD}
const HIGH := [0.0, 1.0, 1.8, 2.8]      ## so high another goes on from an end of it: no farther than the ground, a low wall, a merlon, a wall
const LOOKS := {"stoneT": 2, "stoneW": 4}      ## a wall: as it is, limewashed; a low one: even, with gaps, and both limewashed. Three of each, by the place
const HALF := 0.26
const KEPT := 260

static var _made := {}
static var _of := {}         ## a shape's own lists, asked of the card once: [arrays, parts, faces, how many corners and faces belong to what is always there]

## So much of what holds it a storey of stone takes: four stand on each other, eleven metres, and what is built in wood stands as it did (it was 45: two on the lowest, and nobody guessed why the third fell). A low wall on their top takes little.
const LOSS := {"stoneT": 25.0, "stoneW": 12.0}

static func set_up(KIND: Dictionary) -> void:
	_kinds = {}
	Opening._kinds = {}
	Gate._kinds = {}
	for k: String in LOOKS:
		KIND[k].some = 3
		KIND[k].vars = 3 * int(LOOKS[k])
		KIND[k].loss = LOSS[k]
	KIND.window.some = 2
	KIND.window.vars = 3

static func look(_k: String, v: int) -> int: return v / 3
static func gaps(k: String, v: int) -> bool: return k == "stoneW" and v >= 0 and v / 3 % 2 == 1
static func limed(k: String, v: int) -> bool: return v / 3 >= (1 if k == "stoneT" else 2)

## Whether a piece is of stone laid in courses: such a wall, or an opening in one (opening.gd).
static func is_(p: Build.Piece) -> bool: return p.k in Joinery.STONES or p.skin == "stone" or p.skin == "lime"

## How high an end of it is, as a number of HIGH.
static func tall(p: Build.Piece) -> int: return 3 if p.k != "stoneW" else 2 if gaps(p.k, p.v) else 1

# ---------------------------------------------------------------- what a breastwork stops

static var _kinds := {}

## The kind of piece a low wall with gaps is: its merlons stop a man and an arrow, over the gaps between them he looks out and shoots.
static func kind(K: Build.Kind, v: int) -> Build.Kind:
	if not gaps(K.k, v): return K
	if _kinds.has(K): return _kinds[K]
	var o := Build.Kind.new()
	for q in K.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: o.set(q.name, K.get(q.name))
	var x0 := K.s[0].x
	var x1 := K.s[1].x
	var m := minf(0.5, (x1 - x0) / 4.0)
	o.box_inv = K.box_inv.duplicate()
	o.box_half = K.box_half.duplicate()
	o.w = K.w.duplicate()
	for x: float in [x0 + m / 2.0, x1 - m / 2.0]:
		o.box_inv.append(Transform3D(Basis.IDENTITY, Vector3(x, 1.42, 0)).affine_inverse())
		o.box_half.append(Vector3(m / 2.0, 0.44, HALF))
		o.w.append([x - m / 2.0 + 0.1, x + m / 2.0 - 0.1, 0.9, 1.86, HALF, 0.0, 0.0])
	o.r = maxf(K.r, Vector2(maxf(-x0, x1), 1.86).length())
	_kinds[K] = o
	return o

# ---------------------------------------------------------------- where one meets another

## How it ends on its left and on its right, as one number each: how high the next goes on from it in its line (of HIGH), how high another goes off to the side there (* 4), whether the corner's stones are drawn with this one (* 16), whether there are such stones at all
## (* 32), whether they are to be short, for a door close by (* 64), and which way that other goes (* 128, in sixteenths of a turn from its own x).
static func meets(p: Build.Piece, R: Array[Build.Piece]) -> Vector2i:
	var o := Vector2i.ZERO
	var E := Joinery.ends(p)
	for i in 2:
		var on := 0
		var turn := 0
		var mine := true
		var tight := false
		var ways := []
		for q in R:
			if q == p or not is_(q) or absf(q.y - p.y) > 0.06 or absf(q.x - E[i].x) > 2.3 or absf(q.z - E[i].z) > 2.3: continue
			var F := Joinery.ends(q)
			var j := 0 if Timbers._flat(F[0], E[i]) < Timbers._flat(F[1], E[i]) else 1
			if Timbers._flat(F[j], E[i]) > 0.0036: continue
			var way := (p.X.basis.inverse() * (F[1 - j] - F[j])).normalized()
			if absf(way.z) < 0.1:
				if way.x * (1.0 if i else -1.0) > 0.0: on = maxi(on, tall(q))
				continue
			turn = maxi(turn, tall(q))
			mine = mine and p.id < q.id
			tight = tight or not _roomy(p) or not _roomy(q)
			ways.append(posmod(roundi(atan2(way.z, way.x) / (TAU / 16.0)), 16))
		on = mini(on, tall(p))
		turn = mini(turn, tall(p))
		if turn <= on: turn = 0
		if turn:
			on += turn * 4
			if not ways.any(func(w: int) -> bool: return ways.has((w + 8) % 16)): on += (16 if mine else 0) + 32 + (64 if tight else 0) + ways[0] * 128      # else it comes up against the middle of a wall
		o[i] = on
	return o

static func _roomy(p: Build.Piece) -> bool: return p.k in Joinery.STONES and p.K.s[1].x - p.K.s[0].x > 1.2

# ---------------------------------------------------------------- how it is put together

## Whether it is drawn mirrored: the courses of two pieces fit only one way round, so that one turned half round is laid as its own reflection.
static func turned(p: Build.Piece) -> bool:
	var x := p.X.basis.x
	return x.x < -0.01 or absf(x.x) <= 0.01 and x.z < 0.0

static func name_of(k: String, v: int, dry := false) -> String:
	if k == "stoneT": return "masonry.wall%d" % (v % 3)
	return "masonry.%s%d" % ["crown" if gaps(k, v) else "low" if dry else "breast", v % (3 if dry and not gaps(k, v) else 2)]

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if not p.k in Joinery.STONES: return Opening.in_stone(p)
	return shape(name_of(p.k, p.v, p.skin == "dry"), limed(p.k, p.v), p.K.cut, p.ends.x, p.ends.y, turned(p))

## The piece by itself, for the board and for what falls.
static func by_itself(k: String, v: int) -> ArrayMesh: return shape(name_of(k, v, k == "stoneW" and look(k, v) == 0), limed(k, v), null, 0, 0)

static func _lists(name_: String) -> Array:
	if not _of.has(name_):
		var src := Data.mesh(name_)
		var P: PackedFloat32Array = src.get_meta("parts")
		var n := P.size() / 10
		for i in P.size() / 10:
			if int(P[i * 10 + 2]) in [LEFT, RIGHT]:
				n = i
				break
		_of[name_] = [src.surface_get_arrays(0), P, src.get_meta("faces"), n, src.get_meta("lime")]
	return _of[name_]

## name_: which shape; lime: in its second coat; c: how much of it there is room for; l, r: how it ends (meets); back: mirrored; more: what else is drawn in it, [its name, its lists, which of its parts, where]; side: half as wide as it was made; gone: a role that is left out.
static func shape(name_: String, lime: bool, c: Fit.Cut, l: int, r: int, back := false, more := [], side := 1.0, gone := -1) -> ArrayMesh:
	var x0 := -side
	var x1 := side
	if c != null:
		x0 = snappedf(maxf(x0, c.x0), 0.01)
		x1 = snappedf(minf(x1, c.x1), 0.01)
	var key := "%s %s %d %d %d %d %s %d %s" % [name_, lime, roundi(x0 * 100), roundi(x1 * 100), l, r, back, gone, more.map(func(q: Array) -> String: return q[0])]
	if _made.has(key): return _made[key]
	if back:
		var t := x0
		x0 = -x1
		x1 = -t
		t = l
		l = _over(r)
		r = _over(int(t))
	var src := _lists(name_)
	var P: PackedFloat32Array = src[1]
	var F: PackedInt32Array = src[2]
	var n: int = src[3]
	var a: Array = src[0]
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = src[4] if lime else a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var on_l: float = HIGH[l & 3] + 0.01
	var on_r: float = HIGH[r & 3] + 0.01
	var turn_l: float = HIGH[l >> 2 & 3] + 0.01
	var turn_r: float = HIGH[r >> 2 & 3] + 0.01
	var w := x1 - x0
	var crown := name_.contains("crown")
	var room_l := _reach(src, l, LEFT, w, crown)
	var room_r := _reach(src, r, RIGHT, w, crown)
	var full := w > 2.0 * side - 0.04
	var move := x0 + side
	var edge := side if full else w - side      # where its room ends, as the shape was made
	var narrow := minf(1.0, w / 1.4)
	var out := PackedVector3Array()
	var last := 0
	for i in n:
		var role := int(P[i * 10 + 2])
		var g := int(P[i * 10 + 3]) % 32
		var run := int(P[i * 10 + 3]) / 32
		var lo := P[i * 10 + 4]
		var hi := P[i * 10 + 5]
		var A := lo
		var B := hi
		var right := side if run == 2 else edge
		if role == gone: B = A
		elif role == CORE:
			if run < 2: A = -side + (0.0 if l & 3 else 0.03)
			if run == 0 or run == 2: B = right - (0.0 if r & 3 else 0.03)
		elif role == STONE and run < 3:
			var over := mini(g + 1, 9) if P[i * 10 + 7] > BANDS[mini(g, 9) + 1] + 0.15 and not crown else mini(g, 9)      # a big one goes through two courses: what lies over it at a corner lies a little farther out
			if run != 1:
				var to := right - minf(room_r[mini(g, 9)], room_r[over])
				if lo > to - 0.09: B = A      # no room for it
				elif hi > to - 0.09: B = to
			if run != 2 and B > A:
				var from := -side + minf(room_l[mini(g, 9)], room_l[over])
				if hi < from + 0.09: B = A
				elif lo < from + 0.09: A = from
		var s := (B - A) / (hi - lo) if hi > lo else 1.0
		var by := A - lo * s + move
		if not full and run in [1, 2]:      # a merlon keeps its breadth and goes with its end; where there is little room both are narrower
			by = (x0 + (A + side) * narrow if run == 1 else x1 + (A - side) * narrow) - lo * s * narrow
			s *= narrow
		if s == 1.0 and by == 0.0: continue
		var v0 := int(P[i * 10])
		var v1 := int(P[i * 10 + 1])
		if v0 > last: out.append_array(V.slice(last, v0))
		last = v1
		if B <= A + 0.001: out.append_array(Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(clampf(0.0, x0, x1), 0.5, 0)) * V.slice(v0, v1))
		else: out.append_array(Transform3D(Basis.from_scale(Vector3(s, 1, 1)), Vector3(by, 0, 0)) * V.slice(v0, v1))
	var many := int(P[n * 10]) if n * 10 < P.size() else V.size()
	if last < many: out.append_array(V.slice(last, many))
	var L := [out, N.slice(0, many), C.slice(0, many * 4), I.slice(0, F[n * 2] if n * 2 < F.size() else I.size())]
	# what closes it where it ends
	for i in range(n, P.size() / 10):
		var g := int(P[i * 10 + 3])
		var left := int(P[i * 10 + 2]) == LEFT
		var top: float = BANDS[g + 1]
		if top < (maxf(on_l, turn_l) if left else maxf(on_r, turn_r)): continue
		var thin := minf(1.0, w / 0.9)
		var e := x0 if left else x1
		_add(L, src, lime, i, Transform3D(Basis.from_scale(Vector3(thin, 1, 1)), Vector3(e + (side if left else -side) * thin, 0, 0)))
	for i in 2:
		var end := r if i else l
		if end & 16 == 0: continue
		var way := end >> 7
		var from: float = on_r if i else on_l
		var to: float = turn_r if i else turn_l
		var K := _lists("masonry.coin")
		var X := _corner(i, way, x1 if i else x0)
		for j in K[1].size() / 10:
			var g := int(K[1][j * 10 + 3])
			if int(K[1][j * 10 + 2]) == CORE: _add(L, K, lime, j, X * Transform3D(Basis.from_scale(Vector3(1, (to - from) / 2.84, 1)), Vector3(0, from - 0.03, 0)))
			elif int(K[1][j * 10 + 2]) == HEAD:
				if crown and to > 1.8: _add(L, K, lime, j, X)
			elif BANDS[g + 1] > from and BANDS[g + 1] < to: _add(L, K, lime, j, X, TIGHT if way % 4 or end & 64 else 0.0)
	for q: Array in more: for j: int in q[2]: _add(L, q[1], false, j, q[3])
	if back:
		var M := Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)
		L[0] = M * (L[0] as PackedVector3Array)
		L[1] = M * (L[1] as PackedVector3Array)
		L[3].reverse()      # and its faces go round the other way
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = L[0]
	b[Mesh.ARRAY_NORMAL] = L[1]
	b[Mesh.ARRAY_CUSTOM0] = L[2]
	b[Mesh.ARRAY_INDEX] = L[3]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, Data.COLOUR)
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	_made[key] = m
	return m

## An end as it is in the reflection: the other goes off as far round the other way.
static func _over(e: int) -> int:
	return e if e & 32 == 0 else e & 127 | posmod(8 - (e >> 7), 16) << 7

const COIN_HALF := 0.284      ## a corner's stones: so far they go from it at the least,
const TIGHT := 0.13           ## and so much farther along the one wall or the other, course by course; no more than this beside a door
static func _arm(g: int, end: int) -> float: return TIGHT if (end >> 7) % 4 or end & 64 else 0.34 + (g * 37 % 5) * 0.035      # as tools/sculpt/masonry.py makes them

## How far from an end the stones of each course begin: what goes on there has its own, what closes it or bonds the corner takes the place.
static func _reach(src: Array, end: int, role: int, w: float, crown: bool) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	var on: float = HIGH[end & 3] + 0.01
	var turn: float = HIGH[end >> 2 & 3] + 0.01
	var P: PackedFloat32Array = src[1]
	o.resize(10)
	for g in 10:
		if on > BANDS[g + 1]: o[g] = TEETH[g] * (1.0 if role == LEFT else -1.0)
		elif turn > BANDS[g + 1]:
			o[g] = 0.03
			if end & 32:
				var between := wrapf(TAU * (end >> 7) / 16.0 - (PI if role == RIGHT else 0.0), -PI, PI)
				o[g] = COIN_HALF + (_arm(g, end) if (g % 2 == 0) == (between > 0.0) or (end >> 7) % 4 else 0.0) - 0.012
		else: o[g] = 0.03
	for i in range(int(src[3]), P.size() / 10):
		var g := int(P[i * 10 + 3])
		if int(P[i * 10 + 2]) == role and BANDS[g + 1] > maxf(on, turn): o[g] = (P[i * 10 + 5] - P[i * 10 + 4] - 0.02) * minf(1.0, w / 0.9)
	if crown: o[6] = 0.0 if on > 1.8 else COIN_HALF + 0.024 if turn > 1.8 and end & 32 else -0.03      # the flat stones on the merlons: a corner has one of its own
	return o

## Where the corner's stones stand: they are made with the one wall going off toward -x and the other toward -z.
static func _corner(right: int, way: int, x: float) -> Transform3D:
	var other := TAU * way / 16.0      # (from its x toward its z)
	var own := PI if right else 0.0
	var between := wrapf(other - own, -PI, PI)
	# made: from its own wall (at half a turn) to the other a quarter turn onward. The other way round the two change places
	var from := own if between > 0.0 else other
	if way % 4: from = own + between / 2.0 - PI / 4.0      # no right angle: astride of it
	return Transform3D(Basis(Vector3.UP, PI - from), Vector3(x, 0, 0))

## One part of a shape put to what is drawn. short: its long arms are cut to so much (a corner that is no right angle).
static func _add(L: Array, src: Array, lime: bool, i: int, X: Transform3D, short := 0.0) -> void:
	var P: PackedFloat32Array = src[1]
	var F: PackedInt32Array = src[2]
	var v0 := int(P[i * 10])
	var v1 := int(P[i * 10 + 1])
	var n: int = L[0].size() - v0
	var V: PackedVector3Array = (src[0][Mesh.ARRAY_VERTEX] as PackedVector3Array).slice(v0, v1)
	if short > 0.0:
		for j in V.size():
			V[j].x = maxf(V[j].x, -HALF - short + (V[j].x + HALF + short) * 0.1) if V[j].x < -HALF - short else V[j].x
			V[j].z = maxf(V[j].z, -HALF - short + (V[j].z + HALF + short) * 0.1) if V[j].z < -HALF - short else V[j].z
	L[0].append_array(X * V)
	L[1].append_array(Transform3D(X.basis.orthonormalized(), Vector3.ZERO) * (src[0][Mesh.ARRAY_NORMAL] as PackedVector3Array).slice(v0, v1))
	L[2].append_array((src[4] if lime else src[0][Mesh.ARRAY_CUSTOM0] as PackedByteArray).slice(v0 * 4, v1 * 4))
	var I := (src[0][Mesh.ARRAY_INDEX] as PackedInt32Array).slice(F[i * 2], F[i * 2 + 1])
	for j in I.size(): I[j] += n
	L[3].append_array(I)
