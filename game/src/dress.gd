class_name Dress
## What a wall he builds has round it without a piece more (Robin, 2026-12-30: "creating buildings with depth. They end up adding lot of extra pieces and snapping the weirdly offgrid"; "Its so easy to make a building into a square box"):
## round posts against a long side at every second joint, which hold it up. Stones along its foot and a flat one before its door are the player's to lay since 2026-12-31 (Robin: "It should be done by the player with "panel"-options"; skirts.gd);
## only the villages' houses, made by rule, still have them of themselves (by_rule). And a wall can be pushed out or in, a foot or two (Shift and the wheel):
## it stays on its line of the grid with its points and what it bears, only its body stands aside; cheeks, sill, the boards over it and the knees under it close by themselves.
## The shapes are tools/sculpt/walls.py. Everything is anew whenever something beside it is laid or taken (Build._round), and is drawn as a roof's eaves are (Eaves.Look).

const STEP := 0.30         ## a push of the wheel,
const MOST := 2            ## and so many of them
const CAN := ["wall", "daub", "window", "door", "elmW", "logs", "logBig"]      ## what can be pushed, and what a post stands against; not a wall of stones nor a low one
const OUTSIDE := 0.085     ## half a wall's thickness
const RUN := 4             ## a side of so many walls in a row has posts
const DOOR := 2.32         ## a door needs so much height

const NAMES := ["footRow0", "footRow1", "footRow2", "footStep", "wallPost", "bayCheek3", "bayCheek6", "bayRoof3", "bayRoof6", "bayRim3", "bayRim6", "bayLid3", "bayLid6", "baySill3", "baySill6", "bayKnee3", "bayKnee6", "bayHead", "wellRim"]

static func can(k: String) -> bool: return k in CAN

## How far its body stands out from its line, along its own z.
static func out(p: Build.Piece) -> float: return p.out * STEP

## The same as a way in the world: two walls side by side are pushed alike though one of them is turned round.
static func way(p: Build.Piece) -> Vector3: return p.X.basis.z * float(p.out)

static func alike(p: Build.Piece, q: Build.Piece) -> bool: return way(p).distance_squared_to(way(q)) < 0.01

# ---------------------------------------------------------------- what is round it

## The house is on that side of it: a floor at its foot or a roof over it.
static func covered(p: Build.Piece, side: float, R: Array[Build.Piece]) -> bool:
	var a := p.X * Vector3(p.K0.ox, 0.0, side * 0.7)
	for q in R:
		if q.K.fam in ["F", "f"]:
			if absf(Build._top(q, a, 0.0, 0.0) - p.y) < 0.3: return true
		elif q.K.fam in ["R", "r", "H", "V"]:
			var h := Build._top(q, a, 0.0, 0.0)
			if h > p.y + 1.5 and h < p.y + 6.5: return true
	return false

## The roof whose eaves lie over that side of it: how steep; nought: none.
static func under_eaves(p: Build.Piece, side: float, R: Array[Build.Piece]) -> float:
	var top := p.X * Vector3(p.K0.ox, p.K0.s[2].y, 0)
	for q in R:
		if not q.K.fam in ["R", "r", "H", "V"]: continue
		for i in (2 if q.K.corner else 1):
			var F := q.X if i == 0 else q.X * (Fit.other_half(q.K) if q.K.corner == 3 else Eaves._foot_of(q, 1))
			var l := F.affine_inverse() * top
			var foot: float = q.K.s[0].z if q.K.corner == 0 or q.K.corner == 3 else 1.0
			if absf(l.z - foot) < 0.12 and absf(l.y) < 0.2 and absf(l.x - q.K.ox) < q.K.dx + 0.05 and (F.basis.z).dot(p.X.basis.z * side) > 0.9: return Fit._pitch(q.k)
	return 0.0

## The wall that goes on from its end (side -1: its left), in the same line and at the same height, or null.
static func beside(p: Build.Piece, side: float, R: Array[Build.Piece]) -> Build.Piece:
	var e := p.X * Vector3(p.K0.s[0].x if side < 0.0 else p.K0.s[1].x, 0, 0)
	for q in R:
		if q == p or q.K.fam != "W" or absf(q.y - p.y) > 0.05 or absf(sin(q.a - p.a)) > 0.05: continue
		for j in 2:
			var f := q.X * Vector3(q.K0.s[j].x, 0, 0)
			if f.distance_squared_to(e) < 0.004 and (q.at - p.at).dot(p.X.basis.x * side) > 0.0: return q
	return null

## The wall over it (way 1) or under it (-1) that is pushed as it is.
static func _stands(p: Build.Piece, up: float, R: Array[Build.Piece]) -> bool:
	for q in R:
		if q == p or q.K.fam != "W" or absf(sin(q.a - p.a)) > 0.05 or not alike(p, q): continue
		if absf(q.y - (p.y + p.K0.s[2].y) if up > 0.0 else q.y + q.K0.s[2].y - p.y) < 0.12 and Vector2(q.x - p.x, q.z - p.z).length() < 0.2: return true
	return false

