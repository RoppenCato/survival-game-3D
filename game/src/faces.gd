class_name Faces
## What stands and hangs on the face of a wall he builds (Robin, 2026-12-30: pieces that go well with the walls and give them depth, but "its important we have it rather "simple" and dont cause too much bloat"): three pieces and no more,
## their looks on the wheel. A prop that leans against a joint of two walls or a corner, from the ground up under a beam's end, as at the longhouses of Trelleborg and Fyrkat; a small roof over a door or a window; and what hangs on a wall.
## Each finds its place by itself where he looks: the prop and the small roof have but one there, what hangs goes by a grid of a quarter of a metre along the wall and up it. It is held by its wall and comes down with it, and holds nothing itself.
## A piece is kept (and saved) on the line of its wall, turned outward; how far out from that line the wall's face is, is found anew whenever something beside it is laid or taken (settle). A wall that is pushed out says so in out().
## The shapes are tools/sculpt/faces.py's; a prop is laid out for the ground there is.
## Since 2026-12-31 the decorations that go on a wall (decor.gd) lie by the same rules: a frame round a door, a box under a window, what climbs up a bare wall, what hangs. Which of them he has in hand is Decor's.

const KINDS := ["prop", "hood", "hung"]
enum {PLAIN, TIED, FORKED}                       ## a prop: alone, with a cross-piece to the wall, with its head grown in two
enum {THATCH, BOARDS, GABLE, TURF}               ## a small roof
enum {SHIELD, ANTLERS, NET, FISH}                ## what hangs
const NAME := ["Round shield", "Antlers", "Net hung to dry", "Fish hung to dry"]
const HOODS := ["Small roof of thatch", "Small roof of boards", "Small gable", "Small roof of turf"]
const COST := [{"wood": 2, "leather": 1}, {"antler": 1, "wood": 1}, {"fiber": 3}, {"fish": 1, "wood": 1}]
const SIZE: Array[Rect2] = [Rect2(-0.44, -0.44, 0.88, 0.94), Rect2(-0.46, -0.30, 0.92, 0.94), Rect2(-0.76, -0.62, 1.52, 1.08), Rect2(-0.70, -0.32, 1.40, 0.62)]      ## how much of the wall it takes, from its middle
const DEEP := [0.13, 0.32, 0.12, 0.18]           ## and how far it stands out
const HOOD := Rect2(-0.86, 1.62, 1.72, 1.0)
const GRID := 0.25
const POST := 0.13                               ## half a round post of the wall's own, with a little room
const EVEN := 0.13                               ## a wall whose face goes in and out more than this under a thing is no place for it: an opening, a post, a beam's end
const HIGH := 2.6                                ## a prop stands against walls at least so high
const HEAD := 2.30                               ## and its head comes up under a beam's end at this height over the wall's foot,
const HEAD_Z := 0.345                            ## so far out
const LEAN := 0.32                               ## so much farther out for each metre down
const THICK := 0.095
const DOWN := 3.4                                ## the farthest it goes down past the foot of its wall
const KEPT := 160
const HOOD_TOP := 2.60                         ## a small roof where it meets the wall; where a pushed wall is lower than that it sits so much lower,
const HOOD_IN := 0.24                            ## and so much over one set back: under the beam on its line
const HOOD_DOWN := [0.24, 0.40]                 ## at most, over a door and over a window
enum {OWN, ARM, BEAM}                            ## what bears down on a prop: a beam's end of its own, the one under the eaves (eaves.gd), the round beam that crosses at the corner

static var _made := {}
static var _kinds := {}
static var _why := ""                            ## why there is no place for it where he looks (why.gd),
static var _who: Array = []                      ## and what is in the way there
static var _by := {}                             ## what was found about walls and places while nothing has been laid or taken
static var _by_for := -1
static var _face := {}                           ## a wall's shape -> how far out its face is, by eighths of a metre

static func knows(k: String) -> bool: return k in KINDS or Decor.how(k) != ""

## How much of the wall it takes, from its own place, and how far it stands out.
static func rect(k: String, v: int) -> Rect2: return SIZE[clampi(v, 0, 3)] if k == "hung" else Decor.rect(k)
static func deep_of(k: String, v: int) -> float: return DEEP[clampi(v, 0, 3)] if k == "hung" else Decor.FORMS[k].get("deep", 0.1)

## What must have a wall behind it: of a pair of antlers only the board they sit on.
static func back(k: String, v: int) -> Rect2: return Rect2(-0.17, -0.28, 0.34, 0.46) if k == "hung" and v == ANTLERS else rect(k, v)

## How far a wall has been pushed out from its line, along its own +z.
static func out(wall: Build.Piece) -> float: return Dress.out(wall)

## The carved boards before a small roof of boards or a small gable (tools/sculpt/faces.py), by where they are in the shape.
static func carved(n: String, at: Vector3) -> bool:
	if n.begins_with("hoodB"): return (2.42 - at.y) * 0.4543 + (at.z - 0.05) * 0.8908 > 0.926
	return at.z > 0.742 or at.z > 0.70 and at.y > 2.56

static func cost(v: int) -> Dictionary: return COST[clampi(v, 0, 3)]

static func name_of(k: String, v: int) -> String: return NAME[clampi(v, 0, 3)] if k == "hung" else HOODS[clampi(v, 0, 3)] if k == "hood" else Build.KIND[k].n

## The look a new one takes: a prop and a small roof as the last laid beside it.
static func which(k: String, R: Array[Build.Piece], but: Build.Piece = null) -> int:
	if not k in ["prop", "hood"]: return 0
	var q: Build.Piece = null
	for p in R: if p != but and p.k == k and (q == null or p.id > q.id): q = p
	return q.v if q != null else 0

# ---------------------------------------------------------------- what it hangs on

static func _way(a: float) -> Vector3: return Vector3(cos(a), 0, -sin(a))
static func _out(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))

## The upper edge of a wall or a gable at a place along it, on its line; body: of what stands there, which is lower where it is pushed out under the eaves.
static func _top(q: Build.Piece, x: float, body := false) -> float:
	var K := q.K if body or q.K0 == null else q.K0
	if K.fam == "G" and K.cut != null: return K.cut.high(x)
	var y: float = (K.s[2].y if K.cut == null else Build.KIND[q.k].s[2].y) if K.fam == "W" else Build.KIND[q.k].s[2].y * (1.0 - x) / 2.0      # (of one cut to a slope that corner may be the low one)
	return y if K.cut == null else minf(y, K.cut.high(x))

