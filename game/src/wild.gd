class_name Wild
extends Node3D
## The small life of the wood, the meadow, the shore and the lakes (Robin, 2026-12-27: "walking around in the forest/on the beach should feel immersive and beautiful"; what there is of it and every number are mine):
## finches that come down out of a tree to feed and burst up again when he walks into them; waders that run along the wash before him and fly low out over the water to a new place;
## a hare that sits up, looks at him and is gone; a fish that jumps; butterflies over the grass in the sun, dragonflies at the lakes, midges dancing in the low light;
## a leaf let go by the tree he walks under; dust, pollen and a seed on its tuft where the sun comes in. None of it wants anything of him, none of it can be taken.
## Sky3 starts it and calls tick once a frame. The shapes are moved in shaders/wild.gdshaderinc and mote.gdshaderinc.

## s: from bill to tail in metres (a little more than they are, or he would not see them); far: how near he comes before they go; v: how fast they fly; bill: how long; bar: how pale the bar on the wing.
const KIND := {
	"finch": {"s": 0.24, "far": 5.5, "v": 8.5, "n": [5, 9], "beat": 34.0, "bill": 0.10, "legs": 0.6, "back": "7a5334", "wing": "3a2c22", "belly": "e0b483", "head": "2c2620", "leg": "6b4a34", "bar": 0.7},
	"tit": {"s": 0.20, "far": 4.5, "v": 7.5, "n": [3, 6], "beat": 38.0, "bill": 0.07, "legs": 0.6, "back": "6f7a4a", "wing": "4a5a68", "belly": "e2c65a", "head": "1f2228", "leg": "4a4a52", "bar": 0.4},
	"catcher": {"s": 0.46, "far": 9.5, "v": 11.5, "n": [2, 4], "beat": 15.0, "bill": 0.27, "legs": 1.15, "back": "1d1c20", "wing": "201f24", "belly": "efe9dd", "head": "1a191d", "leg": "c96a4a", "bar": 1.0},
	"dunlin": {"s": 0.25, "far": 7.5, "v": 12.0, "n": [6, 11], "beat": 24.0, "bill": 0.18, "legs": 0.9, "back": "8d6b4c", "wing": "54453a", "belly": "e6ddcd", "head": "9a7b5c", "leg": "2e2a28", "bar": 0.8},
	"sparrow": {"s": 0.24, "far": 4.2, "v": 8.0, "n": [4, 8], "beat": 36.0, "bill": 0.07, "legs": 0.6, "back": "7d5a3a", "wing": "5b3d28", "belly": "b3a695", "head": "6b5040", "leg": "9a7560", "bar": 0.55},
	"wagtail": {"s": 0.27, "far": 4.4, "v": 9.0, "n": [1, 1], "beat": 28.0, "bill": 0.08, "legs": 1.0, "back": "8b9198", "wing": "3a3c42", "belly": "eceae4", "head": "17171a", "leg": "1a1a1c", "bar": 0.85},
	"robin": {"s": 0.22, "far": 3.6, "v": 7.5, "n": [1, 1], "beat": 34.0, "bill": 0.06, "legs": 1.0, "back": "6d5c40", "wing": "5a4a34", "belly": "d9672a", "head": "c9662f", "leg": "4a3a30", "bar": 0.0},
	# the north's: the white grouse in small coveys on the open snow, and ravens, two by two
	"ptarmigan": {"s": 0.40, "far": 5.0, "v": 10.5, "n": [3, 6], "beat": 30.0, "bill": 0.06, "legs": 0.45, "back": "d9dfe8", "wing": "eef2f8", "belly": "f4f6fa", "head": "dfe4ec", "leg": "e8ecf2", "bar": 0.0},
	"raven": {"s": 0.62, "far": 8.0, "v": 9.0, "n": [1, 3], "beat": 11.0, "bill": 0.13, "legs": 0.9, "back": "17181d", "wing": "1b1d24", "belly": "1c1d22", "head": "14151a", "leg": "121216", "bar": 0.0}}
const SKIN := [Color(0.93, 0.86, 0.30), Color(0.90, 0.88, 0.82), Color(0.36, 0.50, 0.86), Color(0.86, 0.42, 0.12)]   ## the butterflies: brimstone, white, blue, tortoiseshell
const GLASS := [Color(0.10, 0.36, 0.62), Color(0.16, 0.46, 0.22), Color(0.60, 0.20, 0.10)]                           ## the dragonflies

static var it: Wild
static var flocks: Array[Flock] = []
static var hares: Array[Hare] = []

# ---------------------------------------------------------------- the moment, as they all see it

static var p := Vector3.ZERO          ## where he is, how fast he goes, the way he goes
static var v := 0.0
static var yaw := 0.0
static var sneak := false
static var loud := 0.0                ## seconds since something was heard far off: startle() sets it
static var off := false               ## under the ground, or no hero
static var trees := []                ## those within 48 m: [where, how high, far from him, what kind], looked for now and then
static var roofs := []                ## the houses he is among, as trees are said: small birds live under their eaves
static var near := []                 ## of those the leafy ones he walks under
static var wood := 0.0                ## how deep in the wood he is, 0 to 1

class Row:
	var mm := MultiMesh.new()
	var mi := MultiMeshInstance3D.new()
	var mat: ShaderMaterial
	var buf := PackedFloat32Array()
	var n := 0
	var most := 0
	func put(q: Array) -> void:
		if n >= most: return
		var i := n * 12
		for w: float in q:
			buf[i] = w
			i += 1
		n += 1
	func send() -> void:
		mi.visible = n > 0
		mm.visible_instance_count = n
		if n: mm.buffer = buf
		n = 0

var rows := {}
var _look := 0.0

func start() -> void:
	it = self
	flocks = []
	hares = []
	trees = []
	near = []
	_shapes()

func _row(name_: String, mesh: ArrayMesh, most: int, file: String, modes: String, defs: Array, shade := false) -> Row:
	var r := Row.new()
	r.most = most
	r.buf.resize(most * 12)
	r.mat = Data.shader(file, modes, defs)
	r.mm.transform_format = MultiMesh.TRANSFORM_3D
	r.mm.mesh = mesh
	r.mm.instance_count = most
	r.mm.visible_instance_count = 0
	r.mm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	r.mi.multimesh = r.mm
	r.mi.material_override = r.mat
	r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shade else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.mi.visible = false
	add_child(r.mi)
	rows[name_] = r
	return r

func _shapes() -> void:
	const OWN := "cull_disabled, skip_vertex_transform"
	var b := _row("bird", _bird(), 48, "wild", OWN, ["BIRD", "INK .30"], true)
	for q in [["uBack", "back"], ["uWing", "wing"], ["uBelly", "belly"], ["uHead", "head"], ["uLeg", "leg"]]:
		var c := PackedVector3Array()
		for k: String in KIND: c.append(Sky3.hex("#" + KIND[k][q[1]]))
		b.mat.set_shader_parameter(q[0], c)
	var made := PackedVector3Array()
	for k: String in KIND: made.append(Vector3(KIND[k].bill, KIND[k].legs, KIND[k].bar))
	b.mat.set_shader_parameter("uMade", made)
	Critters.start(self)
	_row("fly", _butterfly(), 10, "wild", OWN, ["FLY", "INK 0."])
	_row("dragon", _dragonfly(), 6, "wild", OWN, ["DRAGON", "INK .1"])
	_row("leaf", _card(), 34, "wild", OWN, ["LEAFLET", "INK 0."])
	_row("hare", _hare_shape(), 3, "wild", OWN, ["HARE", "INK .55"], true)
	_row("fish", _fish_shape(), 4, "wild", OWN, ["FISH", "INK .4"])
	var beams := _row("beams", _card(), 22, "shaft", "cull_disabled, depth_draw_never, skip_vertex_transform, blend_add", ["SEED 83u"])
	beams.mm.visible_instance_count = 22
	beams.mat.render_priority = 7
	for q in [["dust", "DUST", 640, "blend_add"], ["midge", "MIDGE", 96, "blend_mix"]]:
		var r := _row(q[0], _card(), q[2], "mote", "cull_disabled, depth_draw_never, skip_vertex_transform, " + q[3], [q[1], "SEED %du" % (71 + q[2])])
		r.mm.visible_instance_count = q[2]
		r.mat.render_priority = 8