# ---------------------------------------------------------------- a wall that is pushed

## How it is closed: how high its body is, how high the boards over it are at the line, what stands beside, over and under it.
class Bay:
	var deep := 0.0            ## how far, with its way
	var high := 2.9            ## the body's top
	var steep := 0.0           ## the slope of what lies over it: 0 flat, for one pushed into the house
	var roof := false          ## boards of its own over it: no eaves are there
	var lid := true
	var sill := false
	var knees := false
	var left := true           ## its cheeks,
	var right := true
	var on_left := 0.0         ## and where the wall round the corner is pushed out too, how far it goes on to meet that one's
	var on_right := 0.0
	var knot_left := false     ## the logs of the wall round the corner run on to its own and cross them there: that closes it, and no boards do
	var knot_right := false
	var post_left := false     ## whether the post there is this one's
	var post_right := false
	var tops := PackedVector2Array()      ## how high it goes from its one end to its other: (along, up); more than two where it goes up under a slope
	func key() -> String: return "%.1f %.2f %.1f %d%d%d%d%d%d %.1f %.1f %d%d%d%d" % [deep, high, steep, int(roof), int(lid), int(sill), int(knees), int(left), int(right), on_left, on_right, int(post_left), int(post_right), int(knot_left), int(knot_right)]

## The pushed wall round the corner at its end, or null. to: they go away from each other there, and the corner between them is to be closed; else toward each other.
static func _corner(p: Build.Piece, side: float, R: Array[Build.Piece], to := true) -> Build.Piece:
	var e := p.X * Vector3(p.K0.s[0].x if side < 0.0 else p.K0.s[1].x, 0, 0)
	for q in R:
		if q == p or q.K.fam != "W" or q.out == 0 or absf(q.y - p.y) > 0.05 or absf(cos(q.a - p.a)) > 0.05: continue
		for j in 2:
			if (q.X * Vector3(q.K0.s[j].x, 0, 0)).distance_squared_to(e) > 0.004: continue
			var a := (q.at - e).dot(way(p))
			var b := (p.at - e).dot(way(q))
			if a < 0.0 and b < 0.0 if to else a > 0.0 and b > 0.0: return q
	return null

## A corner of a house of logs where one of its walls, or both, are pushed out: the wall round it from that end of this one, whose logs cross with its own there as at any other corner, each run on so far as the other has gone out
## (Neil, 2026-12-31: "two rows of log ends beside a pale post"). Null: there is no such corner, and what is pushed has its boards.
static func knot(p: Build.Piece, side: float, R: Array[Build.Piece]) -> Build.Piece:
	var of := Opening.like(p)
	if not of in Joinery.LOGS or not _square_topped(p) or beside(p, side, R) != null: return null
	var e := p.X * Vector3(p.K0.s[0].x if side < 0.0 else p.K0.s[1].x, 0, 0)
	for q in R:
		if q == p or q.K.fam != "W" or p.out == 0 and q.out == 0 or absf(q.y - p.y) > 0.05 or absf(cos(q.a - p.a)) > 0.05 or Opening.like(q) != of or not _square_topped(q): continue
		for j in 2:
			if (q.X * Vector3(q.K0.s[j].x, 0, 0)).distance_squared_to(e) > 0.004: continue
			if q.out and (p.at - e).dot(way(q)) > 0.0 or p.out and (q.at - e).dot(way(p)) > 0.0 or beside(q, -1.0 if j == 0 else 1.0, R) != null: return null
			for o in R: if o.K.fam == "P" and Timbers._flat(o.at, e) < Timbers.NEAR and o.y < p.y + 1.0 and o.y + 0.5 > p.y: return null      # a post he has set there
			return q
	return null

static func _square_topped(p: Build.Piece) -> bool: return p.K0.s.size() == 4 and p.K0.s[2].y > 2.7 and p.K0.s[3].y > 2.7

## How high up the logs of the wall round the corner run on to a pushed one, in tenths of a metre: to under what lies over it there.
static func rows_to(q: Build.Piece) -> int:
	if q.out == 0: return 31
	var b := bay(q, Build.near(q.x, q.z, 3.6))
	return 31 if not b.lid else floori(b.high * 10.0)

