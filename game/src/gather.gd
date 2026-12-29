class_name Gather
extends Node3D
## What the islands give. By hand it is his at once (Robin, 2026-12-28: instant); trees with the axe, stone with the pick.
## A tree shows every blow: the cut opens where he stands, chips fly, the trunk jolts and the crown sways, a billet splits off and is his. It comes down on a hinge,
## and where it lands the trunk breaks up and its wood comes to him: there are no logs to hunt with the axe. The yields are the flat game's; the blows are mine.

const TREE := {
	"pine": {"hp": 4.0, "wood": 11, "leaf": "needle", "bark": 0.27, "len": 1.9},
	"birch": {"hp": 3.0, "wood": 9, "leaf": "leaf", "bark": 0.17, "len": 1.7},
	"oak": {"hp": 5.0, "wood": 14, "leaf": "leaf", "bark": 0.27, "len": 1.6},
	"elm": {"hp": 6.0, "wood": 12, "it": "elmWood", "leaf": "leaf", "bark": 0.27, "len": 1.6},
	"oldPine": {"hp": 9.0, "wood": 6, "it": "timber", "fly": "timber", "leaf": "needle", "bark": 0.62, "len": 2.4, "big": true}}
const HP := {"wreck": 4.0}      ## stone: by its size (Quarry)
const STONE := ["rock", "crag", "boulder"]
const DAYS := {"tree": 4, "rock": 5, "crag": 5, "boulder": 5}     ## until it has grown again; litter, grass and berries by the next morning
## By hand: what E says, what it gives, how many, and what is seen coming to him.
const HAND := {
	"branch": ["Pick up", "wood", 1, "firewood"], "loose": ["Pick up", "stone", 1, "looseStone"], "grass": ["Pull the grass", "fiber", 3, "grassSheaf"],
	"bush": ["Strip the bush", "fiber", 3, "grassSheaf"], "berry": ["Pick the berries", "berries", 3, "berries"], "drift": ["Gather the driftwood", "wood", 2, "firewood"],
	"wreck": ["Pull a plank loose", "wood", 3, "firewood"], "flint": ["Pick up the flint", "flint", 2, "flint_1"], "flax": ["Pull the flax", "flax", 2, "grassSheaf"],
	"angelica": ["Cut the angelica", "angelica", 1, ""], "roseroot": ["Pick the roseroot", "roseroot", 1, ""], "shroom": ["Pick the mushrooms", "mushroom", 2, ""]}
const NO_WINTER := ["berry", "grass", "flax", "angelica", "roseroot"]   ## under the snow (Robin, 2026-10-23: no berries and no grass then)
const REACH := {"wreck": 4.4, "bush": 1.9, "berry": 1.9, "drift": 2.0}
const LABEL_Y := {"wreck": 1.3, "berry": 0.9, "bush": 0.9, "grass": 0.8}
const LONG := 6.4      ## how far out a falling tree's weight strikes
const CELL := 5.0

static var it: Gather
static var by_id := {}
static var _cells := {}
static var _off := {}       ## ids of what is gone now
static var _shakes: Array = []
static var _falls: Array = []
static var _breaks: Array = []   ## trunks on the ground, breaking up
static var _skins := {}     ## a tree's shape: its triangles, to find the bark

static func start(into: Node3D) -> void:
	it = Gather.new()
	into.add_child(it)
	by_id = {}
	_cells = {}
	_off = {}
	_shakes = []
	_falls = []
	_breaks = []
	_skins = {}
	Quarry.start()
	for g: Dictionary in Things.grow + Quarry.loose(Things.grow):
		g.id = int(g.id)
		_as_new(g)
		g.hp = TREE[g.sp].hp if g.k == "tree" else HP.get(g.k, 1.0)
		g.thing = Things.thing(g.q)
		if g.k in STONE: Quarry.measure(g)
		if g.k == "boulder" and g.x > Land.UNDER:      # the great stones in the north's cave are veins of copper (stair.gd)
			g.pay = "copperOre"
			g.stones = maxi(2, roundi(g.hp * 0.7))
		g.max = g.hp
		g.r = g.get("r", 0.4)
		g.after = Things.thing(g.alt) if g.has("alt") else null
		g.off = false
		by_id[g.id] = g
		var c := Vector2i(floori(g.x / CELL), floori(g.z / CELL))
		if not _cells.has(c): _cells[c] = []
		_cells[c].append(g)

