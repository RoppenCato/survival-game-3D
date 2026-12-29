extends Bot
## The trolls looked at as a harsh art director would (Stan, 2026-12-29):   sh tools/run.sh bot=troll_look who=troll_brute place=day out=C:/folder [views=front,three,side,back] [clip=idle at=0.3] [hour=11] [stone=0.5] [rime=1] [name=x]
## place: day (the arena's meadow), cave (his torch in the first hall), sky (from below, against the sky), night.
## views: front three side left back threeback low eye face face3 mouth hand foot back2; or "yaw,pitch,metres off,height it looks at[,aside]" with ; between them. Each fills one tile; all on one sheet.

const VIEWS := {"front": [0.0, 0.05, 2.0, 0.5], "three": [0.65, 0.06, 2.0, 0.5], "threeR": [-0.65, 0.06, 2.0, 0.5], "side": [1.57, 0.05, 2.0, 0.5], "left": [-1.57, 0.05, 2.0, 0.5], "back": [3.14, 0.08, 2.0, 0.5], "threeback": [2.4, 0.15, 2.0, 0.5], "low": [0.45, -0.20, 1.6, 0.55], "top": [0.3, 1.1, 2.0, 0.5]}

var f: Fig
var high := 3.6

func play() -> void:
	var a := main.args
	main.hud.visible = false
	main.free_eye = true
	Sky3.pace = 0.0
	Play.S.day.t = float(a.get("hour", "11"))
	var place: String = a.get("place", "day")
	var at := Vector2.ZERO
	if place == "cave":
		await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
		await secs(2.0)
		Cave.enter()
		await secs(3.0)
		Cave.it.eye = 1.0
		at = Vector2(Cave.AT.x + float(a.get("cx", "10")), Cave.AT.z + float(a.get("cz", "50")))
		Play.S.torch_on = true
	else:
		Arena.start()
		at = Vector2(Arena.at.x, Arena.at.z)
	if Cave.it: Cave.it.wolves.clear()
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	f = Fig.beast(a.get("who", "troll_brute"))
	Trolls.dress(f)
	for n in f.parts:      # nothing of him makes way for the hero here
		for k in f.parts[n].mesh.get_surface_count():
			var m: Material = f.parts[n].get_active_material(k)
			if m is ShaderMaterial: m.set_shader_parameter("veil", 0.01)
	main.add_child(f)
	f.scale = Vector3.ONE * float(a.get("big", "1"))
	f.position = Vector3(at.x, _ground(at.x, at.y), at.y)
	f.rotation.y = float(a.get("yaw", "0.5"))
	if a.has("clip"): f.play_at(a.clip, float(a.get("at", "0")), 0.0)
	else: f.now = "rest"
	if a.has("clip"):
		for i in 3: f.tick(0.03)
	var box := AABB()
	for n in f.parts: box = box.merge((f.parts[n] as MeshInstance3D).mesh.get_aabb())
	high = box.end.y * f.scale.x
	say("box %s, stands %s, head %s" % [box, f.position, f.bone("head").origin])
	for n in f.parts:
		for k: String in ["stone", "rime", "shine"]:
			if a.has(k): f.parts[n].set_instance_shader_parameter(k, float(a[k]))
	var h_: Hero = h()
	var u := Vector3(sin(f.rotation.y + 0.9), 0, cos(f.rotation.y + 0.9))
	var off: float = float(a.get("him", "2.2"))
	h_.place(f.position + u * off, f.rotation.y)
	if a.has("lone"): h_.visible = false
	Play.wear()
	await secs(0.5)
	var L: Array = []
	for v: String in String(a.get("views", "front,three,side,back")).split(";" if ";" in String(a.get("views", "")) else ",", false): L.append(v)      # one of numbers alone ends with ;
	var w := int(a.get("w", "0"))
	var full := get_viewport().get_visible_rect().size
	var size := get_viewport().get_texture().get_image().get_size()
	var tw: int = w if w else int(size.y * 0.8)
	var sheet: Image
	var per := 4
	# poses=slam@three:0/0.3/0.5;walk@side:0/0.25   one tile for each second of a movement, seen that way
	var poses := []
	if a.has("poses"):
		L.clear()
		for q: String in String(a.poses).split(";"):
			var n := q.split(":")[0].split("@")
			for sec: String in q.split(":")[1].split("/"):
				L.append(n[1] if n.size() > 1 else "three")
				poses.append([n[0], float(sec)])
	per = int(a.get("cols", str(mini(L.size(), 4))))
	for i in L.size():
		if poses:
			f.play_at(poses[i][0], poses[i][1] / f.span(poses[i][0]), 0.0)
			for k in 4: f.tick(0.2)
		await _look(L[i])
		var m := get_viewport().get_texture().get_image()
		m = m.get_region(Rect2i((size.x - tw) / 2, 0, tw, size.y))
		if sheet == null: sheet = Image.create_empty(tw * mini(L.size(), per), size.y * ceili(L.size() / float(per)), false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, tw, size.y), Vector2i(i % per * tw, i / per * size.y))
	sheet.save_png("%s/%s.png" % [out, a.get("name", "%s_%s" % [a.get("who", "troll_brute"), place])])

func _ground(x: float, z: float) -> float: return Cave.stands(x, z) if Cave.inside() else Land.height(x, z)

func _look(v: String) -> void:
	var cam: Camera3D = main.cam
	var yaw := 0.0
	var pitch := 0.0
	var far := 6.0
	var to := f.position + Vector3(0, high * 0.5, 0)
	var bone := ""
	if VIEWS.has(v):
		var q: Array = VIEWS[v]
		yaw = q[0]
		pitch = q[1]
		far = q[2] * high * 0.86 + 1.0
		to = f.position + Vector3(0, high * q[3], 0)
	elif v == "eye":
		yaw = 0.0
		pitch = 0.18
		far = 9.0
		to = f.position + Vector3(0, 1.5, 0)
	else:
		var q := v.split(",")
		if q[0].is_valid_float():
			yaw = float(q[0])
			pitch = float(q[1])
			far = float(q[2])
			to = f.position + Vector3(0, float(q[3]), 0)
		else:   # a bone: head,yaw,pitch,metres off[,up]
			bone = q[0]
			to = f.bone(bone).origin
			yaw = float(q[1])
			pitch = float(q[2])
			far = float(q[3])
			if q.size() > 4: to.y += float(q[4])
			if q.size() > 5: to += Basis(Vector3.UP, f.rotation.y) * Vector3(0, 0, float(q[5]))
	var y := f.rotation.y + yaw
	cam.fov = 36.0 if bone else 40.0
	cam.global_position = to + Vector3(sin(y) * cos(pitch), sin(pitch), cos(y) * cos(pitch)) * far
	if not Cave.inside(): cam.global_position.y = maxf(cam.global_position.y, Land.height(cam.global_position.x, cam.global_position.z) + 0.25)
	cam.look_at(to)
	RenderingServer.global_shader_parameter_set("uHero", h().p)
	RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
	main.light_up()
	if Cave.inside(): Cave.tick(0.016)
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