## How high a wall goes, from its one end to its other: at its ends and where the line of its top bends.
static func _tops(K: Build.Kind) -> PackedVector2Array:
	var x0 := K.s[0].x
	var x1 := K.s[1].x
	var o := PackedVector2Array([Vector2(x0, K.s[2].y)])
	if K.cut != null:
		var tall := float(Build.KIND[K.k].w[0][3]) if not Fit.OPENING.has(K.k) else 2.8
		var t := K.cut.top
		var X := []
		for q: Vector2 in [Vector2(t.x - tall, t.y), Vector2(t.z - tall, t.w), Vector2(t.x - t.z, t.y - t.w)]:
			if absf(q.y) > 0.01: X.append(-q.x / q.y)
		X.sort()
		for x: float in X: if x > maxf(x0, o[-1].x) + 0.05 and x < x1 - 0.05: o.append(Vector2(x, clampf(K.cut.high(x), 0.05, tall)))
	o.append(Vector2(x1, K.s[3].y))
	return o

static func bay(p: Build.Piece, R: Array[Build.Piece]) -> Bay:
	var b := Bay.new()
	var side := signf(p.out)
	b.deep = out(p)
	b.high = p.K0.s[2].y
	if absf(p.K0.s[2].y - p.K0.s[3].y) > 0.02 or p.K0.s.size() > 4:      # it goes up under a slope, which is over it where it stands now as well
		b.tops = _tops(p.K0)
		for t in b.tops: b.high = maxf(b.high, t.y)
	for s: float in [-1.0, 1.0]:
		var q := beside(p, s, R)
		if q != null and alike(p, q):
			if s < 0.0: b.left = false
			else: b.right = false
			continue
		if knot(p, s, R) != null:
			if s < 0.0: b.knot_left = true
			else: b.knot_right = true
		q = _corner(p, s, R)
		if q == null: continue
		if s < 0.0:
			b.on_left = absf(out(q))
			b.post_left = p.id < q.id
			b.left = false
		else:
			b.on_right = absf(out(q))
			b.post_right = p.id < q.id
			b.right = false
	b.lid = not _stands(p, 1.0, R)
	if covered(p, side, R): return b
	var foot := p.X * Vector3(p.K0.ox, 0, b.deep)
	var low := Build.ground_at(foot.x, foot.z)
	b.knees = low < p.y - 0.62
	b.sill = not _stands(p, -1.0, R) and (b.knees or covered(p, -side, R.filter(func(q: Build.Piece) -> bool: return q.K.fam in ["F", "f"])))
	b.knees = b.knees and b.sill
	if b.lid and b.tops.is_empty():
		b.steep = under_eaves(p, side, R)
		b.roof = b.steep == 0.0
		if b.roof: b.steep = 0.8
		b.high = snappedf(b.high - absf(b.deep) * b.steep - 0.10, 0.01)
	return b

static var _kinds := {}

## The kind of piece it then is: its corners stay on the line, what stops a man and what a thing must not stand in is where its body is.
static func kind(K0: Build.Kind, b: Bay) -> Build.Kind:
	var key := [K0, b.key()]
	if _kinds.has(key): return _kinds[key]
	var K := Build.Kind.new()
	for q in K0.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: K.set(q.name, K0.get(q.name))
	var x0 := K0.s[0].x
	var x1 := K0.s[1].x
	var mid := (x0 + x1) / 2.0
	var half := (x1 - x0) / 2.0
	var tall := K0.s[2].y
	var thick := K0.box_half[0].z
	if b.high < tall - 0.01:
		var c := Fit.Cut.new()
		if K0.cut != null: for f in ["x0", "x1", "z0", "z1"]: c.set(f, K0.cut.get(f))
		c.top = Vector4(b.high - 0.06, 0, 99, 0)
		K.cut = c
	K.box_inv = []
	K.box_half = PackedVector3Array()
	if b.tops.is_empty():
		Fit._box(K, Vector3(mid, b.high / 2.0, b.deep), Vector3(half, b.high / 2.0, thick))
		Fit._box(K, Vector3(mid, tall - 0.10, 0), Vector3(half, 0.10, thick))
	else:
		for i in K0.box_inv.size():      # its body in steps under the slope, and what bears the slope on its line
			var at := K0.box_inv[i].affine_inverse().origin
			var h := K0.box_half[i]
			Fit._box(K, at + Vector3(0, 0, b.deep), h)
			if at.y + h.y > 0.2: Fit._box(K, Vector3(at.x, at.y + h.y - 0.10, 0), Vector3(h.x, 0.10, thick))
	Fit._box(K, Vector3(mid, 0.03, 0), Vector3(half, 0.03, thick))
	for i in 2:
		var up := K0.s[2 + i].y / 2.0
		Fit._box(K, Vector3(x1 - 0.06 if i else x0 + 0.06, up, 0), Vector3(0.06, up, thick))
	K.w = []
	for w: Array in K0.w: K.w.append([w[0], w[1], w[2], minf(w[3], b.high), w[4], w[5] + b.deep, w[6] + b.deep])
	for i in 2:
		if not (b.right or b.knot_right if i else b.left or b.knot_left): continue
		var x := x1 - 0.045 if i else x0 + 0.045
		var high := b.high if b.tops.is_empty() else K0.s[2 + i].y
		Fit._box(K, Vector3(x, high / 2.0, b.deep / 2.0), Vector3(0.045, high / 2.0, absf(b.deep) / 2.0))
		K.w.append([x, x, 0.0, high, 0.05, 0.0, b.deep])
	for i in 2:
		var on := b.on_right if i else b.on_left
		if on == 0.0: continue
		var a := x1 if i else x0 - on
		Fit._box(K, Vector3(a + on / 2.0, b.high / 2.0, b.deep), Vector3(on / 2.0, b.high / 2.0, thick))
		K.w.append([a, a + on, 0.0, b.high, 0.09, b.deep, b.deep])
	K.r = K0.r + absf(b.deep)
	if b.sill:      # he can go into it
		K.deck = true
		K.ox = mid + (b.on_right - b.on_left) / 2.0
		K.dx = half + (b.on_right + b.on_left) / 2.0
		K.dz0 = minf(0.0, b.deep)
		K.dz1 = maxf(0.0, b.deep)
		K.dy0 = 0.0
		K.dy1 = 0.0
	_kinds[key] = K
	return K

