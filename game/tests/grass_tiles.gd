extends Bot
## The grass and the small things in their tiles (src/small.gd) laid over the one shape a row was until 2026-12-31: the same eye twice in a world that stands still, point against point.
##   W=3440 H=1440 T=290 L=400 sh tools/run.sh [water=south|north] bot=grass_tiles most=280 [season=winter] [kind=storm] [n=100] [seed=7] [out=C:/folder: what differs]     nought may differ
##   ... swing=1 [places=1]     he turns right round, runs meanwhile, and is thrown about: every frame of it
##   ... cave=1       under the mountain, where it should all be left out
##   ... each=30     no picture: every single one of them reckoned after, at so many places: none is left out that the shader would draw, and each stands within the bounds of its tile
##   ... own=1        our own code each frame on a run of a minute, how many are drawn, what the load takes
##   ... ms=6 ["spots=market:4,307|yard:24,50"]     the card in turn: tiles, one shape, no grass; level, down, up
const SPOTS := {"": {"steading": Vector2(0, 36), "wood": Vector2.INF, "brynjasmark": Vector2.INF}, "south": {"market": Vector2(4, 307), "great street": Vector2(-22, 258), "humleby": Vector2(-302, 240)}, "north": {}}

var one := Node3D.new()        ## the rows as they were
var back := Node3D.new()       ## and drawn from the last to the first
var win: Viewport
var shots := 0
var firsts := 0
var again := 0
var parts := 0
var ties := 0
var points := 0
var worst := 0

func _old(into: Node3D, id: String) -> void:
	for r: Small.Row in Small.it.rows:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = r.mesh
		mm.instance_count = r.n
		mm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
		for i in r.n: mm.set_instance_transform(i, Transform3D.IDENTITY)
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		var code := r.mat.shader.code
		var f := "grass" if "grass.gdshaderinc" in code else "small"
		var text := FileAccess.get_file_as_string("res://shaders/%s.gdshaderinc" % f)
		assert("=INSTANCE_CUSTOM" in text)
		m.shader.code = code.replace("#include \"res://shaders/%s.gdshaderinc\"" % f, text.replace("=INSTANCE_CUSTOM", "=seedOf(" + id % r.n + ",SEED)"))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		into.add_child(mi)
	main.add_child(into)
	into.visible = false

func _way(k: String) -> void:
	Small.it.visible = k == "tiles"
	one.visible = k == "one"
	back.visible = k == "back"
	for o: Node3D in [one, back]: for i in o.get_child_count(): (o.get_child(i) as Node3D).visible = Small.it.rows[i] != Small.spring or Small.spring.visible

var here := []
var before := []

func _eye(at: Vector3, yaw: float, pitch: float) -> void:
	before = here
	here = [at, yaw, pitch]
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), at)
	main.light_up()

func _shoot(k: String) -> Image:
	_way(k)
	await RenderingServer.frame_post_draw
	return win.get_texture().get_image()

## Both ways from where the eye stands now, and how many points differ: tiles first, in the very frame the eye has moved in, so that nothing may be late; then the one shape; then tiles once more.
## Two things are no fault. The first frame after a leap is not wholly what the next is, whatever is drawn (a thing's far shape gives way to the near one a frame later; control=one: the one shape three times over): then the
## leap is made once more with the one shape, first frame against first frame. And where two blades cross at one and the same
## depth the one drawn last is seen, a point here and there: the order is another in tiles (control=back shows as many: the one shape, drawn from its last to its first).
func _pair(say_: String) -> bool:
	var k: String = main.args.get("control", "tiles")
	var a := await _shoot(k)
	var b := await _shoot("one")
	var c := await _shoot(k)
	shots += 1
	var x := _differ(a, b, 1)
	var y := _differ(c, b, 1)
	if c.get_data() != b.get_data(): parts += 1
	if a.get_data() != b.get_data(): firsts += 1
	if y[0]:
		ties += 1
		points += y[0]
		worst = maxi(worst, y[1])
	if x[0] > CROSS and before:
		var now_ := here
		_eye.callv(before)
		await _shoot("one")
		_eye.callv(now_)
		b = await _shoot("one")
		x = _differ(a, b, 1)
		again += 1
	if maxi(x[0], y[0]) <= CROSS: return true
	say("!! %s: %d points differ in the first frame, by %d at the most, in %s; %d afterwards, by %d, in %s" % ([say_] + x + y))
	if out:
		a.save_png(out + "/differs%d_a.png" % shots)
		b.save_png(out + "/differs%d_b.png" % shots)
	return false

const CROSS := 40      ## so many points of a picture may be ties between two blades

