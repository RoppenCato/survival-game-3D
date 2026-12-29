class_name Bolt
extends Node3D
## Lightning (Robin, 2026-12-29: "The lightning looked horrible"). One stroke of it, from a place in the sky to a place on the ground:
##
##   Bolt.strike(from, to, strength)          strength 1: the great one of the rite; 0.4: a small one, or one further off
##   Bolt.down(x, z, strength)                the same out of the clouds over a place
##   Bolt.far(yaw)                            one far off over the sea or the hills; Bolt.sheet(yaw, strength) only lights the clouds from within
##
## A faint leader feels its way down first (a tenth of a second), then the light runs back up the way it made, three to five times in less than half a second, and each time the way has moved a little. The forks light up with
## the first of them only. Then the channel cools: white, violet, red, and falls apart into beads. For as long as it stands it is the land's light, with hard long shadows (weather.gd turns the sun's lamp to come from it);
## between the strokes the light never goes all the way down, so that it is one flash with a flicker in it and not five, and it is never brighter than a bright day (no white picture that hurts).
## Where it strikes the turf is burnt and smoulders for a while. The thunder comes when it should: 343 metres a second.
## how: {say: false} no sound; {burn: false} nothing on the ground; {ground: true} one of its forks reaches the ground too; {seed: n} always the same shape.

const LEAD := 0.11               ## seconds the leader takes
const SOUND := 343.0             ## metres a second
const HIGH := 150.0              ## how high over the ground a near one leaves the clouds
const DECK := 262.0              ## and a far one (Clouds.H)
const MOST := 5                  ## at once; and so many burnt places
const COLD := Color(0.70, 0.80, 1.0)

static var light := 0.0          ## how bright the flash is just now, 0 to 1, for weather.gd
static var way := Vector2(0, 1)  ## from the eye toward it (x, z)
static var dim := 0.0            ## how much darker it seems for a moment after a near one
static var last := {}            ## the newest one: {at, k}, for tests
static var it: Bolt
static var _all: Array[Stroke] = []
static var _burns: Array[Burn] = []
static var _mat: ShaderMaterial
static var _far_mat: ShaderMaterial
static var _burn_mat: ShaderMaterial
static var _smoke_mat: ShaderMaterial
static var _smoke_mesh: ArrayMesh

class Stroke:
	var m: MeshInstance3D
	var t := 0.0
	var k := 1.0
	var at := Vector3.ZERO
	var beats: Array = []        ## when each stroke comes and how strong it is
	var end := 0.0               ## when the last of them is over
	var lamp: Variant = null
	var said := true             ## the thunder
	var wait := 0.0
	var near := true
	var flash := 1.0

class Burn:
	var m: MeshInstance3D
	var smoke: MeshInstance3D
	var t := 0.0

static func start(under_: Node) -> void:
	_all = []
	_burns = []
	light = 0.0
	dim = 0.0
	last = {}
	it = Bolt.new()
	under_.add_child(it)
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/bolt.gdshader")
		_mat.render_priority = 6
		_far_mat = _mat.duplicate()
		_far_mat.render_priority = -95      # over the sky and its clouds, behind whatever stands on the land
		_burn_mat = ShaderMaterial.new()
		_burn_mat.shader = load("res://shaders/scorch.gdshader")
		_burn_mat.render_priority = -20
		_smoke_mat = ShaderMaterial.new()
		_smoke_mat.shader = load("res://shaders/smoulder.gdshader")
		_smoke_mat.render_priority = 4

# ---- one stroke ----

