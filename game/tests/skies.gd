extends Bot
## The sky as he meets it: hours, weather and seasons from the shore, one picture each, full size, no signs over it.
##   W=3440 H=1440 T=80 sh tools/run.sh bot=skies pic=1 out=C:/folder most=70 [only=noon,evening,dusk,night,shower,storm,mist,winter]
##   water=north ...   the same over the north's water

const SCENES := {      # hour, weather, the day (its clouds), season, where the eye looks: yaw, pitch
	"noon": [12.0, "clear", 1, "summer", -1.2, 0.16], "back": [15.0, "clear", 4, "summer", 1.6, 0.16], "evening": [19.6, "clear", 2, "summer", -1.2, 0.14],
	"dusk": [21.2, "clear", 3, "summer", 1.6, 0.14], "morning": [5.6, "clear", 5, "summer", 1.2, 0.14], "night": [0.5, "clear", 3, "summer", -1.2, 0.3],
	"shower": [13.0, "shower", 1, "summer", -1.2, 0.16], "storm": [13.0, "storm", 1, "summer", -1.2, 0.14], "mist": [8.0, "mist", 1, "summer", -1.2, 0.1], "winter": [11.0, "clear", 2, "winter", -1.2, 0.14]}

func play() -> void:
	if Waters.at_home(): Play.chapter_one()
	var eye := Vector3(-252.0, 3.2, 12.0)
	if main.args.has("eye"):
		var v := (main.args.eye as String).split_floats(",")
		eye = Vector3(v[0], v[1], v[2])
	h().visible = false
	UI.it.hud.visible = false
	main.free_eye = true
	var turn := float(main.args.get("yaw", 0.0))
	for k: String in (main.args.get("only", ",".join(SCENES.keys())) as String).split(","):
		var q: Array = SCENES[k]
		if q[3] != Play.S.season: Play.S.season = q[3]
		Sky3.set_kind(q[1])
		Sky3.to(q[0], q[2])
		for i in 400: Sky3.tick(0.1)
		Play.S.day.t = q[0]
		Sky3.to(q[0], q[2])
		for i in 20:
			main.step(1.0 / 30.0)
			main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(q[5], q[4] + turn + PI, 0)), eye)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, k], 0.93)
		say("%s" % k)
