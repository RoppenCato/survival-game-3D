class_name Keeps
extends RefCounted
## What chapter 2's quests leave him with that lasts. Robin, 2026-12-29: "Quests should give some reward ... there should always be some sort of reward." The words are quests.json's ("gift"), what they do is
## here, the numbers mine: Thorgunna's keys hang by his door and he wakes the better for it; a seat by the fire in Skuggaby's Warm Hall; the trolls' copper at Oddny's stall (trade.gd asks sells());
## the other two ships of Alfric, with what lay in them; the copper lamp to hang up at home.

const KEYS := {"hp": 15, "st": 15, "t": 900.0, "long": 900.0, "icon": "thorgunnaKeys", "name": "Thorgunna's keys", "sub": "You slept under your own roof, and the keys hung by the door"}
const SEAT := {"hp": 10, "st": 20, "t": 900.0, "long": 900.0, "icon": "torch", "name": "The Warm Hall", "sub": "You sat by its fire"}
const SEAT_TOO := {"hp": 20, "st": 35, "t": 1500.0, "long": 1500.0, "icon": "torch", "name": "The Warm Hall", "sub": "You sat by its fire, among friends"}
## A bed with furs in it (the achievement of a home, feats.gd; Robin, 2026-12-29: "reward, a nicer bed").
const RESTED := {"hp": 20, "st": 30, "t": 1200.0, "long": 1200.0, "icon": "wolfPelt", "name": "Well rested", "sub": "You slept in a bed with furs"}
const BED_HIGH := 0.66        ## how high he lies in it
const NEAR_HOME := 40.0       ## a door that near his stone is his own
const WARMS := 4.0            ## seconds by the fire until it is in him
## The two ships' cargo, each by its mark in the south's water.json.
const CARGO := {"alfric2": {"silver": 26, "ironBar": 5, "salt": 6}, "alfric3": {"silver": 34, "copperBar": 6, "paintShield": 1}}

static var _hung: MeshInstance3D = null
static var _door := -1        ## the door they hang by
static var _look := 0.0
static var _sits := -1.0      ## how long he has sat there
static var _seat := {}

static func start() -> void:
	if is_instance_valid(_hung): _hung.queue_free()
	_hung = null
	_door = -1
	_look = 0.0
	_sits = -1.0

static func done(id: String) -> bool: return Play.S.quests.get("quest." + id, {}).get("s", "") == "done"

static func sits() -> bool: return _sits >= 0.0

# ---- the keys ----

## The door nearest his stone; he may have none, or live elsewhere now.
static func his_door() -> Variant:
	var h = Ch1.land()
	if h == null: return null
	var best = null
	var m := NEAR_HOME
	for b in Play.pieces("door"):
		var d := Vector2(b.x - h.x, b.z - h.z).length()
		if d < m:
			m = d
			best = Build.of(b)
	return best

static func _hang() -> void:
	var d = his_door() if done("keys") and Waters.at_home() else null
	var id: int = d.id if d else -1
	if id == _door and (d == null or is_instance_valid(_hung)): return
	if is_instance_valid(_hung): _hung.queue_free()
	_hung = null
	_door = id
	if d == null: return
	_hung = Main.it.things.one(Bits.shape_of("thorgunnaKeys"), 0)
	Main.it.add_child(_hung)
	var X: Transform3D = d.X
	_hung.global_transform = X * Transform3D(Basis(Vector3.RIGHT, PI / 2.0).scaled(Vector3.ONE * 1.5), Vector3(0.70, 1.58, 0.15))

## He has slept (play.gd, sleep()).
static func woke(b: Dictionary) -> void:
	if b.get("k") == "bedC": _give("bedC", RESTED)
	if not done("keys") or not Waters.at_home(): return
	var d = his_door()
	if d and Vector2(d.x - b.x, d.z - b.z).length() < 14.0: _give("thorgunnaKeys", KEYS)

static func _give(k: String, what_: Dictionary) -> void:
	Play.S.buffs[k] = what_.duplicate()
	Play.S.hp = minf(Play.max_hp(), Play.S.hp + float(what_.hp))
	UI.dirty()

