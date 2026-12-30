class_name CaveLife
extends RefCounted
## What moves in the cave: the still pool with the hall standing on its head in it, the fall and its mist, the drops from the roof, the bats, the light and the dust under the hole.
## Made by src/cave.gd when he first goes in. After src/cave.js of the browser version.

var _bat: ShaderMaterial
const BATS := 56
const ROOST := Vector3(46.0, -4.0, 97.0)  ## where they wheel: over the near end of the bridge
const AWAY := Vector3(18.0, 7.5, 104.0)   ## and where they go: in under the roof on the far side
const NEAR_POOL := 30.0                   ## how near the eye must be for the pool to be a mirror
const MIRROR := 1024                      ## how wide its picture is

class Bat:
	var a: float
	var r: float
	var high: float
	var size: float
	var wait: float
	var turn: float

var pool: MeshInstance3D
var pool_mat: ShaderMaterial
var mirror: SubViewport
var eye_in: Camera3D
var falls: Array[ShaderMaterial] = []
var bats := MultiMesh.new()
var flock: Array[Bat] = []
var fly_t := -1.0
var flown := false
var plain := {}
var _rings: Array[Vector4] = []
var _next := 0
var _drip := 2.0
var _wade := 0.0
var _falling := []                        ## drops on their way: [place, how fast]
var _rnd := RandomNumberGenerator.new()

func make(room: Node3D, what: Dictionary) -> void:
	plain = what
	_rnd.seed = 23
	for i in 6: _rings.append(Vector4(0, 0, -9, 0))
	_pool(room)
	_fall(room)
	_mist(room)
	_wings(room)
	_beams(room)

func _mat(file: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % file)
	return m

