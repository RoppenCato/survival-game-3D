extends Bot
## What a fight adds to the game's own code in a frame, in thousandths of a second:   sh tools/run.sh bot=cost_test out=C:/folder most=60
## The whole of Main.step is timed, with the figures posed as in play; the card's work is not in it.

func took(name_: String, n := 240) -> void:
	for i in 60: await step()
	var L := []
	for i in n:
		Play.S.hp = 100.0
		var t0 := Time.get_ticks_usec()
		main.step(1.0 / 60.0)
		L.append((Time.get_ticks_usec() - t0) / 1000.0)
		if i % 30 == 0: await get_tree().process_frame
	L.sort()
	print("%s: %d alive; the frame's code %.2f ms in the middle, one in a hundred %.2f, the worst %.2f" % [name_, Beasts.list.filter(func(q: Foe) -> bool: return q.alive).size(), L[n / 2], L[int(n * 0.99)], L[-1]])

func play() -> void:
	await took("in the ring's place, nobody near")
	Arena.O.wear = "wolf"
	Arena.O.hard = "game"
	Arena.start()
	await took("the ring, empty")
	for q: Array in [["one swordsman", {"sword": 1}], ["four wolves", {"wolf": 4}], ["the Old Man", {"bear": 1}], ["three men", {"sword": 1, "axeman": 1, "spearman": 1}], ["twelve men", {"sword": 4, "axeman": 4, "spearman": 4}]]:
		Arena.begin(q[1])
		await took(q[0])
