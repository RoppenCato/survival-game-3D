extends "res://tests/world.gd"
## Many days of a village's people one after another, and who walks through what, with the way he was on (bot=world walks one day):
##   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=folk_days days=6 [only=Saltvik]
func play() -> void:
	await secs(0.5)
	var all := 0
	var met := 0
	var trail := {}      # his last steps
	for v: Folk.Place in Folk._places:
		if v.i >= 50 or main.args.has("only") and v.p.name != main.args.only: continue
		await tp(v.p.focus[0] + 3.0, v.p.focus[1] + 4.0)
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		var seen := {}
		var was := {}      # where each set off from
		for day in int(main.args.get("days", "4")):
			Play.S.day.t = 5.0
			var n := 0
			while Play.S.day.t < 23.4:
				var at := v.who.map(func(q: Folk.Soul) -> Array: return [Vector2(q.x, q.z), q.st])
				Folk.tick(0.1, h())
				Play.S.day.t += 0.1 / 50.0
				n += 1
				for q: Folk.Soul in v.who:
					if q.st == "walk" and at[q.i][1] != "walk": was[q.i] = at[q.i][0]
					var b := Vector2(q.x, q.z)
					if main.args.has("trail"):
						if not trail.has(q.i): trail[q.i] = []
						trail[q.i].append("%.2f %.2f %s%d%s" % [b.x, b.y, q.st, q.pi, v.who.filter(func(o: Folk.Soul) -> bool: return o != q and Vector2(o.x, o.z).distance_to(b) < 0.8).map(func(o: Folk.Soul) -> String: return " %s %.2f %.2f" % [o.n, o.x, o.z])])
						if trail[q.i].size() > 40: trail[q.i].pop_front()
					if n % 5 or at[q.i][0] == b or not _in_something(q): continue
					met += 1
					var k := "%s %.0f %.0f" % [q.n, q.x, q.z]
					if seen.has(k): continue
					seen[k] = true
					say("%s %s, %s at %.2f, %.2f in %s; %.0f m from him; set off from %s; corner %d of %s" % [v.p.name, q.n, q.st, b.x, b.y, _what, q.d, was.get(q.i), q.pi, Array(q.path).map(func(p: Vector2) -> String: return "%.1f %.1f" % [p.x, p.y])])
					if main.args.has("trail"): for l: String in trail[q.i]: print("TRAIL ", l)
			all += 1
	want(met == 0, "%d days: somebody in something %d half seconds" % [all, met])
