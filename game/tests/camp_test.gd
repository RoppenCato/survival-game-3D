extends Bot
## Building after the village's blót, and the six pieces of a camp before it (Robin, 2026-12-30; src/camp.gd).   sh tools/run.sh bot=camp_test out=C:/folder [only=camp,after,house,old]
##   camp    B before the blót: the board has six and no more, each is laid with the mallet by his own keys, and each does what it is for: he works at the bench, sleeps under the shelter, opens the chest
##   after   the storm has written: the blood is in his bag, the quest stands with its four steps, the first B opens the whole board, his six are a house's
##   house   the quest's steps are ticked one after another as he builds, and it is done with the bed and the fire
##   old     games from before that day: one that built goes on building, one that had not begun gets the camp

var AT := Vector2(-24.0, 38.0)

## Open level ground near the steading: no bush, stone or tree on it, for what stands there answers E as well.
func _open() -> void:
	for r in range(0, 160, 4):
		for i in 16:
			var q := Vector2(-24.0, 38.0) + Vector2.from_angle(i * TAU / 16.0) * r
			if q.distance_to(Vector2(0, 24)) < 38.0 or not Things.walls_near(q.x, q.y).is_empty() or Land.coast(q.x, q.y) < 9.0 or TheirGround.why(q.x, q.y) != "": continue
			if Things.grow.any(func(g: Dictionary) -> bool: return not g.off and g.k != "grass" and Vector2(g.x - q.x, g.z - q.y).length() < 6.5): continue
			var y := Land.height(q.x, q.y)
			if [[5, 0], [-5, 0], [0, 5], [0, -5]].any(func(o: Array) -> bool: return absf(Land.height(q.x + o[0], q.y + o[1]) - y) > 0.7 or not main.clear(q.x + o[0], q.y + o[1])): continue
			AT = q
			say("on open ground at %.0f, %.0f" % [q.x, q.y])
			return
	say("!! no open ground")

func play() -> void:
	await secs(0.5)
	await idle()      # he gets to his feet first
	_open()
	for q: String in ["camp", "after", "house", "old"]:
		if main.args.has("only") and not q in main.args.only.split(","): continue
		say("-- " + q)
		await call("_" + q)

## The eye is brought to look straight at a point (as playb.gd does).
func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func set_(k: String, x: float, z: float, a: Variant = null) -> Variant:
	await tp(x, z + 3.4, x, z)
	Builder.choose(k)
	await see(Vector3(x, Land.height(x, z), z))
	if a != null:
		Builder.turned = a
		await step(2)
	var n := Build.parts.size()
	var why := Builder.why
	click()
	await step(8)
	if not want(Build.parts.size() == n + 1, "%s is laid (%s)" % [k, why]): return null
	return Build.parts[-1]