## Why it cannot be pushed so, or nothing.
static func why(p: Build.Piece, R: Array[Build.Piece]) -> String:
	if p.out == 0: return ""
	if p.slot >= 0: return Why.theirs("their_house", "Arnor")
	var b := bay(p, R)
	if absi(p.out) > 1 and not b.tops.is_empty() and not covered(p, signf(p.out), R): return Why.way(Why.roof(p.at, R)) if Why.roof(p.at, R) != null else Why.say("way", "roof")
	if p.K0.leaf and b.tops.is_empty() and b.high < DOOR: return Why.way(Why.roof(p.at, R)) if Why.roof(p.at, R) != null else Why.say("way", "roof")
	for s: float in [-1.0, 1.0]: if _corner(p, s, R, false) != null: return Why.way(_corner(p, s, R, false))
	var K := kind(p.K0, b)
	for q in R:      # what stands where its body is to be
		if q == p or q.K.fam in ["F", "f", "U", "R", "r", "H", "V", "I", "B", "K", "N"] or q.k in Build.HUNG or q.K.fam == "W" and alike(p, q): continue
		for x: float in [-0.7, 0.0, 0.7]:
			for y: float in [0.4, 1.4]:
				if y < b.high and Build._by(q, p.X * Vector3((K.s[0].x + K.s[1].x) / 2.0 + x * (K.s[1].x - K.s[0].x) / 2.0, y, b.deep), 0.05): return Why.way(q)
	return ""

# ---------------------------------------------------------------- what is drawn

## All that is drawn with a wall beside its own shape. in_hand: a ghost has only what closes it.
static func look(p: Build.Piece, b: Bay, R: Array[Build.Piece], in_hand := false) -> Eaves.Look:
	var L := Eaves.Look.new()
	if b != null: _close(L, p, b)
	if not in_hand and p.slot < 0:      # Arnor's house has its own
		if by_rule: _foot(L, p, b, R)
		_posts(L, p, R)
	return L

static func _add(L: Eaves.Look, m: Mesh, F: Transform3D) -> void: L.more.append([m, F, Vector4.ZERO, Eaves.NO_CUT])

