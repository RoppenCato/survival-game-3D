class_name Fit
## How a piece fits where there is less room than it needs (Robin, 2026-12-28: "the piece molds to fit the gap. So its easier to build and fit things"): boards end where the next wall stands, a wall
## goes up under the slope of the roof, a floor fills what is left between two others, and the last row of thatch closes over the top of a roof from both sides, whatever the gap.
## Fit.at(...) says how much of a piece there is room for; Fit.kind(k, cut) is the kind of piece it then is: its corners, its body, what it stops and what can be walked on. The card
## leaves out what is cut away (CUT in shaders/thing.gdshaderinc). He who builds freely (X, or Shift held) gets every piece whole.

const LEAST := 0.28        ## no piece is narrower than this
const RIDGE_OVER := 1.25   ## the widest gap a ridge lies over
const WIDEST := 4.0        ## a gable fills the half of a hall as wide as this at the most (mine)

## How much of a piece is left, in its own measure.
class Cut:
	var x0 := -9.0
	var x1 := 9.0
	var z0 := -9.0
	var z1 := 9.0
	var top := Vector4(99, 0, 99, 0)     ## it ends under y = x + y * x and under y = z + w * x
	var peak := NAN                      ## both slopes of a roof in one piece: where along it its top is
	var wide := 0.0                      ## a ridge over a gap so wide
	var sides := Askew.NONE              ## and a line on either side that need not go along it: where walls stand askew (askew.gd)

	func row() -> Array:
		return ([x0, x1, z0, z1, top.x, top.y, top.z, top.w, 9.0 if is_nan(peak) else peak, wide] + ([sides.x, sides.y, sides.z, sides.w] if askew() else [])).map(func(q: float) -> float: return snappedf(q, 0.001))
	func askew() -> bool: return sides != Askew.NONE
	func box() -> Vector4: return Vector4(x0, x1, z0 if is_nan(peak) else peak, z1)
	func whole() -> bool: return x0 < -8.0 and x1 > 8.0 and z0 < -8.0 and z1 > 8.0 and top.x > 98.0 and top.z > 98.0 and is_nan(peak) and wide == 0.0 and not askew()
	## The same seen from the other side: a wall turned half round where it stands.
	func turned() -> Cut:
		var c := Cut.new()
		c.x0 = -x1
		c.x1 = -x0
		c.z0 = -z1
		c.z1 = -z0
		c.top = Vector4(top.z, -top.w, top.x, -top.y)
		c.peak = peak
		c.wide = wide
		if askew(): c.sides = Vector4(-sides.z, sides.w, -sides.x, sides.y)
		return c
	func high(x: float) -> float: return minf(top.x + top.y * x, top.z + top.w * x)
	func twin() -> Cut: return Fit.read(row())
	func same(c: Cut) -> bool: return row() == c.row()

static func read(a: Array) -> Cut:
	var c := Cut.new()
	c.x0 = a[0]
	c.x1 = a[1]
	c.z0 = a[2]
	c.z1 = a[3]
	c.top = Vector4(a[4], a[5], a[6], a[7])
	if a[8] < 8.0: c.peak = a[8]
	c.wide = a[9]
	if a.size() > 13: c.sides = Vector4(a[10], a[11], a[12], a[13])
	return c

static var NO := Cut.new()               ## there is no room for it at all
static var _kinds := {}

# ---------------------------------------------------------------- how much room there is

## What there is room for of a piece laid so, among those near it: null, all of it; NO, nothing. (A piece he has chosen smaller than its kind, sorts.gd, is no more than that to begin with.) own: he sets it by hand or freely, and it ends only where another of its own sort begins: the two are never in each other.
static func at(K: Build.Kind, p: Vector3, a: float, R: Array[Build.Piece], own := false) -> Cut:
	if K.thing != "": return null
	if Build.loosened:      # what he has laid freely cuts nothing
		var firm: Array[Build.Piece] = []
		for r in R: if not r.loose: firm.append(r)
		R = firm
	var c := Cut.new() if K.cut == null else K.cut.twin()
	var X := Transform3D(Basis(Vector3.UP, a), p)
	var some := true
	if K.k == "gate": return null if Gate.room(K, X, R) else NO
	if K.leaf or K.k == "window":      # these are made to one width; what is over the opening ends under a roof as any wall does, and where the opening itself has no room there is no place for them
		some = _between(K, X, c, R, true)
		if not some or (c.x1 if c.x1 < 8.0 else 1.0) - (c.x0 if c.x0 > -8.0 else -1.0) <= 1.88: return NO
		c = Cut.new()
		if own: return null
		if not _under(K, X, c, R): return NO
		if c.x0 > -8.0 or c.x1 < 8.0 or c.whole(): return null
		return c if opens(K.k, c) else NO
	match K.fam:
		"W": some = _between(K, X, c, R, own) and (own or _under(K, X, c, R))
		"E":
			some = _between(K, X, c, R, true)
			if K.k == "rail" and some and not own: _to_slope(K, X, c, R)
		"P": some = own or _over_post(K, X, c, R)
		"B": some = _in_line(X, c, R)
		"F", "f": some = Askew.floor_(K, X, c, R) and _floor(K, X, c, R)
		"R":
			some = own or _roof(K, X, a, c, R)
			if some and is_nan(c.peak): Askew.roof(K, X, c, R)
		"G": some = own or _fill(K, X, c, R)
	if not some: return NO
	return null if c.whole() else c

## A wall ends where another stands in its line, or goes across it; and at the corner of the house, where it would go on past the floor.
static func _between(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece], own := false) -> bool:
	var inv := X.affine_inverse()
	var lo := maxf(-1.0, c.x0)
	var hi := minf(1.0, c.x1)
	var high := _high(K)
	for q in R:
		if q.K.fam != K.fam and not (K.fam == "W" and q.K.fam == "G" and q.K.cut != null) or q.y > X.origin.y + high - 0.3 or q.y + _high(q.K) < X.origin.y + 0.3: continue
		var A := inv * (q.X * q.K.s[0])
		var B := inv * (q.X * q.K.s[1])
		if absf(A.z) < 0.12 and absf(B.z) < 0.12:
			var u0 := minf(A.x, B.x)
			var u1 := maxf(A.x, B.x)
			if u1 <= lo + 0.04 or u0 >= hi - 0.04: continue
			if q.K.fam == "G" and (B.x - hi if B.x > A.x else lo - B.x) > LEAST: continue      # the gable gives way, and ends beside it (Build._give_way)
			if u0 - lo > hi - u1: hi = u0
			else: lo = u1
		elif own: continue
		elif A.z * B.z < 0.0 and minf(absf(A.z), absf(B.z)) > 0.15:
			var u := A.x + (B.x - A.x) * A.z / (A.z - B.z)
			if u < lo + 0.15 or u > hi - 0.15: continue
			if u - lo > hi - u: hi = u
			else: lo = u
		elif minf(absf(A.z), absf(B.z)) < 0.12 and maxf(absf(A.z), absf(B.z)) > 0.5:
			var u := A.x if absf(A.z) < absf(B.z) else B.x
			if u < lo + 0.15 or u > hi - 0.15: continue
			var side := signf(A.z + B.z) * 0.3
			var before := _floored(X * Vector3(u - 0.3, 0, side), R)
			var after := _floored(X * Vector3(u + 0.3, 0, side), R)
			if before and not after: hi = u
			elif after and not before: lo = u
	if hi - lo < LEAST: return false
	if lo > -0.96: c.x0 = lo
	if hi < 0.96: c.x1 = hi
	return true

