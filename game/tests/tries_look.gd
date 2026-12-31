extends "res://tests/tries_plans.gd"
## The ten builds stood up and looked at: from two sides at eye height, from above, from inside, all at eleven, and of an evening with their lights.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=tries_look only=hut,long out=C:/folder most=100 [see=a,b,c,d,e,f] [season=winter] [near=name:eye x,y,z,to x,y,z/...]

func play() -> void:
	main.building(false)
	main.hud.visible = false
	if main.args.has("season"):
		Play.S.season = str(main.args.season)
		Sky3.set_season(str(main.args.season), true)
	for name_: String in str(main.args.get("only", ",".join(ALL))).split(","):
		build(name_)
		await tp(O.x + man.x + 20.0, O.z + 30.0, O.x, O.z)
		stand_all()
		say("%s: %d pieces, %d not laid" % [name_, Build.parts.size(), lost])
		await step(12)
		var n := ALL.find(name_) + 1
		if main.args.has("near"):
			if main.args.has("clock"): Yard.hour = float(main.args.clock)
			h().place(O + Vector3(0, 0, 40), 0.0)
			main.free_eye = true
			await step(2)
			RenderingServer.global_shader_parameter_set("uHero", O + Vector3(0, 90, 40))
			for w: String in str(main.args.near).split("/"):      # near=corner:7,1.7,6,2,1.5,2/roof:...
				var q := Array(w.get_slice(":", 1).split(",")).map(func(t: String) -> float: return float(t))
				await shot("%d_%s_%s" % [n, name_, w.get_slice(":", 0)], Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
			continue
		for e: String in str(main.args.get("see", "a,b,c,d,e")).split(","):
			Yard.hour = 19.6 if e == "e" else 21.0 if e == "f" else 11.0      # f: the evening picture once more, at nine
			if e in ["e", "f"]: await secs(4.0)
			if not eyes.has(e): eyes[e] = eyes.e
			if e in ["a", "e", "f"]: await tp(O.x + man.x, O.z + man.z, O.x + man.x * 0.4, O.z)
			else:      # out of the picture: thirty metres behind the eye
				var back := ((eyes[e][0] - eyes[e][1]) as Vector3) * Vector3(1, 0, 1)
				var q := Vector3(O.x + eyes[e][0].x, 0, O.z + eyes[e][0].z) + back.normalized() * 30.0
				q.y = Land.height(q.x, q.z)
				h().place(q, 0.0)
				RenderingServer.global_shader_parameter_set("uHero", q + Vector3(0, 80, 0))      # and nothing is seen through for his sake
			await shot("%d_%s_%s" % [n, name_, e], eyes[e][0], eyes[e][1])
		Yard.hour = 11.0

## An eye's height is over the ground there; from 100 up, over the floor by what is past the hundred.
func shot(name_: String, eye: Vector3, to: Vector3) -> void:
	var o := O + eye
	o.y = O.y + eye.y - 100.0 if eye.y > 50.0 else maxf(Land.height(o.x, o.z), 0.0) + eye.y
	main.free_eye = true
	main.cam.look_at_from_position(o, O + to)
	await step(20)
	main.cam.look_at_from_position(o, O + to)
	await pic(name_)
	main.free_eye = main.args.has("near")
