extends Bot
## An hour of coming and going, fast (Terry, QA): each round of a thing done again and again, and what is left of it: nodes, objects, memory, what stops him, what moves.
##   sh tools/run.sh bot=qa_round only=cave,village,... out=C:/folder [rounds=8]

const PARTS := ["cave", "cave_heap", "cave_fall", "cave_load", "village", "boat", "build", "panels", "beasts", "heaps", "days", "fire", "talk", "seasons", "loads"]

static var _leg := ""
static var _round := 0
static var _done := {}
static var _kept := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if _leg:
		Play.trial = false
		var l := _leg
		_leg = ""
		await call("_%s_after" % l)
		if _leg: return
	for p in parts:
		if _done.has(p): continue
		_done[p] = 1
		say("== " + p)
		await _afresh()
		await call("_" + p)
		if _leg: return

func _afresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Build.clear()
	Play.chapter_one()
	Play.settle()
	Lying.start()
	h().fixed = null
	h().down = false
	h().one = {}
	Play.S.day.t = 10.0
	await secs(1.0)

func _count() -> Dictionary:
	await get_tree().process_frame
	await get_tree().process_frame
	var P := Performance
	return {"nodes": int(P.get_monitor(P.OBJECT_NODE_COUNT)), "objects": int(P.get_monitor(P.OBJECT_COUNT)), "orphans": int(P.get_monitor(P.OBJECT_ORPHAN_NODE_COUNT)), "resources": int(P.get_monitor(P.OBJECT_RESOURCE_COUNT)),
		"MB": roundi(P.get_monitor(P.MEMORY_STATIC) / 1e6), "movers": Things.movers.size(), "solids": Things.solids.size(), "walls": Things.walls.size(), "beasts": Beasts.list.size(), "lights": Lights.sources.size(), "video": roundi(P.get_monitor(P.RENDER_VIDEO_MEM_USED) / 1e6)}

## The same thing so many times; the first two rounds fill what is kept, and after them nothing may grow with every round.
func _rounds(f: Callable, slack := {}) -> void:
	var n := int(main.args.get("rounds", "8"))
	for i in 2: await f.call()
	var a := await _count()
	for i in n: await f.call()
	var b := await _count()
	var most: int = n * 4 + slack.get("objects", 40)
	if b.nodes - a.nodes > maxi(6, n / 10) or b.objects - a.objects - 2 * (b.resources - a.resources) > most:      # a flock may have come just now: once more, and only what grows again is lost (a picture loaded once and kept is no loss)
		a = b
		for i in n: await f.call()
		b = await _count()
	var grew := {}
	for k in a: if b[k] - a[k]: grew[k] = b[k] - a[k]
	say("   %d rounds: %s; grew %s" % [n, b, grew])
	# birds and bits come and go, so that the nodes swing by up to six either way (+2 after 80 rounds of the boat): one lost in every round would show at eight
	for k in ["nodes", "orphans", "movers", "solids", "walls", "lights"]: want(b[k] - a[k] <= slack.get(k, maxi(6, n / 10) if k == "nodes" else 2), "%s do not grow: %d in %d rounds" % [k, b[k] - a[k], n])
	want(b.objects - a.objects - 2 * (b.resources - a.resources) <= most, "nor objects: %d" % (b.objects - a.objects))

func _into_cave() -> void:
	var o: Dictionary = Cave.MOUTH.out
	await tp(o.x, o.z)
	await until(func(): return Cave._res != null, 6.0)
	await secs(0.3)
	Cave.enter()
	await secs(2.5)

func _out_of_cave() -> void:
	Cave.leave()
	await secs(2.5)

func _cave() -> void:
	await _rounds(func():
		await _into_cave()
		if not Cave.inside(): say("!! not in the cave")
		await _out_of_cave()
		if Cave.inside(): say("!! not out of the cave"))

