class_name Skylife
extends Node3D
## What goes on in the sky: the great stars in their figures, a falling star now and then, a rainbow across from the sun when a shower comes or goes, and the birds high up:
## gulls along the shore, geese in a skein, crows home to the wood at dusk, an eagle over the high ground. All of it seldom, none of it announced; it only passes.

## The sky turns about the north, 55 degrees up. A star by its hours and its degrees, as in the real sky.
const AX := Vector3(0, 0.8201, -0.5721)
const SO := Vector3(0, 0.5721, 0.8201)
## Which part of the heavens stands in the south at midnight, in hours: each season has its own figures.
const SEASON := {"spring": 13.0, "summer": 18.6, "autumn": 0.8, "winter": 6.2}
## Hours, degrees, how faint, red. What folk call them (Lorne, LD; the canon has no stars; all are old Norse names or later ones of the north): the Wain (the Great Bear), the leading star (at the pole
## itself: a man at sea steers by it), Frigg's distaff (Orion's belt), Thjazi's eyes (Castor and Pollux), Loki's brand (Sirius), the winter road (the Milky Way). Said in line.folk.stars.
const FIG := [[0, 90, 1.6], [11.06, 61.75, 1.8], [11.03, 56.38, 2.3], [11.9, 53.69, 2.4], [12.26, 57.03, 3.0], [12.9, 55.96, 1.8], [13.4, 54.93, 2.1], [13.79, 49.31, 1.9], [14.85, 74.16, 2.1], [15.35, 71.83, 3], [16.29, 75.76, 4.4], [15.73, 77.79, 4.2], [16.77, 82.04, 4.2], [17.54, 86.59, 4.3], [0.15, 59.15, 2.3], [0.68, 56.54, 2.2], [0.95, 60.72, 2.2], [1.43, 60.24, 2.7], [1.91, 63.67, 3.3], [5.92, 7.41, 0.5, 1], [5.24, -8.2, 0.1], [5.42, 6.35, 1.6], [5.53, -0.3, 2.1], [5.6, -1.2, 1.7], [5.68, -1.94, 1.8], [5.8, -9.67, 2.1], [20.69, 45.28, 1.2], [20.37, 40.26, 2.2], [20.77, 33.97, 2.5], [19.75, 45.13, 2.9], [19.51, 27.96, 3], [18.62, 38.78, 0], [18.83, 33.36, 3.5], [18.98, 32.69, 3.2], [19.85, 8.87, 0.8], [19.77, 10.61, 2.7], [19.92, 6.41, 3.7], [14.26, 19.18, 0, 1], [14.75, 27.07, 2.4], [15.26, 33.31, 3.5], [15.03, 40.39, 3.5], [14.53, 38.31, 3], [13.91, 18.4, 2.7], [15.58, 26.71, 2.2], [15.46, 29.11, 3.7], [15.71, 26.3, 3.8], [15.83, 26.07, 4.3], [13.42, -11.16, 1], [10.14, 11.97, 1.4], [10.33, 19.84, 2], [11.82, 14.57, 2.1], [11.24, 20.52, 2.6], [7.58, 31.89, 1.6], [7.76, 28.03, 1.1, 1], [5.28, 46, 0.1], [5.99, 44.95, 1.9], [5.99, 37.21, 2.6], [4.95, 33.17, 2.7], [4.6, 16.51, 0.85, 1], [5.44, 28.61, 1.65], [3.79, 24.11, 2.9], [3.763, 24.3, 3.7], [3.76, 23.7, 3.8], [3.82, 23.95, 3.6], [3.74, 24.1, 4], [6.75, -16.72, -1], [7.65, 5.22, 0.4], [23.08, 15.21, 2.5], [23.06, 28.08, 2.4], [0.22, 15.18, 2.8], [0.14, 29.09, 2.1], [1.16, 35.62, 2.1], [2.07, 42.33, 2.1], [3.41, 49.86, 1.8], [3.14, 40.96, 2.1], [2.12, 23.46, 2], [16.49, -26.43, 1, 1], [17.58, 12.56, 2.1], [16.5, 21.49, 2.8], [17.25, 24.84, 3.1], [17.0, 30.93, 3.5]]
const FLOCK := 40
## The kinds, in the order the shader has their colours: size, neck, breadth of the wing, beats, how far they beat.
const KIND := {"goose": [0, 1.25, 0.42, 0.85, 5.2, 0.34], "crow": [1, 0.80, 0.04, 1.15, 7.4, 0.42], "eagle": [2, 1.9, 0.10, 1.55, 2.6, 0.10], "gull": [3, 0.98, 0.10, 0.82, 5.6, 0.42], "swallow": [4, 0.20, 0.02, 0.62, 14.0, 0.55]}
const COLOURS := [["#5d5046", "#26211f"], ["#1b1b22", "#101015"], ["#51392a", "#241a15"], ["#e4e6e6", "#23252a"], ["#1d2740", "#12141f"]]

