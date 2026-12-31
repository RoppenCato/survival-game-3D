class_name Fisher
extends RefCounted
## Somebody else who fishes: Gamli on his bench (src/gamli.gd), one at a jetty or on the rocks (src/folk.gd and whoever has people). The same body, rod, float and line as the hero's (src/angler.gd, src/fish_shape.gd), at an
## old man's pace: he casts, waits long, now and then something noses, bites, and he lifts a small one, looks at it and lays it down.
##   var f := Fisher.new(fig, place)      place: what Shoals.stands_at gave: {to: where on the water, sits, edge}; up: he sits on a bench so high
##   f.tick(dt, o)                        each time he is drawn, before Man.worker(q, dt, h, o): it says in `o` how his body is. A long dt does no harm
##   f.stop()                             he puts the rod away: before he goes, or is no more
##   f.leaves = true                      he gets up from his bench first; f.in_ is then nought and he can be sent on his way
## It costs next to nothing where he is not seen: his line is laid only within SEEN metres.

const SEEN := 45.0
const WAITS := [16.0, 46.0]
const AT := 24               ## points of his line
const KINDS := ["perch", "herring", "perch", "whitefish"]

var fig: Fig
var place := {}
var in_ := 0.0               ## 0 to 1: he has come to his bench from behind it (place.shift) and sat down
var leaves := false
var quiet := false           ## he only waits, and brings nothing up: somebody is learning beside him
var st := "rest"             ## rest, wind, cast, fly, wait, bite, play, up
var t := 0.0
var till := 1.5
var _clock := randf() * 50.0
var _rod: Node3D
var _mat: ShaderMaterial
var _bob: MeshInstance3D
var _line: MeshInstance3D
var _line_mat: ShaderMaterial
var _fish: MeshInstance3D
var _pts := PackedVector4Array()
var _bend := Vector3.ZERO
var _float := Vector3.ZERO
var _from := Vector3.ZERO
var _dip := 0.0
var _long := 0.22
var _nod_at := 6.0
var _on := false

func _init(f: Fig, at: Dictionary) -> void:
	fig = f
	place = at
	till = 0.4 + randf() * 1.6
	_pts.resize(AT)

func seat() -> String: return "edge" if place.get("edge") or place.get("up", 0.0) > 0.0 else "sit" if place.get("sits") else ""

func _take() -> void:
	_on = true
	_mat = Data.shader("thing", "", ["GRAIN .25", "INK 1.", "BENDS"]).duplicate()
	_rod = fig.hold("R", "rod")
	if _rod is MeshInstance3D: (_rod as MeshInstance3D).material_override = _mat
	_bob = MeshInstance3D.new()
	_bob.mesh = FishShape.bob()
	_bob.material_override = Main.it.things.mats.held
	_line = MeshInstance3D.new()
	_line.mesh = Fish.thread(AT)
	_line_mat = ShaderMaterial.new()
	_line_mat.shader = load("res://shaders/fishline.gdshader")
	_line_mat.render_priority = 3
	_line_mat.set_shader_parameter("uLast", AT - 1.0)
	_line.material_override = _line_mat
	_line.custom_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fish = MeshInstance3D.new()
	for n: Node3D in [_bob, _line, _fish]:
		Main.it.add_child(n)
		n.visible = false

## He throws now, whatever he was about.
func now() -> void:
	if st in ["rest", "wait"]: _goes("wind", 0.62)

func stop() -> void:
	in_ = 0.0
	if not _on: return
	_on = false
	if is_instance_valid(fig): fig.hold("R", null)
	for n: Node3D in [_bob, _line, _fish]: if is_instance_valid(n): n.queue_free()
	_rod = null
	st = "rest"
	t = 0.0

func _goes(s: String, long: float) -> void:
	st = s
	t = 0.0
	till = long

