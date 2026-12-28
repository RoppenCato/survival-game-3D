extends Bot
## Whether the sun's shadows glide or tick (Robin, 2026-12-28: "Shadows need to move smoothly, not tick graphically").
## He and the eye stand still, no wind blows and no cloud goes over; the clock runs as in play, sixty frames a second, SECS seconds. All that then changes in the picture is the shadows and the light.
## A tick was a frame that changed 65 times as much as the others; how it is done and why the edges do not crawl: Sky3._turn_sun.
##   W=1290 H=540 T=100 sh tools/run.sh bot=shadows most=95 out=C:/folder [pic=1] [row=1] [only=trees,house,evening,village,far]

const SECS := 2.5        ## secs=10: longer
const FPS := 60.0
var PLACES := {"trees": [62.0, 4.0, -1.4, 9.5], "house": [6.0, 40.0, 3.6, 16.5], "evening": [62.0, 4.0, 1.2, 18.8], "village": [436.0, 146.0, 3.9, 10.0], "far": [0.0, 0.0, 3.9, 14.0]}

func play() -> void:
	Play.chapter_one()
	var v: Dictionary = Data.home().v_places[0]
	PLACES.village = [v.x + 16.0, v.z + 16.0, 3.9, 10.0]
	for q: Dictionary in Data.home().v_places:      # the village furthest from the middle of the world
		if Vector2(q.x, q.z).length() > Vector2(v.x, v.z).length(): v = q
	PLACES.far = [v.x + 12.0, v.z + 14.0, 3.9, 14.0]
	var only: String = main.args.get("only", "")
	for k: String in PLACES:
		if only and not k in only.split(","): continue
		await _look_at(k, PLACES[k])
	if not only or "running" in only: await _running()

## The same while he runs and the eye turns: all changes then, but no frame more than those beside it, with the clock going or held.
func _running() -> void:
	var worst := []
	for held: bool in [true, false]:
		Sky3.set_kind("clear")
		Play.S.day.t = 9.5
		await tp(-152.0, -56.0, -152.0, -47.0)
		UI.it.hud.visible = false
		await secs(2.0)
		key(KEY_W)
		for i in 30: _still(1.0 / FPS)
		var d := PackedFloat32Array()
		var last: Image = await _shot()
		for i in 150:
			main.view.yaw += 0.006
			_still(1.0 / FPS)
			if held: Play.S.day.t = 9.5
			var b: Image = await _shot()
			d.append(b.compute_image_metrics(last, false).mean)
			last = b
		key(KEY_W, false)
		var most := 0.0
		for i in range(3, d.size() - 3):
			var by := d.slice(i - 3, i + 4)
			by.sort()
			most = maxf(most, d[i] / by[3] - 1.0)
		worst.append(most * 100.0)
	say("running (%.0f m), the eye turning: the worst frame changes %.0f in a hundred more than those beside it with the sun standing still, %.0f with him going" % ([h().p.distance_to(Vector3(-152.0, h().p.y, -56.0))] + worst))
	want(worst[1] < worst[0] + 12.0, "nor do they leap while he runs")

func _still(dt: float) -> void:
	main.step(dt)
	RenderingServer.global_shader_parameter_set("uWind", Vector2.ZERO)
	RenderingServer.global_shader_parameter_set("uShade", 0.0)
	RenderingServer.global_shader_parameter_set("uTime", 10.0)

func _shot() -> Image:
	await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.convert(Image.FORMAT_RGB8)
	return m

func _look_at(name_: String, at: Array) -> void:
	Sky3.set_kind("clear")
	Play.S.day.t = at[3]
	await tp(at[0], at[1], at[0] + sin(at[2]) * 9.0, at[1] + cos(at[2]) * 9.0)
	main.view.pitch = 0.45
	await secs(3.0)
	h().visible = false
	UI.it.hud.visible = false
	for i in 6:
		_still(1.0 / FPS)
		await _shot()
	var hour: float = Play.S.day.t
	var held: PackedFloat32Array = await _changes(1.0, hour)
	var runs: PackedFloat32Array = await _changes(float(main.args.get("secs", SECS)), NAN, name_ if main.args.has("pic") else "")
	held.sort()
	var own := held[held.size() / 2]      # what lives there changes the picture too: the fire, a bird, people
	if main.args.has("row"): FileAccess.open("%s/%s_row.txt" % [out, name_], FileAccess.WRITE).store_string(" ".join(Array(runs).map(func(x: float) -> String: return "%.3f" % x)))
	runs.sort()
	var mid := runs[runs.size() / 2]
	say("%s, %.0f m from the middle of the world: a frame changes %.4f with the sun standing still, %.4f with him going, %.4f at the most" % [name_, Vector2(at[0], at[1]).length(), own, mid, runs[-1]])
	want(runs[-1] - mid < 0.12, "no frame in which they leap (%.3f over the others, may be 0.12)" % (runs[-1] - mid))
	var may := 0.13 if name_ == "evening" else 0.07      # with a low sun they are long, and sweep over the ground
	want(mid - own < may, "nor do their edges crawl (%.3f, may be %.2f)" % [mid - own, may])
	h().visible = true

## How much each frame differs from the one before. hour: the clock is held there.
func _changes(secs_: float, hour: float, name_ := "") -> PackedFloat32Array:
	var d := PackedFloat32Array()
	var last: Image = await _shot()
	for i in int(secs_ * FPS):
		_still(1.0 / FPS)
		if not is_nan(hour): Play.S.day.t = hour
		var b: Image = await _shot()
		d.append(b.compute_image_metrics(last, false).mean)
		last = b
		if name_ and i < 90 and i % 3 == 0: b.save_png("%s/%s_%03d.png" % [out, name_, i])
	return d
