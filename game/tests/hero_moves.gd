extends Sheet
## The hero in each thing he does, along time.

func play() -> void:
	var h: Hero = main.hero
	var I: Hands = main.hands
	eye = [1.57, 3.0, 1.1]
	var yard := [60.0, 4.0, -1.4]
	ticks(5)
	h.one = {}   # not the waking at the wreck
	h.fixed = null
	main.hud.visible = false
	if on("sneak"):
		set_at(yard[0], yard[1], yard[2])
		I.sneak_on = true
		await strip("sneak_stand", 5, 10)
		hold("w")
		ticks(20)
		await strip("sneak", 10, 6)
		hold("w", 0.0)
		I.sneak_on = false
	if on("carry"):      # a deer on his shoulders, at the pace he goes with it
		set_at(yard[0], yard[1], yard[2])
		var b := Beasts.make("deer", h.p.x + 1.0, h.p.z, {"once": true})
		ticks(5)
		b.hurt(999.0, h.p, 0.5)      # felled as he fells it: it lies as a body does
		ticks(200)
		Fight.take_up(b)
		ticks(60)
		hold("w")
		ticks(40)
		var was := h.p
		await strip("carry", 10, 5)
		print("carried at %.2f m/s" % (Vector2(h.p.x - was.x, h.p.z - was.z).length() / (50.0 / 60.0)))
		hold("w", 0.0)
		ticks(30)
		if Fight.carrying(): Fight.set_down()
		Beasts.gone(b)
		ticks(30)
	if on("back"):
		set_at(yard[0], yard[1], yard[2])
		I.rmb = true
		hold("s")
		ticks(10)
		await strip("back", 5, 6)
		hold("s", 0.0)
		hold("d")
		ticks(10)
		await strip("side", 5, 6)
		hold("d", 0.0)
		I.rmb = false
	if on("swim"):
		var x := 84.0
		while Land.coast(x, -1.7) > -7.0: x += 1.0
		set_at(x, -1.7, 1.77)
		eye = [1.57, 3.4, 1.3]
		await strip("tread", 5, 12)
		eye = [2.4, 3.6, 2.6]
		await strip("tread_over", 5, 12)
		hold("w")
		ticks(40)
		await strip("swim", 10, 8)
		hold("w", 0.0)
	if on("where"):   # where the body lies beside his place
		var x := 84.0
		while Land.coast(x, -1.7) > -7.0: x += 1.0
		set_at(x, -1.7, 1.77)
		for i in 12:
			if i == 6: hold("w")
			ticks(15)
			var hip: Vector3 = h.fig.sk.global_transform * h.fig.sk.get_bone_global_pose(0).origin
			var head: Vector3 = h.fig.sk.global_transform * h.fig.sk.get_bone_global_pose(13).origin
			print("p %.2f %.2f %.2f drawn %.2f fig %s hips %s head %s swim %s clip %s bed %.2f sea %.2f" % [h.p.x, h.p.y, h.p.z, h.drawn, h.fig.global_position - h.p, hip - h.p, head - h.p, h.swim, h.clip, Land.height(h.p.x, h.p.z), Sea.level(h.p.x, h.p.z)])
		hold("w", 0.0)
	if on("gear"):
		set_at(yard[0], yard[1], yard[2])
		eye = [0.5, 3.0, 1.3]
		for set_ in [["torch", {"L": "torch"}], ["bow", {"L": "bow", "quiverHip": "quiver"}], ["spear", {"R": "flintSpear", "arm": "shield"}], ["axe", {"R": "flintAxe", "shieldBack": "shield"}], ["cudgel", {"R": "cudgel"}], ["rod", {"R": "rod"}]]:
			for w in ["R", "L", "arm", "back", "hip", "shieldBack", "quiverHip"]: h.give(w, set_[1].get(w))
			h.torch_on = set_[0] == "torch"
			ticks(20)
			await strip("gear_" + set_[0], 2, 4)
	if on("wear"):
		set_at(yard[0], yard[1], yard[2])
		eye = [0.6, 2.8, 1.3]
		for w in ["R", "L", "arm", "back", "hip", "shieldBack", "quiverHip"]: h.give(w, null)
		for n in [["rags", {}], ["leather", {"tunic": "leatherTunic", "trousers": "leatherTrousers", "shoes": "shoes"}], ["wolf", {"tunic": "wolfTunic", "trousers": "leatherTrousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak"}]]:
			h.dress(n[1])
			eye[0] = 0.6
			ticks(20)
			await strip("wear_%s_front" % n[0], 1, 1)
			eye[0] = 3.6
			hold("w")
			ticks(30)
			await strip("wear_%s_run" % n[0], 4, 6, 4)
			hold("w", 0.0)
	if on("view"):   # the game's own eye: by the house's wall, inside it, low under a slope, out at sea, with the bow up
		eye = null
		var t0 := 0
		for q in [["wall", 0.0, 22.0, 3.1, 0.16], ["room", -9.0, 17.0, 1.6, 0.3], ["low", 60.0, 4.0, -1.4, -0.35], ["shore", 85.0, -1.7, -1.4, 0.0]]:
			set_at(q[1], q[2], q[3])
			main.view.pitch = q[4]
			ticks(60)
			var t := Time.get_ticks_usec()
			for i in 100: main.view.tick(S, h, null)
			t0 = maxi(t0, Time.get_ticks_usec() - t)
			await snap("view_" + q[0])
		I.aim = true
		ticks(60)
		await snap("view_aim")
		I.aim = false
		print("the eye costs at most %.3f ms" % (t0 / 100000.0))
	if on("rest"):
		set_at(yard[0], yard[1], yard[2])
		eye = [0.9, 2.8, 1.2]
		for c in ["sit", "sit_ground", "sleep", "lie", "row"]:
			var abed: bool = c == "sleep" or c == "lie"
			eye = [0.9, 2.4, 1.5] if abed else [0.9, 2.8, 1.2]
			h.fixed = {"x": h.p.x, "y": h.p.y + (0.4 if abed else 0.0), "z": h.p.z, "yaw": h.yaw, "clip": c, "lie": abed, "tilt": -PI / 2.0 if abed else 0.0}
			ticks(50)
			await strip("fixed_" + c, 2, 40, 2)
			h.fixed = null
			ticks(20)
	if on("fight") or on("kick") or on("moves") or on("load") or on("eye") or on("guarded") or on("torch") or on("acts") or on("light") or on("slope") or on("cost"): await ring()

