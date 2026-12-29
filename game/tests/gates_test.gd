extends RaidBot
## He goes through every gateway of a town of stone, in and out, on foot and at a run.   GODOT="--headless --fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg bot=gates_test       (the whole south stands round every raid)
func play() -> void:
	await secs(0.3)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	for q: Dictionary in WaysIn.bars.duplicate(): WaysIn.unbar(q)
	for q: Dictionary in Data.home().gates:
		var o := Vector2(sin(q.a), cos(q.a))
		var s := Vector2(cos(q.a), -sin(q.a))
		var m := Vector2(q.x, q.z)
		if Land.height(m.x, m.y) < -0.6: continue      # the water gate is swum or waded: raid_town.gd
		for way: float in [1.0, -1.0]:
			for off: float in [0.0, 0.7, -0.7]:
				var a := m + o * way * 5.0 + s * off
				if Things.near(a.x, a.y).any(func(t: Array) -> bool: return Vector2(t[0], t[1]).distance_to(a) < t[2] + 0.75): a = m + o * way * 4.0 + s * off      # not out of a corner: at Vesterborg's south gate a woodpile stands by a wall there
				var b := m - o * way * 5.0
				tp(a.x, a.y, b.x, b.y)
				await secs(0.2)
				if Vector2(h().p.x, h().p.z).distance_to(a) > 0.6: continue      # something stands where he would begin
				key(KEY_W, true)
				await secs(3.0)
				key(KEY_W, false)
				var went := (Vector2(h().p.x, h().p.z) - m).dot(-o * way)
				want(went > 2.5, "gate at %.0f, %.0f (%.1f wide), %s, %.1f aside: %.1f m past it" % [m.x, m.y, q.wide, "in" if way > 0.0 else "out", off, went])
