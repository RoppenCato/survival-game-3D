extends "res://tests/wayne2.gd"
## Wayne, QA, the second round on chapter 2: what qa-5-wayne.md had not played. The same stranger, the same keys, each leg from a save that is his at that hour:
##   sh tools/play.sh wayne3 errands C:/folder from=324 to=330      (T=570 MOST=540 GODOT="--fixed-fps 60")

const LEGS3 := ["errands", "stock", "homeward", "pines", "yard", "keel", "bell", "thurs", "end", "card", "blot", "rune", "trial", "seen", "stuck", "night", "snow", "vardey", "road", "noon", "odd", "quay", "raid4", "ram", "osric"]      ## each its own working save (480 on), so that two of them can be played at once

func play() -> void:
	every = float(main.args.get("every", "30"))
	frame = int(main.args.get("frame", "6"))
	react = float(main.args.get("react", "0.33"))
	var leg: String = main.args.get("only", "errands")
	Play.trial = true
	_count = stage * 1000
	if not opened:
		opened = true
		main.load_game(int(main.args.get("from", 324)))
		return
	Play.slot = 480 + maxi(LEGS3.find(leg), 0)
	_was = h().p
	_hp = Play.S.hp
	if stage == 0: _state(leg)
	stage += 1
	await call(("leg_" if stage == 1 else "then_") + leg)
	await until(func(): return not h().down and UI.fading == null, 25.0)
	if main.args.has("to"):
		Play.slot = int(main.args.to)
		Play.save()
	_sum(leg)
	say("saved %d: %s; worn %s; quests %s" % [Play.slot, bag(), Play.S.gear.values(), _open()])

## The word with each who has one for him: whoever stands there with a "!" or is named by a hint.
func leg_errands() -> void:
	marks_()
	for who: String in ["Alfric", "Osric"]:
		if await meet(who, 300.0): await secs(1.0)
		await eye("said_" + who)
	say("   the bell in his bag: %d; %s" % [Play.count("bell"), _open()])
	await panel(KEY_L, "book")
	if await shop("Palne"):
		wares_("palne")
		UI.shut()
	await secs(0.4)
	var t := secs_played
	var at := metres
	if await meet("Rane", 520.0):
		say("   to Tarwick: %.0f s, %.0f m" % [secs_played - t, metres - at])
		await secs(1.0)
	await eye("rane")
	say("   he follows " + followed())
	say("   known now: %s" % [Keels.KIND.keys().filter(func(k): return Shipyard.known(k))])
	var n: int = Hird.all().size()
	if await meet("Signe", 200.0):
		await secs(1.0)
		await eye("signe")
		say("   his: %s" % [Hird.all()])
	want(Hird.all().size() > n, "Signe comes along")
	marks_()

## What a yard wants that home has not, for the silver he has and what he can sell; the bell; Signe, once Rane has said his other thing.
func leg_stock() -> void:
	await meet("Rane")
	await secs(1.0)
	await eye("rane2")
	if await meet("Signe"): await secs(1.0)
	await eye("signe")
	say("   his: %s" % [Hird.all()])
	if await shop("Palne"):
		await deal("smokedFish", false, 14)
		await deal("salt", false, 4)
		await deal("rivet", true, 8)
		await deal("tar", true, 4)
		await deal("rope")
		await deal("sailcloth", true, 4)
		await eye("bought")
		UI.shut()
	await secs(0.4)
	for i in 2:
		if Play.count("bell"): break
		await meet("Osric", 300.0)
		await secs(1.0)
	await eye("osric2")
	want(Play.count("bell") == 1, "the bell is in his bag: %s" % bag())
	await hints(3)

## Home over the sea with all of them, as he came.
func leg_homeward() -> void:
	await gate_out()
	if not await aboard(): return
	await secs(3.0)
	await eye("crew_aboard")
	key(KEY_S)      # astern, away from the quay
	await secs(12.0)
	key(KEY_S, false)
	await out_by(Vector2(0, -1), 900.0)

## In by the sea gate from the quay: the streets' lines end on either side of it.
func gate_in() -> void:
	if Waters.now != "south" or h().p.z < 352.0: return
	await go(0.0, 384.0, 2.0, 40.0)
	await go(0.0, 372.0, 2.0, 20.0)
	await go(0.0, 340.0, 2.0, 30.0)

## Out by the sea gate, if he is within the walls.
func gate_out() -> void:
	if not await gate_out_to(340.0): return
	await go(0.0, 372.0, 2.0, 20.0)

func gate_out_to(z: float) -> bool:
	if Waters.now != "south" or Vector2(h().p.x, h().p.z).distance_to(Vector2(0, 200)) > 260.0 or h().p.z > 358.0: return false
	if h().p.y > Land.height(h().p.x, h().p.z) + 5.0:      # down from the wall again, by the stair he came up
		await go(28.6, 350.6, 0.5, 10.0)
		await go(16.9, 350.6, 0.6, 14.0)
		await go(4.0, 344.0, 1.5, 20.0)
	await walk(0.0, z, 3.0, 200.0, false)
	return true

func then_homeward() -> void:
	_state("homeward")
	await secs(4.0)
	await eye("home_water")
	var s := HirdHome.stone()
	await sail(s.x, s.y + 40.0, 18.0, 500.0)
	await ashore()
	await secs(4.0)
	await eye("home_shore")
	await _arnor()
	await secs(1.0)
	say("   he follows %s; open: %s" % [followed(), _open()])
	var l: Array = Things.near(h().p.x, h().p.z)
	say("   the shore from his stone: %s" % [_beaches()])

## Where a slip may lie on his ground, as he would find it with the slip in his hand.
func _beaches() -> Array:
	var s := HirdHome.stone()
	var o := []
	for r in range(4, 44, 2):
		for i in 32:
			var x := s.x + sin(i * PI / 16.0) * r
			var z := s.y + cos(i * PI / 16.0) * r
			var g := {"k": "slip", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}
			Shipyard.settle(g)
			if Shipyard.refuse(g) == "" and Ch1.refuse(g) == "": o.append(Vector2(x, z).round())
	return o