static func strike(from: Vector3, to: Vector3, strength := 1.0, how := {}) -> void:
	if it == null or Sky3.under: return
	while _all.size() >= MOST: _drop(_all[0])
	var r := RandomNumberGenerator.new()
	r.seed = int(how.get("seed", randi()))
	var s := Stroke.new()
	s.k = clampf(strength, 0.05, 1.0)
	s.at = to
	s.near = not how.get("far", false)
	s.flash = how.get("flash", lerpf(0.35, 1.0, s.k))
	s.m = MeshInstance3D.new()
	s.m.mesh = how.mesh if how.has("mesh") else _drawn(_shape(r, from - to, s.k, s.near, how.get("ground", s.k > 0.85)))
	s.m.material_override = _mat if s.near else _far_mat
	s.m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.m.custom_aabb = AABB(Vector3.ONE * -900.0, Vector3.ONE * 1800.0)
	s.m.position = to
	s.m.basis = how.get("turn", Basis())
	s.m.set_instance_shader_parameter("st", Vector4(0, 0, 1, 0))
	it.add_child(s.m)
	var t := LEAD
	for i in r.randi_range(3, 5) if s.k > 0.3 else 2:
		s.beats.append([t, 1.0 if i == 0 else r.randf_range(0.55, 0.88)])
		t += r.randf_range(0.055, 0.125)
	s.end = t
	var far := it._eye().distance_to(to)
	s.wait = maxf(0.0, far / SOUND) + LEAD
	s.said = not how.get("say", true)
	if s.near:
		s.lamp = Lights.source(to + Vector3(0, 2.2, 0), 0.0, 17.0, COLD, 1.0)
		s.lamp.under = false
	last = {"at": to, "k": s.k}
	_all.append(s)
	if s.near and how.get("burn", true): Play.later(LEAD, it._struck.bind(to, s.k))

## Out of the clouds, down to a place.
static func down(x: float, z: float, strength := 1.0, how := {}) -> void:
	onto(Vector3(x, maxf(0.0, Land.height(x, z)), z), strength, how)

## Into something that stands there: the top of a tree, a stone.
static func onto(to: Vector3, strength := 1.0, how := {}) -> void:
	var one := _spare_one(strength) if not how.has("seed") else {}
	var away := randf() * TAU
	var tip := 0.0
	if it:      # one that comes down over the eye itself is seen from below, curled up: close by it leans away from the eye
		var d := to - it._eye()
		if Vector2(d.x, d.z).length() < 70.0:
			away = atan2(d.x, d.z) + randf_range(-0.8, 0.8)
			tip = 0.36
	if one: strike(to + one.from, to, strength, how.merged({"mesh": _drawn(one.L), "turn": Basis(Vector3.RIGHT, Vector3(sin(away) * tip, 1, cos(away) * tip), Vector3.BACK) * Basis(Vector3.UP, away - atan2(one.from.x, one.from.z))}))
	else: strike(to + _above(away, randf_range(14.0, 46.0)), to, strength, how)

static func _above(a: float, lean: float) -> Vector3: return Vector3(sin(a) * lean, HIGH, cos(a) * lean)

## Over the sea or the hills, so far off that the thunder comes after some seconds.
static func far(yaw: float, metres := 0.0, strength := 0.8) -> void:
	if it == null: return
	var d := metres if metres > 0.0 else randf_range(480.0, 1500.0)
	var e := it._eye()
	var to := Vector3(e.x + sin(yaw) * d, -4.0, e.z + cos(yaw) * d)
	var side := randf_range(-90.0, 90.0)
	strike(Vector3(to.x + cos(yaw) * side, DECK * randf_range(1.25, 1.6), to.z - sin(yaw) * side), to, strength, {"far": true, "burn": false, "ground": randf() < 0.3, "flash": 1.0 * clampf(900.0 / d, 0.5, 1.0) * strength})

## Only the clouds light up, from within, on that side.
static func sheet(yaw: float, strength := 0.6) -> void:
	if it == null or Sky3.under: return
	while _all.size() >= MOST: _drop(_all[0])
	var s := Stroke.new()
	s.k = strength
	s.near = false
	s.flash = strength * 0.62
	s.at = it._eye() + Vector3(sin(yaw), 0.2, cos(yaw)) * 1300.0
	var t := 0.02
	for i in randi_range(2, 4):
		s.beats.append([t, randf_range(0.45, 1.0)])
		t += randf_range(0.07, 0.20)
	s.end = t
	s.said = false
	s.wait = randf_range(2.6, 5.0)
	_all.append(s)

func _eye() -> Vector3:
	return Main.it.cam.global_position if Main.it and Main.it.cam.is_inside_tree() else Vector3.ZERO

static func _drop(s: Stroke) -> void:
	if s.m and is_instance_valid(s.m): s.m.queue_free()
	if s.lamp: Lights.drop(s.lamp)
	s.lamp = null
	_all.erase(s)

