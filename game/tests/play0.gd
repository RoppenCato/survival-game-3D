extends Bot
## Chapter 0 from waking by the wreck to the big island's shore, with nothing given: what he has he has gathered, made, felled, hunted and built.

func play() -> void:
	var S := func(): return Play.S
	await secs(6.0)
	await pic("wake", {"yaw": 2.4, "pitch": 0.25, "dist": 4.0})
	await gather("wood", 8, ["branch", "wreck", "drift"])
	await gather("stone", 5, ["loose"])
	await make("stoneAxe")
	await make("stonePick")
	await make("woodSword")
	await gather("fiber", 3, ["grass", "bush"])
	say("tools: " + bag())
	await go(-3, 34, 3.0, 90.0)
	await _arnor()
	if not want(S.call().q == "house", "Arnor asked for his house, quests open: " + _open()): return
	await _house()
	await _arnor()
	if not want(S.call().q == "meat", "the house thanked for: " + _open()): return
	await _boar()
	await _roast("boarMeat")
	await _arnor()
	if not want(S.call().q == "deer", "he asks for a deer: " + _open()): return
	await _bow()
	await _deer()
	await _roast("venison")
	await _arnor()
	await secs(3.0)
	if not want(S.call().q == "sleep", "evening, at %.1f, Arnor by the %s" % [S.call().day.t, main.smith.at]): return
	await go(main.smith.x - 3.0, main.smith.z + 1.5, 1.2, 20.0)
	look(main.smith.x, main.smith.z)
	await pic("evening", {"dist": 5.0, "pitch": 0.15})
	await _sleep()
	if not want(S.call().q == "boat", "morning of day %d, at %.1f" % [S.call().day.n, S.call().day.t]): return
	await go(0, 33, 2.0, 20.0)
	await _arnor()
	if not want(S.call().q == "east", "the boat is his: " + _open()): return
	await _row()
	want(S.call().q == "done", "he stands on the big island")
	want(await until(func(): return S.call().did.has("seen:brynjasmark"), 1.0) or await _to_village(), "Brynjasmark found: " + _open())

func _open() -> String: return ", ".join(Quests.open_list().map(func(q): return q.title))

func _arnor() -> void:
	var A = main.smith
	for i in 5:
		if A.d > 2.4: await go(A.x, A.z, 2.0, 40.0, func(): return A.d < 2.2)
	look(A.x, A.z)
	await step(6)
	await talk()

func _in_house() -> bool: return absf(h().p.x) < 3.4 and h().p.z > 19.7 and h().p.z < 28.3

func _out() -> void:   # by the door
	if not _in_house(): return
	await go(0.75, 26.5, 0.8, 10.0)
	await go(0.75, 31.5, 1.2, 10.0)

# ---- the house: he goes where the prompt is, takes the piece up with E, looks at the place and lays it ----

func _stock(w: int, f: int) -> void:
	if Play.count("wood") >= w and Play.count("fiber") >= f: return
	if main.hands.build: tap(KEY_B)
	if Play.count("wood") < w: await wood(w + 8)
	if Play.count("fiber") < f: await gather("fiber", f + 9, ["grass", "bush"])