func _camp() -> void:
	Play.S.q = "done"
	Quests.skip_chapter(0)
	for q in [["wood", 60], ["stone", 30], ["fiber", 40], ["leather", 6]]: Play.give(q[0], q[1])
	await tp(AT.x, AT.y + 5.0, AT.x, AT.y)
	tap(KEY_B)
	await step(4)
	want(main.hands.build and not Builder.is_open, "B takes the mallet")
	want(Builder.six() == Camp.KIT, "his six are a camp's: %s" % [Builder.six()])
	for k: String in Build.LIST: if Builder.may(k) != (k in Camp.KIT): want(false, "%s may be built: %s" % [k, Builder.may(k)])
	want(not Builder.may("earth") and not Builder.may("claim"), "neither paths nor a claim stone")
	Builder.open_board()
	await step(3)
	var tiles: Array = UI.it.panels.build._tiles.map(func(t: Button) -> String: return t.get_meta("k"))
	want(tiles == Camp.KIT, "the board shows them and nothing else: %s" % [tiles])
	await pic("1_board")
	Builder.close_board()
	var lean: Variant = await set_("leanTo", AT.x, AT.y)
	await pic("2_shelter")
	if lean == null: return
	# the bed under it, as the shelter stands
	Builder.choose("bed")
	await see(lean.X * Vector3(0, 0.1, 0.25))
	Builder.turned = lean.a
	await step(3)
	say("the bed: %s '%s'" % [Builder.state, Builder.why])
	click()
	await step(8)
	var bed: Array = Play.pieces("bed")
	if want(bed.size() == 1, "a bed is laid under it"): want(Build.ceiling(bed[0].x, bed[0].z, bed[0].y) < 1e8, "and has a roof over it")
	for q: Array in [["hearth", 3.6, 3.0], ["bench", -4.2, 0.6], ["chest", 3.4, -0.6], ["torch", -2.4, 3.0]]: await set_(q[0], AT.x + q[1], AT.y + q[2])
	tap(KEY_B)
	await step(4)
	var X: Transform3D = lean.X
	var front := X * Vector3(0, 0, 6.2)
	await tp(front.x, front.z, lean.x, lean.z)
	await pic("2_day", {"dist": 5.0, "pitch": 0.12})
	var side := X * Vector3(5.0, 0, 3.4)
	await tp(side.x, side.z, lean.x, lean.z)
	await secs(0.5)
	await pic("2_side", {"dist": 4.6, "pitch": 0.10})
	await tp(front.x, front.z, lean.x, lean.z)
	Play.S.day.t = 20.5
	main.sky.hour = 20.5
	await secs(1.0)
	await pic("3_camp", {"dist": 5.6, "pitch": 0.12})
	want(not Play.S.feats.begun.has("base"), "a camp begins no home of nine things: he cannot build one yet")
	var by: Array = Play.pieces("bench")
	if by:
		await tp(by[0].x, by[0].z + 1.3, by[0].x, by[0].z)
		await secs(0.3)
		want(label() == "Work at the bench", "at the bench: " + label())
	if bed:
		var foot: Vector3 = X * Vector3(0, 0, 1.45)
		await tp(foot.x, foot.z, bed[0].x, bed[0].z)
		await secs(0.4)
		if want(label() == "Sleep till morning", "by the bed of an evening: " + label()):
			var day: int = Play.S.day.n
			await use("Sleep till morning")
			await until(func(): return int(Play.S.day.n) > day, 20.0)
			want(int(Play.S.day.n) == day + 1, "he sleeps there until morning")
			await secs(2.0)
			await pic("4_morning")
	# he goes in under it from the front and cannot stand in its low back
	await tp(front.x, front.z, lean.x, lean.z)
	var low := 9.0
	key(KEY_W)
	for i in 60:
		await step(1)
		low = minf(low, (X.affine_inverse() * h().p).z)
	key(KEY_W, false)
	want(low > -0.75, "he does not walk through its low back (%.2f)" % low)

func _after() -> void:
	Play.S.q = "done"
	Play.S.seen.erase("builds")
	Play.S.c1.erase("blot")
	Play.S.belt = Camp.KIT.duplicate()
	for id in ["quest.sail-east"]: Play.S.quests[id] = {"s": "done", "shown": [], "day": 1}
	Play.did("talk:hallveig:wait")
	Quests.look()
	want(Quests._state("quest.village.blot") == "open" and Quests._state("quest.home") != "open", "before it: the wolf is asked for, his own ground not yet")
	Play.did("offered:wolf")
	Play.S.c1.blot = 2
	Play.S.c1.rite = 1
	Ch1._take_rune()
	for i in 8:
		if Play.talk == null: break
		Play.speak()
		await step(2)
	await secs(1.0)
	for i in 3: Quests.look()
	want(Camp.builds() and Play.S.c1.blot == 3, "the rune is taken, and he may build")
	want(Quests._state("quest.village.blot") == "done" and Play.count("wolfBlood") >= 1, "what was left in the bowl is in his bag")
	want(Quests._state("quest.home") == "open" and "quest.home" in Quests.tracked(), "his own ground is asked for, and tracked")
	want(UiTracker.lines("quest.home").size() == 4, "in four steps: %s" % [UiTracker.lines("quest.home")])
	await secs(3.0)
	await pic("5_rune")
	await until(func(): return UI.cards.any(func(c): return c.t == Text.file("ui")["card.builds"] and c.age > 1.0), 24.0)
	want(UI.cards.any(func(c): return c.t == Text.file("ui")["card.builds"]), "it is said that he may build")
	await pic("6_told")
	await secs(6.0)
	tap(KEY_B)
	await step(5)
	want(Builder.is_open, "the first B opens the board")
	want(UI.it.panels.build._tiles.size() > 25, "with all there is: %d" % UI.it.panels.build._tiles.size())
	want(Builder.six() == Builder.BELT, "his six are a house's: %s" % [Builder.six()])
	await pic("7_all")
	Builder.close_board()
	tap(KEY_B)
	await step(3)
	tap(KEY_B)
	await step(3)
	want(main.hands.build and not Builder.is_open, "and the next time only the mallet")
	tap(KEY_B)
	await step(3)