static func hangs(p: Build.Piece, q: Build.Piece) -> bool:
	var how := Decor.how(p.k)
	if how == "under": return Decor.under(p, q)
	if q.K.fam != "W" and (q.K.fam != "G" or p.k != "hung" and how != "wall"): return false
	if p.at.distance_squared_to(q.at) > 12.0 or absf(sin(q.a - p.a)) > 0.05: return false
	var l := q.inv * p.at
	if absf(l.z) > 0.08: return false
	if how != "" and how != "wall": return goes(p.k, q) and absf(l.y) < 0.06 and absf(l.x) < 0.06
	match p.k:
		"prop": return absf(l.y) < 0.06 and minf(absf(l.x - q.K.s[0].x), absf(l.x - q.K.s[1].x)) < 0.07 and _top(q, clampf(l.x, q.K.s[0].x, q.K.s[1].x)) > HIGH
		"hood": return q.k in ["door", "window"] and absf(l.y) < 0.06 and absf(l.x) < 0.06
	return l.x > q.K.s[0].x - 0.04 and l.x < q.K.s[1].x + 0.04 and l.y > -0.04 and l.y < _top(q, l.x)

## Whether a decoration that has but one place at a wall goes to this one: a frame round its opening, a box under its window, what climbs where there is none.
static func goes(k: String, q: Build.Piece) -> bool:
	match Decor.how(k):
		"window": return q.k == "window"
		"door": return q.k in ["door", "window"]
		"middle": return q.K.fam == "W" and not q.k in ["door", "window"] and Build.KIND[q.k].s[2].y > HIGH
	return false

## A small roof hangs before this door: its leaf goes in and not out, or it would go through it.
static func over(door: Build.Piece) -> bool:
	for q in door.t: if q.k == "hood" and cos(q.a - door.a) > 0.0: return true
	return false

static func turn_leaf(p: Build.Piece) -> void:
	if p.k != "hood": return
	for q in p.t:
		if not q.K.leaf or Build.of(q) == null: continue
		Build._unsolid(q)
		Build._solid(q)
		Build._pose(q)

# ---------------------------------------------------------------- how it lies there

## The beams' ends under the eaves near by: each as it stands in the world.
static func _arms(R: Array[Build.Piece]) -> Array[Transform3D]:
	var o: Array[Transform3D] = []
	var arm := Shades.mesh("eaveArm")
	for q in R:
		if q.eaves <= 0: continue
		for e: Array in q.lean.more: if e[0] == arm: o.append(q.X * (e[1] as Transform3D))
	return o

## A piece, laid or not, finds how it lies: how far out its wall's face is, how high a prop goes and where its foot is. deep: [out, the head, what bears down on it, how thick that is, how far down its foot, how far out, its flat stone].
static func settle(p: Build.Piece) -> void:
	if p.v < 0: p.v = 0
	if Build._reading:      # until all of them stand
		p.K = kind(p.k, p.v, 0.0)
		Build._fit_boxes(p)
		return
	var how := Decor.how(p.k)
	if p.loose:      # laid freely: its back is where he set it, and no wall, no beam, no eaves has a say
		p.deep = _prop_lies(p.X, 0.0, [] as Array[Build.Piece]) if p.k == "prop" else PackedFloat32Array([0.0, 0.0, 0.0]) if p.k == "hood" else PackedFloat32Array([0.0, _soil(p.X, 0.0)]) if how == "middle" else PackedFloat32Array([0.0, 0.0]) if how == "window" or how == "door" else PackedFloat32Array([0.0])
		if p.k == "prop": p.deep.append(0.0)
		p.K = kind(p.k, p.v, 0.0, p.deep)
		Build._fit_boxes(p)
		return
	if how == "under":
		p.deep = PackedFloat32Array([Decor.cord(p.k, p.at)])
		p.K = kind(p.k, p.v, 0.0, p.deep)
		Build._fit_boxes(p)
		return
	var R := Build.near(p.x, p.z, 3.4)
	var o := 0.0
	var some := false
	for q in R:
		if not hangs(p, q): continue
		o = maxf(o, out(q) * signf(cos(q.a - p.a))) if some else out(q) * signf(cos(q.a - p.a))
		some = true
	match p.k:
		"prop":      # beside walls set back it stands where the beams end, as before, and what goes in to them is longer
			p.deep = _prop_lies(p.X, maxf(o, 0.0), R)
			p.deep.append(minf(o, 0.0))
		"hood":
			p.deep = PackedFloat32Array([o, 0.0, 0.0])
			for q in R:
				if not hangs(p, q): continue
				p.deep[1] = float(q.k == "window")
				if o < -0.05: p.deep[2] = HOOD_IN
				elif o > 0.05: p.deep[2] = snappedf(maxf(0.0, HOOD_TOP - Dress.bay(q, Build.near(q.x, q.z, 3.6)).high), 0.01)
		_:
			if how == "window" or how == "door":
				p.deep = PackedFloat32Array([o, float(R.any(func(q: Build.Piece) -> bool: return q.k == "window" and hangs(p, q)))])
				if how == "door" and _beam_over(p.X, o, R): p.deep[1] += 2.0      # its lintel lies lower and is narrower
			else:
				var e := _under(p.X, p.k, p.v, _plane(p.X, R))
				p.deep = PackedFloat32Array([e.y if e.y > -5.0 else o + 0.08])
				if how == "middle": p.deep.append(_soil(p.X, p.deep[0]))
	p.K = kind(p.k, p.v, p.deep[0], p.deep)
	Build._fit_boxes(p)

## How far over its own place the part of it lies that he looks at when he lays it freely: a small roof hangs two metres over a door's sill, and what hangs under a beam reaches down from it.
static func handle(k: String, v: int, down: bool) -> float:
	var how := Decor.how(k)
	if how == "under": return -Decor.FORMS[k].tall if down else 0.0
	if k == "hood": return HOOD_TOP - 0.2
	return rect(k, v).get_center().y if how == "window" else 0.0

## A round beam lies along the head of the wall there, before its face.
static func _beam_over(X: Transform3D, o: float, R: Array[Build.Piece]) -> bool:
	for q in R:
		if q.K.fam != "B": continue
		var l := X.affine_inverse() * q.at
		if absf(l.y - Build.WALL) < 0.12 and absf(l.z) < 0.5 - o and absf(l.x) < 2.0 and absf((X.basis.x).dot(q.X.basis.x)) > 0.9: return true
	return false