## A beam ends where another begins in its line.
static func _in_line(X: Transform3D, c: Cut, R: Array[Build.Piece]) -> bool:
	var inv := X.affine_inverse()
	var lo := maxf(-1.0, c.x0)
	var hi := minf(1.0, c.x1)
	for q in R:
		if q.K.fam != "B" or absf(q.y - X.origin.y) > 0.1: continue
		var A := inv * (q.X * q.K.s[0])
		var B := inv * (q.X * q.K.s[1])
		if absf(A.z) > 0.1 or absf(B.z) > 0.1: continue
		var u0 := minf(A.x, B.x)
		var u1 := maxf(A.x, B.x)
		if u1 <= lo + 0.04 or u0 >= hi - 0.04: continue
		if u0 - lo > hi - u1: hi = u0
		else: lo = u1
	if hi - lo < LEAST: return false
	if lo > -0.96: c.x0 = lo
	if hi < 0.96: c.x1 = hi
	return true

static func _high(K: Build.Kind) -> float: return K.s[2].y if K.fam in ["W", "G"] else float(K.w[0][3])

## A gable fills what the slope over it leaves: from the roof's foot up to its top edge, or to what stands there before it, in one piece for either half of a hall. Where he looks under that slope is all one.
static func _fill(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece]) -> bool:
	var m := _pitch(K.k)
	var over := INF      # how high the slope is over its middle: the lowest there is of its pitch that falls the same way
	var L: Array[Vector2] = []
	for q in R:
		var d := q.X.basis.z.dot(X.basis.x)
		if q.K.fam != "R" or absf(_pitch(q.k) - m) > 0.01 or absf(d) < 0.99 or d < 0.0 and q.K.corner != 3: continue
		var A := q.inv * X.origin
		if absf(A.x - q.K.ox) > q.K.dx + 0.1: continue
		var two := q.K.corner == 3      # both slopes in one: the one that falls his way
		var l0 := d * (q.K.oz - A.z) if two else q.K.s[2].z - A.z
		var l1 := l0 + q.K.rz if two else q.K.s[0].z - A.z
		var h := q.y - X.origin.y + (q.K.up * l1 / q.K.rz if two else m * l1)
		if h < m - 0.05: continue
		if h < over - 0.05: L.clear()
		if h < over + 0.05:
			over = h
			L.append(Vector2(l0, l1))
	if L.is_empty(): return true
	var foot := over / m
	# as far up as the roof goes without a gap
	var head := foot
	for i in L.size(): for l in L: if l.y > head - 0.1 and l.x < head: head = l.x
	if head > 0.05 or foot - head < 2.05 or foot - head > WIDEST + 0.05: return true
	for q in R:
		if not q.K.fam in ["W", "G"] or absf(sin(q.a - X.basis.get_euler().y)) > 0.05 or q.K.fam == "G" and q.at.distance_squared_to(X.origin) < 0.001: continue
		var A := X.affine_inverse() * (q.X * q.K.s[0])
		var B := X.affine_inverse() * (q.X * q.K.s[1])
		if absf(A.z) > 0.12: continue
		var u0 := minf(A.x, B.x)
		var u1 := maxf(A.x, B.x)
		if A.y + _high(q.K) < 0.3 or A.y > over - m * u0 - 0.1: continue
		if u1 > -0.96 and u0 < 0.96:
			if q.K.fam == "G" and q.K.cut != null: return false      # one that fills it stands there
			return true
		if u0 < 0.0: head = maxf(head, u1)
		else: foot = minf(foot, u0)
	if head > -1.05 and foot < 1.05 and over < m + 0.05: return true
	c.x0 = head
	c.x1 = foot
	c.top = Vector4(over + 0.03, -m, 99, 0)
	return true

static func _floored(at: Vector3, R: Array[Build.Piece]) -> bool:
	for q in R:
		if q.K.fam != "F" and q.K.fam != "f" or absf(q.y - at.y) > 0.2: continue
		var l := q.inv * at
		if absf(l.x - q.K.ox) < q.K.dx and l.z > minf(q.K.dz0, q.K.dz1) and l.z < maxf(q.K.dz0, q.K.dz1) and (not q.K.askew or Askew.within(q.K.cut.sides, l.x, l.z)): return true
	return false

## A post goes up to the lowest of what lies over it, at its very edge too: a beam, a roof, a floor. Where a wall goes on up beside it, it goes with the wall.
static func _over_post(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece]) -> bool:
	var at := X.origin
	var high: float = K.w[0][3]
	var top := INF
	for q in R:
		var l := q.inv * at
		var h := INF
		match q.K.fam:
			"B":
				if absf(l.z) < 0.08 and l.x > q.K.s[0].x - 0.06 and l.x < q.K.s[1].x + 0.06 and -l.y > 1.0: h = -l.y
			"F", "f":
				var in_ := minf(q.K.dx - absf(l.x - q.K.ox), minf(l.z - minf(q.K.dz0, q.K.dz1), maxf(q.K.dz0, q.K.dz1) - l.z))
				if in_ > -0.08: h = -l.y - (0.14 if in_ > 0.12 else 0.0)      # at its rim its head stands in the floor's own frame
			"R", "r", "H", "V":
				var z0 := minf(q.K.s[0].z, q.K.s[2].z) if q.K.corner == 0 else q.K.oz - q.K.rz
				var z1 := maxf(q.K.s[0].z, q.K.s[2].z) if q.K.corner == 0 else q.K.oz + q.K.rz
				if absf(l.x - q.K.ox) > q.K.dx + 0.10 or l.z < z0 - 0.08 or l.z > z1 + 0.08: continue
				if q.K.corner: h = -l.y + q.K.roof_at(l.x, l.z)
				else: h = -l.y + lerpf(q.K.s[0].y, q.K.s[2].y, (q.K.s[0].z - l.z) / (q.K.s[0].z - q.K.s[2].z))
				h += 0.03
		if h > high - 0.05 or h < 0.12 or h >= top: continue      # over it, or it stands on that
		if R.any(func(w: Build.Piece) -> bool: return w.K.fam == "W" and w.y < at.y + h - 0.3 and w.y + w.K.s[2].y > at.y + h + 0.3 and minf(Timbers._flat(w.X * w.K.s[0], at), Timbers._flat(w.X * w.K.s[1], at)) < 0.01): continue
		top = h
	if is_inf(top): return true
	c.top = Vector4(top, 0, top, 0)
	return top > LEAST

