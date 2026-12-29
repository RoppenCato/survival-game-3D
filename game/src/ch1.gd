class_name Ch1
extends Node3D
## Chapter 1 as it is played (Robin's decisions: docs/chapters.md, docs/chapter-1-goals.md; the words are Lorne, LD's by their ids; every number is mine): Old Aslak and
## his brother, the village's blót and the first rune, the islands round and what folk say of them, swaps for salt, the wolves of the night, the Old Man, a claim stone and a home.
## The ship is ship.gd, the cave cave.gd, the people's days folk.gd. What has come to pass is in Play.S.c1.

const GROUND := 32.0                              ## how far a claim stone reaches
static var LOOKOUT: Vector2:      ## the great cairn on the mountain's top
	get: return Vector2(Data.home().lands[1].look[0], Data.home().lands[1].look[1]) if Waters.at_home() else Vector2(1e7, 1e7)
const DISHES := ["boarStew", "venisonBerries", "angelicaBroth", "smokedFish"]
const REST := 120.0                               ## seconds of peace after a pack is beaten; a night is five minutes long
const BEAT := 3.7                                 ## seconds between the lines of the rite
const PLACES := {0: "brynjasmark", 3: "saltvik", 4: "ulfarstad", 5: "tangholm"}
const ISLANDS := {4: "almey"}
## What folk know, a thing each, and the island (`l`) or place it is about: a question mark on the map (Robin, 2026-11-10).
const CLUES := [
	{"id": "cave", "t": "rumour.troll-cave.old-man", "at": Vector2(505.7, -14.3)}, {"id": "flint", "t": "rumour.flint.beaches", "l": 7}, {"id": "salt", "t": "rumour.saltvik.trade", "l": 2},
	{"id": "pines", "t": "rumour.aslak.pines", "l": 5}, {"id": "flax", "t": "rumour.flax.wild", "i": 0, "l": 3}, {"id": "gamli", "t": "rumour.tangholm.gamli", "l": 10},
	{"id": "elm", "t": "rumour.almey.elm", "l": 4}, {"id": "oldman", "t": "rumour.old-man.age", "i": 0, "l": 3}, {"id": "ruin", "t": "rumour.ulfarstad", "i": 1, "l": 3},
	{"id": "name", "t": "rumour.old-man.name"}, {"id": "root", "t": "rumour.roseroot"}]
const WHERE := {"pines": "the island in the far east", "flax": "Ulfar's island, north-east", "oldman": "Ulfar's island, north-east", "ruin": "Ulfar's island, north-east"}

static var it: Ch1
static var _rite := {}          ## the blót while it goes on: {t, i, ...}
static var _wolf: Variant = null
static var _stone := {}         ## the rune stone the storm raised
static var _old: Variant = null ## the Old Man
static var _old_stone: Node3D = null
static var _pack_t := 6.0
static var _pack := []          ## the last that came
static var _seen_t := 0.0

static func c() -> Dictionary: return Play.S.c1
static func holds(r: String) -> bool: return Play.S.runes.has(r)
static func riting() -> bool: return not _rite.is_empty() or Runes.at_rite()
static func old_man() -> Variant: return _old

static func _dist(q: Variant, p: Variant) -> float:
	return Vector2(q.x - p.x, q.z - p.z).length()

static func start(into: Node3D) -> void:
	it = Ch1.new()
	into.add_child(it)
	_rite = {}
	_wolf = null
	_stone = {}
	_old = null
	_old_stone = null
	_pack_t = 6.0
	_pack = []
	_stock()
	if not Waters.at_home(): return
	_lay_old_stone()
	if c().get("blot", 0) == 2:
		if c().get("rite"): _raise_stone(altar())
		else:
			var a = altar()
			var b = Beasts.make("wolf", a.x, a.z, {"once": true})
			b.hp = 0
			b.st = "dead"
			_lay_wolf(b)

# ---- what folk say of the islands ----

static func _land(id: int) -> Dictionary:
	for l in Data.home().lands:
		if int(l.id) == id: return l
	return {}

static func _where(q: Dictionary) -> Variant:
	if q.has("at"): return {"x": q.at.x, "z": q.at.y}
	if not q.has("l"): return null
	var l := _land(q.l)
	return {"x": l.cx, "z": l.cz, "l": q.l}

## The question marks on the map.
static func clues() -> Array:
	var o := []
	if not Waters.at_home(): return o
	for q in CLUES:
		if not c().get("clues", {}).has(q.id) or q.id == "flint" and Play.S.held.has("flint"): continue
		var w = _where(q)
		if w and not o.any(func(r): return _dist(r, w) < 20.0): o.append(w)
	return o

static func _clue(who: String) -> Array:
	var known: Dictionary = c().get_or_add("clues", {})
	var told: Dictionary = c().get_or_add("told", {})
	if told.get(who, 0) >= 2: return []
	var busy: bool = Quests.open_list().filter(func(q): return not q.main).size() > 1   # not a third errand while two are open
	for q in CLUES:
		if known.get(q.id, 0) or busy and q.id in ["salt", "gamli", "elm", "oldman"]: continue
		var a := Text.lines(q.t, {"place": WHERE.get(q.id, "the islands")})
		if a.is_empty(): continue
		told[who] = told.get(who, 0) + 1
		known[q.id] = 1
		Play.did("heard:" + q.id)
		return [a[q.i] if q.has("i") else a.pick_random()]
	return []

# ---- home: a stone raised, and on its ground a roof over a bed, and a fire (Robin, 2026-11-24) ----

static func land() -> Variant:
	for p in Build.pieces:
		if p.k == "claim3": return p
	return null

static func mine(p: Variant) -> bool:
	var s = land()
	return s != null and _dist(s, p) < GROUND

static func home() -> Variant:
	var s = land()
	if s == null: return null
	var bed = null
	var fire := false
	for p in Build.pieces:
		if _dist(p, s) >= GROUND: continue
		if p.k == "hearth": fire = true
		elif p.k == "bed" and bed == null and _roofed(p): bed = p
	return {"s": s, "bed": bed} if bed and fire else null

static func _roofed(p: Dictionary) -> bool:
	return Build.ceiling(p.x, p.z, p.y) < 1e8 or Houses.roof_over(p.x, p.z, p.y) < 1e8

