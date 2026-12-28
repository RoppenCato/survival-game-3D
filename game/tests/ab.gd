extends Bot
## What a cheaper way of drawing saves the card, though something else is on it too: each is put on and off in turn, a few frames at a time, and the middle of the pairs is told.
##   W=3440 H=1440 L=200 T=100 sh tools/run.sh bot=ab most=95 [only=msaa,scale] [at=pine]
const WAYS := {
	"msaa2": "edges smoothed twice, not four times", "scale85": "drawn at 85 of a hundred, FSR", "scale77": "at 77, FSR", "scale67": "at 67, FSR", "shadow2": "softer shadows by a cheaper sum", "shadow2k": "shadows half as fine",
	"short": "shadows to 80 m, not 120", "blend": "no blending between the shadows' four fields", "noshadow": "no shadows", "noink": "no ink", "nosmall": "no grass or small plants", "nomsaa": "edges not smoothed"}
var small: Node3D

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	Play.chapter_one()
	for c in main.get_children(): if c is Small: small = c
	var at := {"steading": [0.0, 36.0, 0.0, 30.0], "pine": [0.0, 0.0, 9.0, 9.0]}
	var best := 0
	for g: Dictionary in Things.grow:
		if g.k != "tree" or g.sp != "pine" or g.x > 200.0 or g.id % 9: continue
		var n := Gather.around(g.x, g.z, 22.0).filter(func(q: Dictionary) -> bool: return q.k == "tree" and q.sp == "pine").size()
		if n > best:
			best = n
			at.pine = [g.x + 1.5, g.z + 1.5, g.x + 9.0, g.z + 9.0]
	var only: PackedStringArray = (main.args.get("only", ",".join(WAYS.keys())) as String).split(",")
	for place: String in String(main.args.get("at", "steading,pine")).split(","):
		var q: Array = at[place]
		await tp(q[0], q[1], q[2], q[3])
		await _frames(50)
		for k in only:
			var a := []
			var b := []
			for i in 7:
				_put(k, false)
				await _frames(3)
				a.append(await _gpu(vp, 8))
				_put(k, true)
				await _frames(3)
				b.append(await _gpu(vp, 8))
			_put(k, false)
			await _frames(2)
			var r := []
			for i in 7: r.append(b[i] / a[i])
			a.sort()
			b.sort()
			r.sort()
			say("%-9s %-46s card %5.2f ms, with it %5.2f: %+.0f %%" % [place, WAYS[k], a[3], b[3], (r[3] - 1.0) * 100.0])

func _frames(n: int) -> void:
	for i in n:
		main.step(0.004)
		await get_tree().process_frame

func _gpu(vp: RID, n: int) -> float:
	var L := []
	for i in n:
		main.step(0.004)
		await get_tree().process_frame
		L.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	L.sort()
	return maxf(0.01, L[n / 2])

func _put(k: String, on: bool) -> void:
	var v := Main.it.get_viewport()
	var sun: DirectionalLight3D = main.sky.sun
	match k:
		"msaa2": v.msaa_3d = Viewport.MSAA_2X if on else Viewport.MSAA_4X
		"nomsaa": v.msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_4X
		"scale85", "scale77", "scale67":
			v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if on else Viewport.SCALING_3D_MODE_BILINEAR
			v.scaling_3d_scale = float(k.substr(5)) / 100.0 if on else 1.0
		"shadow2": RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW if on else RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		"shadow2k": RenderingServer.directional_shadow_atlas_set_size(2048 if on else 4096, true)
		"short": sun.directional_shadow_max_distance = 80.0 if on else 120.0
		"blend": sun.directional_shadow_blend_splits = not on
		"noshadow": sun.shadow_enabled = not on
		"noink": main.ink.enabled = not on
		"nosmall": small.visible = not on