## Something beside it has been laid or taken: it lies anew where that changes it.
static func refresh(p: Build.Piece) -> void:      # (what hangs under a beam asks only for the floor beneath it)
	for q in Build.near(p.x, p.z, 3.6): if q.K.fam == "N" and q != p and (absf(q.y - p.y) < 4.6 or Build.asks_all): anew(q)

static func anew(q: Build.Piece) -> void:
	var was := q.deep.duplicate()
	settle(q)
	if was == q.deep and q.mesh != null and q.walls.size() == walls(q).size(): return      # (read from a save it was drawn before it stopped anyone)
	Build._unsolid(q)
	Build._solid(q)
	if not q.rid.is_valid(): return
	q.mesh = mesh_of(q)
	RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())
	if q.flame != null: q.flame.position = q.X * Vector3(0, q.K.fire_at, q.K.fire_out)
	Build._pose(q)

## How far the earth lies under the foot of a wall where something climbs up it.
static func _soil(X: Transform3D, o: float) -> float:
	var y := 9.0
	for x: float in [-0.5, 0.0, 0.5]:
		var w := X * Vector3(x, 0, o + 0.18)
		y = minf(y, X.origin.y - Build.ground_at(w.x, w.z))
	return snappedf(maxf(0.0, y), 0.01)

static func kind(k: String, v: int, o: float, deep := PackedFloat32Array()) -> Build.Kind:
	var low := deep[2] if k == "hood" and deep.size() > 2 else 0.0
	var key := "%s %d %.3f %.2f" % [k, v, o, low]
	if k == "prop" or Decor.knows(k): for q in deep: key += " %.2f" % q
	if _kinds.has(key): return _kinds[key]
	var O: Build.Kind = Build.KIND[k]
	var K := Build.Kind.new()
	for q in O.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, O.get(q.name))
	K.n = name_of(k, v)
	K.box_inv = []
	K.box_half = PackedVector3Array()
	match k:
		"prop":
			if deep.is_empty(): deep = PackedFloat32Array([o, HEAD, OWN, 0.075, 0.0, HEAD_Z + HEAD * LEAN, 1.0])
			var head := Vector3(0, deep[1], deep[0] + HEAD_Z)
			var foot := Vector3(0, deep[4], deep[5])
			Fit._box(K, (head + foot) / 2.0, Vector3(THICK, head.distance_to(foot) / 2.0, THICK), -atan(LEAN))
			K.r = maxf(head.length(), foot.length()) + 0.2
		"hood":
			K.oz = o
			K.oy = -low
			if v == GABLE: Fit._box(K, Vector3(0, 2.18 - low, o + 0.39), Vector3(HOOD.size.x / 2.0, 0.28, 0.42))
			else: Fit._box(K, Vector3(0, 2.23 - low, o + 0.50), Vector3(HOOD.size.x / 2.0, 0.10, 0.55), atan(0.51))
			K.r = 2.9
		_:
			var how := Decor.how(k)
			if how == "under":
				var F: Dictionary = Decor.FORMS[k]
				var long := deep[0] if deep.size() else 0.0
				Fit._box(K, Vector3(0, -(F.tall + long) / 2.0, 0), Vector3(F.wide, (F.tall + long) / 2.0, 0.12))
				K.r = F.tall + long + 0.4
				K.fire_at = O.fire_at - long
				_kinds[key] = K
				return K
			K.oz = o
			K.fire_out = O.fire_out + o
			var thick := deep_of(k, v)
			if how == "door":
				for x: float in [-0.66, 0.66]: Fit._box(K, Vector3(x, 1.3, o + thick / 2.0), Vector3(0.10, 1.3, thick / 2.0))
				Fit._box(K, Vector3(0, 2.44, o + thick / 2.0), Vector3(1.0, 0.13, thick / 2.0))
				K.r = 2.9
				_kinds[key] = K
				return K
			if how == "middle" and deep.size() > 1: K.oy = -deep[1]
			var r := rect(k, v)
			Fit._box(K, Vector3(r.get_center().x, r.get_center().y, o + thick / 2.0), Vector3(r.size.x / 2.0, r.size.y / 2.0, thick / 2.0 + 0.01))
			K.r = maxf(r.position.length(), r.end.length()) + 0.3 + o
	_kinds[key] = K
	return K

## Where a prop goes: up under the end of a beam, down to what ground there is, or a floor of his own out there.
static func _prop_lies(X: Transform3D, o: float, R: Array[Build.Piece]) -> PackedFloat32Array:
	var head := HEAD
	var how := OWN
	var thick := 0.075
	for q in R:
		if q.K.fam != "B" or q.lie.is_empty() or q.v != Timbers.UNDER or absf(q.y - X.origin.y - Build.WALL) > 0.06 or absf(q.X.basis.x.dot(X.basis.z)) < 0.99: continue
		for i in 2:
			var w := q.X * q.K.s[i] - X.origin
			if Vector2(w.x, w.z).length() < 0.07 and int(q.lie[3 + i]) == Timbers.CUT and (q.at - X.origin).dot(X.basis.z) < 0.0:
				how = BEAM
				thick = q.lie[0]
				head = Build.WALL + Timbers.DY[Timbers.UNDER] - thick
	for a in _arms(R):
		var w := a.origin - X.origin
		if Vector2(w.x, w.z).length() > 0.12 or a.basis.z.dot(X.basis.z) < 0.99 or absf(w.y - Build.WALL) > 0.5: continue
		if o < 0.05:
			how = ARM
			head = w.y - 0.59
		else:      # the wall has been pushed out under the eaves: lower down, with a beam's end of its own
			how = OWN
			thick = 0.075
			head = w.y - 0.59 - o * 0.55
	var foot := _foot(X, head, o + HEAD_Z)
	return PackedFloat32Array([o, head, how, thick, foot.x, foot.y, foot.z])

