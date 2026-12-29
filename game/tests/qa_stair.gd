extends Bot
## The Stair played on foot:   T=170 sh tools/run.sh water=north bot=qa_stair most=160 out=C:/folder [only=in,who,down,one]
## in: from Grima's hall through the mouth to the Warm Hall and on, 60 m and more: nobody is hurt, and nothing that would hurt him is near. who: the tussar at home, spoken with; what holds the
## halls below stands where it has room. down: the whole way to the foot of the trolls' own stair and up it, those who hold it kept still.

var _least := 1e9

func play() -> void:
	var only := Array((main.args.get("only", "in,who,down,one") as String).split(","))
	if h().one.get("root"): say("the start holds him: %s" % h().one.get("n", h().one.get("track", "?")))
	await until(func(): return not h().one.get("root", false), 20.0)      # a new game begins with him getting up: E is his when he stands
	if "in" in only: await _in()
	else:
		await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 6.0)
		await secs(1.0)
	if "who" in only: await _who()
	if "down" in only: await _down()
	if "one" in only: await _one()

func _foes() -> Array: return Beasts.list.filter(func(b): return b.alive and b.K.get("foe", false) and b.p.x > Land.UNDER)

func _in() -> void:
	var m: Dictionary = Cave.MOUTH
	await tp(m.out.x, m.out.z + 4.0, m.x, m.z)
	await secs(1.0)
	await pic("in_mouth", {"dist": 6.0})
	if not await use("Go in"): await go(m.x, m.z - 0.7, 0.3, 8.0, func(): return Cave.inside())
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 8.0), "he is in"): return
	var full: float = Play.S.hp
	var W: Array = Cave.path()
	var gone := 0.0
	var was := Vector2(h().p.x, h().p.z)
	for i in W.size():
		if gone > 75.0: break
		var ok: bool = await go(W[i].x, W[i].z, 1.4, 16.0, func():
			for b: Foe in _foes(): _least = minf(_least, b.p.distance_to(h().p))
			return Play.S.hp < full)
		if not want(ok, "point %d of the way reached: at %.1f, %.1f" % [i, h().p.x - Cave.AT.x, h().p.z - Cave.AT.z]): break
		gone += was.distance_to(Vector2(h().p.x, h().p.z))
		was = Vector2(h().p.x, h().p.z)
	want(gone > 60.0, "%.0f m gone from the mouth" % gone)
	want(Play.S.hp >= full, "nobody hurt him: %.0f of %.0f" % [Play.S.hp, full])
	want(_least > 24.0, "what lives below came no nearer than %.0f m" % _least)
	var woke := _foes().filter(func(b): return not b.calm() and b.st != "lurk").map(func(b): return [b.k, b.st, snappedf(b.p.distance_to(h().p), 1.0)])
	want(woke.is_empty(), "and nothing has noticed him %s" % [woke])

