extends RaidBot
## The walking net knows what hangs together: as the slow search says, and fast.   GODOT="--headless" sh tools/run.sh ground=raid place=vesterborg bot=net_test
func play() -> void:
	var N: Net = Wits.net
	var t0 := Time.get_ticks_usec()
	N._parts()
	say("%d by %d squares, %d runs, %.1f ms" % [N.w, N.h, N._root.size(), (Time.get_ticks_usec() - t0) / 1000.0])
	var R := RandomNumberGenerator.new()
	R.seed = 5
	var wrong := 0
	var apart := 0
	var slow := 0
	for round_ in 2:
		for n in 60:
			var a := N.near(N.x0 + R.randf() * N.w * 0.5, N.z0 + R.randf() * N.h * 0.5, 6.0)
			var b := N.near(N.x0 + R.randf() * N.w * 0.5, N.z0 + R.randf() * N.h * 0.5, 6.0)
			if a < 0 or b < 0: continue
			var t := Time.get_ticks_usec()
			var way := not N.grid.get_id_path(Vector2i(a % N.w, a / N.w), Vector2i(b % N.w, b / N.w)).is_empty()
			if not way: slow = maxi(slow, Time.get_ticks_usec() - t)
			if way != (N.part(a) == N.part(b)): wrong += 1
			if not way:
				apart += 1
				t = Time.get_ticks_usec()
				var p := N.short_of(N.place(a), N.place(b))
				if not N.is_free(p.x, p.y) or N.part(N.at(p.x, p.y)) != N.part(a): wrong += 1
				if p.distance_to(N.place(b)) > N.place(a).distance_to(N.place(b)) + 0.01: wrong += 1
		if round_ == 0:
			say("%d pairs apart while all is barred; the longest search in vain %.1f ms" % [apart, slow / 1000.0])
			for b: Dictionary in WaysIn.bars.duplicate(): WaysIn.beat(b, 99.0, h().p)
	want(wrong == 0, "the parts say what the search says: %d wrong" % wrong)
