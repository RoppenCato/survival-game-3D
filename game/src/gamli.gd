class_name Gamli
extends RefCounted
## Gamli at the end of Tangholm's jetty: how he teaches one to fish ("Sit down", "Turn her", soup over his fire), the evenings beside him, and the bench he gets company on (Robin, 2026-12-31: "implementing fishing, and
## have that as a quest from a fisherman"). The design: docs/fishing.md, "The fisherman's quest"; the words and which belongs to which moment: studios/lore/fishing.md. The rest of it, Long Gudrun: src/gudrun.gd.
## How far he has come with him is Play.S.fishing.lesson: "" (not met), "rod" (he has the word on hazel), "sit" (he is to cast beside him), "turn" (the perch is up, the pike waits), "soup", "done".

## The jetty's end, wherever it lies in the world that stands: all of his is laid out from there, x to the east, z to the south (docs/generated-home.md, "The fisherman's set").
static var PIER: Vector2:
	get: return Spots.at("jetty")
static var BENCH: Vector2:                       ## the bench at its side, he looks out over the water to the east
	get: return PIER + Vector2(0.63, -1.5)
const YAW := PI / 2.0
const BEHIND := 0.78                             ## he comes to it from behind, and sits down over it
const HIGH := 0.44
static var OUT: Array:                           ## where his float lies, and Ketil's
	get: return [PIER + Vector2(7.35, -0.15), PIER + Vector2(8.15, 1.45)]
const HIS := -0.37                               ## he sits at this end of it, Ketil at the other
static var FIRE: Vector2:                        ## his fire before the house
	get: return PIER + Vector2(-1.8, -47.2)
static var ICE: Vector2:                         ## in winter he sits out there at a hole,
	get: return PIER + Vector2(6.75, 1.25)
const HOLES := [Vector2(2.3, 0.0), Vector2(1.7, 2.6)]            ## and has cut another beside it (from where he sits)
const CUTS := 110.0                              ## so near, and they are cut
const NEAR := 7.0

static var fisher: Fisher
static var _where := ""              ## where he has been told to be: "bench", "ice", "fire" or ""
static var _t := 0.0
static var _said := {}               ## what he has said today, and by turns: {line: how many}
static var _tale := 60.0             ## seconds until he says something of an evening
static var _tonight := -1            ## the day on which he said what bites where
static var _laid := false

static func start() -> void:
	fisher = null
	_where = ""
	_said = {}
	_tale = 40.0
	_tonight = -1
	UiSays.forget()
	_laid = Waters.at_home() and Data.mesh("bench") != null
	if not _laid: return
	Things.put("bench", BENCH.x, BENCH.y, {"y": Things.slab_at(BENCH.x, BENCH.y, 2.0), "ry": YAW})
	Company.start()

static func S() -> Dictionary: return Play.S.fishing

static func stage() -> String:
	if not S().has("lesson"):      # a save from before: whoever has his quest behind him has learnt it, the others learn it anew
		var n := int(Play.S.c1.get("gamli", 0))
		S().lesson = "" if n == 0 else "rod" if n == 1 else "done" if QuestTree.done("quest.fish") else "sit"
	return S().lesson

static func him() -> Folk.Soul: return Folk.by_name("Gamli")

## He sits on his bench or at his hole, with the rod in his hand.
static func sits() -> bool: return fisher != null and fisher.in_ > 0.6

## He who fishes is so near him that the two are fishing together.
static func beside(r := NEAR) -> bool:
	if not sits(): return false
	var q := him()
	return Vector2(Main.it.hero.p.x - q.x, Main.it.hero.p.z - q.z).length() < r

# ---------------------------------------------------------------- where he is