# ---- who says what: each gives [lines, what follows] ----

static func _one(id: String) -> Array: return Play.line(id)

static func _said(who: String, what_: String) -> void: Play.did("talk:%s:%s" % [who, what_])

## Said once in full; afterwards something shorter.
static func _first(k: String, l: Array, then := Callable()) -> Array:
	if c().get(k): return []
	return [l, func():
		c()[k] = 1
		if then.is_valid(): then.call()
		Play.save()]

## What still stands between him and the sail: "blot", "land", "house", or "" for nothing.
static func sail_why() -> String:
	return "blot" if c().get("blot", 0) < 3 else "land" if land() == null else "house" if home() == null else ""

static func _aslak() -> Array:
	match c().get("aslak", 0):
		0: return [Text.lines("line.aslak.brother"), func():
			c().aslak = 1
			c().get_or_add("clues", {}).cave = 1
			_said("aslak", "brother")]
		1: return [_one("line.aslak.wait"), Callable()]
		2: return [Text.lines("line.aslak.found"), func():
			c().aslak = 3
			Play.spend("adze", 1)
			_said("aslak", "brother")
			Play.did("gave:adze:aslak")
			_lessons()]
	if not Play.S.held.has("l_ship"): return _craft(_lessons)
	var o := []
	if not Play.S.held.has("l_sail"):
		match sail_why():
			"blot": o = _first("sw", Text.lines("line.aslak.sail-wait"), _lessons)
			"land":
				o = _first("sl", Text.lines("line.aslak.sail-land"), func():
					Play.S.held.stoneTold = 1
					_said("aslak", "sail-land")
					_lessons())
				if o.is_empty(): o = [[Text.lines("line.aslak.sail-land")[1]], _lessons]
			"house":
				o = _first("sh", Text.lines("line.aslak.sail-house"), _lessons)
				if o.is_empty(): o = [[Text.lines("line.aslak.sail-house")[1]], _lessons]
			_: o = _first("so", Text.lines("line.aslak.sail-open"), func():
				_said("aslak", "sail-open")
				_lessons())
		return o if o else _craft(_lessons)
	if Play.S.season == "winter" and Ship.stage() > 2: o = _first("ice", Text.lines("line.aslak.winter"))      # she lies frozen in, and the way out waits for spring
	if o.is_empty(): o = _first("pv", Text.lines("line.aslak.provisions"))
	return o if o else _craft(_lessons if Ship.LESSONS.any(func(q): return not Play.S.held.has(q.id)) else Callable())

## What he says when he has nothing of his own to ask: once, of the red figures in the cave, if he has been told of them by who saw them.
static func _craft(then: Callable) -> Array:
	var o := _first("dr", Text.lines("line.aslak.drawn"), then) if c().get("tr", {}).has("4") else []
	return o if o else [_one("line.aslak.craft"), then]

static func _hallveig() -> Array:
	match c().get("blot", 0):
		0: return [Text.lines("line.blot.wait"), func():
			c().blot = 1
			_said("hallveig", "wait")]
		1: return [_one("line.blot.wait"), Callable()]
		2:
			if c().get("rite"): return [[Text.lines("line.blot.rite")[6]], Callable()]     # it has been, and the stone waits for him
			return [[Text.lines("line.blot.wolf")[1]], dusk]
		3: return [Text.lines("line.blot.altar"), func():
			c().blot = 4
			_said("hallveig", "altar")]
	if Runes.due() and c().get("due_said") != Play.S.turned: return [[_due("villager")], func(): c().due_said = Play.S.turned]
	return [_one("line.blot.after"), Callable()]

static func _jorunn() -> Array:
	var greet := Text.lines("line.jorunn.greet")
	if not c().has("jor"): return [greet.slice(0, 2), func():
		c().jor = 1
		_flint_known()
		_said("jorunn", "greet")
		_swaps()]
	if not Data.items().SWAPS.any(func(s): return Play.can(s.c)) and randf() < 0.6: return [_one("line.jorunn.nothing"), _swaps]
	return [[greet[2]], _swaps]

## Her price is told: the beach nearest hers where flint still lies is marked, so that the way there was not for nothing (mine).
static func _flint_known() -> void:
	c().get_or_add("clues", {}).flint = 1

static func _gamli() -> Array:
	var lesson := Text.lines("line.fisherman.lesson")
	match c().get("gamli", 0):
		0: return [Text.lines("line.fisherman.meet") + lesson.slice(0, 1), func():
			c().gamli = 1
			Play.S.held.l_fish = 1
			UI.fresh()
			UI.note("Now you know how a rod is made")
			_said("gamli", "meet")]
		1:
			if not Play.count("rod"): return [[lesson[0]], Callable()]
			return [lesson.slice(1), func():
				c().gamli = 2
				UI.keys([["Left mouse", "cast, and pull when he bites"], ["Hold", "draw him in; let go when he runs"]], 14)
				_said("gamli", "lesson")]
	c().g2 = c().get("g2", 0) + 1
	var id := "line.gamli.apart" if int(c().g2) % 3 == 0 else "line.fisherman.after"
	if Play.S.did.has("seen:shadow") and (not c().has("g_deep") or int(c().g2) % 5 == 0):
		id = "line.fisherman.shadows"
		c().g_deep = 1
	elif Play.S.season == "winter" and int(c().g2) % 2: id = "line.fisherman.ice"
	return [_one(id), Callable()]

## Whether a line is his to say now. In brackets before it stand a calling, a name, or the seasons it belongs to: "(fisher winter)". For Arnor: how his farm stands, "burnt" or "whole".
static func _fits(s: String, q: Variant) -> bool:
	if not s.begins_with("("): return true
	var words := Array(s.substr(1, s.find(")") - 1).split(" "))
	var when := words.filter(func(w): return w in Runes.YEAR)
	return (when.is_empty() or Play.S.season in when) and words.all(func(w): return w in when or w in [q.get("role"), q.get("n")])

## One line by turns, of those that are his to say now; none if there is none.
static func _of(id: String, q: Variant) -> Array:
	for i in Text.lines(id).size():
		var s: String = _one(id)[0]
		if _fits(s, q): return [_bare(s)]
	return []

