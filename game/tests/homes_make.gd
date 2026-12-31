extends Bot
## Lays the villages' houses out of their plans (homes_plan.gd, homes_kinds.gd) on the building ground, as the player lays his own, and looks at them; with write=1 it writes them out for the worlds (docs/state/world.md, "The villages' houses").
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=280 sh tools/run.sh ground=build bot=homes_make out=C:/folder most=260 [only=long1,house1] [view=round,in,near]
## rows=1 view=none: writes the rows anew (doors, walls, what stops one, what stands within) and leaves the shapes as they are, where nothing one sees of a house has changed.
const Kinds := preload("res://tests/homes_kinds.gd")
const Bake := preload("res://tests/homes_bake.gd")
const LIST := [      ## [the kind, the craft, the rank, the seed, what else]: which lot each stands on is tools/world/homes.py's
	["long1", "weaver", 2, 1], ["house1", "fisher", 1, 1], ["store1", "", 1, 1], ["store2", "", 1, 1], ["byre1", "", 1, 1],
	["veranda1", "fisher", 1, 1], ["lean1", "", 0, 1],
	["long2", "farmer", 2, 1], ["veranda2", "fisher", 1, 1], ["loft1", "merchant", 2, 1], ["turf1", "thrall", 0, 1], ["cross1", "merchant", 2, 1], ["house2", "fisher", 1, 1],
	["store3", "", 0, 1], ["store4", "", 2, 1], ["store5", "", 1, 1], ["store6", "", 1, 1], ["byre2", "", 1, 1], ["smithy1", "", 1, 1], ["boathouse1", "", 1, 1],
	["long3", "fisher", 1, 1], ["long4", "smith", 1, 1], ["veranda3", "fisher", 1, 1],
	["hall1", "jarl", 2, 1], ["inn1", "merchant", 1, 1],      # for the south; none stands at home
	["farm1", "farmer", 2, 1], ["farm2", "farmer", 2, 1], ["farm3", "farmer", 2, 1], ["broad1", "", 1, 1], ["broad2", "", 1, 1], ["broad3", "weaver", 1, 1],
	["gable1", "weaver", 1, 1], ["gable2", "", 1, 1], ["gable3", "weaver", 2, 1], ["gable4", "", 1, 1], ["cot1", "", 0, 1], ["cot2", "", 0, 1], ["cot3", "", 0, 1], ["hut1", "fisher", 0, 1], ["fish1", "fisher", 1, 1], ["fish2", "fisher", 1, 1],
	["byre2t", "", 1, 1, {"turf": true, "wall": "logs", "at": 2, "side": 1}], ["boathouse1t", "", 1, 1, {"roof": "roofT", "west": "gable", "tar": true}]]
const H := PI / 2.0
const W := 2.8
var O := Vector3.ZERO
var plan: Kinds
var _was := {}

func play() -> void:
	main.building(false)
	main.hud.visible = false
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	var only := str(main.args.get("only", ""))
	if main.args.get("bake", "") == "join": return joined()
	if (only or main.args.has("part")) and main.args.get("bake", "") != "sheets" and ResourceLoader.exists("res://shapes/thatch_sheets.res"): Bake.Thatch.begin(load("res://shapes/thatch_sheets.res"))      # the houses that are not baked now go on using theirs
	for q: Array in LIST:
		if only and not q[0] in only.split(","): continue
		plan = Kinds.new()
		if not plan.make(q[0].rstrip("t") if q.size() > 4 else q[0], q[1], q[2], q[3], q[4] if q.size() > 4 else {}):
			say("!! no such house: " + q[0])
			continue
		plan.id = q[0]
		if main.args.has("plans"):
			otherwise()
			continue
		await lay()
		if main.args.has("rows"): write(true)
		elif main.args.get("bake", "") == "sheets":
			for p in Build.parts:
				for r: Array in all_of(p): if _above(p, r): Bake.Thatch.of(r[0], _sods(p))
			continue
		elif main.args.has("bake"):
			bake()
			if main.args.bake == "write": write()
			elif main.args.bake != "none": shown(main.args.bake == "far")
			await step(4)
		if out and main.args.get("view", "") != "none": await pictures(q[0])
		for m: Node in _shown: m.queue_free()
		_shown = []
	if main.args.has("rows"): written(false)
	elif main.args.get("bake", "") == "sheets": _sheets()
	elif main.args.has("part"): parted()
	elif main.args.get("bake", "") == "write": written(only == "")

## plans=1: only says which houses would stand otherwise within than they are written, so that no more than those are built again.
func otherwise() -> void:
	if not _was: _was = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/home_buildings.json"))
	var there: Array = _was.get("homes_" + plan.id, {}).get("things", [])
	var n := 0
	var L := []
	for i in maxi(there.size(), plan.things.size()):
		if i >= there.size() or i >= plan.things.size() or there[i][0] != plan.things[i][0] or absf(there[i][1] - plan.things[i][1]) + absf(there[i][3] - plan.things[i][3]) > 0.01:
			n += 1
			if i < plan.things.size() and L.size() < 8: L.append("%s %.1f,%.1f" % [plan.things[i][0], plan.things[i][1], plan.things[i][3]])
	if main.args.plans == "floor" and plan._wide:
		var there_ := plan._comes(plan._shut)
		for j in plan._shut.size() / plan._wide:
			var row := ""
			for i in plan._wide: row += "o" if j * plan._wide + i == plan._from else "." if there_[j * plan._wide + i] else "-" if not plan._shut[j * plan._wide + i] else "w"
			say("   %6.1f %s" % [plan._mid(j * plan._wide).y, row])
	say("%s: %d of %d things stand otherwise%s" % [plan.id, n, plan.things.size(), "  (" + "; ".join(L) + ")" if n else ""])

# ---------------------------------------------------------------- laid

func put(q: Array) -> Build.Piece:
	var k: String = q[0]
	var at := O + Vector3(q[1], q[2], q[3])
	var K: Build.Kind = Build.KIND[k]
	var c := Fit.at(K, at, q[4], Build.near(at.x, at.z, 3.2))
	if q[7].has("peak") and c != Fit.NO and (c == null or c.peak != q[7].peak):      # it closes over the top from both sides, a lower roof beside it or not
		if c == null: c = Fit.Cut.new()
		c.peak = q[7].peak
	if q[7].has("box") or q[7].has("top"):      # the plan knows it better
		c = Fit.Cut.new()
		if q[7].has("box"):
			var x: Array = q[7].box
			c.x0 = x[0]
			c.x1 = x[1]
			c.z0 = x[2]
			c.z1 = x[3]
		if q[7].has("top"): c.top = Vector4(q[7].top[0] + 0.03, q[7].top[1], q[7].top[2] + 0.03, q[7].top[3])
	if c == Fit.NO:
		say("   no room for %s at %.1f %.1f %.1f" % [k, q[1], q[2], q[3]])
		return null
	var p := placed(k, at, q[4], c, q[5])
	p.d.paint = q[6]
	return p

