class_name Ice
extends Node3D
## Winter: the sea freezes and carries him, with danger (Robin, 2026-11-10 and 14; docs/ice.md has the rules, the 2D game's numbers are kept). Thick and white by every shore, thinner and
## clearer further out, open past home water; white ridges wind over the thin ice and are thick enough to walk; long open leads lie across the far of it; lakes are thick at the rim, rivers thin.
## Thin ice strains while he moves, creaks three times, and gives way. Standing is safe. The same sum is drawn by shaders/ice.gdshaderinc.
##   Ice.at(x, z)    how thick it is there, 0 to 1; 0: open water, a hole, or no winter
##   Ice.y(x, z)     how high its face lies (only where at() is over 0)
##   Ice.step(dt, p, speed, heavy, on) -> what happened: [{"k": "creak", "lvl": 1..3}, {"k": "break", "x", "z"}]
##   Ice.swim_to(x, z) -> "water", "ice" (it holds: he climbs out) or "break" (too thin: it broke before him)
##   Ice.cut(x, z)   a hole for fishing; Ice.morning() the night's frost heals it all

const T := 1.5                                  ## a tile of the 2D game, metres
const DEF := {"near": 5.0, "far": 38.0, "far_th": 0.30, "vein": 21.0, "vein_w": 0.12, "vein_lift": 0.62, "patch": 45.0, "patch_k": 0.16, "lead": 33.0, "lead_at": 0.80, "lead_from": 0.5,
	"lake_mid": 0.46, "river": 0.36, "open": 0.1, "safe": 0.6, "rate": 0.74, "pow": 1.5, "ease": 0.11, "ease_thick": 0.45, "still_after": 0.4,
	"creep": 0.5, "creep_v": 2.0, "run_v": 5.2, "run": 3.0, "heavy": 2.0, "leap_v": 9.6, "leap": 0.28, "weak": 1.5, "creak": [0.3, 0.55, 0.8], "warn": 0.45, "hole": 0.92, "edge": 0.60, "climb": 0.3, "climb_s": 0.45, "cell": 1.5,
	"cold": 8.0, "cold_rate": 2.5}              ## cold: the health a fall costs at once, and a second for as long as he is in the winter water (for whoever moves him)
const LAT := 128                                ## the noise: random numbers on a lattice, the same for the card and for him
const HOLES := 12

static var it: Ice
static var grown := 0.0                         ## how much of winter's ice there is on the sea, 0 to 1
static var lakes := 0.0                         ## and on lakes and rivers: the same, but where the sea never freezes (Waters.it.sea_ice)
static var holes: Array = []                    ## [x, z, radius, age]
static var strain := 0.0
static var _lvl := 0
static var _since := 9.0                       ## seconds since it last creaked: whoever runs is warned three times before it goes, each `warn` seconds after the last
static var _still := 0.0
static var _fast := false
static var _weak := {}                          ## where it has cracked: cell -> how much
static var _D := PackedFloat32Array()           ## how far the nearest land is, metres, on the coarse map of all home water
static var _L := PackedFloat32Array()
static var _job := -1
static var _mat: ShaderMaterial
static var _fmat: ShaderMaterial                ## the lakes' ice
static var _crack: ShaderMaterial
static var _marks: Array = []
static var _day := -1
static var _tex: ImageTexture

static func start() -> void:
	it = Ice.new()
	Main.it.add_child(it)
	set_to(0.0)
	_marks = []          # those of a world set up before this one went with it
	morning()
	var r := RandomNumberGenerator.new()
	r.seed = 1027
	_L.resize(LAT * LAT)
	for i in _L.size(): _L[i] = r.randf()
	_D = PackedFloat32Array()
	_job = WorkerThreadPool.add_task(_measure)
	it._make()

func _exit_tree() -> void:
	if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1

## A game gone on with in winter: the ice bears him from the first moment, so the way to land has to be known by then.
static func settle() -> void:
	if Waters.season(Play.S.season) != "winter": return
	set_to(1.0)
	if _job >= 0: _measured()

static func set_to(k: float) -> void:
	lakes = k
	grown = k if Waters.it.sea_ice else 0.0

static func _measured() -> void:
	WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1
	_tex = ImageTexture.create_from_image(Image.create_from_data(Land.FW, Land.FN, false, Image.FORMAT_RF, _D.to_byte_array()))
	RenderingServer.global_shader_parameter_set("uIceD", _tex)
	# where the sea never freezes the shaders find every place of it further from land than ice ever reaches
	RenderingServer.global_shader_parameter_set("uIceA", Vector4(Land.FX, Land.FZ, Land.FW * Land.FS, Land.FN * Land.FS) if Waters.it.sea_ice else Vector4(0, 0, -1, -1))