## What is said when the season is at its end and waits for a blót.
static func _due(who: String) -> String: return _bare(Text.lines("line.year.due." + Runes.next()).filter(func(s): return s.begins_with("(%s)" % who))[0])

## What there is to talk of just now, the commonest several times over: a greeting and one's own work; now and then Ormr, the trolls and the south; the year, the ice, the stars
## of an evening, and what goes by under the boats once he has seen it himself.
static func _topics() -> Array:
	var o := ["line.folk.greeting", "line.folk.greeting", "line.folk.greeting", "line.folk.roles", "line.folk.roles", "line.folk.roles", "line.folk.ormr", "rumour.trolls.north", "rumour.south.town"]
	if Play.S.season in ["winter", "spring"]: o += ["line.folk.season", "line.folk.season", "line.folk.season"]
	if Play.S.season == "winter": o += ["line.folk.ice", "line.folk.ice"]
	if Sky3.now.night > 0.6 and Sky3.now.hid < 0.2: o += ["line.folk.stars", "line.folk.stars"]
	if Play.S.did.has("seen:shadow"): o += ["rumour.sea.shadows", "rumour.sea.shadows"]
	return o

static func _folk(q: Variant) -> Array:
	var own := Text.lines("line.folk.own").filter(func(s): return s.begins_with("(%s)" % q.n))       # who they are, before anything else
	var said: Dictionary = c().get_or_add("own_said", {})
	if own.size() > int(said.get(q.n, 0)):
		said[q.n] = int(said.get(q.n, 0)) + 1
		return [[_bare(own[said[q.n] - 1])], Callable()]
	var told := _clue(q.n)
	if told: return [told, Callable()]
	var roll := randf()
	if c().get("oldman") and not c().get_or_add("om_told", {}).has(q.n):
		c().om_told[q.n] = 1
		return [_one("line.folk.old-man-dead"), Callable()]
	if c().get("ruin") and roll < 0.15: return [Text.lines("line.folk.ruin"), Callable()]
	if roll < 0.35 and Runes.due(): return [[_due("villager")], Callable()]
	if roll < 0.40 and c().get("aslak", 0) < 2: return [_one("line.folk.wolves"), Callable()]
	var o := _of(_topics().pick_random(), q)
	return [o if o else _of("line.folk.greeting", q), Callable()]

## A line without the word in brackets that says whose it is.
static func _bare(s: String) -> String:
	return s.substr(s.find(") ") + 2) if s.begins_with("(") else s

static func words(q: Variant) -> Array:
	match q.n:
		"Old Aslak": return _aslak()
		"Hallveig": return _hallveig()
		"Jorunn": return _jorunn()
		"Gamli": return _gamli()
		"Eadric": return [_of("line.eadric.talk", q), _said.bind("eadric", "talk")]
	var south := Ch2.words(q)
	if south: return south
	var small := Tasks.words(q.n)
	return small if small else _folk(q)

static func talk_to(q: Variant) -> void:
	var w := words(q)
	Play.converse(q.n, w[0].map(_bare), w[1], q)

# ---- shops ----

static func _swaps() -> void:
	UI.shop("Jorunn", "Salt for what her beach does not give", func(): return Data.items().SWAPS.map(func(s):
		var had: bool = s.has("once") and (Play.count(s.it) > 0 or not Play.pieces("loom").is_empty())     # lost, they can be had again: there is no ship without them
		return {"it": s.it, "n": int(s.n), "c": s.c, "ok": not had and Play.can(s.c), "why": "You have it" if had else "", "label": "Swap", "go": _swap.bind(s)}))

static func _swap(s: Dictionary) -> String:
	if not Play.room(s.it, int(s.n)): return ""
	Play.pay(s.c)
	Play.give(s.it, int(s.n))
	Snd.say("lay", 0.7)
	var loom: bool = s.it == "loomParts"
	if loom:
		c().loom = 1
		UI.note("A loom can be built now")
	Play.did("swapped:" + s.it)
	Play.save()
	return Text.lines("line.jorunn.loom")[1] if loom else _one("line.jorunn.swap")[0]

const HELD_BACK := {"blot": "Not before the village's blót", "land": "Not before a stone of yours stands", "house": "Not before you have a roof, a bed and a fire on your ground"}

static func _lessons() -> void:
	UI.shop("Old Aslak", "What the two of them knew", func(): return (Data.items().LESSONS + Ship.LESSONS).map(func(q):
		var has: bool = Play.S.held.has(q.id)
		var before: bool = q.has("after") and not Play.S.held.has(q.after)
		var why: String = "Learnt" if has else ("The craft first" if q.after == "l_ship" else "The sail first") if before else HELD_BACK.get(sail_why(), "") if q.id == "l_sail" else ""
		return {"name": q.n, "text": q.t, "pic": "sailcloth" if q.id == "l_sail" else q.get("pic", "rope"), "c": q.c, "ok": why == "" and Play.can(q.c), "why": why, "label": "Learn", "go": _learn.bind(q)}))

static func _learn(q: Dictionary) -> String:
	Play.pay(q.c)
	Play.S.held[q.id] = 1
	Play.S.held.stoneTold = 1
	UI.fresh()
	Snd.say("chop", 0.5)
	Play.did("learnt:" + q.id.substr(2))
	if q.id == "l_sail" and sail_why() == "" and not c().get("so"):     # both crafts at one visit: what he says of the sail is on the board
		c().so = 1
		_said("aslak", "sail-open")
	Play.save()
	if Ship.LESSONS.has(q): return Text.lines("line.aslak.craft")[2]
	return Text.lines("line.aslak.craft")[1] if q.id == "l_ship" else Text.lines("line.aslak.provisions")[0]

## The pot over a village's fire: a dish learnt at each stir, as long as there are any.
static func pot_has_more() -> bool: return DISHES.any(func(d): return not Play.S.held.has("d_" + d))

static func _pot() -> void:
	for d in DISHES:
		if Play.S.held.has("d_" + d): continue
		Play.S.held["d_" + d] = 1
		UI.fresh()
		UI.toast(d, 0, "learnt")
		Play.did("learnt:dish")
		break
	Snd.say("drip", 1.0)
	Play.converse("By the pot", _one("line.folk.pot"), func(): Cooking.open(Play.by_fire().id) if Play.by_fire() else null)
	Play.save()