## Down along a prop from its head to what it stands on: [how high, how far out, 1 if that is the bare ground]; no nearer than DOWN: -9.
static func _foot(X: Transform3D, head: float, z: float) -> Vector3:
	var over_ := func(y: float) -> float:
		var w := X * Vector3(0, y, z + (head - y) * LEAN)
		return w.y - maxf(Build.bed_at(w.x, w.z), Build.deck(w.x, w.z, w.y + 0.3))
	var y := 1.2
	if over_.call(y) < 0.0: return Vector3(9, z, 0)
	while y > -DOWN - 0.3:
		y -= 0.3
		if over_.call(y) > 0.0: continue
		var a := y
		var b := y + 0.3
		for i in 5:
			var m := (a + b) / 2.0
			if over_.call(m) > 0.0: b = m
			else: a = m
		y = snappedf(b, 0.01)
		if y < -DOWN: break
		var w := X * Vector3(0, y, z + (head - y) * LEAN)
		var bare := Build.ground_at(w.x, w.z) > w.y - 0.08 and Build.deck(w.x, w.z, w.y + 0.3) < w.y - 0.08
		y += 0.05 if bare else 0.0
		return Vector3(y, z + (head - y) * LEAN, float(bare))
	return Vector3(-9, z, 0)

# ---------------------------------------------------------------- the face of a wall

## The walls and gables whose faces lie in one plane there: [the piece, which of its sides, how it lies to the plane].
static func _plane(X: Transform3D, R: Array[Build.Piece]) -> Array:
	var o := []
	for q in R:
		if q.K.fam != "W" and q.K.fam != "G" or absf(q.X.basis.z.dot(X.basis.z)) < 0.999 or absf((q.at - X.origin).dot(X.basis.z)) > 0.08: continue
		o.append([q, signf(q.X.basis.z.dot(X.basis.z)), q.inv * X])
	return o

## How far out from its line the face of a wall is at a place on it (in its own measure), by what is drawn of it; under 0: nothing of it is there.
static func face(q: Build.Piece, x: float, y: float, side: float) -> float:
	if x < q.K.s[0].x - 0.01 or x > q.K.s[1].x + 0.01 or y < 0.0 or y > _top(q, x, true) - 0.02: return -1.0
	var i := clampi(roundi((x + 1.0) * 8.0), 0, 16) * 64 + roundi(y * 8.0)
	var m := q.mesh if q.mesh != null else Build.mesh_of(q)
	if _face.size() > 200: _face = {}
	var d: Dictionary = _face.get_or_add(m, [{}, {}])[0 if side > 0.0 else 1]
	if d.has(i): return d[i]
	var h: Dictionary = m.generate_triangle_mesh().intersect_ray(Vector3(clampf(x, -0.985, 0.985), y, side), Vector3(0, 0, -side))
	d[i] = maxf(0.0, h.position.z * side) if not h.is_empty() and h.position.z * side > -0.03 else -1.0
	return d[i]

## What lies under a thing that hangs there: how far out the least of it is, and the most; -9: not all of it has a wall behind it (and _bare is where).
static func _under(X: Transform3D, k: String, v: int, P: Array) -> Vector2:
	var r := back(k, v)
	var o := Vector2(9, -9)
	var nx := ceili(r.size.x / 0.30)
	var ny := ceili(r.size.y / 0.30)
	for i in nx + 1:
		for j in ny + 1:
			if k == "hung" and v == SHIELD and i % nx == 0 and j % ny == 0: continue      # it is round
			var at := Vector3(lerpf(r.position.x + 0.05, r.end.x - 0.05, i / float(nx)), lerpf(r.position.y + 0.05, r.end.y - 0.05, j / float(ny)), 0)
			var d := -9.0
			for q: Array in P:
				var l: Vector3 = (q[2] as Transform3D) * at
				var e := face(q[0], l.x, l.y, q[1])
				if e >= 0.0: d = maxf(d, e + out(q[0]) * float(q[1]))
			if d < -5.0:
				_bare = at
				return Vector2(-9, -9)
			o = Vector2(minf(o.x, d), maxf(o.y, d))
	return o

static var _bare := Vector3.ZERO

## Where the back of it is when he lays it freely against this wall: on what stands farthest out of the wall behind it, or a rail came through his shield.
static func lies_on(k: String, v: int, w: Vector3, a: float, q: Build.Piece) -> Vector3:
	if k != "hung" and Decor.how(k) != "wall" or absf(sin(a - q.a)) > 0.03: return w
	var X := Transform3D(Basis(Vector3.UP, a), w)
	var n := X.basis.z
	var most := (w - q.at).dot(n)
	X.origin = w - n * most
	var P := _plane(X, Build.near(w.x, w.z, 4.4))
	var r := back(k, v)
	for i in 7:
		for j in 7:
			if k == "hung" and v == SHIELD and i % 6 == 0 and j % 6 == 0: continue
			var at := Vector3(lerpf(r.position.x, r.end.x, i / 6.0), lerpf(r.position.y, r.end.y, j / 6.0), 0)
			for e: Array in P:
				var l: Vector3 = (e[2] as Transform3D) * at
				var f := face(e[0], l.x, l.y, e[1])
				if f >= 0.0: most = maxf(most, f + out(e[0]) * float(e[1]))
	return X.origin + n * most

## What it is told where not all of it has a wall behind it (_under): the window is in the way, or it would go past the wall's end or its top.
static func _past(X: Transform3D, P: Array) -> String:
	var past := "end"
	for c: Array in P:
		var q: Build.Piece = c[0]
		var l := (c[2] as Transform3D) * _bare
		if l.x < q.K.s[0].x - 0.02 or l.x > q.K.s[1].x + 0.02 or l.y < 0.0: continue
		if l.y >= _top(q, l.x, true) - 0.02: past = "top"
		elif q.K.leaf or q.k == "window": return Why.way(q)      # (a hole in the midst of it; any other wall has none, and that is its very edge)
	return Why.say("past", past)

## And where the wall is not even: the one that stands farther out than another.
static func _uneven(P: Array) -> String:
	var far: Build.Piece = null
	for c: Array in P: if far == null or out(c[0]) * float(c[1]) > out(far): far = c[0]
	return Why.say("needs", "even", [far] if far != null and P.any(func(c: Array) -> bool: return absf(out(c[0]) - out(far)) > 0.02) else [])

## What of a wall a piece takes: along it and up it, from its own place.
static func _takes(k: String, v: int) -> Array[Rect2]:
	match k:
		"prop": return [Rect2(-0.12, 2.0, 0.24, 0.6), Rect2(-0.09, 1.16, 0.18, 0.24)] if v == TIED else [Rect2(-0.12, 2.0, 0.24, 0.6)]
		"hood": return [HOOD]
		"frame": return [Rect2(-0.78, 0.0, 0.22, 2.2), Rect2(0.56, 0.0, 0.22, 2.2), Rect2(-1.0, 2.2, 2.0, 0.44)]
	if Decor.how(k) == "under": return []
	return [rect(k, v)]