## Every place's way to the nearest land: what the coast's map knows close by, and from there on step by step over the grid, there and back.
static func _measure() -> void:
	var W := Land.FW
	var N := Land.FN
	var s := Land.FS
	var g := s * 1.4142
	var D := PackedFloat32Array()
	D.resize(W * N)
	for i in W * N:
		var c := -Land.FH[i * 2 + 1]
		D[i] = maxf(c, 0.0) if c < 14.0 else 1e4
	for j in range(1, N):
		for i in range(1, W - 1):
			var k := j * W + i
			D[k] = minf(minf(D[k], D[k - 1] + s), minf(D[k - W] + s, minf(D[k - W - 1], D[k - W + 1]) + g))
	for j in range(N - 2, -1, -1):
		for i in range(W - 2, 0, -1):
			var k := j * W + i
			D[k] = minf(minf(D[k], D[k + 1] + s), minf(D[k + W] + s, minf(D[k + W + 1], D[k + W - 1]) + g))
	_D = D

# ---------------------------------------------------------------- how thick

static func _n(x: float, z: float, ox: int, oz: int) -> float:
	var i := floori(x)
	var j := floori(z)
	var u := x - i
	var v := z - j
	u = u * u * (3.0 - 2.0 * u)
	v = v * v * (3.0 - 2.0 * v)
	var a := (i + ox) & 127
	var b := (i + ox + 1) & 127
	var c := ((j + oz) & 127) * LAT
	var d := ((j + oz + 1) & 127) * LAT
	return lerpf(lerpf(_L[c + a], _L[c + b], u), lerpf(_L[d + a], _L[d + b], u), v)

## The noise lies on a bent and turned grid, so that nothing in the ice runs along the map's own lines.
static func _bent(x: float, z: float) -> Vector2:
	var u := x * 0.8480 - z * 0.5299
	var v := x * 0.5299 + z * 0.8480
	return Vector2(u + 7.0 * sin(v * 0.047 + 1.3) + 3.1 * sin(v * 0.131 + 0.4) + 1.2 * sin(v * 0.37), v + 6.4 * sin(u * 0.053 + 4.1) + 2.7 * sin(u * 0.149 + 2.2) + 1.1 * sin(u * 0.41))

## Metres to the nearest land.
static func off(x: float, z: float) -> float:
	if _D.is_empty(): return 1e4
	var u := clampf((x - Land.FX) / Land.FS, 0.0, Land.FW - 1.001)
	var v := clampf((z - Land.FZ) / Land.FS, 0.0, Land.FN - 1.001)
	var i := int(u)
	var j := int(v)
	var k := j * Land.FW + i
	return lerpf(lerpf(_D[k], _D[k + 1], u - i), lerpf(_D[k + Land.FW], _D[k + Land.FW + 1], u - i), v - j)

static func _ridge(x: float, z: float) -> float:
	var b := _bent(x, z)
	var r := clampf(1.0 - absf(_n(b.x / DEF.vein, b.y / DEF.vein, 0, 0) - 0.5) / DEF.vein_w, 0.0, 1.0)
	return r * r * (3.0 - 2.0 * r)

## The sea's ice, as winter has it: no holes, whatever the season.
static func _sea(x: float, z: float) -> float:
	var d := off(x, z) / T
	if d > 112.0: return 0.0
	var b := _bent(x, z)
	var base: float = 1.0 - (1.0 - DEF.far_th) * smoothstep(DEF.near, DEF.far, d)
	var rg := clampf(1.0 - absf(_n(b.x / DEF.vein, b.y / DEF.vein, 0, 0) - 0.5) / DEF.vein_w, 0.0, 1.0)
	var th: float = base + DEF.vein_lift * rg * rg * (3.0 - 2.0 * rg) * (1.0 - base)
	if d > DEF.near: th -= DEF.patch_k * (_n(b.x / DEF.patch, b.y / DEF.patch, 31, 17) - 0.5) * 2.0 * smoothstep(DEF.near, DEF.near + 6.0, d)
	if base < DEF.lead_from and rg < 0.9:
		th *= 1.0 - smoothstep(DEF.lead_at - 0.05, DEF.lead_at, _n(b.x / DEF.lead, b.y / (DEF.lead * 0.45), 67, 5)) * (1.0 - smoothstep(0.0, 0.9, rg))
	return clampf(th * (1.0 - smoothstep(100.0, 112.0, d)), 0.0, 1.0)

