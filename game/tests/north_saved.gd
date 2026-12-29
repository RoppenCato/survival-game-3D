extends Bot
## The north opened again, and the odd ways through it:   sh tools/run.sh water=north bot=north_saved      (a folder of its own for the saves, never the player's)

static var leg := 0
static var was := Vector3.ZERO

func play() -> void:
	leg += 1
	await until(func(): return not h().one.get("root", false), 20.0)
	match leg:
		1: await _first()
		2: await _again()
		3: await _cave()

func _first() -> void:
	Play.trial = true
	DirAccess.make_dir_recursive_absolute(Play.folder())
	Play.S.day.t = 13.0
	await tp(12, -36, -20, -38)
	await until(func(): return Folk._places[0].laid, 20.0)
	# the bag open while he walks about in the town, twice
	for i in 2:
		tap(KEY_TAB)
		await secs(0.5)
		var a: Vector3 = h().p
		key(KEY_W)
		await secs(1.0)
		key(KEY_W, false)
		want(h().p.distance_to(a) > 1.5, "he walks with the bag open: %.1f m" % h().p.distance_to(a))
		tap(KEY_TAB)
		await secs(0.5)
	Play.S.did["killed:thurs"] = 1
	Hird._kept()["skuli"] = {"n": 1, "day": 1}
	Play.S.hp = 80.0
	await tp(236, -62, 262, -70)
	await secs(1.0)
	was = h().p
	Play.save()
	main.load_game(Play.slot)

func _again() -> void:
	await secs(2.0)
	want(Waters.now == "north", "he is in the north: " + Waters.now)
	want(h().p.distance_to(was) < 3.0, "where he was: %s, %s" % [h().p, was])
	want(not Beasts.list.any(func(b): return b.k == "thurs"), "the dead thurs is not there")
	want(Hird.has("skuli") and Folk.by_name("Skuli") == null, "Skuli is his, and no longer at home")
	want(Rime.on and Floes.list.size() > 100, "snow, breath and ice are")
	await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
	for i in 2:      # in and out and in again
		Cave.enter()
		if not want(await until(func(): return Cave.inside() and UI.fading == null, 8.0), "into the cave"): return
		await secs(0.6)
		Cave.leave()
		if not want(await until(func(): return not Cave.inside() and UI.fading == null, 8.0), "and out"): return
		await secs(0.6)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 8.0)
	await tp(2700 + 36.0, 61.0, 2700 + 30.0, 61.0)
	h().p.y = Cave.height(h().p.x, h().p.z)
	tap(KEY_TAB)
	await secs(0.6)
	tap(KEY_TAB)
	await secs(0.6)
	was = h().p
	Play.save()
	main.load_game(Play.slot)

func _cave() -> void:
	await secs(3.0)
	want(Waters.now == "north", "he is in the north")
	say("   he saved at %s in the cave and is at %s, inside %s" % [was, h().p, Cave.inside()])
	if Cave.inside(): want(absf(h().p.y - Cave.height(h().p.x, h().p.z)) < 1.0, "on its floor")
	else: want(absf(h().p.y - Land.height(h().p.x, h().p.z)) < 2.0, "on the ground outside")
	want(Folk.list.any(func(q): return q.more.has("troll")), "the tussar are at home")
	# he falls on Rimfonn, by night
	if Cave.inside():
		Cave.leave()
		await until(func(): return not Cave.inside() and UI.fading == null, 8.0)
	Play.S.day.t = 23.0
	await tp(236, -62, 262, -70)
	Play.S.hp = 0.0
	Play.die()
	await secs(1.0)
	say("   fallen: hp %.0f" % Play.S.hp)
	var up := await until(func(): return Play.S.hp > 1.0, 30.0)
	await secs(3.0)
	want(up, "he wakes again")
	var g := Land.height(h().p.x, h().p.z)
	want(g > 0.0 and Waters.now == "north", "on dry land in the north, at %s, %.1f" % [h().p, g])
	Play.forget(Play.slot)
