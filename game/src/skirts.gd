class_name Skirts
## The panels: what covers the legs under a floor, and what stands or lies at the foot of a wall. Under a floor (Robin, 2026-12-30: "Would be nice if there was some building pieces that fit well as wall panel for when you build
## those floors with legs. I like to cover up those legs on some builds") a panel hangs from the floor's edge and goes down to the ground by itself, however uneven that is. At the foot of an outer wall on the ground it stands
## before the wall, knee high. (Robin, 2026-12-31, of the stones that had come there by themselves: "It should be done by the player with "panel"-options." So nothing comes there by itself now, and all of it is his to choose.)
## It is one tile on the board, and the wheel goes through what there is of it for the place he looks at (FORMS): boards on end, slabs, wattle, laths, laid stone, a row of field stones, and the flat stone before a door, which has
## nothing else. The first five cover: under a floor that has room under it they hang from its edge, else they stand at the wall's foot (UP). The stones of the last two lie on the ground, the row along its slope, before a wall or under
## a floor's edge; they may lie before a hanging panel of wood too.
## A panel's place is on the line of the wall or of the floor's edge, at the height of its foot, looking out; how far before that line it stands, how far past a corner it goes to meet the next, and how the ground lies there, it finds
## by itself (_at_foot). Nothing of it is cut to the ground: it goes on down into it, and the ground hides its foot. It comes down with the floor or the wall it is at; nothing is held by it, and nothing takes hold of its corners.
## The shapes are tools/sculpt/skirts.py's, each 5.6 m deep in many parts, packed from the top down (tools/art/skirts.gd), and laid out here for the width and the depth there is; the field stones and the doorstep are tools/sculpt/walls.py's.

const TILE := "skirt"             ## the one kind on the board; the other comes to hand with the wheel
const KINDS := ["skirt", "skirtS"]
const HOSTS := ["floor", "floorP", "floorS", "floorBig", "floorE", "pier", "yardP"]      ## it hangs from these
const LETTER := ["A", "B", "C", "D"]                                    ## boards on end, lying slabs, wattle, crossed laths: a piece's v says which
const FORMS := [["skirt", 0], ["skirt", 1], ["skirt", 2], ["skirt", 3], ["skirtS", 0], ["skirtS", 2], ["skirtS", 3]]      ## all there is of a panel, in the order the wheel goes: [its kind, its v]. The names and the prices are mine
const NAMES := ["Board panel", "Slab panel", "Wattle panel", "Lattice panel", "Laid stone", "Field stones", "Doorstep"]
const PRICE := [{"wood": 1}, {"wood": 1}, {"wood": 1}, {"wood": 1}, {"stone": 2}, {"stone": 1}, {"stone": 2}]
const LAID := 4                   ## which of them is the laid stone (its v is 0 or 1 in a save: they are the same),
const ROW := 5                    ## the field stones,
const DOORSTEP := 6               ## and the stone before a door
const RAISED := 4                 ## added to the v of one that covers, where it stands at a wall's foot and does not hang
const UP := 0.42                  ## so high over the wall's foot is its top then, higher by whole steps where the ground is
const LOW := -0.45                ## the ground at the foot of a wall may lie so far under it at the nearer end,
const LOWEST := -1.2              ## and so far at the other
const HIGH := 0.7                 ## and so far over it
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
## FREE: the stone ends there, even; FIRST, SECOND: two of stone meet at a corner of the house, whose larger stones are drawn with the first (SECOND_OVER: and that one is laid as its reflection, as a wall may be); AGAINST: where the house goes round a corner inward they run into each other.
enum {OWN, BARE, SIDE, FREE, FIRST, SECOND, AGAINST, SECOND_OVER}

static var _made := {}
static var _lists := {}           ## a shape's own corners and lists, asked of the card once
static var _kinds := {}

static func knows(k: String) -> bool: return k in KINDS
static func stone(k: String) -> bool: return k == "skirtS"

## Which of FORMS a piece is.
static func number(k: String, v: int) -> int: return maxi(v, 0) % 4 if k == TILE else LAID if maxi(v, 0) % 4 < 2 else v % 4 + 3
static func name_of(k: String, v: int) -> String: return NAMES[number(k, v)]
static func cost(k: String, v: int) -> Dictionary: return PRICE[number(k, v)]

## Whether it stands or lies at a foot, and does not hang.
static func at_foot(k: String, v: int) -> bool: return v >= RAISED or stone(k) and v > 1

## What can be at one place beside each other: a row of stones or a doorstep before a panel of wood that hangs there, and no more.
static func _clash(k: String, v: int, l: String, w: int) -> bool:
	return not (number(k, v) >= ROW and not at_foot(l, w) and not stone(l) or number(l, w) >= ROW and not at_foot(k, v) and not stone(k))

static func set_up(KIND: Dictionary) -> void:      # as many looks as a save may name; what a piece has by its place alone is one of the first
	KIND.skirt.vars = 8
	KIND.skirtS.vars = 6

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

