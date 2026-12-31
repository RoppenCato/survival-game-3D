class_name UiChart
extends RefCounted
## What the big map and the small one are drawn from: the land laid on one sheet, the trees and houses as marks, where he has been, and the places with their names.
## The sheets are painted once by the graphics card (two pictures of 2048 bits, one to the metre in home water), so that nothing is worked out while he plays.

static var CORNER := Vector2(-550, -960)  ## of the sheet (Waters.it.chart)
static var WIDE := 2048.0                 ## metres it shows
const BITS := 2048
static var SEEN0 := Vector2(-520, -920)   ## of what he has seen: 208 squares of 10 m, larger in a larger water (Waters.it.seen)
const SQUARES := 208
static var SQUARE := 10.0
static var ON_FOOT := 4.4                 ## how far round him it is found, in squares
static var AT_SEA := 9.5
const NAMES := {4: "place.almey", 5: "place.torsey", 6: "place.hvalsey", 7: "place.ravnsey", 8: "place.selsholm", 9: "place.svanesey"}
const TREES := {"pine": [0, 1, 2], "oldPine": [3], "birch": [4, 5], "oak": [6, 7], "elm": [8, 9]}      ## which picture of tools/ui/chart.js
const FEW := [22.0, 12.0, 6.4, 3.6]       ## the nearer one looks, the more of the trees stand there: how many metres there are between them at each step; at the last every one
const ALWAYS := 6                         ## the step of what is no tree
const STEP := 64                          ## a picture and its step are one number

static var sheet: SubViewport
static var ground: SubViewport
static var relief: SubViewport            ## how the light falls on hill and hollow
static var offing: SubViewport
static var marks: MultiMesh               ## x, z, picture, size: every tree, crag and house
static var beasts: MultiMesh              ## what is drawn in the open sea
static var walls: ArrayMesh               ## the walls of a town
static var isles := []                    ## {id, name, x, z, r}
static var places := []                   ## {pic, x, z, name, rank, from}: what stands there for good
static var _woods: MultiMesh
static var _seen := PackedByteArray()     ## a byte to a square: how well he knows it
static var _tex: ImageTexture
static var _due := false
static var _at := Vector2(INF, INF)

# ---------------------------------------------------------------- the sheets

static func start() -> void:
	var c: Array = Waters.it.chart
	var s: Array = Waters.it.seen
	CORNER = Vector2(c[0], c[1])
	WIDE = c[2]
	SEEN0 = Vector2(s[0], s[1])
	SQUARE = s[2] / float(SQUARES)
	ON_FOOT = 44.0 / SQUARE
	AT_SEA = 95.0 / SQUARE
	_cave = {}
	_seen = PackedByteArray()
	_seen.resize(SQUARES * SQUARES)
	_tex = ImageTexture.create_from_image(_picture())
	_at = Vector2(INF, INF)
	_floor = null
	_walked = PackedByteArray()
	_kept = ""
	if Play.S.fog: take_fog(Play.S.fog)
	_places()
	_marks()
	relief = _view(false, 1024)
	sheet = _view(true, BITS, relief)      # inside the other, so that it is painted first
	ground = _view(false)
	offing = _view(true, 512)
	_lay_heights()
	_lay_ground()

static func _view(fine: bool, wide := BITS, into: Node = UI.it) -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(wide, wide)
	v.disable_3d = true
	v.use_hdr_2d = fine
	v.transparent_bg = false
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	into.add_child(v)
	if wide == BITS and WIDE != BITS: v.set_canvas_transform.call_deferred(Transform2D().scaled(Vector2.ONE * (BITS / WIDE)))      # what is laid on it is given in metres
	return v

static func _quad(where: Node, r: Rect2, shader: String) -> ColorRect:
	var q := ColorRect.new()
	q.position = r.position
	q.size = r.size
	q.color = Color.BLACK
	if shader:
		q.material = ShaderMaterial.new()
		q.material.shader = load("res://ui/shader/%s.gdshader" % shader)
	where.add_child(q)
	return q

