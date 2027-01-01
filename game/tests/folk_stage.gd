extends Bot
## How many people are round the middle of each village, hour by hour (within 25 m, out of doors or in), and how much of the day (8 to 18) its stalls are minded: a village must look lived in from its middle, not only on its farms (Angus, GD, 2026-12-31).
##   LIGHT=1 T=300 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=folk_stage [only=Saltvik] [water=south] [near=25] [days=2] [hour=95: seconds an hour takes, as in the game; 50 is a quicker day] [from=5 till=23.4] [in=-90,396,90,425: in that piece of ground instead] [kind=rain] [acts=1: what they do in the open and under a roof, in parts of a hundred] [at=great_pot,bowls: how much of the day so many are at these] most=280
func play() -> void:
	await secs(0.5)
	var r := float(main.args.get("near", "25"))
	if main.args.has("kind"): Sky3.set_kind(main.args.kind)
	var kinds: PackedStringArray = main.args.get("at", "").split(",", false)
	var ground := str(main.args.get("in", "0,0,0,0")).split_floats(",")
	var box := Rect2(ground[0], ground[1], ground[2] - ground[0], ground[3] - ground[1])
	for v: Folk.Place in Folk._places:
		if v.i >= 50 or main.args.has("only") and v.p.name != main.args.only: continue
		await tp(v.p.focus[0] + 6.0, v.p.focus[1] + 8.0)
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		var f := Vector2(v.p.focus[0], v.p.focus[1])
		var sum := {}
		var minded := {}          # a stall: samples, minded, the longest it stood alone
		var alone := {}
		var out := {}          # what they do under the open sky, and under a roof
		var in_ := {}
		var there := {}        # hour: samples, and at each of `at`
		var at := {}      # who stays in that ground, at what, in which hours
		for day in int(main.args.get("days", "2")):
			Play.S.day.t = float(main.args.get("from", "5"))
			var n := 0
			while Play.S.day.t < float(main.args.get("till", "23.4")):
				Folk.tick(0.1, h())
				Play.S.day.t += 0.1 / float(main.args.get("hour", "50"))
				n += 1
				if n % 5 == 0 and Play.S.day.t > 8.0 and Play.S.day.t < 18.0 and not v.ground.wet:
					for t: Errand.Thing in v.ground.stalls:
						var m: Array = minded.get_or_add(t, [0, 0, 0.0])
						var is_ := Folk._minded(v, t)
						alone[t] = 0.0 if is_ else alone.get(t, 0.0) + 0.5
						m[0] += 1
						m[1] += int(is_)
						m[2] = maxf(m[2], alone[t])
				if n % 20: continue
				var k := int(Play.S.day.t)
				for q in v.who:
					if q.e == null or q.e.place == null or k < 8 or k > 20: continue
					var T := out if q.e.place.open else in_
					var what: String = q.e.act + ("" if q.e.here else " (on the way)")
					T[what] = T.get(what, 0) + 1
				if kinds.size():
					var c: Array = there.get_or_add(k, [0, {}])
					c[0] += 1
					for q in v.who: if q.e and q.e.here and q.e.place and q.e.place.is_ in kinds: c[1][q.e.place.is_] = c[1].get(q.e.place.is_, 0) + 1
				if not sum.has(k): sum[k] = [0, 0, 99]
				var c := v.who.filter(func(q: Folk.Soul) -> bool: return box.has_point(Vector2(q.x, q.z)) if box.size.x > 0.0 else Vector2(q.x, q.z).distance_to(f) < r).size()
				sum[k][0] += c
				if box.size.x > 0.0:
					for q: Folk.Soul in v.who:
						if q.st == "stay" and box.has_point(Vector2(q.x, q.z)): at.get_or_add("%s, %s at %.0f, %.0f" % [q.n, q.spot.role if q.spot else "?", q.x, q.z], []).append(k)
				sum[k][1] += 1
				sum[k][2] = mini(sum[k][2], c)
			await get_tree().process_frame
		var row := []
		for k: int in sum: row.append("%d:%.1f(%d)" % [k, float(sum[k][0]) / sum[k][1], sum[k][2]])
		say("%s, %d people; within %s, hour:mean(least): %s" % [v.p.name, v.who.size(), "%.0f m of the middle" % r if box.size.x <= 0.0 else str(box), " ".join(row)])
		for a: String in at: say("   %s: %d times, from %d to %d" % [a, at[a].size(), at[a].min(), at[a].max()])
		if main.args.has("acts"):
			for T: Dictionary in [out, in_]:
				var all := 0
				for w: String in T: all += T[w]
				var L := T.keys()
				L.sort_custom(func(a: String, b: String) -> bool: return T[a] > T[b])
				say("   %s, %d looks: %s" % ["in the open" if T == out else "under a roof", all, ", ".join(L.slice(0, 22).map(func(w: String) -> String: return "%s %.1f" % [w, 100.0 * T[w] / all]))])
		if kinds.size(): say("   at them, hour by hour: " + " ".join(there.keys().map(func(k: int) -> String: return "%d:%s" % [k, "/".join(Array(kinds).map(func(w: String) -> String: return "%.1f" % (float(there[k][1].get(w, 0)) / there[k][0])))])))
		for t: Errand.Thing in minded: say("   %s at %.0f, %.0f: minded %.0f%% of the day, alone %.0f s at the longest" % [t.n, t.at.x, t.at.y, 100.0 * minded[t][1] / minded[t][0], minded[t][2]])
