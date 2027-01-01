class_name Rowers
extends Node3D
## Others are out on the water too: a rowing boat with two in it, fishing or on their way between the villages (Angus, GD, 2026-12-28: the long rows need something to meet).
## They come near enough that he sees their faces, look at him, lift a hand, call a word over the water (game/text/, line.rowers) and go on; they want nothing. By day and in fair weather only, never on the ice.
## Deep (src/deep.gd) says when; they are on their way long before he meets them, so that they are first a speck, then a boat.

const FAR := 330.0                          ## so far off they begin
const PASS := 7.5                           ## and so near they go by, from keel to keel
const PULL := [0.08, 0.55]                  ## the part of a stroke when the blades are in the water, as his own (boat.gd)
const STROKE := 2.35                        ## seconds: they are in no hurry
const V := 2.0                              ## metres a second
const HAIL := 27.0                          ## he lifts his hand when it is no further
const SEAT := Vector3(0, 0.13, 0.10)
const HEELS := Vector3(0, 0.27, 0.22)
const BENCH := Vector3(0, -0.285, 0.13)     ## the same seat for one who only sits: his movement has him on something higher
const AFT := Vector3(0, -0.285, -1.52)      ## and where the other sits, in her stern
const DOWN := Vector3(0, 0.235, 0.20)

static var it: Rowers

var b: Hull
var body: Node3D
var oars: Array[Node3D] = []
var men: Array[Fig] = []                    ## the two aboard
var all: Array[Fig] = []                    ## and those they are picked from, made while the game loads: two who row, a man and a woman for the stern
var line: MeshInstance3D                    ## what he fishes with
var fishes := false
var catch_: Array[Node3D] = []              ## the fish in their basket
var wake: MeshInstance3D                    ## what she leaves on the water
var basket: Node3D                          ## the fire they fish by at night
var _glow: Lights.Source
const BASKET := 0.62
const FIRE_AT := 0.80
var _on := false
var _t := 0.0
var _side := 1.0                            ## the side of him they go by on
var _ph := 0.0
var _sw := 0.0
var _lift := 0.0
var _rest := 0.0                            ## seconds he still rests on his oars
var _hail := -1.0                           ## seconds since the hand began to rise; under 0 not yet
var _up := 0.0
var _past := false
var _near := 1e9                            ## the nearest they have been
var _call := ""                             ## what the one in the stern calls to him, once a meeting; no sound, nobody speaks aloud here. A man or a woman: no line says which
var _heard := 0.0                           ## and for how many seconds it has stood there
var _glass: UiSlate
var _high := 0.0                            ## where on the glass it stood last, from above

static func start() -> void:
	it = Rowers.new()
	Main.it.add_child(it)
	it._make()

static func on() -> bool: return it != null and it._on
static func x() -> float: return it.b.x
static func z() -> float: return it.b.z
## How far they are from him, 1e9 when there are none.
static func far() -> float: return Vector2(it.b.x - Main.it.hero.p.x, it.b.z - Main.it.hero.p.z).length() if on() else 1e9
static func gone_by() -> bool: return not on() or it._past

## Whether anybody would be out: no rain or hard wind, no ice. By night they lie still and fish by the light of a fire in the bow, as was done; it is seen from afar over black water.
static func dark() -> bool: return Sky3.now.night >= 0.35
static func fair() -> bool:
	var N := Sky3.now
	return N.rain < 0.25 and N.snow < 0.2 and N.wind < 1.9 and Ice.grown <= 0.0

## They are out there ahead of him from now on. fish: they lie still and have a line out; away: how far off. Gives back whether there was water for them.
static func send(fish: bool, away := FAR) -> bool:
	if it == null or on() or not Play.S.aboard: return false
	if dark(): fish = true
	var h := Deep._boat()
	for go in 16:
		var a := h.yaw + randf_range(-0.45, 0.45) * (0.4 if fish else 1.0)
		var side := 1.0 if randf() < 0.5 else -1.0
		var p := Vector2(h.x + sin(a) * away, h.z + cos(a) * away)
		if fish: p = h.beside(side * randf_range(8.0, 13.0), away)
		if not _water(p, 15.0) or not _water(p.lerp(Vector2(h.x, h.z), 0.25), 9.0) or not _water(p.lerp(Vector2(h.x, h.z), 0.5), 9.0) or not _water(p.lerp(Vector2(h.x, h.z), 0.75), 9.0): continue
		it._begin(p, fish, side)
		return true
	return false

