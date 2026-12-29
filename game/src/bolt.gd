class_name Bolt
extends Node3D
## Lightning (Robin, 2026-12-29: "The lightning looked horrible"). One stroke of it, from a place in the sky to a place on the ground:
##
##   Bolt.strike(from, to, strength)          strength 1: the great one of the rite; 0.4: a small one, or one further off
##   Bolt.down(x, z, strength)                the same out of the clouds over a place
##   Bolt.onto(to, strength, how)             into the top of something that stands there; how.from: out of a certain place in the sky
##   Bolt.far(yaw)                            one far off over the sea or the hills; Bolt.sheet(yaw, strength) only lights the clouds from within
##
## Its shape is made as it is SEEN, not as it lies in the world: a drawing with a height of one, from the cloud (1) to the ground (0), and the card hangs that drawing up between the two places as they stand to the eye when
## it comes (shaders/bolt.gdshader). A real one near by is mostly over one's head, and what is over one's head is a knot. In the drawing every step goes down, the way wanders in five sizes on top of each other, and a fork
## leaves at 20 to 40 degrees, goes on down and out, never back and never over another, and dies out thin.
## A faint leader feels its way down first (a tenth of a second); then the first stroke, the strongest thing in the picture for a tenth of a second; then two or three weaker ones in the same way, without its forks; then it
## cools, and for a moment all is darker than before, while the eye recovers. It is the land's light for as long as it stands, with hard shadows (weather.gd turns the sun's lamp to come from it), and between the strokes the
## light never goes all the way down: one flash with a flicker in it and not four, never brighter than a bright day (no white picture that hurts).
## Where it strikes sparks fly out in arcs and lie glowing, the turf is burnt and smoulders for a while. The thunder comes when it should: 343 metres a second.
## how: {wide: 0.3} so thick against the usual (one close to the eye); {say: false} no sound; {burn: false} nothing on the ground but the sparks; {seed: n} always the same shape.

const LEAD := 0.11               ## seconds the leader takes
const FIRST := 0.085             ## and the first stroke stands at its full light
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
static var _spark_mat: ShaderMaterial
static var _spark_mesh: ArrayMesh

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
	var sparks: MeshInstance3D = null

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
		_spark_mat = ShaderMaterial.new()
		_spark_mat.shader = load("res://shaders/bolt_sparks.gdshader")
		_spark_mat.render_priority = 7
	it._begin()

