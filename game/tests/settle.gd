extends "res://tests/footing.gd"
## Everything out of doors set on its ground, written back into game/data/home:   sh tools/export/settle.sh   (after pack_home.js; it may be run again, what stands well is left)
## What washed up or fell lies along the slope. A stone on a steep side sits in it. A cliff's blocks are shelves of the wall behind them, not blocks hung on it. No plant and
## no tree grows out of a wall of rock: it is moved to the nearest gentle ground with its solid, its stump and what is gathered of it, or is gone if there is none.

const LIES := ["fallenTree", "driftwood", "kelpHeap", "branch", "looseStone", "mushrooms", "flint"]
const BROAD := ["netTangle", "brokenDoor", "cart", "beachedBoat", "charredBeam", "burntHeap", "midden", "saltPan", "saltBaskets", "fishRack", "dryingRack", "kitchenPlot", "flowerBed", "haystack"]
const STONES := ["rock_", "boulder_", "rockFormation"]
const STEEP := 0.55          # the ground's normal: steeper than this no plant is left

## What stands in something else within doors, and where it goes instead: [what, from x, z, to x, z]. In the smith's longhouse in Saltvik the weaver stood in the bed.
const SHIFT := [["loom", 34.21, -449.77, 32.10, -449.77], ["quern", 31.92, -449.77, 33.30, -449.77]]

## Flax grows in Ulfar's old fields, where the Old Man walks, and nowhere else: it stood all over the island, and he had enough within ten steps of his boat.
const FIELDS := [711.0, -579.0, 90.0]

var _solid := {}     # by a thing's number in the row
var _grows := {}
var _told := {}
var _named := []     # the benches and tables of the data, each with its own height

func play() -> void:
	var home: Dictionary = JSON.parse_string(Data.bytes("home.json").get_string_from_utf8())
	Things.raw = Data.bytes("things.bin").to_float32_array()     # as exported, not as the game has it after its start
	for s: Array in home.solids:
		if s.size() > 6: _solid[Things.index(s[5], int(s[6]))] = s
	for d: Dictionary in home.grow:
		for q in ["q", "alt"]:
			if d.get(q): _grows[Things.index(d[q][0], int(d[q][1]))] = d
	_named = home.benches + home.tables + home.chests
	_racks(home)
	for q: Array in SHIFT: _shift(home, q)
	_fields(home)
	for n: String in Things.kinds:
		if NOT.any(func(q): return n.contains(q)) or _built(n): continue
		var k: Things.Kind = Things.kinds[n]
		for g in range(k.first, k.first + k.n):
			var at := Things.xf(g)
			if at.origin.x > Land.UNDER or Things.raw[g * 16 + 15] > 0.5 and not _grows.has(g): continue
			var own: bool = home.has("yards") and g - k.first >= int(home.yards.get(n, 0))      # set at the foot of a wall on purpose (tools/world/yards.py)
			if (k.leafy or k.tree) and not own and _by_wall(at.origin, _reach(k, at)):
				_move(k, g, at, 0.7)
				continue
			if Houses.lift(at.origin.x, at.origin.z) > 0.0 or _afloat(n, at.origin): continue
			if n.begins_with("cliff_"): _shelf(k, g, at)
			elif LIES.any(func(q): return n.begins_with(q)): _lie(k, g, at)
			elif STONES.any(func(q): return n.begins_with(q)): _sink(k, g, at)
			elif k.leafy or k.tree: _plant(k, g, at)
			elif not n.begins_with("stump"): _lower(k, g, at)
	for n in _told: say("%s: %s" % [n, _told[n]])
	_write("home.json", JSON.stringify(home, "", false).to_utf8_buffer())
	_write("things.bin", Things.raw.to_byte_array())

