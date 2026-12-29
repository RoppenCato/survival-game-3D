extends Sheet
## The other people on the beach, five in a row, along time: men with weapons in each thing they do, and the village's folk at theirs. W=1600 H=460 is a good size. bare=1: five who have no shield.

class One:
	var fig: Fig
	var p := Vector3.ZERO
	var x: float:
		get: return p.x
	var y: float:
		get: return p.y
	var z: float:
		get: return p.z
	var yaw := 0.0
	var v := 0.0
	var sv := 0.0
	var brain = null
	var d := 3.0
	var alive := true
	var held := false
	var K := {}
	var a := {}
	var st := "graze"
	var t := 0.0
	var wt := 0.6
	var up := 0.0
	var gave := 0.0
	var one := {}
	var role := ""
	var o := {}
	func calm() -> bool: return st == "graze"

const LOOKS := [{"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"]}, {"wear": ["head_m3", "head_m3_hair", "gambeson", "gambeson_trim", "trousers", "boots", "arms"]},
	{"wear": ["head_m2", "head_m2_hair", "tunicB", "tunicB_trim", "trousers", "boots", "arms"]}, {"wear": ["head_f1", "head_f1_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF"]},
	{"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms", "apron", "apron_trim"]}]
const ARMS := [["sword", {"R": "ironSword", "arm": "roundShield_1"}], ["spear", {"R": "raidSpear", "arm": "roundShield_2"}], ["twin", {"R": "raidAxe", "L": "raidAxe"}], ["bow", {"L": "bow"}], ["club", {"R": "cudgel"}]]

const BARE := [["sword", {"R": "ironSword"}], ["spear", {"R": "raidSpear"}], ["axe", {"R": "raidAxe"}], ["axe", {"R": "raidAxe"}], ["club", {"R": "cudgel"}]]

var row: Array[One] = []

const Y := 60.0

func spot(i: float) -> Vector3:
	return Vector3(150.0, Y, -3.1 + i * 1.55)

func level(_x: float, _z: float) -> float: return Y

func clear() -> void:
	for q in row: q.fig.queue_free()
	row.clear()

func play() -> void:
	var h: Hero = main.hero
	var mid := spot(2.0)
	stage(mid)
	h.fixed = {"x": mid.x + 9.0, "y": Y, "z": mid.z, "yaw": -1.57, "clip": "idle"}
	mark = func(): return [mid, 1.57]
	eye = [0.0, 7.0, 1.7, 1.0]
	lens = 21.0
	Sky3.to(11.0)
	main.hud.visible = false
	if on("fight"):
		var A: Array = BARE if main.args.has("bare") else ARMS
		for i in 5:
			var q := One.new()
			q.fig = Fig.person(LOOKS[i if i != 3 else 0].merged({"arms": A[i][1]}))
			q.K = {"arms": A[i][1], "shoots": A[i][0] == "bow"}
			q.p = spot(i)
			q.yaw = 1.57 - 0.5
			main.add_child(q.fig)
			row.append(q)
		var show := func(dt: float) -> void:
			for q in row:
				q.t -= dt
				if q.one:
					q.one.t += dt
					if q.one.t >= q.one.d and q.alive: q.one = {}
				q.gave = maxf(0.0, q.gave - dt)
				q.p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * q.v * dt
				Man.fighter(q, dt, h, level)
		await rows("men_calm", 2, 30, show)
		for q in row: q.st = "close"
		await rows("men_ready", 2, 30, show)
		for c: String in ["attack1", "attack2", "overhead"]:
			for q in row:
				q.st = "wind"
				q.t = 0.6
				q.wt = 0.6
				q.a = {"clip": {"c": c}, "dur": 0.55, "hit": 0.4}
				if q.K.shoots: q.a.shot = true
				if q.K.arms.get("R") == "raidSpear" and c != "attack2": q.a.thrust = true
				if q.K.arms.get("R") == "raidSpear" and c == "attack2" and not main.args.has("bare"): q.a.bash = true
			await rows("men_%s_wind" % c, 3, 11, show)
			for q in row:
				q.st = "strike"
				q.t = 0.55
			await rows("men_%s" % c, 6, 5, show)
			for q in row:
				q.st = "rest"
				q.t = 1.0
				q.a = {}
			for i in 40:
				show.call(S)
				ticks(1)
		for q in row: q.one = {"n": "hit", "t": 0.0, "d": 0.3}
		await rows("men_hit", 4, 4, show)
		for q in row: q.one = {"n": "hit", "t": 0.0, "d": 0.9}
		await rows("men_reel", 6, 9, show)
		for q in row:
			q.st = "close"
			q.up = 1.0
			q.one = {}
		for i in 20:
			show.call(S)
			ticks(1)
		for q in row: q.gave = 0.30
		await rows("men_block", 3, 5, show)
		for q in row:
			q.up = 0.0
			q.v = 1.4
			q.yaw = 0.6
		for i in 5: row[i].p = spot(i - 0.4)
		await rows("men_walk", 5, 6, show)
		for i in 5:
			row[i].p = spot(i) - Vector3(4.6, 0, 0)
			row[i].yaw = 1.2
			row[i].v = 5.6
		for i in 25:
			show.call(S)
			ticks(1)
		await rows("men_run", 6, 4, show)
		clear()
	if on("folk"):
		for i in 5:
			var q := One.new()
			q.fig = Fig.person(LOOKS[i])
			q.role = ["farmer", "smith", "elder", "weaver", "fisher"][i]
			q.p = spot(i)
			q.yaw = 1.57 - 0.5
			main.add_child(q.fig)
			row.append(q)
		var show := func(dt: float) -> void:
			for q in row:
				q.p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * float(q.o.get("v", 0.0)) * dt
				q.p.y = Y
				Man.worker(q, dt, h, q.o.merged({"floor": level}))
		await rows("folk_stand", 3, 50, show)
		for q in row: q.o = {"talk": "says"}
		await rows("folk_says", 4, 24, show)
		for w: Array in [["weave", "grind", "haul", "hang", "fork"], ["weed", "mend", "cut", "split", "knock"]]:
			for i in 5: row[i].o = {"work": w[i]}
			await rows("folk_" + w[0], 7, 24, show)
		for i in 5: row[i].o = [{"sit": true, "rate": 0.4}, {"clip": "eat"}, {"clip": "tend"}, {"clip": "bless"}, {"clip": "listen"}][i]
		await rows("folk_clips", 3, 40, show)
		for i in 5:
			row[i].yaw = 0.7
			row[i].p = spot(i - 0.3)
			row[i].o = {"v": 1.2, "load": ["", "firewood", "", "basket", "bucket"][i]}
		await rows("folk_walk", 6, 8, show)
		clear()
	if on("cost"):
		for i in 12:
			var q := One.new()
			q.fig = Fig.person(LOOKS[i % 5].merged({"arms": ARMS[i % 5][1]}))
			q.K = {"arms": ARMS[i % 5][1], "shoots": i % 5 == 3}
			q.p = spot(i * 0.4)
			q.yaw = 1.57
			q.st = "close"
			q.v = 1.4 if i % 2 else 0.0
			main.add_child(q.fig)
			row.append(q)
		for i in 20:
			for q in row: Man.fighter(q, S, h, level)
			await get_tree().process_frame
		for way: String in ["near", "far", "behind"]:
			for q in row: q.d = 50.0 if way == "far" else 5.0
			var from := Transform3D(Basis(Vector3.UP, PI * (1.5 if way == "behind" else 0.5)), mid + Vector3(60.0 if way == "behind" else 7.0, 1.6, 0))
			var all := 0
			for i in 60:
				Fig.look_from(from)   # each time: the game's own eye takes over between two frames
				var t := Time.get_ticks_usec()
				for q in row: Man.fighter(q, S, h, level)
				all += Time.get_ticks_usec() - t
				await get_tree().process_frame
			print("COST twelve men %s: %.2f ms a frame, %d of them seen" % [way, all / 60000.0, row.filter(func(q): return q.fig.seen()).size()])
		clear()
