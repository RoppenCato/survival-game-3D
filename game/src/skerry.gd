class_name Skerry
extends Node3D
## Skerries on the long rows, where the sea was empty (Angus, GD, 2026-12-28, after Wayne, QA had rowed them; where they lie, how they look and every number are mine): low rocks the ice once planed
## and the sea has washed smooth since. Each lies some 65 to 100 m beside the way a man rows, in sight of it and never in it: 20 m of water or more between its rock and the straight way from any island or jetty to any other (tests/sealife.gd, `ways`).
## An island like the others to all that asks (Land.isles): he runs aground on it, may land there, and it comes on the map when he has seen it. It bears no grass; what washes ashore lies on it.
## Seals lie by the water: they lift their heads, watch him, slide in when he comes near, and look at him from the water. Cormorants dry their wings on the top and fly off low over the sea.
## `raise` is called by Land.start, before anything reads the map; `start` and `tick` by deep.gd. The shapes of the seal and the bird are moved in shaders/wild.gdshaderinc (SEAL, SHAG).

## where, what it is drawn from by chance, how large, and which way it lies: the ice went the same way over them all, a little west of north
const HOME := [[-16.0, -258.0, 11, 1.0, 0.30], [1108.0, -57.0, 23, 1.12, 0.12], [366.0, -419.0, 37, 0.9, 0.42], [668.0, 522.0, 58, 0.95, 0.05], [1124.0, 492.0, 71, 1.05, 0.22]]
static var AT := []             ## those of the water that stands: HOME's, or what its water.json says (skerries, the same five numbers each)
static var FIRST := 11           ## their numbers among the islands come after the others'
const HALF := 30.0               ## half the square each is drawn in, and how far apart its points are
const STEP := 0.5
const N := 121
const BED := -5.4                ## the bottom round it: as deep as the sea is drawn at the edge of the other islands' squares, or that edge is seen
const FALL := 0.52               ## how much deeper for each metre from the rock
const IDS := 2000000             ## the numbers of what can be gathered there
const MARK := 110.0              ## so near he has made out what it is, and it stands on his map
const FAR := 230.0               ## nearer than this the beasts are there

const SEAL := {"see": 75.0, "go": [17.0, 30.0], "v": 1.5}
const SHAG := {"go": [15.0, 27.0], "v": 14.0}

static var it: Skerry
static var list := []            ## {i, x, z, r (how far its rock reaches), top, spots, perches, seals, shags, on}
static var loose: Array[Seal] = []      ## seals that follow the boat, of no skerry
static var _made := []
static var _seals: Wild.Row
static var _shags: Wild.Row

# ---------------------------------------------------------------- the rock

## They rise out of the sea before anything asks how deep it is.
static func raise() -> void:
	list = []
	_made = []
	AT = HOME if Waters.at_home() else Waters.it.get("skerries", [])
	FIRST = Land.isles.size()
	if AT.is_empty(): return
	for i in AT.size(): _made.append({})
	var g := WorkerThreadPool.add_group_task(_shape, AT.size(), -1, true, "the skerries")
	WorkerThreadPool.wait_for_group_task_completion(g)
	for i in AT.size():
		var m: Dictionary = _made[i]
		var l := Land.Isle.new()
		l.id = FIRST + i
		l.role = "skerry"
		l.W = N
		l.N = N
		l.step = STEP
		l.x0 = AT[i][0] - HALF
		l.z0 = AT[i][1] - HALF
		l.x1 = l.x0 + HALF * 2.0
		l.z1 = l.z0 + HALF * 2.0
		l.nb = Vector4(l.x0, l.z0, HALF * 2.0, HALF * 2.0)
		l.ns = Vector3(STEP, N, N)
		l.h = m.h
		l.pw = 80
		l.ph = 80
		l.paint.resize(80 * 80 * 4)
		l.own = l.paint.duplicate()
		l.aw = 60
		l.ah = 60
		l.shade.resize(60 * 60 * 4)
		for k in 3600: l.shade.encode_u32(k * 4, 0xff00ff00)      # no grass anywhere
		l.shade_own = l.shade.duplicate()
		l.ht = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGF, l.h.to_byte_array()))
		l.st = ImageTexture.create_from_image(Image.create_from_data(80, 80, false, Image.FORMAT_RGBA8, l.paint))
		l.at = ImageTexture.create_from_image(Image.create_from_data(60, 60, false, Image.FORMAT_RGBA8, l.shade))
		l.info = {"id": l.id, "name": "", "role": "skerry", "cx": AT[i][0], "cz": AT[i][1], "r": m.r, "ramps": [], "water": [], "fences": [], "fields": [], "plots": [], "vill": []}
		Land.isles.append(l)
		_chart(l)
		list.append({"i": i, "x": AT[i][0], "z": AT[i][1], "r": m.r, "top": m.top, "on": false, "seals": [], "shags": [], "spots": [], "perches": []})
	Land.far.update(Image.create_from_data(Land.FW, Land.FN, false, Image.FORMAT_RGF, Land.FH.to_byte_array()))

