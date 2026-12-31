class_name Skirts
## What covers the legs under a floor (Robin, 2026-12-30: "Would be nice if there was some building pieces that fit well as wall panel for when you build those floors with legs. I like to cover up those legs on some
## builds"): a panel that hangs from the edge of a floor and goes down to the ground by itself, however uneven that is, and the same of dry stone.
## It lies in the line of the floor's edge, between the posts there, its outer side a little within the wall that may stand over it. Nothing of it is cut to the ground: it goes on down into it, and the ground hides
## its foot. It hangs on the floor whose edge it is and comes down with it; nothing is held by it, and nothing takes hold of its corners.
## The shapes are tools/sculpt/skirts.py's, each 5.6 m deep in many parts, packed from the top down (tools/art/skirts.gd): laid out here for the width and the depth there is.

const KINDS := ["skirt", "skirtS"]
const HOSTS := ["floor", "floorP", "floorS", "floorBig", "floorE", "pier", "yardP"]      ## it hangs from these
const LETTER := ["A", "B", "C", "D"]                                    ## boards on end, lying slabs, wattle, crossed laths: a piece's v says which
const TOP := 0.045                ## so far under the floor's own top it begins
const INTO := 0.18                ## and so far it goes into the ground,
const STEP := 0.25                ## by whole steps, so that few shapes are laid out
const LEAST := 0.10               ## a floor no higher than a hand's breadth has nothing under it to cover
const MOST := 5.35                ## the deepest there is
const WATER := 1.0                ## in water it goes down so far, if the bottom is not nearer
const POST := 0.065               ## half of the post at each end of a panel of wood
const FACE := 0.28                ## half as thick as the stone is
const BLOCKS := 0.5               ## over a floor so high he steps (Build.bars); from there on it stops him
const KEPT := 160
enum {FILL, LONG, HEAD, RAIL, LEFT, RIGHT, STONE, CORE}                 ## what a part is (tools/sculpt/skirts.py)
## How it ends on either side. OWN: with a post of its own, or its stones between the next one's; BARE: at the post of the next in line; SIDE: up against the post of the one round the corner;
## FREE: the stone ends there, even; FIRST, SECOND: two of stone meet at a corner, and every other course goes on round it, now of the one and now of the other.
enum {OWN, BARE, SIDE, FREE, FIRST, SECOND}

static var _made := {}
static var _lists := {}           ## a shape's own corners and lists, asked of the card once
static var _kinds := {}

static func knows(k: String) -> bool: return k in KINDS
static func stone(k: String) -> bool: return k == "skirtS"

# ---------------------------------------------------------------- where it can hang

## An edge of a floor: its middle, the turn at which one looks out from it, how far it goes to both sides.
class Rim:
	var q: Build.Piece
	var at := Vector3.ZERO
	var a := 0.0
	var half := 1.0
	var way := Vector3.ZERO       ## along it, to the right of one who looks at it from outside
	var out := Vector3.ZERO

static func edges(q: Build.Piece) -> Array[Rim]:
	var lo := q.K.s[0]
	var hi := q.K.s[0]
	for i in 4:
		lo = lo.min(q.K.s[i])
		hi = hi.max(q.K.s[i])
	var mid := (lo + hi) / 2.0
	var o: Array[Rim] = []
	for i in 4:
		var e := Rim.new()
		e.q = q
		e.a = wrapf(q.a + i * PI / 2.0, -PI, PI)
		e.at = q.X * [Vector3(mid.x, 0, hi.z), Vector3(hi.x, 0, mid.z), Vector3(mid.x, 0, lo.z), Vector3(lo.x, 0, mid.z)][i]
		e.half = (hi.x - lo.x if i % 2 == 0 else hi.z - lo.z) / 2.0
		e.way = Vector3(cos(e.a), 0, -sin(e.a))
		e.out = Vector3(sin(e.a), 0, cos(e.a))
		o.append(e)
	return o

