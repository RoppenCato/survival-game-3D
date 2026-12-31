class_name Looks
## Which way round a wall stands and which of its kind it is (Robin, 2026-12-29: "I tried building with some walls but they had different looks on each side, which would have been ok if i could just scroll and spin
## the looks"): beside what stands the wheel goes through the looks of a wall, turned round and the next of its kind, and what he has chosen holds for all he sets until he turns again. Left alone a wall
## looks as the one it goes on from does, its better face outward: away from the floor, the way its neighbour's face looks, or toward him.

const OF := {"wall": 3, "half": 3, "daub": 3, "elmW": 2, "window": 3, "door": 2, "gate": 2, "stoneT": 2, "stoneW": 4, "rail": 2, "skirt": 7, "roofS": 2}      ## these have looks, so many of each
const TWO_FACES := {"half": [1], "daub": [2], "window": [0, 1, 2], "door": [0, 1], "rail": [1]}      ## and of these the two faces differ
const EVEN := {"wall": [0, 2], "half": [0, 2]}      ## either way round will do: every other stands turned, so that no two side by side have the same knots

const PAIRS := {"roofS": 2}      ## each look of these is one of so many alike, and which of them its place says: the short roof of thatch or of turf (2026-12-31)

const NAME := {"stoneT": {1: "Limewashed wall"}, "stoneW": {0: "Breastwork", 1: "Battlement", 2: "Limewashed breastwork", 3: "Limewashed battlement"}, "window": {2: "Hatch"}, "roofS": {1: "Short turf"}}      ## what a look is called that is another thing to the eye than its kind says (the words mine)

static var chosen := {}      ## what he has chosen with the wheel: the kind -> [which, 1 if its better face looks in]

static func has(k: String) -> bool: return OF.has(k) or Skirts.knows(k)

## The kind on the board that his choice is kept under: the panels are two kinds and one tile (skirts.gd).
static func _tile(k: String) -> String: return Skirts.TILE if Skirts.knows(k) else k

## The look itself of one of its kind.
static func look(k: String, v: int) -> int: return v / PAIRS.get(k, 1)

## What a piece is called with the look it has. skin: what it is set in, or "dry", as Build.settle finds it.
static func name_of(k: String, v: int, skin := "") -> String:
	if Skirts.knows(k): return Skirts.name_of(k, v)
	var n: String = Build.KIND[k].n
	if v < 0 or not NAME.has(k) or skin == "dry": return n      # a low wall on the ground is laid dry, and called so
	if k == "window" and Opening.look(v) == Opening.HATCH and skin in ["stone", "lime"]: return "Arrow slit"
	return NAME[k].get(v / 3 if k in Joinery.STONES else Opening.look(v) if Opening.knows(k) else look(k, v), n)

## Sod lies on it, though its kind is thatched as well.
static func turf(k: String, v: int) -> bool: return k == "roofS" and v > 1

## Whether a piece's kind has such a look: what a save says may be from a game that knew others.
static func is_one(K: Build.Kind, v: int) -> bool: return Opening.look(v) < K.vars and v / 10 < Opening.TAKEN.size() if Opening.knows(K.k) else v < K.vars

## Which look a number stands for: walls of stone have three stones' lays of each, by the place (masonry.gd), and to a window's is added what he has chosen it to be set in (opening.gd).
static func _first(k: String, v: int) -> int: return v / 3 * 3 if k in Joinery.STONES else Skirts.number(k, v) if Skirts.knows(k) else look(k, v)

## All the looks of a kind, in the order the wheel goes through them: [which, turned in]. g: the one in his hand; where several kinds of wall meet, a window or a door shows itself in each of them.
static func all(k: String, g: Snap.Ghost = null) -> Array:
	if Skirts.knows(k): return (g.kinds if g != null and g.kinds else Skirts.FORMS).map(func(f: Array) -> Array: return [Skirts.number(f[0], f[1]), 0])      # those that go there
	var o := []
	for v: int in OF[k]:
		o.append([v * 3 if k in Joinery.STONES else v, 0])
		if v in TWO_FACES.get(k, []): o.append([v, 1])
	if g != null and Opening.knows(k):
		var p := Build.make(k, g.x, g.y, g.z, g.a)
		for to in Opening.choices(p): for v: int in OF[k]: o.append([to * 10 + v, 0])
	return o

static func _two(k: String, v: int) -> bool: return (Opening.look(v) if Opening.knows(k) else v) in TWO_FACES.get(k, [])