## The coarse map of all the sea knows of it too: the water from afar, the swell that dies behind it, the ice, the map.
static func _chart(l: Land.Isle) -> void:
	for j in range(floori((l.z0 - 90.0 - Land.FZ) / Land.FS), ceili((l.z1 + 90.0 - Land.FZ) / Land.FS)):
		for i in range(floori((l.x0 - 90.0 - Land.FX) / Land.FS), ceili((l.x1 + 90.0 - Land.FX) / Land.FS)):
			if i < 0 or j < 0 or i >= Land.FW or j >= Land.FN: continue
			var p := Vector2(Land.FX + i * Land.FS, Land.FZ + j * Land.FS)
			var q := Vector2(clampf(p.x, l.x0 + 0.1, l.x1 - 0.6), clampf(p.y, l.z0 + 0.1, l.z1 - 0.6))
			var k := (j * Land.FW + i) * 2
			var c := Land.shore_on(l, q.x, q.y) - p.distance_to(q)
			if c > Land.FH[k + 1]: Land.FH[k + 1] = c
			if q == p: Land.FH[k] = maxf(Land.FH[k], Land.high_on(l, p.x, p.y))

## Its height and how far off its shore is, and the corners of the mesh at three finenesses; done aside, all at once.
static func _shape(i: int) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = AT[i][2]
	var big: float = AT[i][3]
	var lie: float = AT[i][4]
	var way := Vector2(sin(lie), -cos(lie))             # up the ice: gentle there, steeper where it left the rock
	var side := Vector2(-way.y, way.x)
	var H := []                                         # [where, half its length, half its breadth, how high]
	H.append([Vector2.ZERO, 12.0 * big, 6.4 * big, 2.0 * big])
	H.append([way * rnd.randf_range(-9.0, -6.0) + side * rnd.randf_range(4.0, 6.5) * (1.0 if rnd.randf() < 0.5 else -1.0), 8.0 * big, 4.6 * big, 1.25 * big])
	H.append([way * rnd.randf_range(8.0, 11.0) + side * rnd.randf_range(-4.0, 4.0), 6.5, 4.2, 0.85])
	H.append([way * rnd.randf_range(-17.5, -14.5) + side * rnd.randf_range(-5.0, 5.0), 3.6, 2.4, rnd.randf_range(0.35, 0.6)])      # one the waves go over
	H.append([way * rnd.randf_range(-3.0, 3.0) + side * rnd.randf_range(12.0, 15.0) * (1.0 if rnd.randf() < 0.5 else -1.0), 3.4, 2.6, rnd.randf_range(0.3, 0.75)])
	var clefts := []
	for c in 3: clefts.append([way.rotated(rnd.randf_range(-0.35, 0.35) + (PI / 2.0 if c == 1 else 0.0)), rnd.randf_range(-4.5, 4.5), rnd.randf_range(0.35, 0.65), rnd.randf_range(0.3, 0.55)])
	var nz := FastNoiseLite.new()
	nz.seed = AT[i][2]
	nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	nz.fractal_type = FastNoiseLite.FRACTAL_NONE
	nz.frequency = 1.0
	var h := PackedFloat32Array()
	h.resize(N * N * 2)
	var top := 0.0
	var far := 0.0
	for j in N:
		for k in N:
			var p := Vector2(k * STEP - HALF, j * STEP - HALF)
			var q := p + Vector2(nz.get_noise_2d(p.x * 0.09, p.y * 0.09), nz.get_noise_2d(p.x * 0.09 + 40.0, p.y * 0.09)) * 2.2
			var y := BED
			for o: Array in H:
				var d: Vector2 = q - o[0]
				var a: float = d.dot(way) / o[1]
				a *= 0.86 if a > 0.0 else 1.25
				var b: float = d.dot(side) / o[2]
				var r := sqrt(a * a + b * b)
				var up: float = o[3] * (1.0 - pow(r, 2.1)) if r < 1.0 else -o[3] * 2.1 * (r - 1.0) * 0.8
				var m := clampf(0.5 + (up - y) / 0.9, 0.0, 1.0)      # one grows out of the other
				y = lerpf(y, up, m) + 0.45 * m * (1.0 - m)
			if y > -2.5:
				var w := clampf((y + 2.5) / 2.5, 0.0, 1.0)
				y += w * (0.20 * nz.get_noise_2d(p.x * 0.21, p.y * 0.21 + 9.0) + 0.09 * nz.get_noise_2d(p.x * 0.6 + 5.0, p.y * 0.6))
				for c: Array in clefts:
					var e: float = p.dot(Vector2(-c[0].y, c[0].x)) - c[1] + 1.1 * nz.get_noise_2d(p.x * 0.13 + c[1] * 7.0, p.y * 0.13)
					y -= w * c[3] * exp(-e * e / (c[2] * c[2]))
			y = maxf(y - 7.0 * smoothstep(19.0, 26.0, maxf(absf(p.x), absf(p.y))), BED)
			h[(j * N + k) * 2] = y
			if y > 0.0:
				far = maxf(far, p.length())
				top = maxf(top, y)
	_shores(h)
	_made[i].h = h
	_made[i].r = far
	_made[i].top = top
	_made[i].lods = [_mesh(h, 1), _mesh(h, 2), _mesh(h, 4)]