## What hangs or stands there already, on the same side of the wall.
static func _there(k: String, v: int, X: Transform3D, R: Array[Build.Piece], but: Build.Piece = null) -> Build.Piece:
	for q in R:
		if q.K.fam != "N" or q == but or q.X.basis.z.dot(X.basis.z) < 0.9: continue
		var w := X.basis.inverse() * (q.at - X.origin)
		if absf(w.z) > 0.1: continue
		for a in _takes(k, v): for b in _takes(q.k, q.v): if a.grow(-0.02).intersects(Rect2(b.position + Vector2(w.x, w.y), b.size).grow(-0.02)): return q
	return null

# ---------------------------------------------------------------- where he means

## What was found of walls and places holds until something is laid or taken.
static func look_anew() -> void:
	_why = ""
	_who = []
	if _by_for == Build.version: return
	_by_for = Build.version
	_by = {}

## On which side of a wall is the open air: 1 its own +z, -1 the other, 0 neither (a room on both). Where nothing tells, the side he stands on.
static func side_of(q: Build.Piece, him: Vector3) -> float:
	var key := "s%d" % q.id
	if not _by.has(key):
		var R := Build.near(q.x, q.z, 3.2)
		var in_ := [false, false]
		for i in 2:
			var z := 1.0 if i == 0 else -1.0
			for x: float in [-0.5, 0.5]: in_[i] = in_[i] or Fit._floored(q.X * Vector3(x, 0, 0.3 * z), R)
		if in_[0] == in_[1]:      # by the roof over it
			var roof := [false, false]
			for i in 2:
				var w := q.X * Vector3(0, 0.1, 1.3 if i == 0 else -1.3)
				roof[i] = Build.ceiling(w.x, w.z, w.y) < 1e8
			if roof[0] != roof[1]: in_ = roof
		_by[key] = 2.0 if not in_[0] and not in_[1] else 0.0 if in_[0] and in_[1] else -1.0 if in_[0] else 1.0
	var s: float = _by[key]
	if s == 2.0: return 1.0 if (q.inv * him).z >= 0.0 else -1.0
	return s

## How far his look passes a line from a to b; what lies behind what he looks at counts as farther.
static func _off(at: Snap.Sight, o: Vector3, d: Vector3, a: Vector3, b: Vector3) -> float:
	var m := 1e9
	for i in 5:
		var v := a.lerp(b, i / 4.0) - o
		var t := v.dot(d)
		if t < 0.5: continue
		var e := sqrt(maxf(0.0, v.length_squared() - t * t)) + t * 0.02
		if t > at.t + 1.2: e += (t - at.t - 1.2) * 0.55
		m = minf(m, e)
	return m

## A prop's joint, a small roof's door or window, the wall that something climbs: the one nearest his look, or null. v: its look, -1 as the one beside it.
static func beside(k: String, v: int, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, was: Snap.Ghost) -> Snap.Ghost:
	var K: Build.Kind = Build.KIND[k]
	var prop := k == "prop"
	var how := Decor.how(k)
	var chest := him + Vector3.UP
	var from := maxf(0.0, (chest - o).dot(d))
	var to := minf(at.t + 2.0, from + Snap.REACH)
	var mid := o + d * (from + to) / 2.0
	var L := []
	var seen := {}
	for q in Build.near(mid.x, mid.z, absf(to - from) / 2.0 + 3.0):
		if q.K.fam != "W" or q.at.distance_to(chest) > Snap.REACH + 2.0: continue
		if not prop and (not goes(k, q) if how != "" else not q.k in ["door", "window"]): continue
		var side := side_of(q, him)
		var his := 1.0 if (q.inv * him).z >= 0.0 else -1.0
		if how in ["window", "middle"] and side != his: continue      # what grows does so out of doors, where he stands
		if side == 0.0 and prop: continue
		if side == 0.0 or how == "door": side = his
		var a := wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI)
		var n := _out(a)
		for s: Vector3 in [q.K.s[0], q.K.s[1]] if prop else [Vector3.ZERO]:
			if prop and _top(q, s.x) < HIGH: continue
			var w := q.X * s
			var key := Vector4i((w * 10.0).round().x, (w * 10.0).round().y, (w * 10.0).round().z, roundi(a * 10.0))
			if seen.has(key): continue
			seen[key] = true
			var e := _off(at, o, d, w + n * 0.4 + Vector3(0, 2.1, 0), w + n * 1.0 + Vector3(0, 0.2, 0)) if prop else maxf(0.0, _off(at, o, d, w + n * 0.3 + Vector3(0, 0.6, 0), w + n * 0.5 + Vector3(0, 2.3, 0)) - 0.5)
			if was != null and was.held and was.k == K.k and was.at().distance_squared_to(w) < 0.0025 and cos(was.a - a) > 0.9: e -= 0.12
			if e >= Snap.SIDES: continue
			var no := bad_for_a_prop(q, w, a) if prop else ""
			if no != "":
				_why = no
				_who = Why.who
			else: L.append([e, w, a, q])
	L.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var full: Snap.Ghost = null
	for c: Array in L.slice(0, 4):
		var g := Snap._ghost(K.k, c[1], c[2], 0.0)
		g.held = true
		g.e = maxf(0.0, c[0])
		var R := Build.near(g.x, g.z, 3.4)
		g.v = v if v >= 0 else which(K.k, R)
		var no := _no_room(g, R)
		if no == "":
			g.h = maxf(1.0, c[3].h - K.loss)
			return g
		if full == null:
			full = g
			_why = no
			_who = Why.who
			g.taken = Why.hangs()
	return full

## Where a prop would look wrong though there is room for it (three judges, 2026-12-31): against stones, beside a door or a window, across a shield that hangs there, under a house on legs, under a storey that is pushed out over it.
## Only for one he is about to lay: those that stand, stand. Gives the word for it, or "".
static func bad_for_a_prop(q: Build.Piece, w: Vector3, a: float) -> String:
	var key := "b%.1f %.1f %.1f %.1f" % [w.x, w.y, w.z, a]
	if not _by.has(key): _by[key] = [_bad_for_a_prop(q, w, a), Why.who]
	Why.who = _by[key][1]
	return _by[key][0]