static func _close(L: Eaves.Look, p: Build.Piece, b: Bay) -> void:
	var K := p.K0
	var x0 := K.s[0].x
	var x1 := K.s[1].x
	var tall := K.s[2].y
	var l := x0 - b.on_left
	var r := x1 + b.on_right
	var F := Transform3D(Basis.from_scale(Vector3((r - l) / 2.0, 1, 1)), Vector3((l + r) / 2.0, 0, 0))
	var T := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) if b.deep < 0.0 else Transform3D.IDENTITY      # the shapes look toward +z
	var n := "3" if absf(b.deep) < 0.45 else "6"
	var over := tall - (0.06 if b.steep > 0.0 else 0.02)
	var logs := Opening.like(p) in Joinery.LOGS
	if b.left and not b.knot_left: _add(L, _cheek(n, over, b, true, logs), Transform3D(Basis.IDENTITY, Vector3(x0 + 0.045, 0, 0)) * T)
	if b.right and not b.knot_right: _add(L, _cheek(n, over if b.tops.is_empty() else K.s[3].y - 0.02, b, true, logs), Transform3D(Basis.IDENTITY, Vector3(x1 - 0.045, 0, 0)) * T)
	for i in 2:      # round a corner of the house: its front goes on to the other's, and a round post stands where they meet
		var on := b.on_right if i else b.on_left
		if on == 0.0 or (b.knot_right if i else b.knot_left): continue
		var s := 1.0 if i else -1.0
		_add(L, _cheek("3" if on < 0.45 else "6", b.high, b, false, logs), Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(x1 if i else x0, 0, b.deep)))
		if b.post_right if i else b.post_left:
			var at := Vector3((x1 if i else x0) + s * on, 0, b.deep)
			_add(L, _post(_down(p, p.X * at)), Transform3D(Basis.from_scale(Vector3(1, (b.high + 0.02) / 2.74, 1)), at))
	if b.lid and not b.tops.is_empty():      # under a slope: boards along it, and what bears it on the line of the wall
		for i in b.tops.size() - 1:
			var q := b.tops[i]
			var w := b.tops[i + 1]
			var A := Transform3D(Basis(Vector3((w.x - q.x) / 2.0, (w.y - q.y) / 2.0, 0), Vector3.UP, Vector3.BACK), Vector3((q.x + w.x) / 2.0, (q.y + w.y) / 2.0, 0))
			_add(L, Shades.mesh("bayLid" + n), A.translated_local(Vector3(0, -0.02, 0)) * T)
			for y: float in [0.07, 0.19]: _add(L, Shades.mesh("bayHead"), A.translated_local(Vector3(0, -y, 0)))
	elif b.lid:
		var slope := Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3(0, -b.steep, 1)), Vector3(0, over, 0))
		_add(L, _to_corner("bayLid" + n, F.basis.x.x, l, r, x0, x1, b), F * T * slope)
		if b.roof:
			var up := T * slope.translated(Vector3(0, 0.03, 0))
			_add(L, _to_corner("bayRoof" + n, F.basis.x.x, l, r, x0, x1, b), F * up)
			for i in 2:
				if b.right if i else b.left: _add(L, Shades.mesh("bayRim" + n), Transform3D(Basis.IDENTITY, Vector3(x1 + 0.012 if i else x0 - 0.012, 0, 0)) * up)
		if b.steep > 0.0:
			_add(L, Shades.mesh("bayHead"), F * Transform3D(Basis.IDENTITY, Vector3(0, b.high - 0.07, b.deep)))
			for y: float in [0.09, 0.21]: _add(L, Shades.mesh("bayHead"), Transform3D(Basis.from_scale(Vector3((x1 - x0) / 2.0, 1, 1)), Vector3((x0 + x1) / 2.0, tall - y, 0)))      # the wall's plate goes on across the opening: what lies over it, and a beam's end, rests on that
		elif not b.roof: for y: float in [0.07, 0.19]: _add(L, Shades.mesh("bayHead"), F * Transform3D(Basis.IDENTITY, Vector3(0, tall - y, 0)))      # set back: what is over it keeps its line, down to a round beam there
	if b.sill: _add(L, Shades.mesh("baySill" + n), F * T)
	if b.knees: for x: float in [-0.72, 0.72]: _add(L, Shades.mesh("bayKnee" + n), Transform3D(Basis.IDENTITY, F * Vector3(x, 0, 0)) * T)

## The boards over a pushed wall that go on round a corner of the house end in the slanting line where the other wall's begin: whole, both stood up through each other there in jagged ends (three judges, 2026-12-31).
static func _to_corner(n: String, wide: float, l: float, r: float, x0: float, x1: float, b: Bay) -> ArrayMesh:
	if b.on_left == 0.0 and b.on_right == 0.0: return Shades.mesh(n)
	var turned := b.deep < 0.0      # the shape stands turned round (T): its left is the wall's right
	var a := (r - x1 if turned else x0 - l) / wide      # how far past the wall's end it goes on either side, in its own measure
	var c := (x0 - l if turned else r - x1) / wide
	var key := "%s %.3f %.3f %.2f" % [n, a, c, b.deep]
	if _cheeks.has(key): return _cheeks[key]
	var A := Shades.mesh(n).surface_get_arrays(0)
	var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var deep := absf(b.deep)
	for i in V.size():
		var u := clampf(V[i].z / deep, 0.0, 1.3)
		if a > 0.0: V[i].x = maxf(V[i].x, -1.0 + a * (1.0 - u) - 0.012 / wide)
		if c > 0.0: V[i].x = minf(V[i].x, 1.0 - c * (1.0 - u) + 0.012 / wide)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Data.COLOUR)
	_cheeks[key] = m
	return m

static var _cheeks := {}

## logs: beside logs it is of their shade.
## The boards of a cheek end in what lies over them, and the outermost in the wall itself: where they ended before both there was a crack at the upper corner, between the beam along the head and the boards over it.
static func _cheek(n: String, over: float, b: Bay, slanted := true, logs := false) -> ArrayMesh:
	var steep := b.steep if slanted else 0.0
	var low := 0.32 if b.sill and not b.knees else 0.0      # into the ground, between the stones
	var key := "%s %.2f %.2f %.2f%s" % [n, over, steep, low, " logs" if logs else ""]
	if _cheeks.has(key): return _cheeks[key]
	var a := (Shades.like("bayCheek" + n, "log") if logs else Shades.mesh("bayCheek" + n)).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var edge := float(n) / 10.0 - 0.07
	for i in V.size():
		if V[i].z > edge: V[i].z += 0.055
		V[i].y = minf(V[i].y, over - (0.0 if slanted else 0.02) - maxf(0.0, V[i].z) * steep) - (low if V[i].y < 0.13 else 0.0)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_cheeks[key] = m
	return m