## How far each point is from the shore, over nought on the rock: from the points beside the water's edge outward, there and back again.
static func _shores(h: PackedFloat32Array) -> void:
	var d := PackedFloat32Array()
	d.resize(N * N)
	d.fill(1e6)
	for j in N:
		for k in N:
			var c := j * N + k
			for e: Array in [[k + 1, j], [k, j + 1]]:
				if e[0] >= N or e[1] >= N: continue
				var o: int = e[1] * N + e[0]
				var a := h[c * 2]
				var b := h[o * 2]
				if (a > 0.0) == (b > 0.0): continue
				var u := absf(a) / (absf(a) + absf(b))
				d[c] = minf(d[c], u * STEP)
				d[o] = minf(d[o], (1.0 - u) * STEP)
	var D := STEP * 1.41421
	for j in range(1, N):
		for k in range(1, N - 1):
			var c := j * N + k
			d[c] = minf(minf(d[c], d[c - 1] + STEP), minf(d[c - N] + STEP, minf(d[c - N - 1], d[c - N + 1]) + D))
	for j in range(N - 2, -1, -1):
		for k in range(N - 2, 0, -1):
			var c := j * N + k
			d[c] = minf(minf(d[c], d[c + 1] + STEP), minf(d[c + N] + STEP, minf(d[c + N - 1], d[c + N + 1]) + D))
	for c in N * N:
		var e := d[c]
		if e > 1e5: e = d[clampi(c / N, 1, N - 2) * N + clampi(c % N, 1, N - 2)] + STEP
		h[c * 2 + 1] = e if h[c * 2] > 0.0 else -e
		if h[c * 2] <= 0.0: h[c * 2] = maxf(BED, minf(h[c * 2], 0.3 - FALL * e))

## UV: how far off the shore, and how hollow it is there (over nought in a cleft).
static func _mesh(h: PackedFloat32Array, m: int) -> Array:
	var P := PackedVector3Array()
	var L := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var at := {}
	var high := func(k: int, j: int) -> float: return h[(clampi(j, 0, N - 1) * N + clampi(k, 0, N - 1)) * 2]
	for j in range(0, N - m, m):
		for k in range(0, N - m, m):
			var q := [[k, j], [k + m, j], [k, j + m], [k + m, j + m]]
			var most := -9.0
			for e: Array in q: most = maxf(most, h[(e[1] * N + e[0]) * 2])
			if most < -3.2: continue
			var v := []
			for e: Array in q:
				var c: int = e[1] * N + e[0]
				if not at.has(c):
					at[c] = P.size()
					var y := h[c * 2]
					P.append(Vector3(e[0] * STEP - HALF, y, e[1] * STEP - HALF))
					var l: float = high.call(e[0] - 1, e[1])
					var r: float = high.call(e[0] + 1, e[1])
					var b: float = high.call(e[0], e[1] - 1)
					var f: float = high.call(e[0], e[1] + 1)
					L.append(Vector3(l - r, STEP * 2.0, b - f).normalized())
					U.append(Vector2(h[c * 2 + 1], (high.call(e[0] - 2, e[1]) + high.call(e[0] + 2, e[1]) + high.call(e[0], e[1] - 2) + high.call(e[0], e[1] + 2)) * 0.25 - y))
				v.append(at[c])
			# the seam goes along the fall, not across it
			if absf(P[v[0]].y - P[v[3]].y) < absf(P[v[1]].y - P[v[2]].y): I.append_array([v[0], v[1], v[3], v[0], v[3], v[2]])
			else: I.append_array([v[0], v[1], v[2], v[1], v[3], v[2]])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_NORMAL] = L
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_INDEX] = I
	return a

static func start() -> void:
	it = Skerry.new()
	Main.it.add_child(it)
	loose = []
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/skerry.gdshader")
	for s: Dictionary in list:
		var see := [[0.0, 70.0], [70.0, 200.0], [200.0, 0.0]]
		for k in 3:
			var g := MeshInstance3D.new()
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _made[s.i].lods[k])
			g.mesh = m
			g.material_override = mat
			g.position = Vector3(s.x, 0, s.z)
			g.visibility_range_begin = see[k][0]
			g.visibility_range_end = see[k][1]
			if k == 2: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			it.add_child(g)
		_ashore(s)
		_places(s)
		_rim(s)
	_made = []
	_seals = Wild.it._row("seal", _seal(), 9, "wild", "cull_disabled, skip_vertex_transform", ["SEAL", "INK .5"], true)
	_shags = Wild.it._row("shag", _shag(), 8, "wild", "cull_disabled, skip_vertex_transform", ["SHAG", "INK .4"], true)

## Whether the ground there is a skerry's bare rock.
static func under(x: float, z: float) -> bool:
	for s: Dictionary in list:
		if absf(x - s.x) < HALF and absf(z - s.z) < HALF: return true
	return false

## The water's edge is hard to a hull, or her bow would run up into the steep rock. A man wades over it: he is stopped only by what begins lower than his head (hero.gd), and these begin at nine metres.
static func _rim(s: Dictionary) -> void:
	const AWASH := -0.15
	for j in range(-26, 27):
		for k in range(-26, 27):
			var x: float = s.x + k
			var z: float = s.z + j
			if Land.height(x, z) < AWASH: continue
			if Land.height(x + 1.0, z) > AWASH and Land.height(x - 1.0, z) > AWASH and Land.height(x, z + 1.0) > AWASH and Land.height(x, z - 1.0) > AWASH: continue
			Things.solid([x, z, 0.55, 0.25, 9.0, "skerry", -1])

