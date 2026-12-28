extends Bot
## Whether the drawing gives way as it should: the steps by numbers, then as it goes on this computer now:   W=3440 H=1440 L=200 T=60 sh tools/run.sh bot=pace_test most=50 out=C:/folder
func play() -> void:
	UI.choices.fine = 0
	Pace.start()
	for i in 6: Pace.judge(30.0 - i * 2.0, 1.0)
	want(Pace.step == 3 and is_equal_approx(get_viewport().scaling_3d_scale, 0.67), "a busy card: the coarsest, and no further")
	for i in 40: Pace.judge(6.0, 0.4)
	want(Pace.step == 0 and get_viewport().scaling_3d_scale == 1.0, "a free one: the finest again")
	Pace._since = 99.0
	for i in 5: Pace.judge(30.0, 1.0)
	want(Pace.step == 0 and Pace._no_use > 0.0, "where a step saves nothing it stays the finest")
	Pace._no_use = 0.0
	var n := 0
	var was := Pace.step
	for i in 600:      # a card that is just too slow for the finest: it must not go to and fro for ever
		Pace._since += 0.6
		Pace.judge(14.0 * Pace._weight(Pace.step), 0.6)
		if Pace.step != was: n += 1
		was = Pace.step
	want(n < 16, "at the edge it changes seldom: %d times in six minutes" % n)
	UI.choices.fine = 2
	Pace.chosen()
	want(Pace.step == 2, "what is chosen holds")
	UI.choices.fine = 0
	Pace.chosen()
	Pace._patience = 5.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Play.chapter_one()
	for q in [["steading", 0.0, 36.0], ["shore", -196.0, 10.0]]:
		await tp(q[1], q[2], 0.0, 0.0)
		for turn in 4:
			var L := []
			var t0 := Time.get_ticks_usec()
			var t := t0
			while t - t0 < 2500000:
				await get_tree().process_frame
				var u := Time.get_ticks_usec()
				L.append((u - t) / 1000.0)
				main.step((u - t) / 1e6)
				Pace.tick((u - t) / 1e6)
				t = u
			L.sort()
			say("%s: %.0f a second, the middle %.1f ms, one in a hundred %.1f; drawn at %.2f" % [q[0], L.size() / 2.5, L[L.size() / 2], L[int(L.size() * 0.99)], Pace.STEPS[Pace.step]])
