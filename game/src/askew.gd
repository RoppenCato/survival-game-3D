class_name Askew
## Where walls do not meet square (a round tower is eight of them, each turned an eighth from the last; Robin, 2026-12-31: "Try to think what would improve castle builds"): a floor ends at the wall that crosses it, whatever way that
## stands, a slope of a roof on such walls narrows from the corners up to the middle, where all of them meet in a point; and the next wall of a round goes on as the last ones turned. No piece of its own: it is what Fit does with any
## gap (fit.gd), with one line on either side that need not go along the piece: Fit.Cut.sides, kept where sides.z + sides.w * z <= x <= sides.x + sides.y * z. The card cuts by it (cutSide in shaders/cut.gdshaderinc).

const LEAST := 0.16              ## a bend is between so much
const MOST := 1.32               ## and so much of a turn (nine and seventy-six degrees): less is as good as straight, more is a corner
const NONE := Vector4(99, 0, -99, 0)
const LAP := 0.012               ## so far two slopes go into each other where they meet: no hairline of sky between them
const FAR := 1.30                ## so much longer than it is made a slope can be drawn out to reach the point of the roof (eight walls ask for 1.21)

# ---------------------------------------------------------------- how walls bend

## How far the way from b to c is turned from that from a to b: + to the left seen from above.
static func _bend(a: Vector3, b: Vector3, c: Vector3) -> float: return wrapf(atan2(b.z - c.z, c.x - b.x) - atan2(a.z - b.z, b.x - a.x), -PI, PI)

static func odd(t: float) -> bool: return absf(t) > LEAST and absf(t) < MOST

static func _stone(q: Build.Piece) -> bool: return q.K.fam == "W"

## The walls that go on from a wall's end j at the same height, with a bend that is no corner: [the wall, its far end, how much it bends as one goes on from this one].
static func on(q: Build.Piece, j: int, R: Array[Build.Piece]) -> Array:
	var K := q.K0 if q.K0 != null else q.K
	var e := q.X * K.s[j]
	var from := q.X * K.s[1 - j]
	var o := []
	for r in R:
		if r == q or not _stone(r) or absf(r.y - q.y) > 0.12: continue
		var L := r.K0 if r.K0 != null else r.K
		for i in 2:
			if (r.X * L.s[i]).distance_squared_to(e) > 0.01: continue
			var far := r.X * L.s[1 - i]
			var t := _bend(from, e, far)
			if odd(t): o.append([r, far, t])
	return o

## The side toward which the walls beside it bend, along its own z: 1 or -1; 0: they do not bend, or one each way. x: how many do.
static func inner(q: Build.Piece, R: Array[Build.Piece]) -> Vector2i:
	var n := 0
	var side := 0.0
	for j in 2:
		for w: Array in on(q, j, R):
			n += 1
			side += signf((q.inv * (w[1] as Vector3)).z)
	return Vector2i(n, int(signf(side)))

## The turns a wall would have that goes on from this corner as the last two bent (Snap._turns): from the free end of a wall, whose other end another bends away from.
static func goes_on(c: Snap.Knot) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	var here: Array[Build.Piece] = []
	for w: Array in c.who:
		if w[0] is Build.Piece and _stone(w[0]) and absf(w[0].y - c.at.y) < 0.1: here.append(w[0])
	if here.size() != 1: return o
	var q := here[0]
	var j := 0 if (q.X * q.K.s[0]).distance_squared_to(c.at) < 0.01 else 1
	for w: Array in on(q, 1 - j, Build.near(q.x, q.z, 3.2)): o.append(q.a - w[2])
	return o

## Whether a wall just laid stands in a bend.
static func bends(p: Build.Piece) -> bool: return _stone(p) and inner(p, Build.near(p.x, p.z, 3.2)).x > 0