## What the sea has left there: a stone or two the ice let fall, driftwood in a cleft, a little flint.
static func _ashore(s: Dictionary) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = AT[s.i][2] * 7
	var taken := []
	var free := func(least: float, most: float, slope: float, apart: float) -> Variant:
		for go in 300:
			var p := Vector2(s.x + rnd.randf_range(-20, 20), s.z + rnd.randf_range(-20, 20))
			var y := Land.height(p.x, p.y)
			if y < least or y > most or Land.normal(p.x, p.y).y < slope or taken.any(func(q): return q.distance_to(p) < apart): continue
			taken.append(p)
			return p
		return null
	for k in rnd.randi_range(1, 2):
		var p = free.call(0.7, 9.0, 0.93, 3.0)
		if p == null: continue
		var big := rnd.randf_range(0.5, 0.85)
		Things.put("boulder_%d" % rnd.randi_range(1, 6), p.x, p.y, {"s": big, "ry": rnd.randf() * TAU, "sink": 0.1, "r": 0.62 * big, "top": 0.9 * big})
	var n := 0
	for w: Array in [["drift", "driftwood", 0.55, 1.5, 0.9], ["drift", "driftwood", 0.55, 1.5, 0.9], ["flint", "flint_1", 0.35, 1.2, 0.9], ["flint", "flint_2", 0.35, 1.2, 0.9]]:
		var p = free.call(w[2], w[3], w[4], 2.6)
		if p == null: continue
		var id: int = IDS + s.i * 10 + n
		n += 1
		var y := Land.height(p.x, p.y)
		var q := Things.put(w[1], p.x, p.y, {"ry": rnd.randf() * TAU, "sink": 0.03})
		var was := Things.grow.filter(func(g): return int(g.id) == id)      # the list outlives a load
		if was: was[0].q = [w[1], q.i]
		else: Things.add_grow({"id": id, "l": FIRST + s.i, "k": w[0], "x": p.x, "y": y, "z": p.y, "q": [w[1], q.i], "hp": 1.0})

# ---------------------------------------------------------------- who is there

static func _places(s: Dictionary) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = AT[s.i][2] * 13
	var S: Array = s.spots
	var B: Array = s.perches
	for go in 1500:
		var x: float = s.x + rnd.randf_range(-22, 22)
		var z: float = s.z + rnd.randf_range(-22, 22)
		var y := Land.height(x, z)
		if y < 0.28: continue
		var n := Land.normal(x, z).y
		if Things.near(x, z).any(func(q): return Vector2(q[0] - x, q[1] - z).length() < q[2] + 1.1): continue
		if S.size() < 9 and y < 0.95 and n > 0.93 and Land.coast(x, z) < 3.4 and not S.any(func(q): return Vector2(q.x - x, q.z - z).length() < 2.3): S.append({"x": x, "z": z})
		elif B.size() < 9 and y > float(s.top) * 0.62 and n > 0.9 and not B.any(func(q): return Vector2(q.x - x, q.z - z).length() < 0.85): B.append({"x": x, "z": z})

class Seal:
	var x := 0.0
	var z := 0.0
	var y := 0.0
	var yaw := 0.0
	var size := 2.0
	var st := "lie"          ## lie, go (down into the water), under, swim
	var t := 0.0
	var up := 0.0            ## the head lifted
	var turn := 0.0          ## and turned to him
	var hump := 0.0          ## how much it goes along
	var ph := 0.0
	var near := 24.0         ## he may come so near
	var late := 0.0          ## seconds before it minds him
	var pitch := 0.0
	var roll := 0.0
	var tail := 0.0
	var life := 0.0
	var home: Variant = null ## its skerry
	var stay := 60.0         ## seconds it follows a boat

class Shag:
	var x := 0.0
	var z := 0.0
	var y := 0.0
	var yaw := 0.0
	var size := 0.9
	var st := "sit"          ## sit, fly
	var t := 0.0
	var open := 0.0          ## its wings
	var dry := false
	var far := 20.0
	var look := 0.0
	var pitch := 0.0
	var bank := 0.0
	var v := 0.0
	var to := 0.0
	var ph := 0.0

static func _fill(s: Dictionary) -> void:
	s.on = true
	s.seals = []
	s.shags = []
	if Ice.grown > 0.0: return
	var S: Array = s.spots.duplicate()
	S.shuffle()
	for k in mini(S.size(), randi_range(2, 5)):
		var q := Seal.new()
		q.home = s
		q.x = S[k].x
		q.z = S[k].z
		q.size = randf_range(1.75, 2.15) if randf() < 0.7 else randf_range(1.2, 1.4)      # grey seals, and a ringed one now and then
		var down := _down(q.x, q.z)
		q.yaw = atan2(down.x, down.y) + randf_range(-1.3, 1.3)
		q.near = randf_range(SEAL.go[0], SEAL.go[1])
		q.late = randf() * 1.6
		q.life = randf() * 50.0
		s.seals.append(q)
	S = s.perches.duplicate()
	S.shuffle()
	for k in mini(S.size(), randi_range(2, 5)):
		var b := Shag.new()
		b.x = S[k].x
		b.z = S[k].z
		b.yaw = atan2(Sky3.now.blow.x, Sky3.now.blow.y) + PI + randf_range(-0.7, 0.7) if Sky3.now.blow.length() > 0.2 else randf() * TAU      # they face the wind
		b.size = randf_range(0.84, 0.95)
		b.far = randf_range(SHAG.go[0], SHAG.go[1])
		b.dry = k < 2 or randf() < 0.4
		b.t = randf_range(8.0, 30.0)
		b.ph = randf() * 9.0
		s.shags.append(b)

