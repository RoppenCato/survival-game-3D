extends "res://tests/frames.gd"
## The frame rate in the north, as bot=frames measures it at home:   W=3440 H=1440 L=200 T=170 sh tools/run.sh water=north bot=north_frames most=160 [only=lane,market,crowd,fjord,hall,fonn,night]
const AT := {"lane": [["the lowest lane", 20.0, -19.5, 40.0, -22.0], ["the upper lane", 20.0, -55.0, -10.0, -57.0]], "market": [["the market", 12.0, -34.0, -20.0, -38.0]], "fjord": [["the landing, the town before him", 12.0, 14.0, 5.0, -40.0]],
	"hall": [["the Warm Hall", 2702.0, 17.0, 2700.0, 32.0]], "fonn": [["Rimfonn", 236.0, -62.0, 262.0, -70.0]]}

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	Play.S.day.t = 13.0
	await secs(6.0)
	var only := Array((main.args.get("only", "lane,market,fjord,fonn,night,hall") as String).split(",", false))
	for k: String in AT:
		if k in only and k != "hall": for q: Array in AT[k]: await _at(q)
	if "crowd" in only:      # everybody who lives in the town before his eyes, in the market and in the lowest lane
		for q: Array in [AT.market[0], AT.lane[0]]:
			var way := Vector2(q[3] - q[1], q[4] - q[2]).normalized()
			var n := 0
			await tp(q[1], q[2], q[3], q[4])
			await secs(2.0)
			for f in Folk.list:
				if not f.v.laid or int(f.v.p.i) >= 50: continue
				var at: Vector2 = Vector2(q[1], q[2]) + way * (4.0 + 1.6 * (n / 3)) + way.orthogonal() * (float(n % 3) - 1.0) * 1.3
				Folk.put(f.n, at.x, at.y, atan2(-way.x, -way.y))
				n += 1
			await _at(["%s, all %d there" % [q[0], n], q[1], q[2], q[3], q[4]])
	if "night" in only:
		Play.S.day.t = 22.5
		for k: String in ["market", "fjord", "fonn"]: for q: Array in AT[k]: await _at([q[0] + ", night", q[1], q[2], q[3], q[4]])
		Play.S.day.t = 13.0
	if "hall" in only:
		await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 8.0)
		await _at(AT.hall[0])
