extends Bot
## The ! and ? of the quests (tools/ui/asks.py), pictures: over somebody's head near, farther and far, by day and by night, on the ribbon, on the map and the small map:
##   W=3440 H=1440 sh tools/run.sh bot=marks_look out=C:/folder

func play() -> void:
	await secs(1.5)
	Play.S.seen.woke = 1
	Play.S.q = "house"
	Play.S.mend = [HisWall.GAP]
	Play.S.day.t = 11.0
	Quests.look(true)
	HisWall.settle()
	var a = main.smith
	var it := "new"
	for w: Array in [["day", 11.0], ["dusk", 21.6]]:
		Play.S.day.t = w[1]
		for d: float in [2.2, 7.0, 22.0]:
			await tp(a.x - d * 0.8, a.z + d * 0.6, a.x, a.z)
			await secs(1.2)
			want(UI.marks().any(func(m: Dictionary) -> bool: return m.id == "Arnor" and m.w == ("!" if it == "new" else "?")), "over Arnor: %s" % it)
			await pic("%s_%s_%d" % [it, w[0], int(d)])
		it = "done"
		Play.did("talk:arnor:meet")
		Play.give("wood", HisWall.WOOD, true)
		await secs(0.6)
	Play.S.day.t = 11.0
	UI.quest("Wood for the wall", false)
	await secs(1.2)
	await pic("ribbon")
	await secs(4.0)
	for v: Dictionary in Village.places: if v.name == "Brynjasmark":
		await tp(v.focus[0] + 6.0, v.focus[1] + 9.0, v.focus[0], v.focus[1])
	await secs(4.0)
	await pic("village")
	tap(KEY_M)
	await secs(1.5)
	await pic("map")