## As Build.place, but it asks nobody whether it holds: the plan knows that it does.
func placed(k: String, at: Vector3, a: float, c: Fit.Cut, v: int) -> Build.Piece:
	var p := Build.make(k, at.x, at.y, at.z, a, c)
	p.v = v
	p.h = maxf(Build.hold(p), 50.0)
	Build._put(p)
	Build._pose(p)
	return p

func lay() -> void:
	Dress.by_rule = true      # stones along their feet and before their doors, which a player lays himself
	Build.clear()
	O = Grounds.spot(0.0, 0.0)
	Looks.chosen.clear()
	var walls := {}
	var t0 := Time.get_ticks_msec()
	var first := {"floor": 0, "floorE": 0, "floorP": 0, "found": 0, "stair": 3, "hood": 9}
	var L: Array = plan.P.duplicate()
	var order := func(q: Array) -> float:      # from the ground up: floors, walls, posts, beams, storey by storey; the roofs, what stands under them up to the slope, the rafters
		if q[7].has("phase"): return 1000.0 * q[7].phase + q[2]
		return {"F": 1.0, "f": 1.0, "W": 2.0, "P": 3.0, "B": 4.0, "S": 5.0, "K": 15.0}.get(Build.FAMILY.get(q[0], ""), 9.0) * (100.0 if q[0] != "rake" and q[0] != "rakeL" else 1000.0) + maxf(0.0, floorf((q[2] + 0.1) / W)) * 1000.0
	L.sort_custom(func(a: Array, b: Array) -> bool: return order.call(a) < order.call(b))
	for q: Array in L:
		var p := put(q)
		if p != null and q[7].has("edge"): walls[Vector3i(q[7].edge.x, q[7].edge.y, q[7].storey)] = p
	for k: Vector3i in plan.push:
		if not walls.has(k): say("!! no wall to push at %s" % k); continue
		var p: Build.Piece = walls[k]
		for i in absi(plan.push[k]):
			var no := Build.push(p.d, signi(plan.push[k]))
			if no != "": say("   not pushed %s: %s" % [k, no])
	for q: Array in plan.hang: hung(q, walls)
	for q: Array in plan.fires: placed("hearth", O + Vector3(q[0], q[1], q[2]), 0.0, null, 0).d.paint = "hearth"
	for p in Build.parts: p.pop = 1.0
	await step(14)
	Build._see_openings(true)
	Hearths.now()      # its bed of stones, and the smoke hole over it in the ridge
	plan.smokes = []
	for p in Build.parts: if p.k == "hearth": for c: Node3D in p.flame.get_children():
		var at := c.global_position - O
		plan.smokes.append([_r(at.x), _r(at.y), _r(at.z)])
	painted()
	if out: furnished()
	say("%s: %d pieces laid in %d ms" % [plan.id, Build.parts.size(), Time.get_ticks_msec() - t0])
	if main.args.has("list"): for p in Build.parts: if p.k.begins_with(str(main.args.list)): say("   %s %.2f %.2f %.2f turned %d, z %.2f to %.2f, x %.2f to %.2f" % [p.k, p.x - O.x, p.y - O.y, p.z - O.z, roundi(rad_to_deg(p.a)), p.K.s[0].z, p.K.s[2].z, -p.K.dx, p.K.dx])

## A prop, a small roof or something hung, on the outer side of a wall.
func hung(q: Array, walls: Dictionary) -> void:
	var w: Build.Piece = walls.get(Vector3i(q[1], q[2], 0 if q[3] < W else 1))
	if w == null:
		say("!! no wall for %s" % [q])
		return
	if Faces._by_for != Build.version:
		Faces._by_for = Build.version
		Faces._by = {}
	var side := Faces.side_of(w, w.at)
	if side == 0.0:
		say("!! no outside for %s" % [q])
		return
	var x: float = q[5] if q.size() > 5 else 0.0
	var g := Snap._ghost(q[0], w.X * Vector3(x, fposmod(q[3], W), 0), wrapf(w.a + (0.0 if side > 0.0 else PI), -PI, PI), 0.0)
	g.v = q[4]
	if q[0] != "hung":
		var no := Faces._look_for_room(g, Build.near(g.x, g.z, 4.4))
		if no != "":
			say("   %s: %s" % [q, no])
			return
	placed(q[0], g.at(), g.a, null, q[4])

# ---------------------------------------------------------------- all that is drawn of it, and in which colour

static var _named := {}

## What each shape is called that is laid by the rules beside a piece (its eaves, its foot).
func _names() -> void:
	_named = {}
	for k: String in Shades._made: _named[Shades._made[k].get_instance_id()] = k.get_basename()
	for k: String in Eaves._mirror: _named[Eaves._mirror[k].get_instance_id()] = k

