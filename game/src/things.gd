class_name Things
extends Node
## Everything that stands on the eleven islands: trees, bushes, stones, the houses' parts and what is in them (tools/export/home.js took it out of the browser version).
## A thing is known as [name, number]. Its numbers lie in one long row (raw, sixteen each); only what is near the eye has instances of its own, made a few each frame as he goes:
## a near shape, a further one and one that throws the shadow. Trees and what is large are seen from far off as many in one (MultiMesh), a square of 192 m at a time.

const SQ := 32.0            ## the squares things come and go in
const BIG := 6              ## so many of them each way are one square of what is far off
const REACH := [104.0, 138.0, 175.0, 138.0]   ## how near a square must be before its things are made: small, middling, trees, large
const PLAIN := "res://shapes/plain.res"     ## the sheet with the pictures of the plain far shapes
const WHOLE_INDOORS := 18.0 ## and whole no farther than this, across a great hall (34 m out of doors): 0.25 to 0.6 million triangles a picture in the south's city, as many again in shadows
const INDOORS := 52.0       ## what stands within a house is seen no farther than this: a street of a hundred shut houses drew all their beds and baskets behind their walls (half a millisecond)
const BUDGET := 700         ## microseconds a frame for making and taking away

class Thing:
	var name: String
	var i: int               ## its number among those of its name
	var g: int               ## its place in the long row
	var at: Transform3D
	var tint: Color
	var shown := true
	var solid: Array = []    ## what stops a man there: [x, z, radius, top, bottom, name, number]
	var rids: Array[RID] = []

class Kind:
	var name: String
	var first := 0           ## where the exported ones begin in the row, and how many they are; those set down in play come after (more)
	var n := 0
	var more := PackedInt32Array()
	var mat := "thing"
	var lods := 1
	var tree := false
	var cls := 1
	var full := 34.0         ## the near shape is seen this far
	var end := 130.0         ## the further one this far
	var melt := 6.0          ## over so many metres the one melts into the other
	var melt_end := 0.0      ## and the further one into the one for far away, or into nothing
	var shade := true        ## throws a shadow while it is near
	var plain := false       ## it has a plain shape for far off and for its shadow (tools/sculpt/plain.py)
	var cast := true         ## and further off
	var far_name := ""       ## the shape it has among the many far off, and how much larger it is than that one
	var far_k := 1.0
	var leafy := false
	var foot := 0.0          ## how high up it bends to the slope under it, for each size of it; foot_z 1: only drawn down, 2: a cliff's shelf; foot_w how much of it (foot_of)
	var foot_z := 0.0
	var foot_w := 1.0
	var foot_k := true       ## the height counts with its size
	var ready := false

class Many:
	var name: String
	var mm: MultiMesh
	var rid: RID
	var buf: PackedFloat32Array
	var own: PackedInt32Array ## which thing stands in which row
	var up := 0               ## so many of them are drawn: they come first
	func show(on: bool) -> void:
		RenderingServer.multimesh_set_buffer(mm.get_rid(), buf)
		RenderingServer.multimesh_set_visible_instances(mm.get_rid(), up)
		RenderingServer.instance_set_visible(rid, on and up > 0)

