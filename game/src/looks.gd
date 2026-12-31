class_name Looks
## Which way round a wall stands and which of its kind it is (Robin, 2026-12-29: "I tried building with some walls but they had different looks on each side, which would have been ok if i could just scroll and spin
## the looks"): beside what stands the wheel goes through the looks of a wall, turned round and the next of its kind, and what he has chosen holds for all he sets until he turns again. Left alone a wall
## looks as the one it goes on from does, its better face outward: away from the floor, the way its neighbour's face looks, or toward him.

const OF := {"wall": 3, "half": 3, "daub": 3, "elmW": 2, "window": 2, "door": 2, "rail": 2, "skirt": 4, "roofS": 2}      ## these have looks, so many of each
const TWO_FACES := {"half": [1], "daub": [2], "window": [0, 1], "door": [0, 1], "rail": [1]}      ## and of these the two faces differ
const EVEN := {"wall": [0, 2], "half": [0, 2]}      ## either way round will do: every other stands turned, so that no two side by side have the same knots

const PAIRS := {"roofS": 2}      ## each look of these is one of so many alike, and which of them its place says: the short roof of thatch or of turf (2026-12-31)

static var chosen := {}      ## what he has chosen with the wheel: the kind -> [which, 1 if its better face looks in]

static func has(k: String) -> bool: return OF.has(k)

## The look itself of one of its kind.
static func look(k: String, v: int) -> int: return v / PAIRS.get(k, 1)

## Sod lies on it, though its kind is thatched as well.
static func turf(k: String, v: int) -> bool: return k == "roofS" and v > 1

## All the looks of a kind, in the order the wheel goes through them: [which, turned in].
static func all(k: String) -> Array:
	var o := []
	for v: int in OF[k]:
		o.append([v, 0])
		if v in TWO_FACES.get(k, []): o.append([v, 1])
	return o

## The wheel: the look after the one that is shown, or before it.
static func turn(g: Snap.Ghost, by: int) -> void:
	var L := all(g.k)
	var i := 0
	for j in L.size(): if L[j][0] == look(g.k, g.v) and (L[j][1] == g.inward or L[j][1] == 0 and not g.v in TWO_FACES.get(g.k, [])): i = j
	chosen[g.k] = L[posmod(i + by, L.size())]

## The same as this one: its look comes to hand with it.
static func like(p: Build.Piece) -> void:
	if not has(p.k): return
	chosen[p.k] = [look(p.k, p.v), inward(p, Build.near(p.x, p.z, 3.2)) if p.v in TWO_FACES.get(p.k, []) else 0]

## Whether its better face looks in.
static func inward(p: Build.Piece, R: Array[Build.Piece]) -> int:
	return 0 if cos(out(p.K, p.at, p.a, R, null, p) - p.a) > 0.0 else 1

## The turn, a or a half turn from it, at which its better face looks outward.
static func out(K: Build.Kind, at: Vector3, a: float, R: Array[Build.Piece], him: Variant, but: Build.Piece = null) -> float:
	var X := Transform3D(Basis(Vector3.UP, a), at)
	var front := false
	var back := false
	for x: float in [-0.5, 0.5]:
		front = front or Fit._floored(X * Vector3(x, 0, 0.3), R)
		back = back or Fit._floored(X * Vector3(x, 0, -0.3), R)
	if front != back: return a if back else a + PI
	var q := beside(K, X, R, but)
	if q:
		var f := q.a + (PI if q.v in EVEN.get(q.k, []) and _every_other(q.x, q.z) else 0.0)      # turned for its knots alone: that is not where it looks
		if absf(sin(f - a)) < 0.1: return a if cos(f - a) > 0.0 else a + PI
		# round a corner: if that one's face looks away from this wall, this one's looks away from that wall
		var to_it := Vector2(q.x - at.x, q.z - at.z)
		var its := Vector2(sin(f), cos(f))
		var mine := Vector2(sin(a), cos(a))
		return a if (mine.dot(to_it) < 0.0) == (its.dot(-to_it) < 0.0) else a + PI
	if him != null: return a if (X.affine_inverse() * (him as Vector3)).z >= 0.0 else a + PI
	return a

