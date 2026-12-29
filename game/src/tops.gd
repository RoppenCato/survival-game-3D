class_name Tops
extends RefCounted
## What he can stand on of all that stands about: rocks, stumps, tables, barrels, boats, stone walls, fences, roofs (Robin, 2026-12-29: "A lot of things dont seem to be able
## to jump upon, like big rocks, boats etc. Like theres an invicible wall."). Each shape has a map of how high it is at every hand's breadth, made once from the shape itself
## (tests/tops_make.gd writes data/home/tops.bin): he stands on its real top, and what stops him is its real outline as high as it is there. Beasts and people go by the round
## solids (Things.near) as before; for him those of a shape with a map do not count.
## A map has two storeys where there is room for a man between them: the well's rim and the sweep over it, a stall's table and its roof.

const STEP := 0.5            ## knee high: so much he steps up as he goes
const HOP := 0.40            ## and so much over his feet he still gets onto as he comes down from a leap
const TALL := 1.7            ## what hangs higher than this over his feet he goes under
const STEEP := 1.45          ## steeper than this he slides off
const RAIL := 0.17           ## so near a boat's outer edge he has no footing
const R := 0.32              ## his girth, as Hero.MOVE.r
const NONE := -1e9
const CELL := 4.0

## The shapes that have a map, by how their names begin. Not here: fires (nobody stands in one), what is thin as a pole (racks, posts: their round solid does), plants, what lies flat.
const KINDS := ["rock_", "boulder_", "rockFormation_", "cairn_", "varde", "trailStone_", "runestone_", "cliff_", "graveMound", "graveThorgunna", "stump_", "charStump", "fallenTree", "driftwood", "logSeat",
	"bench", "table", "elmTable", "elmBench", "foodTable", "butcherTable", "workbench", "stool", "chair", "chest", "crate2", "barrel", "basket", "woodpile", "woodshed", "haystack", "hayRack", "iHay", "cart", "trough", "well",
	"quern", "choppingBlock", "sackPile", "saltBaskets", "brineTub", "saltPan", "beeSkeps", "beachedBoat", "wreckedBoat", "rowboat", "karveHull", "karveKeel", "karveRibs", "karveMast", "karvePole", "roofTree", "charPile", "burntHeap", "charredBeam", "charBeam", "brokenDoor",
	"midden", "stall_", "highSeat", "bedV", "strawBed", "cradle", "altar", "cold_floe_", "bStoneW", "bFence", "bRoof", "bRidge"]
const STONE := ["rock", "boulder", "cairn", "varde", "trailStone", "runestone", "cliff", "bStoneW", "grave"]
const SOFT := ["haystack", "iHay", "hayRack", "strawBed", "midden", "sackPile", "bRoof", "bRidge"]

class Map:
	var x0 := 0.0
	var z0 := 0.0
	var per := 16.0                    ## squares to a metre
	var nx := 0
	var nz := 0
	var top: PackedFloat32Array        ## how high it is there, NONE where it is not
	var low: PackedFloat32Array        ## and where it begins
	var top2: PackedFloat32Array       ## the same for what hangs over a man's head, or empty
	var low2: PackedFloat32Array
	var r := 0.0                       ## how far it reaches from its own middle
	var y1 := 0.0
	var corners := 0                   ## of the shape it was made from: another number, and it is made anew