## The foot of a wall on the ground, seen from out of doors, as such an edge; null: it is no outer wall, or it stands high over the ground, on a footing or on a rock. While no floor and no roof says which side is out, it is the one
## he stands on.
static func foot_of(w: Build.Piece, R: Array[Build.Piece], him: Variant = null) -> Rim:
	if w.k == "gate" or not Build.of(w): return null
	var side := Dress.outside(w, R)
	if side == 0.0:
		if Dress.covered(w, 1.0, R) or not him is Vector3: return null
		side = 1.0 if (w.inv * (him as Vector3)).z >= 0.0 else -1.0
	var e := Rim.new()
	e.q = w
	e.a = wrapf(w.a + (0.0 if side > 0.0 else PI), -PI, PI)
	e.at = w.X * Vector3((w.K0.s[0].x + w.K0.s[1].x) / 2.0, 0, 0)
	e.half = (w.K0.s[1].x - w.K0.s[0].x) / 2.0
	e.way = Vector3(cos(e.a), 0, -sin(e.a))
	e.out = Vector3(sin(e.a), 0, cos(e.a))
	var g := _ground(e)
	if maxf(g.x, g.y) < LOW or minf(g.x, g.y) < LOWEST or maxf(g.x, g.y) > HIGH: return null
	for q in R: if q.k == "found" and absf(q.y - w.y) < 0.6 and absf((q.inv * e.at).x) < 1.1 and absf((q.inv * e.at).z) < 1.1: return null
	return e

## How high over a wall's foot the ground lies before its two ends.
static func _ground(e: Rim) -> Vector2:
	var l := e.at - e.way * e.half + e.out * 0.2
	var r := e.at + e.way * e.half + e.out * 0.2
	return Vector2(Build.ground_at(l.x, l.z), Build.ground_at(r.x, r.z)) - Vector2(e.at.y, e.at.y)

## What of an edge is open: no other floor goes on from it there, and (unless all of it is asked for) no panel is there yet that leaves no room for one of kind k, look v. From, to along it.
static func open(e: Rim, R: Array[Build.Piece], all := false, k := TILE, look := 0) -> Array[Vector2]:
	var o: Array[Vector2] = [Vector2(-e.half, e.half)]
	for q in R:
		if q == e.q or q.loose: continue
		var floor_ := q.K.fam in ["F", "f"]
		if not floor_ and (all or q.K.fam != "U" or not _clash(k, look, q.k, q.v)) or absf(q.y - e.at.y) > (0.15 if floor_ else 0.06): continue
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

## A panel hangs on a floor if its line is one of the floor's edges, with the floor on its inner side. One that stands or lies at a foot belongs to the wall there, a doorstep to its door; a row of field stones to a floor's edge as well.
static func hangs(u: Build.Piece, q: Build.Piece) -> bool:
	if absf(q.y - u.y) > 0.06: return false
	if q.K.fam == "W": return at_foot(u.k, u.v) and q.k != "gate" and (q.k == "door") == (number(u.k, u.v) == DOORSTEP) and _in_line(u, q)
	if not q.k in HOSTS or at_foot(u.k, u.v) and number(u.k, u.v) != ROW: return false
	var mid := (u.K.s[0] + u.K.s[1]) / 2.0
	return _in(q, u.X * (mid - Vector3(0, 0, 0.12))) and not _in(q, u.X * (mid + Vector3(0, 0, 0.12)))

static func _in(q: Build.Piece, w: Vector3) -> bool:
	var l := q.inv * w
	return absf(l.x - q.K.ox) < q.K.dx and l.z > minf(q.K.dz0, q.K.dz1) and l.z < maxf(q.K.dz0, q.K.dz1)

## A panel's line is that wall's, and most of it lies along it.
static func _in_line(u: Build.Piece, q: Build.Piece) -> bool:
	if u.at.distance_squared_to(q.at) > 9.0 or absf(sin(q.a - u.a)) > 0.05: return false
	var l := q.inv * (u.X * ((u.K.s[0] + u.K.s[1]) / 2.0))
	return absf(l.z) < 0.06 and l.x > q.K0.s[0].x and l.x < q.K0.s[1].x

## The wall at whose foot it is.
static func _wall_of(p: Build.Piece, R: Array[Build.Piece]) -> Build.Piece:
	for q in R: if q.K.fam == "W" and absf(q.y - p.y) < 0.06 and _in_line(p, q): return q
	return null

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
	if at_foot(p.k, p.v):
		_at_foot(p)
		return
	var g := gap(p.X, p.K.s[0].x, p.K.s[1].x, 0.25 if stone(p.k) else 0.06)
	p.deep = PackedFloat32Array([clampf(ceilf((g.y + INTO) / STEP) * STEP, STEP, 5.5), g.x, g.y])
	p.K = kind(p.k, p.K.cut, p.deep[0])
	Build._fit_boxes(p)

# ---- at the foot of a wall

const THICK := {"logs": 0.15, "logBig": 0.18}      ## half as thick as a wall is at its foot; of any other of wood Dress.OUTSIDE,
const OF_STONE := 0.27                              ## and of one of stone
const FLAT := 0.6                                   ## the laid stone is narrower at a wall's foot than under a floor, or it were a bench: so much of what it is there

