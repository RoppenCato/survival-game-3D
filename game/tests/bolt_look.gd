extends Bot
## The lightning by itself, in pictures and by rule:   sh tools/play.sh bolt_look rule,near,far,day C:/folder
## rule: how long and how bright it is, that its thunder comes when it should, that nothing of it is left. near, far, day: a strip of pictures, the moments of one stroke.

func on(k: String) -> bool: return k in str(main.args.get("only", "rule")).split(",")

func play() -> void:
	Sky3.set_kind("clear")
	if on("rule"): await _rule()
	if on("near"): await _near("near", 21.3, 1.0)
	if on("day"): await _near("day", 14.0, 0.0)
	if on("storm"): await _near("storm", 22.6, 0.0, "storm")
	if on("far"): await _far()

func _rule() -> void:
	await tp(60.0, 4.0, 60.0, -10.0)
	Play.S.day.t = 22.5
	await secs(0.5)
	var worst := 0.0
	Bolt.strike(Vector3(70, 150, -40), Vector3(60, Land.height(60, -14), -14), 1.0)
	want(Bolt._all.size() == 1, "one stands")
	var peak := 0.0
	var lit := 0.0
	var dips := 0
	var was := 0.0
	var up := false
	for i in 90:
		await step(1)
		peak = maxf(peak, Sky3.now.F)
		lit += F if Sky3.now.F > 0.1 else 0.0
		if up and Sky3.now.F < was - 0.3 and Sky3.now.F < 0.3: dips += 1
		up = Sky3.now.F > 0.3
		was = Sky3.now.F
	want(peak > 0.8 and peak <= 1.0, "as bright as it may be and no more: %.2f" % peak)
	want(lit > 0.25 and lit < 0.8, "it lights the land for %.2f s" % lit)
	want(dips <= 1, "one flash with a flicker in it: it is dark %d times" % dips)
	want(Bolt._burns.size() == 1, "the turf is burnt")
	await secs(1.0)
	want(Bolt._all.is_empty() and Sky3.now.F == 0.0, "and nothing of it is left")
	for i in 9: Bolt.down(60.0 + i * 3.0, -30.0, 0.5)
	want(Bolt._all.size() <= Bolt.MOST, "nine at once are never more than %d" % Bolt.MOST)
	await secs(3.0)
	want(Bolt._all.is_empty() and Bolt._burns.size() <= Bolt.MOST, "they go too")
	Bolt.far(1.0, 1200.0)
	var n := 0.0
	while Bolt._all and n < 9.0:
		await step(1)
		n += F
	want(n > 3.0 and n < 4.5, "the thunder of one 1200 m off comes after %.1f s" % n)
	for i in 12:
		await secs(0.4)
		await get_tree().process_frame
		var t := Time.get_ticks_usec()
		Bolt.down(60.0, -14.0, 1.0 if i % 2 else 0.5, {"burn": false, "say": false})
		worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)
	say("making one takes %.2f ms at worst" % worst)
	want(worst < 6.0, "no hitch as it is made")
	await secs(4.0)

func _strip(name_: String, moments: Array) -> void:
	var t := 0
	for m: int in moments:
		if m > t:
			for i in m - t: await _tiny()
		t = m
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%02d.jpg" % [out, name_, m], 0.88)

## A sixtieth of a second.
func _tiny() -> void:
	main.step(1.0 / 60.0)
	await get_tree().process_frame

func _near(name_: String, hour: float, gale: float, kind := "clear") -> void:
	Sky3.set_kind(kind)
	await tp(60.0, 4.0, 60.0, -10.0)
	Play.S.day.t = hour
	main.storm(gale)
	await secs(0.5)
	main.view.pitch = 0.0
	Bolt.strike(Vector3(78, 150, -60), Vector3(64, Land.height(64, -16), -16), 1.0, {"seed": 5})
	await _strip(name_, [4, 7, 8, 10, 12, 16, 20, 28, 40, 60, 100, 240])
	main.storm(0.0)

func _far() -> void:
	await tp(-150.0, 22.0, -300.0, 22.0)
	Play.S.day.t = 22.6
	Sky3.set_kind("storm")
	await secs(0.5)
	main.free_eye = true
	main.cam.look_at_from_position(Vector3(-215, 3.0, 22), Vector3(-300, 9.0, 22))
	Bolt.far(-PI / 2 + 0.25, 700.0)
	await _strip("far", [5, 8, 11, 16, 24, 40])
	await secs(1.0)
	Bolt.sheet(-PI / 2 - 0.2, 1.0)
	await _strip("sheet", [2, 5, 9])
	main.free_eye = false