## Timber for a long hull: old pines stand on another island. Over with those he has, down with as many as she wants, and back.
func leg_pines() -> void:
	var l := near(func(g): return g.k == "tree" and g.sp == "oldPine")
	if not want(not l.is_empty(), "old pines stand in home water, the nearest %.0f m off" % (dist(l[0].x, l[0].z) if l else 0.0)): return
	var t0 := secs_played
	var g: Dictionary = l[0]
	var here = Land.land_at(h().p.x, h().p.z)
	var over: bool = Land.land_at(g.x, g.z) != here
	say("   on %s, he on %s" % [Land.land_at(g.x, g.z), here])
	if over:
		if not await aboard(): return
		var to := Vector2(g.x, g.z)
		var best := INF
		for r in range(20, 200, 10):      # the shore nearest the trees where she has water
			for i in 24:
				var q := Vector2(g.x + sin(i * PI / 12.0) * r, g.z + cos(i * PI / 12.0) * r)
				var far := q.distance_to(Vector2(g.x, g.z)) + q.distance_to(Vector2(h().p.x, h().p.z)) * 0.2
				if Land.coast(q.x, q.y) < -14.0 and Land.coast(q.x, q.y) > -26.0 and far < best:
					best = far
					to = q
		await sail(to.x, to.y, 12.0, 420.0)
		if not await ashore(): return
		await secs(2.0)
		await eye("with_him")
		say("   ashore with him: %s" % [Hird.all().map(func(q): return "%s %s" % [q, Hird.near(q, 25.0)])])
	else: await walk(g.x, g.z, 8.0, 260.0)
	while Play.count("timber") < 28 and secs_played - t0 < 420.0:
		if not await fell("timber", "oldPine"): break
	say("   %d timber, %.0f s since he left home" % [Play.count("timber"), secs_played - t0])
	var s := HirdHome.stone()
	if over:
		if not await aboard(): return
		await sail(s.x, s.y + 40.0, 18.0, 500.0)
		await ashore()
	else: await walk(s.x, s.y, 4.0, 260.0)
	say("   home again after %.0f s: %s" % [secs_played - t0, bag()])

## The slipway out of the build board, laid with the mallet where his ground comes down to the sea; the board of the yard, a greater ship chosen on it, and the steps he has the goods for.
func leg_yard() -> void:
	await fetch(["sailcloth", "fiber", "stone"])
	var l := _beaches()
	say("   a slip costs %s; it may lie at %s" % [Builder.price("slip"), l.slice(0, 5)])
	if not want(not l.is_empty(), "his ground has a beach for a yard"): return
	var at: Vector2 = l[0]
	var o := Shipyard.down(at.x, at.y)
	var back := at - o * 6.0
	await walk(back.x, back.y, 1.5, 90.0, false)
	tap(KEY_B)
	await secs(0.5)
	tap(KEY_B if not Builder.on else KEY_TAB)
	await secs(0.5)
	await eye("build_board")
	say("   on: %s, board %s, may slip: %s" % [Builder.on, Builder.is_open, Builder.may("slip")])
	Builder.choose("slip")
	Builder.close_board()
	for i in 20:
		var c: Vector3 = main.cam.global_position
		var to := Vector3(at.x, Land.height(at.x, at.y), at.y) - c
		main.view.yaw = atan2(to.x, to.z)
		main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length())
		await step(3)
	await eye("slip_ghost")
	say("   the ghost: %s, '%s'" % [Builder.state, Builder.why])
	var n := Build.parts.size()
	click()
	await secs(0.8)
	want(Build.parts.size() == n + 1 and not Shipyard.yards().is_empty(), "the slip is laid")
	tap(KEY_B)
	await secs(0.5)
	main.view.pitch = 0.16
	await eye("slip")
	if Shipyard.yards().is_empty(): return
	await _board("karve2")
	await steps()

## To the yard and its board by the prompt; the ship pressed on it.
func _board(kind := "") -> bool:
	var y: Variant = Shipyard.first()
	for q in Shipyard.yards(): if dist(q.x, q.z) < dist(y.x, y.z): y = q
	await walk(y.x, y.z, 3.0, 60.0, false)
	look(y.x, y.z)
	await secs(0.6)
	say("   at the yard: '%s'" % label())
	tap(KEY_E)
	await secs(0.8)
	if not want(UI.is_open() == "ship", "the yard's board is open: %s" % UI.is_open()): return false
	await eye("yard_board")
	if kind:
		var b: Button = UI.it.panels.ship.find_child("kind_" + kind, true, false)
		if not want(b != null and b.is_visible_in_tree(), "the %s is on it" % kind): return false
		click_at(b.get_global_rect().get_center())
		await secs(0.5)
		await eye("chosen_" + kind)
		want(not UI.it.panels.ship.she.has("id") and UI.it.panels.ship.she.kind == kind, "it is a new ship of that kind: %s" % UI.it.panels.ship.she.kind)
	return true

## Step upon step while he has what each wants: the board's button for the first, E at the yard for the rest, as the prompt says.
func steps() -> void:
	var t := secs_played
	if UI.is_open() == "ship":
		var b: Button = UI.it.panels.ship.find_child("go", true, false)
		say("   the button: '%s'" % b.text)
		click_at(b.get_global_rect().get_center())
		await secs(0.4)
		if UI.is_open() == "ship":
			await eye("not_begun")
			say("!! not begun: %s" % UI.it.panels.ship._why)
			return
	for i in 9:
		await until(func(): return Shipyard.it._job.is_empty(), 30.0)
		await secs(0.5)
		var y: Variant = Shipyard.first()
		var r: Variant = Fleet.at_yard(y)
		if r == null: break
		await eye("step_%d" % int(r.laid))
		var c := Shipyard.cost(r, int(r.laid))
		say("   %d of 7 after %.0f s; next %s for %s: '%s'" % [int(r.laid), secs_played - t, Keels.STEPS[int(r.laid)][0], c, label()])
		if not Shipyard.can(c, y):
			say("   he lacks %s" % Shipyard.rest(c, y))
			tap(KEY_E)
			await secs(0.8)
			await eye("lacks")
			if UI.is_open(): tap(KEY_E)
			return
		if label() != Keels.STEPS[int(r.laid)][0]:
			look(y.x, y.z)
			await step(6)
		tap(KEY_E)
		await secs(0.4)
	say("   the yard is empty after %.0f s: launched %s" % [secs_played - t, Play.S.did.has("launched")])

# ---- the end of the chapter ----

## The hill that walks, fought with what he has: at its heels, away from its foot, a bite in between.
func leg_thurs() -> void:
	say("   he follows %s; with him: %s" % [followed(), Fellow.crew.map(func(f): return f.name_)])
	if Play.S.day.t < 20.0 and Play.S.day.t > 4.0:
		Play.S.day.t = 21.0
		Main.it.sky.hour = 21.0
		await secs(6.0)
	var m: Array = Waters.it.marks.thurs
	for i in 9:
		if Play.S.did.has("killed:thurs") or h().down: break
		var L := Beasts.list.filter(func(b): return b.k == "thurs" and b.alive)
		if L.is_empty() or L[0].d > 26.0:
			if L: await walk(L[0].p.x, L[0].p.z, 18.0, 90.0)
			else: await walk(m[0], m[1], 20.0, 120.0)
			await secs(1.0)
			continue
		if L[0].calm():      # he minds only who comes near
			await go(L[0].p.x, L[0].p.z, 9.0, 12.0, func(): return not L[0].calm())
			await secs(0.5)
		await eye("thurs_%d" % i)
		await brawl(170.0)
		say("   %.1f o'clock: %s left; he %.0f, fell %s" % [Play.S.day.t, L.map(func(b): return "%.0f" % b.hp), Play.S.hp, falls])
	await eye("after_thurs")
	want(Play.S.did.has("killed:thurs"), "the hill lies down for good")
	await secs(4.0)
	say("   open: %s; over: %s" % [_open(), Ch2.over()])

