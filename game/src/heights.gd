class_name Heights
extends RefCounted
## The high place of every island (Robin, 2026-12-29: "for every island, that there is a 'highest spot' where you can look from ... it should only discover the island, not everything around"). Where they are is reckoned once from
## the land (tools/world/heights.py, game/data/<water>/heights.json); something of the world marks each, seen from below and quiet. He comes up there, and that island is on his map. What is to be seen from there: sights.gd.
## Every number is mine.

const NEAR := 4.0               ## so close to it he has come there; by the great cairns, which are broad
const VARDE := 4.6
const STAYS := 14.0             ## while he is so near, what he looks towards is marked
const GAZE := 1.3               ## seconds he looks that way
const CONE := 0.085             ## and how nearly (radians, across)
const MOST := 2                 ## so many question marks from one place

static var high := []           ## of the water that stands: {l, x, z, mark, see, fell, path, cairns}
static var sights := []         ## {k, x, z, y, l, much}
static var _t := 0.0
static var _at := -1            ## the place he is at, by its number here
static var _long := {}          ## how long he has looked at each sight

## Before anything asks what grows (Gather.start): the marks are set up, the few trees that hid the view were felled long ago, and a way leads up where one is trodden already below.
static func start() -> void:
	high = []
	sights = []
	_at = -1
	_long = {}
	if not FileAccess.file_exists(Waters.path("heights.json")): return
	var d: Dictionary = Data.json("heights.json")
	high = d.high
	sights = d.sights
	for h: Dictionary in high:
		for q: Array in h.fell: _fell(q)
		var P: Array = h.get("path", [])
		for i in P.size() - 1: Land.tread(P[i][0], P[i][1], P[i + 1][0], P[i + 1][1], 0.42, 0.62 if i > 2 else 0.8)
		if P.size():      # it is as the land lies, not as he painted it
			var l := Land.land_at(h.x, h.z)
			if l: l.own = l.paint.duplicate()
		_mark(h)

static func _fell(q: Array) -> void:
	var t := Things.thing(q)
	if t == null: return
	var at: Vector3 = t.at.origin
	Things.hide(q)
	for i in Things.grow.size():
		var g: Dictionary = Things.grow[i]
		if g.k == "tree" and g.q[0] == q[0] and int(g.q[1]) == int(q[1]):
			Things.grow.remove_at(i)      # the list outlives a load, and nothing grows there again
			_stumps[q[0] + str(int(q[1]))] = g.get("alt")
			break
	var alt: Variant = _stumps.get(q[0] + str(int(q[1])))
	if alt: Things.it.show_thing(alt, true)
	Things.solid([at.x, at.z, 0.4, at.y + 0.42, -99.0, "stump", -1])
static var _stumps := {}

# ---------------------------------------------------------------- what stands there

