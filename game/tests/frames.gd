extends Bot
## The frame rate where it is heaviest, each place run through in real time with the eye going round:
##   W=3440 H=1440 L=200 T=230 sh tools/run.sh bot=frames most=220 [only=steading,pine,weather] ["spots=quay:0,392,0,300|market:4,307,0,290"] [hour=10] [slow=1: tells of each slow frame] out=C:/folder       (nobody else on the card)

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	if Waters.at_home(): Play.chapter_one()
	if main.args.has("hour"): Play.S.day.t = float(main.args.hour)
	await _live(1.0)
	await idle(8.0)
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	var here := func(name_: String) -> bool: return only.is_empty() or name_ in only
	var L: Array = [["steading", 0.0, 36.0, 0.0, 30.0]]
	for sp: String in ["pine", "oak"]:      # the thickest wood of each kind on the big island, and on the first
		for big: bool in [true, false]:
			var best: Dictionary = {}
			var most := 0
			for g: Dictionary in Things.grow:
				if g.k != "tree" or g.sp != sp or (g.x > 200.0) != big or g.id % 7: continue
				var n := Gather.around(g.x, g.z, 22.0).filter(func(q: Dictionary) -> bool: return q.k == "tree" and q.sp == sp).size()
				if n > most:
					most = n
					best = g
			if not best.is_empty(): L.append(["%s wood%s (%d trees within 22 m)" % [sp, ", big island" if big else "", most], best.x + 1.5, best.z + 1.5, best.x + 9.0, best.z + 9.0])
	for v in Data.home().v_places: L.append([v.name, v.x + 16.0, v.z + 16.0, v.x, v.z])
	if main.args.has("spots"):      # places of one's own instead:  "spots=quay:0,392,0,300|market:4,307,0,290"  (where he stands, where he looks)
		L = Array((main.args.spots as String).split("|", false)).map(func(t: String) -> Array: return [t.get_slice(":", 0)] + Array(t.get_slice(":", 1).split_floats(",")))
	for q in L:
		if here.call(q[0].get_slice(" ", 0)): await _at(q)
	if here.call("weather") and not main.args.has("spots"):
		var v: Dictionary = Data.home().v_places[0]
		for k: String in ["storm", "rain", "mist"]:
			Weather.set_kind(k)
			await _at([k + " in " + v.name, v.x + 16.0, v.z + 16.0, v.x, v.z], 40.0)
		Weather.set_kind("fair")
		await secs(40.0)
		Play.S.day.t = 23.0
		await _at(["night in " + v.name, v.x + 16.0, v.z + 16.0, v.x, v.z])
		Play.S.day.t = 11.0
		Play.S.season = "winter"
		await _at(["winter in " + v.name, v.x + 16.0, v.z + 16.0, v.x, v.z], 70.0)
		if L.size() > 2: await _at(["winter, " + L[1][0], L[1][1], L[1][2], L[1][3], L[1][4]])

## Lets the world go on in real time, a step for every frame; the time each part took, if asked for.
func _live(s: float, f := Callable()) -> void:
	var t0 := Time.get_ticks_usec()
	var t := t0
	while t - t0 < s * 1e6:
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		var dt := (u - t) / 1e6
		t = u
		Play.S.hp = 100.0
		if f.is_valid(): main.view.yaw += 0.9 * dt
		main.step(minf(dt, 0.05))
		if f.is_valid(): f.call(dt * 1000.0, (Time.get_ticks_usec() - u) / 1000.0)

func _at(q: Array, settle := 0.0) -> void:
	await tp(q[1], q[2], q[3], q[4])
	if settle: await secs(settle)
	await _live(1.5)
	key(KEY_W)
	var L := PackedFloat32Array()
	var C := PackedFloat32Array()
	var G := PackedFloat32Array()      # a tenth of them took the card less than its tenth: that number hardly moves when others use the card too
	var sum := [0.0, 0.0, 0.0]      # the card, its most, the drawing calls
	var id := get_viewport().get_viewport_rid()
	await _live(5.0, func(dt: float, code: float) -> void:
		L.append(dt)
		C.append(code)
		if main.args.has("slow") and dt > 24.0: say("   slow: %.0f ms, of it our code %.1f, drawing calls %.1f" % [dt, code, RenderingServer.viewport_get_measured_render_time_cpu(id)])
		var g := RenderingServer.viewport_get_measured_render_time_gpu(id)
		sum[0] += g
		G.append(g)
		sum[1] = maxf(sum[1], g)
		sum[2] += RenderingServer.viewport_get_measured_render_time_cpu(id))
	key(KEY_W, false)
	if main.args.has("pics"): await pic("fr%d" % int(q[1]))
	var n := L.size()
	L.sort()
	G.sort()
	C.sort()
	say("%-46s %4.0f a second; middle %.1f ms, one in a hundred %.1f, worst %.1f, over 16 ms %d; card %.1f (a tenth of them under %.2f, most %.1f), drawing calls %.1f, code %.1f (one in a hundred %.1f)" % [q[0], n / 5.0, L[n / 2], L[int(n * 0.99)], L[-1], (L as Array).filter(func(x: float) -> bool: return x > 16.0).size(), sum[0] / n, G[n / 10], sum[1], sum[2] / n, C[n / 2], C[int(n * 0.99)]])
