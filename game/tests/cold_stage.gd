extends Bot
## Skuggaby's pieces on a snowy ground of their own by the blue dusk, high over the sea where nothing is in the way (Clarence, 2026-12-29):
##   W=1600 H=900 sh tools/run.sh bot=cold_stage out=C:/folder plan=street at="name:x,y,z:x,y,z[:lens];..."        plan: a row of PLANS, or one=cold_rowhouse_1[,cold_store ..] for pieces side by side
## The houses, their lamps, fires, panes, doors and walls are laid out of assets/models/cold_buildings.json as a water's builder would (docs/state/models.md, "The cold land").
## light=day | night | dusk (dusk unless said); round=1: each piece from outside, from its doorway and from its back corner. Whether one can walk in them: python tools/sculpt/cold_walk.py

const MID := Vector3(-900, 60, 300)
## The light: what the north's day is. sun: a pale light low in the south-west that only lifts the forms; hs, hg: from the sky and from the snow; then the sky's own colours.
const LIGHT := {"dusk": {"sun": Vector3(.20, .27, .46), "d": Vector3(-.55, .52, .62), "hs": Vector3(.235, .315, .60), "hg": Vector3(.14, .18, .33), "skyTop": "16264f", "skyHor": "56699f", "fogC": "3d5088", "cloud": "7f8fbe", "belt": "8a7fa8", "glow": "b98f9c", "gk": .25, "night": .45, "fogD": .0042, "hour": 21.0},
	"night": {"sun": Vector3(.08, .11, .20), "d": Vector3(-.4, .75, .5), "hs": Vector3(.09, .125, .26), "hg": Vector3(.05, .07, .14), "skyTop": "0a1330", "skyHor": "22345f", "fogC": "182748", "cloud": "3d4c78", "belt": "22345f", "glow": "22345f", "gk": .0, "night": 1.0, "fogD": .0036, "hour": 23.5}}

var data := {}
var fires: Array[Node3D] = []
var folk: Array = []
var mood: Variant = null
var ground: MeshInstance3D

