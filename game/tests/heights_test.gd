extends Bot
## The high place of every island (heights.gd):   T=110 sh tools/run.sh [water=south] bot=heights_test most=105 out=C:/folder [l=0,3] [only=walk|once|saved|cost] [pic=1]
## walk: from the shore where a boat lands up to it on his own feet, by the keys; there the island comes out on the map, all of it and nothing of any other. once: not again; not from a boat, by a hunter or in the air; what he
## looks at is marked, two at the most. saved: all of it is there when the game is opened again, and in a game from before the mountain counts as climbed. cost: what the things far off take, with and without them turn about,
## so that it holds on a busy card. Saves go to user://trial_saves, never the player's own.

static var leg := 0
static var was := {}

func play() -> void:
	leg += 1
	if leg > 1:
		await _again()
		return
	Play.trial = true
	DirAccess.make_dir_recursive_absolute(Play.folder())
	await until(func(): return not h().one.get("root", false), 20.0)
	h().one = {}
	h().fixed = null
	if Waters.at_home(): Play.S.q = "east"
	Play.S.day.t = 11.0
	Play.S.name = "Leif"
	await step(5)
	var only: String = main.args.get("only", "walk,once,saved")
	var ids: PackedStringArray = str(main.args.get("l", "")).split(",", false)
	want(Heights.high.size() == Data.home().lands.size(), "%d high places for %d islands" % [Heights.high.size(), Data.home().lands.size()])
	for i in Data.home().lands.size(): want(Heights.high.any(func(q): return int(q.l) == i), "%s has its place" % Data.home().lands[i].get("name", "?"))
	for q: Dictionary in Heights.high:
		if ids.is_empty() or str(int(q.l)) in ids:
			if "walk" in only: await _walk(q)
			await _there(q)
	if "once" in only: await _once()
	if "cost" in only: await _cost(Heights.high.filter(func(q): return ids.is_empty() or str(int(q.l)) in ids)[0])
	if "saved" in only: await _save()

func _name(q: Dictionary) -> String: return "%d %s" % [q.l, Heights._name(int(q.l))]

## The beasts are sent home: this is about the way, not about who lives on it.
func _peace() -> void:
	for b: Foe in Beasts.list:
		if Vector2(b.p.x - h().p.x, b.p.z - h().p.z).length() < 60.0: b.p.y = Land.height(b.p.x, b.p.z)
	Play.S.hp = 100.0

func _walk(q: Dictionary) -> void:
	var W: Array = q.way
	await tp(W[0][0], W[0][1], W[1][0], W[1][1])
	want(q.has("town") or Land.coast(W[0][0], W[0][1]) < 14.0, "%s: the way begins %.0f m from the water" % [_name(q), Land.coast(W[0][0], W[0][1])])
	var t := secs_played
	var stuck := 0
	for i in range(1, W.size()):
		_peace()
		if not await go(W[i][0], W[i][1], 1.6 if i < W.size() - 1 or q.mark == "varde" else 2.6, 14.0):
			stuck += 1
			say("   stuck at %s on the way to %s" % [h().p, W[i]])
			if stuck > 2: break
	want(stuck == 0 and dist(q.x, q.z) < 4.6, "%s: up there after %.0f s, %.1f m from the %s, stuck %d times" % [_name(q), secs_played - t, dist(q.x, q.z), q.mark, stuck])