## Where he belongs just now: on the bench as long as he teaches, and of an evening ever after; by his fire for the soup.
static func _wants() -> String:
	var t: float = Play.S.day.t
	var l := stage()
	if Company.feast_due() and t > 16.5 and t < 22.4 or Company.feasts(): return "fire"
	if l == "soup": return "fire" if t > 5.2 and t < 23.0 else ""
	var out := t > 5.4 and t < 22.2 if l != "done" else (t > 14.5 if Play.S.season == "winter" else t > 17.4) and t < 21.6 and not Weather.sheltered()
	if not out: return ""
	return "ice" if Play.S.season == "winter" and Ice.at(ICE.x, ICE.y) > Frost.CUT else "bench"

static func tick(dt: float) -> void:
	UiSays.tick(dt)
	if not _laid or dt <= 0.0: return
	Company.tick(dt)
	_t -= dt
	var q := him()
	if q == null: return
	if _t < 0.0:
		_t = 0.5
		_place(q, _wants())
		if _where == "ice" and q.d < CUTS: _cuts()
	var there: bool = q.post != null and q.st == "stay" and q.spot == q.post and q.v.on
	if there: q.t = 20.0
	if there and _where in ["bench", "ice"] and q.d < Folk.SEEN and fisher == null: _takes_his_rod(q)
	if fisher:
		if not there or q.d > Folk.SEEN: _lets_go(q)
		else:
			q.solid[0] = q.x + sin(q.yaw) * BEHIND * fisher.in_
			q.solid[1] = q.z + cos(q.yaw) * BEHIND * fisher.in_ if q.d < 30.0 else -9999.0
	_evening(dt)

## His holes are open while one is near enough to see them: the night's frost closes them, and there is room for twelve in the world, most of them his who plays.
static func _cuts() -> void:
	for h: Vector2 in HOLES:
		var at := ICE + h
		if not Ice.holes.any(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(at) < 0.6): Ice.cut(at.x, at.y)

static func _place(q: Folk.Soul, w: String) -> void:
	if w == _where or q.talk or Play.talk != null: return
	var seen: bool = q.v.on and q.d < 70.0
	if seen and (w == "ice" or _where == "ice") and w != "fire": return      # nobody walks out there on the ways of a village: he sits there when one comes
	if fisher and fisher.in_ > 0.0 and seen:      # up first
		fisher.leaves = true
		return
	_lets_go(q)
	_where = w
	var s: Folk.Spot = null
	match w:
		"bench": s = _seat(BENCH.x - BEHIND, BENCH.y + HIS, YAW)
		"ice":
			s = _seat(ICE.x, ICE.y, YAW)
		"fire": s = q.v.fire[0] if q.v.fire else null
	q.post = s
	if w == "ice": q.more.ice = true
	else: q.more.erase("ice")
	if not q.v.laid: return
	if seen: Folk._go(q, Folk._pick(q))
	else: Folk._stand_at(q, Folk._pick(q))

static func _seat(x: float, z: float, yaw: float) -> Folk.Spot:
	var s := Folk.Spot.new()
	s.x = x
	s.z = z
	s.yaw = yaw
	s.sit = true
	return s

static func _takes_his_rod(q: Folk.Soul) -> void:
	var ice := _where == "ice"
	var to: Vector2 = ICE + HOLES[0] if ice else OUT[0]
	fisher = Fisher.new(q.fig, {"to": to, "sits": true} if ice else {"to": to, "up": HIGH, "shift": BEHIND})
	fisher.quiet = stage() != "done"
	q.more.rod = fisher

static func _lets_go(q: Folk.Soul) -> void:
	if fisher: fisher.stop()
	fisher = null
	q.more.erase("rod")

# ---------------------------------------------------------------- what he says when he is spoken to

