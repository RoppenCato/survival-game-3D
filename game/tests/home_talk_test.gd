extends Bot
## Whoever lives at his home can be talked to by him who stands before him and looks at him, whatever he is at, at every hour of the day.
##   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=home_talk_test most=280 [save=C:/a/copy.save]

func play() -> void:
	for id: String in ["gro", "eskil", "sven", "hervor", "stig"]: Play.S.get_or_add("hird", {})[id] = {"n": 1, "day": 1}
	Play.S.hird_home = 1
	var s := HirdHome.stone()
	if not s.is_finite(): return say("no claim stone in this save: nobody lives at his home yet")
	await tp(s.x + 4.0, s.y + 4.0, s.x, s.y)
	await secs(6.0)
	var bad := {}
	var n := 0
	for hour: float in [7.0, 9.5, 12.0, 15.0, 18.5, 21.0]:
		Play.S.day.t = hour
		await secs(14.0)
		for l: HomeLife in HirdHome.lives.values():
			if l.spot and l.spot.bed != null or not l.st == "stay": continue
			n += 1
			var seen := ""
			for a: float in [0.0, 0.8, -0.8, 1.6, -1.6]:      # from before him, or whichever side is free
				var at := l.here() + Vector2(sin(l.yaw + a), cos(l.yaw + a)) * 1.5
				h().p = Vector3(at.x, Land.height(at.x, at.y), at.y)
				h().p.y = Build.deck(at.x, at.y, l.y + 0.4) if Build.deck(at.x, at.y, l.y + 0.4) > -1e8 else h().p.y
				h().v = Vector3.ZERO
				h().yaw = atan2(l.x - at.x, l.z - at.y)
				main.view.yaw = h().yaw
				await step(4)
				var o: Variant = Play.what()
				seen = o.label if o else "(nothing)"
				if o and o.get("who") != null and seen == "Talk": break
			if seen != "Talk": bad["%s at %.1f, %s, %s" % [l.n, hour, l.e.act, l.spot.is_ if l.spot else "-"]] = seen
	want(n > 12, "%d looked at" % n)
	want(bad.is_empty(), "each can be talked to: %s" % [bad])