## How far before that wall's line, toward out, stands the middle of what is there (n: which of FORMS): of laid stone, of a panel of wood, of a row. Where there is no wall it is as before one of boards.
static func _before(n: int, w: Build.Piece, out: Vector3) -> float:
	var thick: float = Dress.OUTSIDE if w == null else OF_STONE if w.k in Joinery.STONES else THICK.get(Opening.like(w), Dress.OUTSIDE)
	return (thick + 0.028 if n == LAID else thick + 0.02 if n < LAID else maxf(0.14, thick + 0.03)) + (Dress.out(w) * signf(w.X.basis.z.dot(out)) if w != null else 0.0)

## Where it stands before its wall, how far past the corners it goes to meet the next one, and how the ground lies there: deep is [how deep it goes from its top, how far down it is at the highest place and at the lowest, its two ends,
## how far before its line, and the ground at both ends].
static func _at_foot(p: Build.Piece) -> void:
	var n := number(p.k, p.v)
	if p.loose:      # it lies in the middle of where he looks, along the ground if it is on it, and has nothing to do with what is about
		_lies(p, n)
		return
	var R := Build.near(p.x, p.z, 3.6)
	var w := _wall_of(p, R)
	var z := _before(n, w, p.X.basis.z)
	var x := [p.K.s[0].x, p.K.s[1].x]
	if n != DOORSTEP and w != null: for i in 2: x[i] += (1.0 if i else -1.0) * _past(p, w, i, z, n, R)
	var l := p.X * Vector3(x[0], 0, z)
	var r := p.X * Vector3(x[1], 0, z)
	var ya := snappedf(Build.ground_at(l.x, l.z) - p.y, 0.02)
	var yb := snappedf(Build.ground_at(r.x, r.z) - p.y, 0.02)
	var g := gap(p.X, x[0], x[1], z + 0.1)
	var up := UP + STEP * ceilf(maxf(0.0, maxf(ya, yb) - 0.14) / STEP)
	p.deep = PackedFloat32Array([0.25 if n >= ROW else clampf(ceilf((g.y + up + INTO) / STEP) * STEP, STEP, 5.5), g.x, g.y, snappedf(x[0], 0.01), snappedf(x[1], 0.01), snappedf(z, 0.01), ya, yb, up])
	p.K = _foot_kind(p.k, p.v, p.K.cut, p.deep)
	Build._fit_boxes(p)

static func _lies(p: Build.Piece, n: int) -> void:
	var z := -0.22 if n == DOORSTEP else 0.0
	var g := [0.0, 0.0]
	var on := Build.ground_at(p.x, p.z)
	if absf(p.y - on) < 0.6 and not Build._on_deck(p):
		for i in 2:
			var w := p.X * Vector3(p.K.s[i].x, 0, z)
			g[i] = snappedf(clampf(Build.ground_at(w.x, w.z) - on, -1.0, 1.0), 0.02)
	p.deep = PackedFloat32Array([0.25, 0.0, 0.0, p.K.s[0].x, p.K.s[1].x, z, g[0], g[1], UP])
	p.K = _foot_kind(p.k, p.v, p.K.cut, p.deep)
	Build._fit_boxes(p)

## How much longer it is than its wall at one end (0 its left as one sees it from outside, 1 its right), so that it meets the one round the corner as far out as both stand; less than nothing where the house goes round a corner inward.
static func _past(p: Build.Piece, w: Build.Piece, i: int, z: float, n: int, R: Array[Build.Piece]) -> float:
	var at := p.X * p.K.s[i]
	if minf(Timbers._flat(w.X * w.K0.s[0], at), Timbers._flat(w.X * w.K0.s[1], at)) > Timbers.NEAR: return 0.0      # it ends before its wall does
	if n < LAID and _at_post(p, at, R): return 0.0
	var way := p.X.basis.x * (1.0 if i else -1.0)
	var out := p.X.basis.z
	var most := -9.0
	var o := 0.0
	for q in R:
		if q == w or q.K.fam != "W" or absf(q.y - p.y) > 0.06: continue
		var F := [q.X * q.K0.s[0], q.X * q.K0.s[1]]
		var j := 0 if Timbers._flat(F[0], at) < Timbers._flat(F[1], at) else 1
		if Timbers._flat(F[j], at) > Timbers.NEAR: continue
		var u: Vector3 = F[1 - j] - F[j]
		u.y = 0.0
		u = u.normalized()
		var s := u.dot(out)
		if s <= most or u.dot(way) < -0.9: continue
		most = s
		var its := _before(n, q, Vector3(-u.z, 0, u.x) * (1.0 if i else -1.0))      # the side of it that looks out
		if absf(s) < 0.05: o = 0.06 if z > its + 0.05 else 0.0      # in line with it; pushed out farther than that one it covers the boards that close it there
		else: o = clampf((its - z * u.dot(way)) / -s, -0.9, 0.9)
	return o if most > -8.0 or w.out == 0 else 0.06

## A post of his own stands there: a panel of wood ends against it, and needs none itself.
static func _at_post(p: Build.Piece, at: Vector3, R: Array[Build.Piece]) -> bool:
	for q in R: if q.K.fam == "P" and Timbers._flat(q.at, at) < Timbers.NEAR and q.y < p.y + UP - TOP and q.y + q.K.s[1].y > p.y + 0.2: return true
	return false

