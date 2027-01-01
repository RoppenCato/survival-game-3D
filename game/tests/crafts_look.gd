extends Bot
## The craftsmen at work, looked at: LIGHT=1 W=3440 H=1440 GODOT="--fixed-fps 60" sh tools/run.sh chapter=2 bot=crafts_look most=100 out=C:/folder [clock=10] [step=3]      step: how many of his quests the butcher has behind him

func lay(k: String, x: float, z: float, a := 0.0) -> void:
	Build.place(k, x, Land.height(x, z), z, a)

func play() -> void:
	var s := HirdHome.stone()
	Weather.set_kind("clear")
	Play.S.season = "summer"
	Play.S.day.t = float(main.args.get("clock", "14.2"))
	await tp(s.x + 3.0, s.y + 3.0, s.x, s.y)
	await secs(1.5)
	Ch1.c().butcher = 2
	Play.did("talk:butcher:meet")
	var c := s      # the most level place near the stone, clear of trees
	var best := 1e9
	for i in 300:
		var q := s + Vector2.from_angle(i * 2.4) * (8.0 + 16.0 * sqrt(i / 300.0))
		var bad := 0.0
		for x in range(-6, 10, 2): for z in range(-3, 9, 2):
			bad += absf(Land.height(q.x + x, q.y + z) - Land.height(q.x, q.y)) + (4.0 if Things.near(q.x + x, q.y + z).any(func(t: Array) -> bool: return Vector2(t[0], t[1]).distance_to(q + Vector2(x, z)) < 2.5) else 0.0)
			if Land.height(q.x + x, q.y + z) < 0.9: bad += 20.0
		if bad < best:
			best = bad
			c = q
	for p in Build.parts.duplicate(): if p.k != "claim3" and Vector2(p.x - c.x, p.z - c.y).length() < 9.0: Build.take(p)
	var n := int(main.args.get("step", "9"))
	for i in Crafts.STEPS.butcher.size(): if i < n: Play.S.quests["craft.butcher." + Crafts.STEPS.butcher[i].id] = {"s": "done", "shown": []}
	if n < Crafts.STEPS.butcher.size(): Play.S.quests["craft.butcher." + Crafts.STEPS.butcher[n].id] = {"s": "open", "shown": [], "at": 0}
	Play.S.quests["craft.smith.stone"] = {"s": "done", "shown": []}
	Play.S.quests["craft.smith.edges"] = {"s": "open", "shown": [], "at": 0}
	lay("butch", c.x, c.y)
	lay("chest", c.x - 2.2, c.y, 0.2)
	lay("hookB", c.x + 3.4, c.y - 0.6, -0.15)
	lay("smokeH", c.x - 4.6, c.y - 1.6, 0.5)
	lay("grindS", c.x + 6.8, c.y + 1.5, -0.6)
	lay("chest", c.x + 8.4, c.y + 0.6, -0.4)
	Crafts.work("butcher").clear()
	for k: String in ["boar", "deer", "wolf", "boar", "deer"]: Crafts.work("butcher").append({"beast": k, "gives": {}, "from": Crafts.clock(), "to": Crafts.clock() + 24.0})
	Crafts.work("butcher").append({"it": "smokedHam", "n": 4, "hone": 0, "from": Crafts.clock(), "to": Crafts.clock() + 24.0})
	HirdHome._company()
	CraftsYard.look()
	await secs(2.0)
	await tp(c.x + 0.5, c.y + 7.5, c.x + 0.5, c.y)
	var at := {}
	for i in 60:
		await secs(0.5)
		var l: HomeLife = HirdHome.lives.butcher
		at[l.e.act] = int(at.get(l.e.act, 0)) + 1
		if i > 12 and l.e.act == "h_carve" and l.st == "stay": break
	say("he was at: %s" % [at])
	await secs(1.0)
	await pic("yard")
	var b := main.butcher as Butcher
	await tp(b.x + sin(b.yaw) * 3.0 + 1.5, b.z + cos(b.yaw) * 3.0, b.x, b.z)
	await secs(0.5)
	await pic("near")
