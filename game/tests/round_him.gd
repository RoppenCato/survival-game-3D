extends Bot
## Arnor comes round the hero who stands in his way and does not move: from eight sides, each time he is past him within eight seconds.
##   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=round_him most=200

func play() -> void:
	var s := HirdHome.stone()
	await tp(s.x + 30.0, s.y + 6.0, s.x, s.y)
	await secs(6.0)
	var l: HomeLife = HirdHome.lives.get("arnor")
	if not want(l != null, "Arnor lives here"): return
	var net: Net = HirdHome.ground.net
	for i in 8:
		var u := Vector2.from_angle(i * TAU / 8.0)
		var m := Vector2.INF
		for k in 60:      # open ground to both sides of him
			var c := s + Vector2.from_angle(k * 2.4) * (6.0 + k * 0.15)
			if range(-5, 6).all(func(n: int) -> bool: return net.is_free(c.x + u.x * n * 0.5, c.y + u.y * n * 0.5) and net.is_free(c.x + u.x * n * 0.5 - u.y, c.y + u.y * n * 0.5 + u.x) and net.is_free(c.x + u.x * n * 0.5 + u.y, c.y + u.y * n * 0.5 - u.x)):
				m = c
				break
		if not m.is_finite(): continue
		await tp(m.x, m.y, m.x - u.x, m.y - u.y)
		var to := Errand.Place.new()
		to.x = m.x + u.x * 2.5
		to.z = m.y + u.y * 2.5
		to.yaw = 0.0
		Errand.end(HirdHome.ground, l.e)
		l._moved(m - u * 2.5)
		HirdHome._put_at[HirdHome.ARNOR] = l.here()      # (else he would begin anew: he has been put somewhere)
		l.yaw = atan2(u.x, u.y)
		l.sets_out(to, null)
		l.st = "go"
		var t := 0.0
		var near := INF
		while t < 12.0 and (l.here() - m).dot(u) < 1.2 and l.spot == to:
			await step()
			h().p.x = m.x
			h().p.z = m.y
			near = minf(near, l.here().distance_to(m))
			t += 1.0 / 60.0
		want((l.here() - m).dot(u) >= 1.2 and t < 8.0, "side %d: past him after %.1f s, %.2f m from him at the nearest" % [i, t, near])