## How many points differ by more than so much, by how much at the most, and where.
func _differ(a: Image, b: Image, least: int) -> Array:
	var x := a.get_data()
	var y := b.get_data()
	if x == y: return [0, 0, ""]
	var m := int(a.compute_image_metrics(b, false).max)
	if m <= least: return [0, 0, ""]
	var n := 4 if a.get_format() == Image.FORMAT_RGBA8 else 3
	var many := 0
	var box := Rect2i()
	for i in range(0, x.size(), n):
		if absi(x[i + 1] - y[i + 1]) <= least and absi(x[i] - y[i]) <= least and absi(x[i + 2] - y[i + 2]) <= least: continue
		var q := Vector2i(i / n % a.get_width(), i / n / a.get_width())
		box = Rect2i(q, Vector2i.ONE) if many == 0 else box.expand(q)
		many += 1
	return [many, m, box]

func _said() -> String: return "%d the same to the last point, %d with points off by one part of 255, %d with more than that where blades cross: %d points in all, by %d at the most; %d first frames not wholly the next, %d leaps made again" % [shots - parts, parts - ties, ties, points, worst, firsts, again]

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	win = get_viewport()
	if Waters.at_home(): Play.chapter_one()
	UI.it.hud.visible = false
	_old(one, "INSTANCE_ID+%d*0")
	if main.args.get("control") == "back": _old(back, "%d-1-INSTANCE_ID")
	if main.args.has("season"): Sky3.set_season(main.args.season, true)
	if main.args.has("kind"): Sky3.set_kind(main.args.kind)
	main.sky.hour = float(main.args.get("hour", "11"))
	Play.S.day.t = main.sky.hour
	main.sky.tick(0.0, true)
	await step(30)
	if main.args.has("own"): await _cost()
	elif main.args.has("ms"): await _ms()
	elif main.args.has("swing"): await _swing()
	elif main.args.has("each"): _each()
	elif main.args.has("cave"): await _cave()
	else: await _same()

## Somewhere on land, by lot.
func _spot() -> Vector2:
	for i in 4000:
		var l: Land.Isle = Land.isles[randi() % Land.isles.size()]
		var p := Vector2(randf_range(l.x0, l.x1), randf_range(l.z0, l.z1))
		if l.role == "skerry" and randf() < 0.9: continue
		var y := Land.height(p.x, p.y)
		if y > (-0.4 if randf() < 0.1 else 0.3): return p
	return Vector2.ZERO

func _freeze(on: bool) -> void:
	main.free_eye = on
	Engine.time_scale = 0.0 if on else 1.0
	h().visible = not on      # the eye often stands in him, and what of him is taken away before it is a frame late

func _same() -> void:
	var places := 0
	var good := 0
	var end := Time.get_ticks_msec() + int(float(main.args.get("most", "90")) * 1000.0) - 8000
	var kinds := {}
	while shots < int(main.args.get("n", "100")) and Time.get_ticks_msec() < end:
		var p := _spot()
		_freeze(false)
		await tp(p.x, p.y)
		_freeze(true)
		places += 1
		kinds[Land.now.name if Land.now.name else Land.now.role] = true
		var at := Vector3(p.x, 0, p.y)
		RenderingServer.global_shader_parameter_set("uPlank", Vector4(p.x + 1.5, p.y + 1.0, 1.5, 0.4) if places % 4 == 0 else Vector4.ZERO)
		for v in 4:      # a few ways to look, the eye moved a little between: the counts are those of a moment ago
			at += Vector3(randf_range(-0.45, 0.45), 0, randf_range(-0.45, 0.45))
			at.y = maxf(Land.height(at.x, at.z), -0.2) + [0.5, 1.6, 2.6, 5.0, 14.0][randi() % 5]
			var pitch: float = [0.0, -0.15, -0.4, -0.9, -1.5, 0.3, 0.7, 1.3][randi() % 8]
			var yaw := randf() * TAU
			_eye(at, yaw, pitch)
			if await _pair("%.1f, %.1f, %.1f, yaw %.2f, pitch %.2f" % [at.x, at.y, at.z, yaw, pitch]): good += 1
			if faults > 8: return
	RenderingServer.global_shader_parameter_set("uPlank", Vector4.ZERO)
	_freeze(false)
	want(good == shots, "%d of %d pictures the same, from %d places on %d islands (%s), wind %.2f, %.2f" % [good, shots, places, kinds.size(), _said(), Sky3.now.blow.x, Sky3.now.blow.y])

func _swing() -> void:
	var good := 0
	for place in int(main.args.get("places", "3")):
		var p := _spot()
		_freeze(false)
		await tp(p.x, p.y)
		_freeze(true)
		var way := randf() * TAU
		var yaw := randf() * TAU
		for i in 144:      # first slowly round (5 degrees a frame), then faster and faster, up to half round at once; at a sprint, five times that at the end, over the tiles' lines
			yaw += deg_to_rad(5.0 if i < 72 else 5.0 + (i - 72) * 2.4)
			p += Vector2(sin(way), cos(way)) * (0.12 if i < 72 else 0.6)
			_eye(Vector3(p.x, maxf(Land.height(p.x, p.y), -0.2) + 2.4, p.y), yaw, 0.35 * sin(i * 0.21))
			if await _pair("frame %d of the swing at %.1f, %.1f" % [i, p.x, p.y]): good += 1
			if faults > 8: return
	_freeze(false)
	want(good == shots, "%d of %d frames the same (%s)" % [good, shots, _said()])

