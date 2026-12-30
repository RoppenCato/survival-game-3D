extends RaidBot
## His fellows (src/fellow.gd): they follow, fight, break a door, carry, lie and are helped up; and he who falls with fellows standing wakes at the ship.  sh tools/run.sh ground=raid place=skarvik crew=5 by=sea bot=raid_crew
func far() -> float:
	var m := 0.0
	for f: Fellow in Fellow.standing(): m = maxf(m, Vector2(f.b.p.x - h().p.x, f.b.p.z - h().p.z).length())
	return m

func play() -> void:
	if main.args.has("bars"): UI.choices.bars = main.args.bars
	want(Fellow.crew.size() == 5 and Hird.along().size() == 0, "five came along: " + str(Fellow.crew.map(func(f: Fellow) -> String: return f.name_)))
	await secs(1.0)
	await pic("crew_ship", {"yaw": 0.5, "dist": 8.0})
	# they go with him
	await go(g.x - 14.0, g.y + 48.0, 1.0)
	await secs(2.0)
	want(far() < 9.0, "they come along: %.1f m" % far())
	await pic("crew_goes", {"dist": 7.0})
	var in_way := Fellow.crew.filter(func(f: Fellow) -> bool:
		var e := Vector2(f.b.p.x - h().p.x, f.b.p.z - h().p.z)
		return e.dot(Vector2(sin(main.view.yaw), cos(main.view.yaw))) < -0.6 and absf(e.dot(Vector2(cos(main.view.yaw), -sin(main.view.yaw)))) < 0.6 and f.b.v < 0.6)
	want(in_way.is_empty(), "nobody stands between him and the eye: %s" % str(in_way.map(func(f: Fellow) -> Array: return [f.name_, f.here() - Vector2(h().p.x, h().p.z), f.goal - f.here(), f.b.v, f.foe])))
	# hold
	Fellow.tell("hold")
	await go(g.x - 14.0, g.y + 57.0, 1.0)
	await secs(3.0)
	want(Fellow.crew.all(func(f: Fellow) -> bool: return f.here().distance_to(Vector2(g.x - 14.0, g.y + 48.0)) < 8.0), "told to hold they stay")
	# at them
	Fellow.tell("charge")
	var t := 0.0
	while t < 60.0 and Raid.fighters().size() > 0:
		await step(4)
		t += F * 4
		if absf(t - 9.0) < 0.05: await pic("crew_fights", {"dist": 9.0, "yaw": 0.0, "pitch": 0.45})
	var down := Fellow.crew.filter(func(f: Fellow) -> bool: return f.mood == "down").size()
	say("three men and one with a cudgel down in %.0f s; of the five %d lie" % [t, down])
	want(Raid.fighters().is_empty(), "five are enough for the three of Skarvik")
	want(Raid.men.filter(func(m: RaidMen) -> bool: return m is RaidFolk and m.temper != "fork").size() == 2, "and nobody harmed the two who do not fight")
	say("the others: " + str(Raid.men.map(func(m: RaidMen) -> Array: return [m.mood, m.temper if m is RaidFolk else "", m.here() - g])))
	await secs(9.0)
	want(Fellow.standing().size() == 5, "who lay is up again when it is over")
	# the door of the storehouse
	Fellow.tell("with")
	tp(g.x + 18.0, g.y - 12.0, g.x + 20.0, g.y - 21.0)
	await secs(6.0)
	await pic("crew_with", {"dist": 8.0})
	Fellow.tell("door")
	want(Fellow.order.k == "door", "there is a door to break")
	var d: Dictionary = Fellow.order.b
	t = 0.0
	while t < 40.0 and not d.off:
		await step(4)
		t += F * 4
		if absf(t - 12.0) < 0.05:
			var side := WaysIn.by(d, 5.5, 4.0)
			main.hero.place(Vector3(side.x, d.y, side.y), atan2(d.x - side.x, d.z - side.y))
			main.view.yaw = h().yaw
			await pic("crew_ram", {"dist": 5.0, "yaw": 0.0, "pitch": 0.3})
	want(d.off, "they broke it in %.0f s" % t)
	if not d.off: say("the door at %s kind %s hp %.1f room %s; they: %s" % [Vector2(d.x, d.z) - g, d.kind, d.hp, d.room != null, str(Fellow.crew.map(func(f: Fellow) -> Array: return [f.name_, f.here() - Vector2(d.x, d.z), f.b.st, f.foe, f.b.v, f.stuck_n]))])
	# all of it to the ship
	Fellow.tell("carry")
	t = 0.0
	while t < 120.0 and RaidLoot.great.any(func(q: Dictionary) -> bool: return not q.stowed):
		await step(4)
		t += F * 4
		if absf(t - 14.0) < 0.05: await pic("crew_carries", {"dist": 10.0, "yaw": 0.0, "pitch": 0.4})
	want(RaidLoot.great.all(func(q: Dictionary) -> bool: return q.stowed), "three great things aboard in %.0f s" % t)
	say("home so far %d of %d" % [RaidLoot.home(), RaidLoot.wealth()])
	# one lies, and he helps him up
	var f: Fellow = Fellow.crew[1]
	var v := Raid.man("axeman", g.x + 40.0, g.y - 20.0, {})      # somebody is still about, or they would all rise by themselves
	v.mood = "roused"
	if not f.b.alive: return
	f.b.hurt(999.0, f.b.p + Vector3(1, 0, 0), 1.0)
	await secs(2.0)
	want(f.mood == "down" and f.b.st == "dead", "one lies")
	Fellow.tell("hold")
	tp(f.b.p.x + 0.9, f.b.p.z, f.b.p.x, f.b.p.z)
	await secs(0.3)
	if f.mood == "down": await use("Help him up")
	await secs(1.5)
	want(f.mood == "well" and f.b.alive and f.b.hp < f.b.most * 0.6, "and is on his feet again, sore: %.0f" % f.b.hp)
	Beasts.gone(v.b)
	# the word that needs three shields
	await secs(5.0)
	Fellow.tell("with")
	tp(g.x - 14.0, g.y + 40.0, g.x - 14.0, g.y + 10.0)
	await secs(4.0)
	want(Fellow.words().has("wall"), "with three shields there is one word more")
	await secs(8.0)
	Fellow.tell("wall")
	await until(func() -> bool: return FellowWall.state == "stands", 8.0)
	await secs(1.0)
	var off := func() -> float: return FellowWall.men.map(func(q: Fellow) -> float: return q.here().distance_to(FellowWall.place(q))).max()
	want(FellowWall.state == "stands" and FellowWall.men.size() >= 3 and off.call() < 0.5, "%d of them stand shoulder to shoulder: %.2f m off at the most" % [FellowWall.men.size(), off.call()])
	for q: Fellow in FellowWall.men: say("   %s turned %.2f from it, up %.2f, %s, one %s, foe %s, side %.2f v %.2f, body %.2f" % [q.name_, angle_difference(FellowWall.yaw, q.b.yaw), q.b.up, q.b.st, q.b.one.get("n", ""), q.foe != null, q.b.side, q.b.v, angle_difference(FellowWall.yaw, q.b.fig.global_rotation.y)])
	want(FellowWall.men.all(func(q: Fellow) -> bool: return absf(angle_difference(FellowWall.yaw, q.b.yaw)) < 0.4 and q.b.up > 0.0), "all look the same way, their shields up")
	await pic("crew_wall", {"dist": 6.0, "yaw": 2.6, "pitch": 0.2})
	await pic("crew_wall_back", {"dist": 6.0})
	var hp: float = Play.S.hp
	var a := Raid.man("archer", g.x - 14.0, g.y + 22.0, {})
	a.rouse_him(true)
	var v2 := Raid.man("axeman", g.x - 13.0, g.y + 27.0, {})
	v2.rouse_him(true)
	await secs(9.0)
	want(Play.S.hp >= hp - 11.0, "arrows and an axe do not come to him behind it (one that is shot past its end may): %.0f of %.0f" % [Play.S.hp, hp])
	await pic("crew_wall_fight", {"dist": 6.0, "yaw": 0.6, "pitch": 0.3})
	for q: RaidMen in [a, v2]: if is_instance_valid(q.b): Beasts.gone(q.b)
	hands_walk(true)
	key(KEY_W, true)
	for i in 8:
		await secs(0.5)
		if main.args.has("follow"): say("   he %.1f, %.1f at %.1f; %s" % [h().p.x - g.x, h().p.z - g.y, h().speed, FellowWall.men.map(func(q: Fellow) -> String: return "%s at %.1f, %.1f, to %.1f, %.1f, %.1f m/s, side %.1f, gave %s, %s" % [q.name_, q.here().x - g.x, q.here().y - g.y, FellowWall.place(q).x - g.x, FellowWall.place(q).y - g.y, q.b.v, q.b.side, q._gave, q.mood])])
	key(KEY_W, false)
	hands_walk(false)
	want(FellowWall.state != "" and off.call() < 0.9, "it goes with him: %s, %.2f m off" % [FellowWall.state, off.call() if FellowWall.men.size() else 9.0])
	key(KEY_SHIFT, true)
	key(KEY_W, true)
	await secs(2.0)
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	want(FellowWall.state == "" and Fellow.order.k == "with", "and opens when he runs")
	# he falls, and wakes at the ship
	RaidLoot.got = {"silver": 5}
	Play.give("silver", 5)
	var had := Play.count("silver")
	tp(g.x, g.y + 8.0, g.x, g.y + 3.0)
	Play.die()
	await secs(8.0)
	want(not h().down and h().p.distance_to(RaidLoot.ship.at) < 6.0, "his fellows brought him to the ship")
	want(Play.count("silver") == had - 5 and RaidLoot.got.is_empty(), "what he had on him from here is gone: %d of %d" % [Play.count("silver"), had])
	Raid.away()
	want(Raid.last.how == "away" and Raid.last.lost.is_empty(), "and home, all of them: %s" % Raid.last)

func hands_walk(on: bool) -> void: main.hands.walk_on = on