func _cave_heap() -> void:
	await _into_cave()
	Lying.add("wood", 5)
	Lying.add("wood", 5)
	await secs(2.5)
	var q: Dictionary = Play.S.lying[0]
	var s = Lying._shown.get(Lying._key(q))
	want(s != null and s.m.is_visible_in_tree(), "what lies in the cave is seen")
	want(absf(q.y - Cave.height(q.x, q.z)) < 0.15, "on its floor: %.2f over it" % (q.y - Cave.height(q.x, q.z)))
	h().p = Vector3(q.x, q.y, q.z + 0.5)
	await step(3)
	want(label().begins_with("Pick up"), "and is his to take: " + label())
	await _out_of_cave()
	await secs(3.0)
	want(Play.S.lying.size() == 1 and Play.S.lying[0].x > Land.UNDER, "it is there still when he is out")
	await _into_cave()
	h().p = Vector3(q.x, q.y, q.z + 0.5)
	await secs(1.5)
	want(await use("Pick up"), "and when he comes back: " + label())

func _cave_fall() -> void:
	await _into_cave()
	Play.S.hp = 0.0
	Play.die()
	await secs(6.0)
	want(not Cave.inside() and not h().down and h().p.x < Land.UNDER, "fallen in the cave he wakes at home: %.0f, %.0f" % [h().p.x, h().p.z])
	want(main.sea.visible and not Sky3.under and main.cam.far > 2000.0, "and the world is there again")

func _cave_load() -> void:
	await _into_cave()
	_kept = {"walls": Things.walls.size()}
	Play.trial = true
	Play.slot = 73
	Play.save()
	_leg = "cave_load"
	Main.pending = {"slot": 73}
	get_tree().reload_current_scene()

func _cave_load_after() -> void:
	await secs(1.0)
	want(not Cave.inside() and not Sky3.under and main.sea.visible, "loaded from in the cave he stands outside it")
	want(h().p.x < Land.UNDER and Land.coast(h().p.x, h().p.z) > 0.0, "on land at %.0f, %.0f" % [h().p.x, h().p.z])

func _village() -> void:
	await _rounds(func():
		await tp(green().x, green().y + 15.0)
		for i in 60:
			await get_tree().process_frame
			await step(2)
		await tp(60, -60)
		await secs(2.0), {"objects": 200})

func _boat() -> void:
	await _rounds(func():
		await tp(Boat.b.x + 1.2, Boat.b.z)
		Boat.board()
		await secs(1.5)
		Boat.leave()
		await secs(1.5)
		if Play.S.aboard: say("!! still aboard"))

func _build() -> void:
	var x: float = h().p.x
	var z: float = h().p.z
	await _rounds(func():
		for q in House.small(x + 12.0, z + 6.0): Build.place(q[0], q[1], q[2], q[3], q[4])
		await secs(1.0)
		for q in Build.pieces.duplicate(): Build.take(q)
		await secs(7.0)
		Play.S.lying = []
		Lying.start(), {"lights": 0})

func _panels() -> void:
	for p in ["bag", "map", "book", "menu"]:
		say(p)
		await _rounds(func():
			UI.open(p)
			await secs(0.4)
			UI.shut()
			await secs(0.2))
	Build.place("chest", h().p.x + 1.0, Land.height(h().p.x + 1.0, h().p.z), h().p.z, 0.0)
	var c: Dictionary = Build.pieces.filter(func(q): return q.k == "chest")[0]
	say("chest")
	await _rounds(func():
		UI.open("bag", Play.chest_id(c))
		await secs(0.4)
		UI.shut()
		await secs(0.2))
	say("board of pieces")
	await _rounds(func():
		main.building(true, "wall")
		await secs(0.4)
		Builder.open_board()
		await secs(0.4)
		Builder.close_board()
		main.building(false)
		await secs(0.2))

func _beasts() -> void:
	await _rounds(func():
		for k in ["wolf", "boar", "deer"]:
			var b := Beasts.make(k, h().p.x + 3.0, h().p.z + 2.0, {"once": true})
			b.hurt(999.0, h().p, 0.2)
			await secs(2.0)
			Beasts.gone(b)
		await secs(0.5))

