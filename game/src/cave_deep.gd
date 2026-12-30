class_name CaveDeep
extends RefCounted
## The deep of the old cave: the rope bridge over the abyss, the black water at the bottom of it, and what draws back before his light.
## The bridge is old and holds, always: it gives and sways under him, and its ropes keep him on it unless he leaps over them. He who goes over the edge is not killed for it (mine; Robin: reward, don't
## punish): he falls into black water, the torch goes out, and the water plays faintly on the pale rock over the shore from which a way winds up to where he came from.
## Something is in there with him (mine, for Robin to judge): two eyes higher than a man's, far off, that give the light of his torch back. They draw away when he comes, and never do him harm.

const TONE := {"board": ["#6b5a45", "#5c4c3a", "#77674f", "#54463a"], "rope": "#7d6b4c", "post": "#4f4032"}
const GIVES := 13.0                       ## nearer than this they draw back
const LOOKS := 5.0                        ## and after so many seconds at the most

var plain := {}
var bridge: ShaderMaterial
var water: ShaderMaterial
var eyes: Array[MeshInstance3D] = []
var _eye: ShaderMaterial
var _phase := 0.0
var _swing := 0.012
var _load := 0.0
var _creak := 0.0
var _seen := {}                           ## which of them he has met since he came in
var _now := {}                            ## the one that looks at him: {q, t, goes}
var _still := 0.0
var _next := 8.0                          ## until the next sound far in
var _rnd := RandomNumberGenerator.new()

func make(room: Node3D, what: Dictionary) -> void:
	plain = what
	_rnd.seed = 41
	if not what.bridge.is_empty(): _span(room)      # the north's has none
	_water(room)
	_eyes(room)

# ---------------------------------------------------------------- the bridge

func _y(x: float) -> float:
	var B: Dictionary = plain.bridge
	return Cave.deck(Cave.AT.x + clampf(x, B.x0 + 0.001, B.x1 - 0.001), Cave.AT.z + B.z) - Cave.AT.y

var _V := PackedVector3Array()
var _C := PackedByteArray()
var _I := PackedInt32Array()

## A board, lying across: its middle, how long, broad and thick it is, how it is turned.
func _board(at: Vector3, size: Vector3, turn: Basis, tone: Color) -> void:
	var b := _V.size()
	for k in 24:
		var f := k / 4
		var a := f / 2
		var s := -1.0 if f % 2 else 1.0
		var u := -1.0 if k % 4 in [0, 3] else 1.0
		var v := -1.0 if k % 4 < 2 else 1.0
		var p := Vector3.ZERO
		p[a] = s
		p[(a + 1) % 3] = u * s
		p[(a + 2) % 3] = v
		_V.append(at + turn * (p * size * 0.5))
		_tone(tone, 0.0)
	for f in 6:
		var q := b + f * 4
		_I.append_array([q, q + 2, q + 1, q, q + 3, q + 2])

func _tone(c: Color, up: float) -> void:
	_C.append_array([c.r8, c.g8, c.b8, int(clampf(up, 0.0, 1.0) * 255.0)])