## How bright a flash is at a moment of its life: each stroke leaps up and falls off, but until the last is over there is always something left of it.
static func _bright(s: Stroke) -> float:
	var b := 0.0
	for q: Array in s.beats:
		if s.t >= q[0]: b = maxf(b, q[1] * exp(-maxf(0.0, s.t - q[0] - 0.035) / 0.07))
	if s.t >= s.beats[0][0] and s.t < s.end: b = maxf(b, 0.42)
	elif s.t >= s.end: b = maxf(b, 0.42 * exp(-(s.t - s.end) / 0.06))
	return b if b > 0.012 else 0.0

## Moves them all on; gives back how bright the land is lit. Called by weather.gd, before the light of the hour is laid.
static func tick(dt: float) -> float:
	light = 0.0
	if it: _stock()
	var after := 0.0
	for s: Stroke in _all.duplicate():
		s.t += dt
		if s.t > s.wait and not s.said:
			s.said = true
			_thunder(s)
		if s.t > maxf(s.wait, s.end + 1.6):
			_drop(s)
			continue
		var b := _bright(s)
		if b * s.flash > light:
			light = b * s.flash
			var e := s.at - it._eye()
			way = Vector2(e.x, e.z).normalized() if Vector2(e.x, e.z).length() > 0.4 else way
		if s.lamp:
			s.lamp.e = 9.0 * s.k * b
			if s.t > s.end + 0.4:
				Lights.drop(s.lamp)
				s.lamp = null
		if s.m == null: continue
		var i := 0
		for q: Array in s.beats: if s.t >= q[0]: i += 1
		var cool := clampf((s.t - s.end) / 1.1, 0.0, 1.0)
		s.m.visible = cool < 1.0
		s.m.set_instance_shader_parameter("st", Vector4(clampf(s.t / LEAD, 0.0, 1.0), b if i else 0.0, float(i), cool))
		if s.near and s.t > s.end: after = maxf(after, s.k * exp(-(s.t - s.end) / 0.55) * clampf((s.t - s.end) / 0.08, 0.0, 1.0))
	dim = after
	for q: Burn in _burns.duplicate():
		q.t += dt
		q.m.set_instance_shader_parameter("age", q.t)
		if q.smoke:
			q.smoke.set_instance_shader_parameter("age", q.t)
			if q.t > 26.0:
				q.smoke.queue_free()
				q.smoke = null
		if q.t > 150.0:
			q.m.queue_free()
			_burns.erase(q)
	return light

static func _thunder(s: Stroke) -> void:
	if Sky3.under: return
	var d := it._eye().distance_to(s.at)
	if s.near and d < 220.0:
		Snd.at("bolt", s.at + Vector3(0, 3, 0), 0.6 + 0.5 * s.k, 1.12 - 0.12 * s.k)
		var k := s.k
		Play.later(0.35, func(): Snd.say("thunder", 0.6 * k))
	else:
		var e := (s.at - it._eye()).normalized()
		Snd.at("thunder", Main.it.hero.p + Vector3(e.x, 0.2, e.z) * 60.0, clampf(s.flash * 1.5 / (0.8 + d / 1900.0), 0.0, 1.5))

# ---- its shape ----

## A way between two places, broken in the middle again and again, less each time.
static func _path(r: RandomNumberGenerator, a: Vector3, b: Vector3, times: int, rough: float) -> PackedVector3Array:
	var p := PackedVector3Array([a, b])
	for n in times:
		var q := PackedVector3Array()
		for i in p.size() - 1:
			var d := p[i + 1] - p[i]
			var off := Vector3(r.randfn(), r.randfn() * 0.35, r.randfn())
			off -= d * off.dot(d) / maxf(1e-6, d.length_squared())
			q.append(p[i])
			q.append((p[i] + p[i + 1]) * 0.5 + off * d.length() * rough)
		q.append(p[-1])
		p = q
	return p

## Near its foot, where he stands and sees it close, it is broken finer still.
static func _finer(r: RandomNumberGenerator, p: PackedVector3Array) -> PackedVector3Array:
	var q := PackedVector3Array()
	for i in p.size() - 1:
		var far_ := p[i + 1].length()
		var bit := _path(r, p[i], p[i + 1], 5 if far_ < 22.0 else 4 if far_ < 45.0 else 2 if far_ < 90.0 else 0, 0.155)
		bit.resize(bit.size() - 1)
		q.append_array(bit)
	q.append(p[-1])
	return q

## What it is made of is worked out on another thread before it is wanted (three milliseconds of a frame otherwise): two great ones and two small ones lie ready.
static var _spares: Array = []
static var _job := -1
static var _lock := Mutex.new()

