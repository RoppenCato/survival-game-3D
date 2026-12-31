extends Bot
## What shapes made anew cost the card, however many others use it too: at each place the old and the new ones take turns in one and the same run, under the same eye.
##   W=3440 H=1440 L=200 T=230 sh tools/run.sh [water=south] bot=shape_ab most=220 old=C:/folder "spots=quay:0,392,0,300|market:4,307,0,290" [turns=10]
## old: a folder with the old <name>.<level>.res of what is to be weighed (git show <commit>:game/shapes/<file> > ...)

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	if Waters.at_home(): Play.chapter_one()
	await _live(1.0)
	await idle(6.0)
	var L := []      # [the mesh the game holds, the old surfaces, the new ones]
	for f in DirAccess.get_files_at(main.args.old):
		var n := f.trim_suffix(".res")
		var m := Data.mesh(n.get_basename(), n.get_extension().to_int())
		var o := load((main.args.old as String).path_join(f)) as ArrayMesh
		if m and o: L.append([m.get_rid(), _surfaces(o), _surfaces(m), o])
	say("%d shapes" % L.size())
	for q in (main.args.spots as String).split("|", false):
		var p := q.get_slice(":", 1).split_floats(",")
		await tp(p[0], p[1], p[2], p[3])
		await _live(3.0)
		var T := [PackedFloat32Array(), PackedFloat32Array()]
		var N := [0, 0]
		for t in int(main.args.get("turns", 10)) * 2:
			var now := (t + t / 2) % 2      # old new new old old new ...: what drifts falls on both
			_swap(L, now)
			await _live(0.35)
			await _live(0.7, func() -> void: T[now].append(RenderingServer.viewport_get_measured_render_time_gpu(id)))
			N[now] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		_swap(L, 1)      # before he goes on: what he stands on is worked out from the shape the game knows, and it must be the one in there
		var a := []
		for now in 2:
			T[now].sort()
			var n: int = T[now].size()
			a.append_array([T[now][n / 10], T[now][n / 2], N[now] / 1000])
		say("%-10s the card, old %.2f and new %.2f ms (a tenth under), %.2f and %.2f (middle); %d and %d thousand triangles" % [q.get_slice(":", 0), a[0], a[3], a[1], a[4], a[2], a[5]])

func _swap(L: Array, now: int) -> void:
	for e in L:
		RenderingServer.mesh_clear(e[0])
		for s: Dictionary in e[1 + now]: RenderingServer.mesh_add_surface(e[0], s)

func _surfaces(m: ArrayMesh) -> Array:
	return range(m.get_surface_count()).map(func(i: int) -> Dictionary: return RenderingServer.mesh_get_surface(m.get_rid(), i))

## The world goes on in real time, the eye stands still.
func _live(s: float, f := Callable()) -> void:
	var t0 := Time.get_ticks_usec()
	var t := t0
	while t - t0 < s * 1e6:
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		var dt := (u - t) / 1e6
		t = u
		Play.S.hp = 100.0
		main.step(minf(dt, 0.05))
		if f.is_valid(): f.call()