const OPENING := {"window": Vector2(0.5, 1.75), "door": Vector2(0.5, 2.2)}      ## half as wide, and so high over the wall's foot as it needs: a window may end under the eaves without its lintel, a door has its leaf
static func opens(k: String, c: Cut) -> bool: return minf(c.high(-OPENING[k].x), c.high(OPENING[k].x)) > OPENING[k].y - 0.01

## A wall or a post that stood there before the roof over it: what is left of it now, of what it was when it was laid (base). It ends under the roof as if it had been laid there after it, unless it bears something at its
## top, or is the wall of a house beside that roof: one along the roof's top edge, or at its side with a floor beyond it or a wall that goes on away from it; or a post at a top edge no other slope comes up to, which goes on
## up to what is over the smoke there.
static func beneath(q: Build.Piece, base: Cut, all: Array[Build.Piece]) -> Cut:
	var K: Build.Kind = Build.KIND[q.k]
	var c := base.twin()
	if q.k == "rail":
		_to_slope(K, q.X, c, all.filter(func(r: Build.Piece) -> bool: return r != q))
		return c
	var post := K.fam == "P"
	var R: Array[Build.Piece] = []
	for r in all:
		if r != q and not r.loose and (r.K.fam == "R" and not (_at_its_top(q, r, all) if post else _house_beside(q, r, all)) or post and r.K.fam in ["r", "H", "V", "W"]): R.append(r)
	if R.is_empty() or _bears(q, K if base.whole() else kind(q.k, base), all): return c
	c.top = Cut.new().top
	if not (_over_post(K, q.X, c, R) if post else _under(K, q.X, c, R)) or c.top.x > 98.0 or c.x0 != base.x0 or c.x1 != base.x1: return base.twin()
	if OPENING.has(q.k) and not opens(q.k, c): return base.twin()
	for x: float in ([0.0] if post else [maxf(-1.0, c.x0), minf(1.0, c.x1)]):
		if base.high(x) < c.high(x) - 0.01: return base.twin()
	return c

## A piece lies on the head of a wall or a post, as high as that is made.
static func on_top(q: Build.Piece, r: Build.Piece) -> bool:
	if r.y < q.y + 1.0: return false
	var K: Build.Kind = Build.KIND[q.k]
	for s: Vector3 in ([K.s[1]] if K.fam == "P" else [K.s[2], K.s[3]] if K.s.size() > 3 else []):
		var top := q.X * s
		for c in r.K.s: if (r.X * c).distance_squared_to(top) < 0.015: return true
	return false

static func _bears(q: Build.Piece, K: Build.Kind, all: Array[Build.Piece]) -> bool:
	for s: Vector3 in ([K.s[1]] if K.fam == "P" else [K.s[2], K.s[3]]):
		var top := q.X * s
		if not all.any(func(r: Build.Piece) -> bool: return r != q and r.y > q.y + 1.0 and r.K.fam in ["R", "r", "H", "V", "I", "B", "F", "f", "G", "W", "P"] and Array(r.K.s).any(func(c: Vector3) -> bool: return (r.X * c).distance_squared_to(top) < 0.015)): return false
	return true

static func _at_its_top(q: Build.Piece, r: Build.Piece, all: Array[Build.Piece]) -> bool:
	if r.K.corner: return false
	var l := r.inv * q.at
	return absf(l.z - r.K.s[2].z) < 0.12 and not Eaves._goes_on(r, r.X * Vector3(l.x, r.K.s[2].y - 0.3 * _pitch(r.k), r.K.s[2].z - 0.3), all)

static func _house_beside(q: Build.Piece, r: Build.Piece, all: Array[Build.Piece]) -> bool:
	if r.K.corner: return false
	var e: Array[Vector3] = [q.X * q.K.s[0], q.X * q.K.s[1]]
	var A := r.inv * e[0]
	var B := r.inv * e[1]
	var top := r.K.s[2].z
	if absf(A.z - top) < 0.12 and absf(B.z - top) < 0.12: return true
	for s: float in [-1.0, 1.0]:
		var edge := r.K.ox + s * r.K.dx
		if absf(A.x - edge) > 0.12 or absf(B.x - edge) > 0.12: continue
		var mid := (A + B) / 2.0
		if Eaves._goes_on(r, r.X * Vector3(edge + s * 0.3, (r.K.s[0].z - mid.z) * _pitch(r.k), mid.z), all): return false      # it stands under the middle of the roof
		var out := r.X.basis.x * s
		if _floored((e[0] + e[1]) / 2.0 + out * 0.5, all): return true
		var foot := e[0] if A.z > B.z else e[1]
		for w in all:
			if w == q or w.K.fam != "W" or absf(w.y - q.y) > 0.3: continue
			for i in 2: if (w.X * w.K.s[i]).distance_squared_to(foot) < 0.01 and (w.X * w.K.s[1 - i] - foot).dot(out) > 0.5: return true
	return false

