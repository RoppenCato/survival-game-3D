extends "res://tests/play1.gd"
## How much game there is, and how far to the nearest of it from anywhere on an island:   sh tools/run.sh bot=game_count

func play() -> void:
	Play.chapter_one()
	await step(5)
	for l in Data.home().lands:
		var n := {}
		var at := {"boar": [], "deer": []}
		for b in Beasts.list:
			if at.has(b.k) and Vector2(b.p.x - l.cx, b.p.z - l.cz).length() < l.r + 40.0:
				n[b.k] = n.get(b.k, 0) + 1
				at[b.k].append(Vector2(b.p.x, b.p.z))
		if n.is_empty(): continue
		var far := {"boar": [], "deer": []}
		for i in 3000:
			var q := Vector2(l.cx + (randf() - 0.5) * 2.0 * l.r, l.cz + (randf() - 0.5) * 2.0 * l.r)
			if Land.coast(q.x, q.y) < 5.0: continue
			for k in far: if at[k]: far[k].append(at[k].map(func(p): return p.distance_to(q)).min())
		var o := []
		for k in far:
			far[k].sort()
			if far[k]: o.append("%d %s, the nearest %.0f m off, %.0f at the most" % [n.get(k, 0), k, far[k][far[k].size() / 2], far[k][int(far[k].size() * 0.95)]])
		say("%s (%d): %s" % [l.name, int(l.id), "; ".join(o)])
	var t: Array = Things.tables
	for p in Village.places: if p.role != "ruin": want(t.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 60.0), "a butcher's table in " + p.name)
	for p in Village.places: if p.role != "ruin": want(p.get("table") != null, "and the village knows of it: " + p.name)
	var v: Dictionary = Village.places[2]
	await tp(v.table.x + 3.4, v.table.z + 3.6, v.table.x, v.table.z)
	await idle(3.0)
	await pic("table")
	# a boar cut up there
	await _bring("boar", v.table.x, v.table.z)
	await tp(v.table.x + 0.9, v.table.z + 1.6, v.table.x, v.table.z)
	await secs(0.4)
	want(await use("Lay it on the table"), "a boar on the table there: " + label())
	await secs(2.0)
	want(await use("Butcher"), "and butchered: " + label())
	await secs(6.0)
	want(Play.count("boarMeat") > 0, "its meat is his")
