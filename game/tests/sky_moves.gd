extends Bot
## Whether the sky glides or ticks ("Things must glide, nothing ticks"), and what it costs the card. The eye stands still over the sea and looks up; the clock runs as in play. Each frame is held against the one before it:
## no frame may change more than those beside it. "turn" goes over from one day's clouds to the next's, thirty frames a second.
##   W=1290 H=540 T=170 sh tools/run.sh bot=sky_moves most=165 [only=noon,evening,rain,turn] [out=C:/folder row=1]
##   W=3440 H=1440 T=60 sh tools/run.sh bot=sky_moves only=cost      the sky and the clouds on and off by turns, so that it holds when the card has other work beside it

const FPS := 60.0
const SCENES := {"noon": [12.0, "clear", 1, 2.0, 60.0], "many": [13.0, "clear", 2, 2.0, 60.0], "evening": [19.9, "clear", 2, 2.0, 60.0], "rain": [13.0, "rain", 1, 2.0, 60.0], "night": [0.5, "clear", 3, 2.0, 60.0], "turn": [6.05, "clear", 1, 40.0, 30.0]}

func play() -> void:
	Play.chapter_one()
	await tp(62.0, 4.0, 62.0, 14.0)
	h().visible = false
	UI.it.hud.visible = false
	main.free_eye = true
	var only: PackedStringArray = main.args.get("only", ",".join(SCENES.keys())).split(",")
	for k: String in only:
		if k == "cost": await _cost()
		else: await _look_at(k, SCENES[k])

func _look(pitch: float) -> void: main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-pitch, -1.2 + PI, 0)), Vector3(-252.0, 2.4, 12.0))

func _begin(hour: float, kind: String, day: int) -> void:
	Sky3.set_kind(kind)
	Play.S.day.t = hour
	Sky3.to(hour, day)
	for i in 400: Sky3.tick(0.1)
	Play.S.day.t = hour
	Sky3.to(hour, day)

func _shot() -> Image:
	await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.convert(Image.FORMAT_RGB8)
	return m.get_region(Rect2i(0, 0, m.get_width(), m.get_height() * 7 / 10))

func _look_at(name_: String, at: Array) -> void:
	_begin(at[0], at[1], at[2])
	_look(-0.45)
	for i in 8:
		main.step(1.0 / at[4])
		_look(-0.45)
		await _shot()
	var d := PackedFloat32Array()
	var last: Image = await _shot()
	if main.args.has("row"): last.save_png("%s/%s_0.png" % [out, name_])
	for i in int(at[3] * at[4]):
		main.step(1.0 / at[4])
		_look(-0.45)
		var b: Image = await _shot()
		d.append(b.compute_image_metrics(last, false).mean)
		if main.args.has("row") and d.size() > 6 and d[-1] > d[-2] + 0.05:      # the two frames of a leap
			last.save_png("%s/%s_leap%d_a.png" % [out, name_, d.size()])
			b.save_png("%s/%s_leap%d_b.png" % [out, name_, d.size()])
		last = b
	if main.args.has("row"):
		last.save_png("%s/%s_1.png" % [out, name_])
		FileAccess.open("%s/%s_row.txt" % [out, name_], FileAccess.WRITE).store_string(" ".join(Array(d).map(func(x: float) -> String: return "%.3f" % x)))
	var most := 0.0
	var where := 0
	for i in range(4, d.size() - 4):
		var by := d.slice(i - 4, i + 5)
		by.sort()
		if d[i] - by[4] > most:
			most = d[i] - by[4]
			where = i
	var all := d.duplicate()
	all.sort()
	say("%s: a frame changes %.4f; the worst, number %d, %.4f more than those beside it" % [name_, all[all.size() / 2], where, most])
	var may: float = 0.05 + 0.15 * all[all.size() / 2]      # rain is never twice the same
	want(most < may, "%s: it glides (%.4f, may be %.2f)" % [name_, most, may])

## By turns with and without, twenty times over; the middle one of the differences.
func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for q in [["noon, day 1", 12.0, "clear", 1, -0.24], ["many, day 2, up", 13.0, "clear", 2, -0.6], ["flocks, day 6, up", 13.0, "clear", 6, -0.6], ["evening", 20.0, "clear", 1, -0.24], ["storm", 13.0, "storm", 1, -0.24], ["night", 0.5, "clear", 3, -0.5]]:
		_begin(q[1], q[2], q[3])
		_look(q[4])
		var l := []
		for i in 20:
			var g := [0.0, 0.0]
			for on in 2:
				main.sky.visible = on == 1
				for j in 9:
					await get_tree().process_frame
					if j > 3: g[on] += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 5.0
			l.append(g[1] - g[0])
		l.sort()
		say("%-20s the sky and the clouds %.2f ms on the card (from %.2f to %.2f)" % [q[0], l[10], l[4], l[15]])
	main.sky.visible = true
	for busy: float in [0.0, 1e6]:
		Clouds.it._busy = busy
		var t0 := Time.get_ticks_usec()
		for i in 400: Sky3.tick(0.004)
		say("the sky's own code: %.3f ms a frame%s" % [(Time.get_ticks_usec() - t0) / 400000.0, ", as a day's clouds change" if busy else ""])
	Clouds.it._busy = 0.0
