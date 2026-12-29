class_name RaidLoot
extends RefCounted
## What a guarded place has, and how it comes away (docs/raid-3d.md, "Loot"). Two kinds: a chest or a hiding place one opens, with small things for the bag; and great things, which are carried in the arms, slowly and
## without a weapon, to the ship. Everything has a worth, counted in silver's weight, and only what is aboard when he sails counts.

## Great things. n: what it is called; model; worth; two: it takes two; at: where it lies in his arms, turn
const GREAT := {
	"chest": {"n": "the chest", "model": "chest", "worth": 14, "at": Vector3(0, 0.92, 0.36), "s": 0.78},
	"barrel": {"n": "the barrel", "model": "barrel", "worth": 7, "at": Vector3(0, 0.66, 0.41), "s": 0.80},
	"sack": {"n": "the sacks", "model": "sackPile", "worth": 6, "at": Vector3(0, 0.95, 0.38), "s": 0.52},
	"crate": {"n": "the crate", "model": "crate2", "worth": 8, "at": Vector3(0, 0.95, 0.40), "s": 0.62}}
## What a small thing is worth. Silver is one; what the bag does not know yet (Goods, Earl) is only counted.
const WORTH := {"silver": 1, "copperBar": 3, "ironBar": 5, "smokedFish": 1, "flint": 0, "leather": 1, "salt": 2}
const SIGHT := 2.2                ## how near one opens or lifts a thing

## A chest or a hiding place: {at: Vector3, label, in: {it: n}, open, node: what is seen, hidden}
static var chests: Array = []
## Great things that lie about, are carried or are stowed: {k, at: Vector3, yaw, node, by: null, "hero" or the Wits who has it, stowed}
static var great: Array = []
static var ship: Variant = null   ## where his ship lies: {at: Vector3, r}
static var got := {}              ## small things he has taken here: {it: n}

static func start() -> void:
	chests = []
	great = []
	ship = null
	got = {}

static func chest(at: Vector3, label: String, inside: Dictionary, o := {}) -> Dictionary:
	var c := {"at": at, "label": label, "in": inside, "open": false}.merged(o)
	chests.append(c)
	return c

static func lay(k: String, at: Vector3, yaw := 0.0) -> Dictionary:
	var g := {"k": k, "at": at, "yaw": yaw, "by": null, "stowed": false, "node": Fig.thing(GREAT[k].model)}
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
	return n + value(got)
static func value(d: Dictionary) -> int:
	var n := 0
	for it: String in d: n += int(WORTH.get(it, 1)) * int(d[it])
	return n
static func home() -> int:
	var n := value(got)
	for g: Dictionary in great: if g.stowed: n += int(GREAT[g.k].worth)
	return n
static func taken() -> bool: return home() > 0

# ---------------------------------------------------------------- in his arms

static func held() -> Variant:
	for g: Dictionary in great: if g.by is String and g.by == "hero": return g
	return null

## How his hands lie on it, one at each end, for hero.gd; as Ways.LOAD has them for a villager with a basket.
static func hands() -> Dictionary:
	var g: Dictionary = GREAT[held().k]
	var B: Array = Things.box(g.model)
	var x: float = (B[1][0] - B[0][0]) / 2.0 * g.s - 0.03
	return {"R": Ways.led(Ways._to("R", -x, g.at.y + 0.14, g.at.z, Ways.UPT)), "L": Ways.led(Ways._to("L", x, g.at.y + 0.14, g.at.z, Ways.UPT))}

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
	if g.node: g.node.visible = false
	Snd.at("loot_heavy", ship.at, 0.9)
	Fight._burden(false)

static func at_ship() -> bool: return ship != null and Main.it.hero.p.distance_to(ship.at) < ship.r

static func open(c: Dictionary) -> void:
	if c.open: return
	c.open = true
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
	for c: Dictionary in chests:
		if not c.open and c.at.distance_to(p) < SIGHT: add.call(c.label, c.at.x, c.at.y + 0.9, c.at.z, c.at.distance_to(p) - 0.4, open.bind(c))
	for g: Dictionary in great:
		if g.by == null and not g.stowed and g.at.distance_to(p) < SIGHT: add.call("Take " + GREAT[g.k].n, g.at.x, g.at.y + 1.0, g.at.z, g.at.distance_to(p), _lift.bind(g))
	if ship != null and at_ship() and Raid.sailable(): add.call("Sail away", ship.at.x, ship.at.y + 1.8, ship.at.z, 1.2, Raid.away)

static func _lift(g: Dictionary) -> void:
	lift(g)
	Raid.seen_taking(g.at)

## Each frame: what he carries goes with him; whoever falls with it lets it go.
static func tick() -> void:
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
