extends RaidBot
## A man further off thinks and steps more seldom than the picture is drawn and glides between (Foe._glides): whether he then goes evenly, as seen, and where he truly is. Eighty pictures a second, as at Robin's.
## Without the gliding 7.3 in a hundred pictures were uneven and 50 of 14000 went back, for they step aside for each other; it must not be more than that.
##   GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=raid place=vesterborg hour=13 crew=0 bot=raid_glide most=60
func play() -> void:
	await secs(0.5)
	tp(g.x, g.y + 24.0, g.x, g.y)
	for m: RaidMen in Raid.fighters(): m.rouse_him(true)
	var was := {}
	var v := {}
	var went := 0
	var jerks := 0
	var worst := 0.0
	var back := 0
	var gliding := 0
	var seen := 0
	for i in 960:
		main.step(1.0 / 80.0)
		if i % 80 == 0: await get_tree().process_frame
		Play.S.hp = 100.0
		for m: RaidMen in Raid.men:
			if not is_instance_valid(m.b) or not m.b.alive: continue
			var id := m.b.get_instance_id()
			var at: Vector3 = m.b.position
			seen += 1
			if m.b._late_t > 0.0: gliding += 1
			if was.has(id) and m.b.d > 17.0 and m.b.d < 60.0 and m.b.visible:
				var s := Vector2(at.x - was[id].x, at.z - was[id].z)
				if v.has(id) and s.length() + v[id].length() > 0.02 and m.b.v > 1.0:
					went += 1
					var off: float = s.distance_to(v[id])
					worst = maxf(worst, off)
					if off > 0.03: jerks += 1      # three centimetres more or less than in the picture before
					if s.dot(v[id]) < 0.0 and s.length() > 0.01: back += 1
				v[id] = s
			was[id] = at
	say("%d steps of men 17 to 60 m off as seen; gliding in %.0f %% of all" % [went, 100.0 * gliding / maxi(1, seen)])
	want(went > 300, "enough of them went somewhere: %d" % went)
	want(jerks < went * 0.08, "they go evenly: %d of %d pictures 3 cm off the one before, %.2f m the worst" % [jerks, went, worst])
	want(back < went * 0.004, "and nobody is set back: %d times" % back)
	want(Raid.men.all(func(m: RaidMen) -> bool: return not is_instance_valid(m.b) or m.b.p.is_finite() and m.b.p.distance_to(Vector3(g.x, m.b.p.y, g.y)) < 300.0), "and all of them are where they can be")