## One thing with a map, where it stands.
class Stone:
	var g := -1                        ## its row among the Things, or -1
	var name := ""
	var map: Map
	var at: Transform3D
	var inv: Transform3D
	var leans := false                 ## it does not stand upright: its map is read aslant
	var x := 0.0
	var z := 0.0
	var rr := 0.0
	var y1 := 0.0
	var ax := 0.0                      ## from the world to its own squares
	var bx := 0.0
	var cx := 0.0
	var az := 0.0
	var bz := 0.0
	var cz := 0.0
	var oy := 0.0
	var sy := 1.0
	var node: Node3D = null            ## it moves (a boat): where it is, is asked for each frame

	func stand(t: Transform3D) -> void:
		at = t
		inv = t.affine_inverse()
		var up := t.basis.y.normalized()
		leans = up.y < 0.9995
		x = t.origin.x
		z = t.origin.z
		var s := maxf(t.basis.x.length(), t.basis.z.length())
		rr = pow(map.r * s + (map.y1 * t.basis.y.length() * sqrt(maxf(0.0, 1.0 - up.y * up.y)) if leans else 0.0), 2.0)
		oy = t.origin.y
		sy = t.basis.y.length()
		y1 = oy + map.y1 * sy + (sqrt(rr) * sqrt(maxf(0.0, 1.0 - up.y * up.y)) if leans else 0.0)
		ax = inv.basis.x.x * map.per
		bx = inv.basis.z.x * map.per
		cx = (inv.origin.x - map.x0) * map.per
		az = inv.basis.x.z * map.per
		bz = inv.basis.z.z * map.per
		cz = (inv.origin.z - map.z0) * map.per

	## How high it is over a place, in the world; NONE: it is not there. of: which of the map's rows.
	func high(px: float, pz: float, of: PackedFloat32Array) -> float:
		if not leans:
			var i := floori(px * ax + pz * bx + cx)
			var j := floori(px * az + pz * bz + cz)
			if i < 0 or j < 0 or i >= map.nx or j >= map.nz: return NONE
			var h := of[j * map.nx + i]
			return oy + h * sy if h > NONE else NONE
		var y := oy + map.y1 * sy * 0.5
		var l := Vector3.ZERO
		for k in 3:
			l = inv * Vector3(px, y, pz)
			var i := floori((l.x - map.x0) * map.per)
			var j := floori((l.z - map.z0) * map.per)
			if i < 0 or j < 0 or i >= map.nx or j >= map.nz: return NONE
			var h := of[j * map.nx + i]
			if h <= NONE: return NONE
			y = (at * Vector3(l.x, h, l.z)).y
		return y

static var under: Stone = null         ## what he was found to stand on last (`floor_at`)
static var _maps := {}                 ## name: Map, or null for what has none
static var _kept := {}                 ## as data/home/tops.bin has them
static var _cells := {}                ## squares of 4 m: the stones that reach into them
static var _done := {}                 ## the Things' own squares that have been looked through
static var _of := {}                   ## row of a thing: its Stone
static var _rides: Array[Stone] = []
static var _near: Array[Stone] = []
static var _near_key := 0x7fffffff

static func start() -> void:
	for d in [_cells, _done, _of, _rides]: d.clear()
	_near = []
	_near_key = 0x7fffffff
	under = null
	if _kept.is_empty():
		var b := FileAccess.get_file_as_bytes(FILE)
		if b.size(): _kept = bytes_to_var(b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP))

const FILE := "res://data/home/tops.bin.gz"

static func has(name: String) -> bool:
	if not _maps.has(name): _maps[name] = _map(name) if wanted(name) else null
	return _maps[name] != null

## Whether a round solid is that of something with a map: it does not stop him, the thing itself does.
static func stands_for(q: Array) -> bool: return q.size() > 5 and (q[5] == "boat" or has(q[5]))

static func wanted(name: String) -> bool:
	for s: String in KINDS: if name.begins_with(s): return true
	return name == "karve"

static func map_of(name: String) -> Map: return _maps[name] if has(name) else null

static func _map(name: String) -> Map:
	var m := Data.mesh(name, 0)
	if m == null: return null
	var d: Variant = _kept.get(name)
	if d == null or int(d.corners) != m.surface_get_array_len(0): d = make(name)     # a new shape, or one that has been changed since
	if d == null: return null
	var M := Map.new()
	for k: String in d: M.set(k, d[k])
	return M

# ---------------------------------------------------------------- where they stand

static func _key(x: float, z: float) -> int: return floori(x / CELL) * 65536 + floori(z / CELL)

## The stones whose edge may be within a step of a place. (Read it only.)
static func at(x: float, z: float) -> Array[Stone]:
	var k := _key(x, z)
	if k != _near_key:
		for dx: float in [-7.0, 7.0]:
			for dz: float in [-7.0, 7.0]: _look_through(x + dx, z + dz)
		_near_key = k
		_near = []
		for s: Stone in _cells.get(k, []): _near.append(s)
		for s in _rides: _near.append(s)
	return _near

## The things of one square are laid into the finer ones, the first time he comes near.
static func _look_through(x: float, z: float) -> void:
	var k := floori(x / Things.SQ) * 4096 + floori(z / Things.SQ)
	if _done.has(k): return
	_done[k] = true
	var q: Things.Square = Things.it._sq.get(k)
	if q == null: return
	for L: PackedInt32Array in q.items:
		for g in L:
			if has(Things._list[Things.kind_of[g]].name): _lay(g)
	_claim(q)