## A wall goes up to the roof or the floor over it.
static func _under(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece]) -> bool:
	var high := K.w[0][3] as float
	var lo := maxf(-1.0, c.x0)
	var hi := minf(1.0, c.x1)
	var L: Array[Vector2] = []
	var under := 0.0
	for q in R:
		var f := q.K.fam
		if f != "R" and f != "F" and f != "f" or q.y > X.origin.y + high or q.y + (2.0 if f == "R" else 0.0) < X.origin.y + 0.3: continue
		var A := q.inv * (X * Vector3(lo, 0, 0))
		var B := q.inv * (X * Vector3(hi, 0, 0))
		# how much of it lies under that one
		var near := 0.03 if f != "R" else 0.10
		var u := _within(A.x, B.x, q.K.ox - q.K.dx - near, q.K.ox + q.K.dx + near, Vector2(0, 1))
		var ends := Vector2(minf(q.K.s[0].z, q.K.s[2].z), maxf(q.K.s[0].z, q.K.s[2].z)) if q.K.corner != 3 else Vector2(q.K.oz - q.K.rz, q.K.oz + q.K.rz)
		u = _within(A.z, B.z, ends.x - 0.02, ends.y + 0.02, u)
		if u.y - u.x < 0.08: continue
		var here: Array[Vector2] = []
		if f != "R": here.append(Vector2(q.y - X.origin.y - 0.14, 0.0))
		elif q.K.corner == 3:
			for s: float in [-1.0, 1.0]:      # its two slopes, each as if it went on
				var h := func(l: Vector3) -> float: return q.y - X.origin.y + q.K.up * (1.0 - s * (l.z - q.K.oz) / q.K.rz)
				here.append(_line(h.call(A), h.call(B), lo, hi))
		else:
			var S := q.K.s
			var h := func(l: Vector3) -> float: return q.y - X.origin.y + S[2].y * (S[0].z - l.z) / (S[0].z - S[2].z)
			here.append(_line(h.call(A), h.call(B), lo, hi))
		var some := false
		for l in here:
			var h0 := l.x + l.y * lerpf(lo, hi, u.x)
			var h1 := l.x + l.y * lerpf(lo, hi, u.y)
			if minf(h0, h1) > high - 0.05 or maxf(h0, h1) < 0.12: continue      # over it, or it stands on that
			some = true
			if not L.any(func(m: Vector2) -> bool: return absf(m.x - l.x) < 0.03 and absf(m.y - l.y) < 0.03): L.append(l)
		if some: under += u.y - u.x
	if L.is_empty() or under < 0.25: return true
	# those that lie lowest at its two ends
	var a := L[0]
	var b := L[0]
	for l in L:
		if l.x + l.y * lo < a.x + a.y * lo: a = l
		if l.x + l.y * hi < b.x + b.y * hi: b = l
	if under < 0.86:
		# only part of it is under the roof: it ends where the slope comes down to its foot, or it goes up beside it, whole
		var low := a if a.x + a.y * lo < b.x + b.y * hi else b
		var foot := -low.x / low.y if absf(low.y) > 0.1 else INF
		if foot < lo + LEAST or foot > hi - 0.05 and low.y < 0.0 or foot > hi - LEAST: return true
		if low.y < 0.0: c.x1 = foot
		else: c.x0 = foot
		if absf((foot - lo if low.y < 0.0 else hi - foot) - under * (hi - lo)) > 0.2: 
			c.x0 = lo if lo > -0.96 else -9.0
			c.x1 = hi if hi < 0.96 else 9.0
			return true
		if low.y < 0.0: hi = foot
		else: lo = foot
	c.top = Vector4(a.x + 0.03, a.y, b.x + 0.03, b.y)
	var most := maxf(c.high(lo), c.high(hi))
	if absf(a.y - b.y) > 0.01: most = maxf(most, c.high(clampf((b.x - a.x) / (a.y - b.y), lo, hi)))
	return most > LEAST

## A railing up under a roof goes no farther than where the slope comes down to its top rail: it went out through the thatch by the eaves.
static func _to_slope(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece]) -> void:
	var high := K.w[0][3] as float
	for q in R:
		if not q.K.fam in ["R", "r"] or q.K.corner == 1 or q.K.corner == 2 or q.y > X.origin.y + high or q.y + 2.0 < X.origin.y + 0.3: continue
		for i in (2 if q.K.corner == 3 else 1):
			var inv := (q.X if i == 0 else q.X * Fit.other_half(q.K)).affine_inverse()
			var S := q.K.s
			var A := inv * (X * Vector3(maxf(-1.0, c.x0), 0, 0))
			var B := inv * (X * Vector3(minf(1.0, c.x1), 0, 0))
			if maxf(A.x, B.x) < -q.K.dx or minf(A.x, B.x) > q.K.dx or absf(A.z - B.z) < 0.3: continue
			var z := S[0].z - (S[0].z - S[2].z) * (X.origin.y + high + 0.05 - q.y) / S[2].y      # here the slope is as high as it
			if z > S[0].z or z < S[2].z: continue
			var u := (z - A.z) / (B.z - A.z)
			if u <= 0.0 or u >= 1.0: continue
			var x := lerpf(maxf(-1.0, c.x0), minf(1.0, c.x1), u)
			if B.z > A.z and x - maxf(-1.0, c.x0) > LEAST: c.x1 = minf(c.x1, x)
			elif B.z < A.z and minf(1.0, c.x1) - x > LEAST: c.x0 = maxf(c.x0, x)

static func _line(h0: float, h1: float, lo: float, hi: float) -> Vector2:
	var s := (h1 - h0) / (hi - lo)
	return Vector2(h0 - s * lo, s)

## The part of the way from a to b that lies between two bounds, no more than u of it.
static func _within(a: float, b: float, lo: float, hi: float, u: Vector2) -> Vector2:
	if absf(b - a) < 1e-5: return u if a >= lo and a <= hi else Vector2(1, 0)
	var s := (lo - a) / (b - a)
	var t := (hi - a) / (b - a)
	return Vector2(maxf(u.x, minf(s, t)), minf(u.y, maxf(s, t)))

## A floor fills what is left between those that lie there already.
static func _floor(K: Build.Kind, X: Transform3D, c: Cut, R: Array[Build.Piece]) -> bool:
	var inv := X.affine_inverse()
	var side: float = Build.KIND[K.k].s[1].x
	var x0 := maxf(-side, c.x0)
	var x1 := minf(side, c.x1)
	var z0 := maxf(-side, c.z0)
	var z1 := minf(side, c.z1)
	for q in R:
		if q.K.fam != "F" and q.K.fam != "f" or absf(q.y - X.origin.y) > 0.12: continue
		if Askew.apart(K, c, X, q): continue
		var S := q.K.s if not q.K.askew else PackedVector3Array([Vector3(q.K.ox - q.K.dx, 0, q.K.dz0), Vector3(q.K.ox + q.K.dx, 0, q.K.dz0), Vector3(q.K.ox + q.K.dx, 0, q.K.dz1)])
		var A := inv * (q.X * S[0])
		var B := inv * (q.X * S[2])
		var D := inv * (q.X * S[1])
		if absf(D.x - A.x) > 0.04 and absf(D.z - A.z) > 0.04: continue      # turned askew to it
		var a0 := minf(A.x, B.x)
		var a1 := maxf(A.x, B.x)
		var b0 := minf(A.z, B.z)
		var b1 := maxf(A.z, B.z)
		if a1 <= x0 + 0.04 or a0 >= x1 - 0.04 or b1 <= z0 + 0.04 or b0 >= z1 - 0.04: continue
		# the cut that leaves most of it
		var left := [(a0 - x0) * (z1 - z0), (x1 - a1) * (z1 - z0), (b0 - z0) * (x1 - x0), (z1 - b1) * (x1 - x0)]
		match left.find(left.max()):
			0: x1 = a0
			1: x0 = a1
			2: z1 = b0
			3: z0 = b1
		if x1 - x0 < LEAST or z1 - z0 < LEAST: return false
	if x0 > -side + 0.04: c.x0 = x0
	if x1 < side - 0.04: c.x1 = x1
	if z0 > -side + 0.04: c.z0 = z0
	if z1 < side - 0.04: c.z1 = z1
	return true

