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
var _burnt := []                 ## the steading as the raid left it: its shape, and what lies in the hall
var _whole := []                 ## and as Arnor has mended it: its shapes, the fire
var _steading := {}              ## what else changes with it: data/home/steading.json, made by tools/export/steading.js
var _look := 0.0
static var whole := false        ## it stands mended

func start() -> void:
	it = self
	var h := Data.home()
	mends = h.mends if Waters.at_home() else []
	BONES = Data.rules().bones
	rooms = []
	_cells = {}
	for r: Dictionary in h.rooms:
		if not rooms.any(func(q): return q.x0 == r.x0 and q.z0 == r.z0): _room(r)
	_burnt = []
	_whole = []
	_steading = {}
	whole = false
	arnors = {}
	if not Waters.at_home(): return
	arnors = {"x0": HOUSE.x0, "x1": HOUSE.x1, "z0": HOUSE.z0, "z1": HOUSE.z1, "l": 0, "y": 3.1, "eave": BONES.y, "ridge": BONES.y + BONES.hw, "along": 0, "loft": null}
	for n: String in ["hall", "home", "yard"]: _burnt.append(_piece("steading.burnt." + n))
	_burnt.append_array(_thatched("steading.burnt.hut"))
	for m: Dictionary in mends:
		m.on = false
		_new.append(_piece("mend.%d.new" % m.i))
		_new[-1].visible = false
		_old.append(_piece("mend.%d.old" % m.i))
	Land.floored(HOUSE.x0, HOUSE.x1, HOUSE.z0, HOUSE.z1)
	for z: float in [HOUSE.z0, HOUSE.z1]:      # a board within the wall where the gable stands on it: daylight came in over the beam
		Things.put("bBeam_1", 0.0, z, {"y": BONES.y - 0.02, "sx": 3.24, "sy": 0.9, "sz": 0.45})

func _piece(n: String, lod := 0) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = Data.mesh(n, lod)
	o.material_override = Things.it.mats.thing
	o.visibility_range_end = 620.0
	add_child(o)
	return o

## A house whose thatch is laid sheaf by sheaf near by, of plainer sheaves further off; its shadow is the plainer one's, or a shape's of its own: a lamp draws what throws its shadow six times.
func _thatched(n: String, shade := "") -> Array:
	const NEAR := 30.0
	const MELT := 6.0      # over so many metres the one melts into the other
	var near := _piece(n)
	near.visibility_range_end = NEAR + MELT / 2
	near.set_instance_shader_parameter("melt", Vector4(0, 0, NEAR, MELT))
	var far := _piece(n, 1)
	far.visibility_range_begin = NEAR - MELT / 2
	far.set_instance_shader_parameter("melt", Vector4(NEAR, MELT, 0, 0))
	for m: MeshInstance3D in [near, far]: m.set_instance_shader_parameter("heart", near.mesh.get_aabb().get_center())
	var dark := _piece(n, 1) if shade == "" else _piece(shade)
	for m: MeshInstance3D in [near, far]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	return [near, far, dark]

## One of the five gaps closed, or open again.
static func mended(i: int, on: bool) -> void:
	if i >= mends.size(): return
	var m: Dictionary = mends[i]
	if m.on == on: return
	m.on = on
	it._new[i].visible = on
	it._old[i].visible = not on
	for w: Array in m.w:
		if on: Things.add_wall(w)
		else: Things.drop_wall(w)

# ---------------------------------------------------------------- the rest of the steading, mended while he is away

const HALL := {"x0": -24.0, "x1": -9.0, "z0": 8.55, "z1": 16.95}   ## the one that burnt
const FAR_OFF := 180.0                                              ## how far he must be before Arnor's work shows
## What the fire left in the hall, its cold hearth with it (the new one stands on the new boards).
const CHARRED := ["roofTree", "charBeamA", "charBeamB", "charBeamC", "charPile", "ashHeap", "charStump", "charredBeam_1", "charredBeam_3", "burntHeap_1", "brokenDoor", "hearth_base"]

## "Arnor fixed them" (Robin, 2026-11-10): once he has stood on another island, and does not see it happen, the steading's other houses are whole. A save keeps it (seen.steading).
func tick(dt: float) -> void:
	_look -= dt
	if _look > 0.0 or Cave.inside() or not Waters.at_home(): return
	_look = 0.5
	var seen: Dictionary = Play.S.seen
	if not seen.has("steading") and seen.has("landed") and not _in_sight() and not _his_own_there(): seen.steading = 1
	if whole != seen.has("steading"): mend_all(seen.has("steading"))

func _in_sight() -> bool:
	var cam: Camera3D = Main.it.cam
	var to := Vector3(-9, 6, 17) - cam.global_position
	return to.length() < FAR_OFF or to.length() < 620.0 and to.normalized().dot(-cam.global_basis.z) > 0.2

## What the player has built where the hall stood is his: then it stays as it is.
func _his_own_there() -> bool:
	return Build.pieces.any(func(p): return p.x > HALL.x0 - 1.5 and p.x < HALL.x1 + 1.5 and p.z > HALL.z0 - 1.5 and p.z < HALL.z1 + 1.5)

## All of it whole, or as the raid left it.
func mend_all(on: bool) -> void:
	if whole == on: return
	if _steading.is_empty(): _raise()
	whole = on
	for m: Node3D in _burnt: m.visible = not on
	for m: Node3D in _whole: m.visible = on
	for n: String in CHARRED:
		for i in Things.count(n):
			var at := Things.thing(n, i).at.origin
			if at.x > HALL.x0 - 1.0 and at.x < HALL.x1 + 1.0 and at.z > HALL.z0 - 1.0 and at.z < HALL.z1 + 3.5: Things.hide([n, i], on)
	for t: Things.Thing in _steading.things: Things.hide(t, not on)
	for w: Array in _steading.was:
		if on: Things.drop_wall(w)
		else: Things.add_wall(w)
	for w: Array in _steading.walls:
		if on: Things.add_wall(w)
		else: Things.drop_wall(w)
	for q: Array in _steading.solids:
		if on: Things.solid(q)
		else: Things.drop_solid(q)
	for s: Dictionary in _steading.slabs: s.y = s.high_up if on else -99.0
	if on:
		_room(_steading.room)
		Village.fires.append(_steading.fire)
		var f: Dictionary = _steading.fire
		_steading.lit = [Lights.source(Vector3(f.x, f.y + f.high + 0.55, f.z), 1.5, 9.5, Lights.HEARTH, 0.75)]
		for l: Dictionary in _steading.lamps: _steading.lit.append(Lights.source(Vector3(l.x, l.y + 0.10, l.z), 0.55, 6.0, Lights.OIL, 0.7))
		for q: Lights.Source in _steading.lit: q.under = true
	else:
		_no_room(_steading.room)
		Village.fires.erase(_steading.fire)
		for q: Lights.Source in _steading.lit: Lights.drop(q)

## The mended houses, made the first time they are wanted.
func _raise() -> void:
	_steading = JSON.parse_string(FileAccess.get_file_as_string("res://data/home/steading.json"))
	for n: String in ["home", "yard"]: _whole.append(_piece("steading." + n))
	_whole.append_array(_thatched("steading.hut"))
	_whole.append_array(_thatched("steading.hall", "steading.shade"))
	_whole.append(Village.hearth(_steading))
	var laid := []
	for q: Array in _steading.things:
		var m: Array = q[1]
		var t := Things.put(q[0], m[9], m[11], {"y": m[10], "c": q[2], "off": true})
		Things.it.move_thing(t, Transform3D(Vector3(m[0], m[1], m[2]), Vector3(m[3], m[4], m[5]), Vector3(m[6], m[7], m[8]), Vector3(m[9], m[10], m[11])), true)
		laid.append(t)
	_steading.things = laid
	for s: Dictionary in _steading.slabs:
		s.high_up = s.y
		Things.add_slab(s)
	var was := {}   # the walls that go are the very ones that stand there
	for w: Array in _steading.was: was["%.2f %.2f %.2f %.2f" % [w[0], w[1], w[2], w[3]]] = true
	_steading.was = Things.walls_in(Rect2(-28, 4, 36, 30)).filter(func(w): return was.has("%.2f %.2f %.2f %.2f" % [w[0], w[1], w[2], w[3]]))

## The new roof is whole (or not): the house is a room.
static func roofed(on: bool) -> void:
	if arnors.is_empty() or on == rooms.has(arnors): return
	if on: _room(arnors)
	else:
		_no_room(arnors)

