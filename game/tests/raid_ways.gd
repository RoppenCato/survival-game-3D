extends RaidBot
## Do they find their way? Many men sent from anywhere to anywhere in a place, indoors and out:  sh tools/run.sh ground=raid place=skarvik bot=raid_ways n=12 legs=10
class Walker extends Wits:
	var from := Vector2.ZERO
	var t := 0.0
	var long := 0.0
	var legs := 0
	var lost: Array = []
	var spots: Array = []
	func plan(dt: float) -> Array:
		if goal == Vector2.INF or here().distance_to(goal) < 0.8: _next(true)
		t += dt
		if t > 8.0 + long * 1.6 / 3.4:
			lost.append([from, goal, here()])
			_next(false)
		return walk(goal, 3.4, dt, 0.7)
	func _next(ok: bool) -> void:
		if ok and goal != Vector2.INF: legs += 1
		from = here()
		t = 0.0
		goal = spots[b.rng.randi() % spots.size()]
		long = from.distance_to(goal)
		var way: PackedVector2Array = net.path(from, goal)      # round the fence it may be five times as far as straight on
		if way.size() > 1:
			long = 0.0
			for i in way.size() - 1: long += way[i].distance_to(way[i + 1])

func play() -> void:
	seed(int(main.args.get("seed", "7")))
	var n := int(main.args.get("n", "12"))
	var legs := int(main.args.get("legs", "10"))
	var net: Net = Wits.net
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	for b: Dictionary in WaysIn.bars.duplicate(): WaysIn.unbar(b)
	# where they may be sent: inside every house, before every door, and round about
	var spots := []
	var rooms := 0
	var shut := []
	for r: Dictionary in Houses.rooms:
		if absf(r.x0 - g.x) > 95.0 or absf(r.z0 - g.y) > 95.0: continue
		rooms += 1
		if net.at((r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0) < 0: continue
		var k := net.near((r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0, 2.5)
		if k >= 0 and Houses.room_at(net.place(k).x, net.place(k).y) != null: spots.append(net.place(k))
		else: shut.append("%s %.1f, %.1f" % [(r.get("lot") if r.get("lot") else {}).get("id", "?"), (r.x0 + r.x1) / 2.0 - g.x, (r.z0 + r.z1) / 2.0 - g.y])
	say("%d rooms, %d of them can be walked into; shut: %s" % [rooms, spots.size(), shut])
	want(spots.size() >= rooms - 1, "their houses are open to them")
	var inside := spots.size()
	for i in 40:
		var k := net.near(g.x + randf_range(-40, 40), g.y + randf_range(-30, 45), 2.0)
		if k >= 0: spots.append(net.place(k))
	var W := []
	for i in n:
		var at: Vector2 = spots[inside + i]
		var b := Beasts.make("axeman", at.x, at.y, {"once": true, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[at.x, at.y]], "wk": 1.0, "look": Beasts.clothes("axeman", i)})
		b.rng.seed = randi()
		b.st = "graze"
		var w := Walker.new(b)
		w.spots = spots
		W.append(w)
	main.hero.place(RaidLoot.ship.at, PI)
	var t := 0.0
	while t < 400.0 and W.any(func(w: Walker) -> bool: return w.legs + w.lost.size() < legs):
		await step(4)
		t += F * 4
	var done := 0
	var lost := []
	var again := 0
	for w: Walker in W:
		done += w.legs
		lost.append_array(w.lost)
		again += w.stuck_n
	say("%d men in %.0f s: %d ways walked, %d not come to, %d times one had to look for another way" % [n, t, done, lost.size(), again])
	for q: Array in lost.slice(0, 8): say("   from %.1f, %.1f to %.1f, %.1f; stood at %.1f, %.1f" % [q[0].x - g.x, q[0].y - g.y, q[1].x - g.x, q[1].y - g.y, q[2].x - g.x, q[2].y - g.y])
	want(lost.size() <= done * 0.01, "they come where they are sent")
	want(again <= done * 0.05, "without standing against a wall")
