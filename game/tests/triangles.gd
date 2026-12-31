extends Bot
## What each kind of thing costs in triangles where he stands (weigh.gd reckons it and asks the card; this counts what is really drawn): seen near, thrown again as shadow, and among the many far off (things.gd, _far). Counted by taking it away for a moment and looking four ways round, so other games beside it do not matter.
## A kind's shadow is good to a tenth of a million or so and is not summed up: where a lamp or a hearth throws shadows, taking anything away has them drawn anew, and that is charged to it.
##   W=1720 H=720 L=300 T=200 sh tools/run.sh water=south bot=triangles most=190 "spots=market:4,307|great:-22,258" [top=30] out=C:/folder

func _tris(vp: RID) -> Vector2:
	var S := RenderingServer
	return Vector2(S.viewport_get_render_info(vp, S.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, S.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), S.viewport_get_render_info(vp, S.VIEWPORT_RENDER_INFO_TYPE_SHADOW, S.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)) / 1e6

func _round(vp: RID, turns: Array) -> Vector2:
	var s := Vector2.ZERO
	for a: float in turns:
		main.cam.global_rotation.y = a
		for i in 2: await RenderingServer.frame_post_draw
		s += _tris(vp) / turns.size()
	return s

func play() -> void:
	await idle(3.0)
	var T: Things = Things.it
	var vp := get_viewport().get_viewport_rid()
	var S := RenderingServer
	var turns := range(4).map(func(i: int) -> float: return i * TAU / 4 + 0.3)
	for t: String in (main.args.get("spots", "market:4,307|great:-22,258|cloth:0,170|yard:24,50|humle:-302,240") as String).split("|", false):
		var q := t.get_slice(":", 1).split_floats(",")
		await tp(q[0], q[1])
		await idle(4.0)
		main.set_process(false)      # nothing moves from here on
		var all := await _round(vp, turns)
		for i in 12:      # until two rounds say the same: right after he has come there the shadows are still being laid out, and every kind would be charged with the difference
			var again := await _round(vp, turns)
			var same := again.distance_to(all) < 0.004
			all = again
			if same: break
		var L := []
		var far_of := {}
		for m in T._many: far_of.get_or_add(m.name, []).append(m.rid)
		var live := {}
		for g: int in T.rids: if T.off[g] == 0: live.get_or_add(T._list[T.kind_of[g]].name, []).append_array(T.rids[g])
		var names := {}
		for n in live: names[n] = true
		for n in far_of: names[n] = true
		for n: String in names:
			for r: RID in live.get(n, []): S.instance_set_visible(r, false)
			var a := await _round(vp, turns)
			for r: RID in far_of.get(n, []): S.instance_set_visible(r, false)
			var b := await _round(vp, turns)
			for r: RID in live.get(n, []) + far_of.get(n, []): S.instance_set_visible(r, true)
			L.append([n, all.x - a.x, all.y - a.y, a.x - b.x, live.get(n, []).size()])
		var after := await _round(vp, turns)
		main.set_process(true)
		L.sort_custom(func(a: Array, b: Array) -> bool: return a[1] + a[2] + a[3] > b[1] + b[2] + b[3])
		var s := [0.0, 0.0, 0.0]
		for l in L: for i in 3: s[i] += l[1 + i]
		say("%s: %.2f million seen, %.2f in shadows; of it things near %.2f, far off %.2f" % [t.get_slice(":", 0), all.x, all.y, s[0], s[2]])
		if after.distance_to(all) > 0.02: say("   !! not to be trusted: with everything back it is %.2f seen, %.2f in shadows" % [after.x, after.y])
		for l: Array in L.slice(0, int(main.args.get("top", 30))): say("   %-26s near %.2f  shadow %.2f  far %.2f   (%d drawn)" % l)
