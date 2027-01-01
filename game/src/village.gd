class_name Village
extends Node3D
## What lives of the places people have made: fires and smoke, trodden floors, tilled fields, doors that open for whoever comes, boats riding at their ropes.
## The houses themselves are Things (src/things.gd), piece by piece; the people are src/folk.gd's.

const DECK := 0.78                ## how high a jetty lies over the water
const LOW := 1.0                  ## how high a fence stands against him: he jumps it
const HOUSE_DOORS := ["longhouse", "house", "smithy", "byre"]   ## their doors stand open by day
const SWING := 1.75               ## how far a door opens

static var it: Village
static var places := []           ## i, name, role, x, z, focus [x, z], green, box, jetty, l (the island), table, altar, pier
static var fires := []            ## id, x, y, z, k (how big a spit goes over it), size, high, big (a fire outdoors), forge, l
static var beds := []             ## x, y, z, a, l
static var seats := []            ## x, z, a, l
static var wells := []
static var plots := []
static var lamps := []            ## little oil lamps on the walls: x, y, z
static var doors: Array[Door] = []
static var _boats := []           ## those that ride at the jetties: x, z, yaw, big, g, solids

class Door:
	var n: int                    ## its number among bLeaf_1
	var x: float
	var y: float
	var z: float
	var a := 0.0                  ## which way it looks out: 0 is south
	var q: Array                  ## the thing itself, [name, number]
	var lot: Dictionary
	var home: bool                ## people go in and out of it: it stands open by day
	var shut: Transform3D
	var open := 0.0               ## 0 shut, 1 open
	var want := false
	var hold := 0.0               ## how long it still stands open after the last one went through
	var held := ""                ## bar: it opens to nobody; gone: broken in (src/ways_in.gd)

var _wait := 0.0
var _swings: Array[Door] = []
var _brand: Node3D
const LANTERN := Vector3(0.0, 5.25, 23.84)     ## on the post in the middle of Arnor's house, towards his bed and his bench

static func start() -> void:
	it = Village.new()
	Main.it.add_child(it)
	it._begin()

static func tick(real: float, x: float, z: float) -> void:
	Flame.tick()
	it._swing(real, x, z)
	if it._evening: it._evening.visible = Main.it.sky.now.night > 0.10
	Houses.it.tick(real)
	for b: Dictionary in _boats: it._ride(b, x, z)

var _evening: Node3D              ## what burns from dusk to morning only: street lamps, fire baskets by a gate (a lamp's `night`; `size` how high its flame, `seen` from how far)

func _begin() -> void:
	var h := Data.home()
	places = h.v_places
	fires = h.v_fires.duplicate()      # the mended hall lights one more, and the next game begins without it
	beds = h.v_beds
	seats = h.v_seats
	wells = h.v_wells
	plots = h.v_plots
	lamps = h.lamps
	_floors()
	_fields(h.lands)
	_doors(h.v_doors)
	_clear_doors()
	_flames(h)
	_moor(h.v_boats)
	_down()

# ---- what the others ask for ----

## The village a place lies in, within m metres of its middle; null for none.
static func place_at(x: float, z: float, m := 70.0) -> Variant:
	var best = null
	for p: Dictionary in places:
		var d := Vector2(p.x - x, p.z - z).length()
		if d < m:
			m = d
			best = p
	return best

## A spot near (x, z) where a thing r metres wide can stand: open and even ground, off the doors, clear of what stands there. {x, z, y} or null.
static func free_spot(x: float, z: float, r := 1.4, from := 3.0, to := 30.0) -> Variant:
	var d := from
	while d < to:
		for i in 16:
			var a := i / 16.0 * TAU + d
			var q := x + cos(a) * d
			var w := z + sin(a) * d
			if is_free(q, w, r): return {"x": q, "z": w, "y": Land.height(q, w)}
		d += 0.8
	return null

## Where somebody wakes whose game was saved in a town that has been built anew since: where he stood, if one can walk from there to the street (doors are open to him); else the nearest place from which one can.
## p: where he stood. Where no houses are, and up on a wall's walk or a loft that is still there, he stays.
static func woken(p: Vector3, reach := 28.0) -> Vector3:
	if Houses.around(p.x, p.z, 16.0).is_empty(): return p
	var low := maxf(Land.height(p.x, p.z), Things.slab_at(p.x, p.z, Land.height(p.x, p.z) + 0.6))
	if p.y > low + 1.2 and absf(Things.slab_at(p.x, p.z, p.y) - p.y) < 0.4 and not _held(p, p.y): return p          # upstairs, on a floor that is still there
	var box := Rect2(p.x - reach, p.z - reach, reach * 2.0, reach * 2.0)
	var on := Folk.what_stands(box)
	var l := Land.land_at(p.x, p.z)
	var best: Net = null
	var most := 0
	var tried := 0
	for i in 60:                                                       # a street is where the ground is laid with stone, or trodden, and open; of four such places the one that most of the ground hangs together with
		var a := i * 2.4
		var q := Vector2(p.x + cos(a) * (2.0 + i * 0.35), p.z + sin(a) * (2.0 + i * 0.35))
		if best and best.is_free(q.x, q.y) or not (Land.kind_at(q.x, q.y) in ["cobble", "flags", "gravel", "earth"]) or Houses.room_at(q.x, q.y) or not is_free(q.x, q.y, 0.7): continue
		var net := Net.new(l, box, on[0], on[1], on[2], on[3], q)
		var n := net.free.count(1)
		if n > most:
			most = n
			best = net
		tried += 1
		if tried == 4: break
	if best == null: return p
	if best.is_free(p.x, p.z) and not _held(p, low): return Vector3(p.x, maxf(low, p.y if p.y < low + 1.2 else low), p.z)
	var k := best.near(p.x, p.z, reach)
	if k < 0: return p
	var to := best.place(k)
	return Vector3(to.x, maxf(Land.height(to.x, to.y), Things.slab_at(to.x, to.y, Land.height(to.x, to.y) + 0.6)), to.y)

## Whether a wall is within a hand's breadth of where he stands, his feet at y, or he stands in a thing.
static func _held(p: Vector3, y: float) -> bool:
	var at := Vector2(p.x, p.z)
	return Things.walls_near(p.x, p.z).any(func(q: Array) -> bool: return q[6] < y + 1.6 and q[5] > y + 0.5 and Geometry2D.get_closest_point_to_segment(at, Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(at) < q[4] + 0.25) \
		or Things.near(p.x, p.z).any(func(q: Array) -> bool: return (q.size() < 6 or q[5] != "folk") and (q[4] < -50.0 or absf(q[4] - y) < 1.5) and at.distance_to(Vector2(q[0], q[1])) < q[2])

static func is_free(x: float, z: float, r: float) -> bool:
	if Land.coast(x, z) < 6.0 or Land.fresh(x, z) != null: return false
	if absf(Land.height(x + r, z) - Land.height(x - r, z)) > r * 0.5: return false
	if absf(Land.height(x, z + r) - Land.height(x, z - r)) > r * 0.5: return false
	for o: Dictionary in Houses.around(x, z, r + 2.2):
		if o.has("a"):
			if Houses.box(o).grow(r + 1.0).has_point(Vector2(x, z)): return false
			continue
		if x > o.x0 - r - 0.8 and x < o.x1 + r + 0.8 and z > o.z0 - r - 0.8 and z < o.z1 + r + 2.2: return false
	for q: Array in Things.near(x, z):
		if Vector2(q[0] - x, q[1] - z).length() < q[2] + r: return false
	for w: Array in Things.walls_near(x, z):
		var c := Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(w[0], w[1]), Vector2(w[2], w[3]))
		if c.distance_to(Vector2(x, z)) < r + 0.3: return false
	for w: Dictionary in wells:
		if Vector2(w.x - x, w.z - z).length() < r + 2.5: return false
	return true

# ---- floors ----

## The trodden earth of the houses, made here for each room that has no floor of its own (lot.floor); at home only the one that asks for it (lot.earth), for all others have floors since 2026-12-31.
func _floors() -> void:
	var mat := Data.shader("thing", "", ["GRAIN .4", "INK .3"])
	for r: Dictionary in Houses.rooms:
		if r.get("lot") and (not r.lot.get("floor") and not Waters.at_home() or r.lot.get("earth")): _show(_earth(r), mat, 260.0)