# ---- the blót ----

static func altar() -> Variant:
	if not Waters.at_home(): return null
	for p in Village.places:
		if int(p.i) == 0: return p.get("altar")
	return null

static func _lay_wolf(b: Variant) -> void:
	_wolf = b
	var a = altar()
	Beasts.lay(b, Vector3(a.x - 0.35, a.y + 1.02, a.z), 1.57)
	Fight.lay_on(b, Borne.slab(a))

static func _offer() -> void:
	var b = Fight.hand_over()
	if b == null: return
	_lay_wolf(b)
	c().blot = 2
	Snd.say("lay", 1.2)
	Play.did("offered:wolf")
	Play.converse("Hallveig", Text.lines("line.blot.wolf"))
	Play.save()

## Dusk falls, and the village stands round the stones.
static func dusk() -> void:
	UI.fade(func():
		var a = altar()
		var h = Main.it.hero
		if Play.S.day.t < 19.7 and Play.S.day.t > 4.0: Play.S.day.t = 19.7
		var V: Array = Folk.of(0)
		for i in V.size():
			var her: bool = V[i].n == "Hallveig"      # she stands to one side behind the stones: from none of the places the eye goes through does the post hide her
			var u: float = 2.1 if her else -1.9 + i / float(V.size()) * 3.8
			var r := 1.95 if her else 4.2
			Folk.put(V[i].n, a.x + sin(u) * r, a.z + cos(u) * r, u + PI)
		h.p = Vector3(a.x + 1.2, Land.height(a.x + 1.2, a.z + 5.2), a.z + 5.2)
		h.drawn = h.p.y
		h.yaw = PI + 0.2
		Play.S.away = true      # nobody stands before the stones with a drawn sword; he has it again when he has taken the stone
		Play.wear()
		Main.it.view.yaw = h.yaw
		Main.it.view.pitch = 0.10
		_rite = {"t": -1.2, "i": -1}, 0.8)

## The eye goes slowly round the stones while the rite is said, over the heads of those who stand there: nobody's back hides it (mine). First what lies on the stones,
## then lower and further off as the storm comes. front: where he stands, as a direction from the stones; until: when he has his own eye again.
static func watch(a: Dictionary, t: float, front: float, until: float) -> void:
	var v: View = Main.it.view
	if t >= until:
		v.shows = null
		return
	var u := clampf((t + 1.2) / (until + 1.2), 0.0, 1.0)
	var storm_ := smoothstep(0.5, 0.82, u)
	v.shows = {"at": Vector3(a.x, a.y + lerpf(0.45, 1.9, storm_), a.z), "yaw": front + lerpf(0.95, -0.55, smoothstep(0.0, 1.0, u)), "pitch": lerpf(0.36, 0.15, storm_),
		"far": lerpf(lerpf(10.0, 8.4, smoothstep(0.0, 0.42, u)), 11.0, storm_), "aside": 0.0, "cut": true}

## Six lines, the storm, then the last.
static func _rite_tick(dt: float) -> void:
	var a = altar()
	var said := Text.lines("line.blot.rite")
	var q := _rite
	q.t += dt
	if not q.has("last"): watch(a, q.t, 0.0, BEAT * 7.7)
	var i := floori(q.t / BEAT)
	if i != q.i and i >= 0:
		q.i = i
		if i < 6:
			UI.speech("Hallveig", said[i])
			Snd.say("talk", 3.0)
			if i == 2:
				Snd.say("cut", 0.8)
				Bits.burst("blood", Vector3(a.x, a.y + 1.2, a.z), 16)
			elif i == 3: Snd.say("gather", 2.0)
			elif i == 4: Snd.say("rise", 2.2)
		elif i == 6: UI.speech(null)
	var up := clampf((q.t - BEAT * 2.4) / (BEAT * 2.2), 0.0, 1.0)
	var out := maxf(0.0, (q.t - BEAT * 7.6) / 6.0)
	Main.it.storm(maxf(0.0, up - out))
	if q.t > BEAT * 5.4 and not q.has("far"):
		q.far = true
		_lightning(a.x - 46.0, a.z - 60.0, 0.4)
	if q.t > BEAT * 6.35 and not q.has("hit"):
		q.hit = true
		_lightning(a.x + 1.0, a.z + 1.75)
		_raise_stone(a)
	if q.t > BEAT * 7.7 and not q.has("last"):
		q.last = true
		Main.it.view.shows = null
		UI.speech(null)
	if out < 1.0: return
	_rite = {}
	Main.it.storm(0.0)
	if c().get("blot", 0) == 2: c().rite = 1     # he may have the stone in his hand already
	if Play.talk == null: UI.speech("Hallveig", said[6])
	Play.later(4.2, func(): if Play.talk == null: UI.speech(null))
	Folk.feast(0, 150.0)      # "Now we eat"
	Folk.release(0)
	if _wolf:
		Beasts.gone(_wolf)
		_wolf = null
	Play.save()

## A stone set up at a given height, turned as it stands.
static func _stand(name: String, tall: float, at: Vector3, turn: Vector3) -> MeshInstance3D:
	var m := Things.it.one(name)
	it.add_child(m)
	m.scale = Vector3.ONE * tall / m.mesh.get_aabb().size.y
	m.position = at
	m.rotation = turn
	return m

static func _raise_stone(a: Variant) -> void:
	if _stone: return
	var x: float = a.x + 1.0
	var z: float = a.z + 1.75
	var y := Land.height(x, z) - 0.04
	_stone = {"m": _stand("rune_ar", 0.95, Vector3(x, y, z), Vector3(0, 0.5, 0)), "x": x, "y": y, "z": z}

static func _take_rune() -> void:
	Play.converse("Hallveig", Text.lines("line.blot.rune"), func():
		Play.S.runes.ar = 1
		c().blot = 3
		c().rite = 0
		c().due = 1
		Play.S.away = false
		Play.wear()
		if _stone:
			_stone.m.queue_free()
			_stone = {}
		UI.card("Ár", "Plenty. What you gather with your hands gives one more.")
		Snd.say("wake", 5.0)
		Play.did("rite")
		Play.save())

