extends RaidBot
## The raid in the game itself: his fellows at his home, aboard with him to the south, a hamlet at peace and then not, what is taken stowed in his own ship, the reckoning, and home again.
##   GODOT="--fixed-fps 60" sh tools/run.sh chapter=2 bot=raid_game out=C:/folder
static var part := 0
func _init() -> void: lean = false

func ship() -> Variant: return Ship.at()
func bodies() -> Array: return Fellow.crew.filter(func(f: Fellow) -> bool: return is_instance_valid(f.b))

func play() -> void:
	part += 1
	match part:
		1: await _home()
		2: await _south()
		3: await _back_home()

func _home() -> void:
	for id: String in ["sven", "eskil", "dunstan", "signe"]: Play.S.get_or_add("hird", {})[id] = {"n": 1, "day": 20}
	Play.S.hird_home = 1
	sails("karve")      # four of them, and the faering seats three
	await until(func() -> bool: return bodies().size() == 4, 30.0)      # his ground is laid out on a thread first, and here a second is over in no time
	want(HirdHome.on() and bodies().size() == 4, "four of them live at his home: %d" % bodies().size())
	Play.S.day.t = 19.3      # each begins by a clock of his own, over two hours
	var eat := func() -> int: return HirdHome.lives.values().filter(func(l: HomeLife) -> bool: return l.f != null and l.sits() and l.e.act == "supper").size()
	await until(func() -> bool: return eat.call() >= 3, 110.0)
	var by: int = eat.call()
	want(by >= 3, "at supper they sit by the fire: %d at %.1f (%s)" % [by, Play.S.day.t, HirdHome.lives.values().map(func(l: HomeLife) -> String: return "%s %s %s" % [l.n, l.st, l.e.act])])
	var f0: Fellow = bodies()[0]
	main.hero.place(Vector3(f0.b.p.x + 3.4, 0, f0.b.p.z + 3.0), atan2(-3.4, -3.0))
	await pic("home_supper", {"dist": 7.0, "yaw": 0.0, "pitch": 0.25})
	Play.S.day.t = 15.0
	await secs(26.0)
	var on_ground := bodies().all(func(f: Fellow) -> bool: return Vector2(f.b.p.x, f.b.p.z).distance_to(HirdHome.stone()) < HomeGround.WIDE)
	want(on_ground, "all of them are on his ground: %s" % str(bodies().map(func(f: Fellow) -> Array: return [f.n, HirdHome.lives[f.id].e.act if HirdHome.lives.has(f.id) else "-", f.stuck_n])))
	await pic("home_day", {"dist": 14.0, "yaw": 0.8, "pitch": 0.35})
	f0 = bodies()[1]
	main.hero.place(f0.b.p + Vector3(1.2, 0, 1.2), atan2(-1.2, -1.2))
	await step(3)
	say("E beside him: %s" % label())
	await use("Talk")
	await secs(0.6)
	want(Play.talk != null and Play.talk.who == f0.n, "one can talk with him: %s" % str(Play.talk))
	await pic("home_talk")
	Play.hush()
	# aboard, and off
	var c: Variant = ship()
	c.lie(false)
	main.hero.place(Vector3(RaidSite.where_she_lies().at), 0.0)
	await secs(0.5)
	Ship.board()
	await secs(18.0)
	want(Play.S.aboard == 3, "he has the helm")
	want(c.hands.count() + c.hands.men.size() >= 4 and Fellow.crew.is_empty(), "and all four are aboard: %d at the oars, %d in her" % [c.hands.count(), c.hands.men.size()])
	want(not HirdHome.on() and Hird.along().size() == 4, "they are along now")
	await pic("aboard", {"dist": 11.0, "yaw": 0.7, "pitch": 0.3})
	Crossing.go("south")
	await secs(30.0)
	want(false, "he comes to the south")

