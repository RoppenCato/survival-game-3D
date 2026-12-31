class_name Hearths
## What a fire brings with it in a house he has built, with no piece more on the board and nothing to choose (Robin, 2026-12-30: "It would be nice if the roofs automatically helped lean out a bit and to give it more depth and volume"):
## a small raised roof over the ridge above it, where the smoke goes out, or a hat of straw where the roof goes up to a point; a bed of flat stones and clay under it where it stands on boards, one long hearth where several stand in a row; and of an evening the light in the windows of the room it
## is in, as the villages' houses have it. The bed and the smoke hole are drawn as a part of the fire (Build.Piece.trim, as a roof's eaves are), so they go when it goes. Nothing of it is saved and nothing of it is in his way:
## all is reckoned anew when anything has been laid or taken, a little of it each frame. The shapes are tools/sculpt/hearths.py.

const HOT := ["hearth", "hearthB", "fireC", "fireS"]      ## the fires he cooks at: a ring of stones, a raised bed, a fireplace of clay and one of stone
const WALLED := ["fireC", "fireS"]                        ## these have a hood of their own
const NEAR := 2.4           ## fires no farther apart than this, with nothing between them, smoke together
const REACH := 4.3          ## fires so near each other in a row have one bed,
const ASIDE := 0.35         ## if none stands farther than this from its line
const SIDE := 0.81          ## from the middle of a bed to its edge
const HOLE := 0.95          ## a smoke hole's middle stands so far from the ridge's end
const WIDE := 6.0           ## over a house no wider than this a smoke hole is of the smaller size:
const SMALL := 0.75         ## three quarters, and so much higher up, or its opening would lie in the thatch
const HIGHER := 0.125
const HIPS := 0.35          ## and so much nearer to where it ends over a hip
const OFF := 1.7            ## a fire so far from under the ridge still smokes out through it
const HIGHEST := 16.0       ## and no higher than this over it
const NAMES := ["smokeHole", "smokeHat", "hearthOne", "hearthEnd", "hearthMid0", "hearthMid1", "fireBedEnd", "fireBedMid0", "fireBedMid1", "fireLogs"] + Flues.NAMES

static var _seen := -1
static var _wait := 0.0
static var _rows: Array = []             ## rows of fires still to be looked at, those together that smoke together,
static var _holes: Array[Vector3] = []   ## and where there is a smoke hole already
static var _dark := false                ## the windows are to be looked at

## How the spit and the pot stand at one of his fires: how high over its foot, how large, how turned.
static func spit(k: String, p: Dictionary) -> Dictionary:
	if k in WALLED: return {"up": 0.36, "spit": 0.76, "a": float(p.a)}
	return {"up": 0.28, "a": float(p.a)} if k == "hearthB" else {}

static func start() -> void:
	Flues.start()
	_seen = -1
	_rows = []
	_lights = []
	_dark = false
	panes = null
	lit = []
	_shine = []

static func tick(dt: float) -> void:
	if Build.it == null: return
	if _seen != Build.version:
		_seen = Build.version
		Flues.forget()
		var F := Build._burning.filter(func(p: Build.Piece) -> bool: return p.k in HOT)
		_rows = _together(in_rows(F.filter(func(p: Build.Piece) -> bool: return p.k == "hearth")) + in_rows(F.filter(_raised))) + F.filter(func(p: Build.Piece) -> bool: return p.k in WALLED).map(func(p: Build.Piece) -> Array: return [[p]])
		_rows.sort_custom(func(a: Array, b: Array) -> bool: return _first(a).id < _first(b).id)      # one that goes into another's flue comes after it
		_holes = []
		_lights = []
		_dark = true
		_wait = 0.3
	if _rows:
		if _rows[0].any(func(r: Array) -> bool: return r.any(func(p: Build.Piece) -> bool: return p.pop >= 0.0)): return      # once it has sprung into its place
		_look(_rows.pop_front())
		return
	_wait -= dt
	if _wait > 0.0: return
	if _dark:
		_dark = false
		_gather()
	elif _lights: _flood()
	elif _to_light:
		_to_light = false
		_hang()
	elif _shine and _lamps_of != Lights.it: _give_light()

## All of it at once, for tests and pictures.
static func now() -> void:
	for p in Build.parts: p.pop = -1.0
	_seen = -1
	for i in 400:
		tick(1.0)
		if _rows.is_empty() and not _dark and _lights.is_empty() and not _to_light: break