func _who() -> void:
	for id: String in ["Mosa", "Stokk", "Kvist", "Grastein"]:
		var q: Variant = Folk.by_name(id)
		if not want(q != null, id + " lives there"): continue
		var a: float = q.yaw if q.spot == null else q.spot.yaw
		await tp(q.x + sin(a) * 1.9, q.z + cos(a) * 1.9, q.x, q.z)
		await secs(1.5)
		want(q.fig.visible and absf(q.y - Cave.stands(q.x, q.z)) < 0.2, "%s stands on the floor at %.1f, %.1f" % [id, q.x - Cave.AT.x, q.z - Cave.AT.z])
		await pic("who_" + id.to_lower(), {"dist": 4.6, "pitch": 0.12, "yaw": 0.5})
		if label() != "Talk": say("   nothing offered: %.2f m from him, %.2f m higher, in the cave %s, talk %s, fading %s, open %s, near %s, rite %s, wall %s, fixed %s, down %s, sits %s, swims %s, root %s, aboard %s" % [q.d, h().p.y - q.y, Cave.inside(), Play.talk, UI.fading, UI.is_open(), Folk.near(h().p, h().yaw), Ch1.riting(), Houses.between(h().p.x, h().p.z, q.x, q.z, h().p.y), h().fixed, h().down, Keeps.sits(), h().swim, h().one.get("root"), Play.S.aboard])
		var L: Array = await talk()
		want(L.size() > 0, "%s speaks: %s" % [id, str(L).left(90)])
		UI.shut()
		await secs(0.4)
	var k: Variant = Folk.by_name("Kvist")
	if k:
		var at := Vector2(k.x, k.z)
		var most := 0.0
		await tp(Cave.AT.x + 2.0, Cave.AT.z + 19.0, Cave.AT.x, Cave.AT.z + 32.0)
		for i in 40:
			await secs(1.0)
			most = maxf(most, at.distance_to(Vector2(k.x, k.z)))
		want(most > 1.5, "Kvist goes to and fro: %.1f m" % most)
		await pic("who_all", {"dist": 5.0, "pitch": 0.1})
	var seen := []
	for b in _foes(): say("   %s (%s) at %.1f, %.1f, %.0f m from him" % [b.k, b.st, b.p.x - Cave.AT.x, b.p.z - Cave.AT.z, b.p.distance_to(h().p)])
	for q: Array in Stair.HELD:
		var L := _foes().filter(func(b): return b.k == q[0] and not b in seen and Vector2(b.p.x - Cave.AT.x - q[1], b.p.z - Cave.AT.z - q[2]).length() < 13.0)      # a brute strolls ten metres about his hall
		if not want(L.size() > 0, "%s %s is there" % [q[0], q[3]]): continue
		L.sort_custom(func(a_, b_): return Vector2(a_.p.x - Cave.AT.x - q[1], a_.p.z - Cave.AT.z - q[2]).length() < Vector2(b_.p.x - Cave.AT.x - q[1], b_.p.z - Cave.AT.z - q[2]).length())
		var b: Troll = L[0]
		seen.append(b)
		var high := 0.0
		var y0 := Cave.stands(b.p.x, b.p.z)
		var x: float = Cave.AT.x + q[1]                    # the room where he is set, not where he has strolled since
		var z: float = Cave.AT.z + q[2]
		while high < 12.0 and not Cave.rock(x, Cave.stands(x, z) + high + 0.1, z): high += 0.25
		var wide: float = Cave._wide_at(x, z)
		say("   %s at %.1f, %.1f: %.1f m of roof, %.1f m to the wall, %.1f over the floor" % [q[3], b.p.x - Cave.AT.x, b.p.z - Cave.AT.z, high, wide, b.p.y - y0])
		if q[0] == "brute": want(high > 3.0 and wide > 2.0, "the brute has room")
		if q[0] == "jutul": want(high > 4.0, "the lean one has room")
		if q[0] == "crawler": want(b.on_rock, "the crawler holds on to the rock")

## He goes down out of the lodger's hall by mistake: how many come for him at once, on the way and standing in the lair. The brute is left out of it.
func _one() -> void:
	for q: Array in [["lamp_red", 36.0, 60.0, 27.0, 54.0], ["lamp_ice", 63.0, 91.0, 54.0, 77.0], ["lamp_lodger", 40.0, 114.0, 49.0, 107.0], ["dark_warm", 3.0, 33.0, 13.0, 42.0], ["dark_lodger", 33.0, 112.0, 25.0, 112.0], ["way_out", 2.0, 25.0, 0.0, 14.0]]:
		for b in _foes(): b.held = true
		await tp(Cave.AT.x + q[1], Cave.AT.z + q[2], Cave.AT.x + q[3], Cave.AT.z + q[4])
		await secs(1.5)
		await pic(q[0], {"dist": 5.5, "pitch": 0.10})
	for b in _foes(): b.held = b.k == "brute"
	var C := _foes().filter(func(b): return b.k == "crawler")
	want(C.size() == 3, "three crawlers live there: %d" % C.size())
	var most := 0
	var W: Array = [Vector2(25, 112), Vector2(16, 106), Vector2(8, 102)]
	await tp(Cave.AT.x + W[0].x, Cave.AT.z + W[0].y)
	for i in W.size() + 1:
		var t := 0.0
		if i < W.size(): await go(Cave.AT.x + W[i].x, Cave.AT.z + W[i].y, 1.4, 12.0)
		else:
			while t < 24.0:
				await secs(0.5)
				t += 0.5
				Play.S.hp = 100.0
				most = maxi(most, C.filter(func(b): return not b.calm() and b.st != "lurk").size())
		most = maxi(most, C.filter(func(b): return not b.calm() and b.st != "lurk").size())
		say("   %s: %s" % ["there" if i < W.size() else "24 s in the lair", C.map(func(b): return "%s %.0f m" % [b.st, b.p.distance_to(h().p)])])
	want(most == 1, "one of them comes for him, not three: %d at the most" % most)

func _down() -> void:
	for b in _foes(): b.held = true
	var W: Array = Cave.path()
	await tp(W[2].x, W[2].z)
	var lost := []
	for i in range(3, W.size()):
		if not await go(W[i].x, W[i].z, 1.4, 20.0):
			lost.append([i, snappedf(h().p.x - Cave.AT.x, 0.1), snappedf(h().p.z - Cave.AT.z, 0.1)])
			await tp(W[i].x, W[i].z)
	want(lost.is_empty(), "the whole way down is walked %s" % [lost])
	want(Play.S.hp > 0.0, "and he lives")
