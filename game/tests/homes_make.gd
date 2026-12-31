extends Bot
## Lays the villages' houses out of their plans (homes_plan.gd, homes_kinds.gd) on the building ground, as the player lays his own, and looks at them; with write=1 it writes them out for the worlds (docs/state/world.md, "The villages' houses").
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=280 sh tools/run.sh ground=build bot=homes_make out=C:/folder most=260 [only=long1,house1] [view=round,in,near]
const Kinds := preload("res://tests/homes_kinds.gd")
const Bake := preload("res://tests/homes_bake.gd")
const LIST := [["long1", "weaver", 2, 1], ["house1", "fisher", 1, 1]]
const H := PI / 2.0
const W := 2.8
var O := Vector3.ZERO
var plan: Kinds

func play() -> void:
	main.building(false)
	main.hud.visible = false
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	var only := str(main.args.get("only", ""))
	for q: Array in LIST:
		if only and not q[0] in only.split(","): continue
		plan = Kinds.new()
		if not plan.make(q[0], q[1], q[2], q[3]):
			say("!! no such house: " + q[0])
			continue
		plan.id = q[0]
		await lay()
		if main.args.has("bake"):
			bake()
			if main.args.bake == "write": write()
			elif main.args.bake != "none": shown(main.args.bake == "far")
			await step(4)
		if out and main.args.get("view", "") != "none": await pictures(q[0])
		for m: Node in _shown: m.queue_free()
		_shown = []
	if main.args.get("bake", "") == "write": written(only == "")

# ---------------------------------------------------------------- laid

func put(q: Array) -> Build.Piece:
	var k: String = q[0]
	var at := O + Vector3(q[1], q[2], q[3])
	var K: Build.Kind = Build.KIND[k]
	var c := Fit.at(K, at, q[4], Build.near(at.x, at.z, 3.2))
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
	var p := Build.place(k, at.x, at.y, at.z, q[4], 0, c, q[5])
	if p == null: say("!! nothing holds %s at %.1f %.1f %.1f" % [k, q[1], q[2], q[3]])
	else: p.d.paint = q[6]
	return p

func lay() -> void:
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
	for p in Build.parts: p.pop = 1.0
	await step(14)
	painted()
	if out: furnished()
	say("%s: %d pieces laid in %d ms" % [plan.id, Build.parts.size(), Time.get_ticks_msec() - t0])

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
	if Build.place(q[0], g.x, g.y, g.z, g.a, 0, null, q[4]) == null: say("!! it does not hang: %s" % [q])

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
	o.append([Bake.plain(p.mesh) if p.k == "hood" and p.v != 0 else p.mesh, p.X * Fit.stretch(p.K) if p.out == 0 else p.X.translated_local(Vector3(0, 0, Dress.out(p))), p.lean.own if roof else Vector4.ZERO, box, top, posts, own, p.rid])
	for i in p.more.size():
		if p.K.corner == 3: o.append([Build.shape_of(p.k, p.v), p.X * Fit.other_half(p.K), p.lean.half, box, top, posts, own, p.more[i]])
	if p.crest.is_valid(): o.append([Fit.crest_shape(p.K, p.id), p.X * Fit.crest(p.K), Vector4.ZERO, Eaves.NO_CUT, no, Vector4(-1, 0, 0, 0), "crest" if plan.paint.has("crest") else own, p.crest])
	for i in p.trim.size():
		var q: Array = p.lean.more[i]
		var n: String = _named.get(q[0].get_instance_id(), "")
		var at := (p.X * (q[1] as Transform3D)).origin - O
		var proud: bool = plan.proud.size() > 0 and Vector2(at.x - plan.proud[0], at.z - plan.proud[1]).length() < plan.proud[2] + 0.8
		if n.begins_with("windTop") and not proud: continue
		var g := ("proud" if proud else "board") if n.begins_with("wind") else "timber" if n.begins_with("eave") or n == "wallPost" or n.begins_with("bayHead") or n.begins_with("bayKnee") else "foot" if n.begins_with("foot") else "crest" if roof and absf(q[2].w) == 3.0 and plan.paint.has("crest") else own
		o.append([Bake.plain(q[0]) if g == "board" else q[0], p.X * (q[1] as Transform3D), q[2], q[3], no, Vector4(-1, 0, 0, 0), g, p.trim[i]])
	if p.leaf_rid.is_valid(): o.append([Build.shape_of("leaf"), Build._leaf_at(p), Vector4.ZERO, Eaves.NO_CUT, no, Vector4(-1, 0, 0, 0), "leaf", p.leaf_rid])
	return o

