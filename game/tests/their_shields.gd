extends "res://tests/arms_look.gd"
## Their shields in one sheet, a man a row: hanging, up, struck on it, drawing back (early, late), the stroke as it counts, the rest after it. `d=2.4` how far off he stands.
##   W=1290 H=720 sh tools/run.sh bot=their_shields out=C:/folder [with=axeman,sword,spearman,captain] [blow=1 which of his blows] [d=2.4] [cut=0.45]

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.start()
	UI.shut()
	Main.it.sky.hour = 11.0
	var cell := 480
	var kinds := String(main.args.get("with", "axeman,sword,spearman")).split(",")
	var sheet := Image.create_empty(cell * 7, cell * kinds.size(), false, Image.FORMAT_RGB8)
	for r in kinds.size():
		he(["ironSword"], "leather", true)
		var b := post(kinds[r], float(main.args.get("d", "2.4")))
		b.yaw = atan2(main.hero.p.x - b.p.x, main.hero.p.z - b.p.z)
		b.st = "close"
		b.t = 9.0
		b.up = -1.0
		var A: Dictionary = b.K.atk[int(main.args.get("blow", "0"))]
		on_(50)
		for c in 7:
			match c:
				1:
					up(b)
					on_(20)
				2:
					b.gave = 0.30
					on_(5)
				3:
					b.up = -0.1
					b.a = A
					b.st = "wind"
					b.wt = A.wind
					b.t = A.wind
					on_(int(A.wind * 25.0))
				4: on_(int(A.wind * 28.0))
				5:
					b.st = "strike"
					b.did = true
					b.t = A.dur
					on_(int(A.dur * A.hit * 60.0) + 1)
				6:
					b.st = "rest"
					b.a = {}
					b.t = 0.8
					on_(int(main.args.get("late", "12")))
			main.step(0.0001)
			for i in 2: await RenderingServer.frame_post_draw
			var m := get_viewport().get_texture().get_image()
			var s := int(m.get_height() * float(main.args.get("cut", "0.45")))
			m = m.get_region(Rect2i(int(m.get_width() * 0.5 - s * 0.72), int(m.get_height() * 0.40 - s * 0.10), s, s))
			m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
			m.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(c * cell, r * cell))
	sheet.save_png("%s/theirs.png" % out)
