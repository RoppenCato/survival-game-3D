class_name Butchery
extends RefCounted
## The beast cut up. At a table with the knife that lies on it (Robin, 2026-12-29: "the knife should lie there on the table, and that is the one he uses"), and, once he has come so far with its kind,
## where it fell, with the weapon he has. What each gives (`gives`) grows with how many of the kind he has cut up: the steps below, Robin's of 2026-12-30, shown as achievements (Feats). The rune of the clean cut gives
## as much where it fell as a table does. And now and then there is something rare in it (`rare`). Who carries what, and the table itself, are Fight's.

const KNIFE := "butcherKnife"
const LIES := Vector3(0.70, 0.915, 0.23)      ## where on a table, by its own middle (Borne.board), clear of the beast; and how it is turned there
const FAR := 45.0
const CUTS := 4                               ## at a table; three out in the field
const FIELD := {"boar": {"boarMeat": 2, "leather": 2, "sinew": 1}, "deer": {"venison": 2, "leather": 2}, "wolf": {"wolfPelt": 1},
	"reindeer": {"venison": 2, "reindeerHide": 1}}
const HOLD := 0.32                            ## E held so long by a body is the knife; let go before, it is taken up

static var _knives := {}      ## {table's place: the node}
static var _t := 0.0
static var _uses := ""        ## the table whose knife he has in his hand

static func start() -> void:
	_knives = {}
	_t = 0.0
	_uses = ""
	_job = null
	_n = 0

static func _key(t: Variant) -> String: return "%.1f %.1f" % [t.x, t.z]

## A knife on every table near him.
static func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 0.7
	var p: Vector3 = Main.it.hero.p
	var near := {}
	for t in Things.tables + Play.pieces("butch"):
		if Vector2(t.x - p.x, t.z - p.z).length() > FAR: continue
		var k := _key(t)
		near[k] = true
		if _knives.has(k): continue
		var m: MeshInstance3D = Fig.thing(KNIFE)
		if m == null: return
		var a: float = t.a if "a" in t else 0.0
		m.transform = Transform3D(Basis(Vector3.UP, a), Vector3(t.x, t.y, t.z)) * Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI / 2.0), LIES)
		Fight.it.add_child(m)
		_knives[k] = m
	for k: String in _knives.keys():
		if near.has(k): _knives[k].visible = k != _uses
		else:
			_knives[k].queue_free()
			_knives.erase(k)

## He takes the knife up from the table, or lays it back.
static func takes(t: Variant) -> void:
	_uses = _key(t) if t else ""
	for k: String in _knives: _knives[k].visible = k != _uses
	Play.work(KNIFE if t else null)

static func cuts_with() -> bool: return Play.tool is String and Play.tool == KNIFE

# ---- out in the field ----

## What it is to the knife: the north's deer are reindeer (Beasts._reindeer), and in all else they do they are deer.
static func kind(b: Foe) -> String: return "reindeer" if b.fig and b.fig.kind == "reindeer" else b.k

## How far he has come with a kind of beast (Robin, 2026-12-30: "This is what im thinking for butchering animals achievement. For each animal"): so many cut up, at a table or where they fell.
const FIELD_AT := 5            ## he can cut it up where it fell, for half
const LIGHT_AT := 25           ## on his shoulders it slows him no longer
const WHOLE_AT := 50           ## where it fell it gives as much as at a table
const TWICE_AT := 75           ## at a table it gives twice as much
const TWO_AT := 100            ## he carries two of them
const ALL_AT := 250            ## and where it fell it gives twice as much as well

static func count(k: String) -> int: return int(Play.S.did.get("butchered:" + k, 0)) + int(Play.S.did.get("field:" + k, 0))

## All that one of a kind gives now: at a table, or where it fell. Half in the field at first, as much as a table from the fiftieth on; the table twice as much from the seventy-fifth, the field too in the end.
static func gives(k: String, at_table: bool) -> Dictionary:
	var n := count(k)
	var o: Dictionary = Data.items().CUTS[k].duplicate()
	if at_table or clean(): return _times(o, 2 if n >= TWICE_AT else 1)
	if n >= WHOLE_AT: return _times(o, 2 if n >= ALL_AT else 1)
	o = FIELD[k].duplicate()
	if k == "wolf" and int(Play.S.did.get("field:wolf", 0)) % 2 == 1: o.leather = 1      # half of three
	return o

static func _times(o: Dictionary, n: int) -> Dictionary:
	for q: String in o: o[q] = int(o[q]) * n
	return o

## Something rare in it (Robin, 2026-12-30: "Butchering should give a chance for rare material", "Boar should have a chance to give a tusk"): one in five at a table, one in ten where it fell, until the last step, so that a table is
## long worth the walk; and never more than so many in a row without. What the others have, and all the numbers, are mine.
const RARE := {"boar": "tusk", "wolf": "wolfFang", "deer": "heartBone", "reindeer": "heartBone"}
const LUCK := {"table": 0.20, "field": 0.10}
const DRY := 9

