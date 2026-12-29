class_name Hird
extends RefCounted
## His fellows: the twelve who may join him are persons of Lorne, LD's (game/text/waters.json, "fellows"), known by their ids. Who is his is kept in Play.S.hird; those who go with him have a body in the world (`bodies`).
## They follow only on raids and on his own ground (CLAUDE.md, "The hird"). How they fight and carry: src/fellow.gd, when it is there.

## When one of them can be won, as the quests say it (Quests.met); null: he has only to ask. What Lorne, LD writes under `how` is what this stands for. pay: what it costs him, taken as he joins.
const HOW := {
	"sven": null, "dunstan": null, "gro": null, "hrafn": null, "skuli": null,
	"eskil": "raided:any",             # off the wall, when the jarl can spare him
	"vagn": "task:sildevik",           # after a small service
	"signe": "launched",               # when he comes in a ship of his own
	"wilfred": "raided:kirkholm",      # left without a bell to ring
	"tola": "freed:tola",              # a thrall, cut loose
	"stig": null,                      # an old guard who wants his pay
	"hervor": "seen:thurs"}            # when he has met the thing on the snow
const PAY := {"stig": {"silver": 5}}

static var bodies := {}            ## id: the Foe he is in the world, for those who are along

static func start() -> void: bodies = {}

## What Lorne, LD has written of one: {id, name, at, how, temper, good, is, lines}; {} for somebody who is none of them.
static func about(id: String) -> Dictionary:
	for f: Dictionary in Text.file("waters").get("fellows", []): if f.id == id: return f
	return {}

static func _kept() -> Dictionary: return Play.S.get_or_add("hird", {})

static func has(id: String) -> bool: return _kept().has(id) and not _kept()[id].has("lost")

## Those who are his, in the order they came.
static func all() -> Array: return _kept().keys().filter(has)

## Those with him now.
static func along() -> Array: return all().filter(func(id: String) -> bool: return body(id) != null)

static func body(id: String) -> Variant:
	var b: Variant = bodies.get(id)
	return b if b != null and is_instance_valid(b) and b.alive else null

static func near(id: String, r: float) -> bool:
	var b: Variant = body(id)
	return b != null and Vector2(b.p.x - Main.it.hero.p.x, b.p.z - Main.it.hero.p.z).length() <= r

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
	return [f.lines.duplicate(), join.bind(id) if would(id) else Callable()]

static func join(id: String) -> void:
	if not would(id): return
	Play.pay(PAY.get(id, {}))
	_kept()[id] = {"n": all().size() + 1, "day": int(Play.S.day.n)}
	Play.did("joined:" + id)
	Folk.leaves(about(id).name)

## He was left behind, or did not get up again.
static func lose(id: String) -> void:
	if not has(id): return
	_kept()[id].lost = int(Play.S.day.n)
	bodies.erase(id)
	Play.did("lost:" + id)
