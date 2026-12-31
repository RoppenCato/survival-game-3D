class_name Opening
## A window or a door takes on the wall it stands in (Robin's builds, 2026-12-31: each had brought its own wall of boards into a front of clay, logs or stone, "the main reason all houses are one brown"): by itself it is of the kind the walls beside it
## are, with their look and their shade. Alone, or between two kinds, it is boards as it was, and the wheel goes through the kinds that stand round it as well. The frame, the leaf and the shutters stay as they are.
## In wood and clay nothing is made for it: the hole is cut out of the very wall that stands beside it (source), so whatever is changed in a wall is changed round its windows too. In stone it has dressed stones about it and is smaller and deeper
## (tools/sculpt/masonry.py). What it has taken on is not saved: it is seen anew from what stands there.

const KINDS := ["window", "door"]
const TAKEN := ["", "wall", "daub", "elmW", "logs", "logBig", "stone", "lime"]      ## what he can choose with the wheel where several kinds meet: which, * 10, is added to its v. Nought: as its place says
const HATCH := 2                                    ## the window's third look: a small hatch in wood and clay, a slit in stone
const HOLE := {"window": Rect2(-0.49, 1.155, 0.98, 0.90), "door": Rect2(-0.575, -1.0, 1.15, 3.33), "hatch": Rect2(-0.285, 1.475, 0.57, 0.31)}      ## what is cut out of the wall: to the middle of the frame's timbers
const CLEAR := {"window": Rect2(-0.44, 1.18, 0.88, 0.84), "hatch": Rect2(-0.24, 1.51, 0.48, 0.24), "stone": Rect2(-0.30, 1.30, 0.60, 0.66), "slit": Rect2(-0.07, 1.0, 0.14, 1.02)}      ## what of it an arrow goes through

static var _made := {}
static var _kinds := {}

static func knows(k: String) -> bool: return k in KINDS or k == "gate"

## Which of its kind it is, without what he has chosen it to be set in.
static func look(v: int) -> int: return v % 10 if v > 0 else 0

## The kind of wall it is to all that asks what stands there: its own, or what it has taken on.
static func like(p: Build.Piece) -> String:
	if p.skin == "" or not knows(p.k): return p.k
	return "stoneT" if p.skin in ["stone", "lime"] else p.skin.get_slice(".", 0)

# ---------------------------------------------------------------- what it takes on

## What a wall lends to an opening in it: its kind, and which of that kind; nothing: it is no such wall.
static func _lends(q: Build.Piece) -> String:
	match q.k:
		"wall", "half": return "wall"
		"daub", "elmW", "logs", "logBig": return "%s.%d" % [q.k, q.v]
		"stoneT": return "lime" if Masonry.limed(q.k, q.v) else "stone"
	return ""

## The openings side by side with it on that side, and the wall they come up against, last (null: none, the line ends there).
static func _run(p: Build.Piece, side: float) -> Array:
	var o := []
	var at := p
	while o.size() < 24:
		var q := Dress.beside(at, side, Build.near(at.x, at.z, 3.4))
		if q == null or q in o or q == p: break
		o.append(q)
		if not knows(q.k): return o
		if cos(q.a - at.a) < 0.0: side = -side
		at = q
	o.append(null)
	return o

## Where the line of openings from it on that side comes to an end.
static func _end(p: Build.Piece, side: float, run: Array) -> Vector3:
	var last: Build.Piece = p if run.size() < 2 else run[-2]
	var E := Joinery.ends(last)
	if last == p: return E[0 if side < 0.0 else 1]
	return E[0] if Timbers._flat(E[0], p.at) > Timbers._flat(E[1], p.at) else E[1]

## The walls and openings that have an end at that place and do not go on in its own line, and to which side of itself each goes from there.
static func _corner(p: Build.Piece, at: Vector3) -> Array:
	var o := []
	for q in Build.near(at.x, at.z, 3.4):
		if q == p or q.K.fam != "W" or absf(q.y - p.y) > 0.05 or absf(sin(q.a - p.a)) < 0.05: continue
		var E := Joinery.ends(q)
		for i in 2: if Timbers._flat(E[i], at) < Timbers.NEAR: o.append([q, 1.0 if i == 0 else -1.0])
	return o

