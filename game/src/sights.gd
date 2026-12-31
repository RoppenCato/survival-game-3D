class_name Sights
extends Node3D
## What draws the eye to another island (Robin, 2026-12-29: "things to draw your interest to other islands. Dont overdo it tho"): the smoke of every village as one tall column, its fires as points of light by night, a small boat or two that
## fishes, a charcoal burner's clamp and a fishing camp on two islands where else nothing is to be seen. All of it is there when he comes to it. Where: game/data/<water>/heights.json (tools/world/heights.py). Every number is mine.

const PUFFS := 30
const LIT := 9                  ## so many lights to a place at the most
const APART := 6.0              ## and so far from each other
const ROUND := 34.0             ## the boat goes in a ring so wide while it is light
const WAY := 0.6                ## metres a second
const SEEN := 230.0             ## nearer than this somebody sits in her
const CALL := 17.0
const HELM := Vector3(0.14, -0.23, -1.93)      ## where he sits who steers, and the other forward (as Ship and Rowers have it)
const FORE := Vector3(0.0, -0.225, 1.44)
const DOWN := Vector3(0, 0.12, 0.12)

static var it: Sights
var _smoke: MultiMeshInstance3D
var _light: MultiMeshInstance3D
var _boats := []                ## {b: Hull, v: Vessel, x, z, a, hung, basket, row (its light's number)}
var _men: Array[Fig] = []
var _in := -1                   ## the boat they are in
var _called := 0                ## the day a word came over the water

static func start() -> void:
	it = Sights.new()
	Main.it.add_child(it)
	it._make(Heights.sights)

static func tick(dt: float) -> void:
	if it: it._tick(dt)

func _make(L: Array) -> void:
	for q: Dictionary in L:
		if q.k == "clamp": _clamp(q)
		elif q.k == "camp": _camp(q)
	var up := L.filter(func(q): return q.k in ["smoke", "clamp", "camp", "fire"])
	if up.size():
		var own: Array[Color] = []
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 11
		for i in PUFFS: own.append(Color(float(i) / PUFFS, rnd.randf(), rnd.randf(), rnd.randf()))
		_smoke = _many(Flame.cards(own, -1.0, 1.0, -1.0, 1.0), "plume", up.size())
		_smoke.material_override.render_priority = 6
		for i in up.size():
			var q: Dictionary = up[i]
			_put(_smoke, i, Vector3(q.x, Land.height(q.x, q.z) + 1.5, q.z), Color(rnd.randf(), q.get("much", 0.75), 0.35 if q.k == "smoke" else 0.8))
	var lights := _lights(L if float(Waters.it.snow) < 0.5 else L.filter(func(q): return q.k == "fire"))      # the north's towns are drawn already, lamp by lamp (cold.gd)
	var boats := L.filter(func(q): return q.k == "boat")
	if lights.size() + boats.size():
		var c := QuadMesh.new()
		c.size = Vector2(2, 2)
		_light = _many(c, "afar", lights.size() + boats.size())
		_light.material_override.set_shader_parameter("uFrom", Vector2(60.0, 150.0))
		for i in lights.size(): _put(_light, i, lights[i][0], Color(0.0, lights[i][1], lights[i][2]))
	for q: Dictionary in boats: _boat(q, lights.size() + _boats.size())
	if _boats.size(): _crew()

func _many(mesh: Mesh, shader: String, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = n
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = ShaderMaterial.new()
	m.material_override.shader = load("res://shaders/%s.gdshader" % shader)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-2500, -50, -2500), Vector3(5000, 500, 5000))
	add_child(m)
	return m

static func _put(m: MultiMeshInstance3D, i: int, at: Vector3, own: Color) -> void:
	m.multimesh.set_instance_transform(i, Transform3D(Basis(), at))
	m.multimesh.set_instance_custom_data(i, own)

## The fires and lamps of each place that are seen from another island: the great fires first, and none close by another.
func _lights(L: Array) -> Array:
	var o := []
	var all: Array = Village.fires + Village.lamps + Data.home().get("panes", [])
	if Things.fire and Waters.at_home(): all = [Things.fire] + all
	all.sort_custom(func(a, b): return _bright(a) > _bright(b))
	for q: Dictionary in L:
		if not q.k in ["smoke", "clamp", "camp", "fire"]: continue
		var mine := []
		for f: Dictionary in all:
			if mine.size() >= LIT: break
			var at := Vector3(f.x, f.y + (0.8 if f.has("size") and f.has("k") else 0.0), f.z)
			if Vector2(at.x - q.x, at.z - q.z).length() > 85.0 or (mine + o).any(func(m): return m[0].distance_to(at) < APART): continue
			var great := _bright(f)
			if f.has("high") and not great and Houses.room_at(f.x, f.z) != null: continue      # a hearth within
			mine.append([at, 4.2 if great else 2.0, 1.25 if great else 0.6])
		o += mine
	return o

