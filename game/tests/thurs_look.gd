extends Bot
## The hill of Rimfonn by day and by night, and whether his round goes over open snow he can walk:   T=170 sh tools/run.sh water=north bot=thurs_look most=160 out=C:/folder
func play() -> void:
	var w: Array = Waters.it.thurs
	var steep := 0.0
	var tree := 1e9
	for i in w.size() - 1:
		for k in 24:
			var a := lerpf(w[i][0], w[i + 1][0], k / 24.0)
			var b := lerpf(w[i][1], w[i + 1][1], k / 24.0)
			steep = maxf(steep, absf(Land.height(a + 2.0, b) - Land.height(a - 2.0, b)) / 4.0)
			steep = maxf(steep, absf(Land.height(a, b + 2.0) - Land.height(a, b - 2.0)) / 4.0)
			for q: Array in Things.solids: if q[4] < -50.0 and q[2] > 0.15 and q.size() > 5: tree = minf(tree, Vector2(q[0] - a, q[1] - b).length())
	want(steep < 0.55, "his round is no steeper than %.2f" % steep)
	want(tree > 6.0, "nothing stands nearer his round than %.1f m" % tree)
	Play.S.day.t = 12.0
	await tp(w[0][0] - 26.0, w[0][1] + 8.0, w[0][0], w[0][1])
	await secs(2.0)
	var L := Beasts.list.filter(func(b): return b.k == "thurs")
	if not want(L.size() == 1, "one thurs is there"): return
	var t: TrollThurs = L[0]
	want(t.st == "hill", "by day he is a hill: " + t.st)
	want(not Play.S.did.has("seen:thurs"), "and nobody has seen him")
	await pic("hill_day", {"dist": 7.0, "pitch": 0.08})
	Play.S.day.t = 22.5
	await tp(w[0][0] - 34.0, w[0][1] + 10.0, w[0][0], w[0][1])
	want(await until(func(): return t.st != "hill", 25.0), "at night he gets up")
	await secs(1.5)
	look(t.p.x, t.p.z)
	await pic("thurs_up", {"dist": 7.0, "pitch": -0.02})
	var at := Vector2(t.p.x, t.p.z)
	await secs(16.0)
	look(t.p.x, t.p.z)
	await secs(0.3)
	await pic("thurs_goes", {"dist": 7.0, "pitch": 0.0})
	want(at.distance_to(Vector2(t.p.x, t.p.z)) > 8.0, "and goes his round: %.0f m, %s" % [at.distance_to(Vector2(t.p.x, t.p.z)), t.st])
	want(Play.S.did.has("seen:thurs"), "now he has been seen")
	want(Play.S.hp > 99.0, "whoever keeps off is let be (%.0f, he at %s, the thurs at %s, %s)" % [Play.S.hp, h().p, t.p, t.st])