## What of an edge is open: no other floor goes on from it there, and (unless all of it is asked for) no panel hangs there yet. From, to along it.
static func open(e: Rim, R: Array[Build.Piece], all := false) -> Array[Vector2]:
	var o: Array[Vector2] = [Vector2(-e.half, e.half)]
	for q in R:
		if q == e.q: continue
		var floor_ := q.K.fam in ["F", "f"]
		if not floor_ and (all or q.K.fam != "U") or absf(q.y - e.at.y) > (0.15 if floor_ else 0.06): continue
		if absf(q.x - e.at.x) > 2.8 or absf(q.z - e.at.z) > 2.8: continue
		var u := Vector2(1e9, -1e9)
		var v := Vector2(1e9, -1e9)
		for s in q.K.s.slice(0, 4) if floor_ else q.K.s:
			var w := q.X * s - e.at
			u = Vector2(minf(u.x, w.dot(e.way)), maxf(u.y, w.dot(e.way)))
			v = Vector2(minf(v.x, w.dot(e.out)), maxf(v.y, w.dot(e.out)))
		if floor_ and (v.x > 0.12 or v.y < 0.15) or not floor_ and (absf(v.x) > 0.06 or absf(v.y) > 0.06 or cos(q.a - e.a) < 0.9): continue
		var left: Array[Vector2] = []
		for i in o:
			if u.y <= i.x + 0.04 or u.x >= i.y - 0.04:
				left.append(i)
				continue
			if u.x - i.x > Fit.LEAST: left.append(Vector2(i.x, u.x))
			if i.y - u.y > Fit.LEAST: left.append(Vector2(u.y, i.y))
		o = left
	return o

## A panel hangs on a floor if its line is one of the floor's edges, with the floor on its inner side.
static func hangs(u: Build.Piece, q: Build.Piece) -> bool:
	if not q.k in HOSTS or absf(q.y - u.y) > 0.06: return false
	var mid := (u.K.s[0] + u.K.s[1]) / 2.0
	return _in(q, u.X * (mid - Vector3(0, 0, 0.12))) and not _in(q, u.X * (mid + Vector3(0, 0, 0.12)))

static func _in(q: Build.Piece, w: Vector3) -> bool:
	var l := q.inv * w
	return absf(l.x - q.K.ox) < q.K.dx and l.z > minf(q.K.dz0, q.K.dz1) and l.z < maxf(q.K.dz0, q.K.dz1)

## How far down it is to what is under a panel: at the highest place along it and at the lowest. The ground, a floor of his own farther down, and in water no farther than it goes.
static func gap(X: Transform3D, x0: float, x1: float, thick: float) -> Vector2:
	var o := Vector2(1e9, -1e9)
	for i in 9:
		var x := lerpf(x0 - 0.05, x1 + 0.05, i / 8.0)
		var under := Build.deck((X * Vector3(x, 0, 0)).x, (X * Vector3(x, 0, 0)).z, X.origin.y - 1.0)
		for z: float in [0.0, thick]:
			var w := X * Vector3(x, 0, z)
			var g := maxf(Build.ground_at(w.x, w.z), under)
			var water: Variant = Land.fresh(w.x, w.z)
			g = maxf(g, (water if water != null else 0.0) - WATER)
			o = Vector2(minf(o.x, X.origin.y - g), maxf(o.y, X.origin.y - g))
	return o

## A panel, laid or not, finds how deep it goes; and its body is as large.
static func settle(p: Build.Piece) -> void:
	var g := gap(p.X, p.K.s[0].x, p.K.s[1].x, 0.25 if stone(p.k) else 0.06)
	p.deep = PackedFloat32Array([clampf(ceilf((g.y + INTO) / STEP) * STEP, STEP, 5.5), g.x, g.y])
	p.K = kind(p.k, p.K.cut, p.deep[0])
	Build._fit_boxes(p)

