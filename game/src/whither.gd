class_name Whither
extends RefCounted
## Where a quest leads (Robin, 2026-12-29: "On the map it should show the general area where it is"): the stretches he may go to for it, by how far he has come with it, for the quests he tracks
## (Quests.tracked) on both maps, and for any that is looked up in the log. A place he has not seen is a wide one on the empty paper, somewhere there, and tells no name. What is asked for in a number
## (boars, flint) has the ground where they live or grow, the nearest to whoever asked. What has no place of its own (make a bow) has none, and the log says so.

const AFTER := 0.4            ## asked by both maps, every frame: a person walks about,
const LONG := 3.0             ## where boars live stays the same
const WIDE := {"isle": 95.0, "way": 60.0}      ## how wide the ring is about what is no single spot, metres; else 14, and 40 where he has not been

## The story's quests: [till when, where], the first whose time is not over holds. A ring goes round where the thing itself is done, never round where
## something for it is to be had: that the words say (Robin, 2026-12-30: "I got the quest to build a ship, but its showing at the location of 2 ... Its weird cause i built my base and shipyard on this island").
## A where: a name in small letters (a person), isle:<n> of home water, village:<n> there, at:<place of waters.json>, way:<water>, beast:<kind>, "" nowhere, and cave, boat, ship, yard, beach, out, home, house, altar.
const LEADS := {
	"quest.shore": [[null, "arnor"]],
	"quest.arnor.house": [[null, "arnor"]],
	"quest.bow": [["held:sinew", "beast:boar"]],
	"quest.arnor.deer": [["held:venison", "beast:deer"], [null, "arnor"]],
	"quest.sail-east": [["mended:boat", "boat"], ["talk:arnor:boat", "arnor"], [null, "village:0"]],
	"quest.aslak.brother": [["held:adze", "cave"], [null, "aslak"]],
	"quest.village.blot": [["talk:hallveig:wait", "hallveig"], ["killed:wolf", "cave"], ["rite", "altar"], [null, "hallveig"]],
	"quest.aslak.craft": [[null, "aslak"]],
	"quest.home": [["claimed", ""], [null, "home"]],
	"quest.aslak.boat": [["learnt:ship", "aslak"], ["yard", "beach"], [null, "yard"]],
	"quest.sail": [["swapped:loomParts", "jorunn"], ["held:flax", "isle:3"], [null, "home"]],
	"quest.sail-out": [[null, "out"]],
	"quest.elm-bow": [["held:elmWood", "isle:4"]],
	"quest.fish": [[null, "gamli"]],
	"quest.gudrun": [["talk:nanna:gudrun", "nanna"], ["talk:ketil:gudrun", "ketil"], ["caught:gudrun", "reeds"], ["talk:gamli:hook", "gamli"], [null, "ketil"]],
	"quest.saltvik": [[null, "jorunn"]],
	"quest.old-man": [[null, "isle:3"]],
	"quest.south": [[null, "at:steinborg"]],
	"quest.jarl": [[null, "onund"]],
	"quest.raid": [["raided:any", "at:skarvik"], [null, "onund"]],
	"quest.men": [["hird:1", "at:inn"]],
	"quest.copper": [["talk:arnor:copper", "arnor"], [null, "home"]],
	"quest.north": [["seen:skuggaby", "at:skuggaby"], [null, "grima"]],
	"quest.apple": [["talk:mosa:need", "mosa"], ["has:apple:1", "at:epleton"], [null, "mosa"]],
	"quest.lodger": [["killed:brute", "at:redhall"], [null, "mosa"]],
	"quest.hill": [[null, "at:rimfonn"]],
	"quest.vesterborg": [[null, "at:vesterborg"]],
	"quest.keys": [["held:thorgunnaKeys", "onund"], [null, "arnor"]],
	"quest.alfric": [["seen:vrakey", "at:vrakey"], [null, "alfric"]],
	"quest.bell": [[null, "grima"]],
	"quest.noon": [[null, "way:south"]],
	"quest.yard": [["launched:great", "yard"], [null, "rane"]],
	"quest.cairn": [[null, "at:vardey"]]}