static func _bright(f: Dictionary) -> int: return 1 if f.get("big") or f.get("high", 1.0) < 0.2 or not f.has("high") and f.get("size", 0.0) > 0.4 or f == Things.fire else 0

# ---------------------------------------------------------------- the clamp and the camp

## Charcoal burns under turf for days: a low heap that smokes, the wood for the next one, and nobody by it.
func _clamp(q: Dictionary) -> void:
	var y := Land.height(q.x, q.z)
	Things.put("charClamp", q.x, q.z, {"s": 1.5, "r": 1.35, "top": 1.3})
	Things.put("charPile", q.x + 3.1, q.z + 1.4, {"ry": 0.7})
	for i in 5:      # along the fall of the ground, each on what is under it: at the clamp's own height they hung (tests/footing.gd)
		var x: float = q.x - 3.0 + (i % 3) * 0.36 + (0.18 if i > 2 else 0.0)
		var up := Land.height(x, q.z - 2.6)
		var down := Land.height(x, q.z - 0.6)
		Things.put("timber", x, q.z - 1.6, {"ry": PI / 2.0 + 0.05 * (i - 2), "rz": atan2(up - down, 2.0), "y": minf((up + down) / 2.0, Land.height(x, q.z - 1.6)) + 0.02 + (0.17 if i > 2 else 0.0)})
	Things.put("stump_pine", q.x + 1.2, q.z - 3.6, {"ry": 1.0, "s": 0.8, "r": 0.35, "top": 0.35})
	Things.put("tarPot", q.x + 2.4, q.z - 0.6, {"ry": 0.4})
	Land.trodden(q.x, q.z, 2.9)
	for at: Vector2 in [Vector2(0.1, 0.0), Vector2(0.7, 0.5)]:
		var m := Flame.smoke(0.5, true)
		m.position = Vector3(q.x + at.x, y + 1.25 - at.length() * 0.4, q.z + at.y)
		m.visibility_range_end = 420.0
		add_child(m)

## A fire that is kept, two logs to sit on and the nets hung up: those whose it is are out in the boat. Meat is roasted at it as at any other.
func _camp(q: Dictionary) -> void:
	var y := Land.height(q.x, q.z)
	var f := {"id": "camp", "x": q.x, "y": y, "z": q.z, "k": 1.0, "size": 0.95, "big": false, "l": q.l, "high": 0.1}
	Village.fires.append(f)
	Things.put("campfire_base", q.x, q.z, {"r": 0.55, "top": 0.35})
	Things.put("logSeat", q.x + 1.9, q.z + 0.5, {"ry": 1.3, "s": 1.2, "r": 0.4, "top": 0.4})
	Things.put("logSeat", q.x - 0.7, q.z + 1.9, {"ry": -0.35, "s": 1.15, "r": 0.4, "top": 0.38})
	Things.put("netRack", q.x - 3.6, q.z - 2.4, {"ry": 0.5})
	Things.put("basket", q.x + 2.5, q.z - 0.8, {"ry": 0.4})
	Land.trodden(q.x, q.z, 2.0)
	Village.it._burn(Vector3(f.x, f.y + 0.1, f.z), f.size)
	Village.it._smokes(Vector3(f.x, f.y, f.z), 420.0)

# ---------------------------------------------------------------- the boats

func _boat(q: Dictionary, row: int) -> void:
	var c := {"x": float(q.x), "z": float(q.z), "a": fposmod(float(q.x) + float(q.z), TAU), "hung": 0.8, "row": row, "v": WAY, "boom": 0.0, "full": 0.6, "lit": false}
	c.s = Vessel.of("faering", {"sail_a": "bone", "pattern": "plain", "rail": "bare", "head": "curl"})
	add_child(c.s)
	c.b = Hull.new(Keels.hull("faering"), c.x + sin(c.a) * ROUND, c.z + cos(c.a) * ROUND, c.a + PI / 2.0)
	c.basket = Node3D.new()
	var iron: Node3D = Things.it.one("city_fireBasket_1")
	iron.scale = Vector3.ONE * 0.62
	c.basket.add_child(iron)
	var fire := Flame.make(0.42)
	fire.position.y = 0.80
	c.basket.add_child(fire)
	c.basket.position = Vector3(0.0, 0.10, 2.35)
	c.basket.visible = false
	c.s.add_child(c.basket)
	_put(_light, row, Vector3(0, -50, 0), Color(0, 0, 0))
	_boats.append(c)

func _crew() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 23
	for i in 2:
		var q := Folk.Soul.new()
		q.role = "fisher"
		var f := Fig.person(Folk._looks(q, rnd))
		f.visible = false
		add_child(f)
		_men.append(f)

