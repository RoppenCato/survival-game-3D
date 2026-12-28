extends RefCounted
## The rowing boat in pictures along time:   do row out | bow | shore
func run(s: Node, what: String) -> void:
	var m := Main.it
	Play.S.q = "east"
	Play.S.seen.mine = 1
	Play.S.seen.off = 1
	Boat.start_over()
	var b := Boat.at()
	m.hero.p = Vector3(b.x + 1.0, 0, b.z + 1.0)
	await s.wait(5)
	match what:
		"side":
			await s.act("snap", "bside", "")
		"out":
			Boat.board()
			await s.wait(8)
			await s.act("snap", "bleap", "")
			await s.wait(30)
			m.hands.k.w = 1.0
			m.view.want = 6.0
			for i in 5:
				await s.wait(23)
				m.view.yaw = b.yaw + 1.5
				m.view.pitch = 0.15
				await s.act("snap", "brow%d" % i, "")
			await s.wait(400)
			m.view.yaw = b.yaw + 0.4
			m.view.pitch = 0.25
			m.view.want = 9.0
			await s.wait(60)
			await s.act("snap", "bfar", "")
			m.view.yaw = b.yaw + 2.9
			await s.act("snap", "bbow", "")
			m.hands.k.a = 1.0
			await s.wait(50)
			m.view.yaw = b.yaw
			await s.act("snap", "bturn", "")
		"near":
			Boat.board()
			await s.wait(40)
			var from := Vector2(b.x, b.z)
			m.hands.k.w = 1.0
			for i in 4:
				await s.wait(60)
				print("%d s: %.1f m, speed %.1f, on the ground %.2f" % [i + 1, from.distance_to(Vector2(b.x, b.z)), b.v, b.on])
			await s.wait(200)
			m.view.want = 2.6
			await s.wait(100)
			for i in 6:
				m.view.yaw = b.yaw + (PI - 0.7 if i < 3 else 1.4)
				m.view.pitch = 0.75 if i < 3 else 0.35
				await s.wait(19)
				await s.act("snap", "bnear%d" % i, "")
				var sk: Skeleton3D = m.hero.fig.sk
				var inv := b.at().affine_inverse()
				var t := "phase %.2f " % Boat.it._ph
				for n in ["Hips", "LeftFoot", "LeftToeBase", "LeftHand", "RightHand", "Head"]:
					var j := sk.find_bone(n)
					if j >= 0: t += "%s %s " % [n, (inv * (sk.global_transform * sk.get_bone_global_pose(j)).origin).snapped(Vector3.ONE * 0.01)]
				print("BONES ", t)
		"bow":
			Boat.board()
			await s.wait(60)
			for i in 6: Play.S.slots[i] = null
			Play.S.slots[0] = {"it": "bow", "n": 1}
			Play.S.gear.quiver = "quiver"
			Play.S.arrows = 20
			Play.use(0)
			m.hands.rmb = true
			Fight.guard(true)
			await s.wait(70)
			await s.act("snap", "bstand", "")
			print("up ", Hull.up, " aim ", m.hands.aim, " in hand ", m.hero.in_hand)
			var a: int = Play.S.arrows
			Fight.press(true)
			await s.wait(5)
			Fight.press(false)
			await s.wait(20)
			print("arrows before ", a, " after ", Play.S.arrows)
			m.hands.rmb = false
			Fight.guard(false)
			m.hands.k.w = 1.0
			await s.wait(60)
			print("up ", Hull.up, " speed ", b.v)
			await s.act("snap", "bsits", "")