## What speaks for a place (less) or against it (more) where walls bend round; nought where all is square (Snap._weigh).
static func weigh(K: Build.Kind, f: Build.Piece, R: Array[Build.Piece]) -> float:
	var o := 0.0
	match K.fam:
		"W":
			var over := false
			for q in R:
				if not _stone(q) or absf(sin(q.a - f.a)) > 0.05 or absf(f.y - q.y - Build.WALL) > 0.1 or Snap._flat(q.at, f.at) > 0.1: continue
				if inner(q, R).x > 0: over = true
			if over: return -0.35      # the round goes on up
			for j in 2:
				var L := on(f, j, R)
				var meet := R.filter(func(q: Build.Piece) -> bool: return _stone(q) and absf(q.y - f.y) < 0.12 and ((q.X * q.K.s[0]).distance_squared_to(f.X * K.s[j]) < 0.01 or (q.X * q.K.s[1]).distance_squared_to(f.X * K.s[j]) < 0.01))
				if L.size() == 1 and meet.size() == 1:
					var q: Build.Piece = L[0][0]
					var i := 0 if (q.X * q.K.s[0]).distance_squared_to(f.X * K.s[j]) < 0.01 else 1
					for w: Array in on(q, 1 - i, R): if absf(w[2] - L[0][2]) < 0.1: o -= 0.25      # as the two before it
				elif meet.size() > 1:      # from a corner of the round that is closed already: hardly into the room, and out of it only where he plainly looks there (a curtain wall goes on from a tower)
					var odd_ := false
					for q: Build.Piece in meet: for r: Build.Piece in meet: if absf(sin(2.0 * (q.a - r.a))) > 0.3: odd_ = true
					var far := f.X * K.s[1 - j]
					if odd_: o += 0.35 if meet.all(func(q: Build.Piece) -> bool: return (q.inv * far).z * inner(q, R).y > 0.02) else 0.10
		"F", "f":
			for q in R:      # never two that lie askew over each other, and rather none beside each other
				if not q.K.fam in ["F", "f"] or absf(q.y - f.y) > 0.12 or absf(sin(2.0 * (q.a - f.a))) < 0.1 or Snap._flat(q.at, f.at) > 2.7: continue
				o = 0.6
				if _area(_both(outline(f.K), _seen(q, f.inv))) > 0.15: return 3.0
		"R", "r", "E":
			var foot := f.X * Vector3(0, 0, K.s[0].z if K.fam != "E" else 0.0)
			var round_ := false
			for q in R:
				if not _stone(q) or absf(q.y + Build.WALL - f.y) > 0.1 or Snap._flat(q.at, f.at) > 3.0: continue
				var way := inner(q, R)
				if way.x == 0: continue
				round_ = true
				if Snap._flat(q.at, foot) > 0.1 or absf(sin(q.a - f.a)) > 0.05: continue
				if K.fam == "E": return -0.35
				return -0.35 if q.X.basis.z.dot(f.X.basis.z) * way.y < 0.0 else 0.5      # it falls out over the wall
			if round_: o += 0.35
	return o

# ---------------------------------------------------------------- shapes on the ground, in a piece's own x and z

static func _area(P: PackedVector2Array) -> float:
	var a := 0.0
	for i in P.size(): a += P[i].cross(P[(i + 1) % P.size()])
	return absf(a) / 2.0

## What of a shape lies where n.p <= d.
static func _clip(P: PackedVector2Array, n: Vector2, d: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in P.size():
		var a := P[i]
		var b := P[(i + 1) % P.size()]
		var u := n.dot(a) - d
		var v := n.dot(b) - d
		if u <= 0.0: o.append(a)
		if u < 0.0 and v > 0.0 or u > 0.0 and v < 0.0: o.append(a.lerp(b, u / (u - v)))
	return o

static func _middle(P: PackedVector2Array) -> Vector2:
	var m := Vector2.ZERO
	for p in P: m += p / P.size()
	return m

## What two shapes without hollows have in common.
static func _both(P: PackedVector2Array, Q: PackedVector2Array) -> PackedVector2Array:
	var m := _middle(Q)
	for i in Q.size():
		if P.size() < 3: break
		var e := Q[(i + 1) % Q.size()] - Q[i]
		if e.length_squared() < 1e-6: continue
		var n := Vector2(e.y, -e.x).normalized()
		if n.dot(m - Q[i]) > 0.0: n = -n
		P = _clip(P, n, n.dot(Q[i]))
	return P

static func _in(Q: PackedVector2Array, p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, Q)

static func box(x0: float, x1: float, z0: float, z1: float) -> PackedVector2Array: return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])

## The two lines of a cut laid to a shape.
static func trim(P: PackedVector2Array, s: Vector4) -> PackedVector2Array:
	if s.x < 98.0: P = _clip(P, Vector2(1, -s.y), s.x)
	if s.z > -98.0: P = _clip(P, Vector2(-1, s.w), -s.z)
	return P

## What a floor covers, in its own measure.
static func outline(K: Build.Kind) -> PackedVector2Array:
	var P := box(K.ox - K.dx, K.ox + K.dx, minf(K.dz0, K.dz1), maxf(K.dz0, K.dz1))
	return trim(P, K.cut.sides) if K.askew else P