## Each kind is drawn once as the game begins, with nothing of it to be seen: the card's own work for a new kind of thing took a tenth of a second in the middle of the first stroke otherwise.
var _first: Array[MeshInstance3D] = []
var _seen := 0
func _begin() -> void:
	var r := RandomNumberGenerator.new()
	var one := _laid(_drawing(r, 0.3))
	for q: Array in [[one, _mat], [one, _far_mat], [_sparks(), _spark_mat], [_on_ground(Vector3(0, -50, 0), 1.0), _burn_mat], [_smoke(), _smoke_mat]]:
		var m := MeshInstance3D.new()
		m.mesh = q[0]
		m.material_override = q[1]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
		m.set_instance_shader_parameter("t", 99.0)
		m.set_instance_shader_parameter("st", Vector4(0, 0, 1, 0))
		m.set_instance_shader_parameter("age", 1e4)
		add_child(m)
		_first.append(m)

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
	s.m.mesh = _laid(_drawing(r, s.k) if how.has("seed") else _spare_one(s.k))
	s.m.material_override = _mat if s.near else _far_mat
	s.m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.m.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	s.m.position = to
	# where the drawing hangs: from the place it strikes, up the picture toward the place in the sky, as he sees them now
	var eye := it._eye()
	var a := to - eye
	var b := from - eye
	var far := maxf(a.length(), 0.5)
	var low := asin(clampf(a.y / far, -1.0, 1.0))
	var tall := clampf(asin(clampf(b.y / maxf(b.length(), 0.5), -1.0, 1.0)) - low, 0.36, 1.10)
	var lean := clampf(angle_difference(atan2(a.x, a.z), atan2(b.x, b.z)), -0.42 * tall, 0.42 * tall)      # it leans to where it comes from, but never lies over
	var yaw := atan2(a.x, a.z) + lean
	var dir := Vector3(sin(yaw) * cos(low + tall), sin(low + tall), cos(yaw) * cos(low + tall))
	b = dir * (far * 1.5 + 6.0)
	s.m.set_instance_shader_parameter("st", Vector4(0, 0, 1, 0))
	s.m.set_instance_shader_parameter("head", eye + b - to)
	s.m.set_instance_shader_parameter("eye", eye - to)
	s.m.set_instance_shader_parameter("wide", (0.05 + 0.05 * s.k if s.near else far * 0.0011 * (0.5 + s.k)) * float(how.get("wide", 1.0)))
	it.add_child(s.m)
	s.beats.append([LEAD, 1.0])
	var t := LEAD + FIRST + r.randf_range(0.075, 0.10)
	for i in r.randi_range(2, 3) if s.k > 0.3 else 1:
		s.beats.append([t, r.randf_range(0.50, 0.66) - 0.08 * i])
		t += r.randf_range(0.10, 0.15)
	s.end = t - 0.03
	s.wait = far / SOUND + LEAD
	s.said = not how.get("say", true)
	if s.near:
		s.lamp = Lights.source(to + Vector3(0, 1.6, 0), 0.0, 20.0, COLD, 1.0)
		s.lamp.under = false
		s.sparks = MeshInstance3D.new()
		s.sparks.mesh = _sparks()
		s.sparks.material_override = _spark_mat
		s.sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.sparks.custom_aabb = AABB(Vector3(-14, -10, -14), Vector3(28, 24, 28))
		s.sparks.position = to
		s.sparks.rotation.y = r.randf() * TAU
		s.sparks.visible = false
		s.sparks.set_instance_shader_parameter("low", minf(0.0, Land.height(to.x, to.z) - to.y) + 0.03)
		s.sparks.set_instance_shader_parameter("big", 0.55 + 0.45 * s.k)
		it.add_child(s.sparks)
	last = {"at": to, "k": s.k, "from": dir}
	_all.append(s)
	if s.near and how.get("burn", true): Play.later(LEAD, it._struck.bind(to, s.k))

## Out of the clouds, down to a place.
static func down(x: float, z: float, strength := 1.0, how := {}) -> void:
	onto(Vector3(x, maxf(0.0, Land.height(x, z)), z), strength, how)

## Into something that stands there: the top of a tree, a stone.
static func onto(to: Vector3, strength := 1.0, how := {}) -> void:
	var a := randf() * TAU
	var lean := randf_range(14.0, 46.0)
	strike(how.get("from", to + Vector3(sin(a) * lean, HIGH, cos(a) * lean)), to, strength, how)

## Over the sea or the hills, so far off that the thunder comes after some seconds.
static func far(yaw: float, metres := 0.0, strength := 0.8) -> void:
	if it == null: return
	var d := metres if metres > 0.0 else randf_range(480.0, 1500.0)
	var e := it._eye()
	var to := Vector3(e.x + sin(yaw) * d, -4.0, e.z + cos(yaw) * d)
	var side := randf_range(-90.0, 90.0)
	strike(Vector3(to.x + cos(yaw) * side, DECK * randf_range(1.25, 1.6), to.z - sin(yaw) * side), to, strength, {"far": true, "burn": false, "flash": 1.0 * clampf(900.0 / d, 0.5, 1.0) * strength})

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
	if s.sparks and is_instance_valid(s.sparks): s.sparks.queue_free()
	if s.lamp: Lights.drop(s.lamp)
	s.lamp = null
	_all.erase(s)

## How bright a flash is at a moment of its life: the first stroke stands a tenth of a second at its full light, the others leap up and fall off; until the last is over there is always something left of it.
static func _bright(s: Stroke) -> float:
	var b := 0.0
	for i in s.beats.size():
		var q: Array = s.beats[i]
		if s.t >= q[0]: b = maxf(b, q[1] * exp(-maxf(0.0, s.t - q[0] - (FIRST if i == 0 else 0.03)) / 0.05))
	if s.t >= s.beats[0][0] and s.t < s.end: b = maxf(b, 0.26)
	elif s.t >= s.end: b = maxf(b, 0.26 * exp(-(s.t - s.end) / 0.05))
	return b if b > 0.012 else 0.0