## What stands round it, nearest first: in its line on both sides past other openings; if nothing does, round the corners where that line ends, past the openings there too; if nothing does there either, over it and under it.
static func round_(p: Build.Piece) -> Array[String]:
	var o: Array[String] = []
	var runs := [_run(p, -1.0), _run(p, 1.0)]
	for L: Array in runs: if L[-1] != null and _lends(L[-1]) != "": o.append(_lends(L[-1]))
	if o: return o
	for i in 2:
		if runs[i][-1] != null: continue
		for q: Array in _corner(p, _end(p, [-1.0, 1.0][i], runs[i])):
			var w: Build.Piece = _run(q[0], q[1])[-1] if knows(q[0].k) else q[0]
			if w != null and _lends(w) != "": o.append(_lends(w))
	if o: return o
	for q in Build.near(p.x, p.z, 3.4): if q != p and q.K.fam == "W" and absf(sin(q.a - p.a)) < 0.05 and Timbers._flat(q.at, p.at) < 0.01 and _lends(q) != "" and (absf(q.y + q.K.s[2].y - p.y) < 0.12 or absf(p.y + Build.WALL - q.y) < 0.12): o.append(_lends(q))
	return o

## What it is set in: the kind and the look of its wall, "" boards of its own.
static func skin(p: Build.Piece) -> String:
	var L := round_(p)
	var to := ""
	var want := p.v / 10 if p.v > 0 else 0
	if want > 0 and want < TAKEN.size():
		to = TAKEN[want]
		for q in L: if q.get_slice(".", 0) == to: return _fits(p, q)
		return _fits(p, to if to in ["wall", "stone", "lime"] else to + ".0")
	for q in L:
		if to == "": to = q
		elif to.get_slice(".", 0) != q.get_slice(".", 0): return _fits(p, "wall")
	return _fits(p, to)

static func _fits(p: Build.Piece, to: String) -> String:
	if p.out and to in ["stone", "lime"]: to = ""      # what is pushed out of a wall of stone is of boards
	if to == "daub.2" and p.k == "door": return "daub.1"      # the bare patch would lie in the doorway
	if to == "wall" or to == "": return "wall.0" if p.k == "window" and look(p.v) == HATCH else ""
	return to

## The kinds he can choose among with the wheel there: what stands round it, if it is more than one kind, or another than its place gives it.
static func choices(p: Build.Piece) -> Array[int]:
	if p.k == "gate": return Gate.choices(p)
	var L := {}
	for q in round_(p):
		L[TAKEN.find(q.get_slice(".", 0))] = true
	var o: Array[int] = []
	if L.size() < 2: return o
	for i: int in L.keys(): if i > 0 and TAKEN[i] != "wall": o.append(i)      # boards are what it is of itself between two kinds
	o.sort()
	return o

# ---------------------------------------------------------------- its body

## The kind of piece it then is: as thick as its wall, and with the hole where it is; under a slope no higher than that leaves it (c).
static func kind(k: String, v: int, to: String, c: Fit.Cut = null) -> Build.Kind:
	if c != null:
		var whole := kind(k, v, to)
		var K1: Build.Kind = Build.KIND[k]
		if whole == K1: return Fit.kind(k, c)
		var of := "%s %d %s %s" % [k, look(v), to, c.row()]
		if not _kinds.has(of): _kinds[of] = Fit.cut_of(whole, c)
		return _kinds[of]
	var K0: Build.Kind = Build.KIND[k]
	var key := "%s %d %s" % [k, look(v), to]
	if _kinds.has(key): return _kinds[key]
	var stone := to in ["stone", "lime"]
	var like_: Build.Kind = Build.KIND["stoneT" if stone else to.get_slice(".", 0)] if to != "" else K0
	var hatch := k == "window" and look(v) == HATCH
	if to == "" and not hatch: return K0
	var K := Build.Kind.new()
	for q in K0.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, K0.get(q.name))
	var thick: float = like_.box_half[0].z
	K.w = []
	for w: Array in K0.w:
		var one := w.duplicate()
		one[4] = maxf(one[4], like_.w[0][4])
		if k == "door":      # a thick wall's end is round, as wide as it is thick, and no farther into the doorway than the jamb one sees: he was held in every door of stone he did not come straight through
			var more: float = one[4] - w[4]
			if one[0] < -0.9 and one[1] < 0.0: one[1] -= more
			elif one[1] > 0.9 and one[0] > 0.0: one[0] += more
		K.w.append(one)
	if k == "window":
		var H: Rect2 = CLEAR["slit" if hatch and stone else "stone" if stone else "hatch" if hatch else "window"]
		K.box_inv = []
		K.box_half = PackedVector3Array()
		for b: Rect2 in [Rect2(-1, 0, 2, H.position.y), Rect2(-1, H.end.y, 2, Build.WALL - H.end.y), Rect2(-1, H.position.y, H.position.x + 1, H.size.y), Rect2(H.end.x, H.position.y, 1 - H.end.x, H.size.y)]:
			K.box_inv.append(Transform3D(Basis.IDENTITY, Vector3(b.get_center().x, b.get_center().y, 0)).affine_inverse())
			K.box_half.append(Vector3(b.size.x / 2.0, b.size.y / 2.0, thick))
	else:
		K.box_half = K0.box_half.duplicate()
		for i in K.box_half.size(): K.box_half[i].z = maxf(K.box_half[i].z, thick)
	_kinds[key] = K
	return K

