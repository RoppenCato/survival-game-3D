extends "res://tests/world.gd"
## What the people of a place cost the processor through an ordinary piece of the day, each tick of Folk by itself, every body near him moved as it is drawn:
##   sh tools/run.sh bot=folk_cost at=4,307 [water=south] [clock=11] [turns=3600]
## the mean, the hundredth worst and the worst; the first ten seconds, when the place wakes, stand apart, and so does the laying of it.

func play() -> void:
	var at: PackedStringArray = str(main.args.get("at", "372,116")).split(",")
	Play.S.day.t = float(main.args.get("clock", "11"))
	await tp(float(at[0]), float(at[1]))
	var L: Array[float] = []
	var laying: Array[float] = []
	var first := 0.0
	var turns := int(main.args.get("turns", "3600"))
	while laying.size() < 3000 and Folk._places.any(func(v: Folk.Place) -> bool: return not v.laid and Vector2(h().p.x - v.p.focus[0], h().p.z - v.p.focus[1]).length() < Folk.AWAKE):
		laying.append(_tick())
		await get_tree().process_frame
	for i in turns + 600:
		var us := _tick()
		if i < 600: first += us / 600.0
		else: L.append(us)
		if i % 20 == 19: await get_tree().process_frame
	var mean := 0.0
	for us in L: mean += us / L.size()
	L.sort()
	laying.sort()
	var near := 0
	var all := 0
	for v: Folk.Place in Folk._places: for q: Folk.Soul in v.who:
		if q.d < 60.0: all += 1
		if q.d < 18.0: near += 1
	print("FOLK COST %.2f ms a frame, half of them under %.2f, one in a hundred over %.2f, the worst %.2f; the ten seconds before %.2f; as it was laid the worst were %s. %d within 18 m of him, %d within 60" % [mean / 1000.0, L[L.size() / 2] / 1000.0, L[L.size() * 99 / 100] / 1000.0, L[-1] / 1000.0, first / 1000.0, ", ".join(laying.slice(-4).map(func(us: float) -> String: return "%.0f" % (us / 1000.0))), near, all])

func _tick() -> float:
	var from := Time.get_ticks_usec()
	Folk.tick(1.0 / 60.0, h())
	var us := float(Time.get_ticks_usec() - from)
	Play.S.day.t += 1.0 / 60.0 / 95.0
	return us
