extends Bot
## What lives in the north, looked at one by one:   W=2560 H=1080 T=120 sh tools/run.sh water=north bot=north_beasts most=110 out=C:/folder [only=deer,birds,hare,seals,wolves]

func play() -> void:
	var only := Array((main.args.get("only", "deer,birds,hare,seals,wolves") as String).split(","))
	Play.S.did["seen:kaldey"] = true
	await until(func(): return not h().one.get("root", false), 12.0)
	Weather.set_kind("clear")
	Play.S.day.t = 13.0
	var L: Array = Beasts.list.filter(func(b): return b.k == "deer")
	want(L.size() >= 10, "%d reindeer on Kaldey" % L.size())
	if "deer" in only and L:
		L.sort_custom(func(a, b): return Rime.deep(a.p.x, a.p.z) > Rime.deep(b.p.x, b.p.z))
		var b: Foe = L[0]
		await tp(b.p.x - 9.0, b.p.z + 6.0, b.p.x, b.p.z)
		await secs(2.0)
		look(b.p.x, b.p.z)
		await secs(0.4)
		say("he is called %s, at %.0f, %.0f" % [b.K.n, b.p.x, b.p.z])
		await pic("deer", {"dist": 3.0, "pitch": 0.08})
		for i in 3:      # and three more of them close by, each from its side
			var q: Foe = L[1 + i * 4]
			var side := Vector3(cos(q.yaw), 0, -sin(q.yaw)) * 3.6
			await tp(q.p.x + side.x, q.p.z + side.z, q.p.x, q.p.z)
			await secs(0.7)
			look(q.p.x, q.p.z)
			await secs(0.2)
			say("%s: %s, %s, %.2f as large, antlers %s" % [i, q.K.n, q.st, q.size, q.fig.parts.keys()])
			await pic("deer%d" % i, {"dist": 3.4, "pitch": 0.10})
	await tp(236.0, -62.0, 262.0, -120.0)
	await secs(2.0)
	if "birds" in only:
		for k: String in ["ptarmigan", "raven"]:
			Wild.flocks.clear()
			var at: Vector3 = h().p + Vector3(sin(main.view.yaw), 0, cos(main.view.yaw)) * 6.5
			var F := Wild.flock(k, at.x, at.z)
			F.K = F.K.merged({"far": 1.0}, true)      # they let him look
			await secs(9.0)
			say("%s: %s %d" % [k, F.st, F.L.size()])
			look(at.x, at.z)
			await secs(0.3)
			await pic(k, {"dist": 2.4, "pitch": 0.16})
	if "hare" in only:
		var at: Vector3 = h().p + Vector3(sin(main.view.yaw), 0, cos(main.view.yaw)) * 17.0
		Wild.hare(at.x, at.z)
		await secs(1.0)
		await pic("hare", {"dist": 2.4, "pitch": 0.10})
	if "seals" in only:
		say("skerries: %s" % [Skerry.list.map(func(s): return [s.x, s.z, s.spots.size()])])
		await tp(-330.0, 545.0, -330.0, 568.0)
		await secs(3.0)
		say("seals there: %s" % [Skerry.list.map(func(s): return s.seals.size())])
		await pic("seals", {"dist": 3.0, "pitch": 0.05})
	if "wolves" in only:
		Play.S.day.t = 23.0
		await tp(196.0, -104.0, 240.0, -100.0)
		var P := Ch1.pack(h().p.x, h().p.z, 3)
		want(P.size() == 3, "three wolves out on Rimfonn")
		await secs(5.0)
		if P: look(P[0].p.x, P[0].p.z)
		await secs(0.3)
		await pic("wolves", {"dist": 4.0, "pitch": 0.10})
