extends RaidBot
## In the game itself: a raid runs at Havrestad and Tola, a thrall there, is cut loose in the middle of it (Fellow.what); and the hut on Skarvey is Skarvik's.
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 water=south bot=raid_loose
static var part := 0
func _init() -> void: lean = false

func play() -> void:
	part += 1
	await secs(1.0)
	if Waters.now != "south":
		Crossing.go("south")
		await secs(30.0)
		return
	# the hut's beach is Skarvik's
	var hut := RaidPlaces.middle("skarvey")
	await lands("skarvey")
	want(Raid.here == "skarvik", "by the hut he is at Skarvik: '%s'" % Raid.here)
	want(Raid.fighters().size() == RaidPlaces.of("skarvik").men.size() + 1 or Raid.fighters().size() == RaidPlaces.of("skarvik").night.size() + 1, "and the man of the hut is one of theirs: %d" % Raid.fighters().size())
	want(RaidLoot.chests.any(func(c: Dictionary) -> bool: return Vector2(c.at.x, c.at.z).distance_to(hut) < 14.0), "its chest too")
	want(Raid.men.any(func(m: RaidMen) -> bool: return m.here().distance_to(hut) < 16.0 and Wits.net.is_free(m.here().x, m.here().y)), "he stands by it")
	# Tola
	Play.S.day.t = 12.0
	var hv := RaidPlaces.middle("havrestad")
	Ship.helm(0)
	Ship.put(hv.x, hv.y + 400.0, 0.0)
	await secs(3.0)
	await lands("havrestad")
	h().place(Vector3(hv.x - 6.0, 0, hv.y + 20.0), 0.0)
	await secs(4.0)
	var q: Variant = Folk.by_name("Tola")
	if not want(q != null, "Tola lives there"): return
	for m: RaidMen in Raid.fighters(): m.rouse_him(false)
	Raid.roused = Raid.clock
	await secs(2.0)
	var L := Raid.men.filter(func(m: RaidMen) -> bool: return m is RaidFolk and m.who == "tola")
	if not want(L.size() == 1 and L[0].temper == "thrall", "as it wakes she has a body there"): return
	var m: RaidFolk = L[0]
	var was: Vector2 = m.here()
	await secs(4.0)
	want(m.here().distance_to(was) < 0.5, "she does not run: %.1f m" % m.here().distance_to(was))
	var left := Raid.fighters()
	for f: RaidMen in left.slice(1): Beasts.gone(f.b)
	h().place(Vector3(was.x + 1.2, 0, was.y), 0.0)
	await secs(0.3)
	look(was.x, was.y)
	var one: RaidMen = left[0]
	var offered := false
	var by := Vector2(0, 5.0)      # she is not always in the same spot, and he must have no wall between them
	for k in 8:
		by = Vector2(sin(k * TAU / 8.0), cos(k * TAU / 8.0)) * 5.0
		if not Houses.between(was.x + 1.2 + by.x, was.y + by.y, was.x + 1.2, was.y, h().p.y): break
	for i in 30:      # one with a spear stands by and looks on
		one.b.p = Vector3(was.x + 1.2 + by.x, 0, was.y + by.y)
		one.b.yaw = atan2(-by.x, -by.y)
		if one.mood == "flees" or one.mood == "yields": one.mood = "roused"      # his fellows were taken away above, and one left alone may lose heart: then she may be cut loose, rightly
		Play.S.hp = Play.max_hp()
		await step(2)
		offered = offered or label() == "Cut her loose"
	want(not offered, "not while one who bears arms looks on")
	Beasts.gone(one.b)
	h().place(Vector3(was.x + 1.2, 0, was.y), 0.0)
	await secs(0.8)
	look(was.x, was.y)
	await secs(0.3)
	await pic("tola", {"dist": 4.0})
	want(await use("Cut her loose"), "she can be cut loose: %s" % label())
	await secs(1.5)
	want(Hird.has("tola"), "she is one of his")
	want(Fellow.crew.any(func(f: Fellow) -> bool: return f.id == "tola" and f.b.alive), "and stands by him: %s" % str(Fellow.crew.map(func(f: Fellow) -> String: return f.id)))
	want(not Raid.men.any(func(o: RaidMen) -> bool: return o is RaidFolk and o.who == "tola"), "and is no longer one of theirs")
	RaidSite.souls_back()
	want(Folk.by_name("Tola") == null, "nor at her old door")