func _fields(home: Dictionary) -> void:
	home.grow = home.grow.filter(func(d: Dictionary) -> bool:
		if d.k == "flint" and int(d.l) == 1:      # never on the big island (Robin, 2026-11-10)
			Things.raw[Things.index(d.q[0], int(d.q[1])) * 16 + 15] = 1.0
			_tell("flint", "on the big island")
			return false
		if d.k != "flax" or Vector2(d.x - FIELDS[0], d.z - FIELDS[1]).length() < FIELDS[2]: return true
		for q in ["q", "alt"]:
			if d.get(q): Things.raw[Things.index(d[q][0], int(d[q][1])) * 16 + 15] = 1.0
		_tell("flax", "outside the fields")
		return false)

func _shift(home: Dictionary, q: Array) -> void:
	var from := Vector2(q[1], q[2])
	var by := Vector2(q[3], q[4]) - from
	var k: Things.Kind = Things.kinds[q[0]]
	for g in range(k.first, k.first + k.n):
		if Vector2(Things.raw[g * 16 + 9], Things.raw[g * 16 + 11]).distance_to(from) > 0.1: continue
		Things.raw[g * 16 + 9] += by.x
		Things.raw[g * 16 + 11] += by.y
		_tell(q[0], "moved within doors")
		for o: Dictionary in home.v_things:
			if o.n == q[0] and Vector2(o.x, o.z).distance_to(from) < 0.1:
				o.x += by.x
				o.z += by.y
		for s: Array in home.solids:
			if s.size() > 6 and s[5] == q[0] and Vector2(s[0], s[1]).distance_to(from) < 0.1:
				s[0] += by.x
				s[1] += by.y
		if q[0] == "loom": for w: Array in home.walls:
			if (Vector2(w[0], w[1]) + Vector2(w[2], w[3])).distance_to(from * 2.0) < 0.1:
				for i in 4: w[i] += by[i % 2]

func _write(n: String, b: PackedByteArray) -> void:
	FileAccess.open("res://data/home/%s.gz" % n, FileAccess.WRITE).store_buffer(b.compress(FileAccess.COMPRESSION_GZIP))

func _tell(n: String, what: String) -> void:
	n = n.rstrip("0123456789_")
	if not _told.has(n): _told[n] = {}
	_told[n][what] = _told[n].get(what, 0) + 1

func _put(g: int, at: Transform3D) -> void:
	for i in 3:
		Things.raw[g * 16 + i] = at.basis.x[i]
		Things.raw[g * 16 + 3 + i] = at.basis.y[i]
		Things.raw[g * 16 + 6 + i] = at.basis.z[i]
		Things.raw[g * 16 + 9 + i] = at.origin[i]

func _gone(k: Things.Kind, g: int) -> void:
	Things.raw[g * 16 + 15] = 1.0
	say("gone: %s #%d at %s" % [k.name, g - k.first, Things.xf(g).origin])
	_tell(k.name, "gone")

# ---------------------------------------------------------------- one sort each

## Along the slope, end to end; level it stood out from the hillside in the air.
func _lie(k: Things.Kind, g: int, at: Transform3D) -> void:
	var up := Land.normal(at.origin.x, at.origin.z)
	if up.y < STEEP and not k.name.begins_with("looseStone"):
		_move(k, g, at, 0.7)
		at = Things.xf(g)
	if over(k, at) <= 0.02: return
	var b := Things.box(k.name)
	var size := at.basis.get_scale()
	var x0 := minf(b[0][0] * 0.85, -0.1)
	var x1 := maxf(b[1][0] * 0.85, 0.1)
	var left := _under(at * Vector3(x0, 0, 0))
	var right := _under(at * Vector3(x1, 0, 0))
	var wide := maxf(0.1, b[1][1])
	var back := _under(at * Vector3(0, 0, -wide))
	var front := _under(at * Vector3(0, 0, wide))
	var along := (right - left).normalized()
	up = (front - back).cross(along).normalized()
	var lies := Transform3D(Basis(along * size.x, up * size.y, along.cross(up) * size.z), at.origin)
	lies.origin.y = left.lerp(right, inverse_lerp(x0, x1, 0.0)).y
	for i in 12:                                # in a hollow or over a hump the ends decide
		var air := over(k, lies)
		if air <= 0.02: break
		lies.origin.y -= air * 0.7
	_put(g, lies)
	_tell(k.name, "laid along the slope")

