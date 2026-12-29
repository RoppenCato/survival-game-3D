extends RaidBot
## Within a house he stays within it, however he leaps: from every other free place in the houses of a raid's place at a run into each of four ways, a leap on the way.
##   GODOT="--headless --fixed-fps 60" T=300 sh tools/run.sh ground=raid place=skarvey bot=leap_in most=280 [n=1500]
func play() -> void:
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	var N: Net = Wits.net
	var L := []
	for r: Dictionary in Houses.rooms:
		if Houses.out_of(r, (r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0).distance_to(g) > 95.0: continue
		var i: float = r.x0 + 0.25
		while i < r.x1:
			var j: float = r.z0 + 0.25
			while j < r.z1:
				var p := Houses.out_of(r, i, j)
				if N.is_free(p.x, p.y): for a in 4: L.append([p, a * TAU / 4.0, r])
				j += 1.0
			i += 1.0
	seed(4)
	L.shuffle()
	var bad := 0
	var n := 0
	for q: Array in L.slice(0, int(main.args.get("n", "1500"))):
		var p: Vector2 = q[0]
		n += 1
		tp(p.x, p.y, p.x + sin(q[1]), p.y + cos(q[1]))
		await step(2)
		key(KEY_W, true)
		await step(8)
		key(KEY_SPACE, true)
		await step(2)
		key(KEY_SPACE, false)
		var last: float = h().p.y
		var leap := ""
		for k in 45:
			await step(1)
			if h().p.y - last > 0.7 and leap == "": leap = "%.1f to %.1f over the ground at %.1f, %.1f" % [last - Land.height(h().p.x, h().p.z), h().p.y - Land.height(h().p.x, h().p.z), h().p.x - g.x, h().p.z - g.y]
			last = h().p.y
		key(KEY_W, false)
		if leap:
			bad += 1
			if bad < 10: say("from %.1f, %.1f to the %d: put up from %s" % [p.x - g.x, p.y - g.y, int(rad_to_deg(q[1])), leap])
	want(bad == 0, "%d leaps in the houses, %d of them ended on the roof" % [n, bad])