func tint(p: Build.Piece, group: String) -> Vector3:
	var c: Array = plan.paint.get(group, plan.paint.get({"high": "wall", "leaf": "door", "inner": "timber"}.get(group, ""), [1, 1, 1]))
	var f := Vector3(c[0], c[1] * 0.995, c[2] * 0.985) * p.tone
	if group == "roof" and plan.paint.has("patch"):      # an old roof: no two sheaves of an age, some laid anew, some with moss on them
		var u := fposmod(sin((p.at.x - O.x) * 12.99 + (p.at.z - O.z) * 78.23 + p.y * 3.1 + plan.no) * 43758.5, 1.0)
		var q: Array = plan.paint.patch if u < 0.10 else plan.paint.moss if u > 0.84 else [1, 1, 1]
		f *= Vector3(q[0], q[1], q[2]) * (0.90 + 0.20 * fposmod(u * 17.0, 1.0))
	return f

func painted() -> void:
	_names()
	for p in Build.parts:
		for q: Array in all_of(p):
			var c := tint(p, q[6])
			if q[6] == "board": c *= Vector3(1.20, 1.75, 1.65)      # to look at only: what is written has its own colours for it (Bake.plain)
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
				await from("%s_%d" % [n, i], O + Vector3(sin(a) * far, 1.9 if i != 1 else 5.5, cos(a) * far), O + Vector3(0, 2.6, 0))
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
		elif v == "top": await from("%s_top" % n, O + Vector3(0.01, 13.0, 0.0), O)

func from(name_: String, eye: Vector3, to: Vector3) -> void:
	h().visible = false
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
const NEAR_OF := {"logs": 0.08}
const FAR := 1.3
const FAR_OF := {"roof": 2.3, "logs": 0.6, "window": 0.4, "door": 0.9, "post": 0.35, "postS": 0.35, "beam": 0.35, "rake": 0.45, "rakeL": 0.45}
const FULL := 38.0               ## metres from the house's own middle where its pieces melt into the one shape for afar, and over how many
const MELT := 5.0
const LATER := 0.5               ## the pieces go a little after the whole has come: their middle is known to a quarter of a metre only, and the sky shone through in dots
var forms := {}                   ## name -> ArrayMesh, of all houses
var rows := []                    ## of this house: [name, where, tint]
var footed := false               ## whether stones lie along the foot of its walls
var whole: Bake.Heap              ## this house in one, as it is seen from afar

static var _cut_of := {}

## The house that stands there as rows of shapes: one for every part of a piece that has a colour of its own.
func bake() -> void:
	var t0 := Time.get_ticks_msec()
	rows = []
	footed = false
	whole = Bake.Heap.new()
	var tris := 0
	for p in Build.parts:
		var back := p.X.affine_inverse()
		var groups := {}
		var ground: bool = p.K.fam in ["F", "f"] and p.y < O.y + 0.6
		for q: Array in all_of(p):
			if not groups.has(q[6]): groups[q[6]] = Bake.Heap.new()
			if q[6] != "leaf": Bake.add(groups[q[6]], q, back * (q[1] as Transform3D), NEAR_OF.get(p.k, NEAR))
			Bake.add(whole, q, Transform3D(Basis.IDENTITY, -O) * (q[1] as Transform3D), 0.6 if q[6] == "foot" else FAR_OF.get(p.k, FAR), tint(p, q[6]))
		for g: String in groups:
			var h: Bake.Heap = groups[g]
			if h.i.is_empty(): continue
			var n := Bake.name_of(h) + ("u" if ground or g == "foot" else "")
			if not _cut_of.has(n): _cut_of[n] = Bake.welded(Bake.seen(Bake.bold(h, 0.03), 1.2, ground or g == "foot"))
			h = _cut_of[n]
			if h.i.is_empty(): continue
			footed = footed or g == "foot"
			n = "home_" + Bake.name_of(h)
			if not forms.has(n): forms[n] = Bake.mesh(h)
			tris += h.i.size() / 3
			rows.append([n, Transform3D(Basis.IDENTITY, -O) * p.X, tint(p, g)])
		if p.K.fam == "W": _backed(p)
	var t1 := Time.get_ticks_msec()
	var was := whole.i.size() / 3
	whole = Bake.welded(Bake.outside(Bake.bold(whole, 0.12)))
	say("%s: %d rows, %d triangles near; far %d of %d; all shapes till now %d; %d ms, %d ms" % [plan.id, rows.size(), tris, whole.i.size() / 3, was, forms.size(), t1 - t0, Time.get_ticks_msec() - t1])

