class_name Glow
## A faint rim of light round what he can use when he stands by it (Robin, 2026-12-28: "a faint glow around the edges of interactable objects when next to them, like
## berries, work bench"): brighter round the one E would take, fainter round the others within reach. It is the thing's own shape drawn a little larger in three
## breadths, and never over the thing itself (thing.gdshaderinc, GLOW, with the card's stencil), so that a bush gets one rim and not one for every leaf.

const RIMS := [[1.6, 0.50], [3.8, 0.26], [7.0, 0.13]]      ## how broad (points of the picture at 1440 high), how strong
const WAY := [[2.4, 0.80], [5.5, 0.40], [10.0, 0.19]]      ## round what is in the way of a piece he builds (src/ghosts.gd): seen from farther off, in broad day, and among pieces that stand close
const NEXT := 0.9                  ## so much further than his hand reaches they begin to show
const MOST := 7
const HOMES := {"bench": ["workbench"], "chest": ["chest"], "bed": ["strawBed", "bedV"], "table": ["butcherTable"], "loom": ["loom"], "fire": ["campfire_base", "hearth_base"]}

static var _mats := {}
static var _on := {}               ## what glows: its key -> {a, to, rids, g (its place among the things, or -1)}
static var _at := {}               ## where a bench or a bed of the world stands among the things
static var _t := 0.0

static func _by(mat: String) -> Array:
	if not mat in ["plant", "bush", "piece"]: mat = "thing"
	if not _mats.has(mat):
		var L := []
		var own: Array = {"plant": ["SWAY .075", "SPRING"], "bush": ["SWAY .055", "SPRING"], "piece": ["CUT", "GLOW_Z .00017"]}.get(mat, [])
		for i in RIMS.size() + 1:
			var r: Array = [0.0, 0.0] if i == 0 else (WAY if mat == "piece" else RIMS)[i - 1]
			var all := ", depth_test_disabled" if i == 0 and mat == "thing" else ""      # the whole of its shape, what something else hides of it as well: else its rim ran ragged over the bedclothes of whoever sleeps in it
			var m := Data.shader("thing", "unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled" + all, ["GLOW %.1f" % r[0], "GLOW_A %.2f" % r[1]] + own,
				"stencil_mode %s, 7;\n" % ("write, compare_always" if i == 0 else "read, write, compare_not_equal"))
			m.render_priority = 100 + i
			L.append(m)
		_mats[mat] = L
	return _mats[mat]

## Its shaders are made and drawn once while the game loads; the first bush he came to cost 60 ms otherwise, a hitch he would see.
static func start() -> void:
	for mat: String in ["thing", "bush", "plant", "piece"]:      # (piece: what is in the way of one he builds, src/ghosts.gd)
		var mesh := Data.mesh("workbench" if mat in ["thing", "piece"] else "berryBush_1")
		for m: Material in _by(mat):
			var i := RenderingServer.instance_create2(mesh.get_rid(), Things.it._scene)
			RenderingServer.instance_set_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.01), Main.it.hero.p))
			RenderingServer.instance_geometry_set_material_override(i, m.get_rid())
			RenderingServer.instance_geometry_set_cast_shadows_setting(i, RenderingServer.SHADOW_CASTING_SETTING_OFF)
			RenderingServer.instance_set_extra_visibility_margin(i, 1000.0)
			_first.append(i)
	_wait = 4

static var _first: Array[RID] = []
static var _wait := 0

static func start_over() -> void:
	for r in _first: RenderingServer.free_rid(r)
	_first.clear()
	for k in _on.keys(): _drop(k)
	_at.clear()

static func tick(dt: float) -> void:
	if _first:
		_wait -= 1
		if _wait <= 0:
			for r in _first: RenderingServer.free_rid(r)
			_first.clear()
	_t -= dt
	if _t <= 0.0:
		_t = 0.08
		_choose()
	for k in _on.keys():
		var o: Dictionary = _on[k]
		o.a = move_toward(o.a, o.to, dt * 5.0)
		if o.a <= 0.0 and o.to <= 0.0: _drop(k)
		else:
			if o.g >= 0 and not (Things.it.rids.has(o.g) and o.rids[0] in Things.it.rids[o.g]): _on.erase(k)      # it was taken off the card with the thing
			else:
				for i in o.of.size():      # what moves of itself: the boat on the water
					if is_instance_valid(o.of[i]): RenderingServer.instance_set_transform(o.rids[i], o.of[i].global_transform)
					else: o.a = 0.0
				for r: RID in o.rids: RenderingServer.instance_geometry_set_shader_parameter(r, "glow", o.a)

static func _drop(k: Variant) -> void:
	var o: Dictionary = _on[k]
	if o.g >= 0: Things.it.unrim(o.g, o.rids)
	else:
		for r: RID in o.rids: RenderingServer.free_rid(r)
	_on.erase(k)