func _south() -> void:
	await secs(3.0)
	want(Waters.now == "south" and Ship.at() != null, "in the south, in his ship")
	want(Hird.along().size() == 4 or Hird.figs.size() == 4, "with his four: %d" % Hird.figs.size())
	RaidSite.P = RaidPlaces.of("skarvik")
	var mid := RaidPlaces.middle("skarvik")
	var land := mid + Vector2(RaidSite.P.land[0], RaidSite.P.land[1])
	var out := Vector2(sin(RaidSite.P.land[2] + PI), cos(RaidSite.P.land[2] + PI))
	var p := land
	while Land.height(p.x, p.y) > -0.7: p += out * 0.5
	Ship.put(p.x + out.x * 4.0, p.y + out.y * 4.0, RaidSite.P.land[2])
	Play.S.day.t = 10.0
	await secs(6.0)
	want(Raid.here == "skarvik", "Skarvik is awake to him: '%s'" % Raid.here)
	Ship.leave()
	await secs(6.0)
	want(Play.S.aboard == 0, "ashore")
	want(Hird.can_call(), "his fellows stay in the ship until he calls")
	g = mid
	# at peace: he walks about among them, no blade in his hand
	Play.S.hand = -1
	Play.wear()
	want(not Raid.blade(), "his hands are empty")
	var m0: RaidMen = Raid.fighters()[0]
	await go(m0.b.p.x + 3.0, m0.b.p.z + 3.0, 1.5)
	await secs(9.0)
	want(Raid.roused < 0.0 and Raid.men.all(func(m: RaidMen) -> bool: return m.mood == "calm"), "nobody minds a stranger with empty hands: %s" % str(Raid.men.map(func(m: RaidMen) -> String: return m.mood)))
	await pic("peace")
	# down to the ship, and they come
	await trek(land, 3.0, 40.0)
	UiRaidHud.turn()
	await secs(0.3)
	await pic("ashore_word")
	UiRaidHud.pick(0)
	await secs(9.0)
	want(bodies().size() == 4, "at his word they come ashore: %d" % bodies().size())
	await pic("ashore", {"dist": 8.0, "yaw": 0.5})
	Fellow.tell("charge")
	for i in 60:
		await secs(1.0)
		if Raid.fighters().filter(func(m: RaidMen) -> bool: return m.fights() and not m.mood in ["yields", "flees"]).is_empty(): break
	say("the fight: roused at %.0f, %d left, %d of his lie" % [Raid.roused, Raid.fighters().size(), Fellow.crew.size() - Fellow.standing().size()])
	want(Raid.roused >= 0.0, "that they do mind")
	await secs(10.0)
	Fellow.tell("carry")
	for i in 90:
		await secs(1.0)
		if RaidLoot.great.all(func(q: Dictionary) -> bool: return q.stowed or q.get("ash", false)): break
	var n: int = ship().rec.get("loot", []).size()
	want(n > 0, "what they carry lies in his own ship: %s" % str(ship().rec.get("loot", [])))
	await pic("hold", {"dist": 9.0, "yaw": 0.4})
	main.hero.place(RaidSite.where_she_lies().at, 0.0)
	Fellow.tell("ship")
	await secs(8.0)
	Ship.board()
	await secs(12.0)
	want(ship().hands.men.size() == 4 - Raid.lost.size(), "all aboard again: %d" % ship().hands.men.size())
	ship().sail = 2
	Ship.put(ship().x + out.x * 60.0, ship().z + out.y * 60.0, atan2(out.x, out.y))
	await secs(1.5)
	want(Raid.last.get("place") == "skarvik" and Raid.here != "skarvik" and Raid.last.crew.size() == 4, "away with it: %s" % str(Raid.last))
	want(Play.S.raids.has("skarvik") and Play.S.guarded.skarvik.gone.size() > 0, "the place remembers: %s" % str(Play.S.guarded.get("skarvik")))
	await secs(1.0)
	await pic("reckoning")
	Crossing.go("home")
	await secs(30.0)
	want(false, "he comes home again")

func _back_home() -> void:
	await secs(3.0)
	var s := HirdHome.stone()
	want(s != Vector2.INF and Play.S.fleet.list[0].get("loot", []).size() > 0, "home, with the loot in the ship")
	Ship.put(Starts.HOME.x, Starts.HOME.y + 40.0, PI)
	for i in 60:
		if Land.height(ship().x, ship().z) < -0.8: break
		Ship.put(ship().x, ship().z + 2.0, PI)
	await secs(2.0)
	Ship.leave()
	await secs(16.0)
	want(HirdHome.on() and bodies().size() == 4, "they go ashore and are at home: %d" % bodies().size())
	var was: int = Play.count("silver")
	main.hero.place(RaidSite.where_she_lies().at, 0.0)
	await secs(0.5)
	await use("Bring the loot ashore")
	await secs(1.0)
	want(Play.count("silver") > was or Play.count("smokedFish") > 0 or Play.count("salt") > 0, "and it is in his bag")
	say("silver %d, before %d; the bag: %s" % [Play.count("silver"), was, str(Play.S.slots.filter(func(q: Variant) -> bool: return q != null).map(func(q: Dictionary) -> String: return "%s %d" % [q.it, q.n]))])
	want(Play.S.fleet.list[0].get("loot", []).is_empty(), "it is ashore")
	await pic("home_again", {"dist": 12.0})