static func _lay_heights() -> void:
	var u: ShaderMaterial = _quad(relief, Rect2(0, 0, 1024, 1024), "relief").material
	u.set_shader_parameter("sheet", sheet.get_texture())
	u.set_shader_parameter("wide", WIDE)
	var o: ShaderMaterial = _quad(offing, Rect2(0, 0, 512, 512), "offing").material
	o.set_shader_parameter("far", Land.far)
	o.set_shader_parameter("far_at", Vector4(Land.FX, Land.FZ, Land.FS, 0))
	o.set_shader_parameter("far_n", Vector2(Land.FW, Land.FN))
	o.set_shader_parameter("sheet_at", Vector4(CORNER.x, CORNER.y, WIDE, WIDE))
	for l in [null] + Land.isles:
		var r := Rect2(0, 0, WIDE, WIDE) if l == null else Rect2(l.x0 - CORNER.x, l.z0 - CORNER.y, l.x1 - l.x0, l.z1 - l.z0)
		var m: ShaderMaterial = _quad(sheet, r, "sheet").material
		m.set_shader_parameter("corner", r.position + CORNER)
		m.set_shader_parameter("far", Land.far)
		m.set_shader_parameter("far_at", Vector4(Land.FX, Land.FZ, Land.FS, 0))
		m.set_shader_parameter("far_n", Vector2(Land.FW, Land.FN))
		if l == null: continue
		m.set_shader_parameter("fine", l.ht)
		m.set_shader_parameter("fine_at", Vector4(l.x0, l.z0, l.step, 1))
		m.set_shader_parameter("fine_n", Vector2(l.W, l.N))
		var a := PackedVector4Array()
		var w := PackedFloat32Array()
		var y := PackedFloat32Array()
		var run := 0
		for q in l.info.water: run += q.pts.size() if q.k == "river" else 1
		var step := ceili(run / 90.0)      # the shader takes 96 pieces
		for q in l.info.water:
			if q.k == "lake":
				if q.has("in"): continue      # the river's own points go through it
				a.append(Vector4(q.x, q.z, q.x, q.z))
				w.append((q.rs as Array).max() if q.has("rs") else q.r * 1.14 + 1.0)
				y.append(q.y)
				continue
			for i in range(0, q.pts.size() - 1, step):
				if a.size() >= 96: break
				var on: Array = q.pts[mini(i + step, q.pts.size() - 1)]
				a.append(Vector4(q.pts[i][0], q.pts[i][1], on[0], on[1]))
				w.append((q.pts[i][3] + on[3]) * 0.5 if on.size() > 3 and q.pts[i].size() > 3 else 2.7)      # the trial water's river is of the older kind
				y.append(1e3)
		m.set_shader_parameter("waters", a.size())
		a.resize(96)
		w.resize(96)
		y.resize(96)
		m.set_shader_parameter("level", y)
		m.set_shader_parameter("water", a)
		m.set_shader_parameter("wide", w)

static func _lay_ground() -> void:
	_quad(ground, Rect2(0, 0, WIDE, WIDE), "")
	for l in Land.isles:
		var t := TextureRect.new()
		t.texture = l.st
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = Vector2(l.nb.x, l.nb.y) - CORNER
		t.size = Vector2(l.nb.z, l.nb.w)
		t.material = ShaderMaterial.new()
		t.material.shader = load("res://ui/shader/tread.gdshader")
		if l.tt != null and l.tt.get_width() == l.st.get_width():      # a town's streets are not grass (Wayne, QA)
			t.material.set_shader_parameter("laid_", l.tt)
			t.material.set_shader_parameter("laid", true)
		ground.add_child(t)
		for q in l.info.fields + l.info.plots:
			var c := _quad(ground, Rect2(q[0] - q[2] / 2.0 - CORNER.x, q[1] - q[3] / 2.0 - CORNER.y, q[2], q[3]), "")
			if q.size() > 5:      # a field that lies askew
				c.pivot_offset = c.size / 2.0
				c.rotation = -float(q[5])
			c.color = Color(0, 0, 0.6 if q.size() > 4 and q[4] == "hay" else 1.0)
			c.material = CanvasItemMaterial.new()
			c.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var w := MultiMeshInstance2D.new()
	w.multimesh = _woods
	w.material = ShaderMaterial.new()
	w.material.shader = load("res://ui/shader/wood.gdshader")
	w.material.set_shader_parameter("corner", CORNER)
	ground.add_child(w)

## He has painted a path, or built: the ground is laid anew.
static func anew() -> void:
	if ground: ground.render_target_update_mode = SubViewport.UPDATE_ONCE

# ---------------------------------------------------------------- trees and houses

static func _mesh(rows: Array) -> MultiMesh:
	var q := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	a[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_VERTEX]
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_2D
	m.use_custom_data = true
	m.mesh = q
	m.instance_count = rows.size()
	var b := PackedFloat32Array()
	b.resize(rows.size() * 12)
	var i := 0
	for r in rows:
		b[i] = 1.0
		b[i + 5] = 1.0
		b[i + 8] = r[0]
		b[i + 9] = r[1]
		b[i + 10] = r[2]
		b[i + 11] = r[3]
		i += 12
	m.buffer = b
	return m

