extends "res://tests/qa_south.gd"
## The north walked as a player walks it (Roy): from the landing to the hearth of every house and back out into the lane by the folk's own way-finder, then every path over the island from its beginning to its end, Hrafn on Vrakey
## spoken with; and where he is held up.   GODOT="--fixed-fps 60" L=600 W=480 H=270 T=590 sh tools/run.sh water=north bot=qa_north most=280 out=C:/folder [only=town,ways,fellows,hrafn,berth,isles]
## berth: a knarr by the long jetty floats, and he steps out of her on to its boards. isles: what the map calls the water by each island, what he reads when he lands, and the chest on Kobbey.
const LANDING := Vector2(-26.0, 14.0)

func play() -> void:
	if not want(Waters.now == "north", "the north stands"): return
	var only := Array((main.args.get("only", "town,ways,fellows,hrafn,berth,isles") as String).split(","))
	await secs(4.0)
	if main.args.has("hour"): Play.S.day.t = float(main.args.hour)
	if "town" in only: await _town()
	if "ways" in only:
		for q: Array in JSON.parse_string(FileAccess.get_file_as_string("res://data/north/ways.json")): await _path(q[0], q[1])
	if "fellows" in only: await _fellows()
	if "hrafn" in only: await _hrafn()
	if "berth" in only: await _berth()
	if "isles" in only: await _isles()