func play() -> void:
	main.hud.visible = false
	data = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/cold_buildings.json"))
	var kind_: String = main.args.get("light", "dusk")
	Sky3.set_season("winter", true)
	Sky3.set_kind(main.args.get("kind", "clear"))
	if LIGHT.has(kind_):
		mood = LIGHT[kind_]
		Play.S.day.t = mood.hour
	else: Play.S.day.t = 12.5
	RenderingServer.frame_pre_draw.connect(_light)
	var h_: Hero = main.hero
	h_.fixed = {"x": MID.x, "y": MID.y, "z": MID.z + 30.0, "yaw": 0.0, "clip": "idle"}
	h_.visible = false
	main.free_eye = true
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	main.cam.global_position = MID + Vector3(0, 2, 20)
	_ground()
	await _wait(0.1)      # the lamps begin with the first step, with none but home's
	var L: Array = []
	if main.args.has("one"):
		var x := 0.0
		for piece: String in str(main.args.one).split(","):      # name, or name@height
			var n := piece.get_slice("@", 0)
			var w: float = data[n].size[0] if data.has(n) else maxf(2.0, Data.shapes()[n].box[1][0] - Data.shapes()[n].box[0][0])
			L.append([n, x + w / 2.0, 0.0, 0.0, float(piece.get_slice("@", 1)) if piece.contains("@") else 0.0])
			x += w + 2.5
		for q: Array in L: q[1] -= (x - 2.5) / 2.0
	else: L = _plan(main.args.get("plan", "street"))
	if main.args.has("folk"):
		_people()
		_trolls()
	for q: Array in L: lay(q[0], Vector3(q[1], q[4] if q.size() > 4 else 0.0, q[2]), deg_to_rad(q[3]), q[5] if q.size() > 5 else {})
	await _wait(1.0)
	for one: String in str(main.args.get("at", "")).split(";", false):
		var q := one.strip_edges().split(":")
		var a := q[1].split_floats(",")
		var b := q[2].split_floats(",")
		main.cam.fov = float(q[3]) if q.size() > 3 else 54.0
		main.cam.global_position = MID + Vector3(a[0], a[1], a[2])
		main.cam.look_at(MID + Vector3(b[0], b[1], b[2]))
		await _wait(1.6)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, q[0]])
		var card := PackedFloat32Array()      # what the card takes for this eye, the middle of forty frames
		for i in 40:
			await _wait(0.034)
			card.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		card.sort()
		say("%s: card %.1f ms, %d draws, %d thousand corners" % [q[0], card[20], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) * 3 / 1000])
		if main.args.has("lamps"):
			for l in Lights.it._lamps:
				if l.s: print("LAMP %.1f %.1f %.1f  e %.2f reach %.1f shade %s under %s k %.2f" % [l.s.at.x - MID.x, l.s.at.y - MID.y, l.s.at.z - MID.z, l.o.light_energy, l.o.omni_range, l.o.shadow_enabled, l.s.under, l.k])
	if main.args.has("round"):      # round=1: each piece from its front corner, and from its doorway and its back corner within
		for q: Array in L:
			var d: Dictionary = data.get(q[0], {})
			var t := Transform3D(Basis(Vector3.UP, deg_to_rad(q[3])), MID + Vector3(q[1], 0, q[2]))
			var w: float = d.get("size", [4, 4])[0]
			var l: float = d.get("size", [4, 4])[1]
			await _shoot(q[0] + "_0", t * Vector3(-w * 0.75 - 1.5, 2.0 + l * 0.12, l / 2 + w * 0.9 + 1.5), t * Vector3(0, w * 0.32, 0))
			if d.get("doors", []).is_empty() and d.get("fires", []).is_empty(): continue
			var o: Dictionary = d.doors[0] if d.doors else {"at": [0, 0.1, l / 2]}
			await _shoot(q[0] + "_1", t * Vector3(o.at[0], o.at[1] + 1.75, o.at[2] - 0.5), t * Vector3(0, o.at[1] + 1.35, -l / 2 + 1.0), 70.0)
			await _shoot(q[0] + "_2", t * Vector3(-w / 2 + 1.1, o.at[1] + 1.8, -l / 2 + 1.3), t * Vector3(w * 0.22, o.at[1] + 1.3, l / 2), 70.0)

