extends Sheet
## The beasts along time on a floor of their own: walking, running, turning on the spot, looking, warning, striking, struck. W=1600 H=460; only=wolf (or any kind), cost.

const Y := 60.0
const KINDS := ["wolf", "boar", "bear", "deer", "cow", "sheep", "goat", "hen"]
var b: Foe

func level(_x: float, _z: float) -> float: return Y

func one(kind: String, at: Vector3, yaw: float) -> Foe:
	var n := Foe.new(kind, at.x, at.z, {})
	main.add_child(n)
	Beasts.dress(n)
	n.p = at
	n.yaw = yaw
	n.him = main.hero
	n.d = 5.0
	n.st = "graze"
	return n

func show(n: Foe, dt: float) -> void:
	n._dt = dt
	n.t -= dt
	n.p += Vector3(sin(n.yaw), 0, cos(n.yaw)) * n.v * dt
	n.position = n.p
	n.basis = Basis.from_euler(Vector3(0, n.yaw, 0)).scaled(Vector3.ONE * n.size)
	n.visible = true
	n._show_beast(dt)

func film(name_: String, n: int, gap: int, each := Callable()) -> void:
	await rows(name_, n, gap, func(dt: float) -> void:
		if each.is_valid(): each.call(dt)
		show(b, dt))

func play() -> void:
	var h: Hero = main.hero
	var mid := Vector3(150, Y, 0)
	stage(mid, 20.0)
	Paws.stage = level
	Sky3.to(11.0)
	main.hud.visible = false
	h.fixed = {"x": mid.x + 8.0, "y": Y, "z": mid.z + 3.0, "yaw": -1.57, "clip": "idle"}
	mark = func(): return [Vector3(mid.x, Y, b.p.z), 1.57]
	for k: String in KINDS:
		if not on(k): continue
		var big: float = Beasts.KIND[k].tall
		eye = [0.0, 6.0, 0.6 + big * 0.6, big * 0.5]
		lens = 22.0 * maxf(0.35, big) / 1.2
		b = one(k, mid, 0.0)
		for i in 10: show(b, S)
		await film(k + "_idle", 2, 40)
		b.yaw = 0.0
		await film(k + "_turn", 6, 8, func(dt: float) -> void: b.yaw += 1.6 * dt)
		b.yaw = 0.0
		b.v = Beasts.KIND[k].pace[0] * 1.2
		await film(k + "_walk", 6, 9)
		b.v = Beasts.KIND[k].run * 0.8
		await film(k + "_run", 6, 5)
		b.v = 0.0
		await film(k + "_stop", 5, 6)
		b.one = {"n": "hit", "t": 0.0, "d": 0.28}
		b.fig.struck(Vector3(-1, 0, 0.2).normalized(), 1.4)
		await film(k + "_hit", 6, 4)
		if Beasts.KIND[k].has("atk") or k == "boar":
			b.st = "close"
			await film(k + "_close", 2, 30)
			b.st = "warn" if k == "boar" else "wind"
			if k != "boar": b.a = Beasts.KIND[k].atk.values()[0] if Beasts.KIND[k].atk is Dictionary else Beasts.KIND[k].atk[0]
			b.wt = 0.6
			b.t = 0.6
			await film(k + "_wind", 4, 8)
			if k != "boar":
				b.st = "strike"
				b.t = b.a.dur
				await film(k + "_strike", 6, int(b.a.dur * 60 / 6))
			b.st = "rest"
			b.t = 1.0
			b.a = {}
			await film(k + "_rest", 2, 20)
		b.queue_free()
	if on("warn"):    # the boar before it runs at him: from the side, from before it, and into the rush
		for way: String in ["side", "front"]:
			b = one("boar", mid, 0.0)
			eye = [0.0, 6.0, 1.3, 0.55] if way == "side" else [-1.25, 6.0, 1.3, 0.55]
			lens = 26.0
			b.st = "turn"
			b.t = 0.5
			for i in 30: show(b, S)
			b.st = "warn"
			b.wt = 0.75
			b.t = 0.75
			await film("warn_" + way, 9, 5)
			b.st = "charge"
			b.t = 1.0
			await film("warn_%s_go" % way, 4, 5, func(dt: float) -> void: b.v = minf(9.0, b.v + 40.0 * dt))
			b.queue_free()
	if on("cost"):
		var L := []
		for i in 12: L.append(one(KINDS[i % 8], mid + Vector3(0, 0, -3.0 + i * 0.5), 1.57))
		for n in L: n.v = 1.0
		b = L[0]
		await picture()
		for i in 5:
			for n in L: show(n, S)
		var all := 0
		for i in 60:
			Fig.look_from(Transform3D(Basis(Vector3.UP, PI * 0.5), mid + Vector3(9.0, 1.6, 0)))   # each time: the game's own eye takes over between two frames
			var u := Time.get_ticks_usec()
			for n in L: show(n, S)
			all += Time.get_ticks_usec() - u
			if i == 59: print("COST twelve beasts near: %.2f ms a frame, %d of them seen" % [all / 60000.0, L.filter(func(n): return n.fig.seen()).size()])
			await get_tree().process_frame