## Sees what it is to be set in. True: it is another than it was.
static func settle(p: Build.Piece) -> bool:
	if p.k == "gate": return Gate.settle(p)
	var to := skin(p)
	var K := kind(p.k, p.v, to, p.K0.cut)
	if to == p.skin and K == p.K0: return false
	p.skin = to
	p.K0 = K
	return true

## A wall is laid or gone: the openings that see it (round_) and are set in another wall now than they were.
static func touched(p: Build.Piece) -> Array[Build.Piece]:
	var o: Array[Build.Piece] = []
	var L := {}
	if p.K.fam == "W": for s: float in [-1.0, 1.0]:
		var run := _run(p, s)
		for q: Build.Piece in run: if q != null and knows(q.k): L[q] = true
		for at: Vector3 in [Joinery.ends(p)[0 if s < 0.0 else 1], _end(p, s, run)]: for q: Array in _corner(p, at):
			if not knows(q[0].k): continue
			L[q[0]] = true
			for r: Build.Piece in _run(q[0], q[1]): if r != null and knows(r.k): L[r] = true
	for q in Build.near(p.x, p.z, 4.4): if q != p and (q.k == "gate" or q.k in KINDS and p.K.fam == "W"): L[q] = true      # a gate's head comes down for whatever is laid on it
	for q: Build.Piece in L: if settle(q): o.append(q)
	return o

# ---------------------------------------------------------------- how it is drawn

## By itself, for the board and for what falls.
static func by_itself(k: String, v: int) -> ArrayMesh:
	if k == "gate": return Gate.shape("", look(v))
	if k == "window" and look(v) == HATCH: return Joinery.shape("wall", 0, null, Joinery.OWN, Joinery.OWN, "window.2.wall.0")
	return Joinery.shape(k, look(v))

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if p.k == "gate": return Gate.mesh_of(p)
	if p.skin == "": return Joinery.shape(p.k, look(p.v), p.K.cut, p.ends.x, p.ends.y)
	var name_ := "%s.%d.%s" % [p.k, look(p.v), p.skin]
	return Joinery.shape(p.skin.get_slice(".", 0), int(p.skin.get_slice(".", 1)), p.K.cut, p.ends.x, p.ends.y, name_)

static func in_stone(p: Build.Piece) -> ArrayMesh:
	if p.k == "gate": return Gate.mesh_of(p)
	var v := look(p.v)
	var hatch := p.k == "window" and v == HATCH
	var more := []
	if p.k == "window" and not hatch:      # its shutters, narrower, on the face of the wall
		var K := _shutters(v)
		for s: float in [-1.0, 1.0]: more.append(["%d%d" % [v, int(s)], K[0], K[1 if s < 0.0 else 2], Transform3D(Basis.from_scale(Vector3(0.86, 1, 1)), Vector3(s * -0.09, 0.03, 0.180))])
	return Masonry.shape("masonry.slit" if hatch else "masonry.%s%d" % [p.k, v], p.skin == "lime", null, p.ends.x & ~Masonry.CAP, p.ends.y, Masonry.turned(p), more)