static func at(x: float, z: float) -> float:
	if lakes <= 0.0: return 0.0
	var th := 0.0
	var fr = Land.fresh(x, z)
	if fr != null:
		var dp: float = fr - Land.height(x, z)
		if dp <= 0.0: return 0.0
		th = lerpf(1.0 - (1.0 - DEF.lake_mid) * smoothstep(0.5, 1.9, dp) - DEF.patch_k * (_n(x / 9.0, z / 9.0, 3, 90) - 0.5), DEF.river + 0.12 * (_n(x / 6.0, z / 6.0, 3, 90) - 0.5), smoothstep(0.10, 0.35, Waves.stream(x, z).length()))
		th *= lakes
	elif grown <= 0.0: return 0.0
	else:
		if Land.height(x, z) > 0.05: return 0.0
		th = _sea(x, z) * grown
	if th < DEF.open or in_hole(x, z): return 0.0
	return th

static func y(x: float, z: float) -> float:
	var fr = Land.fresh(x, z)
	if fr != null: return fr + 0.10
	return 0.07 + 0.15 * _ridge(x, z) * smoothstep(3.0, 8.0, off(x, z) / T)

## The water lies still where there is ice about: 0 as ever, 1 quite still.
static func calm(x: float, z: float) -> float: return 0.0 if grown <= 0.0 else grown * 0.94 * (1.0 - smoothstep(150.0, 185.0, off(x, z)))

static func in_hole(x: float, z: float) -> bool:
	for h: Array in holes:
		if (x - h[0]) * (x - h[0]) + (z - h[1]) * (z - h[1]) < h[2] * h[2]: return true
	return false

## Whether he stands on the ice.
static func over() -> bool:
	if lakes <= 0.0: return false
	var h: Hero = Main.it.hero
	return h.ground and not h.swim and at(h.p.x, h.p.z) > 0.0 and h.p.y < y(h.p.x, h.p.z) + 0.4

# ---------------------------------------------------------------- what breaks it

static func _cell(x: float, z: float) -> Vector2i: return Vector2i(floori(x / DEF.cell), floori(z / DEF.cell))

## Nobody goes through unwarned: from the first creak to the breaking there are three, each `warn` seconds after the last, however fast he runs.
static func _warned(dt: float) -> void:
	_since += dt
	var no_more := 1.0
	if _lvl == 0: no_more = DEF.creak[1]
	elif _since >= DEF.warn: no_more = [0.0, DEF.creak[2], 1.0, 2.0][_lvl]
	else: no_more = DEF.creak[_lvl] if _lvl < 3 else 1.0
	strain = clampf(strain, 0.0, no_more - 0.001)


## A step of him who walks on it: how fast, whether he carries something heavy, whether he stands on it now.
static func step(dt: float, p: Vector3, v: float, heavy := false, on := true) -> Array:
	var ev := []
	if not on:
		strain = maxf(0.0, strain - DEF.ease_thick * dt)
		if strain < 0.05: _lvl = 0      # what it has said still counts while it is strained: a leap does not begin the warnings anew
		_still = 0.0
		_fast = false
		return ev
	var th := at(p.x, p.z)
	var thin: float = pow((DEF.safe - th) / DEF.safe, DEF.pow) if th < DEF.safe else 0.0
	_still = _still + dt if v < 0.28 else 0.0
	var k: float = (0.0 if _still > DEF.still_after else DEF.creep) if v < 0.28 else DEF.creep if v <= DEF.creep_v else 1.0 if v <= DEF.run_v else DEF.run
	if heavy: k *= DEF.heavy
	var fast: bool = v > DEF.leap_v
	if _fast and not fast and thin > 0.0: strain += DEF.leap * (0.5 + thin)
	_fast = fast
	if thin > 0.0:
		var c := _cell(p.x, p.z)
		var w: float = _weak.get(c, 0.0)
		strain += (0.8 if Feats.won("ice") else 1.0) * (DEF.rate * thin * k * (1.0 + DEF.weak * w) - DEF.ease) * dt      # he who has fished through it: measured, twice as long till it breaks (at half it never did)
		_warned(dt)
		if strain > w: _weak[c] = minf(1.0, strain)
	else:
		strain -= DEF.ease_thick * dt
		_warned(dt)
	var lvl := 0
	for i in 3:
		if strain >= DEF.creak[i]: lvl = i + 1
	if lvl > _lvl:
		_since = 0.0
		ev.append({"k": "creak", "lvl": lvl, "x": p.x, "z": p.z})
		mark(p.x + (randf() - 0.5) * 0.5, p.z + (randf() - 0.5) * 0.4, 0.95 + lvl * 0.75, 2 + lvl)
	_lvl = lvl if lvl < _lvl - 1 or strain < 0.05 else maxi(_lvl, lvl)
	if strain >= 1.0:
		strain = 0.0
		_lvl = 0
		_still = 0.0
		hole(p.x, p.z, DEF.hole)
		ev.append({"k": "break", "x": p.x, "z": p.z})
	return ev