# ---------------------------------------------------------------- fires in a row

static func _on(p: Build.Piece) -> Vector3: return p.X * Vector3(0, 0, p.K.fire_out)

## The fires as they stand: those in a line within reach of each other together, from one end to the other.
static func in_rows(F: Array) -> Array:
	var R := F.map(func(p: Build.Piece) -> Array: return [p])
	var pairs := []
	for i in F.size():
		for j in i:
			var d := _on(F[i]).distance_to(_on(F[j]))
			if d < REACH and d > 0.7 and absf(F[i].y - F[j].y) < 0.12: pairs.append([d, j, i])
	pairs.sort()
	for q: Array in pairs:
		var a: Build.Piece = F[q[1]]
		var b: Build.Piece = F[q[2]]
		var A: Array = []
		var B: Array = []
		for r: Array in R:
			if a in r: A = r
			if b in r: B = r
		if is_same(A, B) or not (a == A[0] or a == A[-1]) or not (b == B[0] or b == B[-1]) or not _clear(a, b): continue
		if a == A[0]: A.reverse()
		if b == B[-1]: B.reverse()
		var both := A + B
		var from := _on(both[0])
		var along := (_on(both[-1]) - from).normalized()
		if both.any(func(p: Build.Piece) -> bool: return (_on(p) - from).cross(along).length() > ASIDE): continue
		R = R.filter(func(r: Array) -> bool: return not is_same(r, A) and not is_same(r, B))
		R.append(both)
	return R

## Nothing stands between two fires, neither a wall nor a table.
static func _clear(a: Build.Piece, b: Build.Piece) -> bool:
	var o := _on(a) + Vector3(0, 0.25, 0)
	var e := _on(b) + Vector3(0, 0.25, 0)
	var d := (e - o).normalized()
	var mid := (o + e) / 2.0
	for q in Build.near(mid.x, mid.z, REACH):
		if q == a or q == b or q.k in Build.FLAT or q.K.fam in ["F", "f"] or q.k in HOT: continue
		if Build.ray(q, o, d, 0.4, o.distance_to(e) - 0.4, 0.3) < 1e8: return false
	return true

## Rows and single fires near each other, with nothing between: they have one way out.
static func _together(R: Array) -> Array:
	var G := R.map(func(r: Array) -> Array: return [r])
	var i := 0
	while i < G.size():
		var j := i + 1
		while j < G.size():
			var by := false
			for r: Array in G[i]: for t: Array in G[j]: for p: Build.Piece in r: for q: Build.Piece in t: by = by or absf(p.y - q.y) < 0.5 and _on(p).distance_to(_on(q)) < NEAR and _clear(p, q)
			if by:
				G[i] = G[i] + G[j]
				G.remove_at(j)
				j = i + 1
			else: j += 1
		i += 1
	return G

## The first of them has all that they have together.
static func _first(G: Array) -> Build.Piece:
	var by: Build.Piece = G[0][0]
	for r: Array in G: for p: Build.Piece in r: if p.id < by.id: by = p
	return by

static func _look(G: Array) -> void:
	var by := _first(G)
	var L := {}
	for r: Array in G: for p: Build.Piece in r:
		if not p.rid.is_valid(): return
		L[p] = Eaves.Look.new()
	for row: Array in G:
		var long := row.size() > 1 and (_raised(row[0]) or row.all(_on_boards)) and _long(row, L[row.reduce(_older)])
		for p: Build.Piece in row:
			if p.k == "hearthB": _bare(p, long)
			elif not long and p.k == "hearth" and _on_boards(p): _one(p, L[p])
	var smoke := outs(G, L[by], by)
	for p: Build.Piece in L:
		if p != by: Flues.set_ways(p, [])
		_show(p, L[p], smoke if p == by else [])

static func _older(m: Build.Piece, p: Build.Piece) -> Build.Piece: return p if p.id < m.id else m

static func _raised(p: Build.Piece) -> bool: return p.k == "hearthB"

## A raised bed among others in a row is one long bed: of its own shape only the fire is left.
static func _bare(p: Build.Piece, yes: bool) -> void:
	Flues.wear(p, Shades.mesh("fireLogs") if yes else Build.mesh_of(p))