static func kind(k: String, c: Fit.Cut, deep: float) -> Build.Kind:
	var key := "%s %s %.2f" % [k, c.row() if c else "", deep]
	if _kinds.has(key): return _kinds[key]
	var O: Build.Kind = Build.KIND[k] if c == null else Fit.kind(k, c)
	var K := Build.Kind.new()
	for q in O.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, O.get(q.name))
	var x0 := K.s[0].x
	var x1 := K.s[1].x
	K.box_inv = []
	K.box_half = PackedVector3Array()
	Fit._box(K, Vector3((x0 + x1) / 2.0, -(deep + TOP) / 2.0, 0.0 if stone(k) else 0.035), Vector3((x1 - x0) / 2.0, (deep - TOP) / 2.0, 0.25 if stone(k) else 0.05))
	K.r = Vector2(maxf(-x0, x1) + 0.3, deep).length()
	_kinds[key] = K
	return K

# ---------------------------------------------------------------- where he means

## The open edge that lies nearest his look: how far from it the look passes the upright field under the floor there, down to the ground. From outside, from under the floor, or down over the edge from on top.
static func aim(K: Build.Kind, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, was: Snap.Ghost) -> Snap.Ghost:
	if Points.pick >= 0: return _by_hand(K, Points.aim(K, at, o, d, him, 0.0), a if a != null else 0.0)
	var chest := him + Vector3.UP
	var best: Snap.Ghost = null
	var full: Snap.Ghost = null          # one that is covered already
	var near_full := Snap.SIDES
	var m := Snap.SIDES
	var from := maxf(0.0, (chest - o).dot(d))
	var mid := o + d * (from + minf(at.t + 2.0, from + Snap.REACH)) / 2.0
	var R := Build.near(mid.x, mid.z, absf(minf(at.t + 2.0, from + Snap.REACH) - from) / 2.0 + 3.0)
	for q in R:
		if not q.k in HOSTS: continue
		var some: Array[Build.Piece] = []
		for e in edges(q):
			if e.at.distance_to(chest) > Snap.REACH + 2.0: continue
			# no part of an edge is nearer his look than the whole of it: most need no closer look
			if _off(at, o, d, e.at, e, e.half, e.at.y - maxf(Build.ground_at(e.at.x, e.at.z), e.at.y - MOST) + 1.0) - 0.12 >= maxf(m, near_full): continue
			if some.is_empty(): some = Build.near(q.x, q.z, 3.2)
			var free := open(e, some)
			for i in open(e, some, true):
				var c := e.at + e.way * (i.x + i.y) / 2.0
				var half := (i.y - i.x) / 2.0
				var deep := c.y - maxf(Build.ground_at(c.x, c.z), c.y - MOST)
				var off := _off(at, o, d, c, e, half, deep)
				if off < near_full and not free.has(i):
					near_full = off
					full = _ghost(K, c, e.a, half)
			for i in free:
				var c := e.at + e.way * (i.x + i.y) / 2.0
				var half := (i.y - i.x) / 2.0
				var off := _off(at, o, d, c, e, half, c.y - maxf(Build.ground_at(c.x, c.z), c.y - MOST))
				if was != null and was.held and was.at().distance_squared_to(c) < 0.0025 and cos(was.a - e.a) > 0.9: off -= 0.12
				if off >= m: continue
				var g := gap(Transform3D(Basis(Vector3.UP, e.a), c), -half, half, 0.06)
				if g.y < LEAST: continue
				m = off
				best = _ghost(K, c, e.a, half)
				best.h = 0.0 if g.y > MOST else maxf(1.0, q.h - K.loss)
				best.e = maxf(0.0, off)
	if full != null and (best == null or near_full < 0.25 and near_full < m - 0.3):
		full.taken = true
		return full
	if best != null: return best
	return Snap._ghost(K.k, Vector3(at.x, at.y + (1.0 if at.ground else 0.0), at.z), atan2(him.x - at.x, him.z - at.z), 0.0)