func _tick(dt: float) -> void:
	var sky := Sky3.now
	if _smoke:
		_smoke.visible = not Sky3.under
		var c: Variant = sky.get("smoke")
		if c is Color: _smoke.material_override.set_shader_parameter("smoke_col", Vector3(c.r, c.g, c.b))
	if _light:
		var on: float = 0.0 if Sky3.under else maxf(sky.night, 0.7 * sky.dusk)
		_light.visible = on > 0.02
		_light.material_override.set_shader_parameter("uOn", on)
	if _boats.is_empty(): return
	var out := Ice.grown < 0.4 and not Sky3.under      # none on the ice
	var p: Vector3 = Main.it.hero.p if not Main.it.free_eye else Main.it.cam.global_position
	var near := -1
	var far := 1e9
	for i in _boats.size():
		var c: Dictionary = _boats[i]
		c.s.visible = out
		if not out:
			if c.b._blocks.size(): c.b.lie(false)
			continue
		var d := Vector2(c.b.x - p.x, c.b.z - p.z).length()
		_goes(c, d, dt)
		if d < far:
			far = d
			near = i
	if not out or far > SEEN: near = -1
	if near != _in:
		_in = near
		for f in _men:
			f.visible = near >= 0
			Man.way_off(f.man)
	if _in >= 0: _sit(_boats[_in], far, dt)

## Round and round over her ground under a slack sail; by night she lies with it rolled up and a fire in the bow. She lets him come alongside.
func _goes(c: Dictionary, d: float, dt: float) -> void:
	var b: Hull = c.b
	var night: bool = Sky3.now.night > 0.35
	c.v = move_toward(c.v, 0.0 if night or d < 24.0 else WAY, dt * 0.25)
	c.a += c.v / ROUND * dt
	b.v = c.v
	b.x = c.x + sin(c.a) * ROUND
	b.z = c.z + cos(c.a) * ROUND
	b.yaw = c.a + PI / 2.0
	var wind: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
	if d < 170.0: b.float_(dt)
	else:
		b.y = Waves.level(b.x, b.z)
		b.p = 0.03 * sin(Sky3.time * 0.9 + c.a)
		b.r = 0.05 * sin(Sky3.time * 0.7)
	if d < 60.0: b.shown(d)
	c.s.transform = b.at()
	c.hung = lerpf(0.0 if night else 0.85, c.hung, exp(-0.5 * dt))
	var from := wrapf(atan2(wind.x, wind.y) - b.yaw, -PI, PI)
	var pull := smoothstep(-0.75, 0.2, cos(from))
	c.boom = lerpf(clampf(from * 0.55, -0.85, 0.85), c.boom, exp(-0.6 * dt))
	c.full = lerpf(0.75 * pull, c.full, exp(-0.8 * dt))
	c.s.rig(c.hung, c.full, c.boom, 0.10, 0.6 * (1.0 - pull))
	c.s.tick(dt, d, wind)
	if night != c.lit:
		c.lit = night
		c.basket.visible = night
		if night: c.glow = Lights.source(Vector3.ZERO, 1.9, 14.0, Lights.FIRE, 0.0)
		else:
			Lights.drop(c.glow)
			_put(_light, c.row, Vector3(0, -50, 0), Color(0, 0, 0))
	if night:
		var at: Vector3 = c.basket.global_transform * Vector3(0, 1.05, 0)
		c.glow.at = at
		_put(_light, c.row, at, Color(0.0, 3.0, 0.95))
	if d > 60.0:
		if b._blocks.size(): b.lie(false)
	else: b.lie(true)

func _sit(c: Dictionary, d: float, dt: float) -> void:
	var b: Hull = c.b
	var T: Transform3D = c.s.transform
	var p: Vector3 = Main.it.hero.p
	for i in 2:
		var m := Man.of(_men[i])
		m.ask()
		m.rigid = true
		m.far = d > 45.0
		m.clip = "sit"
		m.rate = 0.5
		m.yaw = b.yaw - 0.15 if i == 0 else b.yaw + PI + 0.35
		m.p = T * (HELM if i == 0 else FORE)
		m.feet = DOWN
		m.tilt = -b.p if i == 0 else b.p
		m.roll = b.r if i == 0 else -b.r
		m.look = p + Vector3(0, 0.75 if Play.S.aboard else 1.5, 0) if d < 42.0 else null
		m.tick(dt)
	if d < CALL and Play.S.aboard and _called != int(Play.S.day.n) and Play.talk == null and not Rowers.on():      # one word over the water, once a day
		_called = int(Play.S.day.n)
		UI.speech("A fisherman", Rowers.words(true))
		Play.later(6.0, func(): if Play.talk == null: UI.speech(null))