## Behind every wall as it is seen from afar stands a plain dark one: logs and boards of so few corners no longer meet, and the sky shone through.
func _backed(p: Build.Piece) -> void:
	var c := p.K.cut if p.K.cut != null else Fit.Cut.new()
	var q := p.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0] as PackedByteArray
	var mean := Vector3.ZERO
	for j in range(0, q.size(), 400): mean += Vector3(q[j], q[j + 1], q[j + 2]) / (q.size() / 400.0)
	mean = mean * tint(p, p.d.get("paint", "")) * 0.42
	var h := Bake.Heap.new()
	for z: float in [0.012, -0.012]:
		var at := h.v.size()
		for e: Vector2 in [Vector2(-1.02, -0.05), Vector2(1.02, -0.05), Vector2(1.02, W + 0.16), Vector2(-1.02, W + 0.16)]:
			var x := clampf(e.x, c.x0, c.x1)
			h.v.append(Vector3(x, minf(e.y, minf(c.top.x + c.top.y * x, c.top.z + c.top.w * x) + 0.10), z))
			h.n.append(Vector3(0, 0, signf(z)))
			h.c.append_array([clampi(int(mean.x), 0, 255), clampi(int(mean.y), 0, 255), clampi(int(mean.z), 0, 255), 0])
		h.i.append_array([at, at + 2, at + 1, at, at + 3, at + 2] if z > 0.0 else [at, at + 1, at + 2, at, at + 2, at + 3])
	var X := Transform3D(Basis.IDENTITY, -O) * p.X
	if p.out != 0: X = X.translated_local(Vector3(0, 0, Dress.out(p)))
	var from := whole.v.size()
	for j in h.v.size():
		whole.v.append(X * h.v[j])
		whole.n.append(X.basis * h.n[j])
	whole.c.append_array(h.c)
	for t in h.i: whole.i.append(from + t)

## The same house in its own shapes instead of the pieces, to look at. far: in the one for afar.
func shown(far := false) -> void:
	Build.clear()
	if far:
		for m: Node in _shown: m.queue_free()
		_shown = []
		_show_in(Bake.mesh(whole), Transform3D.IDENTITY, Vector3.ONE)
	else: for q: Array in rows: _show_in(forms[q[0]], q[1], q[2])

var _shown := []

# ---------------------------------------------------------------- written

const TO := "res://../assets/models/"
var kit := {}                     ## what is written of every house (tools/world/buildings.py, of_kit)
var list := {}                    ## the shapes' own list (assets/models/shapes/new.json)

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
	list[n] = {"box": box_of(m), "mat": "thing", "n": 1, "kind": {"full": FULL, "end": FULL + LATER, "melt": MELT, "melt_end": MELT, "cls": 0, "shade": false, "cast": true, "far_name": ""}}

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

## How far its heart lies from a row, in the row's own axes, in one number under nought (Things.heart_of reads it): quarters of a metre, seven bits aside and along, six up.
static func heart(X: Transform3D, at: Vector3) -> float:
	var q := X.affine_inverse() * at
	return -1.0 - float(clampi(roundi((q.x + 16.0) * 4.0), 0, 127) + 128 * clampi(roundi((q.z + 16.0) * 4.0), 0, 127) + 16384 * clampi(roundi((q.y + 10.0) * 4.0), 0, 63))

