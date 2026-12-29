class_name Runes
extends RefCounted
## His runes and the altar of his own (docs/runes-rework.md, Robin, 2026-10-23; what of it stands in chapter 1 is mine): at a season's end a beast is laid on his stones,
## a storm comes up, three stones rise and he takes one; lightning breaks the others, and by morning the season has turned. The beast decides how strong the offer is.
## There are four places in him, hand, foot, eye and heart, one rune in each. Every rune he owns stands as a small stone round the altar, and only there is another woken, with his own blood.
## Ár and Bear strength (Play.S.runes) are gifts and are always with him.

const LONG := 6                 ## days a season lasts at the least; after that it waits for him (Robin, 2026-10-23)
const FIRE := 9.0               ## a fire of his must burn this near
const YEAR := ["spring", "summer", "autumn", "winter"]
const BEAST := {"boar": "gentle", "deer": "gentle", "wolf": "strong", "bear": "strong"}
## slot: where it sits. how: how strong a beast calls it up. n, x: its name and what folk say it does (Lorne, LD: no numbers in the words); the rest its numbers.
## The Cat's Hush and the Blood-debt are Robin's names (2026-10-24); the Raven-feeder and Berry-blood Robin chose from the Lore Director's (2026-12-28); the Keen Eye is the canon's.
const DEF := {
	"bloodlust": {"n": "The Raven-feeder", "slot": "hand", "how": "gentle", "x": "Each beast or man you bring down closes your wounds a little.", "heal": 0.05},
	"catFoot": {"n": "The Cat's Hush", "slot": "foot", "how": "gentle", "x": "You creep nearly as fast as you walk, and ears must be close to hear you.", "pace": 3.6, "hear": 0.34},
	"sugar": {"n": "Berry-blood", "slot": "eye", "how": "gentle", "x": "Berries you pick quicken your step a while, or until a blow lands on you.", "run": 0.12, "t": 120.0},
	"bloodDebt": {"n": "The Blood-debt", "slot": "heart", "how": "gentle", "x": "More of what a blow took can be struck back, and you have longer to do it.", "k": 2.0, "t": 1.5},
	"hunterStride": {"n": "The Hunter's stride", "slot": "foot", "how": "strong", "x": "No wild beast goes for you unless you struck it first. Only the Old Man does."},
	"keenEye": {"n": "The Keen Eye", "slot": "eye", "how": "strong", "x": "Beasts close by show on the small map before you see them.", "far": 45.0},
	"stoneGuard": {"n": "The Stone guard", "slot": "heart", "how": "strong", "x": "Your shield stops more of every blow.", "through": 0.5}}
const COST := 5.0               ## the blood a rune is woken with

static var _rite := {}          ## {t, a: the altar, offer: [ids], up: [[id, MeshInstance3D, place]], took: null or id, u: since he took it}
static var _beast: Variant = null
static var _shelf := []         ## the stones of his library: [id, MeshInstance3D, place]
static var _sig := ""