## He stands there, with an empty map: what of it comes out?
func _there(q: Dictionary) -> void:
	var P: Array = q.way[-1]
	if dist(q.x, q.z) > 4.6: await tp(P[0], P[1], q.x, q.z)
	var stood: Vector3 = h().p
	await secs(0.6)
	want(h().ground and h().p.distance_to(stood) < 1.5, "%s: he stands there (%.1f m, slid %.2f)" % [_name(q), h().p.y, h().p.distance_to(stood)])
	Play.S.high.erase(Heights.key(q))
	if Waters.at_home() and q.mark == "varde": Play.S.c1.erase("look")
	Heights._at = -1
	Heights._t = 0.0
	UiChart._seen.fill(0)
	UiChart._at = UiChart.here()
	_peace()
	if Fight.hunted(): say("   somebody hunts him there")
	UI.cards = []
	UI.speech(null)
	await until(func(): return Play.S.high.has(Heights.key(q)), 8.0)
	if not want(Play.S.high.has(Heights.key(q)), "%s: found by itself" % _name(q)):
		say("   ground %s, down %s, fixed %s, heavy %s, aboard %s, talk %s, raid %s, coast %.1f, hunted %s" % [h().ground, h().down, h().fixed, h().heavy, Play.S.aboard, Play.talk != null, Raid.here, Land.coast(h().p.x, h().p.z), Fight.hunted()])
	want(UI.cards.size() > 0 or not UI.said.is_empty() or Heights.words(q) == "", "%s: \"%s\"" % [_name(q), Heights.words(q)])
	var l: Land.Isle = Land.isles[int(q.l)]
	if q.mark == "varde" and Waters.at_home(): want(Tasks.have("lookout") == 1, "and it counts for the small quest that asks whether he has been there")
	var none := 0
	var all := 0
	var others := {}
	for j in range(0, UiChart.SQUARES * 2):
		for i in range(0, UiChart.SQUARES * 2):
			var x := UiChart.SEEN0.x + (i + 0.5) * UiChart.SQUARE / 2.0
			var z := UiChart.SEEN0.y + (j + 0.5) * UiChart.SQUARE / 2.0
			if x >= l.x0 and z >= l.z0 and x <= l.x1 and z <= l.z1 and Land.shore_on(l, x, z) > 1.0:
				all += 1
				if not UiChart.seen(x, z): none += 1
				continue
			if not UiChart.seen(x, z): continue
			var o := Land.land_at(x, z)
			if o and o != l and Land.isles.find(o) < Data.home().lands.size() and Land.shore_on(o, x, z) > 1.0 and not _both(l, x, z): others[o.id] = others.get(o.id, 0) + 1
	want(all > 20 and none <= all * 0.004, "%s: all of it on the map (%d of %d places not)" % [_name(q), none, all])
	want(others.values().all(func(n): return n < 3), "%s: and nothing of another %s" % [_name(q), others if others else ""])      # two half squares: a sliver where two shores all but meet
	var sea := 0
	for k in UiChart.SQUARES * UiChart.SQUARES:
		if UiChart._seen[k] <= 118: continue
		var x := UiChart.SEEN0.x + (k % UiChart.SQUARES + 0.5) * UiChart.SQUARE
		var z := UiChart.SEEN0.y + (k / UiChart.SQUARES + 0.5) * UiChart.SQUARE
		if Land.coast(x, z) < -UiChart.SQUARE * 1.8: sea += 1
		if sea == 1 and Land.coast(x, z) < -UiChart.SQUARE * 1.8: say("   sea at %.0f, %.0f: %.1f m out" % [x, z, -Land.coast(x, z)])
	want(sea == 0, "%s: nor of the open sea (%d squares)" % [_name(q), sea])
	if main.args.has("pic"):
		var s: Dictionary = Heights.sights[int(q.see[0])]
		look(s.x, s.z)
		await secs(1.8)
		await pic("at%d" % q.l)
		tap(KEY_M)
		await secs(0.5)
		await pic("map%d" % q.l)
		tap(KEY_M)
		await secs(0.3)

## Whether some of this island lies in the same square of the map: where two islands all but touch, one is not shown without the edge of the other.
func _both(l: Land.Isle, x: float, z: float) -> bool:
	var a := (Vector2(x, z) - UiChart.SEEN0) / UiChart.SQUARE
	for i in 25:
		var q := UiChart.SEEN0 + (a.floor() + Vector2(i % 5 + 0.5, i / 5 + 0.5) / 5.0) * UiChart.SQUARE
		if q.x > l.x0 and q.y > l.z0 and q.x < l.x1 and q.y < l.z1 and Land.shore_on(l, q.x, q.y) > 4.0: return true
	return false

func _once() -> void:
	var q: Dictionary = Heights.high[0]
	var P: Array = q.way[-1]
	var k := Heights.key(q)
	await tp(P[0], P[1], q.x, q.z)
	await secs(0.5)
	_peace()
	await until(func(): return Play.S.high.has(k), 6.0)
	# not a second time
	await tp(q.way[0][0], q.way[0][1])
	await secs(0.5)
	want(Heights._at < 0, "he has gone from there")
	UiChart._seen.fill(0)
	UI.cards = []
	await tp(P[0], P[1], q.x, q.z)
	UiChart._seen.fill(0)
	UiChart._at = UiChart.here()
	await secs(1.0)
	want(not UiChart._seen.has(255) and UI.cards.is_empty(), "and nothing is said or shown the second time")
	# what he looks at
	var L: Array = q.see.filter(func(n): return not Heights.sights[int(n)].k in ["boat", "mountain"])
	want(Heights.clues().is_empty() or main.args.has("pic"), "nothing is marked before he has looked")
	for n in L:
		var s: Dictionary = Heights.sights[int(n)]
		look(s.x, s.z)
		await secs(2.2)
	want(Heights.clues().size() == mini(L.size(), Heights.MOST), "he looked at %d things far off, %d are marked" % [L.size(), Heights.clues().size()])
	want(UiChart.living().filter(func(o): return o.get("news", false)).size() >= Heights.clues().size(), "and they are on the map")
	if L.size():
		var c: Dictionary = Heights.clues()[0]
		UiChart.find(Vector2(c.x, c.z), 6.0)
		want(Heights.clues().all(func(o): return o.x != c.x or o.z != c.z), "gone when he has been there")
	# not in every state
	want(Heights._may(h()), "standing there he may")
	for w: String in ["swim", "ground"]:
		var had: Variant = h().get(w)
		h().set(w, not had)
		want(not Heights._may(h()), "not %s" % ("swimming" if w == "swim" else "in the air"))
		h().set(w, had)