## The eye is brought to look straight at a point.
func _see(x: float, y: float, z: float) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var to := Vector3(x, y, z) - c
		var dy := wrapf(atan2(to.x, to.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(to.normalized().y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch -= dp * 0.8
		if absf(dy) < 0.004 and absf(dp) < 0.004: break
	await step(2)

func _house() -> void:
	await wood(18)
	await gather("fiber", 24, ["grass", "bush"])
	say("for the house: " + bag())
	for r in 8:
		var l: Array = Houses.mends.filter(func(m): return not m.on)
		if l.is_empty(): break
		l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
		var m: Dictionary = l[0]
		await _stock(2, 0)
		await go(m.x + m.out[0] * 2.0, m.z + m.out[1] * 2.0, 0.7, 45.0)
		look(m.x, m.z)
		await step(4)
		if not await use("Mend the wall"):
			say("!! no prompt at gap %d but %s" % [m.i, label()])
			tap(KEY_B)
			await step(2)
		await _see(m.x, m.y + 1.3, m.z)
		if r == 0: await pic("gap")
		click()
		await step(8)
		if not m.on: say("!! gap %d not mended" % m.i)
		if main.hands.build: tap(KEY_B)
		await step(3)
	say("walls %d, left %s" % [Play.S.mend.size(), bag()])
	await _roof()
	want(Play.mended_all(), "the house is whole")
	await go(-9, 31, 1.5, 25.0)
	look(0, 24)
	await pic("mended", {"dist": 9.0, "pitch": 0.2})

func _roof() -> void:
	var n := 0
	for r in 70:
		var L: Array = Build.lacks()
		if L.is_empty(): break
		var roof := L.any(func(f): return f.k == "roof")
		if roof: L = L.filter(func(f): return f.k == "roof")
		L.sort_custom(func(a, b): return a.get("s", 1) < b.get("s", 1) if a.get("s", 1) != b.get("s", 1) else a.y < b.y if absf(a.y - b.y) > 0.01 else a.z < b.z)
		var l: Dictionary = L[0]
		await _stock(1 if roof else 0, 1)
		var side: float = l.get("s", 1)
		if absf(h().p.x - side * 8.5) > 1.6 or absf(h().p.z - l.z) > 2.5:
			if main.hands.build: tap(KEY_B)
			if h().p.x * side < 0.0: await go(0, 33, 1.5, 30.0)
			await go(side * 8.5, l.z, 1.4, 30.0)
		if not main.hands.build:
			await go(side * 6.2, l.z, 0.8, 9.0)
			look(0, l.z)
			await step(4)
			if not await use("Lay the"):
				say("   no roof prompt but " + label())
				main.building(true, l.k)
			await go(side * 8.5, l.z, 1.4, 9.0)
		main.building(true, l.k)
		await _see(l.x + side * 0.2, l.y + (1.0 if roof else 0.0), l.z)
		if n == 6: await pic("roof")
		var left: int = Build.lacks().size()
		click()
		await step(8)
		if Build.lacks().size() == left: say("!! not laid: %s at %.1f %.1f %.1f from %.1f %.1f" % [l.k, l.x, l.y, l.z, h().p.x, h().p.z])
		n += 1
	say("roof: %d pieces" % n)
	if main.hands.build: tap(KEY_B)

# ---- beasts ----

func _beast(k: String) -> Variant:
	var l: Array = Beasts.list.filter(func(b): return b.k == k and b.alive and not b.wait > 0)
	l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	return l[0] if l else null

func _boar() -> void:
	await hand("woodSword")
	var b = _beast("boar")
	if b == null:
		say("!! no boar")
		return
	await go(b.x, b.z, 6.0, 90.0)
	var hp: float = Play.S.hp
	var t0 := secs_played
	var blows := 0
	var guard := false
	while b.alive and secs_played - t0 < 60.0 and not h().down:
		look(b.x, b.z)
		var d := dist(b.x, b.z)
		if b.st == "charge" and d < 3.0 and not guard:
			button(MOUSE_BUTTON_RIGHT)
			guard = true
		elif b.st != "charge" and guard:
			button(MOUSE_BUTTON_RIGHT, false)
			guard = false
		key(KEY_W, d > 1.9 and not b.st in ["charge", "warn"])
		if d < 2.1 and b.st != "charge" and h().one.is_empty():
			click()
			blows += 1
			if blows == 3: await pic("strike")
		await step()
	button(MOUSE_BUTTON_RIGHT, false)
	key(KEY_W, false)
	want(not b.alive, "the boar is dead after %.0f s and %d blows; he lost %.0f" % [secs_played - t0, blows, hp - Play.S.hp])
	await secs(1.2)
	await _haul(b)

func _haul(b: Variant) -> void:
	await _out()
	await go(b.x, b.z, 1.2, 40.0)
	look(b.x, b.z)
	await secs(1.0)
	if not await use("Take it up"): say("!! cannot take it up: " + label())
	await idle()
	await secs(0.7)
	await pic("carry_" + b.k, {"yaw": 2.5, "pitch": 0.1, "dist": 4.0})
	var t: Dictionary = Things.tables[0]
	for i in 6:
		if dist(t.x, t.z) < 2.3 and Fight.carrying(): break
		if not Fight.carrying():
			say("   dropped it, hp %.0f" % Play.S.hp)
			await go(b.x, b.z, 1.2, 40.0)
			look(b.x, b.z)
			await use("Take it up")
			await idle()
		await go(t.x, t.z, 2.1, 60.0, func(): return Fight.carrying() == null)
	look(t.x, t.z)
	await step(4)
	if not await use("Lay it"): say("!! cannot lay it: " + label())
	await secs(0.5)
	await pic("table_" + b.k, {"pitch": 0.4, "dist": 4.0})
	if not await use("Butcher"): say("!! cannot butcher: " + label())
	await secs(3.4)
	say("butchered: " + bag())

func _roast(it: String) -> void:
	var f: Dictionary = Things.fire
	for i in 3:
		if dist(f.x, f.z) > 1.9: await go(f.x, f.z, 1.8, 30.0)
	look(f.x, f.z)
	await step(4)
	if not await use(Play.ROAST[it]):
		say("!! cannot roast %s: %s" % [it, label()])
		return
	await secs(4.0)
	await pic("roast_" + it, {"pitch": 0.35, "dist": 3.6})
	await secs(11.0)
	if not await use("Take the roast"): say("!! no roast: " + label())
	await step(8)

func _bow() -> void:
	var w: Dictionary = Things.benches[0]
	if Play.count("wood") < 8: await wood(14)
	await gather("fiber", 6, ["grass", "bush"])
	await go(w.x, w.z, 1.8, 60.0)
	for it in ["bow", "quiver", "arrow", "arrow", "shoes"]: await make(it)
	tap(KEY_TAB)
	await step(3)
	await pic("bag")
	tap(KEY_TAB)
	await step(3)
	say("%s; worn %s" % [bag(), Play.S.gear])

func _deer() -> void:
	for tries in 9:
		if Play.count("venison"): return
		await hand("bow")
		var b = _beast("deer")
		await _out()
		for i in 6:
			if dist(b.x, b.z) > 28.0: await go(b.x, b.z, 26.0, 20.0, func(): return dist(b.x, b.z) < 27.0)
		tap(KEY_C)
		key(KEY_W)
		var t := secs_played
		while dist(b.x, b.z) > 15.0 - tries % 4 * 2 and secs_played - t < 50.0:
			look(b.x, b.z)
			await step()
		key(KEY_W, false)
		say("deer %s at %.0f m" % [b.st, dist(b.x, b.z)])
		button(MOUSE_BUTTON_RIGHT)
		for i in 58:
			var c: Vector3 = main.cam.global_position
			var to := Vector3(b.x, b.y + b.K.tall * 0.62, b.z) - c
			main.view.yaw = atan2(to.x, to.z)
			main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length())
			await step()
		await pic("aim%d" % tries)
		click()
		await secs(1.2)
		button(MOUSE_BUTTON_RIGHT, false)
		say("deer %s, arrows %d" % ["lives, %.0f left, %s" % [b.hp, b.st] if b.alive else "dead", Play.S.arrows])
		if main.hands.sneak_on: tap(KEY_C)
		if not b.alive: await _haul(b)
	want(Play.count("venison") > 0, "venison in the bag")

func _sleep() -> void:
	var b: Dictionary = Things.beds[0]
	await go(0.75, 31.5, 1.2, 40.0)
	await go(0.75, 26.5, 0.8, 20.0)
	await go(b.x, b.z, 1.2, 25.0)
	look(b.x, b.z)
	await step(4)
	if not await use("Sleep"): say("!! no sleep: " + label())
	await step(6)
	await pic("lie", {"pitch": 0.7, "dist": 3.0})
	await until(func(): return UI.fading == null and Play.S.q == "boat", 12.0)
	await secs(3.0)
	await pic("morning")

func _row() -> void:
	var bo = Boat.at()
	await go(bo.x, bo.z, 2.5, 60.0)
	look(bo.x, bo.z)
	await step(4)
	await pic("boatside", {"dist": 7.0, "pitch": 0.25})
	var a = Play.what()
	if a == null or not await use(a.label) or not Play.S.aboard: say("!! cannot board: %s at %.1f" % [label(), dist(bo.x, bo.z)])
	await secs(1.0)
	key(KEY_W)
	var t := 0
	while Play.S.aboard == 1 and t < 5000:
		t += 1
		if absf(bo.v) < 1.2 and t > 400 and bo.x > 200.0 and await use("Step ashore"): break
		var to: float = atan2(150.0 - bo.x, 150.0 - bo.z) if Vector2(bo.x, bo.z).length() < 128.0 and bo.x < 90.0 else PI / 2.0
		var d := wrapf(to - bo.yaw, -PI, PI)
		key(KEY_A, d > 0.12)
		key(KEY_D, d < -0.12)
		await step()
		if t == 200: await pic("row", {"yaw": 0.9, "dist": 6.0, "pitch": 0.2})
		if t % 900 == 0: say("   the boat at %.0f, %.0f, speed %.1f" % [bo.x, bo.z, bo.v])
	key(KEY_W, false)
	key(KEY_A, false)
	key(KEY_D, false)
	say("ashore at %.0f, %.0f after %.0f s" % [h().p.x, h().p.z, t * F])
	await secs(2.0)
	if Play.S.q == "east": await go(378, 107, 6.0, 60.0, func(): return Play.S.q != "east")
	await pic("landed")

func _to_village() -> bool:
	await go(378, 107, 6.0, 90.0, func(): return Play.S.did.has("seen:brynjasmark"))
	await secs(1.0)
	await pic("village")
	return Play.S.did.has("seen:brynjasmark")