## The way down to the water.
static func _down(x: float, z: float) -> Vector2:
	var o := Vector2(Land.coast(x - 1.5, z) - Land.coast(x + 1.5, z), Land.coast(x, z - 1.5) - Land.coast(x, z + 1.5))
	return o.normalized() if o.length() > 0.01 else Vector2(0, 1)

## The nearest skerry he can see something of, and how far off it is; null: none.
static func near_him(most: float) -> Variant:
	var p: Vector3 = Main.it.hero.p
	for s: Dictionary in list:
		if Vector2(s.x - p.x, s.z - p.z).length() < most: return s
	return null

static func tick(dt: float) -> void:
	if it == null: return
	var p: Vector3 = Main.it.hero.p
	var off := Sky3.under
	for s: Dictionary in list:
		var d := Vector2(s.x - p.x, s.z - p.z).length()
		if d > FAR or off:
			if d > FAR + 20.0 and s.on:      # out of his sight they come back to it
				s.on = false
				s.seals = []
				s.shags = []
			continue
		if not s.on: _fill(s)
		if Ice.grown > 0.3 and s.seals.size() + s.shags.size():      # the sea has frozen round it: they are off to open water
			s.seals = []
			s.shags = []
		if d < MARK and not UiChart.seen(s.x, s.z): UiChart.find(Vector2(s.x, s.z), 34.0 / UiChart.SQUARE)
		if d < 70.0 and not Play.S.did.has("seen:skerry"): Play.did("seen:skerry")
		for q: Seal in s.seals: _lives(q, dt, p)
		for b: Shag in s.shags: _sits(b, dt, p)
	for i in range(loose.size() - 1, -1, -1):
		var q := loose[i]
		if off or q.st == "gone": loose.remove_at(i)
		else: _lives(q, dt, p)
	_seals.send()
	_shags.send()

# ---------------------------------------------------------------- the seals

## One comes up by the boat out at sea and looks at who it is. Gives back whether there was water for it.
static func visitor() -> bool:
	if Ice.grown > 0.0 or loose.size(): return false
	var q := Seal.new()
	q.size = randf_range(1.7, 2.1)
	q.st = "under"
	q.t = 0.1
	q.stay = randf_range(16.0, 30.0)
	q.x = Main.it.hero.p.x
	q.z = Main.it.hero.p.z
	if _rises(q, true): 
		loose.append(q)
		return true
	return false