# ---------------------------------------------------------------- the shapes

class Shape:
	var p := PackedVector3Array()
	var f := PackedFloat32Array()
	var k := PackedVector2Array()
	var ix := PackedInt32Array()
	func v(at: Vector3, part: float, fold := Vector3.INF) -> int:
		var w := at if fold == Vector3.INF else fold
		p.append(at)
		f.append_array([w.x, w.y, w.z])
		k.append(Vector2(part, 0))
		return p.size() - 1
	func tri(a: Array) -> void: ix.append_array(a)
	func ball(c: Vector3, r: Vector3, part: float, m := 8, n := 6, egg := 0.0) -> void:
		var b := p.size()
		for i in n + 1:
			for j in m:
				var a := i / float(n) * PI
				var q := j / float(m) * TAU
				var e := 1.0 - egg * maxf(0.0, -cos(a))
				v(c + Vector3(sin(a) * cos(q) * r.x * e, sin(a) * sin(q) * r.y * e, cos(a) * r.z), part)
		for i in n:
			for j in m:
				var a := b + i * m + j
				var c2 := b + i * m + (j + 1) % m
				tri([a, a + m, c2, c2, a + m, c2 + m])
	## Rings along a line: each [where, half its breadth, half its height]. along: how far on, kept in the fold's x.
	func loft(R: Array, part: float, m := 9) -> void:
		var b := p.size()
		var n := R.size()
		for i in n:
			var o: Vector3 = R[i][0]
			var way: Vector3 = ((R[mini(i + 1, n - 1)][0] as Vector3) - (R[maxi(i - 1, 0)][0] as Vector3)).normalized()
			var side := Vector3.RIGHT if absf(way.x) < 0.9 else Vector3.BACK
			var up := way.cross(side).normalized()
			side = up.cross(way).normalized()
			for j in m:
				var a := j / float(m) * TAU
				v(o + side * cos(a) * float(R[i][1]) + up * sin(a) * float(R[i][2]), part, Vector3(i / float(n - 1), 0, 0))
		for i in n - 1:
			for j in m:
				var a := b + i * m + j
				var c := b + i * m + (j + 1) % m
				tri([a, a + m, c, c, a + m, c + m])
	func mesh() -> ArrayMesh:
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		s.set_custom_format(0, SurfaceTool.CUSTOM_RGB_FLOAT)
		for i in p.size():
			s.set_uv(k[i])
			s.set_custom(0, Color(f[i * 3], f[i * 3 + 1], f[i * 3 + 2]))
			s.set_smooth_group(0)
			s.add_vertex(p[i])
		for i in ix: s.add_index(i)
		s.generate_normals()
		return s.commit()

static func _card() -> ArrayMesh:
	var s := Shape.new()
	for q: Vector3 in [Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)]: s.v(q, 0.0)
	s.tri([0, 1, 2, 0, 2, 3])
	return s.mesh()

## Part 0 the body (back over belly), 1 the wing, 2 the head, 3 bill and legs, 4 the tail; a wing's corners know where they lie when it is folded.
static func _bird() -> ArrayMesh:
	var s := Shape.new()
	s.ball(Vector3.ZERO, Vector3(0.155, 0.17, 0.31), 0.0, 8, 6, 0.22)
	s.ball(Vector3(0, 0.15, 0.27), Vector3(0.105, 0.105, 0.12), 2.0, 7, 5)
	var a := s.v(Vector3(-0.025, 0.15, 0.37), 3)
	var b := s.v(Vector3(0.025, 0.15, 0.37), 3)
	var c := s.v(Vector3(0, 0.18, 0.37), 3)
	var d := s.v(Vector3(0, 0.13, 0.38), 3.5)
	s.tri([a, b, d, b, c, d, c, a, d])
	a = s.v(Vector3(-0.06, 0.03, -0.24), 4)
	b = s.v(Vector3(0.06, 0.03, -0.24), 4)
	c = s.v(Vector3(-0.10, 0.02, -0.56), 4)
	d = s.v(Vector3(0.10, 0.02, -0.56), 4)
	s.tri([a, b, c, b, d, c])
	for e: float in [-1.0, 1.0]:
		var W := []
		for q in [[0.12, 0.16, -0.15, 0.150, 0.09, 0.14, 0.145, -0.07, 0.02], [0.46, 0.24, -0.13, 0.158, 0.07, 0.00, 0.140, -0.06, -0.14], [0.80, 0.10, -0.12, 0.110, 0.06, -0.24, 0.085, 0.00, -0.28], [1.0, -0.06, -0.10, 0.050, 0.05, -0.47, 0.040, 0.03, -0.48]]:
			W.append([s.v(Vector3(e * q[0], 0.06, q[1]), 1, Vector3(e * q[3], q[4], q[5])), s.v(Vector3(e * q[0], 0.06, q[2]), 1, Vector3(e * q[6], q[7], q[8]))])
		for i in 3: s.tri([W[i][0], W[i][1], W[i + 1][0], W[i][1], W[i + 1][1], W[i + 1][0]])
		for w in [[0.012, 0.0], [0.0, 0.012]]:
			a = s.v(Vector3(e * 0.06 - w[0], -0.12, -0.02 - w[1]), 3.2)
			b = s.v(Vector3(e * 0.06 + w[0], -0.12, -0.02 + w[1]), 3.2)
			c = s.v(Vector3(e * 0.06 - w[0], -0.36, 0.01 - w[1]), 3.3)
			d = s.v(Vector3(e * 0.06 + w[0], -0.36, 0.01 + w[1]), 3.3)
			s.tri([a, b, c, b, d, c])
	return s.mesh()

static func _butterfly() -> ArrayMesh:
	var s := Shape.new()
	for q in [[0, 0.55], [0.62, 0.75], [0.95, 0.35], [0.55, -0.08], [0.70, -0.5], [0.35, -0.75], [0, -0.35], [-0.62, 0.75], [-0.95, 0.35], [-0.55, -0.08], [-0.70, -0.5], [-0.35, -0.75]]: s.v(Vector3(q[0], 0, q[1]), 0)
	s.tri([0, 1, 2, 0, 2, 3, 0, 3, 6, 3, 4, 5, 3, 5, 6, 0, 8, 7, 0, 9, 8, 0, 6, 9, 9, 11, 10, 9, 6, 11])
	return s.mesh()