## A slope of a roof ends where the next in its row begins; and where the other side of the roof has its top edge at the height of its foot, it closes the gap from both sides.
static func _roof(K: Build.Kind, X: Transform3D, a: float, c: Cut, R: Array[Build.Piece]) -> bool:
	var inv := X.affine_inverse()
	var rise := K.s[2].y
	var foot := K.s[0].z
	var run := foot - K.s[2].z
	var x0 := maxf(-1.0, c.x0)
	var x1 := minf(1.0, c.x1)
	var z0 := K.s[2].z
	var z1 := foot
	var gap := INF
	for q in R:
		if q.K.fam != "R" or q.K.corner == 3 or absf(q.K.s[2].y / (q.K.s[0].z - q.K.s[2].z) - rise / run) > 0.05: continue
		var l := inv * q.at
		if cos(q.a - a) > 0.98:
			if absf(l.y + (l.z + q.K.s[0].z - foot) * rise / run) > 0.10: continue      # not in the same slope
			var b0 := l.z + q.K.s[2].z
			var b1 := l.z + q.K.s[0].z
			if l.x + 1.0 <= x0 + 0.04 or l.x - 1.0 >= x1 - 0.04 or b1 <= z0 + 0.04 or b0 >= z1 - 0.04: continue
			var left := [(l.x - 1.0 - x0) * (z1 - z0), (x1 - l.x - 1.0) * (z1 - z0), (b0 - z0) * (x1 - x0), (z1 - b1) * (x1 - x0)]
			match left.find(left.max()):
				0: x1 = l.x - 1.0
				1: x0 = l.x + 1.0
				2: z0 = b1      # the one there bears this one's foot no more: what is left lies over it
				3: z0 = b1
			if x1 - x0 < LEAST or z1 - z0 < LEAST: return false
		elif cos(q.a - a) < -0.98 and absf(l.x) < 1.2:
			var edge := l.z - q.K.s[2].z      # its top edge, along this one
			var other: float = foot - l.z + Build.KIND[q.k].s[0].z      # from its foot to the other's: they lean on each other, and meet halfway
			if absf(l.y) < 0.10 and other > 0.55 and other < run * 2.0 - 0.04: z0 = maxf(z0, foot - other / 2.0)
			if absf(l.y + q.K.s[2].y) < 0.12 and foot - edge > 0.16 and foot - edge < run + 0.08: gap = minf(gap, foot - edge)
	if gap < INF:
		c.peak = foot - gap / 2.0
	else:
		if z0 > K.s[2].z + 0.04: c.z0 = z0
		if z1 < foot - 0.04: c.z1 = z1
	if x0 > -0.96: c.x0 = x0
	if x1 < 0.96: c.x1 = x1
	return true

# ---------------------------------------------------------------- which way a door goes

const LEAF := 1.05         ## so far a door that stands open reaches,
const PASSES := 1.15       ## and so much more he needs to come by it (mine)

## Whether a door's leaf goes in and not out: where a rail, a wall or the edge of a floor before it leaves no way past it and there is more room inside, or something stands where it would go. A table farther
## in than the leaf reaches is nothing to it: he goes round that.
static func swings_in(p: Build.Piece, R: Array[Build.Piece]) -> bool:
	var L: Array[Build.Piece] = []
	for q in R: if q != p and in_the_way(p, q): L.append(q)
	var out := _free(p, 1.0, L, 2.4, false)
	var shut := out < LEAF + PASSES and _free(p, -1.0, L, minf(2.4, out + 0.35), false) > out + 0.2
	if not shut and _free(p, 1.0, L, LEAF, true) >= LEAF: return false
	return _free(p, -1.0, L, LEAF, true) >= LEAF

## Whether a piece could have a say in it: it stands in the lane straight through the door, or it is a floor there, whose edge counts.
static func in_the_way(p: Build.Piece, q: Build.Piece) -> bool:
	if q.K.fam in ["U", "N", "R", "r", "H", "V", "I", "B", "K"] or q.y > p.y + 1.3 or q.y < p.y - 3.0: return false
	var l := p.inv * q.at
	return absf(l.x) < 0.5 + q.K.r and absf(l.z) < 2.5 + q.K.r

## How far one can go straight out from a door on one side of it before something of those stands in the way or it goes down, so far at the most. things: furniture counts too.
static func _free(p: Build.Piece, side: float, L: Array[Build.Piece], most: float, things: bool) -> float:
	var F := p.face()
	var M: Array[Build.Piece] = []
	var far := PackedFloat32Array()      # how far out the middle of each is
	for q in L:
		if q.K.fam in ["F", "f"] or q.K.thing != "" and not things: continue
		M.append(q)
		far.append((p.inv * q.at).z * side)
	var z := 0.3
	var n := 0
	while z < most:
		var m := F * Vector3(0, 0, z * side)
		for i in M.size():
			if absf(far[i] - z) > M[i].K.r + 0.1: continue
			for x: float in [-0.4, 0.0, 0.4]:
				var w := F * Vector3(x, 0.45, z * side)
				if Build._by(M[i], w, 0.05) or Build._by(M[i], w + Vector3(0, 0.75, 0), 0.05): return z
		if n % 2 == 0 and Build.ground_at(m.x, m.z) < m.y - 0.7 and Build.deck(m.x, m.z, m.y + 0.1) < m.y - 0.7: return z
		z += 0.12
		n += 1
	return most

# ---------------------------------------------------------------- the kind of piece it is then

static func kind(k: String, c: Cut) -> Build.Kind:
	var key := k + str(c.row())
	if not _kinds.has(key): _kinds[key] = cut_of(Build.KIND[k], c)
	return _kinds[key]