## All of it done: what is said, the way home, and the card on his own ground.
func leg_end() -> void:
	if not Play.S.did.has("killed:thurs"):
		say("   (the hill counts as dead from here on)")
		Play.did("killed:thurs")
	await secs(2.0)
	marks_()
	say("   main quests left: %s" % [Quests.all().filter(func(q): return int(q.chapter) == 2 and q.main and Quests._state(q.id) != "done").map(func(q): return q.id)])
	if Play.S.day.t > 7.0 and Play.S.day.t < 20.0: await meet("Grima", 200.0)      # by night she sleeps
	await secs(1.0)
	say("   over: %s; he follows %s" % [Ch2.over(), followed()])
	await hints(2)
	await eye("grima_done")
	if not await aboard(): return
	key(KEY_S)      # astern, out from beside the jetty
	await secs(14.0)
	key(KEY_S, false)
	await out_by(Vector2(0, 1), 700.0)

func then_end() -> void:
	_state("end")
	await secs(4.0)
	var s := HirdHome.stone()
	await sail(s.x, s.y + 40.0, 18.0, 500.0)
	await ashore()
	await eye("shore")
	await secs(3.0)
	say("   on his shore: over %s, %s open" % [Ch2.over(), UI.is_open()])

## The last of it done at home: the smithy, as in the other round, and then whatever the game says to him.
func leg_card() -> void:
	if not Play.S.did.has("forged"): await leg_smith()
	say("   over: %s; main quests left: %s" % [Ch2.over(), Quests.all().filter(func(q): return int(q.chapter) == 2 and q.main and Quests._state(q.id) != "done").map(func(q): return q.id)])
	var t := secs_played
	var s := HirdHome.stone()
	if UI.is_open() != "end": await until(func(): return UI.is_open() == "end", 10.0)
	if UI.is_open() != "end":
		await walk(s.x, s.y, 3.0, 60.0, false)
		await until(func(): return UI.is_open() == "end", 12.0)
	if want(UI.is_open() == "end", "the chapter's card comes on his own ground, after %.1f s: %s" % [secs_played - t, UI.is_open()]):
		await eye("card_early")
		await secs(3.5)
		await eye("card")
		tap(KEY_E)
		await secs(1.5)
		say("   after E: %s" % UI.is_open())
		if UI.is_open(): tap(KEY_ESCAPE)
		await secs(1.5)
		say("   after Esc: %s" % UI.is_open())
		if UI.is_open(): await press_on("Stay")
		await secs(1.0)
		await eye("after_card")
		want(not UI.is_open(), "and he goes on: %s" % UI.is_open())
	await _arnor()
	await eye("arnor_after")
	say("   what he follows now: %s; open: %s" % [followed(), _open()])
	await panel(KEY_L, "book")

# ---- his own altar ----

## Nights in his own bed until the season is at its end; a beast felled in the wood by his house, carried to his stones; the rite; a rune taken; the board; one of the others woken.
func leg_blot() -> void:
	var a: Variant = Play.pieces("altarO")[0]
	for i in 7:
		if Runes.due(): break
		await _asleep()
		await secs(3.0)
	say("   day %d, the season since day %d, due: %s; he follows %s" % [Play.S.day.n, Play.S.turned, Runes.due(), followed()])
	if main.args.has("ripe"):      # kept for the odd moments: leg odd
		var was := Play.slot
		Play.slot = int(main.args.ripe)
		Play.save()
		Play.slot = was
	await eye("due")
	await _arnor()
	await panel(KEY_L, "book")
	var kind: String = main.args.get("beast", "deer")
	var b := await _downed(kind)
	if not want(b != null, "a %s lies felled" % kind): return
	await walk(b.p.x, b.p.z, 1.2, 40.0, false)
	look(b.p.x, b.p.z)
	await secs(0.6)
	if not want(await use("Take it up"), "he takes it up: " + label()): return
	await idle()
	var t := secs_played
	await walk(a.x, a.z, 2.6, 240.0, false)
	look(a.x, a.z)
	await step(6)
	say("   at his stones with it after %.0f s: '%s'" % [secs_played - t, label()])
	await eye("altar_with_it")
	if not want(await use("Lay it on the altar"), "laid: " + label()): return
	await idle()
	await secs(0.6)
	await eye("laid")
	if not want(Play.S.c1.has("own"), "the beast lies on the stones: %s" % [Play.S.c1.keys()]): return
	t = secs_played
	if not want(await use("Hold the blót"), "he holds the blot: " + label()): return
	for i in 3:
		await secs(3.0)
		await eye("rite_%d" % i)
	want(await stones_up(), "the stones wait, %.0f s after E" % (secs_played - t))
	await eye("stones")
	for q in Rite.up: say("   offered: %s (%s): %s" % [Runes.called(q.id), Runes.DEF[q.id].slot, Runes.DEF[q.id].x])
	var up := Rite.up
	var i := 0
	for j in up.size(): if Runes.DEF[up[j].id].slot in ["heavy", "guard", "dash", "shot"] and not Runes.of(Runes.DEF[up[j].id].slot).any(func(r): return Runes.has(r)): i = j
	var S: Variant = up[i]
	await go(S.at.x, S.at.z, 1.5, 14.0)
	look(S.at.x, S.at.z)
	await secs(1.0)
	await eye("before_stone")
	say("   at a stone: '%s'" % label())
	if not want(await use("Take"), "he takes %s: %s" % [S.id, label()]): return
	await secs(1.2)
	await eye("taken")
	want(await rite_over(), "the rite is over, %.0f s in all" % (secs_played - t))
	await secs(2.0)
	await eye("over")
	want(Runes.on(S.id), "%s is his and awake: %s" % [S.id, Play.S.bound])
	say("   health %.0f; season %s, day %d, %.1f o'clock" % [Play.S.hp, Play.S.season, Play.S.day.n, Play.S.day.t])
	# another of his, woken at the stones
	await walk(a.x, a.z, 2.6, 30.0, false)
	look(a.x, a.z)
	await step(6)
	say("   at the altar after: '%s'" % label())
	tap(KEY_E)
	await secs(0.8)
	await eye("board")
	say("   the board: %s" % UI.is_open())
	if UI.is_open(): tap(KEY_ESCAPE)
	await secs(0.5)
	await _asleep()
	await secs(3.0)
	await eye("morning_after")
	say("   the morning: %s, day %d" % [Play.S.season, Play.S.day.n])

