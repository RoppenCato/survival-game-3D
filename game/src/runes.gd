class_name Runes
extends RefCounted
## His runes (Robin, 2026-12-29, night: "more straightforward and clear to use/see in game"; "Order the Runes by combat, utility, gathering etc"; "you can use up to three runes at a time for now"):
## one list, each rune one plain thing told in one sentence with its numbers. Three at the most are active, put on and off in the menu (src/ui/rune_flap.gd) wherever he is. What a rune does stands with
## its kind: src/rune_combat.gd, src/rune_utility.gd, src/rune_gathering.gd. One that has a wait counts it down here, and beside the bar of six it is seen going round (src/ui/charge.gd).
## The altar and the turning of the year are here too: at a season's end a beast is laid on his stones, a storm comes up, stones rise and he takes one; by morning the season has turned.
## Which runes there are but Robin's own, and all the numbers but his, are mine. docs/state/runes.md.

const MOST := 3                 ## so many are active at a time (Robin)
const KINDS := {"combat": "Combat", "utility": "Utility", "gathering": "Gathering"}      ## the headings of the menu, in their order

## n: its name where Lorne, LD has none. x: what it does. key: what he presses for it. wait: seconds until it can again. but: what it does not do. world: given by somebody or something, never offered by a storm.
## robin: his own words made it (2026-12-29); the others are mine.
const DEF := {
	"height": {"n": "The High Hand", "kind": "combat", "x": "Your blow out of a leap stuns whoever it hits for 1 second.", "key": ["Space", "Left mouse"], "wait": 10.0, "secs": 1.0, "robin": true},
	"stoneBiter": {"n": "The Stone-biter", "kind": "combat", "x": "Your heavy blow breaks a raised shield aside and goes through.", "key": ["Left mouse", "held"], "wait": 12.0},
	"stoneGuard": {"n": "The Stone Guard", "kind": "combat", "x": "When you parry, everyone else within 5 metres is thrown back.", "key": ["Right mouse"], "wait": 10.0, "far": 5.0, "but": "Not trolls."},
	"cry": {"n": "The War-cry", "kind": "combat", "x": "Your bash or kick comes with a roar, and all within 6 metres give way for 3 seconds.", "key": ["Right mouse", "Left mouse"], "wait": 20.0, "far": 6.0, "secs": 3.0, "but": "Not trolls."},
	"pin": {"n": "The Nail", "kind": "combat", "x": "Your shot or throw nails whoever it hits to the spot for 3 seconds.", "key": ["Right mouse", "Left mouse"], "wait": 20.0, "secs": 3.0, "but": "Not trolls."},
	"archer": {"n": "The Archer's Eye", "kind": "combat", "x": "While you aim, you see where your shot or throw will come down.", "key": ["Right mouse"]},
	"bloodlust": {"n": "The Raven-feeder", "kind": "combat", "x": "Every beast or man you bring down gives you 5 health.", "heal": 5.0},
	"axeback": {"n": "The Stray", "kind": "combat", "x": "The axe you throw is back in your hand after 2 seconds.", "world": true, "robin": true},
	"seal": {"n": "The Seal's Way", "kind": "utility", "x": "You slide twice as long and twice as fast.", "key": ["Q"], "k": 2.0, "robin": true},
	"hare": {"n": "The Hare's Leap", "kind": "utility", "x": "You can leap once more while you are in the air.", "key": ["Space", "Space"], "up": 6.2, "breath": 8.0},
	"raven": {"n": "The Raven's Cloak", "kind": "utility", "x": "You glide on the wind for as long as you hold Space in the air.", "key": ["Space", "held"], "sink": 2.6, "fast": 7.6, "world": true},
	"catFoot": {"n": "The Cat's Hush", "kind": "utility", "x": "You creep twice as fast, and are heard only half as far.", "key": ["C"], "pace": 3.2, "hear": 0.5},
	"ar": {"n": "Ár", "kind": "utility", "x": "What you eat lasts twice as long.", "k": 2.0, "world": true},
	"cleanCut": {"n": "The Clean Cut", "kind": "gathering", "x": "A beast you cut up where it fell gives all of it, not half.", "robin": true},
	"strong": {"n": "Bear strength", "kind": "gathering", "x": "What you carry on your shoulders does not slow you.", "world": true, "robin": true},
	"sugar": {"n": "Berry-blood", "kind": "gathering", "x": "Berries you pick make you run 15 percent faster for 2 minutes.", "run": 0.15, "secs": 120.0},
	"keenEye": {"n": "The Keen Eye", "kind": "gathering", "x": "Beasts within 40 metres show on the small map.", "far": 40.0}}

