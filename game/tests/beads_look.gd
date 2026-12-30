extends Bot
## The necklace by the pool, as he comes by on his way to Hogni:   sh tools/run.sh bot=beads_look out=C:/folder
func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(6.0)
	Tasks._take("necklace", "Gunnhild")
	tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await until(func() -> bool: return Cave.inside() and UI.fading == null, 6.0)
	for q: Dictionary in Cave.it.wolves.duplicate(): q.b.hurt(999.0, h().p, 0.2)
	Play.S.did["seen:prints"] = 1
	Play.S.torch_on = true
	Play.wear()
	var B := Cave.BEADS
	say("floor %s, by it %s" % [Cave.height(Cave.AT.x + B.x, Cave.AT.z + B.y), [[1, 0], [-1, 0], [0, 1], [0, -1]].map(func(d: Array) -> float: return Cave.height(Cave.AT.x + B.x + d[0], Cave.AT.z + B.y + d[1]))])
	# along the way: from the hall's middle, past it, on toward the next
	var at := [[66.0, 48.0, 70.0, 51.0], [70.0, 51.0, 72.0, 60.0], [71.5, 56.0, 72.0, 60.0], [72.0, 60.0, 66.0, 69.0], [69.0, 64.5, 66.0, 69.0]]
	for i in at.size():
		var q: Array = at[i]
		Cave.it._stand(Cave.AT.x + q[0], Cave.AT.z + q[1], atan2(q[2] - q[0], q[3] - q[1]))
		await secs(0.9)
		await until(func() -> bool: return Cave.it._glint.visible and Cave.it._glint.scale.x > 0.8, 5.0)
		await pic("way%d" % i)
	Cave.it._stand(Cave.AT.x + B.x + 1.1, Cave.AT.z + B.y - 0.8, atan2(-1.1, 0.8))
	await secs(1.0)
	want(label() == "Pick up the necklace", "E takes it: " + label())
	await pic("near", {"yaw": atan2(-1.1, 0.8) + 1.1, "dist": 2.4, "pitch": 0.3})
	Cave.it._stand(Cave.AT.x + B.x + 3.2, Cave.AT.z + B.y - 0.2, atan2(-3.2, 2.0))
	await secs(1.0)
	await until(func() -> bool: return not Cave.it._glint.visible, 5.0)
	await pic("stone", {"yaw": atan2(-3.2, 1.4), "dist": 1.6, "pitch": 0.25})
