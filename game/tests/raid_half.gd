extends RaidBot
## The game saved and opened again in the middle of a raid (RaidSite.keep): what he has is gone from the place and still counts, what he has not found lies where it lay, and it is a raid when he sails.
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=raid_half
static var part := 0
static var had := {}
func _init() -> void: lean = false

func _off(m := 130.0) -> void:
	main.hero.place(RaidSite.where_she_lies().at, 0.0)
	await secs(0.5)
	Ship.board()
	await secs(8.0)
	var a: float = atan2(Ship.at().x - RaidSite.at.x, Ship.at().z - RaidSite.at.y)
	Ship.put(Ship.at().x + sin(a) * m, Ship.at().z + cos(a) * m, a)
	await secs(1.5)

func _is() -> Dictionary:
	return {"home": RaidLoot.home(), "wealth": RaidLoot.wealth(), "silver": Play.count("silver"), "aboard": Ship.at().rec.get("loot", []).duplicate(), "men": Raid.fighters().size(), "great": RaidLoot.great.filter(func(g: Dictionary) -> bool: return not g.stowed).size(),
		"left": RaidLoot.chests.filter(func(c: Dictionary) -> bool: return not c.open).map(func(c: Dictionary) -> String: return "%s %s" % [c.at.snappedf(0.1), JSON.stringify(c.in)])}

func _again() -> void:
	had = _is()
	Play.save()
	main.load_game(Play.slot)
	await secs(30.0)
	want(false, "the game opens again")

func _same() -> void:
	await until(func() -> bool: return Raid.here == "skarvik", 8.0)
	await secs(1.0)
	var now := _is()
	for k: String in had:
		if k == "left":
			had.left.sort()
			now.left.sort()
		want(str(now[k]) == str(had[k]), "the same %s: %s, %s" % [k, had[k], now[k]])

func play() -> void:
	part += 1
	Play.trial = true
	await secs(2.0)
	match part:
		1:
			Ship.at().lie(false)
			main.hero.place(Vector3(RaidSite.where_she_lies().at), 0.0)
			await secs(0.5)
			Ship.board()
			await secs(8.0)
			Crossing.go("south")
			await secs(30.0)
			want(false, "he comes to the south")
		2:
			Play.S.day.t = 12.0
			await lands("skarvik")
			RaidLoot.open(RaidLoot.chests.filter(func(q: Dictionary) -> bool: return q.in.has("silver"))[0])
			RaidLoot.stowed(RaidLoot.great[0])
			Raid.fighters()[0].b.hurt(999.0, h().p, 1.0, {})
			await secs(3.0)
			await _again()
		3:
			await _same()
			await _again()      # and once more, with nothing done in between
		4:
			await _same()
			await _off()
			want(Raid.last.get("how", "") == "away" and Play.S.get("raids", {}).get("skarvik", {}).get("n", 0) == 1 and Play.S.did.has("raided:skarvik"), "he sails, and it was a raid: %s, %s" % [Raid.last, Play.S.get("raids")])
			var o: Dictionary = Play.S.guarded.skarvik
			want(o.gone.size() == 2 and o.dead == 1 and not o.has("half"), "the place knows what is gone, once: %s" % [o])
			# much later, whole again: something taken, saved, opened, and he falls
			Ship.put(Ship.at().x + 400.0, Ship.at().z, 0.0)
			Play.S.day.n = int(Play.S.day.n) + RaidSite.MENDS + 1
			await secs(2.0)
			await lands("skarvik")
			had = {"before": Play.count("silver")}
			RaidLoot.open(RaidLoot.chests.filter(func(q: Dictionary) -> bool: return q.in.has("silver"))[0])
			RaidLoot.stowed(RaidLoot.great[0])
			await secs(1.0)
			var b: int = had.before
			had = _is()
			had.before = b
			Play.save()
			main.load_game(Play.slot)
			await secs(30.0)
			want(false, "the game opens again")
		5:
			await until(func() -> bool: return Raid.here == "skarvik", 8.0)
			await secs(1.0)
			Play.S.hp = 0.0
			Play.die()
			await secs(9.0)
			want(Play.count("silver") == had.before, "fallen, he has nothing of theirs: %d, %d before" % [Play.count("silver"), had.before])
			want(Play.S.guarded.skarvik.gone.is_empty() and not Play.S.guarded.skarvik.has("half"), "and the place has its own again: %s" % [Play.S.guarded.skarvik])