static var _leaves := {}
## The shutters out of the window's own shape: [its lists, the parts of the left one, those of the right].
static func _shutters(v: int) -> Array:
	if _leaves.has(v): return _leaves[v]
	var name_ := "joined.window.%d" % v
	var src := Shades.mesh(name_)
	var P := Joinery.parts(src, name_)
	var l := []
	var r := []
	for i in P.size() / 10:
		if int(P[i * 10 + 2]) != Joinery.KEEP or P[i * 10 + 8] < 0.0 or P[i * 10 + 6] < 1.205 or P[i * 10 + 7] > 2.0: continue
		if P[i * 10 + 5] < -0.3: l.append(i)
		elif P[i * 10 + 4] > 0.3: r.append(i)
	var a := src.surface_get_arrays(0)
	_leaves[v] = [[a, P, _faces(a, P)], l, r]
	return _leaves[v]

## From which corner of a face to which the parts of a shape go.
static func _faces(a: Array, P: PackedFloat32Array) -> PackedInt32Array:
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var o := PackedInt32Array()
	var t := 0
	for i in P.size() / 10:
		var from := t
		while t < I.size() and I[t] < P[i * 10 + 1]: t += 3
		o.append_array([from, t])
	return o

## A wall with the hole of a window or a door in it and the frame set in: the wall's own shape cut open, and the timbers, the shutters, the hatch put to it. The parts keep their roles, so that it is laid out as the wall is (joinery.gd). name_: "window.0.daub.1".
static func source(name_: String) -> ArrayMesh:
	if _made.has(name_): return _made[name_]
	var k := name_.get_slice(".", 0)
	var v := int(name_.get_slice(".", 1))
	var wall := name_.get_slice(".", 2)
	var from := "joined.%s.%s" % [wall, name_.get_slice(".", 3)]
	var hatch := k == "window" and v == HATCH
	var src := Shades.mesh(from)
	var P := Joinery.parts(src, from)
	var a := src.surface_get_arrays(0)
	var lay := Joinery._lay_out(wall, from, src, Vector4(-1, 1, -1, 1), 1.0, Joinery.OWN, Joinery.OWN)
	var H: Rect2 = HOLE["hatch" if hatch else k]
	var F := _faces(a, P)
	var o := [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array(), PackedFloat32Array()]
	var most := 0.05
	for i in P.size() / 10:
		var q := P.slice(i * 10, i * 10 + 10)
		var s := lay[i * 3].x      # the hole as the part was made: some are drawn out a little when they are laid
		var h := H if s < 0.01 else Rect2((H.position.x - lay[i * 3 + 1].x) / s, H.position.y, H.size.x / s, H.size.y)
		var meets := q[4] < h.end.x and q[5] > h.position.x and q[6] < h.end.y and q[7] > h.position.y
		if meets and h.has_point(Vector2((q[4] + q[5]) / 2.0, (q[6] + q[7]) / 2.0)) and (q[5] - q[4] < 0.30 and q[7] - q[6] < 0.30): continue      # a peg, a wheel of the band
		if meets and q[2] != Joinery.POST: most = maxf(most, minf(q[9], 0.30))
		_take(o, a, F[i * 2], F[i * 2 + 1], q, h if meets else Rect2())
	# the frame, as deep as the wall is thick
	var deep := maxf(1.0, (most + 0.02) / 0.10)
	if hatch:
		var K := Masonry._lists("masonry.hatch")
		_put(o, K, 0, Transform3D(Basis.from_scale(Vector3(1, 1, deep)), Vector3.ZERO))
	else:
		var own := "joined.%s.%d" % [k, v]
		var W := Shades.mesh(own)
		var K := [W.surface_get_arrays(0), Joinery.parts(W, own), null]
		K[2] = _faces(K[0], K[1])
		for i in K[1].size() / 10:
			var q: PackedFloat32Array = K[1].slice(i * 10, i * 10 + 10)
			if q[2] != Joinery.KEEP or q[5] - q[4] > 1.5 or q[9] < 0.05 and q[8] > -0.05 or q[7] < 0.2 and q[7] > 0.1: continue      # its sill, its plate and its boards are the wall's
			var out := (deep - 1.0) * (q[8] if q[8] > 0.0 else -q[9])
			var flat := q[8] > 0.085 or q[9] < -0.085      # what lies on the frame's face goes out with it, the frame grows
			_put(o, K, i, Transform3D(Basis.IDENTITY, Vector3(0, 0, out * signf(q[8]))) if flat else Transform3D(Basis.from_scale(Vector3(1, 1, deep)), Vector3.ZERO))
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = o[0]
	b[Mesh.ARRAY_NORMAL] = o[1]
	b[Mesh.ARRAY_CUSTOM0] = o[2]
	b[Mesh.ARRAY_INDEX] = o[3]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, Data.COLOUR)
	m.set_meta("parts", o[4])
	_made[name_] = m
	return m