static func _marks() -> void:
	var all := []
	var rows := []
	var taken := FEW.map(func(_d): return {})
	var from := RandomNumberGenerator.new()
	from.seed = 7
	var clear := {}        ## no tree over a house
	for h in _houses():
		rows.append([h.x, h.z, h.pic + STEP * ALWAYS, h.size])
		for a in range(-2, 3):
			for b in range(-2, 3): clear[Vector2i(floori(h.x / 4.0) + a, floori(h.z / 4.0) + b)] = true
	var L: Array = Things.grow.duplicate()
	for i in range(L.size() - 1, 0, -1):
		var j := from.randi_range(0, i)
		var t = L[i]
		L[i] = L[j]
		L[j] = t
	for g in L:
		var tree: bool = g.k == "tree"
		if tree: all.append([g.x, g.z, 0.0, 1.0])
		elif g.k != "crag" and g.k != "bush": continue
		if clear.has(Vector2i(floori(g.x / 4.0), floori(g.z / 4.0))): continue
		var few := FEW.size()
		if g.k != "bush":
			for f in range(0 if tree else 2, FEW.size()):
				var d: float = FEW[f]
				var k := Vector2i(floori(g.x / d), floori(g.z / d))
				if taken[f].has(k): continue
				few = f
				for e in range(f, FEW.size()): taken[e][Vector2i(floori(g.x / FEW[e]), floori(g.z / FEW[e]))] = true
				break
		var pic: int = TREES.get(g.get("sp", ""), [0]).pick_random() if tree else 16 if g.k == "bush" else 11 + (int(g.id) % 2)
		var turned := -1.0 if from.randf() < 0.5 and pic != 0 else 1.0
		rows.append([g.x, g.z, pic + STEP * few, from.randf_range(0.80, 1.14) * turned])
	rows.sort_custom(func(a, b): return a[1] < b[1])
	marks = _mesh(rows)
	_woods = _mesh(all)
	_at_sea()
	_town_walls()

## Out on the open sea there is drawn what folk say lives there: here and there, and never near a shore.
static func _at_sea() -> void:
	var rows := []
	var from := RandomNumberGenerator.new()
	from.seed = 11
	var k := 0
	const APART := 390.0
	var heart := Vector2(Waters.it.heart[0], Waters.it.heart[1])
	var reach := Vector2(Waters.it.reach[0], Waters.it.reach[1])
	for j in int(reach.y * 2.0 / APART) + 1:
		for i in int(reach.x * 2.0 / APART) + 1:
			for t in 12:
				var p := heart - reach + (Vector2(i, j) + Vector2(from.randf(), from.randf())) * APART
				if absf(p.x - heart.x) > reach.x - 60.0 or absf(p.y - heart.y) > reach.y - 60.0 or not _open(p) or rows.any(func(r: Array) -> bool: return Vector2(r[0], r[1]).distance_to(p) < APART * 0.8): continue
				rows.append([p.x, p.y, [2, 0, 1, 3, 2, 1][k % 6] + (STEP if _open(p, 105.0) else 0), -1.0 if from.randf() < 0.5 else 1.0])
				k += 1
				break
	rows.sort_custom(func(a, b): return a[1] < b[1])
	beasts = _mesh(rows)

static func _open(p: Vector2, wide := 58.0) -> bool:
	for r: float in [0.0, wide * 0.5, wide]:
		for a in 14:
			var q := p + Vector2.from_angle(a * TAU / 14.0) * r
			if Land.coast(q.x, q.y) > -12.0: return false
	return true

## A town's walls as they run, from the pieces they are built of: first the pen's line of all of them, then the stone, so that they join.
static func _town_walls() -> void:
	walls = null
	var L := []
	for n: String in Things.kinds:
		var low := n.to_lower()
		if not n.begins_with("city_") or not low.contains("wall") or low.contains("stair") or Things.kinds[n].n == 0: continue
		var b := Things.box(n)
		for i in Things.kinds[n].n:
			var at := Things.xf(Things.kinds[n].first + i)
			var o := []
			for x in [b[0][0], b[1][0]]:
				var p := at * Vector3(x, 0.0, 0.0)
				o.append(Vector2(p.x, p.z))
			if o[0].distance_to(o[1]) > 1.0: L.append(o)
	if L.is_empty(): return
	var at := PackedVector2Array()
	var uv := PackedVector2Array()
	var side := PackedColorArray()
	var ix := PackedInt32Array()
	for stone in 2:
		for o in L:
			var u: Vector2 = (o[1] - o[0]).normalized()
			var k := at.size()
			for c in [[0, -1.0], [1, -1.0], [1, 1.0], [0, 1.0]]:
				var out: Vector2 = u.orthogonal() * c[1] + u * (-0.5 if c[0] == 0 else 0.5)
				at.append(o[c[0]] + u * (-3.6 if c[0] == 0 else 3.6))      # into the towers and the gates between them
				uv.append(Vector2(o[0].distance_to(o[1]) * c[0], float(stone)))
				side.append(Color(out.x * 0.25 + 0.5, out.y * 0.25 + 0.5, 0.0))
			ix.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = at
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_COLOR] = side
	a[Mesh.ARRAY_INDEX] = ix
	walls = ArrayMesh.new()
	walls.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)