static func _lay(g: int) -> void:
	var s := Stone.new()
	s.g = g
	s.name = Things._list[Things.kind_of[g]].name
	s.map = _maps[s.name]
	s.stand(Things.xf(g))
	_of[g] = s
	_spread(s)

static func _spread(s: Stone) -> void:
	var r := sqrt(s.rr) + 0.6
	for i in range(floori((s.x - r) / CELL), floori((s.x + r) / CELL) + 1):
		for j in range(floori((s.z - r) / CELL), floori((s.z + r) / CELL) + 1):
			var k := i * 65536 + j
			if not _cells.has(k): _cells[k] = [] as Array[Stone]
			_cells[k].append(s)
	_near_key = 0x7fffffff

## Something was set down in play, or moved for good.
static func fresh(g: int) -> void:
	var was: Stone = _of.get(g)
	if was:
		for k: int in _cells: _cells[k].erase(was)
		_of.erase(g)
	var k := floori(Things.raw[g * 16 + 9] / Things.SQ) * 4096 + floori(Things.raw[g * 16 + 11] / Things.SQ)
	if (was or _done.has(k)) and has(Things._list[Things.kind_of[g]].name): _lay(g)
	_near_key = 0x7fffffff

## A boat, or whatever else moves: its node says where it is.
static func ride(name: String, node: Node3D) -> Stone:
	if not has(name): return null
	var s := Stone.new()
	s.name = name
	s.map = _maps[name]
	s.node = node
	s.stand(node.global_transform if node.is_inside_tree() else node.transform)
	_rides.append(s)
	_near_key = 0x7fffffff
	return s

static func leave(s: Stone) -> void:
	_rides.erase(s)
	_near_key = 0x7fffffff

## Once a frame, before he moves: the boats near him are where they are drawn.
static func tick(p: Vector3) -> void:
	for i in range(_rides.size() - 1, -1, -1):
		var s := _rides[i]
		if not is_instance_valid(s.node):
			_rides.remove_at(i)
			_near_key = 0x7fffffff
		elif absf(s.node.position.x - p.x) < 14.0 and absf(s.node.position.z - p.z) < 14.0 or absf(s.x - p.x) < 14.0 and absf(s.z - p.z) < 14.0: s.stand(s.node.global_transform)

## Some solids and walls that came with the world bear no name though they are a cliff's, a fence's or a wreck's. Those a map stands for are given its name, and he is no longer stopped by them.
static func _claim(q: Things.Square) -> void:
	for i in range(floori((q.x - Things.SQ / 2) / 4.0), floori((q.x + Things.SQ / 2) / 4.0)):
		for j in range(floori((q.z - Things.SQ / 2) / 4.0), floori((q.z + Things.SQ / 2) / 4.0)):
			for s: Array in Things._cells.get(i * 65536 + j, []):
				if s.size() == 5:
					var n := _over(s[0], s[1], s[3], 0.45)
					if n: s.append_array([n, -2])
			for w: Array in Things._wall_cells.get(i * 65536 + j, []):
				if w.size() == 8 and w[7]:
					var n := _over((w[0] + w[2]) / 2.0, (w[1] + w[3]) / 2.0, w[5], 0.2)
					if n.begins_with("bFence") or n.begins_with("bStoneW"): w.append(1)

## The name of what has a map over that place, or ""; near: so far beside it will do.
static func _over(x: float, z: float, top: float, near: float) -> String:
	for s: Stone in _cells.get(_key(x, z), []):
		if absf(s.y1 - top) > 7.0 or Vector2(x - s.x, z - s.z).length_squared() > s.rr + 1.0: continue
		for o: Vector2 in [Vector2.ZERO, Vector2(near, 0), Vector2(-near, 0), Vector2(0, near), Vector2(0, -near)]:
			if s.high(x + o.x, z + o.y, s.map.top) > NONE or s.map.top2.size() and s.high(x + o.x, z + o.y, s.map.top2) > NONE: return s.name
	return ""

# ---------------------------------------------------------------- what he asks

## The highest top there that is no more than `up` over his feet; NONE if there is none. `under` is then what it belongs to.
static func floor_at(x: float, z: float, y: float, up := STEP) -> float:
	var m := NONE
	under = null
	for s in at(x, z):
		var dx := x - s.x
		var dz := z - s.z
		if dx * dx + dz * dz > s.rr or s.g >= 0 and Things.off[s.g] != 0: continue
		var h := s.high(x, z, s.map.top)
		if h > m and h <= y + up:
			m = h
			under = s
		if s.map.top2.size():
			h = s.high(x, z, s.map.top2)
			if h > m and h <= y + up:
				m = h
				under = s
	return m