## The list of what grows is read once and outlives a load: what the game before did to it is undone.
static func _as_new(g: Dictionary) -> void:
	if g.has("top"):
		for q in Things.near(g.x, g.z):
			if Vector2(q[0] - g.x, q[1] - g.z).length() < 0.3: q[3] = g.top
	for k in ["top", "cut", "cut_a", "cut_at", "bark", "paid", "lines"]: g.erase(k)

static func around(x: float, z: float, r: float) -> Array:
	var o := []
	for i in range(floori((x - r) / CELL), floori((x + r) / CELL) + 1):
		for j in range(floori((z - r) / CELL), floori((z + r) / CELL) + 1): o.append_array(_cells.get(Vector2i(i, j), []))
	return o

# ---- what is there and what is gone ----

static func _turn(g: Dictionary, off: bool) -> void:
	g.off = off
	var T: Variant = Things.it
	if g.k == "bush":
		T.move_thing(g.thing, g.thing.at * Transform3D(Basis.from_scale(Vector3(0.72, 0.5, 0.72)), Vector3.ZERO) if off else g.thing.at)
	else:
		T.show_thing(g.thing, not off)
		if g.after: T.show_thing(g.after, off)
	if off: _off[g.id] = true
	else:
		_off.erase(g.id)
		g.hp = g.max
	if g.k == "tree":   # what is left stands knee high
		for q in Things.near(g.x, g.z):
			if Vector2(q[0] - g.x, q[1] - g.z).length() < 0.3:
				if not g.has("top"): g.top = q[3]
				q[3] = g.y + 0.42 if off else g.top
	elif g.k in STONE:
		for q in Things.near(g.x, g.z):
			if Vector2(q[0] - g.x, q[1] - g.z).length() < 0.3:
				if not g.has("top"): g.top = q[3]
				q[3] = -99.0 if off else g.top
	if g.has("cut"):
		g.cut.queue_free()
		g.erase("cut")
	if not off: g.erase("paid")

static func gone(g: Dictionary) -> void:
	Play.S.gone[g.id] = Play.S.day.n
	_turn(g, true)

## After a load or a night: what is gone is hidden, what has grown again is there.
static func settle() -> void:
	for id in _off.keys():
		if not Play.S.gone.has(id): _turn(by_id[id], false)
	for id in Play.S.gone.keys():
		var g = by_id.get(id)
		if g == null: Play.S.gone.erase(id)
		elif g.k == "wreck": g.hp = g.max - Play.S.gone[id]
		elif not g.off: _turn(g, true)

## What has had its days comes back, but never while he stands by it.
static func regrow(p: Variant = null) -> void:
	for id in Play.S.gone.keys():
		var g = by_id.get(id)
		if g == null or g.k == "wreck" or p != null and Vector2(g.x - p.x, g.z - p.z).length() < 14.0: continue
		if Play.S.day.n - Play.S.gone[id] >= DAYS.get(g.k, 1) and not (DAYS.has(g.k) and _built_over(g)): Play.S.gone.erase(id)
	settle()

## No tree and no stone comes back up through a floor of his.
static func _built_over(g: Dictionary) -> bool:
	var r: float = maxf(1.0, g.r) + 1.2
	return Build.pieces.any(func(p): return absf(p.x - g.x) < r and absf(p.z - g.z) < r)

# ---- by hand ----