static func _show(p: Build.Piece, L: Eaves.Look, smoke: Array) -> void:
	var say := hash(L.more.map(func(q: Array) -> Array: return [q[0].get_instance_id(), q[1]]))
	if say == p.dressed and p.trim.size() == L.more.size(): return
	p.dressed = say
	p.lean = L
	for r in p.trim: RenderingServer.free_rid(r)
	p.trim = []
	for q: Array in L.more: p.trim.append(Build._instance(q[0]))
	for c in p.flame.get_children(): c.queue_free()
	for at: Vector3 in smoke:
		var m := Flame.smoke(0.6 * (0.65 if float(Waters.it.get("snow", 0.0)) > 0.5 else 1.0))      # as over the villages' roofs (Village._smokes)
		m.position = at - p.flame.position
		m.visibility_range_end = 320.0
		p.flame.add_child(m)
	Build._pose(p)

static func _add(L: Eaves.Look, p: Build.Piece, m: Mesh, X: Transform3D) -> void: L.more.append([m, p.X.affine_inverse() * X, Vector4.ZERO, Eaves.NO_CUT])

# ---------------------------------------------------------------- the bed under it

## The floor of boards it stands on, or null.
static func _boards(at: Vector3) -> Build.Piece:
	for q in Build.near(at.x, at.z, 1.6):
		if q.K.fam in ["F", "f"] and q.K.stuff == "wood" and absf(Build._top(q, at, 0.02, 0.02) - at.y) < 0.1: return q
	return null

static func _on_boards(p: Build.Piece) -> bool: return _boards(_on(p)) != null

## How large a bed there is room for: 1 the whole of it, nought none: not through a wall, nor out over the floor's edge.
static func _room(at: Vector3, along: Vector3) -> float:
	var s := 1.0
	for q in Build.near(at.x, at.z, 2.6):
		if q.K.fam != "W" or absf(q.y - at.y) > 1.4: continue
		var l := q.face().affine_inverse() * at
		if absf(l.x - q.K0.ox) < 1.0 + SIDE: s = minf(s, (absf(l.z) - 0.10) / SIDE)
	if s < 0.76: return 0.0      # its own ring of stones needs as much
	var aside := along.cross(Vector3.UP)
	for k: float in [s, 0.76]:
		if k > s: continue
		var r := SIDE * k - 0.12
		if [along + aside, along - aside, -along + aside, -along - aside].all(func(d: Vector3) -> bool: return absf(Build.built(at.x + d.x * r, at.z + d.z * r, at.y + 0.1) - at.y) < 0.12): return k
	return 0.0

## Under one fire: square, and square with the boards.
static func _one(p: Build.Piece, L: Eaves.Look) -> void:
	var at := _on(p)
	var a := _boards(at).a + (p.id % 4) * PI / 2.0
	var s := _room(at, Vector3(cos(a), 0, -sin(a)))
	if s > 0.0: _add(L, p, Shades.mesh("hearthOne"), Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(s, 1, s)), at))

## Under several: its two ends, and between them as much as it takes.
static func _long(row: Array, L: Eaves.Look) -> bool:
	var a := _on(row[0])
	var b := _on(row[-1])
	b.y = a.y
	var long := a.distance_to(b)
	var x := (b - a) / long
	var n := maxi(1, roundi(long))
	var s := 1.0
	var of := "fireBed" if _raised(row[0]) else "hearth"
	if of == "hearth": for i in n + 1: s = minf(s, _room(a.lerp(b, float(i) / n), x))      # (a raised one has its room where it was set)
	if s <= 0.0: return false
	var by: Build.Piece = row.reduce(_older)
	var X := Basis(x, Vector3.UP, x.cross(Vector3.UP))
	var turn := Basis(Vector3.UP, PI)
	_add(L, by, Shades.mesh(of + "End"), Transform3D(X * Basis.from_scale(Vector3(s, 1, s)), a))
	_add(L, by, Shades.mesh(of + "End"), Transform3D(X * turn * Basis.from_scale(Vector3(s, 1, s)), b))
	for i in n: _add(L, by, Shades.mesh("%sMid%d" % [of, i % 2]), Transform3D(X * (turn if i % 4 > 1 else Basis.IDENTITY) * Basis.from_scale(Vector3(long / n, 1, s)), a.lerp(b, (i + 0.5) / n)))
	return true

# ---------------------------------------------------------------- where the smoke goes out