# ---- stones of his own ----

## A few blows with the mallet, each with what it does, then what comes of them.
static func _knocks(n: int, at: Variant, each: Callable, end: Callable) -> void:
	var h = Main.it.hero
	h.turn_to = atan2(at.x - h.p.x, at.z - h.p.z)
	var o: Dictionary = Fight.STROKE.knock.duplicate()
	o.merge({"dur": 0.5, "root": true, "on": func():
		each.call()
		if n > 1: _knocks(n - 1, at, each, end)
		else: end.call()}, true)
	h.act("overhead", o)

static func _carve(p: Dictionary) -> void:
	Play.hero().give("R", "mallet")
	Play.later(3.6, Play.wear)     # out of his hand again, also if something struck him as he worked
	_knocks(6, p, func():
		Snd.say("carve", 4.0, 0.9 + randf() * 0.2)
		Snd.say("chop", 0.4, 1.5)
		Bits.burst("stone", Vector3(p.x, p.y + 0.35, p.z), 5, 0.6), func():
		Build.turn_into(p, "claim2")
		Play.wear()
		_arnor_says(0)
		Play.save())

static func _pour(p: Dictionary) -> void:
	Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 1.1, "hit": 0.5, "root": true, "on": func():
		if not Play.can({"wolfBlood": 1}): return
		Play.spend("wolfBlood", 1)
		c().filled = 1
		Snd.say("drip", 6.0)
		Bits.burst("blood", Vector3(p.x, p.y + 0.4, p.z), 14, 0.8)
		_arnor_says(1)
		Play.save()})

static func _lift(p: Dictionary) -> void:
	Play.hero().act("pickup", {"from": 0.05, "to": 0.5, "dur": 1.5, "hit": 0.7, "root": true, "on": func():
		Build.turn_into(p, "claim3")
		c().filled = 0
		Snd.say("stone", 1.2, 0.7)
		Snd.say("thud", 1.4, 0.7)
		Bits.burst("dust", Vector3(p.x, p.y + 0.1, p.z), 24, 1.4)
		var name_: String = Play.S.name
		UI.card("Thorgunnastad" if _dist(p, {"x": -9.0, "z": 17.0}) < 60.0 else name_ + "'s land" if name_ else "Your land", "The stone stands. What you build round it is home.")
		_arnor_says(2)
		Play.did("claimed")
		Play.save()})

static func _arnor_says(i: int) -> void:
	if Main.it.smith.d > 14.0: return
	UI.speech("Arnor", Text.lines("line.arnor.stone")[i])
	Play.later(5.2, func(): if Play.talk == null: UI.speech(null))

# ---- what E does here, beyond chapter 0's (Play.what) ----

## With something on his shoulders: out of the cave, or the wolf onto the stones.
static func carry(p: Vector3) -> Variant:
	if Cave.inside():
		var out := []
		Cave.what(func(label, x, y, z, _d, go, _more = {}): if label.begins_with("Go out") or label.begins_with("Climb"): out.append({"label": label, "x": x, "y": y, "z": z, "go": go}), p)
		return out[0] if out else null
	var b = Fight.carrying()
	var a = altar()
	if b and a and b.k == "wolf" and c().get("blot", 0) == 1 and _dist(a, p) < 3.4: return {"label": "Lay it on the altar", "x": a.x, "y": a.y + 1.8, "z": a.z, "go": _offer}
	return null

static func what(add: Callable, p: Vector3, h: Variant) -> void:
	if Cave.inside():
		Cave.what(add, p)
		return
	var asks: Array = Quests.marks().map(func(m): return m.get("q")) if Folk.near(p) else []
	var q = Folk.near(p, h.yaw, asks)
	if q and not riting() and not Houses.between(p.x, p.z, q.x, q.z, p.y):
		add.call("Talk", q.x, q.y + (1.35 if q.sits else 2.0), q.z, -1.2 if q in asks else q.d * 0.7, talk_to.bind(q), {"who": q})
	var mouth: Dictionary = Cave.MOUTH
	if mouth and _dist(mouth, p) < 3.6: add.call("Go in", mouth.x, Land.height(mouth.x, mouth.z) + 1.7, mouth.z, 0.4, Cave.enter)
	if not c().has("look") and Vector2(p.x, p.z).distance_to(LOOKOUT) < 3.4: add.call("Look out over the sea", LOOKOUT.x, Land.height(LOOKOUT.x, LOOKOUT.y) + 2.2, LOOKOUT.y, 0.5, _look_out)
	var a = altar()
	if a and c().get("blot", 0) == 1 and _dist(a, p) < 3.0: add.call("Lay a wolf on the altar", a.x, a.y + 1.8, a.z, 0.6, UI.note.bind("Kill a wolf, take it on your shoulders and carry it here"))
	if a and c().get("blot", 0) == 2 and not riting() and not c().get("rite") and _dist(a, p) < 3.2: add.call("Wait for dusk", a.x, a.y + 2.0, a.z, -1.5, dusk)   # somebody with a word for him stands there too: what he looks at decides
	if _stone and (c().get("rite") or _rite.has("last")) and _dist(_stone, p) < 2.6: add.call("Take up the stone", _stone.x, _stone.y + 1.2, _stone.z, -1.0, _take_rune)
	for s in Build.pieces:
		if s.k in ["claim", "claim2"] and _dist(s, p) < 2.3: _at_stone(s, add)
		elif s.k == "loom" and _dist(s, p) < 2.0: add.call("Weave", s.x, s.y + 1.7, s.z, 0.1, func(): UI.open("bag"))
	for f in Village.fires:
		if f.get("big") and int(f.get("l", 0)) != 3 and _dist(f, p) < 2.6:
			if pot_has_more(): add.call("Taste what is in the pot", f.x, f.y + 1.4, f.z, 0.9, _pot)
	if _old and not _old.alive and not c().has("oldman") and _dist(_old, p) < 3.2: add.call("Skin the Old Man", _old.x, _old.y + 1.6, _old.z, -1.0, _skin)
	if _old_stone and _dist(_old_stone.position, p) < 2.6: add.call("Take up the stone", _old_stone.position.x, _old_stone.position.y + 1.05, _old_stone.position.z, -1.1, _strong)
	Ship.what(add, p)