static func _bad_for_a_prop(q: Build.Piece, w: Vector3, a: float) -> String:
	var X := Transform3D(Basis(Vector3.UP, a), w)
	var foot := X * Vector3(0, 0, 0.9)
	if q.k in Joinery.STONES: return Why.say("needs", "wood")
	elif w.y - maxf(Build.bed_at(foot.x, foot.z), Build.deck(foot.x, foot.z, w.y + 0.3)) > STILTS: return Why.say("far")
	for p in Build.near(w.x, w.z, 3.4):
		var l := X.affine_inverse() * p.at
		if p.K.fam == "W" and absf(p.X.basis.z.dot(X.basis.z)) > 0.99 and absf(l.z) < 0.08:
			var by := absf(absf(l.x) - 1.0) < 0.1
			if by and absf(l.y) < 0.3 and p.k in Joinery.STONES: return Why.say("needs", "wood")
			if by and absf(l.y) < 0.3 and p.k in ["door", "window"]: return Why.way(p)
			if by and l.y > 2.0 and l.y < 3.6 and out(p) * signf(p.X.basis.z.dot(X.basis.z)) > 0.05: return Why.way(p)
		elif (p.k == "hung" or Decor.how(p.k) == "wall" or p.k in Build.HUNG) and p.X.basis.z.dot(X.basis.z) > 0.9 and absf(l.z) < 0.4:
			var r: Rect2 = rect(p.k, p.v) if knows(p.k) else Rect2(-0.13, -0.3, 0.26, 0.5)
			if r.end.x + l.x > -0.22 and r.position.x + l.x < 0.22 and r.end.y + l.y > 0.2 and r.position.y + l.y < HIGH: return Why.way(p)
	return ""

const STILTS := 0.8          ## a wall whose foot is higher than this over the ground stands on legs

## Why a prop, a small roof or a decoration of one place cannot be there, or "".
static func _no_room(g: Snap.Ghost, R: Array[Build.Piece]) -> String:
	var key := "n%s %.1f %.1f %.1f %.1f %d" % [g.k, g.x, g.y, g.z, g.a, g.v]
	if not _by.has(key): _by[key] = [_look_for_room(g, R), Why.who]
	Why.who = _by[key][1]
	return _by[key][0]

static func _look_for_room(g: Snap.Ghost, R: Array[Build.Piece], but: Build.Piece = null) -> String:
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	Why.who = []
	var there := _there(g.k, g.v, X, R, but)
	if there != null: return Why.way(there)
	if g.k == "hood":
		var h := Build.make(g.k, g.x, g.y, g.z, g.a)
		h.v = g.v
		settle(h)
		if h.deep[2] > HOOD_DOWN[int(h.deep[1])]: return _roof_over(g.at(), R)
		for q in R:
			if q.k in ["door", "window"] and q.at.distance_squared_to(g.at()) < 0.01 and q.K0.cut != null and (q.K0.cut.x0 > -HOOD.size.x / 2.0 or q.K0.cut.x1 < HOOD.size.x / 2.0 or minf(_top(q, -0.84), _top(q, 0.84)) < 2.5): return Why.say("past", "end")
		for x: float in [-0.7, 0.0, 0.7]: for z: float in [0.35, 0.8]:
			var in_ := _in(X * Vector3(x, 2.55 - h.deep[2] - z * 0.5, h.deep[0] + z), R, h)
			if in_ != null: return Why.way(in_)
		return ""
	var p := Build.make(g.k, g.x, g.y, g.z, g.a)
	p.v = g.v
	settle(p)
	match Decor.how(g.k):
		"door":
			for q in R:
				if not hangs(p, q): continue
				if out(q) * signf(q.X.basis.z.dot(X.basis.z)) < -0.05: return Why.say("needs", "even", [q])
				if q.K0.cut != null and (q.K0.cut.x0 > -0.95 or q.K0.cut.x1 < 0.95): return Why.say("past", "end")
				if minf(_top(q, -0.95, true), _top(q, 0.95, true)) < 2.66: return _roof_over(g.at(), R)
			for x: float in [-0.66, 0.66]: for y: float in [0.3, 1.2, 2.1]:
				var in_ := _in(X * Vector3(x, y, p.deep[0] + 0.12), R, p)
				if in_ != null: return Why.way(in_)
			return ""
		"window":
			for x: float in [-0.5, 0.0, 0.5]:
				var in_ := _in(X * Vector3(x, 0.65, p.deep[0] + 0.30), R, p)
				if in_ != null: return Why.way(in_)
			var w := X * Vector3(0, 0.40, p.deep[0] + 0.25)
			return "" if Build.ground_at(w.x, w.z) < w.y else Why.say("way", "ground")
		"middle":
			var P := _plane(X, R)
			var e := _under(X, g.k, g.v, P)
			if e.y < -5.0: return _past(X, P)
			if e.y - e.x > 0.20: return _uneven(P)
			for x: float in [-0.5, 0.0, 0.5]:
				var w := X * Vector3(x, 0, p.deep[0] + 0.18)
				var y := Build.ground_at(w.x, w.z)
				if w.y - y > REACHES or y - w.y > 0.25 or Build.deck(w.x, w.z, w.y + 0.3) > y + 0.02: return Why.say("needs", "bare")
			for x: float in [-0.7, 0.0, 0.7]: for y: float in [0.4, 1.3, 2.2]:
				var in_ := _in(X * Vector3(x, y, p.deep[0] + 0.16), R, p)
				if in_ != null: return Why.way(in_)
			return ""
	if p.deep[4] > 8.0: return Why.say("way", "ground")
	if p.deep[4] < -DOWN - 0.1: return Why.say("far")
	var foot := Vector3(0, p.deep[4], p.deep[5])
	var head := Vector3(0, p.deep[1], p.deep[0] + HEAD_Z)
	for i in 5:
		var in_ := _in(X * head.lerp(foot, 0.10 + 0.19 * i), R, p)
		if in_ != null: return Why.way(in_)
	return ""

static func _roof_over(at: Vector3, R: Array[Build.Piece]) -> String:
	var q := Why.roof(at, R)
	return Why.way(q) if q != null else Why.say("way", "roof")

const REACHES := 0.5         ## what climbs comes from the earth, so far under the foot of its wall at the most

## Why a wall cannot be pushed as it is to be (its `out` says how far already) for what stands and hangs on it, or "".
static func hinders(q: Build.Piece) -> String:
	for p in Build.near(q.x, q.z, 3.4):
		if p.K.fam != "N" or not hangs(p, q): continue
		var R := Build.near(p.x, p.z, 4.4)
		var how := Decor.how(p.k)
		if how == "under": continue
		if p.k == "hung" or how == "wall":
			var e := _under(p.X, p.k, p.v, _plane(p.X, R))
			if e.y < -5.0 or e.y - e.x > EVEN: return Why.way(p)
			continue
		var g := Snap._ghost(p.k, p.at, p.a, 0.0)
		g.v = p.v
		if _look_for_room(g, R, p) != "": return Why.way(p)      # it has no room then
	return ""