const LONG := 6                 ## days a season lasts at the least; after that it waits for him (Robin, 2026-10-23)
const FIRE := 9.0               ## a fire of his must burn this near
const YEAR := ["spring", "summer", "autumn", "winter"]
const OFFERS := {"boar": 2, "deer": 2, "wolf": 3, "bear": 4}      ## how many stones rise for such a beast (a troll of any kind: as many as for the bear)
const HEART := {"bearHeart": "bear", "trollHeart": "troll"}      ## too great to be carried: their heart is laid there in their stead
const COST := 5.0               ## the blood the stone on Vardey asks for (src/rune_cairn.gd)

static var _beast: Variant = null
static var _laid: Variant = null      ## the heart that lies on the stones
static var _shelf := []         ## the stones round his altar, one for each rune he has: [id, MeshInstance3D, place]
static var _sig := ""

static func start() -> void:
	RuneCairn.start()
	RuneFx.start()
	RuneCombat.start()
	RuneUtility.start()
	_beast = null
	_laid = null
	_shelf = []
	_sig = ""
	var o = Play.S.c1.get("own")
	if o and o.has("heart"): _lay_heart(o)
	elif o:
		var b = Beasts.make(o.k, o.x, o.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		_lay(b, o)

# ---- what he has, and what is active ----

static func has(id: String) -> bool: return Play.S.runes.has(id)
## Whether it is one of those he has active. This is what everybody asks.
static func on(id: String) -> bool: return Play.S.rune_on.has(id)
## All he has, in the order of the list.
static func known() -> Array: return DEF.keys().filter(has)
static func num(id: String, what_: String) -> float: return float(DEF[id][what_])

## It is his from now on, whoever gives it, and active at once while there is room.
static func learn(id: String) -> void:
	if not DEF.has(id): return
	Play.S.runes[id] = 1
	if Play.S.rune_on.size() < MOST: put_on(id)

## Active from now on. False: three are already, or he has it not.
static func put_on(id: String) -> bool:
	if on(id): return true
	if not has(id) or Play.S.rune_on.size() >= MOST: return false
	Play.S.rune_on.append(id)
	return true

static func put_off(id: String) -> void: Play.S.rune_on.erase(id)

# ---- the wait ----

## How long until it can again. It is kept by the rune, so it does not help to put it off and on.
static func left(id: String) -> float: return float(Play.S.rune_wait.get(id, 0.0))
static func ready(id: String) -> bool: return on(id) and left(id) <= 0.0
## It has done what it does: from here it waits.
static func spend(id: String) -> void: Play.S.rune_wait[id] = num(id, "wait")

## What a rune is called and what folk tell of it: as Lorne, LD has written it (game/text/runes.json, {id: {name, tale}}), else the name that stands here and no tale.
static func called(id: String) -> String: return Text.file("runes").get(id, {}).get("name", DEF[id].n if DEF.has(id) else id)
static func tale(id: String) -> String: return Text.file("runes").get(id, {}).get("tale", "")
## What it does, with its wait: "... Every 10 seconds."
static func does(id: String) -> String: return DEF[id].x + (" Every %d seconds." % int(DEF[id].wait) if DEF[id].has("wait") else "")

# ---- a save from before (the thirty-seven runes in eight places, until 2026-12-29) ----

const NEAREST := {"whirl": "stoneGuard", "reaper": "stoneBiter", "thor": "height", "hawk": "height", "ram": "cry", "hook": "pin", "cast": "cry", "goat": "hare", "shadow": "catFoot", "north": "raven", "rain": "pin",
	"homing": "pin", "fire": "archer", "line": "pin", "running": "seal", "tooth": "bloodlust", "landing": "height", "hunterStride": "catFoot", "ull": "seal", "tracker": "keenEye", "sight": "keenEye",
	"bloodDebt": "bloodlust", "grudge": "stoneGuard", "einherjar": "bloodlust"}

## F: the save as it is opened, d: as it was written. Each rune of old becomes the one nearest to it, and he has as many as he had, as far as there are so many; what was awake in him comes first.
static func take_over(F: Dictionary, d: Dictionary) -> void:
	for id: Variant in F.runes.keys(): if not DEF.has(id): F.runes.erase(id)
	var lib: Dictionary = d.lib if d.get("lib") is Dictionary else {}
	var bound: Dictionary = d.bound if d.get("bound") is Dictionary else {}
	if not d.has("rune_on"):
		var most: int = F.runes.size() + lib.size()
		var first: Array = bound.values() + F.runes.keys()      # in the order they are to be active
		F.rune_on = []
		for id: Variant in bound.values() + lib.keys():
			var to: String = NEAREST.get(id, id if id is String else "")
			if DEF.has(to): F.runes[to] = 1
		for id: String in DEF: if F.runes.size() < most and not DEF[id].has("world"): F.runes[id] = 1
		for id: Variant in first + F.runes.keys(): F.rune_on.append(NEAREST.get(id, id))
	var l := []
	for id: Variant in F.rune_on: if DEF.has(id) and F.runes.has(id) and not id in l and l.size() < MOST: l.append(id)
	F.rune_on = l
	for id: Variant in F.rune_wait.keys():
		if not (DEF.has(id) and DEF[id].has("wait") and (F.rune_wait[id] is float or F.rune_wait[id] is int)): F.rune_wait.erase(id)
		else: F.rune_wait[id] = clampf(F.rune_wait[id], 0.0, DEF[id].wait)

# ---- their signs (tools/sculpt/runesigns.json, through tools/ui/signs.py) ----

static var _signs := {}         ## game/ui/art/signs.json: {w, h, cols, signs: {id: strokes}}
static var _sheet: Image
static var _drawn := {}

## The lines a rune's sign is cut with, on a field 10 wide and 14 high, y down: [PackedVector2Array].
static func strokes(id: String) -> Array:
	if _signs.is_empty(): _signs = JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/signs.json"))
	return _signs.signs.get(id, []).map(func(l): return PackedVector2Array(l.map(func(p): return Vector2(p[0], p[1]))))

## The sign as a picture, white on clear, 232 by 304 with its mipmaps (18 points a step of the field, the sign in the middle). Null for one that has none.
static func sign(id: String) -> ImageTexture:
	if not _drawn.has(id):
		strokes(id)
		var i: int = _signs.signs.keys().find(id)
		if i < 0: return null
		if _sheet == null:
			_sheet = (load("res://ui/art/signs.png") as Texture2D).get_image()
			if _sheet.is_compressed(): _sheet.decompress()
			_sheet.convert(Image.FORMAT_RGBA8)
		var w := int(_signs.w)
		var h := int(_signs.h)
		var one := _sheet.get_region(Rect2i(i % int(_signs.cols) * w, i / int(_signs.cols) * h, w, h))
		one.generate_mipmaps()
		_drawn[id] = ImageTexture.create_from_image(one)
	return _drawn[id]

# ---- the year ----

## Whether the season is at its end and waits for him. The village's own blót turns the first.
static func due() -> bool:
	return Play.S.c1.get("blot", 0) > 2 and not Play.S.c1.get("due") and int(Play.S.day.n) - int(Play.S.turned) >= LONG

static func next() -> String: return YEAR[(YEAR.find(Play.S.season) + 1) % 4]

## The night after a blót.
static func turn() -> void:
	Play.S.season = next()
	Play.S.turned = int(Play.S.day.n)
	var line: String = Text.lines("line.year.opens")[YEAR.find(Play.S.season)]
	UI.card(str(Play.S.season).capitalize(), line.substr(line.find(")") + 2))

# ---- the altar ----

static func riting() -> bool: return Rite.own()

## His own rite waits for him as long as he likes (the stones stand until he takes one), but the storm, its music and its hush are only there, not on the next island.
static func at_rite() -> bool: return Rite.own() and Rite.here() > 0.0

static func _far(a: Variant, p: Vector3) -> float: return Vector2(a.x - p.x, a.z - p.z).length()

static func altar(p: Vector3, near := 3.4) -> Variant:
	for q in Build.pieces:
		if q.k == "altarO" and _far(q, p) < near: return q
	return null

static func _fire_by(a: Variant) -> bool:
	return Build.fires().any(func(f): return Vector2(f.x - a.x, f.z - a.z).length() < FIRE)

## A place by the altar: so far to his side, so far out before it (the side away from the sea of stones).
static func _by(a: Variant, side: float, out: float) -> Vector3:
	var s := sin(a.a)
	var c := cos(a.a)
	var x: float = a.x + c * side + s * out
	var z: float = a.z - s * side + c * out
	return Vector3(x, Land.height(x, z), z)

## With a beast on his shoulders, at his own stones.
static func carry(p: Vector3) -> Variant:
	var b = Fight.carrying()
	var a = altar(p)
	if b == null or a == null or riting() or Play.S.c1.has("own") or not is_offering(b.k): return null
	return {"label": "Lay it on the altar", "x": a.x, "y": a.y + 1.8, "z": a.z, "go": func():
		if _may_lay(a):
			var o := {"k": b.k, "x": a.x, "y": a.y, "z": a.z, "a": a.a}
			Offered.clear(o)
			Play.S.c1.own = o
			_lay(Fight.hand_over(), o)
			Snd.say("lay", 1.2)
			Play.save()}

static func _may_lay(a: Variant) -> bool:
	if not due(): UI.note("The season has days left in it")
	elif not _fire_by(a): UI.note("A fire must burn by the stones")
	else: return true
	return false

## The heart of one he could not carry.
static func _heart(it: String, a: Variant) -> void:
	if Play.count(it) < 1 or not _may_lay(a): return
	Play.spend(it, 1)
	Offered.clear(a)
	Play.S.c1.own = {"k": HEART[it], "heart": it, "x": a.x, "y": a.y, "z": a.z, "a": a.a}
	Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 1.0, "hit": 0.5, "root": true, "on": func() -> void:
		if Play.S.c1.has("own"): _lay_heart(Play.S.c1.own)
		Snd.say("lay", 1.0, 1.3)
		Play.save()})