static func _water(p: Vector2, r: float) -> bool: return Land.coast(p.x, p.y) < -r

func _begin(p: Vector2, fish: bool, side: float) -> void:
	var h := Deep._boat()
	fishes = fish
	_side = side
	_t = 0.0
	_rest = 0.0
	_hail = -1.0
	_up = 0.0
	_past = false
	_near = 1e9
	_call = ""
	_heard = 0.0
	_ph = randf()
	_people()
	b = Hull.new(Boat.it._kind(), p.x, p.y, randf() * TAU if fish else atan2(h.x - p.x, h.z - p.y))
	b.v = 0.0 if fish else V
	_on = true
	body.visible = true
	line.visible = fish
	basket.visible = fish and dark()
	if basket.visible and _glow == null: _glow = Lights.source(Vector3(p.x, 1.2, p.y), 1.9, 14.0, Lights.FIRE, 0.0)

func _make() -> void:
	body = Node3D.new()
	add_child(body)
	var T := Main.it.things as Things
	body.add_child(T.one("rowboat"))
	Tops.ride("rowboat", body)
	body.add_child(Village._lid(Vector2(0.585, 2.25), 0.12))
	for i in 2:
		var o := Node3D.new()
		var m := T.one("oar")
		m.rotation.x = PI / 2.0
		m.position.z = -0.52
		o.add_child(m)
		body.add_child(o)
		oars.append(o)
	for e: Array in [["basket", Vector3(0.05, 0.14, 1.12), 0.8, 0.4], ["bigFish", Vector3(0.05, 0.36, 1.12), 0.8, 0.7], ["netTangle", Vector3(0.0, 0.16, -0.62), 0.32, 1.1]]:
		var m := T.one(e[0])
		m.position = e[1]
		m.scale = Vector3.ONE * e[2]
		m.rotation.y = e[3]
		body.add_child(m)
		if e[0] != "netTangle": catch_.append(m)
	wake = _strip()
	add_child(wake)
	basket = Node3D.new()
	basket.position = Vector3(0, 0.05, 1.86)
	var iron := T.one("city_fireBasket_1")
	iron.scale = Vector3.ONE * BASKET
	basket.add_child(iron)
	var fire := Flame.make(0.42)
	fire.position = Vector3(0, FIRE_AT, 0)
	basket.add_child(fire)
	body.add_child(basket)
	line = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.004
	c.bottom_radius = 0.004
	c.height = 1.0
	c.radial_segments = 4
	c.rings = 1
	line.mesh = c
	var g := StandardMaterial3D.new()
	g.albedo_color = Color("cfc3a4")
	line.material_override = g
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(line)

	body.visible = false
	line.visible = false
	_crew()

func _strip() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var g := PlaneMesh.new()
	g.size = Vector2(6.0, 13.0)
	g.subdivide_width = 11
	g.subdivide_depth = 25
	g.center_offset = Vector3(0, 0, -4.0)
	m.mesh = g
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/boat_wake.gdshader")
	s.render_priority = 1
	m.material_override = s
	m.visible = false
	m.extra_cull_margin = 2.0
	m.visibility_range_end = 120.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

## The arms from her bow and the churned water behind her, as fast as she goes.
func _leaves_a_wake() -> void:
	var go := smoothstep(0.35, 1.9, b.v)
	wake.visible = body.visible and go > 0.03
	if not wake.visible: return
	wake.global_transform = Transform3D(Basis(Vector3.UP, b.yaw), Vector3(b.x, 0.05, b.z))
	var mat := wake.material_override as ShaderMaterial
	mat.set_shader_parameter("go", go)
	mat.set_shader_parameter("at", Vector2(maxf(0.2, -Land.height(b.x, b.z)), maxf(0.0, -Land.coast(b.x, b.z))))

func _crew() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.randomize()
	for i in 4:
		var q := Folk.Soul.new()
		q.role = "fisher"
		q.woman = i == 3
		var L := Folk._looks(q, rnd)
		var f := Fig.person(L)
		f.set_meta("dyed", L.wear[1])
		f.visible = false
		add_child(f)
		all.append(f)

