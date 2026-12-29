extends RefCounted
## Every ship to look at:   do keels air|shore|deck|build|rows <ship>      pictures <what>_<ship>_n
func run(s: Node, what: String) -> void:
	var m := Main.it
	Play.S.q = "done"
	var a := what.split(":")
	var kind: String = a[1] if a.size() > 1 else "karve"
	var at := Vector2(388, -30)
	m.hero.p = Vector3(at.x + 20.0, 0, at.y)
	m.hero.visible = false
	m.free_eye = true
	var v := Vessel.of(kind, {"head": ["curl", "dragon", "snake", "bear"][Keels.ORDER.find(kind) % 4], "pattern": Keels.PATTERN.keys()[1 + Keels.ORDER.find(kind) % 4], "trim": ["none", "yellow", "red"][Keels.ORDER.find(kind) % 3]})
	m.add_child(v)
	var yaw := 2.5
	v.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.y))
	var L: float = v.M.L
	var eye := func(p: Vector3, to: Vector3): m.cam.look_at_from_position(v.transform * p, v.transform * to)
	var hold := func(n: int, p: Vector3, to: Vector3):
		for i in n:
			eye.call(p, to)
			v.tick(1.0 / 60.0, 0.0, Vector2(0.8, 0.35))
			await s.wait(1)
	match a[0]:
		"air":
			v.rig(1.0, 0.95, -0.35, 0.1)
			await hold.call(40, Vector3(L * 0.62, L * 0.36, L * 0.62), Vector3(0, L * 0.12, 0))
			await s.act("snap", "air_%s_0" % kind, "")
			await hold.call(4, Vector3(-L * 0.8, L * 0.10 + 0.6, -L * 0.45), Vector3(0, L * 0.12, 0))
			await s.act("snap", "air_%s_1" % kind, "")
			v.rig(0.0, 0.0, 0.0, 0.0)
			await hold.call(4, Vector3(2.5, L * 0.5, -L * 0.42), Vector3(0, 0, L * 0.05))
			await s.act("snap", "air_%s_2" % kind, "")
		"deck":
			v.rig(1.0, 0.9, 0.2, 0.0)
			var h := Keels.v(v.M.helm)
			await hold.call(40, h + Vector3(0.0, 1.62, -0.1), h + Vector3(0, 0.9, 8.0))
			await s.act("snap", "deck_%s_0" % kind, "")
			var b := Keels.v(v.M.bow)
			await hold.call(4, b + Vector3(0.2, 1.62, 0.6), Vector3(0, 0.0, -L * 0.2))
			await s.act("snap", "deck_%s_1" % kind, "")
			await hold.call(4, Vector3(v.M.B * 0.5 + 2.2, 1.0, L * 0.34), Vector3(0, 0.5, L * 0.28))
			await s.act("snap", "deck_%s_2" % kind, "")
		"build":
			v.position.y = 0.9
			for i in 7:
				v.lay(i + (0.55 if i < 6 else 1.0))
				await hold.call(10, Vector3(L * 0.62, L * 0.28, L * 0.62), Vector3(0, L * 0.06, 0))
				await s.act("snap", "build_%s_%d" % [kind, i], "")
	v.queue_free()
