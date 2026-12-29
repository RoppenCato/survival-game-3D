extends RaidBot
## Pictures and facts of a guarded place:  sh tools/run.sh ground=raid place=skarvey bot=raid_see out=C:/folder [hour=0.5]
func h2(p: Vector3) -> Vector2: return Vector2(p.x, p.z)

func play() -> void:
	var P := RaidSite.P
	var near := func(q: Variant) -> bool: return Vector2(q.x, q.z).distance_to(g) < 100.0
	say("%s: %d men, %d others; %d doors, %d beds, %d gates, %d burn; ground %.2f m at the middle" % [RaidPlaces.name_of(Raid.here), Raid.fighters().size(), Raid.men.size() - Raid.fighters().size(),
		Village.doors.filter(near).size(), Village.beds.filter(near).size(), Raid.gates.size(), RaidFire.roofs.size(), Land.height(g.x, g.y)])
	want(Raid.fighters().filter(func(m: RaidMen) -> bool: return not m is RaidDog).size() == P["night" if main.sky.now.night > 0.6 and Play.S.day.t < 5.0 else "men"].size(), "as many men as its data says")
	var folk := Folk.list.filter(func(q: Folk.Soul) -> bool: return Vector2(q.x, q.z).distance_to(g) < 100.0)
	want(folk.is_empty(), "nobody of the ordinary people of the water stands among them: %d" % folk.size())
	for m: RaidMen in Raid.men:
		var at := Vector2(m.b.p.x, m.b.p.z)
		var free: bool = m.mood == "asleep" or m.tower or Wits.net.is_free(at.x, at.y)
		want(Land.height(at.x, at.y) > 0.3 and free, "%s at %.1f, %.1f stands on dry ground and in nothing" % [m.b.K.n, at.x - g.x, at.y - g.y])
		want(not m.tower or m.b.p.y > Land.height(at.x, at.y) + 3.0, "who watches from the tower is up there")
		if m.mood == "asleep": want(m.bed != null, "%s at %.1f, %.1f has a bed" % [m.b.K.n, at.x - g.x, at.y - g.y])
		for q: Vector2 in m.round_: want(not Wits.net.path(at, q).is_empty() and Wits.net.near(q.x, q.y, 1.0) >= 0, "%s can go his round to %.0f, %.0f" % [m.b.K.n, q.x - g.x, q.y - g.y])
	if P.has("horn"): want(Raid.men.filter(func(m: RaidMen) -> bool: return m.horn).size() >= 1, "somebody has the horn")
	want(Land.height(h().p.x, h().p.z) > 0.05, "he stands on land")
	var hoard: int = P.get("hoard", [0])[0]
	want(absi(RaidLoot.wealth() - hoard - int(P.wealth)) <= P.wealth * 0.25, "it is worth about what its data says: %d and %d hidden, of %d" % [RaidLoot.wealth() - hoard, hoard, P.wealth])
	for q: Dictionary in RaidLoot.chests + RaidLoot.great:
		var k: int = Wits.net.near(q.at.x, q.at.z, 1.7)
		var barred: bool = WaysIn.bars.any(func(b: Dictionary) -> bool: return b.room != null and is_same(b.room, Houses.room_at(q.at.x, q.at.z))) or WaysIn.bars.any(func(b: Dictionary) -> bool: return b.kind == "gate")
		want(k >= 0 and (barred or not Wits.net.path(h2(h().p), Wits.net.place(k)).is_empty()), "%s at %.1f, %.1f can be come to" % [q.get("label", q.get("k")), q.at.x - g.x, q.at.z - g.y])
	for q: Dictionary in WaysIn.bars: say("barred: %s at %.0f, %.0f, room %s" % [q.kind, q.x - g.x, q.z - g.y, q.room != null])
	want(WaysIn.bars.filter(func(q: Dictionary) -> bool: return q.kind != "gate").size() >= P.bars.filter(func(q: Array) -> bool: return q.size() < 4).size(), "every bar has found its door")
	want(not Wits.net.path(h2(h().p), h2(RaidLoot.ship.at)).is_empty(), "there is a way to the ship")
	await secs(1.0)
	if main.args.has("out"):
		await pic("him")
		await pic("ship", {"yaw": 2.4, "pitch": 0.2, "dist": 9.0})
		var n := 0
		for d in Village.doors:
			if n > int(main.args.get("n", "2")) or not near.call(d): continue
			n += 1
			tp(d.x + sin(d.a + 0.25) * 13.0, d.z + cos(d.a + 0.25) * 13.0, d.x, d.z)
			await secs(0.6)
			await pic("house%d" % n)
		for a: float in [0.0, 2.2]:      # the whole place from above
			main.step(0.02)
			main.view.cam.global_position = Vector3(g.x + sin(a) * 82.0, Land.height(g.x, g.y) + 46.0, g.y + cos(a) * 82.0)
			main.view.cam.look_at(Vector3(g.x, Land.height(g.x, g.y), g.y))
			for i in 30: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out + "/over%d.jpg" % int(a), 0.9)
	if main.args.has("board"):
		UI.open("raid")
		await step(60)      # it comes up with the game's own steps
		await pic("board")
		want(UI.is_open() == "raid" and UI.it.panels.raid.is_visible_in_tree() and UI.it.panels.raid.modulate.a > 0.9, "the board is up and seen")
		UI.shut(true)
