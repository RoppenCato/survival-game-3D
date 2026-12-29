extends RaidBot
## Vesterborg's water gate by night: the grate is down, a boat does not come in and he does, swimming, and gets on land inside without anybody waking.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg hour=1 bot=raid_water out=C:/folder
func _to(to: Vector2, most: float) -> void:
	key(KEY_W, true)
	var t := 0.0
	while t < most and dist(to.x, to.y) > 1.0:
		look(to.x, to.y)
		await step(1)
		t += F
	key(KEY_W, false)

func play() -> void:
	await secs(0.3)
	want(RaidWall.grates.size() == 1 and RaidWall.grates[0].down, "one water gate, its grate down")
	var w: Dictionary = RaidWall.grates[0]
	var a := WaysIn.by(w, 0.0, 14.0)
	var b := WaysIn.by(w, 0.0, -9.0)
	tp(a.x, a.y, b.x, b.y)
	await secs(0.3)
	key(KEY_W, true)
	for i in 14:
		await secs(1.0)
		if i in [1, 3, 5]: await pic("water_gate%d" % i, {"dist": 5.0})
		if WaysIn.out_of(w, h().p.x, h().p.z) < -7.0: break
	want(WaysIn.out_of(w, h().p.x, h().p.z) < -7.0, "he swims in under it: %.1f" % WaysIn.out_of(w, h().p.x, h().p.z))
	key(KEY_W, false)
	# on land by the slip
	var s: Array = RaidSite.P.slip
	var foot := g + Vector2(s[0], s[1])
	await _to(foot, 12.0)
	var best := g + Vector2(s[2], s[3]) + Vector2(s[2] - s[0], s[3] - s[1]).normalized() * 1.0
	want(Wits.net.near(best.x, best.y, 1.5) >= 0, "the townsfolk can walk at its top")
	look(best.x, best.y)
	main.hands.sneak_on = true
	key(KEY_W, true)
	for i in 160:
		look(best.x, best.y)
		await secs(0.1)
		if i in [20, 50, 90]: await pic("water_out%d" % i, {"dist": 5.0})
		if dist(best.x, best.y) < 1.0: break
	key(KEY_W, false)
	want(dist(best.x, best.y) < 1.2, "he is on land: %.1f m from it, %.2f high" % [dist(best.x, best.y), h().p.y])
	var gate := WaysIn.by(Raid.gates[0], 0.0, -1.2)
	want(not Wits.net.path(Vector2(h().p.x, h().p.z), gate).is_empty(), "and from there it goes on to the south gate")
	want(Raid.roused < 0.0, "nobody has woken: %s" % str(Raid.men.filter(func(m: RaidMen) -> bool: return m.mood != "asleep" and m.b.p.distance_to(h().p) < 40.0).map(func(m: RaidMen) -> String: return "%s %s %.0f m, sees %.2f" % [m.b.K.n, m.mood, m.b.p.distance_to(h().p), m.sees(h().p, false, false)])))
	await pic("water_in", {"dist": 5.0})