static var it: Skylife
var stars: ShaderMaterial
var bow: MeshInstance3D
var fall: MeshInstance3D
var birds: MultiMesh
var _buf := PackedFloat32Array()
var _n := 0
var geese := {}
var crows := {}
var eagle := {}
var star := {}
var gulls := []
var swallows := []
var _sw_c := Vector3.ZERO
var _sw_to := Vector3.ZERO
var _sw_t := 0.0
var _sw_on := false
var next := {"geese": 70.0, "star": 40.0, "eagle": 25.0}
var _crow_day := -1
var _gull_t := 0.0

static func dir_of(h: float, deg: float) -> Vector3:
	var a := -h / 24.0 * TAU
	var d := deg_to_rad(deg)
	return Vector3(-sin(a) * cos(d), 0, 0) + AX * sin(d) + SO * (cos(a) * cos(d))

## The pole of the Milky Way.
static func GAL() -> Vector3: return dir_of(12.857, 27.13)

func start() -> void:
	it = self
	_stars()
	_bow()
	_birds()

func _far(m: Mesh, file: String, priority: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/%s.gdshader" % file)
	mat.render_priority = priority
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _stars() -> void:
	var R := Clouds.Dice.new(1207)
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var u2 := PackedVector2Array()
	var col := PackedColorArray()
	var ix := PackedInt32Array()
	var add := func(d: Vector3, mag: float, red: bool) -> void:
		var i := p.size()
		var own := R.roll()
		var c := Color(1, 0.76, 0.52) if red else Color(1, 0.90, 0.74) if mag > 3.0 and R.roll() < 0.3 else Color(0.80, 0.89, 1)
		for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			p.append(d)
			uv.append(q)
			u2.append(Vector2(mag, own))
			col.append(c)
		ix.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	for f in FIG: add.call(dir_of(f[0], f[1]), float(f[2]), f.size() > 3)
	var n := 0
	var g := GAL()
	for i in 9000:
		if n >= 330: break
		var z := R.roll() * 2.0 - 1.0
		var a := R.roll() * TAU
		var q := sqrt(1.0 - z * z)
		var d := Vector3(cos(a) * q, z, sin(a) * q)
		if absf(d.dot(g)) > 0.10 + 0.9 * R.roll() * R.roll() * 1.6: continue
		add.call(d, 3.4 + 1.9 * sqrt(R.roll()), false)
		n += 1
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = u2
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	stars = _far(m, "stars", -109).material_override
	Clouds.mats.append(stars)

func _bow() -> void:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for ring in [[39.2, 43.4, 0.0], [49.8, 54.5, 1.0]]:
		var b := p.size()
		for i in 181:
			var a := i / 180.0 * TAU
			for k in 2:
				var q := deg_to_rad(ring[k])
				p.append(Vector3(cos(a) * sin(q), sin(a) * sin(q), cos(q)) * 2150.0)
				uv.append(Vector2(1.0 - k if ring[2] > 0.5 else float(k), ring[2] + minf(i / 180.0, 0.9999)))
			if i:
				var k := b + i * 2
				ix.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	bow = _far(m, "bow", -90)
	bow.visible = false
	arr = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	fall = _far(m, "falling", -108)
	fall.visible = false

func _birds() -> void:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var v := func(x: float, y: float, z: float, k: float) -> int:
		p.append(Vector3(x, y, z))
		uv.append(Vector2(k, 0.45))
		return p.size() - 1
	var a: int = v.call(0, 0, 0.40, 2)
	var b: int = v.call(0, 0.01, -0.42, 0)
	var l: int = v.call(-0.075, 0, 0.02, 0)
	var r: int = v.call(0.075, 0, 0.02, 0)
	var t: int = v.call(0, 0.07, 0.02, 0)
	var u: int = v.call(0, -0.08, 0.02, 0)
	ix.append_array([a, t, r, a, l, t, a, r, u, a, u, l, b, r, t, b, t, l, b, u, r, b, l, u])
	ix.append_array([v.call(0, 0.012, -0.28, 0), v.call(-0.12, 0.01, -0.60, 0), v.call(0.12, 0.01, -0.60, 0)])
	for s: float in [-1.0, 1.0]:
		var f := []
		for q in [[0.05, 0.17, -0.15], [0.50, 0.23, -0.14], [0.86, 0.09, -0.11], [1.0, -0.05, -0.10]]: f.append([v.call(s * q[0], 0.02, q[1], 1), v.call(s * q[0], 0.02, q[2], 1)])
		for i in 3: ix.append_array([f[i][0], f[i][1], f[i + 1][0], f[i][1], f[i + 1][1], f[i + 1][0]])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	birds = MultiMesh.new()
	birds.transform_format = MultiMesh.TRANSFORM_3D
	birds.mesh = m
	birds.instance_count = FLOCK
	birds.visible_instance_count = 0
	birds.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	_buf.resize(FLOCK * 12)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/bird.gdshader")
	var c1 := PackedVector3Array()
	var c2 := PackedVector3Array()
	for c in COLOURS:
		c1.append(Sky3.hex(c[0]))
		c2.append(Sky3.hex(c[1]))
	c1.append(Vector3.ZERO)
	c2.append(Vector3.ZERO)
	mat.set_shader_parameter("uBody", c1)
	mat.set_shader_parameter("uTip", c2)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = birds
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _put(k: String, at: Vector3, way: Vector3, bank: float, flap: float) -> void:
	if _n >= FLOCK: return
	var K: Array = KIND[k]
	var i := _n * 12
	for v in [at.x, at.y, at.z, K[1], way.x, way.y, way.z, bank, flap, K[2], K[3], float(K[0])]:
		_buf[i] = v
		i += 1
	_n += 1

# ---- what may come by. A test calls these itself

## A skein: a V, one arm longer; over in a minute. way: 0 north, PI south.
func call_geese(p: Vector3, way: float) -> void:
	var a := way + (randf() - 0.5) * 0.5
	var off := (randf() - 0.5) * 220.0
	var d := Vector3(sin(a), 0, -cos(a))
	var l := []
	for i in 11 + int(randf() * 5.0):
		l.append({"s": 0.0 if i == 0 else 1.0 if i % 3 else -1.0, "k": 0.0 if i == 0 else float(i - i / 3) if i % 3 else i / 3.0, "p": randf() * TAU, "j": randf()})
	geese = {"t": 0.0, "d": d, "at": Vector3(p.x, 0, p.z) - d * 520.0 + Vector3(-d.z, 0, d.x) * off + Vector3.UP * (maxf(p.y, 8.0) + 75.0 + randf() * 45.0), "l": l}

func call_crows(p: Vector3) -> void:
	var a := randf() * TAU
	var d := Vector3(sin(a), 0, -cos(a))
	var l := []
	for i in 12 + int(randf() * 6.0): l.append({"x": (randf() - 0.5) * 46.0, "z": (randf() - 0.5) * 60.0, "y": (randf() - 0.5) * 11.0, "p": randf() * TAU, "w": 0.7 + randf() * 0.5})
	crows = {"t": 0.0, "d": d, "at": p - d * 300.0 + Vector3(-d.z, 0, d.x) * (randf() - 0.5) * 90.0 + Vector3.UP * (26.0 + randf() * 12.0), "l": l}

func call_eagle(p: Vector3) -> void:
	var top := -1.0
	var b := p
	for i in 90:
		var a := i * 2.4
		var r := 60.0 + i * 2.4
		var h := Land.height(p.x + sin(a) * r, p.z + cos(a) * r)
		if h > top:
			top = h
			b = Vector3(p.x + sin(a) * r, 0, p.z + cos(a) * r)
	if top > 5.0: eagle = {"t": 0.0, "at": b + Vector3.UP * (top + 48.0 + randf() * 20.0), "a": randf() * TAU, "r": 26.0 + randf() * 16.0, "live": 100.0 + randf() * 60.0}

## Tells whether they are out, and has them all here at once.
func call_swallows(p: Vector3) -> void:
	print("swallows: ", "out" if _sw_on else "none", ", %.0f m off, a meadow here: %s" % [_sw_c.distance_to(p), _meadow(p)])
	for q in swallows: q.g = 1.0
	_sw_c = p
	_sw_to = p

## A falling star, somewhere before the eye: one behind him is seen by nobody.
func call_star() -> void:
	var e: Vector3 = -Main.it.cam.global_basis.z
	var a := atan2(e.z, e.x) + (randf() - 0.5) * 1.5
	var A := Vector3(cos(a), 0.34 + randf() * 0.4, sin(a)).normalized()
	var s := Vector3(-sin(a), 0, cos(a)) * (1.0 if randf() < 0.5 else -1.0)
	star = {"t": 0.0, "A": A, "B": (A + s * (0.30 + 0.25 * randf()) + Vector3(0, -0.22 - 0.15 * randf(), 0)).normalized()}

func tick(dt: float, _jump: bool) -> void:
	var N := Sky3.now
	stars.set_shader_parameter("uStar", N.star)
	stars.set_shader_parameter("uMoonP", N.moonP)
	stars.set_shader_parameter("uMoonF", N.moonF)
	bow.visible = N.bow > 0.01 and not Sky3.under
	if bow.visible:
		(bow.material_override as ShaderMaterial).set_shader_parameter("uK", N.bow)
		bow.basis = Basis(Quaternion(Vector3(0, 0, 1), -N.sunP))
	_n = 0
	if not Main.it or not Main.it.hero or Sky3.under:
		birds.visible_instance_count = 0
		return
	var p: Vector3 = Main.it.hero.p
	var t := Sky3.hour
	var T := Sky3.time
	var fair: bool = N.rain < 0.05 and N.snow < 0.3 and N.mist < 0.4 and N.wind < 1.6
	var closed: bool = N.hid > 0.2 or Weather.F1 > 0.0 and Weather.F2 < 0.0
	if geese.is_empty() and fair and Sky3.season != "winter" and t > 7.0 and t < 20.5:
		next.geese -= dt
		if next.geese < 0.0:
			next.geese = (200.0 if Sky3.season != "summer" else 500.0) + randf() * 220.0
			call_geese(p, 0.0 if Sky3.season == "spring" else PI if Sky3.season == "autumn" else randf() * TAU)
	if crows.is_empty() and N.rain < 0.3 and t > 19.7 and t < 20.9 and _crow_day != Sky3.day:
		_crow_day = Sky3.day
		call_crows(p)
	if eagle.is_empty() and fair and t > 8.5 and t < 18.5:
		next.eagle -= dt
		if next.eagle < 0.0:
			next.eagle = 150.0 + randf() * 200.0
			call_eagle(p)
	if star.is_empty() and N.night > 0.9 and not closed and N.mist < 0.3:
		next.star -= dt
		if next.star < 0.0:
			next.star = 90.0 + randf() * 150.0
			call_star()
	if geese: _fly_geese(dt, T)
	if crows: _fly_crows(dt, T)
	if eagle: _fly_eagle(dt, T)
	_fly_gulls(dt, T, p)
	_fly_swallows(dt, T, p)
	if star: _fall_star(dt)
	birds.visible_instance_count = _n
	if _n: birds.buffer = _buf

func _fly_geese(dt: float, T: float) -> void:
	var g := geese
	g.t += dt
	var d: Vector3 = g.d
	var side := Vector3(-d.z, 0, d.x)
	for q in g.l:
		var lag: float = q.k * 4.2 + (q.j - 0.5) * 1.1
		var out: float = q.s * q.k * 3.2 + sin(T * 0.5 + q.p) * 0.35
		_put("goose", g.at + d * (15.0 * g.t - lag) + side * out + Vector3.UP * (sin(g.t * 0.25) * 3.0 + sin(T * 0.7 + q.p) * 0.4), d, 0.0, sin(T * 5.2 - q.k * 0.55 + q.j * 0.8) * 0.34)
	if g.t > 10.0 and g.t < 62.0 and int(g.t / 8.5) != int((g.t - dt) / 8.5) and Sky3.now.rain < 0.6: Snd.at("geese", g.at + d * 15.0 * g.t, 1.0)
	if g.t > 72.0: geese = {}

func _fly_crows(dt: float, T: float) -> void:
	var g := crows
	g.t += dt
	var d: Vector3 = g.d
	var side := Vector3(-d.z, 0, d.x)
	for q in g.l:
		var w: float = T * 0.31 * q.w + q.p
		var at: Vector3 = g.at + d * (8.5 * g.t + q.z) + side * (q.x + sin(w) * 7.0)
		at.y = maxf(at.y + q.y + sin(T * 0.5 + q.p) * 2.2, Land.height(at.x, at.z) + 17.0)
		var turn := cos(w) * 0.25
		_put("crow", at, d + side * turn + Vector3.UP * 0.06 * cos(T * 0.5 + q.p), -turn * 0.7, sin(T * 7.4 * q.w + q.p * 3.0) * 0.42)
	if randf() < dt * 0.25 and not Ch1.riting(): Snd.at("crow", g.at + d * 8.5 * g.t, 1.4)
	if g.t > 75.0: crows = {}

func _fly_eagle(dt: float, T: float) -> void:
	var g := eagle
	g.t += dt
	var k: float = Sky3.ss(0.0, 26.0, g.t) * (1.0 - Sky3.ss(g.live - 26.0, g.live, g.t))
	var r: float = g.r + (1.0 - k) * 620.0
	g.a += 8.5 / maxf(g.r, r * 0.35) * dt
	var beat := Sky3.ss(0.86, 0.95, sin(T * 0.23 + g.r))
	_put("eagle", g.at + Vector3(cos(g.a) * r, (1.0 - k) * 90.0 + sin(T * 0.17) * 4.0, sin(g.a) * r), Vector3(-sin(g.a), 0, cos(g.a)), -0.30 * k, 0.07 + sin(T * 5.2) * 0.30 * beat)
	if g.t > g.live: eagle = {}

## Gulls: they hang over the shore he is nearest to, each on a round of its own, gliding more than they beat; they sit out a storm and the night.
func _fly_gulls(dt: float, T: float, p: Vector3) -> void:
	var N := Sky3.now
	if gulls.is_empty():
		for i in 9: gulls.append({"c": Vector3(p.x, 0, p.z), "to": Vector3(p.x, 0, p.z), "r": 9.0 + randf() * 22.0, "h": 6.0 + randf() * 12.0, "w": (0.17 + randf() * 0.12) * (-1.0 if randf() < 0.5 else 1.0), "a": randf() * TAU, "p": randf() * TAU, "g": 0.0, "on": true})
	_gull_t -= dt
	if _gull_t < 0.0:
		_gull_t = 2.5
		for q in gulls:   # one whose round lies too far off, or too far inland, finds the shore again
			var c: Vector3 = q.to
			if Vector2(c.x - p.x, c.z - p.z).length() < 130.0 and absf(Land.coast(c.x, c.z)) < 26.0: continue
			q.on = false
			for i in 14:
				var a := randf() * TAU
				var r := 18.0 + randf() * 95.0
				var x := p.x + sin(a) * r
				var z := p.z + cos(a) * r
				if absf(Land.coast(x, z) + 6.0) < 16.0:
					q.to = Vector3(x, 0, z)
					q.on = true
					break
	var up := (1.0 - Sky3.ss(0.35, 0.7, N.night)) * (1.0 - Sky3.ss(0.8, 1.0, N.rain)) * (1.0 - Sky3.ss(0.7, 0.9, N.snow)) * (1.0 if Deep.dread() < 0.05 else 0.0)
	for q in gulls:
		q.g = move_toward(q.g, 1.0 if q.on and up > 0.5 else 0.0, dt / 9.0)
		if q.g < 0.01:
			q.c = q.to
			continue
		var gap: Vector3 = q.to - q.c
		q.c += gap.limit_length(5.0 * dt)
		q.a += q.w * dt * (1.0 + 0.3 * sin(T * 0.13 + q.p))
		var r: float = q.r + (1.0 - q.g) * 260.0
		var at: Vector3 = q.c + Vector3(cos(q.a) * r, q.h + sin(T * 0.31 + q.p) * 2.2 + (1.0 - q.g) * 45.0, sin(q.a) * r * 0.8)
		at.y = maxf(at.y, maxf(Land.height(at.x, at.z), 0.0) + 5.0)
		var glide := sin(T * 0.7 + q.p * 3.0) > -0.15
		q.f = lerpf(q.get("f", 0.0), 0.0 if glide else 1.0, minf(1.0, dt * 3.0))
		var s := signf(q.w)
		_put("gull", at, Vector3(-sin(q.a) * s, 0.0, cos(q.a) * 0.8 * s), -0.30 * s, lerpf(0.12 + 0.04 * sin(T * 1.7 + q.p), sin(T * 8.0 + q.p) * 0.42, q.f))

func _fall_star(dt: float) -> void:
	star.t += dt
	var u: float = star.t / 0.85
	var h := minf(1.0, u * 1.15)
	var m: ShaderMaterial = fall.material_override
	m.set_shader_parameter("A", (star.A as Vector3).lerp(star.B, maxf(0.0, h - 0.34)).normalized())
	m.set_shader_parameter("B", (star.A as Vector3).lerp(star.B, h).normalized())
	m.set_shader_parameter("uK", Sky3.ss(0.0, 0.12, u) * (1.0 - Sky3.ss(0.62, 1.0, u)))
	fall.visible = u < 1.0
	if u >= 1.0: star = {}

## Swallows: five or so, low over the open meadow he is in, from late spring to early autumn, by day and in fair weather. Each hunts along a loop of its
## own that never comes back quite the same, tips far over in the turns, beats a few times and glides; now and then one goes up high. Before rain they fly lower.
func _fly_swallows(dt: float, T: float, p: Vector3) -> void:
	var N := Sky3.now
	if swallows.is_empty():
		for i in 5: swallows.append({"o": randf() * 400.0, "w": 0.52 + randf() * 0.16, "r": 13.0 + randf() * 9.0, "h": 1.3 + randf() * 1.6, "g": 0.0, "at": Vector3.ZERO, "d": Vector3.FORWARD, "b": 0.0, "f": 0.0})
	_sw_t -= dt
	if _sw_t < 0.0:
		_sw_t = 2.0
		_sw_on = false
		if N.night < 0.35 and N.rain < 0.12 and N.snow < 0.1 and N.wind < 1.7 and Sky3.season in ["summer", "spring"] and not Sky3.under and Deep.dread() < 0.05:
			if _sw_c == Vector3.ZERO or Vector2(_sw_c.x - p.x, _sw_c.z - p.z).length() > 46.0 or not _meadow(_sw_c):   # another meadow
				for i in 10:
					var a := randf() * TAU
					var q := p + Vector3(sin(a), 0, cos(a)) * (6.0 + randf() * 30.0)
					if _meadow(q):
						_sw_to = q
						_sw_on = true
						break
			else: _sw_on = true
	if _sw_c == Vector3.ZERO or _sw_c.distance_to(_sw_to) > 140.0:   # he has come far: they are others
		_sw_c = _sw_to
		for q in swallows: q.g = 0.0
	_sw_c = _sw_c.move_toward(_sw_to, 6.0 * dt)
	for q in swallows:
		q.g = move_toward(q.g, 1.0 if _sw_on else 0.0, dt / 7.0)
		if q.g < 0.01: continue
		var u: float = T * q.w + q.o
		var far: float = q.r * (1.0 + (1.0 - q.g) * 7.0)
		var c := _sw_c + Vector3(sin(q.o) * 7.0, 0, cos(q.o * 1.7) * 7.0)
		var at := c + Vector3(sin(u) + 0.42 * sin(u * 1.93 + q.o), 0, cos(u * 0.87 + q.o) + 0.38 * sin(u * 2.21)) * far
		for o: Vector3 in [p, Main.it.cam.global_position]:   # they keep clear of him and of the eye
			var gap := Vector2(at.x - o.x, at.z - o.z)
			var l := maxf(gap.length(), 0.01)
			if l < 5.0:
				gap *= (3.0 + l * 0.4) / l - 1.0
				at += Vector3(gap.x, 0, gap.y)
		var up: float = q.h + 1.5 * maxf(0.0, sin(u * 0.61 + q.o)) + 6.5 * pow(maxf(0.0, sin(u * 0.23 + q.o * 2.0)), 6.0) + (1.0 - q.g) * 16.0
		at.y = lerpf(q.at.y, maxf(Land.height(at.x, at.z), 0.0) + up, minf(1.0, dt * 2.6)) if q.at != Vector3.ZERO else Land.height(at.x, at.z) + up
		var v: Vector3 = at - q.at
		if q.at != Vector3.ZERO and v.length() > 0.001 and dt > 0.0:
			var d: Vector3 = v.normalized()
			var turn: float = (q.d.x * d.z - q.d.z * d.x) / dt
			q.b = lerpf(q.b, clampf(-turn * 0.42, -1.15, 1.15), minf(1.0, dt * 7.0))
			q.d = d
		q.at = at
		q.f = lerpf(q.f, 0.0 if sin(u * 2.7 + q.o) > 0.1 else 1.0, minf(1.0, dt * 6.0))
		_put("swallow", at, q.d, q.b, lerpf(-0.10, sin(T * 38.0 + q.o) * 0.55, q.f))

## Open grass, room to hunt: no wood over it nor round it, no shore.
static func _meadow(q: Vector3) -> bool:
	if Land.coast(q.x, q.z) < 9.0 or Land.height(q.x, q.z) > 30.0: return false
	var many := 0
	for o in [Vector2.ZERO, Vector2(10, 0), Vector2(-10, 0), Vector2(0, 10), Vector2(0, -10)]: many += Things.near(q.x + o.x, q.z + o.y).size()
	return many < 5
