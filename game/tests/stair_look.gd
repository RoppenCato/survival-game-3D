extends Bot
## The north's cave as he sees it, hall by hall, a torch in his hand:   T=120 sh tools/run.sh water=north bot=stair_look most=110 out=C:/folder [only=mouth,warm,red,ice ...]
## [name, x, z, and what he looks at]: the cave's own metres; under "mouth" the way in from Grima's hall.

const PLACES := [["warm_in", 0, 8, 1, 30], ["warm", 2, 17, 0, 32], ["warm_w", 6, 28, -12, 36], ["warm_e", -4, 32, 13, 28], ["warm_gate", -9, 29, -18, 31], ["down", 17, 45, 25, 53], ["red", 30, 57, 42, 68], ["red_wall", 38, 66, 30, 74],
	["low", 48, 71, 58, 82], ["ice", 60, 84, 74, 90], ["ice_bear", 74, 84, 79, 80], ["ice_man", 63, 96, 62, 101], ["stairs", 56, 100, 48, 108], ["lodger", 46, 111, 34, 118], ["lairway", 24, 111, 14, 106], ["lair", 11, 104, -2, 98], ["gallery", -11, 80, -14, 64],
	["ledge", -28.6, 57, -29, 36], ["ledge_mid", -28.8, 38, -48, 30], ["ledge_end", -28.4, 16, -40, 50], ["lamp", -26, 6, -18, 2], ["up", -16, 2.4, -8, 3], ["up_top", -22, 26, -16, 31]]

func play() -> void:
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	await tp(Cave.MOUTH.x, Cave.MOUTH.z + 9.0, Cave.MOUTH.x, Cave.MOUTH.z)
	await secs(2.0)
	if only.is_empty() or "mouth" in only: await pic("mouth", {"dist": 6.0})
	Cave.enter()
	await secs(3.0)
	want(Cave.inside(), "he is in")
	if main.args.has("torch"): Play.S.torch_on = true
	Play.wear()
	for b: Foe in Beasts.list: b.held = true
	for q: Array in PLACES:
		if only.size() and not Array(only).any(func(w): return q[0].begins_with(w)): continue
		h().p = Vector3(Cave.AT.x + q[1], Cave.height(Cave.AT.x + q[1], Cave.AT.z + q[2]), Cave.AT.z + q[2])
		h().v = Vector3.ZERO
		h().yaw = atan2(q[3] - q[1], q[4] - q[2])
		Play.S.torch_on = main.args.get("torch", "1") != "0" and not q[0].begins_with("warm") or main.args.get("torch", "") == "1"
		Play.wear()
		await secs(1.6)
		await pic(q[0], {"yaw": 0.0, "pitch": 0.10, "dist": 5.0})
