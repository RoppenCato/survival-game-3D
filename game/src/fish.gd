class_name Fish
extends Node3D
## Fishing (Robin: learnt of a fisherman in chapter 1): cast with the rod in hand, wait for the float to go under, strike, and bring him in: hold to
## draw, let go when he runs, or the line parts. After the flat game's; the numbers here are mine.

const REEL := 2.6          ## metres a second the line comes in
const SEGMENTS := 14
const LINE := 0.004        ## half the line's thickness

static var it: Fish
static var _st := {}       ## what goes on: s (cast, fly, wait, play), t, x, z, and what each of these needs; empty when he does not fish

var _bob := MeshInstance3D.new()
var _line := MultiMeshInstance3D.new()

static func start() -> void:
	_st = {}
	it = Fish.new()
	it.name = "Fishing"
	Main.it.add_child(it)
	it._make()

func _make() -> void:
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("b0402c")
	red.roughness = 0.9
	red.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	red.emission_enabled = true                 # the world's light is in its own shaders; this little thing brings its own
	red.emission = Color("b0402c") * 0.55
	var ball := SphereMesh.new()
	ball.radius = 0.055
	ball.height = 0.165
	ball.radial_segments = 10
	ball.rings = 6
	_bob.mesh = ball
	_bob.material_override = red
	add_child(_bob)
	var thread := StandardMaterial3D.new()
	thread.albedo_color = Color("d8ccb0")
	thread.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bit := CylinderMesh.new()
	bit.top_radius = LINE
	bit.bottom_radius = LINE
	bit.height = 1.0
	bit.radial_segments = 4
	bit.rings = 0
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.mesh = bit
	M.instance_count = SEGMENTS
	_line.multimesh = M
	_line.material_override = thread
	_line.custom_aabb = AABB(Vector3(-2000, -50, -2000), Vector3(4000, 200, 4000))
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_line)
	_show(false)

func _show(on: bool) -> void:
	_bob.visible = on
	_line.visible = on

## What goes on, or null.
static func state() -> Variant:
	return null if _st.is_empty() else _st

## For the gauge on the screen while a fish is on: {tight, near} from 0 to 1, or null.
static func gauge() -> Variant:
	if _st.get("s", "") != "play": return null
	return {"tight": minf(1.0, _st.ten), "near": 1.0 - clampf((_st.d - 2.4) / maxf(1.0, _st.d0 - 2.4), 0.0, 1.0)}

static func stop() -> void:
	_st = {}
	if it: it._show(false)

## The left button, down or up; true if it was his rod that heard it.
static func press(on: bool) -> bool:
	if Play.hand_kind() != "rod":
		if _st: stop()
		return false
	var h = Main.it.hero
	if _st:
		if _st.s == "play": _st.pull = on
		elif _st.s == "wait" and on:
			if _st.bite > 0.0: _hook()
			else: _draw_in(h)
		return true
	if on and h.fixed == null and not h.swim and not h.down and h.one.is_empty() and h.speed <= 2.0 and not Main.it.hands.build: _cast(h)
	return true

static func _draw_in(h: Variant) -> void:
	Snd.say("fcast", 0.5, 1.3)
	var early: bool = _st.t < 1.0
	stop()
	if not early: h.act("interact", {"from": 0.43, "to": 0.8, "dur": 0.4, "hit": 0.5, "k": 18.0})

static func _cast(h: Variant) -> void:
	var yaw: float = Main.it.view.yaw
	var to = Frost.hole(h.p, yaw)
	var down: bool = to != null      # let down through a hole in the ice, not cast
	if down: yaw = atan2(to.x - h.p.x, to.y - h.p.z)
	# where he looks, else a little to either side of it; in the sea, a lake or a river
	for turn in [] if down else [0.0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75]:
		for r in [9.0, 11.0, 7.5, 13.0, 6.0, 4.5]:
			var x: float = h.p.x + sin(yaw + turn) * r
			var z: float = h.p.z + cos(yaw + turn) * r
			if Sea.level(x, z) - Land.height(x, z) > 0.4 and Ice.at(x, z) <= 0.0:
				to = Vector2(x, z)
				yaw += turn
				break
		if to != null: break
	if to == null:
		UI.note("Cut a hole first: an axe will do" if Ice.over() else "There is no water there")
		return
	h.turn_to = yaw
	_st = {"s": "cast", "t": 0.0, "x": to.x, "z": to.y, "hx": h.p.x, "hz": h.p.z, "bite": 0.0, "nudge": 0.0, "pull": false, "run": 0, "hole": down}
	h.act("overhead", {"from": 0.05, "to": 0.6, "dur": 0.62, "hit": 0.55, "face": true, "k": 24.0, "on": func():
		if _st.get("s", "") != "cast": return
		_st.s = "fly"
		_st.t = 0.0
		_st.from = _tip()
		Snd.say("fcast", 1.4)})

## The rod's end.
static func _tip() -> Vector3:
	var rod: Node3D = Main.it.hero.held.get("R")
	return rod.global_transform * Vector3(0, 2.28, 0) if rod else Main.it.hero.p + Vector3(0, 2.0, 0)

static func _hook() -> void:
	var p: Vector3 = Main.it.hero.p
	var d := 7.0 if _st.hole else Vector2(_st.x - p.x, _st.z - p.z).length()     # down in the dark under the ice, or out where it was cast
	_st.merge({"s": "play", "t": 0.0, "ten": 0.25, "d": d, "d0": d, "pull": true, "run": 0, "next": 1.2, "big": randf_range(0.8, 1.3), "clack": 0.0}, true)
	Snd.at("bite", Vector3(_st.x, 0, _st.z), 1.6)
	Snd.at("splash", Vector3(_st.x, 0, _st.z), 0.7)
	Bits.splash(_st.x, _st.z, 0.6)

static func tick(dt: float) -> void:
	if _st.is_empty() or dt <= 0.0: return
	var h = Main.it.hero
	if Play.hand_kind() != "rod" or h.fixed != null or h.down or h.swim or Vector2(h.p.x - _st.hx, h.p.z - _st.hz).length() > 1.6 or UI.is_open():
		stop()
		return
	_st.t += dt
	if _st.s == "cast":      # the line has not left the rod
		if _st.t > 1.2: stop()     # and will not: something struck him as he swung
		return
	var at: Vector3
	match _st.s:
		"fly": at = _fly()
		"wait": at = _wait(dt)
		"play":
			at = _play(dt, h)
			if _st.is_empty(): return
	it._show(true)
	it._bob.visible = _st.s != "play"
	it._bob.global_position = at
	it._lay_line(_tip(), at, 0.05 if _st.s == "play" else 0.9 if _st.s == "wait" else 0.3)

static func _fly() -> Vector3:
	var u := minf(1.0, _st.t / 0.75)
	var sea := Waves.level(_st.x, _st.z) as float
	var at: Vector3 = (_st.from as Vector3).lerp(Vector3(_st.x, sea, _st.z), u) + Vector3(0, 6.4 * u * (1.0 - u), 0)
	if u >= 1.0:
		var t: float = Play.S.day.t
		var good := t > 4.5 and t < 9.0 or t > 17.5 and t < 22.0        # they bite best early and late
		_st.s = "wait"
		_st.t = 0.0
		_st.at = (randf_range(3.0, 9.0) if good else randf_range(5.0, 15.0)) * (0.5 if Feats.won("fish") else 1.0)
		Snd.at("plop", at, 1.4)
		Bits.it.ring(_st.x, _st.z, 0.7, 0.9, 1.4)
		Bits.burst("drop", at, 5, 0.0, 0.5)
	return at

static func _wait(dt: float) -> Vector3:
	var y := (Waves.level(_st.x, _st.z) as float) + 0.02 + 0.012 * sin(_st.t * 3.0)
	if _st.t > _st.at - 1.6 and _st.t < _st.at and randf() < dt * 2.4:   # he noses at it before he takes it
		_st.nudge = 0.2
		Bits.it.ring(_st.x, _st.z, 0.35, 0.7, 0.9)
		Snd.at("drip", Vector3(_st.x, 0, _st.z), 0.7)
	_st.nudge = maxf(0.0, _st.nudge - dt)
	y -= _st.nudge * 0.25
	if _st.bite > 0.0:
		_st.bite -= dt
		y -= 0.16
		if _st.bite <= 0.0:
			_st.t = 0.0
			_st.at = randf_range(3.0, 9.0)
	elif _st.t > _st.at:
		_st.bite = 1.15
		Snd.at("plop", Vector3(_st.x, 0, _st.z), 2.0, 0.8)
		Bits.splash(_st.x, _st.z, 0.3)
	return Vector3(_st.x, y, _st.z)