## The nearest thing for bare hands before him: {g, label, x, y, z, d} or null.
static func by_hand(h: Variant) -> Variant:
	var best = null
	var m := 1e9
	var f := Vector2(sin(h.yaw), cos(h.yaw))
	for g in around(h.p.x, h.p.z, 4.5):
		if g.off or not HAND.has(g.k) or g.k == "wreck" and g.hp <= 0.0: continue
		if Waters.season(Play.S.season) == "winter" and g.k in NO_WINTER: continue
		var to := Vector2(g.x - h.p.x, g.z - h.p.z)
		var d := to.length()
		if d > REACH.get(g.k, 1.75) or absf(g.y - h.p.y) > 2.0: continue
		var k := d - to.dot(f) / maxf(0.01, d) * 0.7 + (2.4 if g.k == "wreck" else 0.0)
		if k < m:
			m = k
			best = g
	if best == null: return null
	var w := _at(best, h)
	return {"g": best, "label": HAND[best.k][0], "x": w.x, "y": best.y + LABEL_Y.get(best.k, 0.35), "z": w.z, "d": m}

## The wreck is long: he takes from it where he stands.
static func _at(g: Dictionary, h: Variant) -> Vector3:
	return Vector3((g.x + h.p.x) / 2.0, h.p.y + 0.9, (g.z + h.p.z) / 2.0) if g.k == "wreck" else Vector3(g.x, g.y + 0.15, g.z)

## Taken at once: it is in the bag before his hand is back.
static func take(g: Dictionary, h: Variant) -> void:
	var H: Array = HAND[g.k]
	if g.off or not Play.room(H[1]): return
	var n: int = H[2] + (1 if g.k != "wreck" and Play.S.runes.get("ar") else 0)
	var w := _at(g, h)
	if g.k == "wreck":
		g.hp -= 1.0
		Play.S.gone[g.id] = int(g.max - g.hp)
		Snd.say("break", 0.9)
		Bits.burst("chip", w, 12)
	else:
		gone(g)
		if g.k in ["bush", "berry", "grass", "flax", "angelica", "roseroot"]: Snd.say("pickbush", 0.6)
		else: Snd.say({"stone": "rock", "flint": "rock", "wood": "thud"}.get(H[1], "take"), 0.45, 1.3)
		if g.k in ["bush", "berry", "grass", "flax", "angelica"]: Bits.burst("leaf", w + Vector3(0, 0.4, 0), 9, 0.6)
	if H[3]: Bits.it.to_him(H[3], w, func(): pass)
	Play.give(H[1], n)
	Play.did("took:" + g.k)
	Runes.picked(g.k)
	if g.k == "flax": Ch1.flax_pulled(g)
	# his hand goes out as he walks on; it never holds him
	if h.one.is_empty() and not h.heavy: h.act("interact", {"from": 0.43, "to": 0.80, "dur": 0.34, "hit": 2.0, "soft": true, "body": 0.0, "chest": 0.45, "slow": 1.0})

# ---- with a tool ----

static func is_axe(t: Variant) -> bool: return t != null and Play.hand_kind_of(t) == "axe"
static func is_pick(t: Variant) -> bool: return t != null and Play.hand_kind_of(t) == "pick"

## What the tool in his hand would strike: a tree or a stone, picked generously, since he turns and steps to it himself.
static func before(h: Variant, yaw: float, tool: Variant = null) -> Variant:
	var best = null
	var m := 1e9
	var f := Vector2(sin(yaw), cos(yaw))
	var pick := is_pick(tool)
	for g in around(h.p.x, h.p.z, 6.0):
		if g.off or g.k != "tree" and not g.k in STONE: continue
		var to := Vector2(g.x - h.p.x, g.z - h.p.z)
		var d := maxf(0.01, to.length())
		if d > 7.0 or absf(g.y - h.p.y) > 4.0: continue
		var r: float = TREE[g.sp].bark if g.k == "tree" else Quarry.face(g, h) if g.k != "rock" else g.r
		var a := to.dot(f) / d
		if d - r > 2.1 or a < 0.25 and d - r > 0.7: continue
		var k := d - r - a * 1.3 + (0.0 if (g.k == "tree") != pick else 1.0)   # the axe looks for trees first, the pick for stone
		if k < m:
			m = k
			best = g
	return best

