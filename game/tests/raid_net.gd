extends RaidBot
## The ground of a guarded place as its people know it, drawn from above: green free, yellow trodden, red walls, blue doors, white men.  sh tools/run.sh ground=raid place=vesterborg bot=raid_net out=C:/folder
func play() -> void:
	var n: Net = Wits.net
	var m := Image.create(n.w, n.h, false, Image.FORMAT_RGB8)
	for j in n.h:
		for i in n.w: m.set_pixel(i, j, Color.BLACK if n.free[j * n.w + i] == 0 else Color("caa040") if n.way[j * n.w + i] else Color("3f7a3a"))
	var dot := func(x: float, z: float, c: Color) -> void:
		var i := floori((x - n.x0) / Net.C)
		var j := floori((z - n.z0) / Net.C)
		if i > 0 and j > 0 and i < n.w - 1 and j < n.h - 1: for a in 2: for b in 2: m.set_pixel(i + a, j + b, c)
	for w: Array in Things.walls_in(Rect2(n.x0, n.z0, n.w * Net.C, n.h * Net.C)):
		var l := Vector2(w[0] - w[2], w[1] - w[3]).length()
		for i in ceili(l * 3.0) + 1: dot.call(lerpf(w[0], w[2], i / maxf(1.0, l * 3.0)), lerpf(w[1], w[3], i / maxf(1.0, l * 3.0)), Color("a03028") if w[6] < Land.height(w[0], w[1]) + 1.6 else Color("704060"))
	for d: Vector3 in n._doors: dot.call(d.x, d.y, Color("4080e0"))
	for q: RaidMen in Raid.men: dot.call(q.b.p.x, q.b.p.z, Color.WHITE)
	dot.call(RaidLoot.ship.at.x, RaidLoot.ship.at.z, Color.MAGENTA)
	m.resize(n.w * 3, n.h * 3, Image.INTERPOLATE_NEAREST)
	m.save_png(out + "/net_%s.png" % Raid.here)
	say("%d by %d squares, %d of them free" % [n.w, n.h, Array(n.free).count(1)])