## To bed in his own house, at whatever hour, if the game lets him.
func _asleep() -> void:
	var n: int = Play.S.day.n
	if Play.S.day.t > 3.0 and Play.S.day.t < 20.0:
		say("   (the day goes by to evening)")
		Play.S.day.t = 21.0
		Main.it.sky.hour = 21.0
	await bed()
	if Play.S.day.n == n and Play.S.day.t > 9.0: say("!! he did not sleep: day %d, %.1f" % [Play.S.day.n, Play.S.day.t])

## One of a kind felled, as when he hunts, and left lying.
func _downed(kind: String, most := 220.0) -> Foe:
	var t := secs_played
	while secs_played - t < most and not h().down:
		var dead := Beasts.list.filter(func(b): return b.k == kind and not b.alive and not b.off and b.d < 60.0)
		if dead: return dead[0]
		var l: Array = Beasts.list.filter(func(q): return q.k == kind and q.alive and not q.wait > 0 and Land.land_at(q.p.x, q.p.z) == Land.land_at(h().p.x, h().p.z))
		if l.is_empty():
			say("   no %s on this island" % kind)
			return null
		l.sort_custom(func(a, b): return a.d < b.d)
		var b: Foe = l[0]
		if kind in ["boar", "wolf"]:
			await walk(b.x, b.z, 9.0, 90.0)
			if b.alive and _foes(14.0).is_empty(): await walk(b.x, b.z, 2.6, 12.0, false)
			await brawl()
			continue
		await walk(b.x, b.z, 25.0, 90.0)
		await hand("elmBow")
		tap(KEY_C)
		var t1 := secs_played
		key(KEY_W)
		while b.alive and b.d > 13.0 and secs_played - t1 < 30.0 and b.st != "flee":
			look(b.x, b.z)
			await step()
		key(KEY_W, false)
		if b.alive:
			button(MOUSE_BUTTON_RIGHT)
			for i in 60:
				var c: Vector3 = main.cam.global_position
				var to := Vector3(b.x, b.y + b.K.tall * 0.62, b.z) - c
				main.view.yaw = atan2(to.x, to.z)
				main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length())
				await step()
			click()
			await secs(1.1)
			button(MOUSE_BUTTON_RIGHT, false)
		if main.hands.sneak_on: tap(KEY_C)
		main.view.pitch = 0.16
	return null

## What the new rune does in a fight: boars by the house, or wolves at night, until its move is full, and then the move.
func leg_rune() -> void:
	say("   awake: %s; blood: %s" % [Play.S.bound, Play.S.blood])
	var place := ""
	for s in ["heavy", "guard", "dash", "shot"]: if Runes.in_place(s): place = s
	if place == "":
		say("   no move of his has a rune")
		return
	var id := Runes.in_place(place)
	say("   %s in the %s: %s" % [Runes.called(id), place, Runes.DEF[id].x])
	await hand("flintAxe")
	for i in 9:
		if h().down: break
		if Play.S.hp < 50.0: await eat()
		var l: Array = Beasts.list.filter(func(q): return q.k in ["boar", "wolf"] and q.alive and not q.wait > 0 and Land.land_at(q.p.x, q.p.z) == Land.land_at(h().p.x, h().p.z))
		if l.is_empty(): break
		l.sort_custom(func(a, b): return a.d < b.d)
		var b: Foe = l[0]
		await walk(b.x, b.z, 6.0, 90.0, not RuneMoves.ready(place))
		if not RuneMoves.ready(place):
			if b.alive and _foes(14.0).is_empty(): await walk(b.x, b.z, 2.6, 12.0, false)
			await brawl(40.0)
			say("   %s after a fight: %s, full: '%s'" % [place, Play.S.blood, RuneMoves.ready(place)])
			await eye("blood_%d" % i)
			continue
		# full: the move itself
		await eye("full")
		if not b.alive: continue
		await hand("flintAxe")      # with the spear it would be a throw
		look(b.x, b.z)
		var hp: float = b.hp
		match place:
			"heavy":
				button(MOUSE_BUTTON_LEFT)
				await secs(0.75)
				button(MOUSE_BUTTON_LEFT, false)
			"guard":
				button(MOUSE_BUTTON_RIGHT)
				await secs(0.35)
				click()
				await secs(0.2)
				button(MOUSE_BUTTON_RIGHT, false)
			"dash":
				key(KEY_W)
				tap(KEY_Q)
				await secs(0.2)
				key(KEY_W, false)
			"shot":
				await hand("elmBow")
				button(MOUSE_BUTTON_RIGHT)
				await secs(1.0)
				look(b.x, b.z)
				click()
				await secs(0.3)
				button(MOUSE_BUTTON_RIGHT, false)
		await secs(0.15)
		await eye("move_a")
		await secs(0.35)
		await eye("move_b")
		await secs(0.5)
		await eye("move_c")
		say("   the move is loosed: %s from %.0f to %.0f health; blood %s" % [b.k, hp, b.hp, Play.S.blood])
		want(not RuneMoves.ready(place), "the blood in it is spent")
		return
	say("!! never came to it: blood %s" % [Play.S.blood])

# ---- the greater ship ----

## The rest of the timber (as many again of the old pines as he felled in two minutes) and the cloth woven; then the steps to the last, and the launch.
func leg_keel() -> void:
	await stow(["flintSpear", "flintAxe", "flintPick", "elmBow", "cudgel", "torch", "rope", "wood", "rivet", "tar", "sailcloth", "timber", "bell", "apple", "roastVenison", "healingDrink", "silver"])
	Play.give("timber", maxi(0, 28 - Play.count("timber")), true)
	if Play.count("wood") < 30: Play.give("wood", 30, true)
	Play.give("flax", 12, true)
	var loom: Variant = Play.pieces("loom")[0]
	await walk(loom.x, loom.z, 1.9, 40.0, false)
	look(loom.x, loom.z)
	await step(6)
	say("   at the loom: '%s'" % label())
	tap(KEY_E)
	await secs(0.7)
	for i in 4: if Play.count("sailcloth") < 9: await _worked("sailcloth")
	if UI.is_open(): tap(KEY_TAB)
	await secs(0.4)
	say("   %d sailcloth, %d rope, %d timber, %d wood, %d rivets, %d tar" % [Play.count("sailcloth"), Play.count("rope"), Play.count("timber"), Play.count("wood"), Play.count("rivet"), Play.count("tar")])
	var y: Variant = Shipyard.first()
	await walk(y.x, y.z, 3.4, 60.0, false)
	look(y.x, y.z)
	await secs(0.6)
	say("   at the yard: '%s'" % label())
	tap(KEY_E)
	await secs(0.6)
	if UI.is_open(): tap(KEY_E)
	await steps()
	for i in 8:
		await secs(1.0)
		if i % 2 == 0: await eye("launch_%d" % i)
		if Shipyard.it._going.is_empty() and Play.S.did.has("launched"): break
	await secs(3.0)
	want(Play.S.did.has("launched"), "she is launched")
	for r: Dictionary in Fleet.list(): say("   his: %s, %s, laid %d, at %s, %s" % [r.name, r.kind, int(r.laid), r.get("x"), r.get("z")])
	marks_()
	say("   he follows %s; open: %s" % [followed(), _open()])
	await panel(KEY_L, "book")
	await panel(KEY_M, "map")