## Where what a small quest asks for is to be had: a beast's ground, a plant's, or a place. Wood, stones, fish and what is made by hand are everywhere, or nowhere of their own.
const HAD := {"boar": "beast:boar", "deer": "beast:deer", "wolf": "beast:wolf", "crawler": "beast:crawler", "leather": "beast:deer", "venison": "beast:deer", "wolfPelt": "beast:wolf",
	"flint": "grows:flint", "mushroom": "grows:shroom", "roseroot": "grows:roseroot", "angelica": "grows:angelica", "berries": "grows:berry", "elmWood": "grows:elm", "timber": "grows:oldPine",
	"copperOre": "grows:boulder", "salt": "jorunn"}

static var _kept := {}        ## id: [when it was looked for, what was found]
static var _water := ""

## The stretches of a quest: [{x, z, r, known, ready}], none if it has no place. ready: all is done, and it is there he is waited for.
static func areas(id: String) -> Array:
	if id == "" or Arena.here or Grounds.on(): return []
	if _water != Waters.now: _kept.clear()
	_water = Waters.now
	var t := Time.get_ticks_msec()
	var small := Tasks.of(id)
	var ready := ready_for(id)
	var was: Array = _kept.get(id, [-100000, [], ready])
	if t - was[0] < (LONG if small and not ready else AFTER) * 1000.0 and was[2] == ready: return was[1]
	var o := []
	if Crafts.is_(id): o = [_spot("home")]
	elif not small: o = [_leads(id)]
	elif ready: o = [_spot(Tasks._kept(small).get("who", ""))]
	else: o = _of_small(small, was[1])
	o = o.filter(func(a: Dictionary) -> bool: return not a.is_empty())
	for a: Dictionary in o: a.ready = ready
	_kept[id] = [t, o, ready]
	return o

## The first of them: the log's button, and whoever asks for one place only.
static func of(id: String) -> Dictionary:
	var L := areas(id)
	return L[0] if L else {}

## Whether all is done but the telling of it.
static func ready_for(id: String) -> bool:
	if Tasks.of(id): return Tasks.ready(Tasks.of(id))
	if Crafts.is_(id): return Crafts.asked(id.get_slice(".", 1)) == id.get_slice(".", 2) and Crafts.ready(id.get_slice(".", 1))
	var q := Quests._quest(id)
	return not q.is_empty() and Quests._ready(q.done)

static func _leads(id: String) -> Dictionary:
	for q: Array in LEADS.get(id, []): if q[0] == null or not Quests.met(q[0]): return _ground(_all_of(q[1]), {}, _kept.get(id, [0, []])[1]) if q[1].begins_with("beast:") else _spot(q[1])
	return {}

## A small one that is not done yet: the place to be found, or the ground of each thing still lacking. was: what it had before, kept as long as there is anything left there.
static func _of_small(id: String, was: Array) -> Array:
	var q := Tasks.text(id)
	if q.is_empty(): return []
	if q.kind == "find": return [_spot(Tasks.lies(id))] if Tasks.lies(id) else []
	if q.kind == "fell" or q.kind == "make": return []
	var o := []
	for p: Dictionary in Tasks.parts(id):
		if q.kind == "bring" and Play.count(p.what) >= p.n: continue
		var w: String = HAD.get(p.what, "")
		if w == "" or w == "jorunn" and not Waters.at_home(): continue
		if w == "beast:wolf" and not Waters.at_home() and Waters.it.get("packs", []):      # no den here: they come by night, anywhere on that island
			var l: Dictionary = Ch1._land(int(Waters.it.packs[0]))
			o.append(_ring(l.cx, l.cz, minf(l.r * 0.8, WIDE.isle * 1.6)))
		elif not ":" in w: o.append(_spot(w))
		else: o.append(_ground(_all_of(w), _spot(Tasks._kept(id).get("who", "")), was))
	return o

static var _grown := {}        ## what grows here, by its kind; read once for the land that stands
static var _grown_of: Object = null

## Where all of a kind live or grow just now: [Vector2, ...]; what is under the ground counts at the way in.
static func _all_of(w: String) -> PackedVector2Array:
	var o := PackedVector2Array()
	var k := w.get_slice(":", 1)
	if w.begins_with("beast:"):
		for b: Foe in Beasts.list: if b.alive and b.k == k and not b.once: o.append(_above(b.hx, b.hz))
		if o.is_empty(): for h: Array in Beasts.homes(k): o.append(Vector2(h[0], h[1]))
		if o.is_empty() and k == "wolf" and Waters.at_home() and Data.home().get("mouth"): o.append(Vector2(Data.home().mouth.x, Data.home().mouth.z))
		return o
	if not is_same(_grown_of, Gather.it):
		_grown_of = Gather.it
		_grown = {}
		for g: Dictionary in Gather.by_id.values():
			var n: String = g.sp if g.k == "tree" else g.k
			if not _grown.has(n): _grown[n] = []
			_grown[n].append(g)
	for g: Dictionary in _grown.get(k, []): if not g.off and (k != "boulder" or g.x > Land.UNDER): o.append(_above(g.x, g.z))
	return o