static func _foot_kind(k: String, v: int, c: Fit.Cut, D: PackedFloat32Array) -> Build.Kind:
	var key := "%s %d %s %s" % [k, v, c.row() if c else "", D]
	if _kinds.has(key): return _kinds[key]
	if _kinds.size() > KEPT * 2: _kinds = {}
	var n := number(k, v)
	var hi := maxf(D[6], D[7]) + 0.26
	var lo := minf(D[6], D[7]) - 0.05
	var K := _kind_of(k, c)
	if n == ROW: Fit._box(K, Vector3((D[3] + D[4]) / 2.0, (hi + lo) / 2.0, D[5]), Vector3((D[4] - D[3]) / 2.0, (hi - lo) / 2.0, 0.15))
	elif n == DOORSTEP: Fit._box(K, Vector3((D[3] + D[4]) / 2.0, _step_at(D) - 0.02, D[5] + 0.28), Vector3(0.62, 0.13, 0.33))
	else: Fit._box(K, Vector3((D[3] + D[4]) / 2.0, D[8] - (D[0] + TOP) / 2.0, D[5] + (0.0 if stone(k) else 0.035)), Vector3((D[4] - D[3]) / 2.0, (D[0] - TOP) / 2.0, FACE * FLAT if stone(k) else 0.05))
	K.r = Vector3(maxf(-D[3], D[4]) + 0.3, maxf(D[8], D[0]), D[5] + 0.3).length()
	_kinds[key] = K
	return K

## How high over the door's foot the doorstep lies: on the ground, and never so high that he has to step up on it from within.
static func _step_at(D: PackedFloat32Array) -> float: return clampf((D[6] + D[7]) / 2.0, -0.3, -0.02)

## One of a kind for so much room, without a body yet.
static func _kind_of(k: String, c: Fit.Cut) -> Build.Kind:
	var O: Build.Kind = Build.KIND[k] if c == null else Fit.kind(k, c)
	var K := Build.Kind.new()
	for q in O.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, O.get(q.name))
	K.box_inv = []
	K.box_half = PackedVector3Array()
	return K

static func kind(k: String, c: Fit.Cut, deep: float) -> Build.Kind:
	var key := "%s %s %.2f" % [k, c.row() if c else "", deep]
	if _kinds.has(key): return _kinds[key]
	var K := _kind_of(k, c)
	var x0 := K.s[0].x
	var x1 := K.s[1].x
	Fit._box(K, Vector3((x0 + x1) / 2.0, -(deep + TOP) / 2.0, 0.0 if stone(k) else 0.035), Vector3((x1 - x0) / 2.0, (deep - TOP) / 2.0, 0.25 if stone(k) else 0.05))
	K.r = Vector2(maxf(-x0, x1) + 0.3, deep).length()
	_kinds[key] = K
	return K

# ---------------------------------------------------------------- where he means

## What of FORMS there can be at a place, each as [its kind, its v there]. e: an open part of a floor's edge, x how far it goes; q: that floor, or null; w: the wall on that line, or null; g: how far down it is there. Before a door on the ground
## lies the stone and nothing else, for one goes in there; under a floor with a door over its edge the stone goes before the panel.
static func _forms(e: Rim, x: Vector2, q: Build.Piece, w: Build.Piece, foot: Rim, g: Vector2, R: Array[Build.Piece]) -> Array:
	var o := []
	var door := w != null and w.K0.leaf
	var under := q != null and g.y >= LEAST
	var stands := foot != null and not door
	if under or stands:
		var raised := stands and (not under or _goes_on(e, x, R))
		for n in LAID + 1: o.append([FORMS[n][0], FORMS[n][1] + (RAISED if raised else 0)])
	if not door and (foot != null or q != null and g.y > LOW and g.x < MOST): o.append(FORMS[ROW])
	if foot != null and w.k == "door" and minf(_ground(foot).x, _ground(foot).y) > -0.42: o.append(FORMS[DOORSTEP])
	return o

## Whether the panel beside it in the same line stands at the wall's foot: then this one does too, though it might hang.
static func _goes_on(e: Rim, x: Vector2, R: Array[Build.Piece]) -> bool:
	for q in R: if q.K.fam == "U" and q.v >= RAISED and absf(q.y - e.at.y) < 0.06 and cos(q.a - e.a) > 0.95:
		for i in 2: if Timbers._flat(q.X * q.K.s[i], e.at + e.way * (x.x if i else x.y)) < Timbers.NEAR: return true
	return false

## Which of them it is: as he has chosen with the wheel, and where that cannot be what is like it: the stone before a door, field stones at a foot. Until he has turned it: as the last one laid near there, else boards under a floor and field
## stones at a wall's foot. -1: nothing of his choice goes there. A panel he has taken up (moved.gd) stays what it is.
static func _pick(L: Array, w: Build.Piece, R: Array[Build.Piece]) -> int:
	var N := L.map(func(f: Array) -> int: return number(f[0], f[1]))
	if Moved.on(): return N.find(number(Moved.rows[0][1][0], Moved.v))
	var n: int = Looks.chosen[TILE][0] if Looks.chosen.has(TILE) else -1
	if n < 0:
		var last := -1
		for q in R: if q.K.fam == "U" and q.id > last and number(q.k, q.v) in N:
			last = q.id
			n = number(q.k, q.v)
	if n in N: return N.find(n)
	if n < 0 and N[0] == 0 and L[0][1] < RAISED: return 0
	if n < ROW and w == null: return -1
	return maxi(N.find(ROW), N.find(DOORSTEP))