## He is on: held, the line comes in and tightens; when he runs it tightens fast, and only letting go saves it.
static func _play(dt: float, h: Variant) -> Vector3:
	_st.next -= dt
	if _st.next < 0.0:
		_st.run = 0 if _st.run else 1
		_st.next = randf_range(0.7, 0.7 + 0.8 * _st.big) if _st.run else randf_range(1.1, 2.7)
		if _st.run:
			Snd.at("splash", Vector3(_st.x, 0, _st.z), 0.6)
			Bits.splash(_st.x, _st.z, 0.5)
	var runs: bool = _st.run == 1
	if _st.pull:
		_st.ten += (0.80 * _st.big if runs else 0.20) * dt
		_st.d += (0.7 if runs else -REEL) * dt
	else:
		_st.ten = maxf(0.0, _st.ten - (0.60 if runs else 0.75) * dt)      # let go as Gamli says, the line slackens; before, five of six fish parted it for one who did so a third of a second late
		_st.d += (2.0 if runs else 0.5) * dt
	if _st.pull and not runs:
		_st.clack -= dt
		if _st.clack < 0.0:
			_st.clack = 0.45
			Snd.say("reel", 0.8)
	var a: float = atan2(_st.x - h.p.x, _st.z - h.p.z) + (sin(_st.t * 2.7) * 0.7 if runs else sin(_st.t * 1.3) * 0.12) * dt
	if not _st.hole:
		_st.x = h.p.x + sin(a) * _st.d
		_st.z = h.p.z + cos(a) * _st.d
	if randf() < dt * (9.0 if runs else 3.0): Bits.it.ring(_st.x, _st.z, 0.5, 0.8, 1.0)
	h.turn_to = null
	h.at = a
	var at := Vector3(_st.x, (Waves.level(_st.x, _st.z) as float) - 0.05, _st.z)
	if _st.ten >= 1.0 or _st.d > _st.d0 + 9.0:
		Snd.say("fsnap", 1.6)
		UI.note("The line parted" if _st.ten >= 1.0 else "He got away")
		stop()
	elif _st.d < 2.4: _land(at)
	return at

static func _land(at: Vector3) -> void:
	var n := 2 if _st.big > 1.15 else 1
	stop()
	Snd.say("fland", 1.6)
	Bits.splash(at.x, at.z, 0.6)
	Bits.it.to_him("bigFish", at + Vector3(0, 0.25, 0), func():
		Play.give("fish", n)
		Play.did("caught:fish")
		Play.save())

## The line hangs from the rod's end to the float, and where it would go under it lies on the water.
func _lay_line(from: Vector3, to: Vector3, sag: float) -> void:
	var was := from
	for i in SEGMENTS:
		var u := (i + 1.0) / SEGMENTS
		var at := from.lerp(to, u) - Vector3(0, 4.0 * u * (1.0 - u) * sag, 0)
		if u < 1.0 and Sea.level(at.x, at.z) > Land.height(at.x, at.z): at.y = maxf(at.y, (Waves.level(at.x, at.z) as float) + 0.01)
		var d := at - was
		var n := maxf(d.length(), 1e-4)
		var up := d / n
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		_line.multimesh.set_instance_transform(i, Transform3D(Basis(side, d if n > 1e-3 else Vector3.UP * 1e-3, side.cross(up)), was + d * 0.5))
		was = at

## How his hands hold it while he waits and while he draws: for each hand where it is, the way the rod points, and how readily it goes there.
static func hands() -> Variant:
	if _st.is_empty() or _st.s == "cast": return null
	if _st.s == "play": return {
		"R": {"p": Vector3(-0.12, 1.05, 0.40), "y": Vector3(0.05, 0.80, 0.60 - 0.7 * _st.ten), "k": 14.0, "out": 0.3},
		"L": {"p": Vector3(0.06, 1.18, 0.42), "y": Vector3(0.05, 0.8, 0.5), "k": 14.0, "out": -0.5}}
	return {
		"R": {"p": Vector3(-0.16, 1.02, 0.36), "y": Vector3(0.02, 0.52, 0.85), "k": 9.0, "out": 0.2},
		"L": {"p": Vector3(0.05, 1.12, 0.46), "y": Vector3(0.05, 0.6, 0.8), "k": 9.0, "out": -0.5}}
