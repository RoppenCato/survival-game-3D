extends RaidBot
## Up on the walls of a place by the rope, at every beam there is: thrown, climbed, hung there, over the edge, and he stands on top; down again on either side; struck off it, cut down, let go.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg bot=raid_over n=24 out=C:/folder [all=1: the beams of the whole south, wherever they are]
func play() -> void:
	await secs(0.5)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	want(Hook.has(), "he has a rope and a hook with him")
	var L: Array = Hook.spots if main.args.has("all") else Hook.spots.filter(func(s: Dictionary) -> bool: return Vector2(s.o.x, s.o.z).distance_to(g) < 112.0)
	var highs := Hook.spots.map(func(s: Dictionary) -> float: return s.o.y - s.foot)
	say("%d beams in the south, %d of them on walls of stone; the walk %.1f to %.1f m over the ground; %d here, %d with a way down within" % [Hook.spots.size(), Hook.spots.filter(func(s: Dictionary) -> bool: return not s.wood).size(), highs.min(), highs.max(), L.size(),
		L.filter(func(s: Dictionary) -> bool: return s.within != null).size()])
	for id: String in RaidPlaces.ids(): say("   %s: %d" % [id, Hook.spots.filter(func(s: Dictionary) -> bool: return Vector2(s.o.x, s.o.z).distance_to(RaidPlaces.middle(id)) < 112.0).size()])
	want(L.size() >= 3 or not RaidSite.P.has("walls") and RaidSite.P.plan != "gate", "he can come over it in at least three places")
	if L.is_empty(): return
	var s: Dictionary = L[0]
	await _to(s, 4.5)
	await pic("hook_seen", {"dist": 5.9})
	if want(await use("Throw the hook"), "he throws it: '%s'" % label()):
		for i in 5:
			await secs(0.16)
			await pic("hook_a%d" % i, {"yaw": 0.9, "dist": 6.0})
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "up", 5.0)
		await secs(0.8)
		await pic("hook_up", {"yaw": 1.0, "dist": 4.5})
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 14.0)
		await secs(3.0)
		want(not Hook.on.is_empty() and Hook.on.how == "hang", "he hangs there as long as he likes")
		want(label() == "Climb up", "and is asked: %s" % label())
		await pic("hook_hangs", {"yaw": 1.2, "dist": 5.0})
		await pic("hook_sees", {"dist": 5.9})
		key(KEY_S, true)
		await until(func() -> bool: return Hook.on.is_empty(), 8.0)
		key(KEY_S, false)
		want(h().fixed == null and absf(h().p.y - s.foot) < 0.3, "back lets him down again: %.1f over the ground" % (h().p.y - s.foot))
		want(label() == "Climb the rope", "the rope hangs there still: %s" % label())
		await use("Climb the rope")
		await secs(1.6)
		var hp := Play.S.hp as float
		Fight.heal_to(hp - 5.0)
		await secs(2.4)
		want(Hook.on.is_empty() and h().fixed == null and h().ground and absf(h().p.y - s.foot) < 0.4 and Play.S.hp >= hp - 5.1, "struck, he slides down and is not hurt by it: hp %.0f" % Play.S.hp)
		await use("Climb the rope")
		await secs(1.6)
		key(KEY_SPACE, true)
		await step(2)
		key(KEY_SPACE, false)
		await secs(2.0)
		want(Hook.on.is_empty() and h().ground and absf(h().p.y - s.foot) < 0.4, "space lets go of it")
		await use("Climb the rope")
		await secs(1.4)
		Hook.cut()
		await secs(2.0)
		want(Hook.on.is_empty() and Hook.hung.is_empty() and h().ground and absf(h().p.y - s.foot) < 0.4 and not h().down, "cut from above, he falls and lives")
	var bad := 0
	var took_ := 0.0
	var n := mini(int(main.args.get("n", "24")), L.size())
	for i in n:
		s = L[i * L.size() / n]
		await _to(s, 3.0)
		var t0 := secs_played
		if not await use("Throw the hook"):
			bad += 1
			var f := Hook._foot(s, "out")
			say("no hook at %.1f, %.1f: '%s'; he is at %.1f, %.1f, %.1f, %.1f from its foot (%.1f high; %.1f), near: %s, %s" % [s.o.x - g.x, s.o.z - g.y, label(), h().p.x - g.x, h().p.y, h().p.z - g.y, h().p.distance_to(f), f.y, s.o.y, str(Hook.near(h().p) != null), "in the water" if h().swim else ""])
			continue
		key(KEY_W, true)
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "over", 16.0)
		if i < 3:
			for k in 6:
				await secs(0.17)
				await pic("over%d_%d" % [i, k], {"yaw": 1.3, "dist": 4.6})
		key(KEY_W, false)
		await until(func() -> bool: return Hook.on.is_empty(), 6.0)
		took_ += secs_played - t0
		await secs(0.4)
		var why := ""
		if absf(h().p.y - s.o.y) > 0.12 or h().fixed != null or not h().ground: why = "he does not stand on top: %.2f from it" % (h().p.y - s.o.y)
		if i < 3: await pic("stands%d" % i, {"dist": 5.9})
		if i < 3: await pic("stands%d_side" % i, {"yaw": 1.5, "dist": 7.0})
		var went := 0.0      # he can go along it
		for way: float in [1.0, -1.0]:
			var at: Vector3 = h().p
			look(at.x + s.u.y * way * 9.0, at.z - s.u.x * way * 9.0)
			key(KEY_W, true)
			await secs(0.35)
			key(KEY_W, false)
			await secs(0.1)
			if absf(h().p.y - s.o.y) < 1.6: went = maxf(went, at.distance_to(h().p))
			h().place(s.stand, s.a)
			h().p = s.stand
			h().ground = true
			await step(3)
		if went < 0.8 and why == "": why = "he cannot go along it: %.1f m" % went
		# and down: without, and within if there is a way
		for side: String in (["out", "in"] if s.within != null else ["out"]):
			if why != "": break
			h().place(s.stand, s.a if side == "out" else s.a)
			h().p = s.stand
			h().ground = true
			var out_: float = 1.0 if side == "in" else -1.0
			look(s.stand.x + s.u.x * 5.0 * out_, s.stand.z + s.u.y * 5.0 * out_)
			h().yaw = main.view.yaw
			await step(4)
			if not await use("Climb down"):
				why = "no way down %s: '%s'" % [side, label()]
				break
			if i == 0:
				await secs(0.6)
				await pic("down_%s" % side, {"yaw": 1.2, "dist": 5.0})
			await until(func() -> bool: return Hook.on.is_empty(), 12.0)
			await secs(0.3)
			var y: float = s.foot if side == "out" else s.within.y
			if absf(h().p.y - y) > 0.4: why = "down %s he comes to %.2f over the ground" % [side, h().p.y - y]
			var at: Vector3 = h().p
			key(KEY_W, true)
			await secs(0.5)
			key(KEY_W, false)
			look(at.x - s.u.x * out_ * -5.0, at.z - s.u.y * out_ * -5.0)
			key(KEY_W, true)
			await secs(0.4)
			key(KEY_W, false)
			if at.distance_to(h().p) < 0.4: why = "down %s he stands fast" % side
		if s.wood:      # from a step of boards the ladder leads down
			h().place(s.stand, s.a)
			h().p = s.stand
			await step(2)
		if why != "":
			bad += 1
			say("wrong at %.1f, %.1f (%s): %s" % [s.o.x - g.x, s.o.z - g.y, "wood" if s.wood else "stone", why])
	want(bad == 0, "up, along it, and down again in all: %d wrong of %d, %.1f s from the throw till he stands" % [bad, n, took_ / n])

## Before the foot of it, so many metres off.
func _to(s: Dictionary, off: float) -> void:
	var f := Hook._foot(s, "out")
	var p: Vector2 = Vector2(f.x, f.z) - s.u * (off - 0.6)
	if Hook._ground(p) == null: p = Vector2(f.x, f.z) - s.u * 1.2
	tp(p.x, p.y, s.o.x, s.o.z)
	await secs(0.3)
	look(s.o.x, s.o.z)
	h().yaw = main.view.yaw
	await step(4)
