extends Bot
## The building ground (Robin, 2026-12-29): from the start screen onto it, what it is, every piece laid there for nothing, what he did undone, all of it taken away and brought back, and kept between visits
## in a file of its own; and back to the start screen.     sh tools/run.sh bot=yard_test out=C:/folder
## only=look: pictures of the island alone.

static var part := 0
static var had := []
static var saves := []

func play() -> void:
	part += 1
	if main.args.get("only") == "look":
		if part == 1: main.ground("build")
		else: await _eyes()
		if part == 1: await secs(6.0)
		return
	match part:
		1:
			UI.open("title")
			await secs(1.0)
			await pic("title")
			saves = _files()
			await _to("The building ground")
		2: await _first()
		3:
			want(not Grounds.on() and Beasts.list.size() > 0, "the start screen, and the world as it was")
			UI.open("title")
			await secs(0.5)
			await _to("The building ground")
		4: await _again()

func _to(what: String) -> void:
	await press_on(what)
	await secs(6.0)
	say("!! nothing comes of " + what)

func _files() -> Array: return Array(DirAccess.get_files_at(Play.TRIAL)).filter(func(f: String) -> bool: return f.begins_with("run%d_" % OS.get_process_id()) and not f.contains("building_ground"))

func rows() -> Array:
	var L := Yard.rows().map(func(q: Array) -> String: return "%s %.2f %.2f %.2f %.2f %s" % [q[0], q[1], q[2], q[3], q[4], q.slice(5)])
	L.sort()
	return L

func _first() -> void:
	want(Grounds.on() and Grounds.gratis() and not Play.keep, "the building ground, and no game of his is touched")
	want(main.hands.build and Builder.k == "floor", "he comes with the mallet in his hand, and a floor")
	want(Beasts.list.is_empty() and Quests.marks().is_empty(), "no beast, and nobody who wants something of him")
	await secs(1.0)
	await pic("begun")
	var o := Grounds.at
	# one of each piece there is, laid as he would lay it, with an empty bag
	var not_laid := []
	var i := 0
	for k: String in Build.LIST:
		if k == "slip": continue
		if not Builder.may(k): not_laid.append(k + " (not his to build)")
		var at := Grounds.spot(-20.0 + (i % 9) * 5.0, 26.0 - (i / 9) * 6.0)
		i += 1
		main.hero.place(at + Vector3(0, 0, 4.0), PI)
		main.view.yaw = PI
		main.view.pitch = 0.42
		main.view.y = NAN
		Builder.choose(k)
		await step(20)
		var n := Build.parts.size()
		click()
		await step(8)
		if Build.parts.size() == n: not_laid.append("%s (%s)" % [k, Builder.why])
	say("of %d kinds he could not lay: %s" % [Build.LIST.size() - 1, not_laid])
	want(not_laid.all(func(t: String) -> bool: return not t.contains("not his") and not t.contains("lack")), "every piece is his from the start, for nothing")
	want(Play.S.slots.filter(func(q: Variant) -> bool: return q != null).size() == 1, "and his bag is as it was")
	await pic("each")
	Paint.wider(0)
	# its board: an hour chosen, and the way back
	key(KEY_ESCAPE)
	key(KEY_ESCAPE, false)
	await step(4)
	if UI.is_open() == "":      # the first put the mallet away
		key(KEY_ESCAPE)
		key(KEY_ESCAPE, false)
		await step(4)
	want(UI.is_open() == "yard", "Esc opens its board: %s" % UI.is_open())
	await pic("board")
	await press_on("Evening")
	await step(3)
	want(absf(Play.S.day.t - 18.5) < 0.01, "it is evening: %.1f" % Play.S.day.t)
	had = rows()
	await _to("Start screen")

func _again() -> void:
	var L := rows()
	want(L == had and L.size() > 20, "what he built stands as he left it: %d of %d" % [L.size(), had.size()])
	if L != had: say("   gone: %s   new: %s" % [had.filter(func(q: String) -> bool: return not q in L).slice(0, 4), L.filter(func(q: String) -> bool: return not q in had).slice(0, 4)])
	want(absf(Yard.hour - 18.5) < 0.01, "and it is evening yet")
	want(_files() == saves, "nothing was saved among his games: %s" % [_files()])
	await secs(1.0)
	await pic("again")
	UI.open("yard")
	await step(3)
	await press_on("Take it all away")
	want(Build.parts.size() == had.size(), "asked once")
	await press_on("For good? All %d pieces" % had.size())
	want(Build.parts.is_empty() and Yard.read().built.is_empty(), "and all of it is gone, from its file too")
	UI.shut(true)
	main.building(true, "floor")
	tap(KEY_Z)
	await step(4)
	want(rows() == had, "Z brings it all back while he is there")

## The island from here and there.
func _eyes() -> void:
	var o := Grounds.at
	for q: Array in [["north", 0.0, 34.0, 0.0, -20.0, 0.2], ["rocks", -28.0, -8.0, -42.0, -34.0, 0.25], ["pond", 30.0, -28.0, 40.0, -48.0, 0.3], ["rough", 40.0, 10.0, 62.0, 6.0, 0.25], ["hill", 6.0, -34.0, -4.0, -62.0, 0.15], ["beach", 0.0, 90.0, 40.0, 110.0, 0.2], ["over", -4.0, -60.0, 10.0, 30.0, 0.35]]:
		await tp(o.x + q[1], o.y + q[2], o.x + q[3], o.y + q[4])
		await secs(0.6)
		await pic("isle_" + q[0], {"pitch": q[5], "dist": 7.0})
