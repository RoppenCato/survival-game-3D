extends "res://tests/runes_look.gd"
## Every rune used once, and what is heard of it:   T=300 W=480 H=270 sh tools/play.sh heard_runes all C:/folder [slot=heavy,guard]      (Doug, SD)
## A move must ask for its own sound, and for its second moment where it has one; those that only are, and have no moment in the game, are named at the end.

const STILL := ["catFoot", "hunterStride", "ull", "sugar", "tracker", "archer", "keenEye", "bloodDebt", "grudge", "stoneGuard", "bloodlust"]      ## the game does not call these yet

func shows(after := 0) -> void: await step(after)

func step(n := 1) -> void:
	for i in n:
		await super.step(1)
		if Snd.logging:
			Snd.it.run(F)
			Snd.it.ear.position = main.hero.p + Vector3(0, 1.6, 0)

func _on_north(id: String) -> void:
	await _begin(id, ["ironSword"])
	main.hands.k.w = 1.0
	Fight.dash()
	await step(120)

func _all() -> void:
	Snd.logging = true
	var none := []
	for slot: String in str(main.args.get("slot", ",".join(Runes.MOVES + Runes.GIFTS))).split(","):
		for id: String in Runes.of(slot):
			Snd.log.clear()
			Snd.it.begun.clear()
			await call("_on_" + (id if has_method("_on_" + id) else slot), id)
			_leave()
			var by := {}
			for e: Array in Snd.log:
				if e[1].begins_with("rune.") or e[1] in ["step_stone", "rune_ready", "rune_go", "spark"]: by[e[1]] = by.get(e[1], 0) + 1
			say("   %s: %s" % [id, by])
			var own := by.keys().any(func(k: String) -> bool: return k.begins_with("rune." + id))
			if id in STILL:
				if not own: none.append(id)
				continue
			want(own, "%s is heard" % Runes.called(id))
			if Snd.THEN.has("rune." + id) and not id in ["ram", "shadow"]: want(by.has(Snd.THEN["rune." + id][0]), "%s: and what comes of it" % Runes.called(id))
	for id: String in Runes.DEF:
		if Snd.it._entry("sounds", "rune." + id).is_empty(): want(false, "rune.%s has a sound" % id)
	say("made, and not called by the game: %s" % ", ".join(none))
	Snd.logging = false