static func _lay_heart(o: Dictionary) -> void:
	_no_heart()
	_laid = Fight._thing(Play.ITEM[o.heart].model)
	Main.it.add_child(_laid)
	_laid.position = Vector3(o.x, Borne.slab(o).top, o.z)
	_laid.rotation.y = o.a + 0.4
	_laid.scale = Vector3.ONE * (1.5 if o.k == "bear" else 2.1)      # a great beast's

static func _no_heart() -> void:
	if is_instance_valid(_laid): _laid.queue_free()
	_laid = null

static func _lay(b: Foe, o: Dictionary) -> void:
	_beast = b
	Beasts.lay(b, Vector3(o.x, o.y + 1.02, o.z), o.a + PI / 2.0)
	Fight.lay_on(b, Borne.slab(o))

## The stones are gone from under it: the beast lies on the ground there, and he may lay it on others.
static func let_go() -> void:
	var o = Play.S.c1.get("own")
	if o == null: return
	Play.S.c1.erase("own")
	if _beast: Beasts.set_down(_beast, o.x, o.z)
	_beast = null
	if o.has("heart"): Play.give(o.heart)
	_no_heart()

static func what(add: Callable, p: Vector3) -> void:
	Rite.what(add, p)
	if riting(): return
	RuneCairn.what(add, p)
	var a = altar(p, 3.2)
	if a and Play.S.c1.has("own"): add.call("Hold the blót", a.x, a.y + 2.0, a.z, -0.4, hold.bind(a))
	elif a and Fight.carrying() == null and due():
		for it: String in HEART: if Play.count(it) > 0: add.call("Lay the heart on the altar", a.x, a.y + 1.8, a.z, 0.2 + _far(a, p) * 0.4, _heart.bind(it, a))
	for q in _shelf: if _far(q[2], p) < 1.3: add.call(called(q[0]), q[2].x, q[2].y + 0.95, q[2].z, 0.2 + _far(q[2], p), _look.bind(q[0]), {"sub": does(q[0])})

