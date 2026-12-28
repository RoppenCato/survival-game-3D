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
			button(MOUSE_BUTTON_LEFT)
			cell = 562
			for i in 9:
				ticks(12)
				await snap("%s%d" % [kind[0], i])
			button(MOUSE_BUTTON_LEFT, false)
			ticks(60)