## How high that is which stands in the way of one with his feet at y; NONE: nothing does.
static func bar(L: Array[Stone], x: float, z: float, y: float, up: float) -> float:
	var m := NONE
	for s in L:
		if s.y1 <= y + up: continue
		var dx := x - s.x
		var dz := z - s.z
		if dx * dx + dz * dz > s.rr or s.g >= 0 and Things.off[s.g] != 0: continue
		var h := s.high(x, z, s.map.top)
		if h > y + up and h > m and _low(s, x, z, s.map.low, h) < y + TALL: m = h
		if s.map.top2.size():
			h = s.high(x, z, s.map.top2)
			if h > y + up and h > m and _low(s, x, z, s.map.low2, h) < y + TALL: m = h
	return m

## Where it begins there. Some squares of the stored maps know a top and no underside (a roof's edge, see make): they stood as posts from floor to ridge in the middle of a room, and he was held by nothing one could see.
static func _low(s: Stone, x: float, z: float, of: PackedFloat32Array, top: float) -> float:
	var l := s.high(x, z, of)
	return l if l > NONE else top - 0.5

## The underside over his head, 1e9 for the open sky.
static func ceiling(x: float, z: float, y: float) -> float:
	var m := 1e9
	for s in at(x, z):
		if s.y1 < y + 1.2: continue
		var dx := x - s.x
		var dz := z - s.z
		if dx * dx + dz * dz > s.rr or s.g >= 0 and Things.off[s.g] != 0: continue
		for low: PackedFloat32Array in [s.map.low, s.map.low2]:
			if low.is_empty(): continue
			var h := s.high(x, z, low)
			if h > y + 1.2 and h < m: m = h
	return m

const ROUND := 16
static var _ways := PackedVector2Array()
static var jam := NONE        ## he fell in between two things too close for him: so high is the lower of them, and he comes to stand on it

## Where he comes to stand who would go to a place with his feet at y: beside what is in his way, never in it. from: where he is now, free of everything.
static func aside(x: float, z: float, y: float, up: float, from: Vector2) -> Vector2:
	jam = NONE
	var L := at(x, z)
	if L.is_empty(): return Vector2(x, z)
	if _ways.is_empty():
		for i in ROUND: _ways.append(Vector2(sin(i * TAU / ROUND), cos(i * TAU / ROUND)))
	var some := false
	for s in L:
		if s.y1 > y + up:
			var dx := x - s.x
			var dz := z - s.z
			if dx * dx + dz * dz < (sqrt(s.rr) + R) * (sqrt(s.rr) + R):
				some = true
				break
	if not some: return Vector2(x, z)
	var c := Vector2(x, z)
	for go in 4:
		if bar(L, c.x, c.y, y, up) > NONE:      # his very middle is in it: he does not go there
			if go == 0 and bar(L, from.x, from.y, y, up) > NONE: return _out(L, from, y, up)
			return _free(L, from, y, up)
		var way := Vector2.ZERO
		var deep := PackedFloat32Array()
		deep.resize(ROUND)
		var any := false
		for i in ROUND:
			var d := _ways[i]
			if bar(L, c.x + d.x * R, c.y + d.y * R, y, up) <= NONE: continue
			any = true
			var a := 0.0
			var b := R
			for k in 5:
				var m := (a + b) / 2.0
				if bar(L, c.x + d.x * m, c.y + d.y * m, y, up) > NONE: b = m
				else: a = m
			deep[i] = R - a
			way += d * deep[i]
		if not any: return c
		if way.length() < 0.004: break      # as much on the one side as on the other
		way = way.normalized()
		var by := 0.0
		for i in ROUND: by = maxf(by, deep[i] * _ways[i].dot(way))
		if by < 0.006: return c
		c -= way * by
	return c if _rim(L, c, y, up, R - 0.05) else _free(L, from, y, up)

## Whether nothing is within so much of him.
static func _rim(L: Array[Stone], c: Vector2, y: float, up: float, r: float) -> bool:
	for d in _ways: if bar(L, c.x + d.x * r, c.y + d.y * r, y, up) > NONE: return false
	return true