## A blow lands on it. Gives what was struck ("wood", "stone"), "dull" if the tool does not bite, null if there was nothing.
static func strike(g: Variant, tool: Variant, h: Variant, k := 1.0) -> Variant:
	if g == null or g.off: return null
	if g.k == "hard": return Quarry.ring(g, h)
	if g.k == "door": return WaysIn.struck(g, tool, h)
	if tool:
		k *= Play.ITEM[tool].get("pw", 1.0)
	var from := atan2(h.p.x - g.x, h.p.z - g.z)
	return _chop(g, tool, h, k, from) if g.k == "tree" else _hew(g, tool, h, k, from)

static func _chop(g: Dictionary, tool: Variant, h: Variant, k: float, from: float) -> String:
	var T: Dictionary = TREE[g.sp]
	var s := Vector3(sin(from), 0, cos(from))
	var bark: float = g.get("bark", T.bark)
	var bite := Vector3(g.x, g.y + 0.95, g.z) + s * bark
	if not is_axe(tool) or g.sp == "oldPine" and tool == "stoneAxe":
		Snd.say("block" if tool else "thud", 0.5)
		_shake(g, 0.3, from)
		if is_axe(tool):
			Bits.burst("chip", bite, 3)
			UI.note("Stone only bruises it")
		elif tool == null or is_pick(tool): Play.need("axe")
		return "dull"
	g.hp -= k
	var worn := clampf(1.0 - g.hp / g.max, 0.0, 1.0)
	var last: bool = g.hp <= 0.0
	if not g.has("cut"):
		g.cut_a = from
		g.bark = _bark(g, from, T.bark * g.thing.at.basis.get_scale().x)
		g.cut = Things.it.one("notch")
		it.add_child(g.cut)
		g.cut.set_instance_shader_parameter("tint", Vector4(1.55, 1.5, 1.4, 1))   # fresh wood, light in the shade too
	_open(g, worn)
	Snd.say("chop", 1.0, 0.94 + worn * 0.16)
	if worn > 0.55 and worn - k / g.max <= 0.55 and not last: Snd.at("creaktree", Vector3(g.x, g.y + 3.0, g.z), 1.0)      # once, as it begins to give
	_shake(g, 1.0 + worn * 0.8, from)
	Fight.hold(0.11 if last else 0.06)
	Bits.burst("chip", bite, 20 if last else 16, 0.05, 1.15, s * 2.2 + Vector3(0, 0.8, 0))
	Bits.burst("dust", bite, 3, 0.2, 0.5, s)
	Bits.burst(T.leaf, Vector3(g.x, g.y + 4.2, g.z), int(8 + 10 * worn), 2.6)
	if last:
		Fight.press(false)      # it goes: he stands and sees it fall, he does not swing on into the air
		_fell(g, h)
	elif not T.has("big"):
		g.paid = g.get("paid", 0) + 1
		_pay(g.sp, bite + s * 0.1, 0.0)
	return "wood"

## The cut opens with every blow, on the bark where he struck first.
static func _open(g: Dictionary, worn: float) -> void:
	var s := 0.85 + 0.95 * worn
	var R: float = g.bark
	var w := 0.125 * minf(s, R * 6.4)
	var deep := maxf(0.4, (R - sqrt(maxf(0.0, R * R - w * w)) + 0.010) / 0.036)
	var dir := Vector3(sin(g.cut_a), 0, cos(g.cut_a))
	g.cut.transform = Transform3D(Basis(Vector3.UP, g.cut_a - PI / 2.0) * Basis.from_scale(Vector3(deep, s, w / 0.125)), Vector3(g.x, g.y + 0.92, g.z) + dir * R)
	g.cut_at = g.cut.transform