## The houses of every village: under a roof one stands, walls with none are a ruin.
static func _houses() -> Array:
	var o := []
	var tiled: bool = Waters.it.get("region", "") == "south"
	for q in [["city_church_1", 34, 1.5], ["city_oldChurch_1", 34, 1.25], ["city_keep_1", 35, 1.9], ["city_keepGreat_1", 35, 2.3], ["city_gateGreat_1", 40, 1.0], ["city_castleGate_1", 40, 0.9], ["city_gateSmall_2", 40, 0.7], ["city_gateWater_1", 40, 0.8], ["city_towerDrum_1", 41, 1.0], ["city_towerDrum_2", 41, 1.0], ["city_towerHalf_1", 41, 0.85], ["city_towerHalf_2", 41, 0.85], ["city_castleTower_1", 41, 1.1], ["city_castleTower_2", 41, 1.1], ["city_castleTower_3", 41, 1.2], ["city_castleTower_4", 41, 1.1], ["city_castleTower_5", 41, 1.1], ["city_castleTower_6", 41, 1.1]]:
		for i in Things.kinds[q[0]].n if Things.kinds.has(q[0]) else 0:
			var at := Things.xf(Things.kinds[q[0]].first + i).origin
			o.append({"x": at.x, "z": at.z + 3.0, "pic": q[1], "size": q[2]})
	var great := o.filter(func(h): return h.pic in [34, 35])
	for r in Data.home().roofs:
		if great.any(func(h): return absf(h.x - r[0]) < 9.0 and absf(h.z - r[1]) < 9.0): continue
		o.append({"x": r[0], "z": r[1] + minf(r[2], r[3]) * 0.25, "pic": (33 if tiled else 14) if maxf(r[2], r[3]) > 12.0 else 32 if tiled else 13, "size": clampf(maxf(r[2], r[3]) / 14.0, 0.74, 1.3)})
	var groups := []
	if not Waters.at_home(): return o
	var ruin: Array = Data.home().lands[3].vill[0].box
	var L: Array = Data.info("info.json").walls + Data.home().walls.filter(func(w): return w[0] > ruin[0] and w[0] < ruin[2] and w[1] > ruin[1] and w[1] < ruin[3])
	for w in L:
		var r := Rect2(minf(w[0], w[2]), minf(w[1], w[3]), absf(w[0] - w[2]), absf(w[1] - w[3])).grow(0.9)
		var into := groups.filter(func(g): return g.intersects(r))
		for g in into:
			r = r.merge(g)
			groups.erase(g)
		groups.append(r)
	for g: Rect2 in groups:
		var m := g.get_center()
		if g.size.x < 4.5 or g.size.y < 4.5 or o.any(func(h): return absf(h.x - m.x) < 8.0 and absf(h.z - m.y) < 8.0): continue
		o.append({"x": m.x, "z": m.y + 2.0, "pic": 15, "size": clampf(maxf(g.size.x, g.size.y) / 13.0, 0.6, 1.05)})
	return o

# ---------------------------------------------------------------- places

static func _places() -> void:
	var words: Dictionary = Text.file("ui")
	var home: Dictionary = Data.home()
	isles = []
	for l in home.lands: isles.append({"id": int(l.id), "x": l.cx, "z": l.cz, "r": l.r, "name": words.get(NAMES[int(l.id)], "") if Waters.at_home() and NAMES.has(int(l.id)) else l.name})
	places = []
	if Waters.at_home():
		var wreck: Array = Data.info("info.json").wreck
		places.append({"pic": "wreck", "x": wreck[0], "z": wreck[1], "name": "The wreck", "rank": 0, "from": 0.5})
		places.append({"pic": "ruin", "x": -4.0, "z": 20.0, "name": words.get("place.thorgunnastad", ""), "rank": 1, "from": 0.0})
	for v in home.v_places:
		if v.name == "": continue
		var great: bool = v.role in ["big", "city", "town"]
		places.append({"pic": v.get("pic", "ruin" if v.role == "ruin" else "hall" if great else "house"), "x": v.x, "z": v.z, "name": v.name, "rank": v.get("rank", 5 if great else 3), "from": v.get("from", 0.0)})
	if home.get("mouth"): places.append({"pic": "cave", "x": home.mouth.x, "z": home.mouth.z, "name": home.mouth.get("name", words.get("place.cave", "")), "rank": 2, "from": 0.45, "small": true})
	for k: String in Waters.it.marks:      # spots with a name that are no village
		var m: Array = Waters.it.marks[k]
		var word: Dictionary = Text.file("waters").places.get(k, {})
		if m[3] == 0 and word: places.append({"pic": "", "x": m[0], "z": m[1], "name": word.name, "rank": 1, "from": 0.7, "small": true})
	for m in home.marks:
		if m.k == "varde": places.append({"pic": "cairn", "x": m.x, "z": m.z, "name": "The lookout", "rank": 1, "from": 0.7, "small": true})
		if m.k == "shelter": places.append({"pic": "", "x": m.x, "z": m.z, "name": "The rock shelter", "rank": 0, "from": 1.6, "small": true})
		if m.k == "runestone": places.append({"pic": "stone", "x": m.x, "z": m.z, "name": "", "rank": 0, "from": 1.8, "small": true})

