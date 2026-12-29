class_name RaidLoot
extends RefCounted
## What a guarded place has, and how it comes away (docs/raid-3d.md, "Loot"). Two kinds: a chest or a hiding place one opens, with small things for the bag; and great things, which are carried in the arms, slowly and
## without a weapon, to the ship. Everything has a worth, counted in silver's weight, and only what is aboard when he sails counts.

## Great things. n: what it is called; model; worth; two: it takes two; at: where it lies in his arms, turn
const GREAT := {
	"chest": {"n": "the chest", "model": "chest", "worth": 14, "at": Vector3(0, 0.92, 0.36), "s": 0.78, "two": true},
	"barrel": {"n": "the barrel", "model": "barrel", "worth": 7, "at": Vector3(0, 0.66, 0.41), "s": 0.80},
	"sack": {"n": "the sacks", "model": "sackPile", "worth": 6, "at": Vector3(0, 0.95, 0.38), "s": 0.52},
	"crate": {"n": "the crate", "model": "crate2", "worth": 8, "at": Vector3(0, 0.95, 0.40), "s": 0.62},
	"bale": {"n": "the cloth", "shape": "bale", "half": 0.43, "worth": 9, "at": Vector3(0, 0.92, 0.42), "s": 0.78},
	"ham": {"n": "the hams", "shape": "ham", "half": 0.42, "worth": 6, "at": Vector3(0, 0.66, 0.36), "s": 0.95},
	"cross": {"n": "the cross", "shape": "cross", "half": 0.24, "worth": 20, "at": Vector3(0, 0.78, 0.36), "s": 0.95, "up": 0.91},
	"bell": {"n": "the bell", "model": "bell", "half": 0.10, "worth": 16, "at": Vector3(0, 0.86, 0.36), "s": 2.7, "up": 1.72, "two": true}}
## What a small thing is worth. Silver is one; what a man keeps for himself is not counted; what the bag does not know yet (Goods, Earl) is only counted.
const WORTH := {"jarlSword": 0, "jarlHelm": 0, "jarlCoat": 0, "jarlCloak": 0, "spectacleHelm": 0, "waveSword": 0, "crestedHelm": 0, "silver": 1, "copperBar": 3, "ironBar": 5, "smokedFish": 1, "flint": 0, "leather": 1, "salt": 2}
const SIGHT := 2.2                ## how near one opens or lifts a thing

## A chest or a hiding place: {at: Vector3, label, in: {it: n}, open, node: what is seen, hidden}
static var chests: Array = []
## Great things that lie about, are carried or are stowed: {k, at: Vector3, yaw, node, by: null, "hero" or the Wits who has it, stowed}
static var great: Array = []
static var ship: Variant = null   ## where his ship lies: {at: Vector3, r}
static var got := {}              ## small things he has taken here and has on him: {it: n}
static var safe := {}             ## and those that are aboard

static func start() -> void:
	chests = []
	great = []
	ship = null
	got = {}
	safe = {}
	_lost = 0

static func chest(at: Vector3, label: String, inside: Dictionary, o := {}) -> Dictionary:
	var c := {"at": at, "label": label, "in": inside, "open": false, "node": null}.merged(o)
	if c.has("shape"):
		c.node = RaidDress.shape(c.shape) if c.shape != "chest" else Fig.thing("chest")
		if c.node:
			Main.it.add_child(c.node)
			c.node.position = at
			c.node.rotation.y = c.get("yaw", 0.0)
	chests.append(c)
	return c

static func lay(k: String, at: Vector3, yaw := 0.0) -> Dictionary:
	at.y += float(GREAT[k].get("up", 0.0))      # on the altar; under its beam
	var g := {"k": k, "at": at, "yaw": yaw, "by": null, "stowed": false, "node": RaidDress.shape(GREAT[k].shape) if GREAT[k].has("shape") else Fig.thing(GREAT[k].model)}
	great.append(g)
	if g.node:
		Main.it.add_child(g.node)
		_put(g)
	return g

static func _put(g: Dictionary) -> void:
	if g.node == null: return
	g.node.scale = Vector3.ONE * GREAT[g.k].s
	g.node.position = g.at
	g.node.rotation = Vector3(0, g.yaw, 0)