static func _put(o: Array, K: Array, i: int, X: Transform3D) -> void:
	var from: int = o[0].size()
	Masonry._add(o, K, false, i, X)
	var q: PackedFloat32Array = K[1].slice(i * 10, i * 10 + 10)
	o[4].append_array([from, o[0].size(), Joinery.KEEP, 0, q[4], q[5], q[6], q[7], q[8], q[9]])

## One part of the wall, with the hole cut out of its faces.
static func _take(o: Array, a: Array, f0: int, f1: int, q: PackedFloat32Array, H: Rect2) -> void:
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var from: int = o[0].size()
	var v0 := int(q[0])
	var v1 := int(q[1])
	o[0].append_array(V.slice(v0, v1))
	o[1].append_array(N.slice(v0, v1))
	o[2].append_array(C.slice(v0 * 4, v1 * 4))
	var idx := I.slice(f0, f1)
	var by := from - v0
	if H.size.x == 0.0:
		for j in idx.size(): idx[j] += by
		o[3].append_array(idx)
	else:
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var A := V[idx[t]]
			var B := V[idx[t + 1]]
			var D := V[idx[t + 2]]
			if maxf(A.x, maxf(B.x, D.x)) <= H.position.x or minf(A.x, minf(B.x, D.x)) >= H.end.x or maxf(A.y, maxf(B.y, D.y)) <= H.position.y or minf(A.y, minf(B.y, D.y)) >= H.end.y:
				keep.append_array([idx[t] + by, idx[t + 1] + by, idx[t + 2] + by])
				continue
			var left := [[A, N[idx[t]], _hue(C, idx[t])], [B, N[idx[t + 1]], _hue(C, idx[t + 1])], [D, N[idx[t + 2]], _hue(C, idx[t + 2])]]      # what is yet to be asked of it: a side of the hole at a time
			for side in 4:
				var parts_ := _split(left, side, H)
				_fan(o, keep, parts_[0])
				left = parts_[1]
				if left.size() < 3: break
		o[3].append_array(keep)
	o[4].append_array([from, o[0].size(), q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9]])

static func _hue(C: PackedByteArray, i: int) -> Color: return Color8(C[i * 4], C[i * 4 + 1], C[i * 4 + 2], C[i * 4 + 3])

## How far past one side of the hole a corner lies: over nought it is outside.
static func _past(p: Vector3, side: int, H: Rect2) -> float: return [H.position.x - p.x, p.x - H.end.x, H.position.y - p.y, p.y - H.end.y][side]

static func _split(L: Array, side: int, H: Rect2) -> Array:
	var out := []
	var rest := []
	for i in L.size():
		var p: Array = L[i]
		var q: Array = L[(i + 1) % L.size()]
		var a := _past(p[0], side, H)
		var b := _past(q[0], side, H)
		if a >= 0.0: out.append(p)
		if a <= 0.0: rest.append(p)
		if a * b < 0.0:
			var u := a / (a - b)
			var m := [p[0].lerp(q[0], u), (p[1] as Vector3).lerp(q[1], u).normalized(), (p[2] as Color).lerp(q[2], u)]
			out.append(m)
			rest.append(m)
	return [out, rest]

static func _fan(o: Array, keep: PackedInt32Array, L: Array) -> void:
	if L.size() < 3: return
	var n: int = o[0].size()
	for p: Array in L:
		o[0].append(p[0])
		o[1].append(p[1])
		var c: Color = p[2]
		o[2].append_array([c.r8, c.g8, c.b8, c.a8])
	for i in range(1, L.size() - 1): keep.append_array([n, n + i, n + i + 1])
