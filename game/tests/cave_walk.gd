extends "res://tests/cave_beasts.gd"
## The way through the cave with nobody in it: from point to point as the play-through goes, and where he is held up.   sh tools/run.sh bot=cave_walk out=C:/folder [from=14] [to=22] [wolves=1] [pics=1]

func play() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	Play.S.torch_on = true
	Play.wear()
	var W: Array = Cave.path()
	var from := int(main.args.get("from", "0"))
	var to := int(main.args.get("to", str(W.size() - 1)))
	if from > 0: await stand(W[from].x - Cave.AT.x, W[from].z - Cave.AT.z, W[from + 1].x - Cave.AT.x, W[from + 1].z - Cave.AT.z)
	var bad := 0
	if main.args.has("wolves"): for b in Beasts.list: b.held = false
	for i in range(from, to + 1):
		if not main.args.has("wolves"): for b in Beasts.list: if b.d < 60.0: b.p.x += 500.0
		var way := ""
		var t := 0.0
		var l0 := Vector2(W[i].x - h().p.x, W[i].z - h().p.z).length()
		var ok := false
		for k in 4:
			ok = await go(W[i].x, W[i].z, 1.2, 14.0)
			if ok: break
			way += " %.1f,%.1f,%.1f" % [h().p.x - Cave.AT.x, h().p.y - Cave.AT.y, h().p.z - Cave.AT.z]
		if not ok: bad += 1
		say("%s point %d at %.1f, %.2f, %.1f: he is at %.1f, %.2f, %.1f, %.1f m from it%s" % ["  " if ok else "!!", i, W[i].x - Cave.AT.x, W[i].y - Cave.AT.y if W[i] is Vector3 else 0.0, W[i].z - Cave.AT.z, h().p.x - Cave.AT.x, h().p.y - Cave.AT.y, h().p.z - Cave.AT.z, Vector2(W[i].x - h().p.x, W[i].z - h().p.z).length(), way])
		if not ok or main.args.has("pics"): await pic("point_%d" % i, {"dist": 6.0, "pitch": 0.35})
	say("%d held up" % bad)
