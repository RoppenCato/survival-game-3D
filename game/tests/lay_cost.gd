extends Bot
## What it costs to lay a piece, and what the frames after it cost, beside a small house and beside a great one:   sh tools/run.sh ground=build bot=lay_cost

func play() -> void:
	for great in [false, true]:
		Build.clear()
		var c := Grounds.spot(0.0, 0.0)
		for q: Array in (House.great(c.x, c.z) if great else House.small(c.x, c.z)): Build.place(q[0], q[1], q[2], q[3], q[4])
		await secs(1.0)
		var s := Grounds.spot(24.0, 24.0) if great else Grounds.spot(8.0, 8.0)
		await tp(s.x, s.z, c.x, c.z)
		for k: String in ["floor", "wall", "roof", "post", "fence", "found", "bed"]:
			Builder.choose(k)
			await step(10)
			var line := ""
			for i in 3:
				var at := s + Vector3(-6.0 + i * 3.0, 0.0, 6.0)
				at.y = Land.height(at.x, at.z) + (0.16 if Build.KIND[k].fam == "F" else 0.0)
				var t := Time.get_ticks_usec()
				var p := Build.place(k, at.x, at.y, at.z, 0.3 * i)
				var a := (Time.get_ticks_usec() - t) / 1000.0
				Builder.knock(k, 1.3)
				Builder._puff(p, "dust", 3)
				var b := (Time.get_ticks_usec() - t) / 1000.0 - a
				var after := []
				for f in 5:
					t = Time.get_ticks_usec()
					Build.tick(1.0 / 60.0)
					after.append("%.1f" % ((Time.get_ticks_usec() - t) / 1000.0))
				line += "  %.1f+%.1f, then %s;" % [a, b, " ".join(after)]
				Build.take(p)
				await step(6)
			say("%s %s:%s" % ["great" if great else "small", k, line])
