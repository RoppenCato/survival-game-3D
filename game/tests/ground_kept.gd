extends Bot
## The ground the villages of a water use as they stand now (src/their_ground.gd), written down for tools/world/yards.py: whatever is set out round the houses of home water keeps to it, so that what the player has
## built beside a village stays clear (Howard, 2026-12-31).   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=ground_kept keep=C:/folder/their_ground.json     Only to be taken again of a world without yards (assets/world/their_ground.json is of commit 6a35e987).

func play() -> void:
	var o := {}
	for p: Dictionary in Village.places:
		if p.role == "ruin": continue
		await tp(p.focus[0], p.focus[1])
		await secs(0.5)
		var g := TheirGround.learn(p)
		TheirGround._ready(g)
		var rows := []
		for j in g.h:
			var s := ""
			for i in g.w: s += str(g.of[j * g.w + i])
			rows.append(s)
		o[p.name] = {"x0": g.x0, "z0": g.z0, "c": TheirGround.C, "rows": rows}
		say("%s: %d by %d" % [p.name, g.w, g.h])
	FileAccess.open(main.args.keep, FileAccess.WRITE).store_string(JSON.stringify(o, "", false))
