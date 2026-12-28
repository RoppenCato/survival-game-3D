class_name Things
extends Node3D
## Everything that stands on the land: trees, bushes, stones, the wreck, the steading. Each is one or two shapes (near and further off), a light one that throws its shadow, and for a tree one for far away.

class Thing:
	var name: String
	var at: Transform3D
	var tint: Color
	var rids: Array[RID] = []
	var shown := true

static var solids := []          ## [x, z, radius, top, bottom]
static var _cells := {}
static var walls := []
static var it: Things
static var grow: Array = []
static var benches: Array = []
static var tables: Array = []
static var beds: Array = []
static var chests: Array = []
static var marks: Array = []
static var fire: Variant = null

## A thing by its name and number, as home.json knows it.
static func thing(q: Array) -> Variant:
	var l = it.all.get(q[0])
	return l[int(q[1])] if l and int(q[1]) < l.size() else null


var shapes := {}                 ## name: {mat, lods: [ArrayMesh], far}
var all := {}                    ## name: [Thing]
var mats := {}

func start(info: Dictionary) -> void:
	it = self
	Brush.start()
	var cut := {"thing": [["FADE", "GRAIN .25", "INK 1."], ""], "rock": [["ROCK", "FADE", "GRAIN .12", "INK 1."], ""],
		"tree": [["LEAF", "SWAY .055", "FADE", "THIN", "GRAIN .20", "INK .5"], "cull_disabled"], "fir": [["LEAF", "SWAY .055", "FADE", "THIN", "GRAIN .20", "INK .5"], "cull_disabled"],
		"plant": [["LEAF", "SWAY .075", "SPRING", "FADE", "GRAIN .12", "INK .3"], "cull_disabled"], "bush": [["LEAF", "SWAY .055", "SPRING", "FADE", "GRAIN .20", "INK .5"], "cull_disabled"], "bushshadow": [["SHADOWS", "SWAY .055", "SPRING"], "cull_disabled"], "held": [["GRAIN .25", "INK 1."], ""], "shadow": [["SHADOWS", "SWAY .055"], "cull_disabled"], "far": [["MULTI", "INK 0."], "cull_disabled"], "farrock": [["MULTI", "GRAIN .12", "INK 0."], ""]}
	for k in cut:
		mats[k] = Data.shader("thing", cut[k][1], cut[k][0])
	var b := Data.bytes("models.bin")
	for n: String in info.models:
		var s: Dictionary = info.models[n]
		var o := {"mat": s.mat, "lods": []}
		for l in s.lods:
			o.lods.append(Data.shape(b, l) if l else null)
		if s.has("far"):
			o.far = Data.shape(b, s.far)
		if s.mat == "fir" and not s.has("far"): o.mat = "bush"
		if o.mat == "bush" or o.mat == "plant": o.lods[0] = Brush.whole(o.lods[0])
		shapes[n] = o
	for n: String in info.places:
		all[n] = []
		for r: Array in info.places[n]:
			all[n].append(_place(n, r))
	_far(info.far_places)
	for h in info.houses:
		if int(h.nv) == 0: continue
		var mi := MeshInstance3D.new()
		mi.mesh = Data.shape(b, h)
		mi.material_override = mats.thing
		add_child(mi)
	for q in info.solids:
		solid(q)
	walls = info.walls

static func solid(q: Array) -> void:
	solids.append(q)
	var k := Vector2i(floori(q[0] / 4.0), floori(q[1] / 4.0))
	if not _cells.has(k): _cells[k] = []
	_cells[k].append(q)

## What stands within a few metres of a place.
static func near(x: float, z: float) -> Array:
	var o := []
	var i := floori(x / 4.0)
	var j := floori(z / 4.0)
	for a in range(i - 1, i + 2):
		for b in range(j - 1, j + 2):
			var c = _cells.get(Vector2i(a, b))
			if c: o.append_array(c)
	return o

static func xf(r: Array) -> Transform3D:
	return Transform3D(Vector3(r[0], r[1], r[2]), Vector3(r[3], r[4], r[5]), Vector3(r[6], r[7], r[8]), Vector3(r[9], r[10], r[11]))

