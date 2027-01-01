extends Bot
## Who lives where in every village, with what calling, whose child, and in what each sleeps; and whether two in one water have a name in common.   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=folk_homes [water=south] [only=Dagnysnes] [beds=1] most=200
## beds=1 goes to each village and has it laid out: only then are the beds given out.
func play() -> void:
	var names := {}
	for q in Folk.list:
		if q.n in names and (names[q.n] == q.v.p.name or not str(main.args.get("water", "")).begins_with("new")): say("!! two are called %s: at %s and %s" % [q.n, q.v.p.name, names[q.n]])
		names[q.n] = q.v.p.name
	for v: Folk.Place in Folk._places:
		if v.i >= 50 or main.args.has("only") and v.p.name != main.args.only: continue
		if main.args.has("beds"):
			await tp(v.p.focus[0] + 6.0, v.p.focus[1] + 8.0)
			while not v.laid:
				await step(1)
				await get_tree().process_frame
		say("== %s (%s): %d people, %d of them children" % [v.p.name, v.p.get("role"), v.who.size(), v.who.filter(func(q: Folk.Soul) -> bool: return q.more.has("child")).size()])
		var by := {}
		for q in v.who: by.get_or_add(Households._key(q.home) if q.home else Vector2.ZERO, []).append(q)
		for k: Vector2 in by:
			var h: Variant = by[k][0].home
			say("   %s, %d m from the middle: %s" % ["no house" if h == null else "%s %s, %d beds" % [h.get("what", ""), h.id, Folk._beds_in(h)], int(k.distance_to(Vector2(v.p.focus[0], v.p.focus[1]))), "; ".join(by[k].map(func(q: Folk.Soul) -> String:
				var b: Variant = q.bed.bed if q.bed else null
				return "%s, %s%s" % [q.n, q.more.get("calling", q.role), "" if not v.laid else " (no bed)" if b == null else " (a hide)" if b.get("hide") else " (shares)" if b.has("of") else " (another's house)" if not Folk._in(h, b) else ""] + (" [minds a stall]" if "sell" in q.e.can else "") + (" [sits late]" if q.e.owl else "")))])