static func _lives(q: Seal, dt: float, p: Vector3) -> void:
	q.life += dt
	q.t -= dt
	var to := Vector2(p.x - q.x, p.z - q.z)
	var d := to.length()
	var up := 0.0
	var turn := 0.0
	var hump := 0.0
	var pitch := 0.0
	var roll := 0.0
	var tail := 0.35 + 0.25 * sin(q.life * 0.23 + q.size * 9.0)
	match q.st:
		"lie":
			var a := angle_difference(q.yaw, atan2(to.x, to.y))
			var minds := d < SEAL.see
			if minds: q.late -= dt
			if minds and q.late < 0.0:
				up = 1.0 if d < 55.0 else 0.75
				turn = clampf(a, -1.05, 1.05)
				if d < 45.0 and absf(a) > 1.05: q.yaw += clampf(a, -1.0, 1.0) * dt * 0.35      # it shifts round to see him
			else:      # now and then it looks up of itself
				var w := sin(q.life * 0.31 + q.size * 31.0)
				up = 0.7 * smoothstep(0.75, 0.95, w)
				turn = sin(q.life * 0.5) * 0.7 * smoothstep(0.75, 0.95, w)
			if d < q.near and q.late < 0.0:
				q.st = "go"
				q.t = randf() * 0.5
			q.y = Land.height(q.x, q.z)
			var s := Vector2(sin(q.yaw), cos(q.yaw))
			pitch = -atan2(Land.height(q.x + s.x * 0.6, q.z + s.y * 0.6) - Land.height(q.x - s.x * 0.6, q.z - s.y * 0.6), 1.2)
			roll = atan2(Land.height(q.x + s.y * 0.3, q.z - s.x * 0.3) - Land.height(q.x - s.y * 0.3, q.z + s.x * 0.3), 0.6)
		"go":
			var o := _down(q.x, q.z)
			var a := angle_difference(q.yaw, atan2(o.x, o.y))
			q.yaw += clampf(a * 3.0, -2.2, 2.2) * dt
			up = 0.45
			var g := Land.height(q.x, q.z)
			var w := Waves.level(q.x, q.z)
			var steep := clampf(-g * 2.0, 0.0, 1.0)
			if q.t < 0.0 and absf(a) < 0.9:
				hump = 1.0 - steep
				q.ph += dt * 7.5
				var v: float = SEAL.v * (0.35 + 0.65 * maxf(0.0, sin(q.ph))) * (1.0 + 1.2 * steep)
				q.x += sin(q.yaw) * v * dt
				q.z += cos(q.yaw) * v * dt
			q.y = maxf(g, w - 0.10 * q.size - 0.1)
			var s := Vector2(sin(q.yaw), cos(q.yaw))
			pitch = -atan2(maxf(Land.height(q.x + s.x * 0.6, q.z + s.y * 0.6), w - 0.5) - maxf(Land.height(q.x - s.x * 0.6, q.z - s.y * 0.6), w - 0.5), 1.2)
			if w - g > 0.42:
				q.st = "under"
				q.t = randf_range(3.5, 8.0)
				q.hump = 0.0
				Bits.splash(q.x + s.x * 0.5, q.z + s.y * 0.5, 0.7)
				Snd.at("splash", Vector3(q.x, 0, q.z), 0.35, 1.15)
		"under":
			q.y -= dt * 0.8
			pitch = 0.5
			q.x += sin(q.yaw) * 1.6 * dt
			q.z += cos(q.yaw) * 1.6 * dt
			if q.t < 0.0:
				if q.home == null and (q.stay < 0.0 or d > 110.0): q.st = "gone"      # further than it would swim after him: under sail he is away from it
				elif not _rises(q, false): q.t = 2.0
			if q.t < 0.0 or q.y < -3.0:
				q.pitch = 0.0
				if q.st == "under": return
		"swim":
			var out := smoothstep(0.0, 1.4, q.life) * smoothstep(0.0, 1.2, q.t)
			up = 1.0
			var a := angle_difference(q.yaw, atan2(to.x, to.y))
			turn = clampf(a, -1.1, 1.1)
			q.yaw += clampf(a, -1.0, 1.0) * dt * 0.5
			tail = 0.0
			if d < 7.0 and q.t > 1.2: q.t = 1.2
			if d > 10.0:
				q.x += sin(q.yaw) * 0.35 * dt
				q.z += cos(q.yaw) * 0.35 * dt
			pitch = -0.38      # it hangs in the water, its head out to the chin
			q.y = Waves.level(q.x, q.z) - 0.25 * q.size - (1.0 - out) * 0.55 + sin(q.life * 1.3) * 0.015
			q.stay -= dt
			if fmod(q.life, 2.6) < dt: Main.it.bits.ring(q.x + sin(q.yaw) * 0.3 * q.size, q.z + cos(q.yaw) * 0.3 * q.size, 0.5, 0.35, 1.6)
			if q.t < 0.0:
				q.st = "under"
				q.t = randf_range(5.0, 12.0) if q.stay > 0.0 or q.home != null else 1.0
				Main.it.bits.ring(q.x, q.z, 0.8, 0.6, 1.5)
				return
	q.up = lerpf(q.up, up, minf(1.0, dt * 2.6))
	q.turn = lerpf(q.turn, turn, minf(1.0, dt * 2.2))
	q.hump = lerpf(q.hump, hump, minf(1.0, dt * 6.0))
	q.pitch = lerpf(q.pitch, pitch, minf(1.0, dt * 5.0))
	q.roll = lerpf(q.roll, roll, minf(1.0, dt * 5.0))
	q.tail = lerpf(q.tail, tail, minf(1.0, dt * 1.5))
	if d > 190.0: return
	var lies := 0.0 if q.st in ["swim", "under"] else 0.088 * q.size
	_seals.put([q.x, q.y + lies, q.z, q.size, q.yaw, q.pitch, q.roll, q.ph, q.up, q.turn, q.tail + (0.02 * sin(q.life * 1.7) if q.st == "lie" else 0.0), q.hump])

## Where it comes up to look at him: some way off, in water it can swim in, before him if it may choose.
static func _rises(q: Seal, first: bool) -> bool:
	var h: Vector3 = Main.it.hero.p
	var b := Deep._boat() if Play.S.aboard else null
	for go in 14:
		var a := randf() * TAU
		if b: a = b.yaw + randf_range(-1.1, 1.1)
		var r := randf_range(13.0, 24.0) + (b.v * 3.0 if b else 0.0)
		var x := h.x + sin(a) * r
		var z := h.z + cos(a) * r
		if q.home != null and Vector2(x - q.home.x, z - q.home.z).length() > 55.0:
			x = q.home.x + randf_range(-26.0, 26.0)
			z = q.home.z + randf_range(-26.0, 26.0)
		if Land.coast(x, z) > -2.5 or Land.height(x, z) > -1.2: continue
		q.x = x
		q.z = z
		q.yaw = atan2(h.x - x, h.z - z) + randf_range(-0.8, 0.8)
		q.st = "swim"
		q.life = 0.0
		q.t = randf_range(9.0, 18.0)
		q.up = 1.0
		q.hump = 0.0
		q.pitch = 0.0
		q.roll = 0.0
		return true
	if first: q.st = "gone"
	return false

# ---------------------------------------------------------------- the cormorants

