extends Bot
## Things side by side on a plain floor by day, one picture for all of them (Howard, 2026-12-31):   W=2400 H=1350 sh tools/run.sh bot=thing_look out=C:/folder name=sheet of=well,woodpile,cart [cols=6] [cell=5] [round=1: each from behind as well]

const MID := Vector3(-900, 60, 300)

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	var L: PackedStringArray = str(main.args.of).split(",")
	var cols := int(main.args.get("cols", "6"))
	var cell := float(main.args.get("cell", "5"))
	Play.S.day.t = float(main.args.get("hour", "11"))
	main.hero.fixed = {"x": MID.x, "y": MID.y, "z": MID.z + 90.0, "yaw": 0.0, "clip": "idle"}
	main.hero.visible = false
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(400, 0.4, 400)
	m.mesh = b
	var g := StandardMaterial3D.new()
	g.albedo_color = Color("8f9a68")
	m.material_override = g
	m.position = MID - Vector3(0, 0.2, 0)
	main.add_child(m)
	var rows := ceili(float(L.size()) / cols)
	for i in L.size():
		var n := L[i]
		if not Data.shapes().has(n):
			say("there is no " + n)
			continue
		var q := Things.it.one(n)
		q.position = MID + Vector3((i % cols - (cols - 1) / 2.0) * cell, 0, (i / cols - (rows - 1) / 2.0) * cell * 1.15)
		q.rotation.y = 0.35 if not main.args.has("round") else PI + 0.35
		main.add_child(q)
		var t := Label3D.new()
		t.text = n
		t.pixel_size = cell * 0.0016
		t.font_size = 56
		t.outline_size = 14
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.position = q.position + Vector3(0, 0.1, cell * 0.5)
		main.add_child(t)
	var wide := cols * cell
	main.cam.fov = 30.0
	var far := maxf(wide / 2.0 / tan(deg_to_rad(15.0)) / (16.0 / 9.0), rows * cell * 0.62 / tan(deg_to_rad(15.0))) * 1.06
	main.cam.global_position = MID + Vector3(0, far * 0.5, far * 0.87)
	main.cam.look_at(MID + Vector3(0, 0.4, 0))
	for i in 60:
		main.step(1.0 / 30.0)
		main.cam.global_position = MID + Vector3(0, far * 0.5, far * 0.87)
		main.cam.look_at(MID + Vector3(0, 0.4, 0))
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, main.args.get("name", "things")])