func _cave() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 12.0), "he is in"): return
	await secs(3.0)
	_freeze(true)
	var P: Array = Cave._plain.path
	var good := 0
	for i in range(0, P.size(), maxi(1, P.size() / 12)):
		var x: float = Cave.AT.x + P[i][0]
		var z: float = Cave.AT.z + P[i][1]
		for k in 3:
			_eye(Vector3(x, Cave.height(x, z) + 1.6, z), randf() * TAU, [0.0, 0.6, -0.4][k])
			if await _pair("in the cave at %.1f, %.1f" % [x, z]): good += 1
	var N := []
	for w: String in ["one", "tiles", "none"]:
		_way(w)
		N.append(await _prims())
	_freeze(false)
	want(good == shots, "%d of %d pictures the same in the cave (%s); million triangles there: one shape %.2f, tiles %.2f, no grass %.2f; tiles that stand: %d" % [good, shots, _said(), N[0][0], N[1][0], N[2][0],
		Small.it.rows.reduce(func(n: int, r: Small.Row) -> int: return n + Array(r.shown).filter(func(c: int) -> bool: return c > 0).size(), 0)])

func _each() -> void:
	var seen := 0
	var out_ := 0
	var bare := 0
	var beside := 0
	var late := 0
	var drawn := 0
	var t0 := Time.get_ticks_msec()
	var e := Vector3.ZERO
	var places := 0
	Small.it.look(Vector3(0, 3, 0))
	for i in int(main.args.each):
		if Time.get_ticks_msec() - t0 > 80000: break
		var p := _spot() if i % 3 == 0 else Vector2(e.x, e.z) + Vector2.from_angle(randf() * TAU) * randf_range(0.1, 14.0)      # thrown far, then a step or some
		e = Vector3(p.x, 3, p.y)
		Land.tick(0.0, e.x, e.z)
		Small.it.look(e)
		if i % 3 == 0:      # till the land is measured its bounds are as high as the sky
			for k in 40:
				OS.delay_msec(5)
				Small.it.look(e)
		places += 1
		var l := Land.now
		var half := Vector2(e.x, e.z)
		for r in Small.it.rows:
			for t in r.tile.size():
				var mi := r.tile[t]
				var B := mi.custom_aabb
				var S := mi.multimesh.buffer
				var many := mi.multimesh.visible_instance_count if mi.visible else 0
				drawn += many
				for q in range(randi() % 3, S.size() / 16, 3):      # one in three of them, by lot
					var o := q * 16 + 12
					var x := fposmod(S[o] * r.span - half.x + r.span * 0.5, r.span) - r.span * 0.5
					var z := fposmod(S[o + 1] * r.span - half.y + r.span * 0.5, r.span) - r.span * 0.5
					if x * x + z * z >= pow(lerpf(r.from, r.to, fmod(S[o + 2] * 61.0 + S[o + 3] * 17.0, 1.0)), 2.0): continue
					seen += 1
					x += half.x
					z += half.y
					var h := Land.high_on(l, x, z)
					if q >= many:
						if r.bare[t] and h < r.dry.x and Land.shore_on(l, x, z) < r.dry.y: bare += 1
						else: late += 1
					elif x - r.side.x < B.position.x - 1e-3 or x + r.side.z > B.end.x + 1e-3 or z - r.side.y < B.position.z - 1e-3 or z + r.side.w > B.end.z + 1e-3 or h - r.up.x < B.position.y - 1e-2 or h + r.up.y > B.end.y + 1e-2: beside += 1
	want(late == 0 and beside == 0, "%d places, %d near enough to be there: %d left out though they grow, %d reaching out of their tile; %d not drawn for they would stand in the sea; of all %.2f are handed on" % [places, seen, late, beside, bare, float(drawn) / places / Small.it.rows.reduce(func(n: int, r: Small.Row) -> int: return n + r.n, 0)])