## What the whole place is worth, what is aboard, and what he has in the bag from here.
static func wealth() -> int:
	var n := 0
	for g: Dictionary in great: n += int(GREAT[g.k].worth)
	for c: Dictionary in chests: n += value(c.in)
	return n + value(got) + value(safe) + _lost
static func value(d: Dictionary) -> int:
	var n := 0
	for it: String in d: n += int(WORTH.get(it, 1)) * int(d[it])
	return n
static func home() -> int:
	var n := value(got) + value(safe)
	for g: Dictionary in great: if g.stowed: n += int(GREAT[g.k].worth)
	return n
## Of small things, by what they are.
static func small() -> Dictionary:
	var o := safe.duplicate()
	for it: String in got: o[it] = int(o.get(it, 0)) + int(got[it])
	return o
static func taken() -> bool: return home() > 0

# ---------------------------------------------------------------- in his arms

static func held() -> Variant:
	for g: Dictionary in great: if g.by is String and g.by == "hero": return g
	return null

## What takes two he drags alone, at little more than half the pace; with one of his fellows at the other end he goes as with the rest.
const ALONE := 0.56
static func drag() -> float:
	var g: Variant = held()
	return ALONE if g != null and GREAT[g.k].has("two") and not Fellow.at_the_other_end() else 1.0

## How his hands lie on it, one at each end, for hero.gd; as Ways.LOAD has them for a villager with a basket.
static func hands() -> Dictionary:
	var g: Dictionary = GREAT[held().k]
	var x := half(g)
	return {"R": _led(-x, g.at), "L": _led(x, g.at)}
## Half its width as it is carried: where the hands are.
static func half(g: Dictionary) -> float:
	if g.has("half"): return g.half * g.s - 0.02
	var B: Array = Things.box(g.model)
	return (B[1][0] - B[0][0]) / 2.0 * g.s - 0.03
## As Ways.led; written out here, for src/ways.gd must not be loaded by way of src/fight.gd (its tables read those of src/strokes.gd).
static func _led(x: float, at: Vector3) -> Dictionary:
	return {"p": Vector3(x, at.y + 0.14, at.z), "y": Vector3.UP, "x": Vector3.BACK, "e": Vector3(signf(x) * 0.7, -0.75, -0.2), "k": 14.0}

static func lift(g: Dictionary) -> void:
	if held() != null or g.stowed or g.by != null or Fight.carrying() != null: return
	g.by = "hero"
	Snd.at("loot_heavy", g.at, 1.0)
	Fight._burden(true)

static func set_down() -> void:
	var g: Variant = held()
	if g == null: return
	var h: Hero = Main.it.hero
	g.by = null
	g.at = h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 0.7
	g.at.y = maxf(Frost.bed(g.at.x, g.at.z), Build.deck(g.at.x, g.at.z, h.p.y))
	g.yaw = h.yaw
	_put(g)
	Fight._burden(false)

static func stow() -> void:
	var g: Variant = held()
	if g == null or not at_ship(): return
	g.by = null
	g.stowed = true
	_under_deck(g.k)
	if g.node: g.node.visible = false
	Snd.at("loot_heavy", ship.at, 0.9)
	Fight._burden(false)

## By another's hands: one of his fellows'.
static func stowed(g: Dictionary) -> void:
	g.by = null
	g.stowed = true
	_under_deck(g.k)
	if g.node: g.node.visible = false
	Snd.at("loot_heavy", ship.at, 0.9)

# ---------------------------------------------------------------- in his ship, and what it is at home

## What a great thing holds, when it is carried ashore again and opened.
const HOLDS := {"chest": {"silver": 14}, "barrel": {"smokedFish": 6, "salt": 3}, "sack": {"apple": 9}, "crate": {"copperBar": 3}, "bale": {"cloth": 6}, "ham": {"roastBoar": 5}, "cross": {"silver": 20}, "bell": {"bell": 1}}
const HEAP := {"chest": "chest", "barrel": "barrel", "sack": "sackPile", "crate": "crate2", "bale": "sackPile", "ham": "sackPile", "cross": "crate2", "bell": "crate2"}      ## how it looks among her cargo