## The same in another's measure.
static func _seen(q: Build.Piece, inv: Transform3D) -> PackedVector2Array:
	var X := inv * q.X
	var o := PackedVector2Array()
	for p in outline(q.K):
		var w := X * Vector3(p.x, 0, p.y)
		o.append(Vector2(w.x, w.z))
	return o

## Whether a point is within both lines, or no more than r past them.
static func within(s: Vector4, x: float, z: float, r := 0.0) -> bool:
	return x <= s.x + s.y * z + r * sqrt(1.0 + s.y * s.y) and x >= s.z + s.w * z - r * sqrt(1.0 + s.w * s.w)

# ---------------------------------------------------------------- floors

## The walls that cut a floor there, in its own x and z: [which way is past it, how far out it is, toward which side they bend round (1: that way, -1: the other), whether it goes along the floor's own edges]. One that stands on it, or bears it.
static func _lines(X: Transform3D, half: float, R: Array[Build.Piece]) -> Array:
	var inv := X.affine_inverse()
	var o := []
	for q in R:
		if not _stone(q) or q.y > X.origin.y + 0.3 or q.y + float(q.K.w[0][3] if q.K.w else Build.WALL) < X.origin.y - 0.1 and q.y + Build.WALL < X.origin.y - 0.1: continue
		var K := q.K0 if q.K0 != null else q.K
		var A3 := inv * (q.X * K.s[0])
		var B3 := inv * (q.X * K.s[1])
		var A := Vector2(A3.x, A3.z)
		var B := Vector2(B3.x, B3.z)
		if minf(A.x, B.x) > half - 0.06 or maxf(A.x, B.x) < 0.06 - half or minf(A.y, B.y) > half - 0.06 or maxf(A.y, B.y) < 0.06 - half: continue
		var u := (B - A).normalized()
		var along := minf(absf(u.x), absf(u.y)) < 0.14
		var way := inner(q, R)
		var square := along and way.x == 0
		if square and not _through(q, X, half): continue
		if not along and way.x == 0 and not _joined(q, R): continue
		# how much of it goes through the floor
		var t := Vector2(0, 1)
		for i in 2: t = Fit._within(A[i], B[i], 0.05 - half, half - 0.05, t)
		if (t.y - t.x) * A.distance_to(B) < 0.12: continue
		var n := Vector2(u.y, -u.x)
		var d := n.dot(A)
		if absf(d) < 0.02 and n.x + n.y < 0.0 or d < -0.02:
			n = -n
			d = -d
		var z := inv.basis * q.X.basis.z
		var bends := way.y * int(signf(Vector2(z.x, z.z).dot(n)))
		if o.any(func(l: Array) -> bool: return (l[0] as Vector2).dot(n) > 0.999 and absf(l[1] - d) < 0.03): continue
		o.append([n, d, bends, along, square])
	return o

## A square wall that goes right across a floor laid there, not along its edge, and stands a metre over it at the least: a floor from the one side ends at it, as it would at another floor. (One it lies on, or one that ends below it, it goes over as ever.)
static func _through(q: Build.Piece, X: Transform3D, half: float) -> bool:
	if q.K.w.is_empty() or q.y + float(q.K.w[0][3]) < X.origin.y + 1.0 or absf(sin(2.0 * (q.a - X.basis.get_euler().y))) > 0.1: return false
	var l := X.affine_inverse() * q.at
	var u := l.x if absf(sin(q.a - X.basis.get_euler().y)) > 0.5 else l.z
	return absf(u) < half - 0.12

## A wall askew with others at both its ends: it is part of something, and no lone wall set up slantwise in the middle of a floor.
static func _joined(q: Build.Piece, R: Array[Build.Piece]) -> bool:
	for j in 2:
		var e := q.X * q.K.s[j]
		if not R.any(func(r: Build.Piece) -> bool: return r != q and _stone(r) and absf(r.y - q.y) < 0.12 and Build._by(r, e + Vector3(0, 0.5, 0), 0.1)): return false
	return true

