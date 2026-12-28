extends "res://tests/play1.gd"
## The eye when he talks with somebody: before, a moment into it, settled, with the mouse turned, and after.   W=3440 H=1440 bot=talk_eye out=C:/folder [only=name]

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	await _hour(9.5)
	var L := ["Old Aslak", "Hallveig", "Gorm", "Dagny", "Ketil", "Eyvind"]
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
		var h: Hero = main.hero
		var f := h.fig
		say("HERO p %s drawn %.2f land %.2f hips %.2f feet %s %s one %s clip %s down %s F %s ground %s speed %.2f calm %s" % [h.p, h.drawn, Land.height(h.p.x, h.p.z), f.bone("Hips").origin.y, f.bone("LeftFoot").origin - h.p, f.bone("RightFoot").origin - h.p, h.one.get("name"), h.clip, h.down, h.fixed, h.ground, h.speed, h.body.calm])
		say("     talk %s st %s" % [q.talk, q.st])
		var was: float = main.view.yaw
		for i in 20:
			main.view.look(Vector2(12, 0))
			await step()
		await pic(id + "_3")
		say("%s: turned %.2f, %.2f of it by the mouse, %.1f m off, the side %.0f" % [n, main.view.turn, main.view.yaw - was, main.view.got, main.view._side])
		Play.hush()
		await secs(1.6)
		await pic(id + "_4")