## Where the bark is on that side at the height of the cut: a trunk leans and swells, so it is looked for on the shape itself.
static func _bark(g: Dictionary, a: float, or_else: float) -> float:
	var name: String = g.thing.name
	if not _skins.has(name): _skins[name] = Data.mesh(name, 0).generate_triangle_mesh()
	var skin: TriangleMesh = _skins[name]
	if skin == null: return or_else
	var into: Transform3D = g.thing.at.affine_inverse()
	var dir := Vector3(sin(a), 0, cos(a))
	var hit := []
	for y in [0.84, 0.92, 1.0]:
		var from := Vector3(g.x, g.y + y, g.z) + dir * 1.1
		var q := skin.intersect_ray(into * from, (into.basis * -dir).normalized())
		if not q.is_empty():
			var d: float = 1.1 - (g.thing.at * q.position).distance_to(from)
			if d > 0.04 and d < or_else * 2.0: hit.append(d)
	if hit.is_empty(): return or_else
	hit.sort()
	return hit[hit.size() / 2]

static func _pay(sp: String, at: Vector3, wait: float) -> void:
	var what: String = TREE[sp].get("it", "wood")
	Bits.it.to_him(TREE[sp].get("fly", "firewood"), at, func():
		Play.give(what, 1)
		Snd.say("lay", 0.35, 1.3), wait)

static func _hew(g: Dictionary, tool: Variant, h: Variant, k: float, from: float) -> String:
	var s := Vector3(sin(from), 0, cos(from))
	var B := Quarry.bite(g, h)
	var bite: Vector3 = B[0] + B[1] * 0.04
	if not is_pick(tool):
		Snd.say("rock", 0.4, 1.4)
		Bits.burst("spark", bite, 6)
		Play.need("pick")
		return "dull"
	g.hp -= k
	var last: bool = g.hp <= 0.0
	var worn := clampf(1.0 - g.hp / g.max, 0.0, 1.0)
	Snd.say("rock", 1.0, (0.95 + 0.15 * worn) * clampf(1.12 - g.size * 0.06, 0.85, 1.05))
	_shake(g, 0.35 / maxf(1.0, g.size), from)
	Fight.hold(0.10 if last else 0.055)
	Bits.burst("stone", bite, 16, 0.1, 1.1, s * 2.0)
	Bits.burst("spark", bite, 6)
	Bits.burst("dust", bite, 5, 0.3, 0.8, s)
	if last:
		var left: int = g.stones - g.get("paid", 0)
		Quarry.burst(g, h, left)
		gone(g)
		g.erase("paid")
		Play.did("broke:" + g.k)
		return "stone"
	Quarry.crack(g, B[0], B[1], worn)
	var due := roundi(g.stones * 0.62 * worn) - int(g.get("paid", 0))      # some of it comes as he goes, the rest when it breaks
	g.paid = g.get("paid", 0) + maxi(0, due)
	for i in due: _stone(bite, i * 0.06, g.get("pay", "stone"))
	return "stone"

static func _stone(at: Vector3, wait: float, what := "stone") -> void:
	Bits.it.to_him("looseStone" if what == "stone" else what, at, func(): Play.give(what, 1), wait)

# ---- a jolt from the blow, and the slow sway after it ----

static func _shake(g: Dictionary, k: float, a: float) -> void:
	for s in _shakes:
		if s.g == g:
			s.t = 0.0
			s.k = k
			s.a = a
			return
	_shakes.append({"g": g, "t": 0.0, "k": k, "a": a})