## A body like a needle, a great head and four clear wings, one unit from head to tail.
static func _dragonfly() -> ArrayMesh:
	var s := Shape.new()
	s.loft([[Vector3(0, 0, -0.62), 0.012, 0.012], [Vector3(0, 0.0, -0.10), 0.020, 0.020], [Vector3(0, 0.01, 0.02), 0.045, 0.05], [Vector3(0, 0.01, 0.20), 0.05, 0.055], [Vector3(0, 0, 0.27), 0.02, 0.02]], 0.0, 6)
	s.ball(Vector3(0, 0.005, 0.31), Vector3(0.062, 0.042, 0.045), 0.2, 6, 4)
	for e: float in [-1.0, 1.0]:
		for w in [[1.0, 0.18, 0.10], [2.0, 0.06, -0.10]]:
			var a := s.v(Vector3(e * 0.03, 0.04, w[1]), w[0])
			var b := s.v(Vector3(e * 0.36, 0.04, w[1] + w[2] * 0.6 + 0.05), w[0])
			var c := s.v(Vector3(e * 0.62, 0.04, w[1] + w[2]), w[0])
			var d := s.v(Vector3(e * 0.36, 0.04, w[1] + w[2] * 0.4 - 0.08), w[0])
			s.tri([a, b, d, b, c, d])
	return s.mesh()

## A hare, 58 cm from nose to rump, in metres: long hind legs folded under it, a high rump, ears as long as its head.
static func _hare_shape() -> ArrayMesh:
	var s := Shape.new()
	var L := func(R: Array, part: float, m := 9) -> void:
		var P := []
		for q: Array in R: P.append([Vector3(q[0], q[1], q[2]), q[3], q[4]])
		s.loft(P, part, m)
	L.call([[0, 0.17, -0.285, 0.004, 0.004], [0, 0.172, -0.268, 0.052, 0.062], [0, 0.178, -0.215, 0.086, 0.104], [0, 0.186, -0.14, 0.095, 0.115], [0, 0.183, -0.05, 0.084, 0.098], [0, 0.183, 0.04, 0.074, 0.084], [0, 0.196, 0.11, 0.062, 0.076], [0, 0.224, 0.16, 0.046, 0.056], [0, 0.262, 0.195, 0.034, 0.040]], 0.0, 12)
	L.call([[0, 0.270, 0.160, 0.004, 0.004], [0, 0.283, 0.172, 0.034, 0.036], [0, 0.294, 0.205, 0.042, 0.045], [0, 0.288, 0.245, 0.036, 0.038], [0, 0.276, 0.285, 0.026, 0.027], [0, 0.268, 0.308, 0.013, 0.014], [0, 0.267, 0.314, 0.002, 0.002]], 6.0, 10)
	s.ball(Vector3(0, 0.215, -0.292), Vector3(0.026, 0.032, 0.030), 4.0, 7, 5)
	for e: float in [-1.0, 1.0]:
		L.call([[e * 0.018, 0.325, 0.205, 0.010, 0.008], [e * 0.026, 0.355, 0.202, 0.021, 0.009], [e * 0.034, 0.395, 0.196, 0.024, 0.009], [e * 0.040, 0.430, 0.190, 0.017, 0.007], [e * 0.043, 0.455, 0.186, 0.003, 0.003]], 3.0, 8)
		s.ball(Vector3(e * 0.037, 0.300, 0.232), Vector3(0.0065, 0.0095, 0.010), 5.0, 6, 4)
		# the hind leg: thigh, shank folded back, the long foot flat on the ground
		L.call([[e * 0.060, 0.235, -0.13, 0.010, 0.020], [e * 0.076, 0.190, -0.125, 0.040, 0.066], [e * 0.082, 0.125, -0.095, 0.034, 0.056], [e * 0.080, 0.085, -0.075, 0.022, 0.034], [e * 0.078, 0.052, -0.125, 0.014, 0.017], [e * 0.076, 0.024, -0.165, 0.013, 0.014], [e * 0.076, 0.013, -0.12, 0.015, 0.012], [e * 0.078, 0.011, -0.05, 0.016, 0.011], [e * 0.078, 0.009, -0.018, 0.005, 0.005]], 1.0, 8)
		L.call([[e * 0.040, 0.185, 0.115, 0.012, 0.030], [e * 0.043, 0.130, 0.120, 0.018, 0.024], [e * 0.041, 0.075, 0.128, 0.011, 0.013], [e * 0.040, 0.025, 0.134, 0.010, 0.011], [e * 0.040, 0.010, 0.150, 0.012, 0.009], [e * 0.040, 0.007, 0.170, 0.004, 0.004]], 2.0, 7)
	return s.mesh()

## A fish one unit long: 0 the body, 1 the fins.
static func _fish_shape() -> ArrayMesh:
	var s := Shape.new()
	s.loft([[Vector3(0, 0, 0.50), 0.004, 0.004], [Vector3(0, 0.002, 0.45), 0.030, 0.042], [Vector3(0, 0.006, 0.34), 0.050, 0.082], [Vector3(0, 0.008, 0.16), 0.060, 0.108], [Vector3(0, 0.004, -0.06), 0.050, 0.094], [Vector3(0, 0, -0.24), 0.030, 0.056], [Vector3(0, 0, -0.36), 0.014, 0.034], [Vector3(0, 0, -0.40), 0.004, 0.030]], 0.0, 9)
	var F := [[Vector3(0, 0, -0.36), Vector3(0, 0.13, -0.54), Vector3(0, 0.0, -0.47)], [Vector3(0, 0, -0.36), Vector3(0, -0.13, -0.54), Vector3(0, 0.0, -0.47)], [Vector3(0, 0.10, 0.10), Vector3(0, 0.185, -0.02), Vector3(0, 0.085, -0.10)], [Vector3(0, -0.07, -0.10), Vector3(0, -0.14, -0.20), Vector3(0, -0.055, -0.22)],
		[Vector3(0.045, -0.03, 0.26), Vector3(0.12, -0.08, 0.14), Vector3(0.05, -0.05, 0.18)], [Vector3(-0.045, -0.03, 0.26), Vector3(-0.12, -0.08, 0.14), Vector3(-0.05, -0.05, 0.18)]]
	for f: Array in F: s.tri([s.v(f[0], 1), s.v(f[1], 1), s.v(f[2], 1)])
	return s.mesh()

# ---------------------------------------------------------------- the ground, as they ask it

static func _steep(x: float, z: float) -> float:
	return Vector2(Land.height(x + 0.6, z) - Land.height(x - 0.6, z), Land.height(x, z + 0.6) - Land.height(x, z - 0.6)).length() / 1.2

## Nothing stands within r of it.
static func _open(x: float, z: float, r: float) -> bool:
	for q: Array in Things.near(x, z):
		if absf(q[0] - x) < 3.0 and absf(q[1] - z) < 3.0 and Vector2(q[0] - x, q[1] - z).length() < q[2] + r: return false
	return true

## Which way the water lies.
static func _out(x: float, z: float) -> Vector2:
	var g := Vector2(Land.coast(x + 1.5, z) - Land.coast(x - 1.5, z), Land.coast(x, z + 1.5) - Land.coast(x, z - 1.5))
	return -g / maxf(g.length(), 1e-5)

## A tree to come out of or go into: the crown nearest such a place. Vector3.INF: none.
static func _crown(x: float, z: float, lo: float, hi: float) -> Vector3:
	var b := []
	var m := INF
	for t: Array in trees + roofs:
		var d := Vector2(t[0].x - x, t[0].z - z).length()
		if d < lo or d > hi: continue
		var k := absf(d - (lo + hi) * 0.4) + randf() * 8.0
		if k < m:
			m = k
			b = t
	if not b: return Vector3.INF
	return b[0] + Vector3((randf() - 0.5) * 1.2, b[1] * (0.55 + 0.2 * randf()), (randf() - 0.5) * 1.2)

