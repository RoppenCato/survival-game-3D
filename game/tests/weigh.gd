extends Bot
## What stands before the eye, weighed by kind (Floyd, 2026-12-31): thousands of triangles of its near shape, of its far one, and of what throws a shadow; and what the card saves when a kind is left out.
##   W=3440 H=1440 sh tools/run.sh water=south bot=weigh "at=-2,284,-12,274" [groups="city_climb+city_flowerBox|city_laundry|..."] [hour=10] most=150 out=C:/folder
## groups: names' beginnings, + between those that go together, | between the groups, far:city_ for what is drawn a square at a time far off; each is taken away and laid back eight times, and the middle of the differences told: with others at the card a single one says nothing.

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	Play.S.day.t = float(main.args.get("hour", 10))
	var q: PackedFloat64Array = str(main.args.get("at", "-2,284,-12,274")).split_floats(",")
	await tp(q[0], q[1], q[2], q[3])
	await secs(4.0)
	var T: Things = Things.it
	var eye: Vector3 = main.cam.global_position
	var sum := {}
	var all := [0.0, 0.0, 0.0]
	for g in Things.kind_of.size():
		if Things.off[g] != 0: continue
		var k: Things.Kind = Things._list[Things.kind_of[g]]
		var d := Vector2(Things.raw[g * 16 + 9] - eye.x, Things.raw[g * 16 + 11] - eye.z).length()
		if k.tree or d > k.end or d > 400.0 or not k.ready: continue
		var o: Array = sum.get_or_add(k.name, [0, 0, 0.0, 0.0, 0.0, k])
		if d < k.full or k.lods < 2:
			o[0] += 1
			o[2] += _tris(k.name, 0)
		else:
			o[1] += 1
			o[3] += _tris(k.name, 1)
		if d < 104.0 and (k.cast if d > k.full else k.shade): o[4] += _tris(k.name, mini(1, k.lods - 1))
	var L := sum.keys()
	L.sort_custom(func(a: String, b: String) -> bool: return sum[a][2] + sum[a][3] > sum[b][2] + sum[b][3])
	for n: String in sum: for i in 3: all[i] += sum[n][2 + i]
	say("all: near %.0f, far %.0f, shadows %.0f thousand" % [all[0] / 1e3, all[1] / 1e3, all[2] / 1e3])
	for n: String in L.slice(0, 34):
		var o: Array = sum[n]
		say("%-26s near %3d at %5d = %4.0f   far %3d at %5d = %4.0f   shadow %4.0f   full to %.0f, seen to %.0f" % [n, o[0], _tris(n, 0), o[2] / 1e3, o[1], _tris(n, 1), o[3] / 1e3, o[4] / 1e3, o[5].full, o[5].end])
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for s: String in str(main.args.get("groups", "")).split("|", false):
		var names := Array(s.split("+"))
		var R: Array[RID] = []
		for g: int in T.rids:
			if names.any(func(n: String) -> bool: return Things._list[Things.kind_of[g]].name.begins_with(n)): R.append_array(T.rids[g])
		for m in T._many:      # far:city_ the many far off, which are drawn a square at a time
			if m.up > 0 and names.any(func(n: String) -> bool: return n.begins_with("far:") and m.name.begins_with(n.substr(4))): R.append(m.rid)
		var D: Array[float] = []
		var was: Array[float] = []
		for i in 8:
			var a := await _card(vp)
			for r in R: RenderingServer.instance_set_visible(r, false)
			var b := await _card(vp)
			for r in R: RenderingServer.instance_set_visible(r, true)
			D.append(a - b)
			was.append(a)
		D.sort()
		was.sort()
		say("without %-60s %5.2f ms less of %.2f  (%s)" % [s, (D[3] + D[4]) / 2.0, was[0], ", ".join(D.map(func(v: float) -> String: return "%.2f" % v))])

func _tris(n: String, lod: int) -> int:
	var m: ArrayMesh = Data.mesh(n, lod)
	var c := 0
	for s in m.get_surface_count(): c += (m.surface_get_array_index_len(s) if m.surface_get_array_index_len(s) > 0 else m.surface_get_array_len(s)) / 3
	return c

## The least the card took in a quarter of a second.
func _card(vp: RID) -> float:
	for i in 5: await get_tree().process_frame
	var least := 1e9
	var t := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t < 250000:
		main.step(0.0)
		await get_tree().process_frame
		least = minf(least, RenderingServer.viewport_get_measured_render_time_gpu(vp))
	return least