static func _at_stone(s: Dictionary, add: Callable) -> void:
	var blood := {"wolfBlood": 1}
	if s.k == "claim": add.call("Carve your name", s.x, s.y + 0.9, s.z, -0.4, _carve.bind(s))
	elif c().get("filled"): add.call("Raise it", s.x, s.y + 0.9, s.z, -0.4, _lift.bind(s))
	else: add.call("Pour blood in the runes", s.x, s.y + 0.9, s.z, -0.4, _pour.bind(s) if Play.can(blood) else UI.lack.bind(blood), {"c": blood})

## The lookout on the mountain: the whole of home water, once.
static func _look_out() -> void:
	c().look = 1
	for q in CLUES:
		if _where(q) and q.id != "cave" and not c().get_or_add("clues", {}).has(q.id): c().clues[q.id] = 0
	UI.reach()
	UI.card("Home water", "From up here you can see every island of it.")
	Snd.say("page", 3.0)
	Play.save()

# ---- wolves by night: three or four together, round about him, kept off by a torch (Robin, 2026-10-29) ----

static func _dark() -> bool: return Play.S.day.t > 21.6 or Play.S.day.t < 4.6

static func _packs(dt: float) -> void:
	var out: Array = Beasts.list.filter(func(b): return b.k == "wolf" and b.night)
	if not _dark():
		for b in out:
			if b.alive and b.st != "leave":
				b.st = "leave"
				b.t = 25.0
		return
	var h = Main.it.hero
	if _pack and _pack.all(func(b): return not is_instance_valid(b) or not b.alive):      # one pack is beaten: time to get a wolf home on his back before the next is on his track (mine)
		_pack = []
		_pack_t = REST
	_pack_t -= dt
	if _pack_t > 0.0 or h.fixed or h.down or Play.S.aboard or Cave.inside() or Runes.at_rite() or out.any(func(b): return b.alive): return
	_pack_t = 9.0
	var p: Vector3 = h.p
	var hunted: Array = [1] if Waters.at_home() else Waters.it.packs      # the islands where they hunt
	if Land.coast(p.x, p.z) < 20.0 or not hunted.map(func(id): return _land(int(id))).any(func(l): return Vector2(p.x - l.cx, p.z - l.cz).length() <= l.r + 40.0): return
	if Village.place_at(p.x, p.z, 85) or mine(p) or randf() < 0.45: return
	pack(p.x, p.z, 3 + (1 if randf() < 0.4 else 0))

static func pack(x: float, z: float, n: int) -> Array:
	for t in 30:
		var a := randf() * TAU
		var r := 34.0 + randf() * 10.0
		var X := x + sin(a) * r
		var Z := z + cos(a) * r
		if Land.coast(X, Z) < 12.0: continue
		var P := []
		for i in n:
			var b = Beasts.make("wolf", X + (randf() - 0.5) * 6.0, Z + (randf() - 0.5) * 6.0, {"once": true, "night": true, "see": 30.0, "leash": 95.0})
			b.want = atan2(x - X, z - Z)
			b.go = 1.0
			b.t = 30.0
			b.home = 1e9
			P.append(b)
		for b in P: b.pack = P
		if n > 1: P[0].size = 1.16      # the one that leads them is the largest
		_pack = P
		Snd.at("howl", Vector3(X, Land.height(X, Z) + 1.0, Z), 2.0)
		return P
	return []

# ---- what lives on the other islands ----

static func _stock() -> void:
	var R := RandomNumberGenerator.new()
	R.seed = 77
	if not Waters.at_home():
		_stock_there(R)
		return
	for l in Data.home().lands:
		var id := int(l.id)
		if id == 0: continue
		var big: bool = l.r > 110.0
		var dens: Array[Vector2] = []
		_let_live(R, l, 40 if id == 1 else 7 if big else 0, "deer", dens)
		_let_live(R, l, 36 if id == 1 else 0 if id == 3 else 5 if big else 0, "boar", dens)
	_old_man_home()
	for p in Village.places:
		if p.role != "ruin": _livestock(R, p)

## In another water: what its water.json says (beasts: {kind: [[island, how many], ...]}), and the beasts of its villages.
static func _stock_there(R: RandomNumberGenerator) -> void:
	var dens := {}
	for k: String in Waters.it.beasts:
		for q: Array in Waters.it.beasts[k]:
			if not dens.has(int(q[0])):
				var L: Array[Vector2] = []
				dens[int(q[0])] = L
			_let_live(R, _land(int(q[0])), int(q[1]), k, dens[int(q[0])])
	for p in Village.places:
		if p.role != "ruin" and not p.get("bare"): _livestock(R, p)

## So many of a kind on an island, some two or three together, their homes well apart so that there is game wherever he goes (Robin, 2026-12-28: "more boar and deer on the bigger island").
static func _let_live(R: RandomNumberGenerator, l: Dictionary, n: int, kind: String, dens: Array[Vector2]) -> void:
	var mouth: Dictionary = Cave.MOUTH
	for t in 900:
		if n <= 0: return
		var x: float = l.cx + (R.randf() - 0.5) * 2.0 * l.r
		var z: float = l.cz + (R.randf() - 0.5) * 2.0 * l.r
		if Land.coast(x, z) < 14.0 or Village.place_at(x, z, 75 if kind == "deer" else 62) or mouth and _dist(mouth, {"x": x, "z": z}) < 40.0: continue
		if Things.near(x, z).any(func(q): return absf(q[0] - x) < 2.0 and absf(q[1] - z) < 2.0): continue
		var y := Land.height(x, z)
		if [Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)].any(func(o): return absf(Land.height(x + o.x, z + o.y) - y) > 3.4): continue
		var apart := 34.0 if t < 500 else 22.0
		if dens.any(func(q): return q.distance_to(Vector2(x, z)) < apart): continue
		dens.append(Vector2(x, z))
		for i in mini(n, 1 + int(R.randf() < 0.55) + int(kind == "deer" and R.randf() < 0.3)):
			var q := Vector2(x, z) + Vector2.from_angle(R.randf() * TAU) * (0.0 if i == 0 else 3.0 + R.randf() * 3.0)
			if i and Things.near(q.x, q.y).any(func(s): return Vector2(s[0], s[1]).distance_to(q) < s[2] + 1.0): continue
			Beasts.make(kind, q.x, q.y, {"den": [[x, z]], "home": 24.0})
			n -= 1

