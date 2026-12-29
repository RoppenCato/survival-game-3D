extends RaidBot
## The way Robin plays it first: into the south, onto the long quay of Steinborg, a word with the jarl and with whoever would come along, by ship to Skarvik, the raid, the loot carried aboard, off,
## and back to Onund for his word about it.      GODOT="--fixed-fps 60" sh tools/run.sh chapter=2 bot=raid_way out=C:/folder
static var part := 0
var berth := []

func _init() -> void: lean = false

func ship() -> Variant: return Ship.at()

func play() -> void:
	part += 1
	if part == 1:
		await secs(2.0)
		var c: Variant = ship()
		c.lie(false)
		main.hero.place(Vector3(RaidSite.where_she_lies().at), 0.0)
		await secs(0.5)
		Ship.board()
		await secs(8.0)
		want(Play.S.aboard == 3, "he has the helm")
		Crossing.go("south")
		await secs(30.0)
		want(false, "he comes to the south")
		return
	await secs(3.0)
	want(Waters.now == "south" and ship() != null, "before the great harbour, in his ship")
	await _to_quay()
	tp(0.0, 368.0, 0.0, 350.0)      # up from the quay to the gate, as anybody goes
	key(KEY_W, true)
	await secs(4.0)
	key(KEY_W, false)
	want(Quests._state("quest.south") == "done" and Quests._state("quest.jarl") == "open", "the town is seen, the jarl's word next: %s, %s" % [Quests._state("quest.south"), Quests._state("quest.jarl")])
	await _speak("Onund", "terms")
	for n: String in ["Sven", "Dunstan", "Gro"]: await _joins(n)
	want(Hird.all().size() >= 2, "so many are his now: %s" % str(Hird.all()))
	await _sail()
	await _raid()
	Play.S.day.t = 9.0
	await _to_quay()
	await _speak("Onund", "after")
	want(Quests._state("quest.raid") == "done", "the raid is done with: %s" % Quests._state("quest.raid"))
	want(Play.S.held.has("silver") and Play.count("silver") > 0 or ship().rec.get("loot", []).size() > 0 or Play.S.fleet.list[0].get("loot", []).size() > 0, "and what he took is his")

## The ship to the quay as a skipper lays her there; then over her side.
func _to_quay() -> void:
	if Play.S.aboard != 3:
		main.hero.place(RaidSite.where_she_lies().at, 0.0)
		await secs(0.4)
		Ship.board()
		await secs(6.0)
	# along the middle jetty, near its end as well as by the quay: from both he must get ashore
	for z: float in [417.0, 408.0]:
		Ship.put(1.5 + ship().K.half.y + 0.7, z, PI)
		await secs(0.5)
		want(Ship.ashore() != null, "alongside at %.0f one can step onto the boards" % z)
	ship().sail = 0
	await secs(3.0)
	Ship.leave()
	await secs(5.0)
	want(Play.S.aboard == 0 and h().p.y > 0.2, "on the quay: %.1f, %.1f, %.1f high" % [h().p.x, h().p.z, h().p.y])
	await pic("quay%d" % (1 if not Play.S.did.has("talk:onund:terms") else 2))

func _by(n: String) -> Variant:
	var q: Variant = Folk.by_name(n)
	if q == null:
		want(false, "%s is somewhere" % n)
		return null
	for i in 3:      # he walks about; and the place he is in must have woken
		tp(q.x + sin(q.yaw + i * 1.3) * 1.3, q.z + cos(q.yaw + i * 1.3) * 1.3, q.x, q.z)
		await secs(1.2)
		q = Folk.by_name(n)
		if q == null: return null
		look(q.x, q.z)
		await step(6)
		if dist(q.x, q.z) < 2.0 and label() == "Talk": break      # by a fire he goes round to the other side
	await step(6)
	return q

func _speak(n: String, what: String) -> void:
	Play.S.hand = -1
	Play.wear()
	if await _by(n) == null: return
	say("by %s: %s" % [n, label()])
	await talk("Talk|Speak")
	await secs(0.6)
	want(Play.S.did.has("talk:%s:%s" % [n.to_lower(), what]), "%s has said it: %s" % [n, what])
	await pic("%s_%s" % [n.to_lower(), what])