static func _every_other(x: float, z: float) -> bool: return posmod(roundi(x) + roundi(z), 4) < 2

## The wall beside that place that a wall there would go on from: of its own kind before others, in its line before round a corner, the last laid first.
static func beside(K: Build.Kind, X: Transform3D, R: Array[Build.Piece], but: Build.Piece = null, own := false) -> Build.Piece:
	var best: Build.Piece = null
	var m := -1.0
	for q in R:
		if q == but or q.K.fam != K.fam or absf(q.y - X.origin.y) > 0.4 or own and q.k != K.k: continue
		var meet := false
		for s: Vector3 in [K.s[0], K.s[1]]:
			var w := X * s
			for t: Vector3 in [q.K.s[0], q.K.s[1]]:
				var u := q.X * t
				if Vector2(u.x - w.x, u.z - w.z).length_squared() < 0.02: meet = true
		if not meet: continue
		var e := (4e6 if q.k == K.k else 0.0) + (2e6 if absf(sin(q.a - X.basis.get_euler().y)) < 0.1 else 0.0) + q.id
		if e > m:
			m = e
			best = q
	return best

## Which one a piece of this kind is that is laid there: as he chose, as its neighbour is, or as its place says.
static func which(K: Build.Kind, X: Transform3D, R: Array[Build.Piece], but: Build.Piece = null) -> int:
	if K.fam == "B": return Timbers.height(K, X, R, but)
	if K.fam == "N": return Faces.which(K.k, R, but)
	if not has(K.k): return Build.which(K, X.origin.x, X.origin.y, X.origin.z)
	if PAIRS.has(K.k):
		var e: int = chosen[K.k][0] if chosen.has(K.k) else 0
		var last := -1
		if not chosen.has(K.k): for p in R: if p != but and p.k == K.k and p.id > last:
			last = p.id
			e = look(p.k, p.v)
		return e * PAIRS[K.k] + Build.which(K, X.origin.x, X.origin.y, X.origin.z)
	if chosen.has(K.k): return chosen[K.k][0]
	var q := beside(K, X, R, but, true)
	if q == null:      # over or under it, or a window along the same wall
		for p in R: if p != but and p.k == K.k and (q == null or p.id > q.id): q = p
	if q == null and K.fam == "U": return 0      # boards on end, until he has turned the wheel
	return q.v if q else Build.which(K, X.origin.x, X.origin.y, X.origin.z)

## The ghost takes its look; by hand he turns it himself, and only which of its kind it is follows.
static func put(g: Snap.Ghost, K: Build.Kind, him: Vector3, by_hand: bool) -> void:
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	var R := Build.near(g.x, g.z, 3.2)
	g.v = which(K, X, R)
	if not has(g.k) or by_hand or K.fam == "r": return
	var two: bool = g.v in TWO_FACES.get(g.k, [])
	g.inward = 0
	if chosen.has(g.k): g.inward = chosen[g.k][1] if two else 0
	elif two:
		var q := beside(K, X, R, null, true)
		if q and q.v == g.v: g.inward = inward(q, Build.near(q.x, q.z, 3.2))
	var to := out(K, g.at(), g.a, R, him) + PI * g.inward
	if g.v in EVEN.get(g.k, []) and _every_other(g.x, g.z): to += PI
	if cos(to - g.a) < 0.0:
		g.a = wrapf(g.a + PI, -PI, PI)
		if g.cut != null: g.cut = g.cut.turned()

## What stands in a save from before a piece knew its look (2026-12-29): the walls of one row, each with a look by its place, are given the look most of them have.
static func agree(L: Array[Build.Piece]) -> void:
	var done := {}
	for p in L:
		if done.has(p) or not has(p.k): continue
		var row: Array[Build.Piece] = [p]
		done[p] = true
		var i := 0
		while i < row.size():
			var q := row[i]
			i += 1
			for t in q.t:
				if done.has(t) or t.k != p.k or absf(t.y - q.y) > 0.4 or not L.has(t): continue
				done[t] = true
				row.append(t)
		var n := {}
		for q in row: n[q.v] = n.get(q.v, 0) + 1
		var v := p.v
		for w: int in n: if n[w] > n[v]: v = w
		for q in row: q.v = v