## Once each time he is drawn: what he is at, and how his body is meanwhile (o goes to Man.worker).
func tick(dt: float, o: Dictionary) -> void:
	if not _on: _take()
	var near: bool = fig.global_position.distance_to(Fig.eye) < SEEN and not o.get("far", false)
	_clock += dt
	in_ = clampf(in_ + (-dt if leaves else dt) / 0.9, 0.0, 1.0)
	if in_ >= 1.0: t += dt
	var to: Vector2 = place.to
	var y := Waves.level(to.x, to.y)
	match st:
		"rest": if t > till: _goes("wind", 0.62)
		"wind":
			if t > till:
				_from = _tip()
				_goes("cast", 0.14)
				if near: Snd.at("fcast", fig.global_position + Vector3(0, 1.4, 0), 0.5, randf_range(0.9, 1.05))
		"cast": if t > till: _goes("fly", 0.62)
		"fly":
			if t > till:
				_goes("wait", randf_range(WAITS[0], WAITS[1]))
				_nod_at = randf_range(4.0, till - 2.0)
				_dip = 0.2
				if near:
					Bits.it.ring(to.x, to.y, 0.6, 0.8, 1.5)
					Snd.at("plop", Vector3(to.x, y, to.y), 0.7, randf_range(0.85, 1.2))
		"wait":
			if t > _nod_at:
				_nod_at = t + randf_range(3.0, 12.0)
				_dip = 0.10
				if near: Bits.it.ring(to.x, to.y, 0.3, 0.7, 0.9)
			if t > till:
				if quiet: till += 20.0
				elif randf() < 0.55:
					_goes("bite", 0.55)
					if near:
						Bits.it.ring(to.x, to.y, 0.6, 0.8, 1.5)
						Snd.at("floatunder", Vector3(to.x, y, to.y), 0.9, 1.1)
				else: _goes("wind", 0.62)      # nothing there: out with it again
		"bite":
			if t > till:
				_goes("play", randf_range(1.6, 3.4))
				if near:
					Bits.splash(to.x, to.y, 0.4)
					Snd.at("splash", Vector3(to.x, y, to.y), 0.45, 1.2)
		"play":
			if t > till:
				_goes("up", 3.0)
				_from = Vector3(_float.x, y, _float.z)
				var kind: String = KINDS.pick_random()
				_long = Fishes.drawn(lerpf(float(Fishes.one(kind).cm[0]), float(Fishes.one(kind).cm[1]), 0.15 + 0.35 * randf()))
				_fish.mesh = FishShape.mesh(kind, true)
				_fish.material_override = Fish._fish_mat(kind)
				if near: Bits.splash(_float.x, _float.z, 0.4)
		"up": if t > till: _goes("rest", randf_range(3.0, 9.0))
	_dip = maxf(0.0, _dip - dt * 0.5)
	var what: String = {"rest": "wait", "wind": "wind", "cast": "fling", "fly": "fling" if t < 0.2 else "wait", "wait": "wait", "bite": "wait", "play": "strike" if t < 0.22 else "play", "up": "strike" if t < 0.3 else "up"}[st]
	o.clip = "idle"
	o.erase("work")
	o.erase("sit")
	o.asks = _asks.bind(what, o.get("who") != null)
	if near: _draws(dt, to, y)
	else: for n: Node3D in [_bob, _line, _fish]: n.visible = false

## The last word on how he is, just before he is moved (Man.worker).
func _asks(m: Man, what: String, looks: bool) -> void:
	var to: Vector2 = place.to
	var s := seat() if in_ > 0.35 else ""
	var way := atan2(to.x - m.p.x, to.y - m.p.z)
	var q := Angler.at(what, {"seat": s, "t": _clock, "u": clampf(t / 0.25, 0.0, 1.0), "pull": 1.0, "load": 0.55, "reel": t * 1.1, "big": _long, "turn": angle_difference(m.yaw, way)})
	m.clip = "idle"
	m.rate = 0.7
	m.pose = q.pose
	m.reach_r = q.R
	m.reach_l = q.L
	m.bow = 0.0
	var k := smoothstep(0.0, 1.0, in_)
	m.p += Vector3(sin(m.yaw), 0, cos(m.yaw)) * float(place.get("shift", 0.0)) * k
	if s and in_ > 0.35:
		m.rigid = true
		m.feet = Angler.EDGE if s == "edge" else Vector3.ZERO
		m.p.y += float(place.get("up", 0.0)) * smoothstep(0.2, 0.9, in_)
	if not looks:
		var a := 0.5 * sin(_clock * 0.17) if sin(_clock * 0.11) > 0.3 else 0.0      # out over the water, now and then along it
		m.look = Vector3(m.p.x + sin(way + a) * 8.0, 0.4, m.p.z + cos(way + a) * 8.0)