static func rare(k: String, at_table: bool) -> String:
	if not RARE.has(k) or not Play.ITEM.has(RARE[k]): return ""
	var dry := int(Play.S.did.get("dry:" + k, 0)) + 1
	var found := randf() < (LUCK.table if at_table or count(k) >= ALL_AT else LUCK.field) or dry >= DRY
	Play.S.did["dry:" + k] = 0 if found else dry
	return RARE[k] if found else ""

## The knife goes quicker the more he has cut up (mine: "It should feel better, faster"): the time a cut takes of what it took at first.
static func pace(k: String) -> float:
	var n := count(k)
	return 1.0 if n < LIGHT_AT else 0.85 if n < TWICE_AT else 0.70 if n < ALL_AT else 0.55

static func light(k: String) -> bool: return count(k) >= LIGHT_AT
static func two(k: String) -> bool: return count(k) >= TWO_AT

static func knows(k: String) -> bool: return Play.S.did.has("learnt:field:" + k)

## As much as at a table (the rune).
static func clean() -> bool: return Runes.on("cleanCut")

static func told(b: Foe) -> String: return "Held: butcher it here" if clean() or count(kind(b)) >= WHOLE_AT else "Held: butcher it here, for half as much"

## What he does it with: what he has in his hand, else the first blade he carries.
static func blade() -> Variant:
	for it in [Play.in_hand(), Play._first(["sword"]), Play._first(["axe"])]: if it and Play.hand_kind_of(it) in ["sword", "axe"]: return it
	return null

static func can(b: Foe) -> bool: return FIELD.has(kind(b)) and knows(kind(b)) and blade() != null

static func field(b: Foe) -> void:
	if b == null or not is_instance_valid(b) or b.held or not Main.it.hero.one.is_empty(): return
	if blade() == null: return UI.note("It takes a blade")
	b.held = true      # nobody else takes it, and it does not go away meanwhile
	Play.work(Play.ITEM[blade()].model)
	_job = b
	_n = 0
	_cut(b, 1)

static func _cut(b: Foe, n: int) -> void:
	var h: Hero = Main.it.hero
	var lies: Vector3 = b.fig.bone("chest").origin.lerp(b.fig.bone("hips").origin, 0.5) if b.fig else b.p
	var way := Vector2(lies.x - h.p.x, lies.z - h.p.z)
	h.turn_to = atan2(way.x, way.y)
	var o := {"track": "skin", "dur": 0.62 * pace(kind(b)), "hit": 0.62, "root": true, "k": 14.0, "field": b, "on": func() -> void:
		if not is_instance_valid(b): return
		Snd.say(Fight._either("skin_field", "cut"), 0.7, randf_range(0.94, 1.08))
		Bits.burst("blood", lies + Vector3(randf_range(-0.15, 0.15), 0.22, randf_range(-0.15, 0.15)), 7, 0.1, 0.7)
		if n < 3: _n = n + 1
		else: _done(b)}
	var gap := clampf(way.length() - 0.72, 0.0, 1.2)
	if n == 1 and gap > 0.05:
		way = way.normalized() * gap / 0.3
		h.step = {"x": way.x, "z": way.y, "t": 0.3}
	h.act("pickup", o)

static func _done(b: Foe) -> void:
	var what_ := kind(b)
	var got := gives(what_, false)
	var more := rare(what_, false)
	if more: got[more] = 1
	var at := b.fig.bone("chest").origin if b.fig else b.p
	Fight.arrows_back(b)
	_job = null
	Beasts.spent(b)
	Play.work(null)
	var i := 0
	for q: String in got:
		for j in int(got[q]):
			var what := q
			Bits.it.to_him(Bits.shape_of(q), at + Vector3(0, 0.3, 0), func() -> void: Play.give(what, 1), i * 0.1)
			i += 1
	if Play.S.has("seen"): Play.S.seen[what_] = 1
	Play.did("field:" + what_)
	Play.save()

static var _job: Foe = null      ## the beast he is at out there, and which cut comes next
static var _n := 0

static func at_it() -> bool: return _job != null

## Each frame, from Fight: the next cut. Struck in the middle of it, the beast lies there still.
static func go_on() -> void:
	if _job == null: return
	var h: Hero = Main.it.hero
	if not is_instance_valid(_job): return leave()
	if h.one.has("field"): return
	if _n == 0 or not h.one.is_empty(): return leave()
	var n := _n
	_n = 0
	_cut(_job, n)

static func leave() -> void:
	if is_instance_valid(_job): _job.held = false
	_job = null
	_n = 0
	Play.work(null)