## Of one piece: [shape, where in the world, how it leans, its box, the slopes it ends under, its posts, whose colour, what draws it].
func all_of(p: Build.Piece) -> Array:
	var o := []
	var own: String = p.d.get("paint", "")
	var no := Vector4(99, 0, 99, 0)
	var cut := Build.to_cut(p.k, p.K.cut)
	var box: Vector4 = p.K.cut.box() if cut and not Joinery.knows(p.k) else Eaves.NO_CUT
	var top: Vector4 = p.K.cut.top if cut else no
	var posts := Vector4(p.deep[0], p.deep[1], p.deep[2], p.deep[3]) if p.k == "floorP" else Vector4(-1, 0, 0, 0)
	var roof: bool = p.K.fam in ["R", "r", "H", "V", "I"]
	if p.k != "hearth": o.append([Bake.plain(p.mesh, _named.get(p.mesh.get_instance_id(), "")) if p.k == "hood" else p.mesh, p.X * Fit.stretch(p.K) if p.out == 0 else p.X.translated_local(Vector3(0, 0, Dress.out(p))), p.lean.own if roof else Vector4.ZERO, box, top, posts, own, p.rid])
	for i in p.more.size():
		if p.K.corner == 3: o.append([Build.shape_of(p.k, p.v), p.X * Fit.other_half(p.K), p.lean.half, box, top, posts, own, p.more[i]])
	if p.crest.is_valid(): o.append([Fit.crest_shape(p.K, p.id, Looks.turf(p.k, p.v), p.bends), p.X * Fit.crest(p.K), Vector4.ZERO, Eaves.NO_CUT, no, Vector4(-1, 0, 0, 0), "crest", p.crest])
	for i in p.trim.size():
		var q: Array = p.lean.more[i]
		var n: String = _named.get(q[0].get_instance_id(), "")
		if n in ["smokeHole", "smokeHat"]:
			o.append([q[0], p.X * (q[1] as Transform3D), q[2], q[3], no, Vector4(-1, 0, 0, 0), "roof", p.trim[i]])
			continue
		var at := (p.X * (q[1] as Transform3D)).origin - O
		var proud: bool = plan.proud.size() > 0 and Vector2(at.x - plan.proud[0], at.z - plan.proud[1]).length() < plan.proud[2] + 0.8
		if n.begins_with("windTop") and not proud: continue
		var g := ("proud" if proud else "board") if n.begins_with("wind") else "rim" if n.begins_with("bayLid") or n.begins_with("baySill") or n.begins_with("bayRoof") or n.begins_with("bayRim") else "timber" if n.begins_with("eave") or n == "wallPost" or n.begins_with("bay") else "foot" if n.begins_with("foot") else "crest" if roof and (absf(q[2].w) == 3.0 or n.begins_with("piece.ridge")) else own
		o.append([Bake.plain(q[0], n) if g == "board" else q[0], p.X * (q[1] as Transform3D), q[2], q[3], no, Vector4(-1, 0, 0, 0), g, p.trim[i]])
	if p.leaf_rid.is_valid(): o.append([Build.shape_of("leaf"), Build._leaf_at(p), Vector4.ZERO, Eaves.NO_CUT, no, Vector4(-1, 0, 0, 0), "leaf", p.leaf_rid])
	return o

## The colour laid over a part of the house. by_piece: with the lighter and darker pieces of the player's own, for one that still stands as pieces; what is made into one shape has its light and dark by where it is (weathered), or a roof showed the square its every piece ends at.
func tint(p: Build.Piece, group: String, by_piece := false) -> Vector3:
	var c: Array = plan.paint.get(group, plan.paint.get({"high": "wall", "leaf": "door", "inner": "timber", "crest": "roof"}.get(group, ""), [1, 1, 1]))
	var t := Vector3(c[0], c[1] * 0.995, c[2] * 0.985)
	if group == "rim": t = Vector3(0.36, 0.30, 0.25)      # the boards over a wall that stands out: of the frame's wood, or they are a white band round the house
	if p.k == "stoneT" and group == p.d.get("paint", ""): t = Vector3(0.70, 0.68, 0.65)      # a wall of stone is older than its house
	return t * (p.tone if by_piece else 1.0)

func painted() -> void:
	_names()
	for p in Build.parts:
		for q: Array in all_of(p):
			var c := tint(p, q[6], true)
			if q[6] == "board": c *= Vector3(1.75, 2.9, 2.0)      # to look at only: what is written has its own colours for it (Bake.plain)
			RenderingServer.instance_geometry_set_shader_parameter(q[7], "tint", Vector4(c.x, c.y, c.z, 1.0))

## What stands within, to look at.
func furnished() -> void:
	for t: Array in plan.things:
		if not Things.has(t[0]):
			say("!! no such shape: " + t[0])
			continue
		_show_in(Data.mesh(t[0], 0), Transform3D((Basis(Vector3.UP, t[4]) * Basis(Vector3.RIGHT, H if t.size() > 6 else 0.0)).scaled(Vector3.ONE * t[5]), Vector3(t[1], t[2], t[3])), Vector3.ONE, Things._kind(t[0]).mat)
	for q: Array in plan.fires:
		var f := Flame.make(0.62)
		f.position = O + Vector3(q[0], q[1] + 0.1, q[2])
		main.add_child(f)
		_shown.append(f)

func _show_in(m: Mesh, X: Transform3D, c: Vector3, mat := "thing") -> void:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = Things.it.mats[mat]
	main.add_child(i)
	i.global_transform = Transform3D(Basis.IDENTITY, O) * X
	i.set_instance_shader_parameter("tint", Vector4(c.x, c.y, c.z, 1.0))
	_shown.append(i)

# ---------------------------------------------------------------- looked at

func pictures(n: String) -> void:
	var far: float = maxf(plan.w, plan.d) * 0.62 + 5.0
	for v: String in str(main.args.get("view", "round")).split(","):
		if v == "round":
			for i in 4:
				var a: float = [0.5, -0.65, PI - 0.5, PI + 0.6][i]
				var top := 2.6
				for r: Dictionary in plan.rooms: top = maxf(top, r.ridge * 0.46)
				if plan.kind == "store4": top = 3.9
				var off := maxf(far, top * 2.9)
				await from("%s_%d" % [n, i], O + Vector3(sin(a) * off, 1.9 if i != 1 else 5.5, cos(a) * off), O + Vector3(0, top, 0))
		elif v == "near":
			await from("%s_near0" % n, O + plan.door + Vector3(3.0, 1.7, 4.4), O + plan.door + Vector3(-0.6, 1.8, 0))
			await from("%s_near1" % n, O + plan.door + Vector3(-4.0, 1.7, 3.4), O + plan.door + Vector3(-1.0, 1.9, 0))
		elif v == "in":
			var i := 0
			for r: Dictionary in plan.rooms:      # each room from two of its corners
				var mid := Vector3((r.x0 + r.x1) / 2.0, 1.0, (r.z0 + r.z1) / 2.0)
				for s: Vector2 in [Vector2(1, 1), Vector2(-1, -1)]:
					await from("%s_in%d" % [n, i], O + mid + Vector3(s.x * ((r.x1 - r.x0) / 2.0 - 0.7), 1.1, s.y * ((r.z1 - r.z0) / 2.0 - 1.1)), O + mid + Vector3(-s.x * 1.5, 0.0, -s.y * 0.8))
					i += 1
		elif v == "gables":      # the point of its gables, from a height
			for i in 4:
				var a := PI / 4.0 + i * H
				await from("%s_gable%d" % [n, i], O + Vector3(sin(a) * (far + 1.0), 8.5, cos(a) * (far + 1.0)), O + Vector3(0, 4.6, 0))
		elif v == "top": await from("%s_top" % n, O + Vector3(0.01, 13.0, 0.0), O)