func ticks() -> Array: return UiTracker.lines("quest.home").map(func(l: Array) -> bool: return l[2])

func _house() -> void:
	Play.S.q = "done"
	Play.S.seen.builds = 1
	Build.clear()      # the camp of the part before this: its bed under boughs and its fire would do for the last of the four
	Play.S.c1.merge({"blot": 4}, true)
	for id in ["quest.sail-east", "quest.village.blot"]: Play.S.quests[id] = {"s": "done", "shown": [], "day": 1}
	Play.did("rite")
	Quests.look()
	if not want(Quests._state("quest.home") == "open", "his own ground is asked for"): return
	want(ticks() == [false, false, false, false], "nothing of it yet: %s" % [ticks()])
	var X := AT.x
	var Z := AT.y
	var y := Starts._floor(X, Z)
	Build.place("claim3", X + 6.0, Land.height(X + 6.0, Z + 3.0), Z + 3.0)
	want(ticks() == [true, false, false, false], "a stone: %s" % [ticks()])
	for x in [-1, 1]: for z in [-1, 1]: Build.place("floorP", X + x, y, Z + z)
	want(ticks() == [true, true, false, false], "a floor: %s" % [ticks()])
	for x in [-1, 1]:
		Build.place("door" if x < 0 else "wall", X + x, y, Z + 2)
		Build.place("wall", X + x, y, Z - 2)
	want(ticks() == [true, true, true, false], "walls and a door: %s" % [ticks()])
	for z in [-1, 1]: for s in [-1, 1]: Build.place("wall", X + 2 * s, y, Z + z, PI / 2)
	for z in [-1, 1]: for s in [-1, 1]: Build.place("roof", X + s, y + 2.8, Z + z, s * PI / 2)
	Build.place("bed", X + 0.8, y, Z - 1.2)
	Quests.look()
	want(ticks() == [true, true, true, false] and Quests._state("quest.home") == "open", "a bed with a roof: the fire is wanting: %s" % [ticks()])
	Build.place("hearth", X - 1.0, Land.height(X - 1.0, Z + 4.6), Z + 4.6)
	await tp(X - 1.0, Z + 8.0, X, Z)
	for i in 3: Quests.look()
	want(Quests._state("quest.home") == "done", "with a fire it is a home, and the quest is done")
	await secs(1.0)
	await pic("8_home", {"dist": 7.0, "pitch": 0.15})

func _old() -> void:
	var was: Dictionary = Play.S.duplicate(true)
	for q: Array in [["one that had a bench", {"bench": 1}, {}, {}, true], ["one that had not begun", {}, {}, {}, false], ["one past the blót", {}, {"blot": 4}, {}, true], ["one asked for a home", {}, {}, {"quest.home": {"s": "open", "shown": [], "day": 3}}, true],
			["a new one that has laid a bench", {"camp": 1, "bench": 1}, {}, {}, false]]:
		var d := Play.fresh()
		d.seen = q[1].duplicate()
		d.c1 = q[2].duplicate()
		d.quests = q[3].duplicate()
		Play.take_over(d)
		want(Camp.builds() == q[4], "%s: builds %s" % [q[0], Camp.builds()])
	Play.S = was