func _put(room: Node3D, m: Mesh, mat: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(mi)
	return mi

# ---------------------------------------------------------------- the pool

func _pool(room: Node3D) -> void:
	var p: Dictionary = plain.pool
	var q := PlaneMesh.new()
	q.size = Vector2(p.rx, p.rz) * 2.7
	pool_mat = _mat("cave_pool")
	pool_mat.render_priority = 1
	pool = _put(room, q, pool_mat, Vector3(p.x, p.y, p.z))
	mirror = SubViewport.new()
	mirror.size = Vector2i(MIRROR, MIRROR / 2)
	mirror.positional_shadow_atlas_size = 0
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	eye_in = Camera3D.new()
	eye_in.near = 0.12
	eye_in.far = 45.0
	eye_in.compositor = Compositor.new()   # without the drawn line
	eye_in.cull_mask = 0xFFFFF & ~Cave.ELSEWHERE
	mirror.add_child(eye_in)
	room.add_child(mirror)
	pool_mat.set_shader_parameter("mirror", mirror.get_texture())
	pool_mat.set_shader_parameter("open", Cave.open(1))

## The eye under the water, turned so that its picture is the hall's own, left for right.
func _mirror() -> void:
	var cam: Camera3D = Main.it.cam
	var from := cam.global_position
	var at := pool.global_position
	var on := from.distance_to(at) < NEAR_POOL and (at - from).dot(-cam.global_basis.z) > -6.0 and from.y > at.y
	mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on: return
	var s := cam.get_viewport().get_visible_rect().size
	var size := Vector2i(MIRROR, int(MIRROR * s.y / s.x))
	if mirror.size != size: mirror.size = size
	var turn := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	var b := cam.global_basis
	eye_in.fov = cam.fov
	eye_in.global_transform = Transform3D(Basis(-turn.call(b.x), turn.call(b.y), turn.call(b.z)), Vector3(from.x, 2.0 * at.y - from.y, from.z))

func _in_pool(x: float, z: float) -> bool:
	var p: Dictionary = plain.pool
	return Vector2((x - Cave.AT.x - p.x) / p.rx, (z - Cave.AT.z - p.z) / p.rz).length() < 1.25 and Cave.height(x, z) < Cave.AT.y + p.y - 0.03

func _ripple(x: float, z: float, k := 1.0) -> void:
	_rings[_next] = Vector4(x, z, Sea.time, k)
	_next = (_next + 1) % 6
	pool_mat.set_shader_parameter("rings", _rings)

# ---------------------------------------------------------------- the deep

## Water out of a crack in the wall, falling past the bridge into the dark: two strips, the one behind the other. What it falls into is cave_deep.gd's.
func _fall(room: Node3D) -> void:
	var f: Dictionary = plain.fall
	var high: float = f.top - f.y + 0.6
	for q: Array in [[2.6, 0.0, 0.62, 0.92], [1.7, 0.35, 0.80, 0.75]]:
		var m := _mat("cave_fall")
		m.set_shader_parameter("speed", q[2])
		m.set_shader_parameter("thick", q[3])
		m.set_shader_parameter("open", Cave.open(2))
		m.render_priority = 4
		falls.append(m)
		_put(room, _strip(q[0], high, q[1]), m, Vector3(f.x, f.top + 0.3 - high / 2.0, f.z))

func _strip(wide: float, high: float, out: float) -> ArrayMesh:
	const NX := 10
	const NY := 40
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for j in NY + 1:
		for i in NX + 1:
			var h := float(j) / NY
			var x := (float(i) / NX - 0.5) * wide
			V.append(Vector3(x * (0.55 + h) + 0.22 * sin(h * 7.0 + wide) * h, (0.5 - h) * high, out + 1.7 * sqrt(h) + 0.35 * cos(x * 2.4 + h * 3.0)))
			U.append(Vector2(float(i) / NX, h))
	for j in NY:
		for i in NX:
			var a := j * (NX + 1) + i
			I.append_array([a, a + 1, a + NX + 1, a + 1, a + NX + 2, a + NX + 1])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_TEX_UV] = U
	A[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	return m

func _mist(room: Node3D) -> void:
	var f: Dictionary = plain.fall
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.use_custom_data = true
	M.mesh = q
	M.instance_count = 34
	for i in 34:
		M.set_instance_transform(i, Transform3D.IDENTITY)
		M.set_instance_custom_data(i, Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), _rnd.randf()))
	M.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 60, 60))
	var mat := _mat("cave_mist")
	mat.render_priority = 5
	mat.set_shader_parameter("at", Cave.AT + Vector3(f.x, f.y, f.z + 1.4))
	mat.set_shader_parameter("open", Cave.open(2))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = M
	mi.material_override = mat
	mi.position = Vector3(f.x, f.y, f.z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(mi)

# ---------------------------------------------------------------- where the day comes in: the light coming down, and dust in it

func _beams(room: Node3D) -> void:
	for h: Dictionary in plain.holes:
		if h.n == "none": continue
		var cone := CylinderMesh.new()
		cone.top_radius = h.r * 0.95
		cone.bottom_radius = h.r * 1.25
		cone.height = 1.0
		cone.radial_segments = 32
		cone.cap_top = false
		cone.cap_bottom = false
		var a := cone.get_mesh_arrays()
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in V.size(): V[i].y += 0.5
		a[Mesh.ARRAY_VERTEX] = V
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mat := _mat("cave_beam")
		mat.set_shader_parameter("high", h.top - h.y)
		mat.render_priority = 3
		var up := Cave.SUN
		var side := up.cross(Vector3.FORWARD).normalized()
		_put(room, m, mat).transform = Transform3D(Basis(side, up * ((h.top - h.y) / up.y), side.cross(up)), Vector3(h.x, h.y, h.z))

# ---------------------------------------------------------------- the bats

## Under the roof of the deep: they drop when he comes, wheel about and go off over the abyss, up into the dark under the roof.
func _wings(room: Node3D) -> void:
	var V := PackedVector3Array([Vector3(0, .03, .09), Vector3(0, .01, -.10), Vector3(.03, 0, 0), Vector3(.13, .03, .05), Vector3(.27, 0, -.04), Vector3(.12, -.01, -.09), Vector3(-.03, 0, 0),
		Vector3(-.13, .03, .05), Vector3(-.27, 0, -.04), Vector3(-.12, -.01, -.09), Vector3(.035, .07, .10), Vector3(-.035, .07, .10)])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2, 2, 3, 5, 3, 4, 5, 2, 5, 1, 0, 1, 6, 0, 6, 7, 6, 9, 7, 7, 9, 8, 6, 1, 9, 0, 10, 2, 0, 6, 11])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	bats.transform_format = MultiMesh.TRANSFORM_3D
	bats.mesh = m
	bats.instance_count = BATS
	bats.visible_instance_count = 0
	bats.custom_aabb = AABB(Vector3(-60, -50, -20), Vector3(150, 80, 170))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = bats
	_bat = _mat("cave_bat")
	mi.material_override = _bat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(mi)
	for i in BATS:
		var b := Bat.new()
		b.a = _rnd.randf() * TAU
		b.r = 3.0 + _rnd.randf() * 6.5
		b.high = _rnd.randf()
		b.size = 0.75 + _rnd.randf() * 0.6
		b.wait = i * 0.045 + _rnd.randf() * 0.5
		b.turn = (-1.0 if _rnd.randf() < 0.5 else 1.0) * (0.9 + _rnd.randf() * 0.6)
		flock.append(b)

func _leaving(b: Bat, t: float) -> float:
	return clampf((t - 5.5 - b.high * 3.5) / 3.2, 0.0, 1.0)

func _where(b: Bat, i: int, t: float, out: Vector3) -> Vector3:
	var a := b.a + b.turn * t
	var at := Vector3(ROOST.x + cos(a) * b.r * 1.3 + sin(t * 3.1 + i) * 0.5, ROOST.y - 7.5 * exp(-pow(t - 1.3, 2.0) * 0.9) - 2.5 * b.high + sin(t * 2.3 + i) * 0.7, ROOST.z + sin(a) * b.r)
	return at.lerp(out, smoothstep(0.0, 1.0, _leaving(b, t)))