## A ridge as it runs over a place: where its slopes meet, which way, from where to where along it, and whether it is of sod. {} : there is none, a floor lies between, or it is too short for one (a tower's, a porch's).
static func ridge_over(at: Vector3) -> Dictionary:
	var over := Build.ceiling(at.x, at.z, at.y + 0.3)
	if over > 1e8: return {}
	var best: Build.Piece = null
	var o := Vector3.ZERO
	var m := OFF
	for q in Build.near(at.x, at.z, 3.4):
		if not _tops(q): continue
		var t := _top_of(q)
		var l := at - t
		var x := q.X.basis.x
		var off := absf(l.dot(q.X.basis.z))
		if off >= m or absf(l.dot(x)) > q.K.dx + 0.05 or t.y - at.y > HIGHEST or over < t.y - off * 1.05 - 0.9: continue
		m = off
		best = q
		o = t
	if best == null: return {}
	var x := best.X.basis.x
	var z := best.X.basis.z
	var runs: Array[Vector2] = []
	var sod := false
	for q in Build.near(o.x, o.z, 7.0):
		if not _tops(q):
			sod = sod or _of_sod(q) and best.K.fam == "I" and absf((q.at - o).dot(z)) < 1.3 and absf(q.y + q.K.s[2].y - o.y) < 0.4
			continue
		var l := _top_of(q) - o
		if absf(l.y) > 0.15 or absf(l.dot(z)) > 0.15 or absf(q.X.basis.x.dot(x)) < 0.98: continue
		runs.append(Vector2(l.dot(x) - q.K.dx, l.dot(x) + q.K.dx))
	var from := -best.K.dx
	var to := best.K.dx
	for i in runs.size():
		for r in runs:
			if r.x < to + 0.1 and r.y > to: to = r.y
			if r.y > from - 0.1 and r.x < from: from = r.x
	for q in Build.near(o.x, o.z, 7.0):      # where it ends over a sloping end there are no boards of a gable in its way
		if q.K.corner != 1: continue
		var l := q.X * Vector3(-1, q.K.up, -1) - o
		if absf(l.y) > 0.15 or absf(l.dot(z)) > 0.15: continue
		if absf(l.dot(x) - from) < 0.1: from -= HIPS
		elif absf(l.dot(x) - to) < 0.1: to += HIPS
	return {} if to - from < 2.0 * HOLE + 0.4 else {"at": o, "x": x, "from": from, "to": to, "sod": sod or _of_sod(best), "wide": _wide(o, z)}

## The tip of a roof that goes up to a point over a place: the four corners of a pyramid, or the slopes round a tower (Neil, 2026-12-31: "a fire in the tower's top room burns under straw and no smoke comes out"). {}: there is none, or a floor lies between.
static func point_over(at: Vector3) -> Dictionary:
	var over := Build.ceiling(at.x, at.z, at.y + 0.3)
	if over > 1e8: return {}
	var tips := []
	for q in Build.near(at.x, at.z, 5.0):
		var wide := 0.0
		var t := Vector3.ZERO
		if q.K.corner == 1:
			t = q.X * Vector3(-1, q.K.up, -1)
			wide = 4.0
		elif Askew.pointed(q.K):
			var run := Askew.run(Build.KIND[q.k], q.K.cut)
			t = q.X * Vector3(0, run * Fit._pitch(q.k), q.K.s[0].z - run)
			wide = run * 2.0
		else: continue
		var off := Vector2(t.x - at.x, t.z - at.z).length()
		if off > OFF or t.y - at.y > HIGHEST or over < t.y - off * 1.05 - 0.9: continue
		var one: Array = [t, 0, wide, false, q.y]
		for o: Array in tips: if o[0].distance_squared_to(t) < 0.02: one = o
		if one[1] == 0: tips.append(one)
		one[1] += 1
		one[3] = one[3] or _of_sod(q)
	for o: Array in tips:
		if o[1] < 4: continue      # the end of a ridge, a corner of the house
		var goes_on := Build.near(o[0].x, o[0].z, 5.0).any(func(q: Build.Piece) -> bool: return q.K.corner == 1 and absf(q.y + q.K.up - o[4]) < 0.1)
		return {"at": o[0], "wide": o[2] + (4.0 if goes_on else 0.0), "sod": o[3]}
	return {}

static func _of_sod(q: Build.Piece) -> bool: return q.k.begins_with("roofT") or Looks.turf(q.k, q.v)