## The wall over a place on an edge.
static func _wall_on(e: Rim, u: float, R: Array[Build.Piece]) -> Build.Piece:
	var at := e.at + e.way * u
	for q in R:
		if q.K.fam != "W" or absf(q.y - e.at.y) > 0.06 or absf(sin(q.a - e.a)) > 0.05: continue
		var l := q.inv * at
		if absf(l.z) < 0.06 and l.x > q.K0.s[0].x - 0.02 and l.x < q.K0.s[1].x + 0.02: return q
	return null

## The open edge of a floor, or the foot of a wall, that lies nearest his look: how far from it the look passes the upright field under it, down to the ground. From outside, from under the floor, or down over the edge from on top.
static func aim(K: Build.Kind, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, was: Snap.Ghost) -> Snap.Ghost:
	if Points.pick >= 0: return _by_hand(K, Points.aim(K, at, o, d, him, 0.0), a if a != null else 0.0, him)
	var chest := him + Vector3.UP
	var best: Snap.Ghost = null
	var full: Snap.Ghost = null          # one where there is such already
	var near_full := Snap.SIDES
	var m := Snap.SIDES
	var from := maxf(0.0, (chest - o).dot(d))
	var mid := o + d * (from + minf(at.t + 2.0, from + Snap.REACH)) / 2.0
	var R := Build.near(mid.x, mid.z, absf(minf(at.t + 2.0, from + Snap.REACH) - from) / 2.0 + 3.0)
	for q in R:
		var floor_ := q.k in HOSTS
		if not floor_ and q.K.fam != "W": continue
		var some: Array[Build.Piece] = []
		var E: Array = edges(q) if floor_ else [_line_of(q, o)]
		for e: Rim in E:
			if e.at.distance_to(chest) > Snap.REACH + 2.0: continue
			# no part of an edge is nearer his look than the whole of it: most need no closer look
			var up := 0.0 if floor_ else UP
			if _off(at, o, d, e.at + Vector3(0, up, 0), e, e.half, e.at.y - maxf(Build.ground_at(e.at.x, e.at.z), e.at.y - MOST) + 1.0 + up) - 0.12 >= maxf(m, near_full): continue
			if some.is_empty(): some = Build.near(q.x, q.z, 3.2)
			if not floor_:
				e = foot_of(q, some, him)
				if e == null or some.any(func(f: Build.Piece) -> bool: return f.k in HOSTS and absf(f.y - e.at.y) < 0.06 and _has_edge(f, e)): continue      # a floor's edge lies in that line: it is asked there
			for i in open(e, some, true):
				var c := e.at + e.way * (i.x + i.y) / 2.0
				var half := (i.y - i.x) / 2.0
				var g := gap(Transform3D(Basis(Vector3.UP, e.a), c), -half, half, 0.06)
				var off := _off(at, o, d, c + Vector3(0, up, 0), e, half, c.y - maxf(Build.ground_at(c.x, c.z), c.y - MOST) + up)
				var w := q if not floor_ else _wall_on(e, (i.x + i.y) / 2.0 + clampf(_along, -half + 0.02, half - 0.02), some)
				var foot: Rim = e if not floor_ else foot_of(w, some, him) if w != null else null
				if foot != null and cos(foot.a - e.a) < 0.9: foot = null
				if floor_ and foot != null: off = minf(off, _off(at, o, d, c + Vector3(0, UP, 0), e, half, UP))
				var L := _forms(e, i, q if floor_ else null, w, foot, g, some)
				if L.is_empty(): continue
				var one := _pick(L, w, some)
				if one < 0: continue
				var k: String = L[one][0]
				var v: int = L[one][1]
				var on := e
				var part := i
				if at_foot(k, v) and foot != null:      # as long as its wall, whatever the floor is
					on = foot
					part = Vector2(-foot.half, foot.half)
				var there := false
				for j in open(on, some, false, k, v):
					if j.y < part.x + 0.04 or j.x > part.y - 0.04: continue
					var s := Vector2(maxf(j.x, part.x), minf(j.y, part.y))
					there = there or s.is_equal_approx(part)
					var to := on.at + on.way * (s.x + s.y) / 2.0
					var by := off if s.is_equal_approx(i) else _off(at, o, d, to, on, (s.y - s.x) / 2.0, to.y - maxf(Build.ground_at(to.x, to.z), to.y - MOST))
					if was != null and was.held and was.at().distance_squared_to(to) < 0.0025 and cos(was.a - on.a) > 0.9: by -= 0.12
					if by >= m: continue
					m = by
					best = _ghost(k, v, L, to, on.a, (s.y - s.x) / 2.0)
					best.h = 0.0 if not at_foot(k, v) and g.y > MOST else maxf(1.0, q.h - K.loss)
					best.e = maxf(0.0, by)
				if not there and off < near_full:
					near_full = off
					full = _ghost(k, v, L, on.at + on.way * (part.x + part.y) / 2.0, on.a, (part.y - part.x) / 2.0)
	if full != null and (best == null or near_full < 0.25 and near_full < m - 0.3):
		full.taken = true
		return full
	if best != null: return best
	var n: int = Looks.chosen[TILE][0] if Looks.chosen.has(TILE) else 0
	var free := _ghost(FORMS[n][0], FORMS[n][1], [], Vector3(at.x, at.y + (1.0 if at.ground and n < ROW else 0.0), at.z), atan2(him.x - at.x, him.z - at.z), 1.0)
	free.held = false
	return free