## Moves them all on; gives back how bright the land is lit. Called by weather.gd, before the light of the hour is laid.
static func tick(dt: float) -> float:
	light = 0.0
	if it:
		_stock()
		if it._first:
			it._seen += 1
			if it._seen > 60:
				for q in it._first: q.queue_free()
				it._first = []
	var after := 0.0
	for s: Stroke in _all.duplicate():
		s.t += dt
		if s.t > s.wait and not s.said:
			s.said = true
			_thunder(s)
		if s.t > maxf(s.wait, s.end + 1.9):
			_drop(s)
			continue
		var b := _bright(s)
		if b * s.flash > light:
			light = b * s.flash
			var e := s.at - it._eye()
			way = Vector2(e.x, e.z).normalized() if Vector2(e.x, e.z).length() > 0.4 else way
		if s.lamp:
			s.lamp.e = 15.0 * s.k * b
			if s.t > s.end + 0.4:
				Lights.drop(s.lamp)
				s.lamp = null
		if s.m == null: continue
		if s.sparks:
			s.sparks.visible = s.t >= LEAD
			s.sparks.set_instance_shader_parameter("t", s.t - LEAD)
		var i := 0
		for q: Array in s.beats: if s.t >= q[0]: i += 1
		var cool := clampf((s.t - s.end) / 0.6, 0.0, 1.0)
		s.m.visible = cool < 1.0
		s.m.set_instance_shader_parameter("st", Vector4(clampf(s.t / LEAD, 0.0, 1.0), b if i else 0.0, float(i), cool))
		if s.near and s.t > s.end: after = maxf(after, s.k * exp(-maxf(0.0, s.t - s.end - 0.22) / 0.40) * smoothstep(0.0, 0.10, s.t - s.end))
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

# ---- its shape: a drawing of one, M steps from the cloud down to the ground ----

const M := 300
const WANDER := [[0.40, 0.20], [0.16, 0.28], [0.062, 0.36], [0.024, 0.44], [0.010, 0.42]]      ## the sizes it wanders in: how long a stretch goes one way (1 is the whole height), and how far to the side for each step down
const STEEP := 1.15              ## and never more than so far: 49 degrees from straight down

## One line of it: the trunk, a fork, or a twig of a fork.
class Way:
	var i0 := 0                  ## the step it leaves at
	var s := PackedFloat32Array()      ## how far to the side, step by step
	var w := 1.0                 ## how thick against the trunk, where it leaves
	var deep := 0
	var of := -1                 ## the one it left

static func _soft(x: float) -> float: return x / pow(1.0 + pow(absf(x / STEEP), 3.0), 1.0 / 3.0)

static func _wander(r: RandomNumberGenerator, n: int, k: float) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	o.resize(n)
	for q: Array in WANDER:
		var i := 0
		var was := 0.0
		while i < n:
			var l := maxi(1, int(M * q[0] * r.randf_range(0.35, 1.65)))
			var v := r.randfn(0.0, q[1] * k)
			if was * v > 0.0 and r.randf() < 0.55: v = -v      # it swings to and fro more than it goes on one way
			for j in range(i, mini(n, i + l)): o[j] += v
			was = v
			i += l
	return o

static func _ways(r: RandomNumberGenerator, k: float) -> Array[Way]:
	var all: Array[Way] = []
	var sl := _wander(r, M, 1.0)
	var calm := []
	for i in 8: calm.append(r.randf_range(0.6, 1.25))      # some stretches of it are straighter than others
	var mean := 0.0
	for i in M:
		var u := i * 7.0 / M
		sl[i] *= lerpf(calm[int(u)], calm[int(u) + 1], fmod(u, 1.0))
		mean += sl[i] / M
	var trunk := Way.new()
	trunk.s.append(0.0)
	for i in M: trunk.s.append(trunk.s[-1] + _soft(sl[i] - mean) / M)
	var off := trunk.s[M]
	for i in M + 1: trunk.s[i] -= off * i / M
	all.append(trunk)
	var side := 1.0 if r.randf() < 0.5 else -1.0
	var great := roundi(2.0 + 2.5 * k)
	for i in great:
		var u := (i + r.randf()) / great * 0.62 + 0.05
		_fork(r, all, 0, int(u * M), side, (1.0 - u) * r.randf_range(0.22, 0.78), r.randf_range(0.28, 0.58), 1)
		if r.randf() < 0.75: side = -side
	for i in roundi(5.0 + 9.0 * k): _fork(r, all, 0, int(r.randf_range(0.04, 0.90) * M), 1.0 if r.randf() < 0.5 else -1.0, r.randf_range(0.03, 0.12), r.randf_range(0.13, 0.25), 2)
	return all