## How wide the house is under a ridge: from foot to foot of its two slopes, each followed down from piece to piece. z: across it.
static func _wide(o: Vector3, z: Vector3) -> float:
	var sum := 0.0
	var R := Build.near(o.x, o.z, 9.0).filter(func(q: Build.Piece) -> bool: return q.K.fam in ["R", "r"] and absf((q.at - o).dot(z.cross(Vector3.UP))) < q.K.dx + 0.1)
	for s: float in [-1.0, 1.0]:
		var edge := Vector2(0.0, o.y)      # how far out it has come, and how high up it is there
		for i in 8:
			var on := edge
			for q: Build.Piece in R:
				var top := q.X * q.K.s[2]
				var foot := q.X * q.K.s[0]
				var a := (top - o).dot(z) * s
				var b := (foot - o).dot(z) * s
				if absf(a - edge.x) < 0.5 and absf(top.y - edge.y) < 0.8 and b > on.x + 0.2: on = Vector2(b, foot.y)
			if on == edge: break
			edge = on
		sum += edge.x
	return sum

## Two slopes meet over that one: it bears the thatch that closes them, or is a ridge he has laid himself.
static func _tops(q: Build.Piece) -> bool: return q.crest.is_valid() or q.K.fam == "I"

static func _top_of(q: Build.Piece) -> Vector3: return q.at if q.K.fam == "I" else q.X * Fit.crest(q.K).origin

## Over fires that smoke together one way out in the middle, over a long row several: through the ridge or the tip of the roof where that is near over them, or by a chimney (flues.gd). Gives where the smoke comes out.
static func outs(G: Array, L: Eaves.Look, by: Build.Piece) -> Array:
	var out := []
	var W: Array = []
	if by.k in WALLED: out = _flue(mouth_of(by), L, by, W)
	else:
		var a := _on(G[0][0])      # the two that are farthest apart, and how far the others stand from their line
		var b := _on(G[0][-1])
		var all: Array = []
		for r: Array in G: all.append_array(r)
		if G.size() > 1: for p: Build.Piece in all: for q: Build.Piece in all: if _on(p).distance_to(_on(q)) > a.distance_to(b) + 0.01:
			a = _on(p)
			b = _on(q)
		var n := maxi(1, roundi(a.distance_to(b) / 4.5))
		for i in n:
			var at := a.lerp(b, (i + 0.5) / n)
			var h := _hole(at, L, by)
			if h.size():
				out.append_array(h.filter(func(q: Variant) -> bool: return q != null))
				continue
			var m := Flues.Mouth.new()
			m.own = all
			m.at = at
			var long := a.distance_to(b)
			m.a = atan2(-(b - a).z, (b - a).x) if long > 0.3 else _turned(by)
			m.half.x = minf(long / n / 2.0, Flues.LONG / 2.0 - Flues.MARGIN)
			if G.size() > 1: for p: Build.Piece in all: m.half.y = maxf(m.half.y, absf((_on(p) - at).dot(Vector3(sin(m.a), 0, cos(m.a)))))
			out.append_array(_flue(m, L, by, W))
	Flues.set_ways(by, W)
	return out

static func _flue(m: Flues.Mouth, L: Eaves.Look, by: Build.Piece, W: Array) -> Array:
	var w := Flues.find(m)
	for soft: int in [1, 2, 3]: if w.kind == Flues.SHUT: w = Flues.find(m, null, soft)      # it goes up all the same, through as little as can be
	W.append(w)
	return Flues.dress(w, L, by)

## What a fire not laid yet would have over it, by itself.
static func mouth_of(p: Build.Piece) -> Flues.Mouth:
	var m := Flues.Mouth.new()
	m.own = [p]
	m.built = p.k in WALLED
	m.stone = p.k == "fireS"
	m.at = p.at if m.built else _on(p)
	m.a = p.a if m.built else _turned(p)
	return m

## Which way round its hood hangs: square with the wall beside it, or with the boards it stands on.
static func _turned(p: Build.Piece) -> float:
	var at := _on(p)
	var a := p.a
	var m := 3.0
	for q in Build.near(at.x, at.z, 3.0):
		if q.K.fam != "W" and not (q.K.fam in ["F", "f"] and m == 3.0) or absf(q.y - at.y) > 1.2: continue
		var l := q.face().affine_inverse() * at
		if q.K.fam != "W":
			if Build._top(q, at, 0.1, 0.1) > -1e8: a = q.a
		elif absf(l.x - q.K0.ox) < 1.2 and absf(l.z) < m:
			m = absf(l.z)
			a = q.a
	return a

