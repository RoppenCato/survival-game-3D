extends RaidBot
## How much of each house's floor hangs together with the village, and what lies where nobody comes.   GODOT="--headless" sh tools/run.sh ground=raid place=torgnes hour=13 bot=raid_reach
func play() -> void:
	await secs(0.3)
	for b: Dictionary in WaysIn.bars.duplicate(): WaysIn.beat(b, 99.0, h().p)
	var t0 := Time.get_ticks_msec()
	var N: Net = Wits.net
	while RaidSite._felt < N.w * N.h: RaidSite._felt = N.feel(RaidSite._felt, 100000)
	var mid := N.part(N.near(g.x, g.y, 6.0))
	var shut_ := 0
	for r: Dictionary in Houses.rooms:
		var m := Vector2(r.x0 + r.x1, r.z0 + r.z1) / 2.0
		if m.distance_to(g) > 85.0: continue
		var n := 0
		var ok := 0
		for i in 9:
			for j in 9:
				var p := Houses.out_of(r, lerpf(r.x0, r.x1, (i + 0.5) / 9.0), lerpf(r.z0, r.z1, (j + 0.5) / 9.0))
				n += 1
				if N.is_free(p.x, p.y) and N.part(N.at(p.x, p.y)) == mid: ok += 1
		if ok * 100 < n * 12:
			shut_ += 1
			say("room at %.0f, %.0f (%.0f m2): %d of %d" % [m.x - g.x, m.y - g.y, (r.x1 - r.x0) * (r.z1 - r.z0), ok, n])
	say("%s: %d rooms nobody comes into; %d doors and openings" % [RaidGround.O.place, shut_, N._doors.size()])
	for L: Array in [RaidLoot.chests, RaidLoot.great]:
		for c: Dictionary in L:
			var p := Vector2(c.at.x, c.at.z)
			var k := N.beside(p.x, p.y, 2.2)
			if k < 0 or N.part(k) != mid or N.place(k).distance_to(p) > 2.0 or Houses.between(p.x, p.y, N.place(k).x, N.place(k).y, c.at.y): say("out of reach: %s %.1f, %.1f" % [c.get("label", c.get("k", "")), p.x - g.x, p.y - g.y])
