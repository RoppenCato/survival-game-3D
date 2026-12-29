extends Bot
## Stone under the pick (Robin, 2026-12-29): boulders small and great, crags and loose rocks are broken with real blows; what comes of it; that he comes down from what he breaks
## under his feet; that it is gone after a save and back in its days; that what does not break rings.   sh tools/run.sh bot=quarry_test [out=C:/folder pic=1]

static var leg := 0
static var broke := []
static var had := {}

func play() -> void:
	leg += 1
	if leg == 2:
		await _after()
		return
	Play.trial = true
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	Play.S.day.t = 11.0
	for b in Beasts.list: b.held = true
	var n := {}
	for id in Gather.by_id:
		var g: Dictionary = Gather.by_id[id]
		if g.k in Gather.STONE: n[g.k] = n.get(g.k, 0) + 1
	say("in the world: %s" % n)
	Play.give("stonePick", 1, true)
	hand("stonePick")
	var L := Gather.by_id.values().filter(func(g): return g.k in Gather.STONE and _fair(g))
	L.sort_custom(func(a, b): return a.size < b.size)
	for q in [["rock", 0.5], ["boulder", 0.0], ["boulder", 0.5], ["boulder", 0.97], ["crag", 0.5]]:
		var K := L.filter(func(g): return g.k == q[0])
		await _break(K[int((K.size() - 1) * q[1])])
	await _on_top(L.filter(func(g): return g.k == "boulder" and g.size > 1.8 and g.size < 2.6 and not g.off)[3])
	await _hard()
	await _stump()
	had = Play.S.gone.duplicate()
	Play.save()
	main.load_game(Play.slot)

func _fair(g: Dictionary) -> bool:
	return g.x < 2000.0 and Land.height(g.x, g.z) > 0.5 and Land.normal(g.x, g.z).y > 0.95 and Houses.room_at(g.x, g.z) == null and Gather.around(g.x, g.z, 5.0).filter(func(o): return o.k in Gather.STONE + ["tree"] and Vector2(o.x - g.x, o.z - g.z).length() < 4.0 + g.r).size() == 1

func _stand_by(g: Dictionary, a := 0.6) -> void:
	var r: float = g.r + 1.6
	await tp(g.x + sin(a) * r, g.z + cos(a) * r, g.x, g.z)
	await step(8)

func _break(g: Dictionary) -> void:
	await _stand_by(g)
	var was: int = Play.count("stone")
	var blows := 0
	var hp: float = g.hp
	var t := secs_played
	button(MOUSE_BUTTON_LEFT)
	var half := false
	while not g.off and secs_played - t < 25.0:
		await step()
		if g.hp < hp:
			blows += 1
			hp = g.hp
			if not half and g.hp <= g.max * 0.45:
				half = true
				if main.args.has("pic"):
					await secs(0.3)
					await pic("%s_%.1f_a" % [g.k, g.size], {"pitch": 0.25, "dist": 3.6, "yaw": h().yaw + 0.5})
	button(MOUSE_BUTTON_LEFT, false)
	if main.args.has("pic"):
		await secs(0.16)
		await pic("%s_%.1f_b" % [g.k, g.size], {"pitch": 0.25, "dist": 4.6, "yaw": h().yaw + 0.5})
	await until(func(): return not Gather.busy(), 4.0)
	await secs(1.2)
	var got: int = Play.count("stone") - was
	want(g.off and got == g.stones, "a %s of %.2f m broke in %d blows, %.1f s, and gave %d stone (meant %d)" % [g.k, g.size, blows, secs_played - t, got, g.stones])
	want(Tops.floor_at(g.x, g.z, 1e6) < Land.height(g.x, g.z) + 0.1, "nothing stands there any more")
	broke.append(g.id)
	if main.args.has("pic"): await pic("%s_%.1f_c" % [g.k, g.size], {"pitch": 0.25, "dist": 4.6, "yaw": h().yaw + 0.5})

func _on_top(g: Dictionary) -> void:
	var s := Tops.at(g.x, g.z)
	h().place(Vector3(g.x, Tops.floor_at(g.x, g.z, 1e6) + 0.3, g.z), 1.0)
	main.view.y = NAN
	await secs(0.6)
	var up: float = h().p.y - Land.height(g.x, g.z)
	want(h().on != null and h().on.g == g.thing.g, "he stands on a boulder, %.2f up" % up)
	button(MOUSE_BUTTON_LEFT)
	var pic_ := false
	await until(func(): return g.off or not g.k in Gather.STONE, 20.0)
	button(MOUSE_BUTTON_LEFT, false)
	if main.args.has("pic"): await pic("on_top", {"pitch": 0.2, "dist": 4.5})
	want(g.off, "and breaks it under his feet")
	await secs(1.6)
	want(h().ground and absf(h().p.y - h().floor_at(h().p.x, h().p.z)) < 0.06 and h().p.y < Land.height(h().p.x, h().p.z) + 0.3, "he has come down with it (%.2f over the ground)" % (h().p.y - Land.height(h().p.x, h().p.z)))
	broke.append(g.id)