## A rope or a post through a row of points.
func _rope(L: Array, thick: float, tone: Color, up: float, thin := 1.0) -> void:
	const N := 6
	var b := _V.size()
	for i in L.size():
		var along: Vector3 = (L[mini(i + 1, L.size() - 1)] - L[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
		var over := side.cross(along)
		var r := thick * lerpf(1.0, thin, float(i) / maxi(1, L.size() - 1))
		for k in N:
			var a := TAU * k / N
			_V.append(L[i] + (side * cos(a) + over * sin(a)) * r)
			var e := 0.86 + 0.14 * sin(i * 2.1 + k * 1.9)
			_tone(Color(tone.r * e, tone.g * e, tone.b * e), up)
	for i in L.size() - 1:
		for k in N:
			var c := b + i * N + k
			var d := b + i * N + (k + 1) % N
			_I.append_array([c, d, c + N, d, d + N, c + N])

func _span(room: Node3D) -> void:
	var B: Dictionary = plain.bridge
	var x0: float = B.x0
	var x1: float = B.x1
	var z0: float = B.z
	var rope := Color(TONE.rope)
	# the boards: none like the next, here and there one gone, never two together
	var x := x0 + 0.12
	var was := false
	while x < x1 - 0.1:
		var wide := 0.19 + 0.09 * _rnd.randf()
		var gone := not was and x > x0 + 2.0 and x < x1 - 2.0 and _rnd.randf() < 0.13
		was = gone
		if not gone:
			var long: float = B.w * 2.0 + 0.10 + 0.22 * _rnd.randf()
			var slope := (_y(x + 0.2) - _y(x - 0.2)) / 0.4
			var turn := Basis(Vector3.UP, (_rnd.randf() - 0.5) * 0.10) * Basis(Vector3(0, 0, 1), atan(slope) + (_rnd.randf() - 0.5) * 0.05) * Basis(Vector3.RIGHT, (_rnd.randf() - 0.5) * 0.04)
			_board(Vector3(x + wide / 2.0, _y(x + wide / 2.0) - 0.025, z0 + (_rnd.randf() - 0.5) * 0.10), Vector3(wide, 0.045, long), turn, Color(TONE.board[_rnd.randi() % 4]).darkened(_rnd.randf() * 0.18))
		x += wide + 0.035 + 0.03 * _rnd.randf()
	var posts := [x0 - 0.35, x1 + 0.35]
	for side: float in [-1.0, 1.0]:
		var z: float = z0 + side * (B.w + 0.04)
		var foot := []
		var hand := []
		for i in 41:
			var t := i / 40.0
			var a := lerpf(posts[0], posts[1], t)
			foot.append(Vector3(a, _y(a) - 0.075, z - side * 0.10))
			hand.append(Vector3(a, lerpf(_y(x0), _y(x1), t) + 1.22 - (B.sag + 0.22) * 4.0 * t * (1.0 - t), z + side * (0.16 + 0.05 * sin(t * PI))))
		_rope(foot, 0.032, rope, 0.0)
		_rope(hand, 0.026, rope, 1.0)
		for i in range(2, 39, 2):       # what holds the boards up to the hand ropes
			var j := i + _rnd.randi() % 2
			_rope([hand[i], hand[i].lerp(foot[j], 0.5) + Vector3(0, 0, side * 0.03), foot[j]], 0.013, rope.darkened(0.12), 0.5)
			_rope([hand[i] + Vector3(-0.035, 0, 0), hand[i] + Vector3(0.035, 0, 0)], 0.040, rope.lightened(0.06), 1.0)
		for end: float in posts:         # the posts it hangs on, wedged with stones, and an end of rope round each
			var g: float = Cave.stands(Cave.AT.x + end, Cave.AT.z + z) - Cave.AT.y
			var out: float = signf(end - (x0 + x1) / 2.0)
			var top := Vector3(end + out * 0.16, g + 1.45, z + side * 0.20)
			_rope([Vector3(end, g - 0.5, z + side * 0.16), Vector3(end + out * 0.07, g + 0.6, z + side * 0.18), top], 0.095, Color(TONE.post), 0.0, 0.78)
			for k in 4: _rope([top + Vector3(-0.10, -0.24 + k * 0.045, 0), top + Vector3(0, -0.24 + k * 0.045, 0.10), top + Vector3(0.10, -0.22 + k * 0.045, 0), top + Vector3(0, -0.22 + k * 0.045, -0.10), top + Vector3(-0.10, -0.20 + k * 0.045, 0)], 0.022, rope, 0.0)
			_rope([top + Vector3(0, -0.15, 0), Vector3(end + out * 1.0, g + 0.5, z + side * 0.34), Vector3(end + out * 1.75, g - 0.1, z + side * 0.42)], 0.024, rope, 0.0)
	bridge = ShaderMaterial.new()
	bridge.shader = load("res://shaders/cave_bridge.gdshader")
	bridge.set_shader_parameter("ends", Vector2(x0, x1))
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = _V
	A[Mesh.ARRAY_NORMAL] = _normals()
	A[Mesh.ARRAY_CUSTOM0] = _C
	A[Mesh.ARRAY_INDEX] = _I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = bridge
	mi.extra_cull_margin = 1.0
	room.add_child(mi)

func _normals() -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(_V.size())
	for t in range(0, _I.size(), 3):
		var c := (_V[_I[t + 2]] - _V[_I[t]]).cross(_V[_I[t + 1]] - _V[_I[t]])
		for k in 3: n[_I[t + k]] += c
	for i in n.size(): n[i] = n[i].normalized()
	return n

func _sway(dt: float, h: Hero) -> void:
	var on := Cave.on_bridge(h.p)
	_load = Hero.toward(_load, 1.0 if on else 0.0, 7.0, dt)
	_swing = Hero.toward(_swing, 0.012 + (0.030 * minf(1.0, h.speed / 3.0) if on else 0.0), 0.9, dt)
	_phase = fmod(_phase + dt * 1.9, TAU * 100.0)
	bridge.set_shader_parameter("go", Vector4(h.p.x - Cave.AT.x, _load, _phase, _swing))
	if not on or h.speed < 0.4: return
	_creak -= dt * h.speed
	if _creak < 0.0:
		_creak = 2.2 + _rnd.randf() * 3.2
		Snd.at("creak", h.p + Vector3(_rnd.randf_range(-3, 3), 0, 0), 0.55, 0.85 + _rnd.randf() * 0.4)

# ---------------------------------------------------------------- the black water

func _water(room: Node3D) -> void:
	var W: Dictionary = plain.water
	var q := PlaneMesh.new()
	q.size = Vector2(30, W.z1 - W.z0 + 6.0)
	water = ShaderMaterial.new()
	water.shader = load("res://shaders/cave_black.gdshader")
	water.set_shader_parameter("open", Cave.open(2))
	if Waters.at_home(): water.set_shader_parameter("ashore", Cave.ashore())
	water.set_shader_parameter("at", Vector2(Cave.AT.x + plain.fall.x, Cave.AT.z + plain.fall.z + 1.6))
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = water
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(W.x, W.y, (W.z0 + W.z1) / 2.0)
	room.add_child(mi)

# ---------------------------------------------------------------- what draws back

func _eyes(room: Node3D) -> void:
	_eye = ShaderMaterial.new()
	_eye.shader = load("res://shaders/cave_eyes.gdshader")
	_eye.render_priority = 6
	var q := QuadMesh.new()
	q.size = Vector2(0.19, 0.19)
	for i in 2:
		var m := MeshInstance3D.new()
		m.mesh = q
		m.material_override = _eye
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		room.add_child(m)
		eyes.append(m)

func _watch(dt: float, h: Hero) -> void:
	if _now.is_empty():
		_still -= dt
		if _still > 0.0 or not h.torch_on: return
		for i in plain.watch.size():
			var q: Dictionary = plain.watch[i]
			if _seen.has(i) or Vector2(h.p.x - Cave.AT.x - q.from[0], h.p.z - Cave.AT.z - q.from[1]).length() > q.from[2]: continue
			var at := _place(q.at, q.up)
			if not _in_sight(at): continue
			_seen[i] = true
			_now = {"q": q, "t": 0.0, "goes": -1.0, "at": at, "blink": 1.2 + _rnd.randf()}
			return
		return
	var q: Dictionary = _now.q
	_now.t += dt
	var at: Vector3 = _now.at
	if _now.goes < 0.0:
		if _now.t > LOOKS or at.distance_to(h.p) < GIVES or _now.t > 1.6 and not h.torch_on:
			_now.goes = 0.0
			Snd.at("rock", at, 0.5, 0.5)
	else:
		_now.goes += dt
		var u: float = _now.goes / 1.5
		at = at.lerp(_place(q.to, q.up - 0.5), minf(1.0, u * u * 0.6)) + Vector3(0, 0.10 * sin(_now.goes * 7.0), 0)
		for k in 4:       # heavy feet, going off
			if _now.goes - dt < 0.35 + k * 0.62 and _now.goes >= 0.35 + k * 0.62: Snd.at("step_gravel", _place(q.at, 0.0).lerp(_place(q.to, 0.0), k / 3.0), 1.5 - k * 0.25, 0.42)
		if _now.goes > 3.0:
			_now = {}
			_still = 6.0
			for m in eyes: m.visible = false
			return
	_now.blink -= dt
	if _now.blink < -0.16: _now.blink = 1.0 + _rnd.randf() * 2.2
	var turned := smoothstep(0.25, 0.9, _now.goes)        # it turns its head away: one eye after the other is gone
	var cam: Camera3D = Main.it.cam
	var right := cam.global_basis.x
	var far := clampf(at.distance_to(cam.global_position) / 14.0, 1.0, 3.2)     # far off they would be a point of the picture and no more
	for i in 2:
		var side := -0.5 if i == 0 else 0.5
		eyes[i].visible = turned < (0.95 if i == 0 else 0.45)
		eyes[i].global_position = at + right * side * 0.42 * sqrt(far) * (1.0 - 0.7 * turned)
		eyes[i].scale = Vector3.ONE * far
	_eye.set_shader_parameter("lit", smoothstep(0.0, 0.8, _now.t) * (1.0 - turned) * (0.55 if h.torch_on else 0.0))
	_eye.set_shader_parameter("shut", sin(PI * minf(1.0, -_now.blink / 0.16)) if _now.blink < 0.0 else 0.0)

func _place(q: Array, up: float) -> Vector3:
	var x: float = Cave.AT.x + q[0]
	var z: float = Cave.AT.z + q[1]
	return Vector3(x, Cave.stands(x, z) + up, z)

## In the picture, with no rock between.
func _in_sight(at: Vector3) -> bool:
	var cam: Camera3D = Main.it.cam
	var to := at - cam.global_position
	var far := to.length()
	to /= far
	if to.dot(-cam.global_basis.z) < 0.80: return false
	var t := 1.0
	while t < far - 0.8:
		var p := cam.global_position + to * t
		if Cave.rock(p.x, p.y, p.z): return false
		t += 0.4
	return true

# ---------------------------------------------------------------- each frame

## Now and then a stone goes somewhere far in, and the rock says it after.
func _far_off(dt: float, p: Vector3) -> void:
	_next -= dt
	if _next > 0.0: return
	_next = 11.0 + _rnd.randf() * 17.0
	var a := _rnd.randf() * TAU
	var at := p + Vector3(sin(a) * 26.0, 4.0, cos(a) * 26.0)
	var rate := 0.42 + _rnd.randf() * 0.22
	Snd.at("stone", at, 0.9, rate)
	Snd.echo("stone", at, 0.45, 0.42, 3)

func tick(dt: float, h: Hero, torch: Vector4) -> void:
	_far_off(dt, h.p)
	if bridge: _sway(dt, h)
	_watch(dt, h)
	water.set_shader_parameter("torch", torch)

func quiet() -> void:
	_now = {}
	_seen = {}
	for m in eyes: m.visible = false