static func _under(p: Vector3) -> Vector3: return Vector3(p.x, Land.height(p.x, p.z), p.z)

## Into the slope, straight at it, until no side of it is over the ground; on a steep side at least by most of its height.
func _sink(k: Things.Kind, g: int, at: Transform3D) -> void:
	var up := Land.normal(at.origin.x, at.origin.z)
	var least := tall(k.name) * at.basis.y.length() * 0.8 * smoothstep(0.78, 0.55, up.y) if not k.name.begins_with("rockF") else 0.0
	var deep := (_under(at.origin).y - at.origin.y) * up.y
	var was := at.origin
	if deep < least: at.origin -= up * (least - deep)
	for i in 60:
		if over(k, at) <= 0.03: break
		at.origin -= up * 0.04
	if at.origin.is_equal_approx(was): return
	_put(g, at)
	_carry(g, at.origin - was)
	_tell(k.name, "sunk")

## A shelf of the cliff: pushed level into the wall until nothing of its underside is free of it.
func _shelf(k: Things.Kind, g: int, at: Transform3D) -> void:
	var was := at.origin
	for i in 60:
		if over(k, at) <= 0.03: break
		var up := Land.normal(at.origin.x, at.origin.z)
		at.origin -= Vector3(up.x, 0, up.z).normalized() * 0.08
	if over(k, at) > 0.5: return _gone(k, g)      # no wall behind it that would bear it
	if at.origin.is_equal_approx(was): return
	_put(g, at)
	_tell(k.name, "pushed into the wall")

func _plant(k: Things.Kind, g: int, at: Transform3D) -> void:
	var reach := _reach(k, at)
	var steep := Land.normal(at.origin.x, at.origin.z).y < STEEP or _fall(at.origin, reach) > 1.0
	if not steep and over(k, at) <= 0.04: return
	if k.tree and not steep:                    # a hand's breadth down is enough for most
		for i in 7:
			at.origin.y -= 0.05
			if over(k, at) <= 0.04:
				_put(g, at)
				return _tell(k.name, "sunk")
		at = Things.xf(g)
	_move(k, g, at, 0.80 if k.tree else 0.75)

## How far out it stands on the ground, and how steeply that falls or rises from its middle to there: a plant on a rim hung down over it like a curtain.
## Within a house, or so near its wall that the leaves come through it.
func _by_wall(p: Vector3, reach: float) -> bool:
	var r := minf(reach, 0.6) + 0.12
	for room: Dictionary in Data.home().rooms + [Houses.HOUSE]:
		var lot: Dictionary = room.lot if room.get("lot") else {}
		if not lot.get("ruin") and p.x > room.x0 - r and p.x < room.x1 + r and p.z > room.z0 - r and p.z < room.z1 + r: return true
	return false

func _reach(k: Things.Kind, at: Transform3D) -> float: return at.basis.x.length() * (0.8 if k.tree else clampf(float(Things.box(k.name)[1][0]) * 0.8, 0.2, 1.2))

static func _fall(p: Vector3, r: float) -> float:
	var y := Land.height(p.x, p.z)
	var most := 0.0
	for i in 8: most = maxf(most, absf(Land.height(p.x + cos(i * PI / 4.0) * r, p.z + sin(i * PI / 4.0) * r) - y) / r)
	return most