## [name, x, z, turned (degrees), height, more]. A street of Skuggaby: from the mouth at the fjord up through the round to the market and the hall in the mountain.
func _plan(n: String) -> Array:
	if n == "nature":
		return [["cold_wreck", 9.0, -9.0, 35], ["cold_ice_1", 5.0, -4.0, 20], ["cold_ice_2", 9.5, -3.5, 80], ["cold_hummock_1", 3.8, -7.0, 10], ["cold_hummock_2", 14.0, -4.0, 60], ["cold_icefall_1", -9.0, -14.0, 10], ["cold_rock_1", -15.0, -14.5, 20], ["cold_rock_3", -4.0, -16.5, 200],
			["cold_boulder_2", -4.6, -3.2, 40], ["cold_boulder_4", -5.9, -1.6, 100], ["cold_heather_1", -3.4, 1.6, 0], ["cold_lingon_1", -2.2, 2.6, 60], ["cold_lingon_2", -4.2, 3.1, 0], ["cold_heather_2", -5.0, 1.0, 120], ["cold_dwarfBirch_1", -6.6, 1.6, 30], ["cold_dwarfBirch_2", 4.6, 1.4, 80],
			["cold_fallen_1", 3.0, 4.2, 15], ["cold_cairn_2", -1.0, -13.0, 0], ["cold_runestone_2", 1.0, -3.0, -10], ["cold_antlers_1", -0.6, 3.6, 40], ["cold_drift_2", -8.6, -4.2, 15], ["cold_whale_1", 17.0, -2.0, -50], ["cold_skull_post", 6.6, 3.8, -20],
			["pine_snow1", -10.5, -3.5, 0], ["pine_snow3", -13.5, -7.0, 90], ["pine_snow4", -7.6, -8.6, 40], ["pine_snow2", 1.0, -15.0, 10], ["birch_snow2", -2.6, -10.0, 60], ["birch_snow1", 5.4, -15.5, 0], ["birch_snow3", -8.2, 2.8, 100], ["cold_sapling_1", 2.6, -6.0, 0], ["cold_sapling_2", -3.0, -6.4, 70]]
	if n == "hall": return [["cold_hall", 0, 0, 0], ["cold_hall_rock", 0, 0, 0], ["cold_lamppost", 4.4, 14.0, -90], ["cold_lamppost", -4.4, 14.0, 90], ["cold_runestone_1", 7.5, 13.0, -20], ["cold_whale_gate", 0, 24.0, 0], ["cold_boathouse", 18.0, 22.0, -30], ["birch_snow1", -9.5, 19.0, 0], ["birch_snow2", -13.0, 15.0, 50], ["pine_snow2", 14.5, 13.0, 0]]
	var L := [["cold_lane_mouth", 0, 22, 0]]
	for i in 4: L.append_array([["cold_lane_%d" % [1, 3, 2, 1][i], 0, 19 - i * 4, 180 * (i % 2)], ["cold_way_%d" % (1 + i % 2), 0, 19 - i * 4, 0]])
	L.append_array([["cold_way_1", 0, 23, 0], ["cold_lane_join", 0, 5, 0], ["cold_lane_round", 0, -0.5, 0], ["cold_way_round", 0, -0.5, 0],
		["cold_rowhouse_2", -8.1, 18.4, 90], ["cold_home", -6.25, 12.9, 90], ["cold_rowhouse_1", -7.85, 7.1, 90], ["cold_weaver", 7.75, 17.6, -90], ["cold_rowhouse_3", 7.5, 10.6, -90], ["cold_longhouse", 15.6, -0.5, -90],
		["cold_lane_side", 3.05, 6.0, 0], ["cold_lane_join", -5.5, -0.5, -90], ["cold_lane_1", -7.5, -0.5, 90], ["cold_way_2", -7.5, -0.5, 90], ["cold_lane_corner", -13.5, -0.5, 0], ["cold_way_1", -11.5, -0.5, 90], ["cold_lane_2", -13.5, 5.5, 0], ["cold_way_2", -13.5, 2.5, 0], ["cold_way_1", -13.5, 6.5, 0], ["cold_store", -10.0, -7.4, 0],
		["cold_lane_join", 0, -6.0, 180], ["cold_lane_1", 0, -8.0, 0], ["cold_way_1", 0, -8.0, 0], ["cold_lane_tee", 0, -14.0, 0], ["cold_way_2", 0, -12.0, 0], ["cold_way_1", 0, -16.0, 0], ["cold_lane_join", 0, -18.0, 0], ["cold_lane_3", 6.0, -14.0, 90], ["cold_way_2", 4.0, -14.0, 90], ["cold_way_1", 8.0, -14.0, 90], ["cold_bath", 12.0, -14.0, -90],
		["cold_market", 0, -28.4, 0], ["cold_way_market", 0, -28.4, 0], ["cold_hall", 0, -52.5, 0], ["cold_trollhome", -16.3, -28.4, 90], ["cold_smithy", 15.6, -28.4, -90]])
	# what stands about: lights between the posts, stalls round the fire, what they go on over the snow, and the wood outside
	for i in 4: L.append(["cold_garland_%d" % [2, 1, 2, 3][i], 0, 20.9 - i * 4.0, 0, 3.35])
	L.append_array([["cold_garland_2", 0, -8.0, 0, 3.35], ["cold_stall_1", -5.4, -31.0, 90], ["cold_stall_2", 5.4, -26.2, -90], ["cold_stall_3", 5.4, -31.6, -90], ["cold_trolltable", -5.0, -25.0, 90], ["cold_trollchair", -6.6, -25.0, 90],
		["cold_lamppost", 3.4, 26.2, -100], ["cold_lamppost", -3.6, 31.0, 95], ["cold_snowtroll", 5.4, 28.2, 10], ["cold_sledge_1", -6.2, 25.4, 20], ["cold_sledge_3", 4.6, 31.6, 210], ["cold_skis_1", 3.3, 24.7, 0], ["cold_woodstack", 6.2, 23.8, -5], ["cold_fishrack", -9.5, 29.0, 65], ["cold_snowlamp", 1.9, 27.0, 0], ["cold_snowlamp", -2.6, 25.2, 0], ["cold_firebowl", -2.6, 34.5, 0], ["cold_firebowl", 3.4, 35.0, 0],
		["cold_boathouse", 12.0, 34.0, 0], ["cold_fence", 9.0, 26.0, 60], ["cold_boat", 20.0, 32.0, 25], ["cold_hay", -14.5, 24.5, 0], ["cold_well", -8.5, 35.5, 30]])
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 8
	for i in 130:
		var a := rnd.randf() * TAU
		var far_ := rnd.randf_range(34.0, 88.0)
		var spot := Vector2(sin(a) * far_, cos(a) * far_ - 12.0)
		if spot.y > 18.0 and absf(spot.x) < 30.0: continue
		var tree: String = ["pine_snow1", "pine_snow2", "pine_snow3", "pine_snow4", "birch_snow1", "birch_snow2", "birch_snow3", "pine_snow1", "cold_sapling_2", "cold_rock_2"][i % 10]
		L.append([tree, spot.x, spot.y, rnd.randf() * 360.0, _hill(spot.x, spot.y) - 0.1])
	if n == "market": return L.filter(func(q): return q[2] < 1.0)
	return L