class Square:
	var x: float
	var z: float
	var items := [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	var live := [0, 0, 0, 0]   ## 0: nothing of that sort is made, 1: some of it, 2: all

static var it: Things
static var raw := PackedFloat32Array()
static var off := PackedByteArray()          ## 1: hidden, 2: something lies over it
static var kind_of := PackedInt32Array()
static var kinds := {}                       ## name: Kind
static var _list: Array[Kind] = []
static var _made := {}                       ## row number: Thing
static var _solid_of := {}                   ## row number: solid

static var grow := []                        ## what can be gathered, as home.json has it: id, l, k, x, y, z, q, alt, sp, r, hp
static var benches := []
static var tables := []
static var beds := []
static var chests := []
static var marks := []
static var fire: Variant = null

var mats := {}
var shapes := {}                             ## name: {mat, n, box}: every shape there is
var rids := {}                               ## row number: [RID]
var _sq := {}
var _live := {}                              ## the squares of which something is made
var _todo := []                              ## [square, class, make or take away, how far it has got]
var _seen := Vector3(1e9, 0, 0)
var _many: Array[Many] = []                  ## what is seen from far off: many of one kind in one square
var _changed := {}
var _far_on := true
var _mm_i := PackedInt32Array()
var _mm_j := PackedInt32Array()
var _asked := []                             ## shapes on their way in from the disk
var _wanted := {}                            ## every shape ever asked for, on its way or here
var _late := {}                              ## Kind: the things (row numbers) near the eye that wait for its shape; all others go on without them
var _came := false                           ## a shape has come since they were last looked through
var _scene: RID
var made_ms := 0.0                           ## how long the last frame's making took, for the measurements

# ---------------------------------------------------------------- the start

func start() -> void:
	it = self
	Brush.start()
	_scene = get_viewport().find_world_3d().scenario
	var h := Data.home()
	_clean()
	_materials()
	shapes = Data.shapes()
	raw = Data.bytes("things.bin").to_float32_array()
	_kinds(h.things)
	for q in ["grow", "benches", "tables", "beds", "chests", "marks"]: set(q, h[q])
	fire = h.get("fire")
	for d in benches + tables + beds + chests:
		if not d.has("a"): d.a = 0.0
	for g in grow.size(): _grow_in(grow[g])
	for s: Array in h.solids: solid(s)
	for s: Array in h.solids:
		if s.size() > 6: _solid_of[index(s[5], int(s[6]))] = s
	for w: Array in Gateway.squared(h): add_wall(w)
	for s: Dictionary in h.slabs: add_slab(s)
	_cliffs()
	if Waters.at_home(): Indoors.furnish()
	_squares()
	_far()
	Tops.start()

## A cliff's face stops him from below; from above he walks out on it.
func _cliffs() -> void:
	for n in ["cliff_1", "cliff_2", "cliff_3"]:
		if not kinds.has(n): continue
		var b := box(n)
		for i in kinds[n].n:
			var at := xf(kinds[n].first + i)
			var s := at.basis.y.length()
			var a := at * Vector3(b[0][0] * 0.85, 0.0, 0.1)
			var c := at * Vector3(b[1][0] * 0.85, 0.0, 0.1)
			add_wall([a.x, a.z, c.x, c.z, 0.75 * s, at.origin.y + b[1][2] * s * 0.85, at.origin.y + b[0][2] * s, 0, 1])      # the last: he goes by its own outline (Tops)

static func _clean() -> void:
	for d in [kinds, _list, _made, _solid_of, _cells, _near, solids, _wall_cells, _walls_near, walls, _slabs, _grow, movers]: d.clear()

func _materials() -> void:
	var leaf := ["LEAF", "SWAY .055", "FADE", "THIN", "GRAIN .20", "INK .5"]
	for q in [["thing", ["FADE", "GRAIN .25", "INK 1."], ""], ["rock", ["ROCK", "FADE", "GRAIN .12", "INK 1."], ""], ["crag", ["ROCK", "CRAG", "FADE", "GRAIN .12", "INK 1."], ""], ["farcrag", ["MULTI", "CRAG", "GRAIN .12", "INK 1."], ""],     # (the rock under a castle, in beds and blocks as far off as it is seen)
	
		["tree", leaf + ["TWIG"], "cull_disabled"], ["treeshadow", ["SHADOWS", "SWAY .055", "TWIG"], "cull_disabled"], ["fir", leaf + ["NEEDLE"], "cull_disabled, alpha_to_coverage"], ["laden", leaf + ["NEEDLE", "LADEN"], "cull_disabled, alpha_to_coverage"], ["plant", ["LEAF", "SWAY .075", "SPRING", "FADE", "GRAIN .12", "INK .3"], "cull_disabled"],
		["bush", ["LEAF", "SWAY .055", "SPRING", "FADE", "GRAIN .20", "INK .5"], "cull_disabled"], ["bushshadow", ["SHADOWS", "SWAY .055", "SPRING"], "cull_disabled"],
		["sprout", ["SPRING", "FADE", "GRAIN .25", "INK 1."], ""],     # boards and laths with what grows on them, whose leaves and blossoms go to their twigs in winter (tools/export/twigs.gd)
		["cloth", ["SWAY .17", "GRAIN .25", "INK 1."], "cull_disabled"],
		["lit", ["FADE", "LIT", "GRAIN .25", "INK 1."], ""], ["farlit", ["MULTI", "LIT", "GRAIN .25", "INK 1."], ""],     # built things with panes that shine: the colour's alpha is how much (tools/sculpt/cold_kit.py)
		["slim", ["FADE", "SLIM", "LIT", "GRAIN .25", "INK 1."], ""], ["slender", ["FADE", "SLIM", "GRAIN .25", "INK 1."], ""],     # posts, lanterns, roofed lanes, with panes and without: whole and early they go from before the eye
		["home", ["FADE", "MOSSY", "GRAIN .25", "INK 1."], "cull_disabled"], ["farhome", ["MULTI", "MOSSY", "GRAIN .25", "INK 1."], ""], ["homeshadow", ["SHADOWS"], "cull_disabled"], ["homeburnt", ["SHADOWS", "BURNS"], "cull_disabled"],     # a village's house in one shape: the colour's alpha is how much moss grows there; both sides are drawn, for under the eaves one sees the straw from within (homes_make.gd)
		["held", ["GRAIN .25", "INK 1."], ""], ["stays", ["FADE", "STAYS", "GRAIN .25", "INK 1."], ""], ["shadow", ["SHADOWS", "SWAY .055"], "cull_disabled"],
		["far", ["MULTI", "CROWN", "INK 0."], "cull_disabled"], ["treefar", ["LEAF", "SWAY .055", "GRAIN .20", "INK .5", "TWIG", "CROWN"], "cull_disabled"], ["firfar", ["LEAF", "SWAY .055", "GRAIN .20", "INK .5", "CROWN"], "cull_disabled"], ["farrock", ["MULTI", "GRAIN .12", "INK 0."], ""], ["farthing", ["MULTI", "GRAIN .25", "INK 1."], ""],
		["farplain", ["MULTI", "PLAIN", "GRAIN .25", "INK 1."], ""], ["plainshadow", ["SHADOWS", "PLAIN"], "cull_disabled"]]:     # what is built, as plain faces with a picture on them (tools/sculpt/plain.py)
		mats[q[0]] = Data.shader("thing", q[2], q[1])
	for q: String in ["farplain", "plainshadow"]: mats[q].set_shader_parameter("plain", load(PLAIN) if ResourceLoader.exists(PLAIN) else null)
	if ResourceLoader.exists("res://shapes/thatch_sheets.res"): for n: String in ["home", "farhome"]: mats[n].set_shader_parameter("sheets", load("res://shapes/thatch_sheets.res"))      # what is drawn on the thatch of the villages' houses seen from afar (tests/homes_thatch.gd)

static func _is(n: String, starts: Array) -> bool:
	for s: String in starts:
		if n.begins_with(s): return true
	return false

## What sort of thing it is: how far each of its shapes is seen, whether it throws a shadow.
## The longest side of a shape, in metres.
static func _broad(s: Dictionary) -> float:
	if not s.has("box"): return 0.0
	var b: Array = s.box
	return maxf(maxf(b[1][0] - b[0][0], b[1][1] - b[0][1]), b[1][2] - b[0][2])

static func _sort(n: String) -> Kind:
	var k := Kind.new()
	k.name = n
	var s: Dictionary = Data.shapes().get(n, {})
	k.mat = s.get("mat", "thing")
	if _is(n, ["elmTable", "elmBench", "elmBow"]): k.mat = "thing"
	if _is(n, ["cold_lane_", "cold_lamppost", "cold_skull_post", "cold_market", "cold_stall", "cold_garland", "cold_fishrack", "cold_hiderack"]): k.mat = "slim"
	if _is(n, ["lanternWall", "city_lampPost"]): k.mat = "slender"
	if _is(n, ["city_climb_", "city_flowerBox_", "flowerBed_"]): k.mat = "sprout"
	if _is(n, ["city_crag_"]): k.mat = "crag"
	if n == "loom": k.mat = "stays"   # seen from before the weaver the eye is close by it; without it her hands wove the air
	k.lods = int(s.get("n", 1))
	k.tree = s.has("far")
	var second := n.unicode_at(1) if n.length() > 1 else 0
	var part := second >= 65 and second <= 90           # bWall_1, hBoard_2, iFurs_3: of a house, or within one
	if k.mat == "fir" and not k.tree: k.mat = "bush"
	var leafy := k.mat == "plant" or k.mat == "bush"
	k.leafy = leafy
	if k.tree:
		k.full = 28.0 if _is(n, ["oak", "elm"]) else 32.0 if n.begins_with("birch") else 40.0
		k.end = 156.0        # wholly the far one before its square is let go of (REACH), so that nothing changes there
		k.melt = 6.0
		k.full -= 3.0        # the near shape is the dear one: gone where it always went
		k.melt_end = 16.0
		k.cls = 2
		k.far_name = n.get_slice("_", 0) + "_1"
	elif _is(n, ["rockFormation", "boulder", "cliff", "varde", "cairn", "caveMouth"]):
		k.end = 420.0
		k.cls = 3
		k.full = 24.0 if n.begins_with("cliff") else 34.0
	elif (n.begins_with("city_") or n.begins_with("cold_")) and _broad(s) > 3.0:      # houses, walls and towers of the south and the north: seen from as far as the islands are
		k.full = clampf(_broad(s) * 2.6, 22.0, 46.0)
		k.end = 620.0 if _broad(s) > 6.0 else 300.0
		if _is(n, ["city_castleTower", "city_castleWall", "city_castleGate", "city_keep", "city_hall", "city_crag"]): k.end = 1700.0      # the castle on its hill stands against the sky from every island of the south (heights.gd)
		k.cls = 3
	elif part and n[0] != "i":
		k.full = 24.0
		k.end = 260.0 if _is(n, ["bFence", "bFloor", "bPier"]) else 620.0
		k.cls = 3
	elif leafy:
		k.full = 22.0
		k.end = 95.0
		k.cls = 0
	elif _is(n, ["branch", "looseStone", "flint", "mushrooms"]) or part:
		k.end = 70.0
		k.cls = 0
	elif n == "wreckedBoat" or n == "well" or _is(n, ["haystack", "beachedBoat", "altar", "claim"]):
		k.end = 260.0
		k.cls = 3
	if k.cls == 3: k.far_name = n
	elif not k.tree:
		k.melt_end = 12.0
		k.end -= 6.0
	var small := k.mat == "plant" or n.begins_with("looseStone") or n == "branch" or n.begins_with("flower")
	k.shade = not small or n.begins_with("fern") or k.full > 30.0 and not n.begins_with("flower")
	k.cast = k.tree or k.mat in ["rock", "crag", "thing", "stays", "lit", "slim", "slender", "sprout"]
	for q: String in s.get("kind", {}): k.set(q, s.kind[q])      # what a shape says of itself in the list (new.json): full, end, melt, melt_end, cls, shade, cast, far_name, foot ...
	k.plain = k.cls == 3 and not k.tree and k.far_name == n and ResourceLoader.exists("res://shapes/%s.far.res" % n) and (Main.it == null or str(Main.it.args.get("plain", "1")) != "0")      # plain=0: without them, to look at both
	_foot_of(k)
	return k

## How a thing's foot follows the slope it stands on (shaders/thing.gdshaderinc).
static func _foot_of(k: Kind) -> void:
	var n := k.name
	if k.tree: k.foot = 1.5 if _is(n, ["oak", "elm"]) else 1.1
	elif n.begins_with("stump"): k.foot = 1.5 if n in ["stump_oak", "stump_elm"] else 1.1
	elif k.leafy:            # a low plant leans whole with the ground, nothing in it is pressed together; a fern's fronds hang in the air anyway
		k.foot = 9.0
		k.foot_k = false
		k.foot_w = 0.5 if n.begins_with("fern") else 1.0
	elif n.begins_with("cliff_"):    # the underside of a shelf goes down into the wall it grows out of
		k.foot = 1.0
		k.foot_z = 2.0
	elif n.begins_with("city_crag"): pass      # the rock under a castle hangs from its upper edge and is set to the hill by tools/world/crag.py: nothing in it bends
	elif k.mat in ["rock", "crag"]:
		k.foot = maxf(0.3, float(box(n)[1][2]) * 0.75) if n != "caveMouth" else 1.6
		k.foot_z = 1.0

func _kinds(at: Dictionary) -> void:
	var n := raw.size() / 16
	off.resize(n)
	off.fill(0)
	kind_of.resize(n)
	for name_: String in at:
		var k := _kind(name_)
		k.first = int(at[name_][0])
		k.n = int(at[name_][1])
		var ix := _list.find(k)
		for g in range(k.first, k.first + k.n):
			kind_of[g] = ix
			if raw[g * 16 + 15] > 0.5: off[g] = 1

static func _kind(n: String) -> Kind:
	if not kinds.has(n):
		var k := _sort(n)
		kinds[n] = k
		_list.append(k)
	return kinds[n]

func _squares() -> void:
	for k in _list:
		var c := k.cls
		for g in range(k.first, k.first + k.n):
			_square(raw[g * 16 + 9], raw[g * 16 + 11]).items[c].append(g)

func _square(x: float, z: float) -> Square:
	var i := floori(x / SQ)
	var j := floori(z / SQ)
	var key := i * 4096 + j
	var q: Square = _sq.get(key)
	if q == null:
		q = Square.new()
		q.x = (i + 0.5) * SQ
		q.z = (j + 0.5) * SQ
		_sq[key] = q
	return q

# ---------------------------------------------------------------- one thing

static func index(n: String, i: int) -> int:
	var k: Kind = kinds.get(n)
	if k == null or i < 0 or i >= k.n + k.more.size(): return -1
	return k.first + i if i < k.n else k.more[i - k.n]

## The thing itself by its number among them all.
static func of_index(g: int) -> Thing:
	var k: Kind = _list[kind_of[g]]
	return thing([k.name, g - k.first if g >= k.first and g < k.first + k.n else k.n + k.more.find(g)])

static func xf(g: int) -> Transform3D:
	var a := g * 16
	return Transform3D(Vector3(raw[a], raw[a + 1], raw[a + 2]), Vector3(raw[a + 3], raw[a + 4], raw[a + 5]), Vector3(raw[a + 6], raw[a + 7], raw[a + 8]), Vector3(raw[a + 9], raw[a + 10], raw[a + 11]))

static func _g(q: Variant) -> int:
	if q is Thing: return q.g
	if q is Array and q.size() > 1: return index(q[0], int(q[1]))
	return -1

## The thing itself: thing(["pine_2", 14]) or thing("pine_2", 14); null if there is none.
static func count(n: String) -> int: return kinds[n].n + kinds[n].more.size() if kinds.has(n) else 0

static func thing(q: Variant, i := -1) -> Thing:
	if q is Thing: return q
	var g := index(q, i) if q is String else _g(q)
	if g < 0: return null
	if not _made.has(g):
		var t := Thing.new()
		var k: Kind = _list[kind_of[g]]
		t.name = k.name
		t.i = g - k.first if g >= k.first and g < k.first + k.n else k.n + k.more.find(g)
		t.g = g
		t.at = xf(g)
		t.tint = Color(raw[g * 16 + 12], raw[g * 16 + 13], raw[g * 16 + 14])
		t.shown = off[g] == 0
		t.solid = _solid_of.get(g, [])
		_made[g] = t
	return _made[g]

## Seen or not; what stops a man there stays as it is (hide sees to both).
func show_thing(q: Variant, on: bool) -> void:
	var g := _g(q)
	if g >= 0: _flag(g, 1, not on)

## Its near shape is one of its own (a trunk with a cut in it: src/wayside_cut.gd); null: as the others of its kind.
var carved := {}
func carve(q: Variant, m: Mesh) -> void:
	var g := _g(q)
	if g < 0: return
	if m: carved[g] = m
	else: carved.erase(g)
	if rids.has(g) and rids[g]: RenderingServer.instance_set_base(rids[g][0], (m if m else Data.mesh(_list[kind_of[g]].name, 0)).get_rid())

func _flag(g: int, bit: int, on: bool) -> void:
	var was := off[g]
	off[g] = was | bit if on else was & ~bit
	if (was == 0) == (off[g] == 0): return
	turn += 1
	if _made.has(g): _made[g].shown = off[g] == 0
	if rids.has(g):
		for r: RID in rids[g]: RenderingServer.instance_set_visible(r, off[g] == 0)
	else: _far_show(g, off[g] == 0)

## Taken away or put back, with what stops a man there.
static func hide(q: Variant, gone := true) -> void:
	var g := _g(q)
	if g < 0: return
	it._flag(g, 1, gone)
	var s = _solid_of.get(g)
	if s != null:
		if gone: drop_solid(s)
		elif not is_solid(s): solid(s)

## Moved (a tree that shakes, a bush picked bare and smaller); Thing.at still says where it belongs. keep: it belongs there from now on.
func move_thing(q: Variant, to: Transform3D, keep := false) -> void:
	var g := _g(q)
	if g < 0: return
	if keep or to == xf(g): _moved.erase(g)
	else: _moved[g] = to
	if rids.has(g):
		for r: RID in rids[g]: RenderingServer.instance_set_transform(r, to)
	if keep:
		var a := g * 16
		for i in 3:
			raw[a + i] = to.basis.x[i]
			raw[a + 3 + i] = to.basis.y[i]
			raw[a + 6 + i] = to.basis.z[i]
			raw[a + 9 + i] = to.origin[i]
		if _made.has(g): _made[g].at = to
		Tops.fresh(g)

## Something that stands in the way, moved for good to another place on the ground, and what stops a man with it.
static func shift(q: Variant, x: float, z: float) -> void:
	var t := thing(q)
	if t == null: return
	var to := t.at
	var by := Vector3(x - to.origin.x, Land.height(x, z) - Land.height(to.origin.x, to.origin.z), z - to.origin.z)
	to.origin += by
	it.move_thing(q, to, true)
	if t.solid.size():
		drop_solid(t.solid)
		t.solid[0] += by.x
		t.solid[1] += by.z
		t.solid[3] += by.y
		solid(t.solid)

## A new thing set down in play. o: s, sx, sy, sz (size), rx, ry, rz (turned), y (else on the ground), sink, r and top (what stops a man), c (its tint), off.
static func put(n: String, x: float, z: float, o := {}) -> Thing:
	var k := _kind(n)
	var s: float = o.get("s", 1.0)
	var y: float = (o.y if o.has("y") else Land.height(x, z)) - o.get("sink", 0.0)
	if not o.has("y") and _is(n, ["rock_", "boulder_", "rockFormation_"]):   # on a slope a stone is sunk until its lower edge is in the ground too
		var up := Land.normal(x, z).y
		if up < 0.94: y -= 0.2 * s * minf(1.5, sqrt(1.0 - up * up) / maxf(0.2, up))
	var b := Basis.from_euler(Vector3(o.get("rx", 0.0), o.get("ry", 0.0), o.get("rz", 0.0)), EULER_ORDER_YXZ) * Basis.from_scale(Vector3(s * o.get("sx", 1.0), s * o.get("sy", 1.0), s * o.get("sz", 1.0)))
	var c: Variant = o.get("c", [1, 1, 1])
	var g := raw.size() / 16
	raw.append_array(PackedFloat32Array([b.x.x, b.x.y, b.x.z, b.y.x, b.y.y, b.y.z, b.z.x, b.z.y, b.z.z, x, y, z, c[0], c[1], c[2], 0.0]))
	off.append(1 if o.get("off", false) else 0)
	kind_of.append(_list.find(k))
	k.more.append(g)
	if o.get("r", 0.0) > 0.0:
		var q := [x, z, o.r, y + o.get("top", 9.0), -99.0, n, k.n + k.more.size() - 1]
		_solid_of[g] = q
		if off[g] == 0: solid(q)
	var sq := it._square(x, z)
	sq.items[k.cls].append(g)
	Tops.fresh(g)
	if sq.live[k.cls]:
		it._load(k)
		it._make(g)
	return thing(n, k.n + k.more.size() - 1)

static func has(n: String) -> bool:
	return Data.shapes().has(n)

## [[x0, -z1, y0], [x1, -z0, y1]]: wide, deep, high, as the browser version had it.
static func box(n: String) -> Array:
	return Data.shapes()[n].get("box", [[0, 0, 0], [0, 0, 0]])

# ---------------------------------------------------------------- what is near the eye is made

## at_once: he has been set down somewhere; else a little each frame.
func tick(eye: Vector3, at_once := false) -> void:
	var t0 := Time.get_ticks_usec()
	var gone := Vector2(eye.x - _seen.x, eye.z - _seen.z).length()
	if gone > 60.0: at_once = true
	if gone > 5.0:
		_seen = eye
		_look(eye.x, eye.z)
		_walls_here(eye.x, eye.z)
	if _take_in(): _came = true
	if _came or at_once: _came = not _catch_up(t0, at_once)
	while _todo.size() and (at_once or Time.get_ticks_usec() - t0 < BUDGET):
		if not _work(_todo[-1], t0, at_once): break
	for m: Many in _changed: m.show(_far_on)
	_changed.clear()
	made_ms = (Time.get_ticks_usec() - t0) / 1000.0

## Which squares are to be made and which taken away, the nearest last in the row (it is worked from the end).
func _look(x: float, z: float) -> void:
	_todo.clear()
	var L := []
	var i := floori(x / SQ)
	var j := floori(z / SQ)
	var some := {}   # those round him, and those that are made
	for a in range(i - 6, i + 7):
		for b in range(j - 6, j + 7):
			var q: Square = _sq.get(a * 4096 + b)
			if q: some[q] = true
	some.merge(_live)
	for q: Square in some:
		var dx := maxf(0.0, absf(q.x - x) - SQ / 2)
		var dz := maxf(0.0, absf(q.z - z) - SQ / 2)
		var d := sqrt(dx * dx + dz * dz)
		for c in 4:
			if q.live[c] < 2 and d < REACH[c] and q.items[c].size(): L.append([d, [q, c, true, 0]])
			elif q.live[c] and d > REACH[c] + 14.0: L.append([1000.0 + d, [q, c, false, 0]])
	L.sort_custom(func(a, b): return a[0] > b[0])
	for e in L: _todo.append(e[1])

func _work(w: Array, t0: int, at_once: bool) -> bool:
	var q: Square = w[0]
	var L: PackedInt32Array = q.items[w[1]]
	q.live[w[1]] = 1
	_live[q] = true
	while w[3] < L.size():
		var g := L[w[3]]
		if w[2]:
			var k: Kind = _list[kind_of[g]]
			if not k.ready and not _load(k, at_once): _wait_for(k, g)
			elif not rids.has(g): _make(g)
		else: _unmake(g)
		w[3] += 1
		if not at_once and w[3] % 8 == 0 and Time.get_ticks_usec() - t0 > BUDGET: return false
	q.live[w[1]] = 2 if w[2] else 0
	if q.live == [0, 0, 0, 0]: _live.erase(q)
	_todo.pop_back()
	return true

## Its shape is still on its way: it is made when that has come, and what stands further off does not wait for it. (Until 2026-12-30 the whole row stood still behind it; and what is set down
## by the parts of the game that begin after ask(), the stones and poles about the village's altar, was never asked for: all of Brynjasmark's trees beyond them stayed the shape for 165 m away.)
func _wait_for(k: Kind, g: int) -> void:
	if not _late.has(k): _late[k] = {}
	_late[k][g] = true

## False: no more time in this frame.
func _catch_up(t0: int, now: bool) -> bool:
	for k: Kind in _late.keys():
		if not _load(k, now): continue
		for g: int in _late[k].keys():
			if not rids.has(g): _make(g)
			_late[k].erase(g)
			if not now and Time.get_ticks_usec() - t0 > BUDGET: return false
		_late.erase(k)
	return true

func _make(g: int) -> void:
	var k: Kind = _list[kind_of[g]]
	var S := RenderingServer
	var L: Array[RID] = _brushed.get(g, [] as Array[RID])
	var at: Transform3D = _moved.get(g, xf(g))
	_foot = _foot_at(k, at)
	var tint := Color(raw[g * 16 + 12], raw[g * 16 + 13], raw[g * 16 + 14])
	var on := S.SHADOW_CASTING_SETTING_ON if k.cast else S.SHADOW_CASTING_SETTING_OFF
	var m: Material = mats[k.mat]
	_heart = at * Data.mesh(k.name, 0).get_aabb().get_center()
	var near := Vector2(k.full, k.melt)
	var far := Vector2(k.end, k.melt_end)
	if k.cls < 2 and k.end > INDOORS and _within(k, at.origin):
		far = Vector2(INDOORS, 10.0)
		near.x = minf(near.x, WHOLE_INDOORS)
		on = S.SHADOW_CASTING_SETTING_OFF if k.lods > 1 else on
	var under := k.name.begins_with("bStoneW") and _at_a_foot(at)
	if under: on = S.SHADOW_CASTING_SETTING_OFF
	if k.lods < 2: _add(L, Data.mesh(k.name, 0), m, Vector2.ZERO, far, on, at, tint)
	else:
		_add(L, carved.get(g, Data.mesh(k.name, 0)), m, Vector2.ZERO, near, S.SHADOW_CASTING_SETTING_OFF, at, tint)
		if k.plain and on == S.SHADOW_CASTING_SETTING_ON:      # farther off than the near shape reaches its shadow is thrown by the plain one: a tenth of the faces, for each step of the sun's shadow anew
			on = S.SHADOW_CASTING_SETTING_OFF
			_add(L, Data.mesh(k.name, "far"), mats.plainshadow, near, far, S.SHADOW_CASTING_SETTING_SHADOWS_ONLY, at, tint)
		_add(L, _open_side(k.name, _hid(at)) if k.name.begins_with("bStoneW") else Data.mesh(k.name, 1), m, near, far, on, at, tint)
		if k.shade and not under: _add(L, Data.mesh(k.name, 1), mats.bushshadow if k.leafy else mats.treeshadow if k.mat == "tree" else mats.homeshadow if k.mat == "home" else mats.shadow, Vector2.ZERO, near, S.SHADOW_CASTING_SETTING_SHADOWS_ONLY, at, tint)
	if k.tree: _add(L, Data.mesh(k.far_name, "far"), mats.get(k.mat + "far", m), far, Vector2(1500.0, 0.0), S.SHADOW_CASTING_SETTING_OFF, at.scaled_local(Vector3.ONE * k.far_k), tint)
	rids[g] = L
	if k.leafy and not _brushed.has(g):   # known to Brush once and for all: it holds this same list, which empties and fills again
		_brushed[g] = L
		_leaf.at = at
		_leaf.rids = L
		Brush.add(_leaf, Data.mesh(k.name, 0).get_aabb())
	if off[g] != 0:
		for r in L: S.instance_set_visible(r, false)
	_far_show(g, false)

## Whether it is a stone of the wall a house stands on: that house's own shadow falls where its would. (A third of what stands about the cloth square is such stones, 2,200 of them, and each was drawn once more for every step of the sun's shadow: Floyd, 2026-12-31.)
static func _at_a_foot(at: Transform3D) -> bool:
	for q: float in [0.0, 0.9, -0.9]:
		var p := at.origin + at.basis.z.normalized() * q
		var r: Variant = Houses.room_at(p.x, p.z)
		if r != null and r.get("lot") != null and at.origin.y < r.y + 0.3: return true
	return false

## Which of a stone wall's two faces nobody sees: 1 the one it looks along its own z with, -1 the other, 0 neither. Under a house, and where it holds back a bank as high as itself.
static func _hid(at: Transform3D) -> float:
	var top := at.origin.y + 0.86 * at.basis.y.y
	for s: float in [1.0, -1.0]:
		var p := at.origin + at.basis.z.normalized() * s * 0.9
		var r: Variant = Houses.room_at(p.x, p.z)
		if r != null and r.get("lot") != null and at.origin.y < r.y + 0.3:
			var o := at.origin - at.basis.z.normalized() * s * 0.5
			return s if Houses.room_at(o.x, o.z) == null else 0.0
		var deep := true
		for e: float in [-0.9, 0.0, 0.9]:
			var q := at.origin + at.basis.x * e + at.basis.z.normalized() * s * (0.25 + 0.27 * at.basis.z.length())
			if Land.height(q.x, q.z) < top: deep = false
		if deep: return s
	return 0.0

static var _open := {}
## The farther shape of a stone wall without the face nobody sees: half of what it is made of. (Its near shape stays whole.)
static func _open_side(n: String, hid: float) -> ArrayMesh:
	var whole := Data.mesh(n, 1)
	if hid == 0.0: return whole
	var key := n + ("+" if hid > 0.0 else "-")
	if not _open.has(key):
		var a := whole.surface_get_arrays(0)
		var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var to := PackedInt32Array()
		for i in range(0, I.size(), 3):
			var u := P[I[i]]
			var v := P[I[i + 1]]
			var w := P[I[i + 2]]
			if minf(u.z * hid, minf(v.z * hid, w.z * hid)) > -0.02 and maxf(u.y, maxf(v.y, w.y)) < 0.80 and maxf(absf(u.x), maxf(absf(v.x), absf(w.x))) < 0.985: continue
			to.append_array([I[i], I[i + 1], I[i + 2]])
		a[Mesh.ARRAY_INDEX] = to
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
		m.custom_aabb = whole.get_aabb()
		_open[key] = m
	return _open[key]

## Whether it stands in a house with a roof on it. (Its door is seen from the street.)
static func _within(k: Kind, at: Vector3) -> bool:
	if k.name.containsn("door"): return false
	var r: Variant = Houses.room_at(at.x, at.z)
	return r != null and r.get("lot") != null and not r.lot.get("ruin") and at.y > r.y - 0.6 and at.y < r.ridge

## How its foot follows the ground where it stands.
func _foot_at(k: Kind, at: Transform3D) -> Vector4:
	if k.foot <= 0.0: return Vector4.ZERO
	var f := Vector4(k.foot * (at.basis.y.length() if k.foot_k else 1.0), Land.height(at.origin.x, at.origin.z), k.foot_z, k.foot_w)
	if k.name == "caveMouth": f.y = at.origin.y      # its middle lies in the hillside
	if k.leafy: f.w *= smoothstep(0.35, 0.7, Land.normal(at.origin.x, at.origin.z).y)   # on a cliff it hangs from its ledge; bent all the way it was drawn out like a curtain
	return f

## The rim of light round a thing (glow.gd): its near shape once more in each of these materials, bent, swaying and parted as the thing itself. They go when it goes.
func rim(g: int, by: Array) -> Array[RID]:
	var out: Array[RID] = []
	if not rids.has(g) or off[g] != 0: return out
	var k: Kind = _list[kind_of[g]]
	var at: Transform3D = _moved.get(g, xf(g))
	var L: Array[RID] = rids[g]
	_foot = _foot_at(k, at)
	for m: Material in by:
		_add(L, Data.mesh(k.name, 0), m, Vector2.ZERO, Vector2.ZERO, RenderingServer.SHADOW_CASTING_SETTING_OFF, at, Color.WHITE)
		out.append(L[-1])
	return out

func unrim(g: int, L: Array[RID]) -> void:
	if not rids.has(g): return
	for r in L:
		if r in rids[g]:
			rids[g].erase(r)
			RenderingServer.free_rid(r)

var _foot := Vector4.ZERO
var _moved := {}                             ## row number: where it is drawn just now, if not where it belongs
var _brushed := {}
var _leaf := Thing.new()

func _unmake(g: int) -> void:
	if not rids.has(g):
		var k: Kind = _list[kind_of[g]]
		if _late.has(k): _late[k].erase(g)
		return
	for r: RID in rids[g]: RenderingServer.free_rid(r)
	rids[g].clear()
	rids.erase(g)
	if off[g] == 0: _far_show(g, true)

var _heart := Vector3.ZERO      ## the point of the thing now made that all its shapes measure from
## a, b: how far off it comes and goes, and over how many metres it melts there into the next shape. It is drawn a little before and after; its shadow alone does not melt: it changes hands where the next begins.
func _add(L: Array[RID], m: ArrayMesh, mat: Material, a: Vector2, b: Vector2, cast: int, at: Transform3D, tint: Color) -> void:
	if m == null: return
	var S := RenderingServer
	var i := S.instance_create2(m.get_rid(), _scene)
	S.instance_set_transform(i, at)
	S.instance_geometry_set_material_override(i, mat.get_rid())
	S.instance_geometry_set_cast_shadows_setting(i, cast)
	var off_ := (at * m.get_aabb().get_center()).distance_to(_heart)      # Godot measures to each shape's own middle, the melting to the one they share
	var to := b.x - b.y / 2 - off_ if cast == S.SHADOW_CASTING_SETTING_SHADOWS_ONLY else b.x + b.y / 2 + (off_ if b.y > 0.0 else 0.0)
	S.instance_geometry_set_visibility_range(i, maxf(0.0, a.x - a.y / 2 - off_) if a.x > 0.0 else 0.0, to, 0.0, 0.0, S.VISIBILITY_RANGE_FADE_DISABLED)
	if a.y + b.y > 0.0 and cast != S.SHADOW_CASTING_SETTING_SHADOWS_ONLY: S.instance_geometry_set_shader_parameter(i, "melt", Vector4(a.x, a.y, b.x, b.y))
	if a.y + b.y > 0.0 and cast != S.SHADOW_CASTING_SETTING_SHADOWS_ONLY: S.instance_geometry_set_shader_parameter(i, "heart", at.affine_inverse() * _heart)
	if cast != S.SHADOW_CASTING_SETTING_SHADOWS_ONLY and tint != Color(1, 1, 1):
		S.instance_geometry_set_shader_parameter(i, "tint", Vector4(tint.r, tint.g, tint.b, 1.0))
	if _foot.x > 0.0: S.instance_geometry_set_shader_parameter(i, "foot", _foot)
	S.instance_set_extra_visibility_margin(i, 1.0)
	L.append(i)

## One of the many in one: drawn, or not while it stands near him by itself. Those that are drawn come first and the rest are not sent through the card at all (they lay 9 km under the ground until 2026-12-31, and by the market that was six million triangles a frame: Murdoch counted them). All of them are sent anew once a frame; to change one place in it would make the card wait.
func _far_show(g: int, on: bool) -> void:
	if g >= _mm_i.size() or _mm_i[g] < 0: return
	var m: Many = _many[_mm_i[g]]
	var j := _mm_j[g]
	if on == (j < m.up): return
	var i := m.up if on else m.up - 1
	m.up += 1 if on else -1
	if i != j:
		var h := m.own[i]
		m.own[i] = g
		m.own[j] = h
		_mm_j[g] = i
		_mm_j[h] = j
		for r in 16:
			var v := m.buf[i * 16 + r]
			m.buf[i * 16 + r] = m.buf[j * 16 + r]
			m.buf[j * 16 + r] = v
	_changed[m] = true

# ---------------------------------------------------------------- the shapes come in from the disk by themselves

## Every shape asked for, those of the kinds that stand nearest the place he starts at first.
func ask(x: float, z: float) -> void:
	var L := {}
	for key: int in _sq:
		var q: Square = _sq[key]
		var d := Vector2(q.x - x, q.z - z).length()
		for c in 4:
			for g: int in q.items[c]:
				var k: Kind = _list[kind_of[g]]
				if d < L.get(k, 1e9): L[k] = d
	var ks := L.keys()
	ks.sort_custom(func(a, b): return L[a] < L[b])
	for k: Kind in ks: _ask(k)
	_asked.reverse()

## Its shapes are sent for, those that are not here nor on their way.
func _ask(k: Kind) -> void:
	for l in _files(k):
		var n := "%s.%s" % l
		if _wanted.has(n) or Data._shapes.has(n): continue
		_wanted[n] = true
		var f := "res://shapes/%s.res" % n
		if ResourceLoader.exists(f):
			ResourceLoader.load_threaded_request(f)
			_asked.append([n, f])
		else: Data.mesh(l[0], l[1])      # there is none: the near one stands for it

static func _files(k: Kind) -> Array:
	var L := [[k.name, 0]]
	if k.lods > 1: L.append([k.name, 1])
	if k.tree or k.plain: L.append([k.far_name, "far"])
	return L

## True if any has come.
func _take_in() -> bool:
	var t0 := Time.get_ticks_usec()
	var came := false
	while _asked.size() and Time.get_ticks_usec() - t0 < 600:
		var a: Array = _asked[-1]
		var st := ResourceLoader.load_threaded_get_status(a[1])
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS: break
		_asked.pop_back()
		came = true
		if not Data._shapes.has(a[0]): Data._shapes[a[0]] = ResourceLoader.load_threaded_get(a[1])
	return came

## The kind's shapes are here; now: they are waited for. If not now they are sent for, should nobody have done so.
func _load(k: Kind, now := true) -> bool:
	for l in _files(k):
		if Data._shapes.has("%s.%s" % l): continue
		if not now:
			_ask(k)
			return false
		Data.mesh(l[0], l[1])
	k.ready = true
	return true

# ---------------------------------------------------------------- far off

## Trees and large things of every square, many in one; where the things themselves are made they lie out of sight.
func _far() -> void:
	_mm_i.resize(raw.size() / 16)
	_mm_i.fill(-1)
	_mm_j.resize(raw.size() / 16)
	var S := RenderingServer
	var groups := {}
	for k in _list:
		if k.far_name == "": continue
		if k.tree and k.name != k.far_name:
			k.far_k = float(box(k.name)[1][2]) / float(box(k.far_name)[1][2])
		for g in range(k.first, k.first + k.n):
			var i := floori(raw[g * 16 + 9] / SQ / BIG)
			var j := floori(raw[g * 16 + 11] / SQ / BIG)
			var key := [k.far_name, i, j]
			if not groups.has(key): groups[key] = PackedInt32Array()
			groups[key].append(g)
	for key: Array in groups:
		var L: PackedInt32Array = groups[key]
		var k: Kind = kinds.get(key[0], _list[kind_of[L[0]]])
		var buf := PackedFloat32Array()
		buf.resize(L.size() * 16)
		var low := Vector3.ONE * 1e9
		var top := Vector3.ONE * -1e9
		for j in L.size():
			var g := L[j]
			var a := g * 16
			var b := j * 16
			var kb := _list[kind_of[g]].far_k
			for r in 3:
				buf[b + r * 4] = raw[a + r] * kb
				buf[b + r * 4 + 1] = raw[a + 3 + r] * kb
				buf[b + r * 4 + 2] = raw[a + 6 + r] * kb
				buf[b + r * 4 + 3] = raw[a + 9 + r]
				buf[b + 12 + r] = raw[a + 12 + r]
			buf[b + 15] = 1.0
			var p := Vector3(raw[a + 9], raw[a + 10], raw[a + 11])
			low = low.min(p)
			top = top.max(p)
			_mm_i[g] = _many.size()
			_mm_j[g] = j
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = Data.mesh(key[0], "far" if k.tree or k.plain else mini(1, k.lods - 1))
		mm.instance_count = L.size()
		mm.buffer = buf
		mm.custom_aabb = AABB(low - Vector3(6, 3, 6), top - low + Vector3(12, 20, 12))
		var i := S.instance_create2(mm.get_rid(), _scene)
		S.instance_geometry_set_material_override(i, mats["farplain" if k.plain else "far" if k.tree else "farcrag" if k.mat == "crag" else "farrock" if k.mat == "rock" else "farlit" if k.mat in ["lit", "slim"] else "farhome" if k.mat == "home" else "farthing"].get_rid())
		S.instance_geometry_set_cast_shadows_setting(i, S.SHADOW_CASTING_SETTING_OFF)
		S.instance_geometry_set_visibility_range(i, 0.0, (1500.0 if k.tree else k.end) + (top - low).length() / 2, 0.0, 0.0, S.VISIBILITY_RANGE_FADE_DISABLED)
		var one_ := Many.new()
		one_.name = key[0]
		one_.mm = mm
		one_.rid = i
		one_.buf = buf
		one_.own = L
		one_.up = L.size()
		_many.append(one_)
		for g in L.duplicate():
			if off[g] != 0: _far_show(g, false)

func show_far(on: bool) -> void:
	_far_on = on
	for m in _many: RenderingServer.instance_set_visible(m.rid, on and m.up > 0)

## Under the ground nothing of the world above is drawn.
func show_all(on: bool) -> void:
	show_far(on)
	for g: int in rids:
		for r: RID in rids[g]: RenderingServer.instance_set_visible(r, on and off[g] == 0)

# ---------------------------------------------------------------- what stops a man

static var solids := []          ## [x, z, radius, top, bottom, name, number]: every round thing on every island
static var movers := []          ## the same for what goes about: folk, beasts, a boat. Whoever moves one changes its numbers; it is found wherever it is
static var walls := []           ## those within some forty metres of the eye, as [ax, az, bx, bz, thick, top, bottom, fence]
static var _cells := {}
static var _near := {}
static var _wall_cells := {}
static var _walls_near := {}
static var _slabs := {}

static func _key(x: float, z: float) -> int:
	return floori(x / 4.0) * 65536 + floori(z / 4.0)

static var turn := 0      ## goes up whenever something that stops a man is set down or taken away, or a thing is gone or there again

static func solid(q: Array) -> void:
	turn += 1
	solids.append(q)
	var k := _key(q[0], q[1])
	if not _cells.has(k): _cells[k] = []
	_cells[k].append(q)
	_stale(_near, k)

static func drop_solid(q: Array) -> void:
	turn += 1
	var k := _key(q[0], q[1])
	var L: Array = _cells.get(k, [])
	for i in L.size():
		if is_same(L[i], q):
			L.remove_at(i)
			break
	for i in range(solids.size() - 1, -1, -1):          # the list of them all is what a village's paths are laid round
		if is_same(solids[i], q):
			solids.remove_at(i)
			break
	_stale(_near, k)

static func is_solid(q: Array) -> bool:
	for s in _cells.get(_key(q[0], q[1]), []):
		if is_same(s, q): return true
	return false

static func _stale(cache: Dictionary, k: int) -> void:
	for a in range(-1, 2):
		for b in range(-1, 2): cache.erase(k + a * 65536 + b)

## What stands within a few metres of a place. (Read it only: the same list is handed out again.)
static func near(x: float, z: float) -> Array:
	var k := _key(x, z)
	var L = _near.get(k)
	if L == null:
		L = []
		for a in range(-1, 2):
			for b in range(-1, 2):
				var c = _cells.get(k + a * 65536 + b)
				if c: L.append_array(c)
		_near[k] = L
	var M: Array = L
	for q: Array in movers:
		if absf(q[0] - x) < 5.0 and absf(q[1] - z) < 5.0:
			if is_same(M, L): M = L.duplicate()
			M.append(q)
	return M

static func _wall_keys(w: Array) -> Dictionary:
	var L := {}
	var n := maxi(1, ceili(Vector2(w[2] - w[0], w[3] - w[1]).length() / 1.5))
	for i in n + 1: L[_key(lerpf(w[0], w[2], float(i) / n), lerpf(w[1], w[3], float(i) / n))] = true
	return L

static func add_wall(w: Array) -> void:
	for k: int in _wall_keys(w):
		if not _wall_cells.has(k): _wall_cells[k] = []
		_wall_cells[k].append(w)
		_stale(_walls_near, k)
	if it and Vector2(w[0] - it._seen.x, w[1] - it._seen.z).length() < 40.0: walls.append(w)

static func drop_wall(w: Array) -> void:
	for k: int in _wall_keys(w):
		var L: Array = _wall_cells.get(k, [])
		for i in L.size():
			if is_same(L[i], w):
				L.remove_at(i)
				break
		_stale(_walls_near, k)
	for i in walls.size():
		if is_same(walls[i], w):
			walls.remove_at(i)
			break

## The walls and fences within a few metres of a place. (Read it only.) One with a ninth number stops beasts and people; the player goes by the outline of what stands there (Tops).
static func walls_at(x: float, z: float) -> Array: return _wall_cells.get(_key(x, z), [])
static func walls_near(x: float, z: float) -> Array:
	var k := _key(x, z)
	var L = _walls_near.get(k)
	if L == null:
		var got := {}
		for a in range(-1, 2):
			for b in range(-1, 2):
				for w in _wall_cells.get(k + a * 65536 + b, []): got[w] = true
		L = got.keys()
		_walls_near[k] = L
	return L

## A wall's other end set elsewhere, as an open door's leaf: in the same row, so that whoever holds it sees it, and it is found again by its new place when it is taken away.
static func turn_wall(w: Array, x: float, z: float) -> void:
	var was := _wall_keys(w)
	w[2] = x
	w[3] = z
	var now := _wall_keys(w)
	for k: int in was:
		if now.has(k): continue
		var L: Array = _wall_cells.get(k, [])
		for i in L.size():
			if is_same(L[i], w):
				L.remove_at(i)
				break
		_stale(_walls_near, k)
	for k: int in now:
		if was.has(k): continue
		if not _wall_cells.has(k): _wall_cells[k] = []
		_wall_cells[k].append(w)
		_stale(_walls_near, k)

## Whether a step from a to b goes over the middle of a wall. What stands close to one can shove him, and once past its middle the wall itself pushed him on out
## (a stone at the foot of the cave's rock did so, and he stood in the black outside it): such a step is not taken at all.
static func through(ax: float, az: float, bx: float, bz: float, w: Array) -> bool:
	var ex: float = w[2] - w[0]
	var ez: float = w[3] - w[1]
	var from: float = (ax - w[0]) * ez - (az - w[1]) * ex
	var to: float = (bx - w[0]) * ez - (bz - w[1]) * ex
	if from * to >= 0.0: return false
	var u := from / (from - to)
	var L := ex * ex + ez * ez
	var t: float = (ax + (bx - ax) * u - w[0]) * ex + (az + (bz - az) * u - w[1]) * ez
	return t > -0.02 * L and t < 1.02 * L

## Every wall and fence that touches a stretch of ground.
static func walls_in(box: Rect2) -> Array:
	var got := {}
	for i in range(floori(box.position.x / 4.0), floori(box.end.x / 4.0) + 1):
		for j in range(floori(box.position.y / 4.0), floori(box.end.y / 4.0) + 1):
			for w in _wall_cells.get(i * 65536 + j, []): got[w] = true
	return got.keys()

static func _walls_here(x: float, z: float) -> void:
	var got := {}
	var k := _key(x, z)
	for a in range(-10, 11):
		for b in range(-10, 11):
			for w in _wall_cells.get(k + a * 65536 + b, []): got[w] = true
	walls = got.keys()

## A floor to stand on: {x0, x1, z0, z1, y}; jetties, lofts, rungs, benches. It may lie turned (a, as a room does: Houses.into) and slope (to: how high it is at z1; y then at z0).
static func add_slab(s: Dictionary) -> void:
	var b := Houses.box(s)
	for i in range(floori(b.position.x / 4.0), floori(b.end.x / 4.0) + 1):
		for j in range(floori(b.position.y / 4.0), floori(b.end.y / 4.0) + 1):
			var k := i * 65536 + j
			if not _slabs.has(k): _slabs[k] = []
			_slabs[k].append(s)

## How high a floor is at a place; INF beside it.
static func on_slab(s: Dictionary, x: float, z: float) -> float:
	if s.has("a"):
		var q := Houses.into(s, x, z)
		x = q.x
		z = q.y
	if x <= s.x0 or x >= s.x1 or z <= s.z0 or z >= s.z1: return INF
	return s.y if not s.has("to") else lerpf(s.y, s.to, (z - s.z0) / (s.z1 - s.z0))

## How high the highest floor stands that a man at height y can step on there, a house's own floor with it; -INF where there is none.
static func slab_at(x: float, z: float, y: float) -> float:
	var m := -INF
	for s: Dictionary in _slabs.get(_key(x, z), []):
		var h := on_slab(s, x, z)
		if h <= y + 0.5 and h > m: m = h
	var up := Houses.lift(x, z)
	return maxf(m, Land.height(x, z) + up) if up > 0.0 else m

## Whether what he stands on at height y is laid of stone: a wall's walk, a stone stair.
static func on_stone(x: float, z: float, y: float) -> bool:
	return _slabs.get(_key(x, z), []).any(func(s: Dictionary) -> bool: return s.has("stone") and absf(on_slab(s, x, z) - y) < 0.3)

# ---------------------------------------------------------------- what can be gathered

static var _grow := {}

static func _grow_in(d: Dictionary) -> void:
	var k := floori(d.x / 8.0) * 65536 + floori(d.z / 8.0)
	if not _grow.has(k): _grow[k] = []
	_grow[k].append(d)

## A new thing to gather, set down in play.
static func add_grow(d: Dictionary) -> Dictionary:
	grow.append(d)
	_grow_in(d)
	return d

static func grow_near(x: float, z: float, r: float) -> Array:
	var L := []
	for i in range(floori((x - r) / 8.0), floori((x + r) / 8.0) + 1):
		for j in range(floori((z - r) / 8.0), floori((z + r) / 8.0) + 1):
			for d: Dictionary in _grow.get(i * 65536 + j, []):
				if Vector2(d.x - x, d.z - z).length() < r: L.append(d)
	return L

# ---------------------------------------------------------------- plants give way where he builds

const SMALL := ["bush", "berryBush", "juniper", "fern", "tallGrass", "wildHerbs", "heather", "flower_", "reeds"]
static var _under := []

## Small plants are gone while a floor or a footing lies over them, and back when it is taken up. pieces: what he has built, each with k, x, y, z and a.
static func cover(pieces: Array) -> void:
	for g: int in _under: it._flag(g, 2, false)
	_under = []
	for p in pieces:
		if not _is(p.k, ["floor", "found", "stair", "skirt"]): continue
		var c := cos(p.a)
		var s := sin(p.a)
		for i in [-1, 0, 1]:
			for j in [-1, 0, 1]:
				if i and floori((p.x + i * 3.0) / SQ) == floori(p.x / SQ) or j and floori((p.z + j * 3.0) / SQ) == floori(p.z / SQ): continue
				var q := it._square(p.x + i * 3.0, p.z + j * 3.0)
				for g: int in q.items[0]:
					var dx := raw[g * 16 + 9] - float(p.x)
					var dz := raw[g * 16 + 11] - float(p.z)
					if absf(dx) > 3.0 or absf(dz) > 3.0 or off[g] & 2: continue
					var n: String = _list[kind_of[g]].name
					if not _is(n, SMALL): continue
					var h := 1.6 if n.contains("ush") or n.begins_with("juniper") else 1.15
					if p.k == "floorS": h -= 0.5
					var dy: float = p.y - raw[g * 16 + 10]
					if p.k.begins_with("skirt"):      # no bush through what covers the legs under a floor
						if dy < 5.6 and absf(dx * c - dz * s) < h and absf(dx * s + dz * c) < h * 0.4:
							it._flag(g, 2, true)
							_under.append(g)
						continue
					if absf(dx * c - dz * s) < h and absf(dx * s + dz * c) < h and dy < 1.7 and dy > -0.8:
						it._flag(g, 2, true)
						_under.append(g)

# ---------------------------------------------------------------- a shape by itself

## A single thing that moves: a tree on its way down, a trunk, what he holds.
func one(n: String, lod := 0) -> MeshInstance3D:
	if n.contains("+"):      # one laid over another, as the iron round a painted shield
		var under := one(n.get_slice("+", 0), lod)
		under.add_child(one(n.get_slice("+", 1), lod))
		return under
	var mi := MeshInstance3D.new()
	mi.mesh = Data.mesh(n, lod)
	mi.material_override = mats[_kind(n).mat]
	mi.extra_cull_margin = 4.0
	return mi

## A thing in a hand or on a back: it does not thin out when the eye comes near, as what stands in the way does.
func held(n: String) -> MeshInstance3D:
	var mi := one(n)
	mi.material_override = mats.held
	return mi

func _exit_tree() -> void:
	Glow.start_over()
	for g in rids:
		for r: RID in rids[g]: RenderingServer.free_rid(r)
	for m in _many: RenderingServer.free_rid(m.rid)
