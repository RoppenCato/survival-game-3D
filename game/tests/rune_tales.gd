extends Bot
## The small scenes of the runes' board, all of them on one sheet at four moments:   W=1920 H=1440 sh tools/run.sh bot=rune_tales out=C:/folder

func play() -> void:
	var l := Runes.DEF.keys()
	var s := UiSlate.new()
	var u := [0.0]
	s.paint = func(c: Control) -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e3d3aa"))
		var k := minf(c.size.x / (6 * (UiRuneTales.WIDE + 16)), c.size.y / (6 * (UiRuneTales.HIGH + 34)))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * k)
		for i in l.size():
			var at := Vector2(i % 6 * (UiRuneTales.WIDE + 16) + 8, i / 6 * (UiRuneTales.HIGH + 34) + 26)
			UiLook.write(c, Runes.DEF[l[i]].n, at + Vector2(6, -4), 20, UiLook.INK, UiLook.bold)
			UiRuneTales.draw(c, l[i], at, u[0])
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI.it.add_child(s)
	for q: String in String(main.args.get("at", "0.30,0.44,0.56,0.70")).split(","):
		u[0] = float(q) * UiRuneTales.LONG
		s.queue_redraw()
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/tales_%s.png" % [out, q.replace("0.", "")])
	want(true, "%d scenes drawn" % l.size())
