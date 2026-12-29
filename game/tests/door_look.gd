extends Bot
## How light it is inside the doors under the lanes' roofs, measured and seen:   T=120 sh tools/run.sh water=north bot=door_look most=110 out=C:/folder [only=oddny,olvir]
func play() -> void:
	var only: PackedStringArray = (main.args.get("only", "oddny,olvir") as String).split(",")
	Play.S.day.t = 13.0
	var least := 1.0
	for d: Village.Door in Village.doors:
		if not d.lot.id in ["house", "longhouse"]: continue
		var o := Vector2(sin(d.a), cos(d.a))
		var by := Vector2(d.x, d.z) - o
		if not str(d.lot.get("name", "")) in only and least < 1.0 and not main.args.has("all"): continue
		h().p = Vector3(by.x, d.y, by.y)
		d.open = 1.0
		Things.it.tick(h().p, true)
		for i in 60:
			Lights.tick(0.1)
			await get_tree().process_frame
			if Lights.it._task < 0 and i > 20: break
		var k := Lights.at(by.x, by.y)
		least = minf(least, k)
		say("%s (%.1f, %.1f) turned %.2f: %.2f a metre inside its door, %.2f before it" % [d.lot.get("name", "-"), d.x, d.z, d.a, k, Lights.at(d.x + o.x * 2.5, d.z + o.y * 2.5)])
		if not str(d.lot.get("name", "")) in only: continue
		var c := Vector2(d.x, d.z) + o * 3.2
		await tp(c.x, c.y, d.x, d.z)
		await secs(2.0)
		d.open = 1.0
		await pic("door_" + d.lot.name, {"dist": 3.6, "pitch": 0.06})
		await tp(by.x - o.x * 0.6, by.y - o.y * 0.6, by.x - o.x * 5.0, by.y - o.y * 5.0)
		await secs(2.5)
		await pic("inside_" + d.lot.name, {"dist": 1.2, "pitch": 0.05})
	say("the darkest of them has %.2f of the day; how it looks is for the eye: they are lit by hearth and lamps" % least)
