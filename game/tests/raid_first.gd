extends RaidBot
## The first rung from the shore to the ship, as a player would (raid.gd, raid_loot.gd):  sh tools/run.sh ground=raid place=skarvey by=sea bot=raid_first
var g := Vector2.ZERO

func play() -> void:
	seed(int(main.args.get("seed", "7")))
	g = Grounds.at
	await secs(0.5)
	want(Raid.here == "skarvey" and Raid.men.size() == 1, "one man guards it")
	var of := RaidLoot.wealth()
	say("the hut is worth %d" % of)
	want(of == int(RaidGround.P.wealth), "and is worth what its data says: %d" % of)
	# with the guard out of the way this one is about carrying
	for m: RaidMen in Raid.men.duplicate(): m.b.hurt(999.0, m.b.p, 1.0, {})
	var c: Dictionary = RaidLoot.chests[0]
	want(await go(g.x + 6.0, g.y - 1.0, 1.0), "he comes up to the door")
	await go(g.x + 6.0, g.y - 5.6, 0.7)      # through the middle of the door, as one does
	want(await go(c.at.x, c.at.z + 1.0, 0.9), "and in to the chest")
	var silver := Play.count("leather")
	want(await use("Open the chest"), "E opens it")
	await secs(0.8)
	want(c.open and Play.count("leather") == silver + 2, "what the bag knows is in the bag")
	await go(g.x + 6.0, g.y - 5.6, 0.7)
	want(await go(g.x + 6.0, g.y - 1.0, 1.0), "out again")
	var b: Dictionary = RaidLoot.great[0]
	want(await go(b.at.x + 0.3, b.at.z + 1.3, 0.8), "to the barrel")
	want(await use("Take the barrel"), "E lifts it")
	await secs(0.4)
	want(RaidLoot.held() != null and h().heavy, "he has it in his arms")
	await pic("carry")
	want(await go(g.x + 2.0, g.y + 12.0, 1.5), "out on the grass with it")
	await secs(0.5)
	await pic("carry_front", {"yaw": 2.7, "pitch": 0.12, "dist": 3.0})
	await pic("carry_side", {"yaw": 1.5, "pitch": 0.12, "dist": 3.0})
	want(Quests.open_list().is_empty(), "no quest of his own game is open here")
	var t := 0.0
	var from: Vector3 = h().p
	key(KEY_W)
	look(g.x + 0.0, g.y + 41.0)
	while t < 2.0:
		await step()
		t += F
	key(KEY_W, false)
	var v := Vector2(h().p.x - from.x, h().p.z - from.z).length() / 2.0
	want(v > 2.6 and v < 3.7, "with it he goes at %.1f m a second" % v)
	want(await go(RaidLoot.ship.at.x, RaidLoot.ship.at.z, 4.0, 60.0), "down to the ship")
	want(await use("Stow the barrel"), "E stows it")
	want(not h().heavy and RaidLoot.home() == 7 + RaidLoot.value(RaidLoot.got), "it counts when it is aboard")
	want(await use("Sail away"), "and he sails")
	say("reckoning: %s" % [Raid.last])
	want(Raid.last.how == "away" and Raid.last.home == of and Play.S.did.has("raided:skarvey"), "everything came home, and it is known where from")
	UI.open("raid")
	await step(60)
	await pic("reckoning")
	UI.shut(true)
	await _falls()

func _falls() -> void:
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