static func _any(w: float) -> Vector3: return Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * w
static func _ease(k: float, dt: float) -> float: return 1.0 - exp(-k * dt)

## Something loud was heard (a tree that falls, a fight): the birds and the hares within 26 m are off.
static func startle() -> void: loud = 0.6

# ---------------------------------------------------------------- the birds

class Bird:
	var p := Vector3.ZERO
	var yaw := randf() * TAU
	var nose := 0.0       ## how far its nose is down, and how far it is to be
	var want := 0.0
	var roll := 0.0
	var fold := 0.0
	var hop := 0.0
	var ph := randf() * TAU
	var size := 0.92 + randf() * 0.16
	var t := randf() * 2.0
	var there := false    ## in the tree, or gone over the sea
	# on the wing: from a over m to b in d seconds, t0 of them gone
	var air := false
	var a: Vector3
	var b: Vector3
	var m: Vector3
	var t0 := 0.0
	var d := 1.0
	# on the ground
	var run := false
	var side := 0.0
	var prob := false
	var leap := 0.0
	var l := 0.0
	func fly(to: Vector3, v: float, lift: float, wait := 0.0) -> void:
		air = true
		a = p
		b = to
		var w := p.distance_to(to)
		m = p.lerp(to, 0.45) + Vector3((randf() - 0.5) * w * 0.22, lift, (randf() - 0.5) * w * 0.22)
		t0 = -wait
		d = maxf(0.5, w * 1.08 / v)

class Flock:
	var kind: String
	var K: Dictionary
	var nr := 0
	var sea := false
	var st := "in"        ## in: coming, down: on the ground, up: off again
	var t := 0.0
	var live := 30.0 + randf() * 40.0
	var moved := 0
	var back := false     ## they come down again further on
	var L: Array[Bird] = []

var _next := 4.0

static func flock(kind: String, x: float, z: float) -> Flock:
	var F := Flock.new()
	F.kind = kind
	F.K = KIND[kind]
	F.nr = KIND.keys().find(kind)
	F.sea = kind == "catcher" or kind == "dunlin"
	var from := Vector3.INF if F.sea else _crown(x, z, 2.0, 26.0)
	var a0 := randf() * TAU
	for i in randi_range(F.K.n[0], F.K.n[1]):
		var bx := x
		var bz := z
		var good := false
		for j in 14:
			var a := randf() * TAU
			var d := (0.6 if F.sea else 0.4) + randf() * (3.6 if F.sea else 2.4)
			bx = x + cos(a) * d
			bz = z + sin(a) * d
			var s := Land.coast(bx, bz)
			good = _open(bx, bz, 0.25) and (not F.sea or s > 0.25 and s < 2.6)
			if good: break
		if not good:
			bx = x + (randf() - 0.5) * 0.8
			bz = z + (randf() - 0.5) * 0.8
		var b := Bird.new()
		var tree := from != Vector3.INF
		if tree: b.p = from + _any(2.0)
		else:
			var q := _out(x, z) if F.sea else Vector2(cos(a0), sin(a0))
			b.p = Vector3(x + q.x * 55.0, Land.height(x, z) + (6.0 if F.sea else 19.0), z + q.y * 55.0) + _any(6.0) * Vector3(1, 0.3, 1)
		b.fly(Vector3(bx, Land.height(bx, bz), bz), F.K.v * 0.8, 0.5 if tree else 2.0, randf() * 0.9)
		F.L.append(b)
	flocks.append(F)
	return F

static func _scare(F: Flock) -> void:
	F.st = "up"
	F.t = 0.0
	F.moved += 1
	var c := Vector3.ZERO
	for b in F.L: c += b.p / F.L.size()
	var d := Vector2(c.x - p.x, c.z - p.z)
	var far := maxf(d.length(), 0.01)
	d /= far
	F.back = false
	if F.sea:
		var o := _out(c.x, c.z)
		var s := Vector2(-o.y, o.x)
		if s.dot(d) < 0.0: s = -s
		var to := Vector3.INF
		if F.moved < 4:   # a new place further along the wash
			for i in 14:
				var l := 24.0 + randf() * 16.0
				var q := Vector2(c.x, c.z) + s * l + d * i
				for e in range(-9, 10):
					var w := q + o * e
					var k := Land.coast(w.x, w.y)
					if k > 0.5 and k < 2.0 and _steep(w.x, w.y) < 0.35 and _open(w.x, w.y, 0.4):
						to = Vector3(w.x, Land.height(w.x, w.y), w.y)
						break
				if to != Vector3.INF: break
		F.back = to != Vector3.INF
		for b in F.L:
			if not F.back:
				b.fly(Vector3(c.x + o.x * 120.0 + s.x * 60.0, 11.0, c.z + o.y * 120.0 + s.y * 60.0) + _any(12.0) * Vector3(1, 0.3, 1), F.K.v, 1.6, randf() * 0.35)
				continue
			var g := to + _any(4.0)
			var k := Land.coast(g.x, g.z)
			if k < 0.25 or k > 3.0: g = to + _any(1.0)
			g.y = Land.height(g.x, g.z)
			b.fly(g, F.K.v, 1.6, randf() * 0.35)
			b.m += Vector3(o.x * 13.0, 0, o.y * 13.0)
			b.m.y = 1.6 + randf() * 1.2
			b.d *= 1.25
	else:
		var tree := _crown(p.x + d.x * 26.0, p.z + d.y * 26.0, 0.0, 20.0)
		if tree == Vector3.INF: tree = _crown(c.x, c.z, 9.0, 40.0)
		for b in F.L:
			var g := tree + _any(2.0) if tree != Vector3.INF else Vector3(c.x + d.x * 60.0, Land.height(c.x, c.z) + 19.0, c.z + d.y * 60.0) + _any(14.0) * Vector3(1, 0.4, 1)
			b.fly(g, F.K.v, 1.4 + randf(), randf() * randf() * 0.45)
	Snd.at("sflap", c, 0.22 if F.sea else 0.34, 1.7 if F.sea else 2.3)

static func _feed(F: Flock, b: Bird, dt: float) -> void:
	b.t -= dt
	b.fold = minf(1.0, b.fold + dt * 5.0)
	if F.sea:   # a run along the wash, a stop, the bill into the sand; when he comes nearer they only run faster
		var d := Vector2(b.p.x - p.x, b.p.z - p.z)
		var shy: bool = d.length() < F.K.far * 1.7
		if b.t < 0.0:
			b.run = not b.run or shy
			b.t = 0.5 + randf() * (1.6 if b.run else 1.3)
			if b.run and (not shy and randf() < 0.35 or b.side == 0.0): b.side = 1.0 if randf() < 0.5 else -1.0
			b.prob = not b.run and randf() < 0.8
		if b.run:
			var o := _out(b.p.x, b.p.z)
			var s := Vector2(-o.y, o.x) * b.side
			if shy and s.dot(d) < 0.0:
				b.side = -b.side
				s = -s
			var e := clampf((Land.coast(b.p.x, b.p.z) - 0.9 - 0.5 * sin(b.ph * 0.05 + b.size * 60.0)) * 0.7, -0.9, 0.9)
			var speed: float = (2.3 if shy else 1.1) * (0.9 if F.K.s > 0.4 else 1.0)
			b.yaw += wrapf(atan2(s.x + o.x * e, s.y + o.y * e) - b.yaw, -PI, PI) * _ease(9.0, dt)
			var nx := b.p.x + sin(b.yaw) * speed * dt
			var nz := b.p.z + cos(b.yaw) * speed * dt
			if _open(nx, nz, 0.12) and Land.height(nx, nz) > -0.02:
				b.p.x = nx
				b.p.z = nz
			else: b.side = -b.side
			b.ph += speed * dt * 14.0
			b.hop = absf(sin(b.ph)) * 0.012
			b.want = 0.05
		else:
			b.hop = 0.0
			b.want = 0.62 + 0.16 * sin(Sky3.time * 13.0 + b.ph) if b.prob else 0.0
	elif b.leap > 0.0:
		b.leap -= dt
		b.p += Vector3(sin(b.yaw), 0, cos(b.yaw)) * b.l * dt / 0.16
		b.hop = sin(PI * (1.0 - maxf(0.0, b.leap) / 0.16)) * 0.05
		b.want = 0.0
	else:
		b.hop = 0.0
		if b.t < 0.0:
			if randf() < 0.45:
				b.t = 0.25 + randf() * 0.5
				b.want = 0.95
			else:
				b.t = 0.15 + randf() * 0.8
				b.want = -0.1
				b.yaw += (randf() - 0.5) * 2.2
				b.l = 0.10 + randf() * 0.16
				if _open(b.p.x + sin(b.yaw) * b.l, b.p.z + cos(b.yaw) * b.l, 0.1): b.leap = 0.16
	b.nose += (b.want - b.nose) * _ease(22.0, dt)
	b.p.y = Land.height(b.p.x, b.p.z)

