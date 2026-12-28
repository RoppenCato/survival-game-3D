extends Sheet
## The eye itself where it has the least room: in the thickest of the spruces, and at a tree with the axe. W=1200 H=675.

func play() -> void:
	var h: Hero = main.hero
	var v: View = main.view
	Sky3.to(12.0)
	if on("spruce"):
		# the places with the most spruce round them on the starter island
		var L := []
		for n: String in Things.kinds:
			if Things.kinds[n].mat != "fir" or not Things.kinds[n].tree: continue
			for i: int in Things.kinds[n].n:
				var o := Things.xf(Things.index(n, i)).origin
				if absf(o.x) < 95.0 and absf(o.z) < 95.0: L.append(Vector2(o.x, o.z))
		var best := []
		for i in range(0, L.size(), 3):
			var p: Vector2 = L[i] + Vector2(1.3, 0.6)
			var n := 0
			for o: Vector2 in L: n += 1 if o.distance_to(p) < 6.0 else 0
			best.append([n, p])
		best.sort_custom(func(a, b): return a[0] > b[0])
		say("%d spruces; the thickest: %s" % [L.size(), best.slice(0, 3)])
		for j in 2:
			var p: Vector2 = best[j * 5][1]
			h.place(Vector3(p.x, Land.height(p.x, p.y), p.y), 0.0)
			var all: Image
			for i in 8:
				v.yaw = i * TAU / 8.0
				v.pitch = 0.16 if i % 2 else 0.38
				ticks(50)
				var m := await picture()
				if all == null: all = Image.create_empty(m.get_width() * 2, m.get_height() * 4, false, m.get_format())
				all.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(m.get_width() * (i % 2), m.get_height() * (i / 2)))
			all.save_png("%s/spruce%d.png" % [out, j])
	if on("chop"):
		Play.give("stoneAxe", 1, true)
		Play.give("stonePick", 1, true)
		for kind: Array in [["tree", "stoneAxe"], ["rock", "stonePick"]]:
			var L := near(func(g): return g.k == kind[0])
			if L.is_empty():
				say("!! no " + kind[0])
				continue
			var g = L[0]
			h.place(Vector3(g.x + 1.6, Land.height(g.x + 1.6, g.z), g.z), -1.57)
			v.yaw = -1.57
			v.pitch = 0.2
			await hand(kind[1])
			await go(g.x, g.z, g.get("r", 0.4) + 1.0, 6.0)
			v.yaw = atan2(g.x - h.p.x, g.z - h.p.z)
			ticks(60)
			button(MOUSE_BUTTON_LEFT)
			cell = 562
			# the eye looks where he has it look, from the first stroke until long after the last (Robin, 2026-12-28)
			var off := 0.0
			var far := Vector2(1e9, 0)
			for i in 600:
				if i == 400: button(MOUSE_BUTTON_LEFT, false)
				ticks(1)
				var d := -main.cam.global_basis.z
				off = maxf(off, absf(angle_difference(atan2(d.x, d.z), v.yaw)))
				var m := Vector2(main.cam.global_position.x - h.p.x, main.cam.global_position.z - h.p.z).length()
				far = Vector2(minf(far.x, m), maxf(far.y, m))
				if i % 40 == 0 and i < 360: await snap("%s%d" % [kind[0], i / 40])
			say("%sthe eye at a %s: turned %.4f by itself, %.2f to %.2f m off" % ["!! " if off > 0.002 or far.y - far.x > 0.3 else "", kind[0], off, far.x, far.y])
	if on("up"):      # steeply up and down again: he melts away and comes back
		h.place(Vector3(6, Land.height(6, 12), 12), 0.4)
		v.yaw = 0.4
		ticks(60)
		cell = 700
		for way: float in [-1.0, 1.0]:
			for i in 15:
				for j in 3:
					v.pitch = clampf(v.pitch + way * 0.025, -0.95, 0.16)
					ticks(1)
				await snap("up%s%02d" % ["a" if way < 0.0 else "b", i])
	if on("back"):    # something close behind him, and somebody before him
		var who := Fig.person({"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"]})
		main.add_child(who)
		var R := Houses.HOUSE
		var cx: float = (R.x0 + R.x1) / 2.0
		var cz: float = (R.z0 + R.z1) / 2.0
		for q: Array in [["wall", R.x1 + 0.6, cz, PI / 2.0], ["wall2", R.x0 - 0.6, cz, -PI / 2.0], ["gable", cx - 1.5, R.z0 - 0.6, PI], ["corner", R.x0 + 0.8, R.z0 + 0.8, PI / 4.0], ["inside", R.x1 - 0.7, cz, -PI / 2.0], ["inside2", cx, R.z0 + 0.7, 0.0]]:
			h.place(Vector3(q[1], Land.height(q[1], q[2]), q[2]), q[3])
			var at := h.p + Vector3(sin(q[3]), 0, cos(q[3])) * 1.5
			who.position = at
			who.rotation.y = q[3] + PI
			who.play("idle")
			v.yaw = q[3]
			v.pitch = 0.16
			ticks(1)
			for i in 90:
				who.tick(S)
				ticks(1)
			await snap("back_" + q[0])
			say("%s: %.2f m off, squeezed %.2f, %.2f beside" % [q[0], v.got, v.tight, v.beside])
			who.position.y -= 50.0
			hold("w")
			for i in 6:
				ticks(10)
				await snap("back_%s_go%d" % [q[0], i])
			hold("w", 0.0)
		who.queue_free()
	if on("cost"):    # what the eye costs: in the open, with a wall at its back, in a room, and as it chooses its way round a tree
		var R := Houses.HOUSE
		var g = near(func(g): return g.k == "tree")[0]
		for q: Array in [["open", 6.0, 12.0, 0.4], ["wall", R.x1 + 0.6, (R.z0 + R.z1) / 2.0, PI / 2.0], ["room", R.x1 - 0.7, (R.z0 + R.z1) / 2.0, -PI / 2.0], ["tree", g.x + 1.6, g.z, -PI / 2.0], ["open again", 6.0, 12.0, 0.4], ["meadow", -14.0, 26.0, 1.0]]:
			h.place(Vector3(q[1], Land.height(q[1], q[2]), q[2]), q[3])
			v.yaw = q[3]
			v.pitch = 0.16
			ticks(60)
			var all := 0
			var worst := 0
			var slow := 0
			for i in 240:
				var t := Time.get_ticks_usec()
				v.tick(S, h)
				t = Time.get_ticks_usec() - t
				all += t
				worst = maxi(worst, t)
				if t > 500: slow += 1
			say("COST the eye, %s: %.3f ms a frame, at most %.3f, over half a millisecond %d times of 240; squeezed %.2f" % [q[0], all / 240000.0, worst / 1000.0, slow, v.tight])