const SINKS := 1.0           ## no deeper than this has he sunk into anything; what reaches higher (the roof over him by a house's wall, which set him on its ridge) he goes out from under
## He stays where he is; and if that is no place for him either, he sank into it from above: the lowest of what holds him is what he stands on.
static func _free(L: Array[Stone], from: Vector2, y: float, up: float) -> Vector2:
	if not _rim(L, from, y, up, R - 0.07):
		var m := 1e9
		for d in _ways:
			var h := bar(L, from.x + d.x * (R - 0.07), from.y + d.y * (R - 0.07), y, up)
			if h > NONE: m = minf(m, h)
		if m > y + SINKS: return _out(L, from, y, up)
		jam = m
	return from

## He stands in the middle of something that was not there a moment ago: out of it by the nearest way.
static func _out(L: Array[Stone], from: Vector2, y: float, up: float) -> Vector2:
	var r := 0.2
	while r < 6.0:
		for d in _ways:
			var q := from + d * r
			if bar(L, q.x, q.y, y, up) <= NONE and _rim(L, q, y, up, R): return from + d * minf(r, 0.12)
		r += 0.2
	return from

## The way down and how steep it is where he stands on it, or nothing where a man keeps his feet.
static func slip(s: Stone, x: float, z: float, y: float) -> Vector2:
	if s.name == "well":      # over the shaft there is nothing to stand on: out to its rim
		var off := Vector2(x - s.x, z - s.z)
		if off.length() < 0.5: return off if off.length() > 0.01 else Vector2(1, 0)
	if s.node != null:        # a boat's rail is no wider than his hand: he does not stay on it, nor hang on her side, but steps in to her boards
		var inward := Vector2.ZERO
		for k in 8:
			var d := Vector2(sin(k * TAU / 8.0), cos(k * TAU / 8.0))
			if s.high(x + d.x * RAIL, z + d.y * RAIL, s.map.top) == NONE: inward -= d
		if inward.length() > 0.3: return inward.normalized() * (STEEP + 1.0)
	const E := 0.07
	var h := y
	var way := Vector2.ZERO
	for i in 2:
		var o := Vector2(E, 0) if i == 0 else Vector2(0, E)
		var a := s.high(x - o.x, z - o.y, s.map.top)
		var b := s.high(x + o.x, z + o.y, s.map.top)
		if s.map.top2.size() and absf(h - s.high(x, z, s.map.top2)) < 0.1:
			a = s.high(x - o.x, z - o.y, s.map.top2)
			b = s.high(x + o.x, z + o.y, s.map.top2)
		# an edge is no slope: what falls away beyond it is left out
		var up := clampf((h - a) / E, -4.0, 4.0) if absf(h - a) < 0.28 else 0.0
		var on := clampf((b - h) / E, -4.0, 4.0) if absf(h - b) < 0.28 else 0.0
		var k := (up + on) / 2.0 if up * on > 0.0 else 0.0
		if i == 0: way.x = -k
		else: way.y = -k
	return way if way.length() > STEEP else Vector2.ZERO

## What a thing is like underfoot, for the sound of his steps.
static func feels(s: Stone) -> String:
	for n: String in STONE: if s.name.begins_with(n): return "rock"
	for n: String in SOFT: if s.name.begins_with(n): return "grass"
	return "wood"

# ---------------------------------------------------------------- a map is made from its shape

const FINE := 2              ## so many rays each way for a square; the highest counts
const ROOM := 1.6            ## so much free height between two storeys

