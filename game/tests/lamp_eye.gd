extends Bot
## Lanterns right before the eye:   W=1720 H=720 sh tools/run.sh water=north bot=lamp_eye out=C:/folder [n=3] [tag=before]
## He stands along the lane so that the eye behind him comes close by the lantern; at each step it is told how far off it is and how much of it is left.

func play() -> void:
	await step(20)
	h().one = {}
	h().fixed = null
	main.hud.visible = false
	var L: Array = Lights.it.sources.filter(func(s: Lights.Source) -> bool: return s.at.y > 20.0 and s.at.y < 23.0)
	say("%d lanterns" % L.size())
	want(L.size() > 0, "there are lanterns to go past")
	var here := L
	for i in mini(here.size(), int(main.args.get("n", 2))):
		var s: Lights.Source = here[i * here.size() / int(main.args.get("n", 2))]
		var r := Vector2(s.at.x, s.at.z)
		var way := r.orthogonal().normalized()      # along the lane, that goes round the hall
		for d: float in [4.4, 5.2, 6.0, 7.2]:
			var q := r + way * d
			main.hero.place(Vector3(q.x, main.hero.floor_at(q.x, q.y), q.y), atan2(way.x, way.y))
			main.view.yaw = atan2(way.x, way.y)
			main.view.y = NAN
			await step(40)
			say("lantern %d, he %.1f past it: the eye %.2f off" % [i, d, s.at.distance_to(main.cam.global_position)])
			await pic("lamp%d_%d%s" % [i, roundi(d * 10), str(main.args.get("tag", ""))])