static func _under_deck(k: String) -> void:
	if Grounds.on() or Ship.at() == null: return
	Ship.at().rec.get_or_add("loot", []).append(k)
	_heap()

## He fell alone: they have been aboard for what was theirs.
static func given_back() -> void:
	var c: Variant = Ship.at()
	for g: Dictionary in great:
		if g.stowed and c != null: c.rec.get("loot", []).erase(g.k)
		g.stowed = false
	for it: String in safe: if Play.ITEM.has(it): Play.pay({it: mini(Play.count(it), int(safe[it]))})      # and for the small things under her deck
	safe = {}
	for q: Dictionary in chests: q.open = false
	if c != null: _heap()

static func _heap() -> void: Ship.hold(Ship.at().rec.get("loot", []).map(func(k: String) -> String: return HEAP[k]))

## He sails: what one of his fellows was just carrying down to the ship is aboard too.
static func all_aboard() -> void:
	for g: Dictionary in great: if g.by is Fellow and ship != null and g.at.distance_to(ship.at) < 12.0: stowed(g)

## At his ship, wherever nobody is after him: what lies in her is brought ashore and opened, all of it at once.
static func _unload(add: Callable, p: Vector3) -> void:
	var c: Variant = Ship.at()
	if Grounds.on() or c == null or Raid.here != "" or c.rec.get("loot", []).is_empty() or Vector2(c.x - p.x, c.z - p.z).length() > c.M.L * 0.5 + 4.0: return
	var q: Vector2 = c.beside(0.0, 0.0)
	if Waters.at_home() or _by_market(c): add.call("Bring the loot ashore", q.x, c.y + 1.4, q.y, -3.5, _ashore.bind(c))      # before he goes aboard again

## By a quay where somebody buys and sells (Wayne, QA: Onund wants to hear how it went, the market lies on the way to him, and the silver could not be had out of the chest before he had sailed home). Never on a beach he has robbed.
const QUAYS := {"south": "inn", "north": "oddny.floor"}
static func _by_market(c: Variant) -> bool:
	var m: Array = Waters.it.marks.get(QUAYS.get(Waters.now, ""), [])
	return not m.is_empty() and Vector2(c.x - m[0], c.z - m[1]).length() < 150.0

static func _ashore(c: Variant) -> void:
	var all := {}
	for k: String in c.rec.loot: for it: String in HOLDS[k]: all[it] = int(all.get(it, 0)) + int(HOLDS[k][it])
	c.rec.loot = []
	Ship.hold([])
	Snd.at("loot_heavy", Main.it.hero.p, 1.0)
	Main.it.hero.act("pickup", {"track": "pick", "dur": 0.9, "hit": 0.6, "k": 12.0, "root": true})
	for it: String in all: if Play.ITEM.has(it): Play.give(it, all[it])
	Play.save()

## He fell: what he had on him from here is gone, what is aboard is not.
static var _lost := 0
static func lose_what_he_has() -> void:
	set_down()
	_lost += value(got)
	for it: String in got: if Play.ITEM.has(it): Play.pay({it: mini(Play.count(it), int(got[it]))})
	got = {}

## The roof has come down on it: what is of wood, cloth or grain is lost; silver and iron lie in the ashes.
static func burnt(room: Dictionary) -> void:
	for g: Dictionary in great:
		if g.by == null and not g.stowed and not g.get("ash", false) and is_same(Houses.room_at(g.at.x, g.at.z), room):
			g.ash = true
			if g.node: g.node.visible = false
	for c: Dictionary in chests:
		if c.open or not is_same(Houses.room_at(c.at.x, c.at.z), room): continue
		for it: String in c.in.keys(): if not it in ["silver", "copperBar", "ironBar"]: c.in.erase(it)

static func at_ship() -> bool: return ship != null and Main.it.hero.p.distance_to(ship.at) < ship.r