## Aboard the new one with all he has, a turn on home water and in again to where she lay.
func leg_trial() -> void:
	var her: Variant = null
	for c in Ship.all: if c.rec.kind == "karve2": her = c
	if not want(her != null, "the great karve floats: %s" % [Ship.all.map(func(c): return "%s %.0f, %.0f" % [c.rec.kind, c.x, c.z])]): return
	await _into(her)
	await secs(5.0)
	await eye("helm")
	say("   aboard %s: %d of %d oars; %s" % [Ship.b.rec.name, Ship.b.men(), Ship.b.oars(), Hird.all()])
	var from := Vector2(Ship.b.x, Ship.b.z)
	tap(KEY_W)
	await secs(5.0)
	await eye("rows")
	say("   at the oars after 5 s: %.1f m a second" % Ship.b.v)
	var way := -Shipyard.down(from.x, from.y)
	var out_at := from - way * 160.0
	for r in range(100, 400, 20):
		var q := from - way * r
		if Land.coast(q.x, q.y) < -50.0:
			out_at = q
			break
	await sail(out_at.x, out_at.y, 14.0, 160.0)
	await eye("under_sail")
	await sail(from.x, from.y, 12.0, 160.0)
	await eye("in_again")
	await ashore()
	await secs(5.0)
	await eye("ashore")
	say("   ashore; near him: %s" % [Hird.all().filter(func(q): return Hird.near(q, 25.0))])

## Up to one of his ships and to her helm.
func _into(c: Variant) -> bool:
	if Vector2(h().p.x - c.x, h().p.z - c.z).length() > 14.0:
		var o := Shipyard.down(c.x, c.z)
		var g := Vector2(c.x, c.z)
		for i in 60:
			if Land.coast(g.x, g.y) > 1.0: break
			g -= o
		await walk(g.x, g.y, 2.0, 200.0, false)
	for i in 30:
		look(c.x, c.z)
		await step(4)
		if label() == "Go aboard" or label().begins_with("Take the helm"): break
		key(KEY_W)
		await secs(0.35)
		key(KEY_W, false)
	say("   by the %s, %.1f m off: '%s'" % [c.rec.kind, dist(c.x, c.z), label()])
	await eye("by_her")
	tap(KEY_E)
	var ok := await until(func(): return Play.S.aboard == 3 and not Hull.leaping(), 14.0)
	await secs(1.0)
	return want(ok and Ship.b == c, "he has the helm of the %s: %s" % [c.rec.kind, Ship.b.rec.kind if Ship.b else "none"])

## South in her, to be seen by Rane and by Signe.
func leg_seen() -> void:
	var her: Variant = null
	for c in Ship.all: if c.rec.kind == "karve2": her = c
	if not await _into(her): return
	await secs(3.0)
	await out_by(Vector2(0, 1), 700.0)

func then_seen() -> void:
	_state("seen")
	await secs(5.0)
	await eye("south_in_her")
	say("   the ship here: %s; crew %s" % [Ship.all.map(func(c): return c.rec.kind), Hird.all()])
	var q: Variant = Folk.by_name("Rane")
	say("   Rane at %.0f, %.0f" % [q.x, q.z])
	await sail(6.0, 420.0, 12.0, 300.0)
	await ashore()
	await up_quay()
	await eye("quay_in_her")
	await meet("Rane", 400.0)
	await secs(1.5)
	await eye("rane_done")
	await meet("Signe", 60.0)
	await secs(1.0)
	want(Hird.has("signe"), "Signe is his: %s" % [Hird.all()])
	await eye("signe_his")
	say("   rope %d; open: %s" % [Play.count("rope"), _open()])

func _trace(most: float) -> void:
	var t := secs_played
	while secs_played - t < most:
		await secs(0.2)
		say("      %.2f, %.2f, %.2f v %s swim %s ground %s step %s; ship %.1f, %.1f; near %s; keys %s" % [h().p.x, h().p.y, h().p.z, h().v, h().swim, h().ground, h().step, Ship.at().x, Ship.at().z, Things.near(h().p.x, h().p.z).filter(func(q): return Vector2(q[0] - h().p.x, q[1] - h().p.z).length() < q[2] + 0.4), main.hands.k])

## From the long jetty, or out of the water, up on the Long Quay.
func up_quay() -> void:
	if main.args.has("trace"): _trace(9.0)
	await secs(1.0)
	if h().p.y > 1.0 and h().p.z < 394.0: return
	if not h().swim:
		for z: float in [400.0, 393.0, 386.0]: await walk(roundf(h().p.x / 44.0) * 44.0, z, 1.2, 20.0, false)
	else:
		for q: Array in [[12.0, 398.0], [8.4, 394.9], [7.0, 394.3], [2.4, 394.3], [1.6, 392.0], [1.6, 386.0]]: await walk(q[0], q[1], 0.7, 40.0, false)
	want(h().p.z < 394.0 and h().p.y > 1.0, "he is up on the quay: %s" % h().p)

## A ship that will not come away from where she lies: what holds her.
func leg_stuck() -> void:
	if not await aboard(): return
	var b: Variant = Ship.at()
	var tell := func(w: String) -> void:
		var o := Vector2(sin(b.yaw), cos(b.yaw))
		var ends := [1.0, 0.0, -1.0].map(func(u: float) -> String:
			var e := Vector2(b.x, b.z) + o * u * 4.6
			return "%.0f,%.0f high %.2f coast %.1f deck %.2f" % [e.x, e.y, Land.height(e.x, e.y), Land.coast(e.x, e.y), Build.deck(e.x, e.y, 1.6)])
		say("   %s: %.1f, %.1f yaw %.2f v %.2f on %.3f; bow, middle, stern: %s" % [w, b.x, b.z, b.yaw, b.v, b.on, ends])
	tell.call("as she lies")
	say("   her record %s; boards under her middle line: %s" % [b.rec, [-0.46, -0.23, 0.0, 0.23, 0.46].map(func(u: float) -> float: return Things.slab_at(b.x + sin(b.yaw) * b.M.L * u, b.z + cos(b.yaw) * b.M.L * u, 1.6))])
	for z in range(34, 4, -2):
		say("   %3d %s" % [z, "".join(range(26, 60, 2).map(func(x: int) -> String: return "=" if Things.slab_at(x, z, 1.6) > 0.1 else "#" if Land.height(x, z) > 0.0 else "." if Land.height(x, z) > -1.2 else "~"))])
	tap(KEY_W)
	await secs(8.0)
	tell.call("8 s of oars straight on")
	if b.v > 0.5: return
	while b.sail or b.rows: tap(KEY_S)
	for q: Array in [[KEY_S, 8.0], [KEY_S, 8.0], [KEY_A, 5.0], [KEY_D, 5.0]]:
		key(q[0])
		await secs(q[1])
		key(q[0], false)
		tell.call("after %.0f s of %s" % [q[1], OS.get_keycode_string(q[0])])
	for k: int in [KEY_A, KEY_D]:
		tap(KEY_W)
		key(k)
		for i in 4:
			await secs(3.0)
			tell.call("under oars and %s" % OS.get_keycode_string(k))
		key(k, false)
		while b.sail or b.rows: tap(KEY_S)
	await eye("stuck")