## For the smith's hearth, whose smoke gathers before it.
static func _smoke_holes(row: Array, L: Eaves.Look, by: Build.Piece) -> Array: return outs([row], L, by)

## Through the ridge over a place, or the tip of a pointed roof: [where the smoke comes out], [null]: there is one near by already, []: neither is there.
static func _hole(at: Vector3, L: Eaves.Look, by: Build.Piece) -> Array:
	var r := ridge_over(at)
	if r.is_empty():
		var t := point_over(at)
		if t.is_empty(): return []
		if _holes.any(func(h: Vector3) -> bool: return h.distance_to(t.at) < 2.0): return [null]
		var m := SMALL if t.wide < WIDE + 0.3 else 1.0
		_holes.append(t.at)
		_add(L, by, Shades.in_sod("smokeHat") if t.sod else Shades.mesh("smokeHat"), Transform3D(Basis.from_scale(Vector3.ONE * m), t.at + Vector3(0, HIGHER if m < 1.0 else 0.0, 0)))
		return [t.at + Vector3(0, 0.85 * m + (HIGHER if m < 1.0 else 0.0), 0)]
	var o: Vector3 = r.at + r.x * clampf((at - r.at).dot(r.x), r.from + HOLE, r.to - HOLE)
	var k := SMALL if r.wide < WIDE + 0.3 else 1.0
	var up := HIGHER if k < 1.0 else 0.0
	if _holes.any(func(h: Vector3) -> bool: return h.distance_to(o) < 2.0): return [null]
	_holes.append(o)
	_add(L, by, Shades.in_sod("smokeHole") if r.sod else Shades.mesh("smokeHole"), Transform3D(Basis(r.x, Vector3.UP, r.x.cross(Vector3.UP)) * Basis.from_scale(Vector3.ONE * k), o + Vector3(0, up, 0)))
	return [o + Vector3(0, 0.75 * k + up, 0)]

# ---------------------------------------------------------------- the light in the windows

const CELL := 0.5
const N := 52                 ## so many squares a side round a light: it is seen in windows up to 13 m off
const AIR := 1                ## a roof is over that square,
const WALL := 2               ## a wall goes through it,
const LIT := 4                ## and the light comes there
const OUT := 1.4              ## what has no roof so far out from a window is outside

static var panes: MultiMeshInstance3D      ## his windows that shine; the pane itself comes with the dusk and goes with the morning by its shader, as the villages' do
static var lit: Array[Transform3D] = []    ## where they are, each looking out
static var _lights: Array = []             ## lights whose room is still to be looked through: where, on what floor
static var _windows: Array = []            ## [the piece, bits: on which side of it is light]
static var _done: Array = []
static var _to_light := false
static var _shine: Array[Lights.Source] = []
static var _lamps_of: Lights

static func _gather() -> void:
	_windows = []
	_done = []
	_to_light = true
	for p in Build.parts: if p.k == "window" and p.slot < 0 and (p.K0.cut == null or p.K0.cut.x1 - p.K0.cut.x0 > 1.9): _windows.append([p, 0])      # a narrow one has no opening (joinery.gd)
	if _windows.is_empty(): return
	for p in Build._burning:
		var at := _on(p)
		var foot := Build.floor_at(at.x, at.z, p.y + (p.K.fire_at - 0.3 if p.K.fire_at < 0.0 else 0.1))      # a lamp that hangs under a floor lights the room under it, not the one over it
		if Build.ceiling(at.x, at.z, foot + 0.1) > 1e8: continue
		if _windows.any(func(w: Array) -> bool: return Vector2(w[0].x - at.x, w[0].z - at.z).length() < N * CELL * 0.5): _lights.append(Vector3(at.x, foot, at.z))

