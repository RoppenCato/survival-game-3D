extends Bot
## The ! and ? of the quests (tools/ui/asks.py), pictures: over somebody's head near, farther and far, by day and at dusk, on the ribbon, on the map and the small map:
##   W=3440 H=1440 sh tools/run.sh bot=marks_look out=C:/folder

func over(who: String, w: String, hour: float) -> void:
	Play.S.day.t = hour
	for d: float in [2.2, 7.0, 22.0]:
		var a: Dictionary = {}
		for m: Dictionary in UI.marks(): if m.id == who: a = m
		want(a.get("w") == w, "over %s: %s" % [who, a.get("w")])
		if a.is_empty(): return
		await tp(a.x - d * 0.8, a.z + d * 0.6, a.x, a.z)
		await secs(1.2)
		await pic("%s_%d_%d" % ["ask" if w == "!" else "done", int(hour), int(d)])

func play() -> void:
	await secs(1.5)
	Play.S.seen.woke = 1
	Play.S.q = "house"
	Play.S.mend = [HisWall.GAP]
	Quests.look(true)
	HisWall.settle()
	await over("Arnor", "?", 11.0)
	Play.S.day.t = 11.0
	UI.quest("Wood for the wall", false)
	await secs(1.2)
	await pic("ribbon")
	for v: Dictionary in Village.places: if v.name == "Brynjasmark": await tp(v.focus[0] + 6.0, v.focus[1] + 9.0, v.focus[0], v.focus[1])
	Play.S.c1.blot = 3
	await secs(4.0)
	await over("Hallveig", "!", 11.0)
	await over("Hallveig", "!", 21.6)
	await pic("village")
	tap(KEY_M)
	await secs(1.5)
	await pic("map")