static func _fork(r: RandomNumberGenerator, all: Array[Way], of: int, at: int, side: float, long: float, w: float, deep: int) -> void:
	var from := all[of]
	var n := mini(int(long * M), M - at - 10)
	if n < 5: return
	var out := side * tan(deg_to_rad(r.randf_range(20.0, 42.0)))
	var ends := r.randf_range(0.25, 0.70)
	var sl := _wander(r, n, 1.05)
	var f := Way.new()
	f.i0 = at
	f.w = w
	f.deep = deep
	f.of = of
	f.s.append(from.s[at - from.i0])
	var gap := 0.0
	var sides := {}
	for a in range(1, n + 1):
		var u := float(a) / n
		var x := f.s[-1] + _soft(out * (lerpf(1.25, 0.9, u * 4.0) if u < 0.25 else lerpf(0.9, ends, (u - 0.25) / 0.75)) + sl[a - 1]) / M
		var y := at + a
		if y - from.i0 < from.s.size():      # never nearer again to the one it left
			var px := from.s[y - from.i0]
			gap = maxf(gap + 0.10 / M, side * (x - px))
			x = px + side * gap
		var meets := false
		for j in all.size():      # and it ends before it comes to another
			if j == of: continue
			var m := y - all[j].i0
			if m < 0 or m >= all[j].s.size(): continue
			var d := x - all[j].s[m]
			if not sides.has(j): sides[j] = signf(d)
			if d * sides[j] < 0.006 and (all[j].of != of or m > 6): meets = true
		if meets: break
		f.s.append(x)
	if f.s.size() < 6: return
	all.append(f)
	n = f.s.size() - 1
	if deep >= 3 or n <= 14: return
	var me := all.size() - 1
	for i in r.randi_range(1, 3) if deep == 1 and n > 30 else r.randi_range(0, 1):
		var v := r.randf_range(0.15, 0.8)
		_fork(r, all, me, at + int(v * n), side if r.randf() < 0.62 else -side, float(n) / M * (1.0 - v) * r.randf_range(0.35, 0.85), w * pow(1.0 - v, 0.6) * 0.6, deep + 1)

## The drawing as the card takes it. VERTEX: how far to the side and how high (0 to 1). CUSTOM0: which side of the line, how wide, what it is (0 the core, 1 the light close round it, 2 the light in the air, 3 the cloud it
## comes out of, 4 where it strikes; and 8 for each fork it is out from the trunk), how bright.
class Drawing:
	var k := 1.0
	var p := PackedVector3Array()
	var c := PackedFloat32Array()
	var ix := PackedInt32Array()

	func band(q: Way, every: int, blur: int, w0: float, w1: float, kind: float, b0: float, b1: float) -> void:
		var last_ := q.s.size() - 1
		var first := true
		var i := 0
		while true:
			var u := float(i) / last_
			var x := 0.0
			var many := 0
			for j in range(maxi(0, i - blur), mini(last_, i + blur) + 1):
				x += q.s[j]
				many += 1
			x /= many
			var slope := 0.0 if blur else (q.s[mini(i + 1, last_)] - q.s[maxi(i - 1, 0)]) * M / maxf(1.0, mini(i + 1, last_) - maxi(i - 1, 0))
			var w := (lerpf(w0, w1, u) if w1 > 0.0 else w0 * pow(1.0 - u, 0.7)) * sqrt(1.0 + slope * slope)
			for side: float in [-1.0, 1.0]:
				p.append(Vector3(x, 1.0 - float(q.i0 + i) / M, 0.0))
				c.append_array([side, w, kind + q.deep * 8.0 + 0.5, lerpf(b0, b1, u) * (clampf(u * 7.0, 0.0, 1.0) if q.deep and blur else 1.0)])
			if not first:
				var n := p.size() - 4
				ix.append_array([n, n + 1, n + 2, n + 1, n + 3, n + 2])
			first = false
			if i >= last_: return
			i = mini(last_, i + every)

	func patch(y: float, kind: float) -> void:
		var n := p.size()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			p.append(Vector3(0, y, 0))
			c.append_array([q.x, q.y, kind + 0.5, 1.0])
		ix.append_array([n, n + 1, n + 2, n + 1, n + 3, n + 2])