func write() -> void:
	var name_ := "homes_" + plan.id
	var far := Bake.mesh(whole)
	var b := far.get_aabb()
	_save(far, name_ + ".1")
	var none := Bake.Heap.new()      # near, nothing of its own is drawn: the pieces are. But all measure from its middle, so its box is the same
	for v: Vector3 in [b.position, b.end, b.position]:
		none.v.append(v)
		none.n.append(Vector3.UP)
		none.c.append_array([128, 128, 128, 0])
		none.i.append(none.i.size())
	_save(Bake.mesh(none), name_ + ".0")
	list[name_] = {"box": box_of(far), "mat": "thing", "n": 2, "kind": {"full": FULL, "melt": MELT, "end": 620.0, "melt_end": 0.0, "cls": 3, "shade": true, "cast": true, "far_name": name_}}
	for n: String in forms:
		if list.has(n): continue
		_save(forms[n], n + ".0")
		list[n] = {"box": box_of(forms[n]), "mat": "thing", "n": 1, "kind": {"full": FULL, "end": FULL + LATER, "melt": MELT, "melt_end": MELT, "cls": 0, "shade": false, "cast": false, "far_name": ""}}
	leaf()
	var mid := b.get_center()
	var o := {"id": plan.id_of(), "what": plan.craft_of(), "kind": plan.kind, "rank": plan.rank, "south": plan.south, "size": [plan.w, plan.d], "floor": plan.base, "shapes": [name_], "reach": [_r(b.position.x, 0.01), _r(b.position.z, 0.01), _r(b.end.x, 0.01), _r(b.end.z, 0.01), _r(b.end.y, 0.01)]}
	var names := []
	var L := []
	for q: Array in rows:
		if not names.has(q[0]): names.append(q[0])
		var X: Transform3D = q[1]
		L.append([names.find(q[0]), _r(X.origin.x), _r(X.origin.y), _r(X.origin.z), _r(atan2(X.basis.z.x, X.basis.z.z), 0.0001), _r(q[2].x), _r(q[2].y), _r(q[2].z), int(heart(X, mid))])
	o.parts = {"names": names, "rows": L}
	for k in ["doors", "walls", "solids", "slabs", "lit", "panes", "seats"]: o[k] = []
	for p in Build.parts:
		var X := Transform3D(Basis.IDENTITY, -O) * p.X
		if p.out != 0: X = X.translated_local(Vector3(0, 0, Dress.out(p)))
		var at := X.origin
		if p.K.fam == "W":
			for w: Array in p.K.w:
				for z: float in ([w[5]] if w[5] == w[6] else [w[5], w[6]]):
					var x0: float = maxf(w[0], p.K.cut.x0) if p.K.cut else w[0]
					var x1: float = minf(w[1], p.K.cut.x1) if p.K.cut else w[1]
					if x1 <= x0: continue
					var a := X * Vector3(x0, 0, z)
					var c := X * Vector3(x1, 0, z)
					o.walls.append([_r(a.x), _r(a.z), _r(c.x), _r(c.z), w[4], _r(at.y + w[3]), _r(at.y + w[2] - (1.0 if at.y < 1.0 else 0.0))])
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
	for q: Array in plan.bars: o.walls.append([_r(q[0]), _r(q[1]), _r(q[2]), _r(q[3]), q[4], _r(q[5]), _r(plan.base - 0.3)])
	for q: Array in plan.solids: o.solids.append([_r(q[0]), _r(q[1]), q[2], _r(q[3])])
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
func written(whole_list: bool) -> void:
	var f := ProjectSettings.globalize_path(TO)
	var had := {}
	if FileAccess.file_exists(f + "home_buildings.json"): had = JSON.parse_string(FileAccess.get_file_as_string(f + "home_buildings.json"))
	if whole_list: had = {}
	had.merge(kit, true)
	var o := FileAccess.open(f + "home_buildings.json", FileAccess.WRITE)
	var lines := []
	for n: String in had: lines.append(JSON.stringify(n) + ": " + JSON.stringify(had[n], "", false))
	o.store_string("{\n" + ",\n".join(lines) + "\n}\n")
	o.close()
	var used := {"home_leaf": true}
	for n: String in had:
		used[n] = true
		for q: String in had[n].parts.names: used[q] = true
	o = FileAccess.open(f + "home_shapes.json", FileAccess.WRITE)      # tools/world/homes.py puts them among the others (new.json)
	var keep := {}
	for n: String in list: if used.has(n): keep[n] = list[n]
	o.store_string(JSON.stringify(keep, "", false))
	o.close()
	say("written: %d houses, %d shapes" % [kit.size(), keep.size()])