func from(name_: String, eye: Vector3, to: Vector3) -> void:
	h().visible = false
	if main.cam.global_position.distance_to(eye) > 40.0 or name_.ends_with("_0") or name_.ends_with("near0") or name_.ends_with("in0"):      # what hid him where he was melts slowly
		h().place(eye - Vector3(0, 1.4, 0), 0.0)
		main.cam.look_at_from_position(eye, to)
		await step(25)
	h().place(eye - Vector3(0, 1.4, 0), 0.0)      # what hides him melts away: he is where the eye is
	main.free_eye = true
	main.cam.look_at_from_position(eye, to)
	await step(3)
	h().place(eye - Vector3(0, 1.4, 0), 0.0)
	main.cam.look_at_from_position(eye, to)
	await pic(name_)
	main.free_eye = false

# ---------------------------------------------------------------- made into shapes

const NEAR := 0.045              ## how far a shape seen near may lie from the player's own (the simplifier's measure, bends of the light counted in)
const CLAY := 0.0                ## the same for clay, every triangle of it: with half of them its skin got blotches and the posts in it were nibbled, seen from 3 m
const FAR := 0.6
const FAR_OF := {"daub": 0.15, "crest": 0.25, "smoke": 0.0, "foot": 0.12, "stoneT": 0.15, "logs": 0.6, "window": 0.3, "door": 0.3, "post": 0.35, "postS": 0.35, "beam": 0.35, "rake": 0.45, "rakeL": 0.45}
const FULL := 38.0               ## metres from the house's own middle where the near shape melts into the one for afar, and over how many
const MELT := 5.0
var footed := false               ## whether stones lie along the foot of its walls
var near_: Bake.Heap              ## this house in one, as it is seen near
var whole: Bake.Heap              ## this house in one, as it is seen from afar

static var _cut_of := {}

## The house that stands there in two shapes: near_, as it is seen from near by, every piece as fine as the player's own but for what nobody sees; whole, as it is seen from afar and throws its shadow.
## What is drawn from above for the eye afar (homes_thatch.gd), and which of it is sod.
func _above(_p: Build.Piece, q: Array) -> bool: return q[6] in ["roof", "turf", "crest"] and not _named.get(q[0].get_instance_id(), "").begins_with("smokeH")
func _clay(p: Build.Piece) -> bool: return Opening.like(p) == "daub"
func _sods(p: Build.Piece) -> bool: return Looks.turf(p.k, p.v) or p.k.begins_with("roofT")

func bake() -> void:
	var t0 := Time.get_ticks_msec()
	footed = false
	var of := {}
	whole = Bake.Heap.new()
	near_ = Bake.Heap.new()
	var panes := Bake.Heap.new()
	for p in Build.parts:
		var back := p.X.affine_inverse()
		var groups := {}
		var ground: bool = p.K.fam in ["F", "f"] and p.y < O.y + 0.6
		for q: Array in all_of(p):
			if not groups.has(q[6]): groups[q[6]] = Bake.Heap.new()
			var smoke: bool = _named.get(q[0].get_instance_id(), "").begins_with("smokeH")
			var above := _above(p, q)      # thatch and sod: near by every strand (made simpler it tore, and one saw the dark boards through it), far off drawn from the sheet
			if q[6] != "leaf": Bake.add(groups[q[6]], q, back * (q[1] as Transform3D), 0.0 if above or smoke else CLAY if _clay(p) else NEAR, Vector3.ONE, Bake.LIGHT if p.k in ["wall", "beam", "door", "gable"] or _clay(p) else 0.0, false, false, 1 if _clay(p) else 0)
			var from := whole.v.size()
			Bake.add(whole, q, Transform3D(Basis.IDENTITY, -O) * (q[1] as Transform3D), FAR_OF.get("smoke" if smoke else q[6] if q[6] in ["foot", "crest"] else "daub" if _clay(p) else p.k, FAR), tint(p, q[6]), Bake.LIGHT if _clay(p) else 0.0, above, above and _sods(p), -1 if _clay(p) else 0)
			weathered(whole, from, q[6])
		for g: String in groups:
			var h: Bake.Heap = groups[g]
			if h.i.is_empty(): continue
			var n := Bake.name_of(h) + ("u" if ground or g == "foot" else "")
			if not _cut_of.has(n): _cut_of[n] = Bake.welded(Bake.seen(Bake.bold(h, 0.03), 1.2, ground or g == "foot"))
			h = _cut_of[n]
			footed = footed or g == "foot"
			var from := near_.v.size()
			Bake.laid(near_, h, Transform3D(Basis.IDENTITY, -O) * p.X, tint(p, g))
			of[p.k] = of.get(p.k, 0) + h.i.size() / 3
			weathered(near_, from, g)
			if g == "turf": _sod.append([from, near_.v.size(), p.X.origin.y - O.y])
		if p.K.fam == "W" and p.k not in ["gable", "gableL"] and (p.K.cut == null or p.K.cut.top == Vector4(9, 0, 9, 0) or p.y < O.y + 1.0): _backed(p, whole)      # none in a gable: it came through the hollow of the roof
		if p.k in ["wall", "gable", "gableL", "stoneT"]: _backed(p, panes, true)      # between stones too one saw daylight, for their core is thinned away
	var t1 := Time.get_ticks_msec()
	if main.args.has("count"): say("   %s" % [of])
	var had := near_.i.size() / 3
	_bury(near_)
	if main.args.get("bake", "") != "near" or main.args.has("cull"): near_ = Bake.seen(near_, 0.9, false, 24)      # what one piece hides of another
	Bake.laid(near_, panes, Transform3D.IDENTITY)      # after it: a panel that shows only through slits was taken for hidden, and there was daylight in the smithy's gable
	near_ = Bake.welded(near_)
	var was := whole.i.size() / 3
	whole.u.resize(whole.v.size())
	if main.args.get("bake", "") != "near": whole = Bake.welded(Bake.outside(Bake.bold(whole, 0.12)))
	if not main.args.has("high"): for j in whole.v.size(): whole.v[j].y -= 0.12 * clampf((whole.v[j].y - 1.6) / 0.8, 0.0, 1.0)      # the shape for afar throws the shadow near by as well: where its roof lay higher than the fine one it threw a dark blot on it. All of the roof goes down together, or what lies under it comes through
	say("%s: %d triangles near of %d, %d far of %d; %d ms, %d ms" % [plan.id, near_.i.size() / 3, had, whole.i.size() / 3, was, t1 - t0, Time.get_ticks_msec() - t1])

