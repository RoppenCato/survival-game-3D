extends Bot
## Saves from before the first ship was a faering (2026-12-30), made here as they were written then and opened in the game of today:
##   GODOT="--fixed-fps 60 --headless" T=120 sh tools/run.sh bot=yard_saves most=110 [only=0,3]
## His base stands on the west shore of the big island with a claim stone and a yard laid by the rule of that day; what stood on the slip, what he had learnt and which quest he was at differ.

const AT := Vector2(318, 86)
const CASES := [
	{"n": "a yard and nothing on it", "ships": [], "held": ["l_ship"], "open": ["quest.aslak.boat"], "will": "faering"},
	{"n": "a karve only thought of", "ships": [["karve", 0]], "held": ["l_ship"], "open": ["quest.aslak.boat"], "will": "faering"},
	{"n": "a karve's keel, red dyes learnt", "ships": [["karve", 1]], "held": ["l_ship", "l_dyes", "timber"], "open": ["quest.aslak.boat", "quest.sail"], "will": "karve", "may": ["sail_a", "green"]},
	{"n": "a karve with her sides up, his sail learnt", "ships": [["karve", 5]], "held": ["l_ship", "l_sail", "l_heads", "sailcloth", "timber"], "open": ["quest.aslak.boat"], "will": "karve", "may": ["head", "dragon"]},
	{"n": "a karve afloat", "ships": [["karve", 7]], "held": ["l_ship", "l_sail", "l_patterns", "l_paints", "timber"], "done": ["quest.aslak.boat"], "open": ["quest.sail-out"], "will": "karve", "may": ["pattern", "lozenge"]},
	{"n": "sailed, and at sea in chapter 2", "ships": [["karve", 7]], "held": ["l_ship", "l_sail", "timber"], "done": ["quest.aslak.boat", "quest.sail-out"], "open": ["quest.south"], "sailed": true, "will": "karve"}]

static var leg := -1
static var was := {}

func _list() -> Array: return Array(str(main.args.get("only", "0,1,2,3,4,5")).split(",")).map(func(s: String) -> int: return int(s))

func play() -> void:
	Play.trial = true
	if leg >= 0: await _look(CASES[_list()[leg]])
	leg += 1
	if leg < _list().size(): await _write(CASES[_list()[leg]])

## As the yard was laid until that day.
func _old_yard() -> Dictionary:
	const E := 3.0
	for r in range(0, 90, 2):
		for i in 24:
			var p := AT + Vector2.from_angle(i * TAU / 24.0) * r
			var c := Land.coast(p.x, p.y)
			if c < 3.6 or c > 13.0 or Land.height(p.x, p.y) < 0.3: continue
			var o := -Vector2(Land.coast(p.x + E, p.y) - Land.coast(p.x - E, p.y), Land.coast(p.x, p.y + E) - Land.coast(p.x, p.y - E)).normalized()
			if absf(Land.height(p.x + o.x * 4.0, p.y + o.y * 4.0) - Land.height(p.x - o.x * 4.0, p.y - o.y * 4.0)) > 2.4 or Village.place_at(p.x, p.y, 60): continue
			if not Things.walls_near(p.x, p.y).is_empty(): continue
			var y := maxf(Land.height(p.x, p.y), (Land.height(p.x + o.x * 4.0, p.y + o.y * 4.0) + Land.height(p.x - o.x * 4.0, p.y - o.y * 4.0)) / 2.0) + 0.02
			return {"k": "slip", "x": p.x, "y": y, "z": p.y, "a": atan2(o.x, o.y)}
	return {}

func _write(C: Dictionary) -> void:
	say("== " + str(C.n))
	Play.chapter_one()
	Play.settle()
	Build.clear()
	var S := Play.S
	S.day = {"n": 4, "t": 10.0}
	S.season = "autumn"
	S.did.erase("sailed")
	S.c1.erase("sailed")
	S.c1.merge({"blot": 4, "aslak": 3}, true)
	var g := _old_yard()
	if not want(not g.is_empty(), "the old rule finds a beach there"): return
	var y := Build.place("slip", g.x, g.y, g.z, g.a)
	y.y = g.y
	var up := Vector2(g.x, g.z) - Vector2(sin(g.a), cos(g.a)) * 14.0
	Build.place("claim", up.x, Land.height(up.x, up.y), up.y, 0.0)
	for k: String in C.held: S.held[k] = 1
	await tp(up.x + 2.0, up.y, g.x, g.z)      # and from here on no frame of today's game goes by
	for q: String in C.get("done", []): S.quests[q] = {"s": "done", "shown": [], "day": 3}
	for q: String in C.open: S.quests[q] = {"s": "open", "shown": [], "day": 3}
	if C.get("sailed"):
		S.did.sailed = 1
		S.c1.sailed = 1
	S.fleet = {"list": [], "at": 0, "n": 0}
	var id := 0
	for q: Array in C.ships:
		id += 1
		var r := {"id": id, "kind": q[0], "name": "the Heron", "look": {"sail_a": "red", "pattern": "stripes", "sail_b": "bone", "rail": "shields", "paint_a": "red", "paint_b": "bone", "head": "curl", "trim": "red", "tar": "pine"},
			"fit": "none", "fits": [], "hold": [], "laid": q[1], "water": "home"}
		if q[1] < 7: r.slip = [g.x, g.z]
		else:
			r.merge(Shipyard.berth(y, q[0]), true)
			S.c1.ship = {"n": 3, "id": id}
			r.first = true
		S.fleet.list.append(r)
		S.fleet.n = id
		S.fleet.at = id
	was = {"look": S.fleet.list[0].look.duplicate() if id else {}, "slip": [g.x, g.y, g.z, g.a], "pieces": Build.parts.size(), "quests": S.quests.duplicate(true)}
	Play.slot = 76
	S.fleet.erase("v")
	Play.save()
	want(not Play.read(76).fleet.has("v"), "written as it was then")
	main.load_game(76)
	await secs(30.0)

