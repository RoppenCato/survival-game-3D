extends RaidBot
## Alone in the open game: he falls in Skarvik and wakes adrift with nothing of theirs; comes again and the place knows it; the days mend it; the neighbours have heard.
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=raid_alone
static var part := 0
func _init() -> void: lean = false

func _off(m := 130.0) -> void:
	main.hero.place(RaidSite.where_she_lies().at, 0.0)
	await secs(0.5)
	Ship.board()
	await secs(8.0)
	var a: float = atan2(Ship.at().x - RaidSite.at.x, Ship.at().z - RaidSite.at.y)
	Ship.put(Ship.at().x + sin(a) * m, Ship.at().z + cos(a) * m, a)
	await secs(1.5)

func play() -> void:
	part += 1
	await secs(2.0)
	if part == 1:
		Ship.at().lie(false)
		main.hero.place(Vector3(RaidSite.where_she_lies().at), 0.0)
		await secs(0.5)
		Ship.board()
		await secs(8.0)
		Crossing.go("south")
		await secs(30.0)
		want(false, "he comes to the south")
		return
	want(Waters.now == "south" and Ship.at() != null, "in the south, in his ship")
	Play.S.day.t = 12.0
	await lands("skarvik")
	var had: int = Play.count("silver")
	var c: Array = RaidLoot.chests.filter(func(q: Dictionary) -> bool: return q.in.has("silver"))
	if not want(c.size() > 0, "there is silver to be found"): return
	var n: int = c[0].in.silver
	RaidLoot.open(c[0])
	await secs(1.0)
	want(Play.count("silver") == had + n, "he has their silver: %d and %d" % [had, n])
	RaidLoot.stowed(RaidLoot.great[0])
	Play.S.hp = 0.0
	Play.die()
	await secs(9.0)
	want(not h().down and Play.S.hp > 30.0, "he wakes with %.0f" % Play.S.hp)
	want(Play.S.aboard == 3, "at the helm")
	want(dist(RaidPlaces.middle("skarvik").x, RaidPlaces.middle("skarvik").y) > 130.0, "%.0f m from them" % dist(RaidPlaces.middle("skarvik").x, RaidPlaces.middle("skarvik").y))
	want(Play.count("silver") == had and Ship.at().rec.get("loot", []).is_empty(), "with nothing of theirs: %d silver, %s" % [Play.count("silver"), str(Ship.at().rec.get("loot", []))])
	want(Raid.here != "skarvik" and Raid.men.all(func(m: RaidMen) -> bool: return m.mood in ["calm", "asleep"]), "and nobody after him: '%s' %d" % [Raid.here, Raid.men.size()])      # Skarvey lies close by, and may be near enough to be awake to him
	want(Raid.last.how == "fell" and not Play.S.get("raids", {}).has("skarvik"), "it was no raid folk will tell of: %s" % str(Raid.last))
	want(Play.S.guarded.skarvik.gone.is_empty(), "the place has its own again: %s" % str(Play.S.guarded.skarvik))
	# the same day: they are on their guard
	Ship.put(Ship.at().x + 400.0, Ship.at().z, 0.0)
	await secs(2.0)
	await lands("skarvik")
	want(RaidLoot.great.size() == RaidPlaces.whole("skarvik").great.size(), "everything stands where it stood: %d" % RaidLoot.great.size())
	var dead: int = Raid.fighters().size()
	Raid.fighters()[0].b.hurt(999.0, h().p, 1.0, {})
	await secs(1.0)
	RaidLoot.stowed(RaidLoot.great[0])
	var k := RaidLoot.great.size()
	await _off()
	want(Raid.last.how == "away" and Play.S.raids.skarvik.n == 1, "away with a thing of theirs: %s" % str(Play.S.get("raids")))
	Ship.put(Ship.at().x + 400.0, Ship.at().z, 0.0)
	await secs(2.0)
	await lands("skarvik")
	want(RaidLoot.great.size() == k - 1, "it is gone when he comes again: %d of %d" % [RaidLoot.great.size(), k])
	want(Raid.fighters().size() == dead - 1, "and one man fewer: %d of %d" % [Raid.fighters().size(), dead])
	want(Play.S.guarded.has("vesterborg") and Play.S.guarded.vesterborg.has("word"), "word of it has come to Vesterborg: %s" % str(Play.S.guarded.get("vesterborg")))
	want(not Play.S.guarded.has("skarvey"), "the hut on Skarvey is no place of its own")
	Play.save()
	await _off()
	Ship.put(Ship.at().x + 400.0, Ship.at().z, 0.0)
	Play.S.day.n = int(Play.S.day.n) + RaidSite.MENDS + 1
	await secs(2.0)
	await lands("skarvik")
	want(RaidLoot.great.size() == k and Raid.fighters().size() == dead, "after %d days it is whole again: %d things, %d men" % [RaidSite.MENDS + 1, RaidLoot.great.size(), Raid.fighters().size()])