static func _spare_one(k: float) -> Dictionary:
	_lock.lock()
	var got := {}
	for q: Dictionary in _spares:
		if absf(q.k - k) < 0.26 and got.is_empty(): got = q
	_spares.erase(got)
	_lock.unlock()
	return got

static func _stock() -> void:
	if _job >= 0:
		if not WorkerThreadPool.is_task_completed(_job): return
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1
	for k: float in [1.0, 0.5]:
		if _spares.filter(func(q: Dictionary) -> bool: return q.k == k).size() < 2:
			var seed_ := randi()
			_job = WorkerThreadPool.add_task(func() -> void:
				var r := RandomNumberGenerator.new()
				r.seed = seed_
				var from := _above(r.randf() * TAU, r.randf_range(14.0, 46.0))
				var L := _shape(r, from, k, true, k > 0.85)
				_lock.lock()
				_spares.append({"k": k, "from": from, "L": L})
				_lock.unlock())
			return

func _exit_tree() -> void:
	if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1

static func _drawn(L: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	for q: _Ribbon in L: q.into(m)
	return m

static func _shape(r: RandomNumberGenerator, from: Vector3, k: float, near: bool, ground: bool) -> Array:
	var L := []       # [way, half its width at the top, at the foot, how far on it begins 0..1, and ends, how deep a fork]
	var tall := from.length()
	var w := (0.055 + 0.085 * k) if near else tall * 0.0030
	var main := _finer(r, _path(r, from, Vector3.ZERO, 6, 0.115)) if near else _path(r, from, Vector3.ZERO, 7, 0.155)
	L.append([main, w, w * 0.80, 0.0, 1.0, 0])
	var forks := int(lerpf(4.0, 11.0, k)) if near else r.randi_range(5, 9)
	for i in forks:
		var u := r.randf_range(0.06, 0.80)
		_fork(r, L, _on_way(main, u), -from.normalized(), (1.0 - u) * tall * r.randf_range(0.18, 0.62), w * r.randf_range(0.34, 0.60), u, 1)
	if ground:      # one that finds the ground on its own
		var u := r.randf_range(0.42, 0.62)
		var a := r.randf() * TAU
		var out := r.randf_range(0.10, 0.17) * tall
		L.append([_finer(r, _path(r, _on_way(main, u), Vector3(sin(a) * out, -0.6, cos(a) * out), 5, 0.16)), w * 0.55, w * 0.38, u, 1.0, 1])
	var core := _Ribbon.new()
	var halo := _Ribbon.new()
	for q: Array in L:
		core.lay(q[0], q[1] * 3.0, q[2] * 3.0, q[3], q[4], q[5], 0.0)
		if q[5] < 2:
			var few := PackedVector3Array()
			few.append(q[0][0])      # the light in the air goes the great way of it and not into every bend
			for i in range(1, q[0].size() - 1): if few[-1].distance_to(q[0][i]) > 5.0 + 0.05 * q[0][i].length() and q[0][-1].distance_to(q[0][i]) > 4.0: few.append(q[0][i])
			few.append(q[0][-1])
			halo.lay(few, q[1] * 17.0, q[2] * 17.0, q[3], q[4], q[5], 1.0)
	return [halo, core]

## Where one is, so far down a way (0 to 1, by its height: there are more points in it near the ground).
static func _on_way(p: PackedVector3Array, u: float) -> Vector3:
	var y := p[0].y * (1.0 - u)
	for i in p.size(): if p[i].y <= y: return p[i]
	return p[-1]

static func _fork(r: RandomNumberGenerator, L: Array, at: Vector3, on: Vector3, far_: float, w: float, u: float, deep: int) -> void:
	var side := on.cross(Vector3(r.randfn(), r.randfn(), r.randfn())).normalized()
	if L[0][0][0].dot(side * Vector3(1, 0, 1)) < 0.0: side = -side      # to the side it leans to, which close by is away from the eye: one that comes toward him is only a knot
	var a := r.randf_range(0.42, 0.98)
	var d := on * cos(a) + side * sin(a)
	var to := at + d * far_ + Vector3.DOWN * far_ * 0.22
	var p := _path(r, at, to, 5 if deep == 1 else 4, 0.17)
	var end := minf(1.0, u + 0.30)
	L.append([p, w, 0.0, u, end, deep])
	if deep >= 3: return
	for i in r.randi_range(1, 3) if deep == 1 else r.randi_range(0, 1):
		var v := r.randf_range(0.25, 0.8)
		_fork(r, L, p[int(v * (p.size() - 1))], (to - at).normalized(), far_ * (1.0 - v) * r.randf_range(0.45, 0.9), w * 0.55, lerpf(u, end, v), deep + 1)

## Bands that always turn their flat side to the eye (shaders/bolt.gdshader does the turning).
class _Ribbon:
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedFloat32Array()
	var ix := PackedInt32Array()

	func lay(way_: PackedVector3Array, w0: float, w1: float, u0: float, u1: float, deep: int, kind: float) -> void:
		var last_ := way_.size() - 1
		var b := p.size()
		var long := 0.0
		for i in last_: long += way_[i].distance_to(way_[i + 1])
		var gone := 0.0
		for i in last_ + 1:
			var d := (way_[mini(i + 1, last_)] - way_[maxi(i - 1, 0)]).normalized()
			if i: gone += way_[i - 1].distance_to(way_[i])
			var u := gone / maxf(long, 0.001)
			for s in 2:
				p.append(way_[i])
				n.append(d)
				c.append_array([s * 2.0 - 1.0, lerpf(w0, w1, u), lerpf(u0, u1, u), kind + deep * 2.0 + 0.5])
			if i:
				var k := b + i * 2
				ix.append_array([k - 2, k - 1, k, k - 1, k + 1, k])

	func into(m: ArrayMesh) -> void:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = p
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_CUSTOM0] = c
		a[Mesh.ARRAY_INDEX] = ix
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)