## That kind of piece with so much of it left.
static func cut_of(O: Build.Kind, c: Cut) -> Build.Kind:
	var k := O.k
	var K := Build.Kind.new()
	for q in O.get_property_list():
		if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, O.get(q.name))
	K.cut = c
	K.askew = c.askew()
	K.box_inv = []
	K.box_half = PackedVector3Array()
	K.s = PackedVector3Array()
	K.m = PackedVector3Array()
	match O.fam:
		"W", "P": _cut_wall(O, K, c)
		"E": _cut_fence(O, K, c)
		"B", "U":
			var x0 := maxf(-1.0, c.x0)
			var x1 := minf(1.0, c.x1)
			K.s = PackedVector3Array([Vector3(x0, 0, 0), Vector3(x1, 0, 0)])
			K.m = PackedVector3Array([Vector3((x0 + x1) / 2.0, 0, 0)])
			_box(K, O.box_inv[0].affine_inverse().origin + K.m[0], Vector3((x1 - x0) / 2.0, O.box_half[0].y, O.box_half[0].z))
			K.line_a.x = lerpf(x0, x1, 0.2)
			K.line_b.x = lerpf(x0, x1, 0.8)
		"F", "f": _cut_floor(O, K, c)
		"R": _cut_roof(O, K, c)
		"G": _cut_gable(O, K, c)
		"I":
			K.s = O.s.duplicate()
			for x: float in [-1.0, 1.0]:
				for z: float in [-0.5, 0.5]: K.s.append(Vector3(x, -c.wide / 2.0 * _pitch(k), z * c.wide))
			_box(K, Vector3(0, 0.02, 0), Vector3(1, 0.16, 0.30 + c.wide / 2.0))
	return K

static func _box(K: Build.Kind, mid: Vector3, half: Vector3, lean := 0.0) -> void:
	K.box_inv.append(Transform3D(Basis(Vector3.RIGHT, lean), mid).affine_inverse())
	K.box_half.append(half)

static func _cut_wall(O: Build.Kind, K: Build.Kind, c: Cut) -> void:
	var high: float = O.w[0][3]
	var h := func(x: float) -> float: return clampf(c.high(x), 0.05, high)
	if O.fam == "P":
		var t: float = h.call(0.0)
		K.s = PackedVector3Array([Vector3.ZERO, Vector3(0, t, 0), Vector3(0, t / 2.0, 0)])
		_box(K, Vector3(0, t / 2.0, 0), Vector3(O.box_half[0].x, t / 2.0, O.box_half[0].z))
		K.w = [[0.0, 0.0, 0.0, t, O.w[0][4], 0.0, 0.0]]
		return
	var x0 := maxf(-1.0, c.x0)
	var x1 := minf(1.0, c.x1)
	var mid := (x0 + x1) / 2.0
	K.s = PackedVector3Array([Vector3(x0, 0, 0), Vector3(x1, 0, 0), Vector3(x0, h.call(x0), 0), Vector3(x1, h.call(x1), 0)])
	K.m = PackedVector3Array([Vector3(mid, 0, 0), Vector3(mid, h.call(mid), 0)])
	if absf(c.top.y - c.top.w) > 0.01:
		var x := (c.top.z - c.top.x) / (c.top.y - c.top.w)
		if x > x0 + 0.1 and x < x1 - 0.1: K.s.append(Vector3(x, h.call(x), 0))
	if OPENING.has(O.k):      # it keeps its opening: only what goes up higher than the slope there is gone
		for i in O.box_inv.size():
			var at: Vector3 = O.box_inv[i].affine_inverse().origin
			var half: Vector3 = O.box_half[i]
			var top := minf(at.y + half.y, h.call(at.x))
			if top - (at.y - half.y) > 0.05: _box(K, Vector3(at.x, (top + at.y - half.y) / 2.0, at.z), Vector3(half.x, (top - at.y + half.y) / 2.0, half.z))
		K.w = []
		for w: Array in O.w:
			var t: float = h.call((w[0] + w[1]) / 2.0)
			if minf(w[3], t) - w[2] > 0.05: K.w.append([w[0], w[1], w[2], minf(w[3], t), w[4], w[5], w[6]])
		K.line_b = Vector3(0, maxf(0.2, h.call(mid) - 0.3), 0)
		return
	var thick := O.box_half[0].z
	var n := 1 if absf(h.call(x0) - h.call(x1)) < 0.02 and K.s.size() == 4 else 5
	K.w = []
	for i in n:      # under a slope in steps
		var a := lerpf(x0, x1, float(i) / n)
		var b := lerpf(x0, x1, float(i + 1) / n)
		var t: float = h.call((a + b) / 2.0)
		if t < 0.08: continue
		_box(K, Vector3((a + b) / 2.0, t / 2.0, 0), Vector3((b - a) / 2.0, t / 2.0, thick))
		K.w.append([a, b, 0.0, t, O.w[0][4], 0.0, 0.0])
	K.line_b = Vector3(0, maxf(0.2, h.call(mid) - 0.3), 0)

static func _cut_gable(O: Build.Kind, K: Build.Kind, c: Cut) -> void:
	var h0 := maxf(0.05, c.high(c.x0) - 0.03)
	var h1 := maxf(0.0, c.high(c.x1) - 0.03)
	var mid := (c.x0 + c.x1) / 2.0
	K.s = PackedVector3Array([Vector3(c.x0, 0, 0), Vector3(c.x1, 0, 0), Vector3(c.x0, h0, 0), Vector3(mid, c.high(mid) - 0.03, 0)])
	if h1 > 0.1: K.s.append(Vector3(c.x1, h1, 0))
	K.m = PackedVector3Array([Vector3(mid, 0, 0)])
	K.r = maxf(O.r, maxf(Vector2(c.x0, h0).length(), Vector2(c.x1, h1).length()))
	var thick := O.box_half[0].z
	var n := ceili((c.x1 - c.x0) / 0.4)
	K.w = []
	for i in n:      # in steps under the slope
		var a := lerpf(c.x0, c.x1, float(i) / n)
		var b := lerpf(c.x0, c.x1, float(i + 1) / n)
		var t := c.high((a + b) / 2.0)
		if t < 0.08: continue
		_box(K, Vector3((a + b) / 2.0, t / 2.0, 0), Vector3((b - a) / 2.0, t / 2.0, thick))
		K.w.append([a, b, 0.0, t, 0.09, 0.0, 0.0])
	K.line_b = Vector3(-0.5, c.high(-0.5) / 2.0, 0)

## The same gable known by its low end, wherever under the slope he looked for it: [how far along itself that is, its cut from there].
static func by_its_foot(c: Cut) -> Array:
	var d := c.x1 - 1.0
	var q := c.twin()
	q.x0 -= d
	q.x1 -= d
	q.top.x += q.top.y * d
	return [d, q]