## A charging boar runs into a tree: `solid` is what he struck. Tells whether it was one.
static func bump(solid: Array, yaw: float) -> bool:
	for g in around(solid[0], solid[1], 1.0):
		if g.k == "tree" and not g.off and Vector2(g.x - solid[0], g.z - solid[1]).length() < 0.3:
			_shake(g, 2.0, yaw)
			Bits.burst(TREE[g.sp].leaf, Vector3(g.x, g.y + 4.0, g.z), 18, 2.8)
			return true
	return false

static func _sway(dt: float) -> void:
	for i in range(_shakes.size() - 1, -1, -1):
		var s: Dictionary = _shakes[i]
		var g: Dictionary = s.g
		s.t += dt
		if g.off or s.t > 1.5:
			if not g.off:
				Things.it.move_thing(g.thing, g.thing.at)
				if g.has("cut"): g.cut.transform = g.cut_at
			_shakes.remove_at(i)
			continue
		var w: float = (sin(s.t * 52.0) * exp(-s.t * 15.0) * 0.016 + sin(s.t * 12.0) * exp(-s.t * 2.8) * 0.017) * s.k
		var B := Basis(Vector3(cos(s.a), 0, -sin(s.a)), -w)
		var at := Vector3(g.x, g.y, g.z)
		var move := Transform3D(B, at - B * at)
		Things.it.move_thing(g.thing, move * g.thing.at)
		if g.has("cut"): g.cut.transform = move * g.cut_at

# ---- a tree that comes down: a weight on a hinge, slow at first, then ever faster, brushing what stands by it, until its crown or its trunk meets the ground ----

static func _fell(g: Dictionary, h: Variant) -> void:
	var a := atan2(g.x - h.p.x, g.z - h.p.z) + (randf() - 0.5) * 0.4
	# a slope draws it a little its own way
	var gx := Land.height(g.x - 1.5, g.z) - Land.height(g.x + 1.5, g.z)
	var gz := Land.height(g.x, g.z - 1.5) - Land.height(g.x, g.z + 1.5)
	a = atan2(sin(a) + gx * 0.35, cos(a) + gz * 0.35)
	var m := Things.it.one(g.thing.name)
	it.add_child(m)
	m.transform = g.thing.at
	m.set_instance_shader_parameter("tint", Vector4(g.thing.tint.r, g.thing.tint.g, g.thing.tint.b, 1))
	m.set_instance_shader_parameter("foot", Vector4(-0.46, TREE[g.sp].bark * 1.15, 0, 0))   # the roots stay in the ground, with the stump
	Snd.say("crack", 1.0)
	Snd.at("fall", Vector3(g.x, g.y + 3.0, g.z), 0.8)
	gone(g)
	Play.did("felled:" + g.sp)
	var s := sin(a)
	var c := cos(a)
	var by: float = g.y + 0.35
	var end := 1.95   # where the crown lies on the ground
	for q in [[2.2, 0.16], [3.6, 0.35], [5.0, 0.80], [6.2, 0.75]]:
		var x: float = g.x + s * q[0]
		var z: float = g.z + c * q[0]
		end = minf(end, PI / 2.0 - atan2(maxf(Land.height(x, z), Waves.level(x, z) - 0.4) + q[1] - by, q[0]))
	_falls.append({"g": g, "m": m, "a": a, "an": 0.05, "w": 0.10, "end": maxf(0.9, end), "hits": 0, "rest": 0.0, "base": 0.0, "by": by, "met": []})

static func _crash(f: Dictionary, w: float) -> void:
	var g: Dictionary = f.g
	var k := minf(1.0, w / 2.0)
	Wild.startle()
	Snd.cut("fall")
	Snd.at("crash" if f.hits == 1 else "thud", Vector3(g.x + sin(f.a) * 4.5, g.y, g.z + cos(f.a) * 4.5), 0.95 * k, 1.0 if f.hits == 1 else 0.65)
	for i in 10:
		var d := 1.2 + i * 0.8
		var x: float = g.x + sin(f.a) * d
		var z: float = g.z + cos(f.a) * d
		var y := Land.height(x, z)
		var top := maxf(y, Waves.level(x, z))
		Bits.burst("dust", Vector3(x, top + 0.15, z), int(6 * k), 1.3, 1.5)
		if i > 2: Bits.burst(TREE[g.sp].leaf, Vector3(x, top + 0.7, z), int(10 * k), 2.6, 1.5)
		if y < -0.1: Bits.splash(x, z, 1.3 * k)