# ---- Onund's night, the bell, Skuli, the cairn ----

## Up to the jarl with what Arnor asked.
func leg_night() -> void:
	marks_()
	await hints(1)
	await meet("Onund", 420.0)
	await secs(1.0)
	await eye("onund")
	if not Play.count("thorgunnaKeys"): await meet("Onund")
	want(Play.count("thorgunnaKeys") == 1, "Onund gives the keys: %s" % bag())
	say("   he follows %s; open: %s" % [followed(), _open()])
	marks_()

## North with the bell; the town by day, the bell shown, Skuli heard out and taken along.
func leg_snow() -> void:
	if not await aboard(): return
	await out_by(Vector2(0, -1), 900.0)

func then_snow() -> void:
	_state("snow")
	want(Waters.now == "north", "the north: %s" % Waters.now)
	await secs(5.0)
	await eye("landfall")
	await sail(20.0, 130.0, 25.0, 600.0)
	await sail(8.0, 34.0, 8.0, 240.0)
	await eye("berth")
	if not await ashore(): return
	await secs(3.0)
	if Play.S.day.t > 19.0 or Play.S.day.t < 7.5:
		say("   (%.1f o'clock: he waits for the day)" % Play.S.day.t)
		if Play.S.day.t > 12.0: Play.S.day.n += 1
		Play.S.day.t = 9.0
		Main.it.sky.hour = 9.0
		await secs(20.0)
	for i in 5:
		await meet("Grima", 300.0)
		await secs(2.0)
		say("   he follows " + followed())
		if Play.S.did.has("gave:bell:grima"): break
	await secs(1.0)
	await eye("bell_shown")
	want(Play.count("bell") == 0 and Play.S.did.has("gave:bell:grima"), "Grima has the bell: %s" % bag())
	say("   open: %s" % _open())
	for i in 3:
		await meet("Skuli", 200.0)
		await secs(1.0)
		if Hird.has("skuli"): break
	await eye("skuli")
	want(Hird.has("skuli"), "Skuli comes along: %s" % [Hird.all()])
	want(Play.S.quests.has("quest.noon"), "and has asked about noon")
	await chat(6)
	say("   told of: %s; open: %s" % [Ch2.clues().map(func(m): return m.l), _open()])
	await panel(KEY_M, "map")

## Out to the bare island, up to the cairn, and what lies in it.
func leg_vardey() -> void:
	await hints(3)
	if not await aboard(): return
	var c: Array = Waters.it.marks["vardey.cairn"]
	var to := Vector2(c[0], c[1])
	for r in range(20, 260, 6):      # in from the west, where he comes from
		var q := Vector2(c[0] - r, c[1] + r * 0.3)
		if Land.coast(q.x, q.y) < -20.0:
			to = q
			break
	await sail(to.x, to.y, 10.0, 700.0)
	await eye("vardey_sea")
	if not await ashore(): return
	say("   the card: he has landed at %.0f, %.0f; the cairn %.0f m off" % [h().p.x, h().p.z, dist(c[0], c[1])])
	await walk(c[0], c[1], 2.0, 120.0, false)
	look(c[0], c[1])
	await step(6)
	await eye("cairn")
	say("   at the cairn: '%s'" % label())
	for i in 6:
		if Play.S.did.has("rune:world") and not label().begins_with("Lay"): break
		var l := label()
		if l == "":
			await secs(1.0)
			continue
		tap(KEY_E)
		await secs(1.2)
		await eye("cairn_%d" % i)
		await until(func(): return label() != "" or Play.S.did.has("rune:world"), 12.0)
		await secs(1.5)
		say("   after '%s': '%s'" % [l, label()])
	want(Play.S.did.has("rune:world") and Runes.has("north"), "the rune is his: %s" % [Play.S.bound])
	await secs(2.0)
	await eye("cairn_done")
	say("   health %.0f; open: %s" % [Play.S.hp, _open()])
	if label().begins_with("Lay"):
		await use("Lay")
		await secs(3.0)
	await panel(KEY_L, "book")

## The North Road, run once from the cairn: to where he looks.
func leg_road() -> void:
	say("   awake: %s, blood %s" % [Play.S.bound, Play.S.blood])
	say("   what is said of it: %s" % [Runes.DEF.north])

## South again with Skuli, ashore on a clear day before noon.
func leg_noon() -> void:
	if not await aboard(): return
	await out_by(Vector2(0, 1), 900.0)

func then_noon() -> void:
	_state("noon")
	await secs(4.0)
	if Waters.now == "home":
		var s := HirdHome.stone()
		await sail(s.x, s.y + 40.0, 18.0, 600.0)
		await ashore()
		await secs(5.0)
		if not (Play.S.day.t > 10.5 and Play.S.day.t < 12.6):
			say("   (%.1f o'clock: he waits for noon)" % Play.S.day.t)
			if Play.S.day.t > 12.6: Play.S.day.n += 1
			Play.S.day.t = 10.7
			Main.it.sky.hour = 10.7
		await secs(8.0)
		say("   the sky is %.2f hidden; Skuli near: %s" % [Sky3.now.hid, Hird.near("skuli", 9.0)])
		for i in 20:
			if Play.S.did.has("showed:skuli:noon"): break
			var b: Variant = Hird.body("skuli")
			if i % 5 == 0: say("   Skuli is at %s, %.1f o'clock, sky %.2f" % [[b.p.x, b.p.z] if b else null, Play.S.day.t, Sky3.now.hid])
			if b and dist(b.p.x, b.p.z) > 5.0: await walk(b.p.x, b.p.z, 3.0, 30.0, false)
			await secs(2.0)
		await eye("noon")
		await secs(5.0)
		await eye("noon2")
		want(Play.S.did.has("showed:skuli:noon"), "he has seen his shadow")
		say("   torches %d; open: %s" % [Play.count("torch"), _open()])