## The line of a wall as seen from o, before it is asked whether anything can stand there.
static func _line_of(w: Build.Piece, o: Vector3) -> Rim:
	var e := Rim.new()
	e.q = w
	e.a = w.a + (0.0 if (w.inv * o).z >= 0.0 else PI)
	e.at = w.X * Vector3((w.K0.s[0].x + w.K0.s[1].x) / 2.0, 0, 0)
	e.half = (w.K0.s[1].x - w.K0.s[0].x) / 2.0
	e.way = Vector3(cos(e.a), 0, -sin(e.a))
	e.out = Vector3(sin(e.a), 0, cos(e.a))
	return e

static func _has_edge(f: Build.Piece, e: Rim) -> bool:
	return edges(f).any(func(r: Rim) -> bool: return cos(r.a - e.a) > 0.99 and absf((r.at - e.at).dot(e.out)) < 0.06 and absf((r.at - e.at).dot(e.way)) < r.half)

static func _ghost(k: String, v: int, L: Array, c: Vector3, a: float, half: float) -> Snap.Ghost:
	var g := Snap._ghost(k, c, a, 0.0)
	g.v = v
	g.kinds = L
	g.held = true
	if half < 0.98:
		g.cut = Fit.Cut.new()
		g.cut.x0 = snappedf(-half, 0.001)
		g.cut.x1 = snappedf(half, 0.001)
	return g

static var _along := 0.0      ## where along the edge that was last asked for the look passes, from its middle

static func _off(at: Snap.Sight, o: Vector3, d: Vector3, c: Vector3, e: Rim, half: float, deep: float) -> float:
	var v := c - o
	var n := d.dot(e.out)
	var on := Vector3(at.x, at.y, at.z)
	var u := clampf((on - c).dot(e.way), -half, half)
	_along = u
	# from on top, or from within: how near the edge itself is what he looks at
	var by := (on - c - e.way * u).length() * 0.8 + 0.30
	if n > -0.04: return by + (0.0 if at.p != null and at.y > c.y - 0.3 else 0.35)
	var t := v.dot(e.out) / n
	if t < 0.4: return by + 0.5
	var w := o + d * t - c
	_along = clampf(w.dot(e.way), -half, half)
	var aside := maxf(0.0, absf(w.dot(e.way)) - half)
	var over := maxf(w.y, maxf(0.0, -w.y - deep))
	var m := Vector2(aside, over).length() + t * 0.01
	if t > at.t + 0.5 and at.p != null: m += (t - at.t - 0.5) * 0.55      # behind what he looks at
	return minf(m, by)

## Held by one of its points (Q): that point stands at a point of a floor or of a wall's foot, and the panel covers what it then reaches of the edge there. So one covers half of an edge, or leaves room for a way in.
static func _by_hand(K: Build.Kind, g: Snap.Ghost, turned: float, him: Vector3) -> Snap.Ghost:
	if not g.held:
		g.h = 0.0
		return g
	var at: Vector3 = Points.goes
	var x := Points.of(K)[Points.pick].x
	var best := 9.0
	var o := _ghost(g.k, 0, [], g.at(), g.a, 1.0)
	for q in Build.near(at.x, at.z, 2.4):
		if not q.k in HOSTS and q.K.fam != "W" or absf(q.y - at.y) > 0.06: continue
		var R := Build.near(q.x, q.z, 3.2)
		var E: Array = edges(q) if q.k in HOSTS else [foot_of(q, R, him)]
		for e: Rim in E:
			if e == null: continue
			var l := at - e.at
			if absf(l.dot(e.out)) > 0.06 or absf(l.dot(e.way)) > e.half + 0.06: continue
			var from := l.dot(e.way) - x
			var w := q if q.K.fam == "W" else _wall_on(e, clampf(from, -e.half + 0.05, e.half - 0.05), R)
			var foot: Rim = e if q.K.fam == "W" else foot_of(w, R, him) if w != null else null
			var under := gap(Transform3D(Basis(Vector3.UP, e.a), e.at), -e.half, e.half, 0.06)
			var L := _forms(e, Vector2(-e.half, e.half), q if q.k in HOSTS else null, w, foot, under, R)
			var one := _pick(L, w, R) if L else -1
			if one < 0: continue
			for i in open(e, R, false, L[one][0], L[one][1]):
				var x0 := maxf(i.x - from, -1.0)
				var x1 := minf(i.y - from, 1.0)
				if x1 - x0 < Fit.LEAST or number(L[one][0], L[one][1]) == DOORSTEP and x1 - x0 < 1.9: continue
				var off := 1.0 - cos(e.a - turned) + (2.0 - x1 + x0) * 0.2
				if off >= best: continue
				best = off
				o = _ghost(L[one][0], L[one][1], L, at - e.way * x, e.a, 1.0)
				if x0 > -0.98 or x1 < 0.98:
					o.cut = Fit.Cut.new()
					o.cut.x0 = snappedf(x0, 0.001) if x0 > -0.98 else -9.0
					o.cut.x1 = snappedf(x1, 0.001) if x1 < 0.98 else 9.0
				under = gap(Transform3D(Basis(Vector3.UP, e.a), o.at()), x0, x1, 0.06)
				o.h = 0.0 if not at_foot(o.k, o.v) and (under.y > MOST or under.y < LEAST) else maxf(1.0, q.h - K.loss)
	o.held = best < 9.0
	o.e = g.e
	return o

## Why what stands at the foot of a wall he has taken up cannot come along to where he sets it down; "": it can.
static func no_room(p: Build.Piece) -> String:
	if p.loose: return ""
	var R := Build.near(p.x, p.z, 3.6)
	var w := _wall_of(p, R)
	return "" if w != null and foot_of(w, R, p.X * Vector3(0, 0, 1)) != null else Why.say("far")

## Which of FORMS he lays where he lays one freely (X, Snap.loosely): the one he has chosen, or the one he has taken up.
static func _loose() -> int: return number(Moved.rows[0][1][0], Moved.v) if Moved.on() else Looks.chosen[TILE][0] if Looks.chosen.has(TILE) else 0

## How high over where he looks its own place is then: what covers hangs a metre down to it, what lies on the ground lies there.
static func loose_up() -> float: return 1.0 if _loose() < ROW else 0.0

static func loosely(g: Snap.Ghost) -> void:
	var f: Array = FORMS[_loose()]
	g.k = f[0]
	g.v = f[1]
	g.kinds = FORMS

## Why it cannot be there.
static func why(g: Snap.Ghost) -> String:
	if not g.taken: return Why.say("far") if g.held else Why.say("needs", "edge")
	var on: Build.Piece = null
	for q in Build.near(g.x, g.z, 2.4): if q.K.fam == "U" and cos(q.a - g.a) > 0.9 and (on == null or q.at.distance_squared_to(g.at()) < on.at.distance_squared_to(g.at())): on = q
	return Why.say("same", "", [on] if on != null else [])

# ---------------------------------------------------------------- what stops him

## The walls it is: [from x, to x, their foot, their top, how far before its line, half as thick as they are]. None for a row of stones or a doorstep, nor under a floor he steps up on; lower behind a stair, so that he comes up it.
static func walls(p: Build.Piece) -> Array:
	if number(p.k, p.v) >= ROW or p.deep.is_empty() or p.v < RAISED and p.deep[2] < BLOCKS: return []
	var thick := 0.25 if stone(p.k) else 0.05
	if p.v >= RAISED: return [[p.deep[3], p.deep[4], p.deep[8] - p.deep[0], p.deep[8] - TOP, p.deep[5] + (0.0 if stone(p.k) else 0.035), FACE * FLAT if stone(p.k) else thick]]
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
	return L.filter(func(i: Array) -> bool: return i[3] > i[2] + 0.05).map(func(i: Array) -> Array: return i + [0.0 if stone(p.k) else 0.035, thick])

## A stair comes straight up to an edge that is covered, from outside: not along it, not through it, not behind it.
static func for_a_stair(f: Build.Piece, R: Array[Build.Piece]) -> float:
	var good := 0.0
	for q in R:
		if q.K.fam != "U" or at_foot(q.k, q.v): continue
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
	if p.loose: return o
	for i in 2:
		var at := p.X * p.K.s[i]
		for q in R:
			if q == p or q.loose or q.K.fam != "U" or stone(q.k) != stone(p.k) or absf(q.y - p.y) > 0.06 or at_foot(q.k, q.v) != at_foot(p.k, p.v) or (number(q.k, q.v) >= ROW) != (number(p.k, p.v) >= ROW): continue
			if minf(Timbers._flat(q.X * q.K.s[0], at), Timbers._flat(q.X * q.K.s[1], at)) > Timbers.NEAR: continue
			var line := cos(q.a - p.a) > 0.95
			if line and p.deep.size() > 5 and q.deep.size() > 5 and maxf(absf(p.deep[5] - q.deep[5]), absf(p.deep[8] - q.deep[8])) > 0.05: continue      # one of the two walls is pushed, or it stands higher
			if not stone(p.k):
				if q.id < p.id: o[i] = BARE if line else SIDE
			elif line: o[i] = OWN
			elif o[i] == FREE:
				var in_ := (q.X * ((q.K.s[0] + q.K.s[1]) / 2.0) - at).dot(p.X.basis.z) < 0.0      # the house's own corner; where the house goes round one, they run into each other
				o[i] = (FIRST if p.id < q.id else SECOND) if in_ else AGAINST
		if p.v >= RAISED and not stone(p.k) and _at_post(p, at, R): o[i] = BARE
		if stone(p.k) and o[i] == FREE and not at_foot(p.k, p.v):      # a wall of stone as high goes off to the side there: the two are bonded as two walls are
			for q in R:
				if q.K.fam != "W" or not Masonry.is_(q) or absf(q.y + Masonry.HIGH[3] - p.y) > 0.06: continue
				var E := Joinery.ends(q)
				var j := 0 if Timbers._flat(E[0], at) < Timbers._flat(E[1], at) else 1
				if Timbers._flat(E[j], at) > 0.0036: continue
				var off := (E[1 - j] - at).normalized().dot(p.X.basis.z)
				if absf(off) > 0.9: o[i] = AGAINST if off > 0.0 else FIRST if p.id < q.id else SECOND_OVER if Masonry.mirrored(q) else SECOND
	return o