static func _choose() -> void:
	for k in _on: _on[k].to = 0.0
	var h: Variant = Main.it.hero
	if h == null or UI.is_open() != "" and not Main.it.roams() or UI.fading != null or Main.it.hands.build or h.down or h.swim or h.fixed and h.fixed.get("lie") or Play.S.aboard or Play.talk or Fight.at_him(): return
	var hint = Main.it.hud.hint if Main.it.hud else null
	var p: Vector3 = h.p
	var L := []           # [how far, key, what, brightest]
	var far := func(x: float, z: float) -> float: return Vector2(x - p.x, z - p.z).length()
	var laden: bool = Fight.carrying() != null
	if not laden:
		for g in Gather.around(p.x, p.z, 4.5):
			if g.off or not Gather.HAND.has(g.k) or g.k == "wreck" or Waters.season(Play.S.season) == "winter" and g.k in Gather.NO_WINTER or absf(g.y - p.y) > 2.0: continue
			var d: float = far.call(g.x, g.z)
			if d < Gather.REACH.get(g.k, 1.75) + NEXT: L.append([d, "g%s" % g.id, Things.index(g.q[0], int(g.q[1])), hint is Dictionary and hint.get("g") == g])
	var said: String = hint.get("label", "") if hint is Dictionary else ""
	for q in [["table", Things.tables, "butch"]] if laden else [["bench", Things.benches, "bench"], ["chest", Things.chests, "chest"], ["bed", Things.beds + Village.beds, "bed"], ["bed", [], "bedC"], ["bed", [], "benchW"], ["bed", [], "benchB"], ["pegs", [], "pegs"], ["fire", Play.fires(), "hearth"], ["fire", [], "hearthB"], ["fire", [], "fireC"], ["fire", [], "fireS"], ["loom", [], "loom"], ["clamp", [], "charClamp"], ["furnace", [], "furnace"], ["anvil", [], "anvil"]]:
		for b in q[1]:
			var d: float = far.call(b.x, b.z)
			if d < 2.8: L.append([d - 0.6, "%s%.1f,%.1f" % [q[0], b.x, b.z], _find(q[0], b), _is_it(hint, b)])
		for b in Play.pieces(q[2]):
			var d: float = far.call(b.x, b.z)
			if d < 2.8 and absf(b.y - p.y) < 1.6: L.append([d - 0.6, "p%d" % b.id, Build.of(b), _is_it(hint, b)])
	if said in ["Open", "Close"]:
		for b in Build.near(p.x, p.z, 3.4):
			if b.K.leaf and b.leaf_rid.is_valid() and Vector2(hint.x - b.at.x, hint.z - b.at.z).length() < 1.2: L.append([0.0, "d%d.%d" % [b.id, b.open], b, true])
	if not laden:
		for k in Lying._shown:
			var n: Node3D = Lying._shown[k].m
			var d: float = far.call(n.position.x, n.position.z)
			if d < 2.6 and absf(n.position.y - p.y) < 1.6: L.append([d, "l%s" % k, n, said.begins_with("Pick up") and _is_it(hint, n.position)])
	if Cave.inside() and Cave.it and Cave.it.beads and Cave.it.beads.visible:
		var at: Vector3 = Cave.it.beads.global_position
		if far.call(at.x, at.z) < 2.0 + NEXT: L.append([0.0, "beads", Cave.it.beads, said == "Pick up the necklace"])
	if Hook.has() and Hook.on.is_empty() and Hook.spots.size():      # a beam on a wall that his hook would hold on
		var s: Variant = Hook.near(p)
		if s != null: L.append([0.0, "hook%.1f,%.1f" % [s.o.x, s.o.z], s.node, said == "Throw the hook"])
	var boat = Boat.near(p)
	if boat: L.append([0.0, "boat", Boat.it.body, said == boat.label])
	L.sort_custom(func(a, b): return a[0] < b[0])
	for q in L.slice(0, MOST): _light(q[1], q[2], 1.0 if q[3] else 0.45)

static func _is_it(hint: Variant, b: Variant) -> bool:
	return hint is Dictionary and hint.has("x") and Vector2(hint.x - b.x, hint.z - b.z).length() < 0.3

## Which of the world's things stands there as a bench, a bed or a chest; -1 if none does.
static func _find(what: String, b: Dictionary) -> int:
	var k := "%s%.1f,%.1f" % [what, b.x, b.z]
	if not _at.has(k):
		_at[k] = -1
		var m := 0.9
		for n: String in HOMES[what]:
			for i in Things.count(n):
				var g := Things.index(n, i)
				var d := Vector2(Things.raw[g * 16 + 9] - b.x, Things.raw[g * 16 + 11] - b.z).length()
				if d < m:
					m = d
					_at[k] = g
	return _at[k]

static func _light(k: String, what: Variant, to: float) -> void:
	if _on.has(k):
		_on[k].to = to
		return
	if what == null or what is Object and not is_instance_valid(what): return
	var g := -1
	var L: Array[RID] = []
	var of := []
	if what is Node3D:
		for q: MeshInstance3D in what.find_children("*", "MeshInstance3D", true, false) + ([what] if what is MeshInstance3D else []):
			if not q.visible or q.mesh == null: continue
			for m: Material in _by("thing"):
				var i := RenderingServer.instance_create2(q.mesh.get_rid(), Things.it._scene)
				RenderingServer.instance_set_transform(i, q.global_transform)
				RenderingServer.instance_geometry_set_material_override(i, m.get_rid())
				RenderingServer.instance_geometry_set_cast_shadows_setting(i, RenderingServer.SHADOW_CASTING_SETTING_OFF)
				L.append(i)
				of.append(q)
	elif what is int:
		g = what
		if g < 0 or not Things.it.rids.has(g): return
		L = Things.it.rim(g, _by(Things._list[Things.kind_of[g]].mat))
	else:
		var door := k.begins_with("d")
		var S := RenderingServer
		for m: Material in _by("thing"):
			for two in [false, true] if door and what.k == "gate" else [false]:
				var i := S.instance_create2((Build.leaf_of(what, two) if door else Build.shape_of(what.k, what.v)).get_rid(), Things.it._scene)
				S.instance_set_transform(i, Build._leaf_at(what, two) if door else what.X)
				S.instance_geometry_set_material_override(i, m.get_rid())
				S.instance_geometry_set_cast_shadows_setting(i, S.SHADOW_CASTING_SETTING_OFF)
				L.append(i)
	if L.is_empty(): return
	_on[k] = {"a": 0.0, "to": to, "rids": L, "g": g, "of": of}
