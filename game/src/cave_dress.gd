class_name CaveDress
extends RefCounted
## What lies, hangs and grows in the cave, so that each part of it has a character of its own (Robin, 2026-12-28: "needs more details to not make it look so empty and "stoney""): dripstone, fallen stone,
## moss and roots by the day, bones and fur about the wolves' den, what the water and what men left. Where each stands is laid by rule beforehand (tools/world/cave_lay.js) and comes in cave.res; here it
## is hung up, many of a kind in one, in squares of the floor plan so that only what is near is drawn: the full shape within the torch's light, a coarse one beyond it. Made by src/cave.gd.

const SQUARE := 13.0
const TORCH := 17.0            ## the torch's light ends at 15 m: there the coarse shape takes over, unseen
## What each is made of: [how the shader treats it, how far it is seen, whether it throws a shadow]. The first that the name begins with.
const KINDS := [
	["cave_drip", "stone", 60.0, true], ["cave_mite", "stand", 70.0, true], ["cave_curtain", "skin", 60.0, true], ["cave_flow", "stand", 60.0, true], ["cave_rim", "rim", 45.0, false],
	["cave_scree", "rock", 45.0, true], ["cave_slab", "rock", 60.0, true], ["cave_grit", "small", 22.0, false],
	["cave_roots", "roots", 45.0, true], ["cave_moss", "soft", 40.0, false], ["cave_pale", "leaf", 24.0, false], ["cave_litter", "leaf", 26.0, false], ["cave_fur", "leaf", 20.0, false],
	["cave_heap", "bone", 60.0, true], ["cave_snag", "wood", 60.0, true], ["cave_drift", "wood", 40.0, true], ["", "bone", 32.0, true]]
const LOOK := {
	"stone": ["", ["GRAIN .18", "INK .7", "LIME .80"]], "stand": ["", ["GRAIN .18", "INK .7", "LIME .80", "FOOT .30"]], "skin": ["cull_disabled", ["GRAIN .14", "INK .75", "LEAF", "LIME .45", "THROUGH .55"]],
	"rim": ["", ["GRAIN .18", "INK .65", "LIME .60", "POOLS"]], "rock": ["", ["GRAIN .35", "INK .85", "FOOT .12", "ROCKY .75"]], "small": ["", ["GRAIN .30", "INK .5"]], "roots": ["cull_disabled", ["GRAIN .20", "INK .7", "SWAY .045"]],
	"soft": ["", ["GRAIN .45", "INK .25"]], "leaf": ["", ["GRAIN .25", "INK .25"]], "bone": ["", ["GRAIN .25", "INK .8", "FOOT .03"]], "wood": ["", ["GRAIN .25", "INK .8", "FOOT .05"]]}

var mats: Array[ShaderMaterial] = []
var solids := []
var _by_look := {}

func make(room: Node3D, res: Resource) -> Node3D:
	var all := Node3D.new()
	room.add_child(all)
	var lay: Dictionary = res.get_meta("lay")
	for n: String in lay: _kind(all, n, lay[n])
	var water := MeshInstance3D.new()
	water.mesh = res.get_meta("puddle")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/cave_puddle.gdshader")
	m.render_priority = 1
	water.material_override = m
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.layers = Cave.ELSEWHERE
	all.add_child(water)
	mats.append(m)
	puddles = m
	var S: PackedFloat32Array = res.get_meta("solid")
	for i in range(0, S.size(), 5): solids.append([Cave.AT.x + S[i], Cave.AT.z + S[i + 1], S[i + 2], Cave.AT.y + S[i + 3], Cave.AT.y + S[i + 4], "cave", 0])
	return all

var puddles: ShaderMaterial

func _mat(look: String) -> ShaderMaterial:
	if not _by_look.has(look):
		_by_look[look] = Data.shader("cave_prop", LOOK[look][0], LOOK[look][1])
		_by_look[look].set_shader_parameter("ice", Cave.it.ice())
		mats.append(_by_look[look])
	return _by_look[look]

## All of one kind: sixteen numbers each, as a MultiMesh takes them.
func _kind(all: Node3D, n: String, A: PackedFloat32Array) -> void:
	if not Waters.at_home() and (n.begins_with("cave_moss") or n.begins_with("cave_roots")): return      # under the snow nothing green grows where the day falls in
	var K: Array = KINDS.filter(func(q): return n.begins_with(q[0]))[0]
	var coarse := n.ends_with(".1")
	var shape := n.trim_suffix(".1")
	var near := Data.mesh(shape, 0)
	var far := Data.mesh(shape, 1)
	if near == null:
		push_error("the cave has no shape called " + shape)
		return
	var squares := {}
	for i in range(0, A.size(), 16):
		var k := Vector3i(floori(A[i + 3] / SQUARE), 0 if A[i + 7] > -30.0 else 1, floori(A[i + 11] / SQUARE))
		if not squares.has(k): squares[k] = PackedFloat32Array()
		squares[k].append_array(A.slice(i, i + 16))
	for k: Vector3i in squares:
		var L: PackedFloat32Array = squares[k]
		var mid := Vector3.ZERO
		for i in range(0, L.size(), 16): mid += Vector3(L[i + 3], L[i + 7], L[i + 11])
		mid /= L.size() / 16.0
		var wide := 0.0
		for i in range(0, L.size(), 16):
			wide = maxf(wide, mid.distance_to(Vector3(L[i + 3], L[i + 7], L[i + 11])))
			L[i + 3] -= mid.x
			L[i + 7] -= mid.y
			L[i + 11] -= mid.z
		var by: bool = Vector2(mid.x - Cave._plain.pool.x, mid.z - Cave._plain.pool.z).length() < 19.0
		var turn := TORCH + wide * 0.6
		var end: float = K[2]
		if coarse or near == far: _hang(all, far, L, K, mid, 0.0, minf(end, 30.0), by)
		elif end <= turn: _hang(all, near, L, K, mid, 0.0, end, by)
		else:
			_hang(all, near, L, K, mid, 0.0, turn, by)
			_hang(all, far, L, K, mid, turn, end + wide, by)

func _hang(all: Node3D, shape: Mesh, L: PackedFloat32Array, K: Array, at: Vector3, from: float, to: float, by: bool) -> void:
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.use_custom_data = true
	M.mesh = shape
	M.instance_count = L.size() / 16
	M.buffer = L
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = M
	mi.position = at
	mi.material_override = _mat(K[1])
	mi.visibility_range_begin = from
	mi.visibility_range_end = to
	if not K[3] or from > 0.0: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not by: mi.layers = Cave.ELSEWHERE
	all.add_child(mi)

func stop(on: bool) -> void:
	for q: Array in solids:
		if on: Things.solid(q)
		else: Things.drop_solid(q)