## Trodden earth with a paler way through the middle of it, and straw here and there.
static func _earth(r: Dictionary) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var nx := ceili((r.x1 - r.x0) / 0.5)
	var nz := ceili((r.z1 - r.z0) / 0.5)
	var dark := Color("4a3a2c")
	var pale := Color("6f5a44")
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(r.x0, r.x1, float(i) / nx)
			var z := lerpf(r.z0, r.z1, float(j) / nz)
			var rim := minf(minf(x - r.x0, r.x1 - x), minf(z - r.z0, r.z1 - z))
			var c := dark.lerp(pale, clampf(rim / 1.6, 0.0, 1.0) * (0.55 + 0.45 * _chance(roundi(x * 2.0), roundi(z * 2.0))))
			var at := Houses.out_of(r, x, z)
			s.set_custom(0, Color(c.r, c.g, c.b, 0.0))
			s.set_normal(Vector3.UP)
			s.add_vertex(Vector3(at.x, r.y + 0.085 + 0.012 * _chance(roundi(x * 2.0), roundi(z * 2.0) + 7), at.y))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for q in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]: s.add_index(q)
	return s.commit()

# ---- tilled fields: ridges of dark soil, barley ripe and green on two of three ----

const ROW := 0.56

func _fields(lands: Array) -> void:
	var soil := Data.shader("thing", "", ["GRAIN .3", "INK .35"])
	var leaf := Data.shader("thing", "cull_disabled", ["LEAF", "SWAY .11", "MULTI", "GRAIN .1", "INK .12"])
	var corn := [_barley(true), _barley(false)]
	for l: Dictionary in lands:
		for i in l.fields.size():
			var f: Array = l.fields[i]
			if f[4] != "plough": continue
			var n := maxi(1, roundi(f[2] / 4.5))
			for k in n:
				var w: float = f[2] / n - (0.5 if n > 1 else 0.0)
				_turn = f[5] if f.size() > 5 else 0.0
				_mid = Vector2(f[0], f[1])
				var strip := Rect2(f[0] - f[2] / 2.0 + (k + 0.5) * f[2] / n - w / 2.0, f[1] - f[3] / 2.0, w, f[3])
				var kind: int = (i + k) % 3
				_show(_ridges(strip, i * 7 + k), soil, 560.0)
				if kind < 2: _sow(strip, i * 7 + k, corn[kind], leaf)

func _show(mesh: Mesh, mat: Material, far: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = far
	add_child(m)

static func _rows(strip: Rect2) -> int: return maxi(3, roundi((strip.size.x - 0.4) / ROW))

static var _turn := 0.0          ## how the field at hand lies turned round its middle, as a thing's yaw
static var _mid := Vector2.ZERO
static func _turned(x: float, z: float) -> Vector2: return Vector2(x, z) if _turn == 0.0 else _mid + (Vector2(x, z) - _mid).rotated(-_turn)

## A row does not run quite straight.
static func _bend(z: float, own: int) -> float: return (_chance(roundi(z / 3.0), own) - 0.5) * 0.1

static func _chance(a: int, b: int) -> float: return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)

static func _ridges(strip: Rect2, own: int) -> ArrayMesh:
	var rows := _rows(strip)
	var nx := rows * 4
	var nz := ceili(strip.size.y / 0.8)
	var top := Color("5e4430")
	var low := Color("3b2a1e")
	var dry := Color("7a5c40")
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for j in nz + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var x := strip.position.x + u * strip.size.x
			var z := strip.position.y + float(j) / nz * strip.size.y
			var edge := minf(minf(x - strip.position.x, strip.end.x - x), minf(z - strip.position.y, strip.end.y - z))
			var ridge := 0.5 + 0.5 * cos((u * rows - 0.5) * TAU)
			var n := _chance(roundi(x * 3.0), roundi(z * 2.0) + own)
			var c := low.lerp(dry if n > 0.7 else top, ridge * (0.6 + 0.4 * n))
			s.set_custom(0, Color(c.r, c.g, c.b, 0.0))
			var at := _turned(x + _bend(z, own), z)
			s.add_vertex(Vector3(at.x, (Land.height(x, z) if _turn == 0.0 else Land.height(at.x, at.y)) - 0.05 + smoothstep(0.0, 0.45, edge) * (0.06 + 0.13 * ridge + 0.03 * n), at.y))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for q in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]: s.add_index(q)
	s.generate_normals()
	return s.commit()

