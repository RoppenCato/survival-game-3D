extends "res://tests/cave_beasts.gd"
## What creeps on the cave's rock (src/cave_vermin.gd, src/crawler.gd): each looked at from close by; do they stay on the rock, do their feet stand while they walk, do they come and go through the cracks, hang on
## threads, come upon him where he goes bent, and what does it cost. Whether they are as alive as Robin asked: tests/cave_lively.gd.
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=cave_vermin_test out=C:/folder [only=near,rock,thread,arm,cost]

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
	say("  %d pieces of rock to live on, %d on threads, %d metres of way a bat can fly" % [v.grounds.size(), v._hangers.size(), (v._way as Array).filter(func(p): return p.y > -90.0).size()])
	want(v.grounds.size() > 50, "there is ground for them")

	if todo.call("near"):
		var n := 0
		for G in v.grounds:
			if n >= int(main.args.get("n", "5")): break
			if not by(Vector3(G.at.x, 0, G.at.z), 2.6): continue
			v.quiet()
			await step(90)
			if G.out and G.who.is_empty(): continue      # by lot nobody is at home here
			want(G.out, "somebody lives at %.1f, %.1f, %.1f: %d" % [G.at.x, G.at.y, G.at.z, G.who.size()])
			await pic("near_%d" % n)
			for c in G.who:
				if c.does == Crawler.GONE or c.does == Crawler.THREAD: continue
				await close_("close_%d_%s" % [n, c.k], c.p, c.p + c.up * 0.45 + c.dir * 0.25)
				break
			n += 1

	if todo.call("rock"):
		var off := 0
		var all_ := 0
		var slid := 0.0
		var went := 0.0
		var did := {}
		for G: Crawler.Ground in v.grounds.filter(func(q): return q.tight):
			if not by(Vector3(G.at.x, 0, G.at.z), 2.0) and not by(Vector3(G.at.x, 0, G.at.z), 1.2): stand(G.at.x, G.at.z, G.at.x, G.at.z + 1.0)
			for i in 300:
				await step()
				if i % 10: continue
				for c in v.all:
					did[c.does] = did.get(c.does, 0) + 1
					if c.does == Crawler.GONE or c.does == Crawler.THREAD: continue
					all_ += 1
					var r := c.p - c.g.V[c.g.T[c.tri * 3]]
					if absf(r.dot(c.g.N[c.tri])) > 0.004: off += 1
					if not is_finite(c.p.x + c.up.x + c.dir.x) or absf(c.dir.length() - 1.0) > 0.01: say("!! not so: one of them has lost its way: %s %s %s" % [c.p, c.up, c.dir])
		want(all_ > 1000 and off == 0, "they are on the rock: %d looked at, %d off it" % [all_, off])
		var w := did.values().reduce(func(a, b): return a + b, 0) as int
		say("  what they do: " + ", ".join(did.keys().map(func(k): return "%s %.0f%%" % [Crawler.new().names()[k], 100.0 * did[k] / w])))

	if todo.call("thread"):
		var down := 0
		for i in v._hangers.size():
			var g := v._hangers[i]
			if not by(Vector3(g.at.x, 0, g.at.z), 2.6): continue
			v.quiet()
			var moved := false
			var low := 0.0
			for k in 900:
				var was := g.down
				await step()
				moved = moved or g.down != was
				low = maxf(low, g.down)
				if g.down > 0.6 and i < 2 and not g.has_meta("seen"):
					g.set_meta("seen", true)
					await pic("thread_%d" % i)
			if low > 0.3: down += 1
			say("  a thread %d: %.2f m at the longest in half a minute%s" % [i, low, "" if moved else ", it hung still"])
		want(down > 0, "some of them hang on their threads")

	if todo.call("arm"):
		var q := Vector2(-3.6, 42.0)
		for z in 40:
			q = Vector2(lerpf(-6.0, -1.5, z / 40.0), lerpf(38.4, 45.2, z / 40.0))
			if Cave.low(Vector3(Cave.AT.x + q.x, 0, Cave.AT.z + q.y), atan2(1.6, 2.4)): break
		stand(q.x, q.y, q.x + 1.6, q.y + 2.4)
		v._arm_in = 0.3
		await until(func(): return not v._arm.is_empty(), 4.0)
		want(not v._arm.is_empty(), "one comes down upon him where he goes bent")
		var k := 0
		var t := 0.0
		while not v._arm.is_empty() and t < 30.0:
			await step()
			t += F
			if k < 6 and t > 0.5 + k * 0.9:
				await pic("arm_%d" % k)
				k += 1
		want(v._arm.is_empty() and t > 2.0, "and is gone again after %.1f s" % t)

	if todo.call("cost"):
		var spent := 0
		var frames := 0
		var most := 0
		var many := 0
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
				v.tick(F, h().p - Cave.AT, Vector2(sin(h().yaw), cos(h().yaw)), true)
				var took := Time.get_ticks_usec() - from
				spent += took
				most = maxi(most, took)
				many = maxi(many, v.all.size())
				frames += 1
				if frames % 30 == 0: await get_tree().process_frame
				t += 4.4 * F
		say("  a frame of it costs %d microseconds, at the most %d; %d of them live at one time at the most" % [spent / frames, most, many])
		want(spent / frames < 700, "it is cheap")
