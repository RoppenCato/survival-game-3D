class_name Feats
extends RefCounted
## The achievements (Robin, the night of 2026-12-29: "I want an achievement system. Here we can add some QoL stuff and other things to work for. It goes in the book instead of the Runes page. Achievements should
## be divided in cathegories"; 2027-01-01: they "should make sense and be something active", and all are shown from the beginning, in categories, as in World of Warcraft). What there are, in which category, what each asks
## and what it gives is plain data: game/text/feats.json, and its `about` says how one is written. How they stand: docs/state/feats.md. Which there are, their numbers and what they give besides Robin's own (the beasts, the home): mine.
##
## What he does is counted where it happens by one call, Feats.count("butchered", "boar"), or by Play.did, which it is: the counts are Play.S.did, so what an older save has done counts as well. What makes his
## days easier asks here where it happens: Feats.won("fish").
## In the save: Play.S.feats = {"v": 2, "begun": {id: how far}, "won": {id: the day}, "steps": {id: how many}, "lamp": the lantern at his belt burns, "season": the last one seen,
## "home", "harbour": what there is of one where he builds}

static var _by_id := {}
static var _hush := 0.0           ## so many seconds yet nothing is said of what he reaches: he has it behind him already
static var _from_before := false  ## the save was made before there were achievements
static var _silent := 0

static func start() -> void:
	_hush = 0.0
	_from_before = false
	_silent = 0
	_home = {}
	_home_at = -1
	_piers = []
	_piers_at = -1
	_arm = null
	_arm_at = -99.0

static func groups() -> Array: return Text.file("feats").get("groups", [])

static func all() -> Array: return Text.file("feats").get("list", [])

static func one(id: String) -> Dictionary:
	if _by_id.is_empty(): for q: Dictionary in all(): _by_id[q.id] = q
	return _by_id.get(id, {})

static func won(id: String) -> bool: return Play.S.get("feats", {}).get("won", {}).has(id)

## One that goes on (`steps`: the name of a ladder in the file; the beasts, Robin, 2026-12-30): [{n, t: what it gives}], and how many of them he has reached. It is won when he stands at its top.
static func steps(id: String) -> Array: return Text.file("feats").get("ladders", {}).get(one(id).get("steps", ""), [])
static func at(id: String) -> int: return int(Play.S.get("feats", {}).get("steps", {}).get(id, 0))
## He has had something of it already.
static func some(id: String) -> bool: return won(id) or at(id) > 0
static func begun(id: String) -> bool: return won(id) or Play.S.feats.get("begun", {}).has(id)

## Whether he may build a piece that one of them gives; on a ladder of several things it comes with the last.
static func gave(piece: String) -> bool: return all().any(func(q: Dictionary) -> bool: return q.get("piece", "") == piece and won(q.id))

## He rows a quarter faster: a step of the islands, and until 2027-01-01 one of its own.
static func rows() -> bool: return at("land") > 0 or won("land") or Play.S.get("did", {}).has("learnt:row")

## Something done: so many of it. The one call for whoever has something to count.
static func count(what: String, which: String, n := 1) -> void: Play.did("%s:%s" % [what, which], n)

# ---- how far it has come ----

## How much of what is asked he has done, never more than all of it.
static func have(id: String) -> int:
	var q := one(id)
	if won(id): return need(id)
	if q.has("ticks"): return ticks(id).filter(func(t: Dictionary) -> bool: return t.on).size()
	return clampi(_raw(q), int(Play.S.feats.begun.get(id, 0)), need(id))      # what he takes out of a chest again takes nothing from it

static func need(id: String) -> int:
	var q := one(id)
	var L := steps(id)
	if L: return int(L[mini(at(id), L.size() - 1)].n)      # to the next step
	return q.ticks.size() if q.has("ticks") else int(q.n)

static func _raw(q: Dictionary) -> int:
	if q.has("asks"): return int(ASKS[q.asks].call())
	if q.count is Array: return q.count.reduce(func(sum: int, c: String) -> int: return sum + int(Play.S.did.get(c, 0)), 0)
	var c: String = q.count
	if not c.ends_with("*"): return int(Play.S.did.get(c, 0))
	var kinds := c.begins_with("kinds ")
	var k := c.trim_prefix("kinds ").trim_suffix("*")
	var n := 0
	for d: String in Play.S.did: if d.begins_with(k): n += 1 if kinds else int(Play.S.did[d])
	return n

