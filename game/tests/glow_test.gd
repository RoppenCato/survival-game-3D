extends Bot
## The rim of light round what he can use (glow.gd):   GODOT="--fixed-fps 60" sh tools/run.sh bot=glow_test out=C:/folder [pic=1]
## One of each of his own pieces beside him in turn, a door, a thing thrown down, his boat; and nothing glows in a talk or when he has gone.

const AT := Vector2(8.0, 40.0)

func snap(name_: String) -> void:
	if not main.args.has("pic"): return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name_])

func lit(c: String) -> Array: return Glow._on.keys().filter(func(k): return k.begins_with(c) and Glow._on[k].to > 0.0)

func stand(x: float, z: float) -> void:
	main.hero.p = Vector3(x, Land.height(x, z), z)
	main.hero.v = Vector3.ZERO

func play() -> void:
	await secs(12.0)      # until he is awake
	main.view.yaw = 0.0
	main.view.pitch = 0.45
	for k: String in ["bench", "chest", "bed", "table", "loom", "hearth"]:
		stand(AT.x, AT.y - 2.0)
		var p: Variant = Build.place(k, AT.x, Land.height(AT.x, AT.y), AT.y)
		want(p != null, "a %s stands" % k)
		if p == null: continue
		await secs(0.6)
		want(k == "table" or lit("p").size() == 1, "%s: %s glow" % [k, lit("p").size()])
		await snap(k)
		Build.take(p)
		await secs(0.4)
		want(lit("p").is_empty(), "%s taken away, its rim with it" % k)
	Lying.add("stone", 3, main.hero.p + Vector3(0.8, 0, 0.6))
	await secs(0.6)
	want(lit("l").size() == 1, "what lies thrown down glows")
	await snap("lying")
	UI.open("map")
	await secs(0.3)
	want(lit("").is_empty(), "nothing under a map")
	UI.shut()
	UI.open("bag")
	await secs(0.3)
	want(lit("l").size() == 1, "but with the bag open, for he goes about with it")
	UI.shut()
	stand(AT.x - 12.0, AT.y)
	await secs(0.6)
	want(lit("l").is_empty(), "and no more when he has gone")
	Play.S.seen["mine"] = 1
	Play.S.q = "done"
	Boat.start_over()
	await secs(0.3)
	stand(Boat.b.x - 1.6, Boat.b.z - 1.4)
	await secs(0.6)
	want(lit("boat").size() == 1, "his boat")
	await snap("boat")