## His runes on the board, at this one.
static func _look(id: String) -> void:
	UI.open("bag", "runes")
	UI.it.panels.bag.leaf.Runes.choose(id)

# ---- the rite ----

static func is_offering(kind: String) -> bool: return kind.begins_with("troll") or OFFERS.has(kind)

## What the storm offers for a beast of such a kind: runes he has not, the better the beast the more of them to choose from (as many as the rite has places for), and as far as there are any, not two of a kind.
static func offer(kind: String) -> Array:
	var most := mini(OFFERS.get(kind, 4 if kind.begins_with("troll") else 2), Rite.SPOTS.size())
	var l := DEF.keys().filter(func(id: String) -> bool: return not has(id) and not DEF[id].has("world") and (id != "cleanCut" or cuts()))
	l.shuffle()
	if known().all(func(id: String) -> bool: return DEF[id].has("world")): l.sort_custom(func(a: String, b: String) -> bool: return DEF[a].has("robin") and not DEF[b].has("robin"))      # his first storm: Robin's own, the plainest there are
	var o := []
	for pass_ in 2:
		for id: String in l:
			if o.size() >= most: return o
			if id in o or pass_ == 0 and o.any(func(q: String) -> bool: return DEF[q].kind == DEF[id].kind): continue
			o.append(id)
	return o

