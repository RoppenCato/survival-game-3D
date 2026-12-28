extends RefCounted
## The karve in pictures:   do ship helm | wind | bow | board | looks | learn | slip | time (without --fixed-fps)
func run(s: Node, what: String) -> void:
	var m := Main.it
	Play.S.q = "done"
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	Ch1.c().ship = {"n": 3, "x": 372.0, "z": -5.0, "yaw": 2.6}
	Ship.it._afloat()
	var b := Ship.at()
	m.hero.p = Vector3(b.x + 3.0, 0, b.z - 1.0)
	await s.wait(5)
	var snap := func(n: String): await s.act("snap", n, "")
	if what == "board":
		m.view.yaw = b.yaw + 1.3
		m.view.want = 8.0
		Ship.board()
		for i in 8:
			await s.wait(14)
			await snap.call("sboard%d" % i)
		return
	if what == "learn":
		var tell := func(w: String): print("%s: %s" % [w, Ship.looks().map(func(r): return "%s%s %s" % [r.n, "" if r.on else " (no say)", r.of.map(func(q): return ("[%s]" if q.now else "%s" if q.ok else "-%s-") % q.n)])])
		tell.call("before")
		Play.S.c1.aslak = 3
		for q in [["berries", 20], ["mushroom", 5], ["fiber", 20], ["angelica", 5], ["wolfPelt", 1], ["wood", 20], ["antler", 3]]: Play.give(q[0], q[1])
		Ch1._lessons()
		await s.wait(30)
		await snap.call("slearn0")
		for q: Dictionary in Ship.LESSONS: print("learnt %s: %s" % [q.id, Ch1._learn(q)])
		UI.shut()
		tell.call("after")
		Ship.dress({"sail_a": "purple", "pattern": "lozenge", "head": "bear", "rail": "nonsense"})
		Ship.dress({"sail_a": "green"}, false)
		Ship.dress({})
		print("kept: ", Ship.look(), " in the save: ", JSON.stringify(Play.S.c1.ship))
		return
	if what == "slip":
		Ship.it.body.queue_free()
		Ship.it.body = null
		Ship.b = null
		var at_ := Vector2(NAN, NAN)
		for i in 4000:   # the first beach that will have a slip
			var x := -120.0 + (i % 80) * 3.0
			var z := -75.0 + (i / 80) * 3.0
			if Ship.refuse({"x": x, "z": z}) == "":
				at_ = Vector2(x, z)
				break
		var g := {"x": at_.x, "z": at_.y, "y": 0.0, "a": 0.0}
		Ship.settle(g)
		Build.place("slip", g.x, g.y, g.z, g.a)
		for i in 2:
			Play.S.c1.ship = {"n": i + 1, "look": {"head": ["curl", "dragon"][i]}}
			Ship.it._stands = -1
			Ship.it._show()
			m.hero.p = Vector3(g.x + cos(g.a) * 5.0, 0, g.z - sin(g.a) * 5.0)
			m.hero.p.y = Land.height(m.hero.p.x, m.hero.p.z)
			m.free_eye = true
			for k in 30:
				m.cam.look_at_from_position(Vector3(g.x + sin(g.a + 0.7) * 10.0, g.y + 3.0, g.z + cos(g.a + 0.7) * 10.0), Vector3(g.x, g.y + 1.2, g.z))   # from the sea
				await s.wait(1)
			await snap.call("sslip%d" % i)
		m.free_eye = false
		return
	Ship.board()
	await s.wait(150)
	match what:
		"helm":
			m.view.want = 3.0
			for i in 4:
				m.view.yaw = b.yaw + [PI, 1.2, -1.2, 0.0][i]
				m.view.pitch = 0.3
				m.hands.k.a = 1.0 if i == 1 else 0.0
				m.hands.k.d = 1.0 if i == 2 else 0.0
				await s.wait(40)
				await snap.call("shelm%d" % i)
		"wind":
			for i in 6:
				var from := atan2(0.8, 0.35)
				b.x = 420.0
				b.z = -230.0
				b.y = NAN
				b.sail = 2
				b.yaw = from + i * PI / 5.0
				b.v = 6.0
				await s.wait(240)
				m.view.want = 15.0
				m.view.yaw = b.yaw + 0.9
				m.view.pitch = 0.22
				await s.wait(40)
				print("from the wind %.0f: speed %.1f, boom %.2f, full %.2f, heel %.3f roll %.3f" % [rad_to_deg(i * PI / 5.0), b.v, b.boom, b.full, b.heel, b.r])
				await snap.call("swind%d" % i)
		"bow":
			for i in 6: Play.S.slots[i] = null
			Play.S.slots[0] = {"it": "bow", "n": 1}
			Play.S.gear.quiver = "quiver"
			Play.S.arrows = 20
			Play.use(0)
			m.hands.rmb = true
			Fight.guard(true)
			await s.wait(70)
			await snap.call("sbow")
		"looks":
			var L := [{}, {"sail_a": "blue", "sail_b": "bone", "pattern": "lozenge", "paint_a": "blue", "paint_b": "yellow", "head": "dragon"},
				{"sail_a": "yellow", "sail_b": "black", "pattern": "checks", "paint_a": "black", "paint_b": "yellow", "head": "snake"},
				{"sail_a": "green", "sail_b": "bone", "pattern": "border", "paint_a": "green", "paint_b": "red", "head": "bear"},
				{"sail_a": "bone", "pattern": "plain", "rail": "bare", "head": "curl"}]
			b.x = 420.0
			b.z = -230.0
			b.y = NAN
			b.sail = 2
			b.yaw = atan2(0.8, 0.35) + 0.5
			b.v = 6.0
			await s.wait(240)
			for i in L.size():
				b.x = 420.0
				b.z = -230.0
				Ship.dress(L[i], false)
				# the eye by her: the whole of her from ahead, then her stem from the side
				m.free_eye = true
				for q: Array in [["slook", Vector3(9.0, 3.4, 11.5), Vector3(0, 3.0, 0.5)], ["sstem", Vector3(4.2, 2.6, 7.2), Vector3(0, 1.75, 4.5)]]:
					var wide: float = m.cam.fov
					if q[0] == "sstem": m.cam.fov = 22.0   # from so far that she does not thin out before the eye
					for k in 26:
						m.cam.look_at_from_position(b.at() * (q[1] as Vector3), b.at() * (q[2] as Vector3))
						await s.wait(1)
					await snap.call("%s%d" % [q[0], i])
					m.cam.fov = wide
				m.free_eye = false
		"time":   # what she costs a frame: with her, without her, and in the plain shapes
			m.view.want = 6.0
			for q: String in ["warm", "with her", "without her", "with her", "far shapes"]:
				Ship.it.body.scale = Vector3.ONE
				if q == "without her":
					for n in Ship.it.body.get_children(): n.visible = false
				elif q != "far shapes":
					for n in Ship.it.body.get_children(): n.visible = true
				else: Ship.it._plainer(200.0)
				var worst := 0.0
				var t0 := Time.get_ticks_usec()
				var last := t0
				for k in 240:
					await s.wait(1)
					if q == "without her": Ship.it._parts.furl.visible = false
					var now := Time.get_ticks_usec()
					worst = maxf(worst, (now - last) / 1000.0)
					last = now
				print("%s: %.2f ms a frame, the worst %.1f" % [q, (Time.get_ticks_usec() - t0) / 240000.0, worst])
