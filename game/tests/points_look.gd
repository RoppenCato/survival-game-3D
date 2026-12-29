extends Bot
## The point he holds a piece by (Q), seen on bright wood by day, in the dark and on snow, near and far.   W=3440 H=1440 sh tools/run.sh ground=build bot=points_look out=C:/folder [k=wall] [when=night]

func see(to: Vector3) -> void:
	for i in 14:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step(2)

func play() -> void:
	var c := Grounds.spot(0.0, 26.0)
	Build.clear()
	for x in [-2, 0, 2]:
		for z in [0, 2]: Build.place("floor", c.x + x, c.y + 0.2, c.z + z)
	for x in [-2, 0]: Build.place("wall", c.x + x, c.y + 0.2, c.z - 1.0)
	for p in Build.parts: p.pop = 1.0
	var hours := {"day": 12.0, "night": 23.5, "snow": 12.0}
	for when: String in main.args.get("when", "day,night,snow").split(","):
		if when == "snow": Sky3.set_season("winter", true)
		Yard.hour = hours[when]
		await secs(0.4)
		# [what, how often Q, where he looks, how far off he stands]
		for q: Array in [["wall", 4, Vector3(1.6, 1.6, 0.2), 4.0], ["floor", 2, Vector3(3.2, 0.2, 1.0), 4.0], ["post", 2, Vector3(-3.0, 1.0, -1.0), 6.0], ["roof", 2, Vector3(-1.0, 3.0, -1.0), 5.0]]:
			if main.args.has("k") and not q[0] in main.args.k.split(","): continue
			var to: Vector3 = Vector3(c.x, c.y, c.z) + q[2]
			await tp(to.x + 1.2, to.z + q[3], to.x, to.z)
			Builder.choose(q[0])
			await see(to)
			for i in q[1]: tap(KEY_Q)
			await step(20)
			await pic("%s_%s" % [when, q[0]])
			say("%s %s: held by %s" % [when, q[0], Builder.label(q[0])])