func _sow(strip: Rect2, own: int, mesh: Mesh, mat: Material) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = own + 900
	var rows := _rows(strip)
	var at: Array[Transform3D] = []
	for i in rows:
		var z := 0.45
		while z < strip.size.y - 0.35:
			if rnd.randf() > 0.05:
				var pz := strip.position.y + z
				var px := strip.position.x + (i + 0.5) / rows * strip.size.x + _bend(pz, own) + (rnd.randf() - 0.5) * 0.12
				pz += (rnd.randf() - 0.5) * 0.14
				var k := 0.85 + rnd.randf() * 0.3
				var b := Basis.from_euler(Vector3((rnd.randf() - 0.5) * 0.16, rnd.randf() * TAU, (rnd.randf() - 0.5) * 0.16)).scaled_local(Vector3(k, k * (0.9 + rnd.randf() * 0.2), k))
				var to := _turned(px, pz)
				at.append(Transform3D(b, Vector3(to.x, Land.height(to.x, to.y) + 0.08, to.y)))
			z += 0.36
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_custom_data = true
	m.mesh = mesh
	m.instance_count = at.size()
	for i in at.size():
		m.set_instance_transform(i, at[i])
		var t := 0.88 + rnd.randf() * 0.24
		m.set_instance_custom_data(i, Color(t, t * (0.96 + rnd.randf() * 0.06), t * 0.95))
	var g := MultiMeshInstance3D.new()
	g.multimesh = m
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = 210.0
	add_child(g)

## A tuft of nine stalks, each with an ear that hangs over.
static func _barley(ripe: bool) -> ArrayMesh:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 41 if ripe else 43
	var stalk := Color("a9914a") if ripe else Color("6f8f38")
	var up := Color("c9a54e") if ripe else Color("93ab4a")
	var ear := Color("d8b155") if ripe else Color("b3bd62")
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var corner := func(at: Vector3, c: Color, sway: float) -> void:
		s.set_normal(Vector3.UP)
		s.set_custom(0, Color(c.r, c.g, c.b, sway))
		s.add_vertex(at)
	for k in 9:
		var a := rnd.randf() * TAU
		var foot := Vector3(cos(a), 0, sin(a)) * (0.05 + rnd.randf() * 0.17)
		var h := (0.92 if ripe else 0.7) * (0.78 + rnd.randf() * 0.3)
		var b := rnd.randf() * TAU
		var lean := Vector3(cos(b), 0, sin(b)) * 0.10
		var t := rnd.randf() * TAU
		var wide := Vector3(cos(t), 0, sin(t)) * 0.011
		var tip := foot + lean + Vector3(0, h, 0)
		for q in [[foot - wide, stalk, 0.0], [foot + wide, stalk, 0.0], [tip + wide, up, h], [foot - wide, stalk, 0.0], [tip + wide, up, h], [tip - wide, up, h]]: corner.call(q[0], q[1], q[2])
		var e0 := foot + lean * 0.95 + Vector3(0, h - 0.02, 0)
		var e1 := foot + lean * 1.35 + Vector3(0, h + 0.055, 0)
		var e2 := foot + lean * 2.3 + Vector3(0, h + 0.15, 0)
		for q in [[e0, ear], [e1 + wide * 2.6, ear], [e1 - wide * 2.6, ear], [e1 - wide * 2.6, ear], [e1 + wide * 2.6, ear], [e2, up]]: corner.call(q[0], q[1], h)
		if k % 2 == 1:
			var m := h * (0.4 + rnd.randf() * 0.2)
			var side := Vector3(wide.z, 0, -wide.x)
			corner.call(foot + lean * 0.4 + Vector3(0, m, 0), stalk, m)
			corner.call(foot + lean * 0.4 + side * 12.0 + Vector3(0, m + 0.14, 0), up, m)
			corner.call(foot + lean * 0.4 + side * 22.0 + Vector3(0, m + 0.02, 0), stalk, m)
	return s.commit()

# ---- doors ----

func _doors(list: Array) -> void:
	doors.clear()
	for i in list.size():
		var d := Door.new()
		d.n = i
		d.x = list[i].x
		d.y = list[i].y
		d.z = list[i].z
		d.a = list[i].get("a", 0.0)
		d.q = list[i].get("q", ["bLeaf_1", i])
		d.lot = list[i].lot
		d.home = d.lot.id in HOUSE_DOORS if not d.lot.has("open") else d.lot.open
		d.shut = Things.thing(d.q).at
		d.shut.basis = d.shut.basis.rotated(Vector3.UP, -SWING)
		doors.append(d)
		_hang(d)