## [{id, t: in words, on}]
static func ticks(id: String) -> Array:
	var has: Dictionary = {} if won(id) or not SETS.has(id) else SETS[id].call()
	return one(id).get("ticks", []).map(func(t: Array) -> Dictionary: return {"id": t[0], "t": t[1], "on": won(id) or (Play.S.did.has(t[2]) if t.size() > 2 else has.has(t[0]))})

static var ASKS := {"kept": _kept, "helped": _helped, "fishes": _fishes, "decorated": _decorated, "ships": _ships}
static var SETS := {"base": home, "pier": harbour, "runes": _runes}

## How many different things lie in the chests he has set out himself.
static func _kept() -> int:
	var o := {}
	for b: Dictionary in Play.pieces("chest"):
		for s: Variant in Play.S.chest.get(Play.chest_id(b), []): if s: o[s.it] = 1
	return o.size()

## How many different people he has done a small quest for (Tasks._pay); the three that taught the knife were Arnor's.
static func _helped() -> int:
	var o := {}
	for d: String in Play.S.did:
		if not d.begins_with("task:"): continue
		var id := d.substr(5)
		if id in OLD.values(): o["Arnor"] = 1
		elif Tasks.text(id): o[str(Play.S.quests.get("task." + id, {}).get("who", id))] = 1
	return o.size()

static func _fishes() -> int: return Play.S.get("fish", {}).size()

static func _decorated() -> int: return Decor.FORMS.keys().filter(func(k: String) -> bool: return Play.S.did.has("built:" + k)).size()

static func _ships() -> int:
	return Keels.KIND.keys().filter(func(k: String) -> bool: return Play.S.did.has("launched:" + k) or Fleet.list().any(func(r: Dictionary) -> bool: return r.kind == k and int(r.laid) >= Keels.DONE)).size()

static func _runes() -> Dictionary:
	var o := {}
	for id: String in Runes.known(): o[Runes.DEF[id].kind] = true
	return o

# ---- a home: what stands together in one place of his own (Robin: "Build 'basic base', with checks of the basic things you would have in a base") ----

const NEAR := 14.0               ## so far from the bed all of it stands
const ROUND := 9.0               ## and so near are its walls
const RAYS := 48
const SHUT := 47                 ## so many of the ways out from the bed end at a wall: a chink is a home still, a length left open is not
static var LIT: Array = ["torch"] + Decor.LIGHTS

static var _home := {}
static var _home_at := -1

## What there is of a home where there is most of it: {tick: true}. Looked through again only when something has been built or taken down.
static func home() -> Dictionary:
	if not Camp.builds(): return {}      # a camp is not the beginning of a house
	if _home_at == Build.version: return _home
	_home_at = Build.version
	_home = Play.S.feats.get("home", {})
	var his: Array = Build.parts.filter(func(p: Build.Piece) -> bool: return not Build.framed(p))
	if his.is_empty(): return _home      # none of it stands here: in another water it is as he left it
	_home = {}
	var from: Array = his.filter(func(p: Build.Piece) -> bool: return p.k in Build.BEDS)
	for more: Array in [Hearths.HOT, ["bench", "chest", "door"]]: if from.is_empty(): from = his.filter(func(p: Build.Piece) -> bool: return p.k in more)
	if from.is_empty() and his: from = [his[-1]]
	for p: Build.Piece in from.slice(-6):
		var h := _home_round(p, his)
		if h.size() > _home.size(): _home = h
	Play.S.feats.home = _home
	return _home

