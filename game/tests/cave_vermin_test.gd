extends "res://tests/cave_beasts.gd"
## What runs from his light in the cave (src/cave_vermin.gd): walks the whole way with a torch and counts what he meets; do they stay on the rock, do they go from him, what does it cost.
##   sh tools/run.sh bot=cave_vermin_test out=C:/folder [only=walk,near,thread,cost]

func play() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	Play.S.torch_on = true
	Play.wear()
	var s: CaveSmall = Cave.it.small
	var v := s.vermin
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	var todo := func(k: String) -> bool: return only.is_empty() or k in only
	say("  %d places, %d on threads, %d metres of way a bat can fly" % [v._places.size(), v._hangers.size(), (v._way as Array).filter(func(p): return p.y > -90.0).size()])

	if todo.call("near"):
		var n := 0
		for p in v._places:
			if n >= 6 or p.k == "spider" and n >= 4 and n != 5: continue
			if (n == 1 or n == 3) and p.k != "centipede": continue
			if not by(Vector3(p.at.x, 0, p.at.z), 3.6) and not by(Vector3(p.at.x, 0, p.at.z), 2.6): continue
			v.quiet()
			await step(2)
			want(p.out and p.who.size() > 0, "%s sit at %.1f, %.1f, %.1f" % [p.k, p.at.x, p.at.y, p.at.z])
			if p.who.is_empty(): continue
			var worst := 0.0
			await step(6)
			await pic("near_%d_%s" % [n, p.k])
			var r := p.who[0]
			await close_("close_%d_%s" % [n, p.k], r.P[int(r.t)], r.P[int(r.t)] + r.N[0] * 0.7 + Vector3(0.15, 0.25, 0.15))
			for i in 200:
				await step()
				if i == 14: await pic("run_%d_%s" % [n, p.k])
				for q in p.who:
					if not q.on: continue
					var at := q.P[int(q.t)] + q.N[int(q.t)] * 0.10
					if Cave.rock(Cave.AT.x + at.x, Cave.AT.y + at.y, Cave.AT.z + at.z): worst += 1.0
			want(not p.who.any(func(q): return q.on), "they are gone into the rock")
			say("  inside the rock in %d of the pictures" % int(worst))
			n += 1

	if todo.call("thread"):
		for i in v._hangers.size():
			var g := v._hangers[i]
			if not by(Vector3(g.at.x, 0, g.at.z), 2.6): continue
			await secs(6.0)
			want(g.down > 0.3, "one has let itself down %.2f m, %.2f over the floor" % [g.down, g.at.y - g.down - g.floor_])
			if i < 3: await pic("thread_%d" % i)
			if i < 2: await close_("thread_%d_close" % i, g.at + Vector3.DOWN * g.down, g.at + Vector3.DOWN * g.down + (h().p - Cave.AT - g.at).normalized() * Vector3(0.6, 0, 0.6) + Vector3.UP * 0.05)

	## As he meets them going his way: the picture taken as they run.
	if todo.call("seen"):
		v.quiet()
		var path: Array = s.plain.path
		var n := 0
		for i in range(2, path.size()):
			var a := Vector2(path[i - 1][0], path[i - 1][1])
			var b := Vector2(path[i][0], path[i][1])
			var t := 0.0
			while t < a.distance_to(b) and n < 14:
				var q := a.lerp(b, t / a.distance_to(b))
				h().p = Vector3(Cave.AT.x + q.x, Cave.height(Cave.AT.x + q.x, Cave.AT.z + q.y), Cave.AT.z + q.y)
				h().yaw = atan2(b.x - a.x, b.y - a.y)
				main.view.yaw = h().yaw
				Play.S.hp = 100.0
				for w: Foe in Beasts.list: w.held = true
				await step()
				t += 4.4 * F
				for p in v._places:
					if not p.fled or p.who.is_empty() or p.has_meta("seen"): continue
					p.set_meta("seen", true)
					await step(9)
					if not get_viewport().get_camera_3d().is_position_in_frustum(Cave.AT + p.at): continue
					await pic("seen_%02d_%s" % [n, p.k])
					var on := get_viewport().get_camera_3d().unproject_position(Cave.AT + p.who[0].P[int(p.who[0].t)])
					say("  %d %s at %s on the screen, %d of them" % [n, p.k, on, p.who.size()])
					n += 1

	if todo.call("walk"):
		var met := {"spider": 0, "centipede": 0, "bat": 0, "rat": 0, "moth": 0, "web": 0, "thread": 0}
		var was := {}
		var spent := 0
		var frames := 0
		var most := 0
		var path: Array = s.plain.path
		v.quiet()
		s.quiet()
		for i in range(2, path.size()):
			var a := Vector2(path[i - 1][0], path[i - 1][1])
			var b := Vector2(path[i][0], path[i][1])
			var l := a.distance_to(b)
			var t := 0.0
			while t < l:
				var q := a.lerp(b, t / l)
				h().p = Vector3(Cave.AT.x + q.x, Cave.height(Cave.AT.x + q.x, Cave.AT.z + q.y), Cave.AT.z + q.y)
				h().yaw = atan2(b.x - a.x, b.y - a.y)
				Play.S.hp = 100.0
				for w: Foe in Beasts.list: w.held = true
				main.step(F)
				var from := Time.get_ticks_usec()
				v.tick(0.0001, h().p - Cave.AT, Vector2(sin(h().yaw), cos(h().yaw)), true)
				var took := Time.get_ticks_usec() - from
				spent += took
				most = maxi(most, took)
				frames += 1
				for p in v._places:
					if p.fled and not was.has(p):
						was[p] = true
						met[p.k] += 1
				for f in v._flits: if f.on and not was.has(f): met.bat += 1
				for f in v._flits:
					if f.on: was[f] = true
					else: was.erase(f)
				for r in s._rats:
					if r.on and not was.has(r): met.rat += 1
					if r.on: was[r] = true
					else: was.erase(r)
				for g in v._hangers:
					if g.down > 0.4 and not was.has(g):
						was[g] = true
						met.thread += 1
				if s._moths >= 0.0 and not was.has("moth"): met.moth += 1
				if s._moths >= 0.0: was["moth"] = true
				else: was.erase("moth")
				if frames % 30 == 0: await get_tree().process_frame
				t += 4.4 * F
		say("  met on the way through, %.0f s at a run: %s" % [frames * F, met])
		say("  a frame of it costs %d microseconds, at the most %d" % [spent / frames, most])
		want(met.spider + met.centipede > 25, "small things run from him all along the way")
