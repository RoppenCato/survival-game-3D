extends "res://tests/beasts_moves.gd"
## How they die, along time, on a floor of their own: beasts struck from the side, from behind, running; men the same.   W=1600 H=460  only=beasts,men,run,boars,deers,rest,cost

func row(kinds: Array, gap: float) -> Array:
	var L := []
	for i in kinds.size():
		var n := one(kinds[i], Vector3(150, Y, (i - (kinds.size() - 1) / 2.0) * gap), 1.0 + 0.5 * i)
		n.st = "close"
		L.append(n)
	return L

func shown(n: Foe, dt: float) -> void:
	if n.fig.fall: n.p = Vector3(n.fig.fall.place().x, Y, n.fig.fall.place().z)
	n._dt = dt
	n.p += Vector3(sin(n.yaw), 0, cos(n.yaw)) * n.v * dt
	n.position = n.p
	n.basis = Basis.from_euler(Vector3(0, n.yaw, 0)).scaled(Vector3.ONE * n.size)
	if n.K.has("man"): n._show_man(dt)
	else: n._show_beast(dt)

func kill(n: Foe, u: Vector3, hard: float) -> void:
	n.alive = false
	n.st = "dead"
	n.push = Vector3(sin(n.yaw), 0, cos(n.yaw)) * n.v * 0.8 + u * 1.2 * hard
	n.one = {"n": "death", "t": 0.0, "d": 1.05 if n.K.has("man") else 0.75}
	n._fall(n.p - u, hard)
	n.v = 0.0

func play() -> void:
	var h: Hero = main.hero
	var mid := Vector3(150, Y, 0)
	stage(mid, 20.0)
	Paws.stage = level
	Sky3.to(11.0)
	main.hud.visible = false
	h.fixed = {"x": mid.x + 9.0, "y": Y, "z": mid.z + 3.0, "yaw": -1.57, "clip": "idle"}
	mark = func(): return [mid, 1.57]
	eye = [0.0, 8.0, 2.6, 0.5]
	lens = 24.0
	for part: String in ["beasts", "men", "run", "boars", "deers"]:
		if not on(part): continue
		var L := row({"beasts": ["wolf", "boar", "deer", "wolf"], "men": ["farmer", "sword", "axeman", "spearman", "archer"], "run": ["wolf", "deer", "sword", "boar"], "boars": ["boar", "boar", "boar", "boar", "boar"], "deers": ["deer", "deer", "deer", "deer"]}[part], 1.7 if part != "deers" else 2.4)
		if part in ["run", "deers"]:
			for n: Foe in L:
				n.yaw = 0.3
				n.v = 5.0
				n.p += Vector3(-1.0, 0, -1.8)
		for i in 16:
			for n in L: shown(n, S)
		var ways := [Vector3(-1, 0, 0), Vector3(-0.6, 0, -0.8), Vector3(0.3, 0, 1).normalized(), Vector3(-0.8, 0, 0.6), Vector3(-1, 0, 0.2).normalized()]
		var fps := 0
		for i in L.size(): kill(L[i], ways[i], [1.0, 1.6, 1.0, 1.8, 1.2][i])
		await rows("fall_" + part, 8, 9, func(dt: float) -> void: for n in L: shown(n, dt))
		for i in 200:
			for n in L: shown(n, S)
		await rows("lie_" + part, 1, 1, func(dt: float) -> void: for n in L: shown(n, dt))
		for n: Foe in L: n.queue_free()
	if on("rest"):   # how soon they lie still, and whether one moves again after that
		for kind: String in ["sword", "wolf", "deer", "boar", "bear"]:
			var n := one(kind, mid, 0.0)
			for i in 10: shown(n, S)
			await picture()
			var flat := 0
			var up := 0
			var late := []
			var wild := 0
			var steep := []      # how far up on end the back came on the way down, in degrees
			var off := []        # how far from where it stood it comes to lie, of those that stood still
			var under := []      # and how deep a leg went into the ground
			for i in 60:
				var F := Fall.new(n.fig, Vector3(randf() - 0.5, 0, randf() - 0.5) * 10.0 * (i % 2), Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU), 0.6 + randf() * 1.2)
				n.fig.fall = F
				if main.has_meta("old"): F._hoofs = []
				var most := 0.0
				var end := 0.0
				var deep := 0.0
				while not F.asleep and F.t < 6.0:
					F.tick(S)
					end = maxf(end, absf((F.p[F._top] - F.p[F._low]).normalized().y))
					for l: String in ["fL", "fR", "hL", "hR"]:
						if n.K.has("man"): break
						var b: int = n.fig.S.at[l + "_ft"]
						deep = maxf(deep, Y - F.p[F.J[l + "_ft"]].y - (F.G[b] * Vector3.UP).y * n.fig.S.whole[b].origin.y * F.size)
					if F.t > 1.6:
						for j in F.p.size(): most = maxf(most, F.p[j].distance_to(F.o[j]) / Fall.STEP)
				late.append(F.t)
				steep.append(rad_to_deg(asin(end)))
				if i % 2 == 0: off.append(Vector2(F.place().x - mid.x, F.place().z - mid.z).length())
				under.append(deep)
				if absf(F.p[F._front[0]].y - F.p[F._front[1]].y) / F.p[F._front[0]].distance_to(F.p[F._front[1]]) < 0.6: flat += 1
				var tip: int = F.J.get("Nose", F.J.get("Crown", 0))
				if F.p[tip].y - F.g[tip] > 0.25: up += 1
				if most > 1.2: wild += 1
				F.end()
				n.p = mid
				n.one = {}
				for j in 50: shown(n, S)
			late.sort()
			steep.sort()
			off.sort()
			under.sort()
			print("DOWN %s: the back %d degrees on end in the middle, %d in one of ten, %d at the most; a leg %.2f m into the ground in the middle, %.2f at the most; it lies %.2f m from where it was struck, %.2f at the most" % [kind, steep[30], steep[54], steep[59], under[30], under[59], off[15], off[29]])
			print("REST %s: still after %.1f s in the middle, %.1f at the latest; %d of 60 moved again after 1.6 s, %d lie on belly or back, %d with the head up" % [kind, late[30], late[59], wild, flat, up])
			n.queue_free()
	if on("cost"):
		for kind: String in ["wolf", "sword"]:
			var n := one(kind, mid, 0.0)
			for i in 10: shown(n, S)
			await picture()
			kill(n, Vector3(-1, 0, 0), 1.0)
			var all := 0
			var worst := 0
			for i in 60:
				var u := Time.get_ticks_usec()
				shown(n, S / 2)
				u = Time.get_ticks_usec() - u
				all += u
				worst = maxi(worst, u)
			print("COST one %s falling: %.2f ms a frame at 120, at most %.2f" % [kind, all / 60000.0, worst / 1000.0])
			n.queue_free()