static func make(name: String) -> Variant:
	var m := Data.mesh(name, 0)
	if m == null: return null
	var skin := m.generate_triangle_mesh()
	if skin == null: return null
	var faces := skin.get_faces()
	var box := m.get_aabb()
	var c := clampf(maxf(box.size.x, box.size.z) / 60.0, 0.05, 0.08)
	var nx := ceili(box.size.x / c) + 2
	var nz := ceili(box.size.z / c) + 2
	var x0 := box.position.x - c
	var z0 := box.position.z - c
	var n := nx * nz
	var rows := []
	for i in 4:
		var L := PackedFloat32Array()
		L.resize(n)
		L.fill(NONE)
		rows.append(L)
	for j in nz:
		for i in nx:
			var k := j * nx + i
			for f in FINE * FINE:
				var x := x0 + (i + (f % FINE + 0.5) / FINE) * c
				var z := z0 + (j + (f / FINE + 0.5) / FINE) * c
				var s := _storeys(skin, faces, x, z, box)
				for t in s.size():
					if s[t][0] <= NONE: continue      # nothing there is no height: it must not wipe out what the ray beside it met
					if rows[t * 2][k] <= NONE:
						rows[t * 2][k] = s[t][0]
						rows[t * 2 + 1][k] = s[t][1]
					else:
						rows[t * 2][k] = maxf(rows[t * 2][k], s[t][0])
						rows[t * 2 + 1][k] = minf(rows[t * 2 + 1][k], s[t][1])
	if name.begins_with("bFence"):      # pales have gaps between them, and he goes through none
		for t in 2: rows[t] = _wider(rows[t], nx, nz, t == 0)
	for t in 4: rows[t] = _closed(rows[t], nx, nz)
	if name == "well":                  # nobody falls into the well: a lid as high as its rim, where his feet find no hold (`slip`)
		for j in nz:
			for i in nx:
				var q := Vector2(x0 + (i + 0.5) * c, z0 + (j + 0.5) * c)
				if q.length() < 0.55: rows[0][j * nx + i] = maxf(rows[0][j * nx + i], 0.72)
	var two := false
	for h: float in rows[2]: if h > NONE: two = true
	var r := 0.0
	for j in nz:
		for i in nx: if rows[0][j * nx + i] > NONE or rows[2][j * nx + i] > NONE: r = maxf(r, Vector2(x0 + (i + 0.5) * c, z0 + (j + 0.5) * c).length() + c)
	return {"x0": x0, "z0": z0, "per": 1.0 / c, "nx": nx, "nz": nz, "top": rows[0], "low": rows[1], "top2": rows[2] if two else PackedFloat32Array(), "low2": rows[3] if two else PackedFloat32Array(), "r": r, "y1": box.end.y, "corners": m.surface_get_array_len(0)}

## What a plumb line meets: [[top, underside]], the lower storey first, the upper one if a man has room beneath it.
static func _storeys(skin: TriangleMesh, faces: PackedVector3Array, x: float, z: float, box: AABB) -> Array:
	var y := box.end.y + 0.05
	var hits := []          # [height, whether it looks up]
	while hits.size() < 60:
		var q := skin.intersect_ray(Vector3(x, y, z), Vector3.DOWN)
		if q.is_empty(): break
		var f: int = q.face_index * 3
		hits.append([q.position.y, (faces[f + 2] - faces[f]).cross(faces[f + 1] - faces[f]).y > 0.0])
		y = q.position.y - 0.003
	if hits.is_empty(): return []
	var cut := -1
	for i in hits.size() - 1:
		if not hits[i][1] and hits[i + 1][1] and hits[i][0] - hits[i + 1][0] > ROOM: cut = i
	if cut < 0:
		if not hits[-1][1] and hits[-1][0] - box.position.y > ROOM + 0.3: return [[NONE, NONE], [hits[0][0], hits[-1][0]]]     # it hangs there with nothing beneath
		return [[hits[0][0], hits[-1][0]]]
	return [[hits[cut + 1][0], hits[-1][0]], [hits[0][0], hits[cut][0]]]

## Each square as high as the highest beside it (or as low as the lowest).
static func _wider(L: PackedFloat32Array, nx: int, nz: int, most: bool) -> PackedFloat32Array:
	var O := L.duplicate()
	for j in nz:
		for i in nx:
			for a in [-1, 0, 1]:
				for b in [-1, 0, 1]:
					if i + a < 0 or j + b < 0 or i + a >= nx or j + b >= nz: continue
					var h := L[(j + b) * nx + i + a]
					if h <= NONE: continue
					var k := j * nx + i
					O[k] = h if O[k] <= NONE else maxf(O[k], h) if most else minf(O[k], h)
	return O

## A hole of one square in the midst of it is no hole.
static func _closed(L: PackedFloat32Array, nx: int, nz: int) -> PackedFloat32Array:
	var O := L.duplicate()
	for j in range(1, nz - 1):
		for i in range(1, nx - 1):
			if L[j * nx + i] > NONE: continue
			var n := 0
			var sum := 0.0
			for o: int in [-1, 1, -nx, nx, -nx - 1, -nx + 1, nx - 1, nx + 1]:
				var h := L[j * nx + i + o]
				if h > NONE:
					n += 1
					sum += h
			if n >= 6: O[j * nx + i] = sum / n
	return O