static func _sits(b: Shag, dt: float, p: Vector3) -> void:
	if b.st == "gone": return
	b.t -= dt
	b.ph += dt
	var to := Vector2(p.x - b.x, p.z - b.z)
	var d := to.length()
	var flap := 0.0
	if b.st == "sit":
		b.y = Land.height(b.x, b.z) - 0.075 * b.size
		var night: bool = Sky3.now.night > 0.5
		if b.t < 0.0:
			b.t = randf_range(10.0, 34.0)
			b.dry = not b.dry
		var minds := d < b.far * 1.6
		b.open = move_toward(b.open, (0.86 + 0.14 * sin(b.ph * 0.9)) if b.dry and not night and Sky3.now.wet < 0.5 else 0.0, dt * 0.9)
		flap = 0.16 * sin(b.ph * 5.0) * smoothstep(0.2, 0.9, sin(b.ph * 0.37)) * b.open      # it fans them a little
		b.look = lerpf(b.look, clampf(angle_difference(b.yaw, atan2(to.x, to.y)), -1.3, 1.3) if minds else sin(b.ph * 0.4) * 0.9 * signf(sin(b.ph * 0.17)), minf(1.0, dt * 3.0))
		if d < b.far:
			b.st = "fly"
			b.t = 0.0
			b.to = atan2(-to.x, -to.y) + randf_range(-0.6, 0.6)
	else:
		b.t -= dt      # it counts down: how long it has been on its way
		var u := -b.t * 0.5
		b.yaw += clampf(angle_difference(b.yaw, b.to) * 3.0, -2.6, 2.6) * dt
		b.bank = lerpf(b.bank, clampf(angle_difference(b.yaw, b.to), -0.5, 0.5), minf(1.0, dt * 4.0))
		b.v = minf(SHAG.v, b.v + dt * 6.5)
		b.open = move_toward(b.open, 1.0, dt * 3.5)
		b.pitch = lerpf(b.pitch, 1.42, minf(1.0, dt * 3.2))
		b.look = lerpf(b.look, 0.0, minf(1.0, dt * 4.0))
		b.x += sin(b.yaw) * b.v * dt
		b.z += cos(b.yaw) * b.v * dt
		var low := maxf(Waves.level(b.x, b.z), Land.height(b.x, b.z)) + 1.0
		b.y = lerpf(b.y, low + 0.9 * exp(-u), minf(1.0, dt * 1.8))
		flap = sin(b.ph * 27.0) * 0.75 if fmod(b.ph, 6.0) < 4.6 or u < 3.0 else -0.12
		if d > 240.0: b.st = "gone"
	_shags.put([b.x, b.y, b.z, b.size, b.yaw, b.pitch, b.bank, b.open, flap, b.look, 0.0, 0.0])

# ---------------------------------------------------------------- their shapes

## A seal, one long, +z its nose, lying on its belly. Parts: 0 the body, 1 a fore flipper, 2 the hind ones, 3 an eye, 4 the nose.
static func _seal() -> ArrayMesh:
	var s := Wild.Shape.new()
	s.loft([[Vector3(0, 0.004, 0.500), 0.014, 0.012], [Vector3(0, 0.006, 0.490), 0.028, 0.024], [Vector3(0, 0.010, 0.468), 0.037, 0.033], [Vector3(0, 0.018, 0.438), 0.047, 0.045], [Vector3(0, 0.023, 0.402), 0.057, 0.055],
		[Vector3(0, 0.020, 0.360), 0.060, 0.058], [Vector3(0, 0.010, 0.315), 0.064, 0.062], [Vector3(0, 0.002, 0.250), 0.082, 0.075], [Vector3(0, -0.002, 0.160), 0.106, 0.092], [Vector3(0, 0.0, 0.040), 0.120, 0.098], [Vector3(0, -0.006, -0.080), 0.114, 0.092],
		[Vector3(0, -0.022, -0.200), 0.090, 0.075], [Vector3(0, -0.044, -0.310), 0.058, 0.052], [Vector3(0, -0.063, -0.390), 0.035, 0.032], [Vector3(0, -0.073, -0.430), 0.024, 0.020]], 0, 16)
	for q: float in [-1.0, 1.0]:
		var f := []      # a paddle laid back along its side
		for e: Vector3 in [Vector3(0.084, -0.032, 0.220), Vector3(0.090, -0.066, 0.135), Vector3(0.128, -0.080, 0.190), Vector3(0.158, -0.093, 0.140), Vector3(0.160, -0.095, 0.098), Vector3(0.138, -0.094, 0.086)]: f.append(s.v(e * Vector3(q, 1, 1), 1))
		s.tri([f[0], f[2], f[1], f[2], f[3], f[1], f[3], f[4], f[1], f[4], f[5], f[1]])
		s.tri([s.v(Vector3(0.010 * q, -0.058, -0.410), 2), s.v(Vector3(0.062 * q, -0.052, -0.530), 2), s.v(Vector3(0.012 * q, -0.088, -0.420), 2)])
		s.tri([s.v(Vector3(0.062 * q, -0.052, -0.530), 2), s.v(Vector3(0.022 * q, -0.088, -0.522), 2), s.v(Vector3(0.012 * q, -0.088, -0.420), 2)])
		s.ball(Vector3(0.0385 * q, 0.036, 0.440), Vector3(0.0085, 0.0095, 0.0095), 3, 6, 4)
	s.ball(Vector3(0, 0.014, 0.496), Vector3(0.012, 0.009, 0.008), 4, 6, 4)
	return s.mesh()