## Where the shapes say it themselves (Shades.THATCH, DRY): what is straw, and what lies under the little roof of a smoke hole, sooty and dry.
## The weather on it, by where in the house a corner lies and never by which piece it is of: a wall is a little paler here and darker there; on a thatched roof is written how much moss may grow (the colour's alpha; shaders/thing.gdshaderinc, MOSSY), most along its ridge.
func weathered(h: Bake.Heap, from: int, g: String) -> void:
	var sod := Color(Shades.IS.sod)
	if g in ["timber", "wall", "high", "gable"]:
		for q: Array in plan.sods: for j in range(from, h.v.size()):
			var top := plan.sod(q[0], h.v[j].x, h.v[j].z)
			if top > -0.5: h.v[j].y = minf(h.v[j].y, q[1] + top + clampf(remap(top, -0.2, 0.4, -0.14, 0.10), -0.14, 0.10))
	for j in range(from, h.v.size()):
		var v := h.v[j]
		var a := 0.0
		var mark := h.c[j * 4 + 3] if g in ["roof", "crest"] else 0
		if mark == Shades.DRY: continue
		if mark == Shades.THATCH:
			var top := 0.0
			for r: Dictionary in plan.rooms: if v.x > r.x0 - 1.2 and v.x < r.x1 + 1.2 and v.z > r.z0 - 2.2 and v.z < r.z1 + 2.2: top = maxf(top, r.ridge)
			a = plan.moss + 0.42 * (1.0 - smoothstep(0.15, 1.9, top - v.y)) if plan.moss > 0.0 else 0.0
		else:
			var f := 1.0 + 0.16 * _noise.get_noise_3d(v.x * 0.45, v.y * 0.30, v.z * 0.45 + plan.no * 31.0)
			if g == "turf" and (h.u.size() <= j or h.u[j].x < 1.0) and h.n[j].y > 0.0 and (h.c[j * 4 + 1] < 34 or h.c[j * 4 + 1] < 90 and h.c[j * 4 + 1] >= h.c[j * 4] or h.c[j * 4 + 1] < 80 and plan.sods.any(func(q: Array) -> bool: return plan.height(q[0], v.x, v.z, v.x, v.z) > 0.0)):      # a bare spot in the sod is black as a hole where no blades stand round it any more. (Out over the eaves the lighter brown is the log that holds it.)
				h.c[j * 4] = roundi(sod.r8 * 0.94)
				h.c[j * 4 + 1] = roundi(sod.g8 * 0.92)
				h.c[j * 4 + 2] = roundi(sod.b8 * 0.90)
			if g == "turf" and h.c[j * 4] > 150 and h.c[j * 4] > h.c[j * 4 + 1] * 1.25:      # the bark under the sod: brown, in these shades it came out pink
				h.c[j * 4] = 124
				h.c[j * 4 + 1] = 92
				h.c[j * 4 + 2] = 68
			for z in 3: h.c[j * 4 + z] = clampi(roundi(h.c[j * 4 + z] * f), 0, 255)
		h.c[j * 4 + 3] = clampi(roundi(a * 255.0), 0, 255)

## The log at the foot of a piece of sod belongs at the eaves. Where the sod goes on below it, over the wall or a row further up, it lies under that sod and not out through it.
## What hangs together with green is ground, however bare: taken for the log it went down with it, and black holes stood in the sod by the eaves.
var _sod := []
func _bury(h: Bake.Heap) -> void:
	var at := {}
	var logs := PackedInt32Array()
	var ground := _ground(h)
	for q: Array in _sod: for j in range(q[0], q[1]):
		var r := h.c[j * 4]
		var gr := h.c[j * 4 + 1]
		if gr > r:
			var key := Vector2i(floori(h.v[j].x * 2.0), floori(h.v[j].z * 2.0))
			if not at.has(key): at[key] = PackedFloat32Array()
			at[key].append(h.v[j].y)
		elif r < 140 and gr > h.c[j * 4 + 2] and h.v[j].y < q[2] + 0.30 and ground[j] == 0: logs.append(j)      # further up it is earth between the blades
	for j in logs:
		var v := h.v[j]
		var key := Vector2i(floori(v.x * 2.0), floori(v.z * 2.0))
		var under := 0
		for a in range(-1, 2): for b in range(-1, 2): for y: float in at.get(key + Vector2i(a, b), PackedFloat32Array()): if y < v.y - 0.12 and y > v.y - 0.8: under += 1
		if under > 8: h.v[j].y -= 0.30
	_sod.clear()

## Which corners of the sod are of its surface: the parts it is made of, corners in the same place being one, that are green for a fifth or more.
func _ground(h: Bake.Heap) -> PackedByteArray:
	var o := PackedByteArray()
	o.resize(h.v.size())
	var no := {}
	var of := PackedInt32Array()      # the place each corner has,
	of.resize(h.v.size())
	of.fill(-1)
	for q: Array in _sod: for j in range(q[0], q[1]): of[j] = no.get_or_add(Vector3i((h.v[j] * 1000.0).round()), no.size())
	var up := PackedInt32Array(range(no.size()))      # and which places hang together
	for t in range(0, h.i.size(), 3):
		if of[h.i[t]] < 0: continue
		var a := _root(up, of[h.i[t]])
		for e in [1, 2]:
			var b := _root(up, of[h.i[t + e]])
			up[maxi(a, b)] = mini(a, b)
			a = mini(a, b)
	var n := PackedInt32Array()
	n.resize(no.size())
	var green := n.duplicate()
	for j in of.size(): if of[j] >= 0:
		var k := _root(up, of[j])
		n[k] += 1
		if h.c[j * 4 + 1] > h.c[j * 4]: green[k] += 1
	for j in of.size(): if of[j] >= 0:
		var k := _root(up, of[j])
		o[j] = 1 if green[k] * 5 >= n[k] else 0
	return o

static func _root(up: PackedInt32Array, k: int) -> int:
	while up[k] != k: k = up[k]
	return k

static var _noise := _made_noise()
static func _made_noise() -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 1.0
	return n