static func start() -> void:
	_rite = {}
	_beast = null
	_shelf = []
	_sig = ""
	var o = Play.S.c1.get("own")
	if o:
		var b = Beasts.make(o.k, o.x, o.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		_lay(b, o)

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

# ---- what he has ----

static func has(id: String) -> bool: return Play.S.lib.has(id)
static func on(id: String) -> bool: return Play.S.bound.get(DEF[id].slot) == id

## For the book: [{n, x, slot, on}], the gifts first.
static func list() -> Array:
	var o := []
	if Play.S.runes.has("ar"): o.append({"n": "Ár", "x": Text.file("ui")["rune.ar.gives"], "slot": "", "on": true})
	if Play.S.runes.has("strong"): o.append({"n": Text.file("ui")["rune.strong"], "x": Text.file("ui")["rune.strong.gives"], "slot": "", "on": true})
	for id: String in Play.S.lib: o.append({"n": DEF[id].n, "x": DEF[id].x, "slot": DEF[id].slot, "on": on(id)})
	return o

# ---- what they do, asked by the systems they change ----

static func creep(pace: float) -> float: return DEF.catFoot.pace if on("catFoot") else pace
static func hush(far: float) -> float: return far * DEF.catFoot.hear if on("catFoot") else far
static func owed(d: float) -> float: return d * (DEF.bloodDebt.k if on("bloodDebt") else 1.0)
static func owed_for(t: float) -> float: return t * (DEF.bloodDebt.t if on("bloodDebt") else 1.0)
static func guard(k: float) -> float: return k * (DEF.stoneGuard.through if on("stoneGuard") else 1.0)
## Whether the wild lets him be: not one he has struck, nor a man, nor the Old Man.
static func spared(b: Foe) -> bool: return b.grudge <= 0.0 and on("hunterStride") and not b.K.has("man") and not b.K.has("boss")

static func fell() -> void:
	if on("bloodlust"): Fight.heal_to(minf(Play.max_hp(), Fight.hp() + Play.max_hp() * DEF.bloodlust.heal))

static func picked(k: String) -> void:
	if k != "berry" or not on("sugar"): return
	var b: Dictionary = Play.S.buffs.get("berries", {"hp": 0, "st": 0, "t": 0.0})
	b.run = DEF.sugar.run
	b.t = maxf(b.t, DEF.sugar.t)
	Play.S.buffs.berries = b

static func struck() -> void:
	if Play.S.buffs.has("berries"): Play.S.buffs.berries.erase("run")

static func quick() -> float:
	return 1.0 + float(Play.S.buffs.get("berries", {}).get("run", 0.0))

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

static func riting() -> bool: return not _rite.is_empty()

## His own rite waits for him as long as he likes (the stones stand until he takes one), but the storm, its music and its hush are only there, not on the next island.
static func at_rite() -> bool: return _here() > 0.0
static func _here() -> float:
	if _rite.is_empty(): return 0.0
	return 1.0 - smoothstep(35.0, 70.0, _far(_rite.a, Main.it.hero.p))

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
	if b == null or a == null or riting() or Play.S.c1.has("own") or not BEAST.has(b.k): return null
	return {"label": "Lay it on the altar", "x": a.x, "y": a.y + 1.8, "z": a.z, "go": func():
		if not due(): UI.note("The season has days left in it")
		elif not _fire_by(a): UI.note("A fire must burn by the stones")
		else:
			var o := {"k": b.k, "x": a.x, "y": a.y, "z": a.z, "a": a.a}
			Play.S.c1.own = o
			_lay(Fight.hand_over(), o)
			Snd.say("lay", 1.2)
			Play.save()}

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

static func what(add: Callable, p: Vector3) -> void:
	for q in _rite.get("up", []):
		if _rite.took == null and _far(q[2], p) < 1.8: add.call("Take " + str(DEF[q[0]].n).replace("The ", "the "), q[2].x, q[2].y + 1.25, q[2].z, -1.2 + _far(q[2], p), _take.bind(q[0]), {"sub": DEF[q[0]].x})
	if riting(): return
	var a = altar(p, 3.2)
	if a and Play.S.c1.has("own"): add.call("Hold the blót", a.x, a.y + 2.0, a.z, -0.4, hold.bind(a))
	for q in _shelf:
		if _far(q[2], p) < 1.3:
			var bound := on(q[0])
			var go := func(): pass
			if not bound: go = _wake.bind(q)
			add.call(str(DEF[q[0]].n) if bound else "Wake " + str(DEF[q[0]].n).replace("The ", "the "), q[2].x, q[2].y + 0.95, q[2].z, 0.2 + _far(q[2], p), go, {"sub": DEF[q[0]].x, "dull": bound})

# ---- the rite ----

## What the storm offers for such a beast: three he has not, the strong ones first for a strong beast.
static func offer(kind: String) -> Array:
	var how: String = BEAST.get(kind, "gentle")
	var mine := []
	var rest := []
	for id: String in DEF:
		if has(id): continue
		if DEF[id].how == how: mine.append(id)
		elif how == "strong": rest.append(id)
	mine.shuffle()
	rest.shuffle()
	return (mine + rest).slice(0, 3)

static func hold(a: Variant) -> void:
	UI.fade(func():
		var D: Dictionary = Play.S.day
		if D.t < 19.7 and D.t > 4.0: D.t = 19.7
		var h: Hero = Main.it.hero
		h.p = _by(a, 0.0, 4.4)
		h.drawn = h.p.y
		h.yaw = a.a + PI
		Main.it.view.yaw = h.yaw
		Main.it.view.pitch = 0.10
		_rite = {"t": -1.0, "a": a, "offer": offer(Play.S.c1.own.k), "up": [], "took": null, "u": 0.0}, 0.8)

static func _once(k: String, when: float) -> bool:
	if _rite.t < when or _rite.has(k): return false
	_rite[k] = true
	return true

static func _rite_tick(dt: float) -> void:
	var q := _rite
	var a: Dictionary = q.a
	q.t += dt
	if not q.has("eye"):
		if q.t >= 8.0: q.eye = true
		Ch1.watch(a, q.t, a.a, 8.0)
	if _once("blood", 0.8):
		Snd.say("cut", 0.8)
		Bits.burst("blood", Vector3(a.x, a.y + 1.2, a.z), 16)
	if _once("word", 0.3): Ch1.arnor_by("line.year.blot." + next())
	if _once("wind", 1.6): Snd.say("rise", 2.2)
	if _once("far", 4.6): Ch1._lightning(a.x - 46.0, a.z - 60.0, 0.4)
	if _once("hit", 6.4):
		var w := _by(a, 0.0, 2.1)
		Ch1._lightning(w.x, w.z)
		var n: int = q.offer.size()
		for i in n:
			var side := (i - (n - 1) / 2.0) * 1.5
			var at := _by(a, side, 2.3 - absf(side) * 0.25)
			q.up.append([q.offer[i], Ch1._stand("rune_" + q.offer[i], 0.85, at - Vector3(0, 1.0, 0), Vector3(0, a.a + side * 0.12, 0)), at])
			Bits.burst("dust", at + Vector3(0, 0.1, 0), 14, 0.8)
	for e in q.up:   # they come up out of the ground
		if e[1].position.y < e[2].y - 0.04: e[1].position.y = move_toward(e[1].position.y, e[2].y - 0.04, dt * 0.9)
	if _once("awe", 7.6): Ch1.arnor_by("line.altar.storm")
	if q.took == null and q.t > 9.0 and q.offer.is_empty(): _take("")   # he owns them all: the season turns all the same
	var out := 0.0
	if q.took != null:
		q.u += dt
		var i := 0
		for e in q.up:
			if e[0] == q.took: continue
			i += 1
			if q.u > 0.35 + i * 0.4 and is_instance_valid(e[1]) and e[1].visible:
				Ch1._lightning(e[2].x, e[2].z)
				Bits.burst("stone", e[2] + Vector3(0, 0.5, 0), 26, 0.6, 1.2)
				Snd.at("break", e[2], 1.4, 0.8)
				e[1].visible = false
		out = clampf((q.u - 2.4) / 5.0, 0.0, 1.0)
	Main.it.storm(clampf((q.t - 1.2) / 4.4, 0.0, 1.0) * (1.0 - out) * _here())
	if out < 1.0: return
	Main.it.storm(0.0)
	for e in q.up: e[1].queue_free()
	_rite = {}
	_sig = ""
	Play.save()

static func _take(id: String) -> void:
	_rite.took = id
	Play.S.c1.erase("own")
	Play.S.c1.due = 1
	if _beast: Beasts.gone(_beast)
	_beast = null
	if id:
		Play.S.lib[id] = 1
		if not Play.S.bound.has(DEF[id].slot): Play.S.bound[DEF[id].slot] = id
		Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 0.8, "hit": 0.5, "root": true})
		Snd.say("wake", 5.0)
		Play.later(1.7, func(): UI.card(DEF[id].n, DEF[id].x))
	Play.did("rite:own")
	Play.save()

