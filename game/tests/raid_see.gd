extends Bot
## Pictures and facts of a raid's ground:  sh tools/run.sh ground=raid place=skarvey bot=raid_see out=C:/folder [hour=0.5]
func h2(p: Vector3) -> Vector2: return Vector2(p.x, p.z)

func play() -> void:
	var g := Grounds.at
	say("%s: %d men, %d rooms, %d doors, %d leaves, %d beds, ground %.2f m at the middle" % [RaidPlaces.name_of(RaidGround.O.place), Raid.men.size(), Data.home().rooms.size(), Village.doors.size(), Things.count("bLeaf_1"),
		Data.home().v_beds.size(), Land.height(g.x, g.y)])
	want(Data.home().v_doors.size() == Things.count("bLeaf_1") and Village.doors.size() == Things.count("bLeaf_1"), "every door in the data has a leaf, and hangs: %d, %d, %d" % [Data.home().v_doors.size(), Things.count("bLeaf_1"), Village.doors.size()])
	for q: Array in RaidGround.P.houses:
		var p := g + Vector2(q[1], q[2])
		want(Houses.room_at(p.x, p.y) != null, "there is a room and a roof in the house at %.0f, %.0f" % [q[1], q[2]])
	for m: RaidMen in Raid.men: want(Land.shore_on(Grounds.isle, m.b.p.x, m.b.p.z) > 1.0 and Houses.room_at(m.b.p.x, m.b.p.z) == null, "%s stands on dry ground, not in a wall" % m.b.k)
	want(Land.shore_on(Grounds.isle, h().p.x, h().p.z) > 0.5, "he stands on land")
	want(RaidLoot.wealth() == int(RaidGround.P.wealth), "it is worth what its data says: %d of %d" % [RaidLoot.wealth(), RaidGround.P.wealth])
	for q: Dictionary in RaidLoot.chests + RaidLoot.great:
		var k: int = Wits.net.near(q.at.x, q.at.z, 1.7)
		want(k >= 0 and not Wits.net.path(h2(h().p), Wits.net.place(k)).is_empty(), "%s at %.0f, %.0f can be come to" % [q.get("label", q.get("k")), q.at.x - g.x, q.at.z - g.y])
	want(not Wits.net.path(h2(h().p), Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)).is_empty(), "and the ship")
	await secs(1.0)
	if main.args.has("out"):
		await pic("him")
		await pic("ship", {"yaw": 2.4, "pitch": 0.2, "dist": 9.0})
		for q: Array in RaidGround.P.houses.slice(0, 1):
			tp(g.x + q[1] + 3.0, g.y + q[2] + 17.0, g.x + q[1], g.y + q[2])
			await secs(0.6)
			await pic("house")
	if main.args.has("out"):      # the whole place, from over the sea to the south
		main.view.cam.global_position = Vector3(g.x + 10.0, 34.0, g.y + 86.0)
		main.view.cam.look_at(Vector3(g.x, 0.0, g.y - 4.0))
		for i in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out + "/over.jpg", 0.9)
	if main.args.has("board"):
		UI.open("raid")
		await step(60)      # it comes up with the game's own steps
		await pic("board")
		want(UI.is_open() == "raid" and UI.it.panels.raid.is_visible_in_tree() and UI.it.panels.raid.modulate.a > 0.9, "the board is up and seen")
		var n := 0
		for q: Array in UI.it.panels.raid._rows: n += q[1].get_children().filter(func(b: Button) -> bool: return b.button_pressed).size()
		want(n == 4, "one chip is pressed in every row (%d of 4)" % n)
		UI.shut(true)
