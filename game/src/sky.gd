class_name Sky3
extends Node3D
## The light of the hour, the sky and the clouds: a table of the browser version's first day, a row each quarter of an hour, read between its rows.

const GLOBALS := {"sunDir": "uSunD", "sunCol": "uSunC", "sunP": "uSunP", "skyTop": "uTop", "skyHor": "uHor", "fogC": "uFogC", "glow": "uGlow", "belt": "uBelt", "bounce": "uBounce", "sun": "uSunI", "hs": "uHemS", "hg": "uHemG"}
const CLOUD := ["uLs", "uBs", "uUs", "uLf", "uBf", "uUf", "uSd"]
const WD := Vector2(0.9162, 0.4008)
const WIDE := 2000.0
const H := 260.0
const GREAT := [0, 1, 2]
const SMALL := [3, 4, 5, 6]

var hour := 9.0
var pace := 24.0 / 1500.0   ## hours a second: a day is twenty-five minutes
var rows := []
var now := {}
var sun: DirectionalLight3D
var dome: MeshInstance3D
var sky_mat: ShaderMaterial
var cards: MultiMesh
var cloud_mat: ShaderMaterial
var sea_mat: ShaderMaterial
var list := []
var drift := Vector2.ZERO
var time := 0.0
var _turn := 0

static func ss(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func start(info: Dictionary) -> void:
	for r: Dictionary in info.sky:
		var o := {}
		for k in r:
			var v = r[k]
			if v is Array and v.size() == 3: o[k] = Vector3(v[0], v[1], v[2])
			elif v is Array and v.size() == 4: o[k] = Vector4(v[0], v[1], v[2], v[3])
			elif v is float: o[k] = v
		rows.append(o)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 120.0
	sun.directional_shadow_split_1 = 0.09
	sun.directional_shadow_split_2 = 0.24
	sun.directional_shadow_split_3 = 0.5
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.05
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.0
	add_child(sun)
	dome = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 2300.0
	s.height = 4600.0
	s.radial_segments = 48
	s.rings = 32
	dome.mesh = s
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("uStr", Data.picture("tex_strokes.bin", 512, 512, Image.FORMAT_RGBA8))
	sky_mat.set_shader_parameter("uGal", Vector3(-0.198, -0.1224, -0.972))
	sky_mat.render_priority = -110   # before the clouds: the engine draws what writes no depth among the see-through things
	dome.material_override = sky_mat
	dome.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	_clouds(info)
	tick(0.0, true)

func _clouds(info: Dictionary) -> void:
	for q in info.cloudList:
		list.append(q)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	cards = MultiMesh.new()
	cards.transform_format = MultiMesh.TRANSFORM_3D
	cards.mesh = m
	cards.instance_count = list.size()
	cards.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	cloud_mat = ShaderMaterial.new()
	cloud_mat.shader = load("res://shaders/cloud.gdshader")
	cloud_mat.render_priority = -100
	cloud_mat.set_shader_parameter("uAt", Data.picture("tex_clouds.bin", 2048, 1024, Image.FORMAT_RGBA8))
	var cells: Array[Vector4] = []
	for c in info.cells: cells.append(Vector4(c[0], c[1], c[2], c[3]))
	cloud_mat.set_shader_parameter("uCell", cells)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = cards
	mi.material_override = cloud_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _put(name: String, v: Variant) -> void:
	RenderingServer.global_shader_parameter_set(name, v)

func tick(dt: float, jump := false) -> void:
	time += dt
	hour = fposmod(hour + dt * pace, 24.0)
	var u := hour * 4.0
	var i := int(u) % 96
	var f := u - floorf(u)
	var a: Dictionary = rows[i]
	var b: Dictionary = rows[(i + 1) % 96]
	for k in a:
		var va = a[k]
		var vb = b.get(k, va)
		if k == "sunDir" or k == "uSd" or k == "sunP" or k == "moonP":
			now[k] = va if va.dot(vb) < 0.5 else va.lerp(vb, f).normalized()   # from the sun to the moon in one step, when neither lights much
		elif k == "moonF" or k == "star":
			now[k] = lerp_angle(va, vb, f)
		else:
			now[k] = lerp(va, vb, f)
	for k in GLOBALS:
		_put(GLOBALS[k], now[k])
	_put("uTime", time)
	_put("uNight", now.night)
	_put("uGk", now.gk)
	_put("uFogD", now.fogD)
	_put("uShade", now.wx.z)
	_put("uSea", 1.0)
	var w := 1.0 + 0.18 * sin(time * 0.31) + 0.10 * sin(time * 0.83)
	_put("uWind", Vector2(0.80, 0.35) * w)
	drift -= Vector2(0.92, 0.40) * 4.8 * dt
	_put("uCs", drift)
	var d: Vector3 = now.sunDir
	sun.basis = Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT)
	for p in [["uMoonP", "moonP"], ["uMoonF", "moonF"], ["uStar", "star"], ["uGlint", "glint"], ["uHs", "uHs"], ["uHf", "uHf"]]:
		sky_mat.set_shader_parameter(p[0], now[p[1]])
	sky_mat.set_shader_parameter("uHk", Vector2(now.uHk.x, now.uHk.y))
	sky_mat.set_shader_parameter("uDr", time * 4.8 / 260.0)
	for n in CLOUD:
		cloud_mat.set_shader_parameter(n, now[n])
	if sea_mat:
		sea_mat.set_shader_parameter("uGlint", now.glint)
	_turn -= 1
	if _turn < 0 or jump:
		_cards(dt * 4.0 if not jump else 0.0, jump)
		_turn = 3