## In the ring, armed as in the game.
func ring() -> void:
	var h: Hero = main.hero
	var I: Hands = main.hands
	main.hud.visible = false
	Arena.O.wear = "rags"
	Arena.O.arms = ["woodSword"]
	Arena.start()
	Sky3.to(11.0)
	eye = [1.2, 3.6, 1.5]
	for q in main.get_children(): if q is Small and not on("load"): q.visible = false
	if on("load"):
		_armed(["woodSword"])
		for kind: String in ["boar", "deer", "wolf"]:
			var b: Foe = Arena.put(kind, h.p.x, h.p.z - 2.0)
			b.hp = 0.0
			b.alive = false
			b.st = "dead"
			b.one = {"n": "death", "t": 0.0, "d": 0.75}
			b.d = 2.0
			b._fall(h.p, 1.0)
			ticks(90)
			Fight._load = b
			b.held = true
			Borne.take(b)
			Fight._burden(true)
			ticks(20)
			eye = [0.35, 3.2, 1.6]
			await strip("load_%s_stand" % kind, 1, 20)
			eye = [2.6, 3.2, 1.6]
			await strip("load_%s_behind" % kind, 1, 4)
			eye = [1.0, 3.4, 1.4]
			hold("w")
			ticks(20)
			await strip("load_%s_go" % kind, 5, 6)
			hold("w", 0.0)
			Fight.set_down()
			ticks(4)
			Beasts.spent(b)
	if on("moves"):
		_armed(["woodSword"], main.args.has("shield"))
		eye = [1.57, 3.3, 1.2]
		hold("w")
		ticks(30)
		await strip("run", 5, 5)
		I.k.shift = 1.0
		ticks(30)
		await strip("sprint", 5, 4)
		I.jump = true
		await strip("leap", 10, 4)
		I.k.shift = 0.0
		ticks(20)
		main.view.yaw += PI
		await strip("turn", 10, 3)
		hold("w", 0.0)
		await strip("stop", 10, 3)
		ticks(30)
		I.jump = true
		await strip("jump", 10, 5)
		for k: String in ["w", "d", "s"]:
			ticks(40)
			hold(k)
			h.want_dash = true
			await strip("dash_" + k, 10, 3)
			hold(k, 0.0)
	if on("eye"):   # the game's own eye, at full size:   W=3440 H=1440
		eye = null
		main.view.pitch = 0.28
		for set_: Array in [["woodSword", true, "leather"], ["ironSword", false, "wolf"], ["flintSpear", true, "bear"], ["stoneAxe", false, "rags"]]:
			Arena.O.wear = set_[2]
			_armed([set_[0]], set_[1])
			_post("wolf", 2.2)
			main.view.yaw = PI
			ticks(60)
			var n: String = "eye_" + set_[0]
			await snap(n + "_ready")
			Fight.press(true)
			ticks(8)
			await snap(n + "_blow")
			ticks(44)
			await snap(n + "_wound")
			Fight.press(false)
			ticks(9)
			await snap(n + "_heavy")
			ticks(50)
			Fight.guard(true)
			ticks(25)
			await snap(n + "_guard")
			Fight.guard(false)
			hold("w")
			main.view.yaw = 0.3
			ticks(50)
			await snap(n + "_run")
			hold("w", 0.0)
			Arena.clear()
	if on("guarded"):   # on guard, and with the bow drawn, back, to the sides and on
		for set_: Array in [["woodSword", true], ["bow", false]]:
			_armed([set_[0]], set_[1])
			Play.S.arrows = 20
			_post("boar", 6.0)
			Fight.guard(true)
			ticks(30)
			eye = [2.3, 3.6, 1.5]
			for k: String in ["s", "a", "d", "w"]:
				main.hero.place(Arena.at, PI)
				hold(k)
				ticks(25)
				await strip("guarded_%s_%s" % [set_[0], k], 5, 7)
				hold(k, 0.0)
				ticks(20)
			Fight.guard(false)
	if on("acts"):   # as the game has them
		for hands_: Array in [["", []], ["_axe", ["stoneAxe"]]]:
			_armed(hands_[1])
			eye = [1.1, 3.0, 1.2]
			for a: Array in [["takes_up", "pickup", {"from": 0.05, "to": 0.5, "dur": 0.95, "hit": 0.55, "root": true, "k": 14.0}], ["picks", "pickup", {"from": 0.07, "to": 0.46, "dur": 1.1, "hit": 0.5, "root": true}],
					["pulls", "interact", {"from": 0.43, "to": 0.80, "dur": 0.34, "hit": 2.0, "soft": true, "body": 0.0, "chest": 0.45, "slow": 1.0}]]:
				ticks(40)
				main.hero.act(a[1], a[2].duplicate())
				await strip("act_%s%s" % [a[0], hands_[0]], 10, 7 if a[0] != "pulls" else 3)
			ticks(40)
			hold("w")
			ticks(30)
			main.hero.act("interact", {"from": 0.43, "to": 0.80, "dur": 0.34, "hit": 2.0, "soft": true, "body": 0.0, "chest": 0.45, "slow": 1.0})
			await strip("act_pulls_going%s" % hands_[0], 10, 3)
			hold("w", 0.0)
	if on("slope"):   # standing on the steepest grass there is near, up, down and along it
		var best := [0.0, 0.0, 0.0, 0.0]
		for i in 4000:
			var x := Arena.at.x + randf_range(-60, 60)
			var z := Arena.at.z + randf_range(-60, 60)
			if Land.coast(x, z) < 6.0: continue
			var gx := (Land.height(x + 0.4, z) - Land.height(x - 0.4, z)) / 0.8
			var gz := (Land.height(x, z + 0.4) - Land.height(x, z - 0.4)) / 0.8
			var g := sqrt(gx * gx + gz * gz)
			if g > best[0] and g < 0.75 and Things.near(x, z).is_empty(): best = [g, x, z, atan2(gx, gz)]
		print("slope %.2f at %.1f %.1f" % [best[0], best[1], best[2]])
		_armed([])
		eye = [1.57, 2.8, 0.9]
		for i in 4:
			main.hero.place(Vector3(best[1], Land.height(best[1], best[2]), best[2]), best[3] + i * PI / 2.0)
			main.view.yaw = best[3] + i * PI / 2.0
			ticks(60)
			await strip("slope_stand_%d" % i, 1, 5)
			hold("w")
			ticks(20)
			await strip("slope_go_%d" % i, 3, 6)
			hold("w", 0.0)
			ticks(30)
			await strip("slope_stop_%d" % i, 1, 5)
	if on("cost"):
		_armed(["ironSword"], true)
		eye = [2.6, 5.0, 2.0]
		for n: Array in [["stands", ""], ["runs", "w"]]:
			for wear: String in ["rags", "bear"]:
				Arena.O.wear = wear
				_armed(["ironSword"], true)
				if n[1]: hold(n[1])
				ticks(20)
				await picture()
				var all := 0
				var worst := 0
				for i in 120:
					var t := Time.get_ticks_usec()
					main.hero.tick(S)
					t = Time.get_ticks_usec() - t
					all += t
					worst = maxi(worst, t)
				print("COST he %s in %s: %.3f ms a frame, at most %.3f" % [n[0], wear, all / 120000.0, worst / 1000.0])
				if n[1]: hold(n[1], 0.0)
	if on("torch"):
		for t: float in [12.0, 20.5, 23.5]:
			Sky3.to(t)
			_armed(["torch"])
			main.hero.torch_on = true
			eye = [0.5, 3.0, 1.3]
			ticks(30)
			await strip("torch_%d" % int(t), 1, 5)
		Sky3.to(11.0)
		Arena.O.wear = "leather"
		for set_: Array in [["ironSword", true], ["ironSword", false], [null, false]]:   # in the shield's hand, the shield on his back
			var n: String = "both" if set_[1] else "sword" if set_[0] else "bare"
			_armed([set_[0]] if set_[0] else [], set_[1])
			var b := _post("boar", 2.1)
			Play.S.torch_on = true
			Play.wear()
			for q in [["f", 0.5], ["l", 2.2]]:
				eye = [q[1], 3.0, 1.3]
				ticks(40)
				await strip("tl_%s_stand_%s" % [n, q[0]], 1, 5)
				b.p = Arena.at + Vector3(30, 0, 0)
				Main.it.hands.walk_on = true
				hold("w")
				ticks(30)
				await strip("tl_%s_walk_%s" % [n, q[0]], 5, 8)
				Main.it.hands.walk_on = false
				ticks(30)
				await strip("tl_%s_run_%s" % [n, q[0]], 5, 5)
				hold("shift")
				ticks(30)
				await strip("tl_%s_sprint_%s" % [n, q[0]], 5, 4)
				hold("shift", 0.0)
				hold("w", 0.0)
				main.hero.place(Arena.at, PI)
				b.p = Arena.at + Vector3(0, 0, -2.0)
				ticks(40)
				Fight.guard(true)
				await strip("tl_%s_guard_%s" % [n, q[0]], 3, 5)
				Fight.bash()
				await strip("tl_%s_bash_%s" % [n, q[0]], 10, 2)
				Fight.guard(false)
				ticks(60)
			Play.S.torch_on = false
			Play.wear()
			Arena.clear()
	if on("kick"):    # right mouse held and left clicked with no shield: at a man, at a wolf, at nothing, and as he runs
		cell = 620
		for set_: Array in [["woodSword", "sword"], ["", "wolf"], ["flintSpear", ""], ["flintAxe", "run"]]:
			_armed([set_[0]] if set_[0] else [], false)
			if set_[1] in ["sword", "wolf"]: _post(set_[1], 1.5)
			eye = [1.57, 3.2, 1.2]
			if set_[1] == "run": hold("w")
			ticks(30)
			Fight.guard(true)
			ticks(4)
			Fight.press(true)
			Fight.press(false)
			await strip("kick_%s_%s" % [set_[0], set_[1]], 10, 3)
			hold("w", 0.0)
			Fight.guard(false)
			ticks(40)
			Arena.clear()
	if on("light"):   # the three light blows as the player sees them: W=3440 H=1440
		cell = 1000
		for set_: Array in [["woodSword", true, "sword"], ["ironSword", false, "wolf"]]:
			_armed([set_[0]], set_[1])
			var b := _post(set_[2], 1.7)
			eye = null
			main.free_eye = false
			main.view.want = 5.6
			main.view.pitch = 0.16
			ticks(90)
			for i in 3:
				Fight.press(true)
				ticks(1)
				Fight.press(false)
				await strip("light_%s_%d" % [set_[2], i + 1], 12, 2, 6)
				b.hp = 1000.0
			ticks(80)
			eye = [-1.5, 3.4, 1.3]
			for i in 3:
				Fight.press(true)
				ticks(1)
				Fight.press(false)
				await strip("lside_%s_%d" % [set_[2], i + 1], 12, 2, 6)
				b.hp = 1000.0
			ticks(30)
			Arena.clear()
	if on("fight"):
		eye = [1.2, 3.4, 1.4]
		for set_: Array in [["woodSword", true], ["ironSword", false], ["flintSpear", true], ["stoneAxe", false], ["cudgel", false], [null, false]]:
			_armed([set_[0]] if set_[0] else [], set_[1])
			var b := _post("boar", 2.1)
			var n: String = set_[0] if set_[0] else "fists"
			ticks(40)
			await strip("ready_" + n, 1, 5)
			for i in 3:
				Fight.press(true)
				Fight.press(false)
				await strip("blow_%s_%d" % [n, i + 1], 10, 3)
			if set_[0] and set_[0] != "stoneAxe" and set_[0] != "cudgel":
				ticks(60)
				Fight.press(true)
				ticks(26)
				await strip("heavy_%s" % n, 10, 4)
				Fight.press(false)
				ticks(40)
			Fight.guard(true)
			await strip("guard_" + n, 5, 3)
			if set_[1]:
				Fight.press(true)
				Fight.press(false)
				await strip("bash_" + n, 10, 3)
			Fight.guard(false)
			ticks(30)
			b.hp = 0.0
			Arena.clear()
		_armed(["bow"], false)
		Play.S.arrows = 20
		_post("boar", 9.0)
		Fight.guard(true)
		await strip("bow_draw", 10, 6)
		Fight.press(true)
		await strip("bow_loose", 5, 3)
		Fight.press(false)
		Fight.guard(false)
		Arena.clear()

func _armed(arms: Array, shield := false) -> void:
	Arena.O.arms = arms
	Arena.O.shield = shield
	Arena.gear()
	Fight.let_go()
	Fight.chain_t = 0.0
	main.hero.one = {}
	Play.S.hp = 100.0
	Play.S.st = 100.0
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	ticks(5)

func _post(kind: String, d: float) -> Foe:
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	var b := Arena.put(kind, Arena.at.x, Arena.at.z - d)
	b.dummy = true
	b.st = "rest"
	b.t = 99.0
	b.see = 0.0
	b.yaw = 0.0
	b.hp = 9999.0
	b.most = 9999.0
	Arena.foes = [b]
	return b
