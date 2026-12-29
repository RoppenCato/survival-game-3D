class_name Rime
extends RefCounted
## What the cold shows on whoever goes about in it, where snow lies all the year (docs/state/north.md): his tracks, his breath, and the snow on his shoulders. It takes nothing from him.
## Nothing of it is moved from here: a mark or a breath is set down once with the hour it was born in, and its shader does the rest (shaders/track.gdshader, shaders/breath.gdshader).

const MARKS := 900
const STAY := 260.0           ## a track lies so long, in seconds; falling snow fills it four times as fast
const BREATHS := 56
const NEAR := 17.0            ## whose breath is seen
const DEEP := 0.13            ## so deep he sinks where nobody has trodden

static var on := false
static var clock := 0.0       ## the tracks' own time, which goes faster while it snows
static var _marks: MultiMesh
static var _airs: MultiMesh
static var _mat: ShaderMaterial
static var _n := 0
static var _a := 0
static var _last := {}        ## who: [where he set his foot last, which side]
static var _next := {}        ## who: when he breathes out next
static var _snow := {}        ## who: how much snow lies on him
static var sunk := 0.0        ## how far down in it he goes now, 0 to 1
static var _look := 0.0
static var _roofs := {}
static var _town := []

static func start(into: Node) -> void:
	on = float(Waters.it.snow) > 0.5
	_n = 0
	_a = 0
	clock = 0.0
	sunk = 0.0
	_last = {}
	_next = {}
	_snow = {}
	_roofs = {}
	_town = []
	if not on: return
	for r: Array in Data.home().roofs:
		var m := maxf(r[2], r[3]) * 1.5
		for i in range(floori((r[0] - m) / 16.0), floori((r[0] + m) / 16.0) + 1):
			for j in range(floori((r[1] - m) / 16.0), floori((r[1] + m) / 16.0) + 1): _roofs.get_or_add(Vector2i(i, j), []).append(r)
	for p: Dictionary in Data.home().v_places: _town.append(Vector2(p.focus[0], p.focus[1]))
	_marks = _made(into, "track", MARKS, 0)
	_airs = _made(into, "breath", BREATHS, 6)
	_mat = _marks.get_meta("mat")

static func _made(into: Node, shader: String, n: int, last: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var q := PlaneMesh.new() if shader == "track" else QuadMesh.new()
	q.size = Vector2(2, 2)
	mm.mesh = q
	mm.instance_count = n
	var none := Transform3D(Basis(Vector3.ZERO, Vector3(-9999.0, 0, 0), Vector3.ZERO), Vector3.ZERO)
	for i in n: mm.set_instance_transform(i, none)
	var m := MultiMeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/%s.gdshader" % shader)
	mat.render_priority = last
	m.multimesh = mm
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-5000, -500, -5000), Vector3(10000, 1000, 10000))
	into.add_child(m)
	mm.set_meta("mat", mat)
	return mm

## How deep and untrodden the snow lies: 0 in the town, on a path and at the beach, 1 out on the open snow.
static func deep(x: float, z: float) -> float:
	if not on or x > Land.UNDER or Land.fresh(x, z) != null: return 0.0
	var k := smoothstep(5.0, 11.0, Land.coast(x, z)) * (1.0 - smoothstep(0.15, 0.55, Land.worn(x, z)))
	for t: Vector2 in _town: k = minf(k, smoothstep(66.0, 92.0, t.distance_to(Vector2(x, z))))
	return k

## A foot set down in the snow. big: how long the foot is against a man's.
static func mark(x: float, z: float, yaw: float, big := 1.0, furrow := -1.0) -> void:
	var y := Land.height(x, z)
	if y < 0.12 or _covered(x, z): return
	if furrow < 0.0: furrow = deep(x, z)
	var X := Vector3(cos(yaw), 0, -sin(yaw)) * 0.150 * big * (1.0 + furrow * 0.25)
	var Z := Vector3(sin(yaw), 0, cos(yaw)) * 0.250 * big * (1.0 + furrow * 1.1)
	var e := 0.2 * maxf(1.0, big * 0.6)
	var sx := (Land.height(x + e, z) - Land.height(x - e, z)) / (2.0 * e)
	var sz := (Land.height(x, z + e) - Land.height(x, z - e)) / (2.0 * e)
	X.y = X.x * sx + X.z * sz
	Z.y = Z.x * sx + Z.z * sz
	_marks.set_instance_transform(_n, Transform3D(Basis(X, Vector3(clock, furrow, randf()), Z), Vector3(x, y + 0.012 * maxf(1.0, big * 0.7), z)))
	_n = (_n + 1) % MARKS

## Under one of the roofs over the lanes, or in a house.
static func _covered(x: float, z: float) -> bool:
	for r: Array in _roofs.get(Vector2i(floori(x / 16.0), floori(z / 16.0)), []):
		var c := cos(r[4])
		var s := sin(r[4])
		if absf((x - r[0]) * c - (z - r[1]) * s) < r[2] and absf((x - r[0]) * s + (z - r[1]) * c) < r[3]: return true
	return Houses.room_at(x, z) != null

