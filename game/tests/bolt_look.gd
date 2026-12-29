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
	if on("shapes"): await _shapes()

## The drawing: every step goes down, no steeper to the side than 49 degrees; a fork never comes back to what it left, and no line lies over another.
func _drawn() -> void:
	var steep := 0.0
	var back := 0
	var over := 0
	var many := 0
	for n in 40:
		var r := RandomNumberGenerator.new()
		r.seed = n
		var all := Bolt._ways(r, 1.0 if n % 2 else 0.5)
		many += all.size()
		for q in all:
			if q.deep == 0: for i in Bolt.M: steep = maxf(steep, absf(q.s[i + 1] - q.s[i]) * Bolt.M)
			if q.of < 0: continue
			var from: Bolt.Way = all[q.of]
			var gap := 0.0
			for i in range(1, q.s.size()):
				var m: int = q.i0 + i - from.i0
				if m >= from.s.size(): break
				var g := absf(q.s[i] - from.s[m])
				if g < gap - 1e-5: back += 1
				gap = g
		for a in all.size(): for b in a:
			var sign_ := 0.0
			for y in range(maxi(all[a].i0, all[b].i0) + 7, mini(all[a].i0 + all[a].s.size(), all[b].i0 + all[b].s.size())):
				var d: float = all[a].s[y - all[a].i0] - all[b].s[y - all[b].i0]
				if sign_ * d < 0.0: over += 1
				if d: sign_ = signf(d)
	say("40 drawn, %d lines in each, the trunk's steepest step %.2f" % [many / 40, steep])
	want(steep < 1.30, "no step of the trunk lies over")
	want(back == 0, "no fork comes back to what it left (%d)" % back)
	want(over == 0, "no line lies over another (%d)" % over)

func _rule() -> void:
	_drawn()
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

## The drawing itself, several of them, over the open sea: from the leader to the last ember of it.
func _shapes() -> void:
	await tp(-150.0, 22.0, -300.0, 22.0)
	Play.S.day.t = 22.6
	Sky3.set_kind("storm")
	await secs(0.5)
	main.free_eye = true
	main.cam.look_at_from_position(Vector3(-215, 3.0, 22), Vector3(-300, 28.0, 22))
	for i in 4:
		var far := 28.0 if i % 2 else 10.0
		Bolt.strike(Vector3(-262, 150, 22), Vector3(-215 - far, 0.0, 22 + i % 2 * 3), 1.0, {"seed": 40 + i, "say": false} if i < 2 else {"say": false})
		await _strip("shape%d" % i, [4, 8] if i else [4, 8, 14, 17, 22, 30, 45, 60])
		await secs(2.5)
	main.free_eye = false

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
