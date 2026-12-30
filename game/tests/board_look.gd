extends Bot
## The building board with a part of it chosen, as he sees it, and pieces of it held in the hand before a small house.   W=3440 H=1440 sh tools/run.sh ground=build bot=board_look out=C:/folder [k=post,beam,rake]

func play() -> void:
	Build.clear()
	var c := Grounds.spot(0.0, 10.0)
	for x: int in [-1, 1]: for z: int in [-2, 0, 2]: Build.place("floor", c.x + x, c.y + 0.25, c.z + z)
	for x: int in [-1, 1]: for z: int in [-3, 3]: Build.place("wall", c.x + x, c.y + 0.25, c.z + z)
	for x: int in [-2, 2]: for z: int in [-2, 0, 2]: Build.place("wall", c.x + x, c.y + 0.25, c.z + z, PI / 2)
	for p in Build.parts: p.pop = 1.0
	await tp(c.x + 4.5, c.z + 7.5, c.x + 1.6, c.z + 3.0)
	for k: String in str(main.args.get("k", "post,beam,rake")).split(","):
		main.view.yaw += 0.09 if k == "post" else -0.09 if k == "beam" else 0.0
		main.building(true, k)
		main.view.pitch = 0.12 if k == "post" else -0.12
		await secs(1.0)
		await pic("hand_" + k)
	tap(KEY_TAB)
	await secs(1.0)
	await pic("board")
