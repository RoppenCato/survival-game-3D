extends RefCounted
## What is built for the pictures and the measuring: do build small | great | none (tools/run.sh play="do build small; ...")

func run(s: Node, what: String) -> void:
	if what.begins_with("cost"):
		await cost(s, what)
		return
	var v := what.split(",")
	Build.clear()
	var x := float(v[1]) if v.size() > 2 else -24.0
	var z := float(v[2]) if v.size() > 2 else 36.0
	var L := []
	if v[0] == "small": L = House.small(x, z)
	if v[0] == "great": L = House.great(x, z)
	var t := Time.get_ticks_msec()
	for q: Array in L: Build.place(q[0], q[1], q[2], q[3], q[4])
	for p in Build.parts: p.pop = 1.0
	print("%d pieces in %d ms" % [Build.parts.size(), Time.get_ticks_msec() - t])
	for f in Build.changed:
		t = Time.get_ticks_usec()
		f.call()
		print("what follows on the ground: %.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	await s.wait(3)

## How long a frame takes with the pieces and without them, from where he stands: do build cost
func cost(s: Node, name_: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var vp := s.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for on in [true, false]:
		for p in Build.parts:
			for r: RID in [p.rid, p.leaf_rid]: if r.is_valid(): RenderingServer.instance_set_visible(r, on)
		await s.wait(40)
		var t := Time.get_ticks_usec()
		var gpu := 0.0
		var cpu := 0.0
		for i in 150:
			await s.get_tree().process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 150.0
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) / 150.0
		print("%s %s: frame %.2f ms, card %.2f, drawing calls' time %.2f, game code %.2f, triangles %d k, calls %d" % [name_, "with" if on else "without", (Time.get_ticks_usec() - t) / 150e3, gpu, cpu,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