static func _above(x: float, z: float) -> Vector2:
	return Vector2(Data.home().mouth.x, Data.home().mouth.z) if x > Land.UNDER and Data.home().get("mouth") else Vector2(x, z)

const GROUP := 75.0           ## what lives or grows so near together is one stretch

## One stretch of ground out of many places: those together that lie nearest to whoever asked, first where he has been.
static func _ground(L: PackedVector2Array, by: Dictionary, was: Array) -> Dictionary:
	if L.is_empty(): return {}
	for a: Dictionary in was:
		for p in L: if p.distance_to(Vector2(a.x, a.z)) < a.r: return _ring(a.x, a.z, a.r)
	var from := Vector2(by.x, by.z) if by else UiChart.here()
	var best := L[0]
	var least := INF
	for p in L:
		var d := p.distance_to(from) + (0.0 if UiChart.seen(p.x, p.y) else 2000.0)
		if d < least:
			least = d
			best = p
	for turn in 2:      # once more about the middle of those found
		var sum := Vector2.ZERO
		var n := 0
		for p in L:
			if p.distance_to(best) < GROUP:
				sum += p
				n += 1
		if n: best = sum / n
	var far := 0.0
	for p in L: if p.distance_to(best) < GROUP: far = maxf(far, p.distance_to(best))
	return _ring(best.x, best.y, clampf(far + 14.0, 26.0, GROUP + 14.0))

static func _ring(x: float, z: float, r := 14.0) -> Dictionary:
	var known: bool = UiChart.seen(x, z)
	return {"x": x, "z": z, "r": r if known else maxf(r, 40.0), "known": known}

static func _spot(w: String) -> Dictionary:
	var a := w.get_slice(":", 1)
	match w.get_slice(":", 0):
		"": return {}
		"village":
			if not Waters.at_home(): return _way("home")
			for v: Dictionary in Village.places: if int(v.i) == int(a): return _ring(v.x, v.z, 30.0)
			return {}
		"isle":
			if not Waters.at_home(): return _way("home")
			var l: Dictionary = Ch1._land(int(a))
			return _ring(l.cx, l.cz, minf(l.r * 0.8, WIDE.isle))
		"way": return _way(a)
		"reeds": return _ring(Gudrun.HOME.x, Gudrun.HOME.y, 16.0) if Waters.at_home() else _way("home")
		"look": return _ring(Ch1.LOOKOUT.x, Ch1.LOOKOUT.y) if Waters.at_home() else _way("home")
		"at": return _at(a)
		"cave", "altar", "house":
			if not Waters.at_home(): return _way("home")
			if w == "house": return _ring(0.0, 24.0, 9.0)
			if w == "cave": return _ring(Data.home().mouth.x, Data.home().mouth.z)
			var s = Ch1.altar()
			return _ring(s.x, s.z, 9.0) if s else {}
		"boat": return _ring(Boat.at().x, Boat.at().z, 9.0) if Boat.at() else {}
		"ship":
			var c: Ship.Craft = Ship.b if Ship.b else Ship.all[0] if Ship.all.size() else null
			return _ring(c.x, c.z, 12.0) if c else _spot("home")
		"out":      # his ship, and once he is aboard the nearest way out to deeper waters
			if not Ship.on_deck() and int(Play.S.get("aboard", 0)) != 3: return _spot("ship")
			var L: Array = Waters.it.next.values().map(_way).filter(func(q: Dictionary) -> bool: return not q.is_empty())
			L.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return Vector2(p.x, p.z).distance_to(UiChart.here()) < Vector2(q.x, q.z).distance_to(UiChart.here()))
			return L[0] if L else {}
		"yard":
			var y: Build.Piece = Shipyard.first()
			return _ring(y.x, y.z, 12.0) if y else _spot("beach") if Waters.at_home() else _way("home")
		"beach": return _beach() if Waters.at_home() else _way("home")
		"home":
			var h = Ch1.land()
			return _ring(h.x, h.z, 20.0) if h else {} if Waters.at_home() else _way("home")
	return _who(w)