## How a floor is cut by walls that stand askew to it, or go round it: c takes what it finds. False: nothing is left. Of the two sides of such a wall it lies on that which other floors leave free; then where floors lie already beside it;
## then within the round; and else where there is more of it.
static func floor_(K: Build.Kind, X: Transform3D, c: Fit.Cut, R: Array[Build.Piece]) -> bool:
	var half := K.s[1].x
	var near_ := false      # nothing of all this where all is square
	for q in R:
		if (_stone(q) or q.K.askew) and absf(sin(2.0 * (q.a - X.basis.get_euler().y))) > 0.2 or _stone(q) and _through(q, X, half):
			near_ = true
			break
	if not near_: return true
	var L := _lines(X, half, R)
	if L.is_empty(): return true
	var inv := X.affine_inverse()
	var P := box(-half, half, -half, half)
	var F := []
	for q in R:
		if not q.K.fam in ["F", "f"] or absf(q.y - X.origin.y) > 0.12: continue
		var Q := _seen(q, inv)
		if Q.size() > 2: F.append(Q)
	for l: Array in L:
		var n: Vector2 = l[0]
		var d: float = l[1]
		var S := [_clip(P, n, d), _clip(P, -n, -d)]
		if _area(S[0]) < 0.03 or _area(S[1]) < 0.03: continue
		var free := [_free(S[0], F), _free(S[1], F)]
		var beside := [_beside(S[0], F, n, d), _beside(S[1], F, n, d)]
		if l[4] and (minf(beside[0], beside[1]) > 0.1 or maxf(beside[0], beside[1]) < 0.4): continue      # a wall in the midst of a floor, or no floor yet: as ever
		var keep := 0
		if free[0] < 0.05 and free[1] < 0.05: return false
		if free[0] < 0.05 or free[1] < 0.05: keep = 0 if free[0] > free[1] else 1
		elif absf(beside[0] - beside[1]) > 0.3: keep = 0 if beside[0] > beside[1] else 1
		elif l[2] != 0: keep = 1 if l[2] > 0 else 0
		else: keep = 0 if _area(S[0]) >= _area(S[1]) else 1
		P = S[keep]
		if keep:
			n = -n
			d = -d
		if l[3]:      # along the floor's own edges
			if absf(n.x) > 0.5:
				if n.x > 0.0: c.x1 = minf(c.x1, d)
				else: c.x0 = maxf(c.x0, -d)
			elif n.y > 0.0: c.z1 = minf(c.z1, d)
			else: c.z0 = maxf(c.z0, -d)
		elif n.x > 0.0:
			c.sides.x = d / n.x
			c.sides.y = -n.y / n.x
		else:
			c.sides.z = d / n.x
			c.sides.w = -n.y / n.x
	return _area(P) > 0.05

static func _free(P: PackedVector2Array, F: Array) -> float:
	var a := _area(P)
	for Q: PackedVector2Array in F: a -= _area(_both(P, Q))
	return a

## How much of a shape's edges, that along the line apart, other floors lie against.
static func _beside(P: PackedVector2Array, F: Array, n: Vector2, d: float) -> float:
	var m := _middle(P)
	var o := 0.0
	for i in P.size():
		var a := P[i]
		var b := P[(i + 1) % P.size()]
		var long := a.distance_to(b)
		if long < 0.05 or absf(n.dot(a) - d) < 0.02 and absf(n.dot(b) - d) < 0.02: continue
		var out := Vector2((b - a).y, -(b - a).x).normalized()
		if out.dot(a - m) < 0.0: out = -out
		var k := maxi(1, roundi(long / 0.25))
		for j in k:
			var p := a.lerp(b, (j + 0.5) / k) + out * 0.06
			for Q: PackedVector2Array in F:
				if _in(Q, p):
					o += long / k
					break
	return o

## Whether a floor that lies there is no more in the way of this one than its edge: with one of them cut askew their squares may lie over each other.
static func apart(K: Build.Kind, c: Fit.Cut, X: Transform3D, q: Build.Piece) -> bool:
	if not c.askew() and not q.K.askew: return false
	var half := K.s[1].x
	return _area(_both(trim(box(maxf(-half, c.x0), minf(half, c.x1), maxf(-half, c.z0), minf(half, c.z1)), c.sides), _seen(q, X.affine_inverse()))) < 0.03

## The corners of a floor cut askew: its own four, each that is gone moved to where the line meets its edge, and those there are more.
static func corners(P: PackedVector2Array, x0: float, x1: float, z0: float, z1: float) -> PackedVector2Array:
	var o := box(x0, x1, z0, z1)
	var more := PackedVector2Array()
	for p in P: if not Array(o).any(func(q: Vector2) -> bool: return q.distance_squared_to(p) < 0.0004): more.append(p)
	var left := Array(more)
	for i in 4:
		if Array(P).any(func(q: Vector2) -> bool: return q.distance_squared_to(o[i]) < 0.0004): continue
		var L := left if left.size() else Array(P)
		L.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(o[i]) < b.distance_squared_to(o[i]))
		o[i] = L[0]
		left.erase(L[0])
	for p: Vector2 in left: o.append(p)
	return o

