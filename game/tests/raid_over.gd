extends RaidBot
## Over the walls of a place by the rope, from without and from within, at a great many spots; hung there, let down again, struck off it:   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg hour=0.5 bot=raid_over [n=24] [out=C:/folder]
func play() -> void:
	await secs(0.5)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	want(Hook.has(), "he has a rope and a hook with him")
	var n := int(main.args.get("n", "24"))
	var spots := []
	var tall := [99.0, 0.0]
	for q: Array in RaidWall.runs:
		var c: Vector2 = (q[0] + q[1]) / 2.0
		if c.distance_to(g) > 105.0: continue
		var u := (q[1] - q[0] as Vector2).normalized().orthogonal()
		for s: float in [1.0, -1.0]:
			var p: Vector2 = c + u * s * (float(q[3]) + 0.8)
			if not Wits.net.is_free(p.x, p.y) or Houses.room_at(p.x, p.y) != null: continue
			var w: Variant = Hook.wall_at(Vector3(p.x, Land.height(p.x, p.y), p.y), atan2(-u.x * s, -u.y * s))
			if w == null: continue
			spots.append([p, c, p.distance_to(g) > c.distance_to(g)])
			tall = [minf(tall[0], q[2] - Land.height(p.x, p.y)), maxf(tall[1], q[2] - Land.height(p.x, p.y))]
	var ins: int = spots.filter(func(q: Array) -> bool: return q[2]).size()
	say("%s: %d stretches of wall, %d spots from without, %d from within, the wall %.1f to %.1f m high there" % [RaidGround.O.place, RaidWall.runs.size(), ins, spots.size() - ins, tall[0], tall[1]])
	want(ins >= 3 or not RaidSite.P.has("walls") and RaidSite.P.plan != "gate", "he can come over it in at least three places")
	if spots.is_empty(): return
	spots.shuffle()
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[2] and not b[2])
	# hung there, down again, and struck off it
	await _to(spots[0])
	if want(await use("Throw the hook up"), "he throws it"):
		await secs(0.75)
		await pic("hook_thrown", {"yaw": 0.9, "dist": 5.5})
		await secs(1.9)
		await pic("hook_up", {"yaw": 1.0, "dist": 5.0})
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 14.0)
		await secs(3.0)
		want(not Hook.on.is_empty() and Hook.on.how == "hang", "he hangs there as long as he likes")
		want(label() == "Over the wall", "and is asked: %s" % label())
		await pic("hook_hangs", {"yaw": 1.2, "dist": 5.0})
		await pic("hook_sees", {"dist": 5.9})
		key(KEY_S, true)
		await until(func() -> bool: return Hook.on.is_empty(), 6.0)
		key(KEY_S, false)
		want(h().fixed == null and h().p.y < Land.height(h().p.x, h().p.z) + 0.3, "back lets him down again")
		await use("Throw the hook up")
		await secs(2.6)
		Play.S.hp -= 5.0
		await secs(1.2)
		want(Hook.on.is_empty() and h().fixed == null and h().ground and h().p.y < Land.height(h().p.x, h().p.z) + 0.6, "struck, he loses his hold and falls")
		Play.S.hp = Play.max_hp()
	var bad := 0
	var took_ := 0.0
	for i in mini(n, spots.size()):
		var q: Array = spots[i * spots.size() / mini(n, spots.size())]
		await _to(q)
		var side: float = (Vector2(h().p.x, h().p.z) - (q[1] as Vector2)).dot(q[0] - q[1])
		var t0 := secs_played
		if not await use("Throw the hook up"):
			bad += 1
			say("no hook at %.1f, %.1f: %s" % [q[0].x - g.x, q[0].y - g.y, label()])
			continue
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 14.0)
		await use("Over the wall")
		await secs(0.35)
		if i == 1: await pic("hook_over", {"yaw": 1.2, "dist": 5.5})
		await until(func() -> bool: return Hook.on.is_empty(), 12.0)
		took_ += secs_played - t0
		var at := Vector2(h().p.x, h().p.z)
		var floor_ := maxf(Land.height(at.x, at.y), Things.slab_at(at.x, at.y, h().p.y + 0.5))
		var ok: bool = Hook.on.is_empty() and (at - (q[1] as Vector2)).dot(q[0] - q[1]) * side < 0.0 and absf(h().p.y - floor_) < 0.4
		key(KEY_W, true)
		await secs(0.5)
		key(KEY_W, false)
		await secs(0.2)
		if h().p.distance_to(Vector3(at.x, h().p.y, at.y)) < 0.3:      # nothing there holds him
			look(h().p.x + (g.x - at.x), h().p.z + (g.y - at.y))
			key(KEY_W, true)
			await secs(0.6)
			key(KEY_W, false)
			if h().p.distance_to(Vector3(at.x, h().p.y, at.y)) < 0.3: ok = false
		if not ok:
			bad += 1
			say("wrong at %.1f, %.1f: down at %.1f, %.1f, %.1f over its floor" % [q[0].x - g.x, q[0].y - g.y, at.x - g.x, at.y - g.y, h().p.y - floor_])
	want(bad == 0, "over and down on his feet in all: %d wrong of %d, %.1f s each" % [bad, mini(n, spots.size()), took_ / n])

func _to(q: Array) -> void:
	tp(q[0].x, q[0].y, q[1].x, q[1].y)
	await secs(0.3)
	look(q[1].x, q[1].y)
	h().yaw = atan2(q[1].x - q[0].x, q[1].y - q[0].y)
	await step(3)