static var _shore := {}        ## the beach found, and for which claim stone; at: how far the search has come

## A beach near his claim stone where a yard would find room: sought a little at a time, his own ground meanwhile. Without a stone, near where he is.
static func _beach() -> Dictionary:
	var s = Ch1.land()
	var from: Vector2 = Vector2(s.x, s.z) if s else Vector2(_shore.x, _shore.z) if _shore.has("n") and _shore.near == "" else UiChart.here()
	var near := "%.0f %.0f" % [s.x, s.z] if s else ""
	if _shore.get("near", "-") != near: _shore = {"near": near, "x": from.x, "z": from.y, "n": 0}
	if _shore.has("found"): return _ring(_shore.found.x, _shore.found.y, 14.0)
	var tries := 0
	while _shore.n < 480 and tries < 2:
		var a: float = _shore.n % 24 * TAU / 24.0
		var q: Vector2 = from + Vector2(sin(a), cos(a)) * (4.0 + _shore.n / 24 * 9.0)
		_shore.n += 1
		if Land.height(q.x, q.y) < 0.1 or Land.height(q.x, q.y) > 4.0 or Land.coast(q.x, q.y) > 22.0: continue
		tries += 1
		var g := {"k": "slip", "x": q.x, "z": q.y, "y": 0.0, "a": 0.0}
		Shipyard.settle(g)
		if TheirGround.why(g.x, g.z) != "" or Shipyard.refuse(g) != "" or Shipyard.way_out(g, "karve") != "": continue
		_shore.found = Vector2(g.x, g.z)
		return _ring(g.x, g.z, 14.0)
	return _ring(from.x, from.y, 20.0) if s else {}

## Somebody: where he stands now, else the place he lives in.
static func _who(n: String) -> Dictionary:
	var name_: String = Quests.NAMES.get(n, n)
	if n == "arnor" or n == "Arnor":
		if Main.it.smith: return _ring(Main.it.smith.x, Main.it.smith.z, 8.0)
		return {} if Waters.at_home() else _way("home")
	var p = Folk.by_name(name_)
	if p: return _ring(p.x, p.z, 8.0)
	if n == "aslak" and Waters.at_home(): return _ring(AslaksYard.at().x, AslaksYard.at().y)
	var o := Ch2.who(name_)
	if o.has("at"): return _at(o.at)
	if not Waters.at_home(): return _way("home")
	for i: int in Folk.WHO: for q: Array in Folk.WHO[i]: if q[0] == name_: for v: Dictionary in Village.places: if int(v.i) == i: return _ring(v.x, v.z, 30.0)
	return {}

## A place of the south's or the north's by its key, and from another water the way there.
static func _at(key: String) -> Dictionary:
	var p := Ch2.place(key)
	var water: String = p.get("water", Waters.now)
	if water != Waters.now: return _way(water)
	for v: Dictionary in Village.places: if v.get("key", "") == key: return _ring(v.x, v.z, 30.0)
	if Waters.it.marks.has(key):
		var m: Array = Waters.it.marks[key]
		if m[3] and not Cave.inside(): return _ring(Data.home().mouth.x, Data.home().mouth.z)
		return _ring(m[0], m[1], clampf(m[2], 9.0, 60.0))
	if RaidPlaces.ids().has(key):
		var at: Vector2 = RaidPlaces.middle(key)
		return _ring(at.x, at.y, 30.0)
	return _at(p["in"]) if p.has("in") else {}

## Another water: out past the last land on the side it lies. From the south to the north it goes by home.
static func _way(water: String) -> Dictionary:
	if water == Waters.now: return {}
	var side := ""
	for w: String in Waters.it.next: if Waters.it.next[w] == water: side = w
	if side == "":
		for w: String in Waters.it.next: if Waters.it.next[w] == "home": side = w
	if side == "": return {}
	var d: Vector2 = Crossing.WAYS[side]
	var h := Vector2(Waters.it.heart[0], Waters.it.heart[1]) + d * (Vector2(Waters.it.reach[0], Waters.it.reach[1]) - Vector2(70, 70))
	return {"x": h.x, "z": h.y, "r": WIDE.way, "known": false}
