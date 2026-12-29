extends Bot
## Every lake and river: how deep it is, and whether he swims where it is deep enough. sh tools/run.sh bot=lakes out=C:/folder [pic=1]: pictures instead of the ways across
func play() -> void:
	for q: Dictionary in Land._water:
		var far := 0.0
		var at := Vector2.ZERO
		var n := 0
		var deep := 0
		var x: float = q.x0
		while x < q.x1:
			var z: float = q.z0
			while z < q.z1:
				var y = Land.fresh(x, z)
				if y != null:
					var d: float = y - Land.height(x, z)
					if d > 0.05: n += 1
					if d > 1.22: deep += 1
					if d > far:
						far = d
						at = Vector2(x, z)
				z += 0.5
			x += 0.5
		var h: Hero = Main.it.hero
		await tp(at.x, at.y)
		await secs(1.5)
		say("%s at %.0f, %.0f, its water at %.2f: %.2f m at the deepest, %d m2 of it %d over his chest; he %s, his feet %.2f under it" % [q.k, at.x, at.y, Land.fresh(at.x, at.y), far, n / 4, deep / 4, "swims" if h.swim else "stands", Land.fresh(at.x, at.y) - h.p.y])
		if main.args.has("pic") and q.k == "lake" and deep > 60:
			main.view.yaw = 2.2
			main.view.pitch = 0.42
			main.hands.k.w = 1.0
			await secs(0.5)
			await pic("lake%.0f" % at.x)
			main.hands.k.w = 0.0
		if not main.args.has("pic") and q.k == "lake" and deep > 20:      # from the shore into it, over and out again, the ways on which nothing stands in his way
			var over := 0
			for k in 4:
				var way := Vector2.from_angle(TAU * k / 8.0 + 0.2)
				var from: Vector2 = at - way * (q.r * 1.25 + 2.0)
				var to: Vector2 = at + way * (q.r * 1.25 + 2.0)
				await tp(from.x, from.y, to.x, to.y)
				main.hands.k.w = 1.0
				var swam := 0.0
				var t := 0.0
				while t < 22.0 and Vector2(h.p.x, h.p.z).distance_to(to) > 1.5:
					look(to.x, to.y)
					await step(6)
					t += 0.1
					if h.swim: swam += 0.1
				main.hands.k.w = 0.0
				if (swam > 0.5 or Frost.holds(at.x, at.y) and swam == 0.0) and t < 22.0 and not h.swim: over += 1      # over the ice he goes dry-shod
				else: say("   way %d: %s after %.0f s, swam %.1f s" % [k, "stopped at %.1f, %.1f, %.2f over the water" % [h.p.x, h.p.z, h.p.y - q.y] if t >= 22.0 else "over", t, swam])
			say("   %s over %d of 4 ways" % ["walked" if Frost.holds(at.x, at.y) else "swam", over])
			if over == 0: say("!! he cannot get over the lake at %.0f, %.0f" % [at.x, at.y])