## What such a gable is made of: the walls there are, side by side and over each other, their posts over the posts of the walls below; the slope is the card's to cut.
static var _gables := {}
static func gable_shape(c: Cut) -> ArrayMesh:
	var key := "%.2f %.2f %.1f" % [c.x0, c.x1, c.high(c.x0)]
	if _gables.has(key): return _gables[key]
	var L := []
	var y := 0.0
	while y < c.high(c.x0) - 0.05:
		for i in range(-3, 4, 2):
			if i + 1.0 < c.x0 + LEAST or i - 1.0 > c.x1 - LEAST or c.high(maxf(i - 1.0, c.x0)) < y + 0.05: continue
			var q := Cut.new()
			if c.x0 > i - 0.96: q.x0 = c.x0 - i
			if c.x1 < i + 0.96: q.x1 = c.x1 - i
			L.append([Joinery.shape("wall", posmod(i / 2 + int(y), Build.KIND.wall.vars), q, Joinery.OWN if c.x0 > i - 1.05 else Joinery.BARE, Joinery.OWN), Transform3D(Basis.IDENTITY, Vector3(i, y, 0)), false])
		y += Build.WALL
	_gables[key] = _join(L)
	return _gables[key]

static func _cut_fence(O: Build.Kind, K: Build.Kind, c: Cut) -> void:
	var x0 := maxf(-1.0, c.x0)
	var x1 := minf(1.0, c.x1)
	var high: float = O.w[0][3]
	K.s = PackedVector3Array([Vector3(x0, 0, 0), Vector3(x1, 0, 0)])
	_box(K, Vector3((x0 + x1) / 2.0, high / 2.0, 0), Vector3((x1 - x0) / 2.0, high / 2.0, O.box_half[0].z))
	K.w = [[x0, x1, 0.0, high, O.w[0][4], 0.0, 0.0]]
	K.line_a.x = (x0 + x1) / 2.0
	K.line_b.x = K.line_a.x

static func _cut_floor(O: Build.Kind, K: Build.Kind, c: Cut) -> void:
	var side := O.s[1].x
	var x0 := maxf(-side, c.x0)
	var x1 := minf(side, c.x1)
	var z0 := maxf(-side, c.z0)
	var z1 := minf(side, c.z1)
	if K.askew:
		for q in Askew.corners(Askew.trim(Askew.box(x0, x1, z0, z1), c.sides), x0, x1, z0, z1): K.s.append(Vector3(q.x, 0, q.y))
	else: for q in O.s: K.s.append(Vector3(x0 if q.x < 0.0 else x1, q.y, z0 if q.z < 0.0 else z1))
	for q in O.m: K.m.append(Vector3(clampf(q.x, x0, x1) if q.x else (x0 + x1) / 2.0, q.y, clampf(q.z, z0, z1) if q.z else (z0 + z1) / 2.0))
	var y := O.box_inv[0].affine_inverse().origin.y
	_box(K, Vector3((x0 + x1) / 2.0, y, (z0 + z1) / 2.0), Vector3((x1 - x0) / 2.0, O.box_half[0].y, (z1 - z0) / 2.0))
	K.ox = (x0 + x1) / 2.0
	K.dx = (x1 - x0) / 2.0
	K.dz0 = z0
	K.dz1 = z1
	if O.w and not K.askew: K.w = O.w.map(func(w: Array) -> Array: return [clampf(w[0], x0, x1), clampf(w[1], x0, x1), w[2], w[3], w[4], clampf(w[5], z0, z1), clampf(w[6], z0, z1)])

static func _pitch(k: String) -> float: return 0.5 if k.begins_with("roofL") or k in ["ridgeL", "gableL", "rakeL"] else 1.0

static func _cut_roof(O: Build.Kind, K: Build.Kind, c: Cut) -> void:
	var x0 := maxf(-1.0, c.x0)
	var x1 := minf(1.0, c.x1)
	var foot := O.s[0].z
	var pitch := O.s[2].y / (foot - O.s[2].z)
	K.ox = (x0 + x1) / 2.0
	K.dx = (x1 - x0) / 2.0
	var lean := atan(pitch)
	if not is_nan(c.peak):
		var run := foot - c.peak
		var h := run * pitch
		K.corner = 3
		K.up = h
		K.oz = c.peak
		K.rz = run
		K.s = PackedVector3Array([Vector3(x0, 0, foot), Vector3(x1, 0, foot), Vector3(x0, h, c.peak), Vector3(x1, h, c.peak), Vector3(x0, 0, c.peak - run), Vector3(x1, 0, c.peak - run)])
		K.dz0 = foot
		K.dz1 = c.peak - run
		for s: float in [1.0, -1.0]: _box(K, Vector3(K.ox, h / 2.0 + 0.05, c.peak + s * run / 2.0), Vector3(K.dx, 0.12, Vector2(run, h).length() / 2.0 + 0.05), lean * s)
		return
	var z0 := maxf(O.s[2].z, c.z0) if not K.askew or c.z0 > -8.0 else foot - Askew.run(O, c)
	var z1 := minf(foot, c.z1)
	var y := func(z: float) -> float: return (foot - z) * pitch
	K.s = PackedVector3Array([Vector3(x0, y.call(z1), z1), Vector3(x1, y.call(z1), z1), Vector3(x0, y.call(z0), z0), Vector3(x1, y.call(z0), z0)])
	if K.askew:      # it narrows toward its top
		for i in 4: K.s[i].x = clampf(K.s[i].x, minf(c.sides.z + c.sides.w * K.s[i].z, 0.0), maxf(c.sides.x + c.sides.y * K.s[i].z, 0.0))
	var end := z1 if c.z1 < 8.0 else O.dz0      # its eaves hang over where they are not cut
	K.dz0 = end
	K.dz1 = z0
	K.dy0 = lerpf(O.dy0, O.dy1, (end - O.dz0) / (O.dz1 - O.dz0))
	K.dy1 = lerpf(O.dy0, O.dy1, (z0 - O.dz0) / (O.dz1 - O.dz0))
	_box(K, Vector3(K.ox, (y.call(z0) + y.call(end)) / 2.0 + 0.05, (z0 + end) / 2.0), Vector3(K.dx, 0.12, (end - z0) / 2.0 / cos(lean) + 0.05), lean)

# ---------------------------------------------------------------- how it is drawn

## A ridge over a gap is broader and higher.
static func stretch(K: Build.Kind) -> Transform3D:
	if K.fam == "N": return Transform3D(Basis.IDENTITY, Vector3(0, K.oy, K.oz))      # so far out is the face of its wall (faces.gd)
	if K.askew: return Askew.stretch(K)
	if K.cut == null or K.cut.wide == 0.0: return Transform3D.IDENTITY
	var s := maxf(1.0, (K.cut.wide / 2.0 + 0.24) / 0.45)
	return Transform3D(Basis.from_scale(Vector3(1.0, s, s)), Vector3.ZERO)