## The island over whose ground or shallows a place is, or null: the one whose shore is nearest, by the measure each has of its own water. (A round about each took the small ones that lie by a big one
## for the big one: by Vrakey it said Kaldey.)
static func isle_at(x: float, z: float, far := 44.0) -> Variant:
	var best = null
	far = -far
	for l: Land.Isle in Land.isles:
		if l.id >= isles.size() or x < l.x0 + 1.0 or z < l.z0 + 1.0 or x > l.x1 - 1.0 or z > l.z1 - 1.0: continue
		var c := Land.shore_on(l, x, z)
		if c > far:
			far = c
			best = isles[l.id]
	return best

## Where he is, for a map. In the cave that is a place of the cave's own, far from the islands.
static func here() -> Vector2:
	var p: Vector3 = Play.hero().p
	return Vector2(p.x, p.z)

static func heading() -> Vector2:
	var y: float = Play.hero().yaw
	return Vector2(sin(y), cos(y))

## Who has something for him: ! to ask, ? when he has done what was asked and only has to say so (Robin, 2026-12-29). v: the village they belong to, -1 for none.
static func asking() -> Array:
	var o := []
	for q in Quests.marks(): if q.x < Land.UNDER: o.append({"w": q.w, "x": q.x, "z": q.z, "name": "", "over": true, "who": str(q.id), "v": _village(q.x, q.z)})
	return o

static func _village(x: float, z: float) -> int:
	var best := -1
	var least := 110.0
	for v: Dictionary in Village.places:
		var d := Vector2(v.x - x, v.z - z).length()
		if d < least:
			least = d
			best = int(v.i)
	return best

## What moves or is his own: {pic or w, x, z, name, over}. over: shown though the place has not been seen.
static func living() -> Array:
	var o := []
	if Boat.at(): o.append({"pic": "boat", "x": Boat.at().x, "z": Boat.at().z, "name": "", "over": true})
	for c in Ship.all: o.append({"pic": "ship", "x": c.x, "z": c.z, "name": str(c.rec.name) if Ship.all.size() > 1 else "", "over": true})
	var land = Ch1.land()
	if land: o.append({"pic": "home", "x": land.x, "z": land.z, "name": str(land.get("name", "")), "over": true, "home": true})
	for q in Ch1.clues() + Ch2.clues() + Keeps.clues() + Heights.clues(): o.append({"pic": "news", "x": q.x, "z": q.z, "name": str(q.get("l", "")), "over": true, "news": true})
	o.append_array(asking())
	o.append_array(Trade.shops() + AslaksYard.signs())
	for q in Play.S.pins: o.append({"pin": q.k, "x": q.x, "z": q.z, "name": "", "over": true, "of": q})
	return o

# ---------------------------------------------------------------- where he has been

static func seen(x: float, z: float) -> bool: return _value(x, z) > 118

static func _value(x: float, z: float) -> int:
	var i := int((x - SEEN0.x) / SQUARE)
	var j := int((z - SEEN0.y) / SQUARE)
	return _seen[j * SQUARES + i] if i >= 0 and j >= 0 and i < SQUARES and j < SQUARES else 0

static func texture() -> ImageTexture: return _tex

static func _picture() -> Image: return Image.create_from_data(SQUARES, SQUARES, false, Image.FORMAT_R8, _seen)

static func tick() -> void:
	if _tex == null: return
	if Cave.inside():
		_walk(here())
		return
	var p := here()
	if p.distance_to(_at) > 3.0:
		_at = p
		find(p, (AT_SEA if Play.S.aboard else ON_FOOT) * (1.5 if Feats.won("high") else 1.0))
	if _due:
		_due = false
		_tex.update(_picture())