## Nothing stands before a door (a drying rack did, at Brynjasmark).
func _clear_doors() -> void:
	for d in doors:
		var out := Vector2(sin(d.a), cos(d.a))
		for q: Array in Things.near(d.x + out.x * 0.6, d.z + out.y * 0.6).duplicate():
			if q.size() < 7 or Vector2(q[0] - d.x - out.x * 0.5, q[1] - d.z - out.y * 0.5).length() > q[2] + 0.75: continue
			var s = free_spot(q[0], q[1], q[2], 1.6, 9.0)
			if s: Things.shift([q[5], int(q[6])], s.x, s.z)

func _hang(d: Door) -> void:
	var k := d.open * d.open * (3.0 - 2.0 * d.open)
	Things.it.move_thing(d.q, Transform3D(d.shut.basis.rotated(Vector3.UP, SWING * k), d.shut.origin))

## A door opens before whoever comes to it, and falls to again behind him; by day those of the houses stand open.
func _swing(real: float, x: float, z: float) -> void:
	_wait -= real
	var look := _wait <= 0.0
	if look:
		_wait = 0.12
		if _brand: _brand.visible = (Play.S.day.t > 17.5 or Play.S.day.t < 9.0) and Play.mended_all()
	var night: float = Main.it.sky.now.night
	if look: _swings = doors
	var who := Folk.about() if look else {}
	var still: Array[Door] = []       # those that swing just now: the others are asked again when it is time to look (a city has four hundred doors)
	for d in _swings:
		if d.held: continue
		if look:
			var far := Vector2(d.x - x, d.z - z).length()
			if far > 90.0:
				if d.open != float(d.home and night < 0.35):
					d.open = float(d.home and night < 0.35)
					_hang(d)
				continue
			var comes := far < 2.4 or Folk.is_near_in(who, d.x, d.z, 1.9)
			if comes: d.hold = 1.4
			else: d.hold -= 0.12
			var want := d.hold > 0.0 or d.home and night < 0.35
			if want != d.want:
				d.want = want
				if far < 25.0: Snd.at("creak", Vector3(d.x, d.y + 1.0, d.z), 0.5 if want else 0.35, 1.0 if want else 0.92)
		var to := 1.0 if d.want else 0.0
		if d.open != to:
			d.open = move_toward(d.open, to, real * (2.6 if d.want else 1.7))
			_hang(d)
			still.append(d)
	_swings = still

## Whether the way in is open to the light, for src/lights.gd.
static func lets_in(d: Door) -> bool: return d.open > 0.4

# ---- fires, smoke, daylight through the smoke holes ----

## How high over a fire's place its flame begins. A hearth in a house was a raised one once (`high` 0.34, and folk still know an indoor fire by it); now it is a ring of stones with a kettle over it, and at that height the fire burned in the kettle.
static func _logs(f: Dictionary) -> float: return f.high if absf(f.high - 0.34) > 0.01 else 0.24 * f.size - 0.1

## With a kettle over it: so much of its height.
static func _low(f: Dictionary) -> float: return 0.58 if absf(f.high - 0.34) < 0.01 else 1.0

func _flames(h: Dictionary) -> void:
	for f: Dictionary in fires:
		_burn(Vector3(f.x, f.y + _logs(f), f.z), f.size * (0.95 if f.high > 0.2 else 1.0), 130.0, self, _low(f))
		if f.get("big") or Houses.room_at(f.x, f.z) == null: _smokes(Vector3(f.x, f.y, f.z), 420.0)
	_evening = Node3D.new()
	add_child(_evening)
	for f: Dictionary in lamps: _burn(Vector3(f.x, f.y, f.z), f.get("size", 0.13), f.get("seen", 60.0), _evening if f.get("night") else self)
	for f: Dictionary in h.smokes: _smokes(Vector3(f.x, f.y, f.z), 320.0, self, f.get("much", 1.0))
	for i in Things.count("lanternWall"):
		var l: Transform3D = Things.thing("lanternWall", i).at
		if not Things.thing("lanternWall", i).shown: continue      # taken down with the house that stood there: its flame hung alone on the new wall
		_burn(l * Vector3(0, -0.33, 0.215), 0.11, 60.0)
	for f: Dictionary in h.shafts: _daylight(f, self)
	if _beam_mat: _beam_mat.set_shader_parameter("uDim", 0.5 if Waters.now == "north" else 1.0)
	if Waters.at_home(): _steading_burns()