## True when it has come to where it was going.
static func _wing(F: Flock, b: Bird, dt: float) -> bool:
	b.t0 += dt
	if b.t0 < 0.0: return false
	var u := minf(1.0, b.t0 / b.d)
	var e := u * 1.12 if u < 0.75 else 0.84 + 0.16 * (1.0 - pow(1.0 - (u - 0.75) / 0.25, 1.75))
	var k := 1.0 - e
	var was := b.p
	b.p = b.a * k * k + b.m * 2.0 * k * e + b.b * e * e
	var mid := sin(PI * minf(1.0, e))
	if F.sea: b.p.y = maxf(maxf(b.p.y, Land.height(b.p.x, b.p.z) + 0.1), 0.45 * mid)
	else: b.p.y += sin(b.t0 * 7.0 + b.ph) * 0.28 * mid
	var g := b.p - was
	var h := Vector2(g.x, g.z).length()
	if h > 1e-4:
		var turn := wrapf(atan2(g.x, g.z) - b.yaw, -PI, PI)
		var w := clampf(turn / maxf(dt, 1e-3), -5.0, 5.0)
		b.yaw += turn * _ease(14.0, dt)
		b.roll += (clampf(-w * 0.30, -0.9, 0.9) - b.roll) * _ease(6.0, dt)
		b.nose += (clampf(-atan2(g.y, h), -0.8, 0.7) - (0.7 if u > 0.85 else 0.0) - b.nose) * _ease(10.0, dt)
	b.fold = maxf(0.0, b.fold - dt * 12.0)
	if u < 1.0: return false
	b.air = false
	b.roll = 0.0
	return true

## Where a flock may come down before him: waders on the wash, finches and tits on open ground by a tree.
func _come(dt: float) -> void:
	var N := Sky3.now
	_next -= dt
	if _next > 0.0 or flocks.filter(func(f: Flock) -> bool: return f.kind != "sparrow").size() > 1 or off or Sky3.hour < 4.6 or Sky3.hour > 20.6 or N.rain > 0.35 or N.snow > 0.5 or N.wind > 1.9: return
	_next = 2.5
	var has_sea := flocks.any(func(f: Flock) -> bool: return f.sea)
	var has_land := flocks.any(func(f: Flock) -> bool: return not f.sea and f.kind != "sparrow")
	for i in 16:
		var a := yaw + (randf() - 0.5) * 2.0 if v > 0.6 else randf() * TAU
		var d := 13.0 + randf() * 15.0
		var x := p.x + sin(a) * d
		var z := p.z + cos(a) * d
		var s := Land.coast(x, z)
		var h := Land.height(x, z)
		if absf(h - p.y) > 7.0 or _steep(x, z) > 0.4 or not _open(x, z, 0.7): continue
		if float(Waters.it.snow) > 0.5:      # in the north no wader and no finch, but a covey on the snow or a raven or two
			if s < 6.0 or has_land or Land.fresh(x, z) != null: continue
			flock("raven" if randf() < 0.45 or Rime.deep(x, z) < 0.5 else "ptarmigan", x, z)
			_next = 24.0 + randf() * 30.0
			return
		if s > 0.5 and s < 1.9 and h > 0.02 and h < 0.9 and not has_sea:
			flock("catcher" if randf() < 0.45 else "dunlin", x, z)
			_next = 14.0 + randf() * 16.0
			return
		if s > 7.0 and h > 0.4 and not has_land and Land.fresh(x, z) == null and _crown(x, z, 2.0, 22.0) != Vector3.INF:
			flock("finch" if randf() < 0.6 else "tit", x, z)
			_next = 11.0 + randf() * 16.0
			return

func _birds(dt: float) -> void:
	_come(dt)
	var R: Row = rows.bird
	for i in range(flocks.size() - 1, -1, -1):
		var F := flocks[i]
		F.t += dt
		var close := INF
		var up := 0
		var there := 0
		for b in F.L:
			if b.air:
				if _wing(F, b, dt): b.there = F.st == "up" and not F.back
				if b.air and b.t0 < 0.0 and F.st == "up": _feed(F, b, dt)
				up += 1
			elif not b.there: _feed(F, b, dt)
			if b.there:
				there += 1
				continue
			close = minf(close, Vector2(b.p.x - p.x, b.p.z - p.z).length())
			if F.st == "in" and b.air and b.t0 < 0.0: continue
			var s: float = F.K.s * b.size
			var flies := b.air and b.t0 >= 0.0
			var glide := 0.15 if flies and not F.sea and sin(b.t0 * 7.0 + b.ph + 0.9) < -0.45 else 1.0
			R.put([b.p.x, b.p.y + (0.0 if flies else s * (0.12 + 0.24 * F.K.legs) + b.hop), b.p.z, s, b.yaw, b.nose - (0.0 if flies else 0.22 * (1.0 - minf(1.0, absf(b.nose)))), b.roll, b.fold, (0.12 + sin(b.t0 * F.K.beat + b.ph) * 0.95) * glide if flies else 0.0, F.nr, 0.0, 0.0])
		if not up and (F.st == "in" or F.st == "up" and F.back): F.st = "down"
		var far: float = F.K.far * (0.45 if sneak else 1.5 if v > 7.0 else 1.15 if v > 3.0 else 1.0)
		if F.st == "down" and (close < far or loud > 0.0 and close < 26.0 or F.t > F.live and not F.sea) or F.st == "in" and close < far * 0.7 and F.t > 1.0: _scare(F)
		if there == F.L.size() or close > 95.0 and close < 1e8 or off: flocks.remove_at(i)
	Critters.birds(R, dt)
	R.send()

# ---------------------------------------------------------------- the hare

class Hare:
	var p := Vector3.ZERO
	var yaw := randf() * TAU
	var st := "eat"       ## eat, look (it has seen him), run
	var t := 1.0 + randf() * 3.0
	var ph := 0.0         ## the bound's clock
	var go := 0.0         ## how much it runs
	var up := 0.0         ## how far it sits up
	var ears := 0.0
	var v := 0.0
	var turn := 0.0       ## it runs in turns
	var nose := 0.0
	var tint := 0.9 + randf() * 0.2
	var size := 0.95 + randf() * 0.12

