class_name Houses
extends Node3D
## The steading at the start: its walls, and the five gaps in Arnor's house that are mended one by one. And every roofed room there is, for the camera, the light and the rain.
## (The villages' houses stand among the Things, piece by piece.)

const WH := 2.9              ## how high a wall is
const HOUSE := {"x0": -3.6, "x1": 3.6, "z0": 19.5, "z1": 28.5}   ## Arnor's

static var it: Houses
static var mends := []       ## the gaps: i, x, y, z, out, a, b, w (its walls), on: mended
static var rooms := []       ## x0, x1, z0, z1, y (the floor), eave, ridge, along (1: the ridge lies along x), loft {x0, x1, z0, z1, y} or null, l, lot
static var BONES := {}       ## the bare rafters of Arnor's house, which the new roof is laid on: x, y, z0, z1, hw
static var arnors := {}
static var _cells := {}      ## rooms by squares of 16 m
var _new := []
var _old := []

func start() -> void:
	it = self
	var h := Data.home()
	mends = h.mends
	BONES = h.bones
	rooms = []
	_cells = {}
	for r: Dictionary in h.rooms:
		if not rooms.any(func(q): return q.x0 == r.x0 and q.z0 == r.z0): _room(r)
	arnors = {"x0": HOUSE.x0, "x1": HOUSE.x1, "z0": HOUSE.z0, "z1": HOUSE.z1, "l": 0, "y": 3.1, "eave": BONES.y, "ridge": BONES.y + BONES.hw, "along": 0, "loft": null}
	_piece("steading.0")
	for m: Dictionary in mends:
		m.on = false
		_new.append(_piece("mend.%d.new" % m.i))
		_new[-1].visible = false
		_old.append(_piece("mend.%d.old" % m.i))

func _piece(n: String) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = Data.mesh(n)
	o.material_override = Things.it.mats.thing
	o.visibility_range_end = 620.0
	add_child(o)
	return o

## One of the five gaps closed, or open again.
static func mended(i: int, on: bool) -> void:
	var m: Dictionary = mends[i]
	if m.on == on: return
	m.on = on
	it._new[i].visible = on
	it._old[i].visible = not on
	for w: Array in m.w:
		if on: Things.add_wall(w)
		else: Things.drop_wall(w)

## The new roof is whole (or not): the house is a room.
static func roofed(on: bool) -> void:
	if on == rooms.has(arnors): return
	if on: _room(arnors)
	else:
		rooms.erase(arnors)
		for k: int in _cells: _cells[k].erase(arnors)

static func _room(r: Dictionary) -> void:
	rooms.append(r)
	for i in range(floori(r.x0 / 16.0), floori(r.x1 / 16.0) + 1):
		for j in range(floori(r.z0 / 16.0), floori(r.z1 / 16.0) + 1):
			var k := i * 65536 + j
			if not _cells.has(k): _cells[k] = []
			_cells[k].append(r)

## The roofed room at a place, or null.
static func room_at(x: float, z: float) -> Variant:
	for r: Dictionary in _cells.get(floori(x / 16.0) * 65536 + floori(z / 16.0), []):
		if x > r.x0 and x < r.x1 and z > r.z0 and z < r.z1: return r
	return null

## How high the roof is over a place, INF in the open. y: from where it is asked, so that a loft is a ceiling to whoever stands under it.
static func roof_over(x: float, z: float, y := INF) -> float:
	var r = room_at(x, z)
	if r == null: return INF
	var f = r.loft
	if f and y < f.y and x > f.x0 and x < f.x1 and z > f.z0 and z < f.z1: return f.y
	var half: float = (r.z1 - r.z0 if r.along else r.x1 - r.x0) / 2.0
	var d := absf(z - (r.z0 + r.z1) / 2.0) if r.along else absf(x - (r.x0 + r.x1) / 2.0)
	return r.ridge - d * (r.ridge - r.eave) / half

## How much a house's floor lies over the ground: boards or trodden earth.
static func lift(x: float, z: float) -> float:
	if x > HOUSE.x0 and x < HOUSE.x1 and z > HOUSE.z0 and z < HOUSE.z1: return 0.10
	return 0.09 if room_at(x, z) != null else 0.0

## Whether a wall stands between two places, at a man's height y.
static func between(ax: float, az: float, bx: float, bz: float, y: float) -> bool:
	var a := Vector2(ax, az)
	var b := Vector2(bx, bz)
	var n := maxi(1, ceili(a.distance_to(b) / 5.0))
	var seen := {}
	for i in n + 1:
		var c := a.lerp(b, float(i) / n)
		for w: Array in Things.walls_near(c.x, c.y):
			if seen.has(w): continue
			seen[w] = true
			if w[5] < y + 1.3 or w[6] > y + 1.3: continue
			if Geometry2D.segment_intersects_segment(a, b, Vector2(w[0], w[1]), Vector2(w[2], w[3])) != null: return true
	return false
