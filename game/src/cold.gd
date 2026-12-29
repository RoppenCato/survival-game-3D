class_name Cold
extends RefCounted
## What the north has and no other water (docs/state/north.md): the great shade of its fells, which the engine's own shadows are too short for; its lamps and windows seen from far off; the northern lights. Still in every other water.

static var _hours := [5.6, 21.0]
static var _is := false
static var _afar: ShaderMaterial

static func start() -> void:
	_is = false
	Rime.start(Main.it)
	Floes.start(Main.it)
	_put("uFellT", -1.0)
	var f: Dictionary = Waters.it.get("fell", {})
	if f.is_empty(): return
	var n := Vector3i(int(f.size[0]), int(f.size[1]), int(f.size[2]))
	var b := Data.bytes("fell.bin")
	var ims: Array[Image] = []
	var one := n.x * n.y * 2
	for i in n.z: ims.append(Image.create_from_data(n.x, n.y, false, Image.FORMAT_RH, b.slice(i * one, (i + 1) * one)))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RH, n.x, n.y, n.z, false, ims)
	_put("uFell", t)
	_put("uFellB", Vector4(f.at[0], f.at[1], f.at[2], f.at[3]))
	_hours = f.hours
	_is = true
	_lamps(Main.it)
	_thurs()
	Aurora.start(Main.it)
	tick(0.0)

## The rime-thurs of Rimfonn: a hill beside the poles by day, and by night he goes his round over the open snow. Dead is dead.
static func _thurs() -> void:
	var w: Array = Waters.it.get("thurs", [])
	if w.is_empty() or Play.S.did.has("killed:thurs"): return
	Trolls.spawn("thurs", w[0][0], w[0][1], {"once": true, "walks": w.slice(1)})

## Whether the thurs goes his round near there: no pack of wolves hunts where he walks, dead or alive (mine: one terror at a time).
static func walked(x: float, z: float) -> bool: return (Waters.it.get("thurs", []) as Array).any(func(q): return Vector2(x - q[0], z - q[1]).length() < 90.0)

static func _put(name: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(name, v)

static func tick(real: float) -> void:
	if not _is: return
	var n: float = Waters.it.fell.size[2]
	var k := clampf((Sky3.hour - _hours[0]) / (_hours[1] - _hours[0]), 0.0, 1.0)
	_put("uFellT", (k * (n - 1.0) + 0.5) / n if Sky3.now.sunP.y > -0.03 else -0.25)      # at night there is none: the moon stands high (-0.25: the north all the same, for what asks only that)
	Aurora.tick(real)
	Rime.tick(real)
	Floes.tick(real)
	_afar.set_shader_parameter("uOn", 0.0 if Sky3.under else lerpf(0.34, 1.0, Sky3.now.night))

## The town from the fjord: every lamp and window with its soft round of light and its pool on the snow, all of them one drawing (shaders/afar.gdshader).
static func _lamps(under: Node) -> void:
	var h: Dictionary = Data.home()
	var L := []
	for f: Dictionary in h.lamps:
		L.append([Vector3(f.x, f.y, f.z), 0.0, 1.5, 0.55])
		L.append([Vector3(f.x, _floor(f.x, f.y, f.z), f.z), 1.0, 3.4, 0.24])
	for f: Dictionary in h.get("panes", []):
		var out := Vector3(sin(f.a), 0.0, cos(f.a))
		L.append([Vector3(f.x, f.y, f.z) + out * 0.2, 0.0, 1.7, 0.42])
		var p: Vector3 = Vector3(f.x, f.y, f.z) + out * 1.7
		L.append([Vector3(p.x, _floor(p.x, p.y, p.z), p.z), 1.0, 2.6, 0.20])
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = L.size()
	for i in L.size():
		mm.set_instance_transform(i, Transform3D(Basis(), L[i][0]))
		mm.set_instance_custom_data(i, Color(L[i][1], L[i][2], L[i][3]))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	_afar = ShaderMaterial.new()
	_afar.shader = load("res://shaders/afar.gdshader")
	n.material_override = _afar
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-600, -50, -600), Vector3(1200, 400, 1200))
	under.add_child(n)

## What a lamp hanging there shines down on: the highest floor under it, or the ground.
static func _floor(x: float, y: float, z: float) -> float:
	var g := Land.height(x, z)
	for q: Dictionary in Data.home().slabs:
		if q.y > y or q.y < g: continue
		var c := cos(q.get("a", 0.0))
		var s := sin(q.get("a", 0.0))
		var dx: float = x - (q.x0 + q.x1) * 0.5
		var dz: float = z - (q.z0 + q.z1) * 0.5
		if absf(dx * c - dz * s) < (q.x1 - q.x0) * 0.5 and absf(dx * s + dz * c) < (q.z1 - q.z0) * 0.5: g = q.y
	return g + 0.13