## Whether a corner of it is one the line has made: nothing is laid on from there (Snap.add).
static func on_line(K: Build.Kind, s: Vector3) -> bool:
	if not K.askew or not K.fam in ["F", "f"]: return false
	var v := K.cut.sides
	return absf(s.x - v.x - v.y * s.z) < 0.03 or absf(s.x - v.z - v.w * s.z) < 0.03

# ---------------------------------------------------------------- roofs

## How a slope is cut on walls that bend round: at each of its lower corners where the wall under it goes on with a bend inward, by the line halfway between the two.
static func roof(K: Build.Kind, X: Transform3D, c: Fit.Cut, R: Array[Build.Piece]) -> void:
	var inv := X.affine_inverse()
	var foot := K.s[0].z
	for s: float in [-1.0, 1.0]:
		var w := X * Vector3(s, 0, foot)
		var t := 0.0
		var under := false
		for q in R:
			if not _stone(q) or absf(q.y + Build.WALL - w.y) > 0.12: continue
			var L := q.K0 if q.K0 != null else q.K
			for j in 2:
				var e := q.X * L.s[j]
				if absf(e.x - w.x) > 0.1 or absf(e.z - w.z) > 0.1: continue
				var u := inv.basis * (q.X * L.s[1 - j] - e)
				var b := atan2(-u.z, u.x * s)
				if absf(b) > PI - 0.1: under = true      # its own wall
				elif b > LEAST and b < MOST: t = tan(b / 2.0)
		if not under or t == 0.0: continue
		if s > 0.0:
			c.sides.x = 1.0 - t * foot
			c.sides.y = t
		else:
			c.sides.z = t * foot - 1.0
			c.sides.w = -t

## How far from its foot such a slope goes: to the point where its two lines meet, if it can be drawn out so far; else as far as it is made.
static func run(O: Build.Kind, c: Fit.Cut) -> float:
	var full := O.s[0].z - O.s[2].z
	if c.sides.x > 98.0 or c.sides.z < -98.0: return full
	var u := 2.0 / (c.sides.y - c.sides.w)
	return u if u < full * FAR else full

## Whether it ends in a point.
static func pointed(K: Build.Kind) -> bool: return K.askew and K.fam == "R" and K.corner == 0 and K.cut.sides.x < 98.0 and K.cut.sides.z > -98.0 and absf(run(Build.KIND[K.k], K.cut) - 2.0 / (K.cut.sides.y - K.cut.sides.w)) < 0.01

## A slope is drawn out to reach the point, and broader, so that its eaves reach round the corners too: the card cuts off what is too much.
static func stretch(K: Build.Kind) -> Transform3D:
	if K.fam != "R": return Transform3D.IDENTITY
	return _drawn(Build.KIND[K.k], K.cut)

static func _drawn(O: Build.Kind, c: Fit.Cut) -> Transform3D:
	var foot := O.s[0].z
	var f := maxf(1.0, run(O, c) / (foot - O.s[2].z))
	var wide := 1.0 + maxf(c.sides.y if c.sides.x < 98.0 else 0.0, -c.sides.w if c.sides.z > -98.0 else 0.0) * 0.95 * f
	return Transform3D(Basis.from_scale(Vector3(wide, f, f)), Vector3(0, 0, foot * (1.0 - f)))

## The two lines as the card is told them: in the measure of the shape before it is drawn out.
static func card(k: String, c: Fit.Cut) -> Vector4:
	if not c.askew() or Build.KIND[k].fam != "R": return c.sides
	var T := _drawn(Build.KIND[k], c)
	var w := T.basis.x.x
	var f := T.basis.z.z
	var o := NONE
	if c.sides.x < 98.0:
		o.x = (c.sides.x + c.sides.y * T.origin.z + LAP) / w
		o.y = c.sides.y * f / w
	if c.sides.z > -98.0:
		o.z = (c.sides.z + c.sides.w * T.origin.z - LAP) / w
		o.w = c.sides.w * f / w
	return o

## Every other slope round a tower is the same in a mirror: where two of them meet the thatch or the sod is as high on the one side as on the other, and no slit between them looks in under it.
static func shape(p: Build.Piece) -> ArrayMesh:
	var t := maxf(p.K.cut.sides.y if p.K.cut.sides.x < 98.0 else 0.0, -p.K.cut.sides.w if p.K.cut.sides.z > -98.0 else 0.0)
	return Eaves._facing(Build.shape_name(p.k, 0), -1.0 if posmod(floori((p.a + 0.01) / (2.0 * atan(t))), 2) else 1.0)
