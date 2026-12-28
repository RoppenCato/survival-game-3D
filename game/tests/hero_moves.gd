extends Sheet
## The hero in each thing he does, along time.

func play() -> void:
	var h: Hero = main.hero
	var I: Hands = main.hands
	eye = [1.57, 3.0, 1.1]
	var yard := [60.0, 4.0, -1.4]
	if on("sneak"):
		set_at(yard[0], yard[1], yard[2])
		I.sneak_on = true
		await strip("sneak_stand", 5, 10)
		hold("w")
		ticks(20)
		await strip("sneak", 10, 6)
		hold("w", 0.0)
		I.sneak_on = false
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
		for c in ["sit", "sit_ground", "sleep", "row"]:
			h.fixed = {"x": h.p.x, "y": h.p.y, "z": h.p.z, "yaw": h.yaw, "clip": c, "lie": c == "sleep"}
			ticks(50)
			await strip("fixed_" + c, 2, 40, 2)
			h.fixed = null
			ticks(20)
