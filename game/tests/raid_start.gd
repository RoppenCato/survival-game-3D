extends Bot
## From the start screen to a raid, once more from its board, and back; the world is as it was after it:  sh tools/run.sh bot=raid_start
static var part := 0
static var own: Array = []       ## how many rooms and doors his own world has, and which water it is
static var there: Array = []

func _count() -> Array: return [Data.home().rooms.size(), Village.doors.size(), Waters.now]

func play() -> void:
	part += 1
	match part:
		1:
			own = _count()
			want(not Grounds.on() and Waters.at_home(), "his own world: %s" % str(own))
			UI.open("title")
			await secs(1.0)
			await pic("title")
			await _to("The raids")
		2:
			there = _count()
			want(Grounds.on() and Raid.here == "skarvey" and Raid.fighters().size() == 1 and RaidLoot.great.size() == 1, "the raid stands: %s" % str(there))
			want(there[2] == "south", "in the southern water")
			want(not Play.keep, "nothing of it is kept")
			RaidGround.O.hour = 0.5
			UI.open("raid")
			await step(60)
			await pic("board")
			await _to("Raid")
		3:
			want(_count() == there, "raided anew it has as many houses, not twice: %s" % str(_count()))
			await secs(0.5)
			want(Raid.fighters().size() == 1 and Raid.men[0].mood in ["calm", "asleep"], "a new man: %d, %s" % [Raid.men.size(), Raid.men.map(func(m: RaidMen) -> String: return m.mood)])
			want(main.sky.now.night > 0.8, "by night, as he chose: hour %.1f, night %.2f" % [Play.S.day.t, main.sky.now.night])
			UI.open("raid")
			await step(60)
			await _to("Start screen")
		_:
			want(not Grounds.on() and _count() == own, "and his own world is as it was: %s" % str(_count()))
			want(Raid.men.is_empty() and Wits.all.is_empty() and RaidLoot.great.is_empty() and Raid.here == "", "nobody of the raid is left in it: %d men, %d minds, %d things, here '%s'" % [Raid.men.size(), Wits.all.size(), RaidLoot.great.size(), Raid.here])
func _to(what: String) -> void:
	await press_on(what)
	await secs(6.0)
	say("!! nothing comes of " + what)