## The day's own clouds go with the wind on a deck; the far banks stand on the horizon.
func _cards(dt: float, jump: bool) -> void:
	var tall := 0.62 + 0.55 * ss(7.5, 14.5, hour) * (1.0 - ss(16.5, 20.5, hour))
	var many := (0.55 + 0.45 * ss(7.0, 12.0, hour)) * (1.0 - 0.45 * ss(18.5, 21.5, hour))
	var step := WD * 4.8 * dt
	var out := []
	for q: Dictionary in list:
		var v: Array
		if q.k == "fair":
			q.x += step.x
			q.z += step.y
			if q.x > WIDE: q.x -= 2.0 * WIDE
			if q.z > WIDE: q.z -= 2.0 * WIDE
			q.ph = fmod(q.ph + dt / q.per, 1.0)
			var y: float = H * q.y
			var e: float = y / Vector3(q.x, y, q.z).length()
			var want := ss(0.0, 0.10, 19.0 / 64.0 * many - q.r) * (1.0 - ss(0.80, 0.95, e)) * (1.0 - ss(1600.0, 1980.0, maxf(absf(q.x), absf(q.z)))) * ss(0.0, 0.16, q.ph) * (1.0 - ss(0.84, 1.0, q.ph))
			q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.25))
			var big: bool = q.c < 1.0
			var cell: int = GREAT[int(q.c * 37.0) % 3] if big else SMALL[int(q.c * 41.0) % 4]
			var w: float = 330.0 * q.sz * 1.55
			v = [q.x, y, q.z, q.g, w / 2.0, w * 0.62 * (0.55 + 0.45 * 1.15 * tall) * (0.8 + 0.2 * tall), cell, q.fl, 0.0, 0.0, 1.0, q.sd]
		else:
			var want := ss(0.0, 0.15, 0.75 - q.r * 0.9)
			q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.4))
			q.a += dt * 0.00035 * (0.6 if q.far else 1.0)
			v = [sin(q.a) * 2100.0, q.b * 2100.0, -cos(q.a) * 2100.0, q.g, q.w * 1050.0, q.h * 2100.0 * (0.75 + 0.35 * tall), q.cell, q.fl, 0.0, 0.42 if q.far else 0.24, 1.0, q.sd]
		if v[3] > 0.01:
			out.append(v)
	out.sort_custom(func(p, r): return p[0] * p[0] + p[1] * p[1] + p[2] * p[2] > r[0] * r[0] + r[1] * r[1] + r[2] * r[2])
	var buf := PackedFloat32Array()
	for v in out:
		for n in v: buf.append(n)
	buf.resize(list.size() * 12)
	cards.buffer = buf
	cards.visible_instance_count = out.size()