func _place(n: String, r: Array) -> Thing:
	var t := Thing.new()
	t.name = n
	t.at = xf(r)
	t.tint = Color(r[12], r[13], r[14])
	t.shown = r[15] < 0.5
	var s: Dictionary = shapes[n]
	var tree: bool = s.has("far")
	var leafy: bool = s.mat == "plant" or s.mat == "bush"
	var full := (28.0 if n.begins_with("oak") else 32.0 if n.begins_with("birch") else 40.0) if tree else 22.0 if leafy else 34.0
	var end := 165.0 if tree else 95.0 if leafy else 420.0 if s.mat == "rock" and n.begins_with("rockFormation") or n.begins_with("boulder") else 130.0
	if n.begins_with("cliff"): full = 24.0
	if n == "wreckedBoat" or n == "well" or n.begins_with("haystack"): end = 260.0
	var small: bool = s.mat == "plant" or n.begins_with("looseStone") or n == "branch"
	_foot = foot_of(n, s, t.at)
	_add(t, s.lods[0], mats[s.mat], 0.0, full, RenderingServer.SHADOW_CASTING_SETTING_OFF)
	_add(t, s.lods[1], mats[s.mat], full, end, RenderingServer.SHADOW_CASTING_SETTING_ON if tree or s.mat == "rock" or s.mat == "thing" else RenderingServer.SHADOW_CASTING_SETTING_OFF)
	if not small or full > 30.0 or n.begins_with("fern"):
		_add(t, s.lods[1], mats.shadow if not leafy else mats.bushshadow, 0.0, full, RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
	if tree:
		_add(t, s.far, mats[s.mat], end, 1500.0, RenderingServer.SHADOW_CASTING_SETTING_OFF)
	_foot = Vector4.ZERO
	if leafy: Brush.add(t, s.lods[0].get_aabb())
	if not t.shown:
		show_thing(t, false)
	return t

var _foot := Vector4.ZERO

## How a thing's foot follows the slope it stands on (shaders/thing.gdshaderinc): how high up it bends, the ground's height there, and whether it is only drawn down.
static func foot_of(n: String, s: Dictionary, at: Transform3D) -> Vector4:
	var k := at.basis.get_scale().y
	var y := Land.height(at.origin.x, at.origin.z)
	if s.has("far"): return Vector4((1.5 if n.begins_with("oak") or n.begins_with("elm") else 1.1) * k, y, 0, 1)
	if n.begins_with("stump"): return Vector4((1.5 if n == "stump_oak" else 1.1) * k, y, 0, 1)
	if n.begins_with("fern"): return Vector4(9.0, y, 0, 0.5)   # its fronds hang in the air anyway
	if s.mat == "plant" or s.mat == "bush": return Vector4(9.0, y, 0, 1)   # a low plant leans whole with the ground, nothing in it is pressed together
	if s.mat == "rock" and not n.begins_with("cliff"): return Vector4(maxf(0.3, s.lods[1].get_aabb().end.y * 0.75) * k, y, 1, 1)
	return Vector4.ZERO

func _add(t: Thing, m: ArrayMesh, mat: Material, a: float, b: float, cast: int) -> void:
	var i := RenderingServer.instance_create2(m.get_rid(), get_world_3d().scenario)
	RenderingServer.instance_set_transform(i, t.at)
	RenderingServer.instance_geometry_set_material_override(i, mat.get_rid())
	RenderingServer.instance_geometry_set_cast_shadows_setting(i, cast)
	RenderingServer.instance_geometry_set_visibility_range(i, a, b, 0.0, 0.0, RenderingServer.VISIBILITY_RANGE_FADE_DISABLED)
	if cast != RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY and t.tint != Color(1, 1, 1):
		RenderingServer.instance_geometry_set_shader_parameter(i, "tint", Vector4(t.tint.r, t.tint.g, t.tint.b, 1.0))
	if _foot.x > 0.0:
		RenderingServer.instance_geometry_set_shader_parameter(i, "foot", _foot)
	RenderingServer.instance_set_extra_visibility_margin(i, 1.0)
	t.rids.append(i)

func show_thing(t: Thing, on: bool) -> void:
	t.shown = on
	for r in t.rids: RenderingServer.instance_set_visible(r, on)

func move_thing(t: Thing, at: Transform3D) -> void:
	for r in t.rids: RenderingServer.instance_set_transform(r, at)

## The other islands' trees and great rocks: many in one, a square of 200 m at a time.
func _far(places: Dictionary) -> void:
	for n: String in places:
		var s: Dictionary = shapes[n]
		var mesh: ArrayMesh = s.far if s.has("far") else s.lods[1]
		var cells := {}
		for r: Array in places[n]:
			var k := Vector2i(floori(r[9] / 200.0), floori(r[11] / 200.0))
			if not cells.has(k): cells[k] = []
			cells[k].append(r)
		for k in cells:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = mesh
			mm.instance_count = cells[k].size()
			for i in cells[k].size():
				var r: Array = cells[k][i]
				mm.set_instance_transform(i, xf(r))
				mm.set_instance_custom_data(i, Color(r[12], r[13], r[14], 1.0))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = mats.far if s.has("far") else mats.farrock
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)

## A single thing that moves: a tree on its way down, a trunk, what he holds.
func one(n: String, lod := 0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = shapes[n].lods[lod]
	mi.material_override = mats[shapes[n].mat]
	mi.extra_cull_margin = 4.0
	return mi

## A thing in a hand or on a back: it does not thin out when the eye comes near, as what stands in the way does.
func held(n: String) -> MeshInstance3D:
	var mi := one(n)
	mi.material_override = mats.held
	return mi

func _exit_tree() -> void:
	for n in all:
		for t: Thing in all[n]:
			for r in t.rids: RenderingServer.free_rid(r)