## Two others each time, in other clothes.
func _people() -> void:
	men = [all[randi() % 2], all[3 if randf() < 0.35 else 2]]
	for f in men:
		f.tint(f.get_meta("dyed"), Color(Folk.DYE.pick_random()))
		f.visible = true
		Man.way_off(f.man)

func _end() -> void:
	_on = false
	body.visible = false
	line.visible = false
	wake.visible = false
	if _glow: Lights.drop(_glow)
	_glow = null
	b.lie(false)
	for f in men: f.visible = false
	if _glass: _glass.visible = false

static func tick(dt: float) -> void:
	if on() and dt > 0.0: it._tick(dt)

func _tick(dt: float) -> void:
	var p: Vector3 = Main.it.hero.p
	var to := Vector2(p.x - b.x, p.z - b.z)
	var d := to.length()
	_t += dt
	_near = minf(_near, d)
	if d > _near + 14.0 and _near < 120.0 or _t > 90.0 and d > _near + 60.0: _past = true
	if d > 460.0 or _past and d > 260.0 or _t > 420.0 and d > 120.0 or Ice.grown > 0.5:
		_end()
		return
	var pulls := _rows(dt, p, d)
	_steer(dt, p, d)
	b.float_(dt)
	body.transform = b.at()
	_leaves_a_wake()
	if _glow: _glow.at = basket.global_transform * Vector3(0, FIRE_AT + 0.25, 0)
	_solid(d)
	if d > 200.0 and _t > 0.5 and fishes: return
	# he looks up when they are near, and one of them lifts a hand
	if _hail < 0.0 and d < HAIL and (d > _near + 0.3 or d < PASS + 9.0): _hail = 0.0
	if _hail >= 0.0: _hail += dt
	var up := 1.0 if _hail > 0.25 and _hail < 2.9 else 0.0
	_up = lerpf(_up, up, 1.0 - exp(-6.0 * dt))
	if _hail >= 0.0: _calls(dt)
	var sees: Variant = p + Vector3(0, 0.75 if Play.S.aboard else 1.5, 0) if d < 42.0 else null
	_sits(0, dt, d, sees, pulls)
	_sits(1, dt, d, sees, false)

## One line by turns. That something old walks at Ulfar's he hears once, the third time somebody calls to him, and only as long as he has not met it himself.
static func words(fish: bool) -> String:
	const HINT := "line.rowers.ulfar"
	var had: Dictionary = Play.S.say
	var n := int(had.get("line.rowers.hail", -1)) + int(had.get("line.rowers.fishing", -1)) + 2
	if Waters.at_home() and n >= 2 and not had.has(HINT) and not Play.S.did.has("seen:oldman") and not Play.S.did.has("killed:oldman"): return Play.line(HINT)[0]
	var id := "line.rowers.fishing" if fish else "line.rowers.hail"
	if Waters.at_home(): return Play.line(id)[0]
	# in other waters nobody talks of Saltvik and Gamli
	return Text.lines(id).filter(func(l: String) -> bool: return not [Spots.name_("saltvik"), Spots.name_("tangholm")].any(func(w: String) -> bool: return w in l)).pick_random()

## As the hand goes up it stands over the caller's head, long enough to be read.
func _calls(dt: float) -> void:
	if _call == "":
		if _hail < 0.2: return
		_call = words(fishes)
		_high = 0.0
		if _glass == null and Main.it.hud: _glass = UiSlate.on(Main.it.hud.world, _write)
	_heard += dt
	if _glass == null: return
	_glass.visible = _heard < _lasts()
	if _glass.visible: _glass.queue_redraw()

func _lasts() -> float: return 2.6 + 0.045 * _call.length()

## When they have gone by, it waits at the edge of the glass on the side where they are, as high as they were when they left it.
func _write(c: Control) -> void:
	var a := smoothstep(0.0, 1.0, clampf(minf(_heard / 0.25, (_lasts() - _heard) / 0.6), 0.0, 1.0))
	var cam: Camera3D = Main.it.cam
	var over := body.transform * AFT + Vector3(0, 1.72, 0)
	var q := cam.global_transform.affine_inverse() * over
	var at := Vector2(signf(q.x) * 1e5, 0.0)
	if q.z < -0.4: at = cam.unproject_position(over)
	if at.x > 0.0 and at.x < c.size.x: _high = clampf(at.y, 80.0, c.size.y * 0.7)
	var w := UiLook.wide(_call, 25, UiLook.medium)
	at.x = clampf(at.x, w / 2.0 + 44.0, c.size.x - w / 2.0 - 44.0)
	at.y = _high if _high else c.size.y * 0.4
	c.draw_texture_rect(Main.it.hud._soft, Rect2(at.x - w / 2.0 - 60.0, at.y - 40.0, w + 120.0, 64.0), false, Color(1, 1, 1, a * 0.8))
	UiLook.write(c, _call, at, 25, Color(UiLook.BRIGHT, a), UiLook.medium, 0.5, 2.6)

