class_name Hird
extends RefCounted
## His fellows: the twelve who may join him are persons of Lorne, LD's (game/text/waters.json, "fellows"), known by their ids. Who is his is kept in Play.S.hird; those who go with him have a body in the world (`bodies`).
## They follow only on raids and on his own ground (CLAUDE.md, "The hird"). How they fight and carry: src/fellow.gd. Where they are: at his home by day and by night (src/hird_home.gd); in his ship, at the oars, as
## soon as he sails from there (Ship.crew, Glen); and ashore with him where he calls them, by a guarded place: then each has a body that fights (Fellow).

## When one of them can be won, as the quests say it (Quests.met); null: he has only to ask. What Lorne, LD writes under `how` is what this stands for. pay: what it costs him, taken as he joins.
const HOW := {
	"sven": null, "dunstan": null, "gro": null, "hrafn": null, "skuli": null,
	"eskil": "raided:any",             # off the wall, when the jarl can spare him
	"vagn": "task:sildevik",           # after a small service
	"signe": "launched:great",         # when he comes in a ship of his own that one can be seen in: the faering does not do (her `wait`)
	"wilfred": "raided:kirkholm",      # left without a bell to ring
	"tola": "freed:tola",              # a thrall, cut loose
	"stig": null,                      # an old guard who wants his pay
	"hervor": "seen:thurs"}            # when he has met the thing on the snow
const PAY := {"stig": {"silver": 5}}

static var bodies := {}            ## id: the Foe he is in the world, for those who are along

static func start() -> void:
	bodies = {}
	figs = {}
	_in = null
	_landing = false
	_t = 0.0
	HirdHome.start()

## What Lorne, LD has written of one: {id, name, at, how, temper, good, is, lines}; {} for somebody who is none of them.
static func about(id: String) -> Dictionary:
	for f: Dictionary in Text.file("waters").get("fellows", []): if f.id == id: return f
	return {}

static func _kept() -> Dictionary: return Play.S.get_or_add("hird", {})

static func has(id: String) -> bool: return _kept().has(id) and not _kept()[id].has("lost")

## Those who are his, in the order they came.
static func all() -> Array: return _kept().keys().filter(has)

## Those with him now: ashore with him, or in the ship he is in.
static func along() -> Array: return all().filter(func(id: String) -> bool: return not HirdHome.on() and (body(id) != null or figs.has(id) and Play.S.get("aboard", 0) == 3))

static func body(id: String) -> Variant:
	var b: Variant = bodies.get(id)
	return b if b != null and is_instance_valid(b) and b.alive else null

static func near(id: String, r: float) -> bool:
	var h: Hero = Main.it.hero
	var b: Variant = body(id)
	var p: Vector3 = b.p if b != null else figs[id].global_position if figs.has(id) and is_instance_valid(figs[id]) else Vector3(1e6, 0, 0)
	return Vector2(p.x - h.p.x, p.z - h.p.z).length() <= r

## Those of the twelve who live at this water's place i and are not his yet, as folk.gd takes people. An innkeeper's guest stands by the inn; the others go about with the rest of the place.
const STANDS := {"sven": ["quay", [-19.2, 370.6, 0.5]], "eskil": ["undergate", null], "hrafn": ["skuggaby", [477.6, 512.2, 5.376], {"sits": true, "apart": true}]}      # Hrafn by his fire on Vrakey, before the wreck
static func waiting(i: int) -> Array:
	var P: Array = Data.home().get("v_places", [])
	if i < 0 or i >= P.size(): return []
	var o := []
	for f: Dictionary in Text.file("waters").get("fellows", []):
		var s: Array = STANDS.get(f.id, [f.at, null])
		if s[0] != P[i].get("key", "") or _kept().has(f.id): continue
		if (Waters.it.people.get(str(i), []) as Array).any(func(q: Array) -> bool: return q[0] == f.name): continue
		var more := {"id": f.id}
		if s[1]: more.at = s[1]
		if s.size() > 2: more.merge(s[2])
		o.append([f.name, "guest", f.get("woman", false), more])
	return o

## Whether he would come now.
static func would(id: String) -> bool:
	if about(id).is_empty() or _kept().has(id): return false
	return (HOW.get(id) == null or Quests.met(HOW[id])) and PAY.get(id, {}).keys().all(func(it: String) -> bool: return Play.count(it) >= PAY[id][it])

## What one says who has not joined yet, and what comes of it when it has been read: [lines, Callable]. The Callable is not valid when he will not come yet; [] for one who is his already, or nobody.
static func words(id: String) -> Array:
	var f := about(id)
	if f.is_empty() or _kept().has(id): return []
	if id == "tola" and not would(id) and _unwatched():
		return [f.lines.duplicate(), func() -> void:
			Play.did("freed:tola")
			join(id)]
	if not would(id): return [[f.wait] if f.has("wait") else f.lines.duplicate(), Callable()]
	return [f.lines.duplicate(), join.bind(id)]

