extends Bot
## From the start screen to a raid, once more from its board, and back; the world is as it was after it:  sh tools/run.sh bot=raid_start
static var part := 0

func play() -> void:
	part += 1
	var rooms: int = Data.home().rooms.size()
	var leaves := Things.count("bLeaf_1")
	match part:
		1:
			want(rooms == 31 and leaves == 29 and not Grounds.on(), "his own world: %d rooms, %d doors" % [rooms, leaves])
			UI.open("title")
			await secs(1.0)
			await pic("title")
			await _to("The raids")
		2:
			want(Grounds.on() and Raid.here == "skarvey" and Raid.men.size() == 1 and RaidLoot.great.size() == 1, "the raid stands")
			want(rooms == 34 and leaves == 32, "with its houses: %d rooms, %d doors" % [rooms, leaves])
			want(not Play.keep, "nothing of it is kept")
			RaidGround.O.hour = 0.5
			UI.open("raid")
			await step(60)
			await _to("Raid")
		3:
			want(rooms == 34 and leaves == 32, "raided anew it has as many houses, not twice: %d rooms, %d doors" % [rooms, leaves])
			await secs(0.5)
			want(Raid.men.size() == 1 and Raid.men[0].mood == "calm", "a new man: %d, %s" % [Raid.men.size(), Raid.men.map(func(m: RaidMen) -> String: return m.mood)])
			want(main.sky.now.night > 0.8, "by night, as he chose: hour %.1f, night %.2f" % [Play.S.day.t, main.sky.now.night])
			UI.open("raid")
			await step(60)
			await _to("Start screen")
		_:
			want(not Grounds.on() and rooms == 31 and leaves == 29, "and his own world is as it was: %d rooms, %d doors" % [rooms, leaves])
			want(Raid.men.is_empty() and Wits.all.is_empty() and RaidLoot.great.is_empty() and Raid.here == "", "nobody of the raid is left in it: %d men, %d minds, %d things, here '%s'" % [Raid.men.size(), Wits.all.size(), RaidLoot.great.size(), Raid.here])

func _to(what: String) -> void:
	await press_on(what)
	await secs(6.0)
	say("!! nothing comes of " + what)