## Which side of it is out of doors: 1 or -1; nought when it is not plain.
static func outside(p: Build.Piece, R: Array[Build.Piece]) -> float:
	var a := covered(p, 1.0, R)
	var b := covered(p, -1.0, R)
	return 0.0 if a == b else -1.0 if a else 1.0

static var by_rule := false      ## the villages' houses are being made (tests/homes_make.gd): stones come along the foot of their walls and a flat one before their doors. What he builds himself has none that he has not chosen (Skirts)

## The stones along its foot, the flat one before a door.
static func _foot(L: Eaves.Look, p: Build.Piece, b: Bay, R: Array[Build.Piece]) -> void:
	if not p.rests or p.K0.k in Joinery.STONES or p.rock: return
	var side := outside(p, R)
	if side == 0.0: return
	for q in R: if q.k == "found" and absf(q.y - p.y) < 0.6 and absf((q.inv * p.at).x) < 1.1 and absf((q.inv * p.at).z) < 1.1: return
	var x0 := p.K0.s[0].x
	var x1 := p.K0.s[1].x
	for i in 2:      # and on to where the logs run
		var q := knot(p, -1.0 if i == 0 else 1.0, R)
		if q == null: continue
		if i: x1 += STEP * absi(q.out)
		else: x0 -= STEP * absi(q.out)
	var z := side * (OUTSIDE + 0.055) + (b.deep if b != null else 0.0)
	var A := p.X * Vector3(x0, 0, z)
	var B := p.X * Vector3(x1, 0, z)
	var ya := Build.ground_at(A.x, A.z) - p.y
	var yb := Build.ground_at(B.x, B.z) - p.y
	if minf(ya, yb) < -0.42 or maxf(ya, yb) > 0.7: return
	if side < 0.0:      # turned to look out: its own left is the wall's right
		var t := ya
		ya = yb
		yb = t
	var T := Transform3D(Basis(Vector3.UP, PI if side < 0.0 else 0.0), Vector3((x0 + x1) / 2.0, 0, z))
	if p.K0.leaf:
		_add(L, Shades.mesh("footStep"), T * Transform3D(Basis.IDENTITY, Vector3(0, maxf(minf((ya + yb) / 2.0, -0.02), -0.3), 0.16)))
		return
	var w := (x1 - x0) / 2.0
	_add(L, Shades.mesh("footRow%d" % (p.id % 3)), T * Transform3D(Basis(Vector3(w, (yb - ya) / 2.0, 0), Vector3.UP, Vector3.BACK), Vector3(0, (ya + yb) / 2.0, 0)))

const JOISTS := ["floor", "floorS", "floorE", "floorBig", "floorP"]
const HANGS := 0.8         ## so high over the ground is the edge of a floor seen from under it

## Where the joists of an upper floor end in the open, at the well of a stair or on the line a wall was pushed away from, a beam goes across their ends (three judges, 2026-12-31: "ceiling joists cut off by a stair"): 1 its near edge (+z), 2 the far one.
static func edges(p: Build.Piece, R: Array[Build.Piece]) -> int:
	var o := 0
	var K := p.K
	for i in 2:
		var z := maxf(K.dz0, K.dz1) if i == 0 else minf(K.dz0, K.dz1)
		var n := 1.0 if i == 0 else -1.0
		var u := _edge(K, z)
		if u.y - u.x < 0.3: continue
		var m := p.X * Vector3((u.x + u.y) / 2.0, 0, z)
		if Build.ground_at(m.x, m.z) > p.y - HANGS: continue
		var open := false
		for x: float in [0.1, 0.5, 0.9]:
			var e := p.X * Vector3(lerpf(u.x, u.y, x), 0, z)
			var on := e + p.X.basis.z * n * 0.15
			var held := false
			for q in R:
				if q == p: continue
				match q.K.fam:
					"F", "f":
						if absf(q.y - p.y) > 0.12: continue
						var l := q.inv * on
						held = absf(l.x - q.K.ox) < q.K.dx + 0.02 and l.z > minf(q.K.dz0, q.K.dz1) - 0.02 and l.z < maxf(q.K.dz0, q.K.dz1) + 0.02
					"W", "B":
						if q.out or absf(q.y + (q.K0.s[2].y if q.K.fam == "W" else 0.0) - p.y) > 0.25: continue
						var l := q.inv * e
						held = absf(l.z) < 0.2 and l.x > q.K0.s[0].x - 0.1 and l.x < q.K0.s[1].x + 0.1
				if held: break
			open = open or not held
		if open: o |= 1 << i
	return o