## Whether something stands under it as it comes: -1 or 1 for the side, 0 if not.
static func _under(f: Dictionary, x: float, y: float, z: float, tall: float, r: float) -> float:
	var dx: float = x - f.g.x
	var dz: float = z - f.g.z
	var d := dx * sin(f.a) + dz * cos(f.a)
	var q := dx * cos(f.a) - dz * sin(f.a)
	if d > 0.4 and d < LONG + 0.6 and absf(q) < r and f.by + cos(f.an) * d / maxf(0.05, sin(f.an)) < y + tall: return -1.0 if q < 0.0 else 1.0
	return 0.0

## He is swept aside, a beast is struck down, another tree is brushed.
static func _sweep(f: Dictionary) -> void:
	var g: Dictionary = f.g
	var s := sin(f.a)
	var c := cos(f.a)
	var h = Main.it.hero
	if not f.met.has(h) and not h.fixed and not h.down:
		var q := _under(f, h.p.x, h.p.y, h.p.z, 1.8, 0.75)
		if q != 0.0:
			f.met.append(h)
			h.shove = Vector3(c * q * 9.0, 0, -s * q * 9.0)
			Snd.say("hurt", 0.6)
			if not h.heavy: h.act("hit", {"from": 0.05, "to": 0.75, "dur": 0.42, "hit": 2.0, "k": 30.0, "slow": 0.5})
	for b in Beasts.list:
		if not b.alive or f.met.has(b) or _under(f, b.x, b.y, b.z, b.K.tall, 0.9) == 0.0: continue
		f.met.append(b)
		b.hurt(45.0, {"x": b.x - s, "z": b.z - c}, 1.4, {"him": true})     # his tree, his kill
	for o in around(g.x + s * 3.0, g.z + c * 3.0, 4.5):
		if o.k != "tree" or o.off or f.met.has(o): continue
		var dx: float = o.x - g.x
		var dz: float = o.z - g.z
		var d := dx * s + dz * c
		var q := absf(dx * c - dz * s)
		if d > 0.8 and d < LONG and q < 1.7 and f.by + cos(f.an) * d / maxf(0.05, sin(f.an)) < o.y + 6.0:
			f.met.append(o)
			_shake(o, 2.6 - q * 0.8, f.a + PI)
			Bits.burst(TREE[o.sp].leaf, Vector3(o.x, o.y + 3.6, o.z), 16, 2.6)
			Snd.at("bush", Vector3(o.x, o.y + 3.0, o.z), 1.3, 0.7)
			f.w *= 0.72 + q * 0.12