## Whether he has learnt to cut a beast up where it fell: without it the Clean Cut would be nothing to him.
static func cuts() -> bool: return Play.S.did.keys().any(func(k: String) -> bool: return k.begins_with("learnt:field:"))

## The scene itself is the rite's (rite.gd); here is what is offered and what comes of the choice.
static func hold(a: Variant) -> void:
	UI.fade(func(): Rite.hold(a, offer(Play.S.c1.own.k), {"own": true, "brief": Play.S.did.has("rite:own"), "next": next(), "beast": _beast, "word": _word, "over": func():
		_sig = ""
		Play.save()}, _took), 0.8)

## Arnor, if he lives near, has a word for the season as the blood falls, and another when the lightning has written.
static func _word(k: String) -> void:
	match k:
		"begin": Ch1.arnor_by("line.year.blot." + next())
		"stand": Ch1.arnor_by("line.altar.storm")
		"named": if Rite.took: UI.card(called(Rite.took), does(Rite.took))      # when the others lie in pieces and it is still

static func _took(id: String) -> void:
	if _beast: Offered.leave(_beast, Play.S.c1.own)
	Play.S.c1.erase("own")
	Play.S.c1.due = 1
	_beast = null
	_no_heart()
	if id:
		learn(id)
		Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 0.8, "hit": 0.5, "root": true})
	Play.did("rite:own")
	Play.save()

# ---- the stones round the altar, one for each rune he has ----

## They stand in bows behind the altar, those that are active red with blood.
static func _set_shelf() -> void:
	var a = null
	for q in Build.pieces:
		if q.k == "altarO": a = q
	var l := known()
	var sig := "%s %s %s %d" % [[a.x, a.z, a.a] if a else [], l, Play.S.rune_on, Build.pieces.size()]
	if sig == _sig: return
	_sig = sig
	for q in _shelf: q[1].queue_free()
	_shelf = []
	Rite.dress_own(a)
	if a == null: return
	var free := _stands(a, l.size())
	var i := 0
	for id: String in l:
		var at: Vector3 = free[i].at
		_shelf.append([id, Rite.stand("rune_" + id + ("" if on(id) else "_off"), 0.68 + 0.06 * (i % 3), at, Vector3(-0.07, a.a - free[i].u + 0.1 * sin(i * 4.1), 0.05 * (i % 3 - 1))), at])
		i += 1

## Where n stones stand, the first in the middle behind the altar and the others out to both sides, eleven in the first bow, three more in each behind it: [{u: how far round, at}]. Nothing is set in a fire,
## a wall, a tree or the water, and a stone keeps its place when others come.
static func _stands(a: Variant, n: int) -> Array:
	var l := []
	for row in 7:
		var out := 3.35 + 1.0 * row
		for i in 11 + 3 * row:
			var u := (i + 1) / 2 * (1.0 if i % 2 else -1.0) * 0.9 / out
			var at := _by(a, sin(u) * out, -cos(u) * out)
			if row < 6 and not _bare_ground(at, a): continue
			l.append({"u": u, "at": at})
			if l.size() >= n: return l
	while l.size() < n: l.append({"u": 0.0, "at": _by(a, 0.0, -3.35)})
	return l

static func _bare_ground(at: Vector3, a: Variant) -> bool:
	if absf(at.y - a.y) > 1.6 or at.y < 0.25: return false
	for q in Build.pieces: if q != a and Vector2(q.x - at.x, q.z - at.z).length() < 1.15: return false
	return Things.near(at.x, at.z).all(func(w: Array) -> bool: return Vector2(w[0] - at.x, w[1] - at.z).length() > w[2] + 0.3)

# ---- once a frame ----

static var _t := 0.0
static func tick(dt: float) -> void:
	for id: String in Play.S.rune_wait.keys():
		Play.S.rune_wait[id] -= dt
		if Play.S.rune_wait[id] <= 0.0: Play.S.rune_wait.erase(id)
	RuneCombat.tick(dt)
	RuneUtility.tick(dt)
	RuneFx.tick(dt)
	RuneCairn.tick(dt)
	_t -= dt
	if _t < 0.0:
		_t = 0.6
		var o = Play.S.c1.get("own")
		if o and not riting() and altar(Vector3(o.x, 0, o.z), 1.0) == null: let_go()
		_set_shelf()