static func trimmers(p: Build.Piece, e: int, F: Array = []) -> Eaves.Look:
	var L := Eaves.Look.new()
	for q: Array in F: _add(L, Shades.mesh("wellRim"), _side(p.K, q[0]) * Transform3D(Basis.from_scale(Vector3((q[2] - q[1]) / 2.0, 1, 1)), Vector3((q[1] + q[2]) / 2.0, 0.003 * (q[0] / 2), 0)))
	var z := Vector2(maxf(p.K.dz0, p.K.dz1) - 0.06, minf(p.K.dz0, p.K.dz1) + 0.06)
	for i in 2:
		if not e & (1 << i): continue
		var u := _edge(p.K, z[i])
		_add(L, Shades.mesh("bayHead"), Transform3D(Basis.from_scale(Vector3((u.y - u.x) / 2.0, 1, 1)), Vector3((u.x + u.y) / 2.0, -0.127, z[i])))
	return L

const RIM := 0.13          ## so broad is the plank over the ends of the boards round a stair's opening
const WELL := 4.6          ## and no wider than this is an opening

## The edges of a floor that look into a stair's opening, which get a frame of planks by themselves (three judges, 2026-12-31: "Floorboards end in splinters round a hole"): [which side of it, from, to along that]. An opening is what a stair comes up through and
## what has a floor or a wall again on its other side; the edge of a porch that a stair goes up to is none.
static func wells(p: Build.Piece) -> Array:
	var o := []
	p.looks_out = true
	var S: Array[Build.Piece] = []
	var near := Build.near(p.x, p.z, 6.5)
	for q in near: if absf(q.y + Build.WALL - p.y) < 0.15 and Treads.knows(q.k): S.append(q)
	if S.is_empty(): return o
	var R: Array[Build.Piece] = []
	for q in near:
		var up := q.y - p.y
		if up > 0.25 or up < -3.4: continue
		match q.K.fam:
			"F", "f": if absf(up) < 0.12: R.append(q)
			"W": if absf(up) < 0.12 or absf(up + q.K0.s[2].y) < 0.25: R.append(q)
	p.looks_out = false
	for i in 4:
		var X := p.X * _side(p.K, i)
		var half := p.K.dx if i < 2 else absf(p.K.dz1 - p.K.dz0) / 2.0
		var Y := X.affine_inverse()
		var stairs := false
		for q in S:
			var c := Y * q.at
			stairs = stairs or c.z > -2.7 and c.z < WELL + 1.5 and absf(c.x) < half + 2.9
		if not stairs: continue
		var by: Array[Build.Piece] = []      # who can be there at all
		for q in R:
			var c := Y * q.at
			if absf(c.z) < 3.2 and absf(c.x) < half + 3.2: by.append(q)
		# from where to where nothing is on its other side: looked for at every quarter of a metre, and then where it begins and ends
		var n := maxi(3, roundi(half * 8.0))
		var from := 99.0
		var to := 99.0
		var last := -half + 0.03
		for j in n + 1:
			var x := lerpf(-half + 0.03, half - 0.03, float(j) / n)
			var open := _open(X, x, p, by)
			if open and from > 90.0: from = -half if j == 0 else _where(X, last, x, p, by)
			elif not open and from < 90.0:
				to = _where(X, x, last, p, by)
				break
			last = x
		if from > 90.0: continue
		p.looks_out = true
		if to > 90.0: to = half
		if to - from < 0.25: continue
		var mid := (from + to) / 2.0
		var far := 0.0
		for k in range(1, int(WELL / 0.2)):
			if _closed(X * Vector3(mid, 0, 0.12 + k * 0.2), p, R):
				far = 0.12 + k * 0.2
				break
		if far == 0.0: continue
		stairs = false
		for q in S:      # over it, or beside it: an opening need not be square
			for k in int(far / 0.4) + 1:
				var l := q.inv * (X * Vector3(mid, 0, 0.12 + k * 0.4))
				if absf(l.x) < 2.9 and absf(l.z) < 2.6: stairs = true
		if not stairs: continue
		for s: float in [-1.0, 1.0]:      # round the opening's corner, over the end of the one there
			var e := from if s < 0.0 else to
			if _closed(X * Vector3(e + s * 0.08, 0, 0.12), p, by, true) and _closed(X * Vector3(e + s * 0.08, 0, -0.08), p, by, true):
				if s < 0.0: from -= RIM
				else: to += RIM
		o.append([i, snappedf(from, 0.01), snappedf(to, 0.01)])
	return o

static func _open(X: Transform3D, x: float, p: Build.Piece, R: Array[Build.Piece]) -> bool:
	return Build._top(p, X * Vector3(x, 0, -0.06), 0.0, 0.0) > -1e8 and not _closed(X * Vector3(x, 0, 0.12), p, R)