func _hard() -> void:
	for n: String in ["cliff_1", "runestone_1", "cairn_1"]:
		if not Things.kinds.has(n): continue
		for i in Things.kinds[n].n:
			var t := Things.thing(n, i)
			var o := t.at.origin
			var f := t.at.basis.z.normalized()
			var ok := false
			for d: float in [1.2, 1.6, 2.0, 2.6, 3.2, 4.0]:
				var q := Vector2(o.x + f.x * d, o.z + f.z * d)
				if Land.height(q.x, q.y) > 0.3 and Land.normal(q.x, q.y).y > 0.9 and main.clear(q.x, q.y) and Tops.bar(Tops.at(q.x, q.y), q.x, q.y, Land.height(q.x, q.y), 0.4) <= Tops.NONE and Gather.before({"p": Vector3(q.x, Land.height(q.x, q.y), q.y), "yaw": 0.0}, atan2(-f.x, -f.z), "stonePick") == null:
					await tp(q.x, q.y, o.x, o.z)
					ok = Quarry.hard(h(), h().yaw) != null
					break
			if not ok: continue
			var was: int = Play.count("stone")
			Quarry._told = -99.0
			tap_button()
			await secs(0.5)
			if main.args.has("pic"): await pic("hard_" + n, {"pitch": 0.2, "dist": 4.0, "yaw": h().yaw + 0.6})
			await secs(0.8)
			want(Quarry._told > 0.0 and Play.count("stone") == was, "%s rings under the pick and gives nothing" % n)
			break

func tap_button() -> void:
	button(MOUSE_BUTTON_LEFT)
	await step(2)
	button(MOUSE_BUTTON_LEFT, false)

## The stump of what he felled is stood on (a birch's is a hand wide: he may land beside it).
func _stump() -> void:
	var L := Gather.by_id.values().filter(func(g): return g.k == "tree" and not g.off and g.x < 2000.0 and Land.height(g.x, g.z) > 0.5 and Land.normal(g.x, g.z).y > 0.95 and Gather.around(g.x, g.z, 5.0).filter(func(o): return o.k in Gather.STONE + ["tree"] and Vector2(o.x - g.x, o.z - g.z).length() < 4.0).size() == 1)
	var seen := {}
	for g in L:
		if seen.has(g.sp): continue
		seen[g.sp] = 1
		Gather.gone(g)
		await tp(g.x + 3.2, g.z, g.x, g.z)
		await step(5)
		look(g.x, g.z)
		key(KEY_W)
		await secs(0.12)
		tap(KEY_SPACE)
		await until(func(): return dist(g.x, g.z) < 0.25, 1.2)
		key(KEY_W, false)
		await secs(0.7)
		want(h().on != null and h().on.name.begins_with("stump") or g.sp == "birch", "he stands on the stump of a %s, %.2f up (%s)" % [g.sp, h().p.y - Land.height(g.x, g.z), h().on.name if h().on else "-"])
		if main.args.has("pic"): await pic("stump_" + g.sp, {"pitch": 0.15, "dist": 3.0, "yaw": h().yaw + 0.8})

func _after() -> void:
	await step(5)
	await idle(8.0)
	for id in broke:
		var g: Dictionary = Gather.by_id.get(id, {})
		want(g and g.off and not g.thing.shown, "what he broke is gone after the game is opened again (%s)" % (g.k if g else "unknown"))
	var g: Dictionary = Gather.by_id[broke[2]]
	Play.S.day.n += 4
	Gather.regrow(h().p)
	want(g.off, "after four days it is not back")
	Play.S.day.n += 1
	await _stand_by(g)
	Gather.regrow(h().p)
	want(g.off, "nor after five while he stands there")
	await tp(g.x + 40.0, g.z + 10.0)
	Gather.regrow(h().p)
	want(not g.off and g.hp == g.max and not g.has("cut"), "but when he is away, whole")
	want(Tops.floor_at(g.x, g.z, 1e6) > Land.height(g.x, g.z) + 0.3, "and can be stood on")
