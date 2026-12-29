extends "res://tests/pets_test.gd"
## What lives round him in another water, at its villages and on its shore.   T=200 sh tools/run.sh water=south bot=critters_away out=C:/folder most=200

func play() -> void:
	await secs(1.0)
	for i in mini(3, Village.places.size()):
		var p: Dictionary = Village.places[i]
		var f := Vector2(p.focus[0], p.focus[1])
		if p.focus[0] > Land.UNDER: continue
		for hour: float in [10.0, 20.6]:
			Play.S.day.t = hour
			await tp(f.x + 14.0, f.y, f.x, f.y)
			for k in Critters.WHEN: Critters._in[k] = randf() * 5.0
			var was := {}
			for j in 40 * 30:
				if j % 90 == 0: look(f.x + sin(j * 0.01) * 20.0, f.y + cos(j * 0.01) * 20.0)
				key(KEY_W, j % 90 < 60)
				await step()
				for k in Critters.all: for q in Critters.all[k]: was[q] = k
				for q in Critters.lone: was[q] = q.kind
				for q in Wild.flocks: was[q] = q.kind
				for q in Wild.hares: was[q] = "hare"
			key(KEY_W, false)
			var seen := {}
			for q in was: seen[was[q]] = seen.get(was[q], 0) + 1
			say("  %s at %.1f, %s: %s" % [p.name, hour, Sky3.season, seen])
			if hour < 12.0: await pic("away_%d" % i)
