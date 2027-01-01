extends RaidBot
## Up on the walls of a place by the rope, at every beam there is: thrown, climbed, hung there, over the edge, and he stands on top; down again on either side; struck off it, cut down, let go.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg bot=raid_over n=24 out=C:/folder [all=1: the beams of the whole south, wherever they are]
func play() -> void:
	await secs(0.5)
	if main.args.get("place", "") == "vesterborg" and not main.args.has("all"): await _guarded()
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
	Play.S.did.erase("way:rope")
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
		if i == 0: want(Play.S.did.has("way:rope") == (Raid.here != ""), "over by the rope: it counts as a way in (Feats), in %s" % Raid.here)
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

## Those who stand guard on the walk: one who sees him on the rope runs and cuts it; one with a spear fights him up there, and thrust off the wall he is done for.
func _guarded() -> void:
	var up: Array = Raid.men.filter(func(m: RaidMen) -> bool: return m.tower)
	say("on the walk: %s" % str(up.map(func(m: RaidMen) -> String: return "%s %.1f, %.1f, %.1f" % [m.b.k, m.b.p.x - g.x, m.b.p.z - g.y, m.b.p.y])))
	var set_: int = RaidSite.P[("night" if float(main.args.get("hour", "13")) < 5.0 else "men")].filter(func(q: Dictionary) -> bool: return q.has("tower")).size()
	want(up.size() >= set_, "all who were set up there are up there: %d of %d" % [up.size(), set_])
	var best := {}
	var who: RaidMen = null
	var d := 25.0
	for s: Dictionary in Hook.spots: for m: RaidMen in up:
		if m.b.p.distance_to(s.stand) < d and Hook._along(m.b.p, s.stand):
			d = m.b.p.distance_to(s.stand)
			best = s
			who = m
	if not want(who != null, "somebody stands guard by one of the beams, %.0f m off" % d): return
	for m: RaidMen in Raid.men.duplicate(): if m != who: Beasts.gone(m.b)
	var post: Vector3 = who.b.p
	await _to(best, 3.0)
	await use("Throw the hook")
	await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "up", 5.0)
	who.mood = "roused"
	who.known = Raid.clock
	who.foe = h()
	Raid.roused = Raid.clock
	var hp: float = Play.S.hp
	var t := 0.0
	while t < 14.0 and not Hook.hung.is_empty():      # he hangs under the edge and looks
		who.foe = h()
		Fight.heal_to(hp)
		if not Hook.on.is_empty(): Hook.on.hp = hp
		await step(3)
		t += F * 3
		if absf(t - 3.0) < F * 2: await pic("runs_to_cut", {"yaw": 0.8, "dist": 6.0})
	want(Hook.hung.is_empty(), "he runs there and cuts the rope, after %.1f s" % t)
	await secs(1.5)
	want(h().ground and not h().down and h().p.y < best.o.y - 4.0, "and he lands on his feet: hp %.0f" % Play.S.hp)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	# a spearman on the same walk
	var at: Vector3 = best.stand + (post - best.stand).normalized() * minf(5.0, d - 1.0)
	var m := Raid.man("spearman", at.x, at.z, {"tower": true, "face": 0.0})
	h().place(best.stand, best.a)
	h().p = best.stand
	h().ground = true
	want(m.tower and absf(m.b.p.y - best.o.y) < 0.4, "a spearman stands on the walk")
	m.mood = "roused"
	m.known = Raid.clock
	m.foe = h()
	var near_ := 99.0
	var low := 99.0
	var signs := false
	for i in 60:
		Fight.heal_to(Play.max_hp())
		m.known = Raid.clock
		look(m.b.p.x, m.b.p.z)
		await step(6)
		near_ = minf(near_, m.b.td)
		low = minf(low, m.b.p.y - best.o.y)
		if i in [12, 25, 40]: for j in 12:      # the test takes many steps to a picture drawn; a sign comes in over a few drawn ones
			main.step(F)
			await RenderingServer.frame_post_draw
		if i in [12, 25, 40]: await pic("fights_up_there_%d" % i, {"dist": 5.9})
		signs = signs or UiSides.shown.any(func(q: Dictionary) -> bool: return is_same(q.b, m.b) and q.side == "holds")
	want(near_ < 2.6 and low > -0.5, "he comes at him along it and stays on it: %.1f m, %.1f" % [near_, low])
	want(signs, "and has the sign of one who holds him")
	var off: Vector3 = (best.stand - best.o) * Vector3(1, 0, 1)      # to the open side: outwards the battlements hold him, unless he stands at a gap
	off = off.normalized()
	var edge := 0.0
	while edge < 12.0 and Things.slab_at(m.b.p.x + off.x * edge, m.b.p.z + off.z * edge, m.b.p.y + 0.3) > m.b.p.y - 1.8: edge += 0.1
	m.b.p += off * maxf(0.0, edge - 0.6)      # by a gate the walk is over three metres wide, and there he keeps his feet
	m.b.push = off * 14.0
	await secs(1.2)
	want(not is_instance_valid(m.b) or not m.b.alive, "thrust off the wall he is dead")
	Raid.roused = -1.0