## Everything within so many squares of a place is known from now on.
static func find(p: Vector2, r: float) -> void:
	var c := (p - SEEN0) / SQUARE - Vector2(0.5, 0.5)
	for j in range(maxi(0, floori(c.y - r)), mini(SQUARES - 1, ceili(c.y + r)) + 1):
		for i in range(maxi(0, floori(c.x - r)), mini(SQUARES - 1, ceili(c.x + r)) + 1):
			var v := int(255.0 * smoothstep(r, r * 0.62, c.distance_to(Vector2(i, j))))
			var k := j * SQUARES + i
			if v > _seen[k]:
				_seen[k] = v
				_due = true

## One island whole, and nothing of any other: every square on which some of its land or beach lies, the edges softened as `spread` does. From its high place (heights.gd).
static func reveal(l: Land.Isle) -> void:
	var on := {}
	for j in range(maxi(1, floori((l.z0 - SEEN0.y) / SQUARE)), mini(SQUARES - 2, floori((l.z1 - SEEN0.y) / SQUARE)) + 1):
		for i in range(maxi(1, floori((l.x0 - SEEN0.x) / SQUARE)), mini(SQUARES - 2, floori((l.x1 - SEEN0.x) / SQUARE)) + 1):
			var most := -9.0
			var other := false
			for n in 25:
				var x := SEEN0.x + (i + (n % 5 + 0.5) / 5.0) * SQUARE
				var z := SEEN0.y + (j + (n / 5 + 0.5) / 5.0) * SQUARE
				if x < l.x0 or z < l.z0 or x > l.x1 or z > l.z1: continue
				var c := Land.shore_on(l, x, z)
				most = maxf(most, c)
				if c <= 0.0:
					var o := Land.land_at(x, z)
					if o != null and o != l and Land.shore_on(o, x, z) > 0.0: other = true
			if most > -2.5 and (not other or most > 4.0): on[j * SQUARES + i] = true
	for k: int in on:
		var s := 4
		for e: Array in [[-1, 2], [1, 2], [-SQUARES, 2], [SQUARES, 2], [-1 - SQUARES, 1], [1 - SQUARES, 1], [SQUARES - 1, 1], [SQUARES + 1, 1]]:
			var was := _seen[k + e[0]]
			if on.has(k + e[0]) or was > 118: s += e[1]
			elif was < 45: _seen[k + e[0]] = maxi(was, 9 * e[1])
		_seen[k] = maxi(_seen[k], 255 if s == 16 else 119 + s * 5)
	_due = true

## All of the water is seen: for a game begun in the second chapter (starts.gd).
static func see_all() -> void:
	var W := Waters.it
	var mid := Vector2(470, 90) if Waters.at_home() else Vector2(W.heart[0], W.heart[1])
	var far := Vector2(910, 975) if Waters.at_home() else Vector2(W.reach[0], W.reach[1])
	for j in SQUARES:
		for i in SQUARES:
			var d := ((Vector2(i, j) + Vector2(0.5, 0.5)) * SQUARE + SEEN0 - mid) / far
			var k := j * SQUARES + i
			_seen[k] = maxi(_seen[k], int(255.0 * smoothstep(1.0, 0.86, d.length())))
	_due = true

## Kept in the save as text: the squares of the map he has seen, and after a stroke those of the cave he has walked.
static func fog_text() -> String:
	return _sea_text() + ("|" + _cave_text() if _cave_text() else "")

static func _sea_text() -> String:
	var bits := PackedByteArray()
	bits.resize(SQUARES * SQUARES / 8)
	for k in SQUARES * SQUARES:
		if _seen[k] > 118: bits[k >> 3] |= 1 << (k & 7)
	return Marshalls.raw_to_base64(bits.compress(FileAccess.COMPRESSION_DEFLATE))

static func take_fog(whole: String) -> void:
	var text := whole.get_slice("|", 0)
	_kept = whole.get_slice("|", 1) if whole.contains("|" + CARVED) else ""
	_walked = PackedByteArray()
	_floor = null
	_seen = spread(text)
	_due = true

## The squares he has seen, out of a save's text, their edges softened.
static func spread(text: String) -> PackedByteArray:
	var got := PackedByteArray()
	got.resize(SQUARES * SQUARES)
	if text == "": return got
	var bits := Marshalls.base64_to_raw(text).decompress(SQUARES * SQUARES / 8, FileAccess.COMPRESSION_DEFLATE)
	if bits.size() != SQUARES * SQUARES / 8: return got
	var on := PackedByteArray()
	on.resize(SQUARES * SQUARES)
	for k in on.size(): on[k] = (bits[k >> 3] >> (k & 7)) & 1
	for j in range(1, SQUARES - 1):
		for i in range(1, SQUARES - 1):
			var k := j * SQUARES + i
			var s: int = on[k] * 4 + (on[k - 1] + on[k + 1] + on[k - SQUARES] + on[k + SQUARES]) * 2 + on[k - 1 - SQUARES] + on[k + 1 - SQUARES] + on[k - 1 + SQUARES] + on[k + 1 + SQUARES]
			if s: got[k] = 255 if s == 16 else 119 + s * 5 if on[k] else s * 9
	return got