func _cost() -> void:
	var live := Small.it
	var t0 := Time.get_ticks_usec()
	var s := Small.new()
	main.add_child(s)
	s.start()
	var t1 := Time.get_ticks_usec()
	s.look(main.cam.global_position)
	var t2 := Time.get_ticks_usec()
	say("the load: %.1f ms to begin, %.1f more if the first picture is wanted at once" % [(t1 - t0) / 1e3, (t2 - t1) / 1e3])
	main.remove_child(s)
	s.free()
	Small.it = live
	var tiles: int = Small.it.rows.reduce(func(n: int, r: Small.Row) -> int: return n + r.T * r.T, 0)
	for speed: float in [0.0, 4.4, 6.8, 9.0]:
		var e: Vector3 = main.cam.global_position
		var T := PackedFloat32Array()
		var way := 0.6
		for f in 3600:
			way += 0.002
			e += Vector3(sin(way), 0, cos(way)) * speed / 60.0
			var t := Time.get_ticks_usec()
			Small.it.look(e)
			T.append(Time.get_ticks_usec() - t)
			if f % 600 == 0: await RenderingServer.frame_post_draw
		var sum := 0.0
		for v in T: sum += v
		T.sort()
		say("%.1f m a second, sixty frames in each: %.4f ms a frame, one in a hundred over %.3f, the longest %.3f" % [speed, sum / T.size() / 1000.0, T[int(T.size() * 0.99)] / 1000.0, T[-1] / 1000.0])
	say("%d tiles" % tiles)

func _prims() -> Array:
	var S := RenderingServer
	var vp := win.get_viewport_rid()
	for i in 4: await S.frame_post_draw
	return [S.viewport_get_render_info(vp, S.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, S.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, S.viewport_get_render_info(vp, S.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, S.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)]

## Where the pines stand closest on the big island.
func _wood() -> Vector2:
	var best := 0
	var at := Vector2.ZERO
	for g: Dictionary in Things.grow:
		if g.k != "tree" or g.id % 9: continue
		var n := Gather.around(g.x, g.z, 22.0).filter(func(q: Dictionary) -> bool: return q.k == "tree").size()
		if n > best:
			best = n
			at = Vector2(g.x + 1.5, g.z + 1.5)
	return at

func _ms() -> void:
	var S := RenderingServer
	var vp := win.get_viewport_rid()
	S.viewport_set_measure_render_time(vp, true)
	var L := {}
	if main.args.has("spots"):
		for t: String in (main.args.spots as String).split("|", false):
			var q := t.get_slice(":", 1).split_floats(",")
			L[t.get_slice(":", 0)] = Vector2(q[0], q[1])
	else:
		L = SPOTS[Waters.now if SPOTS.has(Waters.now) else ""].duplicate()
		if L.has("wood"): L.wood = _wood()
		for v: Dictionary in Village.places: if v.name.to_lower() in L: L[v.name.to_lower()] = Vector2(v.focus[0], v.focus[1] + 8.0)
	for k: String in L:
		_freeze(false)
		await tp(L[k].x, L[k].y)
		await idle(3.0)
		_freeze(true)
		var at := Vector3(L[k].x, Land.height(L[k].x, L[k].y) + 2.6, L[k].y)
		for look_: Array in [["level", -0.12], ["down", -0.7], ["up", 1.2]]:
			var G := {"tiles": [], "one": [], "none": []}
			var N := {"tiles": [0.0, 0.0], "one": [0.0, 0.0], "none": [0.0, 0.0]}
			var C := {"tiles": [], "one": [], "none": []}
			for turn in 4:
				_eye(at, turn * TAU / 4.0 + 0.3, look_[1])
				var g := {"tiles": PackedFloat32Array(), "one": PackedFloat32Array(), "none": PackedFloat32Array()}
				var c := {"tiles": PackedFloat32Array(), "one": PackedFloat32Array(), "none": PackedFloat32Array()}
				for n in int(main.args.ms):
					for w: String in ([["tiles", "one", "none"], ["one", "none", "tiles"], ["none", "tiles", "one"]][n % 3] as Array):
						_way(w)
						var q := await _prims()
						if n == 0: for i in 2: N[w][i] += q[i] / 4.0
						for i in 14:
							await S.frame_post_draw
							g[w].append(S.viewport_get_measured_render_time_gpu(vp))
							c[w].append(S.viewport_get_measured_render_time_cpu(vp) + S.get_frame_setup_time_cpu())
				for w: String in g:
					g[w].sort()
					c[w].sort()
					G[w].append(g[w][int(g[w].size() * 0.1)])
					C[w].append(c[w][int(c[w].size() * 0.1)])
			var mid := func(q: Array) -> float: return q.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / q.size()
			say("%-12s %-5s the card: one shape %.2f, tiles %.2f, no grass %.2f; million triangles %.2f, %.2f, %.2f; things drawn %d, %d, %d; the drawing on the processor %.2f, %.2f, %.2f" % [k, look_[0], mid.call(G.one), mid.call(G.tiles), mid.call(G.none), N.one[0], N.tiles[0], N.none[0], N.one[1], N.tiles[1], N.none[1], mid.call(C.one), mid.call(C.tiles), mid.call(C.none)])
	_freeze(false)