func _cost(q: Dictionary) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	await tp(q.way[-1][0], q.way[-1][1], q.x, q.z)
	var s: Dictionary = Heights.sights[int(q.see[0])]
	look(s.x, s.z)
	var card := [[], []]
	var code := [[], []]
	for hour: float in [11.0, 23.0]:
		Play.S.day.t = hour
		await secs(2.0)
		for round_ in 24:
			var on := round_ % 2 == 1
			Sights.it.visible = on
			for i in 40:
				await get_tree().process_frame
				var u := Time.get_ticks_usec()
				main.step(0.012)
				Sights.it.visible = on
				if i > 8:
					code[int(on)].append((Time.get_ticks_usec() - u) / 1000.0)
					card[int(on)].append(RenderingServer.viewport_get_measured_render_time_gpu(id))
		for L: Array in card + code: L.sort()
		var u := Time.get_ticks_usec()
		for i in 500:
			Heights.tick(0.012)
			Sights.tick(0.012)
		say("%s at %.0f: the card %.2f ms without what is seen far off, %.2f with it; our own code %.3f ms a frame of %.1f; %.2f million triangles" % [_name(q), hour, card[0][card[0].size() / 2], card[1][card[1].size() / 2], (Time.get_ticks_usec() - u) / 500000.0, code[1][code[1].size() / 2], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])
		card = [[], []]
		code = [[], []]
	Sights.it.visible = true

func _save() -> void:
	for q: Dictionary in Heights.high:
		if not Play.S.high.has(Heights.key(q)):
			await tp(q.way[-1][0], q.way[-1][1], q.x, q.z)
			await until(func():
				_peace()
				return Play.S.high.has(Heights.key(q)), 5.0)
	want(Play.S.high.size() == Heights.high.size(), "he has been at all %d" % Heights.high.size())
	var first: Dictionary = Heights.high[0]      # and has looked at something from the first
	await tp(first.way[-1][0], first.way[-1][1], first.x, first.z)
	await secs(0.5)
	UiChart._seen.fill(0)
	for n in first.see:
		look(Heights.sights[int(n)].x, Heights.sights[int(n)].z)
		await secs(2.0)
	if Heights.clues().is_empty(): say("!! not so: something he looked at is marked: at %d, long %s, had %s, eye free %s" % [Heights._at, Heights._long, Play.S.high.get(Heights.key(first)), main.free_eye])
	UiChart.reveal(Land.isles[int(first.l)])
	UiChart._at = UiChart.here()
	was = {"high": Play.S.high.duplicate(true), "seen": UiChart.fog_text(), "clues": Heights.clues().size(), "water": Waters.now, "trees": Things.grow.size()}
	Play.save()
	say("saved; opened again")
	main.load_game(Play.slot)

func _again() -> void:
	await until(func(): return not h().one.get("root", false), 20.0)
	await step(5)
	want(Waters.now == was.water, "opened again in the %s" % Waters.now)
	want(JSON.stringify(Play.S.high) == JSON.stringify(was.high), "the places he has been to: %d" % Play.S.high.size())
	want(Heights.high.all(func(q): return Heights.been(q)), "each counts as found")
	want(Heights.clues().size() == was.clues, "%d question marks" % was.clues)
	want(Things.grow.size() == was.trees, "as many trees stand (%d, %d)" % [Things.grow.size(), was.trees])
	want(UiChart.fog_text().get_slice("|", 0) == was.seen.get_slice("|", 0) or _fewer(was.seen) == 0, "the map is as it was (%d squares gone)" % _fewer(was.seen))
	if Waters.at_home():      # a game from before the high places: he looked out from the mountain once
		Play.S.high = {}
		Play.S.c1.look = 1
		var top: Dictionary = Heights.high.filter(func(q): return q.mark == "varde")[0]
		want(Heights.been(top) and not Heights.been(Heights.high[0]), "in an old game the mountain is climbed, the others not")

func _fewer(text: String) -> int:
	var a := UiChart.spread(text.get_slice("|", 0))
	var n := 0
	for k in a.size(): if a[k] > 118 and UiChart._seen[k] <= 118: n += 1
	return n