## Behind every wall as it is seen from afar stands a plain dark one: logs and boards of so few corners no longer meet, and the sky shone through. Within a wall of boards near by as well (near): the day showed between them in slits.
func _backed(p: Build.Piece, to: Bake.Heap, near := false) -> void:
	var c := p.K.cut if p.K.cut != null else Fit.Cut.new()
	var top := Vector4(1, -1, 1, -1) if p.k == "gable" else Vector4(0.5, -0.5, 0.5, -0.5) if p.k == "gableL" else c.top
	var q := p.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0] as PackedByteArray
	var mean := Vector3.ZERO
	for j in range(0, q.size(), 400): mean += Vector3(q[j], q[j + 1], q[j + 2]) / (q.size() / 400.0)
	var by := tint(p, p.d.get("paint", ""))
	mean = Vector3(mean.x * pow(by.x, 0.45), mean.y * pow(by.y, 0.45), mean.z * pow(by.z, 0.45)) * (0.8 if near and p.k == "stoneT" else 0.55 if near else 0.5 if p.k in ["window", "door"] else 0.92)      # far off the boards lie as much as a hand out of their place, and what is behind them shows in broad stripes: it is as light as they are; an opening stays dark
	var h := Bake.Heap.new()
	var u := 1.0 if near else 1.02
	var y0 := 0.0 if near else -0.05
	var y1 := W - 0.02 if near else W + 0.16
	var x0 := maxf(-u, c.x0)
	var x1 := minf(u, c.x1)
	var face := PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])
	for l: Vector2 in [Vector2(top.x, top.y), Vector2(top.z, top.w)]: face = _under(face, l.x + (-0.03 if near else 0.10), l.y)      # cut by the slope as the wall is. Only its corners were let down, never lower than the wall's foot: where the slope meets the foot short of the corner it stood half a metre out through the thatch, a dark slit by the gable
	if face.size() < 3: return
	for z: float in ([0.003, -0.003] if near else [0.001, -0.001]):
		var at := h.v.size()
		for e in face:
			h.v.append(Vector3(e.x, e.y, z))
			h.n.append(Vector3(0, 0, signf(z)))
			h.c.append_array([clampi(int(mean.x), 0, 255), clampi(int(mean.y), 0, 255), clampi(int(mean.z), 0, 255), 0])
		for e in range(1, face.size() - 1): h.i.append_array([at, at + e + 1, at + e] if z > 0.0 else [at, at + e, at + e + 1])
	var X := Transform3D(Basis.IDENTITY, -O) * p.X
	if p.out != 0: X = X.translated_local(Vector3(0, 0, Dress.out(p)))
	var from := to.v.size()
	for j in h.v.size():
		to.v.append(X * h.v[j])
		to.n.append(X.basis * h.n[j])
	to.c.append_array(h.c)
	for t in h.i: to.i.append(from + t)

