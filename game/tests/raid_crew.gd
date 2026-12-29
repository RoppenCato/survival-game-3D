extends RaidBot
## His fellows (src/fellow.gd): they follow, fight, break a door, carry, lie and are helped up; and he who falls with fellows standing wakes at the ship.  sh tools/run.sh ground=raid place=skarvik crew=5 by=sea bot=raid_crew
func far() -> float:
	var m := 0.0
	for f: Fellow in Fellow.standing(): m = maxf(m, Vector2(f.b.p.x - h().p.x, f.b.p.z - h().p.z).length())
	return m

func play() -> void:
	var g := Grounds.at
	want(Fellow.crew.size() == 5 and Hird.along().size() == 0, "five came along: " + str(Fellow.crew.map(func(f: Fellow) -> String: return f.name_)))
	await secs(1.0)
	await pic("crew_ship", {"yaw": 0.5, "dist": 8.0})
	# they go with him
	await go(g.x + 5.0, g.y + 44.0, 1.0)
	await secs(2.0)
	want(far() < 9.0, "they come along: %.1f m" % far())
	await pic("crew_goes", {"dist": 7.0})
	var in_way := Fellow.crew.filter(func(f: Fellow) -> bool:
		var e := Vector2(f.b.p.x - h().p.x, f.b.p.z - h().p.z)
		return e.dot(Vector2(sin(main.view.yaw), cos(main.view.yaw))) < -0.6 and absf(e.dot(Vector2(cos(main.view.yaw), -sin(main.view.yaw)))) < 0.6 and f.b.v < 0.6)
	want(in_way.is_empty(), "nobody stands between him and the eye: %s" % str(in_way.map(func(f: Fellow) -> Array: return [f.name_, f.here() - Vector2(h().p.x, h().p.z), f.goal - f.here(), f.b.v, f.foe])))
	# hold
	Fellow.tell("hold")
	await go(g.x + 5.0, g.y + 52.0, 1.0)
	await secs(3.0)
	want(Fellow.crew.all(func(f: Fellow) -> bool: return f.here().distance_to(Vector2(g.x + 5.0, g.y + 44.0)) < 8.0), "told to hold they stay")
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
	tp(g.x + 22.0, g.y - 4.0, g.x + 24.0, g.y - 14.0)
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
			main.hero.place(Vector3(d.x + 5.0, d.y, d.z + 5.0), -2.3)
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
	# he falls, and wakes at the ship
	RaidLoot.got = {"silver": 5}
	Play.give("silver", 5)
	var had := Play.count("silver")
	tp(g.x, g.y, g.x, g.y - 3.0)
	Play.die()
	await secs(8.0)
	want(not h().down and h().p.distance_to(RaidLoot.ship.at) < 6.0, "his fellows brought him to the ship")
	want(Play.count("silver") == had - 5 and RaidLoot.got.is_empty(), "what he had on him from here is gone: %d of %d" % [Play.count("silver"), had])
	Raid.away()
	want(Raid.last.how == "away" and Raid.last.lost.is_empty(), "and home, all of them: %s" % Raid.last)