func _heaps() -> void:
	await _rounds(func():
		for i in 6: Lying.add("wood", 3, h().p + Vector3(i * 1.5, 0, 0))
		await secs(1.5)
		for q in Play.S.lying.duplicate(): Lying.take(q)
		Play.spend("wood", 18)
		await secs(0.5))

func _days() -> void:
	await _rounds(func():
		Play.new_day(null)
		await secs(1.0))

## A torch lit and put out, a hearth laid and taken, a roast on it.
func _fire() -> void:
	await _rounds(func():
		var x: float = h().p.x + 2.0
		var z: float = h().p.z
		Build.place("hearth", x, Land.height(x, z), z, 0.0)
		await secs(0.5)
		Play.S.cook[Build.fires()[0].id] = {"q": [{"it": "roastVenison", "of": 2, "n": 0, "got": 0, "c": {"venison": 1}}], "t": 1.0}
		Play.S.torch_on = true
		Play.wear()
		await secs(1.0)
		Play.S.torch_on = false
		Play.S.cook = {}
		Play.wear()
		for q in Build.pieces.duplicate(): Build.take(q)
		await secs(1.0))

func _talk() -> void:
	await _rounds(func():
		Play.converse("Arnor", ["One.", "Two."], func(): pass)
		await secs(0.5)
		Play.hush()
		UI.note("A word")
		UI.card("A place")
		UI.toast("wood", 3)
		await secs(7.0))

func _seasons() -> void:
	await _rounds(func():
		for s in ["winter", "spring", "summer", "autumn"]:
			Play.S.season = s
			await secs(10.0)
			if s == "winter":
				for i in 3: Ice.mark(h().p.x + i, h().p.z, 1.0, 4), {"objects": 400, "nodes": 45})      # the days go by, and the villagers take up their tools and lay them down: up to forty either way (-40 after 24 rounds)

## The game opened anew six times: what the last world left behind.
func _loads() -> void:
	_round = 0
	_again()

## How many nodes there are under each parent, by kind.
static var _who := {}
static var _nodes := []
func _tally(q: Node = null, o := {}) -> Dictionary:
	if q == null: q = get_tree().root
	for c in q.get_children(true):
		var k := "%s/%s" % [q.name if not "@" in q.name else q.get_class(), c.get_class()]
		o[k] = o.get(k, 0) + 1
		_tally(c, o)
	return o

func _again() -> void:
	Play.trial = true
	Play.slot = 73
	Play.save()
	_leg = "loads"
	Main.pending = {"slot": 73}
	get_tree().reload_current_scene()

func _loads_after() -> void:
	_round += 1
	await secs(3.0)
	var a := await _count()
	if _round == 1: _nodes = []
	_nodes.append(a.nodes)
	if _round == 2:
		_kept = a
		_who = _tally()
	say("load %d: %s" % [_round, a])
	if _round < 7:
		_again()
		return
	var grew := {}
	for k in a: if a[k] - _kept[k]: grew[k] = a[k] - _kept[k]
	say("   in five loads: %s" % grew)
	var now_ := _tally()
	var more := {}
	for k in now_: if now_[k] != _who.get(k, 0): more[k] = now_[k] - _who.get(k, 0)
	for k in _who: if not now_.has(k): more[k] = -_who[k]
	say("   which nodes: %s" % more)
	# birds and bits swing the nodes by ten from load to load: the least of the first three against the least of the last three; one lost with every load would show as four
	want(_nodes.slice(4).min() - _nodes.slice(0, 3).min() <= 3, "nodes do not grow with a load: %s" % [_nodes])
	for k in ["orphans", "movers", "solids", "walls", "lights", "beasts"]: want(a[k] - _kept[k] <= 3, "%s do not grow with a load: %d" % [k, a[k] - _kept[k]])
	want(a.MB - _kept.MB < 60 and a.video - _kept.video < 60, "nor memory: %d MB, the card's %d MB" % [a.MB - _kept.MB, a.video - _kept.video])