func _shoot(n: String, from: Vector3, to: Vector3, wide := 54.0) -> void:
	main.cam.fov = wide
	main.cam.global_position = from
	main.cam.look_at(to)
	await _wait(1.4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _wait(s: float) -> void:
	for i in int(s * 30.0):
		for q in folk: _go(q, 1.0 / 30.0)
		main.step(1.0 / 30.0)
		await get_tree().process_frame

## The light is put on after the sky has had its say.
func _light() -> void:
	if mood == null: return
	for k: String in mood:
		var v: Variant = mood[k]
		if v is String and k != "hour":
			var c := Color(v).srgb_to_linear()
			v = Vector3(c.r, c.g, c.b)
		if Sky3.GLOBALS.has(k): RenderingServer.global_shader_parameter_set(Sky3.GLOBALS[k], v)
	Sky3.it.sun.basis = Basis.looking_at(-(mood.d as Vector3).normalized())

# ---------------------------------------------------------------- laying

func _ground() -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var n := 150
	for j in n + 1:
		for i in n + 1:
			var x := (float(i) / n - 0.5) * 220.0
			var z := (float(j) / n - 0.5) * 220.0
			var r := Vector2(x, z).length()
			var c := Color("e4eaf2").lerp(Color("cfdcec"), 0.5 + 0.5 * sin(x * 0.31 + 2.0 * sin(z * 0.17)))
			c = c.srgb_to_linear()
			s.set_custom(0, Color(c.r, c.g, c.b, 0.0))
			s.add_vertex(MID + Vector3(x, _hill(x, z), z))
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			for q in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]: s.add_index(q)
	s.generate_normals()
	ground = MeshInstance3D.new()
	ground.mesh = s.commit()
	ground.material_override = Things.it.mats.held
	ground.extra_cull_margin = 50.0
	main.add_child(ground)
	Things.add_slab({"x0": MID.x - 60.0, "x1": MID.x + 60.0, "z0": MID.z - 60.0, "z1": MID.z + 60.0, "y": MID.y})