var _hare_in := 12.0

## A hare in the grass where he is going, half in view.
func _hare_comes(dt: float) -> void:
	_hare_in -= dt
	if _hare_in > 0.0 or hares.size() > 1 or off or Sky3.now.rain > 0.4 or p.y < 0.3: return
	_hare_in = 3.0
	for i in 8:
		var a := yaw + (randf() - 0.5) * 1.7
		var d := 24.0 + randf() * 22.0
		var x := p.x + sin(a) * d
		var z := p.z + cos(a) * d
		if Land.coast(x, z) < 8.0 or absf(Land.height(x, z) - p.y) > 9.0 or _steep(x, z) > 0.32 or not _open(x, z, 1.1) or Land.kind_at(x, z) != "" or Land.fresh(x, z) != null: continue
		hare(x, z)
		# they are about most at dawn and dusk
		_hare_in = (25.0 if absf(Sky3.hour - 6.0) < 2.0 or absf(Sky3.hour - 20.0) < 2.0 else 70.0) + randf() * 60.0
		return

static func hare(x: float, z: float) -> Hare:
	var h := Hare.new()
	h.p = Vector3(x, Land.height(x, z), z)
	hares.append(h)
	return h

static func _may_run(x: float, z: float, y: float) -> bool:
	var h := Land.height(x, z)
	return h > 0.25 and absf(h - y) < 1.5 and _open(x, z, 0.25) and Land.fresh(x, z) == null

func _hares(dt: float) -> void:
	_hare_comes(dt)
	for i in range(hares.size() - 1, -1, -1):
		var h := hares[i]
		var to := Vector2(h.p.x - p.x, h.p.z - p.z)
		var d := to.length()
		var far := 5.0 if sneak else 13.0 if v > Hero.RUNS else 9.5
		h.t -= dt
		if h.st != "run" and (d < far or loud > 0.0 and d < 26.0):
			h.st = "run"
			h.t = 0.0
			Snd.at("sflap", h.p, 0.10, 0.6)
		elif h.st == "eat" and d < far * 1.9:
			h.st = "look"
			h.t = 2.0 + randf() * 2.0
		elif h.st == "look" and d > far * 2.3 and h.t < 0.0: h.st = "eat"
		var want_v := 0.0
		if h.st == "run":
			# straight away from him, thrown from side to side; round whatever stands in the way
			if h.t < 0.0:
				h.t = 0.45 + randf() * 0.9
				h.turn = (randf() - 0.5) * 2.2
			var away := atan2(to.x, to.y) + h.turn * clampf(d / 14.0, 0.3, 1.0)
			var best := away
			var least := INF
			for k: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4]:
				var a := away + k
				if absf(k) < least and _may_run(h.p.x + sin(a) * 2.2, h.p.z + cos(a) * 2.2, h.p.y) and _may_run(h.p.x + sin(a) * 1.0, h.p.z + cos(a) * 1.0, h.p.y):
					least = absf(k)
					best = a
			h.yaw += clampf(wrapf(best - h.yaw, -PI, PI), -7.5 * dt, 7.5 * dt)
			want_v = 10.0 if d < 40.0 else 6.5
			h.up = lerpf(h.up, 0.0, _ease(12.0, dt))
			h.ears = lerpf(h.ears, 0.15, _ease(8.0, dt))
		elif h.st == "look":
			h.up = lerpf(h.up, 1.0 if sin(h.tint * 90.0) > 0.0 else 0.35, _ease(4.0, dt))
			h.ears = lerpf(h.ears, 1.0, _ease(10.0, dt))
			if absf(wrapf(atan2(-to.x, -to.y) - h.yaw, -PI, PI)) > 2.0 and h.t < 1.0: h.yaw += dt * 1.2
		else:   # it eats, takes a slow hop, eats
			h.up = lerpf(h.up, 0.0, _ease(3.0, dt))
			h.ears = lerpf(h.ears, 0.35 + 0.25 * sin(Sky3.time * 0.7 + h.tint * 50.0), _ease(5.0, dt))
			if h.t < 0.0:
				h.t = 1.6 + randf() * 3.5
				h.yaw += (randf() - 0.5) * 1.4
				if _may_run(h.p.x + sin(h.yaw) * 0.8, h.p.z + cos(h.yaw) * 0.8, h.p.y): h.v = 1.1
			want_v = h.v if h.t > 1.3 else 0.0
		h.v = lerpf(h.v, want_v, _ease(5.0 if h.st == "run" else 6.0, dt))
		h.go = lerpf(h.go, clampf(h.v / 6.0, 0.0, 1.0), _ease(12.0, dt))
		if h.v > 0.05:
			h.p.x += sin(h.yaw) * h.v * dt
			h.p.z += cos(h.yaw) * h.v * dt
			h.ph += dt * TAU * (h.v / 2.3 if h.v > 3.0 else 1.5)
		var y := Land.height(h.p.x, h.p.z)
		var ahead := Land.height(h.p.x + sin(h.yaw) * 0.3, h.p.z + cos(h.yaw) * 0.3)
		h.nose = lerpf(h.nose, clampf(-atan2(ahead - y, 0.3), -0.7, 0.7), _ease(12.0, dt))
		h.p.y = y
		if d > 75.0 or d > 48.0 and h.st == "run" or off:
			hares.remove_at(i)
			continue
		(rows.hare as Row).put([h.p.x, y + maxf(0.0, sin(h.ph + 0.6)) * 0.17 * h.go + absf(sin(h.ph)) * 0.05 * clampf(h.v, 0.0, 1.0) * (1.0 - h.go), h.p.z, h.size, h.yaw, h.nose + (0.12 if h.st == "eat" else 0.0) * (1.0 - h.go), h.ph, h.go, h.up, h.ears, h.tint, 0.0])
	if hares: (rows.hare as Row).mat.set_shader_parameter("uWhite", 1.0 if Sky3.season == "winter" or float(Waters.it.snow) > 0.5 else 0.0)
	(rows.hare as Row).send()

# ---------------------------------------------------------------- the fish

var _fish := []            ## [from, the way, how long, how big, how long gone]
var _fish_in := 9.0

## One leaps clear of the water at a place, and falls back; many: it is chased, and two or three follow it.
func leap(x: float, z: float, way: float, big := 0.0, many := 0) -> void:
	big = big if big > 0.0 else 0.24 + randf() * randf() * 0.34
	for i in many + 1: _fish.append([Vector3(x + (randf() - 0.5) * 1.4 * minf(i, 1.0), 0, z + (randf() - 0.5) * 1.4 * minf(i, 1.0)), way + (randf() - 0.5) * 0.5, 0.52 + big * 0.5, big * (1.0 if i == 0 else 0.6), -0.13 * i])