## What of a flat shape lies under a line: y = a + b * x.
static func _under(P: PackedVector2Array, a: float, b: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in P.size():
		var p := P[i]
		var q := P[(i + 1) % P.size()]
		var h := a + b * p.x - p.y
		var k := a + b * q.x - q.y
		if h >= 0.0: o.append(p)
		if (h >= 0.0) != (k >= 0.0): o.append(p.lerp(q, h / (h - k)))
	return o

## The same house in its own shape instead of the pieces, to look at. far: in the one for afar.
func shown(far := false) -> void:
	Build.clear()
	if far:
		for m: Node in _shown: m.queue_free()
		_shown = []
	_show_in(Bake.mesh(whole if far else near_), Transform3D.IDENTITY, Vector3.ONE, "home")

var _shown := []

# ---------------------------------------------------------------- written

const TO := "res://../assets/models/"
var kit := {}                     ## what is written of every house (tools/world/buildings.py, of_kit)
var list := {}                    ## the shapes' own list (assets/models/shapes/new.json)
var straw := {}                   ## where each house has thatch: the middle of every piece of it

func _save(m: ArrayMesh, n: String) -> void:
	ResourceSaver.save(m, "%sshapes/%s.res" % [ProjectSettings.globalize_path(TO), n], ResourceSaver.FLAG_COMPRESS)

static func _r(x: float, by := 0.001) -> float: return snappedf(x, by)

static func box_of(m: Mesh) -> Array:
	var b := m.get_aabb()
	return [[_r(b.position.x), _r(-b.end.z), _r(b.position.y)], [_r(b.end.x), _r(-b.position.z), _r(b.end.y)]]

## The leaf of a door, its hinge in 0, 0, shut along x: in every house the same one, in the house's own colour.
func leaf() -> void:
	var n := "home_leaf"
	if list.has(n): return
	var h := Bake.Heap.new()
	var no := Vector4(99, 0, 99, 0)
	Bake.add(h, [Build.shape_of("leaf"), null, Vector4.ZERO, Eaves.NO_CUT, no, Vector4(-1, 0, 0, 0)], Transform3D.IDENTITY, NEAR)
	var m := Bake.mesh(Bake.welded(h))
	_save(m, n + ".0")
	list[n] = {"box": box_of(m), "mat": "thing", "n": 1, "kind": {"full": FULL, "end": FULL, "melt": MELT, "melt_end": MELT, "cls": 0, "shade": false, "cast": true, "far_name": ""}}

## Where a window is open: its middle over the wall's foot and its size, felt for with lines through the shape.
static var _holes := {}
func hole(p: Build.Piece) -> Rect2:
	var key := "%s%d" % [p.k, p.v]
	if not _holes.has(key):
		var F := PackedVector3Array()
		var h := Bake.coarse(p.mesh, NEAR)
		for t in h.i: F.append(h.v[t])
		var T := TriangleMesh.new()
		T.create_from_faces(F)
		var r := Rect2()
		for i in range(-9, 10):
			for j in range(9, 22):
				var at := Vector2(i * 0.05, j * 0.1)
				if T.intersect_ray(Vector3(at.x, at.y, 2.0), Vector3(0, 0, -1)).is_empty() and T.intersect_ray(Vector3(at.x, at.y, -2.0), Vector3(0, 0, 1)).is_empty(): r = Rect2(at, Vector2.ZERO) if r == Rect2() else r.expand(at)
		_holes[key] = r.grow_individual(0.05, 0.1, 0.05, 0.1)
	return _holes[key]

func write(rows := false) -> void:
	var name_ := "homes_" + plan.id
	var b := AABB()
	if rows:
		if not _was: _was = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/home_buildings.json"))
		var had: Array = _was[name_].reach
		footed = _was[name_].foot
		b = AABB(Vector3(had[0], 0.0, had[1]), Vector3(had[2] - had[0], had[4], had[3] - had[1]))
	else:
		var far := Bake.mesh(whole)
		b = far.get_aabb()
		if not _was: _was = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/home_buildings.json"))
		var had: Array = _was.get(name_, {}).get("reach", [])
		if had and maxf(maxf(absf(had[0] - b.position.x), absf(had[1] - b.position.z)), maxf(absf(had[2] - b.end.x), absf(had[3] - b.end.z))) < 0.35 and absf(had[4] - b.size.y - minf(b.position.y, 0.0)) < 0.7: b = AABB(Vector3(had[0], 0.0, had[1]), Vector3(had[2] - had[0], had[4], had[3] - had[1]))      # drawn finer it reaches a hand's breadth farther; the house has not moved, and no village is laid anew for it
		_save(far, name_ + ".1")
		_save(Bake.mesh(near_), name_ + ".0")
		list[name_] = {"box": box_of(far), "mat": "home", "n": 2, "kind": {"full": FULL, "melt": MELT, "end": 620.0, "melt_end": 0.0, "cls": 3, "shade": true, "cast": true, "far_name": name_}}
		leaf()
	var o := {"id": plan.id_of(), "what": plan.craft_of(), "kind": plan.kind, "rank": plan.rank, "south": plan.south, "size": [plan.w, plan.d], "floor": plan.base, "shapes": [name_], "reach": [_r(b.position.x, 0.01), _r(b.position.z, 0.01), _r(b.end.x, 0.01), _r(b.end.z, 0.01), _r(b.end.y, 0.01)]}
	for k in ["doors", "walls", "solids", "slabs", "lit", "panes", "seats"]: o[k] = []
	straw[name_] = []
	for p in Build.parts:
		if p.k.begins_with("roof") and not p.k.begins_with("roofT"):      # what of it burns in a raid (raid_fire.gd): the middle of each piece of thatch
			var m := Transform3D(Basis.IDENTITY, -O) * p.X * Vector3(0, 0.8 if p.k.begins_with("roofL") else 1.3, 0)
			straw[name_].append([_r(m.x, 0.01), _r(m.y, 0.01), _r(m.z, 0.01)])
		var X := Transform3D(Basis.IDENTITY, -O) * p.X
		if p.out != 0: X = X.translated_local(Vector3(0, 0, Dress.out(p)))
		var at := X.origin
		if p.K.fam == "W":
			for w: Array in p.K.w:
				for z: float in ([w[5]] if w[5] == w[6] else [w[5], w[6]]):      # one that stands on the ground goes on into it; what lies over a door or a window does not, or it bars the way at the height of his chest
					var x0: float = maxf(w[0], p.K.cut.x0) if p.K.cut else w[0]
					var x1: float = minf(w[1], p.K.cut.x1) if p.K.cut else w[1]
					if x1 <= x0: continue
					var a := X * Vector3(x0, 0, z)
					var c := X * Vector3(x1, 0, z)
					o.walls.append([_r(a.x), _r(a.z), _r(c.x), _r(c.z), w[4], _r(at.y + w[3]), _r(at.y + w[2] - (1.0 if at.y < 1.0 and w[2] < 0.5 else 0.0))])
			if p.k == "door":
				var f := Transform3D(Basis.IDENTITY, -O) * Build._leaf_at(p)
				o.doors.append({"at": [_r(at.x), _r(at.y), _r(at.z)], "yaw": _r(p.a), "leaf": "home_leaf", "hinge": [_r(f.origin.x), _r(f.origin.y), _r(f.origin.z)], "tint": [_r(tint(p, "leaf").x), _r(tint(p, "leaf").y), _r(tint(p, "leaf").z)], "main": Vector2(at.x - plan.door.x, at.z - plan.door.z).length() < 0.3 and at.y < 1.0})
			elif p.k == "window":
				var r := hole(p)
				var c := X * Vector3(r.get_center().x, r.get_center().y, 0)
				o.lit.append({"x": _r(c.x), "y": _r(c.y), "z": _r(c.z), "a": _r(p.a), "w": _r(r.size.x), "h": _r(r.size.y)})
				o.panes.append({"at": [_r(c.x), _r(c.y), _r(c.z)], "yaw": _r(p.a)})
		elif p.K.fam == "P" and at.y < 1.0: o.solids.append([_r(at.x), _r(at.z), 0.16, _r(at.y + W)])
	o.doors.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.main and not y.main)
	for d: Dictionary in o.doors: d.erase("main")
	for q: Array in plan.bars: o.walls.append([_r(q[0]), _r(q[1]), _r(q[2]), _r(q[3]), q[4], _r(q[5]), _r(maxf(plan.base - 0.3, q[5] - 1.85))])      # a shelf: as high as a screen it was taken for one, and the hand's breadth to the gable beside it for a doorway, through which all went out through the wall (net.gd, _gaps)
	for q: Array in plan.solids + plan.solids_out: o.solids.append([_r(q[0]), _r(q[1]), q[2], _r(q[3])])
	o.covers = plan.covers
	_floors(o)
	for q: Dictionary in plan.slabs: o.slabs.append(q)
	o.free = _free(o)
	o.foot = footed
	o.rooms = []
	for r: Dictionary in plan.rooms: o.rooms.append({"x0": _r(r.x0), "x1": _r(r.x1), "z0": _r(r.z0), "z1": _r(r.z1), "y": r.y, "eave": _r(r.eave), "ridge": _r(r.ridge), "along": r.along})
	o.roofs = o.rooms.map(func(r: Dictionary) -> Array: return [_r((r.x0 + r.x1) / 2.0), _r((r.z0 + r.z1) / 2.0), _r(r.x1 - r.x0 + 1.2), _r(r.z1 - r.z0 + 1.2), 0.0])
	o.things = plan.things
	o.fires = plan.fires.map(func(q: Array) -> Dictionary: return {"at": [q[0], _r(q[1]), q[2]], "size": 0.62, "high": 0.34})
	o.shafts = plan.shafts
	o.smokes = plan.smokes
	o.lamps = plan.lamps.map(func(q: Array) -> Dictionary: return {"at": q})
	o.beds = plan.beds.map(func(q: Array) -> Dictionary: return {"at": [_r(q[0]), _r(q[1]), _r(q[2])], "yaw": _r(q[3])})
	kit[name_] = o