## The stroke: how hard the blades pull now, and what they do to her. Gives back whether he rows.
func _rows(dt: float, _p: Vector3, d: float) -> bool:
	var on_ := not fishes
	var was := _ph
	if on_:
		_ph = fposmod(_ph + dt / STROKE, 1.0)
		if d < 60.0:
			if was < PULL[0] and _ph >= PULL[0]:
				Snd.at("oar", Vector3(b.x, 0.3, b.z), 0.55, 0.94)
				_drip(2.2, 0.0, 6, 0.8, 0.9)
			if was < PULL[1] and _ph >= PULL[1]: _drip(2.1, -0.9, 3, 0.6, 0.7)
	var under: bool = _ph > PULL[0] and _ph < PULL[1]
	var pull := sin(PI * pow((_ph - PULL[0]) / (PULL[1] - PULL[0]), 0.8)) if on_ and under else 0.0
	b.v += (pull * 2.35 - b.v * (0.10 + 0.105 * absf(b.v)) * 1.25) * dt
	b.vp += pull * 0.06 * dt
	var q: float = (_ph - PULL[0]) / (PULL[1] - PULL[0]) if under else fposmod(_ph - PULL[1], 1.0) / (1.0 - PULL[1] + PULL[0])
	_sw = lerpf(lerpf(-0.60, 0.72, smoothstep(0.0, 1.0, q if under else 1.0 - q)), _sw, exp(-18.0 * dt))
	_lift = lerpf(0.21 if under and on_ else -0.02, _lift, exp(-14.0 * dt))
	for i in 2:
		var s := -1.0 if i else 1.0
		if fishes:      # laid in along her
			oars[i].position = Vector3(s * 0.26, 0.30, 0.75)
			oars[i].rotation = Vector3(0, PI + s * 0.05, 0)
			continue
		oars[i].position = Vector3(s * 0.63, 0.47, -0.47)
		oars[i].rotation = Vector3(_lift - (s * b.r * 0.6 if under else 0.0), s * (PI / 2.0 + _sw), 0)
	return on_

func _drip(across: float, along: float, n: int, k: float, ring: float) -> void:
	for s: float in [1.0, -1.0]:
		var q := b.beside(across * s, along)
		Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.y) + 0.06, q.y), n, 0.0, k)
		Main.it.bits.ring(q.x, q.y, ring, 0.8, 1.5)

## The way she goes: by him at a few metres, clear of the land, and then on as she went.
func _steer(dt: float, p: Vector3, d: float) -> void:
	if fishes:
		b.w = lerpf(b.w, 0.02 * sin(_t * 0.11), minf(1.0, dt))
	else:
		var h := Deep._boat() if Play.S.aboard else null
		var want := b.yaw
		var go := Vector2.ZERO
		if h: go = Vector2(sin(h.yaw), cos(h.yaw)) * h.v
		if h and not _past and d > 34.0:
			var t := d / maxf(1.0, h.v + b.v)
			var aside := Vector2(cos(h.yaw), -sin(h.yaw)) * _side * (PASS + h.K.half.y)
			var aim := Vector2(p.x, p.z) + go * t + aside
			want = atan2(aim.x - b.x, aim.y - b.z)
		elif d < 34.0:      # never into him
			var r := Vector2(p.x - b.x, p.z - b.z)
			var c := go - Vector2(sin(b.yaw), cos(b.yaw)) * b.v
			var t := clampf(-r.dot(c) / maxf(0.01, c.length_squared()), 0.0, 14.0)
			var m := r + c * t
			if m.length() < PASS - 1.5 + (h.K.half.y if h else 0.0):
				var off := -m.normalized() if m.length() > 0.2 else Vector2(cos(b.yaw), -sin(b.yaw)) * _side
				want = b.yaw + clampf(angle_difference(b.yaw, atan2(off.x, off.y)), -0.8, 0.8)
		for far_: float in [10.0, 20.0]:
			var q := b.beside(0.0, far_)
			if Land.coast(q.x, q.y) < -9.0: continue
			const E := 5.0
			var sea := -Vector2(Land.coast(q.x + E, q.y) - Land.coast(q.x - E, q.y), Land.coast(q.x, q.y + E) - Land.coast(q.x, q.y - E))
			if sea.length_squared() > 1e-6: want = b.yaw + clampf(angle_difference(b.yaw, atan2(sea.x, sea.y)), -1.2, 1.2)
			break
		b.w = lerpf(b.w, clampf(angle_difference(b.yaw, want) * 0.6, -0.32, 0.32), 1.0 - exp(-1.6 * dt))
	b.yaw += b.w * dt
	b.x += sin(b.yaw) * b.v * dt
	b.z += cos(b.yaw) * b.v * dt