## The Old Man of the flax (Robin, 2026-11-10): alone on Ulfar's island, in the fields gone wild.
static func _old_man_home() -> void:
	if c().has("oldman"): return
	var F: Array = Things.grow.filter(func(g): return g.k == "flax" and int(g.l) == 3)
	if F.is_empty(): return
	var mid := Vector2.ZERO
	for g in F: mid += Vector2(g.x, g.z) / F.size()
	var best: Dictionary = F[0]
	for g in F:
		if mid.distance_to(Vector2(g.x, g.z)) < mid.distance_to(Vector2(best.x, best.z)): best = g
	_old = Beasts.make("bear", best.x, best.z, {"once": true, "den": [[best.x, best.z]], "home": 34.0, "leash": 80.0})
	if _old: _old.keep = true
	var fell = c().get("om_fell")
	if _old and fell:            # felled and not yet skinned: he lies where he fell
		_old.hp = 0
		_old.st = "dead"
		_old.one = {"n": "death", "t": 1.0, "d": 0.75}
		Beasts.set_down(_old, fell[0], fell[1])
		_old.position = _old.p
		Fall.lying(_old.fig, c().get("om_lies", PackedVector3Array()))

## He walks the flax fields and comes to whoever pulls the flax (Robin, 2026-11-15): not at a run, he has come to see who it is.
static func flax_pulled(g: Dictionary) -> void:
	if _old == null or not _old.alive or not _old.calm() or _dist(_old, g) > 190.0: return
	_old.hx = g.x
	_old.hz = g.z
	_old.roam = 14.0
	_old.bound = _dist(_old, g) > 14.0

static func _livestock(R: RandomNumberGenerator, p: Dictionary) -> void:
	var f: Array = p.focus
	var put := func(kind: String, x: float, z: float, n: int, r: float):
		for i in n:
			var s = Village.free_spot(x + (R.randf() - 0.5) * r, z + (R.randf() - 0.5) * r, 0.7, 0.5, 14)
			if s: Beasts.make(kind, s.x, s.z, {"home": r})
	var small: bool = int(p.i) == 5 if Waters.at_home() else p.get("small", false)
	var hay = null
	for q in _land(int(p.l)).get("fields", []):
		if hay == null and str(q[4]) == "hay" and Vector2(q[0] - f[0], q[1] - f[1]).length() < 80.0: hay = q
	if hay:
		put.call("cow", hay[0], hay[1], 2, 9.0)
		put.call("sheep", hay[0] + 6.0, hay[1] + 5.0, 4, 10.0)
	elif not small: put.call("sheep", f[0] - 24.0, f[1] + 6.0, 3, 9.0)
	if not small: put.call("goat", f[0] + 12.0, f[1] + 9.0, 2, 7.0)
	put.call("hen", f[0] + 5.0, f[1] + 5.0, 2 if small else 5, 6.0)

static func _skin() -> void:
	_knocks(6, _old, func():
		Snd.say("cut", 0.9, 0.85)
		Bits.burst("blood", Vector3(_old.x, _old.y + 0.6, _old.z), 10, 1.2), func():
		var got: Dictionary = Data.items().CUTS.bear
		for k in got: Play.give(k, int(got[k]))
		c().oldman = 1
		c().om_at = [_old.x + 1.8, _old.z + 0.8]
		Beasts.gone(_old)
		_old = null
		_lay_old_stone()
		Play.save())

static func _lay_old_stone() -> void:
	if c().get("oldman", 0) != 1 or _old_stone: return
	var r: Array = c().om_at
	_old_stone = _stand("rune_strong", 0.7, Vector3(r[0], Land.height(r[0], r[1]) - 0.05, r[1]), Vector3(0.25, 0.7, 0.2))

static func _strong() -> void:
	Play.converse("", [Text.lines("line.rune.strong-back")[1]], func():
		Play.S.runes.strong = 1
		c().oldman = 2
		if _old_stone: _old_stone.queue_free()
		_old_stone = null
		UI.card("Bear strength", "What you carry on your shoulders does not slow you.")
		Snd.say("wake", 5.0)
		Play.save())

# ---- the morning: the season the blót called, and Arnor on his way over ----

static func morning() -> void:
	if c().get("due"):
		c().due = 0
		c().autumn = 1       # the village's blót has been: the first summer is over
		Runes.turn()
	if Play.S.q == "done" and not c().has("arnor") and home() != null:
		c().arnor = 1
		var s = land()
		var f = Village.free_spot(s.x, s.z, 1.0, 2.5, 16)
		if f == null: f = s
		c().arnor_at = [f.x, f.z]

static func arnor_at() -> Variant:
	var a = c().get("arnor_at")
	if a == null: return null
	var s = land()
	return {"x": a[0], "z": a[1], "yaw": atan2(s.x - a[0], s.z - a[1]) if s else 0.0}

## The steading's other houses stand whole (Houses, seen.steading), and he has not yet said so.
static func unsaid_mended() -> bool: return Play.S.seen.has("steading") and not Play.S.did.has("talk:arnor:steading")

static func arnor_words() -> Variant:
	if not c().has("arnor"): return null
	if c().arnor == 1: return [Text.lines("line.arnor.arrive"), func(): c().arnor = 2]
	if unsaid_mended(): return [Text.lines("line.arnor.mended.away"), Play.did.bind("talk:arnor:steading")]
	if Play.count("sailcloth") and not c().has("arnor_loom"): return [Text.lines("line.arnor.loom"), func(): c().arnor_loom = 1]
	if c().arnor == 2: return [Text.lines("line.arnor.settle"), func(): c().arnor = 3]
	var later: Variant = Ch2.arnor()
	if later: return later
	if not c().has("arnor_altar") and Build.pieces.any(func(p): return p.k == "altarO" and mine(p)): return [Text.lines("line.altar.seen").map(_bare), func(): c().arnor_altar = 1]
	if Runes.due() and c().get("arnor_due") != Play.S.turned: return [[_due("arnor")], func(): c().arnor_due = Play.S.turned]
	return [_one("line.arnor.home"), Callable()]