static func _ghost(K: Build.Kind, c: Vector3, a: float, half: float) -> Snap.Ghost:
	var g := Snap._ghost(K.k, c, a, 0.0)
	g.held = true
	if half < 0.98:
		g.cut = Fit.Cut.new()
		g.cut.x0 = snappedf(-half, 0.001)
		g.cut.x1 = snappedf(half, 0.001)
	return g

static func _off(at: Snap.Sight, o: Vector3, d: Vector3, c: Vector3, e: Rim, half: float, deep: float) -> float:
	var v := c - o
	var n := d.dot(e.out)
	var on := Vector3(at.x, at.y, at.z)
	var u := clampf((on - c).dot(e.way), -half, half)
	# from on top, or from within: how near the edge itself is what he looks at
	var by := (on - c - e.way * u).length() * 0.8 + 0.30
	if n > -0.04: return by + (0.0 if at.p != null and at.y > c.y - 0.3 else 0.35)
	var t := v.dot(e.out) / n
	if t < 0.4: return by + 0.5
	var w := o + d * t - c
	var aside := maxf(0.0, absf(w.dot(e.way)) - half)
	var over := maxf(w.y, maxf(0.0, -w.y - deep))
	var m := Vector2(aside, over).length() + t * 0.01
	if t > at.t + 0.5 and at.p != null: m += (t - at.t - 0.5) * 0.55      # behind what he looks at
	return minf(m, by)

## Held by one of its points (Q): that point stands at a point of a floor, and the panel covers what it then reaches of the edge there. So one covers half of an edge, or leaves room for a way in.
static func _by_hand(K: Build.Kind, g: Snap.Ghost, turned: float) -> Snap.Ghost:
	if not g.held: 
		g.h = 0.0
		return g
	var w: Vector3 = Points.goes
	var x := Points.of(K)[Points.pick].x
	var best := 9.0
	var o := Snap._ghost(K.k, g.at(), g.a, 0.0)
	for q in Build.near(w.x, w.z, 2.4):
		if not q.k in HOSTS or absf(q.y - w.y) > 0.06: continue
		for e in edges(q):
			var l := w - e.at
			if absf(l.dot(e.out)) > 0.06 or absf(l.dot(e.way)) > e.half + 0.06: continue
			var from := l.dot(e.way) - x
			for i in open(e, Build.near(q.x, q.z, 3.2)):
				var x0 := maxf(i.x - from, -1.0)
				var x1 := minf(i.y - from, 1.0)
				if x1 - x0 < Fit.LEAST: continue
				var off := 1.0 - cos(e.a - turned) + (2.0 - x1 + x0) * 0.2
				if off >= best: continue
				best = off
				o = Snap._ghost(K.k, w - e.way * x, e.a, 0.0)
				if x0 > -0.98 or x1 < 0.98:
					o.cut = Fit.Cut.new()
					o.cut.x0 = snappedf(x0, 0.001) if x0 > -0.98 else -9.0
					o.cut.x1 = snappedf(x1, 0.001) if x1 < 0.98 else 9.0
				var under := gap(Transform3D(Basis(Vector3.UP, e.a), o.at()), x0, x1, 0.06)
				o.h = 0.0 if under.y > MOST or under.y < LEAST else maxf(1.0, q.h - K.loss)
	o.held = best < 9.0
	o.e = g.e
	return o

## Why it cannot hang there.
static func why(g: Snap.Ghost) -> String:
	if not g.taken: return Why.say("far") if g.held else Why.say("needs", "edge")
	var on: Build.Piece = null
	for q in Build.near(g.x, g.z, 2.4): if q.K.fam == "U" and cos(q.a - g.a) > 0.9 and (on == null or q.at.distance_squared_to(g.at()) < on.at.distance_squared_to(g.at())): on = q
	return Why.say("same", "", [on] if on != null else [])