func _steading_burns() -> void:
	var y := Things.fire as Dictionary          # in the yard, and in the forge
	Land.trodden(y.x, y.z, 1.15)
	_burn(Vector3(y.x, y.y, y.z), 1.15)
	_smokes(Vector3(y.x, y.y, y.z), 420.0)
	_burn(Vector3(0, 3.27, 12), 0.62)
	_brand = Node3D.new()                        # and a torch on the wall of Arnor's house and a lantern on its post, lit from evening to morning once it is a house again
	_brand.add_child(Things.it.one("torch"))
	_brand.add_child(Flame.make(0.34))
	_brand.get_child(0).rotation.z = -0.32
	_brand.get_child(1).position = Vector3(0.14, 0.42, 0)
	_brand.position = Vector3(-3.30, 4.75, 24.2)
	var lantern := Things.it.one("lanternWall")
	lantern.position = LANTERN - _brand.position
	lantern.rotation.y = PI
	_brand.add_child(lantern)
	lantern.add_child(Flame.make(0.11))
	lantern.get_child(0).position = Vector3(0, -0.33, 0.215)
	_brand.visible = false
	add_child(_brand)

## The hearth and the lamps of a house that comes to stand later (the steading's hall): all that burns there, under one node to show or hide.
static func hearth(h: Dictionary) -> Node3D:
	var g := Node3D.new()
	it.add_child(g)
	it._burn(Vector3(h.fire.x, h.fire.y + _logs(h.fire), h.fire.z), h.fire.size * 0.95, 130.0, g, _low(h.fire))
	for f: Dictionary in h.lamps: it._burn(Vector3(f.x, f.y, f.z), 0.13, 60.0, g)
	for f: Dictionary in h.smokes: it._smokes(Vector3(f.x, f.y, f.z), 320.0, g)
	for f: Dictionary in h.shafts: it._daylight(f, g)
	return g

static var _beam: ArrayMesh
static var _beam_mat: ShaderMaterial

## The day coming in where the smoke goes out.
func _daylight(f: Dictionary, to: Node3D) -> void:
	if _beam == null: _make_beam()
	var m := MeshInstance3D.new()
	m.mesh = _beam
	m.material_override = _beam_mat
	m.position = Vector3(f.x, f.y, f.z)
	m.scale = Vector3(1, f.top - f.y, 1)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 60.0
	to.add_child(m)

static func _make_beam() -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.36
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 28
	cone.cap_top = false
	cone.cap_bottom = false
	_beam = ArrayMesh.new()
	var a := cone.get_mesh_arrays()
	for i in a[Mesh.ARRAY_VERTEX].size(): a[Mesh.ARRAY_VERTEX][i].y += 0.5
	_beam.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_beam_mat = ShaderMaterial.new()
	_beam_mat.shader = load("res://shaders/shaft.gdshader")
	_beam_mat.render_priority = 5

func _burn(at: Vector3, size: float, far := 130.0, to: Node3D = self, tall := 1.0) -> void:
	var m := Flame.make(size)
	m.set_instance_shader_parameter("tall", tall)
	m.position = at
	m.visibility_range_end = far
	to.add_child(m)

func _smokes(at: Vector3, far: float, to: Node3D = self, much := 1.0) -> void:
	var fire := far > 400.0
	var m := Flame.smoke(much * (0.85 if fire else 0.6) * (0.65 if float(Waters.it.snow) > 0.5 else 1.0), fire)      # thinner in the still cold air of the north, where so many stand side by side
	m.position = at + Vector3(0, 0.5, 0)
	m.visibility_range_end = far
	to.add_child(m)

# ---- boats at the jetties ----