static func _mark(h: Dictionary) -> void:
	var x: float = h.x
	var z: float = h.z
	var y := Land.height(x, z)
	var snow: bool = float(Waters.it.snow) > 0.5
	var out := _toward(h)
	if h.mark != "varde" and not snow: Land.trodden(x, z, {"stone": 0.9, "pole": 0.8, "bench": 1.2, "beacon": 2.0}.get(h.mark, 1.35))
	match h.mark:
		"cairn":
			if snow: Things.put("cold_cairn_1", x, z, {"ry": out, "s": 1.1, "r": 0.8, "top": 1.5})
			else: Things.put("cairn_1", x, z, {"ry": out, "s": 1.45, "r": 0.75, "top": 1.6})
		"great":      # on the highest fell of all; and smaller ones that show the way up over the snow
			Things.put("cold_cairn_2", x, z, {"ry": out, "sink": 1.15, "r": 1.0, "top": 2.8})      # the peak is as sharp as a tooth: it is built down round it
			for q: Array in h.cairns: Things.put("cold_cairn_1", q[0], q[1], {"ry": q[0], "s": 0.8, "sink": 0.2, "r": 0.6, "top": 1.0})
		"seat":       # a flat stone to sit on
			if snow: Things.put("cold_boulder_1", x, z, {"ry": out, "sy": 0.62, "sink": 0.14, "r": 0.75, "top": 0.45})
			else:
				Things.put("boulder_3", x, z, {"ry": out, "s": 1.15, "sy": 0.58, "r": 0.9, "top": 0.5})
				Things.put("rock_2", x + 1.3 * cos(out), z - 1.3 * sin(out), {"ry": 1.0})
		"stone": Things.put("trailStone_2", x, z, {"ry": out + PI / 2.0, "s": 2.5, "sx": 0.8, "sink": 0.1, "r": 0.5, "top": 1.8})      # one raised on its end
		"pole":       # a mark for those at sea, wedged up with stones
			Things.put("bPost_2", x, z, {"ry": 0.6, "rz": 0.035, "sx": 0.72, "sz": 0.72, "sy": 1.95, "sink": 0.25, "r": 0.22})
			for i in 6: Things.put("rock_%d" % (1 + i % 4), x + sin(i * 1.05) * 0.42, z + cos(i * 1.05) * 0.42, {"ry": i * 1.7, "s": 0.62 + 0.1 * (i % 3)})
		"beacon":     # poles leant together over dry wood, to be lit when strangers' sails are seen: it never has been
			for i in 9:
				var a := i * TAU / 9.0 + 0.2 * sin(i * 3.1)
				var lean := 0.275 + 0.02 * sin(i * 5.3)
				Things.put("bPost_2", x - sin(a) * -1.25, z - cos(a) * -1.25, {"y": Land.height(x + sin(a) * 1.25, z + cos(a) * 1.25) - 0.1, "ry": a + PI, "rx": lean, "sx": 0.55, "sz": 0.55, "sy": 1.52 + 0.1 * sin(i * 2.3)})
			for i in 7: Things.put("firewood", x + 0.5 * sin(i * 2.4), z + 0.5 * cos(i * 2.4), {"y": Land.height(x + 0.5 * sin(i * 2.4), z + 0.5 * cos(i * 2.4)) + 0.11 + 0.04 * (i / 3), "ry": i * 1.1, "s": 1.7})
			for i in 10: Things.put("rock_%d" % (1 + i % 4), x + sin(i * 0.628) * 1.62, z + cos(i * 0.628) * 1.62, {"ry": i * 2.1, "s": 0.55 + 0.12 * (i % 3)})
			Things.solid([x, z, 1.35, y + 3.6, -99.0, "beacon", -1])
		"watch":      # a low wall of stones against the weather, with a log behind it
			for i in 11:
				var a := out + PI + (i - 5) * 0.27
				var s := 0.50 + 0.07 * sin(i * 4.3)
				Things.put("boulder_%d" % [2, 5, 6][i % 3], x + sin(a) * 1.75, z + cos(a) * 1.75, {"ry": a + i, "s": s, "r": 0.42, "top": 0.75})
				if i % 2 and i < 10: Things.put("rock_%d" % (1 + i % 4), x + sin(a + 0.13) * 1.72, z + cos(a + 0.13) * 1.72, {"ry": i * 1.9, "y": Land.height(x + sin(a) * 1.75, z + cos(a) * 1.75) + 0.40, "s": 1.05})
			Things.put("logSeat", x - sin(out) * 0.75, z - cos(out) * 0.75, {"ry": out, "s": 1.15, "r": 0.4, "top": 0.38})
		"bench": Things.put("city_benchStone_1", x, z, {"ry": out, "r": 0.5, "top": 0.5})

## The way one looks from there: towards the nearest thing there is to see.
static func _toward(h: Dictionary) -> float:
	var best := 1e9
	var o := 0.0
	for n in h.see:
		var q: Dictionary = sights[int(n)]
		var d := Vector2(q.x - h.x, q.z - h.z)
		if d.length() < best:
			best = d.length()
			o = atan2(d.x, d.y)
	return o

# ---------------------------------------------------------------- he comes up there

static func key(h: Dictionary) -> String: return "%s.%d" % [Waters.now, int(h.l)]
static func been(h: Dictionary) -> bool: return Play.S.high.has(key(h)) or h.mark == "varde" and Waters.at_home() and Ch1.c().has("look")      # a game from before has the mountain in it

static func tick(dt: float) -> void:
	if high.is_empty(): return
	_t -= dt
	if _t > 0.0 and _at < 0: return
	_t = 0.25
	var hero: Hero = Main.it.hero
	var p := Vector2(hero.p.x, hero.p.z)
	if _at < 0:
		for i in high.size():
			var h: Dictionary = high[i]
			if p.distance_to(Vector2(h.x, h.z)) < (VARDE if h.mark in ["varde", "great"] else NEAR) and _may(hero): _at = i
		if _at < 0: return
		_long = {}
		if not been(high[_at]): _found(high[_at])
	var at: Dictionary = high[_at]
	if p.distance_to(Vector2(at.x, at.z)) > STAYS: _at = -1
	else: _look(at, dt)

## On his own feet and in peace.
static func _may(h: Hero) -> bool:
	return h.ground and not (h.down or h.fixed or h.heavy or h.swim) and not Play.S.aboard and not Cave.inside() and Play.talk == null and Raid.roused < 0.0 and Land.coast(h.p.x, h.p.z) > 0.0 and not Fight.hunted()