func _tip() -> Vector3:
	return _rod.global_transform * FishShape.bent(FishShape.ROD, _bend) if is_instance_valid(_rod) else fig.global_position + Vector3(0, 2.2, 0)

func _draws(dt: float, to: Vector2, y: float) -> void:
	if not is_instance_valid(_rod): return
	var tip := _tip()
	var T := _rod.global_transform
	var out := st in ["fly", "wait", "bite", "play"] or st == "up" and t < 0.35
	_bob.visible = st in ["fly", "wait", "bite"]
	_float = Vector3(to.x, y, to.y)
	if st == "fly":
		var u := clampf(t / till, 0.0, 1.0)
		_float = _from.lerp(_float, 1.0 - pow(1.0 - u, 1.25)) + Vector3(0, 5.0 * u * (1.0 - u), 0)
	elif st == "bite": _float.y -= 0.34 * smoothstep(0.0, 0.2, t)
	elif st == "wait": _float.y -= _dip
	elif st == "play":
		var me := Vector2(fig.global_position.x, fig.global_position.z)
		var a := to.lerp(me + (to - me).normalized() * 2.6, smoothstep(0.0, till, t)) + Vector2(sin(t * 3.0), cos(t * 2.3)) * 0.4
		_float = Vector3(a.x, y, a.y)
		if randf() < dt * 3.0: Bits.it.ring(a.x, a.y, 0.4, 0.7, 1.0)
	if _bob.visible: _bob.global_transform = Transform3D(Basis(Vector3(1, 0, 0.4).normalized(), 0.1 + 0.05 * sin(_clock * 1.7)), _float)
	# the rod gives
	var pull := {"bite": 0.35, "play": 0.62 + 0.12 * sin(_clock * 19.0), "cast": -0.55, "wind": 0.14}
	var much: float = pull.get(st, 0.0)
	var want := FishShape.bends(T, _float - tip if st in ["bite", "play"] else Vector3(sin(fig.rotation.y), 0, cos(fig.rotation.y)), absf(much)) * signf(much)
	_bend = _bend.lerp(want, 1.0 - exp(-14.0 * dt))
	_mat.set_shader_parameter("bends", _bend)
	# what he has caught, in his hands and down beside him
	_fish.visible = st == "up"
	if st == "up":
		var L := (fig.place("L") as Node3D).global_position
		var R := (fig.place("R") as Node3D).global_position
		var k := smoothstep(0.0, 0.45, t)
		var down := smoothstep(till - 0.5, till, t)
		var mid := (L + R) * 0.5 + Vector3(0, 0.05, 0)
		var way := (R - L).normalized() if R.distance_to(L) > 0.05 else Vector3.RIGHT
		var held := Basis(Vector3.UP.cross(-way).normalized(), Vector3.UP, -way).orthonormalized()
		_fish.global_transform = Transform3D(held.scaled_local(Vector3.ONE * _long * (1.0 - 0.9 * down)), _from.lerp(mid, k) + Vector3(0, 0.6 * sin(PI * k) - 0.5 * down, 0))
		_fish.set_instance_shader_parameter("beats", Vector3(0.1 + 0.9 * exp(-t), 15.0, 0.2 * sin(t * 1.7) * exp(-t)))
	_rod.visible = st != "up" or t < 0.3 or t > till - 0.2
	# the line
	_line.visible = out
	if not out: return
	var end := _float + Vector3(0, 0.02, 0) if st != "up" else _fish.global_position
	var slack := 0.8 if st == "wait" else 0.1 if st in ["bite", "play"] else 0.3
	var far := tip.distance_to(end)
	var left := T.affine_inverse() * (fig.place("L") as Node3D).global_position
	for i in AT:
		var q: Vector3
		if i < 6: q = T * (FishShape.bent(lerpf(clampf(left.y, 0.12, 0.9), FishShape.ROD, i / 5.0), _bend) + Vector3(0, 0, 0.012))
		else:
			var u := (i - 5.0) / (AT - 6.0)
			q = tip.lerp(end, u) - Vector3(0, 4.0 * u * (1.0 - u) * slack * far * 0.13, 0)
			if q.y < y + 0.012 and st == "wait": q.y = y + 0.012
		_pts[i] = Vector4(q.x, q.y, q.z, 0.85)
	_line_mat.set_shader_parameter("at", _pts)