# ---------------------------------------------------------------- laid out

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if at_foot(p.k, p.v): return _shape_at_foot(p) if p.deep.size() > 5 else shape(p.k, p.v)
	if p.deep.is_empty(): settle(p)
	return mesh(p.k, p.v, _no(p.at), p.K.s[0].x, p.K.s[1].x, p.deep[0], p.ends.x, p.ends.y)

## Which of the two (of the rows: of the three): no two side by side alike.
static func _no(at: Vector3, of := 2) -> int: return posmod(floori(at.x / 2.0 + 0.01) + floori(at.z / 2.0 + 0.01), of)

## The piece by itself, for the board and for his hand where it has no place.
static func shape(k: String, v := 0) -> ArrayMesh:
	var n := number(k, v)
	if n >= ROW: return _as("footStep" if n == DOORSTEP else "footRow0", Transform3D.IDENTITY)
	return mesh(k, v % 4 if not stone(k) else 0, v % 2, -1.0, 1.0, 1.25, FREE if stone(k) else OWN, FREE if stone(k) else OWN)

## What stands or lies at a foot, laid out for the room and the ground there: a row is drawn along the slope as it is, its stones upright; a panel is what it is under a floor, knee high before the wall.
static func _shape_at_foot(p: Build.Piece) -> ArrayMesh:
	var D := p.deep
	var n := number(p.k, p.v)
	var mid := (D[3] + D[4]) / 2.0
	var half := (D[4] - D[3]) / 2.0
	if n == DOORSTEP: return _as("footStep", Transform3D(Basis.IDENTITY, Vector3(mid, _step_at(D), D[5] + 0.16)))
	if n == ROW: return _as("footRow%d" % _no(p.at, 3), Transform3D(Basis(Vector3(half, (D[7] - D[6]) / 2.0, 0), Vector3.UP, Vector3.BACK), Vector3(mid, (D[6] + D[7]) / 2.0, D[5])))
	if not stone(p.k): return _moved(mesh(p.k, p.v % 4, _no(p.at), D[3], D[4], D[0], p.ends.x, p.ends.y), Transform3D(Basis.IDENTITY, Vector3(0, D[8], D[5])))
	# laid stone: at a corner of the house the first goes on past the other and shows its end, and that one ends against it
	var x := [D[3], D[4]]
	var how := [FREE, FREE]
	for i in 2:
		var on := (D[4] - p.K.s[1].x) if i else p.K.s[0].x - D[3]      # so far past its wall's end
		var e := p.ends.y if i else p.ends.x
		if e == OWN: how[i] = OWN
		elif e == SECOND or on < -0.05: how[i] = AGAINST
		elif on > 0.07: x[i] += (FACE * FLAT - 0.01) * (1.0 if i else -1.0)
	var w: float = x[1] - x[0]
	var s := maxf(1.0, w / 2.0)      # its stones are laid for two metres, and drawn out where it goes round a corner
	return _moved(mesh(p.k, 0, _no(p.at), -w / s / 2.0, w / s / 2.0, D[0], how[0], how[1]), Transform3D(Basis.from_scale(Vector3(s, 1, FLAT)), Vector3((x[0] + x[1]) / 2.0, D[8], D[5])))

## One of the shapes that are whole as they are, drawn out and set so.
static func _as(name_: String, X: Transform3D) -> ArrayMesh: return _moved(Shades.mesh(name_), X)

static func _moved(from: ArrayMesh, X: Transform3D) -> ArrayMesh:
	var key := "%d %s" % [from.get_instance_id(), X]
	if _made.has(key): return _made[key]
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	var a := from.surface_get_arrays(0)
	a[Mesh.ARRAY_VERTEX] = X * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var T := X.basis.inverse().transposed()
	if not T.is_equal_approx(Basis.IDENTITY): for i in N.size(): N[i] = (T * N[i]).normalized()
	a[Mesh.ARRAY_NORMAL] = N
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

static func names() -> Array:
	var o := []
	for l: String in LETTER: for n in 2: o.append("joined.skirt%s%d" % [l, n])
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
	if stone(k):      # in the courses of the walls of stone; what lies behind its end stones goes no deeper than they do
		o = Footing.face(no, x0, x1, _laid(l, x1 - x0), _laid(r, x1 - x0), roundi(deep / STEP), true).duplicate()
		o[0] = Footing.no_lower(o[0], -deep - 0.05)
	else: _wood(o, name_, v, x0, x1, deep, l, r)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	for i in 4: a[[Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX][i]] = o[i]
	m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

## How a foot of stone ends, as footing.gd has it.
static func _laid(how: int, wide: float) -> int:
	return Footing.SHOWS if how == FREE or wide < 1.0 and how != OWN else Footing.TURNS if how == FIRST else Footing.TURNS_TO if how == SECOND else Footing.TURNS_OVER if how == SECOND_OVER else Footing.GOES_ON if how == OWN else Footing.ENDS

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
	var full := w > 1.97 and w < 2.03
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
		else:
			off = mid
			s = maxf(1.0, w / 2.0)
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