## Nobody who bears arms there has him in sight: then a thrall can be cut loose.
static func _unwatched() -> bool:
	var h: Hero = Main.it.hero
	return not Raid.fighters().any(func(m: RaidMen) -> bool: return m.b != null and is_instance_valid(m.b) and m.b.alive and m.sees(h.p, Fight.sneaking(), Fight.torch_lit()) > 0.0)

static func join(id: String) -> void:
	if not would(id): return
	Play.pay(PAY.get(id, {}))
	_kept()[id] = {"n": all().size() + 1, "day": int(Play.S.day.n)}
	RaidSite.leaves(id)
	UI.note("%s goes ahead to your ship" % about(id).name if Ship.at() != null else "%s is one of yours" % about(id).name)
	Play.did("joined:" + id)
	Folk.leaves(about(id).name)
	Play.save()

## He was left behind, or did not get up again.
static func lose(id: String) -> void:
	if not has(id): return
	_kept()[id].lost = int(Play.S.day.n)
	bodies.erase(id)
	Play.did("lost:" + id)

# ---------------------------------------------------------------- where they are

static var figs := {}              ## id: the figure he is in the ship
static var _in: Variant = null     ## the ship they sit in
static var _landing := false       ## they are on their way over her side, to him
static var _t := 0.0
const HAIL := 45.0                 ## metres: so near the ship is, they come when he calls, and are back aboard when he is

static func number(id: String) -> int:
	var L: Array = Text.file("waters").get("fellows", [])
	for i in L.size(): if L[i].id == id: return i
	return 0

static func tick(dt: float) -> void:
	HirdHome.tick(dt)      # Arnor lives there before he has any fellows
	if Grounds.on() or Play.S.get("hird", {}).is_empty(): return
	if _landing: _step_ashore()
	_t -= dt
	if _t > 0.0: return
	_t = 0.4
	var c: Variant = Ship.at()
	var L := all()
	if L.is_empty() or c == null: return
	if _in != null and _in != c:
		_empty()
	var h: Hero = Main.it.hero
	var far := Vector2(c.x - h.p.x, c.z - h.p.z).length()
	var aboard: bool = Play.S.get("aboard", 0) == 3
	if not Play.S.seen.has("keyG") and can_call():      # the first time: nothing else in the picture tells him that they wait for a word (Wayne, QA)
		Play.S.seen.keyG = 1
		UI.keys([["G", "your fellows: call them, and what they do"], ["1 to 6", "which"], ["C", "sneak"]], 16.0)
	_talk(aboard)
	if HirdHome.on():
		if aboard and HirdHome.by(c.x, c.z): _all_aboard(L, c)
		return
	if Fellow.crew.size():
		if aboard: _back(c)
		elif Raid.here == "": _wait_there(c)
		return
	if not aboard and not _landing and not Hull.leaping() and HirdHome.by(c.x, c.z): return HirdHome.come(c)
	if far < 230.0: _fill(L, c)
	elif far > 280.0: _empty()

## Under way one of them says a word now and then, in Lorne, LD's lines, which nothing had spoken (Wayne, QA: four minutes at the helm with three men aboard, and not a sound from them): as she puts out, when
## it blows, when land comes up, in the cold; between those the things of the sea and his own by turns. At the beginning of a voyage sooner than later on.
const TALKS := [50.0, 85.0]
static var _still := 0.0       ## seconds since one spoke
static var _wait := 3.0
static var _turns := 0
static var _out := false       ## they have been where no land is near
static var _was_out := ""      ## "", "in" the ship, "cold": what has been said on this voyage

static func _talk(aboard: bool) -> void:
	if not aboard or figs.is_empty() or not is_instance_valid(figs.values()[0]):
		if not aboard:
			_was_out = ""
			_out = false
			_still = 0.0
			_wait = 3.0
		return
	_still += 0.4
	var off := -Land.coast(Ship.at().x, Ship.at().z)
	if off > 90.0: _out = true
	var near_: bool = _out and off < 25.0 and absf(Ship.at().v) < 4.0      # not at every islet he runs past
	if _still < (12.0 if near_ else _wait) or Play.talk != null or UI.is_open(): return
	var k := "sea"
	if _was_out == "":
		k = "aboard" if off < 60.0 else "sea"      # out of the mist from another water they have sat there for hours
		_was_out = "in"
	elif near_:
		k = "land"
		_out = false
	elif Sky3.now.wind > 1.7: k = "storm"
	elif Waters.now == "north" and _was_out == "in":
		k = "cold"
		_was_out = "cold"
	var id: String = figs.keys().pick_random()
	_turns += 1
	var l := Ch2._turn("line.fellow." + id, []) if k == "sea" and _turns % 2 == 0 else Ch2._turn("line.hird." + k, [])
	if l: Ch2.aside(about(id).name, l[0])
	_still = 0.0
	_wait = randf_range(TALKS[0], TALKS[1])

