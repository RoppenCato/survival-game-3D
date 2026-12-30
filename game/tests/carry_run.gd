extends "res://tests/play1.gd"
## Running with a beast on his shoulders: how fast, and what it costs him, and that one of a kind he has cut up twenty-five of costs him nothing more, nor two of them:   sh tools/run.sh bot=carry_run

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	await _hour(12.0)
	var a := await _length("empty-handed")
	await _bring("boar", h().p.x + 3.0, h().p.z)
	want(Fight.carrying() != null, "the boar is on his shoulders")
	var b := await _length("with a boar")
	want(b[0] > 4.8 and b[0] < 5.6, "he runs with it: %.1f m a second" % b[0])
	want(absf(b[1] - 14.0) < 0.5, "at twice the breath of a sprint (7): %.1f a second" % b[1])
	Play.S.did["butchered:deer"] = 25
	Play.S.did["butchered:boar"] = 24
	var c := await _length("with a boar, 24 cut up")
	want(absf(c[0] - b[0]) < 0.1 and absf(c[1] - b[1]) < 0.3, "twenty-four boars and as many deer as he likes are not enough")
	Play.S.did["field:boar"] = 1
	c = await _length("with a boar, 25 cut up")
	want(absf(c[0] - a[0]) < 0.1 and absf(c[1] - 7.0) < 0.3, "at the twenty-fifth it slows him no more: %.1f m a second, breath %.1f (without it %.1f, 7)" % [c[0], c[1], a[0]])
	Play.S.did["field:boar"] = 0
	Play.S.st = 0.5
	key(KEY_SHIFT)
	key(KEY_W)
	await secs(1.0)
	want(h().speed < 3.8, "out of breath he goes on slowly: %.1f" % h().speed)
	key(KEY_W, false)
	key(KEY_SHIFT, false)

func _length(what: String) -> Array:
	# a flat meadow
	await tp(420.0, 150.0, 460.0, 150.0) if Fight.carrying() == null else secs(0.2)
	main.view.yaw = 1.5708
	Play.S.st = 100.0
	key(KEY_SHIFT)
	key(KEY_W)
	await secs(1.0)
	var st: float = Play.S.st
	var p: Vector3 = h().p
	var top := 0.0
	for i in 12:
		await secs(0.2)
		top = maxf(top, h().speed)
		if i == 6: await pic("run_" + what.replace(" ", "_"))
	var o := [top, (st - Play.S.st) / 2.4, p.distance_to(h().p) / 2.4]
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	say("%s: %.1f m a second, breath %.1f a second" % [what, o[0], o[1]])
	await secs(1.0)
	return o