static func _drawing(r: RandomNumberGenerator, k: float) -> Drawing:
	var o := Drawing.new()
	o.k = k
	o.patch(1.0, 3.0)
	o.patch(0.0, 4.0)
	for q in _ways(r, k):
		var thin := q.deep > 0
		var b := clampf(0.40 + q.w, 0.0, 1.0) if thin else 1.0
		if not thin: o.band(q, 10, 14, 1.0, 1.0, 2.0, 1.0, 1.0)
		if not thin or q.w > 0.2 and q.s.size() > 24: o.band(q, 3, 3, q.w, 0.0 if thin else 1.0, 1.0, b, b * 0.2 if thin else 1.0)
		o.band(q, 1, 0, q.w, 0.0 if thin else 1.0, 0.0, b, b * 0.45 if thin else 1.0)
	return o

static func _laid(q: Drawing) -> ArrayMesh:
	var m := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = q.p
	a[Mesh.ARRAY_CUSTOM0] = q.c
	a[Mesh.ARRAY_INDEX] = q.ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m

## They are drawn on another thread before they are wanted (some milliseconds of a frame otherwise): two great ones and two small ones lie ready.
static var _spares: Array = []
static var _job := -1
static var _lock := Mutex.new()

static func _spare_one(k: float) -> Drawing:
	_lock.lock()
	var got: Drawing = null
	for q: Drawing in _spares: if got == null or absf(q.k - k) < absf(got.k - k): got = q
	_spares.erase(got)
	_lock.unlock()
	if got: return got
	var r := RandomNumberGenerator.new()
	r.randomize()
	return _drawing(r, k)

static func _stock() -> void:
	if _job >= 0:
		if not WorkerThreadPool.is_task_completed(_job): return
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1
	for k: float in [1.0, 0.5]:
		if _spares.filter(func(q: Drawing) -> bool: return q.k == k).size() < 2:
			var seed_ := randi()
			_job = WorkerThreadPool.add_task(func() -> void:
				var r := RandomNumberGenerator.new()
				r.seed = seed_
				var q := _drawing(r, k)
				_lock.lock()
				_spares.append(q)
				_lock.unlock())
			return

func _exit_tree() -> void:
	if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1

## What flies out where it strikes: each a streak that arcs, falls, and lies glowing a moment (shaders/bolt_sparks.gdshader). VERTEX: which way and how fast; CUSTOM0: which side, head or tail, its luck, how thick.
static func _sparks() -> ArrayMesh:
	if _spark_mesh: return _spark_mesh
	var r := RandomNumberGenerator.new()
	r.seed = 4
	var v := PackedVector3Array()
	var c := PackedFloat32Array()
	var ix := PackedInt32Array()
	for i in 84:
		var a := r.randf() * TAU
		var up := r.randf_range(-0.15, 1.0)
		var fast := lerpf(2.2, 9.5, pow(r.randf(), 1.6))
		var d := Vector3(cos(a), up * 1.3, sin(a)).normalized() * fast
		var luck := r.randf()
		var thick := r.randf_range(0.5, 1.3)
		var n := v.size()
		for e in 2: for side: float in [-1.0, 1.0]:
			v.append(d)
			c.append_array([side, float(e), luck, thick])
		ix.append_array([n, n + 1, n + 2, n + 1, n + 3, n + 2])
	_spark_mesh = ArrayMesh.new()
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = v
	o[Mesh.ARRAY_CUSTOM0] = c
	o[Mesh.ARRAY_INDEX] = ix
	_spark_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return _spark_mesh

# ---- where it strikes ----

func _struck(at: Vector3, k: float) -> void:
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