## The other slope of a piece that closes a roof: the same, turned about its top.
static func other_half(K: Build.Kind) -> Transform3D:
	var o := Vector3(K.ox, 0, K.oz)
	return Transform3D(Basis(Vector3.UP, PI), o) * Transform3D(Basis.IDENTITY, -o)

## Where the thatch closes over the top of a roof.
const BOARDS := 0.045      ## so thick are a floor's

## A thing that goes into the ground, a torch's foot, a fire's pit, as it stands on a floor of boards: no deeper than they are, or it hung out of the ceiling under it.
static var _on := {}
static func on_boards(m: Mesh) -> ArrayMesh:
	if _on.has(m): return _on[m]
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in V.size(): V[i].y = maxf(V[i].y, -BOARDS)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_TANGENT] = null
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	for k in m.get_meta_list(): o.set_meta(k, m.get_meta(k))
	_on[m] = o
	return o

static func crest(K: Build.Kind) -> Transform3D:
	var o := Vector3(K.ox, K.up, K.oz) if K.corner == 3 else Vector3(K.ox, K.s[2].y, K.s[2].z)
	return Transform3D(Basis.from_scale(Vector3(K.dx, 1, 1)), o)

static func crest_shape(K: Build.Kind, id: int, turf := false, turn := 0) -> ArrayMesh:
	var n := "piece.ridgeL.0" if _pitch(K.k) < 1.0 else "piece.ridge.%d" % (id % 2)
	var m := Shades.in_sod(n) if turf or K.k.begins_with("roofT") else Shades.mesh(n)
	return _mitred(m, turn, K.dx) if turn else m

## The end of a ridge that stops on a hip: its thatch goes on down round it (Eaves.HIP_L). x out from the ridge's end.
static func ridge_end(K: Build.Kind, turf: bool) -> ArrayMesh:
	var n := "piece.ridgeLO.0" if _pitch(K.k) < 1.0 else "piece.ridgeO.0"
	return Shades.in_sod(n) if turf or K.k.begins_with("roofT") else Shades.mesh(n)

## A ridge that goes on round a corner at that end (1 left, 2 right): on the outer side it goes on as far as it is out from its middle, so that it meets the one round the corner in a mitre; on the inner side the two lie through each other. The sticks across
## it stay where they are.
static var _bent := {}
static func _mitred(m: ArrayMesh, turn: int, dx: float) -> ArrayMesh:
	var key := [m, turn, roundi(dx * 100.0)]
	if _bent.has(key): return _bent[key]
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in V.size():
		if V[i].z > 0.0 and turn & (1 if V[i].x < 0.0 else 2): V[i].x += signf(V[i].x) * V[i].z / dx * clampf((absf(V[i].x) - MITRE) / (1.0 - MITRE), 0.0, 1.0)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_TANGENT] = null
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_bent[key] = o
	return o
const MITRE := 0.72

## An outer corner whose peak a ridge goes round over: what swells along its hip comes out from under that ridge, and does not lie on it with a knob.
static func under_ridge(k: String, v: int) -> ArrayMesh:
	var key := [k, v]
	if _bent.has(key): return _bent[key]
	var m := Build.shape_of(k, v)
	var up: float = Build.KIND[k].up
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in V.size():
		var out := maxf(V[i].x, V[i].z) + 1.0
		var most := up - out * up / 2.0 + 0.36
		if out < 0.70 and V[i].y > most: V[i].y = lerpf(most, V[i].y, smoothstep(0.54, 0.70, out))
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_TANGENT] = null
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	for q in m.get_meta_list(): o.set_meta(q, m.get_meta(q))
	_bent[key] = o
	return o

## A floor with its posts under it, put together from the shapes there are: the floor, two girts, four posts with a brace each. The posts are marked (the colour's alpha), so that the card can make
## each as long as it has to be.
## c: a half or a quarter of one (Sorts.SIZES) has its boards laid out for its width, and posts under its own corners (Build.corner).
static var _posts := {}
static func on_posts(v: int, c: Cut = null) -> ArrayMesh:
	var part := Sorts.part_of(c)
	var key: Variant = v if part == Sorts.WHOLE else "%d %s" % [v, c.box()]
	if _posts.has(key): return _posts[key]
	var L := [[Shades.mesh("piece.floor.%d" % v) if part == Sorts.WHOLE else Joinery.shape("floor", v, c), Transform3D.IDENTITY, false]]
	for i in [0, 1]:
		var x := Build.corner(c, i).x
		var s := signf(x)
		var from := Build.corner(c, i).z
		var to := Build.corner(c, 3 - i).z
		var part_ := (to - from) / 2.0
		L.append([Shades.mesh("piece.beam.%d" % (v % 2)), Transform3D(Basis(Vector3.UP, PI / 2.0).scaled(Vector3(0.85, 0.85, 0.92 * part_)), Vector3(x - s * 0.10, -0.22, (from + to) / 2.0)), false])      # no farther than the floor: a panel hangs before their ends
		for z: float in [from, to]:
			var t := signf(z)
			L.append([Shades.mesh("piece.post.%d" % (0 if x * z > 0.0 else 1)), Transform3D(Basis.from_scale(Vector3(1, 1.14 / 2.8, 1)), Vector3(x, -1.20, z)), true])
			L.append([Shades.mesh("piece.beam.0"), Transform3D(Basis(Vector3.RIGHT, t * PI / 4.0) * Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3(0.36, 0.5, 0.5)), Vector3(x - s * 0.05, -0.52, z - t * 0.30)), true])
	_posts[key] = _join(L)
	return _posts[key]

static func _join(L: Array) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedByteArray()
	var I := PackedInt32Array()
	for q: Array in L:
		var a: Array = (q[0] as ArrayMesh).surface_get_arrays(0)
		var X: Transform3D = q[1]
		var turn := X.basis.inverse().transposed()
		var n := V.size()
		for p: Vector3 in a[Mesh.ARRAY_VERTEX]: V.append(X * p)
		for p: Vector3 in a[Mesh.ARRAY_NORMAL]: N.append((turn * p).normalized())
		var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
		for i in range(3, c.size(), 4): c[i] = 255 if q[2] else 0
		C.append_array(c)
		for i: int in a[Mesh.ARRAY_INDEX]: I.append(n + i)
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = V
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_CUSTOM0] = C
	o[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, Data.COLOUR)
	return m