## Where a thing may lean or stand against the house from outside, for the yards (tools/world/yards.py): [x0, z0, x1, z1, which way it looks, how high it is free over the floor].
## Under a window that is its sill, under eaves 0.45 m less than the wall. A door leaves out its own two metres, what leans on a wall those it stands in.
func _free(o: Dictionary) -> Array:
	var under := func(x: float, z: float) -> bool: return o.slabs.any(func(q: Dictionary) -> bool: return q.y < 1.0 and x > q.x0 - 0.05 and x < q.x1 + 0.05 and z > q.z0 - 0.05 and z < q.z1 + 0.05)
	var runs := {}
	for p in Build.parts:
		if p.K.fam != "W" or p.y > O.y + 1.0 or p.k == "door" or p.k.begins_with("gable"): continue
		var X := Transform3D(Basis.IDENTITY, -O) * p.X
		if p.out != 0: X = X.translated_local(Vector3(0, 0, Dress.out(p)))
		var c: Fit.Cut = p.K.cut if p.K.cut != null else Fit.Cut.new()
		var x0 := maxf(-1.0, c.x0)
		var x1 := minf(1.0, c.x1)
		var mid := (x0 + x1) / 2.0
		for side: float in [1.0, -1.0]:
			var on := X * Vector3(mid, 0, 0.7 * side)
			var in_ := X * Vector3(mid, 0, -0.7 * side)
			if under.call(on.x, on.z) or not under.call(in_.x, in_.z): continue
			var at := X * Vector3(mid, 0, 0)
			if plan.hang.any(func(q: Array) -> bool: return q[0] == "prop" and Vector2(q[1] - at.x, q[2] - at.z).length() < 1.0): continue
			var high := minf(W, minf(c.top.x + c.top.y * mid, c.top.z + c.top.w * mid)) - 0.45
			if p.k == "window": high = hole(p).position.y - 0.1
			var a := X * Vector3(x0 if side > 0.0 else x1, 0, 0.12 * side)
			var b := X * Vector3(x1 if side > 0.0 else x0, 0, 0.12 * side)
			var yaw := _r(wrapf(p.a + (0.0 if side > 0.0 else PI), -PI + 0.01, PI + 0.01))
			var way := (b - a).normalized()
			var key := "%.2f %.1f %.2f" % [yaw, a.x * sin(yaw) + a.z * cos(yaw), high]
			if not runs.has(key): runs[key] = []
			runs[key].append([a.x * way.x + a.z * way.z, a, b, yaw, high])
	var L := []
	for key: String in runs:
		var R: Array = runs[key]
		R.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		var from: Vector3 = R[0][1]
		var to: Vector3 = R[0][2]
		for i in R.size():
			if i and to.distance_to(R[i][1]) > 0.1:
				L.append([_r(from.x, 0.01), _r(from.z, 0.01), _r(to.x, 0.01), _r(to.z, 0.01), R[0][3], _r(R[0][4], 0.01)])
				from = R[i][1]
			to = R[i][2]
		L.append([_r(from.x, 0.01), _r(from.z, 0.01), _r(to.x, 0.01), _r(to.z, 0.01), R[0][3], _r(R[0][4], 0.01)])
	return L

## What one stands on: the floors, those that lie in a row as one.
func _floors(o: Dictionary) -> void:
	var by := {}
	for p in Build.parts:
		if p.K.fam != "F" and p.K.fam != "f": continue
		var x := p.at.x - O.x
		var z := p.at.z - O.z
		var c: Fit.Cut = p.K.cut
		var r := [x - 1.0, x + 1.0, z - 1.0, z + 1.0]
		if c != null: r = [x + maxf(-1.0, c.x0), x + minf(1.0, c.x1), z + maxf(-1.0, c.z0), z + minf(1.0, c.z1)]
		var key := "%.2f %.2f %.2f" % [p.y - O.y, r[2], r[3]]
		if not by.has(key): by[key] = []
		by[key].append(r)
	for key: String in by:
		var L: Array = by[key]
		L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var y := float(key.get_slice(" ", 0))
		var at: Array = L[0].duplicate()
		for r: Array in L.slice(1) + [[1e9, 1e9, 0, 0]]:
			if r[0] < at[1] + 0.05: at[1] = r[1]
			else:
				o.slabs.append({"x0": _r(at[0]), "x1": _r(at[1]), "z0": _r(at[2]), "z1": _r(at[3]), "y": _r(y)})
				at = r.duplicate()

## All of it into assets/models; what no house uses any more is taken away if all were made.
## Several bakers side by side (tools/world/homes.sh): first bake=sheets, one run that draws every roof from above; then each its own houses, only=a,b part=1, no card needed; then bake=join, which makes their lists one.
func parted() -> void:
	if Bake.Thatch.images.size() != load("res://shapes/thatch_sheets.res").get_meta("names").size(): want(false, "every roof has its sheet already (bake=sheets first)")
	var o := FileAccess.open("%s/part_%s.json" % [out, main.args.part], FileAccess.WRITE)
	o.store_string(JSON.stringify({"kit": kit, "list": list, "straw": straw}, "", false, true))

func joined() -> void:
	for n in DirAccess.get_files_at(out):
		if not n.begins_with("part_"): continue
		var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out + "/" + n))
		kit.merge(q.kit)
		list.merge(q.list)
		straw.merge(q.straw)
	var in_order := {}
	for q: Array in LIST: if kit.has("homes_" + q[0]): in_order["homes_" + q[0]] = kit["homes_" + q[0]]
	kit = in_order
	var lack := LIST.map(func(q: Array) -> String: return q[0]).filter(func(n: String) -> bool: return not kit.has("homes_" + n))
	if want(lack.is_empty(), "all %d houses are baked%s" % [LIST.size(), "" if lack.is_empty() else ", but not " + ", ".join(lack)]): written(true)

func _sheets() -> void:
	var t := Bake.Thatch.all()
	for to: String in [ProjectSettings.globalize_path(TO) + "shapes/thatch_sheets.res", ProjectSettings.globalize_path("res://shapes/thatch_sheets.res")]: ResourceSaver.save(t, to, ResourceSaver.FLAG_COMPRESS)
	say("%d sheets" % Bake.Thatch.images.size())

func written(whole_list: bool) -> void:
	var f := ProjectSettings.globalize_path(TO)
	var had := {}
	if FileAccess.file_exists(f + "home_buildings.json"): had = JSON.parse_string(FileAccess.get_file_as_string(f + "home_buildings.json"))
	var before := {}
	if FileAccess.file_exists(f + "home_shapes.json"): before = JSON.parse_string(FileAccess.get_file_as_string(f + "home_shapes.json"))
	if whole_list: had = {}
	else: list.merge(before)
	for n: String in straw: if list.has(n): list[n].straw = straw[n]
	had.merge(kit, true)
	var o := FileAccess.open(f + "home_buildings.json", FileAccess.WRITE)
	var lines := []
	for n: String in had: lines.append(JSON.stringify(n) + ": " + JSON.stringify(had[n], "", false))
	o.store_string("{\n" + ",\n".join(lines) + "\n}\n")
	o.close()
	var used := {"home_leaf": true}
	for n: String in had: used[n] = true
	o = FileAccess.open(f + "home_shapes.json", FileAccess.WRITE)      # tools/world/homes.py puts them among the others (new.json)
	var keep := {}
	for n: String in list: if used.has(n): keep[n] = list[n]
	o.store_string(JSON.stringify(keep, "", false))
	o.close()
	if Bake.Thatch.images and main.args.bake != "join": _sheets()
	say("written: %d houses, %d shapes, %d sheets" % [kit.size(), keep.size(), Bake.Thatch.images.size()])