## From the water towards a place.
static func swim_to(x: float, z: float) -> String:
	var th := at(x, z)
	if th <= 0.0: return "water"
	if th >= DEF.climb and _weak.get(_cell(x, z), 0.0) < 0.95:
		strain = maxf(strain, DEF.climb_s)
		_lvl = 2
		return "ice"
	hole(x, z, DEF.edge)
	return "break"

static func hole(x: float, z: float, r: float) -> void:
	holes.append([x, z, r, 0.0])
	if holes.size() > HOLES: holes.pop_front()
	mark(x, z, r * 2.4, 7, r * 1.04)
	it._shards(x, z, r)
	for i in range(-1, 2):
		for j in range(-1, 2):
			var c := _cell(x, z) + Vector2i(i, j)
			_weak[c] = maxf(_weak.get(c, 0.0), 0.5)

static func cut(x: float, z: float) -> void: hole(x, z, DEF.edge)

## The night's frost: the holes skin over, the cracks heal.
static func morning() -> void:
	holes = []
	_weak = {}
	strain = 0.0
	_lvl = 0
	for m: MeshInstance3D in _marks: m.queue_free()
	_marks = []

# ---------------------------------------------------------------- how it looks

static func tick(dt: float, jump := false) -> void:
	if it == null: return
	set_to(move_toward(lakes, 1.0 if Sky3.season == "winter" else 0.0, 1.0 if jump else dt / 12.0))
	if _job >= 0 and WorkerThreadPool.is_task_completed(_job): _measured()
	var ready := lakes if _job < 0 else 0.0
	RenderingServer.global_shader_parameter_set("uIce", ready)
	it.visible = ready > 0.0 and not Sky3.under
	if not it.visible: return
	if _day != Sky3.day:
		_day = Sky3.day
		morning()
	var l := PackedVector4Array()
	for h: Array in holes:
		h[3] += dt
		l.append(Vector4(h[0], h[1], h[2], h[3]))
	while l.size() < HOLES: l.append(Vector4(0, 0, 0, 0))
	for m: ShaderMaterial in [_mat, _fmat]:
		m.set_shader_parameter("uHole", l)
		m.set_shader_parameter("uHoles", holes.size())
	for m: MeshInstance3D in _marks: m.set_instance_shader_parameter("age", minf(1.0, float(m.get_meta("t")) + 0.0))
	for m: MeshInstance3D in _marks: m.set_meta("t", float(m.get_meta("t")) + dt * 5.5)

func _make() -> void:
	_mat = Data.shader("ice", "", [])
	var img := Image.create_from_data(LAT, LAT, false, Image.FORMAT_RF, _L.to_byte_array())
	var lat := ImageTexture.create_from_image(img)
	_mat.set_shader_parameter("uLat", lat)
	_fmat = Data.shader("ice", "cull_disabled", ["FRESH"])
	_fmat.set_shader_parameter("uLat", lat)
	var o := MeshInstance3D.new()
	o.mesh = _rings(130, 200)
	o.material_override = _mat
	o.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.visible = Waters.it.sea_ice
	add_child(o)
	for c in Main.it.get_children():   # the lakes and the river, laid by land.gd
		var m := (c as MeshInstance3D).material_override as ShaderMaterial if c is MeshInstance3D else null
		if m == null or not m.shader.resource_path.ends_with("fresh.gdshader"): continue
		var f := MeshInstance3D.new()
		f.mesh = c.mesh
		f.transform = c.transform
		f.position.y += 0.10
		f.material_override = _fmat
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
	_crack = ShaderMaterial.new()
	_crack.shader = load("res://shaders/crack.gdshader")
	visible = false

