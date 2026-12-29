extends RaidBot
## The first rung from the shore to the ship, as a player would (raid.gd, raid_loot.gd):  sh tools/run.sh ground=raid place=skarvey by=sea bot=raid_first
func play() -> void:
	seed(int(main.args.get("seed", "7")))
	await secs(0.5)
	want(Raid.here == "skarvey" and Raid.men.size() == 1, "one man guards it")
	var of := RaidLoot.wealth()
	say("the farm on the rock is worth %d, %d men, he is at %.0f, %.0f" % [of, Raid.men.size(), h().p.x - g.x, h().p.z - g.y])
	# with the guard out of the way this one is about carrying
	for m: RaidMen in Raid.men.duplicate(): m.b.hurt(999.0, m.b.p, 1.0, {})
	for c: Dictionary in RaidLoot.chests:
		var had := RaidLoot.value(RaidLoot.got) + RaidLoot.value(RaidLoot.safe)
		var inside := RaidLoot.value(c.in)
		want(await trek(Vector2(c.at.x, c.at.z), 1.2), "he comes to '%s'" % c.label)
		want(await use(c.label), "E: " + c.label)
		await secs(0.8)
		want(c.open and RaidLoot.value(RaidLoot.got) + RaidLoot.value(RaidLoot.safe) == had + inside, "worth %d" % inside)
	var b: Dictionary = RaidLoot.great[0]
	var word: String = RaidLoot.GREAT[b.k].n
	want(await trek(Vector2(b.at.x, b.at.z), 1.5), "to " + word)
	want(await use("Take " + word), "E lifts it")
	await secs(0.4)
	want(RaidLoot.held() != null and h().heavy, "he has it in his arms")
	await pic("carry")
	want(await trek((g + Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)) / 2.0, 1.5), "out on the grass with it")
	await secs(0.5)
	await pic("carry_front", {"yaw": 2.7, "pitch": 0.12, "dist": 3.0})
	await pic("carry_side", {"yaw": 1.5, "pitch": 0.12, "dist": 3.0})
	want(Quests.open_list().is_empty(), "no quest of his own game is open here")
	want(await trek(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z), 3.0, 90.0), "down to the ship")
	want(_top > 2.6 and _top < 3.8, "with it he goes at %.1f m a second" % _top)
	want(await use("Stow " + word), "E stows it")
	await secs(0.3)
	want(not h().heavy and RaidLoot.home() == RaidLoot.wealth(), "it counts when it is aboard: %d of %d" % [RaidLoot.home(), RaidLoot.wealth()])
	want(await use("Sail away"), "and he sails")
	say("reckoning: %s" % [Raid.last])
	want(Raid.last.how == "away" and Raid.last.home == of and Play.S.did.has("raided:skarvey"), "everything came home, and it is known where from")
	UI.open("raid")
	await step(60)
	await pic("reckoning")
	UI.shut(true)
	Raid.here = "skarvey"
	Raid._down = 0.0
	Play.S.hp = 100.0
	await secs(0.5)
	var at: Vector3 = h().p
	Play.S.hp = 1.0
	Play.die()
	await secs(6.0)
	want(Raid.last.how == "fell" and Raid.last.home == 0, "if he falls nothing comes home")
	want(h().p.distance_to(at) < 3.0, "and he is not taken off to another island (%.0f m)" % h().p.distance_to(at))