func _moor(list: Array) -> void:
	_boats.clear()
	for b: Dictionary in list:
		b = b.duplicate()
		if b.has("ship"): b.g = _ship(b)      # one of the great ships, whole (vessel.gd)
		else:
			b.g = Node3D.new()
			for n: String in ["karve", "karveMast", "karveSailFurled"] if b.big else ["rowboat"]: b.g.add_child(Things.it.one(n))
			b.g.add_child(_lid(Vector2(1.05, 4.15), 0.2) if b.big else _lid(Vector2(0.585, 2.25), 0.12))
		add_child(b.g)
		b.solids = []
		var half: float = Keels.marks(b.ship).L * 0.42 if b.has("ship") else 0.0
		var wide: float = Keels.marks(b.ship).B * 0.5 if b.has("ship") else 0.0
		for k: float in range(-3, 4).map(func(i: int) -> float: return i / 3.0 * half) if half > 0.0 else [-2.6, -0.9, 0.9, 2.6] if b.big else [-1.1, 0.0, 1.1]:
			var q := [b.x + sin(b.yaw) * k, b.z + cos(b.yaw) * k, wide if half > 0.0 else 0.95 if b.big else 0.62, 0.9, -1.0, "boat", -1]
			b.solids.append(q)
			Things.solid(q)
		b.set = false
		for n: String in [] if b.has("ship") else ["karve", "karveMast"] if b.big else ["rowboat"]: Tops.ride(n, b.g)
		_boats.append(b)

## A great ship at a quay: her sail rolled up, her oars laid in, nobody aboard. (Vessel is asked for by its file: named here, it pulls the fight in before the strokes it reads are there.)
func _ship(b: Dictionary) -> Node3D:
	var v: Variant = load("res://src/vessel.gd").of(b.ship, b.get("look", {}))
	v.rig(0.0, 0.0, 0.0, 0.0)
	return v

## Into every well: a disc across its ring, over the grass, that shows a shaft of stones with water a metre down (shaders/well.gdshader).
func _down() -> void:
	var m := CylinderMesh.new()
	m.top_radius = 0.47
	m.bottom_radius = 0.47
	m.height = 0.002
	m.radial_segments = 24
	m.rings = 0
	m.cap_bottom = false
	m.material = ShaderMaterial.new()
	m.material.shader = preload("res://shaders/well.gdshader")
	for i in Things.count("well"):
		var g := MeshInstance3D.new()
		g.mesh = m
		g.position = Things.thing("well", i).at.origin + Vector3(0, 0.565, 0)      # the shape's own dark tube ends at 0.55
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visibility_range_end = 70.0
		add_child(g)

## What keeps the sea out of a moored boat (the sea itself knows only the player's): her outline a hand above the water, higher towards the stems.
## half: half her breadth and length at the waterline, as in shaders/sea.gdshader.
static func _lid(half: Vector2, up: float) -> MeshInstance3D:
	var points := PackedVector3Array()
	for i in 24:
		for part in [i, i + 1]:
			var along: float = part / 12.0 - 1.0
			var y := up + 0.3 * along * along
			var out := half.x / 0.585 * clampf(0.585 + 0.85 * y * 0.585 / half.x, 0.3, 0.76) * (1.0 - pow(absf(along), 2.5)) - 0.03
			points.append(Vector3(-maxf(out, 0.0), y, along * half.y))
			points.append(Vector3(maxf(out, 0.0), y, along * half.y))
	var corners := PackedInt32Array()
	for i in 24: corners.append_array([i * 4, i * 4 + 1, i * 4 + 2, i * 4 + 1, i * 4 + 3, i * 4 + 2])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = points
	a[Mesh.ARRAY_INDEX] = corners
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var g := MeshInstance3D.new()
	g.mesh = m
	g.material_override = ShaderMaterial.new()
	g.material_override.shader = preload("res://shaders/boat_lid.gdshader")
	g.material_override.render_priority = -60      # after the sky, before the sea (-50)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = 220.0
	return g

## She rides on the swell: its height fore and aft and on both sides.
func _ride(b: Dictionary, x: float, z: float) -> void:
	var d := Vector2(b.x - x, b.z - z).length()
	b.g.visible = d < 700.0
	if b.has("ship") and b.g.visible: b.g.tick(0.016, d)
	if d > 160.0 and b.set: return
	b.set = true
	var s := sin(b.yaw)
	var c := cos(b.yaw)
	var fore := Sea.level(b.x + s * 1.6, b.z + c * 1.6)
	var aft := Sea.level(b.x - s * 1.6, b.z - c * 1.6)
	var right := Sea.level(b.x + c * 0.7, b.z - s * 0.7)
	var left := Sea.level(b.x - c * 0.7, b.z + s * 0.7)
	b.g.position = Vector3(b.x, (fore + aft) / 2.0 + 0.02, b.z)
	b.g.rotation = Vector3((aft - fore) / 3.2 * 0.6, b.yaw, (right - left) / 1.4 * 0.35)