## One breath out of a mouth, the way he looks. size: a man's is 1.
static func breathe(at: Vector3, way: Vector3, size := 1.0) -> void:
	_airs.set_instance_transform(_a, Transform3D(Basis(way, Vector3(Sky3.time, size, randf()), Vector3.ZERO), at))
	_a = (_a + 1) % BREATHS

static func tick(dt: float) -> void:
	if not on: return
	clock += dt * (1.0 + 3.0 * clampf(Sky3.now.snow, 0.0, 1.0))
	_mat.set_shader_parameter("uNow", clock)
	_mat.set_shader_parameter("uStay", STAY)
	var h: Hero = Main.it.hero
	sunk = lerpf(sunk, deep(h.p.x, h.p.z) if h.p.y < Land.height(h.p.x, h.p.z) + 0.1 else 0.0, 1.0 - exp(-dt * 6.0))
	_look -= dt
	var slow := _look <= 0.0
	if slow: _look = 0.5
	_man(h, h.p, h.yaw, h.fig, Vector2(h.v.x, h.v.z).length(), 0.0, dt, slow, false)
	for v: Folk.Place in Folk._places:
		for q in v.who:
			if q.fig != null and q.fig.visible and q.d < NEAR + 8.0: _man(q, Vector3(q.x, q.y, q.z), q.yaw, q.fig, 1.4 if q.st == "walk" else 0.0, q.d, dt, slow, q.st == "walk")
	for b: Foe in Beasts.list:
		if b.fig == null or not is_instance_valid(b.fig) or not b.fig.visible or not b.alive: continue
		_beast(b, h.p.distance_to(b.p))

static func _man(who: Variant, p: Vector3, yaw: float, fig: Fig, v: float, d: float, dt: float, slow: bool, walks: bool) -> void:
	if fig == null: return
	var id: int = who.get_instance_id()
	if walks:
		var l: Array = _last.get_or_add(id, [p, 1.0])
		if l[0].distance_to(p) > 0.72:
			l[1] = -l[1]
			l[0] = p
			if absf(p.y - Land.height(p.x, p.z)) < 0.1: mark(p.x + cos(yaw) * l[1] * 0.11, p.z - sin(yaw) * l[1] * 0.11, yaw)
	if slow:
		var s: float = _snow.get(id, 0.0)
		var inn := p.x > Land.UNDER or Houses.room_at(p.x, p.z) != null
		s += 0.5 * (-0.12 if inn else -0.012 if _covered(p.x, p.z) else 0.070 * Sky3.now.snow - (0.0 if Sky3.now.snow > 0.15 else 0.005))
		s = clampf(s, 0.0, 1.0)
		if absf(s - float(_snow.get(id, -1.0))) > 0.002 or not _snow.has(id):
			_snow[id] = s
			for n in fig.parts: (fig.parts[n] as MeshInstance3D).set_instance_shader_parameter("snowed", s)
	if d < NEAR and Sky3.time > float(_next.get(id, 0.0)):
		_next[id] = Sky3.time + (1.25 if v > 5.5 else 1.9 if v > 3.0 else 3.3) * randf_range(0.88, 1.15)
		if _cold(p): _out(fig, "Head", yaw, v, 1.0, Vector3(0, 0.075, 0), 0.13)

static func _beast(b: Foe, d: float) -> void:
	var big: float = b.K.get("tall", 1.0)
	var id := b.get_instance_id()
	if d < maxf(26.0, big * 9.0) and b.p.x < Land.UNDER:
		var l: Array = _last.get_or_add(id, [b.p, 1.0])
		if l[0].distance_to(b.p) > maxf(0.42, big * 0.36):
			l[1] = -l[1]
			l[0] = b.p
			var side: float = l[1] * (big * 0.085 if big > 3.0 else 0.07)
			mark(b.p.x + cos(b.yaw) * side, b.p.z - sin(b.yaw) * side, b.yaw, big * 0.62 if big > 3.0 else 0.42, 0.0 if big > 3.0 else -1.0)
	if d < NEAR + big * 2.5 and Sky3.time > float(_next.get(id, 0.0)):
		_next[id] = Sky3.time + (2.6 + big * 0.35) * randf_range(0.88, 1.15)
		if _cold(b.p): _out(b.fig, "head", b.yaw, 0.0, clampf(big * 0.7, 0.6, 5.0), Vector3.ZERO, 0.12 * maxf(1.0, big * 0.6))

## Is it cold there: out of doors, and in the caves but not by the tussar's fire.
static func _cold(p: Vector3) -> bool:
	if p.x > Land.UNDER: return Vector2(p.x - Cave.AT.x + 1.2, p.z - Cave.AT.z - 27.6).length() > 26.0
	return Houses.room_at(p.x, p.z) == null

static func _out(fig: Fig, head: String, yaw: float, v: float, size: float, up: Vector3, on_: float) -> void:
	var way := Vector3(sin(yaw), 0, cos(yaw))
	breathe(fig.bone(head).origin + up + way * on_, way * (0.42 * sqrt(size) + v * 0.8), size)
