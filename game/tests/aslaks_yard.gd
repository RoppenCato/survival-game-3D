extends Bot
## Old Aslak's yard (src/aslaks_yard.gd): he is there by day, in his own bed by night and nobody else in it; one walks from the landing to him, through the shed and his room and up to the village; the sign is on the map
## once it is seen; nobody builds there.   GODOT="--headless --fixed-fps 60" T=300 sh tools/run.sh bot=aslaks_yard most=280   (without --headless and with out=C:/folder: pictures too)

func play() -> void:
	Play.chapter_one()
	await step(5)
	want(AslaksYard.signs().is_empty() and not AslaksYard.seen(), "before he has been there no sign is on the map")
	await idle(8.0)
	Play.S.day.t = 10.0
	await secs(1.0)
	want(AslaksYard.near(h().p) == Rect2(338, 41, 21, 24).has_point(Vector2(h().p.x, h().p.z)), "near() answers")
	await _walks()
	await _his_day()
	await _ground()

func _pic(n: String) -> void:
	if DisplayServer.get_name() != "headless": await pic(n)

func _sign() -> void:
	var L: Array = UiChart.living().filter(func(o): return o.name == AslaksYard.NAME)
	want(L.size() == 1, "its sign is on the map: %s" % [L])
	UI.open("map")
	await step(30)
	await _pic("map")
	UI.shut()
	await step(5)
	await _pic("mini")

func _walks() -> void:
	await tp(360.9, 42.5, 351, 54)
	want(await go(357.6, 47.2, 1.0, 12.0), "from the landing into the yard")
	want(AslaksYard.seen(), "he has seen the place")
	await _sign()
	var a := AslaksYard.at()
	want(await go(a.x - 0.1, a.y - 1.5, 0.4, 15.0), "to the table: %.1f m from where Aslak deals" % dist(a.x, a.y))
	var q: Folk.Soul = Folk.by_name(AslaksYard.HIS)
	want(q != null and await until(func(): return q.v.on, 10.0), "he is found by name")
	Folk._stand_at(q, AslaksYard._day[0])
	await step(20)
	look(a.x, a.y)
	await step(10)
	want(label() == "Talk", "over the table he can be spoken to: %s" % label())
	await _pic("table")
	want(await go(350.6, 57.6, 0.8, 10.0), "in under the shed's roof")
	want(await go(345.6, 57.5, 0.8, 10.0), "through the door to his room")
	await _pic("room")
	want(await go(346.0, 61.2, 0.8, 10.0) and await go(346.0, 64.2, 0.8, 10.0), "and out behind")
	want(await go(359.7, 58.8, 1.2, 25.0) and await go(371.2, 73.6, 1.5, 20.0), "round the house and up the path to the village's")
	want(await go(378, 104, 4.0, 40.0), "to its fire")

func _his_day() -> void:
	var q: Folk.Soul = Folk.by_name(AslaksYard.HIS)
	await tp(357.6, 47.2, 351, 54)
	for t: float in [10.0, 14.0, 17.0]:
		Play.S.day.t = t
		q.t = 0.0
		var seen := {}
		var away := 0
		for i in 160:                      # eighty seconds: he goes from one thing to the next
			await secs(0.5)
			Play.S.day.t = t
			if q.st == "stay" and q.spot: seen[AslaksYard._day.find(q.spot)] = seen.get(AslaksYard._day.find(q.spot), 0) + 1
			if not AslaksYard.near(Vector3(q.x, 0, q.z)): away += 1
		want(away == 0 and seen.size() > 0, "at %d he is at his yard, half seconds at each of its places (-1: talking with somebody who came by): %s, away %d" % [t, seen, away])
	Play.S.day.t = 11.0
	Play.S.day.n = 5
	Play.S.day.t = 19.5
	q.t = 0.0
	want(await until(func(): return q.st == "stay" and q.spot == AslaksYard._by_the_fire, 60.0), "every other evening he sits by the tar (%.1f, %.1f)" % [q.x, q.z])
	await secs(1.0)
	await _pic("evening")
	Play.S.day.n = 6
	q.t = 0.0
	want(await until(func(): return q.st == "stay" and q.spot in q.v.fire, 120.0), "and the other by the village's fire (%.1f, %.1f)" % [q.x, q.z])
	Play.S.day.t = 1.0
	for w in q.v.who: w.t = 0.0
	want(await until(func(): return q.st == "stay" and q.spot == q.bed, 150.0), "at one he is in his bed (%.1f, %.1f), %s" % [q.x, q.z, q.st])
	want(q.bed != null and q.home != null and q.home.get("name") == AslaksYard.NAME and AslaksYard.near(Vector3(q.x, 0, q.z)), "and the bed is his own")
	await secs(20.0)
	for w in q.v.who:
		if w == q: continue
		if AslaksYard.near(Vector3(w.x, 0, w.z)): want(false, "%s is in his yard at night" % w.n)
		if w.bed == null: say("%s has no bed" % w.n)
	Play.S.day.t = 11.0
	var a: Dictionary = Ch1.altar()                      # the rite calls him as it calls all of them (rite.gd, PEOPLE)
	want(Rite.PEOPLE.has(AslaksYard.HIS), "he has his place in the rite")
	Folk.put(AslaksYard.HIS, a.x - 4.3, a.z + 2.4)
	await secs(3.0)
	want(Vector2(q.x - a.x, q.z - a.z).length() < 6.0, "called to the altar he stands there (%.1f, %.1f)" % [q.x, q.z])
	Folk.release(0)
	q.t = 0.0
	want(await until(func(): return AslaksYard.near(Vector3(q.x, 0, q.z)), 120.0), "and goes home to his yard when it is over (%.1f, %.1f)" % [q.x, q.z])

func _ground() -> void:
	var free := []
	for r: Rect2 in [Rect2(341, 56, 14, 7), Rect2(347, 46, 9, 10)]:
		for x in range(int(r.position.x), int(r.end.x), 2): for z in range(int(r.position.y), int(r.end.y), 2):
			if Ch1.theirs(x, z) == "": free.append(Vector2(x, z))
	want(free.is_empty(), "nobody builds in the yard: free are %s" % [free])