# ---- the game left and opened again in awkward moments ----

static var _odd: Array = []
static var _mid := false          ## the raid is left in the middle: after the first thing taken

func step(n := 1) -> void:
	await super(n)
	if _mid and RaidLoot.got.size() > 0:
		_mid = false
		say("   " + how_it_is())
		await _left("raid")

static var _snap := {}

## cases=mist,out,wall,hall,borne,laid,storm,stones,took: each is brought about, the game is left as by the window's cross, opened again, and what he had and where he was is compared.
func leg_odd() -> void:
	_odd = Array(str(main.args.get("cases", "borne")).split(","))
	await _next_odd()

func then_odd() -> void:
	if _snap.is_empty():      # over the water by himself: the other side of the mist
		if _odd and _odd[0] == "out!":
			_odd.pop_front()
			await _left("out")
		return
	var S := _snap
	_snap = {}
	await secs(0.4)
	await eye("again_%s_a" % S.what)
	await secs(2.6)
	await eye("again_%s" % S.what)
	var now := _seen()
	say("   opened again: %s" % [now])
	want(now.water == S.water, "%s: the same water: %s, %s" % [S.what, S.water, now.water])
	want(absf(now.t - S.t) < 0.4 and now.day == S.day, "%s: the same hour: %.2f, %.2f" % [S.what, S.t, now.t])
	want(now.bag == S.bag and now.worn == S.worn, "%s: the same bag: %s, %s" % [S.what, S.bag, now.bag])
	want(now.crew == S.crew and now.aboard == S.aboard, "%s: the same crew, and as much aboard: %s %s, %s %s" % [S.what, S.crew, S.aboard, now.crew, now.aboard])
	want(absf(now.hp - S.hp) < 12.0, "%s: his health: %.0f, %.0f" % [S.what, S.hp, now.hp])
	if S.what == "home":
		await secs(5.0)
		want(HirdHome.on() and Fellow.crew.size() == Hird.all().size(), "home: his fellows are at home as well: %s" % [Fellow.crew.map(func(f: Fellow) -> String: return "%s %.0f m off" % [f.id, dist(f.b.p.x, f.b.p.z)])])
	if S.what != "hall": want(now.p.distance_to(S.p) < (30.0 if S.aboard else 2.0), "%s: where he was: %s, %s" % [S.what, S.p, now.p])
	else: want(absf(now.p.y - (Cave.height(now.p.x, now.p.z) if Cave.inside() else Land.height(now.p.x, now.p.z))) < 1.5, "hall: on some floor: %s, inside %s" % [now.p, Cave.inside()])
	want(now.load == S.load, "%s: the same on his shoulders: %s, %s" % [S.what, S.load, now.load])
	want(now.own == S.own, "%s: the same on the altar: %s, %s" % [S.what, S.own, now.own])
	want(now.home == S.home and now.wealth == S.wealth and now.raids == S.raids, "%s: what he has of theirs, and of how much: %s of %s, %s of %s; %s, %s" % [S.what, S.home, S.wealth, now.home, now.wealth, S.raids, now.raids])
	want(now.due == S.due and now.season == S.season, "%s: the season, and whether it turns tonight: %s %d, %s %d" % [S.what, S.season, S.due, now.season, now.due])
	if not S.aboard:      # he can go from there
		var a: Vector3 = h().p
		key(KEY_W)
		await secs(1.2)
		key(KEY_W, false)
		var there: Vector3 = h().p
		key(KEY_S)
		await secs(1.2)
		key(KEY_S, false)
		say("   he goes: %s to %s and back to %s; prompt '%s'" % [a, there, h().p, label()])
	else:
		say("   under way: v %.1f, sail %d, mist %.2f" % [Ship.at().v, Ship.at().sail, Crossing.mist])
	await _next_odd()

## A beast of the kind felled and on his shoulders, by his stones; set down in a fight on the way it is taken up again.
func _brought() -> bool:
	var a: Variant = Play.pieces("altarO")[0]
	for i in 4:
		var b := await _downed(main.args.get("beast", "deer"))
		if not want(b != null, "a beast lies felled"): return false
		await walk(b.p.x, b.p.z, 1.2, 40.0, false)
		look(b.p.x, b.p.z)
		await secs(0.6)
		if not await use("Take it up"): continue
		await idle()
		await walk(a.x, a.z, 6.0, 240.0, false)
		if Fight.carrying() != null: return true
	return want(false, "he comes to his stones with a beast on his shoulders")

func _seen() -> Dictionary:
	return {"home": RaidLoot.home(), "wealth": RaidLoot.wealth(), "raids": str(Play.S.raids), "p": h().p, "aboard": Play.S.aboard, "hp": Play.S.hp, "bag": bag(), "worn": Play.S.gear.values(), "crew": Hird.all(), "t": float(Play.S.day.t), "day": int(Play.S.day.n), "water": Waters.now,
		"load": Fight.carrying().k if Fight.carrying() else "", "own": str(Play.S.c1.get("own", {}).get("k", "")), "due": int(Play.S.c1.get("due", 0)), "season": Play.S.season, "lib": Play.S.lib.duplicate(), "mist": snappedf(Crossing.mist, 0.01)}

func _left(what: String) -> void:
	await eye("left_" + what)
	_snap = _seen()
	_snap.what = what
	say("   left, %s: %s" % [what, _snap])
	main._save_and_go()
	main.load_game(Play.slot)
	await secs(30.0)