static func _home_round(p: Build.Piece, his: Array) -> Dictionary:
	var o := {}
	var walls := []
	var floors := 0
	for q: Build.Piece in his:
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d > NEAR or absf(q.y - p.y) > 6.0: continue
		if q.k in Build.BEDS: o.bed = true
		elif q.k in Hearths.HOT: o.fire = true
		elif q.k == "chest": o.chest = true
		elif q.k == "bench": o.bench = true
		elif q.k in LIT: o.light = true
		if d > ROUND: continue
		if Build.FAMILY.get(q.k) == "W" and absf(q.y - p.y) < 1.6 and q.k != "half": walls.append(q)
		if Build.FAMILY.get(q.k) == "F" and absf(q.y - p.y) < 1.2: floors += 1
	if floors > 1: o.floor = true
	if Build.ceiling(p.x, p.z, p.y) < 1e8: o.roof = true
	if walls.any(func(q: Build.Piece) -> bool: return q.k == "door"): o.door = true
	var shut := 0
	for i in RAYS:
		var way := Vector2.from_angle(i * TAU / RAYS) * ROUND
		if walls.any(func(q: Build.Piece) -> bool:
			var along := Vector2(cos(q.a), -sin(q.a))
			return Geometry2D.segment_intersects_segment(Vector2(p.x, p.z), Vector2(p.x, p.z) + way, Vector2(q.x, q.z) - along * 1.04, Vector2(q.x, q.z) + along * 1.04) != null): shut += 1
	if shut >= SHUT: o.walls = true
	return o

# ---- a harbour: a pier long enough, and what belongs by it ----

const BY := 10.0                 ## metres from the middle of his pier
const LONG := 4

static var _piers := []          ## {x, z: where a pier of his is long enough, has: what stands there}
static var _piers_at := -1

static func harbour() -> Dictionary:
	if _piers_at != Build.version:
		_piers_at = Build.version
		_piers = []
		var L: Array = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "pier")
		var near := func(p: Build.Piece, q: Build.Piece) -> bool: return Vector2(p.x - q.x, p.z - q.z).length() < BY
		for p: Build.Piece in L:
			var has := {}
			if L.filter(near.bind(p)).size() >= LONG: has.long = true
			for q: Build.Piece in Build.parts:
				if (q.k == "chest" or q.k in LIT) and near.call(p, q): has["chest" if q.k == "chest" else "light"] = true
			_piers.append({"x": p.x, "z": p.z, "has": has})
	var best: Dictionary = Play.S.feats.get("harbour", {})
	if _piers.is_empty(): return best      # in another water it is as he left it
	best = {}
	var boats := []
	if Waters.at_home() and Play.S.get("boat") is Dictionary: boats.append(Play.S.boat)
	for r: Dictionary in Fleet.list(): if r.has("x") and int(r.laid) >= Keels.DONE and r.get("water", Waters.HOME) == Waters.now: boats.append(r)
	for p: Dictionary in _piers:
		var has: Dictionary = p.has.duplicate()
		if boats.any(func(b: Dictionary) -> bool: return Vector2(b.x - p.x, b.z - p.z).length() < BY): has.boat = true
		if has.size() > best.size(): best = has
	Play.S.feats.harbour = best
	return best

# ---- what goes by itself ----

## Once a second, from Quests.tick: whether he stands at the far end of the cave with a light, which island he stands on, and whether the year has turned.
const END := 8.0                 ## so near the dead man in the cave's last hall

static func step(dt: float) -> void:
	if Play.S.is_empty() or Main.it.hero == null: return
	if _hush > 0.0:
		_hush -= dt
		if _hush <= 0.0 and _from_before:
			_from_before = false
			if _silent: UiFeat.told(_silent)
	Pages.look_round()
	var h: Hero = Main.it.hero
	var p := Vector2(h.p.x, h.p.z)
	if Cave.inside() and (h.torch_on or lamp()) and not Play.S.did.has("reached:caveEnd"):
		var q := Cave.hogni()
		if p.distance_to(Vector2(q.x, q.z)) < END: count("reached", "caveEnd")
	if not Play.S.aboard and h.ground and not Cave.inside() and Land.coast(p.x, p.y) > 2.0:
		var l: Variant = UiChart.isle_at(p.x, p.y, -2.0)
		if l != null and not Play.S.did.has("isle:%s.%d" % [Waters.now, int(l.id)]): count("isle", "%s.%d" % [Waters.now, int(l.id)])
	var s: String = Play.S.season
	if s != Play.S.feats.get("season", s): count("turned", "season")
	Play.S.feats.season = s

