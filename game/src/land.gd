class_name Land
## The ground: its height and how far off the shore is, anywhere; and the squares it is drawn in.

static var H := PackedFloat32Array()   # height and coast by turns, the starter island
static var W := 0
static var N := 0
static var X0 := 0.0
static var Z0 := 0.0
static var STEP := 0.5
static var FH := PackedFloat32Array()  # the same, coarse, for everything
static var FW := 0
static var FN := 0
static var FX := 0.0
static var FZ := 0.0
static var FS := 5.0
static var far: ImageTexture
static var _keep := []

static func _bil(a: PackedFloat32Array, w: int, h: int, u: float, v: float, c: int) -> float:
	u = clampf(u, 0.0, w - 1.001)
	v = clampf(v, 0.0, h - 1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var k := (j * w + i) * 2 + c
	var d := w * 2
	return (a[k] * (1.0 - u) + a[k + 2] * u) * (1.0 - v) + (a[k + d] * (1.0 - u) + a[k + d + 2] * u) * v

static func _on(x: float, z: float) -> bool:
	return x > X0 and z > Z0 and x < X0 + (W - 1) * STEP and z < Z0 + (N - 1) * STEP

static func height(x: float, z: float) -> float:
	if _on(x, z):
		return _bil(H, W, N, (x - X0) / STEP, (z - Z0) / STEP, 0)
	return _bil(FH, FW, FN, (x - FX) / FS, (z - FZ) / FS, 0)

## Metres to the shore; under nought in the water.
static func coast(x: float, z: float) -> float:
	if _on(x, z):
		return _bil(H, W, N, (x - X0) / STEP, (z - Z0) / STEP, 1)
	return _bil(FH, FW, FN, (x - FX) / FS, (z - FZ) / FS, 1)

static func normal(x: float, z: float) -> Vector3:
	return Vector3(height(x - 0.4, z) - height(x + 0.4, z), 0.8, height(x, z - 0.4) - height(x, z + 0.4)).normalized()

static func start(info: Dictionary, into: Node3D) -> void:
	var f: Dictionary = info.far
	FH = Data.bytes("far.bin").to_float32_array()
	FW = int(f.w); FN = int(f.h); FX = f.x0; FZ = f.z0; FS = f.s
	far = ImageTexture.create_from_image(Image.create_from_data(FW, FN, false, Image.FORMAT_RGF, Data.bytes("far.bin")))
	var sh: Shader = load("res://shaders/ground.gdshader")
	var grids := {}
	var mats := {}
	for l: Dictionary in info.lands:
		var id := int(l.id)
		var hb := Data.bytes("land%d_h.bin" % id)
		var ht := ImageTexture.create_from_image(Image.create_from_data(int(l.W), int(l.H), false, Image.FORMAT_RGF, hb))
		var st := Data.picture("land%d_s.bin" % id, int(l.pw), int(l.ph), Image.FORMAT_RGBA8, false)
		var at := Data.picture("land%d_a.bin" % id, int(l.aw), int(l.ah), Image.FORMAT_RGBA8, false)
		var nb := Vector4(l.NB[0], l.NB[1], l.NB[2], l.NB[3])
		var ns := Vector3(l.NS[0], l.NS[1], l.NS[2])
		if id == 0:
			H = hb.to_float32_array()
			W = int(l.W); N = int(l.H); X0 = l.x0; Z0 = l.z0; STEP = l.step
			for q in [["uH", ht], ["uS", st], ["uA", at]]:
				RenderingServer.global_shader_parameter_set(q[0], q[1])
			RenderingServer.global_shader_parameter_set("NB", nb)
			RenderingServer.global_shader_parameter_set("NS", ns)
		var m := ShaderMaterial.new()
		m.shader = sh
		for q in [["uH", ht], ["uS", st], ["uA", at], ["NB", nb], ["NS", ns]]:
			m.set_shader_parameter(q[0], q[1])
		mats[id] = m
		_keep.append([ht, st, at])
	for q: Array in Data.json("squares.json"):
		var l: Dictionary = info.lands[int(q[0])]
		var s: float = l.step
		var x: float = l.x0 + q[1] * s
		var z: float = l.z0 + q[2] * s
		var size := 64.0 * s
		var lods := [[1, 0.0, 120.0], [4, 120.0, 330.0], [16, 330.0, 0.0]]
		if int(q[0]) > 0:
			var d := Vector2(x + size / 2 - 3.0, z + size / 2 - 1.5).length()
			lods = [[4 if d < 460.0 else 8, 0.0, 0.0]]
		for o in lods:
			var key := "%s %s" % [s, o[0]]
			if not grids.has(key):
				grids[key] = _grid(s, o[0])
			var mi := MeshInstance3D.new()
			mi.mesh = grids[key]
			mi.material_override = mats[int(q[0])]
			mi.position = Vector3(x, 0, z)
			mi.custom_aabb = AABB(Vector3(0, q[3] - 1.0, 0), Vector3(size, q[4] - q[3] + 2.0, size))
			mi.visibility_range_begin = o[1]
			mi.visibility_range_end = o[2]
			if int(q[0]) > 0 or o[0] > 4:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			into.add_child(mi)

## A flat square of 64 cells; the shader lifts it to the ground. UV.x: 1 on the skirt that hides the seams, UV.y how far apart the points are.
static func _grid(s: float, m: int) -> ArrayMesh:
	var n := 64 / m
	var w := n + 1
	var p := PackedVector3Array()
	var u := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in w:
		for i in w:
			p.append(Vector3(i, 0, j) * s * m)
			u.append(Vector2(0, m))
			if i < n and j < n:
				var v := j * w + i
				ix.append_array([v, v + 1, v + w, v + 1, v + w + 1, v + w])
	var ring := []
	for i in n: ring.append(i)
	for j in n: ring.append(j * w + n)
	for i in range(n, 0, -1): ring.append(n * w + i)
	for j in range(n, 0, -1): ring.append(j * w)
	var b := p.size()
	for v: int in ring:
		p.append(p[v])
		u.append(Vector2(1, m))
	for i in ring.size():
		var i2 := (i + 1) % ring.size()
		ix.append_array([ring[i], b + i, ring[i2], ring[i2], b + i, b + i2])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh
