extends Bot
## Pictures of what he builds in stone, and of windows and doors in every kind of wall, side by side: GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=castle_look out=C:/a/folder/there/is most=100 [only=stone,wood,gate,yard] [hour=19.6]

var c := Vector3.ZERO
var rows := []

func add(k: String, x: float, y: float, z: float, a := 0.0, v := 0, open := 0) -> void: rows.append([k, c.x + x, c.y + y, c.z + z, a, open, 0, v])

func set_up() -> void:
	Build.clear()
	Build.load_saved(rows)
	rows = []
	await step(6)

func snap(n: String, from: Vector3, to: Vector3) -> void:
	main.free_eye = true
	main.cam.look_at_from_position(c + from, c + to)
	await step(20)
	main.cam.look_at_from_position(c + from, c + to)
	await pic(n)

func play() -> void:
	main.hud.visible = false
	c = Grounds.spot(0.0, 26.0)
	await tp(c.x + 30.0, c.z + 40.0, c.x, c.z)
	Yard.hour = float(main.args.get("hour", 11.0))
	var only: PackedStringArray = str(main.args.get("only", "stone,wood,gate,yard,bend,slope")).split(",")
	if "stone" in only: await masonry()
	if "wood" in only: await timber()
	if "gate" in only: await gates()
	if "yard" in only: await yard()
	if "bend" in only: await bends()
	if "slope" in only: await slopes()
	if "seen" in only: await seen()
	if "logs" in only: await logs()
	if "foot" in only: await feet()

## A front of stone with every opening, as it is and limewashed, a breastwork over the one half.
func masonry() -> void:
	for lime in 2:
		var x := -12.0 + lime * 14.0
		var by := 3 * lime
		for i in 6:
			var k: Array = [["stoneT", by], ["window", 0], ["door", 0], ["window", 1], ["door", 1], ["window", 2]][i]
			add(k[0], x + i * 2.0, 0, 0, 0.0, k[1])
			add("stoneT", x + i * 2.0, 2.8, 0, 0.0, by + i % 3)
			if i < 3: add("stoneW", x + i * 2.0, 5.6, 0, 0.0, (9 if lime else 3) + i % 3)
			else: add("stoneW", x + i * 2.0, 5.6, 0, 0.0, (6 if lime else 0) + i % 3)
		for y in 2:
			add("stoneT", x + 11.0, y * 2.8, -1.0, PI / 2, by)
			add("stoneT", x - 1.0, y * 2.8, -1.0, PI / 2, by)
	await set_up()
	await snap("stone_a", Vector3(0, 1.8, 15), Vector3(0, 3.0, 0))
	await snap("stone_b", Vector3(-8, 1.7, 5.2), Vector3(-7.4, 1.6, 0))
	await snap("stone_c", Vector3(6.5, 1.7, 5.2), Vector3(6.4, 1.6, 0))
	await snap("stone_d", Vector3(-15.5, 1.7, 4.4), Vector3(-12.6, 2.6, 0))
	await snap("stone_in", Vector3(-7.0, 1.7, -5.0), Vector3(-7.0, 1.8, 0))

## Each kind of wall with every opening in it.
func timber() -> void:
	var i := 0
	for q: Array in [["wall", 0], ["daub", 0], ["daub", 1], ["elmW", 0], ["logs", 0], ["logBig", 0]]:
		var at := Vector3(-13.5 + i % 3 * 13.5, 0, -7.0 * (i / 3))
		i += 1
		var j := 0
		for o: Array in [[q[0], q[1]], ["window", 0], ["door", 0], ["window", 1], ["window", 2], [q[0], q[1]]]:
			add(o[0], at.x - 5.0 + j * 2.0, 0, at.z, 0.0, o[1])
			j += 1
	await set_up()
	for x in 3:
		await snap("wood_%d" % x, Vector3(-13.5 + x * 13.5, 1.7, 7.0), Vector3(-13.5 + x * 13.5, 1.5, 0))
	Build.clear()
	i = 0
	for q: Array in [["elmW", 0], ["logs", 0], ["logBig", 0]]:
		var j := 0
		for o: Array in [[q[0], q[1]], ["window", 0], ["door", 1], ["window", 1], ["window", 2], [q[0], q[1]]]:
			add(o[0], -13.5 + i * 13.5 - 5.0 + j * 2.0, 0, 0, 0.0, o[1])
			j += 1
		i += 1
	await set_up()
	for x in 3:
		await snap("wood_%d" % (x + 3), Vector3(-13.5 + x * 13.5, 1.7, 7.0), Vector3(-13.5 + x * 13.5, 1.5, 0))

func gates() -> void:
	var i := 0
	for q: Array in [["stoneT", 0, 0], ["stoneT", 3, 1], ["wall", 0, 0], ["daub", 0, 1]]:
		var x := -16.5 + i * 11.0
		add(q[0], x - 4.0, 0, 0, 0.0, q[1])
		add("gate", x - 1.0, 0, 0, 0.0, q[2], 1 if i % 2 else 0)
		add(q[0], x + 2.0, 0, 0, 0.0, q[1])
		i += 1
	await set_up()
	await step(60)
	await snap("gate_a", Vector3(-12, 1.8, 11), Vector3(-12, 1.7, 0))
	await snap("gate_b", Vector3(10, 1.8, 11), Vector3(10, 1.7, 0))
	await snap("gate_c", Vector3(-8, 1.8, -9), Vector3(-10, 1.7, 0))
	await snap("gate_near", Vector3(-19, 1.7, 4.6), Vector3(-17.2, 1.7, 0))

## A small castle yard: walls with a walk, corners, a gate under a breastwork.
func yard() -> void:
	for s: float in [-1.0, 1.0]:
		for x in 3:
			add("stoneT", s * (3.0 + x * 2.0), 0, 0, 0.0, x)
			add("stoneW", s * (3.0 + x * 2.0), 2.8, 0, 0.0, 3 + x)
		for z in 4:
			add("stoneT", s * 8.0, 0, -1.0 - z * 2.0, PI / 2, z % 3)
			add("stoneW", s * 8.0, 2.8, -1.0 - z * 2.0, PI / 2, 3 + z % 3)
	add("gate", 0, 0, 0, 0.0, 0, 1)
	for x in 2: add("stoneW", -1.0 + x * 2.0, 2.8, 0, 0.0, 3 + x)
	for x in 8:
		add("stoneT", -7.0 + x * 2.0, 0, -8.0, 0.0, x % 3)
		add("stoneW", -7.0 + x * 2.0, 2.8, -8.0, 0.0, 3 + x % 3)
		add("floor", -7.0 + x * 2.0, 2.8, -1.0)
	await set_up()
	await step(60)
	await snap("yard_a", Vector3(-9, 1.8, 12), Vector3(-1, 2.0, 0))
	await snap("yard_b", Vector3(13, 6.5, 9), Vector3(1, 1.0, -4))
	await snap("yard_c", Vector3(-3, 4.5, -1.2), Vector3(4, 4.0, 1.5))

## Walls that bend: a field wall by fifteen, thirty and forty-five degrees, a tower of eight sides, one with four and corners for the same field wall.
func bends() -> void:
	var at := Vector2(-15, 1)
	var a := 0.0
	for turn: float in [0, 15, 15, -15, 30, 30, -45, 45, 0]:
		a += deg_to_rad(turn)
		var to := at + Vector2(cos(a), -sin(a)) * 2.0
		add("stoneW", (at.x + to.x) / 2.0, 0, (at.y + to.y) / 2.0, a, 0)
		at = to
	for i in 8:
		var t := TAU * i / 8.0
		var r := 1.0 / tan(PI / 8.0)
		for h in 2: add("window" if h and i % 2 else "stoneT", 9.0 + sin(t) * r, 2.8 * h, -2.0 + cos(t) * r, t, (2 if h and i % 2 else 0))
		add("stoneW", 9.0 + sin(t) * r, 5.6, -2.0 + cos(t) * r, t, 3)
	for q: Array in [[14, 0, 0.0], [16, 0, 0.0], [17, -1, PI / 2], [13, -1, PI / 2], [15, 1, PI / 2]]: add("stoneW", q[0], 0, q[1], q[2], 0)
	await set_up()
	await snap("bend_a", Vector3(-9, 1.8, 6.5), Vector3(-7, 0.6, -1))
	await snap("bend_b", Vector3(-4.4, 1.8, -9.5), Vector3(-6, 0.5, -1.5))
	await snap("bend_c", Vector3(13, 1.8, 7.5), Vector3(10, 3.0, -2))
	await snap("bend_d", Vector3(19.6, 1.9, 3.0), Vector3(15.6, 0.5, -0.4))
	await snap("bend_e", Vector3(12.0, 1.9, -4.6), Vector3(15.0, 0.4, -0.4))

## What stands between the eye and him: a breastwork he stands behind on a wall, a high wall of stone, one of logs, a stair of beams over his head; and what is beside them both, which stays.
func seen() -> void:
	for i in 3: add("stoneT", -9.0 + i * 2.0, 0, 0)
	for i in 3: add("stoneW", -9.0 + i * 2.0, 2.8, 0, 0.0, 3)
	for i in 3: add("floor", -9.0 + i * 2.0, 2.8, -1)
	for i in 3: add("stoneT", -1.0 + i * 2.0, 0, 0)
	for i in 3: add("logs", 8.0 + i * 2.0, 0, 0)
	for i in 3: add("logs", 7.0, 0, -1.0 - i * 2.0, PI / 2)
	for i in 3: add("logs", 8.0 + i * 2.0, 2.8, 0)
	await set_up()
	var L := [["work", Vector3(-7, 2.8, -0.9), Vector3(-5.6, 5.4, 4.2)], ["work_low", Vector3(-7, 2.8, -0.9), Vector3(-8.4, 4.9, 3.4)], ["stone", Vector3(1, 0, -1.7), Vector3(1.6, 3.0, 3.0)], ["logs", Vector3(10, 0, -1.7), Vector3(9.4, 3.0, 3.0)], ["beside", Vector3(7.6, 0, -4.0), Vector3(7.9, 2.0, -0.6)]]
	for q: Array in L:
		h().place(c + q[1], PI)
		await step(20)
		await snap("seen_" + q[0], q[2], q[1] + Vector3(0, 1.35, 0))
		main.free_eye = false
		say("%s: he stands at %s" % [q[0], h().p - c])

## The side of an outhouse in four kinds of wall, a window and a door in it, its low roof laid afterwards: what of them ends under the slope.
func slopes() -> void:
	var i := 0
	for q: Array in [["daub", 0], ["stoneT", 0], ["stoneT", 3], ["logs", 0]]:
		var x := -9.0 + i * 6.0
		i += 1
		for j in 2:
			var at := x + j * 2.6
			var w: Array[Build.Piece] = []
			for n in 3:
				var k: String = q[0] if n != 1 else ["window", "door"][j]
				Build.place(k, c.x + at, c.y, c.z - 2.0 + n * 2.0, PI / 2, 0, null, 0 if n == 1 else q[1])
	for p in Build.parts.duplicate(): if Opening.knows(p.k): for s: int in [-1, 1]: Build.place("roofL", p.x + s, c.y + 2.0, p.z, 0.0)
	await step(30)
	for n in 4: await snap("slope_%d" % n, Vector3(-9.0 + n * 6.0 + 5.4, 1.7, 3.0), Vector3(-9.0 + n * 6.0 + 1.6, 1.6, 0.2))

## A house of each kind of log: whole logs past the joints, a wall of clay in the line and across, a post in the wall, a door and a window.
func logs() -> void:
	for h in 2:
		var x := -6.0 + 12.0 * h
		var k: String = ["logBig", "logs"][h]
		for i in 4:
			add(["window", k, "door", k][i], x - 3 + i * 2, 0, 3, 0.0, i / 3)
			add(k, x - 3 + i * 2, 0, -3, 0.0 if i % 2 else PI, i % 2)
		for i in 3: add(k if i < 2 else "daub", x - 4, 0, -2 + i * 2, PI / 2, i % 2)
		for i in 3: add(k, x + 4, 0, -2 + i * 2, -PI / 2, i % 2)
		for i in 2: add("daub" if h else "wall", x + 1, 0, -2 + i * 2, PI / 2)
		add("post", x - 2, 0, -3)
		add("post", x + 4, 0, 1)
	for i in 5: add("window" if i == 2 else "logBig", -4 + i * 2, 0, -13, 0.0, i % 2 if i != 2 else 0)      # a bay in the middle
	for i in 3: add("stoneT" if i == 1 else ["logBig", "", "logs"][i], 8 + i * 2, 0, -13)
	add("logs", -6, 0, -13)
	rows[-7].append(2)
	await set_up()
	await snap("logs_h", Vector3(0, 1.7, -8.5), Vector3(0, 1.4, -13))
	await snap("logs_i", Vector3(3, 1.7, -16), Vector3(-0.5, 1.4, -13))
	await snap("logs_j", Vector3(9, 1.7, -9), Vector3(9.6, 1.4, -13))
	await snap("logs_a", Vector3(-6.0, 1.7, 10.5), Vector3(-6.0, 1.5, 0))
	await snap("logs_b", Vector3(6.0, 1.7, 10.5), Vector3(6.0, 1.5, 0))
	await snap("logs_c", Vector3(-12.5, 1.7, -8.0), Vector3(-7.0, 1.3, -2.0))
	await snap("logs_d", Vector3(1.0, 1.7, -8.0), Vector3(4.6, 1.3, -2.5))
	await snap("logs_e", Vector3(-6.0, 1.7, 1.8), Vector3(-9.0, 1.3, -2.6))
	await snap("logs_f", Vector3(6.0, 1.7, 1.8), Vector3(3.0, 1.3, -2.6))
	await snap("logs_g", Vector3(9.0, 1.7, -1.8), Vector3(8.6, 1.3, 3.0))

## Stone under the houses: a terrace with an inner corner, a wall of stone on its edge and one beside it, a step, one alone.
func feet() -> void:
	for i in 4: for j in 3:
		if i < 2 or j < 2: add("found", -7 + i * 2, 1.9, -5 + j * 2)
	for i in 2: add("stoneT", -7 + i * 2, 1.9, 0)
	for j in 3: add("stoneT", -8, 1.9, -5 + j * 2, PI / 2)
	add("logs", -1, 1.9, -4 + 2, 0)
	for i in 3: add("found", 3 + i * 2, 0.5 + 0.4 * maxi(0, i - 1), -3)
	for i in 2: add("logBig", 3 + i * 2, 0.5, -2)
	add("found", 12, 0.35, -2, 0.5)
	for i in 3: add("stoneT", i * 2, -0.9, -7, PI if i == 1 else 0.0, i)
	await set_up()
	await snap("foot_a", Vector3(-3.0, 1.7, 6.5), Vector3(-4.0, 1.5, -2))
	await snap("foot_b", Vector3(-12.0, 1.7, 3.0), Vector3(-7.0, 1.4, -2))
	await snap("foot_c", Vector3(6.0, 1.7, 3.0), Vector3(6.0, 0.5, -3))
	await snap("foot_d", Vector3(-1.5, 3.7, 0.6), Vector3(-4.5, 1.7, -3.5))
	await snap("foot_e", Vector3(2.0, 3.6, 7.0), Vector3(-2.0, 0.6, -3))