static func _found(h: Dictionary) -> void:
	Play.S.high[key(h)] = []
	UiChart.reveal(Land.isles[int(h.l)])
	Snd.say("vista", 0.9)
	var name := _name(int(h.l))
	var seen := words(h)
	if name and not _said(int(h.l)): UI.card(name, seen if seen else null)
	elif seen:
		UI.speech("", seen)
		Play.later(6.0, func(): if Play.talk == null: UI.speech(null))
	if Waters.at_home() and h.mark == "varde": Ch1.c().look = 1      # Hallveig's folk ask whether he has been up there (tasks.gd)
	Play.did("high:" + key(h))
	Play.save()

static func _name(l: int) -> String:
	for q in UiChart.isles: if q.id == l: return str(q.name)
	return ""

## Whether the island's name has stood on the glass before: with its village, or as he came ashore.
static func _said(l: int) -> bool:
	if not Waters.at_home():
		var k: String = Data.home().lands[l].get("key", "")
		return Play.S.did.has("landed:" + k) or Play.S.did.has("seen:" + k)
	for v in Village.places: if int(v.l) == l and Ch1.c().has("v%d" % int(v.i)): return true
	return false

const TO := ["south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west"]

## What a sight is called, by day or by night (game/text/ui.json, far.<kind> and far.<kind>.night: Lorne, LD); "" when it is not to be seen then.
static func called(k: String, night: bool) -> String: return Text.file("ui").get("far." + k + (".night" if night else ""), "")

## What one sees, in a few words: two or three things of different kinds, the nearest of each.
static func words(h: Dictionary) -> String:
	var night: bool = Sky3.now.night > 0.5
	if Sky3.now.get("fogD", 0.0) > 0.006: return ""      # in thick weather nothing
	var L := []
	for n in h.see:
		var q: Dictionary = sights[int(n)]
		var w := called(q.k, night)
		if w == "" or q.k == "mountain" and int(q.l) == int(h.l): continue
		L.append({"k": q.k, "d": Vector2(q.x - h.x, q.z - h.z), "w": w})
	L.sort_custom(func(a, b): return a.d.length() < b.d.length())
	var by := {}      # what lies the same way is said together
	var had := {}
	for q in L:
		if had.has(q.k) or had.size() == 3: continue
		had[q.k] = 1
		var to: String = TO[posmod(roundi(atan2(q.d.x, q.d.y) / (PI / 4.0)), 8)]
		by[to] = by.get(to, []) + [q.w]
	if by.is_empty(): return ""
	var way: String = Text.file("ui").get("far.to", "{what}, {way}")
	var P := by.keys().map(func(to): return way.format({"what": _and(by[to]), "way": to}))
	var s: String = P[0] if P.size() == 1 else ", ".join(P.slice(0, -1)) + ", and " + P[-1]
	return s[0].to_upper() + s.substr(1) + "."

static func _and(L: Array) -> String: return L[0] if L.size() == 1 else ", ".join(L.slice(0, -1)) + " and " + L[-1]

# ---------------------------------------------------------------- what he looked at

## Standing there he rests his eyes on something far off: a question mark on the map, as a villager's word leaves one; two from a place at the most, and none where he has been.
static func _look(h: Dictionary, dt: float) -> void:
	var had: Array = Play.S.high.get(key(h), [])
	if had.size() >= MOST or Main.it.free_eye: return
	var f := -Main.it.cam.global_basis.z
	var way := atan2(f.x, f.z)
	var best := CONE
	var on := -1
	for n in h.see:
		var q: Dictionary = sights[int(n)]
		if q.k in ["boat", "mountain"] or UiChart.seen(q.x, q.z) or had.any(func(a): return a[0] == q.x and a[1] == q.z): continue
		var off := absf(angle_difference(way, atan2(q.x - h.x, q.z - h.z)))
		if off < best:
			best = off
			on = int(n)
	for k in _long.keys(): if k != on: _long.erase(k)
	if on < 0: return
	_long[on] = _long.get(on, 0.0) + dt
	if _long[on] < GAZE: return
	if not Play.S.high.has(key(h)): Play.S.high[key(h)] = had
	had.append([sights[on].x, sights[on].z])
	_long = {}

## The question marks on the map (UiChart.living), gone when he has been there.
static func clues() -> Array:
	var o := []
	for k: String in Play.S.high:
		if k.get_slice(".", 0) != Waters.now: continue
		for q: Array in Play.S.high[k]:
			if not UiChart.seen(q[0], q[1]) and not o.any(func(r): return absf(r.x - q[0]) + absf(r.z - q[1]) < 1.0): o.append({"x": q[0], "z": q[1]})
	return o