func _look(C: Dictionary) -> void:
	await secs(2.0)
	var S := Play.S
	var y: Variant = Shipyard.first()
	if not want(y != null and Build.parts.filter(func(p: Build.Piece) -> bool: return p.k in ["slip", "claim"]).size() == 2, "his yard stands, and his stone: %s" % [Build.parts.map(func(p: Build.Piece) -> String: return p.k)]): return
	want(Vector2(y.x - was.slip[0], y.z - was.slip[2]).length() < 0.05 and absf(y.y - was.slip[1]) < 0.3, "where he laid it: %s" % [[y.x - was.slip[0], y.y - was.slip[1], y.z - was.slip[2]]])
	var kinds: Array = Fleet.list().map(func(r: Dictionary) -> String: return "%s %d" % [r.kind, int(r.laid)])
	say("   his ships %s; quests %s" % [kinds, S.quests.keys().map(func(q: String) -> String: return "%s %s" % [q.trim_prefix("quest."), S.quests[q].s])])
	for q: String in was.quests: want(S.quests.has(q) and (S.quests[q].s == "done" or was.quests[q].s == "open"), "   %s is still his: %s" % [q, S.quests.get(q)])
	if C.has("may"): want(Keels.may(C.may[0], C.may[1]), "   what he learnt in the old way he may give her: %s" % [C.may])
	want(not Keels.may("sail_a", "purple") or C.held.has("l_dyes"), "   and no more than that")
	if C.will == "karve":
		var r: Dictionary = Fleet.list()[0]
		want(Fleet.list().size() == 1 and r.kind == "karve" and int(r.laid) == C.ships[0][1], "   the karve is kept as she was")
		want(Ship.look(r) == was.look or int(r.laid) < 7, "   in what she wore: %s" % [Ship.look(r)])
	else: want(not Shipyard.known("karve"), "   and the karve is not on the board")
	if C.ships.size() and int(C.ships[0][1]) >= 7:
		var c: Variant = Ship.at()
		want(c != null and c.rec.kind == "karve", "   she floats")
		want(quest("sail-out") == ("done" if C.get("sailed") else "open"), "   the way out is %s" % quest("sail-out"))
		want(not Fleet.greater(), "   and she does not count as one of the greater ships")
		return
	# he builds her to the end, all of it by his hand; Aslak shows the sail if he has not
	S.held.l_sail = 1
	S.did["learnt:sail"] = 1
	for i in S.slots.size(): S.slots[i] = null
	if Fleet.at_yard(y) == null or C.will == "faering":
		var d := Shipyard.desk(y)
		await tp(d.x + cos(y.a) * -0.9, d.z - sin(y.a) * -0.9, d.x, d.z)
		await until(func() -> bool: return label().begins_with("The yard"), 3.0)
		await use("The yard")
		await until(func() -> bool: return UI.is_open() == "ship", 2.0)
		want((UI.it.panels.ship as UiShip).she.kind == "faering", "   the board shows a faering")
		UI.shut(true)
		await step(4)
	var plan: Dictionary = Fleet.at_yard(y) if C.will == "karve" else {"kind": "faering", "fit": "none"}
	var need := Shipyard.whole(plan, int(plan.get("laid", 0)))
	for k: String in need: Play.give(k, int(need[k]), true)
	if C.will == "faering": Shipyard.choose(y, "faering")
	want(await shipwright(), "   %s is built and floats" % C.will)
	await secs(2.0)
	want(Fleet.list().size() == 1 and Fleet.list()[0].kind == C.will, "   one ship, a %s" % Fleet.list()[0].kind)
	want(quest("aslak.boat") == "done", "   the quest of the ship is %s" % quest("aslak.boat"))
	want(quest("sail-out") == "open", "   and the way out lies open: %s" % quest("sail-out"))
	var asked: Array = S.quests.keys().filter(func(q: String) -> bool: return not was.quests.has(q))
	say("   new to him: %s" % [asked])

func quest(id: String) -> String: return Quests._state("quest." + id)