## Which of them the one in his hand has.
static func _now(L: Array, g: Snap.Ghost) -> int:
	var i := 0
	for j in L.size(): if L[j][0] == _first(g.k, g.v) and (L[j][1] == g.inward or L[j][1] == 0 and not _two(g.k, g.v)): i = j
	return i

## The wheel: the look after the one that is shown, or before it.
static func turn(g: Snap.Ghost, by: int) -> void:
	var L := all(g.k, g)
	chosen[_tile(g.k)] = L[posmod(_now(L, g) + by, L.size())]

## The same looks as they would stand there, for the row over the bar (ui/pieces.gd): [which of them it has now, [[its kind, its number, what it is set in (opening.gd), whether he would see its other face], ..]].
static func row(g: Snap.Ghost, him: Vector3) -> Array:
	var L := all(g.k, g)
	if Skirts.knows(g.k): return [_now(L, g), (g.kinds if g.kinds else Skirts.FORMS).map(func(f: Array) -> Array: return [f[0], f[1], "", false])]
	var out_ := g.a - PI * g.inward      # the way a better face looks out there (put), and whether he stands on that side
	var before := (Transform3D(Basis(Vector3.UP, out_), g.at()).affine_inverse() * him).z >= 0.0
	var o := []
	var p := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	p.out = g.out
	p.rests = Build.rests_on_ground(p)
	var K := p.K
	for e: Array in L:
		p.v = e[0] * PAIRS.get(g.k, 1)
		p.skin = ""
		p.K0 = K
		Build.settle(p)
		o.append([g.k, p.v % 10 if Opening.knows(g.k) else p.v, p.skin, _two(g.k, e[0]) and (e[1] == 1) == before])
	return [_now(L, g), o]

## The same as this one: its look comes to hand with it.
static func like(p: Build.Piece) -> void:
	if not has(p.k): return
	chosen[_tile(p.k)] = [_first(p.k, p.v), inward(p, Build.near(p.x, p.z, 3.2)) if _two(p.k, p.v) else 0]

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
	if K.fam == "U": return 0      # what a panel is its place says (skirts.gd)
	if not has(K.k): return Build.which(K, X.origin.x, X.origin.y, X.origin.z)
	if PAIRS.has(K.k):
		var e: int = chosen[K.k][0] if chosen.has(K.k) else 0
		var last := -1
		if not chosen.has(K.k): for p in R: if p != but and p.k == K.k and p.id > last:
			last = p.id
			e = look(p.k, p.v)
		return e * PAIRS[K.k] + Build.which(K, X.origin.x, X.origin.y, X.origin.z)
	var stones := Build.which(K, X.origin.x, X.origin.y, X.origin.z) if K.k in Joinery.STONES else 0
	if chosen.has(K.k): return chosen[K.k][0] + stones
	var q := beside(K, X, R, but, true)
	if q == null:      # over or under it, or a window along the same wall
		for p in R: if p != but and p.k == K.k and (q == null or p.id > q.id) and (K.k != "stoneW" or absf(p.y - X.origin.y) < 0.4): q = p      # a low wall in the yard is not as the breastwork over it
	if K.k in Joinery.STONES: return stones + (_first(K.k, q.v) if q else _white(K, X, R, but))
	if q and Opening.knows(K.k): return Opening.look(q.v)      # what that one was set in is its own affair
	return q.v if q else Build.which(K, X.origin.x, X.origin.y, X.origin.z)

## A wall of stone is limewashed by itself where the one under it or beside it is.
static func _white(K: Build.Kind, X: Transform3D, R: Array[Build.Piece], but: Build.Piece) -> int:
	for q in R:
		if q == but or not q.k in Joinery.STONES or not Masonry.limed(q.k, q.v) or q.y > X.origin.y + 0.1 or q.y < X.origin.y - Build.WALL - 0.1: continue
		for e in Joinery.ends(q): for s: Vector3 in [K.s[0], K.s[1]]: if Timbers._flat(e, X * s) < Timbers.NEAR: return 6 if K.k == "stoneW" else 3
	return 0

## The ghost takes its look; by hand he turns it himself, and only which of its kind it is follows.
static func put(g: Snap.Ghost, K: Build.Kind, him: Vector3, by_hand: bool) -> void:
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	var R := Build.near(g.x, g.z, 3.2)
	g.v = which(K, X, R)
	if not has(g.k) or by_hand or K.fam == "r": return
	var two := _two(g.k, g.v)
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