# ---------------------------------------------------------------- what stops him

## The walls it is: [from x, to x, their foot, their top]. None under a floor he steps up on; lower behind a stair, so that he comes up it.
static func walls(p: Build.Piece) -> Array:
	if p.deep.is_empty() or p.deep[2] < BLOCKS: return []
	var x0 := p.K.s[0].x
	var x1 := p.K.s[1].x
	var L := [[x0, x1, -p.deep[0], -0.20]]
	for q in Build.near(p.x, p.z, 3.2):
		if q.K.fam != "S": continue
		var w := p.inv * (q.X * ((q.K.s[2] + q.K.s[3]) / 2.0))
		if absf(w.y) > 0.3 or absf(w.z) > 0.5: continue
		var next := []
		for i: Array in L:
			var a := maxf(i[0], w.x - 0.95)
			var b := minf(i[1], w.x + 0.95)
			if b <= a:
				next.append(i)
				continue
			if a > i[0]: next.append([i[0], a, i[2], i[3]])
			if b < i[1]: next.append([b, i[1], i[2], i[3]])
			next.append([a, b, i[2], minf(i[3], -0.70)])
		L = next
	return L.filter(func(i: Array) -> bool: return i[3] > i[2] + 0.05)

## A stair comes straight up to an edge that is covered, from outside: not along it, not through it, not behind it.
static func for_a_stair(f: Build.Piece, R: Array[Build.Piece]) -> float:
	var good := 0.0
	for q in R:
		if q.K.fam != "U": continue
		var top := q.inv * (f.X * ((f.K.s[2] + f.K.s[3]) / 2.0))
		var foot := q.inv * (f.X * ((f.K.s[0] + f.K.s[1]) / 2.0))
		if absf(top.y) > 0.1: continue
		if absf(top.z) < 0.1 and absf(top.x) < 1.0:
			if foot.z < 0.0: return 0.6
			good -= 0.35
		elif top.z * foot.z < 0.0 and absf(lerpf(top.x, foot.x, top.z / (top.z - foot.z))) < 1.3: return 0.6
		elif absf(top.z - foot.z) < 0.3 and absf(top.z) < 0.8 and minf(absf(top.x), absf(foot.x)) < 1.3: return 0.6
	return maxf(good, -0.35)

# ---------------------------------------------------------------- where two of them meet

static func meets(p: Build.Piece, R: Array[Build.Piece]) -> Vector2i:
	var o := Vector2i(FREE, FREE) if stone(p.k) else Vector2i(OWN, OWN)
	for i in 2:
		var at := p.X * p.K.s[i]
		for q in R:
			if q == p or q.K.fam != "U" or stone(q.k) != stone(p.k) or absf(q.y - p.y) > 0.06: continue
			if minf(Timbers._flat(q.X * q.K.s[0], at), Timbers._flat(q.X * q.K.s[1], at)) > Timbers.NEAR: continue
			var line := cos(q.a - p.a) > 0.95
			if not stone(p.k):
				if q.id < p.id: o[i] = BARE if line else SIDE
			elif line: o[i] = OWN
			elif o[i] == FREE:
				var in_ := (q.X * ((q.K.s[0] + q.K.s[1]) / 2.0) - at).dot(p.X.basis.z) < 0.0      # the house's own corner; where the house goes round one, they run into each other
				o[i] = (FIRST if p.id < q.id else SECOND) if in_ else OWN
	return o

# ---------------------------------------------------------------- laid out

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if p.deep.is_empty(): settle(p)
	return mesh(p.k, p.v, _no(p.at), p.K.s[0].x, p.K.s[1].x, p.deep[0], p.ends.x, p.ends.y)

## Which of the two: no two side by side alike.
static func _no(at: Vector3) -> int: return posmod(floori(at.x / 2.0 + 0.01) + floori(at.z / 2.0 + 0.01), 2)

