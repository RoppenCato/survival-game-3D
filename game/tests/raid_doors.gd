extends RaidBot
## Through a barred door nobody strikes, and whoever of theirs is inside lifts the bar and comes out, from whichever room he is in; a way that begins by a thin wall begins on this side of it.
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg hour=1 bot=raid_doors
func play() -> void:
	await secs(0.3)
	var him: RaidMen = null
	for m: RaidMen in Raid.men.duplicate():
		if him == null and m.fights() and not m.tower and not m is RaidDog and not m.b.K.has("shoots"): him = m
		else: Beasts.gone(m.b)
	var n := 0
	for b: Dictionary in WaysIn.bars.duplicate():
		if b.kind == "gate" or b.room == null: continue
		n += 1
		var o := WaysIn.by(b, 0.0, 0.62)
		var i := WaysIn.by(b, 0.0, -0.62)
		# a blow each way
		tp(o.x, o.y, i.x, i.y)
		him.b.p = Vector3(i.x, b.y, i.y)
		him.b.hp = him.b.most
		Play.S.hp = 100.0
		var none: float = him.b.hp
		await step(2)
		him.b.p = Vector3(i.x, b.y, i.y)
		look(i.x, i.y)
		click()
		for k in 30:
			await step(1)
			him.b.p = Vector3(i.x, b.y, i.y)
			him.b.v = 0.0
			him.b.st = "graze"
		want(him.b.hp >= none - 0.01 and Play.S.hp > 99.9, "%s at %.0f, %.0f: no blow goes through it (his %.0f of %.0f)" % [b.kind, b.x - g.x, b.z - g.y, him.b.hp, none])
		# from the far end of the house
		var far := Vector2(i.x, i.y)
		var room: Dictionary = b.room
		for u: float in [0.15, 0.5, 0.85]:
			for w: float in [0.15, 0.5, 0.85]:
				var p := Houses.out_of(room, lerpf(room.x0, room.x1, u), lerpf(room.z0, room.z1, w))
				if Wits.net.is_free(p.x, p.y) and p.distance_to(i) > far.distance_to(i): far = p
		if b.off: WaysIn.bar(b.x, b.z, b.kind)
		var out := WaysIn.by(b, 0.0, 7.0)
		tp(out.x, out.y, b.x, b.z)
		him.b.p = Vector3(far.x, b.y, far.y)
		him.b.st = "graze"
		him.rouse_him(true)
		him.foe = h()
		var came := await until(func() -> bool:
			him.known = Raid.clock
			Play.S.hp = 100.0
			return WaysIn.out_of(b, him.b.p.x, him.b.p.z) > 0.4, 16.0)
		want(came, "%s at %.0f, %.0f: from %.1f m within he comes out to him" % [b.kind, b.x - g.x, b.z - g.y, far.distance_to(i)])
	want(n > 0, "%d barred doors" % n)
	# a way beside thin walls: its first leg crosses none
	var bad := 0
	var all_ := 0
	for w: Array in Things.walls_in(Rect2(g - Vector2(60, 60), Vector2(120, 120))):
		if w[4] > 0.3 or w[6] > Land.height(w[0], w[1]) + 1.6 or w[5] < Land.height(w[0], w[1]) + 1.0: continue
		var a := Vector2(w[0], w[1])
		var c := Vector2(w[2], w[3])
		if a.distance_to(c) < 1.2: continue
		for s: float in [-1.0, 1.0]:
			var p := a.lerp(c, 0.5) + (c - a).normalized().orthogonal() * s * (float(w[4]) + 0.3)
			var k: int = Wits.net.beside(p.x, p.y)
			if k < 0 or Wits.net.place(k).distance_to(p) > 1.0: continue
			all_ += 1
			if Geometry2D.segment_intersects_segment(p, Wits.net.place(k), a, c) != null: bad += 1
	want(bad <= all_ / 30, "%d places by thin walls, %d ways begin on the wrong side (where this side has no room to stand)" % [all_, bad])
	# a gate given way is a way in (Feats, "ways"), a door is none
	for kind: String in ["lock", "gate"]:
		Play.S.did.erase("way:gate")
		for b: Dictionary in WaysIn.bars.duplicate():
			if (b.kind == "gate") != (kind == "gate"): continue
			WaysIn._gives(b, 1.0)
			break
		want(Play.S.did.has("way:gate") == (kind == "gate"), "broken in, a %s: %s" % [kind, Play.S.did.has("way:gate")])