func _next_odd() -> void:
	if _odd.is_empty(): return
	var c: String = _odd.pop_front()
	say("-- " + c)
	var a: Variant = Play.pieces("altarO")[0] if Waters.now == "home" and Play.pieces("altarO").size() else null
	match c:
		"raid":      # ashore with his men, one chest emptied, the place awake or not
			var id: String = main.args.get("place", "alderholt")
			await off_place(id, 22.5)
			_mid = true
			await plunder(id, 200.0)
		"mist":
			await gate_out()
			if Play.S.aboard == 0 and not await aboard(): return
			out_by(Vector2(0, 1) if Waters.now != "south" else Vector2(0, -1), 900.0)
			if not want(await until(func(): return Crossing.mist > 0.45, 400.0), "the mist closes"): return
			await _left(c)
		"out":
			await gate_out()
			if Play.S.aboard == 0 and not await aboard(): return
			_odd.push_front("out!")
			await out_by(Vector2(0, 1) if Waters.now != "south" else Vector2(0, -1), 900.0)
		"wall":
			await gate_out_to(340.0)      # the stair by the sea gate, as bot=walls goes
			await go(16.9, 350.6, 0.6, 30.0)
			await go(28.4, 350.6, 0.4, 14.0)
			await go(28.0, 352.9, 0.5, 4.0)      # and in on the walk
			say("   on the wall: %s, ground %.1f, '%s'" % [h().p, Land.height(h().p.x, h().p.z), label()])
			want(h().p.y > Land.height(h().p.x, h().p.z) + 5.0, "he stands on the wall")
			await secs(1.0)
			want(Play.S.did.has("seen:wall"), "and the game knows it; underfoot %s" % Ears.ground(h(), true))
			await _left(c)
		"hall":
			await walk(Cave.MOUTH.x, Cave.MOUTH.z + 5.0, 2.0, 300.0)
			say("   at the mouth: '%s'" % label())
			if not await use("In"): Cave.enter()
			await until(func(): return Cave.inside() and UI.fading == null, 10.0)
			await secs(1.0)
			var m: Array = Waters.it.marks.warmhall
			h().p = Vector3(m[0], Cave.height(m[0], m[1]), m[1])
			h().drawn = h().p.y
			main.view.y = NAN
			await secs(2.0)
			await _left(c)
		"home":      # his fellows about their things on his ground
			var s := HirdHome.stone()
			await walk(s.x, s.y + 3.0, 2.5, 200.0, false)
			await secs(8.0)
			say("   at home with him: %s" % [Fellow.crew.map(func(f: Fellow) -> String: return f.id)])
			await _left(c)
		"borne":
			if not await _brought(): return
			await _left(c)
		"night":      # and the morning after
			var was: String = Play.S.season
			await _asleep()
			await secs(4.0)
			await eye("next_morning")
			want(Play.S.season != was and Play.S.c1.get("due", 0) == 0, "the season has turned: %s, %s, day %d" % [was, Play.S.season, Play.S.day.n])
			await _next_odd()
		"laid":
			if Fight.carrying() == null and not await _brought(): return
			await walk(a.x, a.z, 2.6, 60.0, false)
			look(a.x, a.z)
			await step(6)
			if not want(await use("Lay it on the altar"), "laid: " + label()): return
			await idle()
			await secs(0.6)
			await _left(c)
		"storm", "stones", "took":
			await walk(a.x, a.z, 2.6, 60.0, false)
			look(a.x, a.z)
			await step(6)
			if not want(await use("Hold the blót"), "he holds the blot: " + label()): return
			if c == "storm":
				await secs(8.0)
				await _left(c)
				return
			want(await stones_up(), "the stones wait")
			if c == "stones":
				await _left(c)
				return
			var S: Variant = Rite.up[0]
			await go(S.at.x, S.at.z, 1.5, 14.0)
			look(S.at.x, S.at.z)
			await secs(1.0)
			if not want(await use("Take"), "he takes %s: %s" % [S.id, label()]): return
			await secs(1.0)
			say("   taken: %s; his: %s, awake %s" % [S.id, Play.S.lib, Play.S.bound])
			await _left(c)

## The long jetty and the quay behind it: what is under his feet, along the seams and on the way up from where a ship sets him down.
func leg_quay() -> void:
	var b: Variant = Ship.at()
	say("   she lies at %.1f, %.1f yaw %.2f" % [b.x, b.z, b.yaw])
	for x0: float in [-20.0, -10.0, 0.0, 10.0, 20.0]:
		var low := []
		for i in range(-60, 61):
			var x := x0 + i * 0.01
			if Build.floor_at(x, 394.0, 3.0) < 1.1: low.append(snappedf(i * 0.01, 0.01))
		say("   the seam at %.0f is %d cm wide: %s" % [x0, low.size(), low.slice(0, 6)])
	for x: float in [1.4, 1.2, 0.9, 0.5, -0.6, -1.2]:
		for to: float in [0.0, 1.0]:
			await tp(x, 401.0, to, 393.0)
			await secs(0.3)
			var way := []
			for i in 40:
				look(to, 385.0)
				key(KEY_W)
				await secs(0.1)
				if h().swim or i % 5 == 0: way.append("%.2f,%.1f,%.2f%s" % [h().p.x, h().p.z, h().p.y, " swims" if h().swim else ""])
				if h().swim: break
			key(KEY_W, false)
			say("   from %.1f toward %.0f: %s" % [x, to, way])
	await eye("up")

## A place he is told of, by night, with all his fellows: place=, hour=, most=.
func leg_raid4() -> void:
	var id: String = main.args.get("place", "kirkholm")
	say("   with him: %s" % [Hird.all()])
	await off_place(id, float(main.args.get("hour", "22.5")))
	await plunder(id, float(main.args.get("secs", "480")))
	say("   fell: %s; his fellows now: %s; hurt by %s" % [falls, Hird.all(), hurt])

## Rowed at the quay with every key by one who does not look: she never goes in under it, and astern she always comes out.
func leg_ram() -> void:
	var b: Variant = Ship.at()
	await tp(0.0, 402.0, b.x, b.z)
	if not await aboard(): return
	var worst := 0.0
	for turn_: Array in [[], [KEY_A], [KEY_D], [KEY_A], [KEY_D]]:
		tap(KEY_W)
		for k: int in turn_: key(k)
		for i in 60:
			await secs(0.2)
			var o := Vector2(sin(b.yaw), cos(b.yaw))
			var in_ := 0.0
			for u in range(-50, 51, 5): if Build.deck(b.x + o.x * b.M.L * u * 0.01, b.z + o.y * b.M.L * u * 0.01, 1.6) > 0.1: in_ += 0.05
			worst = maxf(worst, in_)
			if i % 12 == 0: say("   W %s: %.1f, %.1f yaw %.2f v %.1f, %.0f in a hundred of her under boards or stone" % [turn_.map(func(k: int) -> String: return OS.get_keycode_string(k)), b.x, b.z, b.yaw, b.v, in_ * 100.0])
		for k: int in turn_: key(k, false)
		for i in 5: if b.sail or b.rows: tap(KEY_S)
	await eye("rammed")
	want(worst < 0.36, "at the worst %.0f in a hundred of her was under it" % (worst * 100.0))
	var z0: float = b.z
	key(KEY_S)
	await secs(16.0)
	key(KEY_S, false)
	say("   astern for 16 s: %.1f, %.1f" % [b.x, b.z])
	want(b.z > z0 + 6.0, "and astern she comes out")
	await eye("out")

## South with the word that the bell is in good hands, and what Osric says to it.
func leg_osric() -> void:
	if not await aboard(): return
	await out_by(Vector2(0, 1), 900.0)

func then_osric() -> void:
	_state("osric")
	await sail(6.0, 420.0, 12.0, 300.0)
	await ashore()
	await up_quay()
	await gate_in()
	marks_()
	if await meet("Osric", 300.0): await secs(1.0)
	await eye("osric_done")
	say("   open: %s; did %s" % [_open(), Play.S.did.keys().filter(func(k: String) -> bool: return "bell" in k or "osric" in k)])
	await panel(KEY_L, "book")