## A cormorant, one high as it stands, +z its bill. Parts: 0 the body, 1 a wing (its folded place kept beside it), 2 the head, 3 the bill, 4 the legs, 5 the tail.
static func _shag() -> ArrayMesh:
	var s := Wild.Shape.new()
	s.loft([[Vector3(0, 0.12, -0.17), 0.020, 0.018], [Vector3(0, 0.19, -0.13), 0.056, 0.055], [Vector3(0, 0.29, -0.075), 0.088, 0.088], [Vector3(0, 0.40, -0.025), 0.094, 0.094], [Vector3(0, 0.49, 0.014), 0.080, 0.082], [Vector3(0, 0.555, 0.044), 0.054, 0.056],
		[Vector3(0, 0.605, 0.056), 0.040, 0.041], [Vector3(0, 0.650, 0.046), 0.033, 0.034], [Vector3(0, 0.695, 0.022), 0.029, 0.030], [Vector3(0, 0.735, 0.010), 0.028, 0.030]], 0, 10)
	s.loft([[Vector3(0, 0.725, 0.000), 0.024, 0.020], [Vector3(0, 0.760, 0.014), 0.031, 0.031], [Vector3(0, 0.770, 0.050), 0.029, 0.029], [Vector3(0, 0.765, 0.083), 0.019, 0.019]], 2, 9)
	s.loft([[Vector3(0, 0.763, 0.075), 0.014, 0.015], [Vector3(0, 0.759, 0.115), 0.009, 0.010], [Vector3(0, 0.755, 0.150), 0.007, 0.008], [Vector3(0, 0.744, 0.161), 0.004, 0.008]], 3, 6)
	for q: float in [-1.0, 1.0]:
		# the arm, the hand, and the feathers under them, each a little shorter than the one before
		var T := [[Vector3(0.05, 0.53, -0.02), Vector3(0.05, 0.53, -0.02)], [Vector3(0.21, 0.60, -0.045), Vector3(0.085, 0.42, -0.10)], [Vector3(0.36, 0.575, 0.0), Vector3(0.085, 0.51, 0.015)], [Vector3(0.47, 0.50, -0.015), Vector3(0.080, 0.36, -0.07)], [Vector3(0.555, 0.38, -0.03), Vector3(0.045, 0.16, -0.17)]]
		var U := [[Vector3(0.06, 0.25, -0.085), Vector3(0.055, 0.24, -0.12)], [Vector3(0.20, 0.285, -0.075), Vector3(0.075, 0.24, -0.13)], [Vector3(0.335, 0.26, -0.045), Vector3(0.082, 0.24, -0.11)], [Vector3(0.445, 0.245, -0.045), Vector3(0.070, 0.19, -0.13)], [Vector3(0.540, 0.295, -0.04), Vector3(0.045, 0.14, -0.175)]]
		var a := []
		for w: Array in [T, U]:
			for e: Array in w: a.append(s.v(e[0] * Vector3(q, 1, 1), 1, e[1] * Vector3(q, 1, 1)))
		for k in 4: s.tri([a[k], a[k + 1], a[k + 5], a[k + 1], a[k + 6], a[k + 5]])
		for k in 9:      # the ends of the feathers
			var u := k / 9.0 * 4.0
			var w := (k + 1) / 9.0 * 4.0
			var i := mini(int(u), 3)
			var i2 := mini(int(w), 3)
			var c: Vector3 = (U[i][0] as Vector3).lerp(U[i + 1][0], u - i)
			var e: Vector3 = (U[i2][0] as Vector3).lerp(U[i2 + 1][0], w - i2)
			var cf: Vector3 = (U[i][1] as Vector3).lerp(U[i + 1][1], u - i)
			var ef: Vector3 = (U[i2][1] as Vector3).lerp(U[i2 + 1][1], w - i2)
			var f := (c + e) * 0.5 + Vector3(0.012 + 0.03 * k / 9.0, -0.045, 0.0)
			s.tri([s.v(c * Vector3(q, 1, 1), 1, cf * Vector3(q, 1, 1)), s.v(e * Vector3(q, 1, 1), 1, ef * Vector3(q, 1, 1)), s.v(f * Vector3(q, 1, 1), 1, ((cf + ef) * 0.5 + Vector3(0, -0.03, -0.01)) * Vector3(q, 1, 1))])
		s.loft([[Vector3(0.036 * q, 0.19, -0.075), 0.016, 0.016], [Vector3(0.042 * q, 0.076, -0.045), 0.010, 0.010]], 4, 5)
		s.tri([s.v(Vector3(0.042 * q, 0.082, -0.065), 4), s.v(Vector3((0.042 + 0.035) * q, 0.076, 0.030), 4), s.v(Vector3((0.042 - 0.022) * q, 0.076, 0.035), 4)])
	s.tri([s.v(Vector3(-0.022, 0.15, -0.165), 5), s.v(Vector3(0.022, 0.15, -0.165), 5), s.v(Vector3(0.045, 0.02, -0.255), 5)])
	s.tri([s.v(Vector3(-0.022, 0.15, -0.165), 5), s.v(Vector3(0.045, 0.02, -0.255), 5), s.v(Vector3(-0.045, 0.02, -0.255), 5)])
	return s.mesh()