func _fishes(dt: float) -> void:
	_fish_in -= dt
	if _fish_in < 0.0 and not off:
		_fish_in = 1.0
		if Sky3.now.rain < 0.6 and Sky3.now.wind < 1.5 and Sky3.season != "winter":
			for i in 6:
				var a := yaw + (randf() - 0.5) * 2.4
				var d := 7.0 + randf() * 32.0
				var x := p.x + sin(a) * d
				var z := p.z + cos(a) * d
				if Waves.depth(x, z) < 0.75 or absf(Waves.level(x, z) - p.y) > 9.0: continue
				leap(x, z, randf() * TAU, 0.0, randi_range(2, 3) if randf() < 0.22 else 0)
				_fish_in = 9.0 + randf() * 26.0
				break
	for i in range(_fish.size() - 1, -1, -1):
		var f: Array = _fish[i]
		var was: float = f[4]
		f[4] += dt
		if f[4] < 0.0: continue
		var w := Vector3(sin(f[1]), 0, cos(f[1]))
		var u: float = f[4] / f[2]
		var at: Vector3 = f[0] + w * u * (0.55 + f[3] * 1.6)
		var y := Waves.level(at.x, at.z)
		if was <= 0.0:
			f[0].y = y
			_plop(at, f[3] * 0.8)
		if u >= 1.0:
			_plop(at, f[3] * 1.5)
			_fish.remove_at(i)
			continue
		var up: float = 9.8 * f[2] * 0.5
		at.y = y - f[3] * 0.25 + up * f[4] - 4.9 * f[4] * f[4]
		(rows.fish as Row).put([at.x, at.y, at.z, f[3], f[1], -atan2(up - 9.8 * f[4], (0.55 + f[3] * 1.6) / f[2]), f[4] * 34.0, (u - 0.5) * 1.6, 0.0, 0.0, 0.0, 0.0])
	(rows.fish as Row).send()

func _plop(at: Vector3, k: float) -> void:
	Bits.splash(at.x, at.z, k)
	Snd.at("splash", at, 0.16 + k * 0.25, 1.9 - k)

# ---------------------------------------------------------------- butterflies and dragonflies

class Fly:
	var p := Vector3(0, -99, 0)
	var g := Vector3.ZERO
	var t := 0.0
	var ph := randf() * 9.0
	var c: Color
	var yaw := 0.0
	var sit := 0.0
	var low := false
	var on := false

var _flies: Array[Fly] = []
var _dragons: Array[Fly] = []

func _butterflies(dt: float) -> void:
	var N := Sky3.now
	var fair: bool = Sky3.season != "winter" and N.rain < 0.05 and N.wind < 1.5 and Sky3.hour > 8.0 and Sky3.hour < 18.5 and N.night < 0.1 and not off
	while _flies.size() < 10:
		_flies.append(Fly.new())
		_flies[-1].c = SKIN[_flies.size() % SKIN.size()].srgb_to_linear()
	for q in _flies:
		var d := Vector2(q.p.x - p.x, q.p.z - p.z).length()
		if not q.on or d > 22.0:
			q.on = false
			if not fair or randf() > dt * 0.8: continue
			var s := randf() * TAU
			var r := 7.0 + randf() * 12.0
			var x := p.x + sin(s) * r
			var z := p.z + cos(s) * r
			if Land.coast(x, z) < 6.0 or Land.height(x, z) < 0.3 or Land.fresh(x, z) != null: continue
			q.p = Vector3(x, Land.height(x, z) + 0.8, z)
			q.g = q.p
			q.on = true
			q.sit = 0.0
		q.t -= dt
		q.ph += dt * (1.2 if q.sit > 0.0 else 17.0)
		if q.sit > 0.0:
			q.sit -= dt
			if d < 1.6 or not fair: q.sit = 0.0
		else:
			if q.t < 0.0:
				q.t = 0.5 + randf() * 1.1
				var s := q.yaw + (randf() - 0.5) * 3.2
				var r := 0.6 + randf() * 1.6
				var x := q.p.x + sin(s) * r
				var z := q.p.z + cos(s) * r
				q.low = randf() < 0.14
				q.g = Vector3(x, Land.height(x, z) + (0.34 if q.low else 0.45 + randf() * 1.2) + (0.0 if fair else 6.0), z)
				if d < 1.8: q.g += Vector3(q.p.x - p.x, 0, q.p.z - p.z) * 1.5
			var gap := q.g - q.p
			q.p += gap * _ease(2.2, dt) + Vector3(0, sin(q.ph) * 0.48 * dt, 0)
			q.yaw += wrapf(atan2(gap.x, gap.z) - q.yaw, -PI, PI) * _ease(6.0, dt)
			if q.low and Vector2(gap.x, gap.z).length() < 0.12:
				q.sit = 1.5 + randf() * 4.0
				q.low = false
			if not fair and q.p.y > Land.height(q.p.x, q.p.z) + 5.0: q.on = false
		(rows.fly as Row).put([q.p.x, q.p.y, q.p.z, 0.055, q.yaw, 1.15 + 0.35 * sin(q.ph) if q.sit > 0.0 else 0.35 + 0.95 * sin(q.ph), q.c.r, q.c.g, q.c.b, 0.0, 0.0, 0.0])
	(rows.fly as Row).send()

## A place by a lake or a river near him, or by reeds; now and then one hunts over the meadow.
func _by_water() -> Vector3:
	var a := randf() * TAU
	var r := 4.0 + randf() * 14.0
	var x := p.x + sin(a) * r
	var z := p.z + cos(a) * r
	var y = Land.fresh(x, z)
	if y != null: return Vector3(x, maxf(y, Land.height(x, z)), z)
	return Vector3(x, Land.height(x, z), z) if randf() < 0.10 and Land.coast(x, z) > 9.0 else Vector3.INF

func _dragonflies(dt: float) -> void:
	var N := Sky3.now
	var fair: bool = Sky3.season == "summer" and N.rain < 0.05 and N.wind < 1.4 and Sky3.hour > 9.0 and Sky3.hour < 19.5 and not off
	while _dragons.size() < 6:
		_dragons.append(Fly.new())
		_dragons[-1].c = GLASS[_dragons.size() % GLASS.size()].srgb_to_linear()
	for q in _dragons:
		if not q.on or Vector2(q.p.x - p.x, q.p.z - p.z).length() > 24.0:
			q.on = false
			if not fair or randf() > dt * 1.5: continue
			var at := _by_water()
			if at == Vector3.INF: continue
			q.p = at + Vector3(0, 0.9, 0)
			q.g = q.p
			q.on = true
		q.t -= dt
		if q.t < 0.0:   # it stands still in the air, then is somewhere else
			q.t = 0.35 + randf() * 1.7
			var to := _by_water()
			var g := q.p + Vector3(randf() - 0.5, 0, randf() - 0.5) * (2.0 if randf() < 0.5 else 8.0)
			if to != Vector3.INF and randf() < 0.25: g = q.p + (to - q.p).limit_length(6.0)
			var f = Land.fresh(g.x, g.z)
			g.y = maxf(Land.height(g.x, g.z), f if f != null else 0.0) + 0.45 + randf() * 1.1 + (0.0 if fair else 8.0)
			q.yaw = atan2(g.x - q.p.x, g.z - q.p.z)
			q.g = g
		q.p += (q.g - q.p) * _ease(5.5, dt)
		if not fair and q.p.y > Land.height(q.p.x, q.p.z) + 6.0: q.on = false
		var c := q.p + Vector3(sin(Sky3.time * 5.0 + q.ph), sin(Sky3.time * 7.0 + q.ph * 3.0), cos(Sky3.time * 6.0 + q.ph)) * 0.012
		(rows.dragon as Row).put([c.x, c.y, c.z, 0.115, q.yaw, clampf((q.g - q.p).length() * 0.12, 0.0, 0.25), q.c.r, q.c.g, q.c.b, 0.0, 0.0, 0.0])
	(rows.dragon as Row).send()

# ---------------------------------------------------------------- a leaf let go

class Leaf:
	var p: Vector3
	var r := randf() * TAU
	var ph := randf() * TAU
	var w := (-1.0 if randf() < 0.5 else 1.0) * (0.7 + randf() * 1.6)
	var v := 0.75 + randf() * 0.45
	var c := 0.0
	var t := 0.0
	var lie := 0.0
	var k := 0.030 + randf() * 0.016