static func words() -> Array:
	match stage():
		"": return [Text.lines("line.fisherman.meet") + Text.lines("line.gamli.hazel"), func():
			S().lesson = "rod"
			Play.S.c1.gamli = 1
			Play.S.held.l_fish = 1
			UI.fresh()
			UI.note("Now you know how a rod is made")
			Ch1._said("gamli", "meet")]
		"rod":
			if not Play.count("rod"): return [Ch1._one("line.gamli.hazel"), Callable()]
			return [Text.lines("line.gamli.rod") + Text.lines("line.gamli.sit"), func():
				S().lesson = "sit"
				S().n = 0
				Play.S.c1.gamli = 2
				_said = {}
				if fisher: fisher.now()      # "I'll throw mine first"
				Ch1._said("gamli", "lesson")]
		"sit": return [[Text.lines("line.gamli.sit")[0]] if Play.count("rod") else Ch1._one("line.gamli.hazel"), Callable()]
		"turn": return [Ch1._one("line.gamli.hold"), Callable()]
		"soup": return [Text.lines("line.gamli.soup"), func():
			S().lesson = "done"
			Play.S.held.l_soup = 1
			UI.fresh()
			Play.give("fishSoup", 1)
			Ch1._said("gamli", "soup")]
	var g := Gudrun.words("Gamli")
	if g: return g
	return []

# ---------------------------------------------------------------- while one fishes beside him

## The line of the moment, all of it once a lesson, or the next by turns.
static func _says(id: String, how := "turns", now := false, big := false) -> void:
	var L := Text.lines(id)
	if how != "turns" and _said.has(id): return
	var n := int(_said.get(id, 0))
	_said[id] = n + 1
	UiSays.say(him(), L if how == "all" else [L[n % L.size()]], now, big)

## Fish (src/fish.gd) tells what happens at the rod: wind, dry, cast, wait, nod, bite, missed, hook, run, turned, lost, up.
static func sees(what: String, st := {}) -> void:
	Gudrun.sees(what, st)
	if not _laid or not stage() in ["sit", "turn"] or not beside(9.0): return
	var pike: bool = st.has("under") and st.under.kind == "pike"
	match what:
		"wind": if stage() == "sit": _says("line.gamli.cast", "all")
		"dry": _says("line.gamli.cast-land")
		"cast":      # what will bite is his to say, for he knows the place
			if stage() == "sit": Fish.next = {"kind": "perch", "cm": snappedf(randf_range(20.0, 26.0), 0.5), "in": 4.6}
			elif int(S().get("n", 0)) >= 2: Fish.next = {"kind": "pike", "cm": snappedf(randf_range(46.0, 53.0), 0.5), "in": 5.0}
		"wait": if stage() == "sit" and not UiSays.busy() or randf() < 0.3: _says("line.gamli.hold")
		"nod": _says("line.gamli.nod", "once")
		"bite": if stage() == "sit": _says("line.gamli.bite", "turns", true, true)
		"missed": _says("line.gamli.missed", "turns", true)
		"run": if pike: _says("line.gamli.run", "turns", true)
		"turned": if pike: _says("line.gamli.turn", "turns", true)
		"lost": _says("line.gamli.lost", "turns", true)
		"up":
			S().n = int(S().get("n", 0)) + 1
			if stage() == "sit":
				S().lesson = "turn"
				S().n = 1
				if st.kind == "perch": _says("line.gamli.perch", "all", true)
			elif st.kind == "pike":
				S().lesson = "soup"
				_says("line.gamli.pike-small", "all", true)
			_said.erase("line.gamli.bite")

# ---------------------------------------------------------------- of an evening beside him

static func _evening(dt: float) -> void:
	if stage() != "done" or not beside(6.0) or not (Fish.state() != null or Fish.sits()):
		_tale = maxf(_tale, 18.0)
		return
	if Company.with_him(): return      # then it is the two who talk (Company)
	_tale -= dt
	if _tale > 0.0 or not UiSays.quiet() or Fish.state() != null and Fish.state().s in ["play", "up"]: return
	_tale = randf_range(55.0, 110.0)
	if _tonight != int(Play.S.day.n) and randf() < 0.45:
		_tonight = int(Play.S.day.n)
		UiSays.say(him(), [tonight()])
	else: _says("line.gamli.believes" if randf() < 0.22 else "line.gamli.evening")

static func tonight() -> String:
	var e := Fishes.tonight()
	var L := Text.lines("line.gamli.tonight")
	return L[int(Play.S.day.n) % L.size()].format({"fish": Fishes.title(e.fish).to_lower(), "place": e.place})