## From one light through all of its room: under the roof, no farther than the walls (a door counts as shut, one sees over a half wall), and into which windows it comes.
static func _flood() -> void:
	var at: Vector3 = _lights.pop_back()
	for d: Array in _done:      # another light of the same room has been there
		if absf(d[0].y - at.y) < 0.4 and Vector2(d[0].x - at.x, d[0].z - at.z).length() < 5.0 and d[1][_square(d[0], at)] & LIT: return
	var c := PackedByteArray()
	c.resize(N * N)
	var o := Vector2(at.x, at.z) / CELL - Vector2(N, N) / 2.0
	for q in Build.near(at.x, at.z, N * CELL * 0.5):
		var K := q.K
		if K.deck and q.y > at.y + 1.2 and K.fam != "S":
			var u := q.X.basis.x * 0.25 / CELL
			var w := q.X.basis.z * 0.25 / CELL
			var e := q.X * Vector3(K.ox - K.dx, 0, K.dz0 if K.dz0 < K.dz1 else K.dz1) / CELL
			for i in int(K.dx * 8.0) + 1:
				for j in int(absf(K.dz1 - K.dz0) * 4.0) + 1:
					var x := int(e.x + u.x * i + w.x * j - o.x)
					var z := int(e.z + u.z * i + w.z * j - o.y)
					if x > 0 and z > 0 and x < N - 1 and z < N - 1: c[z * N + x] |= AIR
		elif K.fam == "W" and q.k != "half" and q.y < at.y + 1.1 and q.y + K.s[2].y > at.y + 1.3:
			var F := q.face()
			var e := F * Vector3(q.K0.s[0].x, 0, 0) / CELL
			var u := (F * Vector3(q.K0.s[1].x, 0, 0) / CELL - e) / 16.0
			for i in 17:
				var x := int(e.x + u.x * i - o.x)
				var z := int(e.z + u.z * i - o.y)
				if x > 0 and z > 0 and x < N - 1 and z < N - 1: c[z * N + x] |= WALL
	var first := N / 2 * N + N / 2
	var go := PackedInt32Array([first])
	c[first] = AIR | LIT
	while go.size():
		var i := go[-1]
		go.resize(go.size() - 1)
		for k: int in [i - 1, i + 1, i - N, i + N]:
			if c[k] != AIR: continue
			c[k] |= LIT
			go.append(k)
	_done.append([at, c])
	for w: Array in _windows:
		var p: Build.Piece = w[0]
		if p.y < at.y - 1.0 or p.y > at.y + 7.0 or absf(p.x - at.x) > N * CELL * 0.5 - 1.5 or absf(p.z - at.z) > N * CELL * 0.5 - 1.5: continue
		for s in 2:
			if w[1] & (1 << s): continue
			for far: float in [0.6, 0.9, 1.2]:
				var i := p.face() * Vector3(0, 0, far if s else -far)
				if not c[_square(at, i)] & LIT: continue
				var room := p.face() * Vector3(0, 0, OUT if s else -OUT)
				if Build.ceiling(room.x, room.z, at.y + 0.3) > 1e8: break      # under the eaves, or a storey that leans out, and no room: a lamp by the door there put out the windows of the hall behind it
				if p.y < at.y + 1.7 or Build.ceiling(i.x, i.z, at.y + 0.3) > p.y + 1.6: w[1] |= 1 << s      # one high up in a hall that is open to the roof
				break

static func _square(from: Vector3, at: Vector3) -> int:
	var x := clampi(int(at.x / CELL - from.x / CELL + N / 2.0), 0, N - 1)
	return clampi(int(at.z / CELL - from.z / CELL + N / 2.0), 0, N - 1) * N + x

## The panes that shine, each looking out from the light, and its light on the ground before it.
static func _hang() -> void:
	var at: Array[Transform3D] = []
	for w: Array in _windows: if w[1] in [1, 2]: at.append(w[0].face() * Transform3D(Basis(Vector3.UP, PI if w[1] == 2 else 0.0), Vector3.ZERO))      # light on both sides of it: it is between two rooms
	if at == lit and (at.is_empty() or panes != null): return
	lit = at
	if panes == null:
		panes = Lights.window_panes(lit, _early())
		Build.it.add_child(panes)
	else: Lights.lay_panes(panes, lit, _early())
	panes.visible = lit.size() > 0
	_give_light()

## A fire burns there already: his windows are the first to be lit of an evening (three judges, 2026-12-31: at half past seven every one of his houses looked dead with a fire in it).
const EARLY := 0.85
static func _early() -> PackedFloat32Array:
	var o := PackedFloat32Array()
	o.resize(lit.size())
	o.fill(EARLY)
	return o

static func _give_light() -> void:
	for s in _shine: Lights.drop(s)
	_shine = []
	_lamps_of = Lights.it
	if Lights.it == null: return
	for t in lit:
		var q := Lights.before_window(t)
		q.early = EARLY
		_shine.append(q)