func _fly(dt: float, p: Vector3) -> void:
	if fly_t < 0.0:
		if flown or not Waters.at_home() or Vector2(p.x - Cave.AT.x - ROOST.x, p.z - Cave.AT.z - ROOST.z).length() > 9.0: return
		fly_t = 0.0
		flown = true
		bats.visible_instance_count = BATS
		Snd.at("bats_burst", Cave.AT + ROOST)
	fly_t += dt
	var any := false
	for i in BATS:
		var b := flock[i]
		var t := fly_t - b.wait
		if t < 0.0 or _leaving(b, t) >= 1.0:
			bats.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -30, 0)))
			any = any or t < 0.0
			continue
		any = true
		var at := _where(b, i, t, AWAY)
		var ahead := _where(b, i, t + 0.06, AWAY) - at
		bats.set_instance_transform(i, Transform3D(Basis.looking_at(-ahead if ahead.length() > 0.001 and absf(ahead.y) < 0.98 * ahead.length() else Vector3.BACK, Vector3.UP).scaled(Vector3.ONE * b.size * 1.35), at))
	if any: return
	fly_t = -1.0
	bats.visible_instance_count = 0

# ---------------------------------------------------------------- each frame

func tick(dt: float, h: Hero, torch: Vector4, day: float) -> void:
	var p := h.p
	_mirror()
	for m in falls: m.set_shader_parameter("torch", torch)
	_bat.set_shader_parameter("torch", torch)
	var f: Dictionary = plain.fall
	Snd.water(pow(maxf(0.0, 1.0 - Vector2(p.x - Cave.AT.x - f.x, p.z - Cave.AT.z - f.z).length() / 34.0), 1.6))
	_fly(dt, p)
	_drops(dt, p)
	if _in_pool(p.x, p.z) and h.speed > 0.4:
		_wade -= dt * h.speed
		if _wade < 0.0:
			_wade = 1.1
			_ripple(p.x, p.z, 1.5)
			Snd.say("splash", 0.22, 1.2)
			Bits.burst("drop", Vector3(p.x, Cave.AT.y + plain.pool.y + 0.05, p.z), 5, 0.0, 0.6)
	if day > 0.4 and randf() < dt * 9.0:
		var s: Dictionary = plain.holes.pick_random()
		var u := 1.0 + randf() * 5.0
		var at := Cave.AT + Vector3(s.x, s.y, s.z) + Cave.SUN * u
		if Vector2(p.x - at.x, p.z - at.z).length() < 14.0: Bits.burst("dust", at, 1, s.r * 1.6, 0.07)

func _drops(dt: float, p: Vector3) -> void:
	_drip -= dt
	if _drip < 0.0:
		_drip = 0.5 + randf() * 2.4
		var near: Array = plain.drip.filter(func(q): return Vector2(Cave.AT.x + q[0] - p.x, Cave.AT.z + q[2] - p.z).length() < 13.0)
		if near:
			var q: Array = near.pick_random()
			_falling.append([Cave.AT + Vector3(q[0], q[1], q[2]), 0.0])
	for d: Array in _falling.duplicate():
		d[1] += 9.8 * dt
		d[0].y -= d[1] * dt
		var at: Vector3 = d[0]
		var wet := _in_pool(at.x, at.z)
		var g: float = Cave.AT.y + plain.pool.y if wet else Cave.height(at.x, at.z)
		var lies := NAN if wet else Cave.it.small.puddle(at.x, at.z)
		if not is_nan(lies): g = lies
		if at.y > g:
			if randf() < 0.6:
				Bits.burst("drop", at, 1, 0.0, 0.02)
				if Bits.it and Bits.it.live:      # a drop, not a splinter of glass, and no brighter than what falls on it
					var b := Bits.it.live[-1]
					b.s *= 0.45
					b.c *= 0.22 + (0.7 * smoothstep(12.0, 2.0, at.distance_to(p)) if Main.it.hero.torch_on else 0.0)
			continue
		_falling.erase(d)
		if g < Cave.AT.y - 30.0: continue   # into the abyss, unheard
		var rate := (0.7 if wet else 0.95) + randf() * 0.3
		# one that falls right by him is sharper than one across the hall
		var close := Vector2(at.x - p.x, at.z - p.z).length() < 4.5 and Snd.it and not Snd.it._entry("sounds", "drip_near").is_empty()
		Snd.at("drip_near" if close else "drip", at, 1.1, rate)
		if Cave.great(p):         # a great hall answers
			Snd.echo("drip_near" if close else "drip", at + Vector3(0, 6, 0), 0.5, 0.34, 2)
		if wet: _ripple(at.x, at.z)
		elif not is_nan(lies): Cave.it.small.ring(at.x, at.z)
		else: Bits.burst("drop", Vector3(at.x, g + 0.03, at.z), 4, 0.0, 0.45)

## He is out again.
func quiet() -> void:
	Snd.water(0.0)
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	flown = false
	_falling = []