func _joins(n: String) -> void:
	if await _by(n) == null: return
	say("by %s: %s" % [n, label()])
	await talk("Talk|Speak")
	await secs(1.0)
	want(Hird.has(n.to_lower()), "%s comes along" % n)
	want(Folk.by_name(n) == null, "and is not left standing there")

func _sail() -> void:
	main.hero.place(RaidSite.where_she_lies().at, 0.0)
	await secs(3.0)
	want(Hird.figs.size() == Hird.all().size(), "they sit in the ship: %d" % Hird.figs.size())
	await pic("aboard", {"dist": 9.0, "yaw": 0.6, "pitch": 0.3})
	Ship.board()
	await secs(6.0)
	want(Play.S.aboard == 3, "he has the helm")
	var P := RaidPlaces.of("skarvik")
	var land := RaidPlaces.middle("skarvik") + Vector2(P.land[0], P.land[1])
	var out := Vector2(sin(P.land[2] + PI), cos(P.land[2] + PI))
	var p := land
	while Land.height(p.x, p.y) > -0.7: p += out * 0.5
	Ship.put(p.x + out.x * 60.0, p.y + out.y * 60.0, P.land[2])
	Play.S.day.t = 22.5
	await until(func() -> bool: return Raid.here == "skarvik", 8.0)
	want(Raid.here == "skarvik", "Skarvik lies before him: '%s'" % Raid.here)
	await pic("skarvik_night")
	key(KEY_W)      # he rows her in himself
	for i in 80:
		await secs(0.5)
		if Land.height(ship().x + sin(ship().yaw) * 5.0, ship().z + cos(ship().yaw) * 5.0) > -0.6 or ship().v == 0.0 and i > 12: break
	key(KEY_W, false)
	await secs(2.0)
	say("she lies %.0f m from the landing, over %.1f m" % [Vector2(ship().x, ship().z).distance_to(land), -Land.height(ship().x, ship().z)])
	Ship.leave()
	await secs(5.0)
	want(Play.S.aboard == 0, "ashore: %.1f, %.1f" % [h().p.x, h().p.z])

func _raid() -> void:
	g = RaidPlaces.middle("skarvik")
	UiRaidHud.turn()
	await secs(0.3)
	UiRaidHud.pick(0)
	await secs(8.0)
	want(Fellow.crew.size() == Hird.all().size(), "they come to him: %d" % Fellow.crew.size())
	await pic("landed", {"dist": 7.0})
	var L: Array = RaidLoot.great.duplicate()
	L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return RaidLoot.GREAT[a.k].worth > RaidLoot.GREAT[b.k].worth)
	var open := L.filter(func(q: Dictionary) -> bool: return not Wits.net.path(Vector2(h().p.x, h().p.z), Vector2(q.at.x, q.at.z)).is_empty())
	var c: Dictionary = open[0] if open else L[0]      # behind a barred door is another test (raid_doors.gd)
	Fellow.tell("with")
	want(await trek(Vector2(c.at.x, c.at.z), 1.4, 90.0), "up to the %s" % c.k)
	var t := 0.0
	while Raid.fighters().any(func(m: RaidMen) -> bool: return m.mood == "roused" and m.fights()) and t < 60.0:
		await secs(1.0)
		t += 1.0
	await trek(Vector2(c.at.x, c.at.z), 1.4, 30.0)
	want(await use("Take"), "he takes it: %s" % label())
	await secs(0.6)
	await pic("carries", {"yaw": 2.6, "dist": 4.0, "pitch": 0.15})
	var s: Dictionary = RaidSite.where_she_lies()
	want(await trek(Vector2(s.at.x, s.at.z), 3.0, 120.0), "down to the ship with it")
	want(await use("Stow"), "stowed: %s" % label())
	Fellow.tell("ship")
	await secs(6.0)
	Ship.board()
	await secs(8.0)
	want(Play.S.aboard == 3, "aboard")
	var a: float = ship().yaw + PI
	Ship.put(ship().x + sin(a) * 70.0, ship().z + cos(a) * 70.0, a)
	await secs(2.0)
	want(Raid.last.get("place") == "skarvik", "off, and it is reckoned: %s" % str(Raid.last))
	await secs(1.0)
	await pic("reckoned")
	want(Play.S.raids.has("skarvik"), "folk will have heard of it")