# ---------------------------------------------------------------- under the mountain

const CARVED := "2:"          ## which lay-out of the cave the squares are of: those of an older one are let go
const PACE := 2.0             ## the squares his way in the cave is kept in
const SIGHT := 9.0            ## metres about him that he learns, as far as no rock stands between

static var _floor: ImageTexture                 ## the cave's floor: metres in from its edge
static var _steps: ImageTexture                 ## where he has been
static var _walked := PackedByteArray()
static var _wn := Vector2i.ZERO
static var _kept := ""                          ## from the save, until the cave is there to lay it over
static var _stood := Vector2.INF

static var _cave := {}                          ## Cave.chart()

static func cave_corner() -> Vector2: return _cave.corner
static func cave_size() -> Vector2: return Vector2(_cave.n) * float(_cave.step)
## How far in from the floor's edge a place of the cave lies.
static func _in(x: float, z: float) -> float:
	var i := Vector2i(((Vector2(x, z) - _cave.corner) / _cave.step).round()).clamp(Vector2i.ZERO, _cave.n - Vector2i.ONE)
	return _cave.way[i.y * _cave.n.x + i.x]
static func way_out() -> Vector2: return Vector2(Cave.AT.x, Cave.AT.z)

## The cave has been read by now: its floor becomes a picture, and what he walked before is laid over it.
static func _lay_cave() -> void:
	if _floor: return
	var c = Cave.chart()
	if c == null: return
	_cave = c
	_floor = ImageTexture.create_from_image(Image.create_from_data(c.n.x, c.n.y, false, Image.FORMAT_RF, c.way.to_byte_array()))
	_wn = Vector2i((cave_size() / PACE).ceil())
	_walked = PackedByteArray()
	_walked.resize(_wn.x * _wn.y)
	if _kept:
		var bits := Marshalls.base64_to_raw(_kept.trim_prefix(CARVED)).decompress((_walked.size() + 7) / 8, FileAccess.COMPRESSION_DEFLATE)
		for k in _walked.size():
			if bits.size() > k >> 3 and (bits[k >> 3] >> (k & 7)) & 1: _walked[k] = 255
	_steps = ImageTexture.create_from_image(Image.create_from_data(_wn.x, _wn.y, false, Image.FORMAT_R8, _walked))
	_stood = Vector2.INF

static func _cave_text() -> String:
	if _walked.is_empty(): return _kept
	var bits := PackedByteArray()
	bits.resize((_walked.size() + 7) / 8)
	for k in _walked.size():
		if _walked[k] > 118: bits[k >> 3] |= 1 << (k & 7)
	return CARVED + Marshalls.raw_to_base64(bits.compress(FileAccess.COMPRESSION_DEFLATE))

static func _walk(p: Vector2) -> void:
	_lay_cave()
	if _floor == null or p.distance_to(_stood) < 1.5: return
	_stood = p
	var c := (p - cave_corner()) / PACE - Vector2(0.5, 0.5)
	var r := SIGHT / PACE
	var fresh := false
	for j in range(maxi(0, floori(c.y - r)), mini(_wn.y - 1, ceili(c.y + r)) + 1):
		for i in range(maxi(0, floori(c.x - r)), mini(_wn.x - 1, ceili(c.x + r)) + 1):
			var off := (Vector2(i, j) - c) * PACE
			var far := off.length()
			var v := int(255.0 * smoothstep(SIGHT, SIGHT * 0.65, far))
			var k := j * _wn.x + i
			if v <= _walked[k]: continue
			var t := 1.2
			while t < far - 1.4 and _in(p.x + off.x * t / far, p.y + off.y * t / far) > -0.35: t += 1.2
			if t < far - 1.4: continue
			_walked[k] = v
			fresh = true
	if fresh: _steps.update(Image.create_from_data(_wn.x, _wn.y, false, Image.FORMAT_R8, _walked))

# ---------------------------------------------------------------- a sheet of paper with the map on it

