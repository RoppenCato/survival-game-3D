extends RefCounted
## The karve in pictures:   do ship helm | wind | bow | board
func run(s: Node, what: String) -> void:
	var m := Main.it
	Play.S.q = "done"
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	Ch1.c().ship = {"n": 3, "x": 372.0, "z": -5.0, "yaw": 2.6}
	Ship.it._afloat()
	var b := Ship.at()
	m.hero.p = Vector3(b.x + 3.0, 0, b.z - 1.0)
	await s.wait(5)
	var snap := func(n: String): await s.act("snap", n, "")
	if what == "board":
		m.view.yaw = b.yaw + 1.3
		m.view.want = 8.0
		Ship.board()
		for i in 8:
			await s.wait(14)
			await snap.call("sboard%d" % i)
		return
	Ship.board()
	await s.wait(150)
	match what:
		"helm":
			m.view.want = 3.0
			for i in 4:
				m.view.yaw = b.yaw + [PI, 1.2, -1.2, 0.0][i]
				m.view.pitch = 0.3
				m.hands.k.a = 1.0 if i == 1 else 0.0
				m.hands.k.d = 1.0 if i == 2 else 0.0
				await s.wait(40)
				await snap.call("shelm%d" % i)
		"wind":
			for i in 6:
				var from := atan2(0.8, 0.35)
				b.x = 420.0
				b.z = -230.0
				b.y = NAN
				b.sail = 2
				b.yaw = from + i * PI / 5.0
				b.v = 6.0
				await s.wait(240)
				m.view.want = 15.0
				m.view.yaw = b.yaw + 0.9
				m.view.pitch = 0.22
				await s.wait(40)
				print("from the wind %.0f: speed %.1f, boom %.2f, full %.2f, heel %.3f roll %.3f" % [rad_to_deg(i * PI / 5.0), b.v, b.boom, b.full, b.heel, b.r])
				await snap.call("swind%d" % i)
		"bow":
			for i in 6: Play.S.slots[i] = null
			Play.S.slots[0] = {"it": "bow", "n": 1}
			Play.S.gear.quiver = "quiver"
			Play.S.arrows = 20
			Play.use(0)
			m.hands.rmb = true
			Fight.guard(true)
			await s.wait(70)
			await snap.call("sbow")