# ---- the Warm Hall ----

static func _mark(key: String) -> Variant: return Waters.it.get("marks", {}).get(key) if Waters.it else null

## What E would do here (play.gd, what()).
static func what(add: Callable, p: Vector3) -> void:
	if sits(): return
	var m = _mark("warmhall")
	if m and done("north") and Vector2(p.x - m[0], p.z - m[1]).length() < 3.0 and Cave.inside() == (m.size() > 3 and bool(m[3])):
		add.call("Sit by the fire", m[0], p.y + 1.1, m[1], 0.7, _sit.bind(m))

static func _sit(m: Array) -> void:
	var h: Hero = Main.it.hero
	var log_ := _log(Vector2(m[0], m[1]))
	var at: Vector3 = log_.get("at", h.p)
	var way := atan2(m[0] - at.x, m[1] - at.z)
	Fig.lend("hero", "arnor", "sit_eat")
	Play.S.away = true
	Play.wear()
	_seat = {"p": h.p, "yaw": h.yaw}
	h.fixed = {"x": at.x, "y": at.y, "z": at.z, "yaw": way, "clip": "sit_eat", "rate": 0.12, "k": 6.0}
	Supper.bowl(h.fig, true)
	_sits = 0.0

## The log or bench nearest the fire that nobody sits on.
static func _log(m: Vector2) -> Dictionary:
	var best := {}
	var far := 4.0
	for n in ["logSeat", "bench"]:
		for i in Things.count(n):
			var q := Things.thing(n, i)
			if q == null: continue
			var o: Vector3 = q.at.origin
			var d := Vector2(o.x - m.x, o.z - m.y).length()
			if d < far and not Folk.list.any(func(w): return w.sits and Vector2(w.x - o.x, w.z - o.z).length() < 0.6):
				far = d
				best = {"at": Vector3(o.x, Main.it.hero.p.y, o.z)}
	return best

static func _up() -> void:
	var h: Hero = Main.it.hero
	Supper.bowl(h.fig, false)
	_sits = -1.0
	h.fixed = null
	h.p = _seat.p
	h.drawn = h.p.y
	h.yaw = _seat.yaw
	Play.S.away = false
	Play.wear()

static func _by_the_fire(dt: float) -> void:
	var was := _sits
	_sits += dt
	if was < WARMS and _sits >= WARMS:
		_give("warmHall", SEAT_TOO if done("lodger") else SEAT)
		Play.did("sat:warmhall")
	var k = Main.it.hands.k
	if _sits > 0.6 and (k.w or k.s or k.a or k.d or Main.it.hands.jump or Main.it.hero.down): _up()

# ---- the trolls' copper ----

## Whether a merchant lays this out for him yet (trade.gd, wares()).
static func sells(id: String, it: String) -> bool: return id != "oddny" or it != "copperOre" or Play.S.did.has("gave:apple:mosa")

# ---- Alfric's ships ----

## Question marks on the map, once Alfric has told where they lie (ui/chart.gd).
static func clues() -> Array:
	var o := []
	if Waters.now != "south" or not Play.S.did.has("talk:alfric:told"): return o
	for key: String in CARGO:
		var m = _mark(key)
		if m and not Play.S.did.has("seen:" + key): o.append({"x": m[0], "z": m[1], "l": "Alfric's ship"})
	return o

## What lay in them, laid out the first time he comes near.
static func _cargo(p: Vector3) -> void:
	if Waters.now != "south" or not Play.S.did.has("talk:alfric:told"): return
	for key: String in CARGO:
		var m = _mark(key)
		if m == null or Play.S.did.has("laid:" + key) or Vector2(p.x - m[0], p.z - m[1]).length() > 45.0: continue
		var at := Vector3(m[0], Land.height(m[0], m[1]), m[1])
		for it: String in CARGO[key]: Lying.add(it, CARGO[key][it], at)
		Play.did("laid:" + key)

static func tick(dt: float) -> void:
	if sits(): _by_the_fire(dt)
	_look -= dt
	if _look > 0.0: return
	_look = 0.7
	_hang()
	if Main.it.hero: _cargo(Main.it.hero.p)