static func _no_room(r: Dictionary) -> void:
	rooms.erase(r)
	for k: int in _cells: _cells[k].erase(r)

static func _room(r: Dictionary) -> void:
	rooms.append(r)
	var b := box(r)
	for i in range(floori(b.position.x / 16.0), floori(b.end.x / 16.0) + 1):
		for j in range(floori(b.position.y / 16.0), floori(b.end.y / 16.0) + 1):
			var k := i * 65536 + j
			if not _cells.has(k): _cells[k] = []
			_cells[k].append(r)

## A house may stand turned (a: which way, as a thing's yaw): x0 to z1 are then its sides as they would lie if it were turned back round its own middle. Here a place as such a house, or a floor to walk on (Things.add_slab), has it.
static func into(r: Dictionary, x: float, z: float) -> Vector2:
	if not r.has("a"): return Vector2(x, z)
	var m := Vector2(r.x0 + r.x1, r.z0 + r.z1) / 2.0
	var d := Vector2(x, z) - m
	var c := cos(r.a as float)
	var s := sin(r.a as float)
	return m + Vector2(d.x * c - d.y * s, d.x * s + d.y * c)

## And back: where in the world a place in it is.
static func out_of(r: Dictionary, x: float, z: float) -> Vector2:
	if not r.has("a"): return Vector2(x, z)
	var m := Vector2(r.x0 + r.x1, r.z0 + r.z1) / 2.0
	var d := Vector2(x, z) - m
	var c := cos(r.a as float)
	var s := sin(r.a as float)
	return m + Vector2(d.x * c + d.y * s, -d.x * s + d.y * c)

## The ground it lies within, turned as it is.
static func box(r: Dictionary) -> Rect2:
	var half := Vector2(r.x1 - r.x0, r.z1 - r.z0) / 2.0
	var m := Vector2(r.x0, r.z0) + half
	if r.has("a"):
		var c := absf(cos(r.a as float))
		var s := absf(sin(r.a as float))
		half = Vector2(half.x * c + half.y * s, half.x * s + half.y * c)
	return Rect2(m - half, half * 2.0)

## The rooms that may reach within r metres of a place (some of them twice).
static func around(x: float, z: float, r: float) -> Array:
	var o := []
	for i in range(floori((x - r) / 16.0), floori((x + r) / 16.0) + 1):
		for j in range(floori((z - r) / 16.0), floori((z + r) / 16.0) + 1): o.append_array(_cells.get(i * 65536 + j, []))
	return o

## The roofed room at a place, or null.
static func room_at(x: float, z: float) -> Variant:
	for r: Dictionary in _cells.get(floori(x / 16.0) * 65536 + floori(z / 16.0), []):
		var q := into(r, x, z)
		if q.x > r.x0 and q.x < r.x1 and q.y > r.z0 and q.y < r.z1: return r
	return null

## How high the roof is over a place, INF in the open. y: from where it is asked, so that a loft is a ceiling to whoever stands under it.
static func roof_over(x: float, z: float, y := INF) -> float:
	var r = room_at(x, z)
	if r == null: return INF
	var q := into(r, x, z)
	var f = r.loft
	if f and y < f.y and q.x > f.x0 and q.x < f.x1 and q.y > f.z0 and q.y < f.z1: return f.y
	return roof_of(r, q)

## How high a room's roof is over a place as the room has it (into).
static func roof_of(r: Dictionary, q: Vector2) -> float:
	var half: float = (r.z1 - r.z0 if r.along else r.x1 - r.x0) / 2.0
	var d := absf(q.y - (r.z0 + r.z1) / 2.0) if r.along else absf(q.x - (r.x0 + r.x1) / 2.0)
	return r.ridge - d * (r.ridge - r.eave) / half

## How much a house's floor lies over the ground: boards or trodden earth.
static func lift(x: float, z: float) -> float:
	if x > HOUSE.x0 and x < HOUSE.x1 and z > HOUSE.z0 and z < HOUSE.z1 and Waters.at_home(): return 0.10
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
			if w[5] < y + 1.3 or w[6] > y + 1.3 or w.size() > 7 and w[7] is float and w[7] == 2.0: continue      # (2: a fence of rails; one sees through it, him as well who goes bent)
			if Geometry2D.segment_intersects_segment(a, b, Vector2(w[0], w[1]), Vector2(w[2], w[3])) != null: return true
	return false