# ---- where it strikes ----

func _struck(at: Vector3, k: float) -> void:
	Bits.burst("spark", at + Vector3(0, 0.25, 0), int(26 * k) + 6, 0.35, 1.7)
	Bits.burst("clod", at + Vector3(0, 0.1, 0), int(16 * k) + 4, 0.4, 1.3)
	Bits.burst("dust", at + Vector3(0, 0.1, 0), int(12 * k) + 3, 0.8)
	Dust.puff(at + Vector3(0, 0.05, 0), Vector3(0, 1.4, 0), 1.6 * k + 0.5)
	if Land.height(at.x, at.z) > 0.1: burn(at, 0.7 + 0.9 * k)

## The turf burnt round a place: black, with thin fingers out from it, that smoulders and smokes for a while.
static func burn(at: Vector3, size: float) -> void:
	if it == null: return
	while _burns.size() >= MOST:
		_burns[0].m.queue_free()
		if _burns[0].smoke: _burns[0].smoke.queue_free()
		_burns.pop_front()
	var b := Burn.new()
	b.m = MeshInstance3D.new()
	b.m.mesh = _on_ground(at, size * 2.4)
	b.m.material_override = _burn_mat
	b.m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.m.position = at
	it.add_child(b.m)
	b.m.set_instance_shader_parameter("own", randf() * 40.0)
	b.smoke = MeshInstance3D.new()
	b.smoke.mesh = _smoke()
	b.smoke.material_override = _smoke_mat
	b.smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.smoke.custom_aabb = AABB(Vector3(-5, -1, -5), Vector3(10, 9, 10))
	b.smoke.position = at
	it.add_child(b.smoke)
	b.smoke.set_instance_shader_parameter("much", clampf(size, 0.5, 1.5))
	_burns.append(b)

static func _smoke() -> ArrayMesh:
	if _smoke_mesh == null:
		var own: Array[Color] = []
		var r := RandomNumberGenerator.new()
		r.seed = 11
		for i in 14: own.append(Color((i + r.randf() * 0.6) / 14.0, r.randf(), r.randf(), r.randf()))
		_smoke_mesh = Flame.cards(own, -1.0, 1.0, -1.0, 1.0)
	return _smoke_mesh

## A round piece of the ground's own face, for what is drawn on it. UV: from the middle, -1 to 1.
static func _on_ground(at: Vector3, r: float, up := 0.03) -> ArrayMesh:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	const N := 14
	for j in N + 1:
		for i in N + 1:
			var u := Vector2(i, j) / N * 2.0 - Vector2.ONE
			var q := u * r
			p.append(Vector3(q.x, Land.height(at.x + q.x, at.z + q.y) - at.y + up, q.y))
			uv.append(u)
			if i < N and j < N:
				var k := j * (N + 1) + i
				ix.append_array([k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
