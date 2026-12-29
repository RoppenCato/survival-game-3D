extends RaidBot
## Saved in the thick of it and opened again (Wayne, QA had not come to it): the great raid, a fellow lying, another carrying, a great thing in his own arms.
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=raid_saved [place=vesterborg]
static var part := 0
static var had := {}
const WHO := ["sven", "dunstan", "gro"]
func _init() -> void: lean = false

func _place() -> String: return main.args.get("place", "vesterborg")
func _is() -> Dictionary:
	return {"home": RaidLoot.home(), "great": RaidLoot.great.map(func(g: Dictionary) -> String: return str(g.get("id", "")) + g.k), "stowed": RaidLoot.great.filter(func(g: Dictionary) -> bool: return g.stowed).size(),
		"lie": int(RaidSite._half.get("dead", 0)), "men": Raid.fighters().size(), "his": Hird.all().size(), "silver": Play.count("silver")}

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
			for i in WHO.size(): Hird._kept()[WHO[i]] = {"n": i + 1, "day": 1}
			Play.S.day.t = 12.0
			await lands(_place())
			await secs(1.0)
			if Hird.can_call(): Hird.call_ashore()
			await until(func() -> bool: return Fellow.crew.size() == 3 and Fellow.crew.all(func(f: Fellow) -> bool: return f.b != null), 20.0)
			want(Fellow.crew.size() == 3, "three come ashore: %d" % Fellow.crew.size())
			RaidLoot.stowed(RaidLoot.great[0])
			Raid.fighters()[0].b.hurt(999.0, h().p, 1.0, {})
			for m: RaidMen in Raid.fighters(): m.rouse_him(true)      # while somebody is after them he who lies stays where he is (Fellow.tick)
			await secs(0.3)
			Fellow.crew[0].fell()
			await secs(1.0)
			var fight := Raid.fighters().size() > 0      # at Kirkholm there was one man only
			want(not fight or Fellow.crew[0].mood == "down", "one lies: %s" % Fellow.crew[0].mood)
			var g: Dictionary = RaidLoot.great.filter(func(q: Dictionary) -> bool: return not q.stowed)[0]
			var side := Vector2(g.at.x, g.at.z) if g.has("at") else Vector2(h().p.x, h().p.z)
			say("a great thing: %s at %s" % [g.k, side])
			RaidLoot.lift(g)
			await secs(0.2)
			want(RaidLoot.held() != null and (not fight or Fellow.crew[0].mood == "down"), "it is in his arms, and the one still lies: %s, %s, hp %.0f" % [RaidLoot.held() != null, Fellow.crew[0].mood, Play.S.hp])
			had = _is()
			had.at = Vector2(h().p.x, h().p.z)
			had.id = g.id
			had.lie = Raid.fallen.filter(func(q: Dictionary) -> bool: return q.bore).size()
			Play.save()
			main.load_game(Play.slot)
			await secs(30.0)
			want(false, "the game opens again")
		3:
			await until(func() -> bool: return Raid.here == _place(), 10.0)
			await secs(2.0)
			var now := _is()
			var lies: Dictionary = RaidLoot.great.filter(func(g: Dictionary) -> bool: return g.get("id", "") == had.id)[0]
			want(Vector2(lies.at.x, lies.at.z).distance_to(had.at) < 1.0, "what he bore lies at his feet, not where he found it: %.1f m off" % Vector2(lies.at.x, lies.at.z).distance_to(had.at))
			had.erase("at")
			had.erase("id")
			for k: String in had:
				had[k] = had[k] if k != "great" else str(_sorted(had[k]))
				now[k] = now[k] if k != "great" else str(_sorted(now[k]))
				want(str(had[k]) == str(now[k]), "the same %s: %s, %s" % [k, had[k], now[k]])
			want(RaidLoot.held() == null and not h().down, "his arms are free and he stands")
			var was := Vector2(h().p.x, h().p.z)
			var best := 0.0
			for i in 4:
				tp(was.x, was.y, was.x + sin(i * PI / 2.0), was.y + cos(i * PI / 2.0))
				key(KEY_W, true)
				await secs(1.0)
				key(KEY_W, false)
				best = maxf(best, Vector2(h().p.x, h().p.z).distance_to(was))
			want(best > 1.5, "he can walk from where he was: %.1f m" % best)
			main.hero.place(RaidSite.where_she_lies().at, 0.0)
			await secs(2.0)
			if Hird.can_call(): Hird.call_ashore()
			await secs(15.0)
			want(Fellow.standing().size() == 3, "all three come when he calls, the one who lay as well: %s" % str(Fellow.crew.map(func(f: Fellow) -> Array: return [f.name_, f.mood])))
			Ship.board()
			await secs(8.0)
			var a: float = atan2(Ship.at().x - RaidSite.at.x, Ship.at().z - RaidSite.at.y)
			Ship.put(Ship.at().x + sin(a) * 260.0, Ship.at().z + cos(a) * 260.0, a)
			await secs(3.0)
			want(Raid.last.get("how", "") == "away" and Play.S.did.has("raided:" + _place()), "he sails, and it was a raid: %s" % [Raid.last])
			want(Hird.all().size() == 3, "and nobody was left behind: %s" % [Hird.all()])

func _sorted(L: Array) -> Array:
	L = L.duplicate()
	L.sort()
	return L