## Whether something hangs against a wall where a post of the wall's own would stand (dress.gd): its foot, and which way is out.
static func on_joint(foot: Vector3, n: Vector3, R: Array[Build.Piece]) -> bool:
	for p in R:
		if p.k != "hung" and not Decor.how(p.k) in ["wall", "middle"] or p.X.basis.z.dot(n) < 0.9: continue
		var l := p.X.basis.inverse() * (foot - p.at)
		var r := rect(p.k, p.v)
		if absf(l.z) < 0.4 and l.y < r.end.y and l.y + Build.WALL > r.position.y and l.x > r.position.x - POST and l.x < r.end.x + POST: return true
	return false

## Something of his stands there that is not the wall it hangs on, or hangs itself.
static func _in(w: Vector3, R: Array[Build.Piece], p: Build.Piece) -> Build.Piece:
	for q in R: if q.K.fam != "N" and Build._by(q, w, 0.05) and not hangs(p, q): return q
	return null

## What hangs on a wall: the free place of the grid nearest to where he looks. What is long is found a place for from farther off.
static func on_wall(k: String, v: int, at: Snap.Sight, him: Vector3, was: Snap.Ghost) -> Snap.Ghost:
	var q := Decor.wall_of(at.p)
	var on := Vector3(at.x, at.y, at.z)
	var side := 1.0 if (q.inv * (him + Vector3.UP)).z >= 0.0 else -1.0
	var a := wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI)
	var l := q.inv * on
	var L := []
	var wide := rect(k, v).size.x
	var far := 1.6 if q.K.fam == "G" else 0.85 if wide < 2.0 else 1.15      # a gable narrows upward: what is wide finds its room lower than one looks
	for i in range(-5, 6):
		for j in range(-7 if q.K.fam == "G" else -5, 6):
			var x := (roundf(l.x / GRID) + i) * GRID
			var y := (roundf(l.y / GRID) + j) * GRID
			var e := Vector2(x - l.x, y - l.y).length()
			if e > far or x < -1.01 or x > 1.01 or y < 0.2: continue
			if was != null and was.held and was.k == k and was.at().distance_squared_to(q.X * Vector3(x, y, 0)) < 0.0025: e -= 0.06
			L.append([e, x, y])
	L.sort_custom(func(m: Array, n: Array) -> bool: return m[0] < n[0])
	var R := Build.near(on.x, on.z, 4.4)
	var X := Transform3D(Basis(Vector3.UP, a), q.at)
	var P := _plane(X, R)
	var said := []
	for c: Array in L:
		var key := "h%d %d %d %d %s%d" % [q.id, roundi(c[1] * 4.0), roundi(c[2] * 4.0), roundi(side), k, v]
		if not _by.has(key): _by[key] = [_fits(k, v, q.X * Vector3(c[1], c[2], 0), a, P, R), refused, Why.who]
		var it: Array = _by[key]
		if it[0] != 0:
			if said.is_empty(): said = it      # what is said is what is wrong nearest to where he looks
			continue
		var g := Snap._ghost(k, q.X * Vector3(c[1], c[2], 0), a, maxf(1.0, q.h - Build.KIND[k].loss))
		g.v = v
		g.held = true
		g.e = maxf(0.0, c[0])
		return g
	_why = said[1] if said else Why.say("past", "end")
	_who = said[2] if said else []
	var g := Snap._ghost(k, q.X * Vector3(clampf(roundf(l.x / GRID) * GRID, -1.0, 1.0), maxf(0.5, roundf(l.y / GRID) * GRID), 0), a, 0.0)
	g.v = v
	g.held = true
	g.taken = said.size() > 0 and said[0] == 2
	return g

static var refused := ""

## 0: there is room for it, 1: none, 2: something hangs there. Why not is in `refused` then, and what is in the way in Why.who.
static func _fits(k: String, v: int, w: Vector3, a: float, P: Array, R: Array[Build.Piece]) -> int:
	var X := Transform3D(Basis(Vector3.UP, a), w)
	var r := rect(k, v)
	var low := X * Vector3(0, r.position.y - 0.06, 0.12)
	refused = ""
	Why.who = []
	if low.y < Build.ground_at(low.x, low.z):
		refused = Why.say("way", "ground")
		return 1
	var Q := []
	for q: Array in P: Q.append([q[0], q[1], (q[0] as Build.Piece).inv * X])
	var d := _under(X, k, v, Q)
	if d.x < -5.0 or d.y - d.x > EVEN:
		refused = _past(X, Q) if d.x < -5.0 else _uneven(Q)
		return 1
	var on := _there(k, v, X, R)
	if on != null:
		refused = Why.way(on)
		return 2
	for arm in _arms(R):
		var l := X.affine_inverse() * arm.origin
		if arm.basis.z.dot(X.basis.z) > 0.9 and absf(l.z) < 0.2 and r.grow(0.06).intersects(Rect2(l.x - 0.05, l.y - 1.02, 0.10, 0.60)):
			refused = Why.part("beams_end", Shades.mesh("eaveArm"), arm)
			return 1
	for q in R:      # the round posts a long side has of itself
		if q.K.fam != "W" or q.lean == null or absf(q.y - w.y) > 4.0: continue
		for e: Array in q.lean.more:
			if e[0] != Shades.mesh("wallPost"): continue
			var post := q.X * (e[1] as Transform3D)
			var l := X.basis.inverse() * (post.origin - w)
			if post.basis.z.dot(X.basis.z) > 0.9 and absf(l.z) < 0.8 and l.x > r.position.x - POST and l.x < r.end.x + POST and r.position.y < l.y + Build.WALL and r.end.y > l.y:
				refused = Why.part("post", e[0], post)
				return 1
	var own := P.map(func(q: Array) -> Build.Piece: return q[0])
	var some: Array[Build.Piece] = []
	for q in R: if q.K.fam != "N" and not own.has(q) and q.at.distance_squared_to(w) < (q.K.r + 1.0) * (q.K.r + 1.0): some.append(q)
	var nx := maxi(3, ceili(r.size.x / 0.25))      # (no post slips in between)
	var ny := maxi(3, ceili(r.size.y / 0.4))
	for i in nx + 1:
		for j in ny + 1:
			var at := X * Vector3(lerpf(r.position.x, r.end.x, i / float(nx)), lerpf(r.position.y, r.end.y, j / float(ny)), d.y + 0.07)
			for q in some:
				if Build._by(q, at, 0.02):
					refused = Why.way(q)
					return 1
	return 0