## The piece by itself, for the board.
static func shape(k: String, v := 0) -> ArrayMesh: return mesh(k, v if not stone(k) else 0, v % 2, -1.0, 1.0, 1.25, FREE if stone(k) else OWN, FREE if stone(k) else OWN)

static func names() -> Array:
	var o := []
	for l: String in LETTER + ["S"]: for n in 2: o.append("joined.skirt%s%d" % [l, n])
	return o

static func mesh(k: String, v: int, no: int, x0: float, x1: float, deep: float, l: int, r: int) -> ArrayMesh:
	var name_ := "joined.skirt%s%d" % ["S" if stone(k) else LETTER[clampi(v, 0, 3)], no]
	x0 = snappedf(x0, 0.01)
	x1 = snappedf(x1, 0.01)
	var key := "%s %d %d %d %d %d" % [name_, roundi(x0 * 100.0), roundi(x1 * 100.0), roundi(deep * 100.0), l, r]
	var m: ArrayMesh = _made.get(key)
	if m != null: return m
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	var o := [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()]
	if stone(k):
		_stones(o, name_, x0, x1, deep, l, r, false)
		_stones(o, "joined.skirtS%d" % (1 - no), -x1, -x0, deep, OWN if r != FREE else FREE, OWN if l != FREE else FREE, true)
	else: _wood(o, name_, v, x0, x1, deep, l, r)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	for i in 4: a[[Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX][i]] = o[i]
	m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

## A shape's lists: [corners, normals, colours, faces, parts, how far down each face begins, how many corners up to it].
static func _list(name_: String) -> Array:
	if not _lists.has(name_):
		var m := Shades.mesh(name_)
		var a := m.surface_get_arrays(0)
		_lists[name_] = [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_CUSTOM0], a[Mesh.ARRAY_INDEX], m.get_meta("parts"), m.get_meta("tops"), m.get_meta("upto")]
	return _lists[name_]

## One part of a shape, as deep as is asked, stretched and shifted along x; clip: no farther than from, to, a lath's end moved along the lath (lean).
static func _part(o: Array, S: Array, i: int, deep: float, s: float, off: float, turned := false, clip := Vector2.ZERO, lean := 0.0) -> void:
	var P: PackedFloat32Array = S[4]
	var f0 := int(P[i * 8 + 1])
	var tops: PackedFloat32Array = (S[5] as PackedFloat32Array).slice(f0, int(P[i * 8 + 2]))
	var some := tops.bsearch(deep)
	if some == 0: return
	var from := int(P[i * 8])
	var to: int = from + S[6][f0 + some - 1]
	var X := Transform3D(Basis.from_scale(Vector3(s, 1, 1)), Vector3(off, 0, 0))
	var V: PackedVector3Array = X * (S[0] as PackedVector3Array).slice(from, to)
	var N: PackedVector3Array = (S[1] as PackedVector3Array).slice(from, to)
	if clip != Vector2.ZERO:
		for j in V.size():
			var x := clampf(V[j].x, clip.x, clip.y)
			if x != V[j].x: V[j] = Vector3(x, V[j].y + (x - V[j].x) * lean, V[j].z)
	if turned:
		V = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * V
		N = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * N
	var n: int = o[0].size() - from
	o[0].append_array(V)
	o[1].append_array(N)
	o[2].append_array((S[2] as PackedByteArray).slice(from * 4, to * 4))
	var I: PackedInt32Array = (S[3] as PackedInt32Array).slice(f0 * 3, (f0 + some) * 3)
	for j in I.size(): I[j] += n
	o[3].append_array(I)