# ---- the stones round the altar: his library ----

static func _wake(q: Array) -> void:
	if Fight.hp() <= COST + 1.0: return UI.note("You have no blood to spare")
	Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 1.1, "hit": 0.5, "root": true, "on": func():
		Fight.heal_to(Fight.hp() - COST)
		Play.S.bound[DEF[q[0]].slot] = q[0]
		Snd.say("drip", 6.0)
		Bits.burst("blood", q[2] + Vector3(0, 0.6, 0), 10, 0.3)
		_sig = ""
		UI.card(DEF[q[0]].n, DEF[q[0]].x)
		Play.save()})

## They stand in a bow behind the altar, those that are awake red with blood.
static func _set_shelf() -> void:
	var a = null
	for q in Build.pieces:
		if q.k == "altarO": a = q
	var sig := "%s %s %s" % [[a.x, a.z, a.a] if a else [], Play.S.lib.keys(), Play.S.bound.values()]
	if sig == _sig: return
	_sig = sig
	for q in _shelf: q[1].queue_free()
	_shelf = []
	if a == null: return
	var n: int = Play.S.lib.size()
	var i := 0
	for id: String in Play.S.lib:
		var u := (i - (n - 1) / 2.0) * 0.42
		var at := _by(a, sin(u) * 2.7, -cos(u) * 2.5)
		var m := Ch1._stand("rune_" + id + ("" if on(id) else "_off"), 0.62 + 0.05 * (i % 3), at - Vector3(0, 0.05, 0), Vector3(0.05, a.a - u * 0.7, 0.04 * (i % 2)))
		_shelf.append([id, m, at])
		i += 1

static var _t := 0.0
static func tick(dt: float) -> void:
	if riting(): _rite_tick(dt)
	_t -= dt
	if _t < 0.0:
		_t = 0.6
		var o = Play.S.c1.get("own")
		if o and not riting() and altar(Vector3(o.x, 0, o.z), 1.0) == null: let_go()
		_set_shelf()
