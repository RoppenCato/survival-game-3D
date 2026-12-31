extends "res://tests/tries_look.gd"
## Neil's cottage (tries_plans.gd, 10) with the decorations laid by looking at their places: as he would do it in ten minutes, and with far too many of them, to see that it still looks good.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=dressed_look with=ten,many out=C:/folder most=100 [clock=19.6] [see=yard,gate,west,far,in] [why=1]

const TEN := [
	["boxA", 0, Vector3(-1, 0, 5.5), Vector3(-1, 0.8, 2)], ["lampW", 0, Vector3(1.6, 0, 5), Vector3(2.2, 1.75, 2)], ["tubA", 0, Vector3(1.6, 0, 5.4), Vector3(2.15, -0.2, 2.75)],
	["hops", 0, Vector3(-7.5, 0, 1.4), Vector3(-4, 1.2, 1)], ["stackA", 0, Vector3(-7, 0, -1), Vector3(-4, 0.5, -1)], ["wreath", 0, Vector3(-8, 0, 0.3), Vector3(-4, 3.5, 0)],
	["kale", 0, Vector3(-1.6, 0, 5.6), Vector3(-4.3, -0.2, 4.9), 0.0], ["herbs", 0, Vector3(-1.6, 0, 6.8), Vector3(-4.3, -0.2, 6.3), 0.0], ["plot", 0, Vector3(-1.6, 0, 8.2), Vector3(-4.3, -0.2, 7.9), 0.0],
	["whites", 0, Vector3(1, 0, 8.0), Vector3(-0.1, -0.2, 6.6), H], ["whites", 0, Vector3(1, 0, 8.0), Vector3(2.1, -0.2, 6.6), H],
	["rose", 0, Vector3(3.8, 0, 6.0), Vector3(3.9, -0.2, 8.3)], ["patch", 0, Vector3(-1.4, 0, 5.4), Vector3(-1.6, -0.2, 8.2)], ["skeps", 0, Vector3(7.4, 0, 5.2), Vector3(6.8, -0.2, 8.2), PI], ["wash", 0, Vector3(-6, 0, 3.6), Vector3(-8.4, -0.2, 1.6), 1.1],
	["dishA", 0, Vector3(4.4, 0, 7.6), Vector3(5.6, 0.6, 6.0)],
	# within
	["weave", 0, Vector3(2.6, 0, 0.8), Vector3(3.0, 1.9, -2)], ["benchW", 0, Vector3(-2, 0, 0.6), Vector3(-3, 0.3, -2)], ["onions", 0, Vector3(0.6, 0, 1.0), Vector3(2, 2.7, 0.7)], ["mat", 0, Vector3(1, 0, -0.6), Vector3(1, 0, 1.0)], ["lampT", 0, Vector3(-1.6, 0, 1.2), Vector3(-2.6, 0.75, 1.55)]]