func _rings(rn: int, sn: int) -> ArrayMesh:
	var p := PackedVector3Array([Vector3.ZERO])
	var ix := PackedInt32Array()
	for i in rn:
		var r := 0.5 * pow(2400.0, i / (rn - 1.0))
		for j in sn:
			var a := (j + (i & 1) * 0.5) / sn * TAU
			p.append(Vector3(cos(a) * r, 0, sin(a) * r))
	for j in sn: ix.append_array([0, 1 + j, 1 + (j + 1) % sn])
	for i in rn - 1:
		for j in sn:
			var a := 1 + i * sn + j
			var b := 1 + i * sn + (j + 1) % sn
			if i & 1: ix.append_array([a, b + sn, b, a, a + sn, b + sn])
			else: ix.append_array([a, a + sn, b, b, a + sn, b + sn])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## A star of cracks: n rays of three or four kinked pieces, some with a fork, each a thin strip on the ice. UV.x: how far along (they run out from the middle), UV.y: across; UV2.x how wide.
static func mark(x: float, z: float, r: float, n: int, hollow := 0.0) -> void:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var strip := func(P: Array, far0: float, wide: float) -> void:
		var run := far0
		for i in P.size() - 1:
			var a: Vector2 = P[i]
			var b: Vector2 = P[i + 1]
			var s := (b - a).orthogonal().normalized() * wide
			var c := p.size()
			for q in [[a, -1.0, run], [a, 1.0, run], [b, -1.0, run + a.distance_to(b)], [b, 1.0, run + a.distance_to(b)]]:
				var k: float = maxf(0.25, 1.0 - q[2] / (r * 1.5))
				var w: Vector2 = q[0] + s * q[1] * k
				p.append(Vector3(w.x, y(x + w.x, z + w.y) + 0.012, w.y))
				uv.append(Vector2(q[2] / (r * 1.5), q[1]))
			ix.append_array([c, c + 1, c + 2, c + 1, c + 3, c + 2])
			run += a.distance_to(b)
	var a0 := randf() * TAU
	for k in n:
		var a := a0 + k * TAU / n + (randf() - 0.5) * 1.2
		var P := [Vector2(cos(a), sin(a)) * hollow]
		var many := randi_range(3, 5)
		var long := r * (0.45 + randf() * 0.9) / many
		for j in many:
			a += (randf() - 0.5) * 1.5
			P.append(P[-1] + Vector2(cos(a), sin(a)) * long)
			if j == many / 2 and randf() < 0.7:
				var f := a + (0.5 + randf() * 0.7) * (1.0 if randf() < 0.5 else -1.0)
				var q: Vector2 = P[-1] + Vector2(cos(f), sin(f)) * long * (0.7 + randf() * 0.8)
				f += (randf() - 0.5) * 1.2
				strip.call([P[-1], q, q + Vector2(cos(f), sin(f)) * long * 0.7], long * (j + 1), 0.016)
		strip.call(P, 0.0, 0.026)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	it._lay(m, Vector3(x, 0, z), 0.0)

## The broken pieces afloat in a hole.
func _shards(x: float, z: float, r: float) -> void:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var mid := PackedVector2Array()   # each floe's middle: they drift aside for him
	var fr = Land.fresh(x, z)
	var lv: float = (fr if fr != null else 0.0) + 0.02
	for k in 11:
		var a := k * 2.4 + randf() * 0.6
		var d := r * (0.25 + randf() * 0.55)
		var s := r * (0.07 + randf() * randf() * 0.30)
		var c := p.size()
		var tilt := Vector2(randf() - 0.5, randf() - 0.5) * 0.35
		p.append(Vector3(cos(a) * d, lv, sin(a) * d))
		uv.append(Vector2(0, 3))
		for j in 6: mid.append(Vector2(cos(a), sin(a)) * d)
		for j in 5:
			var b := j * TAU / 5.0 + randf() * 0.6
			var o := Vector2(cos(b), sin(b)) * s * (0.7 + randf() * 0.5)
			p.append(Vector3(cos(a) * d + o.x, lv + o.dot(tilt), sin(a) * d + o.y))
			uv.append(Vector2(0, 2))
		for j in 5: ix.append_array([c, c + 1 + j, c + 1 + (j + 1) % 5])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = mid
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_lay(m, Vector3(x, 0, z), 1.0)

func _lay(m: ArrayMesh, at_: Vector3, t: float) -> void:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.position = at_
	o.material_override = _crack
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.set_meta("t", t)
	o.set_instance_shader_parameter("age", t)
	add_child(o)
	_marks.append(o)
	if _marks.size() > 90: (_marks.pop_front() as Node).queue_free()
