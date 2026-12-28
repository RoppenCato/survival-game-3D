extends "res://tests/play1.gd"
## The eye when he talks with somebody: before, a moment into it, settled, with the mouse turned, and after.   W=3440 H=1440 bot=talk_eye out=C:/folder [only=name or inside]

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	await _hour(9.5)
	var L := ["Old Aslak", "Hallveig", "Gorm", "Dagny", "Ketil", "Eyvind"]
	if str(main.args.get("only", "")) == "inside":   # whoever is at home and up
		await tp(378, 122, 378, 107)
		for i in 30:         # till two of them are in
			await secs(3.0)
			L = Folk.list.filter(func(q): return int(q.v.p.i) == 0 and q.st == "stay" and q.spot != null and q.spot.bed == null and Houses.roof_over(q.x, q.z) < INF).map(func(q): return q.n)
			if L.size() > 1: break
		say("under a roof: %s, of %s" % [L, Folk.list.filter(func(q): return int(q.v.p.i) == 0).map(func(q): return "%s %s %.0f %.0f" % [q.n, q.st, q.x, q.z])])
		main.args.erase("only")
	for n: String in L:
		if main.args.has("only") and not n.to_lower().contains(str(main.args.only)): continue
		var q = await _to(n)
		if q == null: continue
		main.view.pitch = 0.16
		await secs(1.0)
		var id: String = n.replace(" ", "")
		await pic(id + "_0")
		Play.converse(n, ["A line said.", "Another."], Callable(), q)
		await secs(0.35)
		await pic(id + "_1")
		await secs(1.6)
		await pic(id + "_2")
		var was: float = main.view.yaw
		for i in 20:
			main.view.look(Vector2(12, 0))
			await step()
		await pic(id + "_3")
		say("%s: turned %.2f, %.2f of it by the mouse, %.1f m off, the side %.0f" % [n, main.view.turn, main.view.yaw - was, main.view.got, main.view._side])
		Play.hush()
		await secs(1.6)
		await pic(id + "_4")
