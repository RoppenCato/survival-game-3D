extends Bot
## What in the grass goes with him (Robin, 2026-12-28: "an invisible circle around my character a few meters away that moves the grass evenly as i walk").
## The eye and the clock stand still; only the places the grass measures its distances from (the eye's and his own) are moved on, as if he had walked STEP metres. What differs between the two pictures
## goes with him, and is laid out by how far off it lies: a ring is a peak in that row. Before the cure
## the peak was 3.35, fifteen metres before him, with nothing at all on either side of it; now the most is 0.7, spread over forty metres.
##   W=1720 H=720 sh tools/run.sh bot=grass out=C:/folder [at=x,z,yaw] [pic=1]

const STEP := 0.5
const FAR := 60
const B := 16

func play() -> void:
	Play.chapter_one()
	Sky3.set_kind("clear")
	Play.S.day.t = 11.0
	var at := _open()
	if main.args.has("at"):
		var v: PackedStringArray = (main.args.at as String).split(",")
		at = Vector3(float(v[0]), float(v[1]), float(v[2]))
	say("open grass at %.0f, %.0f" % [at.x, at.y])
	await tp(at.x, at.y, at.x + sin(at.z) * 9.0, at.y + cos(at.z) * 9.0)
	await secs(1.0)
	for i in 8: await get_tree().process_frame
	for p: float in [0.16, 0.55]:
		main.view.pitch = p
		await secs(0.5)
		if main.args.has("pic"): await pic("as_played_%d" % int(p * 100))
		var on := Vector3(sin(main.view.yaw), 0, cos(main.view.yaw)) * STEP
		var L: Array[PackedFloat32Array] = await _ring(p, on, Vector3.ZERO)
		for q in 2:
			var line := ""
			for d in range(0, 48, 2): line += "%.2f " % ((L[q][d] + L[q][d + 1]) / 2.0)
			say("the eye %.2f down, %s, two metres of ground at a time: %s" % [p, "each point" if q else "whole squares", line])
		var top := 0.0
		for d in range(0, 47): top = maxf(top, (L[1][d] + L[1][d + 1]) / 2.0)
		want(top < 0.95, "no ring in the grass goes with the eye (the most that changes at one distance: %.2f, may be 0.95)" % top)
		L = await _ring(p, Vector3.ZERO, on)
		top = 0.0
		for d in range(3, 47): top = maxf(top, L[1][d])
		want(top < 0.02, "beyond three metres no blade knows where he goes (%.3f)" % top)
		want(p < 0.5 or L[1][0] > 0.1, "but his legs push aside what they go through (%.2f)" % L[1][0])

## The most open grass there is on the first island: nothing solid and no trees for as far as can be, no path, no slope. x, z, the way to look.
func _open() -> Vector3:
	var best := Vector3.ZERO
	var most := 0.0
	var pts := PackedVector2Array()
	for g in Things.kind_of.size():
		var k: Things.Kind = Things._list[Things.kind_of[g]]
		if k.leafy or Things.off[g]: continue
		var a := Vector2(Things.raw[g * 16 + 9], Things.raw[g * 16 + 11])
		if a.length() < 260.0: pts.append(a)
	for i in range(-22, 23):
		for j in range(-22, 23):
			var c := Vector2(i, j) * 8.0
			if Land.coast(c.x, c.y) < 25.0: continue
			var r := 60.0
			for a in pts: r = minf(r, a.distance_to(c))
			if r <= most: continue
			most = r
			best = Vector3(c.x, c.y, 0.0)
	say("nothing for %.0f m round" % most)
	return best

func _shot() -> Image:
	for i in 2: await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.convert(Image.FORMAT_RGB8)
	return m

## In squares of B points of the picture: how much lighter or darker the whole square became. One blade that comes among many hardly tells; a ring of grass that rises does.
func _ring(p: float, eye: Vector3, him_on: Vector3) -> Array[PackedFloat32Array]:
	var S := RenderingServer
	var cam: Camera3D = main.cam
	var him: Vector3 = h().p
	h().visible = false
	main.things.show_all(false)
	main.things.show_far(false)
	S.global_shader_parameter_set("uHero", him)
	S.global_shader_parameter_set("uEye", cam.global_position)
	var a: Image = await _shot()
	S.global_shader_parameter_set("uEye", cam.global_position + eye)
	S.global_shader_parameter_set("uHero", him + him_on)
	var b: Image = await _shot()
	h().visible = true
	main.things.show_all(true)
	main.things.show_far(true)
	if main.args.has("pic"):
		var what := "eye" if eye else "him"
		a.save_png("%s/%s_%d_a.png" % [out, what, int(p * 100)])
		b.save_png("%s/%s_%d_b.png" % [out, what, int(p * 100)])
	var L: Array[PackedFloat32Array] = []
	var one := PackedFloat32Array()
	one.resize(FAR)
	for i in 3: L.append(one.duplicate())
	var w := a.get_width()
	var k := get_viewport().get_visible_rect().size.x / w      # the picture is not as large as the room the menus are laid out in
	var A := a.get_data()
	var B_ := b.get_data()
	for y in range(0, a.get_height() - B + 1, B):
		for x in range(0, w - B + 1, B):
			var ray := cam.project_ray_normal(Vector2(x + B / 2, y + B / 2) * k)
			if ray.y > -0.01: continue
			var g := cam.global_position + ray * ((him.y - cam.global_position.y) / ray.y)
			var m := int(Vector2(g.x - him.x, g.z - him.z).length())
			if m >= FAR: continue
			var sum := 0
			var every := 0
			for v in range(y, y + B, 2):
				for u in range(x, x + B, 2):
					var i := (v * w + u) * 3
					var d := B_[i] + B_[i + 1] * 2 + B_[i + 2] - A[i] - A[i + 1] * 2 - A[i + 2]
					sum += d
					every += absi(d)
			var n := B * B / 4 * 4.0
			L[0][m] += absf(sum) / n
			L[1][m] += every / n
			L[2][m] += 1.0
	for i in FAR:
		L[0][i] /= maxf(1.0, L[2][i])
		L[1][i] /= maxf(1.0, L[2][i])
	return L
