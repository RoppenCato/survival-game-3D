extends Bot
## The places of a water by ear, or some kinds of them (`hearth,trade` instead of all): every kind of place stood in by day and by night, what goes on there and what music it has.      (Doug, SD)
##   GODOT="--fixed-fps 60" T=400 W=480 H=270 sh tools/play.sh heard_waters all C:/folder water=south        (or water=north)

func step(n := 1) -> void:
	for i in n:
		await super(1)
		Play.S.hp = 100.0
		if Snd.logging: Snd.it.run(F)

func play() -> void:
	Snd.logging = true
	await secs(1.0)
	var by := {}
	for s: Dictionary in Ears.spots: by[s.what] = by.get(s.what, 0) + 1
	say("   the water names %d" % Data.home().get("spots", []).size())
	say("== %s: %d places that sound: %s" % [Waters.now, Ears.spots.size(), by])
	var done := {}
	for s: Dictionary in Ears.spots:
		if not main.args.get("only", "all") in ["all", ""] and not s.what in String(main.args.only).split(","): continue
		var n: int = done.get(s.what, 0)
		done[s.what] = n + 1
		if n >= (1 if s.what in ["village", "weaver", "smithy", "field", "orchard", "jetty"] else 2) or s.at.x > 2400.0: continue
		for t: float in [11.0, 0.5]:
			Play.S.day.t = t
			tp(s.at.x, s.at.z, s.at.x, s.at.z + 5.0)
			await secs(1.0)
			Snd.log.clear()
			for q: Dictionary in Ears.spots: q.next.clear()
			for i in 20: await secs(1.0)
			var S: Dictionary = Ears.SPOTS[s.what]
			var bed: String = S.day if t > 6.0 else S.night
			var heard := {}
			for e: Array in Snd.log: heard[e[1]] = heard.get(e[1], 0) + 1
			say("   %s (%d, %d) at %.0f: %s | %s | music %s" % [s.what, s.at.x, s.at.z, t, Snd.it.on_now.keys().filter(func(k: String) -> bool: return Snd.it.on_now[k] > 0.004), heard, Snd.it.where()])
			if bed != "" and Snd.it.on_now.get(bed, 0.0) < 0.01: want(false, "%s: %s is not heard" % [s.what, bed])
	if Waters.now == "south":
		for v: Dictionary in Village.places:
			if v.get("key", "") in ["undergate", "vesterborg", "epleton"]:
				Play.S.day.t = 11.0
				tp(v.x, v.z, v.x, v.z + 4.0)
				await secs(2.0)
				want(Snd.it.where() == ("city" if v.key == "undergate" else "south_village"), "%s has its music: %s" % [v.name, Snd.it.where()])
	else:
		Play.S.day.t = 0.5
		tp(246.0, -100.0, 260.0, -110.0)
		Snd.log.clear()
		for i in 60: await secs(1.0)
		var heard := {}
		for e: Array in Snd.log: heard[e[1]] = heard.get(e[1], 0) + 1
		want(heard.has("pole_rag") and heard.has("snow_gust"), "by a pole on Rimfonn: %s" % heard)
		tp(-160.0, -110.0, 200.0, -110.0)
		Snd.log.clear()
		for i in 90: await secs(1.0)
		heard = {}
		for e: Array in Snd.log: heard[e[1]] = heard.get(e[1], 0) + 1
		say("   far from Rimfonn by night: %s; the thurs %s" % [heard, Beasts.list.filter(func(b: Foe) -> bool: return b.k == "thurs").map(func(b: Foe) -> String: return "%s v %.1f d %.0f" % [b.st, b.v, b.p.distance_to(main.hero.p)])])
	Snd.logging = false
