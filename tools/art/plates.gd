extends "studio.gd"
## The beasts of the book, posed and lit as in the game, cut out: run through tools/art/plates.py, which draws the rest.
##   godot --path game --script C:/.../tools/art/plates.gd -- jobs=C:/jobs.json
## A job: {kind: Fig.beast's name, out, clip, at: seconds, yaw, pitch, cell: [w, h], high: metres the picture holds, mid: [aside, height] it looks at, hide: [parts], fov, hour}. Two pictures come of each, on black and on white: what differs is the clear.

func go() -> void:
	_bare.call_deferred()
	await super()

## The sky lights them, and is not seen.
func _bare() -> void:
	for q: GeometryInstance3D in sky.find_children("*", "GeometryInstance3D", true, false): q.visible = false

func one_job(j: Dictionary) -> void:
	for f in figs.values(): f.visible = false
	if not figs.has(j.kind):
		var f := Fig.beast(j.kind)
		if str(j.kind).begins_with("troll_"): Trolls.dress(f)
		for n: String in f.parts:
			for m: Material in [f.parts[n].get_active_material(0)]: if m is ShaderMaterial: m.set_shader_parameter("veil", 0.01)
		stand.add_child(f)
		figs[j.kind] = f
	var f: Fig = figs[j.kind]
	f.visible = true
	for n: String in f.parts: f.parts[n].visible = not n in j.get("hide", [])
	f.rotation.y = float(j.get("turn", 0.0))
	f.play_at(j.clip, float(j.at) / f.span(j.clip), 0.0)
	f.low.mix(f.now, 1.0, 0.0001, 1.0)      # not tick(): that asks the land where his feet are, and there is none here
	f.sample()
	f.write()
	sky.hour = float(j.get("hour", 10.5))
	sky.tick(0.0, true)
	ground.visible = false
	tag.text = ""
	vp.size = Vector2i(int(j.cell[0]), int(j.cell[1]))
	var high := float(j.high)
	var far := high * float(j.get("far", 2.4))
	cam.fov = rad_to_deg(2.0 * atan(high / 2.0 / far))
	var yaw := float(j.yaw)
	var up := float(j.get("pitch", 0.06))
	var mid := Vector3(cos(yaw), 0, -sin(yaw)) * float(j.mid[0]) + Vector3(0, float(j.mid[1]), 0)
	cam.look_at_from_position(mid + Vector3(sin(yaw) * cos(up), sin(up), cos(yaw) * cos(up)) * far, mid)
	RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
	RenderingServer.global_shader_parameter_set("uHero", Vector3(0, -50, 0))
	ink.foc = 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
	ink.sun_col = sky.now.sunCol
	ink.night = sky.now.night
	ink.sun = Vector3.ZERO
	var we: WorldEnvironment = vp.find_children("*", "WorldEnvironment", true, false)[0]
	for q: Array in [["_b", Color.BLACK], ["_w", Color.WHITE]]:
		we.environment.background_color = q[1]
		_bare()
		for k in 4: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_png(j.out + q[1 - 1] + ".png")
	print("PLATE ", j.kind, " ", j.clip, " ", f.span(j.clip))