static func open(c: Dictionary) -> void:
	if c.open: return
	c.open = true
	if c.node != null and is_instance_valid(c.node):
		if c.shape in ["book", "purse", "chalice"]: c.node.visible = false
		elif c.shape == "hatch": c.node.transform = Transform3D(Basis(Vector3.RIGHT, -1.25), c.node.position + Vector3(0, 0.42, -0.42))
	if c.in.is_empty():
		UI.note("Nothing there")
		Main.it.hero.act("pickup", {"track": "pick", "dur": 0.55, "hit": 0.25, "k": 14.0})
		return
	Snd.at("silver" if c.in.has("silver") else "loot_small", c.at, 1.0)
	Main.it.hero.act("pickup", {"track": "pick", "dur": 0.55, "hit": 0.25, "k": 14.0})
	for it: String in c.in:
		got[it] = int(got.get(it, 0)) + int(c.in[it])
		if Play.ITEM.has(it): Play.give(it, int(c.in[it]))
		else: UI.note("%s  %d" % [it.capitalize(), int(c.in[it])])
	c.in = {}
	Raid.seen_taking(c.at)

## What E does while he has a great thing in his arms; null: nothing in them.
static func carry(p: Vector3) -> Variant:
	var g: Variant = held()
	if g == null: return null
	if at_ship(): return {"label": "Stow " + GREAT[g.k].n, "x": p.x, "y": p.y + 1.9, "z": p.z, "go": stow, "who": Main.it.hero}
	return {"label": "Set it down", "x": p.x, "y": p.y + 1.9, "z": p.z, "go": set_down, "soft": true, "who": Main.it.hero}

## What there is to take by him, as Play.what gathers it.
static func what(add: Callable, p: Vector3) -> void:
	_unload(add, p)
	WaysIn.what(add, p)
	Hook.what(add, p)
	Fellow.what(add, p)
	RaidFire.what(add, p)
	RaidDog.what(add, p)
	for c: Dictionary in chests:
		if not c.open and c.at.distance_to(p) < (1.5 if c.has("hidden") else SIGHT) and _his_side(c.at, p): add.call(c.label, c.at.x, c.at.y + 0.9, c.at.z, c.at.distance_to(p) - 0.4, open.bind(c))
	for g: Dictionary in great:
		if g.by == null and not g.stowed and not g.get("ash", false) and g.at.distance_to(p) < SIGHT and _his_side(g.at, p): add.call("Take " + GREAT[g.k].n, g.at.x, g.at.y + 1.0, g.at.z, g.at.distance_to(p), _lift.bind(g))
	if Grounds.on() and ship != null and at_ship() and Raid.sailable(): add.call(_sail(), ship.at.x, ship.at.y + 1.8, ship.at.z, 1.2, Raid.away)

## Not through the wall of the house it is in.
static func _his_side(at: Vector3, p: Vector3) -> bool: return not Houses.between(p.x, p.z, at.x, at.z, p.y)

static func _sail() -> String:
	var L := Fellow.left_behind()
	return "Sail away" if L.is_empty() else "Sail, and leave " + ", ".join(L.map(func(f: Fellow) -> String: return f.name_))

static func _lift(g: Dictionary) -> void:
	lift(g)
	Raid.seen_taking(g.at)

## Each frame: what he carries goes with him; whoever falls with it lets it go.
static func tick() -> void:
	if got.size() and ship != null and at_ship():      # what he has on him goes under the deck as he comes by
		for it: String in got: safe[it] = int(safe.get(it, 0)) + int(got[it])
		got = {}
		Snd.at("silver", ship.at, 0.6)
	for q: Dictionary in great:      # in the arms of one of his fellows
		if q.by is Fellow and is_instance_valid(q.by.b):
			q.at = q.by.b.position
			if q.node: q.node.transform = Transform3D(Basis(Vector3.UP, q.by.b.yaw).scaled(Vector3.ONE * GREAT[q.k].s), q.at + Basis(Vector3.UP, q.by.b.yaw) * (GREAT[q.k].at as Vector3))
	var g: Variant = held()
	if g == null: return
	var h: Hero = Main.it.hero
	if h.down or h.swim:
		set_down()
		return
	if g.node == null: return
	var at: Vector3 = GREAT[g.k].at
	var B := Basis(Vector3.UP, h.yaw)
	g.at = h.p
	g.node.transform = Transform3D(B.scaled(Vector3.ONE * GREAT[g.k].s), h.p + B * at)