## Between a place along the edge that is closed and one that is open: where it opens.
static func _where(X: Transform3D, shut: float, open: float, p: Build.Piece, R: Array[Build.Piece]) -> float:
	for i in 4:
		var m := (shut + open) / 2.0
		if _open(X, m, p, R): open = m
		else: shut = m
	return (shut + open) / 2.0

## A side of a floor as it is seen from its middle: x along its edge, z out over it. 0 its near edge (+z), 1 the far one, 2 its left, 3 its right.
static func _side(K: Build.Kind, i: int) -> Transform3D:
	var mid := (K.dz0 + K.dz1) / 2.0
	match i:
		0: return Transform3D(Basis.IDENTITY, Vector3(K.ox, 0, maxf(K.dz0, K.dz1)))
		1: return Transform3D(Basis(Vector3.UP, PI), Vector3(K.ox, 0, minf(K.dz0, K.dz1)))
		2: return Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(K.ox - K.dx, 0, mid))
	return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(K.ox + K.dx, 0, mid))

## A floor or a wall is there, at the height of that floor.
static func _closed(w: Vector3, p: Build.Piece, R: Array[Build.Piece], floors := false) -> bool:
	for q in R:
		if q.K.fam == "W":
			if floors: continue
			var l := q.inv * w
			if absf(l.z) < 0.16 and l.x > q.K0.s[0].x - 0.05 and l.x < q.K0.s[1].x + 0.05: return true
		elif Build._top(q, w, 0.0, 0.0) > -1e8: return true
	return false

## From where to where a floor's edge goes at its end z: in a round tower the walls cut it short (Askew).
static func _edge(K: Build.Kind, z: float) -> Vector2:
	var u := Vector2(K.ox - K.dx, K.ox + K.dx)
	if K.askew: u = Vector2(maxf(u.x, K.cut.sides.z + K.cut.sides.w * z), minf(u.y, K.cut.sides.x + K.cut.sides.y * z))
	return u

## The walls in its row from its end on, as many as there are.
static func row(p: Build.Piece, side: float) -> Array[Build.Piece]:
	var o: Array[Build.Piece] = []
	var at := p
	var s := side
	while o.size() < 24:
		var q := beside(at, s, Build.near(at.x, at.z, 3.4))
		if q == null or q in o or q == p: break
		o.append(q)
		if cos(q.a - at.a) < 0.0: s = -s
		at = q
	return o

## Round posts against a long side, at every second joint counted from both its ends; the older of two walls has the one between them.
static func _posts(L: Eaves.Look, p: Build.Piece, R: Array[Build.Piece]) -> void:
	if not _bears(p): return
	var side := outside(p, R)
	if side == 0.0: return
	var l := _of_row(row(p, -1.0))
	var r := _of_row(row(p, 1.0))
	var n := l.size() + r.size() + 1
	if n < RUN: return
	for i in 2:
		var N := r if i else l
		if N.is_empty() or N[0].id < p.id: continue
		var j := N.size()      # so many walls lie past this joint
		if mini(j, n - j) % 2 == 1: continue
		if Faces.on_joint(p.X * Vector3(p.K0.s[1].x if i else p.K0.s[0].x, 0, 0), p.X.basis.z * side, R): continue      # not through a shield that hangs there
		var at := Vector3(p.K0.s[1].x if i else p.K0.s[0].x, 0, side * (OUTSIDE + 0.045))
		_add(L, _post(_down(p, p.X * at)), Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), at))

## The ground may lie a little under the foot of a wall: so far a round post against it goes on down, a hand's breadth into the earth. (Under the villages' walls lie stones, and it stands on those.)
static func _down(p: Build.Piece, at: Vector3) -> float:
	var g := at.y - Build.ground_at(at.x, at.z)
	return 0.0 if by_rule or not p.rests or g < -0.02 or g > 0.45 else snappedf(g + 0.14, 0.05)

## Whether a shape is a round post, as it is or gone on down.
static func is_post(m: Mesh) -> bool: return m == Shades.mesh("wallPost") or m in _long.values()

static var _long := {}
static func _post(down: float) -> ArrayMesh:
	var m := Shades.mesh("wallPost")
	if down <= 0.0: return m
	var key := "%d %.2f" % [m.get_instance_id(), down]
	if _long.has(key): return _long[key]
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in V.size(): if V[i].y < 0.1: V[i].y -= down
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_TANGENT] = null
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_long[key] = o
	return o

static func _bears(p: Build.Piece) -> bool: return p.k in CAN and p.out == 0 and p.K0.cut == null

static func _of_row(R: Array[Build.Piece]) -> Array[Build.Piece]:
	var o: Array[Build.Piece] = []
	for q in R:
		if not _bears(q): break
		o.append(q)
	return o