# ---------------------------------------------------------------- what stops him

## A prop, from the wall to its foot, no higher than where one would knock his head on it: [from z, to z, its foot, its top]. The others are over his head or no deeper than the wall is.
static func walls(p: Build.Piece) -> Array:
	if p.k != "prop" or p.deep.size() < 7 or p.deep[4] < -DOWN - 0.1: return []
	return [[p.deep[0] + HEAD_Z + 0.1, p.deep[5], p.deep[4], minf(p.deep[1], p.deep[4] + 2.0)]]

# ---------------------------------------------------------------- laid out

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if p.k == "prop" and p.deep.size() < 7: settle(p)
	if p.k == "prop": return _prop(p.v, p.deep, posmod(roundi(p.x * 2.0) + roundi(p.z * 2.0) * 3, 6))
	if p.k == "hood": return Shades.mesh("hood%s%d" % [["A", "B", "C", "D"][clampi(p.v, 0, 3)], int(p.deep[1]) if p.deep.size() > 1 else 0])
	if p.k != "hung": return Decor.mesh_of(p)
	return hanging(p.v, posmod(roundi(p.x * 4.0) + roundi(p.z * 4.0) * 5 + roundi(p.y * 4.0) * 3, 3))

## The piece by itself, for the board and for what falls.
static func shape(k: String, v := 0) -> ArrayMesh:
	if k == "prop": return _prop(v, PackedFloat32Array([0.0, HEAD, OWN, 0.075, 0.05, HEAD_Z + (HEAD - 0.05) * LEAN, 1.0]), 1)
	if Decor.knows(k): return Decor.shape(k, v)
	return Shades.mesh("hood%s0" % ["A", "B", "C", "D"][clampi(v, 0, 3)]) if k == "hood" else hanging(v, 2)

## A round shield hangs by its strap from a peg, no two side by side painted alike.
static func hanging(v: int, no := 0) -> ArrayMesh:
	if v == ANTLERS: return Shades.mesh("hungAntlers")
	if v == NET: return Shades.mesh("hungNet")
	if v == FISH: return Shades.mesh("hungFish")
	var key := "shield %d" % no
	if not _made.has(key):
		var o := _empty()
		_add(o, "roundShield_%d" % (no + 1), Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0, 0.004)))
		_add(o, "hungPeg", Transform3D(Basis.IDENTITY, Vector3(0, -0.01, 0)))
		_made[key] = _mesh(o)
	return _made[key]

static func _prop(v: int, L: PackedFloat32Array, no: int) -> ArrayMesh:
	var key := "%d %d" % [v, no]
	for q in L: key += " %d" % roundi(q * 100.0)
	if _made.has(key): return _made[key]
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	var o := _empty()
	var z := L[0] + HEAD_Z
	var foot := Vector3(0, L[4], z + (L[1] - L[4]) * LEAN)
	var c := cos(atan(LEAN))
	var along := Vector3(0, c, -c * LEAN)
	var long := (L[1] - L[4]) / c
	var X := Transform3D(Basis(along, Vector3.RIGHT, along.cross(Vector3.RIGHT)), foot)
	if v == FORKED:
		var up := long - (0.25 if L[3] < 0.12 else 0.40)      # a thick beam rests on the tips of it
		Timbers.log_into(o, X, PackedFloat32Array([THICK, -0.05, up, Timbers.CUT, Timbers.GOES_ON, 0.0, 0.0]), no)
		_add(o, "propFork", Transform3D(Basis(Vector3.RIGHT * 0.95, along, Vector3.RIGHT.cross(along) * 0.95), X * Vector3(up, 0, 0)))
	else: Timbers.log_into(o, X, PackedFloat32Array([THICK, -0.05, long + 0.02, Timbers.CUT, Timbers.CUT, 0.0, LEAN]), no)
	if L[6] > 0.5: _add(o, "propStone%d" % (no % 2), Transform3D(Basis(Vector3.UP, no * 1.1), foot))
	var way := Basis(Vector3.BACK, Vector3.RIGHT, Vector3.UP)      # straight out from the wall
	var wall := L[0] + (L[7] if L.size() > 7 else 0.0)
	var end := L[0] + 0.52
	if int(L[2]) == OWN: Timbers.log_into(o, Transform3D(way, Vector3(0, L[1] + L[3], 0)), PackedFloat32Array([L[3], wall, end, Timbers.GOES_ON, Timbers.CUT, 0.0, 0.0]), no + 1)
	elif int(L[2]) == BEAM: Timbers.log_into(o, Transform3D(way, Vector3(0, L[1] + L[3], 0)), PackedFloat32Array([L[3] - 0.004, L[0] + 0.12, end, Timbers.GOES_ON, Timbers.CUT, 0.0, 0.0]), no + 1)
	if v == TIED and L[4] < 0.8:
		var y := 1.28
		var at := z + (L[1] - y) * LEAN
		Timbers.log_into(o, Transform3D(way, Vector3(0, y, 0)), PackedFloat32Array([0.058, wall, at + 0.24, Timbers.GOES_ON, Timbers.CUT, 0.0, 0.0]), no + 2)
		Timbers.log_into(o, Transform3D(Timbers.UPRIGHT, Vector3(0, y, at + 0.165)), PackedFloat32Array([0.017, -0.13, 0.12, Timbers.CUT, Timbers.CUT, 0.0, 0.0]), no)
	_made[key] = _mesh(o)
	return _made[key]

static func _empty() -> Array: return [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()]

static func _add(o: Array, name_: String, X: Transform3D, raw := false) -> void:      # raw: in the colours it was made in
	var a := (Data.mesh(name_) if raw else Shades.mesh(name_)).surface_get_arrays(0)
	var n: int = o[0].size()
	o[0].append_array(X * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	o[1].append_array(Transform3D(X.basis.orthonormalized(), Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
	o[2].append_array(a[Mesh.ARRAY_CUSTOM0])
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in I.size(): I[i] += n
	o[3].append_array(I)

static func _mesh(o: Array) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	for i in 4: a[[Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX][i]] = o[i]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	return m