static func _wood(o: Array, name_: String, v: int, x0: float, x1: float, deep: float, l: int, r: int) -> void:
	var S := _list(name_)
	var P: PackedFloat32Array = S[4]
	var w := x1 - x0
	var mid := (x0 + x1) / 2.0
	var full := w > 1.97
	# whole boards and whole stakes, as many as there is room for
	var n := 0
	for i in P.size() / 8: if int(P[i * 8 + 3]) == FILL: n += 1
	var some := clampi(roundi(n * w / 2.0), 1, maxi(1, n))
	var s := 1.0
	var off := 0.0
	if not full:
		if v == 2:
			s = w / (some * 2.0 / 7.0)
			off = x0 + s
		elif v == 0:
			var to := 1.0
			for i in P.size() / 8: if int(P[i * 8 + 3]) == FILL and int(P[i * 8 + 4]) == some - 1: to = P[i * 8 + 6] - 0.011
			s = (w - 0.11) / (to + 0.945)
			off = x0 + 0.055 + 0.945 * s
		else: off = mid
	var clip := Vector2.ZERO if full else Vector2(x0 + 0.03, x1 - 0.03)
	for i in P.size() / 8:
		var no := int(P[i * 8 + 4])
		match int(P[i * 8 + 3]):
			FILL: if no < some: _part(o, S, i, deep, s, off)
			LONG: _part(o, S, i, deep, s, off, false, clip, 0.0 if v != 3 else 1.0 if no % 2 == 0 else -1.0)
			HEAD, RAIL: _part(o, S, i, deep, w / 2.0, mid)
			LEFT, RIGHT:
				var left := int(P[i * 8 + 3]) == LEFT
				var how := l if left else r
				if how == BARE: continue
				var end := x0 if left else x1
				var side := -1.0 if left else 1.0
				if how == OWN: _part(o, S, i, deep, 1.0, end - side)
				else:      # its outer edge comes up against the other's
					var t := (POST + 0.028) / (POST * 2.0)
					_part(o, S, i, deep, t, end + side * (0.028 - POST * t) - side * t)

## One face of dry stone. Every course begins and ends a little before or past the end, the next panel's stones between its own.
static func _stones(o: Array, name_: String, x0: float, x1: float, deep: float, l: int, r: int, back: bool) -> void:
	var S := _list(name_)
	var P: PackedFloat32Array = S[4]
	var tooth := {}
	for i in P.size() / 8: if int(P[i * 8 + 3]) == STONE and int(P[i * 8 + 4]) % 4 == 2: tooth[int(P[i * 8 + 4]) / 4] = P[i * 8 + 6] - 1.0
	for i in P.size() / 8:
		var lo := P[i * 8 + 5]
		var hi := P[i * 8 + 6]
		if int(P[i * 8 + 3]) == CORE:
			var n: int = o[0].size()
			_part(o, S, i, deep, (x1 - x0) / 2.0, (x0 + x1) / 2.0, back)
			for j in range(n, o[0].size()): o[0][j].y = maxf(o[0][j].y, -deep)
			continue
		var band := int(P[i * 8 + 4]) / 4
		var a := lo
		var b := hi
		var first := int(P[i * 8 + 4]) % 4 == 1 if x0 < -0.99 else lo < x0 + 0.10 and hi > x0 + 0.10
		var last := int(P[i * 8 + 4]) % 4 == 2 if x1 > 0.99 else hi > x1 - 0.10 and lo < x1 - 0.10
		if first: a = _end(x0, tooth[band], l, band, -1.0)
		elif x0 > -0.99 and lo < x0 + 0.10: continue
		if last: b = _end(x1, tooth[band], r, band, 1.0)
		elif x1 < 0.99 and hi > x1 - 0.10: continue
		var s := (b - a) / (hi - lo)
		_part(o, S, i, deep, s, a - lo * s, back)

static func _end(x: float, tooth: float, how: int, band: int, side: float) -> float:
	match how:
		FREE: return x + side * 0.10
		FIRST: return x + side * (FACE if band % 2 == 0 else 0.05)
		SECOND: return x + side * (FACE if band % 2 == 1 else 0.05)
	return x + tooth