## A blow thrown back, and one brought down before he had his guard again (Fight).
static func parried(b: Foe) -> void:
	b.set_meta("parried", Play.now)
	if won("parry"): Play.S.st = minf(Play.max_st(), Play.S.st + BREATH)

static func fell(b: Foe) -> void:
	if Play.now - float(b.get_meta("parried", -99.0)) < 3.5: count("felled", "parry")
	var o: Dictionary = b.get_meta("struck", {})
	if o.get("unseen"): count("felled", "unseen")
	if o.get("above"): count("felled", "above")
	if o.get("with", "") in HANDS: count("hand", HANDS[o.with])

const BREATH := 22.0
## What is in his hand (Arms) and which of the kinds it counts as.
const HANDS := {"sword": "sword", "long": "sword", "axe": "axe", "great": "axe", "club": "club", "spear": "spear", "bow": "bow", "cross": "bow", "throw": "throw"}

## How his last blow met it, for when it falls (Foe.hurt): a beast that had noticed nothing, out of a leap, with what.
static func struck(b: Foe, unaware: bool, o: Dictionary) -> void:
	b.set_meta("struck", {"unseen": unaware and Butchery.FIELD.has(Butchery.kind(b)), "above": o.get("above", false), "with": "club" if o.get("with") == "great" and Play.in_hand() == "maul" else o.get("with", "")})

const FRESH := 6.0               ## seconds before a change gives anything again, or he would only go from hand to hand
static var _arm: Variant = null
static var _arm_at := -99.0

## Whether this blow costs no breath, being the first with another weapon than the last one struck with.
static func fresh(tool: Variant, at_somebody: bool) -> bool:
	if not at_somebody: return false
	var new: bool = tool != _arm
	_arm = tool
	if not new or not won("hands") or Play.now - _arm_at < FRESH: return false
	_arm_at = Play.now
	return true

## Z at one of his own chests, once he has learnt to keep things in their places: what his other chests round about hold already goes home as well. How many went (UiBag.stack_in).
const REACH := 30.0
static func stow(at: String, B: Array) -> int:
	if not won("stow"): return 0
	var h: Hero = Main.it.hero
	var n := 0
	for b: Dictionary in Play.pieces("chest"):
		var id := Play.chest_id(b)
		if id == at or Vector2(b.x - h.p.x, b.z - h.p.z).length() > REACH: continue
		var C := Play.chest(id)
		var has := {}
		for q: Variant in C: if q: has[q.it] = 1
		for i in range(6, B.size()):
			if B[i] and has.has(B[i].it) and int(Play.ITEM[B[i].it].max) > 1:
				n += UiBag._pour(B[i], C, true)
				if B[i].n <= 0: B[i] = null
	return n

# ---- begun, a step further, won ----

## Looked at whenever something has happened (Quests.look). `quiet`: a game begun further on has the most of it behind it already; what an older save has reached is told of in one word (_told).
static func look(quiet := false) -> void:
	if Play.S.is_empty(): return
	var F: Dictionary = Play.S.feats
	if quiet: _hush = 2.5
	var hush := _hush > 0.0
	for q: Dictionary in all():
		if F.won.has(q.id): continue
		var n := have(q.id)
		if n < int(q.get("first", 1)) and not F.begun.has(q.id): continue
		var was := int(F.begun.get(q.id, -1))
		if n >= need(q.id):
			if steps(q.id): _climb(q, hush)
			else: _win(q, hush)
		elif n != was:
			F.begun[q.id] = n
			UI.dirty()
			if hush or n <= was: continue
			if was < 0: UiFeat.sign_(q, n)
			elif need(q.id) <= 12: UI.note("%s: %d of %d" % [q.goal, n, need(q.id)])

## Those of a category, for the book: always in the same places.
static func of(group := "") -> Array: return all().filter(func(q: Dictionary) -> bool: return group == "" or q.group == group)

## The one a category, or the book, opens at: the one under way that is nearest to done, else the first that is not won.
static func nearest(group := "") -> String:
	var best := ""
	var most := -1.0
	for q: Dictionary in of(group):
		var f := -0.5 if won(q.id) else float(have(q.id)) / need(q.id) if begun(q.id) else 0.0
		if f > most:
			most = f
			best = q.id
	return best

