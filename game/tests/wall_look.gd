extends Bot
## Arnor at the broken wall of his house, before and while he closes it (his_wall.gd):   sh tools/run.sh bot=wall_look out=C:/folder

func play() -> void:
	await secs(1.0)
	say("he has %s" % [Play.S.slots.filter(func(q): return q != null)])
	Play.S.seen.woke = 1
	Play.S.q = "house"
	Play.S.mend = [HisWall.GAP]
	Play.S.day.t = 11.0
	Play.did("talk:arnor:meet")
	Quests.look(true)
	HisWall.settle()
	await tp(-7.4, 27.4, -4.0, 24.75)
	await secs(3.0)
	await _from("work_side", Vector3(-7.6, 1.7, 27.2), Vector3(-4.0, 1.1, 24.75))
	await secs(0.35)
	await _from("work_side2", Vector3(-7.6, 1.7, 27.2), Vector3(-4.0, 1.1, 24.75))
	await _from("work_far", Vector3(-11.5, 2.6, 21.0), Vector3(-3.6, 1.4, 24.75))
	Play.give("wood", HisWall.WOOD, true)
	HisWall.bring()
	await secs(1.0)
	await _from("closing", Vector3(-7.6, 1.7, 27.2), Vector3(-4.0, 1.1, 24.75))
	await secs(6.0)
	await _from("closed", Vector3(-11.5, 2.6, 21.0), Vector3(-3.6, 1.4, 24.75))

func _from(n: String, eye: Vector3, to: Vector3) -> void:
	var c: Camera3D = main.view.cam
	var g := Land.height(eye.x, eye.z)
	main.step(0.001)
	main.set_process(false)
	c.global_position = Vector3(eye.x, g + eye.y, eye.z)
	c.look_at(Vector3(to.x, Land.height(to.x, to.z) + to.y, to.z))
	Fig.look_from(c.global_transform)
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.9)
	main.set_process(true)
