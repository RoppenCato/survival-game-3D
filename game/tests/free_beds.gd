extends Bot
## Whether a guest finds a bed in every village, and is told whose it is when somebody lies in it. How many nobody sleeps in, and where; who=1: who lies where.   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=free_beds [water=south|north]

func play() -> void:
	for v: Folk.Place in Folk._places:
		await tp(v.p.focus[0], v.p.focus[1])
		for i in 1200:
			if v.laid: break
			await step()
		var L: Array = Village.beds.filter(func(b: Dictionary) -> bool: return Vector2(b.x - v.p.focus[0], b.z - v.p.focus[1]).length() < 90.0)
		var free: Array = L.filter(func(b: Dictionary) -> bool: return not v.who.any(func(q: Folk.Soul) -> bool: return q.bed != null and is_same(q.bed.bed.get("of", q.bed.bed), b)))
		say("%s: %d people, %d beds, %d free: %s" % [v.p.name, v.who.size(), L.size(), free.size(), free.slice(0, 6).map(func(b: Dictionary) -> Array: return [snappedf(b.x, 0.1), snappedf(b.z, 0.1)])])
		if main.args.has("who"): for q in v.who: say("    %s (%s%s) in %s: %s" % [q.n, q.role, ", %d years" % q.more.child if q.more.has("child") else "", [snappedf(q.home.x, 0.1), snappedf(q.home.z, 0.1)] if q.home else "no house", "nowhere" if q.bed == null else "a hide" if q.bed.bed.get("hide") else "%.1f, %.1f%s" % [q.bed.bed.x, q.bed.bed.z, ", with another" if q.bed.bed.has("of") else ""]])
		if L.is_empty() or RaidPlaces.ids().has(v.p.get("key", "")) or v.i >= 50: continue
		want(free.size() > 0, "%s: a bed for a guest" % v.p.name)
		Play.S.day.t = 1.0
		await secs(3.0)
		var q: Variant = null
		for w: Folk.Soul in v.who: if q == null and w.st == "stay" and w.spot and w.spot.bed != null and not w.spot.bed.get("hide"): q = w
		if q == null: continue
		var b: Dictionary = q.spot.bed.get("of", q.spot.bed)
		want(Rest.rows(b, true).all(func(r: Dictionary) -> bool: return r.why.ends_with("sleeps there")), "%s: %s" % [v.p.name, Rest.rows(b, true)[0].why])
		if free: want(Rest.rows(free[0], true)[0].why == "", "and the free one is his: %s" % Rest.rows(free[0], true)[0].why)
		Play.S.day.t = 12.0