func _town() -> void:
	Play.S.day.t = 11.0
	await tp(LANDING.x, LANDING.y, 5.0, -40.0)
	var v: Folk.Place = Folk._places[0]
	await until(func(): return v.laid, 20.0)
	var net := v.net
	var no := []
	var held := []
	var gone := 0
	var L_ := Village.doors.filter(func(d): return Vector2(d.x - 10.0, d.z + 40.0).length() < 130.0)
	if main.args.has("house"):      # house="-75,17;70,-4": only those, [times=5] times
		var at := Array((main.args.house as String).split(";")).map(func(q): return Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
		L_ = L_.filter(func(d): return at.any(func(q): return q.distance_to(Vector2(d.x, d.z)) < 1.2))
		var one := L_.duplicate()
		for i in int(main.args.get("times", "5")) - 1: L_.append_array(one)
	for d: Village.Door in L_:
		var o := Vector2(sin(d.a), cos(d.a))
		var name_ := "%s %s (%.0f, %.0f)" % [d.lot.id, d.lot.get("name", ""), d.x, d.z]
		var L := net.path(Vector2(h().p.x, h().p.z), Vector2(d.x, d.z) - o * 1.7)
		if L.is_empty():
			no.append(name_)
			continue
		L.append(Vector2(d.x, d.z) + o * 1.6)      # and out again
		var ok := true
		for i in range(1, L.size()):
			if not await go(L[i].x, L[i].y, 0.55, 5.0 + 0.6 * L[i].distance_to(L[i - 1])):
				ok = false
				held.append("%s: at %.1f, %.1f on the way to %.1f, %.1f" % [name_, h().p.x, h().p.z, L[i].x, L[i].y])
				_tell(name_)
				say("      its door at %.2f, %.2f turned %.2f stands %.2f open; he looks %.2f, goes %s, ground %s; walls %s" % [d.x, d.z, d.a, d.open, h().yaw, h().v, h().ground, Things.walls_near(h().p.x, h().p.z).filter(func(w): return Geometry2D.get_closest_point_to_segment(Vector2(h().p.x, h().p.z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(h().p.x, h().p.z)) < 0.9)])
				say("      by him: %s" % [Folk.list.filter(func(q): return Vector2(q.x - h().p.x, q.z - h().p.z).length() < 3.5 or Vector2(q.x - d.x, q.z - d.z).length() < 2.5).map(func(q): return "%s %.1f, %.1f %s" % [q.n, q.x, q.z, q.st])])
				break
		if ok: gone += 1
		else: await tp(d.x + o.x * 1.6, d.z + o.y * 1.6)
	want(no.is_empty(), "there is a way to every house %s" % [no])
	want(held.is_empty(), "%d houses walked into and out of; held up: %s" % [gone, held])

func _berth() -> void:
	Play.S.day.t = 12.0
	await tp(12.0, 2.0, 12.0, 14.0)
	await secs(1.0)
	await pic("berth_free", {"dist": 9.0, "pitch": 0.35, "yaw": 0.0})
	for kind: String in ["karve", "knarr"]:
		var r := Fleet.add(kind)
		r.merge({"x": 200.0, "z": 300.0, "yaw": 0.0, "water": "north"}, true)
		var c := Ship.it._out(r)
		Ship.hand(c)
		Ship.set_at(c, 10.8 - c.K.half.y, 7.6, PI)
		await secs(3.0)
		want(c.on < 0.004 and absf(c.x - 10.8 + c.K.half.y) < 0.6, "a %s floats in the berth by the long jetty (%.2f of her aground, at %.1f, %.1f)" % [kind, c.on, c.x, c.z])
		await tp(12.0, 6.0, 9.0, 8.0)
		await secs(1.0)
		Ship.board(c)
		if not want(await until(func(): return Play.S.aboard, 8.0), "he is aboard the " + kind): return
		await secs(2.5)
		await pic("berth_" + kind, {"dist": 13.0, "pitch": 0.25, "yaw": 0.6})
		for k in 8:
			tap(KEY_E)
			await secs(2.0)
			if not Play.S.aboard: break
		var on := Build.deck(h().p.x, h().p.z, 1.6) > 0.3
		want(not Play.S.aboard and h().ground and not h().swim, "and out of the %s at %.1f, %.1f, %s" % [kind, h().p.x, h().p.z, "on the boards" if on else "on the beach"])
		Ship.set_at(c, 200.0, 300.0, 0.0)
		await secs(0.5)

	# a jetty laid where a ship of his lay in an older save: she comes out beside it
	var old := Fleet.add("karve")
	old.merge({"x": 41.9, "z": 17.0, "yaw": 0.28, "water": "north", "laid": Keels.DONE}, true)
	want(Things.slab_at(41.9, 17.0, 1.6) > 0.1, "a jetty stands at 41.9, 17.0")
	Ship.it._afloat()
	var c: Ship.Craft = Ship.craft(int(old.id))
	await secs(2.0)
	want(Things.slab_at(c.x, c.z, 1.6) < 0.1 and c.on < 0.004, "the ship under it lies free of it, %.1f m from there (%.2f of her aground)" % [Vector2(c.x - 41.9, c.z - 17.0).length(), c.on])

func _isles() -> void:
	for q: Array in JSON.parse_string(main.args.get("isles", '[["Vrakey", 475, 490], ["Kobbey", -300, 490], ["Vardey", 690, 112]]')):
		var l: Variant = Land.land_at(q[1], q[2])
		if not want(l != null and l.info.get("name") == q[0], "%s is where the test looks for it (%s)" % [q[0], l.info.get("name") if l else null]): continue
		var bad := []
		var n := 0
		for i in 24:
			var d := Vector2(sin(i * PI / 12.0), cos(i * PI / 12.0))
			var r := 4.0
			while Land.shore_on(l, q[1] + d.x * r, q[2] + d.y * r) > 0.0 and r < 400.0: r += 2.0
			for off: float in [6.0, 14.0, 24.0]:      # in the shallows round it, before he lands
				var p := Vector2(q[1], q[2]) + d * (r + off)
				if Land.isles.any(func(o): return o != l and Land.shore_on(o, p.x, p.y) > Land.shore_on(l, p.x, p.y)): continue
				n += 1
				var got: Variant = UiChart.isle_at(p.x, p.y)
				if got == null or got.get("name", got.get("info", {}).get("name", "")) != q[0]: bad.append([snappedf(p.x, 1.0), snappedf(p.y, 1.0), got.get("name") if got else null])
		want(bad.is_empty() and n > 20, "the water round %s has its name on the map in %d places %s" % [q[0], n, bad.slice(0, 4)])
	await tp(452.0, 500.0)
	await secs(9.0)
	tap(KEY_M)
	await secs(1.5)
	await pic("map_vrakey")
	UI.shut()
	await secs(0.5)
	var b: Array = Things.chests.filter(func(c): return c.has("in"))
	if not want(b.size() == 1, "one chest in the north was left with something in it: %d" % b.size()): return
	var a: float = b[0].a
	await tp(b[0].x + sin(a) * 1.5, b[0].z + cos(a) * 1.5, b[0].x, b[0].z)
	await secs(1.0)
	want(await use("Open the chest"), "the chest on Kobbey opens")
	await secs(1.0)
	await pic("chest")
	var L: Array = Play.chest(Play.chest_id(b[0])).filter(func(s): return s != null)
	want(L.size() == b[0]["in"].size() and L.all(func(s): return int(b[0]["in"][s.it]) == int(s.n)), "with what was laid in it: %s" % [L])
	for i in 12: Play.chest(Play.chest_id(b[0]))[i] = null
	UI.shut()
	await secs(0.5)
	want(Play.chest(Play.chest_id(b[0])).all(func(s): return s == null), "taken once, it stays empty")

func _hrafn() -> void:
	var q: Variant = Folk.by_name("Hrafn")
	if not want(q != null, "Hrafn is by the wreck"): return
	await tp(q.x + sin(q.post.yaw) * 1.8, q.z + cos(q.post.yaw) * 1.8, q.x, q.z)
	await secs(3.0)
	want(q.fig.visible and q.sits, "he sits there")
	await pic("hrafn", {"dist": 5.0, "pitch": 0.12, "yaw": 0.6})
	var L: Array = await talk()
	want(L.size() > 0, "he speaks: %s" % [L])
	want(Hird.has("hrafn"), "and comes along")
	await secs(0.5)
	want(Folk.by_name("Hrafn") == null, "nobody sits there any more")

## A path up a mountain: as _walk, and where he comes off it is told: which point, how far beside it he was, how much lower, and how the ground falls away there 1, 2, 3, 4 and 6 m out.
func _path(name_: String, L: Array) -> void:
	await tp(L[0][0], L[0][1], L[1][0], L[1][1])
	var i := 0
	var t := 0.0
	var off := []
	var was := Vector3.ZERO
	var idle := 0.0
	key(KEY_W)
	while i < L.size() - 1 and t < 200.0:
		while i < L.size() - 1 and dist(L[i][0], L[i][1]) < 4.0: i += 1
		look(L[i][0], L[i][1])
		await step(3)
		t += F * 3
		var j := i
		for k in range(maxi(0, i - 4), i + 1): if dist(L[k][0], L[k][1]) < dist(L[j][0], L[j][1]): j = k
		if h().p.distance_to(was) > 0.3: idle = 0.0
		else: idle += F * 3
		was = h().p
		if idle > 3.0 and idle < 3.06: say("   he stands still at %.1f, %.1f (%.1f s): view %.2f, meant %.2f, speed %.2f, ground %s, one %s, folk %s, solids %s" % [h().p.x, h().p.z, t, main.view.yaw, atan2(L[i][0] - h().p.x, L[i][1] - h().p.z), h().speed, h().ground, h().one, Folk.list.filter(func(q): return Vector2(q.x - h().p.x, q.z - h().p.z).length() < 6.0).map(func(q): return "%s %s %.1f, %.1f" % [q.n, q.st, q.x, q.z]), Things.near(h().p.x, h().p.z).filter(func(q): return Vector2(q[0] - h().p.x, q[1] - h().p.z).length() < q[2] + 1.2)])
		var low: float = Land.height(L[j][0], L[j][1]) - h().p.y
		if low > 2.5:
			var n := Vector2(h().p.x - L[j][0], h().p.z - L[j][1]).normalized()
			off.append([L[j], snappedf(dist(L[j][0], L[j][1]), 0.1), snappedf(low, 0.1), [1.0, 2.0, 3.0, 4.0, 6.0].map(func(m): return snappedf(Land.height(L[j][0] + n.x * m, L[j][1] + n.y * m) - Land.height(L[j][0], L[j][1]), 0.1))])
			i = mini(i + 1, L.size() - 2)
			await tp(L[i][0], L[i][1], L[i + 1][0], L[i + 1][1])
			key(KEY_W)
	key(KEY_W, false)
	await step(2)
	if i < L.size() - 1: say("   he stands at %.1f, %.1f, on his way to %s; the clock %.1f, life %.0f, down %s; near him %s" % [h().p.x, h().p.z, L[i], Play.S.day.t, Play.S.hp, h().down, Beasts.list.filter(func(b): return b.alive and b.p.distance_to(h().p) < 40.0).map(func(b): return "%s %s %.0f m" % [b.k, b.st, b.p.distance_to(h().p)])])
	want(off.is_empty() and i >= L.size() - 1, "%s: %d m in %.0f s; came off it %s" % [name_, L.size() * 3, t, off])

## Those who may join him in the town: Skuli asks by himself, Hervor when he has met the thing on the snow.
func _fellows() -> void:
	Play.S.day.t = 11.0
	await tp(LANDING.x, LANDING.y, 5.0, -40.0)
	await until(func(): return Folk._places[0].laid, 20.0)
	for id: String in ["Skuli", "Hervor"]:
		var q: Variant = Folk.by_name(id)
		if not want(q != null, id + " is in the town"): continue
		say("   %s at %.1f, %.1f, %s, his house %s, his bed %s" % [id, q.x, q.z, q.st, q.home.get("name", "-") if q.home else null, q.bed != null])
		Folk.put(id, 10.0 if id == "Skuli" else 26.0, -37.5 if id == "Skuli" else -20.0, 0.0)
		await tp(q.x, q.z + 1.6, q.x, q.z)
		await secs(1.0)
		for i in 5:      # he goes about his day, and has walked on before one has turned to him
			Folk.put(id, h().p.x, h().p.z - 1.6, 0.0)
			look(q.x, q.z)
			await secs(0.6)
			if Folk.near(h().p, h().yaw) == q: break
		var L: Array = await talk()
		want(L.size() > 0, "%s speaks: %s" % [id, L])