## A map in a control: the painted land and the marks on it. aim() says what of the world is on it.
class Paper extends Control:
	var land := ColorRect.new()
	var stands := UiSlate.new()
	var swims := UiSlate.new()
	var bounds := UiSlate.new()
	var below := ColorRect.new()
	var mid := Vector2.ZERO
	var zoom := 3.0
	var season := ""
	var up := Vector2(0, -1)

	var _ring := 0.0
	var _laid := false

	func _init(ring := 0.0) -> void:
		_ring = ring
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = ring == 0.0
		for q in [[land, "map"], [swims, "glyphs"], [bounds, "wall"], [stands, "glyphs"]]:
			q[0].mouse_filter = Control.MOUSE_FILTER_IGNORE
			q[0].material = ShaderMaterial.new()
			q[0].material.shader = load("res://ui/shader/%s.gdshader" % q[1])
			add_child(q[0])
			q[0].set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stands.paint = func(c: Control): c.draw_multimesh(UiChart.marks, UiLook.small("glyphs"))
		swims.paint = func(c: Control): c.draw_multimesh(UiChart.beasts, UiLook.small("deeps"))
		bounds.paint = func(c: Control): if UiChart.walls: c.draw_mesh(UiChart.walls, null)
		swims.visible = ring == 0.0
		swims.material.set_shader_parameter("sea", true)
		for q in [stands, swims, bounds]:
			q.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			RenderingServer.canvas_item_set_custom_rect(q.get_canvas_item(), true, Rect2(-100, -100, 5000, 3000))
		set_both("seen", UiChart.texture())
		set_both("ring", ring)
		set_both("known", 1.0 if ring else 0.0)
		set_both("seen_at", Vector3(UiChart.SEEN0.x, UiChart.SEEN0.y, UiChart.SQUARE * UiChart.SQUARES))
		var m: ShaderMaterial = land.material
		m.set_shader_parameter("sheet", UiChart.sheet.get_texture())
		m.set_shader_parameter("offing", UiChart.offing.get_texture())
		m.set_shader_parameter("ground", UiChart.ground.get_texture())
		m.set_shader_parameter("relief", UiChart.relief.get_texture())
		m.set_shader_parameter("white", 1000.0 if Waters.it.get("region", "") == "south" else 58.0)      # no snow lies in the south
		m.set_shader_parameter("paper", UiLook.pic("vellum"))
		m.set_shader_parameter("sheet_at", Vector4(UiChart.CORNER.x, UiChart.CORNER.y, UiChart.WIDE, UiChart.WIDE))

		below.material = ShaderMaterial.new()
		below.material.shader = load("res://ui/shader/cave.gdshader")
		below.material.set_shader_parameter("paper", UiLook.pic("vellum"))
		below.material.set_shader_parameter("ring", ring)
		below.mouse_filter = Control.MOUSE_FILTER_IGNORE
		below.visible = false
		add_child(below)
		below.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	## The cave's own map, when that is where he is.
	func _go_below() -> void:
		var on := Cave.inside() and UiChart._floor != null and not _laid
		below.visible = on
		land.visible = not on
		for q in [stands, bounds]: q.visible = not on and not _laid
		swims.visible = stands.visible and _ring == 0.0
		if not on: return
		var m: ShaderMaterial = below.material
		var c := UiChart.cave_corner()
		m.set_shader_parameter("way", UiChart._floor)
		m.set_shader_parameter("walked", UiChart._steps)
		m.set_shader_parameter("way_at", Vector3(c.x, c.y, UiChart._cave.step))
		m.set_shader_parameter("way_n", Vector2(UiChart._cave.n))
		for q in [["mid", mid], ["zoom", zoom], ["up", up], ["size", size]]: m.set_shader_parameter(q[0], q[1])

	## Nothing on it but its folds: something else is laid over.
	func clear(on: bool) -> void:
		land.material.set_shader_parameter("bare", on)
		_laid = on
		_go_below()

	func set_both(what: String, v: Variant) -> void:
		for q in [land, stands, swims, bounds]: q.material.set_shader_parameter(what, v)

	func aim(m: Vector2, z: float, u := Vector2(0, -1)) -> void:
		mid = m
		zoom = z
		up = u
		for q in [["mid", m], ["zoom", z], ["up", u], ["size", size]]: set_both(q[0], q[1])
		_go_below()
		var s := Waters.season(Play.S.get("season", "summer"))
		if s == season: return
		season = s
		set_both("snow", 1.0 if s == "winter" else 0.0)
		set_both("gold", 1.0 if s == "autumn" else 0.0)

	## Where a place of the world (x, z) is on the paper, and the other way about.
	func spot(w: Vector2) -> Vector2:
		var d := w - mid
		return Vector2(d.dot(Vector2(-up.y, up.x)), -d.dot(up)) * zoom + size / 2.0

	func world(s: Vector2) -> Vector2:
		var p := (s - size / 2.0) / zoom
		return mid + p.x * Vector2(-up.y, up.x) - p.y * up