## A step of one that goes on, and of a game begun further on all those behind him at once: the plaque tells of the last. At the top it is won.
static func _climb(q: Dictionary, quiet: bool) -> void:
	var F: Dictionary = Play.S.feats
	var L := steps(q.id)
	var n := _raw(q)
	var i := at(q.id)
	while i < L.size() and n >= int(L[i].n):
		if L[i].has("gives"): Play.S.did["learnt:%s:%s" % [L[i].gives, q.id]] = 1
		i += 1
	F.steps[q.id] = i
	F.begun[q.id] = n
	if i >= L.size():
		F.begun.erase(q.id)
		F.won[q.id] = int(Play.S.day.n)
	if quiet: _silent += 1
	else: UiFeat.plaque(q, L[i - 1].t)
	UI.dirty()
	Play.save()

static func _win(q: Dictionary, quiet: bool) -> void:
	Play.S.feats.begun.erase(q.id)
	Play.S.feats.won[q.id] = int(Play.S.day.n)
	var g: Dictionary = q.get("gives", {})
	if quiet: _silent += 1
	else: UiFeat.plaque(q)
	for it: String in g.get("it", {}):
		var left := Play.give(it, int(g.it[it]), true)
		if left: Lying.add(it, left)
	UI.dirty()
	Play.save()

# ---- a save from before there were any ----

## The three quests that taught him to cut a beast up where it fell are achievements now (Robin): whoever had done one has won it, and whoever was at it goes on with what he had cut up by then.
const OLD := {"boar": "cutBoar5", "deer": "cutDeer5", "wolf": "cutWolf5"}

static func take_over(F: Dictionary) -> void:
	_from_before = F.feats.get("won", {}).is_empty() and F.feats.get("begun", {}).is_empty() and not F.did.is_empty()
	if _from_before:
		_hush = 2.5
		F.feats.v = 1
	for k: String in ["begun", "won", "steps"]: if not F.feats.get(k) is Dictionary: F.feats[k] = {}
	if F.feats.won.has("row"): F.did["learnt:row"] = 1
	for id: String in F.feats.won.keys(): if one(id).is_empty(): F.feats.won.erase(id)
	if F.did.has("learnt:field:deer"): F.did["learnt:field:reindeer"] = 1      # they were one to the knife until that night
	# until 2026-12-30 each beast was won with five: that is the first step now, and he goes on from what he has cut up
	for q: Dictionary in all():
		if not q.has("steps") or F.feats.steps.has(q.id) or not F.did.has("learnt:field:" + q.id): continue
		F.feats.steps[q.id] = 1
		F.feats.won.erase(q.id)
		F.feats.begun[q.id] = q.count.reduce(func(sum: int, c: String) -> int: return sum + int(F.did.get(c, 0)), 0)
	if int(F.feats.get("v", 1)) < 2: _anew(F)
	F.track = F.track.filter(func(id: Variant) -> bool: return not id is String or not Tasks.of(id) in OLD.values())

## The list of 2027-01-01: several ask for something else than they did, so how far he had come is counted anew. What is won stays won, and the beasts' ladder has four steps of its six.
static func _anew(F: Dictionary) -> void:
	F.feats.v = 2
	for id: String in F.feats.steps: F.seen["b_feat.%s.step%d" % [id, int(F.feats.steps[id])]] = 1      # nothing new in the book about what he knew
	if F.feats.won or F.feats.begun:
		_hush = 2.5
		_from_before = true
	if F.get("c1", {}).has("adze"): F.did["reached:caveEnd"] = 1
	for id: String in F.feats.begun.keys(): if one(id).get("steps", "") != "beast": F.feats.begun.erase(id)
	for id: String in F.feats.steps.keys():
		if F.feats.won.has(id) or one(id).is_empty(): continue
		var n: int = one(id).count.reduce(func(sum: int, c: String) -> int: return sum + int(F.did.get(c, 0)), 0)
		F.feats.steps[id] = clampi(steps(id).filter(func(s: Dictionary) -> bool: return n >= int(s.n)).size(), 1, steps(id).size() - 1)

# ---- the lantern at his belt ----

static func lamp() -> bool: return Play.S.get("feats", {}).get("lamp", false)