const MORE := [
	["frame", 0, Vector3(1, 0, 5), Vector3(1, 1.4, 2)], ["hood", 0, Vector3(-1, 0, 5), Vector3(-1, 1.9, 2)], ["tubB", 0, Vector3(0.6, 0, 5.4), Vector3(0.05, -0.2, 2.9)], ["rackW", 0, Vector3(3, 0, 5.4), Vector3(3.0, 1.1, 2)],
	["hung", 1, Vector3(-3, 0, 5.4), Vector3(-3.0, 2.4, 2)], ["hung", 3, Vector3(3.4, 0, 5.4), Vector3(3.4, 2.4, 2)], ["hung", 0, Vector3(-3.6, 0, 5.4), Vector3(-3.6, 1.0, 2)], ["hung", 0, Vector3(-2.4, 0, 5.4), Vector3(-2.4, 1.0, 2)],
	["prop", 0, Vector3(-7, 0, 2.6), Vector3(-4, 1.4, 2)], ["prop", 2, Vector3(-7, 0, -2.6), Vector3(-4, 1.4, -2)], ["prop", 0, Vector3(4.4, 0, 6), Vector3(4, 1.4, 2)],
	["hung", 0, Vector3(-9, 0, 0.7), Vector3(-4, 3.5, 0.6)], ["hung", 0, Vector3(-8, 0, -0.7), Vector3(-4, 3.4, -0.7)], ["bannerA", 0, Vector3(-7.4, 0, -1), Vector3(-4, 1.9, -1)], ["hung", 1, Vector3(-9, 0, 0), Vector3(-4, 4.2, 0)],
	["poleA", 0, Vector3(1, 0, 13), Vector3(-0.6, -0.2, 10.0), 0.0], ["poleB", 0, Vector3(1, 0, 13), Vector3(2.8, -0.2, 10.0), 0.0], ["postH", 0, Vector3(1, 0, 14), Vector3(-0.3, -0.2, 11.4), 0.0], ["postH", 0, Vector3(1, 0, 14), Vector3(2.6, -0.2, 11.4), 0.0],
	["prowP", 0, Vector3(6, 0, 13), Vector3(5.4, -0.2, 10.2), 0.0], ["runeS", 0, Vector3(-3, 0, 13), Vector3(-3.4, -0.2, 10.2), 0.0], ["runeS", 0, Vector3(-5, 0, 13), Vector3(-5.2, -0.2, 10.4), 0.3],
	["dryF", 0, Vector3(-8, 0, 8), Vector3(-9.6, -0.2, 6.0), 0.8], ["dryH", 0, Vector3(-7, 0, 9), Vector3(-8.4, -0.2, 8.4), 0.6], ["wash", 0, Vector3(9.6, 0, 6), Vector3(10.6, -0.2, 4.0), 0.0], ["dryF", 0, Vector3(9.6, 0, 9), Vector3(10.6, -0.2, 6.8), 0.0],
	["casks", 0, Vector3(3.2, 0, 5), Vector3(4.6, -0.2, 3.4), 0.0], ["sacks", 0, Vector3(-3, 0, 5.0), Vector3(-5.0, -0.2, 2.9), 0.0], ["tools", 0, Vector3(-6.4, 0, 2.6), Vector3(-4.6, -0.2, 2.0)], ["stackB", 0, Vector3(-7, 0, -3), Vector3(-4, 0.5, -3)],
	["tubA", 0, Vector3(0.6, 0, 11), Vector3(-0.35, -0.2, 8.6)], ["tubA", 0, Vector3(1.4, 0, 11), Vector3(2.4, -0.2, 9.4)], ["tubB", 0, Vector3(-1, 0, 6.6), Vector3(-1.2, -0.2, 3.4)], ["bedA", 0, Vector3(3.4, 0, 6.6), Vector3(3.4, -0.2, 4.4), 0.0],
	["bedA", 0, Vector3(-1.4, 0, 7.0), Vector3(-1.4, -0.2, 5.4), H], ["juniper", 0, Vector3(6, 0, 6), Vector3(7.3, -0.2, 3.6)], ["juniper", 0, Vector3(-4, 0, 10), Vector3(-6.8, -0.2, 9.8)], ["rose", 0, Vector3(6, 0, 11.4), Vector3(7.4, -0.2, 9.8)],
	["rose", 0, Vector3(-3.4, 0, 11.4), Vector3(-1.8, -0.2, 9.8)], ["patch", 0, Vector3(3.6, 0, 11.4), Vector3(4.2, -0.2, 9.8)], ["patch", 0, Vector3(4, 0, 5), Vector3(3.4, -0.2, 6.2)], ["lampP", 0, Vector3(-1, 0, 13), Vector3(-1.6, -0.2, 11.0)], ["lampP", 0, Vector3(3, 0, 13), Vector3(4.0, -0.2, 11.2)],
	["skeps", 0, Vector3(4, 0, 12), Vector3(7.6, -0.2, 11.4), 0.0], ["whites", 0, Vector3(1, 0, 12), Vector3(0.1, -0.2, 10.2), H], ["whites", 0, Vector3(1, 0, 12), Vector3(1.9, -0.2, 10.2), H], ["whites", 0, Vector3(1, 0, 14), Vector3(0.2, -0.2, 12.2), H], ["whites", 0, Vector3(1, 0, 14), Vector3(2.0, -0.2, 12.2), H],
	["lampT", 0, Vector3(4.4, 0, 6.4), Vector3(5.6, 0.6, 6.8)], ["lampW", 0, Vector3(-2, 0, 5), Vector3(-2.2, 1.9, 2)],
	# within
	["clothC", 0, Vector3(-1.4, 0, 0), Vector3(-3.6, 1.5, -2)], ["shelfP", 0, Vector3(-1.4, 0, 0.4), Vector3(-2.4, 1.6, -2)], ["herbsO", 0, Vector3(0.2, 0, 0), Vector3(2, 2.7, -0.4)], ["rug", 0, Vector3(1.4, 0, -1.2), Vector3(2.4, 0, 0.6)], ["shelfB", 0, Vector3(-1.4, 0, 0.6), Vector3(-3.4, 1.75, 2)]]

const EYES := {"yard": [Vector3(-6.6, 2.7, 12.8), Vector3(0.3, 0.8, 3.0)], "gate": [Vector3(3.4, 1.8, 11.6), Vector3(-0.4, 1.35, 2)], "west": [Vector3(-10.6, 1.9, 7.4), Vector3(-1.6, 1.5, 1.4)], "far": [Vector3(-6.0, 3.0, 17.0), Vector3(0.8, 1.2, 4.0)],
	"in": [Vector3(3.6, 101.65, 0.9), Vector3(-2.8, 1.0, -0.6)]}

func play() -> void:
	main.building(false)
	main.hud.visible = false
	var plan: Variant = load("res://tests/decor_plan.gd").new(self)
	for with: String in str(main.args.get("with", "ten,many")).split(","):
		build("cottage")
		await tp(O.x + 20.0, O.z + 30.0, O.x, O.z)
		stand_all()
		for p in Build.parts.duplicate():      # what grows stands where Neil laid empty beds
			if p.k == "beam" and p.at.x < O.x - 2.0 and p.at.z > O.z + 4.0: Build.take(p)
		await step(4)
		var n := 0
		for q: Array in TEN + (MORE if with == "many" else []): n += int(plan.lay(q) != null)
		for p in Build.parts: p.pop = 1.0
		say("%s: %d decorations of %d laid; %d pieces in all, %d not laid" % [with, n, (TEN + (MORE if with == "many" else [])).size(), Build.parts.size(), lost])
		if main.args.has("clock"): Yard.hour = float(main.args.clock)
		await secs(4.0)
		for e: String in str(main.args.get("see", "yard,gate,west,far,in")).split(","):
			var back := ((EYES[e][0] - EYES[e][1]) as Vector3) * Vector3(1, 0, 1)
			var q: Vector3 = Vector3(O.x + EYES[e][0].x, 0, O.z + EYES[e][0].z) + back.normalized() * 30.0
			q.y = Land.height(q.x, q.z)
			h().place(q, 0.0)
			RenderingServer.global_shader_parameter_set("uHero", q + Vector3(0, 80, 0))
			await shot("%s_%s" % [with, e], EYES[e][0], EYES[e][1])