## She is as solid as his own boat.
func _solid(d: float) -> void:
	if d > 60.0:
		if b._blocks.size(): b.lie(false)
		return
	if b._blocks.is_empty(): b.lie(true)
	for i in b._blocks.size():
		var a := b.beside(0.0, b.K.solid[i][0])
		var q: Array = b._blocks[i]
		q[0] = a.x
		q[1] = a.y
		q[3] = b.y + b.K.tall
		q[4] = b.y - 1.0

func _sits(i: int, dt: float, d: float, sees: Variant, rows: bool) -> void:
	var f := men[i]
	var m := Man.of(f)
	var T := body.transform
	m.ask()
	m.rigid = true
	m.far = d > 45.0
	m.yaw = b.yaw + (PI if i == 0 else 0.0)
	m.p = T * (AFT if i == 1 else SEAT if rows else BENCH)
	m.feet = HEELS if rows else DOWN
	m.tilt = b.p if i == 0 else -b.p
	m.roll = -b.r if i == 0 else b.r
	m.look = sees
	var me := Transform3D(Basis(Vector3.UP, m.yaw), m.p)
	if rows:
		m.clip = "row"
		m.rate = 0.0001
		m.at = _ph
		m.k = 30.0
		for k in 2:
			var o := T * oars[k].transform
			var r := {"w": true, "p": o * Vector3(0, 0, -0.50), "y": (o.basis * Vector3(0, 0, -1.0)).normalized(), "k": 60.0}
			if k == 0: m.reach_r = r
			else: m.reach_l = r
	else:
		m.clip = "sit"
		m.rate = 0.5
		if fishes and i == 0:      # the line over her side, up a little and down again
			var y := 0.10 * maxf(0.0, sin(_t * 0.9)) * (0.5 + 0.5 * sin(_t * 0.23))
			m.roll += 0.06
			m.reach_r = {"p": Vector3(-0.60, 0.98 + y, 0.16), "y": Vector3(0.1, 0.35, 1), "x": Vector3(-1, -0.25, 0), "k": 10.0, "e": Vector3(-0.6, -0.8, -0.2)}
			var top: Vector3 = f.place("R").global_position if d < 45.0 else me * Vector3(-0.60, 0.98, 0.16)
			var low := Vector3(top.x, 0.0, top.z) + me.basis * Vector3(-0.62, 0, 0.05)
			low.y = Waves.level(low.x, low.z) - 0.4
			var a := top - low
			line.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, a.normalized())) * Basis.from_scale(Vector3(1, a.length(), 1)), (top + low) * 0.5)
			line.visible = d < 60.0
			if fmod(_t, 3.1) < dt and d < 60.0: Main.it.bits.ring(low.x, low.z, 0.35, 0.5, 1.4)
	if i == 1 and _up > 0.01:      # an open hand, the palm to him, a little from side to side
		var sway := sin(_t * 6.0) * 0.045
		m.reach_r = {"p": Vector3(-0.36 + sway, lerpf(0.9, 1.50, _up), 0.24), "y": Vector3(1, 0.05, 0.0), "x": Vector3(sway * 1.5 - 0.12, 1, 0.08), "k": 11.0, "e": Vector3(-0.75, -0.6, -0.1), "m": clampf(_up * 1.4, 0.0, 1.0)}
	m.tick(dt)