var _leaves: Array[Leaf] = []
var _drop := 0.0

func _let_go(dt: float) -> void:
	var wind: float = Sky3.now.wind
	var fall := Sky3.season == "autumn"
	_drop -= dt
	if _drop < 0.0 and not off and Sky3.season != "winter" and near and _leaves.size() < 34:
		_drop = (0.16 if fall else 0.8) * (0.5 + randf()) / maxf(0.5, wind)
		var t: Array = near[randi() % near.size()]
		var s := randf() * TAU
		var r := sqrt(randf()) * 2.2
		var q := Leaf.new()
		q.p = t[0] + Vector3(cos(s) * r, t[1] * (0.45 + 0.35 * randf()), sin(s) * r)
		q.c = randf() * 0.99 + (1.0 if fall or randf() < 0.3 else 0.0)
		_leaves.append(q)
	var w: Vector2 = Sky3.now.blow * 0.55
	for i in range(_leaves.size() - 1, -1, -1):
		var q := _leaves[i]
		q.t += dt
		var g := Land.height(q.p.x, q.p.z) + 0.02
		if q.lie == 0.0:   # from side to side, as a leaf comes down
			q.ph += dt * 2.6
			var s := sin(q.ph) * 0.9
			q.p += Vector3(w.x + cos(q.r) * s, -q.v * (0.55 + 0.6 * absf(cos(q.ph))), w.y + sin(q.r) * s) * dt
			q.r += q.w * dt
			if q.p.y < g:
				q.p.y = g
				q.lie = 0.001
		else:
			q.lie += dt
			if q.lie > 9.0:
				_leaves.remove_at(i)
				continue
		var f := minf(1.0, q.lie * 6.0)
		(rows.leaf as Row).put([q.p.x, q.p.y, q.p.z, q.k * (clampf((9.0 - q.lie) / 2.0, 0.0, 1.0) if q.lie > 0.0 else minf(1.0, q.t * 3.0)), q.r, sin(q.ph) * 0.9 * (1.0 - f), cos(q.ph) * (1.0 - f), q.c, 0.0, 0.0, 0.0, 0.0])
	(rows.leaf as Row).send()

# ---------------------------------------------------------------- dust and midges

var _gone := Vector3.ZERO
var _swarm := [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]

func _air(dt: float) -> void:
	var N := Sky3.now
	var sunny: float = 0.0 if off or Sky3.season == "winter" else clampf(1.0 - N.night * 1.4, 0.0, 1.0) * (1.0 - Sky3.ss(0.05, 0.4, N.rain)) * (1.0 - Sky3.ss(0.2, 0.6, N.mist))
	var D: Row = rows.dust
	var k := sunny * (0.42 + 0.58 * wood) * clampf(p.y - 0.2, 0.25, 1.0)
	D.mi.visible = k > 0.02
	if D.mi.visible:
		var w: Vector2 = N.blow * 0.22
		_gone = (_gone + Vector3(w.x, -0.02, w.y) * dt).posmodv(Vector3(2200, 800, 2200))
		D.mat.set_shader_parameter("uK", k)
		D.mat.set_shader_parameter("uGone", _gone)
	# beams of light between the trees: most when the sun stands low, and in the morning's mist; gone before it is so low that they lie flat, as stripes over the whole wood
	var R: Row = rows.beams
	var high: float = (N.sunDir as Vector3).y
	k = (0.0 if off else 1.0) * (1.0 - Sky3.ss(0.2, 0.6, N.night)) * (1.0 - Sky3.ss(0.05, 0.4, N.rain)) * (1.0 - Sky3.ss(0.35, 0.9, N.cov)) * Sky3.ss(0.12, 0.36, high) * lerpf(0.27, 0.16, Sky3.ss(0.45, 0.85, high)) * (1.0 + 1.2 * N.mist)
	R.mi.visible = k > 0.004
	if R.mi.visible: R.mat.set_shader_parameter("uK", k)
	var warm: float = sunny * Sky3.ss(15.2, 17.0, Sky3.hour) * (1.0 - Sky3.ss(20.4, 21.2, Sky3.hour)) * (1.0 if N.wind < 1.35 else 0.0)
	var on := 0.0
	for i in 3:
		var q: Vector4 = _swarm[i]
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d > 24.0:
			q = Vector4(1e6, 0, 0, 0)
			var a := randf() * TAU
			var r := 7.0 + randf() * 11.0
			var x := p.x + sin(a) * r
			var z := p.z + cos(a) * r
			if warm > 0.0 and Land.height(x, z) > 0.15 and _open(x, z, 0.5): q = Vector4(x, Land.height(x, z) + 1.5 + randf() * 0.9, z, 0.0)
		q.w += ((warm if warm > 0.1 and d > 1.2 and q.x < 1e5 else 0.0) - q.w) * _ease(0.9, dt)
		_swarm[i] = q
		on += q.w
	var M: Row = rows.midge
	M.mi.visible = on > 0.02
	if M.mi.visible: M.mat.set_shader_parameter("uC", _swarm)

# ----------------------------------------------------------------

## The trees round him, now and then.
func _trees() -> void:
	trees = []
	near = []
	var n := 0
	for g: Dictionary in Things.grow_near(p.x, p.z, 48.0):
		if g.k != "tree": continue
		var i := Things._g(g.q)
		if i < 0 or Things.off[i]: continue
		var kind: Things.Kind = Things._list[Things.kind_of[i]]
		var at := Things.xf(i)
		var d := Vector2(at.origin.x - p.x, at.origin.z - p.z).length()
		var t := [at.origin, float(Things.box(kind.name)[1][2]) * at.basis.get_scale().y, d, str(g.get("sp", ""))]
		trees.append(t)
		if d < 20.0: n += 1
		if d < 17.0 and not (t[3] as String).to_lower().contains("pine") and t[3] != "spruce": near.append(t)
	wood = minf(1.0, n / 9.0)
	roofs = []
	for o: Dictionary in Houses.rooms:
		var c := Vector2((o.x0 + o.x1) / 2.0, (o.z0 + o.z1) / 2.0)
		var d := c.distance_to(Vector2(p.x, p.z))
		if d < 48.0 and o.has("eave") and o.eave != null: roofs.append([Vector3(c.x, o.y, c.y), maxf(2.0, float(o.eave) - float(o.y)) / 0.62, d, "roof"])

func tick(dt: float) -> void:
	if dt <= 0.0: return
	var h: Variant = Main.it.hero if Main.it else null
	off = Sky3.under or h == null
	if h:
		p = h.p
		yaw = h.yaw
		v = Vector2(h.v.x, h.v.z).length()
		sneak = Main.it.hands.sneak_on or Fish.sits()      # who sits still at the water is hardly there
	loud = maxf(0.0, loud - dt)
	_look -= dt
	if _look < 0.0:
		_look = 1.3
		_trees()
	_birds(dt)
	Critters.tick(dt)
	_hares(dt)
	_fishes(dt)
	_butterflies(dt)
	_dragonflies(dt)
	_let_go(dt)
	_air(dt)

static func state() -> Dictionary:
	return {"flocks": flocks.map(func(f: Flock) -> String: return "%s %s %d" % [f.kind, f.st, f.L.size()]), "hares": hares.size(), "leaves": it._leaves.size(), "flies": it._flies.filter(func(q: Fly) -> bool: return q.on).size(), "dragons": it._dragons.filter(func(q: Fly) -> bool: return q.on).size(), "wood": wood, "trees": trees.size()}
