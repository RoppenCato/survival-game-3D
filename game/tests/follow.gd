extends Bot
## He goes after somebody who walks through the village: how the bubble over them behaves from frame to frame. sh tools/run.sh bot=follow out=C:/folder [pic=1]
func play() -> void:
	await tp(476.0, 96.0)
	await secs(1.0)
	var q: Folk.Soul = null
	var far := INF
	for s: Folk.Soul in Folk.list:
		if s.st == "stay" and s.spot != null and s.spot.bed != null or s.d > far: continue
		far = s.d
		q = s
	var a := Vector2(q.x, q.z)
	var ends: Array[Vector2] = []
	for k in 24:      # the furthest free place some 20 m off, and back again
		var p := a + Vector2.from_angle(TAU * k / 24.0) * 20.0
		if Village.is_free(p.x, p.y, 0.6): ends.append(p)
	say("%s, from %.0f, %.0f; %d places to go" % [q.n, a.x, a.y, ends.size()])
	await tp(q.x - 1.8, q.z, q.x, q.z)
	Main.it.view.want = 5.9
	var I = Main.it.hands
	I.walk_on = true
	var hud = Main.it.hud
	var was = null
	var step_was := Vector2.ZERO
	var jerks := 0
	var worst := 0.0
	var lost := 0
	var had := false
	var seen_ := 0
	var going := 0
	var where := -1
	for i in 60 * 9:
		if i % 540 == 0:
			where += 1
			Folk.send(q.n, ends[where * 7 % ends.size()].x, ends[where * 7 % ends.size()].y)
		var h: Hero = Main.it.hero
		var to := Vector2(q.x - h.p.x, q.z - h.p.z)
		Main.it.view.yaw = lerp_angle(Main.it.view.yaw, atan2(to.x, to.y), 0.06)
		I.k.w = to.length() > 1.9
		I.k.shift = to.length() > 3.6
		var at0 := Vector2(q.x, q.z)
		var cam_was: Vector3 = hud.cam.global_position
		var way_was: Vector3 = -hud.cam.global_basis.z
		await step()
		await get_tree().process_frame
		if Vector2(q.x, q.z).distance_to(at0) > 0.005: going += 1
		var on: bool = hud.hint is Dictionary and hud.hint.get("label") == "Talk" and hud.hint.get("who", q) == q
		if had and not on: lost += 1
		had = on
		if not on:
			was = null
			continue
		seen_ += 1
		var c: Vector2 = hud.stood.get_center()
		if was != null:
			var s: Vector2 = c - was
			var j := (s - step_was).length()
			if j > 5.0:
				jerks += 1
				if jerks < 14: say("frame %d: %.0f units; %.1f m off, off the head by %.0f, %.0f, low %.2f; the eye moved %.2f m and %.1f degrees, is %.1f from him; they moved %.2f" % [i, j, to.length(), hud._off.x, hud._off.y, hud._low, cam_was.distance_to(hud.cam.global_position), rad_to_deg(way_was.angle_to(-hud.cam.global_basis.z)), hud.cam.global_position.distance_to(Main.it.hero.p), Vector2(q.x, q.z).distance_to(at0)])
			if j > worst: worst = j
			step_was = s
		else: step_was = Vector2.ZERO
		was = c
		if main.args.has("pic") and i % 180 == 90: await pic("follow%d" % i)
	I.k.w = false
	I.walk_on = false
	say("in %d frames he walked in %d, the bubble stood in %d; it jerked %d times (more than 5 units off its way), %.0f at the most, and went away %d times" % [60 * 9, going, seen_, jerks, worst, lost])