## What people have set down: what is broad and low leans with the ground, a table or a tub goes down with its lowest side.
func _lower(k: Things.Kind, g: int, at: Transform3D) -> void:
	if over(k, at) <= MOST: return
	var was := at.origin
	if BROAD.any(func(q): return k.name.begins_with(q)):
		_lie(k, g, at)
		at = Things.xf(g)
	else:
		at.origin.y -= over(k, at) - 0.02
		_put(g, at)
		_tell(k.name, "let down")
	_carry(g, at.origin - was)
	for d: Dictionary in _named:                # a butcher's table: what lies on it is laid by this
		if Vector2(d.x - was.x, d.z - was.z).length() < 0.1 and d.get("name") == k.name: d.y += at.origin.y - was.y
	if over(k, at) > MOST: _tell(k.name, "still %.2f over at %.0f %.0f" % [over(k, at), at.origin.x, at.origin.z])

# ---------------------------------------------------------------- moving

## To the nearest place where it stands well, the ground's normal at least `flat`.
func _move(k: Things.Kind, g: int, at: Transform3D, flat: float) -> void:
	var off := at.origin.y - Land.height(at.origin.x, at.origin.z)
	var reach := _reach(k, at)
	var r := float(_solid[g][2]) if _solid.has(g) else 0.0
	for ring in range(1, 23):
		for i in 16:
			var to := at
			to.origin.x += cos(TAU * (i + ring * 0.3) / 16.0) * ring * 0.4
			to.origin.z += sin(TAU * (i + ring * 0.3) / 16.0) * ring * 0.4
			to.origin.y = Land.height(to.origin.x, to.origin.z) + off
			if not _good(to.origin, flat, r) or _fall(to.origin, reach) > 0.7 or over(k, to) > 0.04: continue
			_put(g, to)
			_carry(g, to.origin - at.origin)
			return _tell(k.name, "moved")
	_gone(k, g)

func _good(p: Vector3, flat: float, r: float) -> bool:
	if Land.normal(p.x, p.z).y < flat or Land.coast(p.x, p.z) < 2.0 or Land.fresh(p.x, p.z) != null or Land.worn(p.x, p.z) > 0.25: return false
	if Things.slab_at(p.x, p.z, p.y + 2.0) > -INF or Houses.roof_over(p.x, p.z) < INF or _by_wall(p, 0.4): return false
	for q: Array in Things.near(p.x, p.z):
		if Vector2(q[0] - p.x, q[1] - p.z).length() < q[2] + maxf(r, 0.2) + 0.15: return false
	return true

## What stops a man, what is gathered and the stump that stands there after it go along.
func _carry(g: int, by: Vector3) -> void:
	if _solid.has(g):
		var s: Array = _solid[g]
		for i in 2: s[i] += [by.x, by.z][i]
		s[3] += by.y
	if not _grows.has(g): return
	var d: Dictionary = _grows[g]
	d.x += by.x
	d.y += by.y
	d.z += by.z
	for q in ["q", "alt"]:
		if not d.get(q): continue
		var o := Things.index(d[q][0], int(d[q][1]))
		if o == g: continue
		for i in 3: Things.raw[o * 16 + 9 + i] += by[i]

## Three drying racks were laid out across a jetty, their legs through its boards: they stand beside it, on the beach where it begins.
func _racks(home: Dictionary) -> void:
	var k: Things.Kind = Things.kinds.dryingRack
	for g in range(k.first, k.first + k.n):
		var at := Things.xf(g)
		for s: Dictionary in home.slabs:
			if s.y > 1.0 or at.origin.x < s.x0 or at.origin.x > s.x1 or at.origin.z < s.z0 or at.origin.z > s.z1: continue
			var moored := func(x: float) -> bool: return home.v_boats.any(func(b): return Vector2(b.x - x, b.z - s.z0).length() < 7.0)
			var to := at
			to.origin.x = s.x0 - 1.7 if not moored.call(s.x0 - 1.7) else s.x1 + 1.7
			to.origin.z = s.z0 + 0.3
			to.origin.y = Land.height(to.origin.x, to.origin.z)
			_put(g, to)
			_carry(g, to.origin - at.origin)
			_tell(k.name, "beside the jetty")
			break