static func _fall(f: Dictionary, dt: float) -> bool:
	var g: Dictionary = f.g
	var T: Dictionary = TREE[g.sp]
	var s := sin(f.a)
	var c := cos(f.a)
	var n := maxi(1, ceili(dt / 0.008))
	var h := dt / n
	for i in n:
		f.w += (2.15 * sin(f.an) - 0.10 * f.w * f.w) * h
		f.an += f.w * h
		if f.an <= f.end: continue
		f.an = f.end
		if f.w > 0.25:
			f.hits += 1
			if f.hits < 3: _crash(f, f.w * (0.7 if f.hits > 1 else 1.0))
			f.w *= -0.24
		else: f.w = 0.0
	if f.hits:   # the stump lets go of the butt as the crown strikes
		f.rest += dt
		f.base = minf(1.0, f.base + dt * 5.0)
	_sweep(f)
	var drop: float = f.by - (Land.height(g.x + s * 0.5, g.z + c * 0.5) + 0.16)
	var up: float = -drop * f.base * f.base * 0.55 + sin(PI * f.base) * 0.10
	var foot := Vector3(g.x, f.by, g.z)
	var now := foot + Vector3(s * 0.35 * f.base, up, c * 0.35 * f.base)
	var B := Basis(Vector3(c, 0, -s), f.an)
	f.m.transform = Transform3D(B, now - B * foot) * g.thing.at
	if f.an > 0.35 and not f.hits and randf() < dt * 30.0 * f.w:
		var d := 2.0 + randf() * 4.0
		Bits.burst(T.leaf, Vector3(g.x + s * d * sin(f.an), f.by + d * cos(f.an), g.z + c * d * sin(f.an)), 3, 2.0)
	if f.rest < 1.05: return false
	_part(f, now, Vector3(s * sin(f.an), cos(f.an), c * sin(f.an)))
	return true

## It lies: the crown flies apart in leaves, the trunk is in lengths, and one after another they split and come to him.
static func _part(f: Dictionary, butt: Vector3, way: Vector3) -> void:
	var g: Dictionary = f.g
	var T: Dictionary = TREE[g.sp]
	f.m.queue_free()
	Snd.at("break", butt + way * 2.0, 0.7, 1.1)
	for k in 6:
		var d := 2.0 + k * 0.9
		var x: float = g.x + sin(f.a) * d
		var z: float = g.z + cos(f.a) * d
		Bits.burst(T.leaf, Vector3(x, Land.height(x, z) + 0.7, z), 10, 2.4)
	var left: int = T.wood - g.get("paid", 0)
	g.erase("paid")
	var z_ := way.normalized().cross(Vector3.UP).normalized()
	var turn := Basis(way.normalized(), z_.cross(way.normalized()), z_)
	for k in 3:
		var at: Vector3 = butt + way * (0.45 + (k + 0.5) * (T.len + 0.06))
		at.y = maxf(at.y, maxf(Land.height(at.x, at.z), Waves.level(at.x, at.z) - 0.1) + T.bark * 0.7)
		var m: MeshInstance3D = Things.it.one("trunk_" + g.sp if g.sp != "oldPine" else "bigLog")
		var box := m.mesh.get_aabb()   # the shape lies along x
		it.add_child(m)
		var fat := (0.8 if g.sp == "oldPine" else 1.0)
		m.transform = Transform3D(turn * Basis.from_scale(Vector3(T.len / box.size.x, fat, fat)), at)
		m.position -= m.basis * box.get_center()
		_breaks.append({"m": m, "at": at, "way": way, "t": 0.30 + k * 0.22, "n": left / 3 + (1 if k < left % 3 else 0), "sp": g.sp, "len": T.len})

static func _split(b: Dictionary) -> void:
	b.m.queue_free()
	Snd.at("chop", b.at, 0.7, 1.15)
	Bits.burst("chip", b.at, 16, 0.9, 1.0)
	Bits.burst("dust", b.at, 5, 1.0)
	for i in b.n: _pay(b.sp, b.at + b.way * ((i + 0.5) / b.n - 0.5) * b.len + Vector3(0, 0.15, 0), i * 0.05)

static func tick(dt: float) -> void:
	if dt <= 0.0 or it == null: return
	_sway(dt)
	Quarry.tick(dt)
	for i in range(_falls.size() - 1, -1, -1):
		if _fall(_falls[i], dt): _falls.remove_at(i)
	for i in range(_breaks.size() - 1, -1, -1):
		_breaks[i].t -= dt
		if _breaks[i].t <= 0.0:
			_split(_breaks[i])
			_breaks.remove_at(i)

## Whether a tree or a stone is on its way down or breaking up (tests wait for it).
static func busy() -> bool: return not _falls.is_empty() or not _breaks.is_empty() or Quarry.busy()