## Those who are his and have no body sit in her.
static func _fill(L: Array, c: Variant) -> void:
	var new := false
	for id: String in figs.keys():
		if not id in L or not is_instance_valid(figs[id]):
			if is_instance_valid(figs[id]): figs[id].queue_free()
			figs.erase(id)
			new = true
	for id: String in L:
		if figs.has(id) or figs.size() >= Ship.seats().size(): continue
		figs[id] = _figure(id)
		new = true
	if new or _in == null:
		_in = c
		Ship.crew(figs.values())

static func _figure(id: String) -> Fig:
	var f := Fig.person(Fellow.looks(about(id), Fellow.KIND.get(about(id).good, "axeman"), number(id)))
	Main.it.add_child(f)
	f.visible = false
	return f

static func _empty() -> void:
	if _in != null and _in.hands: _in.hands.man([])
	for id: String in figs: if is_instance_valid(figs[id]): figs[id].queue_free()
	figs = {}
	_in = null
	_landing = false

## He has the helm: whoever has a body within hail comes down to her and aboard; the rest are there when she is off the shore.
static func _all_aboard(L: Array, c: Variant) -> void:
	HirdHome.leave()
	for id: String in L:
		var b: Variant = body(id)
		if b == null or figs.has(id) or figs.size() >= Ship.seats().size(): continue
		_sits(id, b, true)
	for f: Fellow in Fellow.crew.duplicate(): if is_instance_valid(f.b): Beasts.gone(f.b)
	Fellow.crew = []
	_fill(L, c)
	_in = c
	Ship.crew(figs.values())

## From his body on the shore to a place in the ship: the same man, where he stood.
static func _sits(id: String, b: Foe, seen: bool) -> void:
	var f := _figure(id)
	f.global_position = b.p if seen else Vector3(0, -500, 0)
	f.rotation.y = b.yaw
	f.visible = seen
	figs[id] = f
	if Raid.came.has(id): Raid.came[id] = Raid.how_he_is(b, "")
	bodies.erase(id)
	Beasts.gone(b)

static func _back(c: Variant) -> void:
	var off := Land.coast(c.x, c.z) < -30.0
	var new := false
	for f: Fellow in Fellow.crew.duplicate():
		if not is_instance_valid(f.b):
			Fellow.crew.erase(f)
			continue
		var d := Vector2(f.b.p.x - c.x, f.b.p.z - c.z).length()
		if f.mood == "down" and d > 16.0:
			if off and Raid.here == "": lose(f.id)
			continue
		if d < 14.0 or off or f.foe == null and d < HAIL:
			_sits(f.id, f.b, not off)
			Fellow.crew.erase(f)
			new = true
	if new:
		_in = c
		Ship.crew(figs.values())
	elif Fellow.order.k != "ship": Fellow.order = {"k": "ship"}

## Away from any guarded place they do not follow him: they are by the ship again.
static func _wait_there(c: Variant) -> void:
	Fellow.order = {"k": "ship"}
	RaidLoot.ship = RaidSite.where_she_lies()
	var h: Hero = Main.it.hero
	for f: Fellow in Fellow.crew.duplicate():
		if not is_instance_valid(f.b):
			Fellow.crew.erase(f)
			continue
		if Vector2(f.b.p.x - c.x, f.b.p.z - c.z).length() < 12.0 or f.b.p.distance_to(h.p) > 60.0:
			_sits(f.id, f.b, f.b.p.distance_to(h.p) < 60.0)
			Fellow.crew.erase(f)
			_in = c
			Ship.crew(figs.values())

## Whether they can be called ashore here: he stands by a guarded place, and his ship lies within hail with somebody in her.
static func can_call() -> bool:
	var c: Variant = Ship.at()
	if Grounds.on() or c == null or figs.is_empty() or _landing or Play.S.get("aboard", 0) or Raid.here == "": return false
	return Vector2(c.x - Main.it.hero.p.x, c.z - Main.it.hero.p.z).length() < HAIL + 25.0

static func call_ashore() -> void:
	if not can_call(): return
	var c: Variant = _in
	var s: Variant = RaidSite.where_she_lies()
	if s == null: return
	_landing = true
	Fellow.order = {"k": "with"}
	Snd.at("shout_order", Main.it.hero.p + Vector3(0, 1.6, 0), 0.5 if Fight.sneaking() else 1.0)
	c.hands.ashore(Vector2(s.at.x, s.at.z))

## Each has a body that fights from the moment he stands on land.
static func _step_ashore() -> void:
	for id: String in figs.keys():
		var f: Fig = figs[id]
		if not is_instance_valid(f):
			figs.erase(id)
			continue
		if _in.hands.men.any(func(q: Variant) -> bool: return q.f == f): continue
		var p := f.global_position
		var m := Fellow.come(id, p.x, p.z)
		m.b.p.y = p.y
		m.b.yaw = f.global_rotation.y
		if Raid.here != "": Raid.came[id] = "whole"
		f.queue_free()
		figs.erase(id)
	if figs.is_empty():
		_landing = false
		Fellow.says("follow")