static func _hill(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	return smoothstep(52.0, 105.0, r) * (26.0 + 12.0 * sin(atan2(z, x) * 3.0 + 1.0)) + smoothstep(20.0, 52.0, r) * 0.5 * sin(x * 0.2) * sin(z * 0.23) - 0.02

func lay(n: String, at: Vector3, yaw: float, o := {}) -> void:
	var t := Transform3D(Basis(Vector3.UP, yaw), MID + at)
	var d: Dictionary = data.get(n, {})
	var S: Dictionary = Data.shapes()
	for m: String in d.get("shapes", [n]):
		if S.has(m): _put(m, t)
	for m: String in o.get("with", []): _put(m, t)
	for q: Array in d.get("things", []):
		if S.has(q[0]): _put(q[0], t * Transform3D(Basis(Vector3.UP, q[4]).scaled(Vector3.ONE * (q[5] if q.size() > 5 else 1.0)), Vector3(q[1], q[2], q[3])))
	for q: Dictionary in d.get("doors", []):
		if S.has(q.leaf):
			var b := Basis(Vector3.UP, q.yaw + (o.get("open", 1.8) if q.get("open", true) else 0.0))
			_put(q.leaf, t * Transform3D(b.scaled_local(Vector3(q.w / 1.5, q.h / 2.75, 1.0)), Vector3(q.hinge[0], q.hinge[1], q.hinge[2])))
	for q: Dictionary in d.get("fires", []):
		var f := Flame.make(q.size)
		f.position = t * Vector3(q.at[0], q.at[1], q.at[2])
		main.add_child(f)
		Lights.source(f.position + Vector3(0, 0.75, 0), q.get("e", 1.6), q.get("reach", 10.0), Lights.HEARTH, 0.9).under = true
	for q: Array in d.get("smokes", []):
		var f := Flame.smoke(0.7, false)
		f.position = t * Vector3(q[0], q[1], q[2])
		main.add_child(f)
	for q: Dictionary in d.get("lamps", []):
		Lights.source(t * Vector3(q.at[0], q.at[1], q.at[2]), q.get("e", 0.9), q.get("reach", 7.5), Lights.OIL if q.get("warm", true) else Color("9fc0ff"), 0.9).under = q.get("under", false)
	for q: Dictionary in d.get("panes", []):
		var s := Lights.source(t * (Vector3(q.at[0], q.at[1], q.at[2]) + Vector3(sin(q.yaw), -0.25, cos(q.yaw)) * 0.8), 0.55, 5.0, Lights.OIL, 0.8)
		s.pane = true
		s.under = false
	for r: Dictionary in d.get("rooms", []):
		var c := t * Vector3((r.x0 + r.x1) / 2.0, r.y, (r.z0 + r.z1) / 2.0)
		var hx: float = (r.x1 - r.x0) / 2.0
		var hz: float = (r.z1 - r.z0) / 2.0
		var q := {"x0": c.x - hx, "x1": c.x + hx, "z0": c.z - hz, "z1": c.z + hz, "y": c.y, "eave": MID.y + at.y + r.eave, "ridge": MID.y + at.y + r.ridge, "along": r.along, "loft": null, "l": -1}
		if absf(fposmod(yaw, PI) - PI / 2.0) < 0.3 and not _turns(): q.merge({"x0": c.x - hz, "x1": c.x + hz, "z0": c.z - hx, "z1": c.z + hx, "along": 1 - int(r.along)}, true)
		elif _turns(): q.a = yaw
		Houses._room(q)
	for w: Array in d.get("walls", []):
		var a := t * Vector3(w[0], 0, w[1])
		var b := t * Vector3(w[2], 0, w[3])
		Things.add_wall([a.x, a.z, b.x, b.z, w[4], a.y + w[5], a.y + w[6], 0])
	for w: Array in d.get("solids", []):
		var a := t * Vector3(w[0], 0, w[1])
		Things.solid([a.x, a.z, w[2], a.y + w[3], a.y - 1.0, n, 0])

func _put(n: String, t: Transform3D) -> void:
	var near := Things.it.one(n)
	near.transform = t
	main.add_child(near)
	var k: Dictionary = Data.shapes()[n]
	if n.ends_with("_in"): near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if k.n < 2 or main.args.has("nofar"): return
	near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var far := Things.it.one(n, 1)      # what throws the shadow, as in the game
	far.transform = t
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	main.add_child(far)
	if main.args.has("far"):
		near.visible = false
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _go(q: One, dt: float) -> void:
	q.p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * float(q.o.get("v", 0.0)) * dt
	q.p.y = MID.y + q.high
	Man.worker(q, dt, main.hero, q.o.merged({"floor": func(_x: float, _z: float) -> float: return q.p.y}))

## Somebody in the picture: what Man.worker asks of a person.
class One:
	var fig: Fig
	var p := Vector3.ZERO
	var x: float:
		get: return p.x
	var y: float:
		get: return p.y
	var z: float:
		get: return p.z
	var yaw := 0.0
	var v := 0.0
	var sv := 0.0
	var d := 3.0
	var alive := true
	var held := false
	var K := {}
	var a := {}
	var st := "graze"
	var t := 0.0
	var one := {}
	var role := ""
	var o := {}
	var high := 0.0
	func calm() -> bool: return true

## Who is about in the street: x, z, which way he looks in degrees, how high the floor is, a woman or not, and what he does (Man.worker's words).
const PEOPLE := [
	[-0.9, 12.6, 160, 0.0, true, {"v": 1.1, "load": "basket"}], [1.7, 5.2, 4, 0.0, false, {"v": 1.0, "load": "firewood"}], [-1.7, 16.0, 70, 0.0, true, {"talk": "says"}], [-0.8, 16.3, -110, 0.0, false, {"talk": "hears"}],
	[1.2, 25.6, 200, 0.0, false, {}], [-3.6, 27.4, 60, 0.0, true, {}], [-3.0, -26.0, 130, 0.0, false, {"clip": "listen"}], [2.6, -30.6, -60, 0.0, true, {"talk": "says"}], [-6.9, -31.0, 90, 0.0, true, {}], [6.9, -26.4, -90, 0.0, false, {}], [0.9, -20.6, 170, 0.0, false, {"v": 1.0}]]

## And the trolls of the town among them: the same, with whom of the family (Trolls.person) for the woman.
const TROLLS := [[0.75, 9.6, 2, 0.0, "stokk", {"v": 0.9}], [-1.55, 11.2, 40, 0.0, "mosa", {"talk": "says"}], [-0.75, 12.1, -140, 0.0, "kvist", {"talk": "hears"}], [2.2, -27.2, -120, 0.0, "grastein", {"clip": "listen"}], [-2.0, -30.2, 60, 0.0, "stokk", {}]]

func _trolls() -> void:
	for one: Array in TROLLS:
		var q := One.new()
		q.fig = Trolls.person(one[4])
		q.p = MID + Vector3(one[0], one[3], one[1])
		q.high = one[3]
		q.yaw = deg_to_rad(one[2])
		q.o = one[5]
		main.add_child(q.fig)
		folk.append(q)

func _people() -> void:
	for i in PEOPLE.size():
		var one: Array = PEOPLE[i]
		var who := Folk.Soul.new()
		who.n = "nobody %d" % i
		who.woman = one[4]
		who.role = "farmer"
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 40 + i
		var looks: Dictionary = Folk._looks(who, rnd)
		if i % 4 != 1:
			looks.wear.append_array(["cloak", "cloak_trim"])
			looks.tint.cloak = Color(["7a3a34", "4c5a6a", "5a4a3c", "6d7a5a"][i / 2 % 4])
		var q := One.new()
		q.fig = Fig.person(looks)
		q.p = MID + Vector3(one[0], one[3], one[1])
		q.high = one[3]
		q.yaw = deg_to_rad(one[2])
		q.o = one[5]
		main.add_child(q.fig)
		folk.append(q)

## Whether rooms may stand turned yet (Houses.into, the waters' builder's).
static func _turns() -> bool: return (load("res://src/houses.gd") as GDScript).get_script_method_list().any(func(m): return m.name == "into")