## At the hero's own blót Arnor says a word, if he lives near enough to stand by.
static func arnor_by(id: String) -> void:
	if not c().get("arnor") or Main.it.smith.d > 30.0 or Play.talk != null: return
	UI.speech("Arnor", _bare(Text.lines(id)[0]))
	Snd.say("talk", 1.2)
	Play.later(4.2, func(): if Play.talk == null: UI.speech(null))

# ---- pieces that wait for something ----

static func may_build(k: String) -> bool:
	var held: Dictionary = Play.S.held
	match k:
		"claim": return Waters.at_home() and not Build.pieces.any(func(p): return p.k.begins_with("claim")) and (Play.S.quests.has("quest.home") or held.has("wolfBlood") or held.has("stoneTold") or c().get("aslak", 0) > 2)
		"altarO": return c().get("blot", 0) > 3
		"loom": return c().has("loom")
		"butch": return land() != null
		"slip": return Waters.at_home() and held.has("l_ship") and not Build.pieces.any(func(p): return p.k == "slip")
		"logBig", "floorBig": return held.has("timber")
		"pier": return held.has("l_ship") or held.has("timber")
		"elmW", "floorE", "elmBench", "elmTable": return held.has("elmWood")
		"bearRug": return held.has("bearPelt")
		"rug": return held.has("wolfPelt")
		"charClamp", "furnace", "smithHearth", "anvil": return Smithy.may()
	return true

## Why it may not be laid there, or "".
## Nobody builds in a village where people live, unless its ground is his (Robin, 2026-12-28). Gives the word for it, or "".
static func theirs(x: float, z: float) -> String:
	for p in Village.places:
		if p.role == "ruin": continue
		var b: Array = p.box
		if x > b[0] - 8.0 and x < b[2] + 8.0 and z > b[1] - 8.0 and z < b[3] + 8.0 and not mine({"x": x, "z": z}): return "This is %s, and not yours to build in" % p.name
	return ""

static func refuse(g: Dictionary) -> String:
	match g.k:
		"butch": return "" if mine(g) else "Only on your own ground"
		"claim": return "That is their ground" if Village.place_at(g.x, g.z, 70) and _dist(g, {"x": -9.0, "z": 17.0}) >= 70.0 else ""
		"altarO": return "Under the open sky" if _roofed(g) else ""
		"slip":
			var why = Ship.refuse(g)
			return why if why else ""
	return ""

# ---- each frame ----

static func tick(dt: float) -> void:
	if it == null: return
	if _rite: _rite_tick(dt)
	Runes.tick(dt)
	if Cave.inside(): return
	_packs(dt)
	_seen_t -= dt
	if _seen_t < 0.0:
		_seen_t = 0.7
		_come_upon()
		_not_to_me()

static var _called := -99.0

## With the wolf on his back he cannot talk with her: she calls to him where it goes, when he comes to her with it.
static func _not_to_me() -> void:
	var b = Fight.carrying()
	if not b or b.k != "wolf" or c().get("blot", 0) != 1 or Play.talk != null or Play.now - _called < 25.0: return
	var q = Folk.by_name("Hallveig")
	var h: Hero = Main.it.hero
	if q == null or _dist(q, h.p) > 6.0 or _dist(altar(), h.p) < 5.0: return
	_called = Play.now
	UI.speech("Hallveig", Text.lines("line.blot.carry")[0])
	Snd.say("talk", 1.2)
	Play.later(4.2, func(): if Play.talk == null: UI.speech(null))

## Places and beasts he comes upon for the first time.
static func _come_upon() -> void:
	var p: Vector3 = Main.it.hero.p
	if not Play.S.aboard and Land.coast(p.x, p.z) > 5.0 and Waters.at_home():
		for l in Data.home().lands:
			var id := int(l.id)
			if ISLANDS.has(id) and not Play.S.did.has("landed:" + ISLANDS[id]) and Vector2(p.x - l.cx, p.z - l.cz).length() < l.r + 30.0: Play.did("landed:" + ISLANDS[id])
	if Play.S.q == "east" and Waters.at_home() and not Play.S.aboard and p.x > 250.0 and Land.coast(p.x, p.z) > 9.0:
		Play.S.seen.landed = 1
		Play.set_q("done")
	var v = Village.place_at(p.x, p.z, 60)
	var met_ := "" if v == null else ("v%d" % int(v.i) if Waters.at_home() else "%s.%d" % [Waters.now, int(v.i)])
	if v and not c().has(met_):
		c()[met_] = 1
		if v.role == "ruin" and Waters.at_home():
			c().ruin = 1
			UI.speech("", Text.lines("line.ruin.seen")[0])
			Play.later(6.5, func(): if Play.talk == null: UI.speech(null))
		UI.card(v.name, null)
		if not Waters.at_home(): Play.did("seen:" + met_)
		elif PLACES.has(int(v.i)): Play.did("seen:" + PLACES[int(v.i)])
		Play.save()
	if _old and not _old.alive and not c().has("om_fell"): c().om_fell = [_old.p.x, _old.p.z]
	if _old and not _old.alive and not c().has("om_lies") and _old.fig.fall and _old.fig.fall.asleep: c().om_lies = _old.fig.fall.p.duplicate()
	if _old and _old.alive and _old.d < 40.0 and not _old.calm() and not c().has("omSeen"):
		c().omSeen = 1
		UI.card("The Old Man", null)
		Play.did("seen:oldman")

## Lightning into the stones: the stroke is the weather's, and lights the land; the crash and the splinters are the rite's.
static func _lightning(x: float, z: float, k := 1.0) -> void:
	Weather.strike_at(x, z, k)
	var y := Land.height(x, z)
	Snd.at("bolt", Vector3(x, y, z), 2.2 * k, 0.7 if k < 1.0 else 1.0)
	if k < 1.0: return
	UI.flash("white")
	Bits.burst("spark", Vector3(x, y + 0.6, z), 40, 1.4)
	Bits.burst("stone", Vector3(x, y + 0.4, z), 30, 1.2)
	Bits.burst("dust", Vector3(x, y + 0.3, z), 20, 2.0)
